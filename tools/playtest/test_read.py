#!/usr/bin/env python3
"""read.py on a sitting that crashed, with a damaged note and a cut line: the page still says what it can."""
import importlib.util
import json
import pathlib
import tempfile

here = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("pt_read", here / "read.py")
read = importlib.util.module_from_spec(spec)
spec.loader.exec_module(read)

with tempfile.TemporaryDirectory() as t:
    root = pathlib.Path(t)
    (root / "20260101T000000").mkdir()
    (root / "20260101T000000" / "session.jsonl").write_text('{"kind":"start","t":0}\n', encoding="utf-8")
    d = root / "20260102T000000"
    d.mkdir()
    lines = [{"kind": "start", "t": 0, "build": "v1 abc", "os": "Windows"}, {"kind": "screen", "t": 0, "state": "title_screen"},
             {"kind": "screen", "t": 10, "state": "war, round 1"}, {"kind": "still", "t": 70, "secs": 45, "state": "war, round 1"},
             {"kind": "dead_click", "t": 71, "on": "nothing", "state": "war, round 1"}, {"kind": "error", "t": 72, "what": "boom", "at": "a.gd:1", "warning": False}]
    (d / "session.jsonl").write_text("\n".join(json.dumps(x) for x in lines) + '\n{"kind": "sti', encoding="utf-8")
    (d / "001.json").write_text(json.dumps({"n": 1, "words": "the bridge is Kraków’s", "t": 65, "state": "war, round 1", "picture": "001.png", "actions": [{"did": "key E"}]}), encoding="utf-8")
    (d / "002.json").write_text("{", encoding="utf-8")
    assert read.sitting(root) == d, "the newest sitting is the one read"
    page = read.page(read.sitting(root))
    for want in ["### 1. the bridge is Kraków’s", "1:05 in", "![note 1](001.png)", "key E", "damaged", "45s at 1:10", "1 on nothing", "1× boom (a.gd:1)", "crashed or was killed", "- 1:02: war, round 1"]:
        assert want in page, "missing from the page: %r\n%s" % (want, page)
print("ok   tools/playtest/read.py")
