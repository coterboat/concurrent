#!/usr/bin/env python3
"""A living picture's layers, made ready for the game from its takes (tools/ludo/living.py).

    python3 tools/ludo/living_build.py title [pass_cover ...]

Reads assets/living/<name>/living.json (written by hand: which take each layer comes from, and how it moves) and writes
the layers beside it, cropped to what they hold, with each layer's `at` put back in the json. On the way:
  - `clear` / `keep`: polygons cut out of a layer, or all it keeps (a prop filed in the wrong layer, specks in a window);
  - `paint` / `heal`: polygons of the painting that belong on this layer, and what is painted out of another;
  - `tips`: {high, in: polygons}: thin points the cut left on the layers behind are given back to this one;
  - `matte`: a thin layer (smoke) takes the colour that makes the stack at rest the painting;
  - `skirt`: the layer goes on this many pixels below its foot, behind what stands in front;
  - `specks`: islands smaller than this many pixels go;
  - `also`: other layers of the take that stand on this one, made one with it ([take, layer, polygons to leave out]);
  - `under`: this layer is filled from another take's where it is empty;
  - the painting's own pixels are put back wherever a layer shows at rest, except beside a nearer layer's edge (there
    its colour would stay behind as a ghost when that layer moves). So at rest the stack is the painting.
Prints how close the stack at rest is to the painting (PSNR), and its worst place. numpy, opencv and Pillow.
"""
import json
import os
import sys

import cv2
import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
TAKES = os.path.join(ROOT, "review", "living")
PAD = 10


def rgba(path):
    return np.asarray(Image.open(path).convert("RGBA")).astype(np.float32) / 255.0


def poly(shape, pts, feather=1.2):
    m = np.zeros(shape, np.uint8)
    for p in pts:
        cv2.fillPoly(m, [np.array(p, np.int32).reshape(-1, 2)], 255, cv2.LINE_AA)
    return cv2.GaussianBlur(m.astype(np.float32) / 255.0, (0, 0), feather)


def bleed(rgb, a):
    """colour carried out past a layer's edge, so a stirred or filtered edge never drinks black"""
    known = (a > 0.6).astype(np.float32)
    acc, w = rgb * known[..., None], known.copy()
    out = rgb.copy()
    for s in (2, 6, 18):
        b, k = cv2.GaussianBlur(acc, (0, 0), s), cv2.GaussianBlur(w, (0, 0), s)
        fill = b / np.maximum(k, 1e-4)[..., None]
        m = ((known < 0.5) & (k > 0.02))[..., None]
        out = np.where(m & (a < 0.05)[..., None], fill, out)
        known = np.maximum(known, m[..., 0].astype(np.float32))
        acc, w = out * known[..., None], known.copy()
    return out


def build(name):
    d = os.path.join(ROOT, "assets", "living", name)
    path = os.path.join(d, "living.json")
    spec = json.load(open(path))
    takes = spec.get("takes", name)
    src = Image.open(os.path.join(ROOT, spec["painting"].replace("res://", "")))
    paper = bool(spec.get("ink"))
    art = np.asarray(src.convert("RGBA")).astype(np.float32) / 255.0
    if paper or spec.get("cut"):  ## (a cut-out is compared on white)
        art = np.concatenate([art[..., :3] * art[..., 3:] + (1 - art[..., 3:]), np.ones_like(art[..., 3:])], -1)
    h, w = art.shape[:2]
    cover = np.asarray(src.convert("RGBA")).astype(np.float32)[..., 3] / 255.0 if spec.get("cut") else np.ones((h, w), np.float32)
    pics = [l for l in spec["layers"] if "from" in l]
    got = []
    for l in pics:
        take, i = l["from"]
        im = rgba(os.path.join(TAKES, takes, take, "layer_%02d.webp" % i))
        if im.shape[:2] != (h, w):
            im = cv2.resize(im, (w, h), interpolation=cv2.INTER_AREA)
        if "under" in l:
            u = rgba(os.path.join(TAKES, takes, l["under"][0], "layer_%02d.webp" % l["under"][1]))
            a = im[..., 3:]
            oa = a + u[..., 3:] * (1 - a)
            im = np.concatenate([(im[..., :3] * a + u[..., :3] * u[..., 3:] * (1 - a)) / np.maximum(oa, 1e-4), oa], -1)
        for take2, i2, *less in l.get("also", []):  ## what stands on this layer and never slides over it: one with it
            u = rgba(os.path.join(TAKES, takes, take2, "layer_%02d.webp" % i2))
            if less:  ## (all but these polygons of it: a flag that moves by itself)
                u[..., 3] *= 1 - poly((h, w), less[0], 2.0)
            ua = u[..., 3:]
            oa = ua + im[..., 3:] * (1 - ua)
            im = np.concatenate([(u[..., :3] * ua + im[..., :3] * im[..., 3:] * (1 - ua)) / np.maximum(oa, 1e-4), oa], -1)
        if "clear" in l:
            im[..., 3] *= 1 - poly((h, w), l["clear"])
        if "heal" in l:  ## something of another layer's painted on this one: painted out from beside it
            hole = ((poly((h, w), l["heal"]) > 0.3) & (im[..., 3] > 0.05)).astype(np.uint8)
            seen = np.where(im[..., 3:] > 0.5, im[..., :3], cv2.blur(im[..., :3], (9, 9)))
            im[..., :3] = np.where(hole[..., None] > 0, cv2.inpaint((np.clip(seen, 0, 1) * 255).astype(np.uint8), hole, 5, cv2.INPAINT_TELEA) / 255.0, im[..., :3])
        if "paint" in l:  ## a piece of the painting that belongs on this layer, taken from the painting
            m = poly((h, w), l["paint"], 0.7)
            im[..., :3] = im[..., :3] * (1 - m[..., None]) + art[..., :3] * m[..., None]
            im[..., 3] = np.maximum(im[..., 3], m)
        if "keep" in l:
            im[..., 3] *= poly((h, w), l["keep"])
        n, lab, st, _ = cv2.connectedComponentsWithStats((im[..., 3] > 0.08).astype(np.uint8), connectivity=8)
        for k in range(1, n):
            if st[k, cv2.CC_STAT_AREA] < int(l.get("specks", 40)):
                im[..., 3][lab == k] = 0
        if l.get("skirt"):  ## a wall cut off at the furniture's edge goes on down behind it
            a = im[..., 3]
            for x in range(w):
                ys = np.where(a[:, x] > 0.95)[0]
                if len(ys):
                    y0 = ys[-1] - 3
                    y1 = min(y0 + int(l["skirt"]), h)
                    im[y0:y1, x, :3] = im[max(y0 - 6, 0):y0, x, :3].mean(0)
                    im[y0:y1, x, 3] = 1
        if l.get("full"):  ## the backmost layer has no holes
            miss = im[..., 3] < 0.98
            if miss.any():
                fill = cv2.inpaint((im[..., :3] * 255).astype(np.uint8), miss.astype(np.uint8), 5, cv2.INPAINT_TELEA)
                im[..., :3] = np.where(miss[..., None], fill / 255.0, im[..., :3])
            im[..., 3] = 1
        im[im[..., 3] < 0.02, 3] = 0
        got.append(im)
    # tips: the fine points a cut lost to the layers behind (helmet spikes, a bayonet) go back to the layer they grow from
    for i, l in enumerate(pics):
        if "tips" not in l:
            continue
        t = l["tips"]
        solid = (got[i][..., 3] > 0.5).astype(np.uint8)
        up = np.zeros((2 * t["high"] + 1, 5), np.uint8)
        up[:t["high"] + 1] = 1
        band = cv2.dilate(solid, up[::-1]) * (1 - solid) * (poly((h, w), t["in"]) > 0.5)
        behind = np.ones((h, w, 3), np.float32)
        for b in got[:i]:
            hole = (band * (b[..., 3] > 0.5)).astype(np.uint8)
            fixed = cv2.inpaint((np.clip(b[..., :3], 0, 1) * 255).astype(np.uint8), hole, 4, cv2.INPAINT_TELEA) / 255.0
            b[..., :3] = np.where(hole[..., None] > 0, fixed, b[..., :3])
            behind = behind * (1 - b[..., 3:]) + b[..., :3] * b[..., 3:]
        far = np.abs(art[..., :3] - behind).max(-1)
        a = np.clip((far - 0.05) / 0.10, 0, 1) * band
        got[i][..., :3] = np.where((a > got[i][..., 3])[..., None], art[..., :3], got[i][..., :3])
        got[i][..., 3] = np.maximum(got[i][..., 3], a)
    # the painting's own pixels where each layer shows (back to front list: the ones after it are nearer)
    for i, im in enumerate(got):
        above = np.zeros((h, w), np.float32)
        for n in got[i + 1:]:
            above = np.maximum(above, n[..., 3])
        want, solid = art[..., :3], 0.97
        if pics[i].get("matte"):  ## smoke: what colour it must be for the painting to show through it as it does
            behind = np.ones((h, w, 3), np.float32)
            for b in got[:i]:
                behind = behind * (1 - b[..., 3:]) + b[..., :3] * b[..., 3:]
            a = np.maximum(im[..., 3:], 0.05)
            want, solid = np.clip((art[..., :3] - behind * (1 - a)) / a, 0, 1), 0.12
        shown = ((cover > 0.97) & (above < 0.02) & (im[..., 3] > solid)).astype(np.uint8)
        shown = cv2.erode(shown, np.ones((3, 3), np.uint8), iterations=int(pics[i].get("shy", 2)), borderValue=1)
        ## under a nearer layer's edge, Ludo's paint takes the painting's tone from beside it, and loses it going in
        f = shown.astype(np.float32)
        near = cv2.GaussianBlur(f, (0, 0), 9)
        diff = cv2.GaussianBlur((want - im[..., :3]) * f[..., None], (0, 0), 9) / np.maximum(near, 1e-3)[..., None]
        im[..., :3] = np.clip(im[..., :3] + diff * np.clip(near * 2.6, 0, 1)[..., None], 0, 1)
        k = cv2.GaussianBlur(f, (0, 0), 1.2) * shown
        im[..., :3] = im[..., :3] * (1 - k[..., None]) + want * k[..., None]
        im[..., :3] = bleed(im[..., :3], im[..., 3])
    out = np.ones((h, w, 3), np.float32)
    for im in got:
        out = out * (1 - im[..., 3:]) + im[..., :3] * im[..., 3:]
    err = ((out - art[..., :3]) ** 2).mean(-1)
    blur = cv2.GaussianBlur(err, (0, 0), 6)
    y, x = np.unravel_index(blur.argmax(), blur.shape)
    size = 0
    for l, im in zip(pics, got):
        ys, xs = np.where(im[..., 3] > 0)
        x0, x1 = max(xs.min() - PAD, 0), min(xs.max() + 1 + PAD, w)
        y0, y1 = max(ys.min() - PAD, 0), min(ys.max() + 1 + PAD, h)
        if "crop" in l:  ## the part that can ever be seen (the sea is only behind its windows)
            cx, cy, cw, ch = l["crop"]
            x0, y0, x1, y1 = max(x0, cx), max(y0, cy), min(x1, cx + cw), min(y1, cy + ch)
        l["at"] = [int(x0), int(y0)]
        c = im[y0:y1, x0:x1].copy()
        f = os.path.join(d, l["file"])
        Image.fromarray((np.clip(c, 0, 1) * 255 + 0.5).astype(np.uint8)).save(f, "WEBP", quality=int(l.get("quality", 90)), method=6, exact=True)
        size += os.path.getsize(f)
    json.dump(spec, open(path, "w"), indent=1)
    Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8)).save(os.path.join(TAKES, takes, "rest.png"))
    print("%s: %d layers, %d KB, at rest %.1f dB from the painting (worst near %d,%d: %.1f dB)" % (
        name, len(pics), size // 1024, -10 * np.log10(err.mean() + 1e-9), x, y, -10 * np.log10(blur.max() + 1e-9)))


if __name__ == "__main__":
    for n in sys.argv[1:]:
        build(n)
