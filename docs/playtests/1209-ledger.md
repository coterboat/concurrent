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
