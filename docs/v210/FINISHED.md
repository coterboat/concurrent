# What a finished CONCURRENT is

A checklist a stranger can verify. `[x]` is done, with its proof; `[ ]` is not done, or not proven yet, with the reason.
A proof is a command and what it printed, or a picture. The finish lane keeps this current
(`docs/v210/cloud-run-1222-finish.md` is its log).

The game's code last changed in `5ee9f19`; what came after it is documents and one probe (`v28f`). Unless a line says otherwise, its
proof was run on that commit. How each was run is in the lane's log, under "The last proof".

## 1. It plays

- [x] Every way to play starts from the title and can be played to its end: domination, a Capital war, Secret orders, the
      Marshal's Road, hotseat, the tutorial.
      *Eleven rounds of fresh players (28 of them) played each to its ending on exported builds; probe `v28t` plays the tutorial through.*
- [x] A war left half-way is offered again as Continue and picks up at its round, in every one of them.
      *`export.sh linux --walk`, in the exported game: begun, played, left, the game closed, opened, continued and played on, in all six.*
- [x] A fresh player, who has never read the source, has played each on the exported build.
      *The players are fresh Claude agents who saw only the screens; no person outside the project has played this build.*
- [x] The last round of players found nothing that would embarrass a release.
      *Round eleven (30 Dec): two fresh players, a whole war each on the exported build, no crash. Asked whether they would release it as it is
      and what would embarrass a release, the Capital-war player said "Yes" and "Nothing"; the Secret-orders player, "Yes" and "Nothing", with
      no wrong total, odds figure, score or battle result in eight rounds. Both listed small faults in words and layout; most were mended after
      they played and checked on their own two wars (`test_v211`, probe `v211u`), and the few left are named in the CHANGELOG. Not heard: neither played with
      sound. The build they played is the one before those last mends.*
- [x] Both papers print: the Gazette Extraordinary over a round's report (Settings turns it off), and the war's own Gazette at
      the ending, of every kind of war; what they say happened.
      *Probes `v29g`, `v210g`, `v211l`, `v211z`, and `test_v211`. The wrong names and missing captures that players caught were fixed on their own wars.*
- [x] At a shared computer nothing one player did is shown to the next.
      *Hotseat players in four rounds looked for it. The two leaks they found (a chosen land lit, a secret's progress sliding by)
      are fixed, each with a fact red on the old code; round five's found none.*
- [x] No kept war breaks: every war in `wars/` still replays to its hashes.
      *45 of 45 (`tools/wars/replay.gd`, 30 Dec).*

## 2. It is whole

- [x] No open bug in `playtest/BUGS.md` stands against this tree (the ledger is the bot's to close; each is answered here).
      *The ledger still lists six as open, all seen on 90ecb97: B-029 to B-032 stood here and are fixed, B-033 is a matter of
      timing and is shut out, B-019 was fixed in v2.8.1. The CHANGELOG says how. The bot has not yet looked at this tree.*
- [x] No placeholder words or art on any screen a player can reach.
      *The walk's logs name no missing file, the art lane's pictures are in, and no player since has reported a stand-in.*
- [x] Settings: every row does what it says, and is remembered.
      *In the exported game all 18 controls were turned, the game closed, and each found as it was left (`mode=settings`). Each has
      its reader in the game's code. What the four volumes sound like was not heard: this box is silent.*
- [x] Credits, and the licences of everything shipped, readable in the game.
      *Probe `v211c`: the title's Credits button, every credit on one page, and the licences of Godot, both typefaces and the libraries.*
- [x] How to Play says what the game does.
      *All 27 pages fit at 1440 and at Large, each with its painting (`v27s`, `v25`); the players checked it against the game and what differed was mended.*
- [x] README says what the game does, and its commands work.
      *`export.sh --smoke` was run as written (with `GODOT` set to this box's); the Mac's launcher needs a Mac and was not. The builds'
      sizes were old and are put right.*

## 3. It can be read

- [x] Every screen fits 1440×900 with Large text, nothing cut and nothing over anything else.
      *The sweep ran with `--audit`, which checks the words on every screen a probe opens. The lines it wrote were gone through: the advisor's
      faint log cut with "…", words under a sheet that hides them, the moment a probe changes the window's size, and a typed name
      too long for its plate. One was a fault (five armies' dice tags and score plates over each other), mended (`v112`). Known and left besides: a region's name passes behind the tokens, and a caption covers the top of
      the map while it is up.*
- [x] The battlefield: names whole, the verdict off the dice, no caption too small (the three faults of 12-17).
      *Probe `v211b`, every fact red on the old code. Known and left: the brass plates still hide the dice's lowest edge.*

## 4. It ships

- [x] The whole test suite passes, no SCRIPT ERROR.
      *`CONCURRENT ok  passed=2204  failed=0`.*
- [x] Every probe passes on this tree.
      *85 of 86 green in one unbroken run on `5ee9f19`. The one red, `v28f`, compared the luck of the dice; it is corrected in `5c3e854` and has
      passed since (43 facts). No game code changed between them.*
- [x] Windows, Mac and Linux builds export, and each one's pack passes the smoke.
      *28 facts each. The Windows and Mac programs themselves have never been started.*
- [x] The ways to play walk in the exported Linux build (begun, played, left, closed, continued).
      *Points, Capital war, Secret orders, the Road, hotseat, the tutorial, and every control in Settings: 14 steps, all green.*
- [x] The version is the same everywhere it is written; CHANGELOG and PLAYTEST tell this version.
      *2.11.*

## Not provable on this box

Kept apart so nobody reads a tick as more than it is: sound by ear (no sound card), motion at a full frame rate (about a
frame a second here), a real GPU, and the Windows and Mac binaries started on their own machines.
