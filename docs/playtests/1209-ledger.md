# A first-time player's first hour: the ledger (9 Dec 2026, v2.8 at 9383f9a)

A fresh-eyes playtester, barred from the source, played the tutorial, a war on the Known World to round 4 and the
Road's second posting to its claiming dice, on a software-GL Linux box with no sound card. Their F-numbers are kept.
Each finding was reproduced (or the mechanism found in the code and then shown by a probe fact or test) before
anything was changed. States: **fixed** (with its proof), **by design, made clearer**, **for Alex** (it would change
what the game does, not how it reads), **not reproduced**.

Proof lives in probe `v28p` (`tools/shots/v28p.gd`, 26 facts at 1440×900) and `tests/test_v28b.gd` unless named.

| F | Finding | Reproduced? How | State | Proof |
|---|---|---|---|---|
| F1 | After "Use this plan", one press of ORDERS sealed the round | Yes, by the code: `plan_dialog.gd` "Use this plan" called `session.begin_orders()`, so the dial under the hand said SEAL, and the next press sealed attacks never seen | **Fixed.** The plan stays in the step it was adopted in; the log says the plan is on the sheet to look over; ORDERS goes on to the orders | `v28p` F1 (4 facts: still reinforce, dial ORDERS, the log line, ORDERS then shows the orders unsealed) |
| F2 | The advisor's plan strips the land his own line warns about | Yes: the plan is `Ai.plan` (veteran), and `SealWarning` stands aside for the advisor's own columns | **Made clearer; the plan itself is for Alex.** The plan's dispatch now names each land it leaves open, who could take it with how many, and says it is a risk he would take | `test_v28b` `_plan_says_its_risk` (2 facts) |
| F3 | The recruit cap per land is unexplained when it bites | Yes (the toast's words) | **By design, made clearer.** The toast gives the rule and its reason ("1, plus 1 for each land of yours touching it … so a lonely outpost can't become a fortress overnight"); the bar's hint reads "Each land takes up to 2 × (1 + your lands touching it)" | `test_v28b` |
| F4 | Which lands border which is hard to read; the "does not border" toast stayed into the battles | Yes: the toast named only the two lands; nothing cleared a toast at a phase change | **Fixed (words).** The toast names the lands that do border ("Crest borders Peak, Rift and Steppe."), crossings included; a new phase starts with no toast. Lighting valid targets while dragging is new behaviour: for Alex | `v28p` F4 (2 facts) |
| F5 | Odds against results: "likely" lost; "TOSS-UP 50%" for 10 v 7; the road clash and the assault read as a contradiction; "at once" | Yes, all four: the 50% was against 10 (7 + 3 dug in); "likely" was priced against the men there then, and Quill reinforced; the two report lines were the clash on the road, then the assault by what was left | **By design, made clearer.** The order card says what it is against ("Against 3 in Peak: 1 in the field and 2 dug in (the shield)"); the plan's line adds the odds if the owner reinforces fully, when they differ; the held line says "(all that was left of Dad's 10 after the clash on the road)"; one commander's several columns are named as columns, and "at once" is said only of several commanders | `v28p` F5; `test_v28b` `_report_joins_up` (2), `_plan_says_its_risk` |
| F6 | "Turn in for +4" with one card did nothing | Yes: it was disabled, but drawn as a live plate | **Fixed.** An out button is drawn flat with dim words; the turn-in says "A set takes 3 cards (you hold 1)"; Pick the best set is out too, with its reason in a tooltip | `v28p` F6 (3 facts) |
| F7 | The first SEAL after OK on an attack's card was swallowed | **Not reproduced.** Two real clicks a frame apart (OK, then the dial, the pointer jumping as xdotool's does) sealed every time here. The likeliest reading of the shots: the OK click was the one lost on that box (the card was still up for the SEAL click), and the dial then did seal on the next press. No change made | Not reproduced | `v28p` F7 (the fact stands as a guard) |
| F8 | The log's "Attack ordered … with 9" went stale after the card lowered it to 6; the token showed 3, not 4 | Yes for the log. The token is by design: it counts the field army, and the shield beside it the garrison (3 + 1 = the card's 4) | **Fixed (log); made clearer (token).** The order's log line follows the card's number; every land tip with a garrison says what the shield is | `v28p` F8; probe `v28b` b019 |
| F9 | The title's buttons move: Continue pushed the Road down under New War | Yes, by the code (the Road went after New War when a Continue came in) | **Fixed.** The Road stands above New War whatever is lit | `v28p` F9 (title) |
| F10 | Ensign on the victory screen, Major on the title | Explained: the game-over plate steps the rank up as a ceremony after a delay; on the slow box the shot came first. The tutorial's merit is the Road's First Command as well | **By design.** Medals feeling cheap (6 of 30 after the tutorial) is for Alex | (no change) |
| F11 | The claiming dice's throw again took ~90 s, Hurry or not | Partly: Hurry hurried the claims but not the dice for the order or the pauses between throws. The 90 s itself is this box's frame rate | **Fixed (Hurry).** Under Hurry the dice roll at 3× along the felt (in flight too) and the pauses shorten | `v28p` F11 (0.5 s against 1.5 s) |
| F12 | Phase banners sit over lands the player needs | Measured: 2.3 s on the clock (longer in wall time on a slow box), mouse-through already | **Fixed (polish).** The banner goes up and away when the pointer moves onto it or the map is clicked or dragged | `v28p` F12 (2 facts) |
| F13 | A rival's speech bubble drawn over the pause | Yes (shot 136, and the probe's own picture): the bubble is `top_level`, so it drew over every veil whatever its z | **Fixed.** While a veil is up (a question, the pause, settings, cards, the plan, How to Play) the words are put away, and come back after if their time isn't up | `v28p` F13 (2 facts) |
| F14 | The Ring showed a flat grey sheet first | Yes: a new war on the land shows the chart while the land is laid out (20 s on that box) | **Made clearer.** "Laying out the land… the chart until then" stands beside the 3D/2D chip while it builds | `v28p` F14 (2 facts) |
| F15 | The Road's header named III while II was selected | Yes: the header names the seal broken, not the posting that waits | **Fixed (words).** "… The seal is broken on The Company's Ledger. Next on the Road: The Open Door." | `v28p` F15 (2 facts) |
| F16 | The tutorial's battle playback is long | Measured as this box's GL; "Skip battles ▶▶" is on the theater, Skip ▶▶ and Esc on the bar | **By design** | (no change) |

## What the player never understood (section 4)

| Icon or word | State | Proof |
|---|---|---|
| The red circled X, the white flag on a circle | **Fixed:** every fate mark has a tooltip under the pointer ("A red cross: last round a column was thrown back from these walls.", "A broken banner: …", "A pale chevron: …", "A red cross on a road: …") | `v28p` F9 (mark) |
| The small shield with a number | **Fixed:** the land tip says "The shield is the garrison: dug in, they never march, and they defend with the rest." | `test_v28b` / land tip |
| "at once" | **Fixed:** said only of several commanders; one commander's columns are named as columns | `test_v28b` `_report_joins_up` |
| The recruit cap's reason | See F3 | |
| Fortune's pips in the roster | **Already told:** the roster panel's tooltip explains Fortune's stars and the meter. Not changed | (roster.gd) |
| Which sea crossings count | **Made clearer** through F4's toast, which lists every land a land borders, crossings included. The map's drawing of crossings is for Alex | `v28p` F4 |
| Score 15 to 15 with "–" | The roster's tooltip says "score is lands + region bonuses". Not changed | |

## Not verifiable here

Sound (no sound card); feel and animation smoothness on a real GPU; the land in 3D at speed. The box renders in
software, so every timing the player called slow was measured on the clock, not by eye.

## Round 2 (a second first-time player, the same day, on 4ed701d)

The same rules as above. His report numbers G1 to G10; proof is in probe `v28p` (its round-2 facts, `tools/shots/v28p.gd`
header) unless named.

| G | Finding | Reproduced? How | State | Proof |
|---|---|---|---|---|
| G1 | A round of rolled battles is slow; Auto-roll seemed to stop mid-fight; Skip battles found late | Mapped through the recording's timeline: Auto-roll at 045 carried the Assault on Mill to its end (049 shows it over); 051 is the next fight, the Assault on Ridge, which asked again. So Auto-roll works, but for one battle: `battle_theater.play()` reads "Roll yourself" from Settings for every fight | **Made clearer; pacing unchanged.** The first time a battle of yours runs on its own (Auto-roll pressed, or Roll yourself off), a line over the strip says "The next asks again: Skip battles ▶▶ settles the rest of the round", and Skip battles glows; once a war. The Auto-roll chip's tooltip says the same. Making Auto-roll stick for the round is for Alex | `v28p` G1 (2 facts) |
| G2 | In the regroup, clicks on a land were silent | Yes: the MANEUVER click path only selected | **Fixed (words).** A click that marches nothing says: "The regroup: drag from one of your lands to another of yours beside it … No recruits now: they come after you press MARCH." | `v28p` G2 |
| G3 | The advisor's plan left Cape on 1 against a threat it named | (F2's class) | **With Alex** (the plan's choices); its words already name the risk | (F2) |
| G4 | The column met on the road, and the card had priced only the walls | Yes: the card's odds are for the assault | **Made clearer (words).** When the target's men could march back, the card says "If Quill marches on Rift this round, the columns meet on the road first: the odds above are for the walls, after.", with a tooltip on the border clash | `v28p` G4 |
| G5 | "Pick the best set" lit and pressable with 1 card, a press said nothing; "not yours" unexplained | Yes: F6 had flattened the turn-in only; Pick the best set was disabled but drawn as a live chip | **Fixed.** Both out buttons are drawn flat; a press on either says why in the status line ("No set yet: a set is three cards alike, or one of each kind, and you hold 1. A card comes with the first land you take in a round."); the card says "not your land: no free soldier", with a tooltip | `v28p` G5 (3 facts) |
| G6 | Clicks past the recruit cap made no mark on the land | Yes: the refusal was only a toast at the foot | **Fixed.** The land shakes and a word rises over its token ("Full: 4 at most"); the toast with the rule stays | `v28p` G6 |
| G7 | The battle screen opens washed out | Measured in the recording (2 fps around 2266 to 2284 s): the battle's words fade in over 0.35 s on the clock after the land rises; on this box that took about 1.5 s of wall time. The 3D field's own look is unchanged | **Not ours: the box's frame rate.** No change | (recording) |
| G8 | Numbers under the dice ("33 ⚔ 35") | Yes: the rail totals had a tooltip with the formula, but nothing said what they were | **Made clearer.** The plain line under the odds: "The higher total wins the volley (a die × 5 + the men firing: the numbers on the rail)" | `v28p` G8 |
| G9 | "If it turns", "Surge onward", "Less ▲" | Surge, Fortune and More/Less had tooltips; "If it turns" had none | **Made clearer.** "If it turns" says what the call is and when the officers make it; Less says it folds the lines away | `v28p` G9 |
| G10 | Not recorded by the player | | Nothing to do | |

### Section 4, round 2

| Icon or word | State | Proof |
|---|---|---|
| Numbers under the dice | See G8 | |
| "If it turns", "Surge onward", "Less" | See G9 | |
| The "≤8" tags | **Fixed:** an enemy land wearing one says in its tip, for example, "≤8 on the map: the most Quill could have here once this round's recruits are placed (5 now, and a land takes at most 3 new)." | `v28p` §4 (ceiling) |
| The dot rows beside region bonuses | **Fixed:** the pointer on a bonus and its dots says what the bonus pays and that each dot is a land in its holder's colour, a hollow ring held by no one | `v28p` §4 (region) |
| How Score is counted | **Fixed:** the report's Score heading (and the ending chart's Score chip) says "a point for every land you hold, and a region's bonus on top for every region you hold whole … Armies don't count" | `v28p` §4 (score) |
| The shield badge | Unchanged: the shield sits on the token, so the pointer on it is on the land, whose tip already says what it is (F8) | `v28p` F8 |
| Cards: "not yours", when a card comes | See G5 | |

### Round 1's findings, re-walked

| F | Round 2 |
|---|---|
| F1 | **Held.** The plan stayed on the sheet; ORDERS, then SEAL, in both wars |
| F2 | **Held as words**; the plan itself is G3, with Alex |
| F3 | **Held and praised** ("explains the rule in one sentence with the numbers for this land"); G6 adds the mark on the land |
| F4 | Not re-walked (no drag to a land that doesn't border) |
| F5 | **Held**; G4 is the same class at the road, now fixed in words |
| F6 | **Half fixed**, the other half is G5 (now fixed) |
| F7 | Not re-walked as such; every seal went through |
| F8 | **Held**: the log read "Attack ordered: Rift → Sound with 4" after the change |
| F9 | **Held and praised** (the red cross tooltip); the title's order not complained of |
| F10 | Not re-walked |
| F11 | Not re-walked (no long claim) |
| F12 | Not complained of |
| F13 | **Held**: no complaint (pause opened twice) |
| F14 | Not re-walked (The Ring was opened only to its first reinforcement) |
| F15 | **Held**: no complaint from the Road |
| F16 | Its class is G1 |

### Sound, from the recording

- **The silence after the victory sting (about 1639 to 1651 s):** not by design. The victory film (7.3 s, with its own
  track at -21.7 LUFS) played on this box's software decoder slower than its sound: the track ran out, the picture went
  on, and the film was closed only by its 20 s guard; the ending's music came in at 1651 s. **Fixed:** a film is now
  closed 2.5 s after its own length (`cutscene.gd` `guard_ms`), so on a slow machine the silence is at most about 2.5 s.
  `v28p` (sound).
- **True peak -0.5 dBFS:** every 10-minute stretch of the hour peaks at exactly -0.5 dBFS, which is the master bus's hard
  limiter ceiling (`audio.gd`, `ceiling_db = -0.5`), so the limiter catches transients and nothing clips. The hot moments
  are clicks (a third of the player's clicks peak above -1.5 dBFS) and musket shots and volleys (the files peak at
  -1 dBFS), against a mix of -21.7 LUFS. No bus is hot; whether the click and the muskets sit too far forward is an ear
  question for Alex.

## Round 3: a third first-time player (9 Dec 2026, v2.8.2 at 892daf2)

Same brief: no source, the Known World against Oren (Easy) and Quill (Medium), four of eight rounds, then Quit to
title and the Service Record; 148 looks and an hour's recording. His H-numbers are kept. He praised the round-2 words:
the attack card ("the best thing in the game"), the walk-in warning ("exactly the right moment"), the round report,
the pause's saved-war line. Proof is probe `v28h` (`tools/shots/v28h.gd`, 26 facts at 1440×900 on the Knife) and
`tests/test_v28h.gd` unless named.

| H | Finding | Reproduced? How | State | Proof |
|---|---|---|---|---|
| H1 | Walk-ins: how much to leave home, who can reach a land; the advisor's plan beat three rounds of his | Yes: the card said "keeps N at home" and named a threat only once a land was already open | **Made clearer (words).** An attack's card names the biggest force that could reach the land it leaves this round ("Varek could bring up to 2 against Harbor this round"), with a tooltip: keep more than that or expect a walk-in. Anything more (a reach overlay, the plan explaining itself) is for Alex | `v28h` H1 |
| H2 | "1 attack" with two columns at one land | Yes: the bar counted targets | **Fixed.** "2 attacks on 1 land" (one column a land still reads "3 attacks"); the plan's log line likewise | `v28h` H2 |
| H3 | Review listed one of two orders; the wheel moved the panel | Yes for the list: the drawer is short at 1440×900 and the orders sat under the recruits and the cards. The wheel: not reproduced (shots 124 and 125 show the panel where it was) | **Fixed (layout).** The drawer shows the orders first | `v28h` H3 |
| H4 | Esc skipped every battle left without asking (on the map; and in a battle just after ? Dice closed) | Yes: Esc called skip on both | **Fixed: Esc asks once a war.** The first Esc over the battles says "Esc again to skip the rest of this round's battles. Space plays on." (a toast on the map, a line over the dice in a battle); a second within 4 s skips, and from then on that war one Esc does. Esc on ? Dice closes it only. The bar's hint reads "Esc twice: skip the battles" | `v28h` H4 (3 facts), `tests/test_v28h.gd`; `v113` B-007 and `v28f` now press Esc twice |
| H5 | Deployment card "0 armies · 1 in the garrison (+3 arriving)" beside a token of 3 | Yes: the card left the placed recruits out of its count | **Fixed (words).** "3 armies · 1 in the garrison (3 of them just placed)": the token's count, and what is new | `v28h` H5 |
| H6 | Pause said ROUND 4 during round 3's report (ROUND 1 in round 1's battle); "this round" named none | Yes: the pause read `world.round`, which moves on when a round's battles resolve; the plate reads the round being fought | **Fixed.** The pause names the plate's round, and says which round a war picked up again starts at: "Round 3's battles are already saved: quit now and you'll come back to the start of round 4" | `v28h` H6 (4 facts) |
| H7 | One thing left up under the next: the surge prompt under the seal warning; a stale BORDER CLASHES under THE BATTLES; last round's result card under the next banner | Yes, all three: nothing cleared a toast when a question opened; a report skipped by Esc left its caption (stale since its last battle) and card showing, and the next report began with them | **Fixed.** A question or the seal clears the passing word (and an armed surge pick); a report begins with nothing of the last showing; after a battle the caption is that battle's | `v28h` H7 (3 facts) |
| H8 | Oren's bubble covered the battle's title | Yes: the bubble sits beside the portrait, level with the subtitle | **Fixed.** A commander's words drop below the title, the odds and the rule line | `v28h` H8 (2 facts) |
| H9 | "35 v 7": who won? ? Dice covered his portrait and count | Yes | **Fixed (words, layout).** A plate reads "35 beats 7" / "10 loses to 16", its tooltip "Governor Quill wins the duel: you lose a man."; ? Dice opens in the middle of the field, clear of both commanders | `v28h` H9 (3 facts) |
| H10 | "A set takes 3 cards" drawn like the button beside it | Yes: G5's flattening kept a faint edge on it | **Fixed.** No fill, no edge: a line of words. Pick the best set keeps its faint edge (a chip that is out) | `v28p` H10 |
| H11 | Service Record: "not yet met" after four rounds with both | Yes, and not the play tool's fresh profile: a war is kept when it ends, and his was left at round 5 | **Made clearer (words).** "no war together finished yet"; "No wars yet: a war is kept here when it ends, won or lost (one left unfinished isn't)." Counting an unfinished war is for Alex | `v28h` H11 |
| H12 | Ten quick clicks took two minutes to answer | Not reproduced as the game's: every later batch with a 1 s gap answered at once, and this box draws a frame a second or more | **Skipped** (the director's ruling) | |
| H13 | A red-coat figure on a blue base read as the red side | By design (the figure is the unit's, the base the side) | **Made clearer (words).** The war's first battle says once in its first line: "Each figure stands on its commander's colour". No repaint | `v28h` H13 |

### Section 4, round 3

| Icon or word | State | Proof |
|---|---|---|
| Recruit sum: "connected", "levée", which land is the capital | **Fixed:** the sum's tooltip says each part ("connected 1: one for every six lands in your biggest unbroken stretch", "levée 1: the people rally to whoever trails the leader…", "capital 2: your capital's treasury (Throne)…") | `v28h` §4 |
| "Lone holdout / Company / Regiment dice" | **Fixed:** the name's tooltip says it is the look of the dice by the men left, and that ? Dice lists them | `v28h` §4 |
| Border clash, assault, scramble | **Fixed:** the report's line for each says on hover what it is | `tests/test_v28h.gd` |
| 35 v 7 | See H9 | |
| Shield badges, "≤N", region dots | Held from round 2 (tips on hover); he got answers where he hovered | |
| Eagle and crown icons; "no calls in a clash" and spending a favour; the step counter growing (9 → 14) | **For Alex** (what a mark on the map should say, and whether the report should count its steps ahead) | |

### Rounds 1 and 2, re-walked

| | Round 3 |
|---|---|
| F1 (the plan sealed the round) | **Held**: round 4's plan stayed on the sheet, he looked it over and sealed |
| F4 (a toast into the battles) | **Held**; H7 is the same class at a question, now fixed |
| F5 (what the odds are against) | **Held and praised** (odds in words and percent, "If they reinforce fully") |
| F6 / G5 (out buttons) | **Regressed as H10**: the turn-in still read as a button; now fixed |
| F8 (the log's numbers) | **Held**: "Marsh → Shoal with 13", "Wold → Shoal with 7" |
| F9 (the red cross; the title) | **Held** (explained on hover; "Continue · The Known World, round 5") |
| F13 (bubbles over the pause) | **Held**: the pause was clean |
| G1 (Auto-roll) | **Held**: "This battle rolls to its end on its own. The next asks again" read and praised |
| G2 (the regroup's silence) | **Held**: a click opened Moor's card with its March buttons and a tip |
| G4 (the road) | **Held**: two lands at one target read "each a front" |
| G8 (the rail's numbers) | **Held** for the formula; the plates' winner was H9 |
| G9 ("If it turns") | **Held and praised** |
| F2, F3, F7, F10, F11, F12, F14, F15, F16, G3, G6, G7 | Not re-walked, or no complaint |

### Sound, from the recording

- **Silence from 2631 s to the end (116 s), the Service Record after Quit to title:** a bug, not by design. The title
  after Quit was near silent (-56 dB against the menu track's -27) and the Service Record dead silent (-91 dB). Shown
  headless: when the music changes twice inside one 1.2 s fade, the new track is handed to the player still fading out,
  whose fade then stops it; the mood is already "menu", so the title and the record asking for "menu" again did
  nothing. **Fixed** (`audio.gd`): each music player's fade is killed before the player is given a new one, and the same
  mood asked for over silence starts again. `v28h` music (2 facts). What changed the music twice in a second on his
  Quit is not pinned; the fix holds whatever did.

## Round 4: a fourth first-time player finishes a war (9 Dec 2026, v2.8.3 at 6638a8f)

Same brief, to the end: the Known World against Oren and Quill, six rounds, won 18 to 13 to 1; rounds 1 and 5 by hand,
the rest on the advisor's plan; then the ending, the Service Record and the title. About 105 looks. His war is kept
(`wars/20261209T112957-1796816431.json`) and probe `v28j` (24 facts) replays it to the moments below.

| J | Finding | Reproduced? How | State | Proof |
|---|---|---|---|---|
| J2 | The call in Assault on Keep wouldn't move: PRESS ON, Space, PRESS ON, Space; only Auto-roll cleared it, then 50 s of nothing | **Yes, a bug, not the box.** His sheets hold no call in any round, and the plate's dead buttons ("No reserves", "Cut off") were the defaults of an empty `session.pending` (the round held 0 reserves and Fall back to Pass). He clicked NEXT five times during the swoop down to Keep; `cinema.advance()` moved on under the opening battle, settled it (`release_live`), and the battlefield then asked for a call that no longer existed. Reproduced from his round 5: NEXT once in the swoop, then the same plate, and Space recorded nothing | **Fixed.** NEXT waits while a battle opens; and a call whose only live choice is PRESS ON isn't asked (the battle says "Cut off, and no reserves at home: your men press on." and goes on). Space on a real call answers at once | `v28j` swoop, only, call |
| J1 | Victory said Ensign with 2 medals; the record said Major and 6 | Yes, on the clock: the ceremony's tweens run on game time, which steps at most ~0.13 s a frame; his box drew the ending a frame every second or two, so 45 s held ~2 s of ceremony | **Fixed.** "Ensign to Major: three ranks." from the first frame; the ceremony ends by the clock after 8 s; medals past the shelf's room named beside it; each medal's name and reason on hover (that tooltip existed: one hover, one look, on that box) | `v28j` ending (4 facts) |
| J6 | The score's (i) said nothing on the Final Reckoning; the rule only under the final standings; "Only land counts when this resolves" | The tooltip is on the header (2.8.2); not shown in one look on that box. The rule's place and the advisor's words: yes | **Made clearer.** The first round's report says the rule under the standings; the advisor's and the report's last-round words say "What you hold when this resolves is your final score". The voiced "Only land counts now" is the advisor's recorded line, unchanged | `v28j` report, `tests/test_v28j.gd` |
| J3 | 42% against 17 on the card, 23% against 20 in the battle | Yes: Oren placed 3 at Keep | **Made clearer.** The battle's first line: "Captain Oren reinforced Keep: 17 became 20" | `v28j` opens |
| J4 | 3D battle: troops and badges opposite the names and portraits | Partly: the badges follow their troops, and the troops stand where the map puts them (the attacker at the border it crossed); the portraits are fixed, attacker left. Which side a column lands on is the camera's | **For Alex** (camera or portrait placement; shots 075, 077, 080, 042) | |
| J5 | Back from the Service Record went to the title; the war's report gone | Yes | **Fixed.** Back returns to the ending | `v28j` record; `v27r` |
| J7 | Quill seemed to have two capitals | Yes: the report never said the court moved | **Fixed (words).** "…capital, Reef; the court fled to The Strait, the new capital." | `tests/test_v28j.gd` |
| J8 | The walk-in card warned about Lagoon, not the 4% attack | Yes | **Made clearer (words, no new stop).** The card, when it's up, adds "And the attack you'd seal: Pass → Keep, a toss-up (42%)." | `v28j` seal |
| J9 | Merit box's last line against its frame | Yes | **Fixed.** Room for the corners | `v28j` record |
| J10 | Oren's name over the card-set marker | Yes | **Fixed.** Names move off any marker | `v28j` chart |
| J11 | Fortune on the portrait, never offered | By design: offered only after an exchange that goes badly (his sheets record no Fortune offer) | **Made clearer.** "Fortune: offered when an exchange goes badly"; the tooltip says the call plate offers it, on Auto-roll too | `v28j` fortune |

### Rounds 1 to 3, re-walked

| | Round 4 |
|---|---|
| F1 (the plan sealed the round) | **Held** (four rounds on the plan, each looked over) |
| F5 (odds in words) | **Held and praised** ("likely", "near certain") |
| F10 (the ending's rank against the record's) | **Regressed as J1** (it was called by design); now fixed |
| G1 (Auto-roll's line) | **Held** ("This battle rolls to its end on its own" read); the stall after it was J2 |
| H9 (plates) | **Held** ("30 beats 15") |
| H10 (the out turn-in) | **Held** ("A set takes 3 cards (you hold 2)" read as words; Pick the best set and Turn in worked) |
| H11 (Service Record's wars) | **Held** (the finished war listed, "1-0 against Oren and Quill") |
| H13 (the base is the side) | **Held in words**; the 3D sides are J4 |
| The walk-in warning, the round report | **Held and praised** |
| H2, H4, H6, H7, H8 and the rest | Not re-walked, or no complaint |

### Sound, from the recording

- **The ending film's eight bursts (2113–2121 s):** the box, not the film. The film's own track (`cut_victory.ogv`,
  7.3 s) is continuous; the recording has ~0.8 s of sound, then ~1.6 s of silence, over and over: the video's audio is
  fed as its frames are decoded, and this box decoded far slower than real time. Nothing changed.

## Round 5: a second evening, a Secret-orders war to the end (9 Dec 2026, v2.8.4 at 07ae053)

Round 4's profile (a Major), the Marshal's Road opened and left, then a New War on Breckenridge and Vail against Hask
and Oren, Secret orders, eight rounds: his order done in round 7 (a walk-in on Fremont Pass), broken in round 8
(Hask took Fremont Pass 13 against 6), Hask won 20 to 10 to 2. About 150 actions; quit and Continue at round 4 worked.
His war was not kept on the box (the profile's `wars/` is empty), so probe `v28k` (18 facts) stages the moments on the
same map, a Capital war of the same three, and `tests/test_v28k.gd` holds the words.

| K | Finding | Reproduced? How | State | Proof |
|---|---|---|---|---|
| K1 | His claim's border land took only 2-3 recruits while Hask could bring 18; nothing said so before he committed | Yes: the levée's cap (1 + 1 per land of yours touching it) is the rule, and nothing tied it to a standing claim | **Made clearer (words + Auto-place; the cap unchanged).** While our claim stands, the advisor's claim line names each of its lands an enemy can out-number however we place, what he could bring, and the cap; Auto-place fills those lands first, to their cap (through the same `add_place` a click uses). Whether the cap should give way is **for Alex** (question 21) | `v28k` claim (2 facts), `tests/test_v28k.gd` K1 (6) |
| K2 | Final round: the claim card said holding wins, the advisor said the score decides | Yes | **Fixed.** With a claim standing the advisor says the claim first, then the points (ours or a rival's), unvoiced; the last orders' caption the same | `v28k` final, `tests/test_v28k.gd` K2 (4) |
| K3 | A recruits' refusal note stayed over the attack card's buttons, and as a ghost in round 8 | Yes: the note's clock was the only thing that took it down, and the recruits → orders step isn't a phase change | **Fixed.** It goes when the plan step or the phase turns, and when a card opens over it | `v28k` toast (3 facts) |
| K4 | Cancel attack logged nothing; round 7 showed no arrow for a logged attack | The cancel: yes. The arrow: no. His round-7 attack marched (the report: "Walk-in! You marched into Fremont Pass while Commodore Hask was away"); shot 123 is the battle report after it, the column already in | **Fixed (the log).** "Attack called off: Camp Hale ➜ Fremont Pass." from the card and from the orders list. The arrow: nothing wrong | `v28k` cancel (2 facts) |
| K5 | How close is anyone to winning? | By design for the orders themselves. A rival's standing claim is already the advisor's first word, with where and how to break it, and the plate's banner; a rival near his order gets "is close to something" | **Checked, no change.** The wider "how close" is **for Alex** (question 22) | `v28k` rival; `v27v` (Secret orders: the claim banner and the advisor) |
| K6 | Final round: Auto-place moved left, his click opened the Cards | Yes: the long title widened the bar's column | **Fixed.** The column stands as wide as the widest usual title; "FINAL ROUND · RECRUITS" | `v28k` bar (x 873 in both), `v26` (73 facts, the bar at Large text) |
| K7 | The Score (i) tooltip covered the leader's row | Yes: the engine's tooltip opens under the pointer | **Fixed.** The rule opens above the table (beside or under it when there's no room), never over a row | `v28k` score (3 facts), `v28p` §4 |
| K8 | "Take You's capital" on the end screen | Yes | **Fixed.** "Take your capital…", "If you fall to another", "You are broken", "You have fallen"; every other possessive built from a name already went through `Style.owns` | `tests/test_v28k.gd` K8 (5) |
| K9 | "1 card (3 turned in)" on top, "4 cards in hand" below | Yes | **Fixed.** One count everywhere: "4 cards (3 turning in)" | `v28k` cards |
| K10 | Clicks dropped or late on the box | The box | No change | |
| tips | The shield's small number, "≤12 on the map", "Lone holdout dice", what the Road gives | The ≤ was in the land's tip already; the shield's line didn't name the number; the dice's name said only "the look of the dice"; the Road's card said only "Ten postings…" | **Made clearer.** "The small number on the shield (2) is the garrison: men dug in…"; "Lone holdout dice: what an army of 1 to 2 men throws…"; the Road's card: "Wars set for you: a briefing, a task, three medals. Each win opens the next." | `v28k` tips (3 facts), `v28p` ceiling, `tests/test_v28k.gd` |

### The director's two

- **(a) the title's tutorial door:** yes, a bug. `tutorial_won` wanted the tutorial opened *and* a war seen through, so
  a player who never opened it was offered "First time? Play the Tutorial" first for ever. A war seen through is now
  enough; the tutorial stays among the small doors. (Probe `v27s` had been reading the box's own career; it reads a
  career of nobody's now. Probe `v28s`'s "every posting won" fact expected New War above the Road, which v2.8.1 moved:
  it now expects the Road, unlit, then New War. Both 137 and 104 facts green.)
- **(b) the black margin:** not the settings, and not a finding for a player. `settings.cfg` keeps no window size (only
  fullscreen and text size), and rounds 1 to 4 on fresh profiles show the same picture: 1224×765 at 108,67 inside the
  1440×900 screen. That is `window_fit.gd`'s window, 85% of the usable screen at 16:10, centred, on a desktop-sized
  screen; with no window manager the rest of the X screen is black. Why the play tool's `fit` didn't hold the window at
  the full screen (it stretches it once the window opens) is not checked here. A real desktop shows the game in a window with the desktop around it.

### Round 4, re-walked on 07ae053

| | Round 5 |
|---|---|
| J1 (the ending's rank) | **Held** (the end screen's merit toward the next rank read without complaint); `v28j` 24 facts green on 07ae053 |
| J2, J3, J8, J11 (battles, the walk-in card) | **Held**: the walk-in card was praised ("clear and useful"), the odds words read; no call stalled |
| J5 (Back from the record) | Not walked this round |
| J6 (the score's rule) | **Partly**: the rule read; its (i) note covered the leader (K7) |
| J7, J9, J10 | No complaint |
| J4 | Still for Alex |


## Round 6: a Road player's evening (9 Dec 2026, v2.8.5 at 753f95a)

Round 5's profile, the Marshal's Road from the title: Posting I, First Command (lost), Posting II, The Open Door (won,
gold, which broke the seal on III), Posting III, The Company's Ledger (lost on purpose, the Heartlands given up), the
Service record between postings. 140 shots, no crash, no error line, sound heard throughout. In the later rounds he
mostly took the advisor's plan and Auto-place. Probe `v28l` stages the moments on Posting II, and `tests/test_v28l.gd`
holds the words.

| L | Finding | Reproduced? How | State | Proof |
|---|---|---|---|---|
| L1 | The posting's task and medals nowhere in the war: the plate said "THE RING / Round 7 of 10", the Rules the general help; "never be walked in on more than once" with no count of walk-ins against him | Yes | **Fixed.** The round's plate names the posting and its task; a look at it shows the three medals, each condition with where it stands now ("walked in on: 1 of 1 allowed"), every yes or no from `Tour._holds`, the ending's own evaluator; a click opens the Rules, which in a posting war open on the same above the rules. The bottom bar is untouched | `v28l` plate (7 facts), `tests/test_v28l.gd` L1 (11) |
| L2 | Lost Posting I and was promoted Colonel on the same screen | Yes: merit counts every war seen through (`MERIT_WAR` 1, won or lost) | **Made clearer.** The promotion after a lost war says why in one line. Whether a lost war should promote is **for Alex** (question 23) | `v28l` lost, `tests/test_v28l.gd` L2 |
| L3 | Posting II open though Posting I was lost; the trail read as a strict order | By design: `OPEN_AHEAD` = 2, every posting won and the first two not yet won stand open. Both open stations already looked open (the boot of II beside the flag of I, the red trail to II) | **Said where he looks.** The open posting's page and each open station's tip: "Two postings stand open at a time, in any order: win one, and the next seal breaks." | `v28l` road (3 facts), `tests/test_v28l.gd` L3 |
| L4 | The record had nothing of the Road; a posting listed as an ordinary war; "The Governor's Ledger" tied to nothing | Yes for the record. The Ledger was a correct award: round 4's war on The Known World (20261209T112957), won with Governor Quill at the table, in the profile this player inherited. Its line never said what it was for | **Fixed.** A Marshal's Road block on "The record" ("1 of 10 won", each posting fought with its best medal); a posting's war named as that posting; every trophy's line says first what it is for | `v28l` record (3 facts), `tests/test_v28l.gd` L4 (5) |
| L5 | "…make it the capital: this round only" on the final reckoning and behind the war's end | Yes: the advisor's words are only refreshed while orders are given | **Fixed.** Once the war is decided the box says there are no more orders to give. The probe plants the stale prompt first; with the fix taken out it goes red | `v28l` over (2 facts) |
| L6 | "Use this plan" anywhere from y 530 to 643; two missed clicks | Yes: the dialog grew with the plan | **Fixed.** The dialog's foot stands at one height and it grows upward with the plan (scrolling past 420 px of lines): the buttons stay put, y 647 with 2 lines and with 12 | `v28l` plan (2 facts) |
| L7 | "Fight it again" wore the wax seal of a sealed posting | Yes | **Fixed.** It wears the posting's own mark | `v28l` road, `tests/test_v28l.gd` L7 |
| L8 | The advisor's plan said "Hold" while the medals hung on the Heartlands | By design today: the plan weighs the war, not the posting | **For Alex** (question 24); the medals' standing is now on the plate | |
| marks | The shield's small number, "≤5"/"≤11", the "+2" squares: "played through them without being sure" | The shield and the ≤N: a two-player finding (rounds 2 and 5 asked; both have had a line in the land's tip since v2.8.2 and v2.8.5, and he didn't hover). The gold +2 (recruits being placed, here by Auto-place) had no line at all | **Made clearer.** The land's tip names the gold square; Reading the map in the Rules names the token's marks (the shield's number, the gold +N, the dashed +N) and the +N by a region's name | `v28l` marks (2 facts), `tests/test_v28l.gd` |

### Round 5, re-walked on 753f95a

He took the advisor's plan and Auto-place most rounds and fought no Secret-orders or Capital war, so most of round 5's
fixes weren't in his path.

| | Round 6 |
|---|---|
| K1, K2, K5 (a claim standing, its last round, a rival's claim) | **Not exercised**: no claim in any of his wars |
| K3 (a refusal's note outliving the recruits) | **Not exercised**: Auto-place never refuses |
| K4 (Cancel attack logged) | **Not exercised**: he adopted plans whole |
| K6 (Auto-place keeps its place in the last round) | **Held**: Auto-place pressed in last rounds, no stray Cards |
| K7 (the Score note) | **Held**: the report's score table praised ("Change and Next income"); the (i) note not mentioned |
| K8 ("You's") | **Not exercised**: no Secret orders |
| K9 (one count of cards) | **Held**: no complaint; never more than a card or two |
| tips (the shield, the ≤N, the dice, the Road's card) | **Partly**: the Road was read right ("each posting is a set-up war… winning it opens the next one"); the shield and the ≤N were not hovered (see marks above) |

## Round 7: a by-hand wargame veteran (9 Dec 2026, v2.8.6 at ff83fa4)

A new profile: a veteran of wargames played by hand, who never pressed Advisor's plan, Use this plan or Auto-place.
Posting I (First Command) to its end and the Service record, then Posting III (The Company's Ledger) to round 6, a war
going badly (5 lands to Oren's 17). About 165 actions, no crash, no error line; sound -22.2 LUFS, peak -0.5 dBFS. The
director's rulings came with the findings. Probe `v28n` (33 facts) stages each one at 1440×900, and `tests/test_v28n.gd`
holds the words. Every fix was planted broken once and the probe read it by its message (below, "planted").

| M | Finding | Ruling | Reproduced? How | What changed | Proof |
|---|---|---|---|---|---|
| M1 | Highcourt's disc said 11, the attack box "11 go · Highcourt keeps 4 at home"; the land panel had said "5 armies · 1–2 in the garrison" | Fix: find what is true, say it one way everywhere; the panel states the total once; the box names the garrison; the disc reads the same quantity before and after an order | Yes. The disc is who can march (`Income.home_split`); the shield is the garrison. In planning the board draws the world as ordered, so with every marcher sent the disc's 0 became "nobody can march" and the shield moved onto the face with the garrison's count: 11, then 4 | The tip and the land card say the count once: "11 armies + 3 in the garrison = 14 in all" (`LandTip.men_words`; the tip's shield line now says which number is which). The box names what stays: "Highcourt keeps its garrison of 4 at home", or "keeps 6 at home: 3 who could march + 3 in the garrison" (a land with none dug in keeps "keeps 1 at home", as before). A land whose columns are leaving keeps its disc, a dim 0, with the shield on its shoulder (`map_board.gd`, `sent_out`). The orders drawer's land line said "5 armies + 1 in the garrison" of a land of 5 (it counted the man held back twice); it says it the same way now, though no screen of the game draws that part of the drawer | `v28n` M1 (6 facts), `tests/test_v28n.gd` M1; planted: tip, card, box and disc facts all red |
| M2 | Cinderplain (Oren's, garrison only) drawn red, the player's colour; his own Wolfsgate a grey shield on red | Fix: a garrison-only land reads as its owner's at a glance, every seat colour | Yes, staged: a land of 0 armies and 4 dug in, one per seat. The shield on the face took the garrison's tier colour, and the fourth tier (a capital's or fortress's four) is crimson | The shield on the token's face is filled with its owner's colour, darkened, the count in cream, and a little smaller so the disc's edge shows round it | `v28n` M2 (one fact per seat: the fill's hue is its owner's); planted: all three red |
| M3 | "REINFORCEMENT PHASE" and "REGROUP PHASE" stayed for seconds over the Heartlands, and once after the pointer moved away | Fix: hold measured in wall-clock time; never eat a click or hover; gone at the first click or key | Yes: the banner's hold was a tween in the game's time, which a slow box's frames stretch (1.6 s held at the box's pace is many seconds) | It holds 2000 ms of the wall clock (`BANNER_HOLD_MS`) and leaves in at most 400 more (`BANNER_GONE_MS`), whatever the frame rate; any click or key sends it away without taking the click (`game_screen.gd` `_input`, `_banner_clock`) | `v28n` M3: at a quarter of the game's speed it held 2165 ms and was off the screen at 2376 (planted: 8071 ms); a click through it chose the land under it; a key sent it away (planted: red) |
| M4 | Esc, Esc ("Esc twice: skip the battles") skipped the battles and left Paused open; Resume seemed dead for seconds | Fix: the skip consumes its Esc; real key events; Paused not open after; Resume answers its first click | Yes, with real key events (`push_input`). Two ways: (a) after a war's first pair, one Esc skips (v2.8.3), so the second of the bar's "Esc twice" landed on the round's report and paused; (b) an Esc that asked, the report ending on its own before the second. The timeline fits both (every pair was sent a second apart, 30 s after the seal, on a box drawing slowly). And the session is the game's one, so "from then on, that war" was every war after, in one sitting | An Esc within 4 s of one over the battles finishes that "Esc twice" and is spent (`EscSkip.late`); the Esc after it pauses as ever. A new war on the screen asks again (`EscSkip.reset`) | `v28n` M4 (7 facts): a pair over the report, over the battlefield, the next round's single-Esc skip with its second Esc, a report that ended between the two, the Esc after that pausing, a real click on Resume closing it in 3 frames; planted (`late` off): the next round and the ended report go red with Paused open, as he saw; `reset` off: the new war's first Esc skips |
| M5 | One card: "Pick the best set" looked live | Fix: look disabled; keep the line on what a set takes | Yes: it was disabled, drawn as a dim chip | Out of use it has no plate and no edge, its words at 42% ink; "A set takes 3 cards (you hold 1)" stays beside it | `v28n` M5 (2 facts); planted: red |
| M6 | The medal standing said "The Heartlands held whole: no" without which land | Fix: name the lands missing (three or fewer) in the medal standing and the land tip | Yes | "The Heartlands held whole: no: Millbrook is Captain Oren's" on the plate and in the Rules note; the tip's region line "Dad holds 3 of 4: Firth is Grand Marshal Varek's" (`BoardFacts.missing_words`, `Tour._yes_but`); more than three short, a plain "no" | `v28n` M6 (tip, and the plate on Posting III), `tests/test_v28n.gd` M6 (one short, two, more than three, held); planted: red |
| M7 | "LIKELY 87%" big, the reinforced 70% small two lines down; lost 11 against 9 | Fix, words only: the reinforced figure beside the headline at its size | n/a (how the box is laid out) | The odds row reads "Odds LIKELY 87% · 70% if reinforced to 9", the second figure in its own word's colour at the first's size; under the pointer it says what each figure is against. Neither number is computed differently; the More line stays | `v28n` M7 (3 facts: in the row, at the size, inside the card, its tip); planted: red |
| M8 | The report changed his score without saying why | Leave | | | |
| never understood | Fortune in the attack box | A hover explanation, or say where it is and why a pointer did not find it | It had a one-line tip (under More); his pointer never went there (the timeline's 35 moves) | The tip says what a favour is, how one is earned, when and by whom it is spent (press Fortune (T), in a battle you watch; a rival's officers spend theirs), and what each side holds for this fight | `v28n` why (the pointer finds it), `tests/test_v28n.gd`; planted: red |
| | "If it turns: Officer's judgment", "Surge onward…" | as above | Both had tips (under More) since v2.8.2; his pointer never went there | Unchanged; the probe moves a pointer onto each and finds the control with its tip | `v28n` why |
| | The star-like marks in the commanders' cards | as above | Found (shot 022): the card's tip, which leads with recruits and gives Fortune two lines down without naming the stars | The stars answer the pointer themselves, first: "These stars are Fortune's favours. Fortune ✦ 0 of 3: …" | `v28n` why; planted: red |
| | The log line cut with "…" | the whole sentence where a pointer finds it | Yes | Every log line in the bar gives its whole text to the pointer | `v28n` why; planted: red |
| director | The title's Road card: "THE MARSHAL'S ROAD" clipped at the top edge at 1440×900 | Check, fix if real | Real: the name sat on the crimson line inside the card's painted frame and the medals on the one below (the words had 10 px above and 12 below; the painted frame reaches about 16) | The words stand 19 px from the top and 21 from the bottom, and the card grows to hold them | `v28n` title (planted: red) |

### Earlier rounds, as this player walked them

Not re-walked by a player: L2, L4, L5 and L7 (his memory of Posting I is thin, in his own words). L1 and the medal
hover were re-walked and held ("That tooltip was accurate and live"). L6 was not exercised (he never took the plan).
