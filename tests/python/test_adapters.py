"""Adapters and normalisation on synthetic fixtures (no real inputs needed)."""
import pytest

from tools.adapters import droptables, luadata, pfquest
from tools.common import BuildError, nonneg_int, positive_int
from tools.normalize import CLASSIC_MIN_BPS, Layer, build_classic, build_layers, chance, sample_band


def shared(mobs, licence="CC-BY-SA-4.0"):
    return {"license": licence, "built": 1764892800, "mobs": mobs}


def mob(buckets):
    return {"name": "x", "buckets": buckets}


def bucket(kills, lootable, opened, items=None):
    return {"kills": kills, "lootable": lootable, "opened": opened,
            "items": {str(k): v for k, v in (items or {}).items()}}


def eglink(mobs, licence="CC BY 4.0"):
    return {"source": {"license": licence, "name": "EG Link"}, "result": {"sources": {"eglink": {"mobs": mobs}}}}


def test_chance_uses_corpses_with_item_not_quantity():
    # 100 windows, 12 corpses with the item, quantity 15: chance is 12 %, not 15 %.
    d = droptables.parse_shared(shared({"7": mob({"1": bucket(100, 100, 100, {5: {"drops": 12, "qty": 15}})})}))
    mc = d.mobs[7]
    assert mc.items[5] == 12 and mc.quantity[5] == 15
    assert chance(mc.kills, mc.lootable, mc.opened, mc.items[5]) == pytest.approx(0.12)


def test_tiny_chance_is_not_rounded_to_zero():
    p = chance(100000, 100000, 100000, 1)
    assert p == pytest.approx(0.00001) and p > 0


def test_unknown_is_not_zero():
    assert chance(0, 0, 0, 0) is None
    assert chance(10, 10, 10, 0) is None


def test_group_buckets_are_summed_before_dividing():
    d = droptables.parse_shared(shared({"9": mob({"1": bucket(10, 10, 10, {5: {"drops": 1}}),
                                                  "5": bucket(30, 30, 30, {5: {"drops": 9}})})}))
    mc = d.mobs[9]
    assert (mc.kills, mc.opened, mc.items[5]) == (40, 40, 10)


def test_sample_bands():
    assert sample_band(9) == "low" and sample_band(10) == "limited" and sample_band(50) == "established"


@pytest.mark.parametrize("bad", [
    {"license": "CC-BY-SA-4.0", "mobs": {"x": mob({})}},                                  # non-numeric id
    {"license": "CC-BY-SA-4.0", "mobs": {"0": mob({})}},                                  # zero id
    {"license": "CC-BY-SA-4.0", "mobs": {"1": mob({"9": bucket(1, 1, 1)})}},              # unknown bucket
    {"license": "CC-BY-SA-4.0", "mobs": {"1": mob({"1": {"kills": 1}})}},                 # missing fields
    {"license": "CC-BY-SA-4.0", "mobs": {"1": mob({"1": bucket(-1, 0, 0)})}},             # negative count
    {"license": "CC-BY-SA-4.0", "mobs": {"1": mob({"1": bucket(1, 1, 1, {5: {}})})}},     # item missing drops
    {"license": "CC-BY-SA-4.0", "mobs": {"1": {"brandNewField": 1}}},                     # schema change
    {"license": "MIT", "mobs": {}},                                                        # licence changed
    {"mobs": {}},                                                                          # licence missing
])
def test_malformed_shared_is_rejected(bad):
    with pytest.raises(BuildError):
        droptables.parse_shared(bad)


def test_inconsistent_items_are_dropped_and_reported():
    d = droptables.parse_shared(shared({"1": mob({"1": bucket(10, 10, 5, {5: {"drops": 9}, 6: {"drops": 2}})})}))
    assert 5 not in d.mobs[1].items and d.mobs[1].items[6] == 2
    assert d.errors


def test_id_validation():
    assert positive_int("42", "t") == 42
    for bad in [True, "4.2", "-1", "", 0, 2**31, "1e3", None]:
        with pytest.raises(BuildError):
            positive_int(bad, "t")
    with pytest.raises(BuildError):
        nonneg_int(1.5, "t")
    with pytest.raises(BuildError):
        nonneg_int(float("nan"), "t")


def test_eglink_licence_checked():
    with pytest.raises(BuildError):
        droptables.parse_eglink_import(eglink({}, licence="All rights reserved"))


def test_alternate_only_carries_quest_class_items_and_never_sums_with_observed():
    dt = droptables.parse_shared(shared({"1": mob({"1": bucket(100, 100, 100, {5: {"drops": 10}})})}))
    egl = droptables.parse_eglink_import(eglink({
        "1": mob({"1": bucket(50, 50, 50, {5: {"drops": 40}, 6: {"drops": 5}, 7: {"drops": 3}})}),
    }))
    observed, alternate, canon, stats = build_layers(dt, egl, quest_items={5, 6}, exclusions={})
    assert observed.npcs[1] == (100, 100, 100, [(5, 10)])       # observed untouched by EGL counts
    assert alternate.npcs[1] == (50, 50, 50, [(6, 5)])          # 5 shadowed by DT, 7 not quest-class
    assert stats["egl_pairs_shadowed"] == 1
    egl_rows = [c for c in canon if c["source"] == "EGL"]
    assert egl_rows and all("solo-corpses-only" in c["biasFlags"] for c in egl_rows)


def test_exclusions_apply():
    dt = droptables.parse_shared(shared({"1": mob({"1": bucket(10, 10, 10, {5: {"drops": 1}, 6: {"drops": 1}})}),
                                         "2": mob({"1": bucket(10, 10, 10, {5: {"drops": 1}})})}))
    egl = droptables.parse_eglink_import(eglink({}))
    observed, _, _, _ = build_layers(dt, egl, set(), {"items": [{"itemId": 6}], "npcs": [{"npcId": 2}]})
    assert observed.npcs == {1: (10, 10, 10, [(5, 1)])}


def test_classic_layer_is_separate_and_floored():
    observed = Layer("observed", "DT", {1: (10, 10, 10, [(5, 1)])})
    alternate = Layer("alternate", "EGL", {})
    pfq = {1: {5: 50.0, 6: 2.0, 7: 0.05}, 3: {8: 0.1}}
    classic, canon, stats = build_classic(pfq, observed, alternate, {})
    assert classic[1] == [(6, 200)]                 # 5 already observed on Forever; 7 below the floor
    assert classic[3] == [(8, CLASSIC_MIN_BPS)]
    assert stats["pfq_shadowed"] == 1 and stats["pfq_below_min"] == 1


def test_luadata_parser_never_executes_code(tmp_path):
    assert luadata.parse_value('{[1]={["U"]={[2]=5.5}}, x="a\\"b"}') == {1: {"U": {2: 5.5}}, "x": 'a"b'}
    for evil in ['os.execute("rm -rf /")', '{[1]=function() end}', '{x=a..b}', '{[1]=1} ; os.exit()']:
        with pytest.raises(luadata.LuaDataError):
            luadata.parse_value(evil)


def test_pfquest_adapter(tmp_path):
    p = tmp_path / "items.lua"
    p.write_text('pfDB["items"]["data"] = {\n[5]={["U"]={[1]=12.5,[2]=0}},\n[6]={["V"]={[3]=0}},\n}\n')
    assert pfquest.parse_items(p) == {1: {5: 12.5}}       # 0 means unknown, never a 0 % row
    p.write_text('pfDB["items"]["data"] = {[5]={["U"]={[1]=150}}}\n')
    with pytest.raises(BuildError):
        pfquest.parse_items(p)
    p.write_text('return {}\n')
    with pytest.raises(BuildError):
        pfquest.parse_items(p)
