"""Adapter for Forever Drop Tables data (CC BY-SA 4.0), schema per data/README.md at the pinned revision.

Two inputs:
  * data/shared.json - the merged database (primary observed layer).
  * data/imports/eglink.json - DT's adaptation of EG Link output (CC BY 4.0 -> CC BY-SA 4.0). Used only
    as an *alternate* observed layer for items that DT's merge deliberately leaves out (quest-class items,
    listed in data/quest-items.json). EG Link counts are already inside shared.json for every other item,
    so they are never added to shared.json numbers.

Only kill loot is read (the "buckets"). Skinning ("skins"), install ids ("from"), kill spots, maps and
names are ignored and never reach the distribution.
"""
from __future__ import annotations

from dataclasses import dataclass, field

from ..common import BuildError, nonneg_int, positive_int

SHARED_TOP = {"mobs", "built", "submissions", "license", "attribution", "imports"}
MOB_KNOWN = {"name", "minLevel", "maxLevel", "maps", "spots", "from", "buckets", "skins"}
BUCKET_KEYS = {"1", "2", "3", "4", "5", "6"}
BUCKET_FIELDS = {"kills", "lootable", "opened", "items", "money"}


@dataclass
class MobCounts:
    npc_id: int
    kills: int = 0
    lootable: int = 0
    opened: int = 0
    items: dict[int, int] = field(default_factory=dict)       # itemId -> corpses it dropped from
    quantity: dict[int, int] = field(default_factory=dict)    # itemId -> total quantity (report only)


@dataclass
class ObservedSet:
    source: str
    built: int | None
    mobs: dict[int, MobCounts]
    errors: list[str]
    meta: dict


def _sum_buckets(npc_id: int, buckets: dict, where: str) -> MobCounts:
    mc = MobCounts(npc_id)
    if not isinstance(buckets, dict):
        raise BuildError(f"{where}.buckets: expected object")
    for bkey, b in buckets.items():
        bw = f"{where}.buckets.{bkey}"
        if bkey not in BUCKET_KEYS:
            raise BuildError(f"{bw}: unknown group-size bucket")
        if not isinstance(b, dict) or not {"kills", "lootable", "opened"} <= set(b):
            raise BuildError(f"{bw}: missing kills/lootable/opened")
        unknown = set(b) - BUCKET_FIELDS
        if unknown:
            raise BuildError(f"{bw}: unknown fields {sorted(unknown)} (schema change?)")
        mc.kills += nonneg_int(b["kills"], f"{bw}.kills")
        mc.lootable += nonneg_int(b["lootable"], f"{bw}.lootable")
        mc.opened += nonneg_int(b["opened"], f"{bw}.opened")
        items = b.get("items", {})
        if not isinstance(items, dict):
            raise BuildError(f"{bw}.items: expected object")
        for iid, rec in items.items():
            iw = f"{bw}.items.{iid}"
            item_id = positive_int(iid, iw)
            if not isinstance(rec, dict) or "drops" not in rec:
                raise BuildError(f"{iw}: missing drops")
            drops = nonneg_int(rec["drops"], f"{iw}.drops")
            mc.items[item_id] = mc.items.get(item_id, 0) + drops
            if "qty" in rec:
                mc.quantity[item_id] = mc.quantity.get(item_id, 0) + nonneg_int(rec["qty"], f"{iw}.qty")
    return mc


def _check_mob(mc: MobCounts, where: str) -> list[str]:
    errs = []
    if mc.lootable > mc.kills:
        errs.append(f"{where}: lootable {mc.lootable} > kills {mc.kills}")
    for item_id, drops in mc.items.items():
        if mc.opened and drops > mc.opened:
            errs.append(f"{where}: item {item_id} drops {drops} > opened {mc.opened}")
    return errs


def parse_shared(data: dict) -> ObservedSet:
    if not isinstance(data, dict) or "mobs" not in data:
        raise BuildError("DT shared.json: missing top-level 'mobs'")
    unknown = set(data) - SHARED_TOP
    if unknown:
        raise BuildError(f"DT shared.json: unknown top-level fields {sorted(unknown)} (schema change?)")
    if data.get("license") != "CC-BY-SA-4.0":
        raise BuildError(f"DT shared.json: licence field is {data.get('license')!r}, expected CC-BY-SA-4.0")
    mobs, errors = {}, []
    for nid, mob in data["mobs"].items():
        where = f"DT.mobs.{nid}"
        npc_id = positive_int(nid, where)
        if not isinstance(mob, dict):
            raise BuildError(f"{where}: expected object")
        unknown = set(mob) - MOB_KNOWN
        if unknown:
            raise BuildError(f"{where}: unknown fields {sorted(unknown)} (schema change?)")
        mc = _sum_buckets(npc_id, mob.get("buckets", {}), where)
        problems = _check_mob(mc, where)
        if problems:
            errors.extend(problems)
            # inconsistent counts: keep the mob but drop the inconsistent items
            mc.items = {i: d for i, d in mc.items.items() if not (mc.opened and d > mc.opened)}
        mobs[npc_id] = mc
    built = data.get("built")
    meta = {
        "built": built if isinstance(built, int) else None,
        "submissions": data.get("submissions"),
        "attribution": data.get("attribution"),
        "imports": [{k: v for k, v in imp.items() if k != "notice"} for imp in data.get("imports", [])],
    }
    return ObservedSet("DT", meta["built"], mobs, errors, meta)


def parse_eglink_import(data: dict) -> ObservedSet:
    """DT's EG Link import: {source, result: {sources: {eglink: {mobs: {...}}}}, ...}."""
    try:
        src = data["source"]
        mobs_in = data["result"]["sources"]["eglink"]["mobs"]
    except (KeyError, TypeError) as exc:
        raise BuildError(f"DT eglink.json: unexpected layout, missing {exc}") from exc
    if src.get("license") != "CC BY 4.0":
        raise BuildError(f"DT eglink.json: source licence {src.get('license')!r}, expected 'CC BY 4.0'")
    mobs, errors = {}, []
    known = {"buckets", "cells", "levels", "maps", "name", "skins"}
    for nid, mob in mobs_in.items():
        where = f"EGL.mobs.{nid}"
        npc_id = positive_int(nid, where)
        unknown = set(mob) - known
        if unknown:
            raise BuildError(f"{where}: unknown fields {sorted(unknown)} (schema change?)")
        mc = _sum_buckets(npc_id, mob.get("buckets", {}), where)
        problems = _check_mob(mc, where)
        if problems:
            errors.extend(problems)
            mc.items = {i: d for i, d in mc.items.items() if not (mc.opened and d > mc.opened)}
        mobs[npc_id] = mc
    meta = {"name": src.get("name"), "url": src.get("url"), "builds": src.get("builds"),
            "licence": src.get("license"), "copyright": src.get("copyright"), "notice": src.get("notice")}
    return ObservedSet("EGL", None, mobs, errors, meta)


def parse_quest_items(data: dict) -> set[int]:
    if not isinstance(data, dict) or not isinstance(data.get("items"), list):
        raise BuildError("DT quest-items.json: expected {'items': [...]}")
    return {positive_int(i, "quest-items.items") for i in data["items"]}
