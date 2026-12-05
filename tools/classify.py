"""Verify curated purposes against source edges and build the purpose table plus review statistics.

Curated facts override generic labels but never drop evidence. A record is rejected (build error) when the
cited quest no longer requires the item, is not repeatable, or no longer rewards the cited faction.
"""
from __future__ import annotations

from .adapters.foreverdb import DARKMOON_SORT, ForeverDB
from .common import BuildError, positive_int

KEYS = {"wishlist", "darkmoon", "reputation", "rare_recipe", "collectible", "forever_special",
        "consumable_material", "profession", "quest", "market", "gear", "vendor"}
LABELS = {"DMF_TURNIN", "REP_TURNIN", "CLOTH_TURNIN"}
CONDITIONS = {"quest_required", "repeatable", "event", "faction", "bind", "unknown"}
REVIEWS = {"verified-public", "source-edge"}


def verify_purposes(doc: dict, fdb: ForeverDB, source_ids: set[str]) -> tuple[dict[int, list[dict]], list[dict]]:
    if doc.get("schema") != 1 or not isinstance(doc.get("records"), list):
        raise BuildError("curation/purposes.json: unsupported schema")
    out: dict[int, list[dict]] = {}
    review_rows = []
    for idx, r in enumerate(doc["records"]):
        where = f"purposes.records[{idx}]"
        item_id = positive_int(r.get("itemId"), f"{where}.itemId")
        key, label = r.get("key"), r.get("label")
        if key not in KEYS:
            raise BuildError(f"{where}: unknown key {key!r}")
        if label not in LABELS:
            raise BuildError(f"{where}: unknown label {label!r}")
        if r.get("review") not in REVIEWS:
            raise BuildError(f"{where}: unknown review status {r.get('review')!r}")
        for c in r.get("conditions", []):
            if c not in CONDITIONS:
                raise BuildError(f"{where}: unknown condition {c!r}")
        for s in r.get("sourceRefs", []):
            if s not in source_ids:
                raise BuildError(f"{where}: sourceRef {s!r} not in curation/sources.json")
        quests = [positive_int(q, f"{where}.quests") for q in r.get("quests", [])]
        factions = [positive_int(f, f"{where}.factions") for f in r.get("factions", [])]
        if not quests:
            raise BuildError(f"{where}: a purpose needs at least one supporting quest edge")
        for q in quests:
            t = fdb.turn_in(q)
            if t is None or item_id not in t.item_ids:
                raise BuildError(f"{where}: FDB quest {q} does not require item {item_id}")
            if "repeatable" in r.get("conditions", []) and not t.repeatable:
                raise BuildError(f"{where}: FDB quest {q} is not repeatable")
            if key == "darkmoon" and t.zone_or_sort != DARKMOON_SORT:
                raise BuildError(f"{where}: FDB quest {q} is not a Darkmoon Faire quest")
            if key == "reputation":
                rewarded = {fa for fa, v in t.reputation if v > 0}
                if not rewarded & set(factions):
                    raise BuildError(f"{where}: FDB quest {q} rewards none of factions {factions}")
        name = fdb.item_name(item_id)
        if r.get("sourceName") and name and r["sourceName"] != name:
            raise BuildError(f"{where}: sourceName {r['sourceName']!r} != FDB name {name!r} (ID/variant mismatch?)")
        rec = {"key": key, "label": label, "quests": sorted(quests), "factions": sorted(factions),
               "conditions": sorted(r.get("conditions", [])), "review": r["review"]}
        if r.get("quantity") is not None:
            if r["review"] != "verified-public":
                raise BuildError(f"{where}: quantity needs a verified-public review")
            rec["quantity"] = positive_int(r["quantity"], f"{where}.quantity")
        out.setdefault(item_id, []).append(rec)
        review_rows.append({"itemId": item_id, "name": r.get("sourceName"), "key": key, "label": label,
                            "review": r["review"], "confidence": r.get("confidence"), "quests": quests})
    for item_id in out:
        out[item_id].sort(key=lambda x: (x["key"], x["label"]))
    return out, review_rows
