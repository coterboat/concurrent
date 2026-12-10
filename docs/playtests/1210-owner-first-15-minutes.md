# Your first 15 minutes on v2.8.7: what to poke

For Alex, who said CONCURRENT is the game he plays first after the cloud run of 9 and 10 Dec.
Seven model players (none had seen the code) played v2.8 that night; v2.8.1 to v2.8.7 are what
their findings turned into. Each fix has a probe fact, and the full list is in `PLAYTEST.md`
under v2.8.1. This page is the short walk: the changes most worth a look, and the things a model
player could not judge at all.

## Getting it

The build is commit `aff42fd` on the branch `ccr-e63c5093-rw3k8q` of this repo. Nothing is on
`main`. To play it beside your own checkout without touching it, in your CONCURRENT folder:

    git fetch origin ccr-e63c5093-rw3k8q
    git worktree add ../concurrent-v287 FETCH_HEAD

Then copy `.godot/` into the new folder (`cp -Rc`, as CLAUDE.md says) and open it with your Godot.
Play with the sound on: nobody on the cloud run could hear anything.

## Minutes 0 to 2: the title

1. Let the title sit for ten seconds. Is the music right, and at the right level?
2. Read the Road card. Its words should sit inside its frame at your text size.
3. Open the Service Record, then Back. You should land where you came from, with the music still playing.

## Minutes 2 to 9: one Standard war, as a newcomer would

4. Round 1, before any order: point at a land of yours with men dug in. The tip should count them
   once ("11 armies + 3 in the garrison = 14 in all").
5. Order every marcher out of a dug-in land. Its disc should go to a dim 0 with the shield on its
   shoulder, and the attack box should say what stays is the garrison.
6. Watch the phase banner. It should go after about two seconds, or at your first click or key.
7. Attack a land its owner can reinforce. The card should warn of it, and the odds line should
   show the reinforced figure beside the headline.
8. Order two columns at one land. The bar should say "2 attacks on 1 land".
9. At the first battle you ordered, click NEXT several times while the camera swoops down, then
   play the call. The battle must not settle behind your back.
10. In the first battle that would roll on its own, press Auto-roll. It should point at Skip battles.
11. On the battle report's map press Esc once (it asks), then again within four seconds (it skips).
    The pause must not be left open.

## Minutes 9 to 12: cards, regions, Fortune

12. With one card in hand, press Pick the best set. It should say why there is none, in plain words.
13. Point at a region's gold "+3" and at its dots. A region one to three lands short should name them.
14. Point at the commanders' stars and at the Fortune line. Each should explain itself.
15. At the regroup, click one land six times. The click should say what the regroup is.

## Minutes 12 to 15: the Road

16. Start Posting II. The round's plate should name the posting and its task; point at it for the
    three medals and where each stands now, click it for the Rules.
17. Quit to title from a round's planning. The music must keep playing.

## What only you can judge

A model player on a cloud box draws about seven frames a second and hears nothing. So these were
never checked by anyone:

- **Every sound.** The mix, the advisor's voice against the music, the ending's ceremony (it now
  finishes within 8 s on a slow machine: is that too quick on yours?).
- **Feel.** The battle camera's swoop, the dice, how long the banners hold, at a real frame rate.
- **How much the game now says.** Seven rounds each added a line of explanation somewhere. Is the
  first war now explained, or talked over?
- **Fun.** The fourth player said the ending "felt like an ending". Does it?

## Not in this build

- The new art and sound for v2.8's moments (rank badges, posting icons, endings, stingers, music,
  voices): made as review batches on another branch, waiting for your verdicts.
- The pitch book's CONCURRENT ideas, and the design questions the players raised (card CONC-DESIGN-1209).

## What helps most in return

Short notes by step number: "9: still settled behind me", "16: plate too small". Anything that
made you stop, squint, or reach for the rules.
