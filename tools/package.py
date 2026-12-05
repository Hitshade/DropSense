"""Package the release candidate ZIP: the addon folder only, deterministic, checked.

    python -m tools.package            -> dist/DropSense-<version>.zip and its SHA-256

Refuses to package when tools.verify reports a problem. Entries are sorted and stamped with a fixed time so the
same tree always gives the same ZIP bytes.
"""
from __future__ import annotations

import hashlib
import re
import sys
import zipfile
from pathlib import Path, PurePosixPath

from .common import DEFAULT_ADDON, ROOT
from .verify import check

FIXED_TIME = (2026, 1, 1, 0, 0, 0)
FORBIDDEN = re.compile(r"(^|/)(\.git|\.github|tests?|__pycache__|inputs|tools)(/|$)|\.(py|pyc|json|tmp)$", re.I)
ALLOWED_EXT = {".lua", ".toc", ".tga", ".ttf", ".md", ".txt", ".textile"}


def collect(addon: Path) -> list[Path]:
    files = []
    for p in sorted(addon.rglob("*")):
        if p.is_dir():
            continue
        if p.is_symlink():
            raise SystemExit(f"refusing symlink {p}")
        rel = p.relative_to(addon).as_posix()
        if FORBIDDEN.search(rel) or (p.suffix.lower() not in ALLOWED_EXT and p.name != "LICENSE"):
            raise SystemExit(f"refusing to package {rel}")
        files.append(p)
    return files


def build_zip(addon: Path, dest: Path) -> tuple[Path, str, int]:
    version = re.search(r"^## Version:\s*(\S+)", (addon / f"{addon.name}.toc").read_text(), re.M).group(1)
    dest.mkdir(parents=True, exist_ok=True)
    zpath = dest / f"{addon.name}-{version}.zip"
    tmp = zpath.with_suffix(".zip.tmp")
    files = collect(addon)
    with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for p in files:
            arc = f"{addon.name}/{p.relative_to(addon).as_posix()}"
            info = zipfile.ZipInfo(arc, FIXED_TIME)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            z.writestr(info, p.read_bytes())
    # self-check: no traversal, single top folder, nothing outside the allow list
    with zipfile.ZipFile(tmp) as z:
        names = z.namelist()
        for n in names:
            pp = PurePosixPath(n)
            if pp.is_absolute() or ".." in pp.parts or pp.parts[0] != addon.name or "\\" in n:
                raise SystemExit(f"bad archive path {n}")
        if z.testzip() is not None:
            raise SystemExit("zip self-test failed")
    tmp.replace(zpath)
    digest = hashlib.sha256(zpath.read_bytes()).hexdigest()
    (dest / (zpath.name + ".sha256")).write_text(f"{digest}  {zpath.name}\n")
    return zpath, digest, len(names)


def main(argv=None) -> int:
    problems = check()
    if problems:
        for p in problems:
            print("FAIL", p)
        return 1
    zpath, digest, n = build_zip(DEFAULT_ADDON, ROOT / "dist")
    print(f"{zpath} ({n} files, {zpath.stat().st_size} bytes)\nSHA-256 {digest}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
