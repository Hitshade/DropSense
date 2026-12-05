"""Restricted parser for generated Lua *data* files (ForeverDB slices).

Never executes Lua. Accepts only the line grammar the generator emits:
  -- comment
  ForeverDB = ForeverDB or {}
  local D = ForeverDB
  D.<name> = D.<name> or {}
  D.meta = { ...table constructor... }
  ;(function() local t = D.<name>
  t[<int or "string">]=<table constructor or literal>
  end)()
Table constructors may contain numbers, strings, true/false/nil, nested tables,
[int]= / ["str"]= / name= keys. Anything else raises LuaDataError.
"""
from __future__ import annotations

import re
from pathlib import Path

_NAME = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")
_NUM = re.compile(r"-?(?:\d+\.?\d*(?:[eE][-+]?\d+)?|\.\d+(?:[eE][-+]?\d+)?)")
MAX_DEPTH = 24
MAX_LINE = 4 * 1024 * 1024


class LuaDataError(ValueError):
    pass


class _P:
    __slots__ = ("s", "i", "where")

    def __init__(self, s: str, where: str):
        self.s, self.i, self.where = s, 0, where

    def err(self, msg):
        raise LuaDataError(f"{self.where}: {msg} at column {self.i}")

    def ws(self):
        s, i = self.s, self.i
        while i < len(s) and s[i] in " \t\r\n":
            i += 1
        self.i = i

    def value(self, depth=0):
        self.ws()
        if self.i >= len(self.s):
            self.err("unexpected end")
        c = self.s[self.i]
        if c == "{":
            return self.table(depth + 1)
        if c in "\"'":
            return self.string()
        m = _NUM.match(self.s, self.i)
        if m:
            self.i = m.end()
            t = m.group(0)
            return int(t) if re.fullmatch(r"-?\d+", t) else float(t)
        m = _NAME.match(self.s, self.i)
        if m:
            word = m.group(0)
            if word in ("true", "false", "nil"):
                self.i = m.end()
                return {"true": True, "false": False, "nil": None}[word]
        self.err(f"unsupported token {self.s[self.i:self.i+12]!r}")

    def string(self):
        q = self.s[self.i]
        self.i += 1
        out = []
        s = self.s
        while True:
            if self.i >= len(s):
                self.err("unterminated string")
            c = s[self.i]
            if c == q:
                self.i += 1
                return "".join(out)
            if c == "\n":
                self.err("newline in string")
            if c == "\\":
                self.i += 1
                e = s[self.i] if self.i < len(s) else ""
                simple = {"n": "\n", "t": "\t", "r": "\r", "\\": "\\", '"': '"', "'": "'", "a": "\a", "b": "\b", "f": "\f", "v": "\v"}
                if e in simple:
                    out.append(simple[e]); self.i += 1
                elif e.isdigit():
                    j = self.i
                    while j < len(s) and j < self.i + 3 and s[j].isdigit():
                        j += 1
                    code = int(s[self.i:j])
                    if code > 255:
                        self.err("bad decimal escape")
                    out.append(chr(code)); self.i = j
                else:
                    self.err(f"unsupported escape \\{e}")
            else:
                out.append(c); self.i += 1

    def table(self, depth):
        if depth > MAX_DEPTH:
            self.err("table nesting too deep")
        self.i += 1  # {
        arr, hsh, n = [], {}, 0
        while True:
            self.ws()
            if self.i >= len(self.s):
                self.err("unterminated table")
            c = self.s[self.i]
            if c == "}":
                self.i += 1
                break
            if c == "[":
                self.i += 1
                key = self.value(depth)
                self.ws()
                if self.s[self.i:self.i+1] != "]":
                    self.err("expected ]")
                self.i += 1; self.ws()
                if self.s[self.i:self.i+1] != "=":
                    self.err("expected =")
                self.i += 1
                hsh[key] = self.value(depth)
            else:
                m = _NAME.match(self.s, self.i)
                if m and m.group(0) not in ("true", "false", "nil"):
                    j = m.end()
                    k = j
                    while k < len(self.s) and self.s[k] in " \t":
                        k += 1
                    if self.s[k:k+1] == "=" and self.s[k:k+2] != "==":
                        self.i = k + 1
                        hsh[m.group(0)] = self.value(depth)
                    else:
                        self.err("bare name is not data")
                else:
                    n += 1
                    arr.append(self.value(depth))
            self.ws()
            if self.s[self.i:self.i+1] in (",", ";"):
                self.i += 1
        if hsh and arr:
            for idx, v in enumerate(arr, 1):
                hsh.setdefault(idx, v)
            return hsh
        if hsh:
            # pure integer keys 1..n become a list with None holes preserved as dict
            return hsh
        return arr


def parse_value(text: str, where: str = "<lua>"):
    p = _P(text, where)
    v = p.value()
    p.ws()
    if p.i != len(text):
        p.err("trailing characters")
    return v


_TABLE_OPEN = re.compile(r"^D\.([A-Za-z_][A-Za-z0-9_]*) = D\.\1 or \{\}$")
_BLOCK_OPEN = re.compile(r"^;\(function\(\) local t = D\.([A-Za-z_][A-Za-z0-9_]*)$")
_ENTRY = re.compile(r"^t\[(-?\d+|\"[^\"\\]*\")\]=(.*)$")
_META = re.compile(r"^D\.meta = (\{.*\})$")
_ALLOWED = {
    "ForeverDB = ForeverDB or {}", "local D = ForeverDB", "end)()",
    "ForeverDBFull = ForeverDBFull or {}", "local D = ForeverDBFull",
}


def read_tables(paths: list[Path], wanted: set[str]) -> dict[str, dict]:
    """Stream generated files and return {table: {key: value}} for the wanted tables (+ 'meta')."""
    out: dict[str, dict] = {name: {} for name in wanted}
    for path in paths:
        current = None
        with open(path, "r", encoding="utf-8") as fh:
            for lineno, raw in enumerate(fh, 1):
                if len(raw) > MAX_LINE:
                    raise LuaDataError(f"{path.name}:{lineno}: line too long")
                line = raw.rstrip("\n")
                where = f"{path.name}:{lineno}"
                if not line or line.startswith("--") or line in _ALLOWED:
                    if line == "end)()":
                        current = None
                    continue
                m = _ENTRY.match(line)
                if m:
                    if current is None:
                        raise LuaDataError(f"{where}: entry outside a table block")
                    if current in wanted:
                        k = m.group(1)
                        key = int(k) if not k.startswith('"') else k[1:-1]
                        out[current][key] = parse_value(m.group(2), where)
                    continue
                m = _BLOCK_OPEN.match(line)
                if m:
                    current = m.group(1)
                    continue
                if _TABLE_OPEN.match(line):
                    continue
                m = _META.match(line)
                if m:
                    if "meta" in wanted:
                        out["meta"] = parse_value(m.group(1), where)
                    continue
                raise LuaDataError(f"{where}: unrecognised line {line[:60]!r}")
    return out
