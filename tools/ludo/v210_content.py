#!/usr/bin/env python3
"""v2.10, the art and sound lane (cloud run 1222): the stand-ins and borrowed sounds left after v2.10's moments
(docs/v210/cloud-run-1222-art.md has the ranked list). Every batch lands whole in `cloud-review/<batch>/` (tracked) and
goes into the review table with --import, as v28x_content.py's do; the helpers are that script's.

    python3 tools/ludo/v210_content.py --cost [batch…]      # what a run would spend (free)
    python3 tools/ludo/v210_content.py --make [batch…]      # generate what's missing (resumable), then --batch
    python3 tools/ludo/v210_content.py --batch [batch…]     # rebuild cloud-review/<batch>/ from the raw takes
    python3 tools/ludo/v210_content.py --import [batch…]    # copy cloud-review/<batch> into review/ (keeps verdicts)
    python3 tools/ludo/v210_content.py --install --batch-name <batch> [--dry-run]   # the table's button
    python3 tools/ludo/v210_content.py --picks [batch…]     # the lane's own provisional install (PICKS), take by take

An accepted take replaces the provisional one on --install; to drop a whole batch, revert its "provisional install"
commit. Ludo's own output is in review/<batch>/raw (gitignored); the calls are in cloud-review/ludo_ledger_1222.json.
"""
import json
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import v28x_content as V

ROOT, CLOUD, FFMPEG = V.ROOT, V.CLOUD, V.FFMPEG
LEDGER = os.path.join(CLOUD, "ludo_ledger_1222.json")
NOTES = os.path.join(CLOUD, "ranking_1222.json")  ## {"picks": {key: take}, "flags": {"key_take": words}}
LANE = "cloud run 1222, art and sound"
ENGRAVE = ("%s. Black ink wood engraving from an 1810s newspaper, dense cross-hatching, black lines on plain cream paper, "
           "the scene filling the whole frame edge to edge, monochrome")
ICON = "%s, bold dark outline, isolated on plain white background"


def two(key, label, what, prompts, **kw):
    """One item, a take for each prompt (a single prompt is rolled `rolls` times)."""
    rolls = kw.pop("rolls", 2)
    ps = prompts if isinstance(prompts, list) else [prompts] * rolls
    return [dict(kw, key=key, label=label, what=what, take="abcdef"[i], prompt=p) for i, p in enumerate(ps)]


# --- How to Play: the pages that wore another page's picture ---------------------------------------------------
HOWTO = {
    "round": ("The round", ["A Napoleonic campaign headquarters tent at dawn seen from behind three generals in crimson, navy and green coats who stand around one map table, each holding out his own sealed letter over the map at the same moment, a brass hourglass in the middle of the table",
                            "A drummer boy in a crimson coat beats the signal at first light while three armies in crimson, blue and green coats set off at once along three roads that meet at a distant town, seen from a hill"]),
    "muster": ("Recruits", ["Young recruits in civilian clothes queue at a wooden table in a village square where a sergeant in a crimson coat writes their names in a ledger, others beside him already pulling on crimson coats, a drummer and a crimson flag behind, morning light",
                            "A sergeant in a crimson coat drills a long line of new recruits with muskets on a village green, half of them still in farm clothes, a crimson flag on the church tower, morning light"]),
    "press": ("Press, reserves, or fall back", ["A general in a crimson coat on a white horse on a smoky ridge, one arm raised with the palm open as he decides, a bugler beside him with the bugle half lifted to his lips looking up at him, a reserve column in crimson standing ready behind them, the battle line in smoke below"]),
    "regroup": ("The regroup phase", ["Columns of crimson-coated infantry march at evening along a winding road between two friendly walled towns, passing supply wagons and campfires, crimson flags on both towns, long golden light",
                                      "At dusk after a battle a crimson-coated regiment marches over a stone bridge back into a friendly walled town, lanterns lit at the gate, tired men, the smoke of the field far behind them"]),
    "capital_war": ("Capital war", ["Three royal crowns stand side by side on crimson cushions on a long table in a great hall, a commander's white-gloved hand closing around the middle one, soldiers with crimson standards at attention in the shadows behind",
                                    "Two rival capitals face each other across a wide river valley at sunset, a gold crown shining on the palace dome of each, a crimson army marching out of the near one toward the far one, seen from above"]),
    "secret_orders": ("Secret orders", ["At night in a candlelit tent an officer in a crimson coat holds a freshly opened letter close to a candle flame, the broken red wax seal in his other hand, a map with three places ringed in red under his elbow, his face lit from below",
                                        "A cloaked courier on a wet night hands a sealed letter with a red wax seal through a tent flap to a white-gloved hand, a lantern between them, a horse steaming behind"]),
    "reading": ("Reading the map", ["Close view over the shoulder of a crimson-coated officer who bends over a large hand-painted campaign map with a brass magnifying glass, the glass enlarging a small fort, a mountain pass and a harbour, small wooden army markers in red and blue on the map, warm lamplight"]),
    "road": ("The Marshal's Road", ["A long military road climbs through hills toward a far citadel at golden hour, carved milestones along it, a young ensign in a crimson coat standing at the first milestone with a rolled commission in his hand, looking up the road",
                                    "A young officer in a crimson coat stands at a crossroads signpost with a rolled letter in his hand, a long road ahead climbing past ten small forts on ten hills to a citadel in golden light"]),
    "record": ("The service record", ["An open wooden campaign chest on a table by a window: a leather service ledger lying open, a row of medals with ribbons pinned to crimson velvet, a pair of gold epaulettes and a cocked hat, warm afternoon light"]),
}


def howto_items():
    out = []
    for k, (page, ps) in HOWTO.items():
        out += two(k, "How to Play: " + page, "The page \"%s\" in How to Play wore another page's picture (game/ui/howto_screen.gd)." % page,
                   ps, kind="image", type="art", aspect="ar_16_9", target="assets/art/howto_%s.webp" % k, prep="painting")
    return out


def cover_items():
    return two("pass_cover", "The computer passed on (hotseat)", "The cover between two commanders' turns was bare wood (game/ui/game_screen.gd).",
               ["A closed campaign tent at night seen from outside, its canvas flaps laced shut, warm lamplight glowing through the canvas, a grenadier in a tall bearskin and crimson coat standing guard on each side with his back turned to the tent, facing us, stars and quiet camp fires beyond, wide empty dark space in the middle",
                "Inside a dark campaign tent a heavy crimson velvet curtain is drawn across the whole view, hiding the war table behind it, a thin line of lamplight under its hem, a gilt rope at each side, a sentry's shadow on the cloth"],
               kind="image", type="art", aspect="ar_16_9", target="assets/art/pass_cover.webp", prep="painting")


# --- The Gazette's plates ----------------------------------------------------------------------------------------
PLATES = {
    "storm": ("an assault that carried the land", "Napoleonic infantry storm over a broken stone wall with bayonets fixed, an officer with a raised sabre and a flag at the front, the defenders falling back into smoke"),
    "held": ("an assault thrown back", "A thin line of Napoleonic infantry behind an earthwork fires a volley into a charging column that breaks and falls back down the slope, smoke over the field"),
    "capital": ("a capital taken", "Grenadiers march through the shattered gate of a burning capital city toward a domed palace, a flag being hauled down from the dome"),
    "crowns": ("a Capital war", "A marshal on horseback before a cathedral receives a royal crown on a cushion from kneeling city elders, ranks of soldiers with standards behind"),
    "orders": ("a Secret-orders war", "A cloaked dispatch rider gallops through a stormy night past a milestone, one hand holding a sealed letter to his chest"),
    "walkin": ("a walk-in", "A small company of soldiers strolls unopposed through the wide open gate of an empty fort, an officer raising his hat, a cat asleep on the wall"),
}


def gazette_items():
    out = []
    for k, (label, p) in PLATES.items():
        out += two("plate_" + k, "The Gazette's plate: " + label, "Printed over The Great Battle's column on the Gazette's front page "
                   "(game/ui/war_gazette_page.gd `_plate`), by what the war was.", ENGRAVE % p, kind="image", type="art", art_style="Hand-Painted",
                   style=False, aspect="ar_16_9", target="assets/gazette/plate_%s.webp" % k, prep="plate")
    out += two("crest", "The Gazette's masthead device", "Between the masthead's words.",
               ["A small heraldic newspaper emblem: a crowned globe with two sabres crossed behind it, black ink woodcut, solid black lines, isolated on plain white background",
                "A small heraldic newspaper emblem: an eagle with spread wings standing on a crowned globe, black ink woodcut, solid black lines, isolated on plain white background"],
               kind="image", type="icon", art_style="Hand-Painted", style=False, target="assets/gazette/crest.webp", prep="crest")
    out += two("paper", "The Gazette's paper", "The sheet itself was a flat colour.",
               ["Flat blank sheet of aged 1810s newspaper rag paper seen straight from above, warm cream, faint fibres, faint fold lines, slightly browned edges, evenly lit, completely empty"] * 2
               + ["One single large blank sheet of old unprinted newspaper lying perfectly flat, photographed straight from above and filling the whole frame, even warm grey-cream tone, very fine paper grain, one faint horizontal crease across the middle, edges only slightly darker, soft even light"] * 2,
               kind="image", type="art", art_style="Hand-Painted", style=False, aspect="ar_16_9", target="assets/gazette/paper.webp", prep="painting")
    return out


# --- The commander with no face chosen (assets/portraits/player.webp was a black silhouette) ---------------------
def player_items():
    base = (", head and shoulders bust portrait, painted, crisp edges, rich colour, isolated on plain white background")
    return two("player", "The player's face, none chosen", "On every screen of every war until a face is picked in Setup: today a black cut-out. "
               "Still nobody in particular: the face stays hidden.",
               ["An anonymous Napoleonic commander seen from behind and slightly to one side, head turned away so only the back of his head and the edge of his cheek show, black bicorne hat with gold lace and a crimson cockade, crimson coat with a high gold-embroidered collar and gold epaulettes" + base,
                "An anonymous Napoleonic commander facing the viewer, his black bicorne hat with gold lace pulled low so its brim throws his whole face into deep blue-black shadow, crimson coat with gold-embroidered lapels, white cravat and gold epaulettes brightly lit" + base,
                "An anonymous Napoleonic commander facing the viewer in a dark navy greatcoat with a turned-up collar over a crimson coat, gold epaulettes, black bicorne with a gold edge, his whole face hidden in deep shadow under the hat, warm lamplight on his shoulders and hat" + base],
               kind="image", type="portrait", cutout=True, target="assets/portraits/player.png", prep="bust")


# --- Small icons ------------------------------------------------------------------------------------------------------
def icon_items():
    out = two("hourglass", "The hourglass icon", "Its cut-out had failed: it sat on a white square.",
              ICON % "A brass and dark wood hourglass with golden sand running", kind="image", type="icon", target="assets/icons/hourglass.png", prep="key_holes")
    for k, label, p in [
        ("broken", "a region broken", "A gold laurel wreath snapped in two, a broken iron chain hanging between the halves"),
        ("lead", "the lead changes hands", "A gold laurel wreath held up by a crimson pennant on a short gilt pole"),
        ("level", "a rival draws level", "A pair of brass balance scales perfectly level with a gold coin in each pan"),
        ("gamble", "the gamble held", "A heavy oak fortress gate standing open with a pair of ivory dice in front of it"),
        ("herald", "a great battle", "Two crossed regimental colours, one crimson and one blue, over a brass field drum"),
        ("claim", "the war claimed", "A white-gloved fist gripping a gold royal crown"),
    ]:
        out += two("beat_" + k, "The report's banner: " + label, "The turning points' banners on the map were words alone (game/ui/cinema.gd).",
                   ICON % p, kind="image", type="icon", target="assets/icons/beat_%s.png" % k, prep="key_holes")
    return out


# --- The Road's chart: its ends, and the ink that fills the sheet between the postings ------------------------------
def road_items():
    ink = ("%s. Small vignette in the manner of an antique 18th-century campaign map, fine sepia pen and ink line drawing with light hatching, "
           "isolated on plain white background, no lettering")
    out = two("frontier", "The far frontier", "The end of the Far Postings was a star drawn in code (game/ui/tour_road.gd `_frontier`).",
              ICON % "A lone stone frontier fort with a tall crimson flag on a rocky headland under a gold star", kind="image", type="icon",
              target="assets/icons/road_frontier.png", prep="key")
    for k, label, p in [
        ("mountains", "mountains", "A range of five rugged mountain peaks with a winding pass between them"),
        ("citadel", "a walled city", "A walled hill city with a domed palace and church towers"),
        ("fleet", "ships", "Two ships of the line under full sail on a few curling waves"),
        ("camp", "an army's camp", "A row of army tents with stacked muskets, a cannon and a small flag"),
        ("woods", "woods", "A clump of old oak and pine trees with a windmill on a hill beside them"),
    ]:
        out += two("ink_" + k, "The Road's sheet: " + label, "The Road's two sheets were bare parchment between the postings.", ink % p, kind="image", type="art",
                   art_style="Hand-Painted", style=False, target="assets/art/ink_%s.webp" % k, prep="crest", rolls=1)
    return out


# --- Endings: the war won outright (four-fifths of the map, or the last one standing) -------------------------------
def ending_items():
    return (two("conquest_victory", "The ending: the map conquered", "A war won by conquest (80% of the map, or the last commander standing) shared the points ending's painting.",
                ["A victorious army of an entire empire on parade before a colossal triumphal arch at golden noon, endless ranks of infantry in crimson coats, cavalry and cannons, captured enemy standards in blue, green and gold thrown in a heap at the foot of the steps where a marshal in a crimson coat stands alone, triumphant",
                 "A marshal in a crimson coat with gold epaulettes stands with his back to us before a wall-sized painted map of the world, every land on it stained crimson, captured blue, green and gold standards heaped on the marble floor beside him, sunlight through tall windows, triumphant"],
                kind="image", type="art", aspect="ar_16_9", target="assets/art/conquest_victory.webp", prep="painting")
            + two("conquest_defeat", "The ending: conquered", "A war lost to a conqueror shared the points ending's painting.",
                  ["A lone commander in a torn crimson coat surrenders his sword on a trampled field at dusk to a mounted enemy marshal in a dark blue coat, behind the enemy an endless army under blue standards fills the horizon, our broken crimson standards in the mud, sombre",
                   "A small rowing boat carries a defeated commander in a crimson coat away from the last harbour at dusk, he looks back at the burning port where dark blue standards rise on every tower, sombre"],
                  kind="image", type="art", aspect="ar_16_9", target="assets/art/conquest_defeat.webp", prep="painting"))


# --- Sound effects ----------------------------------------------------------------------------------------------------
SFX = {
    "press_thump": ("The Gazette comes down", "the paper borrowed a die's clunk", 1.2, "one sheet of heavy paper slapped flat onto a wooden table, a hand press's single deep wooden thump under it, dry room, close"),
    "count_roll": ("The final count's roll", "borrowed the battle's drumroll", 3, "a tight military snare drum roll swelling for two seconds and ending in one hard accented hit, dry, close, then quiet"),
    "region_broken": ("A region broken", "borrowed 'the land held'", 3, "a short falling phrase on a single natural brass trumpet, three notes stepping down to a low held note that fades, one muffled bass drum hit under the first note, large stone hall"),
    "lead_won": ("You take the lead", "borrowed a flag's flap", 3, "a bright rising three note call on two natural brass trumpets ending on a held high note, one timpani hit, large hall, triumphant, short"),
    "lead_lost": ("A rival takes the lead", "borrowed a flag's flap", 3, "two low natural horns play two dark notes stepping down, a slow bass drum beat under each, ominous, short, large hall"),
    "level": ("A rival draws level", "borrowed the banner", 2.5, "two quick identical snare drum taps answered by one low held horn note left hanging, tense, unresolved, short"),
    "gamble_held": ("The gamble held", "borrowed 'the land held'", 2, "a heavy iron bolt slides home and a wooden gate settles shut, then one soft warm brass note, relief, short"),
    "herald": ("A great battle heralded", "borrowed the drumroll", 3.5, "a cavalry bugle sounds a short urgent call to arms over marching field drums, outdoors, echoing across a valley, then silence"),
    "brink": ("From the brink, against all odds", "borrowed the order's fanfare", 3, "a short triumphant brass fanfare bursting in over a crash cymbal and a few soldiers shouting hurrah, outdoors on a battlefield, exultant"),
    "last_man": ("The last man standing", "borrowed the drumroll", 3, "a battlefield falls quiet, wind, one lone fife plays three slow notes, one distant drum tap, solemn"),
    "medal_pin": ("A decoration pinned", "was provisionally v28x_stingers' take A, which is mostly a 48 Hz thump", 1.5, "two small metal medals clink together brightly and a brass clasp snaps shut, close, dry, quiet room"),
    "claim_drums": ("The war claimed, on the map", "borrowed the drumroll", 3.5, "massed military drums beat three slow heavy strokes, then a church bell tolls once over them, grave and grand, large square"),
}


## a second asking where the first two takes measured wrong: takes c and d
AGAIN = {
    "last_man": "a lone wooden fife plays a slow sad three note phrase, high and clear, over soft wind, alone on an empty battlefield, solemn",
    "press_thump": "a folded newspaper slapped down hard on a wooden desk, a crisp papery smack and a short rustle of the pages settling, close, dry",
}


def sfx_items():
    out = []
    for k, (label, was, secs, p) in SFX.items():
        ps = [p, p] + ([AGAIN[k]] * 2 if k in AGAIN else [])
        out += two(k, label, "Until now it %s." % was, ps, kind="sfx", duration=secs, target="assets/audio/sfx/%s.mp3" % k, prep="sfx")
    return out


def bed_items():
    out = []
    for k, label, p in [
        ("rain", "a storm", "steady heavy rain drumming on the canvas roof of a large tent, gusts of wind, low thunder rolling far away, no voices"),
        ("snow", "snow", "cold winter wind moaning softly around a canvas tent in deep snow, the canvas creaking, a small brazier crackling close by, no voices"),
        ("mud", "mud", "light drizzle on a canvas tent, water dripping into puddles, a distant cart wheel sucking through mud, horses shifting, no voices"),
    ]:
        takes = two("ambience_" + k, "The tent in " + label, "The planning's bed is the same dry tent in every weather (Audio.ambience).", p, kind="ambiance", duration=10,
                   target="assets/audio/music/ambience_%s.ogg" % k, prep="bed")
        out += takes + [dict(takes[0], take="c", kind="elevenlabs", take_label="take C: ElevenLabs, 20 s")]
    return out


def music_items():
    out = []
    for k, label, what, secs, p in [
        ("claim", "The claim", "A claim to the war stands and everyone has one round to break it: the planning played its usual theme.", 100,
         "A tense Napoleonic orchestral piece for the last hour before a decision: a ticking pizzicato string pulse, soft relentless snare drum, low brass swelling and holding back, a lone fife with a fragment of an old soldiers' march, building but never resolving, instrumental, loopable"),
        ("besieged_2", "Besieged, a second take", "The besieged mood had one take, so a long siege heard it over and over.", 110,
         "A besieged city at night: slow heavy drums like far cannon, dark low strings, a solitary oboe playing an old soldiers' lament from around 1800, distant bugle calls, dread and defiance, orchestral, instrumental, loopable"),
        ("endgame_2", "Endgame, a second take", "The endgame mood had one take of its own.", 110,
         "The last assault of a Napoleonic war: driving snare drums and timpani, urgent galloping strings, bold brass calls answering fifes that play a quickstep march from around 1800, relentless and heroic, orchestral, instrumental, loopable"),
        ("gazette", "After the war: the paper", "The ending goes on under the victory march for as long as a player reads.", 90,
         "A calm after the war: a small period salon ensemble, fortepiano, flute, violin and cello, plays a slow graceful minuet variation on a soldiers' march from around 1800, warm, a little wistful, candlelit, instrumental, loopable"),
    ]:
        takes = two(k, label, what, p, kind="music", duration=secs, target="assets/audio/music/%s.mp3" % k, prep="music")
        ## take c is ElevenLabs' (tools/elevenlabs/el_music.py), on the same brief: this script never asks Ludo for it
        out += takes + [dict(takes[0], take="c", kind="elevenlabs", take_label="take C: ElevenLabs")]
    return out


# --- Films -----------------------------------------------------------------------------------------------------------
FILM = {
    ## key: (target, still's batch and key, seconds, loops?, prompt)
    "conquest_victory": ("assets/video/conquest_victory_loop.ogv", "v210_endings", 5, True,
        "A living oil painting, the camera stays completely still. The captured standards on the steps stir in a light breeze, the horses shift their weight and toss their heads a little, thin clouds move slowly behind the great arch, the ranks stand still. Wind, a distant crowd cheering, far-off church bells, no music."),
    "conquest_defeat": ("assets/video/conquest_defeat_loop.ogv", "v210_endings", 5, True,
        "A living oil painting, the camera stays completely still. The dark blue standards ripple slowly in the evening wind, the torn crimson cloth in the mud stirs, the horse breathes and flicks an ear, the clouds drift past the setting sun; both officers hold still. Wind, a horse's snort, flags flapping, a far slow drum, no music."),
    "cut_eliminated": ("assets/video/cut_eliminated.ogv", "v210_films", 8, False,
        "The cloaked officer hauls on the rope hand over hand and the tattered pale flag comes slowly down the tall flagpole, flapping, until he gathers it into his arms at the foot of the pole and bows his head; the soldiers in grey on both sides lower their heads. Smoke drifts, cold morning light. The camera pushes in very slowly. Sound: wind, a rope creaking through a pulley, a flag flapping, one slow muffled drum, no music, no speech."),
}


def film_items():
    return two("cut_eliminated_still", "The film of a commander wiped out: its first frame", "The film flew one side's green whoever had fallen (player C, 17 Dec). Here "
               "nobody wears a colour, so it is true of every commander.",
               ["The courtyard of a battered stone fortress under a grey dawn sky: beaten Napoleonic soldiers in plain grey greatcoats stand in two lines beside a heap of surrendered muskets and drums, in the centre a tall flagpole with a tattered plain pale grey flag at half height, an officer in a grey cloak holding the rope, room above the pole, smoke drifting, sombre",
                "Beaten Napoleonic soldiers in plain grey greatcoats lay their muskets on a heap before the broken gate of a stone fortress at grey dawn, above the gate a tall flagpole with a tattered plain pale grey flag, wide view with the whole pole in frame, drifting smoke, sombre"],
               kind="image", type="art", aspect="ar_16_9", target="assets/raw/cut_eliminated_still.webp", prep="painting")


BATCHES = {
    "v210_cover": ("v2.10 the cover between two commanders at one computer", cover_items),
    "v210_films": ("v2.10 the fallen commander's film, in nobody's colours", film_items),
    "v210_howto": ("v2.10 How to Play: nine pages get their own picture", howto_items),
    "v210_gazette": ("v2.10 the Gazette's engraved plates, crest and paper", gazette_items),
    "v210_player": ("v2.10 the commander with no face chosen", player_items),
    "v210_icons": ("v2.10 the turning points' emblems, and the hourglass", icon_items),
    "v210_road": ("v2.10 the Road's chart: the far frontier and the sheet's ink", road_items),
    "v210_endings": ("v2.10 the ending of a conquest", ending_items),
    "v210_sfx": ("v2.10 the moments' own sounds", sfx_items),
    "v210_beds": ("v2.10 the tent in the weather", bed_items),
    "v210_music": ("v2.10 music: the claim, second takes, after the war", music_items),
}
COST = {"image": 0.5, "sfx": 2, "ambiance": 2, "music": 3, "video": 10}


def raw_rel(batch, it):
    return "review/%s/raw/%s_%s" % (batch, it["key"], it["take"])


def entries(batch):
    out = []
    for it in BATCHES[batch][1]():
        if it["kind"] == "elevenlabs":
            continue
        e = {k: v for k, v in it.items() if k not in ("key", "label", "what", "take", "target", "prep")}
        e.update(id="v210_%s_%s_%s" % (batch.replace("v210_", ""), it["key"], it["take"]), out=raw_rel(batch, it), v=it.get("v", 1))
        out.append(e)
    return out


def notes():
    return json.load(open(NOTES, encoding="utf-8")) if os.path.exists(NOTES) else {"picks": {}, "flags": {}}


def key_white(im, holes=False):
    """The cut-out made here, not by Ludo (0.5 credits and a place in its queue each): the white the picture stands on,
    reached from its edges, goes; white inside the dark outline stays."""
    import numpy as np
    from PIL import Image, ImageDraw, ImageFilter
    rgb = im.convert("RGB")
    w, h = rgb.size
    lo = np.asarray(rgb).min(axis=2)
    m = Image.fromarray(np.where(lo > 232, 255, 0).astype("uint8")).convert("L")
    pad = Image.new("L", (w + 2, h + 2), 255)
    pad.paste(m, (1, 1))
    ImageDraw.floodfill(pad, (0, 0), 128)
    out_of = np.asarray(pad)[1:h + 1, 1:w + 1] == 128
    if holes:  ## white closed in by the thing itself (between an hourglass's pillars) goes too, but not a highlight
        from scipy.ndimage import label
        lab, n = label(lo > 238)
        big = [i for i in range(1, n + 1) if (lab == i).sum() > 0.004 * w * h]
        out_of = out_of | np.isin(lab, big)
    bg = Image.fromarray(np.where(out_of, 0, 255).astype("uint8"))
    a = bg.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(1.0))
    out = im.convert("RGBA")
    out.putalpha(a)
    return out


def prep(src, dst, how):
    from PIL import Image
    import numpy as np
    if how in ("sfx", "music"):
        return V.prep_audio(src, dst, music=how == "music")
    if how == "bed":
        ## a loop: its last second crossfaded into its first, a gust held down to the bed, and levelled to -30 LUFS (the dry tent is heard at about -33)
        raw = subprocess.run([FFMPEG, "-v", "error", "-i", src, "-ac", "2", "-ar", "44100", "-f", "f32le", "-"], capture_output=True, check=True).stdout
        x = np.frombuffer(raw, "f4").reshape(-1, 2).copy()
        k = 44100
        up = np.sin(np.linspace(0, np.pi / 2, k))[:, None]
        x = np.vstack([x[-k:] * up[::-1] + x[:k] * up, x[k:-k]])
        env = np.sqrt(np.convolve(np.pad((x ** 2).mean(1), k // 2, mode="wrap"), np.ones(k // 2) / (k // 2), "same")[k // 2:-(k // 2)] + 1e-9)
        x *= (np.minimum(1.0, 1.5 * np.median(env) / env) * 1.0)[:, None]
        tmp = dst + ".wav"
        subprocess.run([FFMPEG, "-y", "-v", "error", "-f", "f32le", "-ar", "44100", "-ac", "2", "-i", "-", tmp], input=x.astype("f4").tobytes(), check=True)
        g = max(-12.0, min(30.0, -30.0 - V.measure(tmp).get("lufs", -30.0)))
        subprocess.run([FFMPEG, "-y", "-v", "error", "-i", tmp, "-af", "volume=%.1fdB,alimiter=limit=0.7:level=false" % g, "-c:a", "libvorbis", "-q:a", "4", dst], check=True)
        os.remove(tmp)
        return
    im = Image.open(src)
    if how == "painting":
        return V.prep_image(src, dst, "painting")
    if how == "plate":
        ## ink on nothing: the paper shows through (luminance becomes the ink's alpha)
        g = np.asarray(im.convert("L").resize((760, 434), Image.LANCZOS)).astype(float)
        lo, hi = np.percentile(g, 3), np.percentile(g, 90)
        a = 1.0 - np.clip((g - lo) / max(1.0, hi - lo), 0, 1)
        out = np.zeros(g.shape + (4,), "uint8")
        out[..., :3] = (33, 27, 22)
        out[..., 3] = (np.round(a * 24) / 24 * 255).astype("uint8")  ## (a hatched alpha in 256 steps took a minute to encode)
        Image.fromarray(out).save(dst, "WEBP", quality=88, method=4, alpha_quality=80)
        return
    if how == "crest":
        g = np.asarray(im.convert("L")).astype(float)
        a = 1.0 - np.clip((g - 60) / 140.0, 0, 1)
        out = np.zeros(g.shape + (4,), "uint8")
        out[..., :3] = (33, 27, 22)
        out[..., 3] = (a * 255).astype("uint8")
        o = Image.fromarray(out)
        o = o.crop(o.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox())
        o.thumbnail((256, 256), Image.LANCZOS)
        o.save(dst, "WEBP", quality=92, method=6)
        return
    if how in ("key", "key_holes"):
        im = key_white(im, holes=how == "key_holes")
    im = im.convert("RGBA")
    px = np.asarray(im).astype(float).copy()
    px[..., 3] = np.clip((px[..., 3] - 60) / 170.0, 0, 1) * 255 ## the cut-out's grey halo
    im = V._trim_alpha(Image.fromarray(px.astype("uint8")))
    im.thumbnail((900, 900) if how == "bust" else (256, 256), Image.LANCZOS)
    im.save(dst, "WEBP", quality=92, method=6)


EXT = {"sfx": ".mp3", "music": ".mp3", "bed": ".ogg"}


def write_batch(batch):
    title, items_of = BATCHES[batch]
    bd = os.path.join(CLOUD, batch)
    os.makedirs(os.path.join(bd, "takes"), exist_ok=True)
    n = notes()
    groups, items = {}, []
    for it in items_of():
        groups.setdefault(it["key"], []).append(it)
    for key, takes in groups.items():
        files, info = [], {}
        for it in takes:
            src = V.raw_of(raw_rel(batch, it))
            if not src:
                continue
            how = it["prep"]
            rel = "takes/%s_%s%s" % (key, it["take"], EXT.get(how, ".webp"))
            dst = os.path.join(bd, rel)
            if not os.path.exists(dst) or os.path.getmtime(dst) < os.path.getmtime(src):
                prep(src, dst, how)
            words = []
            if n["picks"].get(key) == it["take"]:
                words.append("Claude's pick, provisionally in the game")
            if how in EXT:
                words.append(V.audio_info(V.measure(dst)))
            if n["flags"].get("%s_%s" % (key, it["take"])):
                words.append(n["flags"]["%s_%s" % (key, it["take"])])
            info[rel] = "; ".join(words)
            files.append({"file": rel, "label": it.get("take_label", "take " + it["take"].upper()), "take": it["take"], "prompt": it["prompt"]})
        if not files:
            continue
        first = next((f for f in files if f["take"] == n["picks"].get(key)), files[0])
        it0 = takes[0]
        items.append({"id": "%s_%s" % (batch.replace("v210_", ""), key), "kind": "audio" if it0["prep"] in EXT else "image", "group": title.split(": ")[0].replace("v2.10 ", ""),
                      "label": it0["label"], "text": it0["what"], "prompt": first["prompt"], "target": it0["target"], "file": first["file"], "take_label": first["label"],
                      "takes": [{"file": f["file"], "label": f["label"]} for f in files if f is not first],
                      "meta": {"context": it0["what"], "take_info": info, "lane": LANE}})
    for key, (target, home, secs, loop, prompt) in FILM.items():
        for t in "ab":
            rel = "takes/film_%s_%s.mp4" % (key, t)
            if home == batch and os.path.exists(os.path.join(bd, rel)):
                words = n["flags"].get("film_%s_%s" % (key, t), "")
                items.append({"id": "%s_film_%s" % (batch.replace("v210_", ""), key), "kind": "video", "group": title.split(": ")[0].replace("v2.10 ", ""), "label": "Film: " + key.replace("_", " "),
                              "text": "Plays at %s." % target, "prompt": prompt, "file": rel, "target": target,
                              "meta": {"take_info": {rel: "Claude's pick, provisionally in the game" + ("; " + words if words else "")}, "lane": LANE}})
    if not items:
        return print("batch %s: no takes yet" % batch)
    data = {"batch": batch, "title": title, "items": items, "actions": [
        {"id": "install", "kind": "install", "label": "Install accepted", "help": "Copies each accepted take over the provisional one at its target; nothing else.",
         "cmd": ["python3", "tools/ludo/v210_content.py", "--install", "--batch-name", batch],
         "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": False}]}]}
    with open(os.path.join(bd, "batch.json"), "w", encoding="utf-8") as f:
        json.dump(data, f, indent=1)
    with open(os.path.join(bd, "README.md"), "w", encoding="utf-8") as f:
        f.write("# %s\n\nInto the review table: `python3 tools/ludo/v210_content.py --import %s`, then `./scripts/review.sh`. The takes marked as "
                "Claude's pick are in the game provisionally; revert the commit \"provisional install: %s\" to drop them.\n" % (batch, batch, batch))
    print("batch %s: %d items, %d takes" % (batch, len(items), sum(1 + len(i.get("takes", [])) for i in items)))


def picks(batch):
    """The lane's own install: every key that has a pick, from cloud-review to its target."""
    from PIL import Image
    n = notes()
    seen = set()
    for it in BATCHES[batch][1]():
        if n["picks"].get(it["key"]) != it["take"] or it["key"] in seen:
            continue
        seen.add(it["key"])
        src = os.path.join(CLOUD, batch, "takes", "%s_%s%s" % (it["key"], it["take"], EXT.get(it["prep"], ".webp")))
        dst = os.path.join(ROOT, it["target"])
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if dst.endswith(".png"):
            Image.open(src).save(dst, "PNG", optimize=True)
        else:
            shutil.copyfile(src, dst)
        print("pick %s_%s -> %s" % (it["key"], it["take"], it["target"]))


def make(batches):
    import ludo
    from concurrent.futures import ThreadPoolExecutor
    ludo.LEDGER = LEDGER
    ludo.KEY = ludo.api_key()
    style = json.load(open(ludo.MANIFEST, encoding="utf-8"))["style"]
    failures, lanes = [], {}
    for b in batches:
        for e in entries(b):
            lanes.setdefault({"ambiance": "sfx"}.get(e["kind"], e["kind"]), []).append(e)
    with ThreadPoolExecutor(max_workers=max(1, len(lanes) * 3)) as ex: ## three at a time per endpoint
        for q in lanes.values():
            for i in range(3):
                ex.submit(ludo.worker, q[i::3], style, False, failures)
    if failures:
        print("FAILED:", failures)
    for b in batches:
        write_batch(b)


def main(argv):
    batches = [a for a in argv if a in BATCHES] or list(BATCHES)
    if "--cost" in argv:
        total = 0
        for b in batches:
            es = entries(b)
            c = sum(COST[e["kind"]] + (0.25 if e.get("cutout") else 0) for e in es)
            total += c
            print("%-15s %3d takes  %6.1f credits" % (b, len(es), c))
        print("%-15s %17.1f credits" % ("all", total))
    elif "--make" in argv:
        make(batches)
    elif "--batch" in argv:
        for b in batches:
            write_batch(b)
    elif "--picks" in argv:
        for b in batches:
            picks(b)
    elif "--import" in argv:
        for b in ([x for x in argv if x.startswith("v210_")] or list(BATCHES) + ["v210_player_moves"]):  ## (his moves are v210_faces.py's)
            V.do_import(b)
    elif "--install" in argv:
        V.install(argv[argv.index("--batch-name") + 1], "--dry-run" in argv)
    else:
        print(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
