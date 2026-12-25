"""Adapter for ForeverDB generated Lua data. Read with the restricted parser, never executed.

Fields used (README table list at the pinned revision):
  item[id]  = {name, quality, ..., class (5th), subclass (6th), ...}   (report/curation evidence only)
  quest[id] = {title, level, minLevel}
  qg[id]    = {"c<npc>" | "o<object>", ...}   quest givers
  qx[id]    = QuestieDB detail array: 10 item objectives, 11 zoneOrSort, 13 specialFlags (bit 1 = repeatable),
              15 reputation rewards {faction, value, ...}
Item objectives are *required* items; quest rewards (rew/qrw) are deliberately not read, so a reward is
never mistaken for a requirement.
"""
from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

from ..common import BuildError
from .luadata import read_tables

DARKMOON_SORT = -364


@dataclass(frozen=True)
class TurnIn:
    quest_id: int
    title: str
    item_ids: tuple[int, ...]
    repeatable: bool
    zone_or_sort: int | None
    reputation: tuple[tuple[int, int], ...]
    givers: tuple[str, ...]


def _get(arr, idx):
    if isinstance(arr, list):
        return arr[idx - 1] if len(arr) >= idx else None
    if isinstance(arr, dict):
        return arr.get(idx)
    return None


class ForeverDB:
    def __init__(self, tables: dict):
        for need in ("item", "quest", "qx", "qg", "meta"):
            if need not in tables or not tables[need]:
                raise BuildError(f"FDB: table {need!r} missing or empty (schema change?)")
        self.items = tables["item"]
        self.quests = tables["quest"]
        self.qx = tables["qx"]
        self.qg = tables["qg"]
        self.meta = tables["meta"]
        self._by_item: dict[int, list[TurnIn]] | None = None

    @classmethod
    def load(cls, root: Path, pinned_files: list[dict]) -> "ForeverDB":
        """Read only generated Lua files named in the verified source lock, in lock order."""
        files = [root / entry["path"] for entry in pinned_files if entry["path"].endswith(".lua")]
        return cls(read_tables(files, {"item", "quest", "qx", "qg", "meta"}))

    def item_name(self, item_id: int) -> str | None:
        rec = self.items.get(item_id)
        return rec[0] if isinstance(rec, list) and rec and isinstance(rec[0], str) else None

    def item_class(self, item_id: int) -> tuple[int | None, int | None]:
        rec = self.items.get(item_id)
        c, s = _get(rec, 5), _get(rec, 6)
        return (c if isinstance(c, int) else None, s if isinstance(s, int) else None)

    def items_named(self, name: str) -> list[int]:
        return sorted(i for i, rec in self.items.items() if isinstance(rec, list) and rec and rec[0] == name)

    def turn_in(self, quest_id: int) -> TurnIn | None:
        x = self.qx.get(quest_id)
        if x is None:
            return None
        items = _get(x, 10)
        if not isinstance(items, list) or not items:
            return None
        flags = _get(x, 13)
        rep = _get(x, 15)
        reps = []
        if isinstance(rep, list):
            if len(rep) % 2:
                raise BuildError(f"FDB.qx.{quest_id}[15]: odd reputation list")
            reps = [(int(rep[i]), int(rep[i + 1])) for i in range(0, len(rep), 2)]
        title = _get(self.quests.get(quest_id), 1)
        zs = _get(x, 11)
        givers = self.qg.get(quest_id) or []
        return TurnIn(quest_id, title if isinstance(title, str) else "", tuple(int(i) for i in items if isinstance(i, int)),
                      bool(isinstance(flags, int) and flags & 1), zs if isinstance(zs, int) else None,
                      tuple(reps), tuple(g for g in givers if isinstance(g, str)))

    def turn_ins_by_item(self) -> dict[int, list[TurnIn]]:
        if self._by_item is None:
            out: dict[int, list[TurnIn]] = {}
            for qid in sorted(self.qx):
                t = self.turn_in(qid)
                if not t:
                    continue
                for iid in t.item_ids:
                    out.setdefault(iid, []).append(t)
            self._by_item = out
        return self._by_item
