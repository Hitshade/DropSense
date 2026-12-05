"""Release checks that need no game client.

    python -m tools.verify

1. every TOC entry exists and every shipped .lua file is listed in the TOC (Libs included)
2. luac5.1 -p compiles every shipped Lua file
3. addon files (not Libs) write no globals (SETGLOBAL) outside an allowlist
4. Data/Manifest.lua checksums match the data files
5. a fresh build from the pinned inputs reproduces the shipped data byte for byte
6. TOC version agrees with Constants.lua
"""
from __future__ import annotations

import re
import shutil
import subprocess
import sys
from pathlib import Path

from .common import DEFAULT_ADDON, DEFAULT_CURATION, DEFAULT_INPUTS, DEFAULT_LOCK, sha256_file

GLOBAL_ALLOW = set()  # the addon reaches globals only through _G[...] for SavedVariables and slash commands


def toc_files(addon: Path) -> list[str]:
    toc = addon / f"{addon.name}.toc"
    return [l.strip().replace("\\", "/") for l in toc.read_text(encoding="utf-8").splitlines()
            if l.strip() and not l.startswith("#")]


def check(addon: Path = DEFAULT_ADDON, rebuild: bool = True) -> list[str]:
    problems: list[str] = []
    files = toc_files(addon)
    for f in files:
        if not (addon / f).is_file():
            problems.append(f"TOC lists missing file {f}")
    listed = set(files)
    for p in sorted(addon.rglob("*.lua")):
        rel = p.relative_to(addon).as_posix()
        if rel not in listed:
            problems.append(f"Lua file not in TOC: {rel}")
    luac = shutil.which("luac5.1") or shutil.which("luac")
    if not luac:
        problems.append("luac5.1 not found; cannot syntax-check")
    else:
        for f in files:
            r = subprocess.run([luac, "-p", str(addon / f)], capture_output=True, text=True)
            if r.returncode:
                problems.append(f"luac: {r.stderr.strip()}")
            if not f.startswith("Libs/"):
                r = subprocess.run([luac, "-l", "-p", str(addon / f)], capture_output=True, text=True)
                for m in re.finditer(r"SETGLOBAL\s+\S+\s+\S+\s*;\s*(\S+)", r.stdout):
                    if m.group(1) not in GLOBAL_ALLOW:
                        problems.append(f"{f}: writes global {m.group(1)}")
    manifest = (addon / "Data" / "Manifest.lua").read_text(encoding="utf-8")
    for name in ("Observed.lua", "Alternate.lua", "Classic.lua", "Purposes.lua"):
        if sha256_file(addon / "Data" / name) not in manifest:
            problems.append(f"Manifest checksum mismatch for Data/{name}")
    toc_ver = re.search(r"^## Version:\s*(\S+)", (addon / f"{addon.name}.toc").read_text(), re.M)
    const_ver = re.search(r'version\s*=\s*"([^"]+)"', (addon / "Constants.lua").read_text())
    if not toc_ver or not const_ver or toc_ver.group(1) != const_ver.group(1):
        problems.append("TOC and Constants.lua versions differ")
    if rebuild:
        from .build import DATA_FILES, run
        import tempfile
        with tempfile.TemporaryDirectory() as tmp:
            t = Path(tmp)
            run(DEFAULT_LOCK, DEFAULT_INPUTS, DEFAULT_CURATION, t / "data", t / "reports")
            for n in DATA_FILES:
                if (t / "data" / n).read_bytes() != (addon / "Data" / n).read_bytes():
                    problems.append(f"Data/{n} is not reproduced by a fresh build")
    return problems


def main(argv=None) -> int:
    problems = check(rebuild="--no-rebuild" not in (argv or sys.argv[1:]))
    for p in problems:
        print("FAIL", p)
    print("verify: OK" if not problems else f"verify: {len(problems)} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
