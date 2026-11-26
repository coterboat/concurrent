"""Breckenridge and Vail (v2.7): writes maps/alps23.json and tools/mapgen/alps23.geo.json from one valley.

    python tools/mapgen/alps23.py && node tools/mapgen/mapgen.mjs alps23

The north-west valley is written out once; the other three are its mirror images across the map's two
axes, so all four valleys are the same valley and four commanders start equal (a half-turn, the first
draft's symmetry, pairs them only two by two: at 4 seats its two big valleys' capitals won 38 of 40 wars).
The Divide runs down the middle. Every name is here, at the top: a rename is an edit to the names here and
the two commands above. The land ids are fixed (IDS, below) and never follow a rename: the AI's draft breaks
its ties in the order of the ids, and the fairness tables in docs/v27/map.md were measured on these
(tests/test_v27m.gd, tools/shots/v27m.gd and scenery.gd's ALSO_BY_NAME name a few of them).
The names are Alex's: where he and his dad ski. Every one is a real place, spelt as the place spells it
(Colorado's Tenmile and Gore country, between Breckenridge and Vail); Vail lies north-west of
Breckenridge, and so here. Camp Hale, in the middle, is where the 10th Mountain Division trained for war
in the mountains; Riva Ridge, Vail's run, is named for its battle in Italy. Checked against the ground
(11-26): Vail Pass between Vail and Copper; Searle Pass the climb from Copper towards Camp Hale; Fremont
Pass south of Copper, between Tennessee Pass and Hoosier Pass; Minturn, Battle Mountain, Red Cliff and
Tennessee Pass in their order up the Eagle; Lionshead at Vail's west end, towards Beaver Creek.
Why each piece is where it is: docs/v27/map.md, and tools/study/alps.gd measures it.
"""
import json
import os

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
W, H = 2800, 2090  ## a margin all round (the north valleys' names above them), lakes wide enough to read on the chart
QUARTER = ["nw", "ne", "sw", "se"]

NAME = "Breckenridge and Vail"
BLURB = "Four valleys under the Divide, and every way up takes six men at a time."
REGIONS = {  # id: (name, worth, terrain, chart colour); short names: the board writes them big at this map's fit
    "divide": ("The Divide", 2, "snow", "#b9c9d8"),
    "gore": ("Gore Creek", 3, "forest", "#5f8a55"),      # Vail's valley
    "tenmile": ("Tenmile", 3, "mountain", "#8b8fa0"),    # Copper Mountain's and Frisco's
    "eagle": ("Eagle River", 3, "grass", "#c9a85a"),     # Minturn's, Red Cliff's and Beaver Creek's
    "blue": ("Blue River", 3, "moor", "#9a7aa8"),        # Breckenridge's
}
VALLEY = {"nw": "gore", "ne": "tenmile", "sw": "eagle", "se": "blue"}
# one valley's five lands, by the part each plays; their names in the NW, NE, SW and SE valleys (north is up: the
# north valleys' heads are at the top, the south valleys' at the bottom)
LANDS = {
    "head": ["Vail", "Copper Mountain", "Red Cliff", "Breckenridge"],            # the valley's far end: its home town
    "stair": ["Shrine Pass", "Searle Pass", "Tennessee Pass", "Hoosier Pass"],   # a pass up to the valley's col
    "mere": ["Back Bowls", "Officers Gulch", "Minturn", "Peak 8"],              # the middle of the valley
    "fort": ["Riva Ridge", "Mount Royal", "Battle Mountain", "Imperial Bowl"],  # the fortress under the col
    "ford": ["Lionshead", "Frisco", "Beaver Creek", "Dillon"],                 # on the lake, across from the next valley
}                                                                            # (Frisco to Dillon: Lake Dillon, truly)
ROOF = {"ncol": "Vail Pass", "camp": "Camp Hale", "scol": "Fremont Pass"}  # the road over the top
# the land ids: fixed, whatever the names (the first names' ids; the draft's tie-breaks and the tables stand on them)
IDS = {
    "head": ["vail", "coppermountain", "minturn", "breckenridge"],
    "stair": ["shrinepass", "fremontpass", "tennesseepass", "hoosierpass"],
    "mere": ["lionshead", "officersgulch", "redcliff", "peak8"],
    "fort": ["rivaridge", "mountroyal", "battlemountain", "imperialbowl"],
    "ford": ["backbowls", "frisco", "beavercreek", "dillon"],
}
ROOF_IDS = {"ncol": "vailpass", "camp": "camphale", "scol": "boreaspass"}

# the valley's roads; and its traits
INSIDE = [("head", "stair"), ("head", "mere"), ("head", "ford"), ("stair", "mere"), ("stair", "fort"),
          ("mere", "fort"), ("mere", "ford")]
TRAITS = {"stair": ["pass"], "fort": ["fort"]}
ROOF_TRAITS = {"ncol": ["pass"], "camp": ["pass"], "scol": ["pass"]}

# where the lands lie (the NW quarter; seeds for mapgen, in map pixels) and how far each reaches
PTS = {"head": [[300, 420], [510, 390]], "stair": [[810, 370], [1040, 420]], "mere": [[670, 710], [530, 760]],
       "fort": [[1000, 730], [1140, 680]], "ford": [[300, 760]]}
RAD = {"head": 225, "stair": 225, "mere": 220, "fort": 215, "ford": 185}
ROOF_PTS = {"ncol": [[1400, 390], [1400, 650]], "camp": [[1400, 1045]], "scol": [[1400, 1440], [1400, 1700]]}
ROOF_RAD = {"ncol": 225, "camp": 250, "scol": 225}
# the region names on the chart: clear of one another at the fit, and of the tokens
## Each name is written just above its region, its bonus between the name and the region's first tokens: the Divide's
## and the north valleys' in the top margin (spread wide: a name may run past the map's edge, never under a bar), the
## south valleys' on their lake. (A bottom margin would put names under the command bar; the board's names are big
## at this map's fit, so they're short too.)
## (Gore Creek and the Divide are the widest pair on top: pulled apart, Tenmile being short)
LABELS = {"divide": [1440, 160], "gore": [170, 160], "tenmile": [2560, 160], "eagle": [600, 1100],
          "blue": [2200, 1100]}
AT_SEA = list(LABELS)  # all five are written on the water (the margin, the lakes): the chart keeps its ships off them
# how the land looks (game/world3d: terrain.gd, props.gd, world_view.gd read it; no other map has one)
LOOK = {"alpine": 1.0, "snowLine": 112, "treeLine": 96, "glacier": True}
TOP = "divide"  # the region the road over the top is


def build():
    ids = {}
    for part, pids in IDS.items():
        for q, pid in zip(QUARTER, pids):
            ids[(q, part)] = pid
    for r, pid in ROOF_IDS.items():
        ids[("roof", r)] = pid
    assert len(set(ids.values())) == len(ids), "two lands with one id"
    terr = {}
    for part, names in LANDS.items():
        for q, nm in zip(QUARTER, names):
            terr[ids[(q, part)]] = {"name": nm, "region": VALLEY[q], "adjacent": set()}
    for r, nm in ROOF.items():
        terr[ids[("roof", r)]] = {"name": nm, "region": TOP, "adjacent": set()}

    def link(a, b):
        terr[ids[a]]["adjacent"].add(ids[b])
        terr[ids[b]]["adjacent"].add(ids[a])

    for q in QUARTER:
        col = "ncol" if q in ("nw", "ne") else "scol"
        for a, b in INSIDE:
            link((q, a), (q, b))
        link((q, "stair"), ("roof", col))  # the stair climbs to the col...
        link((q, "fort"), ("roof", col))   # ...and the fortress under it looks up at it
    link(("roof", "ncol"), ("roof", "camp"))  # the road over the top: Vail Pass, Camp Hale, Boreas Pass
    link(("roof", "scol"), ("roof", "camp"))
    link(("nw", "ford"), ("sw", "ford"))  # the lake crossings, at the lakes' far ends
    link(("ne", "ford"), ("se", "ford"))
    for q in QUARTER:
        for part, tr in TRAITS.items():
            terr[ids[(q, part)]]["traits"] = tr
    for r, tr in ROOF_TRAITS.items():
        terr[ids[("roof", r)]]["traits"] = tr

    seen, todo = set(), [ids[("roof", "camp")]]
    while todo:
        c = todo.pop()
        if c not in seen:
            seen.add(c)
            todo += list(terr[c]["adjacent"])
    assert len(seen) == len(terr), "not every land can be reached"

    out = {"id": "alps23", "name": NAME, "cards": True,
           "pools": {"2": 26, "3": 22, "4": 18}, "minPlayers": 2, "maxPlayers": 4, "blurb": BLURB,
           "rounds": 10, "startingPool": 26, "dealEach": 5, "pinNeutral": ids[("roof", "camp")], "neutralArmies": 5,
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
           "regionLabels": {r: dict({"x": xy[0], "y": xy[1], "room": 200}, **({"atSea": True} if r in AT_SEA else {}))
                            for r, xy in LABELS.items()}, "look": LOOK}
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
