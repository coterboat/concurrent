#!/usr/bin/env python3
"""v2.8.6, the assets lane (cloud run 1210): art and sound for the moments v2.8's playtests added faster than their
assets followed (docs/v28/assets-audit.md has the list, ranked by how often a player meets each one).

Every batch is generated into `cloud-review/<batch>/` (tracked, so the owner's machine gets it with a pull) and
brought into the review table with `--import`, which copies it to `review/<batch>/` (gitignored, where
tools/review/review.py looks). Nothing is installed by this script on its own: Install is the table's button, and
it copies only what the owner accepted. Several assets here have no place in the game yet (the rank boards, the
postings' emblems, the endings by the way the war was won, the stingers, the Road's march): each item's text says
which file of game code would read it, and installing one before that hook exists changes nothing on screen.

    python3 tools/ludo/v28x_content.py --cost [batch…]     # what a run would spend (free)
    python3 tools/ludo/v28x_content.py --make [batch…]     # generate what's missing (resumable), then --batch
    python3 tools/ludo/v28x_content.py --batch [batch…]    # rebuild cloud-review/<batch>/ from the raw takes
    python3 tools/ludo/v28x_content.py --import [batch…]   # copy cloud-review/<batch> into review/ (keeps verdicts)
    python3 tools/ludo/v28x_content.py --install --batch-name <batch> [--dry-run]   # the table's button

Ludo's own output lands in review/<batch>/raw (gitignored). The charged calls are kept in this lane's own ledger,
cloud-review/ludo_ledger_1210.json (the lane may not touch assets/; merge it into assets/ludo_ledger.json at will:
the entries have the same shape). Prompts follow docs/PROMPTING.md. On the PC `python3` is the Store's stub: use
`python`.
"""
import json
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
CLOUD = os.path.join(ROOT, "cloud-review")
LEDGER = os.path.join(CLOUD, "ludo_ledger_1210.json")
FFMPEG = shutil.which("ffmpeg") or "/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg"

ICON = "%s, bold dark outline, isolated on plain white background"

# ---------------------------------------------------------------------------------------------------------------
# The rank boards (game/ui/rank_badge.gd draws them in code: navy cloth, gold lace, the rank's device)
# ---------------------------------------------------------------------------------------------------------------
RANK_DEVICE = {
    "ensign": "a single narrow band of gold lace across it",
    "lieutenant": "one embroidered gold five-pointed star",
    "captain": "two embroidered gold five-pointed stars",
    "major": "one embroidered gold royal crown",
    "colonel": "an embroidered gold royal crown above one gold star",
    "brigadier": "an embroidered gold royal crown above two gold stars",
    "general": "two crossed gold sabres",
    "marshal": "two crossed field marshal's batons inside a gold laurel wreath",
}
RANK_NAME = {k: k.capitalize() for k in RANK_DEVICE}
GENERALS = ("general", "marshal")
RANK_TAKES = {
    ## two stagings: the board as the code draws it, and the period's fringed epaulette
    "a": ("shoulder board", "A single Napoleonic-era officer's shoulder board seen flat from above, upright, a long rounded strap of "
          "deep navy blue wool %s, edged all round with gold lace, a small polished gilt button at its narrow top end, "
          "and on it %s, centred, crisp embroidery, front view"),
    "b": ("fringed epaulette", "A single Napoleonic-era officer's epaulette seen flat from above, upright, its strap of deep navy blue "
          "wool %s with a gilt button at the narrow top and a round crescent at the bottom hung with a full fringe of gold "
          "bullion, and on the crescent %s, centred, crisp embroidery, front view"),
}


def rank_items():
    out = []
    for rid, device in RANK_DEVICE.items():
        cloth = "covered in heavy gold bullion embroidery" if rid in GENERALS else "plain and smooth"
        for t, (label, frame) in RANK_TAKES.items():
            out.append({"key": rid, "take": t, "take_label": label, "kind": "image", "type": "ui_asset", "cutout": True,
                        "aspect": "ar_3_4", "prompt": ICON % (frame % (cloth, device))})
    for (rid, t), (label, prompt) in RANK_EXTRA.items():
        out.append({"key": rid, "take": t, "take_label": label, "kind": "image", "type": "ui_asset", "cutout": True,
                    "aspect": "ar_3_4", "prompt": ICON % prompt})
    return out


## the second look (the director's cold review): a third take where both were weak at the one thing the rank is for
RANK_EXTRA = {
    ("ensign", "c"): ("shoulder board, the lace made plain",
                      "A single Napoleonic-era officer's shoulder board seen flat from above, upright, a long rounded strap of deep "
                      "navy blue wool, edged all round with gold lace, a small polished gilt button at its narrow top end, and "
                      "across its middle one broad flat horizontal band of bright gold lace from edge to edge, nothing else on it, front view"),
    ("general", "c"): ("shoulder board, the sabres made plain",
                       "A single Napoleonic-era general's shoulder board seen flat from above, upright, a long rounded strap of deep "
                       "navy blue wool edged with a thick twisted gold cord, a gilt button at its narrow top end, and on its plain "
                       "navy centre two bold gold cavalry sabres crossed in an X, blades curving up, hilts down, clearly separate "
                       "from the edging, front view"),
    ("colonel", "c"): ("fringed epaulette, no crescent moon",
                       "A single Napoleonic-era officer's epaulette seen flat from above, upright, its strap of deep navy blue wool "
                       "with a gilt button at the narrow top and a round navy pad at the bottom hung with a full fringe of gold "
                       "bullion, and on the round pad an embroidered gold royal crown above one gold star, centred, front view"),
}


# ---------------------------------------------------------------------------------------------------------------
# The Road's postings (game/tour/tour.gd POSTINGS[i]["icon"]: today a borrowed order icon each)
# ---------------------------------------------------------------------------------------------------------------
POSTING = {
    ## id: (what it is, emblem A, emblem B)
    "first_command": ("I First Command: win your first war (borrows the flag)",
                      "A young officer's sabre in its scabbard crossed with a rolled parchment commission tied with a red ribbon and a red wax seal",
                      "A crimson regimental colour on a pike, newly unfurled, its gold fringe catching the light, a drum at its foot"),
    "open_door": ("II The Open Door: punish the walk-in (borrows the march boot)",
                  "A heavy iron-studded oak door standing half open, a shaft of warm light falling through it onto flagstones",
                  "A marching soldier's black boot stepping over a threshold of an open wooden gate"),
    "company_ledger": ("III The Company's Ledger: keep a region to the end (borrows the coins)",
                       "An open leather-bound account ledger with columns of figures, a quill pen across it and a small stack of gold coins",
                       "A closed leather ledger fastened with a brass clasp, a gold coin and a brass key resting on it"),
    "highford": ("IV The Pass at Highford: hold a pass against the odds (borrows the pass)",
                 "A narrow stone bridge over a mountain ford between two rocky crags, a small crimson flag planted on the bridge",
                 "A low stone breastwork across a narrow rocky mountain pass, a musket and a crimson flag behind it"),
    "crown_for_taking": ("V A Crown for the Taking: win a Capital war (borrows the crown)",
                         "A gold royal crown set on a crimson velvet cushion with gold tassels",
                         "A gold royal crown resting on top of a military drum"),
    "duel": ("VI The Duel: beat a hard commander, one against one (borrows the attack)",
             "Two cavalry sabres crossed blade to blade, a leather gauntlet hanging between them",
             "Two flintlock duelling pistols crossed, their barrels pointing up"),
    "sealed_orders": ("VII Sealed Orders: carry out secret orders (borrows the scroll)",
                      "A folded military dispatch tied with black ribbon and sealed with a large red wax seal stamped with a star",
                      "A dispatch rider's leather satchel with a sealed letter sticking out of it, red wax seal"),
    "third_of_map": ("VIII A Third of the Map: win a war begun from behind (borrows the shield)",
                     "A rolled campaign map partly open with a pair of brass map dividers standing on it",
                     "A torn corner of a parchment campaign map with a red pin pushed into it"),
    "crown_besieged": ("IX The Crown Besieged: outlast a coalition (borrows the fort)",
                       "A gold crown inside a ring of star-shaped stone fortress walls seen from above",
                       "A gold crown on a stone rampart with three enemy cannons pointed at it from three sides"),
    "baton": ("X The Marshal's Baton: beat the three hard commanders together (borrows the horn)",
              "A field marshal's baton of deep blue velvet studded with small gold stars, gold end caps, lying diagonally",
              "A field marshal's baton of deep blue velvet studded with gold stars, held upright in a white-gloved fist"),
    "quarrel": ("Far: The Quarrel: let two rivals bleed each other (borrows the skull)",
                "Two rival battle standards, one blue and one green, their poles crossed and splintering where they clash",
                "Two snarling hunting dogs fighting over a gold crown between them"),
    "treaty": ("Far: The Treaty: win with one hand tied (borrows the book)",
               "A treaty parchment with two red wax seals and a ribbon, a quill pen across it",
               "A treaty parchment bound with a red cord, one of its two wax seals cracked in half"),
    "crown_retaken": ("Far: The Crown Retaken: come back from a fallen capital (borrows the recruit)",
                      "A dented gold crown held high in a soldier's gauntleted fist",
                      "A dented gold crown lifted out of rubble and broken stones"),
    "long_retreat": ("Far: The Long Retreat: give ground, keep what matters (borrows the hourglass)",
                     "A tattered crimson regimental colour on a broken pole planted in snow, a line of footprints leading away",
                     "An hourglass half run out standing in snow beside a fallen soldier's shako"),
    "ocean_road": ("Far: The Ocean Road: win across the oceans, in any weather (borrows the port)",
                   "A ship of the line under full sail on a compass rose",
                   "A ship of the line under full sail heeling in a storm wave, lightning above"),
}


def posting_items():
    out = []
    for pid, (_, a, b) in POSTING.items():
        for t, subject in (("a", a), ("b", b)):
            out.append({"key": pid, "take": t, "take_label": "take " + t.upper(), "kind": "image", "type": "icon",
                        "cutout": True, "prompt": ICON % subject})
    return out


# ---------------------------------------------------------------------------------------------------------------
# The endings, by the way the war was won (game/ui/game_over.gd: assets/art/victory|defeat.webp for all five)
# ---------------------------------------------------------------------------------------------------------------
ENDING = {
    "capitals_victory": ("A Capital war won: the crowns held a round",
                         ["Inside a captured enemy palace throne room at golden evening light, our crimson-and-gold imperial "
                          "standards hung from the gallery, grenadiers in tall bearskins and crimson coats presenting arms in two "
                          "ranks, three gold crowns set side by side on the steps of the empty throne, smoke drifting through the "
                          "tall broken windows, triumphant",
                          "The great square before a conquered capital's cathedral at sunset, our crimson-and-gold standard raised "
                          "over the palace gate, columns of infantry in crimson coats and white crossbelts marching in under a "
                          "triumphal arch, three royal crowns carried before them on cushions by mounted officers, cheering crowds, "
                          "cannon smoke, triumphant",
                          "A marshal in a crimson coat with gold epaulettes standing on the battlements of a captured citadel at "
                          "dawn, one gloved hand resting on a gold crown set on the parapet, our crimson-and-gold standard "
                          "streaming above him, the enemy city spread out below with its own banners torn down, triumphant"]),
    "capitals_defeat": ("A Capital war lost: a rival held the crowns",
                        ["Our own palace throne room at night, the enemy's dark blue standards hung over ours, our torn crimson-and-gold "
                         "standard trampled on the marble floor, enemy grenadiers in blue coats guarding the throne where a gold crown "
                         "sits on the seat, firelight through the broken windows, sombre",
                         "Our capital's walls breached at dusk, a column of enemy infantry in blue coats pouring through the burning "
                         "gate, an enemy officer holding up our gold crown on the point of his sword, our crimson standard fallen in "
                         "the rubble, smoke and embers, sombre"]),
    "orders_victory": ("A Secret-orders war won: the orders carried out",
                       ["A field commander's tent at night lit by one lantern, a dispatch of secret orders lying open on a campaign "
                        "table beside a broken red wax seal and a map with every objective circled in red, through the open tent "
                        "flap our crimson-and-gold standard flies over a taken hilltop fortress in the dawn, triumphant",
                        "A dispatch rider in a crimson hussar's uniform galloping up a hill road at dawn toward our victorious army "
                        "drawn up in lines, a sealed letter held high in his hand, our crimson-and-gold standards over the taken "
                        "town behind him, triumphant",
                        "An officer in a crimson coat holding open a letter with a broken red wax seal, standing on a hilltop "
                        "beside our planted crimson-and-gold standard, below him the very bridge, town and fort the orders named, all "
                        "flying our colours, golden morning light, triumphant"]),
    "orders_defeat": ("A Secret-orders war lost: a rival's orders carried out",
                      ["A captured courier's satchel lying in the mud of a rainy road, our sealed orders spilled from it with the red "
                       "wax seal broken, an enemy officer in a blue coat on horseback reading them, our crimson column retreating "
                       "in the rain beyond, sombre",
                       "An enemy general in a dark blue coat in our own command tent, pinning his blue flags onto the map at every "
                       "place our secret orders named, his officers smiling, our broken red wax seal on the floor, candlelight, "
                       "sombre"]),
}
FILMS = {
    ## a living painting from the ranked take (first frame = the still, last = the first, as victory_loop/defeat_loop)
    "capitals_victory": "A living oil painting, the camera stays completely still. The standards stir and ripple in a slow breeze "
                        "through the broken windows, smoke drifts gently across the hall, candle and sunset light flicker on the "
                        "gold crowns, the grenadiers stand motionless at present arms. Wind, distant bells and far-off cheering, no music.",
    "orders_victory": "A living oil painting, the camera stays completely still. The lantern flame flickers, the tent flap stirs in "
                      "the wind, the standard over the distant fortress ripples, dawn light slowly brightens. Wind, a lantern's "
                      "hiss, a far bugle call, no music.",
    "capitals_defeat": "A living oil painting, the camera stays completely still. Firelight flickers across the marble, smoke "
                       "rolls slowly through the broken windows, the enemy standards stir, embers drift. Crackling fire, wind, a "
                       "distant tolling bell, no music.",
    "orders_defeat": "A living oil painting, the camera stays completely still. Rain falls steadily, the loose pages stir in the "
                     "wind, the enemy officer's horse shifts and breathes, the retreating column moves slowly away in the rain. Rain, "
                     "wind, a horse's snort, distant drums, no music.",
}


def ending_items():
    out = []
    for key, (_, prompts) in ENDING.items():
        for i, p in enumerate(prompts):
            t = "abc"[i]
            out.append({"key": key, "take": t, "take_label": "take " + t.upper(), "kind": "image", "type": "art",
                        "aspect": "ar_16_9", "prompt": p})
    for (key, t), p in ENDING_EXTRA.items():
        out.append({"key": key, "take": t, "take_label": "take " + t.upper(), "kind": "image", "type": "art",
                    "aspect": "ar_16_9", "prompt": p})
    return out


ENDING_EXTRA = {
    ("capitals_defeat", "c"): "Our capital's palace courtyard at dusk after its fall, a single enemy general in a dark blue coat on a grey "
                              "horse holding our gold crown high on the point of his raised sword, his blue-coated infantry cheering "
                              "around him, our torn crimson-and-gold standard lying in the rubble at his horse's feet, smoke and "
                              "burning gate behind, sombre",
    ("orders_defeat", "c"): "One enemy general in a dark blue coat with gold epaulettes standing alone at a campaign table in our captured "
                            "command tent at night, pushing a blue flag into the last place on the map our secret orders named, our "
                            "broken red wax seal and the opened orders beside his hand, a single candle, our crimson standard folded "
                            "on a chair, sombre",
}


# ---------------------------------------------------------------------------------------------------------------
# Stingers for moments that borrow another moment's sound
# ---------------------------------------------------------------------------------------------------------------
STING = {
    ## name: (seconds, what plays now and where, take A, take B)
    "promotion": (3.0, "the promotion beat on the ending (game_over.gd `_promotion_at`) plays fanfare_order, the order chip's sound",
                  "a short bright military bugle fanfare of four rising notes ending on a held proud note, a single bass drum stroke under the last note, outdoors, one bugle",
                  "a brass military fanfare of trumpets, a quick rising call ending in a bright held chord with a timpani roll, ceremonial, short"),
    "medal_pin": (1.5, "a decoration pinned on the ending plays drum_boom (the battle drum)",
                  "a heavy bronze medal on its ribbon pinned to a wool coat: a small bright metallic clink and the soft snap of a clasp, close up, quiet room",
                  "two metal medals chinking together on a uniform as they are pinned on, a bright small clink, close up"),
    "seal_break": (1.5, "a posting won breaks the next posting's seal on the Road (tour_screen.gd) with `seal`, the order sheet's sealing sound",
                   "a stiff red wax seal snapped by hand on a folded letter, a sharp crack and crumble of wax and the rustle of thick paper opening, close up",
                   "a wax seal cracked open and heavy parchment unfolded on a wooden desk, close up, quiet room"),
    "claim_staked": (2.5, "a claim to the war staked (objective_plate.gd) plays `banner` or `drum_boom`",
                     "a regimental side drum rolls for one second and a large heavy silk flag snaps open in a strong wind, outdoors",
                     "a single deep war drum boom followed by a heavy flag cracking in the wind and a short distant cheer of soldiers"),
    "claim_broken": (2.5, "a claim broken plays the same drum as a claim staked",
                     "a wooden flagpole cracks and splinters and a heavy flag falls to the ground with a thud, a crowd of soldiers gasps",
                     "a heavy timber snapping and crashing down, then a dismayed murmur of many soldiers, outdoors"),
    "seal_warning": (1.5, "the walk-in warning at the seal (seal_warning.gd) plays `walkin`, the report's sting, quieter",
                     "a sentry's warning: a single short urgent bugle note cut off, with one sharp snare drum tap, outdoors",
                     "a small handbell rung twice urgently, then silence, a quiet camp at night"),
    "record_open": (2.0, "the service record opens in silence",
                    "a heavy leather-bound regimental ledger set down on a wooden desk and opened, the creak of its spine and a page turned, quiet room",
                    "a wooden campaign chest unlatched and its lid lifted, medals inside chinking softly, quiet room"),
}


def sting_items():
    out = []
    for name, (secs, _, a, b) in STING.items():
        for t, p in (("a", a), ("b", b)):
            out.append({"key": name, "take": t, "take_label": "take " + t.upper(), "kind": "sfx", "duration": secs,
                        "prompt": p})
    for (name, t), (secs, p) in STING_EXTRA.items():
        out.append({"key": name, "take": t, "take_label": "take " + t.upper(), "kind": "sfx", "duration": secs, "prompt": p})
    return out


## the second look: A and B of the promotion measured alike (spectral likeness 0.98): a third of another kind
STING_EXTRA = {
    ("promotion", "c"): (4.0, "a military side drum roll swelling for one second, then two wooden fifes play a short bright rising "
                              "flourish of six notes ending on a long held note, a bass drum stroke on the last note, outdoors, ceremonial"),
}


# ---------------------------------------------------------------------------------------------------------------
# The Road's own music (the Road and the record play on under the title's menu theme)
# ---------------------------------------------------------------------------------------------------------------
ROAD_MUSIC = [
    ("a", "menu theme as fife and drum", {"kind": "audio_transform", "sample_file": "assets/audio/music/menu.mp3", "strength": 0.6,
     "duration": 90, "prompt": "the same melody played as a period fife and drum corps march, wooden fifes carrying the tune over snare and bass drums, steady walking tempo, around 1800, outdoors"}),
    ("b", "menu theme in the map room", {"kind": "audio_transform", "sample_file": "assets/audio/music/menu.mp3", "strength": 0.55,
     "duration": 90, "prompt": "the same melody, intimate and reflective, a small chamber group of harpsichord, solo violin and a soft field drum, a general's map room at night, around 1800"}),
    ("c", "a new march", {"kind": "music", "duration": 90,
     "prompt": "a stately period military march of the Napoleonic era for fifes and drums with a solo bugle answering, measured walking tempo, proud and a little weary, a long campaign road, instrumental"}),
]


def music_items():
    out = []
    for t, label, a in ROAD_MUSIC:
        d = dict(a)
        d.update({"key": "road", "take": t, "take_label": label})
        out.append(d)
    return out


# ---------------------------------------------------------------------------------------------------------------
# The batches
# ---------------------------------------------------------------------------------------------------------------
BATCHES = {
    "v28x_ranks": {"title": "v2.8.6 assets lane: the rank boards (Ensign to Marshal)", "items": rank_items,
                   "label": lambda k: "Rank: %s" % RANK_NAME[k], "group": "Ranks",
                   "what": lambda k: "The %s's board, worn on the title, the roster, the setup card, the ending's promotion and "
                                     "the service record's ladder. game/ui/rank_badge.gd draws it in code today: it needs a few "
                                     "lines there to show a picture when one is installed." % RANK_NAME[k],
                   "target": "assets/ranks/%s.webp", "prep": "board"},
    "v28x_postings": {"title": "v2.8.6 assets lane: an emblem for each of the Road's fifteen postings", "items": posting_items,
                      "label": lambda k: "Posting: %s" % POSTING[k][0].split(":")[0], "group": "Postings",
                      "what": lambda k: "%s. Its station on the Road's chart and its page. game/tour/tour.gd names an icon per "
                                        "posting: point it at posting_%s once one is installed." % (POSTING[k][0], k),
                      "target": "assets/icons/posting_%s.png", "prep": "icon"},
    "v28x_endings": {"title": "v2.8.6 assets lane: the ending's painting by the way the war was won", "items": ending_items,
                     "label": lambda k: "Ending: %s" % ENDING[k][0], "group": "Endings",
                     "what": lambda k: "%s. Every ending shows victory.webp or defeat.webp today (game_over.gd); it would pick "
                                       "this one by session.config['victory'] once a few lines there read it." % ENDING[k][0],
                     "target": "assets/art/%s.webp", "prep": "painting"},
    "v28x_stingers": {"title": "v2.8.6 assets lane: stingers for moments that borrow another's sound", "items": sting_items,
                      "label": lambda k: "Sound: %s" % k.replace("_", " "), "group": "Stingers",
                      "what": lambda k: "Today %s. Audio.has_sfx('%s') lets the caller fall back until it's installed." % (STING[k][1], k),
                      "target": "assets/audio/sfx/%s.mp3", "prep": "sfx"},
    "v28x_music": {"title": "v2.8.6 assets lane: a march for the Marshal's Road", "items": music_items,
                   "label": lambda k: "Music: the Road", "group": "Music",
                   "what": lambda k: "The Road's screen and the service record play on under the title's menu theme. A mood "
                                     "'road' in Audio.PLAYLISTS would play this there.", "target": "assets/audio/music/road.mp3",
                   "prep": "music"},
}
FILM_BATCH = "v28x_endings"
OTHER_BATCHES = ["v28x_voices"]  ## made by tools/elevenlabs/el_v28x.py; imported and drawn here

## docs/v28/concepts.md: one picture per idea, for the owner to say yes or no to (none of it is in the game)
CONCEPTS = {
    "road_map": "A painted campaign map of a whole imaginary continent on an old parchment spread across a general's table, a "
                "winding red road drawn across it linking ten small painted vignettes of places: an isthmus, a ring of islands, "
                "a mountain pass, a walled capital, a coastal port, each vignette a tiny scene with soldiers in crimson coats, "
                "brass dividers and a candle at the edge, warm lamplight, seen from above",
    "aging_commander": "Three oil portraits of the same officer hung side by side in gilt frames on a dark panelled wall: on the left a "
                       "young ensign of twenty in a plain crimson coat carrying the colours, in the middle the same man at forty as a "
                       "colonel with gold epaulettes and a scar on his cheek, on the right the same man grey-haired at sixty as a "
                       "field marshal in a gold-embroidered crimson coat holding a baton, the same face aging",
    "baton_ceremony": "A grand palace hall lined with grenadiers in tall bearskins presenting arms, an emperor in a white and gold "
                      "uniform handing a blue velvet field marshal's baton studded with gold stars to a kneeling officer in a crimson "
                      "coat, crimson-and-gold standards dipped in salute, golden light through tall windows, triumphant",
    "medal_coat": "A crimson officer's coat on a tailor's stand in a candlelit room, its breast covered in rows of campaign medals and "
                  "crosses on coloured ribbons, a gold epaulette on the shoulder, a sabre leaning beside it, an open leather service "
                  "record on the table in front with a quill",
    "posting_vignette": "A sealed military dispatch lying open on a campaign table, beside it a small painted vignette in an oval gilt "
                        "frame showing a narrow isthmus between two seas with two small armies facing each other across it, a red "
                        "wax seal, a quill and a pair of brass dividers, warm lamplight",
}


def concept_entries():
    return [{"id": "v28x_concept_%s" % k, "kind": "image", "type": "art", "aspect": "ar_16_9", "prompt": p,
             "out": "review/v28x_concepts/raw/%s" % k} for k, p in CONCEPTS.items()]


def write_concepts():
    from PIL import Image
    d = os.path.join(ROOT, "docs", "v28", "concepts")
    os.makedirs(d, exist_ok=True)
    for k in CONCEPTS:
        src = raw_of("review/v28x_concepts/raw/%s" % k)
        if src:
            im = Image.open(src).convert("RGB")
            im.resize((768, int(im.height * 768 / im.width)), Image.LANCZOS).save(os.path.join(d, k + ".webp"), "WEBP", quality=78)
            print("concept", k)


def raw_rel(batch, key, take):
    return "review/%s/raw/%s_%s" % (batch, key, take)


def entries(batch):
    out = []
    for it in BATCHES[batch]["items"]():
        e = {k: v for k, v in it.items() if k not in ("key", "take", "take_label")}
        e["id"] = "v28x_%s_%s_%s" % (batch.replace("v28x_", ""), it["key"], it["take"])
        e["out"] = raw_rel(batch, it["key"], it["take"])
        out.append(e)
    return out


def film_entries():
    """A living painting of the take ranked first for each ending (picked by looking; see RANKED)."""
    out = []
    for key, prompt in FILMS.items():
        t = RANKED.get(key, "a")
        src = "cloud-review/%s/takes/%s_%s.webp" % (FILM_BATCH, key, t)
        if not os.path.exists(os.path.join(ROOT, src)):
            continue
        out.append({"id": "v28x_film_%s_%s" % (key, t), "kind": "video", "from_file": src, "final_same": True, "model": "griffin-hd",
                    "duration": 5, "prompt": prompt, "out": "review/%s/raw/film_%s_%s" % (FILM_BATCH, key, t)})
    for key, (t, src_take, prompt) in FILM_EXTRA.items():
        src = "cloud-review/%s/takes/%s_%s.webp" % (FILM_BATCH, key, src_take)
        if os.path.exists(os.path.join(ROOT, src)):
            out.append({"id": "v28x_film_%s_%s" % (key, t), "kind": "video", "from_file": src, "final_same": True,
                        "model": "griffin-hd", "duration": 5, "prompt": prompt,
                        "out": "review/%s/raw/film_%s_%s" % (FILM_BATCH, key, t)})
    return out


## a second film where the first jumped at its loop and came back nearly silent
FILM_EXTRA = {
    "orders_victory": ("a2", "a",
                       "A living oil painting, the camera stays completely still and the light stays exactly the same from the "
                       "first frame to the last. Only small things move: the lantern flame flickers gently, the tent flap stirs a "
                       "little in the breeze, the distant standard ripples. The book and the papers lie still. Sound: a steady "
                       "night wind against canvas, a lantern's soft hiss, a far-off bugle call once, crickets, no music."),
}


COST = {"image": 0.5, "cutout": 0.25, "sfx": 2, "music": 3, "audio_transform": 3, "video": 10}


def cost(es):
    return sum(COST[e["kind"]] + (COST["cutout"] if e.get("cutout") else 0) for e in es)


# ---------------------------------------------------------------------------------------------------------------
# Ranks and notes: Claude's ranking of the takes (looked at / measured, never a verdict), and the defects seen
# ---------------------------------------------------------------------------------------------------------------
RANKED = {}  ## key -> take ranked first (filled after looking; see cloud-review/<batch>/NOTES.md)
FLAGS = {}   ## "key_take" -> a defect seen
try:
    _r = json.load(open(os.path.join(CLOUD, "ranking_1210.json"), encoding="utf-8"))
    RANKED.update(_r.get("ranked", {}))
    FLAGS.update(_r.get("flags", {}))
except (OSError, ValueError):
    pass


# ---------------------------------------------------------------------------------------------------------------
# Preparing a raw take for the table (and the game's format)
# ---------------------------------------------------------------------------------------------------------------
def raw_of(rel):
    d = os.path.join(ROOT, os.path.dirname(rel))
    b = os.path.basename(rel)
    if os.path.isdir(d):
        for f in sorted(os.listdir(d)):
            if f.startswith(b + ".") and not f.endswith((".json", ".part")):
                return os.path.join(d, f)
    return ""


def _trim_alpha(im):
    box = im.getchannel("A").getbbox()
    return im.crop(box) if box else im


def prep_image(src, dst, how):
    from PIL import Image
    im = Image.open(src)
    if how == "painting":
        im = im.convert("RGB").resize((1344, 768), Image.LANCZOS)
        im.save(dst, "WEBP", quality=84, method=6)
        return
    im = _trim_alpha(im.convert("RGBA"))
    side = 384 if how == "board" else 256
    s = side / float(max(im.width, im.height))
    im = im.resize((max(1, int(im.width * s)), max(1, int(im.height * s))), Image.LANCZOS)
    im.save(dst, "WEBP", quality=90, method=6)


def prep_audio(src, dst, music=False):
    ## mp3 for the table and the game (docs/ASSETS.md: voices and music are mp3); a sting trimmed of leading silence
    ## levelled as the game's own: a sting to -18 LUFS, music to -18 (its moods sit at -18 to -19), true peak -1.5 dB
    ## (loudnorm can't level a clip under 3 s: a sting gets its measured gain and a limiter instead)
    lim = "alimiter=limit=0.7:attack=0.1:release=20:level=false"
    if music:
        af = ["-af", "loudnorm=I=-18:TP=-1.5:LRA=11," + lim]
    else:
        trim = "silenceremove=start_periods=1:start_threshold=-50dB"
        tmp = dst + ".trim.wav"
        subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", src, "-af", trim, tmp], check=True)
        gain = max(-12.0, min(18.0, -18.0 - measure(tmp).get("lufs", -18.0)))
        src, af = tmp, ["-af", "volume=%.1fdB,%s" % (gain, lim)]
    extra = 0.0
    for _ in range(4):  ## the mp3 encoder can overshoot a sharp transient: a pass 1.5 dB lower until it doesn't
        a = list(af)
        if extra:
            a[-1] += ",volume=%.1fdB" % -extra
        subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", src] + a +
                       ["-ac", "2" if music else "1", "-ar", "44100", "-b:a", "128k" if music else "96k", dst], check=True)
        if measure(dst).get("sample_peak", -99) <= -0.3:
            break
        extra += 1.5
    if not music and os.path.exists(src) and src.endswith(".trim.wav"):
        os.remove(src)


def prep_film(src, dst):
    ## a small mp4 for the table (Chrome and Safari play it); the game's .ogv is made at install
    subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", src, "-c:v", "libx264", "-crf", "27", "-preset", "slow",
                    "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "96k", "-movflags", "+faststart", dst], check=True)


def measure(path):
    """Duration, integrated loudness, true peak, and the longest silence: the ears this lane doesn't have."""
    p = subprocess.run([FFMPEG, "-hide_banner", "-nostats", "-i", path, "-af",
                        "ebur128=peak=true,silencedetect=n=-45dB:d=0.4,astats=measure_perchannel=none", "-f", "null", "-"], capture_output=True, text=True)
    err = p.stderr
    out = {}
    import re
    m = re.findall(r"Duration: (\d+):(\d+):([\d.]+)", err)
    if m:
        h, mi, s = m[0]
        out["secs"] = round(int(h) * 3600 + int(mi) * 60 + float(s), 2)
    m = re.findall(r"I:\s+(-?[\d.]+) LUFS", err)
    if m:
        out["lufs"] = float(m[-1])
    m = re.findall(r"Peak:\s+(-?[\d.]+) dBFS", err)
    if m:
        out["peak"] = float(m[-1])
    m = re.findall(r"Peak level dB: (-?[\d.]+|-inf)", err)
    if m and m[-1] != "-inf":
        out["sample_peak"] = float(m[-1])
    sil = [float(x) for x in re.findall(r"silence_duration: ([\d.]+)", err)]
    out["longest_silence"] = round(max(sil), 2) if sil else 0.0
    return out


def audio_info(m):
    bits = ["%.1f s" % m.get("secs", 0), "%.1f LUFS" % m.get("lufs", 0), "peak %.1f dB" % m.get("sample_peak", 0)]
    if m.get("sample_peak", -99) > -0.3:
        bits.append("CLIPS?")
    if m.get("longest_silence", 0) >= 0.8:
        bits.append("silent gap %.1f s" % m["longest_silence"])
    return ", ".join(bits)


def write_batch(batch):
    spec = BATCHES[batch]
    bd = os.path.join(CLOUD, batch)
    os.makedirs(os.path.join(bd, "takes"), exist_ok=True)
    groups = {}
    for it in spec["items"]():
        groups.setdefault(it["key"], []).append(it)
    items = []
    for key, takes in groups.items():
        files = []
        info = {}
        for it in takes:
            src = raw_of(raw_rel(batch, key, it["take"]))
            if not src:
                continue
            how = spec["prep"]
            ext = ".mp3" if how in ("sfx", "music") else ".webp"
            rel = "takes/%s_%s%s" % (key, it["take"], ext)
            dst = os.path.join(bd, rel)
            if not os.path.exists(dst) or os.path.getmtime(dst) < os.path.getmtime(src):
                if how in ("sfx", "music"):
                    prep_audio(src, dst, music=(how == "music"))
                else:
                    prep_image(src, dst, how)
            label = "take %s: %s" % (it["take"].upper(), it["take_label"]) if not it["take_label"].startswith("take") else it["take_label"]
            files.append({"file": rel, "label": label, "take": it["take"]})
            note = []
            if how in ("sfx", "music"):
                note.append(audio_info(measure(dst)))
            if FLAGS.get("%s_%s" % (key, it["take"])):
                note.append(FLAGS["%s_%s" % (key, it["take"])])
            elif how not in ("sfx", "music"):
                note.append("clean (second look)")
            if RANKED.get(key) == it["take"]:
                note.insert(0, "Claude ranks first")
            if note:
                info[rel] = "; ".join(note)
        if not files:
            continue
        first = next((f for f in files if f["take"] == RANKED.get(key)), files[0])
        rest = [f for f in files if f is not first]
        prompt = next(it.get("prompt", "") for it in takes if it["take"] == first["take"])
        item = {"id": "%s_%s" % (batch.replace("v28x_", ""), key), "kind": "audio" if spec["prep"] in ("sfx", "music") else "image",
                "group": spec["group"], "label": spec["label"](key), "text": spec["what"](key), "prompt": prompt,
                "target": spec["target"] % key if "%s" in spec["target"] else spec["target"], "file": first["file"],
                "take_label": first["label"], "takes": [{"file": f["file"], "label": f["label"]} for f in rest],
                "meta": {"context": spec["what"](key), "take_info": info, "lane": "cloud run 1210, assets"}}
        if batch == FILM_BATCH:
            film = "takes/film_%s_%s.mp4" % (key, first["take"])
            fr = raw_of("review/%s/raw/film_%s_%s" % (batch, key, first["take"]))
            if fr:
                fd = os.path.join(bd, film)
                if not os.path.exists(fd) or os.path.getmtime(fd) < os.path.getmtime(fr):
                    prep_film(fr, fd)
                item["video"] = film
                item["meta"]["video_target"] = "assets/video/%s_loop.ogv" % key
        items.append(item)
        if batch == FILM_BATCH and key in FILM_EXTRA:
            t2, st, prompt2 = FILM_EXTRA[key]
            fr = raw_of("review/%s/raw/film_%s_%s" % (batch, key, t2))
            if fr:
                film = "takes/film_%s_%s.mp4" % (key, t2)
                fd = os.path.join(bd, film)
                if not os.path.exists(fd) or os.path.getmtime(fd) < os.path.getmtime(fr):
                    prep_film(fr, fd)
                note = FLAGS.get("film_%s_%s" % (key, t2), "")
                items.append({"id": "%s_%s_film2" % (batch.replace("v28x_", ""), key), "kind": "video", "group": spec["group"],
                              "label": "%s: second film (of take %s)" % (spec["label"](key), st.upper()),
                              "text": "A second living painting of take %s, after the first jumped at its loop. Install puts it at "
                                      "assets/video/%s_loop.ogv in place of the first (accept one of the two)." % (st.upper(), key),
                              "prompt": prompt2, "file": film, "target": "assets/video/%s_loop.ogv" % key,
                              "meta": {"context": "the ending's living painting", "take_info": {film: note} if note else {},
                                       "lane": "cloud run 1210, assets"}})
    if not items:
        print("batch %s: no takes yet" % batch)
        return
    script = os.path.relpath(os.path.abspath(__file__), ROOT).replace("\\", "/")
    data = {"batch": batch, "title": spec["title"], "items": items,
            "actions": [{"id": "install", "kind": "install", "label": "Install accepted",
                         "help": "Copies each accepted take to its target (a painting's film too, as Theora); nothing else. "
                                 "Most of these need a hook in game code before they show: see each item's text.",
                         "cmd": ["python3", script, "--install", "--batch-name", batch],
                         "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": False}]}]}
    tmp = os.path.join(bd, "batch.json.tmp")
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=1)
    os.replace(tmp, os.path.join(bd, "batch.json"))
    with open(os.path.join(bd, "README.md"), "w", encoding="utf-8") as f:
        f.write("# %s\n\nInto the review table: `python3 tools/ludo/v28x_content.py --import %s` (copies this folder to "
                "`review/%s/`, keeping any verdicts already there), then `./scripts/review.sh`.\n" % (batch, batch, batch))
    print("batch %s: %d items, %d takes" % (batch, len(items), sum(1 + len(i.get("takes", [])) for i in items)))


def do_import(batch):
    src = os.path.join(CLOUD, batch)
    dst = os.path.join(ROOT, "review", batch)
    if not os.path.exists(os.path.join(src, "batch.json")):
        print("no batch at", os.path.relpath(src, ROOT))
        return
    keep = {n for n in ("review.json", "rejected.json", "runs.log") if os.path.exists(os.path.join(dst, n))}
    for base, _, files in os.walk(src):
        for n in files:
            if n in keep and base == src:
                continue
            s = os.path.join(base, n)
            d = os.path.join(dst, os.path.relpath(s, src))
            os.makedirs(os.path.dirname(d), exist_ok=True)
            shutil.copy2(s, d)
    print("imported %s -> review/%s%s" % (batch, batch, " (verdicts kept)" if keep else ""))


def install(batch, dry):
    bd = os.path.join(ROOT, "review", batch)
    p = os.path.join(bd, "review.json")
    marks = (json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}).get("items", {})
    data = json.load(open(os.path.join(bd, "batch.json"), encoding="utf-8"))
    for item in data["items"]:
        e = marks.get(item["id"], {})
        if e.get("verdict") != "accept":
            print("%-36s %s" % (item["id"], e.get("verdict", "pending")))
            continue
        rel = e.get("pick") or item["file"]
        dst = os.path.join(ROOT, item["target"])
        print("copy %s -> %s%s" % (rel, item["target"], "  (dry run)" if dry else ""))
        if dry:
            continue
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if dst.endswith(".ogv") and rel.endswith(".mp4"):
            subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", os.path.join(bd, rel), "-c:v", "libtheora",
                            "-q:v", "5", "-c:a", "libvorbis", "-q:a", "4", dst], check=True)
            continue
        if dst.endswith(".png"):
            from PIL import Image
            Image.open(os.path.join(bd, rel)).save(dst, "PNG", optimize=True)
        else:
            shutil.copyfile(os.path.join(bd, rel), dst)
        vt = item.get("meta", {}).get("video_target")
        if vt and item.get("video") and rel == item["file"]:
            subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", os.path.join(bd, item["video"]), "-c:v", "libtheora",
                            "-q:v", "5", "-c:a", "libvorbis", "-q:a", "4", os.path.join(ROOT, vt)], check=True)
            print("film  %s -> %s" % (item["video"], vt))


def make(batches, films, concepts=False):
    import ludo
    ludo.LEDGER = LEDGER
    ludo.KEY = ludo.api_key()
    style = json.load(open(ludo.MANIFEST, encoding="utf-8"))["style"]
    es = []
    for b in batches:
        es += entries(b)
    if films:
        es += film_entries()
    if concepts:
        es += concept_entries()
    failures = []
    lanes = {}
    for e in es:
        lanes.setdefault({"ambiance": "sfx", "audio_transform": "music"}.get(e["kind"], e["kind"]), []).append(e)
    import threading
    th = [threading.Thread(target=ludo.worker, args=(q, style, False, failures)) for q in lanes.values()]
    for t in th:
        t.start()
    for t in th:
        t.join()
    if failures:
        print("FAILED:", failures)
    for b in batches:
        write_batch(b)
    if concepts:
        write_concepts()


def contact_sheets(batches):
    """One picture per batch (docs/v28/audit/sheet_<batch>.webp): every take, labelled, with Claude's rank or flag,
    so a report can show the batch without the review table. Sounds are drawn as waveforms with their measures."""
    from PIL import Image, ImageDraw, ImageFont
    out_dir = os.path.join(ROOT, "docs", "v28", "audit")
    os.makedirs(out_dir, exist_ok=True)
    try:
        font = ImageFont.truetype(os.path.join(ROOT, "assets", "fonts", "AlegreyaSans-Regular.ttf"), 14)
    except Exception:
        font = ImageFont.load_default()
    for b in batches:
        bd = os.path.join(CLOUD, b)
        if not os.path.exists(os.path.join(bd, "batch.json")):
            continue
        data = json.load(open(os.path.join(bd, "batch.json"), encoding="utf-8"))
        rows = []
        for it in data["items"]:
            files = [it["file"]] + [t["file"] for t in it.get("takes", [])]
            info = it.get("meta", {}).get("take_info", {})
            rows.append((it["label"], [(f, info.get(f, "")) for f in sorted(files)], it.get("video")))
        audio = data["items"][0]["kind"] == "audio"
        painting = b == "v28x_endings"
        cw, ch = (420, 120) if audio else ((336, 192) if painting else (150, 170))
        cols = max(len(r[1]) for r in rows) + (1 if painting else 0)
        lab_h = 60
        block_w = cols * (cw + 8) + 16
        block_h = 22 + ch + lab_h
        per_row = max(1, 1600 // block_w)
        nrows = (len(rows) + per_row - 1) // per_row
        W = per_row * block_w + 10
        H = nrows * (block_h + 10) + 40
        sheet = Image.new("RGB", (W, H), (30, 28, 26))
        d = ImageDraw.Draw(sheet)
        d.text((10, 10), data["title"] + "   (★ Claude's first-ranked take: advice, not a verdict)", fill=(235, 200, 120), font=font)
        for n, (label, files, video) in enumerate(rows):
            x0 = 10 + (n % per_row) * block_w
            y = 40 + (n // per_row) * (block_h + 10)
            d.text((x0, y), label, fill=(240, 230, 210), font=font)
            y += 22
            x = x0
            for f, note in files:
                p = os.path.join(bd, f)
                if audio:
                    tmp = os.path.join(bd, ".wave.png")
                    subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", p, "-filter_complex",
                                    "showwavespic=s=%dx%d:colors=0xd9b45a" % (cw, ch), "-frames:v", "1", tmp], check=True)
                    im = Image.open(tmp).convert("RGBA")
                    os.remove(tmp)
                    sheet.paste(im, (x, y), im)
                else:
                    if p.endswith(".mp4"):  ## a film item: its middle frame
                        fr = os.path.join(bd, ".frame.png")
                        subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-ss", "2.5", "-i", p, "-frames:v", "1", fr], check=True)
                        im = Image.open(fr).convert("RGBA")
                        os.remove(fr)
                    else:
                        im = Image.open(p).convert("RGBA")
                    im.thumbnail((cw, ch))
                    bg = Image.new("RGBA", (cw, ch), (236, 226, 204, 255) if not painting else (0, 0, 0, 255))
                    bg.paste(im, ((cw - im.width) // 2, (ch - im.height) // 2), im)
                    sheet.paste(bg.convert("RGB"), (x, y))
                name = os.path.basename(f).rsplit(".", 1)[0]
                first = note.startswith("Claude ranks first")
                d.text((x, y + ch + 2), name + ("  ★" if first else ""), fill=(255, 220, 120) if first else (220, 210, 190), font=font)
                short = note.replace("Claude ranks first; ", "").replace("Claude ranks first", "")
                words, line, lines = short.split(), "", []
                for w_ in words:
                    if len(line) + len(w_) > cw // 7:
                        lines.append(line)
                        line = ""
                    line += w_ + " "
                lines.append(line)
                d.text((x, y + ch + 18), "\n".join(l for l in lines[:2] if l.strip()), fill=(170, 160, 145), font=font)
                x += cw + 8
            if painting and video:
                fr = os.path.join(bd, ".frame.png")
                subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-ss", "2.5", "-i", os.path.join(bd, video), "-frames:v", "1", fr], check=True)
                im = Image.open(fr).convert("RGB")
                os.remove(fr)
                im.thumbnail((cw, ch))
                sheet.paste(im, (x, y))
                d.text((x, y + ch + 2), "its film (middle frame)", fill=(220, 210, 190), font=font)
        out = os.path.join(out_dir, "sheet_%s.webp" % b)
        sheet.save(out, "WEBP", quality=80)
        print("sheet", os.path.relpath(out, ROOT), sheet.size)


def main(argv):
    named = [a for a in argv if a in BATCHES or a in OTHER_BATCHES]
    batches = [b for b in named if b in BATCHES] or ([] if ("--films" in argv or "--concepts" in argv) and "--make" in argv else list(BATCHES))
    if "--cost" in argv:
        for b in batches:
            es = entries(b)
            print("%-15s %3d takes  %6.1f credits" % (b, len(es), cost(es)))
        print("films (once ranked): %d, %.1f credits" % (len(FILMS), len(FILMS) * COST["video"]))
    elif "--make" in argv:
        make(batches, "--films" in argv, "--concepts" in argv)
    elif "--batch" in argv:
        for b in batches:
            write_batch(b)
    elif "--sheets" in argv:
        contact_sheets(named or list(BATCHES) + OTHER_BATCHES)
    elif "--import" in argv:
        for b in (named or list(BATCHES) + OTHER_BATCHES):
            do_import(b)
    elif "--install" in argv:
        i = argv.index("--batch-name")
        install(argv[i + 1], "--dry-run" in argv)
    else:
        print(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
