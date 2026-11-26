"""The High Passes (v2.7): writes maps/alps23.json and tools/mapgen/alps23.geo.json from one valley.

    python tools/mapgen/alps23.py && node tools/mapgen/mapgen.mjs alps23

The north-west valley is written out once; the other three are its mirror images across the map's two
axes, so all four valleys are the same valley and four commanders start equal (a half-turn, the first
draft's symmetry, pairs them only two by two: at 4 seats its two big valleys' capitals won 38 of 40 wars).
The Roof runs down the middle. Every name is here, at the top: a rename is an edit here and the two
commands above (the land ids follow the names, and nothing else refers to them).
Why each piece is where it is: docs/v27/map.md, and tools/study/alps.gd measures it.
"""
import json
import os

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
W, H = 2800, 2090  ## a margin all round (the north valleys' names above them), lakes wide enough to read on the chart
QUARTER = ["nw", "ne", "sw", "se"]

NAME = "The High Passes"
BLURB = "Four valleys under a roof of snow, and every way up takes six men at a time."
REGIONS = {  # id: (name, worth, terrain, chart colour)
    "roof": ("The Roof", 2, "snow", "#b9c9d8"),
    "larchwald": ("Larchwald", 3, "forest", "#5f8a55"),
    "hornvale": ("Hornvale", 3, "mountain", "#8b8fa0"),
    "vinelands": ("Vinelands", 3, "grass", "#c9a85a"),
    "edelmoor": ("Edelmoor", 3, "moor", "#9a7aa8"),
}
VALLEY = {"nw": "larchwald", "ne": "hornvale", "sw": "vinelands", "se": "edelmoor"}
# one valley's five lands, by the part each plays; their names in the NW, NE, SW and SE valleys
LANDS = {
    "head": ["Larchholm", "Hornstead", "Amberfield", "Milkwater"],          # the valley's far end
    "stair": ["Hawk Stair", "Marmot Stair", "Vine Stair", "Shepherd's Stair"],  # a pass up to the valley's col
    "mere": ["Bellmere", "Mirrormere", "Swanmere", "Stillwater"],         # the lake town in the middle
    "fort": ["Stonegarde", "The Eyrie", "Sunkeep", "Wolfhold"],           # the fortress under the col
    "ford": ["Greywater", "Coldspring", "Willowford", "Gentian Ford"],    # on the lake, across from the next valley
}
ROOF = {"ncol": "Raven's Col", "hospice": "The Hospice", "scol": "Windscar Col"}

# the valley's roads; and its traits
INSIDE = [("head", "stair"), ("head", "mere"), ("head", "ford"), ("stair", "mere"), ("stair", "fort"),
          ("mere", "fort"), ("mere", "ford")]
TRAITS = {"stair": ["pass"], "fort": ["fort"]}
ROOF_TRAITS = {"ncol": ["pass"], "hospice": ["pass"], "scol": ["pass"]}

# where the lands lie (the NW quarter; seeds for mapgen, in map pixels) and how far each reaches
PTS = {"head": [[300, 420], [510, 390]], "stair": [[810, 370], [1040, 420]], "mere": [[670, 710], [530, 760]],
       "fort": [[1000, 730], [1140, 680]], "ford": [[300, 760]]}
RAD = {"head": 225, "stair": 225, "mere": 220, "fort": 215, "ford": 185}
ROOF_PTS = {"ncol": [[1400, 390], [1400, 650]], "hospice": [[1400, 1045]], "scol": [[1400, 1440], [1400, 1700]]}
ROOF_RAD = {"ncol": 225, "hospice": 250, "scol": 225}
# the region names on the chart: clear of one another at the fit, and of the tokens
## Each name is written just above its region, its bonus between the name and the region's first tokens: the Roof's
## and the north valleys' in the top margin (spread wide: a name may run past the map's edge, never under a bar), the
## south valleys' on their lake. (A bottom margin would put names under the command bar; the board's names are big
## at this map's fit, so they're short too.)
LABELS = {"roof": [1400, 160], "larchwald": [240, 160], "hornvale": [2560, 160], "vinelands": [600, 1100],
          "edelmoor": [2200, 1100]}
# how the land looks (game/world3d: terrain.gd, props.gd, world_view.gd read it; no other map has one)
LOOK = {"alpine": 1.0, "snowLine": 112, "treeLine": 96, "glacier": True}


def land_id(name):
    return "".join(c for c in name.lower().replace("the ", "") if c.isalpha())


def build():
    ids = {}
    for part, names in LANDS.items():
        for q, nm in zip(QUARTER, names):
            ids[(q, part)] = land_id(nm)
    for r, nm in ROOF.items():
        ids[("roof", r)] = land_id(nm)
    assert len(set(ids.values())) == len(ids), "two lands with one id"
    terr = {}
    for part, names in LANDS.items():
        for q, nm in zip(QUARTER, names):
            terr[ids[(q, part)]] = {"name": nm, "region": VALLEY[q], "adjacent": set()}
    for r, nm in ROOF.items():
        terr[ids[("roof", r)]] = {"name": nm, "region": "roof", "adjacent": set()}

    def link(a, b):
        terr[ids[a]]["adjacent"].add(ids[b])
        terr[ids[b]]["adjacent"].add(ids[a])

    for q in QUARTER:
        col = "ncol" if q in ("nw", "ne") else "scol"
        for a, b in INSIDE:
            link((q, a), (q, b))
        link((q, "stair"), ("roof", col))  # the stair climbs to the col...
        link((q, "fort"), ("roof", col))   # ...and the fortress under it looks up at it
    link(("roof", "ncol"), ("roof", "hospice"))  # the road over the top: col, Hospice, col
    link(("roof", "scol"), ("roof", "hospice"))
    link(("nw", "ford"), ("sw", "ford"))  # the lake crossings, at the lakes' far ends
    link(("ne", "ford"), ("se", "ford"))
    for q in QUARTER:
        for part, tr in TRAITS.items():
            terr[ids[(q, part)]]["traits"] = tr
    for r, tr in ROOF_TRAITS.items():
        terr[ids[("roof", r)]]["traits"] = tr

    seen, todo = set(), [ids[("roof", "hospice")]]
    while todo:
        c = todo.pop()
        if c not in seen:
            seen.add(c)
            todo += list(terr[c]["adjacent"])
    assert len(seen) == len(terr), "not every land can be reached"

    out = {"id": "alps23", "name": NAME, "cards": True,
           "pools": {"2": 26, "3": 22, "4": 18}, "minPlayers": 2, "maxPlayers": 4, "blurb": BLURB,
           "rounds": 10, "startingPool": 26, "dealEach": 5, "pinNeutral": ids[("roof", "hospice")], "neutralArmies": 5,
           "neutralLeftover": True, "neutralLeftoverArmies": 2, "supply": True, "fortBonus": 1, "passCap": 6,
           "regionNames": {r: v[0] for r, v in REGIONS.items()},
           "regionBonus": {r: v[1] for r, v in REGIONS.items()},
           "regionTerrain": {r: v[2] for r, v in REGIONS.items()},
           "regionColors": {r: v[3] for r, v in REGIONS.items()},
           "territories": {}}
    for t in sorted(terr):
        d = terr[t]
        e = {"name": d["name"], "region": d["region"], "adjacent": sorted(d["adjacent"])}
        if d.get("traits"):
            e["traits"] = d["traits"]
        out["territories"][t] = e
    with open(os.path.join(ROOT, "maps", "alps23.json"), "w", newline="\n", encoding="utf-8") as f:
        f.write(json.dumps(out, indent=1, ensure_ascii=False) + "\n")

    def mirror(q, x, y):
        return [W - x if q in ("ne", "se") else x, H - y if q in ("sw", "se") else y]

    geo = {"width": W, "height": H, "seed": 23, "radius": 210, "gap": 22, "warp": {"amp": 46, "scale": 0.0034},
           "coast": {"amp": 0.26, "scale": 0.0046}, "minLake": 1500, "territories": {},
           "regionLabels": {r: {"x": xy[0], "y": xy[1], "room": 200} for r, xy in LABELS.items()}, "look": LOOK}
    for part, pts in PTS.items():
        for q in QUARTER:
            geo["territories"][ids[(q, part)]] = {"pts": [mirror(q, x, y) for x, y in pts], "r": RAD[part]}
    for r, pts in ROOF_PTS.items():
        geo["territories"][ids[("roof", r)]] = {"pts": pts, "r": ROOF_RAD[r]}
    with open(os.path.join(ROOT, "tools", "mapgen", "alps23.geo.json"), "w", newline="\n") as f:
        f.write(json.dumps(geo, indent=1) + "\n")
    edges = sum(len(d["adjacent"]) for d in terr.values()) // 2
    print("alps23: %d lands, %d roads; regions %s" % (len(terr), edges,
          ", ".join("%s %d" % (REGIONS[r][0], sum(1 for d in terr.values() if d["region"] == r)) for r in REGIONS)))


if __name__ == "__main__":
    build()
