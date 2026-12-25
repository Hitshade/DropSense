"""End-to-end build on the real pinned inputs: reproducibility, fixtures, stale-hash and atomic-output guards.

Skipped when inputs/ has not been fetched (python -m tools.fetch)."""
import json
import shutil

import pytest

from tools import build
from tools.common import DEFAULT_CURATION, DEFAULT_INPUTS, DEFAULT_LOCK, BuildError, load_json, verify_inputs, load_lock

pytestmark = pytest.mark.skipif(bool(verify_inputs(load_lock(DEFAULT_LOCK), DEFAULT_INPUTS)),
                                reason="pinned inputs not fetched")


@pytest.fixture(scope="module")
def built(tmp_path_factory):
    out = tmp_path_factory.mktemp("out")
    res = build.run(DEFAULT_LOCK, DEFAULT_INPUTS, DEFAULT_CURATION, out / "data", out / "reports")
    return res, out


def test_build_is_reproducible(built, tmp_path):
    res, out = built
    again = build.run(DEFAULT_LOCK, DEFAULT_INPUTS, DEFAULT_CURATION, tmp_path / "data", tmp_path / "reports")
    assert {k: v["sha256"] for k, v in res["files"].items()} == {k: v["sha256"] for k, v in again["files"].items()}
    for name in build.REPORT_FILES:
        assert (out / "reports" / name).read_bytes() == (tmp_path / "reports" / name).read_bytes()


def test_manifest_checksums_match_files(built):
    res, out = built
    from tools.common import sha256_file
    for name in ("Observed.lua", "Alternate.lua", "Purposes.lua"):
        assert sha256_file(out / "data" / name) == res["files"][name]["sha256"]
        assert res["files"][name]["sha256"] in (out / "data" / "Manifest.lua").read_text()


def test_reviewed_fixtures_reproduce(built):
    res, _ = built
    canon = {(c["npcId"], c["itemId"], c["layer"]): c for c in res["canon"]}
    for fx in load_json(DEFAULT_CURATION / "reviewed_fixtures.json")["fixtures"]:
        c = canon[(fx["npcId"], fx["itemId"], fx["layer"])]
        assert c["source"] == fx["source"]
        for k, v in fx["expect"].items():
            assert c[k] == v, (fx["npcName"], k)


def test_quest_objectives_from_pinned_foreverdb_continuation(built):
    from tools.adapters.foreverdb import ForeverDB

    source = next(source for source in load_lock(DEFAULT_LOCK)["sources"] if source["key"] == "FDB")
    first_files = [entry for entry in source["files"] if entry["path"] != "ForeverDB/ForeverDB_4.lua"]
    assert ForeverDB.load(DEFAULT_INPUTS / "FDB", first_files).turn_in(7894) is None

    res, out = built
    assert res["manifest"]["counts"]["purposeItems"] == 51
    assert "[4363]" in (out / "data" / "Purposes.lua").read_text()


def test_no_zero_chance_rows(built):
    res, _ = built
    for c in res["canon"]:
        assert c["chance"] is None or c["chance"] > 0


def test_licence_gate_blocks_non_distributable(tmp_path):
    lock = json.loads(DEFAULT_LOCK.read_text())
    for s in lock["sources"]:
        if s["key"] == "DT":
            s["distribute"] = False
    p = tmp_path / "lock.json"
    p.write_text(json.dumps(lock))
    with pytest.raises(BuildError, match="distributable"):
        build.run(p, DEFAULT_INPUTS, DEFAULT_CURATION, tmp_path / "d", tmp_path / "r")


def test_stale_input_hash_fails_and_keeps_previous_output(built, tmp_path):
    res, out = built
    lock = json.loads(DEFAULT_LOCK.read_text())
    lock["sources"][0]["files"][0]["sha256"] = "0" * 64
    p = tmp_path / "lock.json"
    p.write_text(json.dumps(lock))
    data = tmp_path / "data"
    shutil.copytree(out / "data", data)
    before = {f.name: f.read_bytes() for f in data.iterdir()}
    with pytest.raises(BuildError, match="verification failed"):
        build.run(p, DEFAULT_INPUTS, DEFAULT_CURATION, data, tmp_path / "r")
    assert {f.name: f.read_bytes() for f in data.iterdir()} == before


def test_bad_curation_fails_and_keeps_previous_output(built, tmp_path):
    res, out = built
    cur = tmp_path / "curation"
    shutil.copytree(DEFAULT_CURATION, cur)
    doc = json.loads((cur / "purposes.json").read_text())
    doc["records"][0]["quests"] = [1]
    (cur / "purposes.json").write_text(json.dumps(doc))
    data = tmp_path / "data"
    shutil.copytree(out / "data", data)
    before = {f.name: f.read_bytes() for f in data.iterdir()}
    with pytest.raises(BuildError):
        build.run(DEFAULT_LOCK, DEFAULT_INPUTS, cur, data, tmp_path / "r")
    assert {f.name: f.read_bytes() for f in data.iterdir()} == before


def test_shipped_data_matches_a_fresh_build(built):
    res, out = built
    from tools.common import DEFAULT_ADDON
    for name in build.DATA_FILES:
        assert (DEFAULT_ADDON / "Data" / name).read_bytes() == (out / "data" / name).read_bytes(), name


def test_only_forever_loot_is_shipped(built):
    res, _ = built
    from tools.common import DEFAULT_ADDON
    from tools.package import collect
    assert {row["layer"] for row in res["canon"]} == {"observed", "alternate"}
    assert "PFQ" not in res["manifest"]["sources"]
    assert not {"Classic.lua", "pfQuest-MIT.txt"} & {p.name for p in collect(DEFAULT_ADDON)}
