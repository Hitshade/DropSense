import json

import pytest

from tools.common import BuildError
from tools.personal_loot import build_report, main, validate_snapshot


def submission(contributor="a", opened=10, hits=2, build=100, npc=200):
    return {"contributor": contributor, "snapshot": {
        "schema": 1, "method": "solo_opened_corpse", "build": build, "npc": npc,
        "opened": opened, "items": {"300": hits},
    }}


def test_cumulative_snapshot_is_replaced_and_retries_do_not_add_counts():
    old = submission()
    new = submission(opened=15, hits=5)
    other = submission("b", opened=20, hits=3)
    report = build_report([new, other, old, new])
    assert report["mobs"] == [{"build": 100, "npc": 200, "opened": 35, "contributors": 2, "items": {"300": 8}}]
    assert report == build_report([other, old, new])


def test_builds_stay_separate_and_report_does_not_include_contributor_keys():
    report = build_report([submission("review-key", build=101), submission("review-key")])
    assert [m["build"] for m in report["mobs"]] == [100, 101]
    assert "review-key" not in json.dumps(report)


@pytest.mark.parametrize("new", [submission(hits=3), submission(opened=11, hits=4), submission(opened=11, hits=1)])
def test_impossible_or_conflicting_updates_fail_closed(new):
    with pytest.raises(BuildError, match="conflicting cumulative"):
        build_report([submission(), new])


@pytest.mark.parametrize("key,value", [("opened", True), ("opened", 0), ("items", {"300": 11}),
                                        ("items", {"0300": 2}), ("method", "per_kill"), ("player", "ignored")])
def test_invalid_export_is_rejected(key, value):
    snapshot = submission()["snapshot"]
    snapshot[key] = value
    with pytest.raises(BuildError):
        validate_snapshot(snapshot)


def test_cli_rejects_duplicate_json_keys(tmp_path, capsys):
    path = tmp_path / "input.json"
    path.write_text('[{"contributor":"a","contributor":"b"}]', encoding="utf-8")
    assert main([str(path)]) == 1
    assert "duplicate JSON key" in capsys.readouterr().err
