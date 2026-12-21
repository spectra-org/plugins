"""Merges plugin example configs into a copy of a Spectra config.toml.

    python3 try-config.py <base config.toml> <out config.toml> <plugin dir>...

Each plugin dir's example.toml (@src@: that dir) is merged into the base:
tables deep-merged, arrays of tables ([[bar.custom]]) appended, and its
bar.entries inserted before the base's "clock" (or at the end). Without a
base [bar] entries list, Spectra's default bar is used as the base list.
The base file is only read.
"""

import json
import re
import sys
import tomllib

# Spectra's default bar (crates/core/src/model/bar.rs, Bar::default), used when the base
# config names no entries.
DEFAULT_ENTRIES = ["workspaces", "spacer", "tray", "clock", "audio", "modes"]


def merge(base, add, path=""):
    for k, v in add.items():
        key = f"{path}.{k}" if path else k
        if key == "bar.entries":
            continue
        if k not in base:
            base[k] = v
        elif isinstance(base[k], dict) and isinstance(v, dict):
            merge(base[k], v, key)
        elif isinstance(base[k], list) and isinstance(v, list):
            base[k] = base[k] + v
        else:
            base[k] = v


def bare(k):
    return k if re.fullmatch(r"[A-Za-z0-9_-]+", k) else json.dumps(k)


def value(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(v)
    if isinstance(v, str):
        return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list):
        return "[" + ", ".join(value(x) for x in v) + "]"
    if isinstance(v, dict):
        return "{ " + ", ".join(f"{bare(k)} = {value(x)}" for k, x in v.items()) + " }"
    raise SystemExit(f"try-config: can't write {type(v).__name__} values")


def is_table_array(v):
    return isinstance(v, list) and v and all(isinstance(x, dict) for x in v)


def emit(t, path, out):
    plain = {k: v for k, v in t.items() if not isinstance(v, dict) and not is_table_array(v)}
    if path and (plain or not t):
        out.append(f"\n[{'.'.join(bare(p) for p in path)}]")
    for k, v in plain.items():
        out.append(f"{bare(k)} = {value(v)}")
    for k, v in t.items():
        if isinstance(v, dict):
            emit(v, path + [k], out)
        elif is_table_array(v):
            for item in v:
                out.append(f"\n[[{'.'.join(bare(p) for p in path + [k])}]]")
                sub = []
                emit(item, [], sub)
                out.extend(sub)


def main():
    base_file, out_file, *dirs = sys.argv[1:]
    try:
        with open(base_file, "rb") as f:
            cfg = tomllib.load(f)
    except FileNotFoundError:
        cfg = {}
    bar = cfg.setdefault("bar", {})
    entries = list(bar.get("entries", DEFAULT_ENTRIES))
    new = []
    for d in dirs:
        with open(f"{d}/example.toml", encoding="utf-8") as f:
            add = tomllib.loads(f.read().replace("@src@", d))
        new += [e for e in add.get("bar", {}).get("entries", []) if e not in entries + new]
        merge(cfg, add)
    at = entries.index("clock") if "clock" in entries else len(entries)
    bar["entries"] = entries[:at] + new + entries[at:]
    out = []
    emit(cfg, [], out)
    with open(out_file, "w", encoding="utf-8") as f:
        f.write("\n".join(out).lstrip("\n") + "\n")
    tomllib.loads(open(out_file, encoding="utf-8").read())


if __name__ == "__main__":
    main()
