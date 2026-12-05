"""Shared helpers: paths, hashing, bounded JSON, deterministic and atomic output."""
from __future__ import annotations

import hashlib
import json
import os
import shutil
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TOOLS = ROOT / "tools"
DEFAULT_LOCK = TOOLS / "sources.lock.json"
DEFAULT_INPUTS = ROOT / "inputs"
DEFAULT_CURATION = ROOT / "curation"
DEFAULT_ADDON = ROOT / "addon" / "DropSense"
DEFAULT_REPORTS = ROOT / "docs" / "reports"

MAX_INPUT_BYTES = 64 * 1024 * 1024
MAX_JSON_DEPTH = 32


class BuildError(Exception):
    """A build step failed; message names the source and field path."""


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _check_depth(obj, depth=0, where="$"):
    if depth > MAX_JSON_DEPTH:
        raise BuildError(f"JSON nesting deeper than {MAX_JSON_DEPTH} at {where}")
    if isinstance(obj, dict):
        for k, v in obj.items():
            if isinstance(v, (dict, list)):
                _check_depth(v, depth + 1, f"{where}.{k}")
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            if isinstance(v, (dict, list)):
                _check_depth(v, depth + 1, f"{where}[{i}]")


def load_json(path: Path, max_bytes: int = MAX_INPUT_BYTES):
    path = Path(path)
    size = path.stat().st_size
    if size > max_bytes:
        raise BuildError(f"{path.name}: {size} bytes exceeds limit {max_bytes}")
    with open(path, "r", encoding="utf-8") as fh:
        data = json.load(fh)
    _check_depth(data)
    return data


def dump_json(obj) -> str:
    return json.dumps(obj, indent=2, sort_keys=True, ensure_ascii=False) + "\n"


def write_text(path: Path, text: str) -> None:
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(text)


def atomic_replace_dir(staging: Path, target_files: dict[str, Path]) -> None:
    """Move validated staged files over their targets one by one using os.replace.

    target_files maps a staged relative name to its final path. Every staged file must exist
    before anything is replaced, so a failed build never leaves a half-written snapshot.
    """
    for rel in target_files:
        if not (staging / rel).is_file():
            raise BuildError(f"staged output missing: {rel}")
    for rel, final in target_files.items():
        final.parent.mkdir(parents=True, exist_ok=True)
        tmp = final.with_name(final.name + ".tmp")
        shutil.copyfile(staging / rel, tmp)
        os.replace(tmp, final)


def make_staging() -> Path:
    return Path(tempfile.mkdtemp(prefix="dropsense-build-"))


def positive_int(value, where: str) -> int:
    """Return value as a positive int or raise. Accepts ints and decimal digit strings only."""
    if isinstance(value, bool):
        raise BuildError(f"{where}: boolean is not an id")
    if isinstance(value, int):
        n = value
    elif isinstance(value, str) and value.isdigit() and len(value) <= 10:
        n = int(value)
    else:
        raise BuildError(f"{where}: not a positive integer id: {value!r}")
    if n <= 0 or n > 2_147_483_647:
        raise BuildError(f"{where}: id out of range: {n}")
    return n


def nonneg_int(value, where: str) -> int:
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise BuildError(f"{where}: expected a number, got {value!r}")
    if value < 0 or value != value:
        raise BuildError(f"{where}: negative or NaN count {value!r}")
    if isinstance(value, float):
        if not value.is_integer():
            raise BuildError(f"{where}: non-integer count {value!r}")
        value = int(value)
    return value


def load_lock(path: Path) -> dict:
    lock = load_json(path)
    if lock.get("lockVersion") != 1 or not isinstance(lock.get("sources"), list):
        raise BuildError(f"{path}: unsupported lock format")
    return lock


def enabled_sources(lock: dict) -> list[dict]:
    return [s for s in lock["sources"] if s.get("enabled")]


def verify_inputs(lock: dict, inputs: Path) -> list[str]:
    """Check every pinned file of every enabled source. Returns problems (empty when all good)."""
    problems = []
    for src in enabled_sources(lock):
        for f in src.get("files", []):
            p = inputs / src["key"] / f["path"]
            if not p.is_file():
                problems.append(f"{src['key']}: missing input {f['path']} (run python -m tools.fetch)")
                continue
            actual = sha256_file(p)
            if actual != f["sha256"]:
                problems.append(f"{src['key']}: {f['path']} sha256 {actual} != pinned {f['sha256']}")
    return problems
