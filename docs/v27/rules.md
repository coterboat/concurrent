# v2.7, the rules lane: handoff

Branch `claude/v27-rules-2057ae`, worktree `.claude/worktrees/ecstatic-fermi-212474`. **Nothing committed here:** the director carries these files into `v27` and commits there. The files, by explicit
path (the six base files are the director's and stay out): engine/ai.gd, autoplay.gd, income.gd, map.gd, resolve.gd,
setup.gd, telemetry.gd, types.gd, story.gd (new), victory.gd (new); game/core/rules.gd, session.gd; game/view_events.gd;
tools/arena.gd; tools/study/v27_golden.gd, v27_grudges.gd, v27_orders.gd (new); tests/test_v27.gd (new); docs/v27/rules.md.
Test file for the director to register in `tests/runner.gd`: **`tests/test_v27.gd`** (already registered in `v27`).

Status: **done: M1, M2, M3 and M4.** Rules 24. **A Standard war plays exactly as v2.6's did**, the commanders'
claims and plans included: a Standard arena run under rules 24 gives rules 23's fingerprint on the Known World
(`9f7f539724eb`), the Ring (`7a585ff7e655`) and the Wide World (`bdb0ae44b118`), 120 wars each. The rivals' grudges
and the draft's variety are the two new ways to win's only (the director's call, 26 Nov: "Has rules 24 cost
Standard its closeness?" below). `check.sh` green, `tests/test_v27.gd` 109 of 109, every arena run clean of
`VIOLATION`.

## The two new ways to win (rules 24; `engine/victory.gd`)

Both end the same way: a **claim**. The commander who reaches the goal as a round ends has made his claim,
and the table is told (`Claimed` event). If it still stands as the next round ends, or as the last round ends,
the war is his. Everyone else gets that one round to break it (`ClaimBroken`). Four-fifths of the map and the
last one standing still end any war at once, and they come first: the crowns and the orders are counted only
when nobody holds four-fifths of the map (corrected 26 Nov after the outside review, RV-008: they were counted
first, and a crown count or a claim could take the war from a commander holding the map).

**Capital War** (`victory: "capitals"`, preset "Capital War — hold the crowns")
- The capitals (the crowns) stay where they were founded. A taken capital doesn't flee: the captor holds it,
  with its walls (the fortress line, one deeper dug in) and its treasury (2 recruits a round **per crown held**).
  Taking a crown from its founder plunders half his cards, as ever; every capture raises the captor's 3-man levy.
- The claim: **more than half the crowns, and never fewer than three** (both in a duel, three at three to five seats).
- **The last round: the most crowns wins** if no claim stood; points break a tie among those with the most.
  So a Capital war is decided by its crowns, unless someone takes four-fifths of the map first (2 or 3 wars in 120
  on today's engine). (Changed from the starting point, where the last round fell
  back on points: then three wars in four ended on points, a Standard war with crowns on. Evidence below.)
- A Capital war always has capitals, whatever the Capitals row says. With the lands claimed in turn, they're named
  at deployment, sealed and all at once (the first claim is no capital), so nobody places his crown knowing
  where the others stand.

**Secret Orders** (`victory: "orders"`, preset "Secret Orders — a mission each")
- Once the lands are settled (after the claiming, or the deal, or a posting's start) and before a man is
  placed, every commander is dealt a sealed order by lot from the seed, the kinds dealt least so far first:
  - **The Wide Realm**: hold N lands (what he starts with and a quarter of the map more).
  - **Two Regions**: hold all of a named region, and all of one more region of his choosing.
  - **The Reckoning** (3+ seats): take a named rival's capital and hold it as a round ends. The rival is the
    one whose capital lies nearest, never next door. Only the commander who himself takes the capital has done
    it (with capitals off: who alone takes the last of the rival's lands). If another takes it and the rival
    stands, the court flees and the order goes after it. If the rival falls and it isn't his (another took the
    capital, or the rival fell to several at once with no capital to take), new orders: a Wide Realm from the
    board as it is. (Corrected 26 Nov after the outside review, RV-007: it used to credit everyone who took a
    land of the rival's in the round he fell, and record the capital as taken by whoever held the order.)
  - **The Strongholds** (the Ring, the Marches): hold two-thirds of the fortresses and passes.
    **The Harbours** (the Thousand Isles): hold 60% of the ports.
  - (**The Road**, hold two named lands joined by your own, is a posting's order only: dealt, the commanders
    couldn't keep one: 1 done in 40.)
- **No order is nearly done at the deal**: three lands to take at least, a Reckoning's capital never next door.
- Completing it is a claim, and **the claim reveals the order** (the event carries it). The rivals then go for
  the lands that break it. Two claims due together: the higher score takes the war.
- **The last round:** a claim that has stood its round wins before anything else. With none standing, an order
  completed in the last round wins (as a crown count made then does), ties by score. Nobody's order done: points
  decide. (RV-008: an order first completed in the last round used to beat a claim that had stood its round, on
  score.)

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
  this round (his hottest feud, if that rival stands level with him or higher); `{}` if none, and **always `{}` in a
  war for points**, where nobody's plans lean on a grudge. For the voices.
- **`session.rivals_lean()`** (new): true when a war's rivals plan by their grudges (a Capital war or Secret orders
  under rules 24); false in a war for points and every older war. **For the voices lane:** `banter.gd:284`'s
  `leans()` should be `s.has_method("rivals_lean") and s.rivals_lean()`. In a war for points banter then takes its
  own older path: a grudge is spoken when he marches on that rival, and the words stay true.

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
- **Grudges** (a Capital war and Secret orders only; in a war for points the commanders plan as v2.6's did): he
  leans toward the one rival who has hurt him most (his hottest feud). That rival's lands are
  worth more by his temper × the heat (full at 3: a capital taken), and the general's look-ahead counts the harm
  done to him. Tempers: Varek 0.25, Quill 0.3, Imre and the plain general 0.4, the veteran 0.5, the recruit 0.6,
  Ysolde and Oren 0.8, Hask 1.0 (at full heat his rival's lands are worth twice as much). **Within reason:**
  only against a rival who stands level with him or higher (full at 120% of his score, nothing under 90%):
  revenge, never piling on the weak. `session.grudge_of(pid)` names the rival he is acting on (`{"on", "heat",
  "lean"}`, or `{}`): **the voices should speak of that one**, so what he says is what he does.
- **Pacts**: a pact's members never march on one another and don't fear one another while its enemy stands.
- **The draft** (lands claimed in turn): it weighs a claim as v2.6 did. In a Capital war or Secret orders it takes
  any claim within half its best's worth, by lot, so that no place in the draft's order loses (below); in a war for
  points it takes its very best, as v2.6's did (`Ai.leans`). **The advisor's pick for a human, in every way to win**,
  never varies, and for his first claim (his capital) weighs every border (`cap_advisor` 1.4): a capital he can hold.
- It never peeks: an order is seen only when its claim reveals it; the crowns are public.

## Evidence

### Tests

`tests/test_v27.gd` under `tools/test_one.gd`: **109 passed, 0 failed**, no `SCRIPT ERROR` (about 2 minutes); `./scripts/check.sh` green.
Among them: three rules-23 wars recorded on 36549ea before any v2.7 change end on their old worlds
(`13f4e8f0`, `77fe6b2e`, `b911896e`), and resolved under rules 24 for domination give the same hash every
round; six whole wars of the new modes (Known World, the Ring, the Wide World, the Isles, the Marches) replay
round by round to their hashes, conserved, the report agreeing; a posting saved after 3 rounds replays and
ends as the uninterrupted war did; a claim made, held, broken; the last round's count; the deal (126 orders on
six maps, none nearly done); a revealed order; the Reckoning's cases (one taker, two at once, capitals on and off); the grudge's lean and its reason;
the pact; the draft's capital (the advisor's and the AI's) and the AI's claims by lot.

### Arena (`seats=general,veteran,recruit,hask deal=draft levee=3`, the same seeds)

Which code: the four-seat rows are **today's engine** (26 Nov, after the three victory fixes of the outside review,
RV-007 and RV-008), re-run for the changelog. Today's fixes moved no winner in any row that could be compared war
for war (the Known World's two rows and Secret orders on the Ring and the Wide World give the same fingerprints as
before them); they relabel a few wars from the crowns or an order to four-fifths of the map (2, 0, 1; 0, 1, 1).
The rows that moved more than that did so on the draft change before them (no capital term for the AI, a Capital
war's capitals named at deployment), which the changelog's first table predates. The † rows weren't re-run.

The design targets: median length at or under Standard's; seat wins within noise of each other; more wars
decided late than Standard. Standard decides 3 to 7 wars in 120 other than on points, all in the last round or so.

**Capital War** (40 wars each)

| map, seats | decided by the crowns | median length (Standard's) | decided in the last third / the first | claims a war (broken) | lead changes (Standard's) | won from behind (Standard's) | seat wins | wins by place in the draft |
|---|---|---|---|---|---|---|---|---|
| Known World, 4 | 38 of 40 (2 by four-fifths) | 8 (8) | 36 / 0 | 0.38 (0.07) | 1.9 (1.8) | 37% (27%) | 9 9 11 11 | 4 16 10 10 |
| The Ring, 4 | 40 of 40 | 10 (10) | 39 / 0 | 0.17 (0.07) | 2.4 (2.2) | 27% (25%) | 9 9 14 8 | 10 9 8 13 |
| Wide World, 4 | 39 of 40 (1 by four-fifths) | 10 (10) | 35 / 0 | 0.47 (0.03) | 2.2 (1.6) | 30% (20%) | 8 11 10 11 | 12 7 10 11 |
| Thousand Isles, 3 † | 36 of 40 (4 by four-fifths) | 10 (10) | 31 / 0 | 0.53 (0.17) | 1.3 (1.0) | 37% (17%) | 19 13 8 | |
| Known World, 5 † | 40 of 40 | 8 (8) | 32 / 3 | 0.47 (0.03) | 1.9 (2.0) | 52% (27%) | 8 9 7 6 10 | |
| The Marches, duel † | 33 of 40 (7 by four-fifths) | 5 (6) | 8 / 17 | 1.58 (0.68) | 0.8 (0.9) | 22% (5%) | 15 25 | |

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

**Secret Orders** (40 wars each)

| map, seats | decided by an order | median length (Standard's) | decided in the last third / the first | claims a war (broken) | lead changes (Standard's) | won from behind (Standard's) | seat wins | wins by place in the draft | won by the order, of those dealt: Wide Realm / Two Regions / Reckoning / Strongholds or Harbours |
|---|---|---|---|---|---|---|---|---|---|
| Known World, 4 | 25 of 40 | 8 (8) | 18 / 1 | 0.90 (0.30) | 1.9 (1.8) | 27% (27%) | 9 9 11 11 | 7 10 14 9 | 25% / 9% / 11% / — |
| The Ring, 4 | 20 of 40 (1 by four-fifths) | 10 (10) | 12 / 4 | 0.78 (0.33) | 2.0 (2.2) | 52% (25%) | 6 9 15 10 | 8 5 9 18 | 11% / 9% / 22% / 5% |
| Wide World, 4 | 27 of 40 (1 by four-fifths) | 8 (10) | 12 / 7 | 0.88 (0.17) | 1.2 (1.6) | 15% (20%) | 4 12 12 12 | 11 5 10 14 | 21% / 16% / 11% / — |
| Thousand Isles, 3 † | 25 of 40 (3 by four-fifths) | 9 (10) | 12 / 7 | 1.25 (0.57) | 1.1 (1.0) | 25% (17%) | 14 12 14 | | 8% / 23% / 16% / 42% |
| Known World, 5 † | 17 of 40 | 8 (8) | 13 / 0 | 0.50 (0.15) | 1.7 (2.0) | 30% (27%) | 4 13 7 7 9 | | 4% / 10% / 11% / — |
| The Marches, duel † | 21 of 40 (16 by four-fifths) | 6 (6) | 14 / 11 | 1.15 (0.30) | 0.7 (0.9) | 2% (5%) | 15 25 | | 15% / 31% / — / 57% |

The orders aren't equal: Two Regions is the hardest on the Known World (six regions of four, all contested),
the Harbours the easiest on the Isles. The AI pulls 2.5× toward a regions order to make up some of it.

How the orders got here (the Known World, 40 wars, `tools/study/v27_orders.gd`, done of dealt):

| version | Wide Realm | Two Regions | Reckoning | the road | decided by an order / by round 3 |
|---|---|---|---|---|---|
| first deal, the AI blind to its order | 25% | 0% | 8% | 0% | 4 of 12 |
| the AI pursuing it | 27% | 10% | 7% | 2% | 19 of 40 / 4 |
| + the claim held a round | 22% | 22% (two named) | 5% | 4% | 22 of 40 / 7 |
| + the Reckoning takes a capital, the road retired | 15% | 7% | 19% | — | |
| + a named region and one of his choosing; final measures | 16–19% | 5–9% | 9–12% | — | 17 of 40 / 1 |

‡ **Seats: closed.** On today's engine, 120 Capital wars on the Ring give seats 29 24 34 33 (even; it read blue
36%, red 16% before the draft change), and on the Known World 35 28 24 33. With four equal veterans red wins
34, 35 and 28 of 120 on the three maps. The 2-of-40 and 4-of-40 seats were small samples. One 40-war table still
shows a low seat (Secret orders on the Wide World, red 4 of 40); it's the size of the sample's noise, untested
further.

**120 wars a mode, on the final code** (the director's questions of 25 Nov):

| mode, map | general | Hask | veteran | recruit | seat wins | wins by place in the draft |
|---|---|---|---|---|---|---|
| Capital war, Known World | 35 | 35 | 31 | 19 | 21 35 37 27 | 31 32 22 35 |
| Capital war, the Ring | 36 | 31 | 36 | 17 | 23 34 28 35 | 21 29 24 **46** |
| Secret orders, Known World | 45 | 33 | 25 | 17 | 25 32 35 28 | 37 28 19 36 |
| Standard, Known World | 42 | 30 | 27 | 21 | 35 30 28 27 | 35 31 17 37 |

- **The hard commander wins a Capital war more than the easy one**: nearly two to one over the recruit on both
  maps. His lead is narrower than in Standard or Secret orders (he ties Hask on the Known World), but the ladder
  is the right way up. The earlier 40-war run that had the recruit on top was before the draft fix: noise and
  the old draft together. Nothing to fix.
- **The Ring's blue seat**: gone with the draft fix (seats 23 34 28 35, p ≈ 0.4; it was blue 36%, red 16%).
- **But the Ring's Capital war favours the draft's last chooser**: 46 of 120 (38%, p < 0.01). On the Known
  World its chairs are even. That's the pairing to watch (see below).

**In both new modes the last chooser of the draft wins more**: 91 of the six four-seat tables' 240 wars (38%,
a quarter would be even; in Standard 29%). Choosing last, he places his capital knowing where everyone else's
stands, and a capital matters more in these modes (it's a crown; a Reckoning goes for the nearest). An open
finding too; the draft's chairs below are otherwise even.

**Standard, rules 23 against rules 24** (the grudges and the draft fix are the only differences in play; 120 wars, the same seeds)

| map, seats | lead changes | won from behind | within 3 points | seat wins under 24 (under 23) | wins by place in the draft under 24 |
|---|---|---|---|---|---|
| Known World, 4 | 1.8 → 1.6 | 27% → 20% | 35 → 22 of 113–117 | 35 30 28 27 (32 36 22 30) | 35 31 17 37 |
| The Ring, 4 | 2.2 → 2.1 | 25% → 26% | 32 → 35 of 117 | 26 25 28 41 (26 31 32 31) | 25 32 28 35 |
| Wide World, 4 | 1.6 → 1.8 | 20% → 18% | 23 of 113 → 22 of 114 | 39 31 23 27 (25 31 31 33) | 24 30 32 34 |

The Known World's closeness is the one real cost (22 close finishes against 35). Before the draft fix, with the
grudges alone, it was 29 against 35, and the Ring and the Wide World were even. The draft fix adds a little to
it: an AI now sometimes claims its second-best land, so some wars start lopsided. See the draft's chairs below
for what that buys; `draft_var` is the dial.

The grudge's shape, over the Known World and the Ring together (240 wars, before the draft fix): rules 23 2.0
lead changes, 26% from behind, 67 close finishes; a 60% floor 1.95, 24%, 69; the 90% floor (kept) 2.0, 24%, 66;
half strength 2.0, 24%, 67.

Do they do what they say? `tools/study/v27_grudges.gd`, 30 wars: of the lands a commander attacked while next
door to the rival he held his hottest grudge against, that rival's share, rules 23 → 24: 52% → 55% (Known
World), 52% → 52% (Wide World); when the grudge is hot (a capital taken, a region broken): 53% → 57%, 55% → 56%.

† run before the grudge's 90% floor and the draft fix.

### The draft's chairs (the director's finding of 25 Nov; the AI and the advisor, rules 24)

The finding: the AI's first claim, its capital, walked into the middle of the map, and the first chooser lost for
it; and the advisor's PICK for a human comes from the same place. Reproduced, three seats, AI in every chair
(general, veteran, Hask rotating), 100 wars each, the same seeds. Wins by place in the draft's order:

| the draft | The Ring | Known World | Wide World |
|---|---|---|---|
| as it was | **2** 52 46 | 31 34 35 | 38 58 **4** |
| a capital weighs its borders (1.4) | 42 35 23 | 63 15 22 | 10 **4** 86 |
| ... at 0.9 | **4** 57 39 | 43 50 **7** | 30 27 43 |
| ... at 0.5 | **3** 56 41 | 32 46 22 | 30 59 11 |
| a snake order (an instrument), no capital term | **1** 47 52 | 16 30 54 | 49 50 **1** |
| a snake order, 0.9 | **4** 47 49 | 37 55 **8** | 21 26 53 |
| near-best by lot (0.3), no capital term | 12 50 38 | 39 34 27 | 47 31 22 |
| near-best by lot (0.3), 0.5 | 17 42 41 | 35 42 23 | 43 31 26 |
| near-best by lot (0.5), 0.5 | 28 35 37 | 29 39 32 | 42 24 34 |
| near-best by lot (0.5), 0.7 | 29 37 34 | 30 35 35 | 29 32 39 |
| **near-best by lot (0.5), no capital term (shipped: see the sweep below)** | **34 26 40** | **30 35 35** | **32 38 30** |

**The capital was not the cause.** Weighing its borders only moved the loss from one chair to another, and so did a
snake order: on each map, with every commander choosing his very best claim, one place in the order kept losing.
**What cures it is variety:** an AI commander takes any claim within half its best's worth, by lot (`Ai._varied`,
`draft_var` 0.5). Every chair is then within noise of a third on all three maps. (The capital term, `cap_border`,
is off for the AI: the sweep below shows it cost more than it gave once variety was on.) Why it works I can't show: I first took it for the AI drafting the same board every war,
but its first claim already varied (7 different capitals in 20 wars under rules 23), so the mechanism is in the
claims that follow, unproven. The tables are the evidence.

**The advisor** (a human's PICK, `session.draft_pick_for`) never varies: it always gives the best, and its capital
weighs its borders harder (`cap_advisor` 1.4), so it's always one of the map's quietest lands (within one border
of the fewest, tested on three maps: 2.0 borders on average where it was 4.7). The commanders' own capitals
have fewer borders too (3.3 against 3.8). The variety's cost is in the Standard table above (the Known World's
close finishes).

Old wars replay as they were: claims are saved, and under rules 23 the pick is unchanged (tested).

### The draft, the sweep (the director's 90 minutes, 25–26 Nov): what I'd ship

**(Superseded for a war for points by call 13: there the commanders draft as v2.6 did. The rest stands.)**

**Recommendation: ship it as set now.** The commanders claim lands as v2.6 did, but by lot among their
near-best (`draft_var` 0.5, `cap_border` 0: no capital term for the AI). The advisor's pick for a human
weighs a capital's borders (`cap_advisor` 1.4). A Capital war names its capitals at deployment (`cap_deploy` 1).
**The price** (120 wars, during the sweep): the Known World's Standard close finishes, 29 → 24 of about 115.
At 360 wars (below), rules 24 as a whole costs 28% → 22% against v2.6; the variety and the grudges each account
for about all of it alone. **What it buys**: no chair at three seats below 26 of
100 (it was 2 on the Ring and 4 on the Wide World). If the director would rather keep the Known World's
closeness, the other honest choice is v2.6's draft (`draft_var` 0), with the chairs written up as a known fault
of all-AI wars. The deployment capital and the advisor stand either way.

**(1) The sweep.** Same seeds; three seats 100 wars, the Known World's four-seat Standard 120 wars. "v2.6's
scoring" is the claim exactly as v2.6 weighed it. (My first "no capital term" runs weren't that: a zero weight
still swapped out the old neighbour scoring. Fixed: a zero weight is now v2.6's claim, tested.)

| the commanders' draft | the Ring | Known World | Wide World | Known close finishes | Known four-seat chairs |
|---|---|---|---|---|---|
| v2.6's draft, rules 23 (v2.6 itself) | — | — | — | 35 of 117 | 33 29 26 32 |
| v2.6's draft, rules 24 (grudges) | **2** 52 46 | 31 34 35 | 38 58 **4** | 29 of 117 | 33 38 24 25 |
| capital term 0.7, variety 0.15 | 14 37 49 | 48 35 17 | 34 41 25 | 21 of 116 | 48 43 16 13 |
| capital term 0.7, variety 0.25 | 21 44 35 | 35 41 24 | 34 31 35 | 29 of 112 | 39 46 19 16 |
| capital term 0.7, variety 0.35 | 21 31 48 | 48 36 16 | 32 32 36 | 31 of 116 | 43 31 32 14 |
| capital term 0.7, variety 0.5 | 29 37 34 | 30 35 35 | 29 32 39 | 22 of 113 | 35 31 17 37 |
| v2.6's scoring, variety 0.25 | **11** 41 48 | 31 37 32 | 37 37 26 | 19 of 113 | 35 33 27 25 |
| v2.6's scoring, variety 0.375 | 21 41 38 | 37 31 32 | 22 35 43 | 21 of 117 | 29 30 22 39 |
| **v2.6's scoring, variety 0.5 (shipped)** | **34 26 40** | **30 35 35** | **32 38 30** | **24 of 114** | **29 40 23 28** |

No setting both keeps every chair above 25 and costs the Known World nothing. The capital term never helped
once variety was on: at the same variety it left the Known World's late choosers losing at four seats (16–17 of
120) and cost as much closeness. v2.6's scoring with variety 0.5 is the smallest variety that keeps every
three-seat chair above 25; 0.25 and 0.375 left the Ring's first chooser at 11 and 21. Close finishes vary by
about ±5 between runs of this size, so the steps between 19, 21 and 24 are within noise; the drop from 29 is
about one deviation.

**(2) The last chooser in the new modes** (four seats, 100 wars, with variety):

| change | the Ring, Capital war | the Known World |
|---|---|---|
| as it was (120 wars) | 21 29 24 **46** | Capital war 31 32 22 35 |
| a snake order (an instrument) | 16 23 **38** 23 | Secret orders 35 22 20 23 |
| **the capital named at deployment (shipped)** | **19 26 25 30** | **Capital war 23 29 25 23** |

A snake order only moves the advantage (to the Ring's third chooser). Naming the capitals at deployment, sealed
and at once, takes away what the last chooser knew: every chair within noise. It's the game's own way (a dealt
war already does it). A human chooses his on the deployment screen, as after a random deal; an AI takes its deepest,
best-held land (`Capitals.auto_pick`). In Secret orders the last chooser wasn't the problem (37 28 19 36 over 120
wars), so it stays as it was there.

**(3) Red, Dad's seat, in a Capital war: noise.** Four equal veterans, 120 wars each (seat wins, then wins by
place in the draft): the Known World 34 26 22 38 (25 26 42 27); the Ring 35 22 34 29 (28 26 27 39); the Wide
World 28 22 35 35 (27 22 37 34). Red is never low with equal brains; the 2-of-40 was a small sample with the
brains rotating through the seats.

**(4) The difficulty ladder in a Capital war**: answered above (120 wars a mode): the general wins nearly twice as
often as the recruit; the ladder is the right way up in every mode.

### Has rules 24 cost Standard its closeness? (the director's question, 26 Nov: 360 wars)

The Known World, four seats, three blocks of 120 wars on the same seeds (1000, 1120, 1240):

| | close finishes (within 3 points) | mean margin | lead changes | won from behind | wins: general / Hask / veteran / recruit |
|---|---|---|---|---|---|
| rules 23 (v2.6) | 98 of 350 (28.0%) | 8.8 | 1.67 | 22.0% | 99 / 105 / 105 / 51 |
| **rules 24, shipped** | **76 of 348 (21.8%)** | **9.4** | **1.70** | **19.3%** | 96 / 99 / 106 / 59 |
| rules 24, grudges off (`g_k` 0) | 72 of 342 (21.1%) | 9.7 | 1.67 | 19.0% | 104 / 100 / 105 / 51 |
| rules 24, the draft's variety off (`draft_var` 0) | 79 of 351 (22.5%) | 8.9 | 1.63 | 22.3% | 103 / 102 / 104 / 51 |
| rules 24, both off | v2.6's play exactly: the same fingerprint (`9f7f539724eb`) war for war | | | | |
| rules 24, both at half (one block of 120) | 17 of 114 (15%) | 9.8 | 1.6 | 13% | |

**The fall holds** at 360 wars: close finishes 28.0% → 21.8% (about two standard errors), the margin a point
wider, wins from behind 22% → 19%; lead changes are unchanged. **Neither dial gives it back on its own**: with
either one left on, closeness stays near 21–22%. Only both off restore it, and both off is v2.6's commanders
exactly. Turning the variety off alone does restore the margin and the wins from behind (22.3%); turning the
grudges off alone restores nothing. So there's no cheap dial: v2.6's play was a tuned whole on this measure,
and either change disturbs it about as much as both together. The choice is the director's: keep both (the
grudges the voices speak from, and chairs no AI can lose by), or v2.6's commanders. The ladder by brain is the
right way up in every row.

**The director's call (26 Nov): "both off" for a war for points.** In a Standard war the commanders draft and plan
exactly as under rules 23 (`Ai.leans`: the grudge's lean and the draft's variety only in the two new ways to win).
Verified: the Standard arena's fingerprints under rules 24 match rules 23's on three maps (status, at the top).

## Files changed or added

- `engine/types.gd`: `MapDef.victory`, `.income_mod`, `.pacts`; `PlayerState.order`, `.claim` (written only
  when set); events `Claimed`, `ClaimBroken`, `OrderChanged`.
- `engine/victory.gd` (new): the Capital war, Secret orders, the claim.
- `engine/story.gd` (new): the story's facts, the feuds.
- `engine/map.gd`: `crown_war`, `crown_of`, `crowns_held`; `is_capital` in a Capital war.
- `engine/income.gd`: the handicap; a Capital war's treasury per crown.
- `engine/setup.gd`: `scenario_world`; `snake` (a tuning instrument the arena sets, the game never does).
- `engine/resolve.gd`: the crowns' upkeep, the orders' round end, the claim in `_upkeep`.
- `engine/ai.gd`: `aims`, `allies_of`, `staged`, grudges, the crowns, the orders, blocking a claim; the draft's
  capital (`_capital_claim`, `_capital_fit`, `_capital_weight`) and claims by lot (`_varied`).
- `engine/autoplay.gd`: deals the orders; keeps the story and hands the grudges in.
- `engine/telemetry.gd`: `how`, `claims`, `broken`.
- `game/view_events.gd`: `Claimed`, `ClaimBroken`, `OrderChanged`; a Capital war's crown outlives its founder.
- `game/core/session.gd`: the scenario seam, `victory`, rules 24, `outcome()`, `orders_of()`, `crowns()`,
  `stories()`, `feuds()`, `brain_of()`, `staged_for()`, the deal of orders.
- `game/core/rules.gd`: the "Way to win" rule, the Capital War and Secret Orders presets.
- `tools/arena.gd`: `victory=`, `vt=` (try other measures), how each war was decided and when, seat wins,
  orders completed by kind, claims, wins by place in the draft (`chairs`), `snake=1`.
- `tools/study/v27_golden.gd`, `v27_orders.gd`, `v27_grudges.gd` (new). `tests/test_v27.gd` (new).

## Calls made

1. **New games play rules 24.** A war for domination resolves exactly as under 23 (tested round for round).
2. **One rule ends both new ways: the claim, held a round.** Without it the first Capital war arenas ended by
   round 3 one war in ten and Secret orders seven in forty; with it, wins land late and about a third of all
   claims are broken. It's also the big moment: everyone is told, and in Secret orders the order is revealed.
3. **A Capital war's last round counts the crowns**, points breaking a tie (see above).
4. **The Reckoning is "take his capital and hold it"**, not "take his last land": eliminations are rare in an
   eight-round war (done 7% of the time); the order follows the court when another takes the capital. It is
   done only by the one who takes the capital himself; a rival who falls to another, or to several at once,
   turns it to new orders (RV-007).
5. **Two Regions is "a named region and one more of your choosing".** Two named regions were done 0–7% of
   the time; any two of your choosing finished by round 3 on the Wide World. Still the hardest order on the
   Known World (about 7%): its six regions of four are all contested. Said plainly in the order's words.
6. **The road isn't dealt**, only fixed by a posting.
7. **Revenge only on a rival level with him or higher, and only on the one who hurt him most** (and in the new
   ways to win only: call 13). Every shape
   tried (a 60% floor, a 90% floor, half strength) played Standard within noise of rules 23 over 240 wars; this
   one reads as a rule and never bullies. The lean is modest by design: the commanders already went after
   whoever had hurt them about half the time; with a hot grudge it's 57% (Known World), 56% (Wide World).
8. **Feuds are directed**, between living commanders; **a walk-in is the tallies' walk-in**; **`own` lists
   every land**; **the handicap stops at 1**.
9. **Pacts are built** (cheap): AI seats only.
10. **A random deal deals the orders before capitals are named**, so a Reckoning there is chosen without
    knowing where the capital will stand. Standard claims the lands in turn, where the first claim is the
    capital, so the order knows.
11. **The draft: variety, not a formula.** No weight on a capital's borders, and not a snake order, evened the
    draft's chairs; an AI taking its claims by lot among its near-best did (worst three-seat chair 2 in 100 →
    26), on v2.6's own way of weighing a claim. Over 360 wars, rules 24 costs the Known World's Standard 28%
    → 22% close finishes; the variety alone or the grudges alone each cost about that much (above). `draft_var` 0
    is v2.6's draft. The advisor never varies, and gives a capital with few borders. (Kept for the new ways to win
    only: call 13.)
12. **A Capital war names its capitals at deployment** when the lands are claimed in turn (`cap_deploy`): the
    last to claim no longer places his crown knowing where every other one stands (38% of the Ring's four-seat
    Capital wars → 30%).
13. **In a war for points the commanders plan and draft exactly as v2.6's did** (the director's call, 26 Nov). Over
    360 wars on the Known World, rules 24 as first shipped took Standard's close finishes from 28.0% to 21.8%, its
    wins from behind from 22% to 19% and widened its margin by a point. Neither the grudges nor the draft's variety
    gave it back alone, and the grudge bought little you could see (52% → 55% of a commander's attacks at the
    rival he held it against). Dad played SameTime and nothing else, so the Standard war is the product, and
    twenty-six versions tuned its closeness. The price: in a Standard war the rivals' plans don't lean on their
    grudges (the voices still speak them, on a round he marches on that rival), and the draft's chairs are v2.6's,
    with their fault in all-AI wars (four seats, 120 wars: the Ring's first chooser wins 1, the Wide World's 8).
    The variety and the lean stay in the Capital war and Secret orders, as measured. The advisor's quiet capital is
    every mode's.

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

### For the war and shell lanes: what a player sees in a Capital war now (capitals named at deployment)

In a Capital war with the lands claimed in turn (Standard's deal), the first claim is no longer the capital.
Everything the player then meets already exists, because it's the same flow as after a random deal:

1. **The claiming.** The first claim is just a land: no crown appears on it (the board draws crowns from the
   world's capitals, and none is set until deployment). The advisor's PICK during the claiming weighs every claim
   as an ordinary land; its capital weighting applies only when a claim *is* the capital, which here it isn't.
2. **Deployment.** The banner reads "Name your capital, then place your starting armies" (`game_screen.gd:423`
   and `:1907`, because `session.capital_choosable()` is true while a commander has none). The advisor's counsel
   pencils one in: "Name our capital, Commander. I have pencilled in *X*, deep in our lands. Select any of our
   lands and choose 'Make this our capital' to move it." (`counsel.gd:27`). *X* is `Capitals.auto_pick`: the
   land with the most friends, the fewest foes, then the most men. The land card offers "Make this our
   capital" on any of his lands (`land_card.gd:94`). The board shows his own choice as he makes it
   (`capital_shown`); **the others' stay sealed** until everyone has deployed. Then every crown goes up at once
   (`CapitalFounded`, why `"deploy"`, at the start of the deployment's report).
3. **In a hotseat war** each human chooses theirs on their own deployment turn, behind the pass screen.
4. **AI commanders** take `Capitals.auto_pick` after their placements: their deepest, best-held land.

Words now wrong in a Capital war:
- **`howto_screen.gd:46`** (shell lane): "When lands are claimed in turn, your first claim is your capital." Add:
  "(In a Capital war everyone chooses theirs at deployment, sealed, and all the crowns go up at once.)"
- **The Capital War page's words** below are updated to say the same.
- `rules.gd`'s help for the Lands rule and the Way to win rule: corrected (mine).
- The draft screen's own lines (`draft_first`, `draft_pick`) don't mention the capital: nothing to change.

## What to poke at

- A Capital war where you take a crown and must hold it a round: does the warning read? Do the AIs come for it?
- Secret orders: your order at deployment; the reveal when someone claims; a Reckoning whose rival's court
  flees; a Reckoning whose rival someone else puts out.
- Hask with a grudge: take his capital and watch where his next attacks go.
- **The Ring's Capital war and the draft's last chooser**: closed by naming the capitals at deployment. 120 wars on
  today's engine: wins by place in the draft 25 29 32 34 (it read 21 29 24 46), seats 29 24 34 33.
- **The Ring's Secret orders and the draft's last chooser**: 18 of 40 on the shipped draft (15 of 40 before).
  Naming the capitals at deployment might be worth it there too (it's a capital that a Reckoning goes after);
  not tried: a 120-war check first.
- **A Standard war's draft in all-AI wars** (v2.6's, kept): four seats, 120 wars, the Ring's first chooser wins 1
  and the Wide World's 8. A person at the table chooses for himself (with the advisor's pick), so it's the AI seats'
  fault, written up as known.
- **The Known World's Capital war's first chooser**: noise. 4 of 40 in that block, but 27 of 120 on today's engine
  (27 36 29 28 by place in the draft; seats 35 28 24 33).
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
  round, the most crowns win it, and points break a tie, so a Capital war is decided by its crowns unless someone
  holds four-fifths of the map first.
- **Secret Orders** (preset "Secret Orders — a mission each"). Before the first man is placed, every
  commander is dealt a sealed order: The Wide Realm (hold a fair share of the map and a quarter more), Two
  Regions (a named region and one more of your choosing), The Reckoning (take a named rival's capital and
  hold it yourself; the order follows his court if another takes it, and gives way to new orders if he falls
  to another), The Strongholds or The Harbours on the maps
  that have them. Only you see yours. Complete it as a round ends and it's a claim, and the claim reveals it;
  hold it through the next round and the war is yours. No order is nearly done at the deal.
- **The claim.** One rule ends both: reaching the goal is a claim, held a round. Without it, the first arenas
  ended Capital wars by round 3 one war in ten, and seven wars of Secret orders in forty by round 3. Four-fifths
  of the map, or standing alone, ends every war first: the crowns and the orders count only when nobody holds the
  map; and at the last round of Secret orders a claim that has stood its round wins before an order completed
  only then (the outside review, RV-008).
- **Rivals who hold grudges.** The war keeps its story round by round (who took what from whom, a walk-in, a
  capital fallen, a region won, the lead changing, a battle against the odds, a claim made or broken), and
  from it the feuds: who has hurt whom, and how much it still smarts (a capital taken weighs most, and a hurt
  cools by a fifth a round). The voices speak from the feuds. In a Capital war and in Secret orders a commander's
  plans lean on them too, toward the one who has hurt him most, by his temper (Hask most, Varek least), and only
  against a rival who stands as high as he does: revenge, not piling on the weak. **In a Standard war the
  commanders plan exactly as v2.6's did**: their grudges are in their voices, not their plans. Over 360 wars the
  lean (or the draft's variety, below) had cost Standard a fifth of its close finishes (28% → 22%), and the
  Standard war is the one we balance around.
- **The draft's chairs.** With every commander claiming his very best land, one place in the draft's order
  loses on every map: in all-AI wars the first chooser won 2 three-seat wars in 100 on the Ring, the third 4 in
  100 on the Wide World. In a Capital war and in Secret orders the commanders now take any claim nearly as good as
  their best, by lot, and every place wins within noise of a third (worst 26 in 100). A Standard war's draft is
  v2.6's, fault and all (for the same reason as the grudges). The advisor's pick for your first claim, your
  capital, is now always one you can hold: one of the map's quietest lands, in every war. In a Capital war the
  capitals are named at deployment, all at once.
- **The posting's seam** (for the Marshal's Road and the tutorial): a fixed start that opens on round 1's
  reinforcements, a handicap of recruits either way, a length, fixed orders, a coalition of AI seats, and an AI
  seat's staged rounds. A posting saves, continues and replays like any war.

Evidence: `tests/test_v27.gd` (109 checks, among them three wars recorded before v2.7 replayed under both rules, six whole wars of the new modes replayed round by round, and a posting saved halfway), and the arena (docs/v27/rules.md has every table):

- **Standard plays as v2.6 did**: a Standard arena run under rules 24 gives rules 23's fingerprint on the Known
  World, the Ring and the Wide World (120 wars each). With the grudges and the variety on, it had cost the Known
  World's close finishes 28.0% → 21.8% over 360 wars:

  | Known World, 4 seats, 360 wars | close finishes | margin | lead changes | won from behind |
  |---|---|---|---|---|
  | rules 23, and rules 24 for points as shipped | 28.0% | 8.8 | 1.67 | 22.0% |
  | with the grudges and the variety (not shipped) | 21.8% | 9.4 | 1.70 | 19.3% |
  | ... the grudges off | 21.1% | 9.7 | 1.67 | 19.0% |
  | ... the variety off | 22.5% | 8.9 | 1.63 | 22.3% |
- **Capital War** (40 wars each, four seats): 38–40 wars in 40 decided by the crowns (the rest by four-fifths of
  the map), 35–39 in the last third
  of the war (Standard: 3 in 120 other than on points); median length the same as Standard's; a claim made
  0.3–0.5 times a war, a third of them broken.
- **Secret Orders**: 21–27 wars in 40 decided by an order (four seats), mostly in the last third; median
  length at or under Standard's.

## Words for How to Play (the shell lane's)

**Three ways to win.** Choose it on the setup screen (Rules). Whichever you choose, taking four-fifths of the
map, or being the last one standing, wins at once, before any crown or order is counted.

**Points** (Standard). When the last round ends, the most points win: a point for every land, and a region's
bonus for every region you hold whole. Take four-fifths of the map, or be the last one standing, and it ends
at once.

**Capital War.** Every commander chooses a capital at deployment, sealed, and the crowns all go up at once. In a
Capital war they never move. Take a rival's and it's yours: its walls, its two recruits a round, its crown. Hold more than half the crowns as a round ends and you've made your claim:
everyone is told, and they have one round to take a crown back. Still holding them as the next round ends?
The war is yours. If nobody's claim stands by the last round, the most crowns win it, and points break a tie.

**Secret Orders.** Before the first man is placed, every commander is dealt a sealed order: hold so many
lands; hold a named region and one more of your choosing; take a rival's capital and hold it; or hold the
strongholds. Only you see yours. Complete it as a round ends and you've made your claim: your order is shown
to the table, and they have one round to break it. Still complete as the next round ends? The war is yours.
If two claims stand at once, the higher score takes it. An order completed in the last round wins too, unless
someone's claim has already stood its round. If nobody completes theirs, points decide.
