# v2.7: the war around the war

The director's plan, 25 Nov 2026. Alex: "it's already fun… i know it can be so much better… make it better,
nothing is off the table, including alternate game modes". Dad hasn't played yet; he gets the build on a ski
trip. Every lane reads this page first, then `CLAUDE.md`.

## What a senior pass sees

The forty minutes of a war are the best thing here: sealed orders, the groan, the dice, the land. Twenty-six
versions went into them. Almost nothing went into what stands around a war:

1. **Nothing carries from one war to the next.** The ending is a table, a chart, "Play again". No record,
   no rank, no next thing to try. (Risk II's long tail was its tournament ladder.)
2. **One way to win.** Points, 80%, or last standing. Risk II had Capital and Mission. We already have capitals.
3. **The rivals have voices and faces and no memory.** Nobody holds a grudge, nobody remarks that you beat
   them last time, and a war ends without its story being told.
4. **A player knocked out early watches the rest** (the play critic: out in round 3, seven rounds a spectator).
5. **Six maps, none of them Dad's.**
6. **The shell is plainer than the war**: hard cuts between screens, a pause menu that is a row of buttons,
   a planning clock nobody can see.

## The one rule that protects Dad's first hour

**A Standard war from New Game plays as v2.6 did.** Everything here is added around it or chosen by the
player. Old saves replay to their hashes. If a change would alter that war's outcomes, it is gated
(`map.rules >= 24`) or it is a table rule that defaults to what v2.6 did.

## What ships, and who builds it

| Lane | Builds | Owns (nobody else edits these) |
|---|---|---|
| **rules** | Ways to win (Capital war, Secret orders), the scenario seam, the war's story kept round by round, rivals' grudges in the AI. Rules 24. | `engine/**`, `game/core/session.gd`, `game/core/rules.gd`, `game/view_events.gd`, `tools/arena.gd`, `tools/study/**` (not the map's), `tests/test_v27.gd` |
| **tour** | The Marshal's Road: a ladder of ten postings (scenario wars) with briefings, three medals each, and a promotion at the end of it. | `game/tour/**`, `game/ui/tour_screen.gd`, `game/ui/tour_*.gd`, `tests/test_v27t.gd`, `tools/shots/v27t.gd`, `tools/ludo/v27t_content.py` |
| **record** | The service record (rank, decorations, wars fought, the score against each commander), and a proper ending: the ceremony, the war's chronicle, the map played back round by round. | `game/core/career.gd`, `game/ui/game_over.gd`, `game/ui/service_record.gd`, `game/ui/chronicle.gd`, `game/ui/medal*.gd`, `tests/test_v27r.gd`, `tools/shots/v27r.gd`, `tools/ludo/v27r_content.py` |
| **war** | The war's own screen for the new ways to win (your orders on the table, the crowns), a knocked-out player's way on, the planning clock where it can be seen, the seal's walk-in warning. | `game/ui/command_bar.gd`, `game/ui/orders_panel.gd`, `game/ui/roster.gd`, `game/ui/land_tip.gd`, new `game/ui/objective_*.gd`, `game/core/board_facts.gd`, `tools/shots/v27w.gd`. Hook lines in `game_screen.gd` (shared, below) |
| **voices** | Rivals who remember: grudges spoken, revenge taken, a word when a rival falls or a region is won, the comeback and the near-defeat as moments, a greeting that knows the last war. The lines, and their voices as a review batch. | `game/ui/moments.gd`, `game/ui/recap.gd`, `game/ui/cinema.gd`, `game/ui/leader_face.gd`, `game/ui/intro.gd`, `game/core/lines.gd`, `game/data/lines.json`, `game/core/counsel.gd`, `game/core/audio.gd`, new `game/core/banter.gd`, `tools/shots/v27v.gd`, `tools/ludo/v27v_content.py`, `tools/elevenlabs/**`. Hook lines in `game_screen.gd` (shared, below) |
| **map** | A seventh map, an alpine one (its name waits on Alex), fair at 2, 3 and 4 seats, and a duel that lasts. | `tools/mapgen/**`, `maps/**`, `game/world3d/**`, `game/board/map_art.gd`, `tools/study/<the map>*.gd`, `tests/test_v27m.gd`, `tools/shots/v27m.gd`, `tools/ludo/v27m_content.py`, the `MAPS` list in `setup_screen.gd` |
| **shell** | The title's two new doors, screens that fade into one another, a pause menu worth looking at, the setup screen's picks for the new ways to win, the How to Play pages for all of it. | `game/main.gd`, `game/ui/title_screen.gd`, `game/ui/setup_screen.gd` (not the `MAPS` list), `game/ui/settings_panel.gd`, `game/ui/confirm.gd`, `game/ui/howto_screen.gd`, `game/core/style.gd`, `game/core/settings.gd`, `tools/shots/v27s.gd` |
| **first** (added 25 Nov, after the fresh-eyes review of Dad's first hour) | The tutorial as a war he can't lose badly and that teaches the one idea first; his first battle explained in words he can read; an order card that says what matters; a board that isn't wearing five marks a land in round 1. | `game/core/counsel.gd` `lesson()` and the advisor's words in the tutorial (voices keeps the rest of that file), new `game/core/tutorial.gd`, `game/ui/battle_theater.gd`, `game/ui/battle_controls.gd`, `game/ui/battle_field.gd`, `game/ui/front_marks.gd`, `game/ui/dice_stage.gd`, `game/ui/order_card.gd`, `game/ui/land_card.gd`, `game/board/**` except `map_art.gd`, `main.gd` `start_tutorial()` only (shell keeps the rest), `tools/shots/v23.gd`, `tools/shots/v27f.gd`. Hook lines in `game_screen.gd` (shared) |
| **director** | Merges into `v27`, the full suite, the words (`docs/CHANGELOG.md`, `PLAYTEST.md`, `README.md`, `CLAUDE.md`, `scripts/dad_readme.txt`), Dad's build, Alex's walk. | those, `scripts/**`, `tools/probe.gd`, `tools/first_war.gd`, `tests/runner.gd` |

**Shared files.** `game/ui/game_screen.gd` (2,586 lines) is touched by **war**, **voices** and **first**: put the new
behaviour in a file of your own and add to `game_screen.gd` only the few lines that call it ("Peel, don't
rewrite", `CLAUDE.md`). `battle_theater.gd` likewise, if you must. `tests/runner.gd`: don't edit it; name
your test file in your handoff and the director registers it (run yours with `tools/test_one.gd`).

**`game_screen.gd` `_confirm` is the shell lane's** (25 Nov): the war's pause, defeat and "recruits
unplaced" dialogs are built inline there, and shell is turning its body into a hand-off to `confirm.gd`.
War and voices: change what you pass it (title, body, choices), never its body.

**If you need a change in a file another lane owns,** don't make it. Say what you need in your handoff note
(below) and tell the director; code against the contract here meanwhile.

## The contracts between lanes

Code against these. The lane that provides one may improve on it: it then says exactly what changed in its
handoff note, and the director tells the lanes that consume it.

### 1. The war's config (rules provides; tour, shell, war consume)

`main.start_game(config)` / `Session.new_game(config)` take, besides today's keys:

- `config["victory"]`: `"domination"` (the default, and every war before v2.7: points, 80%, last standing) ·
  `"capitals"` (Capital war) · `"orders"` (Secret orders). A table rule in `rules.gd`, with presets beside
  Standard, so the setup screen draws it without a new row.
- `config["scenario"]` (optional; absent in an ordinary war):
  - `id`: String.
  - `start`: `{"lands": {land_id: {"owner": pid, "armies": n, "garrison": n}}, "capitals": {pid: land_id}}`.
    The war opens on round 1's reinforcements: no deal, no claiming, no deployment.
  - `income`: `{pid: n}` recruits a round more (or fewer) for a seat: the handicap, either way.
  - `rounds`: n, in place of the length.
  - `orders`: `{pid: order}` fixed orders, with `victory = "orders"` (else they're dealt from the seed).
  - `pact`: `[[pid, pid, …]]` AI seats that don't attack one another while the pact's enemy stands (a
    coalition). The rules lane may cut this one; it says so if it does.
  - `script` (added 25 Nov for the tutorial): `{round_n: {pid: {"place": {land_id: n}, "attacks": [{"from": land_id, "to": land_id, "n": n}]}}}`.
    On those rounds that AI seat seals this sheet in place of its own plan (made legal the way its own
    plans are; what can't be made legal is dropped). It lets a lesson stage a round: Oren strips a land so
    the player can walk in. Saved with the war like any sheet, so it replays.
    As built (rules lane, 25 Nov; it reaches `v27` with that lane's M2): round keys may be strings or ints;
    AI seats only; `session.staged_for(pid)` says what is staged now. Placements are cut to the seat's
    recruits and each land's cap, and recruits the stage doesn't place stay unplaced (a land meant to be
    thin stays thin). An attack's `n` missing or 0 means everyone who can march, else it is cut to who can
    go; an impossible attack is dropped. Each attack may carry `"surge"` and `"stance"`. A land with nobody
    dug in always keeps one man home, so "stripped" means down to that one, and taking it counts as a
    walk-in.
- `config["tour"]`: `{"posting": id}`, set by the tour and passed through untouched, so the ending knows.

### 2. What the session tells the screens (rules provides; war, record, voices, tour consume)

- `session.outcome() -> {"winner": pid, "how": "points" | "conquest" | "domination" | "capitals" | "orders", "detail": Dictionary}`.
- `session.orders_of(pid) -> {"kind", "text", "lands": [land_id], "done": n, "of": n}` (empty when the war
  has no orders). The screens show a human only their own until the war ends.
- `session.crowns() -> {"need": n, "crowns": [{"land": land_id, "home": pid, "holder": pid}]}` (empty when
  `victory` isn't `"capitals"`): which lands are crowns, whose each was at the start, who holds it now, and
  how many win the war. (Added 25 Nov at the war lane's asking.)
- `session.history[i]` (one per round, 0 = after deployment) gains, beside `terr`, `score`, `armies`:
  - `"own"`: `{land_id: pid}` at the round's end.
  - `"story"`: the round's plain facts, in order: `[{"kind": "took" | "walkin" | "capital" | "out" | "region" | "lead" | "upset" | "held", "by": pid, "from": pid, "land": land_id, "region": id, "n": int}]`.
  Neither is saved: a loaded war rebuilds them as it replays, as `history` is today.
- `session.feuds() -> [{"a": pid, "b": pid, "heat": float, "why": [story facts]}]`: who has hurt whom this
  war, hottest first, from the story so far. The AI leans on the same numbers (a commander goes after the
  one who took his capital), so what a rival says is what he does.

### 3. The career (record provides; tour, voices, shell consume)

`res://game/core/career.gd`, a script of static functions (no autoload: `project.godot` is not to be
touched), kept in `user://career.json`:

- `Career.war_ended(session) -> {"rank_before", "rank_after", "medals": [id], "first": bool}`: called once by
  the ending. Writes **only when the save slot is the player's own** (`Session.SAVE_PATH` untouched: the
  `WarRecords` rule), so no test or probe ever writes a career. A test points `Career.PATH` at its own file.
- `Career.read() -> Dictionary`, `Career.rank() -> {"id", "name", "next", "progress"}`.
- `Career.versus(ai_id) -> {"wars": n, "won": n, "lost": n, "last": "won" | "lost" | ""}`.

### 3b. The Road's progress (tour provides; record and shell consume)

`res://game/tour/tour.gd`, static functions too, kept in `user://tour.json` under the same rule (written only
when the save slot is the player's own; a test points `Tour.PATH` at its own file):

- `Tour.POSTINGS`: the ladder in order, `[{"id", "name", "map", …}]`.
- `Tour.progress() -> {posting_id: {"medal": "" | "bronze" | "silver" | "gold", "rounds": n}}`.
- `Tour.war_ended(session) -> {"posting": id, "name", "medal", "was", "next": id}` (empty when the war wasn't
  a posting). **The ending calls it** (record's `game_over.gd`, when `session.config` has `"tour"` and the
  file is there), shows the medal in its ceremony, and offers "Back to the Road" (`main.show_tour()`).
- The record's rank counts the Road: `Career.rank()` reads `Tour.progress()` when the file is there.

### 4. The doors (shell wires; tour and record provide)

- `res://game/ui/tour_screen.gd` and `res://game/ui/service_record.gd`: each `extends Control`, has
  `var main`, fills the screen, and leaves by `main.show_title()`.
- The title shows "The Marshal's Road" and "Service Record" only when the file is there
  (`ResourceLoader.exists`), through `main.show_tour()` and `main.show_record()`. So every lane's branch
  runs on its own.

### 5. New art and voices

Each lane that needs them writes its own `tools/ludo/v27<x>_content.py` and its own review batch, by
`docs/ASSETS.md` and `docs/PROMPTING.md`. Standing rules: **the game is whole without them** (a medal is drawn
in code until its picture is installed; a new line shows its words with no sound), **nothing is installed
without Alex's verdict** (generate into the batch and stop; the director relays his call), the advisor's
cloned voice is never replaced, and check the Ludo balance before a big run and report what was spent.
`tools/ludo/manifest.json` and `assets/ludo_ledger.json` are written by every lane's script: commit yours,
the director takes the union at the merge.

## Rules of the road (this machine, tonight)

- **Your worktree, and nothing committed yet.** The owner's standing rule is that he commits (`CLAUDE.md`),
  and he hasn't lifted it for tonight: the director has asked him whether lanes may commit to their own
  branches. **Until the director passes on his yes, don't commit:** leave your work in your worktree, keep
  your handoff note current, and the director carries it into `v27` as a patch. Never push, never touch
  `main`, never merge another lane, whatever the answer.
- **The base files come from the director's worktree**, since nothing is committed: copy these six over
  your worktree's before you start, and don't edit them: `CLAUDE.md`, `docs/V27_PLAN.md`, `tools/probe.gd`,
  `tools/first_war.gd`, `scripts/probes.sh`, `scripts/shot.sh`, from
  `C:/Users/coter/Documents/GitHub/concurrent/.claude/worktrees/v27/`. They make every run silent and queue
  the windows. Copy `docs/V27_PLAN.md` again when the director says a contract changed.
- **If he says yes, commit by explicit path only** (`git add <paths>`; never `-A`, `-u` or `.`). Godot
  4.7.1 here rewrites some 930 `.import` files and `project.godot` in every checkout, and writes a `.uid`
  beside every script: none of those is yours to commit, except the `.uid` of a script you added. For the
  same reason, list the files you changed or added in your handoff note: `git status` here is mostly noise.
- **This is the Windows PC.** Git Bash. Godot is `~/Documents/godot/Godot_v4.7.1-stable_win64_console.exe`
  (the scripts find it). `python`, not `python3`. Skip the import in a new worktree with
  `cp -R /c/Users/coter/Documents/GitHub/concurrent/.godot .`
- **Every run is silent** (Alex is listening to something) and **windowed runs take turns**: open the game
  only through `./scripts/probes.sh <name>` or `./scripts/shot.sh <name>`, which queue machine-wide. Headless
  runs (`tools/test_one.gd`, the arena, `compile_check`) don't queue. Stop only processes you started, by PID.
- **`user://` is shared by every worktree.** A probe that saves and continues uses a save path of its own.
- **The gate for a lane:** `./scripts/check.sh` green, your own test file green under `tools/test_one.gd`
  (grep its output for `SCRIPT ERROR`), your own probe green with `p.ok()` facts, and its screenshots looked
  at, at 1440×900 and at Large text (1252×783). Not the full suite: the director runs that, once, at the merge.
- **Don't stop to ask.** Make the call, write it under "Calls made" in your handoff note, keep building. A
  question only Alex can answer (a name, a taste, money) goes to the director in one line with your pick.
- **The handoff note:** `docs/v27/<lane>.md`, yours alone: what's built, the evidence (test and probe lines,
  arena tables), the files you changed or added, calls made, what you need from another lane, what to poke
  at, and the words for the CHANGELOG and the How to Play. Bring it up to date at each milestone and end
  your turn with a short report: the director is told when you stop, reads the note, and carries the
  milestone into `v27`. A follow-up from the director arrives as a message in your session.

## Done

The director carries each milestone into `v27`, runs the full suite and the touched probes, and plays it.
v2.7 is done when a Standard war still replays to its v2.6 hashes, each new door opens on something finished,
the export smoke and the first-time walk pass inside the pack, and Alex has walked it. Dad's v2.6 zip stays
in `build/` as the fallback until he has.
