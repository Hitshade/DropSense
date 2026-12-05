"""Purpose verification and Lua emission."""
import subprocess
import shutil

import pytest

from tools.adapters.foreverdb import DARKMOON_SORT, ForeverDB
from tools.classify import verify_purposes
from tools.common import BuildError
from tools.emit_lua import emit_layer, emit_pairs, emit_table, lua_string, lua_value
from tools.validate import validate_disjoint, validate_layer
from tools.normalize import Layer


def qx(items, zone, flags=1, rep=None):
    row = [None] * 15
    row[9], row[10], row[12], row[14] = items, zone, flags, rep
    return row


@pytest.fixture
def fdb():
    return ForeverDB({
        "item": {100: ["Shiny Feather"], 200: ["Reward Trinket"], 300: ["Pelt"]},
        "quest": {1: ["Feathers for the Faire"], 2: ["One time"], 3: ["Pelts for the Camp"]},
        "qx": {1: qx([100], DARKMOON_SORT), 2: qx([300], 40, flags=0), 3: qx([300], 40, rep=[529, 25])},
        "qg": {1: ["Someone"]},
        "meta": {"build": 1},
    })


def doc(**rec):
    base = {"itemId": 100, "key": "darkmoon", "label": "DMF_TURNIN", "quests": [1], "conditions": ["repeatable"],
            "review": "source-edge", "sourceRefs": ["FDB"]}
    base.update(rec)
    return {"schema": 1, "records": [base]}


def test_verified_purpose_passes(fdb):
    out, rows = verify_purposes(doc(sourceName="Shiny Feather"), fdb, {"FDB"})
    assert out[100][0]["key"] == "darkmoon" and rows[0]["quests"] == [1]


def test_reward_is_not_a_requirement(fdb):
    # quest 1 does not *require* item 200; a reward or unrelated item must be rejected
    with pytest.raises(BuildError, match="does not require"):
        verify_purposes(doc(itemId=200), fdb, {"FDB"})


@pytest.mark.parametrize("change,msg", [
    ({"itemId": 300, "quests": [2], "key": "reputation", "label": "REP_TURNIN", "factions": [529]}, "not repeatable"),
    ({"itemId": 300, "quests": [3], "conditions": []}, "not a Darkmoon"),
    ({"itemId": 300, "quests": [3], "key": "reputation", "label": "REP_TURNIN", "factions": [576], "conditions": []}, "rewards none"),
    ({"sourceName": "Wrong Name"}, "sourceName"),
    ({"quantity": 5}, "verified-public"),
    ({"sourceRefs": ["NOPE"]}, "sourceRef"),
    ({"key": "made_up"}, "unknown key"),
    ({"quests": []}, "at least one"),
    ({"quests": [99]}, "does not require"),
])
def test_bad_purposes_rejected(fdb, change, msg):
    with pytest.raises(BuildError, match=msg):
        verify_purposes(doc(**change), fdb, {"FDB"})


def test_quantity_with_public_review(fdb):
    out, _ = verify_purposes(doc(quantity=5, review="verified-public"), fdb, {"FDB"})
    assert out[100][0]["quantity"] == 5


def test_lua_string_escapes():
    assert lua_string('a"b\\c\n') == '"a\\"b\\\\c\\n"'
    assert lua_string("\x00]]") == '"\\000]]"'
    assert lua_string("é") == '"\\195\\169"'


def test_lua_value_rejects_unsafe():
    with pytest.raises(ValueError):
        lua_value(float("inf"))
    with pytest.raises(TypeError):
        lua_value({True: 1})
    assert lua_value({"end": 1, "ok": 2, 3: "x"}) == '{[3]="x",["end"]=1,ok=2}'


def test_emission_is_stable_and_sorted():
    a = emit_layer("X", "-- c\n", {2: (5, 5, 5, [(9, 1), (3, 2)]), 1: (1, 1, 1, [(4, 1)])})
    b = emit_layer("X", "-- c\n", {1: (1, 1, 1, [(4, 1)]), 2: (5, 5, 5, [(3, 2), (9, 1)])})
    assert a == b and a.index("[1]=") < a.index("[2]=") and "[2]={5,5,5,3,2,9,1}" in a
    assert emit_pairs("Y", "", {1: [(5, 10), (2, 3)]}).count("[1]={2,3,5,10}") == 1


@pytest.mark.skipif(not shutil.which("luac5.1"), reason="luac5.1 not installed")
def test_emitted_lua_compiles(tmp_path):
    p = tmp_path / "t.lua"
    p.write_text(emit_table("T", "-- c\n", {1: [{"k": "darkmoon", "l": 'quote " and \\ and \n'}], "x": True}))
    subprocess.run(["luac5.1", "-p", str(p)], check=True)


def test_validators():
    with pytest.raises(BuildError):
        validate_layer(Layer("observed", "DT", {1: (10, 10, 5, [(2, 6)])}))       # drops > opened
    with pytest.raises(BuildError):
        validate_layer(Layer("observed", "DT", {1: (10, 10, 5, [(2, 1), (2, 1)])}))  # duplicate
    with pytest.raises(BuildError):
        validate_disjoint(Layer("observed", "DT", {1: (1, 1, 1, [(2, 1)])}),
                          Layer("alternate", "EGL", {1: (1, 1, 1, [(2, 1)])}))
