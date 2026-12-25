"""Deterministic data build.

    python -m tools.build --offline --locked
    python -m tools.build --lock tools/sources.lock.json --inputs inputs --curation curation \
        --out addon/DropSense/Data --reports docs/reports

Reads only pinned, hash-verified inputs (never the network), validates everything in memory, writes to a
staging directory and then replaces the generated files. A failure leaves the last good snapshot in place.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import shutil
import sys
from pathlib import Path

from . import reports
from .adapters import droptables
from .adapters.foreverdb import ForeverDB
from .classify import verify_purposes
from .common import (DEFAULT_ADDON, DEFAULT_CURATION, DEFAULT_INPUTS, DEFAULT_LOCK, DEFAULT_REPORTS, BuildError,
                     atomic_replace_dir, load_json, load_lock, make_staging, sha256_file, verify_inputs, write_text)
from .emit_lua import emit_layer, emit_table
from .normalize import build_layers
from .validate import validate_disjoint, validate_layer, validate_purposes

DATA_FILES = ["Observed.lua", "Alternate.lua", "Purposes.lua", "Manifest.lua"]
REPORT_FILES = ["coverage.md", "conflicts.md", "classification.md", "build.md"]


def _src(lock, key):
    for s in lock["sources"]:
        if s["key"] == key:
            return s
    raise BuildError(f"lock has no source {key}")


def run(lock_path: Path, inputs: Path, curation: Path, out: Path, reports_dir: Path, staging: Path | None = None,
        install: bool = True) -> dict:
    lock = load_lock(lock_path)
    problems = verify_inputs(lock, inputs)
    if problems:
        raise BuildError("input verification failed:\n  " + "\n  ".join(problems))
    dt_src, fdb_src = _src(lock, "DT"), _src(lock, "FDB")
    if not dt_src.get("distribute"):
        raise BuildError("DT is not marked distributable; refusing to build a public data set")

    shared = droptables.parse_shared(load_json(inputs / "DT" / "data" / "shared.json"))
    egl = droptables.parse_eglink_import(load_json(inputs / "DT" / "data" / "imports" / "eglink.json"))
    quest_items = droptables.parse_quest_items(load_json(inputs / "DT" / "data" / "quest-items.json"))
    fdb = ForeverDB.load(inputs / "FDB", fdb_src["files"])

    exclusions = load_json(curation / "exclusions.json")
    observed, alternate, canon, stats = build_layers(shared, egl, quest_items, exclusions)
    stats["dt_errors"] = len(shared.errors)
    validate_layer(observed)
    validate_layer(alternate)
    validate_disjoint(observed, alternate)
    source_ids = set(load_json(curation / "sources.json")["sources"])
    purposes, review_rows = verify_purposes(load_json(curation / "purposes.json"), fdb, source_ids)
    validate_purposes(purposes)

    built = shared.built
    dt_asof = dt.datetime.fromtimestamp(built, dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ") if built else "unknown"
    input_digest = hashlib.sha256("".join(f["sha256"] for s in lock["sources"] if s.get("enabled")
                                          for f in s.get("files", [])).encode()).hexdigest()
    manifest = {
        "dataVersion": input_digest[:12],
        "sources": {
            "DT": {"revision": dt_src["revision"], "dataAsOf": dt_asof, "built": built, "licence": "CC BY-SA 4.0",
                   "attribution": shared.meta["attribution"], "submissions": shared.meta["submissions"]},
            "EGL": {"revision": dt_src["revision"], "dataAsOf": egl.meta.get("builds") or "unknown",
                    "licence": "CC BY 4.0 (Efficient Games), adapted by DT under CC BY-SA 4.0",
                    "attribution": "Data from Efficient Games (https://efficient.games), licensed under CC BY 4.0; changed by Drop Tables and DropSense"},
            "FDB": {"revision": fdb_src["revision"], "dataAsOf": str(fdb.meta.get("build", "unknown")),
                    "licence": "GPL-3.0 (build-time verification only; not shipped)", "attribution": "ForeverDB contributors"},
        },
    }

    staging = staging or make_staging()
    try:
        (staging / "data").mkdir(parents=True, exist_ok=True)
        (staging / "reports").mkdir(parents=True, exist_ok=True)
        lic_dt = ("-- Data: Forever Drop Tables contributors, https://github.com/valcheffnet/DropTables, CC BY-SA 4.0.\n"
                  "-- Includes Blackthornes Farmer (MIT, (c) 2026 Blackthornes), EG Link (CC BY 4.0, Efficient Games) and\n"
                  "-- Everloot (CC BY-SA 4.0) counts as merged by Drop Tables. Changed by DropSense: group buckets summed,\n"
                  "-- install ids, names, maps, spots, money and skinning removed. Licence: CC BY-SA 4.0 (LICENSES/CC-BY-SA-4.0.txt).\n"
                  f"-- Source revision {dt_src['revision']}, data built {dt_asof}.\n"
                  "-- Layout: [npcId] = {kills, lootable, opened, itemId, corpsesWithItem, itemId, corpsesWithItem, ...}\n")
        lic_egl = ("-- Data from Efficient Games (https://efficient.games), licensed under CC BY 4.0, as adapted by\n"
                   "-- Forever Drop Tables (CC BY-SA 4.0). Changed by DropSense: only quest-class items that the Drop Tables merge\n"
                   "-- leaves out, solo corpses only. Licence of this file: CC BY-SA 4.0. Never summed with Observed.lua.\n"
                   f"-- Source revision {dt_src['revision']} (EG Link builds {egl.meta.get('builds')}).\n"
                   "-- Layout: [npcId] = {kills, lootable, opened, itemId, corpsesWithItem, ...}\n")
        lic_p = ("-- Reviewed purpose records (curation/purposes.json). Original curation by the DropSense authors, CC BY-SA 4.0.\n"
                 "-- Each record was checked at build time against ForeverDB quest objectives; facts only, no copied text.\n")
        write_text(staging / "data" / "Observed.lua", emit_layer("Observed", lic_dt, observed.npcs))
        write_text(staging / "data" / "Alternate.lua", emit_layer("Alternate", lic_egl, alternate.npcs))
        ptab = {}
        for item_id, recs in purposes.items():
            ptab[item_id] = [{"k": r["key"], "l": r["label"], "q": r["quests"], "f": r["factions"],
                              "c": ",".join(r["conditions"]), "r": r["review"], **({"n": r["quantity"]} if "quantity" in r else {})}
                             for r in recs]
        write_text(staging / "data" / "Purposes.lua", emit_table("Purposes", lic_p, ptab))

        files = {}
        for name in ("Observed.lua", "Alternate.lua", "Purposes.lua"):
            p = staging / "data" / name
            files[name] = {"sha256": sha256_file(p), "bytes": p.stat().st_size}
        counts = {"observedNpcs": len(observed.npcs), "observedPairs": sum(len(v[3]) for v in observed.npcs.values()),
                  "alternateNpcs": len(alternate.npcs), "alternatePairs": sum(len(v[3]) for v in alternate.npcs.values()),
                  "allNpcs": len(set(observed.npcs) | set(alternate.npcs)),
                  "purposeItems": len(purposes)}
        man_lua = {"dataVersion": manifest["dataVersion"], "counts": counts,
                   "sources": {k: {kk: vv for kk, vv in v.items() if vv is not None} for k, v in manifest["sources"].items()},
                   "files": {k: v["sha256"] for k, v in files.items()},
                   "excludedItems": {int(row["itemId"]): True for row in exclusions.get("items", [])},
                   "excludedNpcs": {int(row["npcId"]): True for row in exclusions.get("npcs", [])},
                   "layers": {"observed": True, "alternate": True, "reference": False}}
        write_text(staging / "data" / "Manifest.lua", emit_table("Manifest", "-- Dataset manifest (counts, sources, file checksums).\n", man_lua))
        p = staging / "data" / "Manifest.lua"
        files["Manifest.lua"] = {"sha256": sha256_file(p), "bytes": p.stat().st_size}
        manifest["counts"] = counts

        write_text(staging / "reports" / "coverage.md", reports.coverage(manifest, observed, alternate, canon, stats))
        write_text(staging / "reports" / "conflicts.md", reports.conflicts(shared, egl, quest_items))
        write_text(staging / "reports" / "classification.md",
                   reports.classification(purposes, review_rows, observed, alternate, fdb, quest_items))
        write_text(staging / "reports" / "build.md", reports.build_summary(manifest, files, stats))

        if install:
            targets = {f"data/{n}": out / n for n in DATA_FILES}
            targets.update({f"reports/{n}": reports_dir / n for n in REPORT_FILES})
            atomic_replace_dir(staging, targets)
        return {"manifest": manifest, "files": files, "stats": stats, "staging": staging, "canon": canon}
    finally:
        if install:
            shutil.rmtree(staging, ignore_errors=True)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Build DropSense data from pinned inputs")
    ap.add_argument("--lock", type=Path, default=DEFAULT_LOCK)
    ap.add_argument("--inputs", type=Path, default=DEFAULT_INPUTS)
    ap.add_argument("--curation", type=Path, default=DEFAULT_CURATION)
    ap.add_argument("--out", type=Path, default=DEFAULT_ADDON / "Data")
    ap.add_argument("--reports", type=Path, default=DEFAULT_REPORTS)
    ap.add_argument("--offline", action="store_true", help="accepted for clarity; the build never uses the network")
    ap.add_argument("--locked", action="store_true", help="accepted for clarity; inputs are always hash-checked")
    args = ap.parse_args(argv)
    try:
        res = run(args.lock, args.inputs, args.curation, args.out, args.reports)
    except BuildError as exc:
        print(f"build failed: {exc}", file=sys.stderr)
        print("previous generated files were left unchanged", file=sys.stderr)
        return 1
    m = res["manifest"]
    print(f"built data {m['dataVersion']}: {m['counts']}")
    for n, f in sorted(res["files"].items()):
        print(f"  {n:14} {f['bytes']:>9} {f['sha256']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
