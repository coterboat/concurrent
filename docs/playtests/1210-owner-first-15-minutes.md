# Your first 15 minutes on v2.9: what to poke

For Alex, who said CONCURRENT is the game he plays first after the cloud run of 9 and 10 Dec.
Seven model players (none had seen the code) played v2.8 that night. v2.8.1 to v2.8.7 are what
their findings turned into. v2.8.8 and v2.9 are the pitch-book ideas you said yes to. Each change
has a probe fact, and the full list is in `PLAYTEST.md` (v2.9, then v2.8.1). This page is the short
walk: the newest changes first, then the things a model player could not judge at all.

## Getting it

The build is commit `cd2284b` (v2.9) on the branch `ccr-e63c5093-rw3k8q` of this repo. Nothing is
on `main`. To play it beside your own checkout without touching it, in your CONCURRENT folder:

    git fetch origin ccr-e63c5093-rw3k8q
    git worktree add ../concurrent-v29 FETCH_HEAD

Then copy `.godot/` into the new folder (`cp -Rc`, as CLAUDE.md says) and open it with your Godot.
Play with the sound on: nobody on the cloud run could hear anything.

## Minutes 0 to 6: v2.9, a Standard war's first rounds

1. **Open doors.** In round 1, order an attack and send nearly everyone. A faint dashed arrow should
   come in to the land you emptied, from the rival who could walk in, with "up to N?" at its head.
   Lower how many go on the card: the arrow should go once enough men stay.
2. On that attack's card, the column shows as two piles, GO and STAY. The STAY edge is red while
   the land is left open.
3. Does a door read as "this could happen" and not "this will happen"? Are three at most enough on
   a big map? Settings, "On the map", Open doors turns them off.
4. **The plan on the map.** Press Advisor's plan. Its attacks are drawn on the map, numbered, each
   with one short reason (a capital, a region it completes, "nobody holds it", or the numbers), and
   the lands it leaves open are ringed. The dialog sits on the side away from the plan.
5. Check one reason against the map. Close the dialog: the map is as it was. Open it again and
   press Use this plan: the arrows are now on the sheet, and the round is not sealed.

## Minutes 6 to 10: v2.8.8

6. **Borders light as you drag.** Drag from a land of yours. The lands you can drop on glow and the
   rest dim. Let go on a dim land: no order, and a line names the lands it borders.
7. At the regroup, drag from a port. The lands across the sea should light too.
8. **Odds on every call.** Take a battle to its call. PRESS ON shows its odds on the dial
   ("LIKELY 62%"), Reserves its own odds and what home keeps, Fall back the men it saves. At Large
   text, do the three still fit?
9. **The asset hooks.** Nothing should look different: the new rank boards, endings, stingers and
   Road music are waiting for your verdicts in the Review Table, and until a file is installed the
   game draws and plays what it did before.

## Minutes 10 to 15: the earlier fixes most worth a look

10. Point at a land of yours with men dug in. The tip should count them once ("11 armies + 3 in
    the garrison = 14 in all").
11. At the first battle you ordered, click NEXT several times while the camera swoops down, then
    play the call. The battle must not settle behind your back.
12. On the battle report's map, press Esc once (it asks), then again within four seconds (it
    skips). The pause must not be left open.
13. Start Posting II on the Road. The round's plate should name the posting and its task. Point at
    it for the three medals; click it for the Rules.

## What only you can judge

A model player on a cloud box draws about seven frames a second and hears nothing. So no one has
checked these:

- **Every sound.** The mix, the advisor's voice against the music, the ending's ceremony (it now
  finishes within 8 s on a slow machine: is that too quick on yours?).
- **Feel.** The battle camera's swoop, the dice, how long the banners hold, the doors' faint pulse
  and the drag's glow, all at a real frame rate.
- **How much the game now says.** Every round added a line of explanation somewhere, and v2.9 adds
  words to the map itself. Is the first war now explained, or talked over?
- **Fun.** The fourth player said the ending "felt like an ending". Does it?

## Not in this build

- The new art and sound for v2.8's moments (rank badges, posting icons, endings, stingers, music,
  voices): made as review batches on another branch, waiting for your verdicts. The hooks for them
  are in.
- The Gazette: another session is building it on its own branch.
- The design questions the players raised (card CONC-DESIGN-1209).

## What helps most in return

Short notes by step number, for example "1: the arrow looked like a promise" or "8: Reserves
clipped". Anything that made you stop, squint, or reach for the rules.
