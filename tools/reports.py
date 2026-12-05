"""Markdown reports written by the build (deterministic: no wall-clock times)."""
from __future__ import annotations

from collections import Counter, defaultdict

from .normalize import sample_band


def _table(rows, headers):
    out = ["| " + " | ".join(headers) + " |", "|" + "|".join("---" for _ in headers) + "|"]
    for r in rows:
        out.append("| " + " | ".join(str(x) for x in r) + " |")
    return "\n".join(out) + "\n"


def coverage(manifest, observed, alternate, classic, canon, stats):
    bands = Counter(c["sampleBand"] for c in canon)
    by_layer = Counter(c["layer"] for c in canon)
    tiny = sum(1 for c in canon if c["tiny"])
    unknown = sum(1 for c in canon if c["chance"] is None)
    npcs_any = set(observed.npcs) | set(alternate.npcs) | set(classic)
    mob_bands = Counter(sample_band(v[2]) for v in observed.npcs.values())
    s = ["# Coverage report\n",
         f"Built from DT `{manifest['sources']['DT']['revision'][:12]}` (data built {manifest['sources']['DT']['dataAsOf']}) "
         f"and EG Link via DT, plus Classic estimates from pfQuest `{manifest['sources']['PFQ']['revision'][:12]}` (VMaNGOS). Kill loot only; skinning, pickpocket, gathering, fishing and containers are not in 1.0.\n",
         "Coverage is partial by nature: these are the NPCs that players reported. Absence means *unknown*, never *does not drop*.\n",
         "## Layers\n",
         _table([["observed (DT shared.json)", len(observed.npcs), by_layer["observed"]],
                 ["alternate (EG Link via DT, quest-class items only)", len(alternate.npcs), by_layer["alternate"]],
                 ["classic estimate (pfQuest/VMaNGOS, pairs without Forever observations, >=0.1 %)", len(classic), by_layer["classic"]],
                 ["any layer", len(npcs_any), len(canon)]], ["Layer", "NPCs", "NPC-item pairs"]),
         "## Sample size of item pairs (opened corpses)\n",
         _table([["low (<10)", bands["low"]], ["limited (10-49)", bands["limited"]], ["established (>=50)", bands["established"]], ["Classic estimate (no sample)", bands["estimate"]]], ["Band", "Pairs"]),
         "## Observed NPCs by looted-corpse sample\n",
         _table([[k, mob_bands[k]] for k in ("low", "limited", "established")], ["Band", "NPCs"]),
         "## Quality checks\n",
         _table([["pairs with unknown probability (no denominator)", unknown],
                 ["pairs below 0.01 % (flagged tiny, not rounded to 0)", tiny],
                 ["DT mobs without opened corpses (skipped, no chance)", stats["dt_no_opened"]],
                 ["DT mobs with kills but no item drops", stats["dt_no_items"]],
                 ["EG Link quest-class pairs considered", stats["egl_pairs_considered"]],
                 ["EG Link pairs shadowed by DT (not added)", stats["egl_pairs_shadowed"]],
                 ["pairs removed by curation/exclusions.json", stats["excluded_pairs"]],
                 ["DT records with inconsistent counts (items dropped)", stats.get("dt_errors", 0)],
                 ["Classic pairs below 0.1 % (world drops, not shipped)", stats.get("pfq_below_min", 0)],
                 ["Classic pairs already observed on Forever (Forever wins, not shipped)", stats.get("pfq_shadowed", 0)],
                 ["NPCs known only from Classic estimates", stats.get("pfq_new_npcs", 0)],
                 ["rulesets", "WoW Forever live (observed; DT includes a small Forever-beta import, see DATA_AUDIT) and Classic 1.12 (estimates, labelled)"],
                 ["methods", "kill only"]], ["Check", "Value"]),
         "## Competitor comparison\n",
         "Not performed with numbers: MobValue and Tnny's Mob Loot publish no licensed data files and their listing "
         "figures are marketing claims, so no overlap metric is reported.\n"]
    return "\n".join(s)


def conflicts(dt_set, egl_set, quest_items):
    """DT already includes EG Link; differences are reported for information only and never merged."""
    rows = []
    for npc_id, mc in egl_set.mobs.items():
        d = dt_set.mobs.get(npc_id)
        if not d or d.opened <= 0 or mc.opened <= 0:
            continue
        for item_id, drops in mc.items.items():
            if item_id in quest_items or item_id not in d.items:
                continue
            p_dt = d.lootable / d.kills * d.items[item_id] / d.opened if d.kills else None
            p_eg = mc.lootable / mc.kills * drops / mc.opened if mc.kills else None
            if p_dt is None or p_eg is None or min(d.opened, mc.opened) < 50:
                continue
            if abs(p_dt - p_eg) >= 0.10:
                rows.append((npc_id, item_id, f"{p_dt*100:.1f}%", d.opened, f"{p_eg*100:.1f}%", mc.opened))
    rows.sort()
    s = ["# Conflicts report\n",
         "DT's `shared.json` already contains the EG Link and Everloot counts, so the two are never summed or averaged. "
         "The shipped observed chance always comes from DT. This report lists pairs where EG Link's own solo "
         "counts differ from DT's merged figure by 10 percentage points or more, with at least 50 opened corpses on both "
         "sides. Differences are expected (group kills, merge caps, outlier removal) and are informational.\n",
         f"Pairs listed: {len(rows)}\n"]
    if rows:
        s.append(_table(rows[:200], ["NPC", "Item", "DT chance", "DT opened", "EG Link solo chance", "EGL opened"]))
    return "\n".join(s)


def classification(purposes, review_rows, observed, alternate, classic, fdb, quest_items):
    item_npcs = defaultdict(list)
    for layer in (observed, alternate):
        for npc_id, (_, _, _, items) in layer.npcs.items():
            for item_id, _ in items:
                item_npcs[item_id].append(npc_id)
    for npc_id, items in classic.items():
        for item_id, _ in items:
            item_npcs[item_id].append(npc_id)
    cats = Counter()
    for recs in purposes.values():
        for r in recs:
            cats[r["key"]] += 1
    in_data = [i for i in purposes if i in item_npcs]
    by_class = Counter()
    uncategorized = []
    class_names = {0: "Consumable", 1: "Container", 2: "Weapon", 4: "Armor", 7: "Trade Goods", 9: "Recipe",
                   12: "Quest", 15: "Miscellaneous"}
    for item_id, npcs in item_npcs.items():
        c, sc = fdb.item_class(item_id)
        by_class[class_names.get(c, "unknown in FDB" if c is None else f"class {c}")] += 1
        if item_id not in purposes:
            uncategorized.append((len(npcs), item_id, fdb.item_name(item_id) or "?", c, sorted(npcs)[:5]))
    uncategorized.sort(key=lambda r: (-r[0], r[1]))
    pending = [r for r in review_rows if r["review"] != "verified-public"]
    s = ["# Classification report\n",
         "Purposes come from two places: reviewed curation records (shipped in `Data/Purposes.lua`) and the game "
         "client's own item class at runtime (Trade Goods, Recipe, pets, mounts, quest items, gear). The client "
         "rule needs no shipped item metadata. The class column below uses ForeverDB item classes for this report only.\n",
         "## Curated records by category\n",
         _table(sorted(cats.items()), ["Category", "Records"]),
         f"Curated items that appear in shipped drop data: {len(in_data)} of {len(purposes)}.\n",
         f"Records pending human review (status `source-edge`): {len(pending)}; verified against a public page: "
         f"{len(review_rows) - len(pending)}.\n",
         "## Items in drop data by ForeverDB item class (runtime label source)\n",
         _table(sorted(by_class.items(), key=lambda x: -x[1]), ["Class", "Distinct items"]),
         "Items whose class is `unknown in FDB` still get a runtime label from the client when it reports one; otherwise they stay unlabelled (unknown), which hides them from the compact tooltip unless wishlisted or priced.\n",
         "## Pending review\n",
         _table([(r["itemId"], r["name"], r["key"], r["label"], ",".join(map(str, r["quests"]))) for r in pending],
                ["Item", "Name", "Category", "Label", "Quests"]),
         "## Top 100 items without a curated purpose, by number of NPCs that drop them\n",
         "Representative NPC ids are the five lowest ids in the shipped data. This is a review queue, not an importance ranking.\n",
         _table([(n, i, name, "?" if c is None else c, " ".join(map(str, npcs))) for n, i, name, c, npcs in uncategorized[:100]],
                ["NPCs", "Item", "Name (FDB)", "Class", "Example NPCs"])]
    return "\n".join(s)


def build_summary(manifest, files, stats):
    rows = [(name, info["bytes"], info["sha256"]) for name, info in sorted(files.items())]
    return "\n".join(["# Build report\n",
                      f"DropSense data version `{manifest['dataVersion']}`. Outputs are deterministic: the same pinned inputs give the same bytes (checked by `python -m tools.verify`).\n",
                      _table(rows, ["File", "Bytes", "SHA-256"]),
                      "## Inputs\n",
                      _table([(k, v["revision"], v["dataAsOf"], v["licence"]) for k, v in sorted(manifest["sources"].items())],
                             ["Source", "Revision", "Data as of", "Licence"])])
