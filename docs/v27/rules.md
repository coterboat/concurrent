# v2.7, the rules lane: handoff

Branch `claude/v27-rules-2057ae`, worktree `.claude/worktrees/ecstatic-fermi-212474`. Nothing committed.
Test file for the director to register in `tests/runner.gd`: **`tests/test_v27.gd`** (already registered in `v27`).

Status: **done: M1, M2, M3 and M4.** Rules 24. A Standard war resolves exactly as v2.6's did; the rivals plan by
their grudges. `check.sh` green, `tests/test_v27.gd` 90 of 90, every arena run clean of `VIOLATION`.

## The two new ways to win (rules 24; `engine/victory.gd`)

Both end the same way: a **claim**. The commander who reaches the goal as a round ends has made his claim,
and the table is told (`Claimed` event). If it still stands as the next round ends, or as the last round ends,
the war is his. Everyone else gets that one round to break it (`ClaimBroken`). Four-fifths of the map or the
last one standing still end any war at once.

**Capital War** (`victory: "capitals"`, preset "Capital War — hold the crowns")
- The capitals (the crowns) stay where they were founded. A taken capital doesn't flee: the captor holds it,
  with its walls (the fortress line, one deeper dug in) and its treasury (2 recruits a round **per crown held**).
  Taking a crown from its founder plunders half his cards, as ever; every capture raises the captor's 3-man levy.
- The claim: **more than half the crowns** (2 of 2 or 3, 3 of 4 or 5).
- **The last round: the most crowns wins** if no claim stood; points break a tie among those with the most.
  So every Capital war is decided by its crowns. (Changed from the starting point, where the last round fell
  back on points: then three wars in four ended on points, a Standard war with crowns on. Evidence below.)
- A Capital war always has capitals, whatever the Capitals row says.

**Secret Orders** (`victory: "orders"`, preset "Secret Orders — a mission each")
- Once the lands are settled (after the claiming, or the deal, or a posting's start) and before a man is
  placed, every commander is dealt a sealed order by lot from the seed, the kinds dealt least so far first:
  - **The Wide Realm**: hold N lands (what he starts with and a quarter of the map more).
  - **Two Regions**: hold all of a named region, and all of one more region of his choosing.
  - **The Reckoning** (3+ seats): take a named rival's capital and hold it as a round ends. The rival is the
    one whose capital lies nearest, never next door. If another takes it, the court flees and the order goes
    after it; if another puts the rival out of the war, new orders (a Wide Realm from the board as it is).
  - **The Strongholds** (the Ring, the Marches): hold two-thirds of the fortresses and passes.
    **The Harbours** (the Thousand Isles): hold 60% of the ports.
  - (**The Road**, hold two named lands joined by your own, is a posting's order only: dealt, the commanders
    couldn't keep one: 1 done in 40.)
- **No order is nearly done at the deal**: three lands to take at least, a Reckoning's capital never next door.
- Completing it is a claim, and **the claim reveals the order** (the event carries it). The rivals then go for
  the lands that break it. Two claims due together: the higher score takes the war.
- Nobody by the last round: points decide.

## The contracts as built (1 and 2)

### The war's config

- **`config["victory"]`**: `"domination"` (default) · `"capitals"` · `"orders"`. Written back into the config
  (saved), read by `load_save` (a save without it is a war for domination). Under rules 23 or older the key
  does nothing (a save is replayed by its own rules).
- **`config["scenario"]`** (absent in an ordinary war), read by `session.scenario()`:
  - `start`: `{"lands": {land: {"owner", "armies", "garrison"}}, "capitals": {pid: land}}`. Opens in
    `Phase.PLANNING`, round 1, `plan_step == "reinforce"`: no draft, no opening, no deployment cinema (the
    state `load_save` leaves a picked-up war in). A land left out is nobody's; `"neutral"` may own lands. A
    seat with no capital named picks its own; with capitals off, none. Fortune's one favour each.
  - `income`: `{pid: n}` recruits a round more (or fewer), inside `Income.income_of` (never below 1).
    `session.income_breakdown()` has no part for it: `Income.handicap_of(session.map, pid)` is the number.
  - `rounds`: n, in place of the length.
  - `orders`: `{pid: order}` fixed orders (with `victory: "orders"`), in the shapes below; the rest are dealt.
    `{"kind": "lands", "n": 12}` · `{"kind": "regions", "regions": [a]}` or `[a, b]`, or `{"regions": [a],
    "any": 1}` · `{"kind": "break", "rival": pid}` · `{"kind": "road", "from": land, "to": land}` ·
    `{"kind": "holds", "lands": [...], "n": 3}`.
  - `pact`: `[[pid, …]]`: AI seats that leave one another be while anyone outside the pact stands. A human
    named in a pact is dropped from it (he keeps his own counsel, and nobody spares him). **Built.**
  - `script`: `{round: {pid: {"place": {land: n}, "attacks": [{"from", "to", "n"}]}}}`: an AI seat's staged
    sheet that round (`Ai.staged`; `session.staged_for(pid)`). Placements cut to the recruits and the land's
    cap; `"n"` missing or 0 = everyone who can march; impossible attacks dropped; recruits it doesn't place
    stay unplaced. Optional `"surge"`, `"stance"`. Saved like any sheet. (A land nobody is dug in on keeps one
    man home, so "stripped" means down to that one.)
- **`config["tour"]`**: passed through and saved untouched.

### What the session tells the screens

- **`session.outcome()`**: `{}` while fought, then `{"winner", "how", "detail"}`. `detail` always has `round`
  and `scores`; `points` → `margin`; `domination` → `lands`, `need`; `capitals` → `crowns` ({land: holder}),
  `held`, `need`, `since` (the round the claim was made), and `count: true` when it was the last round's
  count rather than a claim; `orders` → `order` (as `orders_of()` gives it, `complete: true`), `also` (others
  whose claims fell due), `since`.
- **`session.crowns()`**: `{}` unless a Capital war; then `{"need", "crowns": [{"land", "home", "holder"}],
  "claim": {"by", "since"} or {}}`. **Changed:** `claim` added.
- **`session.orders_of(pid)`**: `{}` without orders; else `{"kind", "title", "text", "lands", "done", "of",
  "complete"}` and `"rival"`, `"was"` when they apply. `lands` are the ones to mark (a Wide Realm marks none;
  Two Regions marks the named region and the other nearest done; a Reckoning its capital as it stands now).
  A claim is public: the war lane may show a claimant's order to everyone (`Victory.claimants(world)`, or the
  `Claimed` event's `order`).
- **`session.history[i]`**: `own` ({land: pid} for every land) and `story` (the facts below). Not saved;
  rebuilt by a replay. `session.stories()`.
- **`session.feuds()`**: `[{"a", "b", "heat", "why"}]`, directed (`a` was hurt by `b`), hottest first, between
  commanders still in the war. `session.brain_of(pid)` is the profile a commander plans by this round, its
  `grudge` the same heat.
- **`session.grudge_of(pid)`** (new): `{"on": rival, "heat", "lean"}`: the grudge an AI commander is acting on
  this round (his hottest feud, if that rival stands level with him or higher); `{}` if none. For the voices.

### The story's facts (`engine/story.gd`)

| kind | means | keys |
|---|---|---|
| `took` | `by` took `land` from `from` in a fight (`from` may be `"neutral"`) | `by`, `from`, `land`, `n`; `region` when it broke a region `from` held whole |
| `walkin` | the same, but `from` had marched men out of it that round | `by`, `from`, `land`, `n` |
| `capital` | the capital at `land` fell from `from` to `by` (in a Capital war `from` is whoever held it, and `crown` its founder) | `by`, `from`, `land`, `crown` |
| `out` | `from` was put out; `by` took their last land (`""` if nobody did) | `from`, `by`, `land` |
| `region` | `by` now holds `region` whole | `by`, `region`, `n`; `from` when a rival held it whole before |
| `lead` | the lead passed from `from` to `by` | `by`, `from`, `n` |
| `upset` | `by` attacked and won what the odds gave under 30% | `by`, `from`, `land`, `n` |
| `held` | `by` defended and held what the odds gave under 30% | `by`, `from`, `land`, `n` |
| `claim` (new) | `by` has made his claim | `by`, `how`, and `n`, `need` (crowns) or `n`, `of` (his order) |
| `claim_broken` (new) | `from`'s claim no longer stands | `from`, `by` (who took a land of his that round, `""` if nobody), `how` |

### The events (the report; `game/view_events.gd` follows them all)

- `Claimed` `{playerId, how, round}` and `held`, `need` (crowns) or `order`, `done`, `of` (orders: **the
  order revealed**). `ClaimBroken` the same. `OrderChanged` `{playerId, order}`: a Reckoning done or replaced.
- `RoundEnded` gains `how` and `detail` when the war was won the table's own way.
- In a Capital war, `CapitalTaken` carries `crown` (its founder) and `heldBy` (who held it); `playerId` is the
  founder. No `CapitalFounded` follows: the crown stays. `PlayerEliminated` carries `crown` when his stands.

### Feud heat

A capital taken 4, a claim broken 2, a walk-in 1.5, a land taken 1 (2 if it broke a region held whole), an
assault seen off against the odds 0.5 (the defender resents the attacker). Each cools by a fifth a round.

## The AI (M3; `engine/ai.gd`)

- **Its order**: the lands its order wants are worth 1.2 more to take, up to 3.7 as it nears done (regions 2.5×:
  the hardest to hold), and the land that completes it 9 more; the lands it holds for its order are worth
  defending; an order one or two lands from done makes it bolder. The general's look-ahead counts the order's
  progress and a claim as the war.
- **The crowns**: a crown is worth 2.5 more, and 1.5 more for every crown it holds; the one that makes its count
  12 more; a crown held by a rival one short 5 more, and 15 if his claim stands. It defends every crown it holds.
- **A revealed claim**: the lands that would break it are worth 6 more (any land of a Wide Realm's claimant 2.4).
- **Grudges**: he leans toward the one rival who has hurt him most (his hottest feud). That rival's lands are
  worth more by his temper × the heat (full at 3: a capital taken), and the general's look-ahead counts the harm
  done to him. Tempers: Varek 0.25, Quill 0.3, Imre and the plain general 0.4, the veteran 0.5, the recruit 0.6,
  Ysolde and Oren 0.8, Hask 1.0 (at full heat his rival's lands are worth twice as much). **Within reason:**
  only against a rival who stands level with him or higher (full at 120% of his score, nothing under 90%):
  revenge, never piling on the weak. `session.grudge_of(pid)` names the rival he is acting on (`{"on", "heat",
  "lean"}`, or `{}`): **the voices should speak of that one**, so what he says is what he does.
- **Pacts**: a pact's members never march on one another and don't fear one another while its enemy stands.
- It never peeks: an order is seen only when its claim reveals it; the crowns are public.

## Evidence

### Tests

`tests/test_v27.gd` under `tools/test_one.gd`: **90 passed, 0 failed**, no `SCRIPT ERROR` (about 2 minutes); `./scripts/check.sh` green.
Among them: three rules-23 wars recorded on 36549ea before any v2.7 change end on their old worlds
(`13f4e8f0`, `77fe6b2e`, `b911896e`), and resolved under rules 24 for domination give the same hash every
round; six whole wars of the new modes (Known World, the Ring, the Wide World, the Isles, the Marches) replay
round by round to their hashes, conserved, the report agreeing; a posting saved after 3 rounds replays and
ends as the uninterrupted war did; a claim made, held, broken; the last round's count; the deal (126 orders on
six maps, none nearly done); a revealed order; the Reckoning's three cases; the grudge's lean and its reason;
the pact.

### Arena (40 wars each, `seats=general,veteran,recruit,hask deal=draft levee=3`, the same seeds)

The design targets: median length at or under Standard's; seat wins within noise of each other; more wars
decided late than Standard. Standard decides 3 wars in 120 other than on points (Known World, the Ring), all of
them in the last round.

**Capital War**

| map, seats | decided by the crowns | median length (Standard's) | decided in the last third / the first | claims a war (broken) | lead changes (Standard's) | won from behind (Standard's) | seat wins |
|---|---|---|---|---|---|---|---|
| Known World, 4 | 40 of 40 | 8 (8) | 37 / 0 | 0.42 (0.13) | 1.4 (1.8) | 27% (27%) | 13 9 8 10 |
| The Ring, 4 | 40 of 40 | 10 (10) | 36 / 2 | 0.33 (0.10) | 2.0 (2.2) | 30% (25%) | 4 12 15 9 ‡ |
| Wide World, 4 | 40 of 40 | 10 (10) | 37 / 2 | 0.50 (0.10) | 1.6 (2.0) | 25% (25%) | 9 11 14 6 |
| Thousand Isles, 3 † | 36 of 40 (4 by four-fifths) | 10 (10) | 31 / 0 | 0.53 (0.17) | 1.3 (1.0) | 37% (17%) | 19 13 8 |
| Known World, 5 † | 40 of 40 | 8 (8) | 32 / 3 | 0.47 (0.03) | 1.9 (2.0) | 52% (27%) | 8 9 7 6 10 |
| The Marches, duel † | 33 of 40 (7 by four-fifths) | 5 (6) | 8 / 17 | 1.58 (0.68) | 0.8 (0.9) | 22% (5%) | 15 25 |

"Won from behind" counts the points leader at 60% of the war not winning: in a Capital war the crowns decide.
The duel is a knife fight in every mode (Standard's ends by four-fifths 36 times in 40, median round 6).

How the Capital war got here (the Known World, 40 wars each, the AI aware of the crowns):

| version | decided by the crowns | median round of a crown win | decided by round 3 | wins from behind |
|---|---|---|---|---|
| more than half the crowns as a round ends wins at once | 16 of 40 | 5 | 4 | 37% |
| + a claim held a round | 10 of 40 | 6 | 0 | 25% |
| + the last round counts the crowns (points break a tie) | 40 of 40 | 8 | 0 | 27–32% |
| half the crowns (tried) | 39 of 40 | 3 | 20 | 57% |
| two of three at three seats (the Isles; tried) | 40 of 40 | 3 | 27 | 27% |

**Secret Orders**

| map, seats | decided by an order | median length (Standard's) | decided in the last third / the first | claims a war (broken) | lead changes (Standard's) | won from behind (Standard's) | seat wins | won by the order, of those dealt: Wide Realm / Two Regions / Reckoning / Strongholds or Harbours |
|---|---|---|---|---|---|---|---|---|
| Known World, 4 | 17 of 40 | 8 (8) | 9 / 1 | 0.50 (0.13) | 1.8 (1.8) | 35% (27%) | 12 8 7 13 | 16% / 5% / 9% / — |
| The Ring, 4 | 19 of 40 | 10 (10) | 9 / 3 | 0.68 (0.25) | 2.3 (2.2) | 52% (25%) | 8 7 13 12 | 17% / 9% / 15% / 5% |
| Wide World, 4 | 28 of 40 (1 by four-fifths) | 10 (10) | 20 / 3 | 0.90 (0.30) | 1.4 (2.0) | 30% (25%) | 9 9 12 10 | 20% / 17% / 15% / — |
| Thousand Isles, 3 † | 25 of 40 (3 by four-fifths) | 9 (10) | 12 / 7 | 1.25 (0.57) | 1.1 (1.0) | 25% (17%) | 14 12 14 | 8% / 23% / 16% / 42% |
| Known World, 5 † | 17 of 40 | 8 (8) | 13 / 0 | 0.50 (0.15) | 1.7 (2.0) | 30% (27%) | 4 13 7 7 9 | 4% / 10% / 11% / — |
| The Marches, duel † | 21 of 40 (16 by four-fifths) | 6 (6) | 14 / 11 | 1.15 (0.30) | 0.7 (0.9) | 2% (5%) | 15 25 | 15% / 31% / — / 57% |

The orders aren't equal: Two Regions is the hardest on the Known World (six regions of four, all contested),
the Harbours the easiest on the Isles. The AI pulls 2.5× toward a regions order to make up some of it (5% → 17%
on the Wide World). A human dealt Two Regions on the Known World has the hardest of the three there.

How the orders got here (the Known World, 40 wars, `tools/study/v27_orders.gd`, done of dealt):

| version | Wide Realm | Two Regions | Reckoning | the road | decided by an order / by round 3 |
|---|---|---|---|---|---|
| first deal, the AI blind to its order | 25% | 0% | 8% | 0% | 4 of 12 |
| the AI pursuing it | 27% | 10% | 7% | 2% | 19 of 40 / 4 |
| + the claim held a round | 22% | 22% (two named) | 5% | 4% | 22 of 40 / 7 |
| + the Reckoning takes a capital, the road retired | 15% | 7% | 19% | — | |
| + a named region and one of his choosing; final measures | 16–19% | 5–9% | 9–12% | — | 17 of 40 / 1 |

**Standard, rules 23 against rules 24** (the grudges are the only difference in play; the same seeds)

| map, seats, wars | lead changes | won from behind | within 3 points | seat wins under 24 (under 23) |
|---|---|---|---|---|
| Known World, 4, 120 | 1.8 → 1.7 | 27% → 23% | 35 → 29 of 117 | 34 35 18 33 (32 36 22 30) |
| The Ring, 4, 120 | 2.2 → 2.3 | 25% → 25% | 32 of 117 → 37 of 114 | 29 26 37 28 (26 31 32 31) |
| Wide World, 4, 120 | 1.6 → 1.7 | 20% → 25% | 23 of 113 → 18 of 112 | 31 30 33 26 (25 31 31 33) |
| Thousand Isles, 3, 40 † | 1.0 → 1.0 | 17% → 20% | 8 of 31 → 2 of 26 | 16 16 8 (15 12 13) |
| Known World, 5, 40 † | 2.0 → 2.3 | 27% → 32% | 9 → 8 of 40 | 4 16 5 4 11 (4 12 8 4 12) |
| The Marches, duel, 40 † | 0.9 → 0.9 | 5% → 5% | 1 of 4 → 1 of 5 | 20 20 (17 23) |

The grudge's shape, over the Known World and the Ring together (240 wars): rules 23 2.0 lead changes, 26% from
behind, 67 close finishes; a 60% floor 1.95, 24%, 69; the 90% floor (kept) 2.0, 24%, 66; half strength 2.0, 24%, 67.

Do they do what they say? `tools/study/v27_grudges.gd`, 30 wars: of the lands a commander attacked while next
door to the rival he held his hottest grudge against, that rival's share, rules 23 → 24: 52% → 55% (Known
World), 52% → 52% (Wide World); when the grudge is hot (a capital taken, a region broken): 53% → 57%, 55% → 56%.

† run with the grudge's earlier 60% floor; the move to 90% played Standard the same within noise (above).
The four-seat rows are on the final code.

‡ **An open finding: the Ring's Capital war favours blue's seat.** 80 more wars on other seeds: 15 31 17 17. Over all 120, blue won 36% and red 16% (p ≈ 0.02), where Standard's seats on the Ring are even (29 26 37 28). The brains rotate through the seats, so it's the seat, not the commander. I haven't found the cause; until someone has, Capital war on the Ring is the one combination I wouldn't vouch for.

## Files changed or added

- `engine/types.gd`: `MapDef.victory`, `.income_mod`, `.pacts`; `PlayerState.order`, `.claim` (written only
  when set); events `Claimed`, `ClaimBroken`, `OrderChanged`.
- `engine/victory.gd` (new): the Capital war, Secret orders, the claim.
- `engine/story.gd` (new): the story's facts, the feuds.
- `engine/map.gd`: `crown_war`, `crown_of`, `crowns_held`; `is_capital` in a Capital war.
- `engine/income.gd`: the handicap; a Capital war's treasury per crown.
- `engine/setup.gd`: `scenario_world`.
- `engine/resolve.gd`: the crowns' upkeep, the orders' round end, the claim in `_upkeep`.
- `engine/ai.gd`: `aims`, `allies_of`, `staged`, grudges, the crowns, the orders, blocking a claim.
- `engine/autoplay.gd`: deals the orders; keeps the story and hands the grudges in.
- `engine/telemetry.gd`: `how`, `claims`, `broken`.
- `game/view_events.gd`: `Claimed`, `ClaimBroken`, `OrderChanged`; a Capital war's crown outlives its founder.
- `game/core/session.gd`: the scenario seam, `victory`, rules 24, `outcome()`, `orders_of()`, `crowns()`,
  `stories()`, `feuds()`, `brain_of()`, `staged_for()`, the deal of orders.
- `game/core/rules.gd`: the "Way to win" rule, the Capital War and Secret Orders presets.
- `tools/arena.gd`: `victory=`, `vt=` (try other measures), how each war was decided and when, seat wins,
  orders completed by kind, claims.
- `tools/study/v27_golden.gd`, `v27_orders.gd`, `v27_grudges.gd` (new). `tests/test_v27.gd` (new).

## Calls made

1. **New games play rules 24.** A war for domination resolves exactly as under 23 (tested round for round).
2. **One rule ends both new ways: the claim, held a round.** Without it the first Capital war arenas ended by
   round 3 one war in ten and Secret orders seven in forty; with it, wins land late and about a third of all
   claims are broken. It's also the big moment: everyone is told, and in Secret orders the order is revealed.
3. **A Capital war's last round counts the crowns**, points breaking a tie (see above).
4. **The Reckoning is "take his capital and hold it"**, not "take his last land": eliminations are rare in an
   eight-round war (done 7% of the time); the order follows the court when another takes the capital.
5. **Two Regions is "a named region and one more of your choosing".** Two named regions were done 0–7% of
   the time; any two of your choosing finished by round 3 on the Wide World. Still the hardest order on the
   Known World (about 7%): its six regions of four are all contested. Said plainly in the order's words.
6. **The road isn't dealt**, only fixed by a posting.
7. **Revenge only on a rival level with him or higher, and only on the one who hurt him most.** Every shape
   tried (a 60% floor, a 90% floor, half strength) played Standard within noise of rules 23 over 240 wars; this
   one reads as a rule and never bullies. The lean is modest by design: the commanders already went after
   whoever had hurt them about half the time; with a hot grudge it's 57% (Known World), 56% (Wide World).
8. **Feuds are directed**, between living commanders; **a walk-in is the tallies' walk-in**; **`own` lists
   every land**; **the handicap stops at 1**.
9. **Pacts are built** (cheap): AI seats only.
10. **A random deal deals the orders before capitals are named**, so a Reckoning there is chosen without
    knowing where the capital will stand. Standard claims the lands in turn, where the first claim is the
    capital, so the order knows.

## Needed from others

- **Director:** `tools/shots/v18.gd:37,40` check the setup's preset picker by index (`selected == 3` for
  Custom, `== 2` for Classic); with the two new presets Custom is 5 and Classic 4. Suggest
  `== Rules.PRESET_ORDER.size()` and `== Rules.PRESET_ORDER.find("classic")`.
- **Shell lane:** the Customize card gains a "Way to win" row (first in `Rules.RULES`): check it fits 1440×900
  and Large text. The preset picker shows five presets. The How to Play words are below.
- **War lane:** the claim is the moment to show: `crowns()["claim"]` or the `Claimed` event; in Secret orders
  the claimant's order may be shown to everyone once claimed. `orders_of()` has `title` for the card.
- **Record lane:** `game_over.gd:54` calls every early win "by holding 80% of the world". A Capital war and an
  order end early too (`session.early` is true): the ending should read `session.outcome()["how"]`
  (`"capitals"`: "by holding the crowns" / "with the most crowns", `detail.count`; `"orders"`: "by completing
  his orders", `detail.order.title`).
- **Voices lane:** lines worth having: a claim made ("Three crowns. Hold them one more round."), a claim
  broken, an order revealed, the Reckoning done. The `claim` and `claim_broken` story facts carry who.

## What to poke at

- A Capital war where you take a crown and must hold it a round: does the warning read? Do the AIs come for it?
- Secret orders: your order at deployment; the reveal when someone claims; a Reckoning whose rival's court
  flees; a Reckoning whose rival someone else puts out.
- Hask with a grudge: take his capital and watch where his next attacks go.
- **The Ring's Capital war and blue's seat** (‡ above): worth a look before the Ring is offered for it.
- A posting whose `start` leaves a seat with no land: out at the end of round 1 (the tour shouldn't draw one).

## Words for the CHANGELOG (the director's to place)

### The rules: three ways to win, a posting's seam, rivals who hold grudges (rules 24)

A Standard war resolves exactly as it did: under rules 24 a war for points gives the same world, round for
round, as under 23 (three wars recorded before any of v2.7, replayed both ways), and every save replays by its
own rules. What rules 24 adds is chosen at the table or by a posting.

- **Capital War** (the "Way to win" rule; preset "Capital War — hold the crowns"). The capitals stand where
  they were founded and never flee: take one and it's yours, its walls, its treasury (2 recruits a round for
  every crown you hold) and its crown. Hold more than half the crowns (three at a table of three to five, both
  in a duel) as a round ends and you've made a claim: everyone is told, and they have one round to take a
  crown back. Still holding them as the next round ends, the war is yours. If no claim stands by the last
  round, the most crowns win it, and points break a tie, so every Capital war is decided by its crowns.
- **Secret Orders** (preset "Secret Orders — a mission each"). Before the first man is placed, every
  commander is dealt a sealed order: The Wide Realm (hold a fair share of the map and a quarter more), Two
  Regions (a named region and one more of your choosing), The Reckoning (take a named rival's capital and
  hold it; the order follows his court if another takes it), The Strongholds or The Harbours on the maps
  that have them. Only you see yours. Complete it as a round ends and it's a claim, and the claim reveals it;
  hold it through the next round and the war is yours. No order is nearly done at the deal.
- **The claim.** One rule ends both: reaching the goal is a claim, held a round. Without it, the first arenas
  ended Capital wars by round 3 one war in ten, and seven wars of Secret orders in forty by round 3.
- **Rivals who hold grudges.** The war keeps its story round by round (who took what from whom, a walk-in, a
  capital fallen, a region won, the lead changing, a battle against the odds, a claim made or broken), and
  from it the feuds: who has hurt whom, and how much it still smarts (a capital taken weighs most, and a hurt
  cools by a fifth a round). A commander leans toward the one who has hurt him most, by his temper (Hask
  most, Varek least), and only against a rival who stands as high as he does: revenge, not piling on the weak.
  The voices speak from the same feuds, so what a rival says is what he does.
- **The posting's seam** (for the Marshal's Road and the tutorial): a fixed start that opens on round 1's
  reinforcements, a handicap of recruits either way, a length, fixed orders, a coalition of AI seats, and an AI
  seat's staged rounds. A posting saves, continues and replays like any war.

Evidence: `tests/test_v27.gd` (90 checks, among them three wars recorded before v2.7 replayed under both rules, six whole wars of the new modes replayed round by round, and a posting saved halfway), and the arena (docs/v27/rules.md has every table):

- **Standard, rules 23 → 24** (120 wars each, the same seeds): lead changes 1.8 → 1.7 (Known World), 2.2 → 2.3
  (the Ring), 1.6 → 1.7 (Wide World); wins from behind 27% → 23%, 25% → 25%, 20% → 25%. Within noise.
- **Capital War** (40 wars each, four seats): every war decided by its crowns, 36–37 of 40 in the last third
  of the war (Standard: 3 in 120 other than on points); median length the same as Standard's; a claim made
  0.3–0.5 times a war, a third of them broken.
- **Secret Orders**: 17–28 wars in 40 decided by an order, mostly in the last third; median length at or under
  Standard's; wins from behind 30–52%.

## Words for How to Play (the shell lane's)

**Three ways to win.** Choose it on the setup screen (Rules).

**Points** (Standard). When the last round ends, the most points win: a point for every land, and a region's
bonus for every region you hold whole. Take four-fifths of the map, or be the last one standing, and it ends
at once.

**Capital War.** In a Capital war the capitals never move. Take a rival's and it's yours: its walls, its two
recruits a round, its crown. Hold more than half the crowns as a round ends and you've made your claim:
everyone is told, and they have one round to take a crown back. Still holding them as the next round ends?
The war is yours. If nobody's claim stands by the last round, the most crowns win it, and points break a tie.

**Secret Orders.** Before the first man is placed, every commander is dealt a sealed order: hold so many
lands; hold a named region and one more of your choosing; take a rival's capital and hold it; or hold the
strongholds. Only you see yours. Complete it as a round ends and you've made your claim: your order is shown
to the table, and they have one round to break it. Still complete as the next round ends? The war is yours.
If two claims stand at once, the higher score takes it. If nobody's does by the last round, points decide.
