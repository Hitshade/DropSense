"""Validate reviewed recorder exports and build a separate opened-corpse evidence report."""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

from .common import BuildError, dump_json, positive_int

MAX_COUNT = 1_000_000
METHOD = "solo_opened_corpse"
FIELDS = {"schema", "method", "build", "npc", "opened", "items"}
CONTRIBUTOR = re.compile(r"[a-z0-9][a-z0-9-]{0,63}\Z")


def _unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise BuildError(f"duplicate JSON key: {key!r}")
        result[key] = value
    return result


def _integer(value, max_value, where):
    if type(value) is not int or not 1 <= value <= max_value:
        raise BuildError(f"{where}: expected integer from 1 to {max_value}")
    return value


def validate_snapshot(raw):
    if (not isinstance(raw, dict) or set(raw) != FIELDS or
            type(raw["schema"]) is not int or raw["schema"] != 1 or raw["method"] != METHOD):
        raise BuildError("expected an unmodified DropSense schema 1 solo opened-corpse export")
    build = _integer(raw["build"], 2_147_483_647, "build")
    npc = _integer(raw["npc"], 2_147_483_647, "npc")
    opened = _integer(raw["opened"], MAX_COUNT, "opened")
    if not isinstance(raw["items"], dict) or len(raw["items"]) > 128:
        raise BuildError("items: expected a mapping of at most 128 item IDs")
    items = {}
    for key, hits in raw["items"].items():
        item = positive_int(key, "item ID")
        if str(item) != key:
            raise BuildError(f"item ID {key!r} is not canonical")
        items[item] = _integer(hits, opened, f"item {item} hits")
    return build, npc, opened, items


def _validate_growth(previous, current):
    old_opened, old_items = previous
    new_opened, new_items = current
    new_windows = new_opened - old_opened
    for item in old_items.keys() | new_items.keys():
        extra = new_items.get(item, 0) - old_items.get(item, 0)
        if not 0 <= extra <= new_windows:
            raise BuildError(f"conflicting cumulative snapshots: item {item} grew by {extra} in {new_windows} new windows")


def build_report(rows):
    """Pool the latest reviewed snapshot per contributor, client build and NPC."""
    if not isinstance(rows, list):
        raise BuildError("expected a JSON array of reviewed submissions")
    histories = defaultdict(list)
    for row in rows:
        if not isinstance(row, dict) or set(row) != {"contributor", "snapshot"}:
            raise BuildError("each submission needs a reviewer-assigned contributor key and its snapshot")
        contributor = row["contributor"]
        if not isinstance(contributor, str) or not CONTRIBUTOR.fullmatch(contributor):
            raise BuildError("contributor: use a reviewer-assigned lowercase alphanumeric key with optional hyphens")
        build, npc, opened, items = validate_snapshot(row["snapshot"])
        histories[contributor, build, npc].append((opened, items))

    totals = {}
    for (_, build, npc), history in sorted(histories.items()):
        history.sort(key=lambda sample: sample[0])
        for previous, current in zip(history, history[1:]):
            _validate_growth(previous, current)
        opened, items = history[-1]
        total = totals.setdefault((build, npc), {"opened": 0, "contributors": 0, "items": {}})
        total["opened"] += opened
        total["contributors"] += 1
        for item, count in items.items():
            counts = total["items"]
            counts[item] = counts.get(item, 0) + count

    return {
        "schema": 1,
        "method": METHOD,
        "mobs": [
            {"build": build, "npc": npc, "opened": total["opened"], "contributors": total["contributors"],
             "items": {str(item): hits for item, hits in sorted(total["items"].items())}}
            for (build, npc), total in sorted(totals.items())
        ],
    }


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("reviewed", type=Path, help="reviewed submission snapshots as a JSON array")
    args = ap.parse_args(argv)
    try:
        with args.reviewed.open("rb") as f:
            blob = f.read(8_000_001)
        if len(blob) > 8_000_000:
            raise BuildError("review input exceeds 8 MB")
        rows = json.loads(blob, object_pairs_hook=_unique_object)
        print(dump_json(build_report(rows)), end="")
    except (OSError, ValueError, RecursionError, BuildError) as exc:
        print(f"loot intake: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
