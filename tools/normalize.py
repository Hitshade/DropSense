"""Turn adapter output into canonical evidence (reports/tests) and compact per-NPC layers (emission).

Canonical record (internal, see handoff 3.2):
  npcId, itemId, method, ruleset, variant, build, source, layer, snapshot, kills, lootable, opened,
  drops, quantitySum, reporterCount, chanceBps, chance, tiny, sampleBand, conditional, asOf, biasFlags, provenance

Chance follows the documented DT formula: lootable / kills * drops / opened (per looted corpse share times
corpses with loot). It is a probability of the item appearing, never a stack count per kill.
Absent items are unknown, not zero, and never emitted.
"""
from __future__ import annotations

from dataclasses import dataclass

from .adapters.droptables import ObservedSet

TINY_BPS = 1  # below 0.01 %


def chance(kills: int, lootable: int, opened: int, drops: int) -> float | None:
    if kills <= 0 or opened <= 0 or drops <= 0:
        return None
    return (lootable / kills) * (drops / opened)


def sample_band(opened: int, low: int = 10, established: int = 50) -> str:
    if opened < low:
        return "low"
    if opened < established:
        return "limited"
    return "established"


@dataclass
class Layer:
    """Compact layer for emission: npcId -> (kills, lootable, opened, [(itemId, drops), ...])."""
    key: str           # "observed" | "alternate"
    source: str        # "DT" | "EGL"
    npcs: dict[int, tuple[int, int, int, list[tuple[int, int]]]]


def build_layers(dt: ObservedSet, egl: ObservedSet, quest_items: set[int], exclusions: dict) -> tuple[Layer, Layer, list[dict], dict]:
    ex_items = {int(e["itemId"]) for e in exclusions.get("items", [])}
    ex_npcs = {int(e["npcId"]) for e in exclusions.get("npcs", [])}
    stats = {"dt_mobs_in": len(dt.mobs), "egl_mobs_in": len(egl.mobs), "dt_no_opened": 0, "dt_no_items": 0,
             "egl_pairs_considered": 0, "egl_pairs_shadowed": 0, "excluded_pairs": 0}
    observed: dict[int, tuple] = {}
    canon: list[dict] = []
    for npc_id in sorted(dt.mobs):
        mc = dt.mobs[npc_id]
        if npc_id in ex_npcs:
            continue
        if mc.kills <= 0 or mc.opened <= 0:
            stats["dt_no_opened"] += 1
            continue
        items = []
        for item_id in sorted(mc.items):
            d = mc.items[item_id]
            if d <= 0:
                continue  # zero is not evidence of anything; never shown as 0 %
            if item_id in ex_items:
                stats["excluded_pairs"] += 1
                continue
            items.append((item_id, d))
            canon.append(_canon(npc_id, item_id, "DT", "observed", mc.kills, mc.lootable, mc.opened, d, mc.quantity.get(item_id)))
        if not items:
            stats["dt_no_items"] += 1
            continue
        observed[npc_id] = (mc.kills, mc.lootable, mc.opened, items)
    alternate: dict[int, tuple] = {}
    for npc_id in sorted(egl.mobs):
        mc = egl.mobs[npc_id]
        if npc_id in ex_npcs or mc.kills <= 0 or mc.opened <= 0:
            continue
        items = []
        for item_id in sorted(mc.items):
            d = mc.items[item_id]
            if d <= 0 or item_id not in quest_items or item_id in ex_items:
                continue
            stats["egl_pairs_considered"] += 1
            # DT's merge leaves quest-class items out; if DT ever has the pair, DT wins and EGL is not added.
            if npc_id in observed and any(i == item_id for i, _ in observed[npc_id][3]):
                stats["egl_pairs_shadowed"] += 1
                continue
            items.append((item_id, d))
            c = _canon(npc_id, item_id, "EGL", "alternate", mc.kills, mc.lootable, mc.opened, d, mc.quantity.get(item_id))
            c["biasFlags"].append("solo-corpses-only")
            c["conditional"] = "quest-class item: may require the quest"
            canon.append(c)
        if items:
            alternate[npc_id] = (mc.kills, mc.lootable, mc.opened, items)
    return Layer("observed", "DT", observed), Layer("alternate", "EGL", alternate), canon, stats


def _canon(npc_id, item_id, source, layer, kills, lootable, opened, drops, qty):
    p = chance(kills, lootable, opened, drops)
    bps = None if p is None else round(p * 10000)
    return {
        "npcId": npc_id, "itemId": item_id, "method": "kill", "ruleset": "forever-live", "variant": None, "build": None,
        "source": source, "layer": layer, "kills": kills, "lootable": lootable, "opened": opened, "drops": drops,
        "quantitySum": qty, "reporterCount": None, "chance": p, "chanceBps": bps,
        "tiny": p is not None and p * 10000 < TINY_BPS, "sampleBand": sample_band(opened),
        "conditional": "unknown", "biasFlags": [], "provenance": [source],
    }


CLASSIC_MIN_BPS = 10  # 0.1 %: below this, Classic loot rows are world drops that say nothing about the NPC


def build_classic(pfq: dict[int, dict[int, float]], observed: Layer, alternate: Layer, exclusions: dict) -> tuple[dict, list[dict], dict]:
    """npcId -> [(itemId, bps)] for Classic estimates of pairs that have no Forever observation.

    Estimates are kept separate and never merged into observed numbers."""
    ex_items = {int(e["itemId"]) for e in exclusions.get("items", [])}
    ex_npcs = {int(e["npcId"]) for e in exclusions.get("npcs", [])}
    out: dict[int, list[tuple[int, int]]] = {}
    canon = []
    stats = {"pfq_npcs_in": len(pfq), "pfq_pairs_in": sum(len(v) for v in pfq.values()), "pfq_below_min": 0,
             "pfq_shadowed": 0, "pfq_new_npcs": 0}
    for npc_id in sorted(pfq):
        if npc_id in ex_npcs:
            continue
        have = set()
        for layer in (observed, alternate):
            if npc_id in layer.npcs:
                have |= {i for i, _ in layer.npcs[npc_id][3]}
        items = []
        for item_id in sorted(pfq[npc_id]):
            bps = int(round(pfq[npc_id][item_id] * 100))
            if bps < CLASSIC_MIN_BPS:
                stats["pfq_below_min"] += 1
                continue
            if item_id in have:
                stats["pfq_shadowed"] += 1
                continue
            if item_id in ex_items:
                continue
            items.append((item_id, min(bps, 10000)))
            canon.append({"npcId": npc_id, "itemId": item_id, "method": "kill", "ruleset": "classic-1.12", "variant": None,
                          "build": None, "source": "PFQ", "layer": "classic", "kills": None, "lootable": None, "opened": None,
                          "drops": None, "quantitySum": None, "reporterCount": None, "chance": bps / 10000, "chanceBps": bps,
                          "tiny": False, "sampleBand": "estimate", "conditional": "unknown", "biasFlags": ["classic-server-table"],
                          "provenance": ["PFQ", "VMaNGOS"]})
        if items:
            out[npc_id] = items
            if npc_id not in observed.npcs and npc_id not in alternate.npcs:
                stats["pfq_new_npcs"] += 1
    return out, canon, stats
