# Cloud run 1210: The Gazette (pitch 5)

A builder's log for the director and the owner. Branch `claude/concurrent-gazette-1210`, from v2.8.7 (4209242).
The owner on the pitch: "love the gazette interested to see how that turns out in concurrent."

## What it is

After a round with a big moment, the round's report opens under a broadsheet front page, *The Gazette
Extraordinary*: a masthead, the round for a dateline, one headline, the engraving for the kind of moment, and two lines
of copy from the round's own events. It holds 2.2 s of the wall clock; one click or one key puts it away and does
nothing else. At most one a round; a quiet round prints nothing. Settings: "The Gazette after a big round" (on for
new players). It stands aside in the tutorial's war.

| piece | where |
|---|---|
| the picker and the words (no Node, no autoload) | `game/core/gazette.gd` |
| the page | `game/ui/gazette_page.gd` |
| the one call | `game/ui/game_screen.gd` `_on_phase`, `RECAP` branch, after `_maybe_defeat_notice()`: `GazettePage.offer(self, session)` |
| the switch | `game/core/settings.gd` `gazette`, a row in `game/ui/settings_panel.gd` |
| How to Play | "The Gazette", after "Reading the map" (`game/ui/howto_screen.gd`) |
| tests | `tests/test_v29g.gd` (in `tests/runner.gd`) |
| probe | `tools/shots/v29g.gd`; `tools/probe.gd` turns the Gazette off for every older probe |
| how often it prints | `tools/study/gazette_rate.gd` |
| the engravings' batch | `tools/ludo/v29g_content.py` → review batch `v29g_gazette` |
| words | `docs/CHANGELOG.md` and `PLAYTEST.md`, each in its own marked `v2.9g` section |

## Decisions (made on the run, logged here)

1. **It reads the round's story, not the events again.** `engine/story.gd` already turns a round's events into facts
   (walk-in, capital, out, claim, claim broken, upset, held, region, lead), and the session keeps them in
   `history[-1]["story"]`. The Gazette ranks those, plus storms, so it can only say what the report said. Nothing in
   `engine/` changed.
2. **The storm needed a bar of its own.** The weather is in every round of a weather war (one region a round), so a
   storm is news only when it closed a sea crossing between two different commanders' lands (as the round began).
   Mud and snow print nothing.
3. **The bar, from the study.** The first cut printed a page in 90% of rounds (walk-ins in 62% of rounds, capitals in
   32%). Now the war's own news (a claim made or broken, a commander out) always prints, and the rest only when a
   commander at the table is in it, and not in the round after a page. That prints 42% (67 of 160 rounds; 1 to 5
   pages in an 8-round war). The "round after a page" rule is worked out again from the war's kept story every time,
   so a loaded war prints what the live one did.
4. **The second line** is the round's next moment ("Elsewhere: …"), the smaller ones included in the round after a
   page; or how many lands changed hands; or "Every other land stood as it was."
5. **Headlines:** three a kind, chosen by `Rng.derive_stream(match_seed, round, "gazette")`. No pronouns for
   commanders (the seat called You reads "Your claim", B-005's rule).
6. **Timing.** It goes up as the report opens and lies over it; the report is ready under it, and Continue works the
   moment the page is gone. Its hold is wall-clock (as the phase banner's, M3), so a slow box doesn't hold it longer.
   It speaks no line. Its rustle (`reveal`, -9 dB) plays only when no voice is speaking. Faces' bubbles wait under it
   (group `veil`).
7. **On by default.** It costs a player at most one click, and it is the moment the pitch is for. It is the owner's
   call (question 1).
8. **Pictures:** engravings, not the house's oil painting: each prompt carries its own style (`style: False`). Two
   takes a picture, nothing installed. The page draws a plate of its own until one is accepted.

## Proof

- `tests/test_v29g.gd`: 34 facts, green. They cover each kind's page, headline and copy, a quiet round, the biggest
  moment winning, the bar, the same war twice giving the same pages, and no secret order on any page. That includes a
  hand-fed round carrying an order, and a whole Secret-orders war, where every word on every page is the Gazette's own
  or a name on the board. The kept 9 Dec war replays to its 6 hashes with the Gazette on and off, and prints the same
  3 pages.
- Probe `v29g`: 26 facts, green through `scripts/probes.sh` under Xvfb at 1440×900. Screenshots:
  `docs/v29/gazette/`.
- `scripts/check.sh` green; the full `scripts/test.sh`: `CONCURRENT ok passed=1656 failed=0`, no `SCRIPT ERROR`.
- Probes `v25` (44 facts) and `v28v` (14) are green with the Gazette in. `v27s`'s How to Play facts are green (all 26
  pages fit at 1440, Large and laptop sizes). One `v27s` fact fails: "the fade is over in 7 frames". It fails the same
  way on untouched v2.8.7 on this box (its floor is 8 frames), so it's the box, not the Gazette.

## Ludo

The balance was 3258.2 credits before the run and 3174.2 after. This lane's 22 images cost 11.0 credits (each
job is in `assets/ludo_ledger.json`, below). The other 73.0 the account lost in that time went elsewhere, most
likely the run's other builder, which shares the account. The budget was 60.

Two takes each of ten engravings and the masthead's ornament went into the review batch `v29g_gazette` (gitignored:
`review/`). Nothing is installed. What I saw, for the owner's review, not a verdict: the takes read as engravings.
Claim A, claim-by-orders A, commander out B and storm A came out partly in colour. Walk-in B (made before the style
line asked for clean paper) has watercolour stains at its edges.

| take | job id | credits |
|---|---|---|
| `v29g_capital_a` | `3057de29-9452-4666-9e90-dc3de63a310b` | 0.5 |
| `v29g_capital_b` | `5b4673c3-d545-4ce3-ab7c-1b7804f2eb64` | 0.5 |
| `v29g_claim_a` | `c4eb45a4-d55e-4edc-84a1-bbe721e04592` | 0.5 |
| `v29g_claim_b` | `eb8f67b4-0e55-4c1d-bb41-3b3832665791` | 0.5 |
| `v29g_claim_broken_a` | `ae16f580-838b-4c12-98b1-76879645950c` | 0.5 |
| `v29g_claim_broken_b` | `c4adad29-4164-4df9-a347-72119ca148f4` | 0.5 |
| `v29g_claim_orders_a` | `ece7f411-7bf2-476c-bde3-b9c2f4b7216f` | 0.5 |
| `v29g_claim_orders_b` | `b2445c6f-f569-478b-b0e1-004483c2d8e7` | 0.5 |
| `v29g_held_a` | `c3bcd3de-82c1-4c5e-825d-39d3f03df751` | 0.5 |
| `v29g_held_b` | `f7307370-8b8e-43d9-a96c-d0fc1d42f7e7` | 0.5 |
| `v29g_masthead_a` | `493e7605-031e-4f0d-8673-9c08528c8c67` | 0.5 |
| `v29g_masthead_b` | `4062ed8f-847c-4bee-a549-bced3ba251fc` | 0.5 |
| `v29g_out_a` | `c4ab04e1-b9e0-4270-8bfd-d7f4f90f74e0` | 0.5 |
| `v29g_out_b` | `72761696-d60a-4ac1-9a89-fdca7bd192a3` | 0.5 |
| `v29g_region_a` | `fa50a544-cc14-4193-973e-7870ff615411` | 0.5 |
| `v29g_region_b` | `1b8b0f58-aa0d-440b-b1d5-3d6e0fbc868e` | 0.5 |
| `v29g_storm_a` | `653e3522-9d68-4545-8f95-b10859ac6a6f` | 0.5 |
| `v29g_storm_b` | `204c6375-8c12-4ba1-9ccb-5ef20a893c0a` | 0.5 |
| `v29g_upset_a` | `03a4e7d1-ce44-4d2b-8cd6-4ae46eb49385` | 0.5 |
| `v29g_upset_b` | `c3345185-d5a7-4f7b-972b-957b80160a48` | 0.5 |
| `v29g_walkin_a` | `8eab5347-9c51-4d2f-aef0-541be5ea9e93` | 0.5 |
| `v29g_walkin_b` | `c0639949-10eb-4298-b665-726b10240e35` | 0.5 |

## Commit

The commit was refused by the session's permission check at the first milestone. As the brief and the director said,
I didn't try another way: the work is staged in this checkout, uncommitted, until the owner types his yes in this
session's chat. Once it's allowed: merge the other builder's head (`ccr-e63c5093-rw3k8q`) and rerun probe `v29g`, then
commit and push to `claude/concurrent-gazette-1210`. The expected conflicts are one line each in `tests/runner.gd`
and maybe `game/ui/game_screen.gd`'s preload block.

## What I could not check

- **Sound:** nobody on this run can hear. The rustle under the advisor's voice, and whether `reveal` is the right
  sound, are unheard.
- **No GPU:** the page was drawn in software under Xvfb. The fade, the slight tilt and the shadow have not been seen
  at speed.
- **Delight or delay:** whether a broadsheet every two or three rounds is a delight or a delay is the owner's to
  judge. The study's AI wars aren't a person's war: a cautious player walks into fewer walk-ins.
- **The engravings in the page:** none is accepted, so no page has been seen with one. The page crops a 16:9 picture
  to a wide band (about 680×300). The prompts keep their subject mid-frame, but a crop could still cut a flag.

## Questions for the owner (one word each; my pick first)

1. Keep the Gazette on for new players? **(yes** / off by default)
2. How often: is two pages in five rounds right? **(right** / fewer / more)
3. Hold it 2.2 seconds? **(yes** / shorter / longer)
4. Should a rival's capital falling to another rival be news too? **(no** / yes)
5. The masthead's name: *The Gazette Extraordinary*? **(yes** / another)
