#!/usr/bin/env python3
"""Accessories experiment (Dec 2026): a thin client for Ludo's MCP endpoint (create3DModelImage,
create3DModel with rig, fitDirectionalAccessory, attachDirectionalAccessories, previewDirectionalSprites,
createDirectionalSprites, createAnimation). ludo.py speaks the REST API and lacks these; this file does
not change it. The key is LUDO_API_KEY (never printed). See docs/v28/accessories-experiment.md."""
import json, os, re, sys, urllib.request, time
URL = "https://mcp.ludo.ai/mcp"
KEY = os.environ.get("LUDO_API_KEY", "proxy-injected")
_sid = None
def rpc(method, params=None, timeout=300):
    global _sid
    body = {"jsonrpc": "2.0", "id": int(time.time()*1000) % 10**9, "method": method}
    if params is not None: body["params"] = params
    req = urllib.request.Request(URL, data=json.dumps(body).encode(), method="POST")
    req.add_header("Authorization", "Bearer " + KEY)
    req.add_header("Content-Type", "application/json")
    req.add_header("Accept", "application/json, text/event-stream")
    if _sid: req.add_header("Mcp-Session-Id", _sid)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        sid = r.headers.get("Mcp-Session-Id")
        if sid: _sid = sid
        raw = r.read().decode()
    if raw.lstrip().startswith("event:") or "data:" in raw[:50]:
        datas = [l[5:].strip() for l in raw.splitlines() if l.startswith("data:")]
        raw = datas[-1] if datas else "{}"
    return json.loads(raw) if raw.strip() else {}
def init():
    return rpc("initialize", {"protocolVersion": "2025-03-26", "capabilities": {}, "clientInfo": {"name": "client", "version": "1"}})
def tool(name, args, timeout=300):
    r = rpc("tools/call", {"name": name, "arguments": args}, timeout)
    if "error" in r: raise RuntimeError(json.dumps(r["error"])[:800])
    res = r.get("result", {})
    if res.get("structuredContent") is not None: return res["structuredContent"]
    txt = "".join(c.get("text", "") for c in res.get("content", []) if c.get("type") == "text")
    m = re.match(r"\s*API Response \(Status: (\d+)\):\s*", txt)
    body = txt[m.end():] if m else txt
    try:
        out = json.loads(body) if body.strip() else {}
        if m and isinstance(out, dict): out.setdefault("_status", int(m.group(1)))
        if res.get("isError"): raise RuntimeError("tool error: " + txt[:1500])
        return out
    except json.JSONDecodeError:
        if res.get("isError"): raise RuntimeError("tool error: " + txt[:1500])
        return {"_text": txt}
def wait_job(jid, limit=3600):
    t0 = time.time()
    while time.time() - t0 < limit:
        j = tool("getApiJob", {"id": jid})
        st = str(j.get("status", ""))
        if st == "succeeded": return j
        if st in ("failed", "canceled", "cancelled", "error"): raise RuntimeError(json.dumps(j)[:800])
        time.sleep(8)
    raise RuntimeError("timeout " + jid)
if __name__ == "__main__":
    init()
    name = sys.argv[1]; args = json.loads(sys.argv[2]) if len(sys.argv) > 2 else {}
    print(json.dumps(tool(name, args), indent=1)[:int(os.environ.get("CLIP", "20000"))])
