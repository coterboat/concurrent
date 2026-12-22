#!/usr/bin/env python3
"""v2.10: everything the lane still wants from Ludo, in one process, for a night when three games share the account's queue
(50 jobs waiting at most, about 2 to 3 finished a minute, 150 job reads in five minutes for everybody).
- one poller reads the job list for every job at once, instead of a long poll a job;
- a full queue is asked again after a few seconds, not a minute;
- takes of one picture with one prompt are one job (n: 2);
- every first take goes before any second one, so the game is whole soonest.
    python3 tools/ludo/v210_run.py [--jobs 14] [batch…]     # resumable: a job keeps its request id, a take on disk is skipped
"""
import json
import os
import random
import sys
import threading
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import ludo
import v210_content as C
import v210_faces as F

ludo.LEDGER = C.LEDGER
ludo.KEY = ludo.api_key()
_jobs, _lock = {}, threading.Lock()
_waiting = {}


def http(method, path, body=None):
    q = urllib.request.Request(ludo.API + path, data=json.dumps(body).encode() if body is not None else None, method=method)
    q.add_header("Authorization", "ApiKey " + ludo.KEY)
    q.add_header("Content-Type", "application/json")
    return json.loads(urllib.request.urlopen(q, timeout=90).read())


def call(method, path, body=None, timeout=90):
    hard = 0
    while True:
        try:
            return http(method, path, body)
        except urllib.error.HTTPError as e:
            msg = e.read().decode(errors="replace")
            if e.code == 429:
                time.sleep(random.uniform(4, 9))
                continue
            hard += 1
            if e.code < 500 or hard > 6:
                raise RuntimeError("%s %s -> %s %s" % (method, path, e.code, msg[:300]))
        except OSError:
            hard += 1
            if hard > 8:
                raise
        time.sleep(5 * hard)


def poller():
    while True:
        time.sleep(15)
        with _lock:
            want = dict(_waiting)
        if not want:
            continue
        try:
            for j in http("GET", "/assets/jobs?limit=100"):
                if j["id"] in want:
                    _jobs[j["id"]] = j
                    want[j["id"]] = None
            ## a job older than the list's hundred is asked for by itself, one a turn
            old = [i for i, since in want.items() if since is not None and time.time() - since > 120]
            if old:
                i = random.choice(old)
                _jobs[i] = http("GET", "/assets/jobs/%s" % i)
        except Exception as e:
            ludo.log("  poll:", str(e)[:100])
            time.sleep(15)


def poll(jid):
    with _lock:
        _waiting.setdefault(jid, time.time())
    time.sleep(3)
    j = _jobs.get(jid, {"id": jid, "status": "queued"})
    if j.get("status") in ludo.JOB_DONE + ludo.JOB_DEAD:
        with _lock:
            _waiting.pop(jid, None)
    return j


ludo.call = call
_run = ludo.run_job
ludo.run_job = lambda endpoint, params, rid, poll_=None: _run(endpoint, params, rid, poll)


def pair(es, style):
    """Two takes of one prompt as one job: the ledger has it under the first take, the second says whose it was."""
    a, b = es
    outs = [os.path.join(C.ROOT, e["out"]) for e in es]
    if all(ludo.existing(o) for o in outs):
        return
    prompt = a["prompt"] + ((". " + style["image"]) if a.get("style", True) else "")
    params = {"image_type": a.get("type", "art"), "prompt": prompt, "art_style": a.get("art_style", style["art_style"]), "perspective": "Any perspective",
              "aspect_ratio": a.get("aspect", "ar_1_1"), "n": 2, "augment_prompt": True}
    job = ludo.run_job("/assets/image", params, "concurrent-%s-pair-v1" % a["id"])
    urls = ludo.result_urls(job["result"])
    for k, (e, o, u) in enumerate(zip(es, outs, urls)):
        dest = o + ludo.ext_of(u, ".webp")
        ludo.download(u, dest)
        real = ludo.sniff(dest)
        if real and not dest.endswith(real):
            os.replace(dest, o + real)
            dest = o + real
        ludo.record({"id": e["id"], "v": 1, "endpoint": "/assets/image", "params": params, "job": job["id"], "credits": job.get("credits_charged") if k == 0 else 0,
                     "url": u, "file": os.path.relpath(dest, C.ROOT)})
    ludo.log("done", a["id"], "(two takes)")


def main(argv):
    n = int(argv[argv.index("--jobs") + 1]) if "--jobs" in argv else 14
    style = json.load(open(ludo.MANIFEST, encoding="utf-8"))["style"]
    if "--films" in argv:  ## key:take of the still it starts from, e.g. cut_eliminated:a
        es = []
        for spec in argv[argv.index("--films") + 1:]:
            key, t = spec.split(":")
            _, batch, secs, loop, prompt = C.FILM[key]
            still = "%s_%s" % (key + ("_still" if key.startswith("cut_") else ""), t)
            src = os.path.relpath(ludo.existing(os.path.join(C.ROOT, "review", batch, "raw", still)), C.ROOT)
            es.append({"id": "v210_film_%s_%s" % (key, t), "kind": "video", "from_file": src, "prompt": prompt, "duration": secs, "final_same": loop, "augment": False,
                       "out": "review/%s/raw/film_%s_%s" % (batch, key, t), "v": 1})
        threading.Thread(target=poller, daemon=True).start()
        failures = []
        with ThreadPoolExecutor(max_workers=4) as ex:
            list(ex.map(lambda e: ludo.worker([e], style, False, failures), es))
        print("FAILED: %s" % failures if failures else "films made", flush=True)
        return
    names = [b for b in list(C.BATCHES) + [F.BATCH] if not any(a in C.BATCHES or a == F.BATCH for a in argv) or b in argv]
    work = []  ## (order, kind of work, payload)
    for b in names:
        if b == F.BATCH:
            work += [(k, "one", dict(e)) for clip, k, e in F.items()]
            continue
        es = C.entries(b)
        used = set()
        for i, e in enumerate(es):
            if i in used:
                continue
            twin = next((j for j in range(i + 1, len(es)) if es[j]["prompt"] == e["prompt"] and e["kind"] == "image" and not e.get("cutout")), None)
            if twin is not None:
                used.add(twin)
                work.append((1, "pair", [e, es[twin]]))
            else:
                work.append((1 if e["id"].endswith("_a") else 2, "one", e))
    work.sort(key=lambda w: w[0])
    failures = []
    threading.Thread(target=poller, daemon=True).start()

    def do(w):
        try:
            if w[1] == "pair":
                pair(w[2], style)
            else:
                ludo.build(w[2], style, False)
        except Exception as e:
            failures.append(str(e)[:200])
            ludo.log("FAIL", str(w[2])[:90], str(e)[:300])
    ludo.log("%d jobs" % len(work))
    with ThreadPoolExecutor(max_workers=n) as ex:
        list(ex.map(do, work))
    print("FAILED: %s" % failures if failures else "all made", flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])
