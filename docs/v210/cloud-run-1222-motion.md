# Cloud run 12-22: living pictures (branch `claude/concurrent-motion-1222`)

Paintings already in the game, split into depth layers by Ludo and moved. Started from `claude/concurrent-art-1222` (f6ba33e).
The box: 4 cores, no graphics card, Godot 4.5.1 under Xvfb. **Everything was judged from stills and 24-a-second clips
rendered off-line. Nobody has seen it live at full frame rate.**

## Before and after

The flat painting, then the living picture at the start, middle and end of its move; its layers; a clip. In `docs/v210/img/motion/`.
The title's real "before" was the looping film: it is beside the new one under "What the opening was, and is".

| Picture | Before and after | Layers | Clip | Still wrong |
|---|---|---|---|---|
| The opening and the title | [stills](img/motion/splash_title_before_after.jpg) | [layers](img/motion/splash_title_layers.jpg) | [clip](img/motion/splash_title.mp4) | the closest frames are still a little soft (they start at 1.35 times the painting's size, 1.6 before); the final frame trims the left window and the right chair |
| The hotseat cover | [stills](img/motion/pass_cover_before_after.jpg) | [layers](img/motion/pass_cover_layers.jpg) | [clip](img/motion/pass_cover.mp4) | the guards move as flat pieces if you watch them; the frame crops them slightly |
| Plate: the breach stormed | [stills](img/motion/plate_storm_before_after.jpg) | [layers](img/motion/plate_storm_layers.jpg) | [clip](img/motion/plate_storm.mp4) | nothing found; the men themselves don't move |
| Plate: a capital taken | [stills](img/motion/plate_capital_before_after.jpg) | [layers](img/motion/plate_capital_layers.jpg) | [clip](img/motion/plate_capital.mp4) | the marchers are frozen mid-stride |
| Plate: the line held | [stills](img/motion/plate_held_before_after.jpg) | [layers](img/motion/plate_held_layers.jpg) | [clip](img/motion/plate_held.mp4) | the least gained of the five; one hat has a pale halo (the original has some of it too) |
| Plate: the open door | [stills](img/motion/plate_walkin_before_after.jpg) | [layers](img/motion/plate_walkin_layers.jpg) | [clip](img/motion/plate_walkin.mp4) | the marching men are softer than in the original; the cat's breath is small at the size it prints |
| How to Play: Secret orders | [stills](img/motion/howto_secret_orders_before_after.jpg) | [layers](img/motion/howto_secret_orders_layers.jpg) | [clip](img/motion/howto_secret_orders.mp4) | slightly soft edges on the letter and the candle |
| How to Play: the weather | [stills](img/motion/howto_weather_before_after.jpg) | [layers](img/motion/howto_weather_layers.jpg) | [clip](img/motion/howto_weather.mp4) | wins only narrowly; soft, faintly haloed edges on the officer; I made the rain fainter after the last review of it |
| How to Play: Fortune | [stills](img/motion/howto_fortune_before_after.jpg) | [layers](img/motion/howto_fortune_layers.jpg) | [clip](img/motion/howto_fortune.mp4) | a faint pale outline round the candles; the wheel doesn't turn |

![](img/motion/splash_title_before_after.jpg)

## HANDOFF

- **State:** done. Merged with the finish lane (869b500) and the art lane (7ff006d) at 0101b89, which is the tree tested below.
  The opening, the hotseat cover, four Gazette plates and three How to Play pages move; everything else is as it was.
- **Turn it all off:** Settings, Moving paintings, Still (or The old films for v1.9's title). For good: revert the
  "provisional install: living …" commits (newest first); the code then shows what it showed before. The first of them also holds
  `title_loop.ogg`, the film's sound.
- **What changed in code:** new `game/ui/living_picture.gd`; `living_painting.gd` prefers a stack to a film; one line each in
  `game_screen.gd` (the cover) and `war_gazette_page.gd` (the plate); the launch's curtain in `title_screen.gd`; the setting.
- **Proof, on 0101b89:** the full suite, 1,943 facts, none failed; `check.sh`; probes `v211l` (22 facts), `v27s`, `v210a`, `v211c`,
  `v29g`; the first-launch walk, both halves, a whole war played from a true launch (its first half on the merge before the last
  fix). `v19` fails one fact (the capital-taken film doesn't show in time), and fails it the same way on this branch's base.
- **Pick up from:** nothing is waiting. What is left in the inventory is low value.

## For Alex, shortest first

1. **Look at the opening.** Start the game and touch nothing for ten seconds. If you miss the old film: Settings, Moving
   paintings, The old films.
2. The title now waits 2.4 seconds at a launch before its words come up (any key, click or movement skips it). Too long?
   `SOLO_SECS` in `game/ui/title_screen.gd`.
3. The review batch is `v211_living`: `python3 tools/ludo/living.py --import`, then the Review Table. Reject a picture and
   press the button, and it is still again. Each is also its own "provisional install" commit.

## What the opening was, and is

| | Until now | Now |
|---|---|---|
| The launch | The title faded up from black in 0.6 s over a looping Ludo **video file** (`title_loop.ogv`, 1664×960 upscaled from 480p, 4.7 s, 1.4 MB). The film's camera is locked (the title panned the whole film a few pixels); flags flap, sunbeams pulse. The painting itself shows only for the first quarter second, or with films off (and went on panning even then; Still is now still). | The **painting**, in seven layers. The camera starts close on the harbour windows and comes back over the table to the whole room in 9 s, then drifts and never loops. The title's words come up after 2.4 s. |
| A war's start | A second film, `cut_intro.ogv` (7.3 s: officers walk in, the old marshal turns). | Unchanged. It has people acting in it, which layers can't do. |

![](img/living_title_old_new.webp)
Left the old film, right the new title, both mid-move.

A fresh pair of eyes, shown the two unlabelled, chose the new one "clearly": *"It keeps map borders, flag crests, globe
cartography and individual toy soldiers. A smears all of these … B says 'the war room is being revealed to you'. A feels like
a video loop."* It gave the old film one advantage, more life in the flags, so the new flags were made to move more. The
glaring fault it found was in the old one: the tricolour's crest melts and re-forms.

## Verdicts

| Picture | Verdict | Why |
|---|---|---|
| Title and opening | **Moves** | Above |
| Hotseat cover | **Moves** | Fires flicker, sparks rise, real depth. "Better, modestly." The guards were then set to slide less |
| Plates: breach stormed, capital taken | **Move** | "The best of the four"; "better, smoke and flames carry it" |
| Plate: the line held | **Moves** | "Better, just" |
| Plate: the open door | **Moves** | "Better, slightly". The cat breathes |
| Plate: the rider | Still | Three tries: bobbing, then cloak and swimming clouds, then cloak, rain and dirt. "Toss-up" each of the last two times. A gallop needs legs |
| Plate: the crowns | Still | The ground tore open around the monks and hooves ("worse than still"). The rarest plate |
| Victory ending | Keeps its film | The film has gulls, broadsides and a flag that truly flies. Layers can't match it |
| The painted officer (portrait) | Keeps his loop | Layers, breathing and lamplight looked the same as the loop he has, at the size he is seen |
| How to Play: Secret orders | **Moves** | "Better … the calmest beside text" |
| How to Play: Fortune | **Moves** | "Better" once the ranks behind were fused back into the painting |
| How to Play: the weather | **Moves** | "Better, narrowly": the rain reads as rain |
| How to Play: the clash, the scramble | Still | In layers the muskets, fort and flags tore. Left whole with only smoke, fire and embers moving, nothing is wrong and too little happens: "toss-up" |
| How to Play: the charge | Still | A pale halo round the flag, the brightest thing in it: "worse" |
| How to Play: the round | Still | Clean, "but so little happens that it gains little" |
| Service record backdrop | Still | Split, never built: it stands at about an eighth of its brightness behind the panels |

![](img/living_cover.webp)
![](img/living_plates.webp)
Tried and not kept. The victory film (left) against my layers (right), then the officer's loop (left) against his layers (right):
![](img/living_victory_film_layers.webp)
![](img/living_officer.webp)

## The inventory, by how often a player meets it

| Picture | How often | Today | Now, or the cost to try |
|---|---|---|---|
| Commanders' faces (14, six moods) | every screen of every war | sprite loops (idle, talk, reactions) | leave: they already live |
| Title | every launch | film | **living** |
| Hotseat cover | every turn at one computer | still | **living** |
| Endings (8 paintings) | every war's end | a film each | leave: the films are better |
| `cut_intro` and five cutscenes | once a war | films | leave: they have acting |
| Gazette plates (6) | every war's end, if it is opened | still | **four living**; the crowns and the rider stay still |
| *— below: not done, for a yes —* | | | |
| How to Play, seven pages with smoke or candles | a first evening | still, about half the screen | **three living**, four tried and left still |
| How to Play, the other 19 pages | a first evening | still | 1 each. Low value, after the seven: crowds and thin steel tear |
| 3. The painted battlefields (9) | only with the 3D land off | still | 1 to 2 each. Low value: figures and smoke already move over them |
| 4. Service record backdrop | every visit | still, very dark | already split; 0. Needs a lighter backdrop first |
| Rank boards, postings, weather plate, ink country | often | small emblems | leave: too small to show it |
| The per-round Gazette Extraordinary | after a big round | its engravings aren't installed | the same component takes them when they are |

## How it works

`docs/ASSETS.md`, "Living pictures". One component (`game/ui/living_picture.gd`), one json a picture. The lesson of the second round: cut out only what has
air round it. Crowds, bayonets and flags on poles tear; fuse them back into the painting (`also`) and move candles, veils, rain. Callers changed by one
line each: `living_painting.gd` (title, endings), the hotseat cover, the Gazette's plate. The title also has the curtain.
Built but used by no picture that shipped: the normal-map lamps and a rig's parent and child parts (the officer's trial used the rig).

## The ledger

**20 Ludo credits of 80**, every one a layer split (`cloud-review/living_ledger_1222.json`). One of them was my mistake: the first
officer was the old silhouette file, not the painted one. Nothing new was painted. The normal map was free.

## Not verified

- Motion at a real 30 or 60 frames a second, by anyone; the feel of the pointer's lean.
- A real graphics card. What a title frame costs here in software, over two runs: living 35 to 38 ms, the old
  film 28 to 34 ms, a still 20 to 23 ms. A laptop's integrated chip should
  carry seven part-screen layers easily, but nobody has measured it.
- Sound: the harbour's room tone plays under the title as a file taken from the film. A probe saw it playing; nobody heard it.
- The exported game, played. A Mac pack made here holds all seven stacks whole and the title's sound; nobody has opened one and looked.
- Forward+ (the game's own renderer): all of this ran on OpenGL. The engravings print through a `CanvasGroup`, the likeliest
  thing to differ.
