"""The Globe (v2.8): writes maps/globe47.json and tools/mapgen/globe47.geo.json.

    python tools/mapgen/globe47.py && node tools/mapgen/mapgen.mjs globe47

The world as it stood in 1812, cut into 48 lands of our own (the id says 47: it was named before Prussia joined,
and it stays, as the setup list and the Road know it): the empires and colonies of that year
(New Spain, Rupert's Land, the Sublime Porte (the Porte), the Cape Colony, New Holland, New South Wales, Hindostan,
the Sandwich Islands), not another game's board. What makes it the Globe is its islands. Each one is a
door through an ocean, so no region is a shell with one or two gates:
- the Sandwich Islands join America's Pacific coast (Oregon Country, New Spain: the Manila galleon's
  road) to Japan and the Philippines;
- Iceland joins Rupert's Land to Great Britain and Sweden (the North Atlantic);
- St Helena joins Brazil to Guinea and the Cape Colony (the South Atlantic);
- Mauritius joins Madagascar to Hindostan and New Holland (the Indian Ocean);
- New Zealand joins New South Wales to Chile (the South Pacific).
The Pacific wraps: the map's west edge is its east edge, so the Sandwich Islands sit by America on the
left and their crossings to Japan and the Philippines leave the left edge and arrive on the right, as
do Russian America's to Kamchatka and Chile's to New Zealand (WRAP, below; mapgen draws each as two
dashed halves running off opposite edges, and map_art.gd's `toward` aims a march across the seam).

Every name is here, at the top. The land ids are fixed (the keys of LANDS): the AI's draft breaks its
ties in the order of the ids, and the fairness tables in docs/v28/map.md stand on them, so a rename
changes the name only. Names: the polity or the place as it was called in 1812, spelt as it was
spelt then where that spelling is still read (Hindostan, Rupert's Land, the Canadas' Canada), and as
it is spelt now for the ground itself (Kamchatka, Madagascar).
"""
import json
import os

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
W, H = 3400, 1800

MAP_ID = "globe47"
NAME = "The Globe"
BLURB = "The world of 1812: islands make every ocean a door, and the Pacific wraps."
MAX_PLAYERS = 5  # 6 once the game has a sixth seat (engine/setup.gd SEAT_IDS, style.gd SEATS)
# id: (name, worth, terrain, chart colour). The worths are set from tools/study/alps.gd (docs/v28/map.md): North
# America 4 made it a fortress (its holder's capital won 46 of 60 four-seat wars), the middle three are worth more
# for being open on every side
REGIONS = {
    "america": ("North America", 3, "forest", "#6f8f5a"),
    "southamerica": ("South America", 2, "coast", "#c98f4a"),
    "europe": ("Europe", 5, "moor", "#5a7aa8"),
    "porte": ("The Porte", 4, "desert", "#b5544a"),  # the Sublime Porte: 1812 English said "the Porte"
    "africa": ("Africa", 3, "grass", "#cdb05a"),
    "asia": ("Asia", 5, "mountain", "#8a6fa8"),
    "southseas": ("Oceania", 2, "coast", "#4f9a96"),  # Malte-Brun named it Océanie in 1812
}
# id: (name, region, seed points in map pixels, reach); the ids are fixed, whatever the names
LANDS = {
    # North America: the Republic, British North America, Russian America, New Spain
    "russianamerica": ("Russian America", "america", [[320, 230], [450, 250]], 150),
    "oregon": ("Oregon Country", "america", [[420, 420], [430, 640]], 150),
    "rupertsland": ("Rupert's Land", "america", [[700, 230], [920, 250]], 180),
    "canada": ("Canada", "america", [[930, 500]], 160),
    "louisiana": ("Louisiana", "america", [[660, 520], [650, 760]], 160),
    "newengland": ("New England", "america", [[1120, 560]], 135),
    "virginia": ("Virginia", "america", [[970, 790]], 160),
    "newspain": ("New Spain", "america", [[500, 920], [660, 1050]], 165),
    # South America: the Spanish viceroyalties and Portuguese Brazil
    "newgranada": ("New Granada", "southamerica", [[840, 1190]], 160),
    "peru": ("Peru", "southamerica", [[750, 1410]], 150),
    "brazil": ("Brazil", "southamerica", [[1060, 1340], [1010, 1210]], 175),
    "chile": ("Chile", "southamerica", [[690, 1560], [660, 1700]], 105),
    "laplata": ("Río de la Plata", "southamerica", [[920, 1610]], 155),
    # Europe, in the year of Moscow
    "iceland": ("Iceland", "europe", [[1340, 210]], 75),
    "britain": ("Great Britain", "europe", [[1515, 320], [1540, 440]], 80),
    "sweden": ("Sweden", "europe", [[1830, 190], [1890, 320]], 125),
    "spain": ("Spain", "europe", [[1480, 790]], 140),
    "france": ("France", "europe", [[1740, 600]], 145),
    "italy": ("Italy", "europe", [[1860, 740], [1915, 870]], 95),
    "prussia": ("Prussia", "europe", [[2000, 420]], 130),
    "austria": ("Austria", "europe", [[2010, 640]], 140),
    "russia": ("Russia", "europe", [[2230, 360], [2380, 330], [2300, 560], [2480, 620]], 170),
    # The Sublime Porte: the Ottoman Sultan's lands and those that owe him tribute
    "rumelia": ("Rumelia", "porte", [[2120, 770]], 125),
    "anatolia": ("Anatolia", "porte", [[2330, 800]], 130),
    "syria": ("Syria", "porte", [[2330, 1000]], 120),
    "egypt": ("Egypt", "porte", [[2100, 1040]], 140),
    "arabia": ("Arabia", "porte", [[2440, 1210]], 150),
    "barbary": ("Barbary", "porte", [[1640, 1050], [1860, 1070]], 135),
    # Africa
    "guinea": ("Guinea", "africa", [[1720, 1290]], 165),
    "congo": ("Congo", "africa", [[1950, 1440]], 165),
    "abyssinia": ("Abyssinia", "africa", [[2210, 1300]], 150),
    "cape": ("Cape Colony", "africa", [[2010, 1680]], 140),
    "madagascar": ("Madagascar", "africa", [[2300, 1570], [2320, 1680]], 62),
    "sthelena": ("St Helena", "africa", [[1430, 1600]], 55),
    "mauritius": ("Mauritius", "africa", [[2560, 1560]], 55),
    # Asia
    "persia": ("Persia", "asia", [[2640, 910], [2710, 760]], 160),
    "siberia": ("Siberia", "asia", [[2660, 320], [2880, 280]], 185),
    "kamchatka": ("Kamchatka", "asia", [[3170, 230]], 130),
    "china": ("China", "asia", [[2900, 560], [2980, 790], [2900, 960]], 170),
    "japan": ("Japan", "asia", [[3235, 560], [3280, 690]], 62),
    "hindostan": ("Hindostan", "asia", [[2750, 1110], [2790, 1260]], 125),
    "siam": ("Siam", "asia", [[2990, 1120]], 105),
    # The South Seas
    "philippines": ("Philippines", "southseas", [[3240, 1030], [3260, 1110]], 60),
    "java": ("Java", "southseas", [[3030, 1360]], 95),
    "newholland": ("New Holland", "southseas", [[2850, 1600]], 160),
    "newsouthwales": ("New South Wales", "southseas", [[3070, 1620]], 135),
    "newzealand": ("New Zealand", "southseas", [[3290, 1440], [3315, 1540]], 52),
    "sandwich": ("Sandwich Islands", "southseas", [[85, 820]], 60),
}
# the coastlines a player knows, drawn as chains of discs ([x, y, reach] each; mapgen.mjs): North America's Hudson Bay,
# Florida and the Gulf, Mexico narrowing to the isthmus; South America's bulge and taper to the Horn, Chile a strip;
# Africa's western bulge, the Horn and the taper to the Cape, Madagascar off it; the Mediterranean between; India's
# wedge; New Holland's block; Scandinavia round the Baltic, Italy's boot, the Black Sea between Russia and Anatolia,
# Japan's arc. A land here is drawn from these, not from its points above (which stay its rough place)
OUTLINE = {
    "russianamerica": [[230, 200, 95], [340, 190, 110], [450, 230, 100], [180, 290, 55], [120, 330, 35]],
    "rupertsland": [[590, 210, 115], [720, 160, 100], [860, 150, 100], [990, 200, 95], [1050, 320, 80], [620, 330, 85]],
    "canada": [[870, 500, 95], [980, 470, 95], [1060, 430, 70], [1080, 530, 70], [800, 560, 80]],
    "oregon": [[400, 410, 100], [430, 540, 105], [440, 680, 95]],
    "louisiana": [[640, 500, 105], [690, 620, 115], [720, 750, 105], [770, 860, 60]],
    "virginia": [[1010, 700, 95], [970, 810, 100], [860, 760, 80], [1010, 900, 60], [1040, 960, 42], [1050, 1010, 30]],
    "newengland": [[1110, 570, 85], [1170, 510, 60]],
    "newspain": [[470, 860, 95], [600, 850, 80], [560, 940, 100], [640, 1020, 90], [720, 1080, 65], [780, 1120, 45], [420, 940, 45]],
    "newgranada": [[800, 1170, 85], [880, 1160, 95], [970, 1190, 85], [860, 1240, 80]],
    "brazil": [[1040, 1250, 110], [1130, 1300, 100], [1060, 1380, 120], [1010, 1490, 100], [950, 1380, 90]],
    "peru": [[760, 1320, 95], [790, 1430, 100], [860, 1350, 80]],
    "laplata": [[920, 1560, 100], [900, 1650, 85], [860, 1730, 55], [830, 1780, 30]],
    "chile": [[760, 1520, 60], [780, 1610, 55], [790, 1690, 45], [800, 1750, 30]],
    "sweden": [[1800, 260, 70], [1850, 170, 75], [1920, 110, 70], [2000, 140, 60], [1890, 320, 62], [1860, 245, 80]],
    "italy": [[1840, 720, 62], [1880, 800, 55], [1920, 875, 48], [1950, 935, 34]],
    "russia": [[2230, 360, 170], [2390, 330, 185], [2100, 220, 80], [2260, 520, 110], [2180, 620, 90], [2460, 600, 110]],
    "anatolia": [[2280, 820, 90], [2380, 830, 95], [2470, 800, 70]],
    "japan": [[3205, 520, 46], [3240, 600, 52], [3265, 680, 46], [3240, 755, 36]],
    "spain": [[1440, 760, 105], [1540, 780, 105], [1500, 860, 75]],
    "france": [[1700, 560, 105], [1790, 610, 105], [1730, 690, 75], [1640, 700, 70], [1820, 520, 80]],
    "rumelia": [[2090, 740, 100], [2150, 800, 85], [2130, 870, 50]],
    "barbary": [[1540, 1040, 80], [1640, 1010, 95], [1760, 1000, 100], [1880, 1020, 95]],
    "egypt": [[2010, 1030, 95], [2110, 1020, 100], [2150, 1110, 85]],
    "arabia": [[2370, 1120, 95], [2460, 1180, 110], [2520, 1250, 70]],
    "guinea": [[1560, 1150, 95], [1660, 1170, 115], [1720, 1290, 120], [1820, 1270, 100], [1590, 1240, 70], [1820, 1160, 75]],
    "congo": [[1900, 1420, 105], [2000, 1460, 120], [2120, 1490, 100], [1980, 1550, 90], [1990, 1320, 95], [1940, 1200, 80]],
    "abyssinia": [[2130, 1210, 100], [2230, 1270, 105], [2330, 1320, 75], [2420, 1335, 45], [2190, 1380, 90]],
    "cape": [[2030, 1660, 105], [2100, 1600, 85], [2010, 1740, 60]],
    "madagascar": [[2280, 1590, 55], [2300, 1680, 50]],
    "hindostan": [[2700, 1060, 100], [2790, 1090, 105], [2760, 1190, 90], [2770, 1280, 60], [2780, 1350, 32]],
    "siam": [[2990, 1060, 90], [2900, 1020, 70], [3010, 1160, 80], [3020, 1250, 45]],
    "java": [[2980, 1350, 70], [3070, 1370, 60]],
    "newholland": [[2800, 1580, 110], [2850, 1680, 105], [2930, 1590, 100], [2960, 1690, 90]],
    "newsouthwales": [[3060, 1580, 100], [3100, 1690, 95], [3050, 1500, 50]],
}

GROW = {"america": 1.3, "southamerica": 1.22, "africa": 1.12, "porte": 1.1, "europe": 1.12, "asia": 1.08, "southseas": 1.1}  # so neighbours meet

# where each region's name is written (the board writes them big on a map this wide: placed by hand so no two meet
# and none runs over another region)
## (at Large text the names stand a sixth bigger against the chart: North America's then reaches x 1470 and the top
## row must sit below the bar; the chart's ships keep off the five that run out over the water, atSea)
LABELS = {"america": [650, 200], "europe": [1890, 200], "asia": [2870, 200], "porte": [2000, 965],
          "africa": [2090, 1560], "southamerica": [850, 1470], "southseas": [2960, 1480]}
AT_SEA = ["america", "europe", "asia", "porte", "africa", "southamerica", "southseas"]  
REACH = 1.3  # every land but the islands reaches this much further than its figure above, so a continent's lands meet

# the roads, land and sea (mapgen makes a border where two lands touch, a dashed sea lane where they don't)
ROADS = [
    # North America
    ("russianamerica", "oregon"), ("russianamerica", "rupertsland"), ("oregon", "rupertsland"), ("oregon", "louisiana"),
    ("oregon", "newspain"), ("rupertsland", "louisiana"), ("rupertsland", "canada"), ("canada", "louisiana"),
    ("canada", "newengland"), ("newengland", "virginia"), ("virginia", "louisiana"), ("louisiana", "newspain"),
    # South America, and the isthmus
    ("newspain", "newgranada"), ("newgranada", "peru"), ("newgranada", "brazil"), ("peru", "brazil"), ("peru", "chile"),
    ("peru", "laplata"), ("chile", "laplata"), ("brazil", "laplata"),
    # Europe
    ("iceland", "britain"), ("iceland", "sweden"), ("britain", "sweden"), ("britain", "france"), ("britain", "spain"),
    ("spain", "france"), ("france", "italy"), ("france", "austria"), ("italy", "austria"), ("austria", "russia"),
    ("sweden", "russia"), ("prussia", "france"), ("prussia", "austria"), ("prussia", "russia"), ("prussia", "sweden"),
    # the Porte, and its edges with Europe, Africa and Asia
    ("spain", "barbary"), ("italy", "barbary"), ("italy", "rumelia"), ("austria", "rumelia"), ("russia", "rumelia"),
    ("rumelia", "anatolia"), ("anatolia", "syria"), ("syria", "egypt"), ("syria", "arabia"), ("egypt", "arabia"),
    ("egypt", "barbary"), ("barbary", "guinea"), ("egypt", "abyssinia"), ("arabia", "abyssinia"),
    ("russia", "persia"), ("anatolia", "persia"), ("syria", "persia"), ("arabia", "persia"),
    # Africa
    ("guinea", "congo"), ("congo", "abyssinia"), ("congo", "cape"), ("cape", "madagascar"),
    # Asia
    ("russia", "siberia"), ("persia", "hindostan"), ("persia", "china"), ("siberia", "china"), ("siberia", "kamchatka"),
    ("kamchatka", "japan"), ("china", "japan"), ("china", "hindostan"), ("china", "siam"), ("hindostan", "siam"),
    # the South Seas
    ("siam", "java"), ("china", "philippines"), ("philippines", "java"), ("java", "newholland"),
    ("newholland", "newsouthwales"), ("newsouthwales", "newzealand"),
    # the island doors (each gives an ocean a way through)
    ("rupertsland", "iceland"),                                         # the North Atlantic
    ("newengland", "britain"),                                          # the Atlantic: the Royal Navy's road to Boston
    ("brazil", "sthelena"), ("sthelena", "guinea"), ("sthelena", "cape"),  # the South Atlantic
    ("brazil", "guinea"),  # the Atlantic's narrows, bulge to bulge: without it South America was a fortress at 5 seats
    ("madagascar", "mauritius"), ("mauritius", "hindostan"), ("mauritius", "newholland"),  # the Indian Ocean
    ("oregon", "sandwich"), ("newspain", "sandwich"),                   # the Pacific's American side...
    ("sandwich", "japan"), ("sandwich", "philippines"),                 # ...and across the seam to Asia
    ("russianamerica", "kamchatka"),                                    # the Bering Strait, across the seam
    ("chile", "newzealand"),                                            # the South Pacific, across the seam
]
# the crossings that leave one edge of the map and arrive on the other (the Pacific wraps)
WRAP = [("sandwich", "japan"), ("sandwich", "philippines"), ("russianamerica", "kamchatka"), ("chile", "newzealand")]
# tokens set by hand (mapgen's geo.anchorAt), so every land's name is whole on the chart at the fit (probe v28m):
# New Holland's west of the land's middle (x 2858 ran its name into New South Wales's), and Chile's and Río de la
# Plata's apart (912 and 772 ran theirs together)
ANCHOR_AT = {"newholland": [2760, 1630], "chile": [750, 1600], "laplata": [976, 1580]}


def build():
    terr = {t: {"name": v[0], "region": v[1], "adjacent": set()} for t, v in LANDS.items()}
    for a, b in ROADS:
        assert a in terr and b in terr, (a, b)
        assert b not in terr[a]["adjacent"], ("twice", a, b)
        terr[a]["adjacent"].add(b)
        terr[b]["adjacent"].add(a)
    for a, b in WRAP:
        assert b in terr[a]["adjacent"], ("a wrap that isn't a road", a, b)
    names = [v["name"] for v in terr.values()]
    assert len(set(names)) == len(names), "two lands with one name"
    seen, todo = set(), ["france"]
    while todo:
        c = todo.pop()
        if c not in seen:
            seen.add(c)
            todo += list(terr[c]["adjacent"])
    assert len(seen) == len(terr), "not every land can be reached: %s" % sorted(set(terr) - seen)

    n = len(terr)
    out = {"id": MAP_ID, "name": NAME, "cards": True,
           "pools": {"2": 30, "3": 32, "4": 27, "5": 24, "6": 21}, "minPlayers": 2, "maxPlayers": MAX_PLAYERS,
           "blurb": BLURB, "rounds": 12, "startingPool": 30, "dealEach": 14, "pinNeutral": "",
           "neutralLeftover": True, "neutralLeftoverArmies": 2,
           "regionNames": {r: v[0] for r, v in REGIONS.items()},
           "regionBonus": {r: v[1] for r, v in REGIONS.items()},
           "regionTerrain": {r: v[2] for r, v in REGIONS.items()},
           "regionColors": {r: v[3] for r, v in REGIONS.items()},
           "territories": {}}
    for t in sorted(terr):
        d = terr[t]
        out["territories"][t] = {"name": d["name"], "region": d["region"], "adjacent": sorted(d["adjacent"])}
    with open(os.path.join(ROOT, "maps", MAP_ID + ".json"), "w", newline="\n", encoding="utf-8") as f:
        f.write(json.dumps(out, indent=1, ensure_ascii=False) + "\n")

    geo = {"width": W, "height": H, "seed": 1812, "radius": 160, "gap": 24, "warp": {"amp": 44, "scale": 0.0036},
           "coast": {"amp": 0.24, "scale": 0.005}, "minLake": 1500, "territories": {},
           "wrap": [list(p) for p in WRAP], "look": {"step": 4},  # the land a cell to 4 map px (terrain.gd step_for)
           "anchorAt": ANCHOR_AT,
           "regionLabels": {r: dict({"x": xy[0], "y": xy[1], "room": 200}, **({"atSea": True} if r in AT_SEA else {}))
                            for r, xy in LABELS.items()}}
    for t, v in LANDS.items():
        pts = [[x, y, round(r * GROW.get(v[1], 1.0))] for x, y, r in OUTLINE[t]] if t in OUTLINE else v[2]
        geo["territories"][t] = {"pts": pts, "r": round(v[3] * (REACH if v[3] >= 100 else 1.0))}
    with open(os.path.join(ROOT, "tools", "mapgen", MAP_ID + ".geo.json"), "w", newline="\n") as f:
        f.write(json.dumps(geo, indent=1) + "\n")
    edges = sum(len(d["adjacent"]) for d in terr.values()) // 2
    print("%s: %d lands, %d roads (%d across the seam); regions %s" % (MAP_ID, n, edges, len(WRAP),
          ", ".join("%s %d" % (REGIONS[r][0], sum(1 for d in terr.values() if d["region"] == r)) for r in REGIONS)))


if __name__ == "__main__":
    build()
