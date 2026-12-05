"""Download the pinned raw inputs named in sources.lock.json.

    python -m tools.fetch --lock tools/sources.lock.json --output inputs
    python -m tools.fetch --refresh            # propose new pins; never edits the lock

Only HTTPS from an explicit host allowlist, with timeouts, bounded retries, a size cap and
SHA-256 verification. Files are written to <output>/<source key>/<path> via a temp file and
os.replace, so a failed download never removes the last good copy. Nothing fetched is executed.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path, PurePosixPath

from .common import (DEFAULT_INPUTS, DEFAULT_LOCK, MAX_INPUT_BYTES, BuildError, dump_json,
                     load_lock, sha256_bytes, write_text)

ALLOWED_HOSTS = {"raw.githubusercontent.com"}
TIMEOUT = 60
RETRIES = 3


def raw_url(repo: str, revision: str, path: str) -> str:
    return f"https://raw.githubusercontent.com/{repo}/{revision}/{path}"


def safe_rel(path: str) -> PurePosixPath:
    p = PurePosixPath(path)
    if p.is_absolute() or ".." in p.parts or not p.parts or any(part.startswith("~") for part in p.parts):
        raise BuildError(f"unsafe input path {path!r}")
    return p


def download(url: str, max_bytes: int = MAX_INPUT_BYTES) -> bytes:
    parts = urllib.parse.urlsplit(url)
    if parts.scheme != "https" or parts.hostname not in ALLOWED_HOSTS:
        raise BuildError(f"refusing non-allowlisted URL {url}")
    last = None
    for attempt in range(1, RETRIES + 1):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "dropsense-build/1"})
            with urllib.request.urlopen(req, timeout=TIMEOUT) as resp:
                data = resp.read(max_bytes + 1)
            if len(data) > max_bytes:
                raise BuildError(f"{url}: larger than {max_bytes} bytes")
            return data
        except urllib.error.HTTPError as exc:
            last = exc
            if exc.code == 429:
                wait = int(exc.headers.get("Retry-After", "5") or 5)
                time.sleep(min(wait, 60))
                continue
            if exc.code >= 500 or exc.code in (404, 403):
                break
        except (urllib.error.URLError, TimeoutError) as exc:
            last = exc
            time.sleep(2 * attempt)
    raise BuildError(f"download failed for {url}: {last}")


def fetch(lock: dict, output: Path) -> list[str]:
    log = []
    for src in lock["sources"]:
        if not src.get("enabled"):
            log.append(f"skip {src['key']}: disabled ({src.get('disabledReason', 'no reason given')})")
            continue
        for f in src.get("files", []):
            rel = safe_rel(f["path"])
            dest = output / src["key"] / Path(*rel.parts)
            if dest.is_file():
                from .common import sha256_file
                if sha256_file(dest) == f["sha256"]:
                    log.append(f"ok   {src['key']}/{rel} (cached)")
                    continue
            data = download(raw_url(src["repo"], src["revision"], str(rel)))
            digest = sha256_bytes(data)
            if digest != f["sha256"]:
                raise BuildError(f"{src['key']}/{rel}: sha256 {digest} != pinned {f['sha256']}; "
                                 "upstream changed at a pinned revision? Not written.")
            dest.parent.mkdir(parents=True, exist_ok=True)
            tmp = dest.with_name(dest.name + ".part")
            tmp.write_bytes(data)
            os.replace(tmp, dest)
            log.append(f"get  {src['key']}/{rel} {len(data)} bytes")
    return log


def propose_refresh(lock: dict, branch: str = "HEAD") -> dict:
    """Resolve each enabled source's branch head with git ls-remote, download the files at that
    commit and return a proposed lock. The caller writes it next to the real lock for review."""
    proposed = json.loads(json.dumps(lock))
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    for src in proposed["sources"]:
        if not src.get("enabled"):
            continue
        out = subprocess.run(["git", "ls-remote", f"https://github.com/{src['repo']}", branch],
                             capture_output=True, text=True, timeout=TIMEOUT, check=True).stdout.split()
        if not out:
            raise BuildError(f"{src['key']}: cannot resolve {branch}")
        src["revision"] = out[0]
        src["retrievedAt"] = now
        for f in src.get("files", []):
            data = download(raw_url(src["repo"], src["revision"], str(safe_rel(f["path"]))))
            f["sha256"] = sha256_bytes(data)
            f["bytes"] = len(data)
    return proposed


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--lock", type=Path, default=DEFAULT_LOCK)
    ap.add_argument("--output", type=Path, default=DEFAULT_INPUTS)
    ap.add_argument("--refresh", action="store_true", help="write <lock>.proposed.json; the lock is not changed")
    args = ap.parse_args(argv)
    lock = load_lock(args.lock)
    try:
        if args.refresh:
            proposed = propose_refresh(lock)
            target = args.lock.with_suffix(".proposed.json")
            write_text(target, dump_json(proposed))
            print(f"proposed pins written to {target}; review, then copy over the lock and rebuild")
            return 0
        for line in fetch(lock, args.output):
            print(line)
    except BuildError as exc:
        print(f"fetch failed: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
