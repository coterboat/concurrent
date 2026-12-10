# Ludo accessories for CONCURRENT: an experiment (10 Dec 2026)

The owner, after seeing Ludo's new Directional Sprites accessories on another game: "this ludo accessories could
also work for concurrent/ascension. experiment with some possibilities there." This page is what one evening of
real renders showed. Nothing in the game changed: no file under `assets/`, no game script. The takes are in the
review batch `cloud-review/accessories_1210/` (copy it to `review/accessories_1210/` to open it in the table), for
the owner's verdict.

**The short answer: not for the battle theater.** Today's hand-keyed tin soldier is the better figure, and
accessories don't change that. The drummer is the one figure that came out usable. The 3D land is the one place
where the idea might still pay, and that part is untested.

## What was tried

- **One body.** A rigged 54 mm tin line infantryman: `create3DModelImage` from a prompt, bareheaded, in an A-pose
  with his hands empty, then `create3DModel` (prop) with `rig: true` and Godot joint names. A second body was made
  from the same picture repainted in a red coat.
- **The kit**, each a 3D model of its own, matte white like the figure:
  - a musket with a fixed bayonet, a shako, a bicorne, a sabre, a regimental colour on a pike, a side drum and a
    knapsack;
  - later, an epaulette and a plumed bicorne for rank figures.
- **The fit.** `fitDirectionalAccessory` (free), checked with `previewDirectionalSprites` (free) at the battle
  theater's own camera: `horizon`, facing east, as `soldier_*_kf` are drawn.
- **The renders.** `createDirectionalSprites` at 1 credit a sheet: 25 frames at 384 px, one direction.
- **The moves.** Ludo's presets (`aim_sustained`, `rifle_burst`, `crouch_aim_idle`, `death_backward`,
  `walk_longgun`, `play_drum`, `idle_staff`, `point`…), and moves written for this game with `createAnimation`
  (0.5 each): volley, ramrod reload, bayonet charge, a march at the shoulder, an officer's march with his sword at
  the slope, a drummer beating as he marches, and a colour-bearer's march.

## What works

- **Hats sit.** With a small lift (`move.up` 2, size 115) the shako's checks read `sink 0, inside 0, through 0`, and
  it stays on the head through every clip, a fall included. The first fit (no lift) sank over the face in the march
  and volley frames.
- **The drummer.** `play_drum` and the generated drummer's march both read at a glance: the drum hangs at the waist
  with its head up (`turn.forward` 90 on the hips) and the hands work over it. There is no drummer in the battle
  theater today.
  ![](accessories/figures_overview.webp)
- **The bayonet charge.** A generated charge with the musket turned 60° (`turn.forward`) runs with the bayonet level,
  every frame (in `compare_side`, second row).
- **The fall.** `death_backward` ends flat on the back and holds there, with the kit on.
- **Seat colours.** A white-tin sheet takes the game's tint (`battle_field.gd` `_tint`) like today's men, kit
  included, so one render serves every seat. But that is what the game already does, so there is no gain here.
  ![](accessories/seats_tint.webp)
- **The 3D file** (`attachDirectionalAccessories`): one GLB with every item skinned to the body's own skeleton (each
  item's vertices weighted to its bone), the skeleton named for Godot. Any animation played on that skeleton carries
  the kit. **Unverified in Godot:** the file was read, not loaded.

## What does not

1. **The body doesn't sit beside today's men.** It is stockier and softer than the slim keyframed tin soldier, and
   the side view shows it most. That holds even when the kit is well fitted.
   ![](accessories/compare_side.webp)
   ![](accessories/figures_tinted.webp)
2. **A gun has to be fitted again for every clip.** An item is rigid on one bone, and each preset turns the hand
   its own way. The fit that levels the musket in `aim_sustained` (`turn.up` 180 + `turn.forward` 40):
   - points it backwards in `idle_rifle` and `march_forward`;
   - points it end-on at the camera in `rifle_burst`;
   - points it at the sky in `crouch_aim_idle` (the kneeling volley).

   Every clip in `presets_aimfit` uses that one fit. Finding a fit for one clip took 2 to 4 rounds of 4 to 6 free
   previews. The fits are not saved with the animation, so each clip is its own model.
   ![](accessories/presets_aimfit.webp)
3. **Even fitted, the volley is not a volley.**
   - The stock juts a hand's length behind the shoulder.
   - The off hand stays an open palm under the barrel, because only the holding hand closes.
   - The raise and lower pass through angles no drill has.
4. **The musket was oversized.** The musket was sized up from the hand-sized automatic fit (230%), and that was too
   far: at that size it is longer than the man, and its stock is as thick as his arm. A Brown Bess with a bayonet
   reaches about to the crown of the shako when grounded, so the right size is nearer 180% here. It wasn't redone,
   because the line soldier is out of scope (below).
5. **The fit numbers don't carry to a second body.** On the red-coat body, the same `turn`/`size` numbers put the
   musket level over the shoulder and the sabre straight up. Each body is its own rig, so its fits start over.
6. **The flag is a board.** The colour is a rigid item. It cannot flutter, it covers the bearer's head in
   `idle_staff`, and it is held low and slanting in the march. The game's own `flag_wave` sheet is better.
7. **The bicorne reads as a bearskin side-on.** It is worn side to side, so from the theater's camera it is a tall
   lump. The officer looks like a grenadier.
8. **Epaulettes float.** Fitted to the shoulder bones, they hang as hoops beside the ears at any size tried. So a
   rank figure whose shoulders change is not possible with this fitter today.
9. **Practical limits.**
   - `fitDirectionalAccessory` allows 30 calls in 5 minutes.
   - Previews run one at a time per account. Other work on the same account cancels them (`204`), so a sweep of
     four fits took 3 to 10 minutes.
   - `attachDirectionalAccessories` answered one `502`.

## Costs

My own jobs: 41, all succeeded. Spent: **72.0 credits** (the balance is shared with other lanes; it went from 3536.7 to
3193.2 over the same hour, most of that elsewhere).

| What | Count | Credits |
|---|---|---|
| Concept pictures (`create3DModelImage`) | 11 | 5.5 |
| Item models (`create3DModel` prop) | 9 | 36.0 |
| Rigged bodies (prop + rig) | 2 | 10.0 |
| Generated moves (`createAnimation`) | 7 | 3.5 |
| Sheets (`createDirectionalSprites`, one direction) | 17 | 17.0 |
| Fits, attaches, previews | ~90 | 0 |

**Per finished figure**, against the pipeline the game uses today (`docs/LUDO_CAPABILITIES.md`, v1.9 run):

| | Accessories | Today |
|---|---|---|
| First figure of a kind | body 5 + 4.5 per item + 0.5 per move + 1 per sheet. A drummer with a march and a beat: 5 + 9 + 0.5 + 2 = **16.5** | a keyframed sheet about 4-5 (a pose 0.5, the sheet 4); a re-skin of a sheet 4-5.6 |
| Each further clip | **1** (+0.5 if the move is generated), plus 10-30 minutes of fitting | about 4-5 |
| Each further direction | 1 (same frame and scale) | not available: one side view, mirrored |
| Minutes per finished sheet | a model 2-7, a fit 5-30 (most of it waiting on previews), the render under a minute | a keyframe sheet about 1-3, plus seam and mark checks |

The accessory route is cheaper per extra clip, by a factor of about four, once a body and its kit exist. But
credits are not what limits this game's figures. Their quality is, and the keyframe route still wins on that.

## Recommendation

**Use it for a figure the battle theater doesn't have and whose kit is the point: the drummer. Possibly also for
animated pieces on the 3D land, which is untested. Don't use it to replace the line soldier, the officer or the
colours in the battle theater.** The hand-keyed tin soldier is slimmer, holds his musket as drill does, and already
takes every seat's colour by tint. The accessory soldier needs a new fit per clip and per body to come close, and
still doesn't. If the land ever wants men who move rather than one static model per pose (`diorama.gd` loads about
fifteen), one rigged GLB with its kit skinned on is worth a probe in Godot first.

## Files

- `tools/ludo/accessories_mcp.py`: the thin MCP client used for these calls. `ludo.py` speaks the REST API and was
  not changed.
- `docs/v28/accessories/`: the pictures above, plus the sweeps (`sweep1`, `sweep2`, `custom_anims`).
- `cloud-review/accessories_1210/`: the review batch. It has the takes (Ludo's own 5×5 sheets, not the game's sheet
  format), an animated strip of each beside today's soldier at the same scale, and the comparison sheets. Its items
  have no install targets and no actions, so there is nothing to install.
