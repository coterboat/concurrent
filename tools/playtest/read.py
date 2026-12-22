#!/usr/bin/env python3
"""One page from a playtest sitting: python3 tools/playtest/read.py <folder> [--out page.md]

<folder> is one sitting, or the `playtest` folder that holds them (the newest is read). On Windows that is
%APPDATA%\\Godot\\app_userdata\\CONCURRENT\\playtest. The page (notes.md beside the pictures, unless --out)
has the notes in order with their pictures, then what the log suggests. Reads only; standard library only.
"""
import argparse
import collections
import json
import pathlib
import sys

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")


def clock(secs):
    secs = int(secs or 0)
    return "%d:%02d" % (secs // 60, secs % 60)


def load_log(path):
    out = []
    if path.exists():
        for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
            try:
                out.append(json.loads(line))
            except ValueError:
                pass  # a line cut short by a crash
    return out


def sitting(folder):
    folder = pathlib.Path(folder)
    if (folder / "session.jsonl").exists():
        return folder
    inside = sorted(d for d in folder.iterdir() if (d / "session.jsonl").exists()) if folder.is_dir() else []
    if not inside:
        raise SystemExit("read.py: no playtest sitting in %s" % folder)
    return inside[-1]


def page(folder):
    log = load_log(folder / "session.jsonl")
    notes = []
    for f in sorted(folder.glob("[0-9][0-9][0-9].json")):
        try:
            notes.append(json.loads(f.read_text(encoding="utf-8")))
        except ValueError:
            notes.append({"n": int(f.stem), "words": "(this note's file is damaged)"})
    start = next((x for x in log if x.get("kind") == "start"), {})
    kinds = collections.Counter(x.get("kind") for x in log)
    ends = max([x.get("t", 0) for x in log] or [0])
    out = ["# Playtest %s" % folder.name, "",
           "%s on %s, %s long, %d note%s." % (start.get("build", "?"), start.get("os", "?"), clock(ends), len(notes), "" if len(notes) == 1 else "s"), ""]
    if not kinds["quit"]:
        out += ["**The log has no ending: the game is still open, or it crashed or was killed.**", ""]
    out += ["## Notes", ""]
    if not notes:
        out += ["None.", ""]
    for n in notes:
        out += ["### %s. %s" % (n.get("n", "?"), n.get("words") or "(no words, just the picture)"), "",
                "%s in, %s." % (clock(n.get("t")), n.get("state", "?")), ""]
        if n.get("picture"):
            out += ["![note %s](%s)" % (n["n"], n["picture"]), ""]
        did = [a.get("did", "") for a in n.get("actions", [])][-6:]
        if did:
            out += ["Just before: " + "; ".join(did) + ".", ""]
        if n.get("save"):
            out += ["The war as it stood: `%s`." % n["save"], ""]
    out += ["## What the log suggests", ""]
    still = sorted((x for x in log if x.get("kind") == "still"), key=lambda x: -x.get("secs", 0))
    dead = collections.Counter((x.get("on"), x.get("state")) for x in log if x.get("kind") == "dead_click")
    errors = collections.Counter((x.get("what"), x.get("at")) for x in log if x.get("kind") == "error" and not x.get("warning"))
    if still:
        out += ["**Long stops** (reading, thinking, stuck or away):", ""]
        out += ["- %ds at %s: %s" % (x["secs"], clock(x.get("t")), x.get("state")) for x in still[:10]] + [""]
    if dead:
        out += ["**Clicks that seemed to do nothing:**", ""]
        out += ["- %d on %s, in %s" % (c, on, st) for (on, st), c in dead.most_common(10)] + [""]
    if errors:
        out += ["**Errors:**", ""]
        out += ["- %d× %s (%s)" % (c, w, at) for (w, at), c in errors.most_common(10)] + [""]
    if not (still or dead or errors):
        out += ["Nothing stood out.", ""]
    walk = [x for x in log if x.get("kind") == "screen"]
    if walk:
        out += ["## Where the time went", ""]
        spent = collections.Counter()
        for a, b in zip(walk, walk[1:] + [{"t": ends}]):
            spent[a.get("state")] += b.get("t", 0) - a.get("t", 0)
        out += ["- %s: %s" % (clock(s), st) for st, s in spent.most_common(12)]
        out += ["", "Last seen: %s." % walk[-1].get("state"), ""]
    return "\n".join(out)


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("folder")
    ap.add_argument("--out")
    a = ap.parse_args()
    folder = sitting(a.folder)
    text = page(folder)
    out = pathlib.Path(a.out) if a.out else folder / "notes.md"
    out.write_text(text, encoding="utf-8")
    print(text)
    print("wrote %s" % out, file=sys.stderr)


if __name__ == "__main__":
    main()
