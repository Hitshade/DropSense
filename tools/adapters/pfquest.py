"""Adapter for pfQuest's vanilla item database (db/items.lua), a Lua data file generated from the VMaNGOS
world database. pfQuest is MIT licensed; VMaNGOS is GPL-2.0-or-later. Read with the restricted parser only.

Layout at the pinned revision:
  pfDB["items"]["data"] = { [itemId] = { ["U"] = { [npcId] = percent, ... }, ["O"] = objects, ["V"] = vendors,
                                         ["R"] = reference loot }, ... }
Only "U" (creature loot) is used. Percentages are server loot-table chances (Classic 1.12), not Forever
observations; 0 means "rate unknown" and is never shown as 0 %.
"""
from __future__ import annotations

from pathlib import Path

from ..common import BuildError, positive_int
from .luadata import parse_value

HEAD = 'pfDB["items"]["data"] = '
KNOWN = {"U", "O", "V", "R", "I"}


def parse_items(path: Path) -> dict[int, dict[int, float]]:
    """Returns npcId -> {itemId: percent} for creature loot with a positive rate."""
    text = Path(path).read_text(encoding="utf-8")
    if not text.startswith(HEAD):
        raise BuildError("pfQuest items.lua: unexpected first line (schema change?)")
    data = parse_value(text[len(HEAD):].strip(), "pfQuest items.lua")
    if not isinstance(data, dict):
        raise BuildError("pfQuest items.lua: expected a table keyed by item id")
    out: dict[int, dict[int, float]] = {}
    for iid, rec in data.items():
        item_id = positive_int(iid, "pfQuest.items key")
        if isinstance(rec, list) and not rec:
            continue
        if not isinstance(rec, dict):
            raise BuildError(f"pfQuest.items[{item_id}]: expected table")
        unknown = set(rec) - KNOWN
        if unknown:
            raise BuildError(f"pfQuest.items[{item_id}]: unknown keys {sorted(unknown)}")
        units = rec.get("U")
        if not units:
            continue
        if not isinstance(units, dict):
            raise BuildError(f"pfQuest.items[{item_id}].U: expected table")
        for nid, pct in units.items():
            npc_id = positive_int(nid, f"pfQuest.items[{item_id}].U key")
            if not isinstance(pct, (int, float)) or isinstance(pct, bool) or pct < 0 or pct > 100:
                raise BuildError(f"pfQuest.items[{item_id}].U[{npc_id}]: bad chance {pct!r}")
            if pct > 0:
                out.setdefault(npc_id, {})[item_id] = float(pct)
    return out
