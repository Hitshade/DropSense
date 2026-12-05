"""Validation of normalized layers and purposes before anything is written."""
from __future__ import annotations

from .common import BuildError
from .normalize import Layer

MAX_ID = 2_147_483_647


def validate_layer(layer: Layer) -> None:
    for npc_id, (k, l, o, items) in layer.npcs.items():
        w = f"{layer.source}.npc {npc_id}"
        if not (0 < npc_id <= MAX_ID):
            raise BuildError(f"{w}: bad npc id")
        if k <= 0 or o <= 0 or l < 0 or l > k:
            raise BuildError(f"{w}: inconsistent counts kills={k} lootable={l} opened={o}")
        seen = set()
        for item_id, d in items:
            if not (0 < item_id <= MAX_ID):
                raise BuildError(f"{w}: bad item id {item_id}")
            if item_id in seen:
                raise BuildError(f"{w}: duplicate item {item_id}")
            seen.add(item_id)
            if d <= 0 or d > o:
                raise BuildError(f"{w}: item {item_id} drops {d} outside 1..opened({o})")


def validate_disjoint(a: Layer, b: Layer) -> None:
    """The alternate layer must never repeat an observed pair (no double counting)."""
    for npc_id, (_, _, _, items) in b.npcs.items():
        if npc_id in a.npcs:
            have = {i for i, _ in a.npcs[npc_id][3]}
            dup = have & {i for i, _ in items}
            if dup:
                raise BuildError(f"npc {npc_id}: items {sorted(dup)} present in both {a.source} and {b.source}")


def validate_purposes(purposes: dict) -> None:
    for item_id, recs in purposes.items():
        if not (0 < item_id <= MAX_ID):
            raise BuildError(f"purpose item id {item_id} invalid")
        keys = [(r["key"], r["label"]) for r in recs]
        if len(keys) != len(set(keys)):
            raise BuildError(f"purpose item {item_id}: duplicate key/label")


def validate_classic(classic: dict, observed: Layer, alternate: Layer) -> None:
    for npc_id, items in classic.items():
        if not (0 < npc_id <= MAX_ID):
            raise BuildError(f"classic npc id {npc_id} invalid")
        have = set()
        for layer in (observed, alternate):
            if npc_id in layer.npcs:
                have |= {i for i, _ in layer.npcs[npc_id][3]}
        seen = set()
        for item_id, bps in items:
            if item_id in seen or item_id in have:
                raise BuildError(f"classic npc {npc_id}: item {item_id} duplicated or already observed")
            seen.add(item_id)
            if not (0 < bps <= 10000):
                raise BuildError(f"classic npc {npc_id}: item {item_id} bps {bps} out of range")
