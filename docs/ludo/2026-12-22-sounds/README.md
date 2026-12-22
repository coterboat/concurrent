# Old sounds against new, and what a machine hears in all of them (22 Dec 2026)

Candidates only. Nothing here is wired into the game, and no game file was replaced.

## Play these, about a minute

Old first, then the three new takes. The new ones use ElevenLabs' current sound model, `eleven_text_to_sound_v3`.
These copies are matched for loudness, because the louder of two sounds usually seems the better one. The untouched files
sit one folder up.

| | Old | New | What the transcriber heard, 5 tries each |
|---|---|---|---|
| **Big cannon** | [old](level/cannon_big_old.mp3) | [A](level/cannon_big_new_A.mp3), [B](level/cannon_big_new_B.mp3), [C](level/cannon_big_new_C.mp3) | Old: heavy thud twice, explosion twice, heavy footsteps once. New: **gunshot, all 15** |
| **Horse gallop** | [old](level/horse_gallop_old.mp3) | [A](level/horse_gallop_new_A.mp3), [B](level/horse_gallop_new_B.mp3), [C](level/horse_gallop_new_C.mp3) | Old: **a car engine, all 5**. New: **galloping, all 15** |

I can't hear, so I don't say the new ones are better, only that a machine can tell what they are. "Gunshot" for a cannon could mean
the new takes are too sharp and small. Listen for weight. The new takes run longer than the old (3 s against 2.4 s, 4 s against
3 s), and as made they are quieter, by 8 to 10 dB for the cannon and 5 to 14 dB for the gallop. A chosen take needs levelling.

*Correction:* the research report first said the big cannon was heard wrongly. Over five tries it is a coin toss, not a clear miss.
The gallop is a clear miss.

## How to read the tables

Each sound went to ElevenLabs' transcriber with its sound tags on, under a neutral file name. Suspects were asked about five times.

- **It says "outro jingle" when it has no idea.** On a short effect that is a shrug, not a fault. On a music sting it is right.
- **A steady wrong answer is worth a listen.** It means the sound resembles something else, at least to a machine.
- **A right answer does not mean a good sound.** It cannot judge quality, mood or loudness.
- Very short clicks and taps often come back empty. That says nothing either way.

## CONCURRENT: all 113 effects

These are the 113 on `claude/concurrent-finish-1222`, which has everything on `main` plus last night's.

### Worth a listen: steadily heard as something else

| Sound | Meant to be | Heard as (of 5) |
|---|---|---|
| `horse_gallop` | Cavalry galloping past | car engine or revving, 5 |
| `cavalry_charge` | Heavy cavalry at full gallop | growling, 5 |
| `reserves` | War drums and running boots, with a roar | growling, 5 |
| `border_clash` | Two columns colliding: drums, a roar, steel | roaring 4, dinosaur roaring 1 |
| `march` | Boots and jingling armour | wings flapping, 5 |
| `fall_grass` | A tin soldier falling on grass | beeping, 5 |
| `fall_snow` | A tin soldier falling in snow | coins clinking, 5 |
| `place` | A wooden block set on the board | beeping 4, phone ringing 1 |
| `dice_shake` | Dice rattled in a leather cup | chimes, 5 |
| `cheer` | Soldiers cheering | screaming, 5 |
| `musket_volley_3` | A company firing at once | clattering 4, no idea 1 |

`place` may matter most: it is a board sound, so a player probably hears it constantly.

### Borderline

| Sound | Meant to be | Heard as (of 5) |
|---|---|---|
| `cannon_big` | A heavy field cannon | heavy thud 2, explosion 2, heavy footsteps 1 |
| `cavalry_gallop` | War horses galloping | footsteps 3, running 2 |
| `flag_plant` | A pole driven in, a flag snapping | wings flapping, 5: fair for the flag |
| `error` | A dull wooden thunk | heartbeat, 5: a dull thud either way |
| `dice_throw` | Dice thrown on wood | coin dropping, 5 |
| `cards_open` | Cards fanned from a folio | static, 5 |
| `fort_gun`, `far_cannon` | Cannon, near and far | no idea |
| `far_drums`, `drum_boom` | Drums | no idea |
| `flag_flap` | A flag in wind | no idea 3, running 2 |
| `card`, `pass`, `order_attack`, `round`, `fall_sand` | Paper, a drawn sword, a bell, a soft thud | no idea |

### Heard as intended, or near enough

- **Guns:** `cannon`, `volley`, `far_volley`, `musket_shot_1`, `musket_shot_2`, `musket_shot_3`, `musket_shot_4`,
  `musket_volley_1`, `musket_volley_2`, `ball_impact`
- **Voices:** `cheer_army`, `cheer_company`, `cheer_few`, `cheer_hurrah`, `hurrah`, `brink`, `far_shouts`, `groan`, `hit`, `surge`
- **Horses:** `neigh`, `horse_trample`, `hoofs` (2 of 5)
- **Drums and brass:** `drumroll`, `drum_tap`, `count_roll`, `roll_deciding`, `phase_sting`, `promotion`, `maneuver`, `seal_warning`,
  `walkin`, `charge`, `retreat`, `far_bugle`, `fanfare_order`, `lead_won`
- **Water and ships:** `row_oars`, `shore_surf`, `wade_ashore`, `ship_creak`
- **Objects:** `dice`, `dice_settle`, `cash`, `banner`, `clash`, `melee`, `melee_steel`, `medal_pin`, `seal`, `seal_break`, `tick`, `click`,
  `unplace`, `hold`, `fall_mud`, `fall_stone`, `gamble_held`, `claim_broken`, `claim_staked`, `zoom_in`, `flee_run`, `order_move`,
  `fortune_gained`, `capital_fall`

**Music stings, called a "jingle" or music, as they should be:** `capital_sting`, `capture`, `claim_drums`, `eliminated`, `fortune`, `herald`,
`last_man`, `lead_lost`, `level`, `record_open`, `region_broken`, `reveal`, `turn_in`, `war_chest`.

**Nothing to go on:** `boat_beach` and `land_wind` ("background noise"); `dice_click`, `dice_clunk`, `dice_knock`, `phase_tap`, `press_thump` (empty).

## The two private games

Their file names and details went to the director by private message, because this repo is public.

- **EO7 (387 effects and beds).** Animals, water, weather and voices mostly read true. About 45 effects were steadily heard as something
  else. The common faults: soft movements heard as typing or coins, insects and squeaks heard as a telephone, some storm and wind
  beds heard as static or crumpling paper, and a few effects heard as a different animal.
- **Iron Veil (244).** Guns, metal, doors and creatures mostly read true. About 25 were steadily heard as something else. The common faults:
  far-off machinery heard as coughing, some footsteps and falling rock heard as typing or applause, and near misses heard as music.
- Footsteps in EO7 mostly came back empty, so this test says nothing about them.

**A pattern across games:** a galloping group is hard for the older sounds. CONCURRENT's was heard as a car, and EO7's as a lion.
The new model's three takes were heard as galloping every time.

## Scripts to change before 1 March 2027

`eleven_text_to_sound_v2` is removed that day, by ElevenLabs' changelog. None of our scripts names it. They name **no** model, and v2 is
the default, so they will break or change without warning. None was changed.

| Repo | File | The one-line change |
|---|---|---|
| concurrent | `tools/elevenlabs/el.py`, `sound_effect()` | `body = {"text": text, "prompt_influence": influence, "model_id": "eleven_text_to_sound_v3"}` |
| EO7 | `tools/elevenlabs_sfx.py`, `request_body()` | Add `"model_id": "eleven_text_to_sound_v3"` to `body` |
| EO7 | `tools/a1_audio.py`, the sound-effect request body | The same |

GitHub's code search found no ElevenLabs sound script in Iron Veil or Ascendant. It covers only each repo's default branch.

## Cost

ElevenLabs' counter went from 76,339 to 77,809 over this work: **at most 1,470 characters** of the 5,000 allowed. The account is shared,
so some may be other lanes'. The six new takes cost 231. The transcriber charges about 1 a clip. My script first misread its own
answers and sent CONCURRENT's effects up to four times over, which wasted a few hundred. No voice was used or changed.
