# Assets: where they come from and how they get into the game

Everything the game shows or plays was generated with Ludo.ai, except the fonts. This page
covers the pipeline from a prompt to a file in `assets/`, and the formats the code expects.
Ludo's capabilities and prices are in [LUDO_CAPABILITIES.md](LUDO_CAPABILITIES.md).

## The loop: generate → review → install

1. **Generate.** `tools/ludo/ludo.py` runs Ludo jobs from `tools/ludo/manifest.json`
   (idempotent, a stable `request_id` per asset version, every charged call written to
   `assets/ludo_ledger.json`). The content scripts (`tools/ludo/vNN_content.py`) write the
   manifest entries for a release and build its review batches.
2. **Review.** `python3 tools/review/review.py serve --open` → http://127.0.0.1:8765. Each
   batch is `review/<batch>/batch.json` (gitignored). Listen, look or watch, then **A**ccept or
   **R**eject, with an optional reworded line or a note. **F** (Finish review) shows the
   counts and the batch's own actions.
3. **Install / redo.** The batch declares its actions in `batch.json` (below), and the review
   table runs them from the page with a live log:
   - **Install accepted** copies the accepted takes to their `target` paths and re-imports in
     Godot.
   - **Redo rejected** regenerates the rejected takes. This spends credits, so it asks first.
     The new take lands on the same review file and comes back as "needs a listen".
     Since v1.11 a redo reads the note: it becomes direction for a voice line and a rewritten
     prompt for a picture or film (`tools/ludo/notes.py`, guided by
     [PROMPTING.md](PROMPTING.md)). A voice redo rolls 3 takes into `.takes/` beside the file,
     keeping the rejected one as `<name>.r<N>`; the table plays them side by side, and
     accepting one records it as the item's **pick**, which install copies.

Some releases also install straight into the game so the owner can judge an asset in
place (video especially). The batch still lists each one, so a rejection sends it back
for another take. `git checkout` restores the previous version.

### `batch.json` actions

```json
"actions": [
  {"id": "install", "kind": "install", "label": "Install accepted", "help": "…",
   "cmd": ["python3", "tools/ludo/v19_content.py", "--install", "--batch-name", "v19_dice"],
   "options": [{"flag": "--dry-run", "label": "Dry run", "type": "bool", "default": false}]},
  {"id": "regen", "kind": "regen", "label": "Redo rejected", "help": "… (spends credits)",
   "cmd": ["python3", "tools/ludo/v19_content.py", "--regen", "--batch-name", "v19_dice"], "spends": true}
]
```

- Option types are `bool`, `int` (`min`/`max`), `string` and `choice` (`choices`).
- The browser sends only an action id and option values. The server builds the command
  from the file.
- Only `python3` is allowed, with a script inside the repo.
- Every POST needs the page's token.
- Full contract: `tools/review/README.md`.

## Voices on this Mac: VoiceStudio (free, local)

[VoiceStudio](https://github.com/debpalash/VoiceStudio) (cloned to `~/Documents/GitHub/VoiceStudio`)
runs k2-fsa's OmniVoice on the Mac's GPU. It serves a local API at `http://127.0.0.1:3900`, and an
MCP server at `/mcp/` (`.mcp.json`). No credits and no key; nothing leaves the machine.

- `tools/voicestudio/vs.py` is the client: `generate(text, out, ref_audio, ref_text, seed)` clones a
  voice from a reference clip plus its transcript, and `instruct="male, elderly, low pitch, british
  accent"` designs one instead. OmniVoice also reads `[laughter]`, `[sigh]` and
  `[dissatisfaction-hnn]` in the text.
- `tools/voicestudio/vs_samples.py` is the first pass (v1.14). Each voice is cloned from its own
  accepted takes (`REFS`) and says four lines the game already has. 3 takes of each go into the review
  batch `vs_voices`, loudness-matched to the Ludo take, and `0` in the table plays that Ludo take.
  Install replaces only what's accepted; Redo is free and reads the notes.
- `tools/voicestudio/vs_designs.py` designs new voices from a description alone (none of our audio
  goes in): three identities per commander (gender, age, pitch, accent, whisper, and a seed that
  picks the person). Each records a voice card (its greeting plus one line), and its other lines are
  cloned from that card so every line is the same person. Batch `vs_designs`. Its one button saves
  the identities whose card you accepted as VoiceStudio profiles.
- `tools/voicestudio/vs_casting.py` is round 2 of the designs (batch `vs_cast`): several seeds per
  trait mix, junk thrown out before anyone listens.
- `tools/voicestudio/vs_lines.py` makes the full sets (batch `vs_lines`). Every line of every
  commander is spoken in the chosen voice (`CAST`), 3 takes each, plus every v1.11 lab iteration
  except `[pause]` and `<break>`, which get read aloud. Quill and Ysolde have two voices each, side by
  side. Before anyone listens, each take must hold its voice's pitch, not swing wildly, and fit its
  words for length, or it's rolled again. A quiet, pitchless burst before the first word or after
  the last (a click, a lip smack) is cut; a quiet burst at the voice's own pitch is a word ("Hm.")
  and stays. Install stops if two takes are accepted for one line. It's resumable: run it again and
  it makes only what's missing.
- About 12 s to make a take of 3–6 s once the model is warm (17 s cold). The advisor and the commanders are saved in VoiceStudio as
  profiles named "CONCURRENT · …", so they can be used in its app too.

## Voices and sounds from ElevenLabs (paid, by the character)

`tools/elevenlabs/` drives the ElevenLabs API. The key is `ELEVENLABS_API_KEY` (or `ELEVEN_LABS_API_KEY`) in
`.env.local`, never printed. It needs these permissions:
- Text to Speech
- Voices: read and write
- Text to Voice
- Sound Effects
- Models: read
- User: read (without it the scripts skip their credit check)

Eleven v4 was $0.08 per 1,000 characters on the API in Sep 2026, and the whole game's voice text
is about 16,000 characters.
- `el.py --account`: the plan, the credits left, and whether v4 is available.
- `el_samples.py` (batch `el_samples`): v4 samples.
  - Clones of every voice from about 40 s of the game's own takes. A clone is deleted from the
    account once its lines are made; the same takes rebuild it.
  - A designed voice per commander from the cast in `docs/PROMPTING.md`, with 3 voice cards each.
    The designs are kept in the account.
  - The safety filter refuses a description that stresses youth ("barely twenty"); "a young man in
    his twenties" passes.
- **The cast** (the owner's picks, 30 Sep 2026): the advisor's own voice cloned, and a designed voice
  for each commander: Varek card 1, Ysolde 2, Quill 1, Oren 2, Hask 3, Imre 3. `el_cast.py` keeps
  each as a saved voice in the account and records its voice_id in `tools/elevenlabs/cast.json`. That
  file is the cast; change a pick there (or in `el_cast.py`'s `PICKS`) and rerun it.
- `el_lines.py` (batch `el_lines`): every line in the game in the cast's voices, 3 takes each (about
  49,000 characters). It works like `vs_lines.py`: install, and redo the rejected with notes steering
  the words. It's resumable and makes 4 takes at a time.
- `el_sfx.py` (batch `el_sfx`): battle sounds for the slots the game plays: `shot`, `volley`,
  cannon and melee. Each take starts on its first sound and matches the replaced file's loudness and
  format; install puts accepted takes in `assets/audio/sfx/`. The owner's verdict on the first round:
  "Ludo's wins across the board for the sound generation", so sound effects stay with Ludo.

## Formats the code reads

### Battle sprite sheets: `assets/battle/<name>.webp` + `.json`

`{"cols", "rows", "fw", "fh", "frames", "ax", "ay", "fill", "order", "fps"?, "shot"?, "muzzle"?, "down"?}`

- `shot`/`muzzle` (a firing sheet) and `down` (a fall) are read off the frames by
  `v19_content.py` when it posts the sheet, and the battlefield times the flash and the fall to
  them. A sheet whose marks can't be found says so in its review check ("NO SHOT/FALL MARKS"):
  don't install it without them. `v19_content.py --remark <name>` re-reads them without touching
  the sheet or its verdict.

- `fw`/`fh` are the frame size.
- `ax`/`ay` are the feet anchor, as a fraction of the frame.
- `fill` is the figure's height as a fraction of the frame, so every sheet draws at one scale.
- `order` is the playback order (ping-pong idles, raise-fire-lower).
- Masters live in `assets/raw/battle` (not in git). `tools/ludo/pack_anims.py` packs them, and
  checks every loop's seam and clipping with `tools/sheet_tool.gd check`.
- The battlefield (`game/ui/battle_field.gd`) tints the figures in the army's colour, so they
  are white tin.

### Effect sheets: `assets/fx/<name>.webp` + `.json` (v1.9)

`{"cols", "rows", "fw", "fh", "frames", "fps", "loop", "ax", "ay", "order"?, "faces"?}`

- `ax`/`ay` is the emitter point: the muzzle for smoke, the ground for dust.
- `faces` is the direction the shot and smoke travel in the sheet. The left-hand army's
  effects are mirrored.
- Effect sheets are **never tinted**. That is why they are separate from the figures.
- `BattleField.burst(name, pos, px, toward_right, delay)` plays one, and falls back to the
  drawn smoke when the sheet is missing.
- Used today: `smoke_musket`, `cannon_blast`, `dust_kick` (a man falls), `fort_explosion`
  (a gun is destroyed). Also available: `capital_fire` (a loop), `fuse_spark`.

### Portrait loops: `assets/portraits/loops/<who>_{idle,talk}.webp` + `.json`

- 256 px frames. The generated loop's last frame duplicates its first, so it is dropped.
- A loop with a seam plays back and forth (`order`).
- A loop may carry its own `fps`: the v1.9 talk loops (Hydra, 35 frames, real mouth shapes)
  play at 12–14. Without one, a loop plays at 8.

### Reactions: `assets/portraits/loops/<who>_{win,lose,taunt,dead}.webp` + `.json` (v2.4)

- A face's reaction to a mood (`game/ui/leader_face.gd` `CLIPS`: win and happy play `win`, lose and alarm
  play `lose`, dead plays `dead`; the taunt line plays `taunt`, or `win` without one). The advisor has
  `win` (good news), `lose` (a warning) and `dead` (the war lost); the faces a player wears have win,
  lose and dead.
- Made like the talk loops (Hydra, portrait, 3 s, 36 frames, the talk loops' margins), from the portrait
  and back to it (`final_same`), so the game cuts from the idle loop in and out without a jump. The
  duplicate last frame is dropped; the json says `"once": true` and its `fps` (about 12).
- A fall (`dead`, but the advisor's) has no final image: it ends bowed, its json says `"hold": true`,
  and the face stays on its last frame, greyed. A fallen face in the roster shows that frame at once.
- **Only an accepted take is in the game.** `tools/ludo/v24_content.py` rolls two takes of each into
  the review batch `v24_faces` (an animated WebP of the face in its ring; the sheet beside it as
  `<stem>.sheet.webp`), and Install copies the kept take's sheet here. A mood with no file here shows
  its v1.2 still (`<who>_triumphant|angry|defeated.png`, the advisor's `pleased|alarmed`) and a bump.

### Video: `assets/video/*.ogv` (v1.9)

- Godot plays **Ogg Theora** only. Convert with the keg-only full build:
  `/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg -i in.mp4 -c:v libtheora -q:v 5 -c:a libvorbis -q:a 4 out.ogv`.
  Quality 5 looks the same as 7 on these upscaled 480p films and is about 40% smaller (v1.10
  re-encoded all nine: 49 MB → 28 MB).
- Keep the mp4 masters in `assets/raw/video/`.
- **Living paintings** (`title_loop`, `victory_loop`, `defeat_loop`):
  - Their first frame is the still painting, and they loop seamlessly (the last half-second
    is crossfaded into the start).
  - `game/ui/living_painting.gd` shows the still, fades the film in over it, and cover-scales
    it.
  - Their sound goes to the Ambience bus.
- **Cutscenes** (`cut_intro`, `cut_capital_taken`, `cut_capital_lost`, `cut_eliminated`,
  `cut_victory`, `cut_defeat`):
  - 16:9 with music and effects, **no speech**. The advisor's own line plays over them.
  - `game/ui/cutscene.gd` plays each one once a war, and any key or click skips.
  - `game_screen.gd` `_film()` pauses the battle report while one plays.
- Settings → **Films**: cutscenes and living paintings / living paintings only / stills.

### Living pictures: `assets/living/<painting>/living.json` + layers (v2.11)

A painting cut into depth layers and moved by `game/ui/living_picture.gd`. The folder has the painting's own file name, so
`LivingPicture.over(rect, painting)` finds it, and `living_painting.gd` prefers it to the painting's film. To make one:

1. Name its depth bands in `tools/ludo/living.py` `PICTURES`, then `python3 tools/ludo/living.py split <name> a` (1 credit, a
   take in `review/living/`, gitignored). Look at every layer; roll a take `b` if one is torn. Layers may come from either.
2. Write `living.json` by hand and run `python3 tools/ludo/living_build.py <name>`: it repairs, crops and writes the layers.
   Then import in Godot (engravings with mipmaps on: they are drawn at a third of their size).
3. Look: `tools/study/living.gd` makes stills at any moment and clips. **Compare with the still, and with the film if it has
   one, and keep only what wins.** Run `tests/test_v29lp.gd` for the edges.

- The picture: `painting`, `w`, `h`, `cover` (how much larger than its frame, the room to move in), `rest_depth` (the depth
  that stands still when the camera leans), `far_zoom` (how much of a push the farthest layer feels), `ink` (an engraving:
  printed onto the page), `camera` {`drift`, `pointer`, `open`}, `lamps` (each flickers over what it reaches).
- A layer, back to front: `file`, `at` (written by the build), `depth` 0 to 1, `stir` (up to four regions: `cloth`, `water`,
  `flow` for smoke and cloud, `waver` for flame, `breathe`), `sway` (the whole layer about a pivot, with a `parent`),
  `normal` (a normal map the lamps shade). Or `beams` (sun through a window) or `motes` (dust, sparks).
- For the build only: `from` [take, layer], `also`, `clear`, `keep`, `under`, `skirt`, `tips`, `matte`, `crop`, `shy`, `specks`.
- **Lessons.** Things that stand on a surface belong in its layer, or they lose their shadows and slide. A rigid figure
  can't gallop: let cloak, cloud and smoke move and hold him still. Hidden ground tears first; if it shows, leave it still.

### Textures and interface art

- `assets/tex/felt.webp`, `rail_wood.webp`, `brass.webp` are seamless.
  - The dice tray (`game/ui/dice_stage.gd`) tiles them.
  - It takes each one's normal map from its own light and dark
    (`Image.bump_map_to_normal_map`), once per run.
- `assets/hud/plaque.png` is the brass score plate on the tray's front rail. Its parchment
  inset is about x 62–575, y 22–96 of 640×132.
- `assets/hud/fortune_star.png` and `fortune_empty.png` are Fortune's favours, a held star and
  an empty socket (`game/ui/fortune_pips.gd`; drawn stars stand in when they're missing).

### 3D models: `assets/models/diorama/*.glb`, `assets/models/land/<piece>_<a|b>.glb` (v2.0)

- **Figures** (`game/world3d/diorama.gd` MODELS): painted tin soldiers in poses, each an edit of the
  v1.9 infantry or hussar picture, then Ludo's image to 3D. The coat's own hue is keyed and repainted in
  the commander's colour (`tin.gdshader`). A model's height in men, its keyed hue and its turn are in
  MODELS; a lying or long piece is sized by its length (`LONG`).
- **The land's pieces** (`game/world3d/scenery.gd` SIZE): villages by terrain, landmarks, the rules'
  buildings, bridges, ships. Every variant that's in the folder is used (a land picks one by its name),
  so rejecting a variant in the review and pressing *Take the rejected out of the game* removes it.
- **Slimmed for the repo** (`tools/ludo/glb_slim.py`): textures as JPEG (figures at most 1024 px,
  buildings 512), and a `.import` with `gltf/embedded_image_handling=2`, so Godot embeds them
  GPU-compressed instead of extracting PNG copies beside the model (the repo would carry them twice).
  A figure is about 0.9 MB, a building about 0.5.

### Ground textures: `assets/tex/ground/<terrain>.webp` (v2.0)

Seamless 1024 px mats, one per terrain (`world_view.gd` DETAIL: grass, forest, moor, desert, snow,
ash, rock, sand, field), layered into one `Texture2DArray`. The ground shader lays each as a ratio
over the painted colour (the land keeps its palette and gains the mat's grain), blended by each
terrain's share of the ground; rock from the side on cliffs, sand on the beaches.

### Music moods: `assets/audio/music/`

`Audio.PLAYLISTS` maps a mood to its takes, and never plays the same take twice running.

| Mood | When |
|---|---|
| `plan` | the planning phases |
| `battle`, `charge` | the battles |
| `besieged` | a human's capital has a rival army at least its size next door |
| `endgame` | the last two rounds, or someone within 85% of a conquest |
| `victory` + `march_song` | the victory screen |
| `defeat` + `lament` | the defeat screen |
| `road` | the Marshal's Road and the service record |
| `claim` | the planning while a claim to the war stands (v2.10) |
| `gazette` | the Gazette, while it is read (v2.10) |

The tent's bed goes with the round's weather (`Audio.tent`): `ambience_rain`, `ambience_snow`, `ambience_mud`, else
`ambience_tent`.

`Audio.has_music(mood)` checks for a take before switching, so a mood whose files haven't
been generated yet is simply skipped.

### Sound effects: `assets/audio/sfx/*.wav`

- `tools/ludo/prep_sfx.py` trims and normalizes each one and registers it.
- `Audio.has_sfx(name)` lets new code fall back to an older sound until the new one lands.

## Storage: what goes in git (v1.11)

Media is committed to plain git, not Git LFS. `./scripts/repo_size.sh` shows where it stands.
On 27 Sep 2026: the history (a full clone) was 338 MB, the current files 267 MB, and old versions
of assets only about 70 MB of it.

Why not LFS yet:

- **LFS doesn't make a clone smaller today.** It moves future versions of media out of git.
  Switching now, without rewriting history, means a fresh clone downloads the 338 MB history
  plus every current file again from LFS.
- **LFS downloads are metered.** GitHub gives 10 GiB a month free. The playtest bot clones on
  every push, 30–90 times a month at 270 MB or more each. Over the quota, LFS stops serving
  files, and a clone gets 130-byte pointer files where the art should be.
- **Half-adopting it is noisy.** Adding the LFS rules made 85 unchanged voice files show as
  modified in a test clone.

What keeps the size down instead:

- Masters (`assets/raw/`) and review takes (`review/`) are gitignored. Only what the game uses
  is committed.
- Encode for size. Films are Theora at `-q:v 5` (the pipeline's setting since v1.11; a redo
  used to write q7 at twice the size). Voices are mp3, and sheets and art are webp.
- Look at a big asset before committing it: `./scripts/repo_size.sh` lists the largest.

**When to switch:** when the history nears ~1 GB. Then it is one planned step that rewrites
history: `git lfs migrate import --everything --include="*.png,*.webp,*.mp3,*.wav,*.ogv,*.glb"`,
a force-push, re-clones everywhere, the bot set up with `git lfs install` and a persistent
clone, and a pointer check in the probes. That needs the owner's go-ahead. `git-lfs` is already
installed on the dev Mac (Homebrew).

