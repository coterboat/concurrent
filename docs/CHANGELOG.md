# Changelog

The bible says amendments come with a dated entry and the test or band that justified them. Everything below has both.

## v2.11 — 22 Dec 2026: the finished game

The bugs lane (v2.9.4) and the moments lane (v2.10) come together here, and the game is closed out against a written
definition of finished, `docs/v210/FINISHED.md`. No rule changed: `engine/` is untouched, every kept war replays as it was.

**Round eleven** (two fresh players, both their wars kept; `test_v211`, probe `v211u`):
- **"Could bring up to N" counts a rival's recruits once.** Each land beside yours was given his whole income again ("up to 22", when he had
  10 men to march and 6 recruits). It is the men who can march and one purse: his income, and a set's worth while he holds three cards
  (`board_facts.gd` `threat_on`, `purse`). The badge, the plan, the seal and the advisor all read it.
- **"Decided" waits for Fortune.** "You take Sound. Decided." stood ten seconds before Quill had it thrown again. While the loser holds a
  favour he can still use here, it reads "Decided, unless Governor Quill calls on Fortune."
- **Choosing where to surge, no card is in the way.** The attacker's own card came back over the only land to pick.
- The advisor reads the first exchange as it went: "They are giving as good as they get" is for an even one (it was said of three men lost
  for none), nobody says "Fall back now" beside 87%, and a column that has fallen isn't told it has nowhere to fall back to. The same
  recording, moved to its own moment (`opening_even`); no new voice.
- "From the brink, it stood at 15%" no longer counts an exchange Fortune took back.
- The round's paper names whose crown it was: "You took The Throne, Captain Oren's crown, from Governor Quill" (it said "Governor
  Quill's capital"), and "Elsewhere" isn't said of the headline's own commander.
- The longest odds won counts scrambles, at the odds their own bar showed (2 against 4, 1 in 8, was left out).
- A region's words at the foot of the map stand above the bar; the ways in are said clear of your own columns' counts; the dice help
  lies over a commander's words.
- The log: a march cut down says its number now, and recruits taken back leave no line.
- A right-click no longer claims a land while the lands are being claimed.
- **Two columns marching at each other are two arrows.** They have always been meant to bend apart, and bent the same way, one drawn over the
  other with its count ("Quill 4" attacks, three to be seen). Each keeps its own side of the road now, and both counts stand over them.
- The plan says why it sends nobody for your order: no attack has a fair chance "if they reinforce" (it said "has a fair chance", beside a
  card at 70% now and 18% reinforced).
- "Up to 8?", the way in your orders leave open, stands on a dark plate over the smoke: it was green on green under it.
- A column of yours that falls while another of yours takes the land is told as that, not as storming "with the others".
- Small words: a throne taken back is told once; the call's hint offers only the calls there are; a cut-off region held whole still pays its
  bonus, and Fortune isn't offered while the battle is safely yours (How to Play says both); the round's last stage is "The round closes",
  not the name of a secret order; with one attacker's men left the bar names him.
- What a rival put in is what he put in: "Captain Oren put in 2, and 1 had gone by the battle" (it said "put in 1 more", the difference).
- After the last round nothing is "to hold", and a fled court has no "next phase" to move in.
- **Left:** the walk-in warning goes quiet once waved away twice in a war (a log line names the land); the round's newspaper closes itself; the
  ending's paper says nothing of a sealed order carried out in a war won on lands; a flat slab beside the map in one zoom between battles.
- Classic's one-line description no longer uses another game's name.

**Round ten** (two fresh players, both their wars kept; `test_v211`, probes `v28j` and `v211t`):
- A battle's first line no longer tells men who marched away as lost: "Reef lost men before you arrived: 7 became 1" is "6 marched out
  of Reef before you arrived: 1 stayed" (`moments.gd` `since_orders`, `marched_out`).
- Fortune's caption says how many favours she pays: three stars lit under "a favour" (`favours_owed`).
- The advisor no longer says "Awaiting your orders" over orders already written.
- **A call in a storm shared with a rival quotes the odds you end up holding the land** (`game/ui/call_odds.gd`, probe `v211t`): "near
  certain, 100% to take it" was only the defenders' fall, with Quill's 8 there to fight for it after. It reads "likely, 76% to end up
  holding it. The defenders fall (99%), then Governor Quill fights you for it", and PRESS ON, the reserves and the advisor use that number.
- **Fortune offered to a defender counts every column against him.** "50% → 0%" was his man against one of two; against both he'd had 60%.
- Two armies over a fallen land are priced exactly: 10 against 7 is 82% (it was guessed from 240 throws, and said 76%). What the
  engine books to Fortune's ledger is untouched.
- A hundred percent is only said of what can't fail, and nought of what can't succeed (`odds_said.gd`).
- The ending tells your own secret order as it was given: "all of Eastshore and one region more", without naming the region you
  happened to hold as if it had been ordered.
- A land's card counts the free soldier a turned-in card brings, and says who he is; the star's tip does too.
- "At most 13" counts one man more while the land's holder has a set's worth of cards: his own card may come over the limit.
- The map's red threat number and an enemy land's "≤" move out from under the mark of last round's broken column.
- **The plan's threat counts everyone who could come.** "Quill could bring up to 17" stood beside the map's 25: where the land marched on
  can strike back, only its own men were counted, without the land next to it (`board_facts.gd` `walk_ins`; the seal's warning reads it too).
- A rival's last land is told as that: "take it, and he is out of the war unless he wins another this round", not "his court flees".
- The Iron Crown, "for a war ended early", is no longer given for one that ran all its rounds. Medals already earned stay.
- The odds change as the reserves arrive (8 against 4 stood under "50%" until the next dice fell).
- Small words: the garrison's "now 2 men in all"; the lands added to a threat are the ones not said yet; a rival's order names
  whose capital; Advisor's marches says when it has none; the pale arrows' line is no longer cut; two sets turned in level at the
  top of the ending's chart no longer hide each other; a region won in the last round is not said to pay men a round; a commander
  with nothing left reads "no land left", not "0 lands · +7".
- Left: with a winning lead the advisor's plan can leave men unused beside its attack (17 at Throne for 74% in the last round, with 12 idle
  that made it 99%). That is his judgment, the computer's own, and changing it changes the war.

**The battlefield can be read** (four fresh players on 12-17, the three things nobody had fixed; probe `v211b`):
- A commander's words start past the end of his name, not the edge of his ring ("GOVERNOR QUIL"), and they move off a
  title or a rule line that changes under them (`leader_face.gd` `bubble_gap`, `_place_key`). In a melee they keep off the
  next man's face and count too.
- The verdict stands on a dark band of its own above the dice and their "−1"s, and a long one shrinks to the window
  (`battle_theater.gd` `_say_verdict`). It was drawn across the tray's rail with the losses through its words.
- The rule line keeps between the portraits: "The higher total kills a man: the die × 5 + the men firing (the numbers on
  the rail)." It was 1,130 px long and ran under both.
- Each score plate has its totals' terms under its own total at 14 px; they were one line at 11 px, cut by the plate's rim.

**Credits** (probe `v211c`): the title's Credits, beside the version, opens a page of who made it and what it is made
with, and a second with the licences the game ships under: Godot's, its libraries' (read from the engine) and the two
typefaces' (their files are now in every export; the smoke checks them). The game had one line and no licences.

**Two papers** (the 12-10 lane, `v2.9g` below, merged here on the owner's yes): *The Gazette Extraordinary* prints over the
report after a big round, off by a switch in Settings; the war's own front page (v2.10) is read from the ending. The last
round prints no extra, since the final count and the ending tell it. How to Play has a page for both.

**How to Play and README** say what the code does: an audit against the engine found no wrong rule number and ten wrong
words (Esc asks first, when the seal stops you, which maps deal which secret orders, the Far Postings, a Marshal's merit).

**Round one of the fresh players** (22 Dec, the exported build; the tutorial, a war for points and a Capital war, each played
to its ending; no crash; their wars are in `wars/`, and `tests/test_v211.gd` replays them):
- *The tutorial never said how you win.* Its first words do now, and the four-fifths that ends it early.
- *The advisor told a player a point behind in the last round to "hold".* Behind on points at the last, his plan sends the
  one attack most likely to win and says why (`counsel.gd` `_last_throw`; advice only, the AI seats plan as they did).
- *He warned at the seal against his own plan.* A land his plan names as open isn't asked about again.
- *The endings contradicted each other.* The Gazette and the chronicle now agree on the round it turned, on whether the
  dice were news, and on what was taken; the war's biggest battle is always in the chronicle; "one quarry all war" and
  "beyond doubt" are said only when true; nobody is "never headed" at round 1 of the playback.
- *Words cut off.* Advice too long for his box goes on to a second page; the log on a narrow bar gets one whole line; a lit
  switch under the pointer keeps its last letters; the calls' odds fit the PRESS ON button.
- *Words on top of things.* Panels with little room wear the red corners at half size; the roster's bubbles keep below a
  banner; "Click a land next to…" goes when you have.
- *Marks that misled.* A favour still owed is a dull star; in a Capital war a taken crown keeps its crown on the map; no
  favour is announced for a commander already out; "Now for the spoils" only when two commanders are left to fight.
- *Paper.* "Fold the paper" and the plan's buttons are dark on the cream; the paper's columns share its stories out.
- *Setup* says how many rounds each length runs. *Next round* on the report says "On to the regroup", where it goes.

**Round two of the fresh players, Secret orders** (22 Dec, four rounds, lost to Hask's claim):
- *The advisor's plan ignored the claim that was about to win the war* (a player lost to the same on 11 Dec). While a
  rival's claim stands his plan strikes at it, with the attacks likeliest to win and as many as it takes, and says so; if no
  land that breaks it is in reach he says that (`counsel.gd` `claim_lands`, `_break_claim`; advice only).
- *What breaks a claim* names the region that always does, not "one of its lands".
- *The claim's card* stands until the report has told the round out; it vanished half-way and gave the end away.
- *The ending* no longer says a region was held from a round it wasn't; an order dealt in place of The Reckoning says so,
  and what it replaced. The Reckoning's card names the land the capital stands on, as it moves.
- *A commander is "fallen" when the report says so*, not while his last land is being fought over. His card goes with the
  report. A commander's bubble waits under the round's report.

**Round two, a shared computer** (22 Dec, 80 min, Anna 6, Bert 5):
- *A secret leaked:* the land Anna had chosen before she sealed stayed lit on Bert's map all his turn. What a commander had
  selected goes with them (`game_screen.gd` `hand_off_clear`, probe `v29rc`).
- *Whose moment it is:* the bar's face is whoever is claiming a land, and a crown over THE WAR TABLE through the report
  everyone watches (it was the last to seal); a battle's call is headed with the name it asks ("ANNA: Your call…").
- *A fallen commander's card* no longer stands over "Pass the computer to Anna"; "Every sheet is in" when no rival is left to
  write one; "Begin the final round" is only on a button that begins it.
- *The ending:* a lead taken in round 1 no longer "swung" the war, and the paper doesn't call a lead of five "never wide".

**Round two, the Marshal's Road** (22 Dec, First Command lost 5 to 6):
- *The report's captions had drifted onto the round's plate:* a caption kept the left edge of the one before it (a long one ran 411 px
  to the right, a short one after a stage's banner sat 116 px left).
  Every caption stands in the middle again, a long one on two lines (probe `v211w`), and one that comes back after a battle says how it ended.
- *The neutral garrison wore the player's own face.* It wears a fort.
- *Words that contradicted the war:* "You has marched into Quarry"; "Every other land stood as it was" beside a land attacked
  and held; "8 battles against each other: you won 3, Oren 6" (two who storm a neutral land together fought its garrison);
  a cross beside "Take Captain Oren's capital" for a player who had (done, but it needs the medal before it); "Every land is
  claimed" with two empty.
- *A posting half fought* is named on Continue, and the Road offers "Continue, round 3" (and to begin it again).
- *Skip battles* says that your officers make the calls from there and your ✦ stay in hand.
- *Posting II's task* says what to do ("Walk in where they march out"). A region's bonus is drawn over the tokens.
- *Dice thrown high* fade out at the top of the table's picture instead of ending in a white straight edge.

**Round three, Secret orders** (22 Dec, 60 min, lost 10 to 17; 8 of the 14 lands ordered):
- *The advisor plays the war on the card.* His plan looked to the points: "Hold this round", six lands short with half the war
  gone. While the sealed order can still be done, his plan strikes for it wherever a column has better than an even chance
  (two when one a round is too slow) and says which attack is for it; past reach, he says so and that he plays for the points
  (`counsel.gd` `own_order`, `_serve_order`; advice only: the AI seats plan as they did).
- *The last round's word* speaks of the order, and promises no troops "every round" after the last. *The sealed order's page*
  says the claim must stand a round.
- *Words:* a land held "against Quill's four" (it said "with four men": his count, not yours); the favours kept after Skip
  battles are counted as the roster beside them counts.

**Round three, the Marshal's Road** (22 Dec, 60 min, put out of the war in round 4):
- *Every piece, number and name vanished from the map.* Skip battles pressed as Auto-roll was already closing a battle closed it
  twice; the second closing told the report that the next battle, just opening, was over, and its field then hid the map's
  pieces for good. A battlefield closes once (`battle_theater.gd` `_close`, probe `v211x`).
- *Buildings over the fight:* one that stands between the camera and the battle is lifted off the table with the ones it is
  fought on (`land_field.gd` `_before_the_fight`).
- *Fortune's undone exchange* stands the officers, colours and horsemen up again too, and is not offered to win back 0%.
- *The Road's medals say what they count:* a land taken in the round its men march out (a man always stays, so "left empty"
  was never true). A posting saved half-way opens the Road at its page.
- *Words:* "1 man fell"; "Your banners fall"; no "the war went on without you" in a war of two; "Now the victors turn on each
  other" only after a fight for the land. A refusal's note stands beside the land's card.

**Round three, a shared computer** (22 Dec, 75 min, Dan 10, Cleo 1): no secret of one seen by the other.
- *Claiming lands:* the words name who claimed what (the plate had already turned to the next player).
- *The pause after the war* no longer promises a round that isn't coming. *The service record* says a war at a shared table is
  kept but is nobody's own (it said "No wars yet" above it).
- *"CERTAIN"* for an empty land says "if nobody else marches there". *The round's report* says "+1 with the court" for the guard
  a fleeing court brings (it said "+1 recruit"). *A turn* opens with a clean log. *The ending's chart:* a name goes under its
  line only where there is room.

**Round three, the tutorial** (22 Dec, 56 min, won in round 3, Gold; "yes, I'd show it as a finished game"):
- *Its first words say how a war is won:* points, one a land and more for a whole region, or Oren put out of the war.
- *Fortune's lesson* no longer points at a lit star when yours is spent. *A dice plate* in a storm counted the men left, not the
  men who fired, and gave the difference to walls that weren't there ("4+1 wall" at Ridge).
- *The ending:* "Merit this war" counts the posting's medal; a commander's last land has no court fleeing from it; "10 fell in
  all". *Settings* in plain words ("New / The first recordings", "Enemy limits").

**Round three, a Capital war and a war for points** (22 Dec; won in round 4 by the crowns; third of four on points):
- *The round's result was on the map before it was told* (both players: "CAPTURED" and "+4 A ROUND" as the recruits mustered).
  A fight whose dice were still rolling when the last report was skipped came to rest in the next one and set the map to that
  many of the new round's events. A report starts with no fight of another's (`cinema.gd` `play`).
- *The advisor plays a Capital war.* One crown from victory he proposed an island; now his plan goes for a crown, through the
  land between if it must (Wold, and surge on into Moor: what the player did against his advice), and with the claim made no
  column or march of his leaves a crown and the recruits go to them first. "Its crown is ours, where it stands": he had said the
  court would flee.
- *A melee's bar* said "You take Cape. Decided" with the victors still to fight each other for it (Quill took it).
- *The war's paper* told a land held against the odds as one taken. *The paper after a round* prints the engravings the game has.
- *The final count's rows* stand in its order once it is told. *A column beaten off* in a storm comes home; it said "came
  through". *The fallen* are lifted off the table as they lie. *The regroup* says "the next round's end", as the report does.
  *The map played back* says its numbers are lands held.

**Round four, a Capital war** (22 Dec, 75 min, won on two crowns to one; "it looks and plays like a finished game. The one
thing that stops me is the advisor"; `tests/test_v211.gd` `_crowns`, on that war):
- *He told the wrong rule in the last round* ("the points decide"). The most crowns wins, points only break a tie: said so in
  his strip, his plan and the crowns' plate, and ahead on crowns nobody marches out of one (`counsel.gd` `_crowns_final`).
- *"No attack for the crowns has better than an even chance"*, and two lands together had 78%. His plan counts an attack from
  two lands (`joint_throw`), and gives a threatened crown the recruits no column is counting on (`_guard_crowns`). A surge
  into a crown is called a surge. Advice only: the AI seats plan as they did.
- *The Gazette told of a claim nobody made.* A war won on the count is told as one.
- *The attack card moved under the pointer* (38 px at the first press, and seven presses missed). It stays where it opened.
- *Region names ran over their neighbours, the sea and the black.* A name is no wider than its own lands.

**Round four, Secret orders** (22 Dec, 85 min, won on a claim held; "what stops me is that the game gets its own story
wrong at the key moment"; `_reckoning`):
- *The wrong man was blamed for breaking the claim*, on five pages: whoever first took any land, not the land the claim stood
  on. One place says it now (`game/core/breaker.gd`). The rivals' own grudges still read the engine's fact, so no plan of
  theirs changes; that is a rule to change with a version, if at all.
- *The order card gave the ending away* before the last battle was shown. While a round is told it says how the round opened.
- *A capital taken and lost again* is named on the card, wherever the court has fled. *Advisor's marches* go to the land the
  claim stands on. The plan says recruits go there only when they can.
- *The great battle* counts one commander's columns from two lands as one assault. A lone defender stormed from three sides
  loses one man, not three "−1"s.

**Round four, the tutorial** (22 Dec, 63 min, won in round 3, Gold; "yes, it looks like a finished game"; what stops them is
the advisor, who "says too much at once and contradicts himself"; `tests/test_v27f.gd`):
- *He offered an attack on Mill, then stopped the player at the seal for it*, and Ridge fell. The offer now comes with its price:
  how many can go and leave Ridge safe, or that none can, and to hold.
- *One lesson at a time.* In the first two rounds the lesson is the only page; the welcome is three sentences, and the rule of
  room comes when The Gate is full. "Only Quarry's locals stand beside it" (Ridge does too) says what is true.
- *"These walls add a defender"* over five men who fired as five: walls let a sixth defender fire.
- *Small things cut or unseen:* "1 STAY", the service record's heading, "+2 A ROUND" at the map's head, a switch that is off;
  recruits are recruits on both steps; "Reading the map" is two pages, each at a size to read.

**Round four, a shared computer** (22 Dec, 68 min, Secret orders on the Isthmus, Eve won in round 3; "yes for looks and drama,
but not yet for two-player Secret Orders"; probe `v211z` `_shared`, on their war):
- *The sealed order's bar slid from the last player's progress to the next one's*: her secret, on his card. It starts at its
  own commander's mark.
- *Finn's last column was called back without asking him.* In a melee, Fortune declined for a column just lost closed the
  field as if the battle were over, and the officers called the rest (`battle_theater.gd` `_answer`). He is asked now.
- *Two players sat down with one face.* The second takes one of their own; a click still chooses.
- *Words for the wrong moment:* the plate named a claimant before the dice were thrown; "the other commanders are writing
  theirs" after the regroup's marches; "their line is buckling" at 2%; "They robbed Finn" with nobody before "they".
- *The round's paper* said "no other land changed hands" when a land nobody had claimed did.

**Round four, the Marshal's Road** (22 Dec, 85 min: First Command won, Gold; The Open Door lost, 13 to 21; "yes for posting I;
posting II, not yet: the advisor ignores the posting's task"; `tests/test_v211.gd` `_door`, on that war):
- *He said "Hold" three rounds running in the posting about taking the lands they march out of.* His plan goes for what the
  posting's medals still ask when an attack for it is a fair one, names it, and says when nothing is (`counsel.gd`
  `posting_task`, `_serve_task`). Which lands may be marched out of is read off the board, never off a rival's orders.
- *His last plan could not win*: two attacks for 5 points, 6 behind. At the last he throws all that has a chance until it could,
  the leader's lands and a whole region of his first, and says what that breaks.
- *The chart's names stood on each other's lines.* They have a margin of their own, level with their lines' ends.
- *The story stopped short* (Harbor lost, and not that it was taken again) and told one lead twice.
- *A medal not won* says how near it was ("1 of 3"). "ONE MAN LEFT" waits for the exchange to end. A rival's gain from a rival is
  not in the red of our losses. The paper no longer has you call back men your officers did.

**Round four, a war for points** (22 Dec, 68 min, third of four; "what holds me back is the crowded planning map"; probe
`v211z`, five of its facts red on the code before):
- *Last round's marks sat on the troop counts.* They keep off every land's number, by the land the column fell at.
- *The playback stalled* (its clock ran by the frames, not the time), said Pause when moved by hand, and had no crown where a
  capital fell that the chronicle had no room for.
- *"Your ✦ 3 stay in hand"* with one just spent; lands "from Hask, you and Oren" read as one each, in turn; the same line
  twice in a report; a quarrel that remembered only the last capital; four seconds to press Esc again are six.

**Round five, Secret orders** (22 Dec, the Known World, 68 min, third of four; "yes, nearly. What stops me: a Secret orders war
ends with a story that forgets the secret orders"; `tests/test_v211.gd` `_undone`):
- *The ending's story and the Gazette say who was after what, and how near they came*, when nobody carried an order out.
- *Every round played back has words*: one the chronicle had no line for says who took what.
- *A column of yours that fell in a storm others carried* has its line in the round's report.
- *A tooltip's words spilled out of its box; a plan's note stood behind the score chips; the order card kept an empty strip; the
  paper marked "the turn" of a war never in doubt.* The report's last page is "The final count": the Reckoning was three things.

**Round five, a Capital war for two at one computer** (22 Dec, 75 min, lost to Quill; no secret seen; "yes, as a nearly finished
game: once both watch together, the game still talks as if one person is sitting there"; `_pair`):
- *The bill of the dead* leaves nobody out: the men who fell on the road (28 in one border clash) are counted.
- *In a battle between two players at the table the advisor stands aside*: he had cheered one as the other's last men died. A
  fallen capital's film and a region won say whose they are, and each player's advice opens at its first page.
- *The crowns' plate* says "the most crowns wins as this round ends" in the last round only, and nothing once the war is won.
- *He no longer sends two men through The Gate to surge on ten*: a surge into a crown must have a chance.
- *A long battle title* keeps between the portraits; "up to 24?" stands clear of the names and counts.

**Round five, The Open Door** (22 Dec, 86 min, won 21 to 15 to 5, Bronze; "yes, nearly. The ending's story quits at round 4 and
disagrees with the newspaper one click away"; `_told_to_the_end`, on that war):
- *A long war is told to its end*: the chronicle's lines are chosen across the war's thirds, a war of eight rounds or more has
  twelve, and it names the round the paper names.
- *The posting's task in his plan* counts every attack that can count for it, says when a door is open and when the columns only
  meet on the road, and when no land beside ours looks like emptying.
- *A rival's words from the score strip* no longer cross the battlefield; the Crown's "+7" keeps off Ivorymarch's number; the
  cavalry card's corners are clear (they were white squares on the dark panel).

**Round six, a war for points** (22 Dec, the Known World, 55 min, third of four; "yes, nearly. The one thing stopping me is the 3D
map: I should see at a glance who owns each land in every round"; probe `v211z` `_whose_land`, on that war's last round):
- *The land in 3D wears its commanders' colours* over the whole of each land, its hills and woods still there, and the last
  round's red dusk is a lighter glaze on the board (`ground.gdshader` `own_wash`). A battlefield keeps its own ground.
- *The last round's plan* throws only when it could win. Nothing in reach that takes first place, he says so, and his plan is for
  the place you have.
- *Last round's crosses* leave a road that has a new order on it; a plan's note with no room beside its land is tied to it by a
  line; "seized one of your cards" says how many.

**Round six, a Capital war** (22 Dec, the Known World, 56 min, won in round 4 on a claim held; "Yes. It looks and reads like a
released game"; `_crest`):
- *The capture that won the war* was credited to the wrong rival in the paper and missing from the story: a crown taken twice in a
  round. Each capture is told, from whoever held it then.

**Round seven, a war for points** (22 Dec, the Known World, 66 min, won 18 to 12; no crash; "Yes. It looks and plays like a
released game. The one thing that would stop me is the ending forgetting Hask's capital"; `tests/test_v211.gd`
`_every_capital`, probe `v211z` `_last_player`):
- *Every capital is told.* The story took two things from a round at most, and that round had two capitals and a commander put
  out: Keep went untold. A capital's fall and a commander's end are always told, and the paper's Notices list every capital taken.
- *A free-for-all's bar* stands in the order of the portraits (it read "Commodore Hask 47% · You 53%" with you on the left), and
  its chances add up to a hundred (38 and 63 before).
- *Surge onward…* pressed on the Review sheet puts the sheet away: it stood over the lands to pick from and the card that opens.
- *An order's count* keeps off a region's bonus, and is drawn over it where the road is too short ("+2" had covered a 4).
- *At a dug-in land* the board's earthwork goes when the battle opens: the attackers formed up inside the defenders' bank.
- "Governor Quill (3) and you (6) storm"; a report of cards taken with none listed no longer says "0 of your cards" (probe `v113`).

**The playtester's six against 90ecb97** (22 Dec; probe `v210c` unless named, each fact red on the code before):
- **B-029** (the score plates over the dice): the line "This battle rolls to its end on its own" stood over the strip, and the
  plates rose off it on to the pips. It stands beside the chips now, and the dice can be read above their plates.
- **B-030** (a capital taken, and also walked into): told once. An empty capital's line is "Oren marched out of Briargate and
  left nobody behind, and you took the crown there without a fight."
- **B-031** (a third commander's score beside the old leader's name): "Grand Marshal Varek led until now. 12 points to Captain
  Oren's 7." (`tests/test_v210.gd`).
- **B-032** ("Orders sealed." before any were written): the deployment no longer says it, and the last round's own orders
  leave the log as the next turn opens. What happened in the round stays.
- **B-033** ("Press on! We have them now." over "Decided."): the verdict puts his words of the fighting away, those waiting
  their turn too.
- **B-019** was fixed in v2.8.1 (`order_attack` opens the order that stands and logs nothing; probe `v28b`).
- `tools/playtest/read.py` no longer calls a game that is still open a crash (the critic).

**On the owner's word:** the credits carry their full name; "Lone holdout dice", which are thrown by two men as well as one, are
"Holdout dice" on the battlefield, in ? Dice and in How to Play.

**The last sweep:** in a Capital war's last round, level with two rivals, the advisor said "and so does Commodore Hask and
Captain Oren"; "so do" now, and three or more names take commas (`tests/test_v211.gd`, red on the old words). Seven probes had
been outrun by this version and are brought up to it: `v26` (long advice turns a page), `v27m` and `v28m` (a region's name as
wide as it is drawn), `v28k` (a Capital war's last round goes to the most crowns), `v28t` (the Far Postings' count, said shorter),
`v29mt` (a long banner takes two lines), `v23` (the first battle's rule line, reworded).

**Round eight, one more fresh player** (a Capital war, won in its last round: two crowns to one each, 6 points to 17; no crash; "Yes.
It looks and plays like a finished game", but "a Capital War still talks in points"). On their own war (`tests/test_v211.gd`
`_eighth_player`; probe `v211k`, red on the code before):
- **The last round's plate** still asked for a third crown "held as a round ends", with no round left to hold it. It says THE MOST
  CROWNS WIN, and who has the most. The report's last orders name the crowns too (they said "the final score"), and a war of orders
  its orders.
- **The bar's laurel** sits on whoever holds the most crowns, not on the points' leader; **the final count and the final standings**
  have a Crowns column, the winner first.
- **No battle won against the odds had been kept since v2.9.1:** the longest odds in the Service Record stayed blank, the Forlorn
  Hope couldn't be won, and the Gazette's "Against the odds" had no numbers to choose by. A branch of a `match` took every assault
  before the one that counts them (`career.gd` `_story`). A record already kept is not counted again: it starts from the next war.
- **The Gazette's old scores** are told from the first blow ("in answer" went from round 2 to round 1); a capital taken against the odds
  is told once; every commander level behind the winner is named ("to one each for Oren and Hask").
- **The advisor's first word** in a Capital war's last round is its rule, and he sells no region's points there.

**Round nine, a war for points** on The Ring, second to Quill, 10 to 16 (no crash; "Yes, it looks and plays like a finished game", with
three things they would not release; `tests/test_v211.gd` `_ninth_round`, on their war):
- **"Certain"** was the plan's word for two empty lands in round 1: rivals marched on both, and four of the five men died. Beside a rival's
  men it is "ours, if nobody else marches on it".
- **"Nothing in our reach takes first place"** was said with a land of the leader's seven-point region next door. Where one attack would by itself
  put him first, the plan names it and its odds, and leaves the throw to him.
- **A border clash won at long odds** counts as a battle won against the odds in the Service Record, as the battlefield said it was.
- The recap counts only recruits as placed (a card's own soldiers were in it); the last round's plan adds a region to the final count, and the
  bar promises no recruits after it; a line that held once is not "unbroken" in the Gazette.

**Round nine, a Capital war** on the Known World, won on a claim (no crash; "Yes. Nothing stops me"; nothing they would not release). Mended
all the same (`tests/test_v211.gd` `_crown_passed_on`; probes `v21`, `v112`):
- **Fortune's line** beside a melee's third face wrapped, its last word under the odds. It leaves off what the favour is worth where one line won't
  hold it.
- **A crown taken from the man who took it** was told as its founder's fall, three rounds late, and he cursed his luck again. "Oasis falls to
  you!", from Hask, once Quill's.
- **ROLL** counted the men a free-for-all began with ("3 vs 3", with one left against three). It says what the faces say.

**Five armies on one empty land** throw ten pairs of dice at once, and the tags that name them stood on one another ("Khar Tor vs
Em…"). One that would stand on another goes a row up now (`front_marks.gd`; probe `v112` looks at the throw, red on the old code). Their
ten brass plates lay over one another too, one total of each pair to be read: a plate is no wider than its pair's share of the rail now,
its two totals side by side, the winner's larger and in his colour (`battle_theater.gd` `_plaque`).

**A battle told on the map, at Fast:** a long throw of the dice outlasted the moment the report gives the fight, and the card said who won
and was gone in the same frame. The word has its moment now however long the dice take (`cinema.gd` `_reveal_result`; probe `v29mt`
stages the long throw).

**The walk of the exported game** (`scripts/export.sh linux --walk`) takes in a war for points, the tutorial and Settings too:
every control of the panel is turned, the game closed, and each found as it was left (18 of 18). README has the builds' sizes.

**The 1.0 branch comes in** (`claude/concurrent-notes-1221`, v2.10.1 and v2.10.2 below, 21 Dec): its battlefield and this
one's had mended the same three faults apart. Kept, element by element, from pictures of the same battles:
- *the verdict:* this one's dark band, at a height the other measured (over the losses and the tags), and never up in the shout;
- *the dice plates:* the other's larger plate and letters on the parchment, each total's own sum under it from this one;
- *a commander's words:* the other's wider gap and its measure without the opening zoom, placed again as this one does when his name moves;
- *the dice's name and the Fortune note* at the other's 18; *the rule line* was the same in both.
- F2 Playtest Notes as they came. Both branches' probes (`v210r`, `v211b`, `v210n`) hold on the one battlefield.

**Tools:** `JOBS=4 ./scripts/test.sh` runs the suite's files in four processes at once (Linux; 45 minutes on this box
became 4, the same 1,840 facts), and `scripts/check.sh` runs its steps side by side (48 s became 18).

## v2.10.2 — 21 Dec 2026: Playtest Notes (for whoever is testing)

Alex plays ten minutes at a time and has no time to write reports. Run from the project, **F2 on any screen** keeps a
picture of it and a line about what just happened (typed or dictated), with the war's save as it stood, and the sitting is
logged beside them: screens, long stops, clicks that did nothing, errors. No rule, save, replay or setting is touched.

- `game/core/playtest_notes.gd`, attached by `main.gd`. Off in a probe, a test, a tool's run and a plain exported build
  (`-- --notes` turns it on in a build handed to a tester). The title says the key only when it is on.
- It writes to `user://playtest/<UTC time>/` and nowhere else, and sends nothing. Keys typed into a name field aren't logged.
- `python3 tools/playtest/read.py <folder>` turns a sitting into one page: the notes with their pictures, then where the
  player stopped, clicked at nothing and spent the time. It reads a sitting that ended in a crash, and says so.
- `tests/test_v2102.gd` (4 facts), `tools/playtest/test_read.py` (in `check.sh`), probe `v210n` (18 facts, real keys).
- Not covered: a timer the engine runs on through a pause (a voice line's wait, say) runs on behind the box.

## v2.10.1 — 21 Dec 2026: the battlefield read at a glance (the 1.0 branch)

The bugs lane (v2.9.4) and the moments lane (v2.10) are both in, on `claude/concurrent-1.0`. On top of them, the three
things four fresh players tripped on in a battle and neither lane fixed (the moments log's For Alex 8). No rule changed;
nothing in `engine/` or `session.gd`; every kept war replays as it was. Probe `v210r` was red on every one of these before
the change, at 1440×900 and at Large text, on player D's own war.

- **A commander's words no longer cut his name** ("GOVERNOR QUIL"). The bubble stood 10 px off the ring and the name runs
  36 past it; it now starts beyond the name. The battle's first line was also hung while the field was still opening at
  1.1 scale, and landed on the name for that reason alone (`leader_face.gd` `bubble_gap`, `rests_in`).
- **The verdict stands over the dice table**, not through the "−1"s: in all four battles the probe fights, the line had
  been written across at least one mark. It rises over the marks, the dice and the fronts' tags, and shrinks before it
  runs off the window (`BattleClose.verdict_bottom`, `verdict_px`).
- **The sums on the dice plates can be read.** "5×5+5 men · 3×5+1 man" was 11 px and stood on the plate's dark frame; it
  is 13 to 15 on the parchment (the plate is 76 tall, was 56), and "beats"/"loses to" is 16, was 13.
- **The rule under the bar keeps between the two faces** (it ran under both portraits behind walls): it wraps. The dice's
  name and the Fortune note are 18, were 16.
- `tests/test_v2101.gd`, 4 facts.

## v2.10 — 17 Dec 2026: moments (the war better to watch and to feel)

No rule changed and nothing in `engine/` or in `session.gd`'s rules: new games are still rules 25 and every kept war
replays as it was. Words, picture and pacing only, from what the war already keeps. The run's log, what its three
fresh players said, the pictures and what was never verified are in `docs/v29/cloud-run-1217-moments.md`.

**Living pictures (cloud run 12-22, for v2.11):**
Paintings the game already had, cut into depth layers and moved. No rule, no engine file and no screen's logic changed. The
run's log, every verdict and what nobody has seen are in `docs/v210/cloud-run-1222-motion.md`.

- **The opening.** Until now the title was a 4.7 s film looping over its painting, upscaled from 480p: the flags' crests
  melted and re-formed, and the globe was smooth. Now the painting itself moves. At a launch the camera comes back from the
  harbour window, over the table, to the whole room (8 s), and drifts on; flags, sea, sunbeams and dust stir, and the near
  things lean a little with the pointer. The picture has the screen to itself for 2.4 s, then the title comes up over it; any
  key, click or movement brings it at once and opens no door. The harbour's sound is the film's own.
- **The hotseat cover** (the camp at night), **four of the end-of-war Gazette's six engravings** and
  **three How to Play pages** (Secret orders, the weather, Fortune) move a little.
- **One piece does it:** `game/ui/living_picture.gd`, with a json beside each picture's layers (`assets/living/<name>/`).
  A picture without a stack shows its painting, as before.
- **Settings, "Moving paintings":** Full, Gentle (half as far, no opening move, no pointer), The old films (v1.9's, the
  title's included), Still. Films set to Still paintings stills them too.
- **Tried and left out,** because what the game had was as good or better: the victory ending (its film has gulls and
  broadsides), the painted officer (his loop already breathes), the crowns and the rider engravings, four How to Play pages (thin steel and flags tear), the service record's
  backdrop (too dark behind the panels to see it move).
- Evidence: `tests/test_v29lp.gd` (each stack whole, the same moment the same picture, and no layer's edge in view on six
  shapes of screen with the pointer in every corner); probe `v211l` (the title and its four settings, the launch, the cover, a
  plate on the paper, what a frame costs).

**Art and sound (cloud run 12-22, `docs/v210/cloud-run-1222-art.md`): every moment has its own.**
- Everything here is a provisional install: the lane's own picks, one commit a batch, each waiting in the Review Table with
  its other takes. Any of those commits can be reverted by itself, and its moment looks and sounds as it did before.
- **The commander with no face chosen** is a painted officer, his eyes lost in the shadow of his hat, where every screen had
  a black cut-out. He moves as the other faces do.
- **The rank boards** are painted; worn at badge size they use a shortened board, so the device reads at 44 px.
- **A turning point on the map wears an emblem** (a region broken, the lead, a rival level, the gamble held, a great battle,
  a claim), and each has its own sound (`Audio.BORROWED` names what each borrowed until now); so do the brink, the odds
  beaten, the last man, the final count's roll and the Gazette's landing.
- **A claim to the war has its own music** in the planning, and the tent is heard in the round's weather (`Audio.tent`).
- **An ending is painted by the way the war was won**: a Capital war, Secret orders, and (new) a war won outright, each won
  and lost. The dark over the painting is lighter (0.55 to 0.36): the paintings were all but black.
- **The Gazette** is printed on rag paper with a crest and an engraving of the war it tells (`war_gazette.gd` `_plate`: the
  crowns, the orders, a capital on the day it fell, the great battle carried or thrown back, a door left open). The plate
  gives way before the type shrinks.
- **The Road**: an emblem for each posting, ink country on its two sheets, the painted baton and a frontier fort at its ends.
- **How to Play**: the nine pages that wore another page's picture have their own, and each stands on its picture, dimmed,
  where the screen was flat black. **The cover between two commanders at one computer** is a guarded tent, not bare wood.
- **The film of a commander wiped out** flies nobody's colours (it flew one side's green whoever had fallen).
- Evidence: probe `v210a` (each picture where a player meets it, green with a batch in or out), `tests/test_v210.gd` (the
  plate by the war), `tests/test_v28q.gd` (every hook with its file and without).

**The Gazette: the war's front page, on the ending.**
- The ending had the chronicle (the war in six to ten lines, in order) and the map played back. It had no telling of
  what a table argues about afterwards. "Read the Gazette" now sits beside "Watch it played back" under the chronicle
  and opens a broadsheet over the ending (`game/ui/war_gazette.gd` the words, `game/ui/war_gazette_page.gd` the page; renamed from `gazette*.gd` by the second session so they never meet the 12-10 Gazette's `gazette_page.gd`):
  - **the headline** by the way the war was won, and under it the ending's own sentence (`Chronicle.how_said`);
  - **the turn:** the round the winner took the lead and was never headed again (from `session.history`'s scores), or
    the round the claim was made in a Capital or Secret orders war, or "led from the first count to the last", or
    "took it at the close"; and what was done in that round, from the story's facts;
  - **the great battle:** the war's biggest assault, won or lost, with the men on each side and how many fell (the
    third player's ending "omits the war's only clash": 32 thrown at Ridge against 36, and not a word of it);
  - **Old scores:** the two commanders who hurt each other most, counted from the same facts the rivals' grudges are
    kept from (`engine/story.gd` and its `HEAT` weights), uncooled: lands taken, walk-ins, capitals, claims broken;
  - **Fortune's ledger:** who the dice loved and who they robbed (`session.luck_of`, the ending's "kind"/"cruel" bar of
    0.75 of a battle), in battles' worth;
  - **the butcher's bill** (men lost, battles, battles won), **against the odds** (the war's longest shot that came
    off), **notices** (who was put out, where and by whom; doors left open), the table's closing words quoted;
  - **the count round by round** as an ink chart, the winner's line heavy, a dashed rule on the turn;
  - the winner's portrait as an engraving (a sepia shader over the portrait the game already has).
- A war with much to say is set in smaller type, a step at a time (to 75%), until every column holds its words.
- It reads the war and writes nothing: no RNG, no Node in the words, the same edition every time it is told.
- The paper drops onto the table turned and settles flat (a third of a second); with films set to Still paintings it
  is simply there. Esc, its button or a click beside it folds it away.
- Evidence: `tests/test_v210.gd` (45 facts: every kept war in `wars/` prints a clean edition, the same twice, the turn
  checked against the scores independently, the quarrel and the turn worked by hand, reading changes no hash); probe
  `v210g` (93 facts on three kept wars at 1440×900 and Large text: the button beside the playback, the paper whole on
  the screen, nothing cut off, the drop and its Still-paintings path, both ways out).
  `tools/study/gazette.gd -- wars/<id>.json` prints any kept war's edition.

**The crown and the claim (the Capital-war player: "The capital fell and the game moved on to a hamlet"; "The claim
was a ledger line"; the ending ranked "1. Captain Oren, 2. You" under "VICTORY FOR YOU!"). `game/ui/crown_moments.gd`:**
- **The battlefield's verdict names the capital it took:** "YOU TAKE BRIARGATE, CAPTAIN OREN'S CAPITAL" where it said
  "YOU TAKE BRIARGATE", and "A CROWN TAKEN!" is shouted over the field ("THE CAPITAL FALLS!" in a war that isn't a
  Capital war, "THE CAPITAL RETAKEN!" for one's own). The second player saw the same from a Standard war: "Taking a
  capital in the battle screen is just YOU TAKE BEACON". An upset's or a last man's shout still comes first.
- **A claim to the war has a beat of its own in the round's report on the map**, and it is the round's last word (after
  "The dust settles" and the regions): "You claim the war!" / "You hold 2 of the 2 crowns. Hold them through the next
  round and the war is won." (a rival's: "Take one back next round, or the war is over."; sealed orders: the order read
  out), a drumroll under it, every crown he holds pulsing, 3.4 beats long where a capital's fall has 2.6. A claim
  broken has one too ("Governor Quill's claim is broken!" / "You broke it. The war goes on."). The written report's
  lines and the table's voices are as they were.
- **The ending's table is headed by the winner**, whatever the points say (a war won by a claim, or level on points
  and won on the regions).
- Evidence: `tests/test_v210.gd` (8 more facts: the words by hand); probe `v210c` (22 facts: a real Capital war on the
  Marches on the game screen at both sizes, the armies set by hand at round 1 so the player's round happens every time:
  the verdict, the shout, the claim's beat last and whole on the screen, the war won on the claim, the winner first).
- **Not changed, and why:** the capital's painting and plunder still come where the engine puts the event (after the
  fights, at the reckoning): the report applies events to the map in order, and moving one would show a map that never
  was. The crowns plate's "ONE CROWN FROM VICTORY" at the start of a two-crown duel is true (both commanders are one
  crown from it) and left for the owner (the run log's For Alex).

**The final count (all three players: "'See who won' sits under a table already reading 7–2"). `game/ui/final_count.gd`:**
- The war's last report no longer prints the final table above a button that offers to reveal it. Every commander
  stands at the score he took into the last round, in the order they stood then (no lands or armies beside it: a point
  is a land). They are counted up one at a time from the foot of the table, a drum tap a point, the war's winner kept
  for last after a held beat and a drumroll; then the verdict is written in the war's own sentence
  (`Chronicle.how_said`, so a claim that won from behind on points says so) and the winner's row is lit.
- The button reads "The war is over". Pressed (or NEXT, or the key) while the count runs, it ends the count and
  stays; the next press leaves. The count takes its seconds by the clock (about 5 s for three commanders), however
  slowly the frames come. With films set to Still paintings the count is simply made.
- Evidence: probe `v210f` (53 facts on three kept wars at both sizes: it opens on last round's scores with no verdict,
  the winner counted last, 4.9 s of a 5.1 s count by the clock, every score the session's, the button's two presses,
  Still paintings, the report whole on the screen).

**The herald and the lead (the Standard-war player: "The war's biggest battle (Gate, 17 v 16) got no build-up and no
payoff"; "Lead changes are buried ... line 9 of 13 ... Nothing on the map"). `game/ui/round_beats.gd`:**
- **A great battle is heralded on the map before it is fought:** "A great battle at Crest" / "20 of your men against 16
  of the garrison's. Likely: 77% to take it.", a drumroll, both lands in the camera, two beats long. Great is 24 men in
  the fight with 8 on its smaller side (20 against 4 is a mop-up and gets none). An assault on a capital its own
  commander holds three strong or more is heralded as "Captain Oren's capital is at stake". The rule is the fight's
  own, so a report that grows as battle calls are made keeps every beat it has shown.
- **A new sole leader on points closes the round on the map:** "You take the lead" / "Grand Marshal Varek led until
  now. 12 points to 7." (with "Last at the halfway mark, first now." for the comeback), after "The dust settles" and
  before a claim. Not in the war's last round (the final count says it), and not while a battle still waits on a call.
- Evidence: `tests/test_v210.gd` (7 more facts, 60 in all); probe `v210b` (20 facts: a real Standard war on the Known
  World at both sizes, one round set by hand to hold both: the herald's words whole on the screen, the fight the very
  next beat, one herald among six fights, the lead after the dust, the written report unchanged); `v210c` checks the
  capital's herald (24 facts now).
- **Not changed:** the battle's "ONE MAN LEFT" after "Decided.", the advisor's "giving as good as they get" after three
  lost to none, and a 98% battle rolling volley by volley are the battlefield's own timing and words: noted in the run
  log for a session that can hear the battle.
### v2.10, the second session (from 05:01 UTC): the turns the report still passed by, and the brink

A second session took the lane over (the first's branch reached GitHub only after the second had started from main;
merged). Its two fresh players (who never read the source) played most of a war on the Marches against Captain Oren
(`wars/20261217T043806-1797482928.json`, kept). Both named the same moments as the war's best and its flattest. No rule
changed, nothing in `engine/`; the probes play rounds of the kept war again through the game screen and check each ends
on its kept hash. Its log is the second half of `docs/v29/cloud-run-1217-moments.md`; pictures in
`docs/v29/moments-1217/`.

- **A region broken, and a rival drawing level, on the map** (`game/ui/turn_beats.gd`, from `cinema.gd`
  `_region_beats`). "In round 7 I lost Warmwater and Blackford and the South Crown, and my lead fell from 16 to 10. That
  collapse was only red lines in the round report." A region won had its beat since v2.7 and a new sole leader has one
  since this version's first session (`round_beats.gd`); now, after "The dust settles", a **region broken** ("Oren
  breaks your South Crown", what it paid and that it pays again when whole, BROKEN rising over the land it was broken
  at, every land of the region answering) and **a rival drawing level at the top** ("Oren draws level with you · 11
  points each at the top", the camera standing back, his lands answering: the players read round 4's tie as a lead
  lost) each hold a beat (2.6 s). Not while the round's count is still to be made, and not once the war is won. The
  banner's words use short names so they hold one line at Large text clear of a rival's speech (the first form ran
  "…THE SOUTH CROW" off the banner). Proof: `test_v29m` (round 7's broken Crown; the level beat in round 4 alone, the
  lead beat in rounds 1, 3 and 5, never both) and probe **`v29mt`** (rounds 4 and 7 played again: the banner's words,
  measured in their own font, inside the banner and the window, at 1440, at Large text and with motion off; BROKEN over
  Warmwater; the lands answering; the camera standing back; each round on its kept hash).
- **A battle won back from the brink** (`game/ui/battle_close.gd`, peeled out of `battle_theater.gd`
  `_finish_engagement`). Both players' best moment was Sunreach: 13 against 3 at 90%, then 8, 5, 2 against 3 with the bar
  at 26%, and the last throw took all three; it ended on "Decided." like any fight. A winner the bar had under 30% during
  the fight, who was favoured at its start, now gets **FROM THE BRINK!** over the field and "Decided, from 26% down."
  under the bar ("Decided by the last man, from 12%." when one man is left), and the advisor's close-run verdict. A win
  at long odds from the first volley stays AGAINST ALL ODDS!; one man left, never near the brink, THE LAST MAN
  STANDING!; a capital taken otherwise, the crown's own word (this version's first session). Proof: `test_v29m` (the
  five cases) and probe **`v29mb`** (the players' round 2 played again on the battlefield: the bar's lowest 26%, the
  shout inside the window, the line under the bar, at three sizes and motion off; the round on its kept hash).
- **The walk-in gamble, answered** (`TurnBeats.gamble_beats`; the seal's stop keeps the lands it found,
  `SealSaid.remember`, on the session, never saved). Both players named the seal's walk-in warning among the best of the
  war ("felt like a good officer at my elbow"), and the first session's player: "a walk-in warned of that never came, and
  nothing said the gamble held". At the report's end, a land the player sealed open which nobody marched on and which is
  still theirs: **"Nobody walked into Olivespire · You left it open, and the gamble held."**, HELD over it, the land
  answering (three or more: "Nobody walked in", the names under it). A land walked into keeps its WALK-IN; one fought for,
  its battle; a column met on the road by it counts as someone coming. Proof: `test_v29m` (the players' rounds 2, 4 and 5
  sealed as they sealed them, on their kept hashes: Olivespire; Ironford, not Blackford, walked into; Warmwater and
  Ironford, not Olivespire) and probe `v29mt` (rounds 2 and 5 sealed through the warning's "Seal anyway", at three sizes).
- **The reveal says whose the attacks are** (`TurnBeats.whose`): "Orders revealed — 4 attacks · You held · Oren 4.
  Attackers leave home." (the first session's player: "ORDERS REVEALED, 1 ATTACK, and it was the player's"). Proof:
  `test_v29m`; probe `v29mt` (the reveal of rounds 2, 4, 5 and 7 as played).
- **"ONE MAN LEFT" no longer stands over a verdict** (`BattleClose.doomed`): the first session's player saw it after the
  count read 0 and "Decided." twice. A man left in the battle's last exchange who falls in it is no last stand; the
  verdict has the word. Proof: `test_v29m` (the rule); probe `v29mb` holds a guard (no "ONE MAN LEFT" visible over a
  verdict in the players' round 2); not run with the change taken out, and no kept fight is known to bring it on, so the
  guard is only a guard.
- **The title remembers the last war** (`game/ui/last_war.gd`, one call in `title_screen.gd`): "Last war · Victory on
  the Marches over Captain Oren, in 8 rounds." or "Last war · Governor Quill took the Known World, in 10 rounds. You came
  2nd of 3." in a line over the credit, from the career's own log (the first session's player: "After the ending the
  title shows only a badge"). A fresh career says nothing. Proof: `test_v29m` (the words) and probe **`v29mw`** (the line
  inside the window, whole, clear of the credit, the badge and every button, at 1440 and Large; none for a fresh
  career; the player's own record untouched).
- **A third fresh player, on this build** (player C: the Isthmus against Oren and Quill, won in round 4; their war kept,
  `wars/20261217T072920-1797492837.json`): "Nobody walked into The Gate… the gamble held" was relief; the herald, the
  capital's fall and the Fortune re-throw landed. What they tripped on, fixed:
  - **A fallen commander kept talking:** Oren, wiped out in round 1, "Ready or not, here I come!" in round 2's report, and
    "Right. New capital. Nobody panic" as his capital fell with his last land. A face that is down says nothing more but
    its fall and the ending (`leader_face.gd` `LAST_WORDS`); the taunt reads the round's own sheets, not the last round
    logged (in a round paused for a battle's call that is the round before), and only a commander still in the war
    taunts or mourns a capital (`game/ui/rival_words.gd`, peeled from `game_screen.gd`). Probe **`v29mf`** (Oren down
    in round 2, asked for a taunt and a lament, says nothing; Quill still can; red with the face's guard taken out).
  - **A scramble's outcome under the map as its battle opened** ("You are left standing with 1"): the bar names a melee
    or a scramble before it is fought (`TurnBeats.bar_words`, peeled from `game_screen.gd` `_say_beat`); the outcome
    is the battlefield's, or the card's. `test_v29m`.
  - **"100% to take Ridge" while Quill still had a man:** the bar's line says 1% to 99% while both sides stand
    (`BattleClose.live_pct`). `test_v29m`; `v29mb` holds a guard (round 2 never reaches 99.5%).
  - **A capital taken in a fight on the map is named on its card as it falls** ("You take Sunreach, Captain Oren's
    capital, with 2 left", "A capital falls!" over it), so the reckoning's painting is the payoff, not the news (both
    earlier players: "the map already showed Sunreach red"). The card's verdict steps down from 24 px to fit inside its
    corners (at Large text the long line ran into them). Probe `v29mt` (round 2, three sizes).
  - **The war's story remembers a Fortune favour that paid** ("The war, as it will be told … left out the two moments
    I'll remember"): a commander who spent Fortune's favour in a fight and won it gets a chronicle line ("You asked
    Fortune for a favour at Beacon, and got it."), one a war (`Chronicle.fortune_paid`). `test_v29m` on their kept war
    (round 4). And their other one, an assault beaten off with men brought home, the biggest of the war, when the chronicle
    has room ("At Ridge you threw 12 at Quill's 16, were beaten off, and brought 9 home.", `Chronicle.fell_back`).
  - **The near-empty "The dust settles"** passes in half the time (0.65 s) when it has nothing to say. `v29mt`.
  - Not changed: the final count's 7 against the standings' 8 (their shot caught the count mid-way: the winner is counted
    last, its "this round" still blank; the first session's `v210f` checks the finished count); the "wiped out" film's
    flag colours (an asset: see the run log's wants); words rising over the map onto land and region names ("BROKEN",
    "HELD", "NEW CAPITAL": every rising word starts at its land's point, a board-wide matter, not changed tonight).
- **A fourth fresh player, a Capital war** (player D, on 7b6fe11: the Isthmus against Oren and Quill, won with 2 of the 3
  crowns; their war kept, `wars/20261217T101525-1797503383.json`). The gamble beat again ("relief: it paid off a risk I
  had chosen myself"), the brink, the officers' call and Quill's 16 against their capital landed. Fixed:
  - **Retaking your own capital read "YOUR CAPITAL FALLS!"** (a Capital war's crown is named for its founder): "You take
    Docks back!" on the banner, "You took Docks back: your crown is home." in the summary (it read "You took your capital,
    Docks." and "Captain Oren took Captain Oren's capital, Harbor."), TAKEN BACK over the land, no film of a fall, and the
    advisor's own "capital_back" line (`CrownMoments.fall_caption`, `took_line`).
  - **The decisive defence told from the attacker's side** ("GOVERNOR QUILL FALLS BACK TO THE GATE — 8 SAVED"): when a
    player at the table holds against a rival, the verdict leads "DOCKS HOLDS: Quill falls back to The Gate, 8 saved",
    "DOCKS HOLDS!" is shouted, and the advisor has his word (`BattleClose.fell_back_said`).
  - **A rival's win over the player from the brink was cheered in gold**: it is shouted in the loss's crimson
    (`BattleClose.shout_color`).
  Proof: `test_v29m` and probe **`v29md`** (their rounds 2 and 4 played again on the battlefield, on their kept hashes,
  at 1440 and Large).
  - **The Gazette called Harbor's two fights walk-ins** ("You took three lands from Oren, every one a walk-in"): the
    paper reads a walk-in where men stood and fought as a land taken, as the chronicle has since v2.9.1
    (`WarGazette.stood_said`). `test_v29m` on their war, red on the paper as it was.
  - **Points read as the race in a Capital war** ("Governor Quill takes the lead, 5 points to 2" when the crowns decide):
    in a war won by a claim the lead and level banners say "on points" ("Quill takes the lead on points") and that the
    crowns (or the secret orders) come first; points settle only a war nobody has claimed (`TurnBeats.points_said`,
    one call in `round_beats.gd`). `test_v29m` on their round 1.
  Passed on, not changed tonight: the Gazette's "You: 11 lost" (the run log's For Alex 7); the last round's crowns
  advice; the Fortune offer under "Decided"; "PRESS ON NEAR CERTAIN 100%" overflowing its button; a bubble with no face.
- **The war's Gazette is `game/ui/war_gazette.gd` and `war_gazette_page.gd`** (were `gazette.gd`, `gazette_page.gd`):
  the 12-10 Gazette waiting on Alex has its own `game/ui/gazette_page.gd`, and the two would have collided at a merge.
- **`tools/playbox.sh`:** two boxes started at the same moment both took display :90 and the two players drove one war
  between them without knowing it (the "vanished" war, the double clicks, a war "starting on its own"). The X server now
  picks a free display itself (`-displayfd`).

## v2.9g — 10 Dec 2026: The Gazette (a cloud run's lane, branch claude/concurrent-gazette-1210)

<!-- v2.9g gazette: begin (its own section, so it merges beside v2.8.8 and v2.9) -->
Presentation only: no rule changed, nothing in `engine/`, new games are still rules 25, and every kept war replays as
it was (`tests/test_v29gz.gd` replays the 9 Dec war with the Gazette on and off: the same 6 hashes, the same 3 pages).
Pitch 5 of the run's pitch book; the owner: "love the gazette interested to see how that turns out in concurrent."

- **The front page.** After a round with a big moment, the round's report opens under a broadsheet: the masthead (*The
  Gazette Extraordinary*), the round for a dateline ("Round 4 of 12 · The Known World"), one headline in the paper's
  voice ("An Open Door at Lagoon", "Dad's Capital Lost", "No Crown for Commodore Hask"), the engraving for the kind of
  moment, and two lines of copy: the moment's sentence, then the round's next moment ("Elsewhere: …") or how many lands
  changed hands. It holds 2.2 s of the wall clock (read every frame, as the phase banner is: a timer came out 1.9 s on the
  slow box) and goes; one click or one key puts it away sooner and does nothing
  else (not the report's Continue, not the voice's skip). It speaks no line: a voice the round starts plays under it,
  its paper's rustle stays quiet while one does, and the faces' bubbles wait under it (group `veil`). At most one a
  round; a quiet round prints nothing. It stands aside in the tutorial's war. **On for new players** (Settings: "The
  Gazette after a big round"): it is a moment of the kind the owner asked for, and it costs a player at most a click.
- **What it prints, and the bar (`tools/study/gazette_rate.gd`, AI wars through the session, the Known World, standard
  length, four commanders, weather on, 20 wars, 160 rounds).** It reads the round's story (`engine/story.gd`, read off
  the report's events) and its weather: nothing else, so it prints nothing a player couldn't read in the report, never
  a sheet and never a secret order (a claim by Secret orders prints "every order of the campaign carried out", not what
  they were). Every kind of moment printed, the first cut printed a page in **90%** of rounds: walk-ins happen in 62% of
  rounds, capitals fall in 32%, a storm stands between two commanders in 37%. So:
  - the war's own news prints whoever it touched: a claim to the war made, a claim broken, a commander put out;
  - the rest (a capital taken, a walk-in, a battle won or a land held against the odds, a region taken whole from a
    rival, a storm closing a crossing between two commanders' lands) prints only when a commander at the table is in
    it, and not in the round after a page (`Gazette.printed_before` reads the war's kept story, so it's the same on a
    replay);
  - biggest first: a claim, a commander out, a capital, a claim broken, an upset, a walk-in, a region, a stand, a storm;
    a tie to the bigger column, then to the first told.

  With those, **42%** of rounds print a page (67 of 160; 1 to 5 pages in an 8-round war): 16 commanders out, 26
  walk-ins, 12 storms, 10 capitals, 2 upsets, 1 stand. The headline is one of three a kind, chosen by
  `Rng.derive_stream(match_seed, round, "gazette")`: the same war prints the same pages.
- **The engravings: a review batch, nothing installed.** `tools/ludo/v29g_content.py` wrote `v29g_gazette`: two takes
  each of ten engravings (walk-in, capital, claim by the crowns, claim by orders, claim broken, commander out, upset,
  stand, region, storm) and the masthead's ornament, each in its own prompt style (a steel engraving of 1810, black ink
  on cream; the house style is an oil painting). Accepted takes go to `assets/art/gazette/<kind>.webp` with the batch's
  Install action. Until then, and for any rejected, the page draws its own plate: double rules, hatching, a burst of
  engraved rays, and a cartouche naming the place (`gazette_page.gd` `_Plate`).
- **The code's footprint**, for the merge: new files `game/core/gazette.gd` (the picker and the words: no Node, no
  autoload), `game/ui/gazette_page.gd` (the screen), `tests/test_v29gz.gd`, `tools/shots/v29g.gd`,
  `tools/study/gazette_rate.gd`, `tools/ludo/v29g_content.py`. One call in the round's report flow: `game_screen.gd`
  `_on_phase`, the `RECAP` branch, after `_maybe_defeat_notice()`: `GazettePage.offer(self, session)` (and its
  preload). One key in `settings.gd` (`gazette`), one row in `settings_panel.gd`, one How to Play page ("The Gazette",
  after "Reading the map"), and `tools/probe.gd` turns it off for every older probe (`v29g` turns it on), so no front
  page lands over their reports.
- **Proof.** `tests/test_v29gz.gd` (34 facts): each kind's page, headline and copy; a quiet round; the biggest moment
  wins; the bar; the same war twice, the same pages; a round whose events carry a secret order, and a whole
  Secret-orders war, print no order's words (every word on a page is the Gazette's own or a name on the board); the
  kept war replaying with it on and off. Probe `v29g` (26 facts, at 1440×900, through the report's own hook): the page
  over the report naming the land, its copy, the drawn plate, gone after its hold by the wall clock with the report
  still up, Space then going on with the report; a quiet round; Dad's capital at Large text, the page whole on the
  1252×783 screen, one key putting it away and nothing else; a claim broken the round after a page, put away by a
  click on Continue that doesn't go on; a walk-in waiting the round after a page; nothing with it off or in the
  tutorial; the settings panel at Large text with its new row, Done still on the screen. Screenshots in `docs/v29/gazette/`.
- **Not checked here:** nobody on the run can hear (the rustle under a voice), the box has no GPU (the page is drawn
  in software), and whether a broadsheet every two or three rounds is a delight or a delay is the owner's to judge:
  `docs/v29/cloud-run-1210-gazette.md` ends with his questions.
<!-- v2.9g gazette: end -->

## v2.9.4 — 17 Dec 2026: the bugs lane (B-019 to B-027, the playtester's nine against bb21007)

No rule changed; no engine file touched: new games are still rules 25, every kept war replays as it was. The run's log
(what was reproduced how, what stayed red, what was never verified, questions for the owner) is
`docs/v29/cloud-run-1217-bugs.md`.

- **B-019** (order log repeats "Attack ordered"): already fixed in v2.8.1 (`order_attack` opens the existing order's card and
  logs nothing; `set_attack` keeps a lowered column). Re-run: probe `v28b` green, 8 facts, 4 of them naming B-019.
- **B-020, B-024, B-027** (stale probes): v16 (K9 made the roster say "4 cards (3 turning in)"), v27s (the credit's
  version follows the project's), v28f (the Charge item reads "⚔ Charge") now state what the screen says.
- **B-021** (capital guard eats a press): the guard is 800 ms *or* fewer than 2 frames since the card opened, so a
  box drawing a frame a second no longer lets queued clicks through; v18 and v29rc press at once (eaten) and wait it out.
- **B-022** (the tutorial's lesson order): the advisor's threat lines in rounds 1 and 2 of the designed war no longer
  say "dug in" (round 3 teaches the shield); v23's stop fact is the one v2.9.1 (F4) made true: the stop comes every
  turn a sheet leaves a land open, so round 4's stop is by design (first stop round 2, never two in a round).
- **B-023** (v24m after skipping the film): a probe bug: the probe held the film's clock at "just started", so its
  `skip()` fell inside the cutscene's first 350 ms; v24m now waits for the war's music, the tent's sounds and the
  draft title. The game is right.
- **B-025** (the Road's dispatch off the window at 1440×900 Large): `tour_screen.gd` closes the page up to fit.
- **B-026** (v27v, v28v after the report rewrites): the report says "…, marching from Cairn." and "…; Dad lost 6.";
  the probes look for the lines that open with the old words.
- **B-028** (from the moments lane's fresh players, the camera stuck on a battlefield after Skip): reproduced by
  probe `v29s`: a Skip pressed as a land battle's field closes left the map camera swooped down on the fight
  (zoom 1.70 against 0.61, 942 px away), on every timing tried. `map_board.gd` `restore_view()` returned at once when no
  home view was kept (`keep_home` keeps one only where the land's camera is on), though `swoop_to` had moved the camera;
  it now brings the camera home (`_swooped`). Proof: v29s, seeds 41 and 7, Skip at -, 0, 0.15, 0.4 and 0.9 s.
- **The probe pacer** (`tools/probe.gd`): `steady()` gives the step it promises on a slow box (it gave a 240th of what it
  said at two frames a second), and v28f's replay loop stops after a pair when a box is that slow.


## v2.9.3 — 11 Dec 2026: the release candidate (the exported game, proven in every mode)

No rule changed: new games are still rules 25, every kept war replays as it was. The run's log, its questions for the
owner and what was never verified are in `docs/v29/cloud-run-1211-rc.md`.

**The exported game, not the editor (Part A):**
- **The Mac build could not be made.** `--export-release "macOS"` stopped at "Cannot export for universal or arm64 if
  ETC2 ASTC texture format is disabled": `./scripts/export.sh` had never built the Mac zip. `project.godot` switches
  `textures/vram_compression/import_etc2_astc` on. The game has no VRAM-compressed texture (every texture is lossless;
  `.godot/imported` holds no s3tc file), so nothing is reimported and the packs are the same size. Proof: the export
  ran (544 MB, ad-hoc signed by Godot's own signer, not notarized) and its pack passed the smoke.
- **A Linux preset** (preset 2), to run the exported game on a Linux box (the playtest bot's kind).
- **The builds say their version:** the presets' version fields are blank, so the Mac's Get Info and the Windows
  file properties carry `config/version` (they said 1.0 and 1.0.0.0 beside a title that said 2.9.2).
- **`scripts/export.sh`** builds every preset in one command (or one), into `build/` or `BUILD_DIR`, checks first
  that every map's data image imports as Keep File, and prints each build's size and sha256. `--smoke` runs v2.3's
  smoke (`tools/export_smoke.gd`) inside each build's own pack: 16 facts in each of the three (8 maps). `--walk`
  walks the four ways to play in the exported Linux game (`tools/modes_walk.gd`).
- **`tools/modes_walk.gd`:** a Capital war, Secret orders, the Road and hotseat, each on a fresh user folder: started
  from the title as a player starts it, three rounds, left from the pause menu, closed, opened again, continued, one
  more round. Silent (the master bus muted), films on.
- **`tools/playbox.sh`:** the exported Linux game on a screen of its own (Xvfb 1440×900) and a user folder of its
  own, played through screenshots, clicks and keys: how this run's fresh players played the build.

**The fresh players (Part B), each on the exported Linux build through `tools/playbox.sh`.** The Capital-war player
(36 minutes: the draft, the capital moved, two rounds; no crash) found, among things Night 2's rounds had already found:

| | Reproduced | What changed | Proof | Planted fault |
|---|---|---|---|---|
| C1 | The Advisor's plan chip showed as an empty red outline while the plan was open (shot 058) | The parchment chip had only a normal and a hover look; pressed, it fell back to the bar's dark chip under its dark ink. Pressed is parchment too (`command_bar.gd` `_parch_chip`) | `v29rc` chip: held down by a real press, parchment (luminance 0.81) under ink (0.23), at both sizes | the change stashed: luminance 0.08 under 0.70, red at both sizes |
| C2 | "…rmies storm it at once" under Captain Oren's face (shot 075, a melee of three) | The line keeps between the faces actually there (`BattleTheater.sub_room`, clear of a second face beside the lead), and wraps there when 14 px won't hold it | `v29rc` melee: 16 px on one line at 1440, 14 px on two at Large, clear of both faces | stashed: 20 px from x 338, under the face that ends at 390; red at both sizes |
| C3 | "ROUND 2 OF 8 — Regroup phase" straight after round 1's report (shot 086); How to Play makes the regroup a round's last phase | The plate names the round just fought over its regroup (`round_played`), and the pause says a war left there comes back "to this regroup, then round 2" | `v29rc` regroup at both sizes | stashed: "Round 2 of 8", red at both sizes |
| C4 | A land's tip still said "Empty" after it was claimed under the pointer (shots 039, 043; round 11's #15 too) | The tip of the hovered land is said again when it changes hands or men while it is up (`game_screen.gd` `_tip_watch`) | `v29rc` claim: Lantern's tip, "Empty", then "Dad · 0 armies + 1 in the garrison" | stashed: "Empty" both times, red |
| C5 | "Skip battles didn't make it faster" (round 11's #12 too): it puts the battlefield away, and the round's fights still left play out on the map's report | The words say so (the chip's tooltip, Auto-roll's, the hint over the strip). Whether it should end the report is the owner's (see the run log's questions) | `v29rc` skip | stashed: "settles the rest of the round", red |

Not changed, and why: the counts on the token, the card and the warning (the token's big number is who can march;
round 11's #7, said in the tip since v2.8.7); clicks a few seconds late and the slow report (this box draws about a
frame a second); the faint panel under Quill's box (a toast caught fading); "Attempt to disconnect a nonexistent
connection" twice at launch (Godot's, before any of the game's code). The advisor's plan in a Capital war says nothing
of the crowns: a question for the owner, not built.

The Secret-orders player (the whole war, four rounds: Quill won by holding his mission a round; no crash) on the
build with C1–C5. Their war is kept (`wars/20261211T081404-1796977730.json`) and replays to its hashes:

| | Reproduced | What changed | Proof | Planted fault |
|---|---|---|---|---|
| S1 | "17 sent at 3 in Sound, 10 fell, and the report doesn't say how" (shots 092, 094) | The replay: Quill put 3 more in before the battle (17 against 6, five firing at a time). The battlefield's first line says so since v2.8.4 (J3), but this battle was skipped. The report's line says it too: "17 against 6 (3 there when the orders were written; Governor Quill put in 3 more)" (`Recap.taken_said`) | `test_v29f` S1 (round 4 of the kept war, and a land that held what the orders saw says only its numbers) | `recap.gd` as at e86cd5a: S1 red |
| S2 | On the report of the round that ended the war: "Break it next round… Unbroken, the war ends with the next round" (shot 094) | Once the war is won, the claim's panel stands down (`objective_plate.gd`) | `v29rc` claims: the kept war at round 4's orders, Quill's claim up; the war won, gone | as at e86cd5a: "still up", red |
| S3 | The ending's chart: "Governor Quill" and "Captain Oren" by the 8 line, their lines ending at 5 and 6 (shot 096) | A name ended 8 px short of its line's last point and a card mark there starts 9 px short, so they touched by a pixel and the names climbed off their lines. They end 12 px short | `v29rc` chart: each name within 10 px of its own line's end, with the player's numbers and the +4 mark | as at e86cd5a: Oren's name 38 px off, red |
| S4 | "Each land takes up to 2 × (1 + your lands touching it)" at deployment, and "1, plus 1 for each land of yours touching it" in a round (shots 045, 071) | Both are the rules; the deployment's says it is twice a round's | `v29rc` deploy | — |
| C4 | The claimed land's tip "Empty" again (shots 037, 038, on the build that had C4) | Not reproduced on that build by hand: two claims under the pointer in a playbox of its own, each tip said "You · 0 armies + 1 in the garrison" at once. The player played while two walks and a probe loaded the box; their shots most likely caught the frame before the tip was said again. Hardened anyway: the tip follows the land it was drawn for and the world it reads (`board.world`), not the board's hover | `v29rc` claim, now on the land in 3D, claimed by a click | — (the old tip passes this fact; see the run log) |

Not changed: the advisor's plan didn't plan the surge that would break Quill's claim (an idea: question for the owner);
the surge card shows no odds (a new readout: question); input lag and the card moving under a slow click (the box); the
advisor's own plan stopped at the seal (round 9's ruling A); the dice and names over the claiming map (round 11's #15).

The Road player (Posting I, First Command, won on points 6 to 5, bronze; Posting II opened; no crash). Their war is kept
(`wars/20261211T093917-1796982476.json`):

| | Reproduced | What changed | Proof | Planted fault |
|---|---|---|---|---|
| R1 | "5 battalions have been placed in Docks" with 6 placed, and so on: the log one placement behind (shots 020, 025, 029, 052) | A second recruit on the same land rewrote the log's last line in place, and the bar drew it only at its next refresh. It is drawn at once (`game_screen.gd` `place`) | `v29rc` log: three on one land, one click at a time, "3 battalions…" at once, both sizes | the refresh taken out: red at both sizes |
| R2 | "If Neutral marches on Docks this round, the columns meet on the road first" (shot 031) | A neutral land never marches: the card doesn't say it may (`order_card.gd`) | `v29rc` neutral: the card on Peak says it held by Oren, not held by the neutrals | — (not run red) |

Worked from the replay and not a fault: the Gate's shield at 1 while the others went to 2 (the Gate was taken in round 1;
its garrison started at 0 and dug in to 1; "18, +4 recruits, then +1 fresh: now 23" is the token's 22 and the shield's
1). Not changed (the box: under 7.5 frames a second Godot gives a frame 0.13 s, so a 3-second note stood some 25 s): the
"can take at most 6" note over the Harbor card, the tie banner over dice already thrown, NEXT clicked through a phase
that had turned. Questions for the owner: Posting I's Oren never attacked a player who left nothing open, so its silver
and gold could not be earned (the run log, question 8).

The hotseat player (Anna and Bert, two people at one computer, with Governor Quill: the claiming, the deployment and two
rounds through every cover; no crash):

| | Reproduced | What changed | Proof | Planted fault |
|---|---|---|---|---|
| H1 | **The advisor's log told the next player what the last one did in secret**: "4 battalions have been placed in Crest" and "Attack ordered: Steppe → Reef with 5. Orders sealed." under Bert's map, Anna's own (shots 039, 051, 043) | When the cover passes the computer on, the log goes with the commander who wrote it, and so do the toast, the land's tip and any note over the map (`GameScreen.hand_off_clear`) | `v29rc` hotseat: Anna's placement in her log, none of it at Bert's cover | the clear taken out: "1 line left", a note of hers standing: red |
| H2 | "Full: 2 at most" from Anna's map over the cover (shot 038) | The same (the notes are in a group the hand-off clears) | `v29rc` hotseat (the note) | as H1 |
| H3 | "Peak to Pass, 7 sent: 3 fell, 4 came through" beside "Bert held Pass against Anna … (4 fell back to Peak)" (shot 084) | A column beaten off says it fell back: "3 fell, 4 fell back to Peak" (`Recap.columns_said`) | `test_v29f` H3 (beaten off, fell back whole, and one that took the land still "came through") | — |
| H4 | "Your rivals marched 3 soldiers" when Bert alone had marched 8 (shots 073, 075) | It counted only the computer's commanders; it counts everyone's but the one planning | read in the code; not probed | — |

Not changed: a war sealed with no attacks asks nothing (a new stop: question); the claim banner over Pass (round 11's
#15); the slow battles and the second clicks (the box); the deployment's caps (correct, and since S4 said as twice a
round's).

The second round of players, each on a build with every fix above (the stop rule: a new player per mode after its fixes):

| | Reproduced | What changed | Proof | Planted fault |
|---|---|---|---|---|
| H6 | **A second secrecy leak (hotseat player 2):** Anna's seal left "WALK-IN?" rising over her Keep, and it was still over Keep on Ben's map after the cover (shots 054, 055); Ben took Keep | The hand-off clears the words rising over the map too (`board.fx`) | `v29rc` hotseat: the seal's word over Anna's land, none at Bert's cover | the clear taken out: red (as H1) |
| H7 | The battle report everyone watches opened under the last sealer's own log ("Attack ordered: Steppe → Reef with 6. Sealed as warned: Pass still left open.", shots 060–064) | In hotseat the report starts with the log cleared (`game_screen.gd`, CINEMA) | `v29rc` hotseat: the report opens with none of Bert's lines | — |
| H5 | "Marsh: 12, 8 marched out, 3 fell" when nobody attacked Marsh: the 3 were reserves called up into the fight at Shoal (shot 086) | A land's line says the reserves called up from it: "1 called up as reserves" (`Recap.men_said`) | `test_v29f` H5 (round 10's kept war, round 4: Cape's reserve for Oasis) | as at 6e681e3: "1 fell", red |
| R3 | "96% to take Docks", then "Captain Oren held Docks against you, 8 against 10; you lost 10", the battle skipped (Road player 2, shots 080–084) | The held line says what the orders didn't see, as S1's taken line does: "(5 there when the orders were written; Captain Oren put in 3 more)" (`Recap.grew_said`) | `test_v29f` R3 (their kept war, `wars/20261211T112746-1796988857.json`) | — |
| C4′ | **The claimed land's tip, stale again** (Road player 2, shots 016, 019: Ridge red, its tip "You hold 1 of 3 … Empty" through Oren's next pick; hotseat player 2's shot 032 was a click not yet landed) | The tip no longer guesses what changed: while it is up, every 20 frames it says its land again from the board, if the words differ (`_tip_watch`). The first form (C4) passed every probe and four claims by hand and still failed two players | `v29rc` claim (on the 3D land, by a click) and a new fact: men changed under the tip with no event and no signal, the tip follows within 45 frames | the check taken out: both claim facts red |

Not changed: Skip battles (question 4); lands that look as if they touch on the land (a board highlight of a land's
neighbours is a new readout: question); "March: Vale → Marsh with 8" after the march was cut to 5 (the log is what was
ordered; the march's card shows the count); the panels that move under a slow click and the long waits (the box); "You
take The Gate · Decided" before the spoils (the battle's own two parts, as designed since v1.12).

The second Secret-orders player won their war in round 4, holding Midsea and Westreach a round: **nothing broken, nothing
that stopped them** (their war is kept, `wars/20261211T125620-1796993922.json`). One line fixed: on the report of the round
that won the war, their order still said "Hold it through the next round's end"; once won it says "held through the
round's end: the war is yours", and the crowns' panel the same (`v29rc` claims, on their kept war). Not changed: the
order dealt after the claiming (How to Play says so; a line at the claiming would be new words for the owner to weigh:
question), "Pick the best set" lighting one card (the code picks the whole set; lagged clicks toggled cards here).

The second Capital-war player (three rounds, stopped at the limit; no crash; their war is kept,
`wars/20261211T125619-1796994469.json`):

| | Reproduced | What changed | Proof | Planted fault |
|---|---|---|---|---|
| C6 | "Throne to Keep, 3 sent: all 3 fell; Vale to Keep, 2 sent: 1 fell, 1 came through" when the two stood as one front in the scramble after the melee and all four fell (shots 112–117) | The replay: the scramble joins a commander's columns into one front (`fromIds`); the report matched fronts by their first land only. A joined front's survivors are shared among its columns (`Recap.columns_said`) | `test_v29f` C6 (round 3 of their war) | as at 44478e3: "1 came through", red |
| C7 | "Governor Quill holds 2 of the 3 crowns that win … Take one back this round, or the next round is the last", round after round, when the third crown was theirs and out of his reach (shots 102–109) | The advisor says what one more crown does: "One more, held as a round ends, makes a claim, and a claim held a round wins: take one back, or keep the rest out of reach" (`objective_plate.gd`) | read in the code; not probed (no staged Capital war in the probe) | — |
| C8 | "ONE CRTHE BATTLESICTORY": the crowns' news, still crossing the map at the seal, under the report's first banner (shot 109) | It goes when the planning does (`ObjectivePlate._on_phase`) | `v29rc` banner, both sizes | — |

Not changed: the report's Skip ▸▸ settling the player's own battles too (it is the report's skip, said on the chip; the
battlefield's Skip is question 4's); the board not showing which lands touch (question); "Advisor's pick" claiming at once
(the hint says the dial picks it); the seal's stop quiet in round 2 (the stop judges the sheet, round 9's ruling A).

**The voice audit (Part C), the signal half:** `tools/voice_audit.py` checks every shipped line (229) against its own
script: a listening model's transcript (Gemini flash), clipping, silence at the head and tail, loudness against the
voice's median, pace against the words. Flags only; nothing replaced. The listening half did not run: the environment's
Gemini key is saved under the wrong header (the run log, Part C). `docs/v29/voice-audit.md` lists the 6 signal flags
and says plainly that the words were not heard. The checker's proof (`proof`: twenty clean lines, five damaged copies)
flags 3 of the 5 and none of the 20 on signal alone; the truncated and spliced copies need the words.

**The third hotseat player's privacy item (H8):** after Ben sealed, his advisor's last words to him ("Take Rift and all of
The Spine is ours") stayed in the advisor's box into the battle report Anna watched (shots 074, 075). In hotseat the
report opens on words for the table (`GameScreen.HOTSEAT_REPORT_SAID`), and the report's own captions follow. `v29rc`
hotseat: the box at the report no longer holds the advisor's words to Bert. A fourth hotseat player is playing it.
The fourth hotseat player played it: "Two people could play this side by side without seeing each other's plans: the
cover screens work, and the rival's fresh recruits stay hidden."

**The third Capital-war player's trap (C9):** three quick clicks on Throne at deployment, to place recruits, and the
capital moved from Marsh to Throne unasked (shots 046–052): the land's card opened under the pointer, and a click meant
for the land pressed "Make this our capital". A press within 0.8 s of a click on the land is now that click
(`LandCard.CAPITAL_GUARD_MS`), and a change is said aloud ("Cape is our capital now, not Cairn. Open Cairn's card to move
it back."). The log's own line had said " is our capital." with no name since it was written (the card's land was
cleared by the refresh before the line read it); it names the land now. `v29rc` capital: a press at once leaves the
crown; a later one moves it and says so.

**The claims banner (C10):** every round since round 11 had a player who could not click Pass or Keep under "YOU — CLAIM
A LAND" (five in this run). The banner lets clicks through to the land. `v29rc` claim: Pass, under the banner, claimed
by a click through it.

**The fourth Capital-war player (C11):** "ONE CROWN FROM VICTORY" stood over Vale, Wold, Marsh and Throne for 90 s, through
a click, as round 2's recruits waited (shots 090–093): its fade counts game time, which a slow machine stretches (a
frame here is 0.13 s of game time however long it takes). It goes after 5 s of real time, or at the first click
(`ObjectivePlate.CROWN_BANNER_MS`). `v29rc` crown news. Not changed: Skip battles settling their own assault too (the
fourth player to read it so: question 4, now with four players behind it).

## v2.9.2 — 10 Dec 2026: round 10 (a second-evening player's full war on aae5367)

Words and the screen only: no rule changed, new games are still rules 25, every kept war replays as it was. The war is
kept (`wars/20261210T094427-1796896595.json`); `tests/test_v29d.gd` (10) replays it to the rounds the player asked about,
and probe `v29b`'s new part `kept10` opens it as a Continue at both text sizes. Every number the player could not square
was worked from the replay first: in each, the game's number was right and the words left something out, except one
that was the report's own arithmetic (F3, round 5). None is a game bug.

| | Reproduced | What changed | Proof | Planted fault |
|---|---|---|---|---|
| F1 | "Assault on Reef: you attack from Steppe": your army stood on the right, under Oren's portrait, his on the left. The landing's sea spots pulled the frame's centre out to sea, so the field's left-or-right test (against that centre) came out wrong | `LandField.spots_for` ranks the two sides by where the two armies stand (`_army_at`), not by the frame's centre | `v29b` kept10 F1: round 2's Reef battle at both sizes (your army at x 751, his at 1000); "F1 every ground": every land of the map staged as a battle, assault and landing, each army on its portrait's side (94 battles) | the test against the centre: round 1's Reef red at both sizes ("You's army (left portrait) at x 689, Captain Oren's (right) at x 439"), and "every ground" red on 10 and more grounds (Wold from Shoal, Throne from The Strait, Steppe from Reef…) |
| F2 | The round report ended "…and 15 more" and nothing opened them (the sets Quill traded in round 5 were among them: F5) | Every line is in the report, in a scroll that holds what fits in 1440×900 at either text size, with "N more lines below: scroll for them" under it while any are | `v29b` kept10 F2 at both sizes (25 lines; 12 and 16 below the fold at 1440×900 and Large) | the list cut at 11 as before: "the round's report holds all 25 lines" red at both sizes (12 in its list) |
| F3 | Round 4 "took Oasis 9 against 6" beside "Cape to Oasis, 8 sent"; round 5 "took Keep 11 against 8" beside "9 sent: 7 fell, 2 came through"; round 6 "held Keep 6 against 9" beside "4, +2 recruits, +1 fresh, 5 fell: now 2" | The replay: the officers called up reserves from home (1 from Cape, then 2), and the fresh man joins after the battles. The words say so ("9 against 6 (8 marched, and 1 reserve called up from Cape)", "9 sent and 2 reserves called up: 7 fell, 4 came through", "5 fell, then +1 fresh to the garrison"). "2 came through" was wrong: the line took the reserves away from a count that held them | `test_v29d` F3 (rounds 4, 5, 6) | `recap.gd` as at aae5367: all three red ("9 against 6" with no reserve, "2 came through", the fresh man before the fall) |
| F4 | Round 2: the strip said Oren "could bring up to 15 against Reef", the plan and the seal 9. The 15 counted Lagoon, the land Reef's column marched on; the 9 (`walk_ins`) leaves it out. Round 8: Cape fell to Quill's 14 against its 3, unflagged: not a walk-in, since with its 8 home it would still have fallen (11 against 14 and more) | The strip says both, each for what it is (`Counsel.threat_said`: "could bring up to 9 against Reef from Sound; counting Lagoon too, the land our column marches on, up to 15"). The plan names a land it marches out of that could fall either way (`Counsel.at_risk_either`: "Cape could fall whether its column goes or not…"). Round 5's Sound was never marched out of (red's only column was Pass to Keep) and its 15 against 13 is under the advisor's threat bar: not a plan omission. And in every round of the war the plan names every land `walk_ins` says it leaves open | `test_v29d` F4 (round 2's sentence, round 8's Cape line, all eight rounds' plans) | `threat_said` giving one number: "the strip's 15 and the plan's 9…" red; `at_risk_either` finding nothing: "Cape … the plan says it could fall either way" red |
| F5 | Quill's +8 in round 6 after "4, 6, 8" on the cards screen and the player's own +4 in round 5 | The replay: Quill traded in round 5 too, at that round's price (4), and both sets counted, so the next was 8. The report says so after the round's last trade ("Two sets were turned in this round, each at this round's price; the next is worth +8"), and the cards screen's rule says sets in one round pay that round's price | `test_v29d` F5 (both 4s in round 5, the line once, Quill's 8 in round 6) | `recap.gd` as at aae5367: the line red |
| F6 | After Go back, the second SEAL went straight to the battles | Said as it goes: "Sealed as warned: Keep still left open." on the log (`SealWarning.seen_said`; the word over the land, added here, was taken out in round 11: F9) | `v29b` plan, "after Go back the second seal goes through and says so" at both sizes | the line not said: red at both sizes (the log's last line was the order) |
| F7 | The last round's reckoning: "✦3 in hand: after an exchange that goes badly, throw it again" | On the war's last round: "✦3 in hand, but the war ends with this round: there is no battle left to throw again" (`Moments.favour_said`) | `test_v29d` F7 | — |
| F8 | "24 beats 21" over the skip hint (shot 080); "WALK-IN?" over Keep's token (shot 144); Settings' open Battle scenes list over the rows below (shot 102) | A plate hangs above the hint over the strip while it is up (`BattleTheater.foot_top`); the rising words start above the token and its chips (`MapBoard`, `drawn_fx` for the probe). Shot 102 is the dropdown's own list, open: unchanged | `v28h` "F8 (v2.9.2): the plate stands clear of the line over the strip"; `v29b` "the seal's WALK-IN? rises clear of …'s token" (from where it starts, against the token and its crest) at both sizes | the plate's foot without the hint: "the plate stands clear…" red (1 over it); the words starting 34 px up as before: "WALK-IN? rises clear" red at both sizes |
| F9 | "…Governor Quill is owed for it": what it would cost was never said | Said where it is said: "half what that exchange was worth goes on their Fortune ledger, toward a favour of their own. It costs you nothing more than the favour." The Fortune button's tooltip says it before the choice (rules 22 and later) | read on the screen only: not probed (no staged Fortune call with an owed side) | — |
| ✕ | "The red circled ✕ marks are never explained" | They are the fate marks (a column thrown back), with a tooltip under the pointer since v2.8.1 (`v28p` F9) and a line in How to Play's "While you plan". That line now calls the cross a ✕, as he saw it; the page was also trimmed by a line (`v28l` L1 found "Reading the map" 21 px past the foot under a posting's note) | `v28p` F9 (unchanged) | — |

**Also in this version, on the director's rulings of round 9:**
- `scripts/probes.sh`: a probe may declare its own budget in its first 40 lines (`## probe-secs: N`); the longer of that
  and `PROBE_SECS` wins. `v23` declares 5400 (it was still in round 5 at 2700 s on a loaded four-core box, its own stall
  check quiet). Proved: `v201` with `PROBE_SECS=20` was killed at 20 s; with a declared 600 it ran to the end (228 s).
- The ORDERS→SEAL double click: the dial takes one press in 600 ms (`command_bar.gd` `_Dial.SEAL_GUARD_MS`). `v29b`'s
  "a double click on the dial … does not seal" sends the two clicks as real mouse events in one frame: red before the
  guard (the round sealed, phase CINEMA), green after, at both sizes. `v26` waits 0.7 s before its own seal click.
- Speech bubbles over fly-overs: a commander's bubble hides while his face is hidden or faded out
  (`LeaderFace.face_shown`), and comes back with it. `v29b` battle, "a commander's words go when the battle's faces
  fade, and come back with them", at both sizes; red with `face_shown` always true ("faded true").
- The Road's postings no longer say "left empty" where the tally counts any land its owner marched out of: "is left
  thin", "Walk into three lands marched out of", "walked into lands marched out of".
- `v23`'s round-1 fact expected round 8's old words ("That was a walk-in"); it takes either name now.

**Round 11 (a cautious player on e57270a, `docs/playtests/1210-round11.md`): words and the screen, fixed so far:**
- **The report's list was 3 lines tall from round 2 on** (shot 072, "13 more lines below"; the scrollbar dragged
  back to the top). Mine, from round 10's F2: the panel queued the last round's lines for deletion, and the new
  list measured a box that still held them. They are taken out at once; "N more lines below" keeps its place
  (showing and hiding it moved the box under a drag); the wheel moves about two lines a notch. `v29b` kept10: "the
  report shown again on the same panel keeps its list as tall".
- **The figures at the dice table's ends wore the model's own coat** (the foot red, the horse blue) on a plinth in
  the side's colour: two players in a row read the coat as the side. Each figure is cast in its side's colour.
  `v29b` battle "pieces".
- **"With the 5 reserves thrown in: likely, 93%" after "Fall back if it turns"**: under that order, or To the last
  man, the officers never call reserves (`Combat._judge`); the line is shown only under the orders that can.
  `v29b` plan "reserves".
- **The skip hint over the plates again** (shot 083): round 10's fix lifted a plate hung while the hint was up; here
  the hint came up after the plates. Plates on the rail are lifted while it is up (`BattleTheater._lift_plates`).
  `v28h` "plates already on the rail stand clear when the line comes up after them".
- **Reserves called up under "Officer's judgment", which the player never chose:** the card's line under the order
  now says it is the order every new column starts with ("Officer's judgment, the order every new column starts
  with: Calls the reserves when they'd swing it…"). Which order is the default stays the owner's. `v29b` plan "reserves".
- "You and Captain Oren tie — they throw again" said "they" of the player: "— BOTH THROW AGAIN" (ALL for three).
- "Round 2: You took 1, lost 0" with 3 men fallen: it counts lands, and says so ("took 1 land, lost 0 lands").
- Settings: "Enemy ceilings (≤)" lost its "≤)" under the pointer and said nothing on hover: "Enemy ceilings", and
  both map switches say what they draw.
- **"You held Shoal against Captain Oren's two columns at once, 11 against 11"** (round 6, shot 117) and Shoal stood at
  3 + 1 next round: a melee held never said what it cost. It does now, as an assault held has since round 9 ("; you
  lost 7"; the columns of yours that went in and didn't fall back, when you were the one storming). `test_v29e` F3, on
  round 6 of the kept war (`wars/20261210T124851-1796907404.json`).
- **"Won the scramble for Haven" never said what a scramble is** (round 5, shot 099): the line says it ("…: its
  defenders fell, and the columns left standing turned on each other", or "it stood empty, and both marched on it at
  once"). `test_v29e` F8.
- **The plan's "94% against the 2 there" at Haven** (round 5) while Oren's men stood beside it: where a third
  commander's men stand beside the land, the plan's line says what the chance hangs on ("…: 94% if he doesn't
  reinforce, and if nobody else marches on it"). `test_v29e` F8 (Haven, and no land without a third neighbour).
- **The order card under Officer's judgment** says, on the card at rest, that his officers may send men beyond the
  slider: "If it turns, your officers may call up the 1 still in Crest, beyond the slider (the order is under More)",
  shown when the order calls reserves, the land keeps some and the target is held. (Until 77cf563 the words were only
  under More, which round 11's player never needed to press: the director's window found it.) `v29b` plan "reserves":
  at rest, More folded, the line under Officer's judgment and not under To the last man or Fall back, the card inside
  the screen at both sizes; seen red with the line switched off.
- **The recruit cap was said only when he hit it** (round 6, shot 103): the plan's recruits line marks a land it fills
  ("1 on Shoal (all it can take)") and gives the rule once. `test_v29e` F6.
- **"STALEMATE?" over the report's first frame** (round 2, shot 071): round 10's "SEALED AS WARNED", risen over the
  land at the seal, rose on into the muster frame and read as a result before any battle. The log alone says it now
  (F6 above), and the report starts with no word left rising from the planning (`Cinema.play`). `v29b` plan "no word
  rises over the land into the report". The "CAPTURED" in the same shot is not explained by this; not reproduced.
- The Rules dialog's Weather row read "Fair skies" beside a help that described storms (shot 011); the Charge row the
  same. Both helps begin "When on, …". Not run windowed (the dialog's fit at 1440×900 is unchecked here).
- **The Fortune line over a battle ran off both edges** (shot 111): round 10's words for "owed" were the whole
  tooltip's, and told the one owed "it costs you nothing more". Over the battle it says "— you are owed for it: half
  its worth, toward a favour of your own"; the Fortune button's tooltip keeps the whole of it. `v22`'s fact "in a
  line that fits between the faces" covers it (not run windowed here).
- **"Fortune for me was never offered"** (finding 11): in round 1 the engine did offer it, on the exchange that ended
  Peak's defence (shot 058), and his sheet answered it "let it stand": the offer came up on the same big dial he had
  been pressing to go on, which then read LET IT STAND. The rule worked as written (`test_v29e` F11); in round 6 no
  exchange went badly enough by the rule (it ended the fight, or cost two more men than the foe's). See question 4.

**Reds found after e57270a, settled against aae5367 and 9383f9a (where this run began):**
- **The full suite could not compile its runner** since v2.9.1: `test_v29c` preloaded the seal's stops, which name the
  `Audio` and `Settings` autoloads (CLAUDE.md's gotcha; `test_one.gd` and `check.sh` compile it fine, the full
  runner doesn't). What the stops find and say is peeled into `game/ui/seal_said.gd`; the stops keep thin wrappers.
- **`test_v28v`, three facts, red since v2.9.1** (green at 9383f9a): two expected the report's lines before round
  9's rulings (a land taken names the road; a held assault says what it cost), now expected as ruled; the storm's
  fact had a board where a land changed hands with no event, which round 9's per-land lines read as taken; the
  board is consistent now.
- **`test_v27r` "three wars told: six to ten lines each", red since v2.9.1** (round 8's F3: a walk-in where men stood
  is told as taken, in the land's own line; a short war on the Knife fell to 5 lines). A chronicle short of six now
  takes the moments the two-a-round limit turned away (`Chronicle._choose`): 6 lines.
- **`v27w`, two facts, changed by rulings:** the column that could come is a door since round 8 (not a preview
  arrow), and the stop judges the advisor's sheet since round 9 (A). Both facts are rewritten to the rules as ruled.
- **`v27w`'s SCRIPT ERROR** ("'adjacent' on Nil", `game_screen.gd` `order_card_spot`): the order card was placed by
  a second copy of its ends (`_order_focus`), set only by `edit_order`; a card opened another way was placed by
  `["", ""]`. It is placed by its own ends now, and never for a land the map doesn't have.
- **`v28l` L1: "Reading the map" under a posting's note was 21 px past the foot at 1440×900** (525 in 504). The page
  is shorter by more than a line (the roster a bullet, not a paragraph; the 3D bullet trimmed).
- **The title said "v2.8"** (`main.gd`'s own literal). It reads `application/config/version` now (2.9.2; an export
  carries it, and `*.md` is left out of exports), and `test_v29d` fails when that isn't the CHANGELOG's newest heading.

**For the owner (questions, not built):**
1. **The Road's "walk into" tally** (`session.gd` `_tally`) counts any land its owner marched out of, a garrison left
   in it or not. The postings now say exactly that. a) Keep it: the words are true, nothing else moves. b) A tally of
   the Road's own that counts only a land left with nobody (as the career's Latchkey does since round 8): a change to
   `session.gd`'s tally, so the Road's medals already won would not be re-judged.
2. **The advisor said "Hold" while Quill could bring 32 against Oasis** (round 10, rounds 6 and 7). The strip said it
   plainly ("could bring up to 32 against Oasis. We will have 10 and 2 dug in there"), the plan put 2 more there, and
   Quill took it 20 against 14. a) Leave the advisor as he is: he warned, and a careful commander doesn't stack
   everything on one land. b) Make him defend harder: when a land's threat is more than twice what it holds, his
   recruits go there first. That is the advisor's head (`Counsel.draft`), not a rule, but it changes the plan every
   player is offered, so it is yours.
3. **The seal's stop stays quiet for a land you did not march out of** (round 11). Round 2, Pass: 6 against "Quill
   could bring up to 13" in the bar (shots 067, 070), no stop, Quill attacked (held 6 v 8). Round 5, Wold: 9 + 3 dug in
   against the bar's "Quill could bring up to 16 against Wold" (shot 096), no stop, Wold fell 14 v 12 (099, 100). Round
   7, Shoal: 4 + 1 against 17, lost 7 v 5 (120, 122). The stop and the plan's "leaves open" are the walk-in rule: a land
   your orders thin. A land merely outnumbered is said in the strip, not stopped on. With the Oasis case above, the
   card CONC-ADVISE-1210. a) Keep it: the stop is about the doors your orders open. b) Stop (or name in the plan) any
   land of yours that could fall this round, marched out of or not.
4. **Fortune offered on the dial he was pressing to go on** (round 11, round 1 at Peak, shot 058): the offer's
   button sat beside a dial that read LET IT STAND, and his routine click let it stand. a) Leave it. b) Hold the dial
   a moment (as the seal's guard does) when Fortune is offered, so a click meant for "go on" can't answer it.

## v2.9.1 — 10 Dec 2026: round 8 (a first-time player on v2.9) and round 9 (a second evening's full war)

Words and the screen only, on the director's rulings: no rule changed, new games are still rules 25, every kept war
replays as it was. Probe `v29b` (79 facts: round 8's 57 and round 9's 22, at 1440×900 and at Large text), `tests/test_v29b.gd` (26),
`tests/test_v29c.gd` (16, round 9). Each planted fault was put in, run and taken out again; the last column says what it turned red.

| | Reproduced | Ruling | What changed | Proof | Planted fault |
|---|---|---|---|---|---|
| F1 | After his first war the Tutorial button joined the title's grid, every small button moved one place, and Quit stood where Settings had (`title_screen.gd`): his click on "Settings" closed the game | Settings and Quit keep one place on every title; Quit never stands where another button was; no confirm | Settings and Quit stand in a foot row of their own, bottom left, the column centred above it | `v29b` F1: same rects before and after the tutorial is won, no other button over them, both text sizes | Settings and Quit 70 px lower once the tutorial is won: "F1 …same place before and after" red at both sizes, and "no other button … stands where" red at Large (3 overlaps) |
| F2 | The rig had two equal camera yaws and took the first; a defender standing at the land's heart was then on the left under his enemy's portrait | Each figure in its own commander's colour, on its own side | `land_field.gd` `spots_for` notes where the left-hand (first) army stands; `_battle_rig` ranks a yaw that puts it on the screen's right ten times worse | `v29b` F2: attacking and defending, the army under the left portrait stands left, each army in its seat colour | the rig's yaw rank weighed 1× instead of 10×: "F2 … attacking" and "F2 … defending" red at both sizes (left army at x 857, defender at 571) |
| F3 | `engine/story.gd`'s "walkin" is any land its owner marched out of; Oren's garrison stays, so Ridge had 1 man and the story said "left nobody behind" | The words are true | The chronicle (`chronicle.gd`), the moments (`moments.gd`) and the career's story call it a walk-in only when nobody stood there; the report names the road fought on ("marching from …"); the tutorial says "That was the open door: Oren marched out of Ridge and left only its garrison" | `test_v29b` (story, chronicle, report words); `test_v27f`, `test_v27v` updated | the chronicle's walk-in check off: its `test_v29b` line red |
| F4 | Three causes: the tutorial's stop came once a tutorial; it judged "open" by its own test (one neighbour, capture over 25%); the war's warning stands aside in a tutorial war | One definition of "left open" for the rings, the doors and the warning; a ringed land says how many against how many; the advisor's plan unchanged | `BoardFacts.walk_ins` (`could_take`) is the one definition; `Tutorial.open_lands` is built from it and stops every turn, each land once a turn; the ringed land's note: "Ridge keeps 3 · Oren could bring up to 8?" | `test_v29b` (open lands, the stop in round 5's shape); `v29b` marks | `open_lands` skipping a land left with 2 or more: two `test_v29b` lines red |
| F5 | With the plan adopted the tutorial still said "Strike Ridge" / "Strike Mill" against it; "Nobody needs to this time" | The tutorial follows the sheet once the plan is taken | `Counsel.adopt` marks the round; `t-r1p`, `t-r2p` say what the sheet does; "Nobody needs to march this time" | `test_v29b` F5 | `adopted` always false: its `test_v29b` line red |
| F6 | The badge counts who stay, the card counts who stay plus who go; "up to 3 from Beacon" was one land of the ⚔6; "5 of 8, 4 of 8" | Badge and card name one quantity or say which; the battles add up | The land card says "N march out this round: the token and its shield count the M who stay"; "up to N" names every land it sums ("from Beacon and Mill") and says when the ⚔ also counts the land the column marches on; the ending's line under the standings says how the battles add up (`Career.battles_said`) | `test_v29b` (card words, battles) | `battles_said` empty: its `test_v29b` line red |
| F7 | "If it turns: Officer's judgment" never said it could throw in the reserves from home | Say from where, and what that land keeps | The card's StanceLine says it under the If-it-turns row for bold, judgment and charge | `test_v29b` (stance words) | `stance_said` giving the help line only: its `test_v29b` line red |
| F8 | Plates hung from the rail over the dial; the order card stood at the order's midpoint; plan notes at a fixed offset; captions and the card's Fortune tip unwrapped; the plan opened over a land's card | Nothing covers what it shouldn't, at 1440×900 and Large | `BattleTheater.plate_spot` lifts a plate clear of the dial and its chips; `order_card_spot` scores places by what they cover (target, source, neighbours); plan notes and ring notes take the first clear spot (else the least covered); captions wrap in their column; `Style.tip_lines`; `open_plan` closes a land's card first | `v29b` F8 (each at both sizes) | the card at its target: "6 attack cards opened, none over the land it targets" red; `open_plan` not deselecting: "Cairn's card was up…" red; `_placed` taking the first candidate: "the plan's 3 notes … stand off every land's name" red at Large; the plates at their old place: "every brass plate … stands clear" red (plate bottom 832, foot 797); captions unwrapped: "the Fortune captions … inside their own box" red; `Style.tip_lines` returning its text: "lines of at most 88 characters (longest 256)" red |
| F9 | The Fortune branch set the counts and left the dice, plates and "Decided." up; the fallen stayed down | After Fortune the table clears and the fallen stand | `_show_call` (Fortune) clears the dice, resets the rule under the bar, and `set_count(…, revive)` stands the fallen up (3D and 2D) | `v29b` F9 | the Fortune branch not clearing the dice: "the old dice's plates and words are off the table (1 before, 1 after)" red; `set_count` without revive: "the fallen stand again … 3 before, 3 after" red. Not caught: the "Decided." reset alone (its fact stayed green: the bar did not say "Decided." at that moment in this staging) |
| F10 | The report listed captures only; "Walk-in" over a 1-man fight; Fortune never named | Every order's losses; one defender is not a walk-in; a favour spent is named | The report's "Your columns:" line, "; you lost N" on held lands, `fortune_said` | `test_v29b` (report words), `test_v28b` updated | `held_cost` empty: its `test_v29b` line red |
| F11 | (each in the probe) | Loading at once; the counter and the stale caption; the Score figure; the chart; the sea; the slider; the drag onto an enemy land left as it is | "Loading the war…" drawn before the war is built, its clicks caught; "4 of 5 so far" while battles wait; the bar names each fight the battlefield opens (`on_beat`); the Score tip quotes this map's regions; the chart's lines at whole steps; "That was the sea…"; the slider's card waits for the hand to let go | `v29b` F11; `test_v29b` (score, chart) | "Loading" not drawn first: a SCRIPT ERROR in the probe (red under `probes.sh`, though not by its own fact); no `drag_lost`: "an order from Cairn let go over the sea says so" red; the slider's card not waiting: "a real drag … leaves the order at 12 (about 4)" red; no "so far": its fact red; the chart at fractional steps: "lines at whole steps" and "each commander's first point" red; all at both sizes. Not caught: the bar not naming each fight (`on_beat` not called) |
| marks | Shot 114's arrow was the tutorial's preview order, and the seal's warning drew one too; plan notes said "LIKELY 86%" | Every "could" dashed, faint, no roundel, "up to N?"; chances, not promises | Both draw a door (`board.doors`); the plan says "86% if he doesn't reinforce" | `v29b` marks; `test_v29b` (plan words) | the seal's warning drawing the preview order: "the seal stops on Cairn; … no order of his is drawn (1)" red at both sizes; `chance_said` "LIKELY": its `test_v29b` line red; the plan note's promise word: its line red |

### Round 9: a second-evening player's full war on cd2284b (kept: `wars/20261210T051608-1796880634.json`)

Words and the screen, and one change to what the warnings count as open (A). No rule changed. `tests/test_v29c.gd`
replays the kept war to its rounds 4, 5, 6 and 8; probe `v29b` opens the same war at rounds 4 and 8 as a Continue;
`v28j` carries the ending's.

| | Reproduced | Ruling | What changed | Proof | Planted fault |
|---|---|---|---|---|---|
| A | Round 4 replayed: the advisor's plan sent Cairn's 2 down the Wold road and left 2 dug in. `walk_ins` left Wold out of Cairn's threat (the owner's v2.4 rule: only a neighbour you aren't marching on), and Quill's 5 there was Cairn's only neighbour, so no line, no ring, no stop. Quill's column beat Cairn's 2 on the road and walked in. The stop also passed over the advisor's own columns (`SealWarning._advised`) | The card names it and rings it; the stop judges the sheet whoever wrote it | `BoardFacts.walk_ins`: a land it marches on counts after all where that land could beat the column from here on the road and then what stays (`road_open`); the stop no longer filters the advisor's columns (`SealWarning.to_say`) | `test_v29c` A (the plan says "It leaves Cairn with 2 dug in, and Governor Quill could bring up to 6"; Cairn ringed; the stop's lands include it); `v29b` A (the card, the ring, the stop on screen) | `road_open` never set: three `test_v29c` A lines red ("It leaves Shoal…" and no Cairn; the rings `["shoal"]`; the stop's lands `["shoal"]`); the stop filtering Cairn: `v29b` "sealing the advisor's plan stops, and names Cairn" red ("Shoal is the walk-in"), and the marks fact with it at both sizes |
| B | Round 8: the plan traded for 15 with room for 6; round 5 for 8 with room for 3 | The card says what fits and what goes home; a stop at the seal after the tutorial's and the walk-in's; the advisor keeps the cards unless it is the last round; the reckoning says placed and gone home | `Counsel.trade_fit` and `_keep_cards` (the advisor's plan only: `Counsel.draft` is called from the plan dialog alone; the AI seats call `Ai.plan` in `session.gd` and `engine/autoplay.gd`, untouched); `game/ui/seal_recruits.gd`, the third stop in `_seal`; `Recap.cashed_said` | `test_v29c` B (round 8's line, round 5 keeps the cards, the seal's words, "15 of 24 recruits placed, 9 went home"); `v29b` B (the card and the stop on screen) | `_keep_cards` off with `trade_fit` saying nobody goes home: three `test_v29c` B lines red (round 5's plan traded `[moon@oasis, moon@steppe, moon@reef]`; "home": 0); `cashed_said` off: the report's trade line red ("You traded a card set for +15 armies."). (The first version of these checks read 6, 9 and 5 out of `trade_fit` itself and stayed green: they now state the war's numbers) |
| C | "We will have 4 there" while Shoal's token read 2 and its shield 2; no report line adds up a land's men | The advisor says it as the token does; the report gives a line per land of his that changed | `Counsel.held_said` ("2 and 2 dug in", "the 1 who stays") in the threat line and "It leaves…"; `Recap.men_said`: before, recruits, fresh to the garrison, marched out, came back, fell, now, from the round's events | `test_v29c` C (round 6: "Shoal: 4, 4 fell: lost to Captain Oren."; every line adds up) | `held_said` from the token's total: "a land's men said as the token draws them" and "the advisor's threat lines say the shield apart" red; the fell term without the fresh man: "every land's line adds up" red ("Cairn: … 1 joined") |
| D | The "−1" faded in 0.8 s and the three duels of a throw are settled 0.24 s apart: the first was gone by the third. The plate showed totals only | A mark over every lost die; every term named | The mark stays until the dice are taken up (`loss_marks`); the plate's second line "6×5+4 men · 1×5+4 men+1 wall" (`BattleTheater.terms_said`) | `v29b` D at both sizes (it caught a bug of mine first: two marks of one name, the second renamed and uncounted) | the mark fading as before: "every die that lost a man keeps its −1" red (2 lost, 0 marks); the plate's terms cut to the first: "every plate names each term" red; both at both sizes |
| E | Not reproduced on this head: a real click on the words, and on the arrow, opens the list (the stance row is under More; the probe opens More with a real click) | One option is not a dropdown | Nothing to change: every table offers four or five standing orders. The fact stands guard | `v29b` E at both sizes | — |
| F | The fade was the whole ending's; the chart's name moved off a marker onto the name above; the standings wore the rank before; "Next income" on the final reckoning | One fact each | The painting and its shade from the first frame, the tally fading in (`content`); names kept off names too, a stack past the foot moves up whole; `GameOver.rank_shown`; the column only while a round is to come | `v28j` (first frame, medal under a real pointer, the rank, names apart) | the fade on the whole ending: "the ending's first frame covers the war" red (drawn at 0.24); `rank_shown` giving the old rank: "the standings wear the rank he was promoted to" red |
| G | The plan's note and an arrow's count sat on Vale's token; the title buttons and the sword plate had no words (the fate marks did: `v28p` F9) | One rule for where a mark may sit; tooltips | `MapBoard.badge_spot` puts an arrow's count where `plan_preview._placed` puts a note: off names, then tokens, then other notes and counts, trying further out and around the land marched on, else where it covers least; the notes on two lines; `TitleScreen.button_tip`; the sword plate in `mark_at` (`LandTip.threat_words`) | `v29b` G (titles, the plan's marks, the sword plate under a real pointer) | the small buttons without tips: "every button on the title says on hover…" red (How to Play, Service Record, Settings, Quit); the plate left out of `mark_at`: "the pointer on Cairn's sword plate…" red; `_placed` not weighing tokens: "the plan's notes, its ringed lands' notes and the arrows' counts … stand off every land's token" red; all at both sizes |

**A director's call, the owner's to overturn (A):** under the owner's v2.4 rule a land you were marching on never
counted as a threat to the land you marched from, so a sheet could send Cairn's men at Wold and leave Cairn with no
warning at all. Now that land counts when it could beat the column you send down that road and then beat what stays
behind. Words and warnings only: no outcome changes. To put the v2.4 rule back, delete the loop `for tgt in (struck[land]
as Dictionary).keys():` in `BoardFacts.walk_ins` (`game/core/board_facts.gd`, lines 131 to 145) and the words
`or road_open.has(str(land))` on line 155; every warning, ring and door follows that one function, and
`test_v29c`'s three A lines are the ones that go red. E was not
reproduced. The fate marks already had tips (v2.8.1); the sword plate is the new one. The career's Latchkey
follows round 8's definition (a land left with nobody), so `v28j`'s staged war lost it (its fact now expects five
medals).

**Found in round 8, not changed:** the ORDERS→SEAL double click on one spot of the dial does not skip the
stops (`_seal` runs them), but it can seal before the player has read his orders: there is no debounce (a question,
not built). Speech bubbles over fly-overs and the score panel (F11) are not done. The Road's "walk into"
medals still count `session.gd`'s tally (`_tally`: any land its owner marched out of, a garrison or not); the words
and the career's Latchkey now don't. Left as it is (`session.gd` isn't tidied): one posting says "a land he marched
out of", which is true, but two say "lands left empty" (`tour.gd`, the second posting's silver and gold), which a
garrison makes untrue. A question for the director: the words, or a tally of the Road's own.

## v2.9 — 10 Dec 2026: the doors you leave open, and the plan that explains itself

The screen only (the owner's yes to pitches 1 and 4, 10 Dec: "no notes, these are all good"). No rule changed, new
games are still rules 25, every kept war replays as it was. Probe `v29` (22 facts), `tests/test_v29.gd` (17).

- **Open doors, live** (pitch 1; the newcomers' worst losses were walk-ins, round 3's H1: "I could not see how to
  defend and attack at once"). While orders are written, each land the sheet leaves for the taking shows a faint
  dashed arrow from the rival land that could bring the most against it, "up to N?" at its head. It changes as the
  sheet does: send fewer, keep more, and the door shuts. The lands are the seal's walk-in warning's
  (`BoardFacts.walk_ins` on the world as it will stand, which `Counsel.left_open` already asks of the plan), so what
  the seal would warn of is on the map before the seal. Public information only: what a rival could march from his
  lands beside it, never what he ordered (the probe writes a rival's sheet against the land and the map doesn't
  move). A possible walk-in, not a certain one: alpha 0.34 against an order's 1.0, dashed, a question mark. At most
  three, the worst first (a capital, the road home, the widest gap), so a big map isn't covered. The attack's card
  shows the column as two piles, "11 GO" and "1 STAY", the STAY edge crimson while that land is a door. Settings,
  "On the map": **Open doors**, on by default (it is what every newcomer round said they lacked; the tutorial brings
  it with the sword plates' lesson). Peeled: `game/board/open_doors.gd`.
- **The plan explains itself** (pitch 4; newcomer round 1's F2 and round 2's G3: "As a newcomer I trust the
  advisor, so contradictory advice teaches the wrong thing"). The advisor's plan is
  drawn on the map while its dialog is open, each attack numbered with one reason beside it ("Varek's capital ·
  LIKELY 71%", "completes the Spine · EVEN 52%", "nobody holds it", "6 against 2 · LIKELY 80%"), and the lands it
  would leave open ringed. The dialog numbers its attacks the same way with the reason under each, docks on the side
  away from the plan, and dims the map only faintly. A preview: nothing is on the sheet until Use this plan, and
  closing it puts the map back as it was. Peeled: `game/ui/plan_preview.gd`.
- **Proved by planted faults:** the doors ignoring the setting, the cap of three lifted, and the plan's reasons not
  sliding clear of the dialog each turned their own `v29` fact red ("Settings, Open doors off: none drawn", "4 doors
  drawn (at most 3)", "clear of the dialog (1 of 2)").
- **Not changed:** the round report's flow (the Gazette's seam in `_on_phase` is untouched).
## v2.8.1 — 9 Dec 2026: the bots' reports on b2a5766

Order entry and the screen only: no rule changed, new games are still rules 25, and every kept war replays as it was.

- **B-019: an attack ordered again.** A second click on the enemy land an attack was already ordered into (or the
  drag, or the Attack chip) wrote a second `Attack ordered: … with N.` line, and, out of sight, put a column the player
  had lowered back to the most that could march: the playtester's suspicion was right (`tests/test_v28b.gd` and probe
  `v28b` both went red on the old code: three log lines for one order, the lowered 3 back to 12). The value started in
  `session.gd` `set_attack`, which wrote the default strength (the most) over an order already on the sheet; it now
  keeps the strength the player chose, held to what can still march, and an explicit strength still sets it. The
  screen's `order_attack` now opens an order already given (its card, a quiet click) and logs nothing. No rules gate:
  this is how a sheet is written before it is sealed, and the sealed sheet is what resolves and replays.
- **The play critic's ui/ux notes on b2a5766** (words and legibility; each with its probe fact):
  - *Foul weather:* the forecast plate's NEXT ROUND row said "No crossing by sea touching it this round", as if the
    storm were on already; it says "next round" (`WeatherFacts.effect(kind, ahead)`; the engine's line is unchanged
    and THIS ROUND's row keeps it; probe `v28b` "ahead", `tests/test_v28b.gd`). The report's storm sentence said
    "Your ships at Reef and Steppe stayed in harbour" to a player who had ordered no ship anywhere; an order across a
    storm is refused where it's given, so the sky only ever shut a way, never an order. It now says "It shut your
    ports at Reef and Steppe." (`recap.gd`; `tests/test_v28v.gd`, probe `v28v`).
  - *The Charge:* a standing order to charge is the order card's loudest line ("⚔ If it turns: CHARGE", crimson),
    folded under More or not, and the ⚔ marks it in the list (`order_card.gd`; probe `v28b` "charge"). A charge that
    broke was told in two lines with different numbers for one fight ("charged … 4 men left against 5, and the
    charge broke" beside "held … 5 against 6"); it is one line now: "Dad held Throne against Grand Marshal Varek, 5
    against 6, and broke Grand Marshal Varek's bayonet charge: 4 men left against 5." (`recap.gd`; `tests/test_v28v.gd`,
    probe `v28v`). A charge that carried keeps its line before the land taken.
  - *The Far Postings:* the sealed sheet's header said "0 of 5 won" over "(4 so far)", two counts of different things;
    it says "0 of 5 far postings won" and "(the Road: 4 of 5 won so far)". A sealed posting's "Under seal" button
    stands with no plate, its words dim, so it no longer looks pressable (`tour_screen.gd`; probe `v28t`).
  - Left for the owner (they add or change behaviour): see PLAYTEST.md's v2.8.1 questions.
- **A first-time player's first hour** (a fresh-eyes playtester, no source, the tutorial, the Known World to round 4
  and the Ring's claiming dice; every finding, its reproduction and its proof in `docs/playtests/1209-ledger.md`;
  probe `v28p`, 27 facts, and `tests/test_v28b.gd`):
  - *F1, the plan sealed the round:* "Use this plan" called `session.begin_orders()`, so the dial under the hand said
    SEAL and one press sealed attacks never seen. The plan now stays in the step it was adopted in, the log says it is
    on the sheet, and ORDERS goes on to the orders (`plan_dialog.gd`, `game_screen.gd` `plan_adopted`).
  - *F2 and F5, advice against results:* the plan's dispatch names each land it leaves open and who could take it with
    how many ("A risk I would take; keep more there if you won't."), and an attack's odds word adds the word against
    the defender's full reinforcement where they differ (`counsel.gd` `explain`, `left_open`). The plan itself is
    unchanged (the AI's judgment): for Alex. The order card says what its odds are against ("Against 3 in Peak: 1 in
    the field and 2 dug in (the shield)"). The report's held line says "(all that was left of Dad's 10 after the clash
    on the road)" when the clash and the assault are one column's, one commander's several columns are "Dad's three
    columns", and "at once" is said only of several commanders (`recap.gd`).
  - *F3, the recruit cap:* the refusal gives the rule and its reason; the bar's hint says "your lands touching it".
  - *F4, borders:* "Marsh does not border Wold." adds "Wold borders Cairn, Firth, Shoal and Vale."; a phase change
    clears the toast. *F8:* the log's "Attack ordered" line follows the card's strength; the land tip says what the
    shield is. *F6:* a disabled turn-in looks disabled and says "A set takes 3 cards (you hold 1)". *F9:* the Road
    stands above New War on the title whatever is lit; the fate marks have tooltips (`last_round.gd` `mark_words`,
    `map_board.gd` `mark_at`). *F12:* the phase banner goes when the pointer moves onto it or the map is clicked.
    *F13:* a commander's speech bubble (top_level, so over everything) is put away while a veil is up (group `veil`).
    *F11:* Hurry rolls the claiming dice at 3× and shortens the pauses. *F14:* "Laying out the land…" beside the
    3D/2D chip while the land builds. *F15:* the Road's header names the posting next when it isn't the one opened.
  - Not reproduced: F7 (the first SEAL after OK swallowed; two real clicks a frame apart seal every time here).
    By design: F10 (the rank steps up as a ceremony), F16 (the battle report; Skip and Esc are on screen).
- **A second first-time player, the same day** (round 2 on 4ed701d; `docs/playtests/1209-ledger.md`, "Round 2"; each
  with its fact in probe `v28p`). Words and marks only; battle pacing unchanged:
  - *G5:* with one card, Pick the best set is drawn flat like the turn-in, a press on either says why in the status
    line ("No set yet: … you hold 1. A card comes with the first land you take in a round."), and a card for a land
    not held says "not your land: no free soldier".
  - *G6:* a click past a land's recruit cap shakes the land and raises "Full: 4 at most" over its token.
  - *G2:* a click in the regroup that marches nothing says what the regroup is and that recruits come after MARCH.
  - *G1:* Auto-roll carried its battle to the end (the recording: 051 was the next fight); the first battle of a war
    that runs on its own says the next asks again and that Skip battles ▶▶ settles the rest, and Skip battles glows.
  - *G4:* an attack's card says when the columns can meet on the road first, and that its odds are for the walls.
  - *G8, G9, section 4:* the plain line under the odds says what the rail's numbers are; "If it turns" has its tooltip;
    an enemy land's ≤N is explained in its tip; a region's bonus and dots say what they are under the pointer; the
    report's Score heading says how a score is counted.
  - *Sound:* a film is closed 2.5 s after its own length, not at a 20 s guard: on a slow machine the victory film's
    picture outlasted its sound, and the ending sat silent for 12 s (1639 to 1651 s of the recording).
  - Not ours: G7 (the battle's words fade in over 0.35 s, 1.5 s of wall time on the box). With Alex: G3 (the plan).
- **Voice takes are pre-screened (tools only; no game or audio file changed).** `tools/ludo/prescreen.py` measures
  each take for clipping, a loud start or end (a possible crop), pauses, clicks and an ending that doesn't fall. With
  `--words` it also compares an ElevenLabs speech-to-text transcript with the written line, one call per new file,
  cached by hash. Its flags go first on the take's chip in the Review Table (`--batch`, and `v28t_content.py` after
  it writes its batch), and flagged takes are listed last. It never drops a take or gives a verdict.
  `voice_measure.py` gains `end_tail_st`: its old ending measure missed all four rising endings in the 9 Dec audio
  eval (-4.57 -> -4.48 st) because the voicing gate drops a quiet last syllable. The old measure is unchanged.
  Tests are in `tools/ludo/test_voice.py` (run by `test_ludo.py`, so by `check.sh`). The shipped lines' audit is
  `docs/v28/voice-audit-1209.md`: 110 of 229 flagged, 58 still loud at the end, 4 with differing words. Nobody has
  listened to them yet.
- **Polish from the pitch book (v2.8.8)** (the owner read the pitches, 10 Dec: "no notes, these are all good"; probe
  `v28q`, `tests/test_v28q.gd`). The screen and the words; no rule changed, new games are still rules 25, every kept war
  replays as it was.
  - *Borders light up as you drag* (pitch 2; the first player's F4, "showing the valid targets while dragging would be
    better", answered in v2.8.1 with words only): while an order is dragged, the lands it can be dropped on glow and
    the rest dim, on the chart and on the land (the same state flags the selection's targets use). The lit lands come
    from the rules the drop obeys (`game_screen.gd` `drag_reach`: a land's borders; in the regroup your own lands by
    its own roads, ports across the sea; a surge, the lands beyond the one attacked), so the map never offers a drop
    the screen refuses for want of a border. A drop on a dim land makes no order and still says why (the lands it does
    border). Let go, the map is as it was.
  - *Every call shows its odds* (pitch 3; round 7's M7: "the attack box said LIKELY 87% ... and I lost 11 against 9"):
    on the call plate PRESS ON carries its odds on the dial in the order card's form ("LIKELY 62%"), Reserves theirs
    ("⚑ Reserves +3 from Docks · 81%"; its tip and the plate's line say what home keeps), and Fall back the men it
    brings home ("↩ Fall back to Pass · saves 5"). One number a button. Peeled: `game/ui/call_words.gd`.
  - *Hooks for the v2.8 assets in review* (the assets lane's batches on `claude/concurrent-assets-1210`: nothing is
    installed until the owner's verdict): the rank boards, a Capital or Secret Orders war's own ending, the
    promotion, a medal pinned, a claim staked and broken, the seal warning, a posting's seal broken, the Service
    Record opening, each posting's own icon, and the Road's music. Each asks for its file and, while it is absent,
    does what the game does today (`game/core/asset_hooks.gd`; `tests/test_v28q.gd` holds every fallback with no file
    on disk, and the Road's music giving back what played before).
  - *Tools:* `tools/ludo/ludo.py`'s default video model was "griffin", which Ludo retired: "griffin-hd".
    `scripts/repo_size.sh` counted uncommitted bytes with BSD `stat -f %z`, which fails on Linux; `wc -c` works on both.
  - *Three probes red on the build box, red on ff83fa4 too* (so the box, not v2.8.7; settled 10 Dec, load ~6 on 4 shared
    cores): `v23` plays its whole war in a 40000-frame loop and was killed at 1500 s after round 4's report, still
    moving, on this tree and on ff83fa4 alike; `v24m`'s seating facts (6) and its deployment banner fail the same seven
    ways on both (the seats run on the wall clock while the film's skip waits); `v27s`'s "the fade is over in 5 frames"
    fails on both. (Later on 10 Dec, three of them were made to state the same facts on a slow box: the probe holds the
    wall clock of what it is reading — v28p's banner born a minute ahead and its leaving read as it leaves the tree;
    v24m's film, each rival's card and the deployment's banner held through every frame while their facts are read;
    v27s's fade counted at a 60th of the game's time a frame — and each went red again on its planted fault: the banner
    not sent by pointer or click, the rivals' order reversed and no deployment banner, the fade cut in a frame. `v23`
    is only slow: it needs more than 1500 s here.) One `v23` fact was ours: it still expected v2.8.2's
    old words ("The higher throw wins the volley") and now reads the game's ("The higher total wins the volley").
- **A by-hand wargame veteran's evening (v2.8.7)** (round 7 on ff83fa4: a new profile who placed and ordered every
  man himself, never the plan or Auto-place; Posting I to the end, Posting III to round 6; `docs/playtests/1209-ledger.md`,
  "Round 7"; probe `v28n`, `tests/test_v28n.gd`). Words and the screen; no rule changed, new games are still rules 25,
  every kept war replays as it was. Each fix was planted broken once and its probe fact went red by its message:
  - *M1, one count:* a land's token disc is who can march; the shield is the garrison. The tip and the land card now
    say the total once, "11 armies + 3 in the garrison = 14 in all" (`LandTip.men_words`; the tip's shield line says
    which number is which). The attack box names what stays as the garrison when men are dug in: "Highcourt keeps its
    garrison of 4 at home", "keeps 6 at home: 3 who could march + 3 in the garrison" (`order_card.gd` `home_words`;
    a land with none dug in still "keeps 1 at home"). The disc no longer changes what it counts when an order is
    given: with every marcher sent it read the garrison's count on its face (11, then 4); a land whose columns are
    leaving keeps its dim 0 and the shield on its shoulder (`map_board.gd`). The orders drawer's own land line counted
    the man held back twice ("5 armies + 1 in the garrison" of 5); it says it the same way now (no screen draws it).
  - *M2:* a land held only by its garrison wore the garrison's tier colour on its face, and the fourth tier is crimson:
    a rival's capital with four dug in read as the player's. The face is its owner's colour now, for every seat.
  - *M3:* the phase banner's hold was a tween in the game's time, which a slow box stretches to many seconds. It holds
    2 s of the wall clock and leaves within 0.4 s more; any click or key sends it away and still does what it was for.
    Peeled: `game/ui/phase_banner.gd` (`game_screen.gd` keeps `_banner_node` and thin calls).
  - *M4:* "Esc twice: skip the battles" opened the pause: after a war's first pair one Esc skips, so the second of the
    pair landed on the round's report; and an Esc that asked, with the report ending before the next, did the same.
    An Esc within 4 s of one over the battles is now spent finishing that pair (`EscSkip.late`), and a new war asks
    again (`EscSkip.reset`: the session outlives a war, so "from then on, that war" had meant every war after).
    Probed with real key events, and a real click on Resume.
  - *M5:* with one card, "Pick the best set" (already disabled) is drawn with no plate or edge, its words dim.
  - *M6:* a region three lands short or fewer names them: in the medal standing ("The Heartlands held whole: no:
    Millbrook is Captain Oren's") and the land tip's region line (`BoardFacts.missing_words`).
  - *M7:* the odds headline carries the reinforced figure at its size: "LIKELY 87% · 70% if reinforced to 9".
    Nothing is computed differently.
  - *What he never understood:* Fortune's line in the attack box says what a favour is, how it is earned, when and by
    whom it is spent and what each side holds (`order_card.gd` `fortune_words`); the commanders' stars say "These
    stars are Fortune's favours" under the pointer; a log line cut with "…" gives its whole sentence to the pointer.
    "If it turns" and "Surge onward…" had tips already (his pointer never went there; the probe's finds them).
  - *The title (the director's own):* the Road card's name sat on the crimson line of its painted frame at 1440×900;
    its words stand inside the frame now and the card grows to hold them.
  - *Reading the map at Large text* (probe `v27s`, red on ff83fa4 too: v2.8.6's two new bullets ran the page off the
    screen): the sword plate's and the 3D land's lines say the same in fewer words, and ON A TOKEN says the two numbers
    together are everyone there.
  - Left: M8 (the score's change, by ruling).
- **A Road player's evening (v2.8.6)** (round 6 on 753f95a: round 5's profile, Postings I to III on the Marshal's
  Road, First Command lost, The Open Door won with gold, The Company's Ledger lost on purpose;
  `docs/playtests/1209-ledger.md`, "Round 6"; probe `v28l` and `tests/test_v28l.gd`). Words and the screen; no rule
  changed, new games are still rules 25, every kept war replays as it was:
  - *L1, the posting gone from the war:* the round's plate (top left) now names it, "POSTING II · THE OPEN DOOR",
    over the map and the task under the phase ("Punish the walk-in. · point here for the medals, click for the
    Rules"). A look at it shows the three medals, each condition with where it stands this round ("walked into empty
    lands: 1 of 3", "walked in on: 1 of 1 allowed", "The Heartlands held whole: no", "capitals taken: 0 of 1"); a
    condition only the end can settle says so. Every yes or no is `Tour._holds`, the ending's own evaluator
    (`Tour.standing`, `term_now`); nothing judges a second time. A click opens the Rules, which in a posting war
    open on the same in two lines above the rules (`howto_screen.gd` `posting_note`; the page's room allows for
    it). The bottom bar is untouched. Peeled: `game/ui/posting_plate.gd`.
  - *L2, a lost war that promoted:* a promotion after a lost war says why, after the merit to the next rank: "Merit
    counts every war, lost or won." (short, so the ending's buttons stay on the screen at Large text; `game_over.gd`; the rule, `Career.MERIT_WAR`, unchanged;
    whether it should promote is the owner's question 23).
  - *L3, two postings open:* by design (`Tour.OPEN_AHEAD` = 2: every posting won and the first two not yet won). An
    open posting's page and its station's tip say it: "Two postings stand open at a time, in any order: win one, and
    the next seal breaks." Both open stations already looked open and the red trail runs to the further one.
  - *L4, the record and the Road:* "The record" has a Marshal's Road block: "The Marshal's Road: 1 of 10 won" and
    every posting fought, by number and name, with its best medal ("II The Open Door: gold", "I First Command: not
    won yet (2 tries)"). A war fought as a posting is listed as that posting ("Posting II, The Open Door (The Ring)
    against Hask, Oren…"; the career's log already kept the posting's id). "The Governor's Ledger" was a correct
    award (his round-4 war on The Known World, won with Governor Quill at the table) that never said so: every
    trophy's line now says what it is for first ("For a war won with Governor Quill at the table: his own book,
    closed for him.").
  - *L5, a prompt after the end:* the last round's "…make it the capital: this round only" stayed in the advisor's
    box over the final reckoning and behind the war's end. Once the war is decided the box says "The war is decided,
    Commander. There are no more orders to give." (`game_screen.gd` `war_over_words`; probe `v28l` plants the stale
    prompt first and goes red without the fix).
  - *L6, the plan's buttons moving:* "Use this plan" stood anywhere from y 530 to 643. The dialog's foot now stands at
    one height and it grows upward with the plan (its lines scroll past 420 px), so the buttons stay put: y 647 with
    2 lines and with 12 (`plan_dialog.gd` `BOTTOM`, `PLAN_H`).
  - *L7:* "Fight it again" wore the wax seal the sealed postings wear; it wears the posting's own mark.
  - *The map's marks (a two-player finding: rounds 2 and 5 asked about the shield and the ≤N, which have had tips
    since v2.8.2 and v2.8.5):* the gold "+N" square now has its line in the land's tip ("The gold +2 is recruits you
    are placing here this round."), and Reading the map in the Rules names the token's marks (the shield's number,
    the gold +N, the dashed +N) and what the +N by a region's name pays.
  - With the owner: L8 (the plan and the medals, question 24).
- **A second-evening player's Secret-orders war (v2.8.5)** (round 5 on 07ae053: the round-4 player's profile, a
  Major, eight rounds on Breckenridge and Vail against Hask and Oren, his claim broken in the last round;
  `docs/playtests/1209-ledger.md`, "Round 5"; probe `v28k`, 18 facts, and `tests/test_v28k.gd`). Words, layout and
  Auto-place; no rule changed, new games are still rules 25, every kept war replays as it was:
  - *K1, a claim on a border land:* the levée's cap (1, plus 1 for each land of yours touching it) stopped his last
    recruits at 2 on Fremont Pass while Hask could bring 18, and nothing said so until the claim broke. The cap stays
    (it is the rule; the question is the owner's). While our claim stands the advisor's claim line now names each of
    its lands an enemy beside it can out-number however we place, and the cap: "Mind Vail Pass (Commodore Hask could
    bring 31; it takes only 5 of our recruits, 7 men at most). A land takes 1 recruit, plus 1 for each land of ours
    beside it, so men alone can't hold it: strike where the blow would come from, or the claim breaks there."
    (`game/core/claim_guard.gd`, new and small; `objective_plate.gd`). Auto-place fills those lands first, to their
    cap, through the same `add_place` a click uses (`session.gd` `auto_deploy`: what a hand could place, no more).
  - *K2:* the last round's advisor said the score decides while the claim card said holding wins. With a claim
    standing he says both, in order: "Final round. Our claim stands: hold it through this round and the war is ours,
    whatever the score. If it breaks, the points decide…" (a rival's: "…if it holds through this round, the war is
    Commodore Hask's. Break it, and the points decide…"), unvoiced (the recorded line says only land counts); the
    last orders' caption likewise (`counsel.gd` `final_item`, `cinema.gd` `last_round_said`).
  - *K3:* a refusal's note ("Camp Hale can take at most 2…") outlived the recruits and sat over the attack card's
    buttons. It goes when the recruits give way to the orders (the plan step, not only the phase) and when a card
    opens over it (`game_screen.gd` `_tip_watch`).
  - *K4:* Cancel attack logged nothing; it logs "Attack called off: Camp Hale ➜ Fremont Pass." (the card and the
    orders list). His round-7 "no arrow" was the walk-in already marched: the round's report says "You marched into
    Fremont Pass while Commodore Hask was away"; by the shot the column had arrived.
  - *K5 (by design, checked):* a rival's standing claim is the advisor's first word, with where and how to break it,
    and the plate's banner (`v27v` for Secret orders, `v28k` for crowns).
  - *K6:* "FINAL ROUND · REINFORCEMENT PHASE · ROUND 8" widened the bar's column and moved Auto-place left onto the
    Cards. The column stands as wide as the widest usual title and the last round's reads "FINAL ROUND · RECRUITS":
    Auto-place stands at the same x in every round (`command_bar.gd`).
  - *K7:* the Score (i) note opens above the standings, clear of every row, instead of the engine's tooltip under the
    pointer (`recap.gd` `note_at`).
  - *K8:* "Take You's capital": the orders' possessives and verbs follow the default seat ("Take your capital…", "If
    you fall to another", "You are broken", "You have fallen"; `engine/victory.gd` `text`, words only).
  - *K9:* "1 card (3 turned in)" over "4 cards in hand": one count everywhere, "4 cards (3 turning in)"
    (`Style.cards_said`: the roster, the bar in both steps).
  - *What he never understood:* a land's tip names "the small number on the shield (2)" as the garrison; the battle's
    "Lone holdout dice" says the army size it stands for ("…what an army of 1 to 2 men throws…"); the ≤N's line was
    there (checked); the Road's card on the title says "Wars set for you: a briefing, a task, three medals. Each win
    opens the next."
  - *The title* offered "First time? Play the Tutorial" first to a Major with a finished war: a war seen through now
    puts the tutorial two to a row, opened or not (`title_screen.gd` `tutorial_won`).
- **A fourth first-time player finishes a war (v2.8.4)** (round 4 on 6638a8f; `docs/playtests/1209-ledger.md`,
  "Round 4"; his war is kept, `wars/20261209T112957-1796816431.json`, and probe `v28j` replays it: 24 facts; and
  `tests/test_v28j.gd`). One real bug, the rest words and layout; no rule changed:
  - *J2, a call that wouldn't answer:* the cause was NEXT, clicked five times while the box crawled through the swoop
    down to Keep. `cinema.advance()` had no guard for a battle opening (the bar's NEXT checks only that the
    battlefield isn't *visible* yet), so the report moved on under it, the next fight's beat settled the paused
    battle behind his back (`release_live`), and the battlefield then asked for a call the round no longer held:
    "No reserves at home", "Cut off" (the round held reserves 0 and Fall back to Pass), and PRESS ON, Space and the
    officers all answered nothing (`session.answer` with nothing pending). His kept war has no call on any sheet.
    Reproduced in `v28j` from his own round 5; `advance()` now waits while a battle opens. And a call with one live
    choice (no reserves, no road back, no charge, no favour) isn't asked: the battle says "Cut off, and no reserves
    at home: your men press on." and goes on.
  - *J1, the ending:* the ceremony steps a promotion and pins the medals on tweens, and the game's clock moves at most
    an eighth of a second a frame, so on his box (a frame every second or two) the Victory screen still said Ensign
    with two medals of six after 45 s, while the record said Major. The plate now says "Ensign to Major: three ranks."
    from its first frame, the ceremony is brought to its end after 8 s by the clock (`CEREMONY_MS`), and medals the
    shelf can't hold are named beside it ("and Forlorn Hope, Honest Die, Captain's Spurs and Governor's Ledger"), each
    with what it was for on hover. (A medal's tooltip was already there; his hover was one look on that box.)
  - *J5:* Service record from the ending, then Back, now returns to the ending (the war's screen waits out of the tree,
    `main.gd` `show_record_from`); it used to go to the title, with the war's report gone.
  - *J6:* the first round's report says how the score is counted, under the standings. The advisor's last-round line
    and the report's caption no longer say "Only land counts" (it read as a rule change): "What you hold when this
    resolves is your final score". The voiced line "Only land counts now" is unchanged (the advisor's own voice).
  - *J3:* a battle opening on other numbers than the orders were written against says why in its first line:
    "Captain Oren reinforced Keep: 17 became 20".
  - *J7:* a capital's fall in the report says where the court went: "…capital, Reef; the court fled to The Strait, the
    new capital."
  - *J8:* the walk-in card, when it's up, also names the sheet's long shots and toss-ups (no new stop).
  - *J9, J10, J11:* the Service Record's Merit box has room for its frame's corners; the chart's names move off the
    card-set and capital markers; the portrait's Fortune line says when it comes ("Fortune: offered when an exchange
    goes badly"), and its tooltip that the call plate offers it, on Auto-roll too.
- **A third first-time player, the same evening (v2.8.3)** (round 3 on 892daf2; `docs/playtests/1209-ledger.md`,
  "Round 3"; probe `v28h`, 26 facts, and `tests/test_v28h.gd`). Words, layout and one sound bug; no rule changed:
  - *H4, Esc:* Esc over the battles (the report's map, the battlefield, the swoop between) skipped every battle left
    without asking; he read the bar's "Esc: skip" as "close this". The first Esc of a war now asks ("Esc again to skip
    the rest of this round's battles. Space plays on."), a second within 4 s skips, and from then on that war one Esc
    does (`esc_skip.gd`). Esc on ? Dice closes it only. Probes `v113` (B-007) and `v28f` press Esc twice now.
  - *H2:* the bar's "1 attack" with two columns at one land (it counted lands) reads "2 attacks on 1 land".
  - *H3:* the orders drawer (Review) shows the orders first, above the recruits and the cards.
  - *H5:* a land's card while recruits go on counts them in, as the token does: "3 armies · 1 in the garrison (3 of
    them just placed)".
  - *H6:* the pause named `world.round`, a round ahead during a round's report; it names the plate's round and says
    which round a war picked up again starts at ("Round 3's battles are already saved: … the start of round 4").
  - *H7:* a question and the seal clear the passing word at the foot of the map (the surge prompt sat under the
    walk-in warning) and an armed surge pick; a report skipped with Esc left its caption and result card up into the
    next round's report: a report now begins with nothing of the last showing, and after a battle the caption is that
    battle's, not the stage's before it.
  - *H8, H9, H13, the battle:* a commander's words drop below the title, the odds and the rule; a plate reads "35
    beats 7" or "10 loses to 16", its tooltip who lost a man; ? Dice opens mid-field, clear of both commanders; the
    war's first battle says once that each figure stands on its commander's colour.
  - *H10:* the out turn-in ("A set takes 3 cards") has no edge now: a line of words (G5 had kept a faint one).
  - *H1, H11, section 4:* an attack's card names the most that could reach the land it leaves this round; the Service
    Record says a commander counts once a war together is finished; the recruits' sum, the dice's names and the
    report's clash, storm and scramble lines say what they are on hover.
  - *Sound:* the recording's last 116 s were silent (the title after Quit to title, then the Service Record). Two
    changes of music inside one fade gave the new track to the player still fading out, whose fade then stopped it,
    and asking for the same mood again did nothing. Each player's fade is now killed before it is reused, and the same
    mood asked for over silence starts again (`audio.gd`; probe `v28h` music).
  - Skipped: H12 (quick clicks answered slowly on a software-GL box). With Alex (they change what the game does): a
    reach overlay or a plan that explains itself (H1), counting an unfinished war (H11), what the eagle and crown
    marks and a favour's spending should say (the ledger's "Round 3").
- **The tests read the Road from a file of their own** (`tests/runner.gd`, `tools/test_one.gd`: `Tour.PATH` to
  `user://test_tour.json`). The rank counts the Road's medals, so on a machine where someone had walked the Road (the
  playtester, the same day) six of `test_v27r`'s rank facts went red ("an empty record is an ensign's …"): the suite
  depended on whether the player had played. Alex's own machine would have done the same.

## v2.8 — 27 Nov 2026: weather, the Charge and the Globe (rules 25)

Alex walked v2.7's rc2 and asked for five things, each by name: weather ("what optional things could we add in to
spice up gameplay such as weather?"), combat that feels more engaging, the real world as a map, a tutorial that counts
on the Marshal's Road, and more to the Road and to a career. Eight lanes built them at once (each lane's notes, with
every table: `docs/v28/`). New games are stamped **rules 25**. Both of its new rules are a table's choice, off in
Standard, and with both off a war is exactly rules 24's: the same 16 AI wars on the Known World give the arena's
fingerprint `c8eb04e0cf68` on v2.6.1, on v2.7 and on v2.8 (`arena.gd -- map=known24 n=16
seats=general,veteran,recruit,hask deal=draft levee=3 seed=500`, run on an export of v28 at 7939f06 with every other
lane's work beside the engine: 0 repairs, 0 violations), and `tests/test_v28.gd` plays the Known World and the Ring
under 24 and 25 to the same world every round. Every save replays by its own rules: under rules 24 neither switch does
anything, and a save from before v2.8 loads with fair skies. Rules 25 also refuses one sheet no screen or AI writes:
two columns ordered across one border that holds six (the outside review, RV-012, below).

### Weather (rules 25, a table's rule; `engine/weather.gd`)

Off in Standard and every older preset; on through Custom (Rules → Weather: "Fair skies" or "Storms, mud and snow"),
or with the new preset below.

- **One region a round has weather,** shown while the round is planned with the next round's forecast beside it, so
  it is never a surprise. It reuses what a player already knows; there is no new arithmetic.
  - **Storm** over a region: every sea crossing touching it is closed this round, both ways (no attack, no surge, no
    regroup march across it). A storm falls only where a drawn sea lane touches the region.
  - **Mud** in a region: every border into its lands holds six, like a pass (a column of six from each land, reserves
    and surges included). Open ground only: grass, forest, moor, coast and ash.
  - **Snow** on a region: no surge (no second wave) goes into its lands this round. Mountains and snowfields only, and
    only in a war with surges.
  - Which kinds a region can have comes from its `regionTerrain`, and the region and the kind are drawn evenly among
    those that fit (a desert gets only storms, where the sea touches it).
  - The regroup phase comes after the round's battles, when the world is already on the next round, so it marches
    under the coming round's sky.
- **Nothing new is saved.** The weather is `Rng.derive_stream(match_seed, round, "weather")`, the seed riding on the map
  (`MapDef.weather_seed`); `config["weather"]` is saved with the war. The round's first event is `Weather` (it changes no
  state; `view_events.gd` passes it through). The weather never stops an order at resolve: an order it forbids can't
  be sealed (`Validate.validate_sheet` refuses it, and the session's `set_attack`, `set_surge` and `add_move` say why in
  words).
- **The AI never orders what it forbids** (`engine/ai.gd`, `engine/maneuver.gd`): no attack or threat counted across a
  stormy sea, columns into mud held to six, no surge into snow, no regroup across a storm. The advisor's plan is the
  AI's, so it obeys too: 0 AI sheets repaired by the engine in every weather war.
- **Foul Weather, a sixth preset:** "the full war, in storms, mud and snow": Standard's war with the weather, nothing
  else.
- **The arena** (`docs/v28/rules.md`; four seats, general, veteran, recruit and Hask, lands claimed in turn, levée 3,
  seed 1000, the same seeds off and on; every weather row 0 repairs, 0 violations). The Known World's 120 off are v2.7's
  own fingerprint, `9f7f539724eb`, unchanged:

  | map, wars | weather | median length | seats | lead changes | won from behind | within 3 |
  |---|---|---|---|---|---|---|
  | Known World, 120 | off | 8 | 32 36 22 30 | 1.8 | 27% | 35 of 117 |
  | Known World, 120 | on | 8 | 33 27 27 33 | 1.5 | 26% | 33 of 119 |
  | Known World, 120 | on, a clear round in three | 8 | 31 32 21 36 | 1.7 | 27% | 38 of 117 |
  | Wide World, 40 | off | 10 | 5 13 10 12 | 2.0 | 25% | 12 of 36 |
  | Wide World, 40 | on | 10 | 9 8 10 13 | 1.6 | 35% | 9 of 38 |
  | The Ring, 40 | off | 10 | 8 10 10 12 | 2.4 | 27% | 11 of 39 |
  | The Ring, 40 | on | 10 | 9 10 10 11 | 2.1 | 32% | 16 of 40 |
  | The Globe (first cut), 40 | off | 12 | 14 9 10 7 | 1.9 | 12% | 2 of 39 |
  | The Globe (first cut), 40 | on | 12 | 9 13 10 8 | 2.2 | 12% | 8 of 35 |

  Weather is fair (the seats as even or more so), it doesn't change a war's length, and on drama it is close to
  neutral: the Known World's lead changes dip within reach of noise while its wins from behind and close finishes hold;
  the Ring and the Globe finish closer with it; the Wide World is mixed. A clear round in three softened it to almost
  nothing measurable, and two regions a round read no better on the Wide World or the Globe, so it is one region,
  every round. (The Globe rows were measured on its first cut, be0f139's 47 lands, not the final map.)

### The Charge (rules 25, a table's rule)

Alex: "how can we make combat feel more engaging". The first-hour lane named what was missing: every exchange is three
steady volleys, so a battle's only decision was whether to keep paying. The Charge is a call, not a system. Off in
every preset, Foul Weather included; on through Custom (Rules → Charge: "Volleys only" or "Bayonet charges").

- **Who and when:** the attacker, at a battle call, after an exchange (never before the first), the moment Press on,
  Reserves and Fall back are offered.
- **The throw:** each side adds its men to **twice its die** (a pip is worth two men). Walls (a fortress or a capital)
  add a pip to the defenders; every defender counts, the dug-in garrison too; an even throw is thrown again. The
  winner loses half as many men as the loser had (rounded down) and keeps at least one, and the battle is over. It is
  recorded in the sheet's calls (`Combat.CALL_CHARGE`, `"c"`) and replayed like the other calls.
- **Fortune** can't throw a charge again, but its luck goes into the battle's, so Fortune's ledger counts it like any
  fight's.
- **Not offered** in a melee of fronts, a border clash, the spoils or a scramble; in a war of one-roll battles; or into
  a land under mud or snow. Into a pass it is.
- **Why twice the die:** at one pip a man (the one-roll battle's throw) a charge is the favourite's free win and the
  underdog's hopeless one. At two, 5 against 7 charges at 32% (fought out, 22%) and 8 against 4 at 81% (fought out,
  95%, but keeping two or three more men).
- **The standing orders:** a new one, **Charge** ("Fix bayonets: your officers charge at the first call where a charge
  has one chance in three or better, and never fall back"). With the rule on, All in charges once its reserves are in
  when the charge is the better chance, Officer's judgment when it is clearly better (ten points, and one in four at
  least), and Fall back if it turns and To the last man never. With the rule off every order calls exactly what it
  always did (`test_v28` checks every order on 144 pairs).
- **Where no charge can be called** (a melee, mud or snow), the Charge order fights All in (0e6925d). As first built it
  fell through to To the last man with no reserves there; the rules lane found it on its own hostile reread after the
  first handover. Only commanders under the Charge are touched, and that order exists only with the rule on.
- **The commanders' tempers:** Hask and Oren fight under the Charge where it's played, Ysolde's All in charges on the
  odds, Quill never.
- **On the battlefield** (`battle_theater.gd`, 940c7d8 and the lane's final at af59f38). Whenever the engine says this
  side may charge, the battle plate offers **⚔ Charge · unlikely 19% (C)** beside Reserves and Fall back: the order
  card's word and number (`OddsSaid`), and the odds line adds "charge: unlikely, 19%" to pressing on's. C calls it.
  Its tooltip says the rule. Then the moment: a 1.3 s run-in (CHARGE! across the field, the line goes in, the feel's
  drum rolls up, the charger's bark), one pair of dice at the drum's peak, the plaque (each side's men plus twice its
  die, the walls as pips), the loser's men all fall and the winner's share with them, and the battle ends as any battle
  does. The throw is the one the engine recorded. A charge is always the top of the feel's scale. A charge made by the
  officers or a rival plays the same moment from the log. A charge settles every exchange after it in one throw (about
  3 s), so it can only shorten a battle. The order card's standing orders list the Charge where the table plays it
  (`Combat.stances_for`).
- **How to Play's Charge page,** after Weather, in the book when the rule is (bbd2674): who may charge (the attacker,
  one column, into a pass too; never a melee, a clash, the spoils or a scramble, nor into mud or snow, nor in a war of
  one-roll battles), the throw, what it costs, Fortune's part, and the standing orders in the engine's own names and
  words (`Combat.stance_name`, `stance_help`). Like the weather's page, it says how to turn its rule on from `rules.gd`
  itself: the Custom card's row and choice, and any preset that has it on. Its painting is `howto_charge.webp`.
- **The arena** (the weather's four seats and seeds; Hask under the Charge, the general and the veteran under
  Officer's judgment, the recruit To the last man; an upset is an assault won against opening odds under 30%; every
  row 0 repairs, 0 violations, the same length). The Known World's two 120-war Charge rows were run again after the
  All-in fix (6a317f8):

  | map, wars | rules | settled by a charge | the charger won | upsets a war | lead changes | won from behind | within 3 | seats |
  |---|---|---|---|---|---|---|---|---|
  | Known World, 120 | Standard | | | 2 | 1.8 | 27% | 35 of 117 | 32 36 22 30 |
  | Known World, 120 | the Charge | 21% of assaults | 56% | 3 | 1.6 | 26% | 28 of 119 | 31 34 22 33 |
  | Known World, 120 | weather | | | 2 | 1.5 | 26% | 33 of 119 | 33 27 27 33 |
  | Known World, 120 | weather and the Charge | 20% | 56% | 2 | 1.6 | 25% | 33 of 119 | 27 34 27 32 |
  | Known World, 40 | the Charge at one pip (`cp=1`) | 23% | 80% | 2 | 2.1 | 30% | 9 of 38 | 10 8 7 15 |
  | Wide World, 40 | Standard | | | 2 | 2.0 | 25% | 12 of 36 | 5 13 10 12 |
  | Wide World, 40 | the Charge | 20% | 61% | 3 | 1.8 | 17% | 8 of 38 | 12 8 13 7 |
  | Wide World, 40 | weather and the Charge | 21% | 61% | 3 | 1.6 | 30% | 8 of 37 | 8 10 13 9 |

  The commanders use it (about one assault in five is settled by a charge); it's a gamble, not a free win (the charger
  wins 56 to 61%, where at one pip it was 80%); upsets rise from about 2 a war to 3; the length and the seats don't
  move. On its own it costs the Known World some close finishes (35 to 28 of about 118); with the weather they're level
  with the weather alone (33 of 119) and near Standard's (35 of 117). Before the All-in fix the two rows read 27 and 36
  close finishes, within noise of these. (The arena prints upsets rounded to a whole number a war.) The rules lane's
  notes have the same rows with the margins.
- **No preset takes it yet** (the rules lane's answer): its battles are livelier, the war-level numbers don't argue for
  it, a preset picked by name should do what the name says, and it has had a night of life and no human hand on it.
  When Alex has played it, the question is whether Foul Weather (or Standard) takes it, measured the same way.
- Evidence: `tests/test_v28.gd` 51 checks and `tests/test_v27.gd` 109, run on v28's tree by the director at the carry
  (the weather and the Charge, both sides of the gate, whole wars replayed, the RV-012 fix below). Probe `v28f`'s
  Charge facts are under the feel of a battle.

### The weather on the war's screen (`docs/v28/war.md`)

Display only: what the weather does, and the words it's said in, are the engine's (`Weather.line`, `Weather.rule_text`,
`session.storm_text`). With the rule off nothing here shows, no land is flagged and nothing is drawn: the screen is
v2.7's.

- **The forecast plate** (`weather_plate.gd`), top left under the round's plate (and under the crowns or the sealed
  order when the war has one): THIS ROUND and NEXT ROUND, each with its sign, its line ("Storm over Midsea") and what it
  does ("No crossing by sea touching it this round."), or "Fair skies". It stands from the deployment through every
  planning phase and the round's report, where THIS ROUND is the round fought. A forecast that changes flashes its row
  once as the orders open, silently.
- **The region wears it** (`weather_marks.gd`, on the chart and the 3D land alike): the ground turns slate under a storm,
  brown under mud, white under snow; rain slants and snow drifts down the screen over its lands; its sign and word
  (STORM, MUD, SNOW) stand by the region's name in the first of ten spots nothing else stands on. A crossing the storm
  closes is drawn in dull red, struck through, in place of the gold dashes: exactly the crossings `Weather.closed`
  closes. Over the Globe's seam a closed crossing is both its halves in red, the strike on the longer.
- **Where an order is given, the reason** (`weather_facts.gd`): the land card's and the orders panel's Attack chip
  reads "Storm: no crossing", disabled, with the session's refusal in its tooltip; under mud the tooltip leads with
  "Mud: six at a time: 6 go from Firth, against 4 now", and the order card reads "Mud in the Spine: no more than 6 may
  go from Firth at a time. Attack from another land too to bring more." where it would have called the mud a pass. An
  attack given anyway (a drag, a click) is refused with the session's words as a toast; a surge into snow likewise.
- **What could come at a land holds to the weather** (`board_facts.gd` `threat_on`): the sword plates, the seal's
  walk-in warning and the order card's danger line count no man who can't cross a stormy sea this round, and no more
  than the mud's column from each land.
- **The signs:** three enamel medallions (`assets/hud/weather_<kind>.png`, 28 px on the plate, 18 px on the map); each
  is drawn in code when no picture is installed.
- **The threat reading says nothing of a charging rival, on purpose** (ce79a3f; no game file changed). The plates
  count men, and a charge doesn't change the count. Where the line warns (6 held, 9 to 11 come), a charging rival takes
  the land less often than one who fights it out (72 to 83% against 91 to 98%); where a charge lifts a rival's odds, he
  is behind and stays under even (42% at most, over every case from 1 to 15 held). `test_v28w` pins it, so a retune of
  `CHARGE_PIP` flags the decision: in all 215 cases where the line warns, the charge never beats fighting it out.
- Evidence: `tests/test_v28w.gd` 18 checks, run on v28's tree by the director at the carry (over 40 rounds every crossing the engine closes, every mud cap and
  every surge into snow says its words, 160 closed, 228 capped, 36 snowed, and nothing else says a word; under a storm
  nothing comes at Throne over the closed crossing, where with the rule off it would be 20); `test_v27w` 25 and
  `test_v113` 33 unchanged. Probe `v28w`, 27 facts, all green on v28, at 1440×900, at Large text and on the laptop (the
  plate under the round's on all three screens, the four crossings a storm over the Southern Rim closes drawn closed,
  round 2's THIS ROUND what round 1's NEXT ROUND said, the toast, the mud's words, nothing drawn with the rule off),
  and its `charge` part, 9 facts at Large and on the laptop against a stand-in of the order card's picker (the five
  orders, the Charge last, its word whole, the opened list in the window). At
  the land's lowest quality the frame rate held with the weather falling: 60.0 frames a second against 60.0 without, on
  v28 on this PC (53.4 against 52.0 on an earlier run).

### The words and the voices (`docs/v28/voices.md`)

- **The round's report** (`recap.gd`) gives a line for each region under weather, opening on the engine's headline and
  saying what it did ("Storm over Midsea: its crossings by sea were closed."), and where it touched a commander at the
  table, what it did to him ("Dad's ships at Throne stayed in harbour."; "Dad's columns into Vale were held to six from
  each land."; "Dad's attack on Pass had no second wave behind it."), in the others' parchment: a hindrance, not a
  loss. A round with nothing but the weather in it is still "A quiet round. Nobody lost an inch."
- **The advisor's forecast** (`table_talk.gd` `forecast()`, `weather_said.gd`): as the reinforcement phase opens, when
  next round's sky touches a living commander at the table, he says what it will do (the plate names where; his lines
  are fixed audio). Once a round, two wordings a kind, so twice a war a kind at most; after a claim, the last round,
  round 1's "reinforce" and the last stand, before the usual remark on the standings.
- **A rival's word on the weather,** once a war, when he held land under it and has no grudge to speak: Hask's storm
  ("Bah! A storm, and the Bear's ships sit in harbour like ducks in a bath!"), Oren's mud, Varek's snow ("Snow. It will
  bury someone's army... Not mine.").
- **The Charge in the report:** just before the battle's own line, who charged, the men left on each side as it went
  in, and whether it carried ("Dad charged with the bayonet at Vale, 6 men left against 3, and carried it.") or broke;
  coloured by what it was to the player.
- **The barks,** each 1.3 s or less, trimmed to 0.12 s after the last word: the advisor's "Charge!" (0.82 s) or "At
  them, lads!" (1.24 s) on the player's own click, Hask's "Over the rail!" (1.30 s), Oren's "Tally-ho!" (0.98 s),
  Varek's "Forward." (0.88 s) as his front charges; and once a war, as the call's buttons first offer the Charge, the
  advisor: "The bayonet, Commander. One throw settles it... win or lose, all of it." (6.08 s; the battle is waiting on
  the player then, and it never plays under auto-roll). A bark plays inside the run-in over the drum, and the throw is
  timed by the run-in, not the line, so a bark holds nothing (`docs/v28/first.md`). Quill would never; Ysolde and Imre
  go in to the drum alone. The ordinary exchange has no barks: a voiced line would hold an auto-rolled battle up to
  three seconds.
- Evidence: `tests/test_v28v.gd` 21 checks and `test_v27v` 93, run on v28's tree by the director at the carry. Probe `v28v`, 9 facts, 4 shots, in the
  voices lane's tree on v28's engine at 4c1d74c, before the Charge's words (every round of a five-round weather war
  reports the sky the engine's event put over it, 5 of 5; the forecast exactly when it touches Dad, 2 of 2, heard in
  his own voice; nothing of a sky that touches nothing of his).

### The feel of a battle (`docs/v28/first.md`; every war)

Picture and sound only, scaled by the stakes. No battle is longer: every beat rides a timer the battle already had, so
Space and Escape are as instant as they were. No outcome moves: `feel_rules.gd` and `battle_feel.gd` name no session,
world, engine or dice stream, and the shake and smoke throw their own dice (the tests check both).

- **The stakes** (`FeelRules.stakes`): the men at risk (the smaller side, twice over), +0.3 when the throw can end the
  battle, +0.25 when a capital hangs on it. A capital's deciding throw is 1, the full treatment; under 0.12 a throw
  neither shakes nor flashes (three against two's deciding throw shakes about 3 px at most).
- **Anticipation:** a throw that can end the battle dims the field a touch while the dice are in the air, over a new
  drum (`roll_deciding`).
- **Impact:** each man who falls shakes the field with a warm flash and smoke; the volley is layered by the men in it
  (a skirmish its muskets alone, up to the big gun and the drum for an army); the loser's count pops and its "−1" is
  written bigger; the killing blow hits hardest.
- **Aftermath:** the end is heard from the player's side: his men cheer when they win, and when they lose they groan
  (`groan`, new) while the enemy's cheer carries from across the field. A capital taken on the field has its sting
  (`capital_sting`, new). **A line nearly spent wavers:** its count trembles and goes pale, and its painted men sway.
- **Films:** *Cutscenes and living paintings* shakes in full (16 px at most), *Living paintings only* at 60%, *Still
  paintings* not at all (no flash, dim or drift; the sounds and the numbers' colour stay).
- **The sky over a battle:** a battle fought under the round's weather wears it: a storm's slanting rain under a dark
  blue-grey sky with lightning now and then and a far rumble, mud's steady rain under a brown sky, snow drifting under a
  pale one. Still paintings keeps the colour and nothing falls; the sky clears with the battle. A war without weather
  never asks.
- **The Charge's moment** is this lane's too: under the Charge, above.
- Evidence: `tests/test_v28f.gd` 24 checks (among them that the feel waits on nothing: no await, no touch of the
  battle's state or clock) and `test_v27f` 30, run on v28's tree by the director at the carry. Probe `v28f`, 43 facts,
  on v28's own tree (940c7d8 with the lane's final four files over it; e5067dc, af59f38):
  - a live battle, Dad's 15 at the Gate's 9: 21 hits, the drum before the deciding throw, the killing blow at stakes
    0.88, the field shaking 5.8 px of the 9.6 allowed under Living paintings, counts popped on 18 of 21 hits, the cheer;
  - the length: the medians of four runs each over the night, 15 or more a side, 28.95 s with the feel against 28.88 s
    without (a battle off its own log is never the same length twice: the dice's flights and frame-timed waits);
  - a capital's deciding throw at stakes 1.00 with its sting, shaking 9.1 px; Still paintings 0.0 px, no flash, no dim;
    Escape mid-fight closed in 16 frames;
  - the sky (a storm's 140 drops, snow's 90 flakes, colour only under Still paintings, cleared with the battle), and a
    war without weather under a clear sky; on the land, 21 of 21 shaking hits reach the land's camera;
  - the Charge: never offered without the rule; "Charge" among the standing orders; the plate's "⚔ Charge · unlikely
    19% (C)", called by C; the throw landing 3.04 s in after the 1.3 s run-in; one throw as the engine recorded (6 +
    2×1 against 10 + 2×5, the Gate holding with 7); the round replaying to the same world with `["c"]` on Dad's sheet;
    a charge off the log playing the same moment;
  - a Foul Weather war with the Charge on (seed 40, mud in Southshore): the forecast plate, the battle under the mud's
    rain as `engine/weather.gd` says it, no Charge offered into mud, the sky closing with the battle.
  Probes `v23` (69) and `calls` (7) passed in the lane's tree with the feel in.

### The Globe (`maps/globe47.json`; `docs/v28/map.md`)

An eighth map: the world as it stood in 1812, in 48 lands and seven regions, for two to five commanders. Alex asked for
"the real world map" with island crossings such as Hawaii to jump from North America to Japan. It is our own cut of
the real world with our own names, not a copy of any other game's board: we took the idea, not a board. Eighth in the
map list: "The world of 1812: islands make every ocean a door, and the Pacific wraps."

- **The regions and their worth:** North America 3 (8 lands), South America 2 (5), Europe 5 (9, Prussia among them),
  the Porte 4 (6), Africa 3 (7), Asia 5 (7), Oceania 2 (6). The names are 1812's (Hindostan, Rupert's Land, Barbary,
  New Holland, the Porte), spelt as now for the ground itself (Kamchatka, Madagascar). Prussia joined as the 48th land
  on 27 Nov at the director's ask (a Napoleonic game without Prussia is missing something), and the id stayed
  `globe47`.
- **The islands make the oceans doors,** so no region has fewer than three gates: the Sandwich Islands join America's
  Pacific coast to Japan and the Philippines (the one Alex named); Iceland joins Rupert's Land to Great Britain and
  Sweden; St Helena joins Brazil to Guinea and the Cape Colony; Mauritius joins Madagascar to Hindostan and New
  Holland; New Zealand joins New South Wales to Chile. And two crossings without an island, both set from the fairness
  numbers below: New England to Great Britain (without it North America was a fortress at four seats), and Brazil to
  Guinea across the Atlantic's narrows, bulge to bulge (without it South America was one at five, a961818).
- **The Pacific wraps:** the map's west edge is its east edge. Four crossings go over the seam (the Sandwich Islands to
  Japan and to the Philippines, Russian America to Kamchatka, Chile to New Zealand). The chart draws each as two dashed
  halves; on the 3D land a frigate sails each half and a column sails off the edge it leaves by; an order across it is
  two arrows, one off the edge and one in at the far edge, with no arrow across the middle of the map.
- **The picture:** a land's seed points may carry their own reach (`mapgen.mjs`; only the Globe gives one, and every
  other map's art regenerates as before), so the Globe traces shapes a player knows: Hudson Bay, Florida and the Gulf,
  the taper to the Horn, Africa's bulge and the Cape, India's wedge, Italy's boot, a Black Sea. The region names are
  placed by hand. Its 3D land is built a cell to 4 map pixels (it cost 8.3 ms a frame at 3, against the Wide World's
  4.5; about 6.2 against 5.3 at 4).
- **A region's bonus sits by its own name, on every map** (`map_board.gd` `_bonus_spot`, a961818). The search took the
  first clear spot near a region's name and never asked whose name was nearest: on the Globe's land the Porte's "+4"
  sat at the end of SOUTH AMERICA, Africa's "+3" by OCEANIA, Europe's by THE PORTE. Now a spot nearer another region's
  name than its own isn't clear. Probe `v28m` holds it for every map, on the chart and the land at the fit: before the
  change it failed on six maps of the eight (the Known World's land had four bonuses astray), after it on one, the
  Ring's land, where the Crown's "+7" has no clear spot at all and stays on its own name as `v114` allows. Bonuses moved
  on the Known World, the Wide World and the Thousand Isles' land as well.
- **Fairness** (`tools/study/alps.gd`, the veteran in every chair, Standard as New War has it, 60 wars a row, seeds
  2700 on, the final map with Brazil to Guinea unless marked):

  | seats | by chair | by draft order (1st chooser first) | lead changes · won from behind |
  |---|---|---|---|
  | 2 | 30 · 30 | 33 · 27 | 1.2 · 6% (conquest 30 of 60) |
  | 2, the hard AI against the veteran (before Brazil–Guinea) | 26 · 34 | 27 · 33 | 1.2 · 8% (general 32, veteran 28) |
  | 3 | 18 · 20 · 22 | 17 · 18 · 25 | 2.7 · 21% |
  | 4 | 14 · 19 · 14 · 13 | 3 · 5 · 18 · 34 | 3.2 · 18% |
  | 4, dealt at random | 16 · 13 · 18 · 13 | (no draft) | 2.9 · 26% |
  | 5 | 13 · 15 · 11 · 5 · 16 | 2 · 5 · 5 · 23 · 25 | 3.0 · 35% |

  Fair by chair at every size (the chair is what the game hands out; who drafts first is rolled), and by draft order at
  2 and 3 seats. At 4 and more the veteran AIs' first claims all walk into the middle (a capital stood in Europe, Asia
  and the Porte in 60 wars of 60), wear one another down, and whoever claims last gets the edges: the AI's draft habit
  v2.7's study found on every map, whose fix is in `engine/ai.gd`, not the map (dealt at random a capital region wins
  18 to 32% of its wars, where 25% is even). Worth 4, North America was a fortress (its capital won 46 of 60 four-seat
  wars), so it is worth 3 and New England reaches Great Britain; at five seats South America was one (a capital there
  won 28 of 33, from behind 10%), so Brazil reaches Guinea (20 of 37, from behind 35%). Tried on the same seeds and not
  kept: richer middles, fortresses at Constantinople and Cairo, fewer borders for the Porte and Asia (the skew flipped),
  a Caribbean crossing (better at six seats, worse at four, and at five South America still won 25 of 35).
- Evidence: `tests/test_v28m.gd` 23 checks and `test_v27m` 41, run on v28's tree by the director at the carry (the
  graph, every region three gates or more, the islands' doors, the 1812 names where they lie, the art against the
  rules, the wrap's halves, the deal and claim quotas at 2 to 6 seats, wars at 2, 4 and 6 seats replayed to their
  hashes, a session that boots on it). Probes, by the director's count: `v28m` 33 facts (every map's bonuses on the
  chart and the land; an order from the Sandwich Islands to Japan draws no arrow across the middle of the map), `v114`
  23, `v27m` 31.

### The Marshal's Road (`docs/v28/tour.md`)

- **A tutorial won counts as First Command.** Alex: "if the player chooses the tutorial, have that count as progress
  towards The Marshall's Road so they don't have to repeat the same map they just beat." The tutorial is First
  Command's ground and rival, so it is scored by the posting's own terms (bronze the win, silver adds Oren's capital,
  gold adds a walk-in), marked as earned in the tutorial. A tutorial lost writes nothing; a tutorial after the
  posting's own war can raise the medal, never lower it; the posting fought after a tutorial medal, at the same medal or
  better, becomes the record. A tutorial won before v2.8 is credited once, as bronze, when the Road next opens (the
  career's log says it was won, not how). The tutorial's ending offers **On to the Road** first when it earned a medal.
- **The Far Postings, a second leg of five** (XI to XV), each teaching what the first ten don't. It opens once five of
  the Road's ten are won (any five), two open at a time; a tab on the Road turns the sheet to its own shorter road,
  ending at a gold star, "The far frontier". The Road's own ten, its baton and the record's count are unchanged. A
  posting whose map or rule isn't in the build isn't on the leg.

  | | Posting | Ground | Rivals | Bronze · Silver · Gold |
  |---|---|---|---|---|
  | XI | The Quarrel | The Known World, a Capital war, round 1 staged (each strikes the other) | Hask, Imre | Win · take no land of theirs before round 4 · win before the last round |
  | XII | The Treaty | The Known World, a treaty with Quill | Quill, Ysolde | Win · take not one of Quill's lands · take the Viceroy's capital too |
  | XIII | The Crown Retaken | The Marches, Queensholt his, +2 recruits a round for us | Varek | Hold Queensholt at the end · never lose Southhaven · win too |
  | XIV | The Long Retreat | The Wide World, 6 rounds, Varek and Hask sworn together | Varek, Hask | Still hold Highcourt · keep a whole region · thirteen lands or more |
  | XV | The Ocean Road | The Globe, weather on | Imre, Quill, Hask | Win · lands in five of the seven regions · hold the Sandwich Islands from round 8 to the end |

- **The bench** (`game/tour/trial.gd`, an AI in our seat, n=30 unless marked): the Quarrel won 63% / 53% (veteran /
  general); the Treaty 33% / 40%; the Crown Retaken won 30% / 60% (n=20; first drawn at 3% and 17%, re-armed with +2
  recruits a round); the Long Retreat Highcourt kept 40% / 47%, thirteen lands 27% / 27%; the Ocean Road on the final
  Globe won 45% / 20% (n=20, ±20 points), its gold in 22% of the veteran's wins and half the general's. The medals that
  ask for restraint (the Quarrel's patience, the Treaty's promise) read 0%: no brain on the bench holds back.
- Evidence: `tests/test_v28t.gd` 48 checks, run on v28's tree by the director at the carry (the tutorial played headless, lost, bronze, silver and
  gold, the posting taking the record over, the credit found once; every far posting played to its end and judged as
  itself, the seals, the four new conditions, the record's `road()` still the ten), watched failing first on v2.7's
  `tour.gd`; `test_v27t` 76. Probe `v28t`, 29 facts, and `v27t` 35, in the tour lane's tree on v28's weather engine
  with the Globe's first cut copied in (the real tutorial won through the game screen on the advisor's plan, 6 to 5,
  First Command: Bronze on its ending, On to the Road first; the far sheet sealed and open at four screens; the Quarrel
  begun as a Capital war with its staged round).

### The career (`docs/v28/record.md`)

Nothing here touches `engine/`: the career is outside the war.

- **A rank is worn,** once the record holds a war: the board on the player's face in the roll call and on the setup
  card, "Colonel Dad" on the war's ribbon when it fits, on the ending's standings and a victory's headline (the rank the
  war was fought at; the promotion stays the rank plate's beat, which now steps the board through each rank passed),
  and in the service record. At a table of two people nobody wears one.
- **The ranks page:** eight boards, each held rank with what it took ("Held · 22 merit · in your 10th war, 19 Nov";
  ranks reached before v2.8 read back from the war list), what the next asks, and how merit comes.
- **The honours of war:** wars, battles won, lands taken (and walked into), capitals taken and lost, the longest odds
  won ("1 in 9: 2 against 6 at Vail, Breckenridge and Vail, 21 Nov"), the map most fought on, the nemesis and the one
  beaten most. The lifetime counts are kept from v2.8 on, never invented for older wars, and an older record's page says
  from which war they count.
- **The Road's medal painted** on the ending's shelf, bronze, silver and gold (the round medal, a road climbing to a
  flag), the empty place the bronze in shadow.
- **The Far Postings** add merit at the Road's rates, and every one won is **a 30th decoration, The Far Postings**,
  pinned on the war that wins the last of them. The last rank still asks for the Road's first ten.
- **RV-011 F1 fixed** (the outside review's medium, deferred in v2.7): an ending shown again after the Road's write had
  failed now shows the promotion the medal brings, and the record keeps it (watched failing first: "General to General",
  now General to Marshal, the war counted once).
- Evidence: `tests/test_v28r.gd` 36 checks and `test_v27r` 104, run on v28's tree by the director at the carry. Probe `v28r`, 62 facts, 0 failed, 18
  shots, and `v27r` 119, on v28's own tree at 80a72b0 with the tour lane's second leg carried (the ribbon "Colonel Dad"
  whole, a real war's ending, the ranks and honours pages against `Career.honours()`, The Far Postings pinned on and
  painted, a fresh record wearing nothing, the player's own career and Road untouched).

### The shell (`docs/v28/shell.md`)

- **Eight maps on New War:** the names are measured at their full 26 px, and where the longest won't fit a card every
  name is drawn smaller, all alike, never under 18 px, each whole on one line.
- **The weather on the setup screen:** the rules card's Weather row comes from `Rules.RULES` by itself. A preset with
  the weather turned on is said in the preset's sentence and then "And the weather: a storm, mud or snow somewhere each
  round, forecast a round ahead." "To win" never reads the weather.
- **How to Play's Weather page,** after Supply, in the book when the rule is: what a storm, mud and snow do in the
  engine's own words (`Weather.word`, `Weather.rule_text`, filled in as the page is shown), the forecast, and the regroup
  marching under the next round's sky, with its own painting (`howto_weather.webp`). It says how to turn the weather
  on from `rules.gd` itself: Customize… → Weather, "or choose Foul Weather. Every other preset leaves it at Fair skies."
  (It had said every preset keeps fair skies, which the sixth preset made wrong; bbd2674.)
- **The Charge on the setup screen** (bbd2674): its row on the rules card, which now has thirteen rows and stands whole
  at all three sizes without giving way (if a card ever runs past the screen it gives way a step at a time, then
  scrolls); a preset with the Charge on is said in the preset's sentence and then "and the Charge: an attacker may
  settle a battle in one throw with the bayonet." Foul Weather has its own sentence: "The full war, every rule on,
  fought through storms, mud and snow."
- **The Rules picker, shut, shows the preset's name alone** ("Foul Weather"); open, every preset in full. Sized to Foul
  Weather's full name (395 px) it had widened the column and narrowed every map card by 42 px.
- **The title's lit door follows the tutorial and the Road.** The tutorial had been lit only until it was begun: a
  first-timer who left it halfway or lost it came back to nothing lit. Now it is lit until it is won ("Finish the
  Tutorial" once opened), and then the Road's card is the lit door, first in the column with its first medal ("1 of 10
  won. Next: ..."), New War under it. A saved war still comes first; with every posting won nothing is lit.
- **The rank badge** on the title, top right, only once a rank is worn; a click opens the service record.
- **The readme in Dad's zip** (`scripts/dad_readme.txt`, 6efe3a1) lists the Globe, Foul Weather, the Charge, the Far
  Postings and the rank.
- Evidence: probe `v28s`, 104 facts, 33 shots, with `v27s` 137 and `v18` 19, on v28 at b19301f with the record lane's
  and the map lane's files (`docs/v28/shell.md`, wave 2: eight cards whole at all three sizes; the Weather and Charge
  pages after Supply, each in the book exactly when its rule is, with its own picture, its words whole and the engine's;
  the thirteen-row card whole with Done on screen; the six presets and Custom whole in a 300 px picker, the map list
  keeping its width; the lit door in six cases; the badge reading "Colonel" clear of the doors). Earlier, `v25` 45 (all
  24 How to Play pages fit, before the Charge's page).

### New art, sound and voices

Installed as Claude's picks, chosen by measure, for Alex to accept or reject afterwards in the review table (a
rejected picture or sound comes out, and the drawing in code or the fallback sound comes back):

- **Ludo,** each batch with the credits its lane's notes give:
  - `v28f_sounds`: `groan`, `roll_deciding` and `capital_sting`, take A of each, 18 credits (`docs/v28/first.md`);
  - `v28s_weather`: `howto_weather.webp`, take A of three, 1.5 (`docs/v28/shell.md`);
  - `v28s_charge`: `howto_charge.webp`, take A of three (the line going in at defenders behind a stone wall), 1.5
    (`docs/v28/shell.md`);
  - `v28r_road`: the three Road medals, take B (the round medal), 6.0 (`docs/v28/record.md`);
  - `v27r_medals`: `far_postings.webp`, 1.0 (`docs/v28/record.md`);
  - `v28w_signs`: storm B, mud A, snow A, 6.0 (`docs/v28/war.md`).

  The balance read at the gate: 3,966.7 credits, and the account counts 28 used this period. The lanes' figures above
  add to 34.0, so two of them overlap; the account's count is the one to trust.
- **ElevenLabs:** `v28v_voices`, the nine weather lines (the advisor's six forecasts in his own clone; Hask, Oren and
  Varek in their cast voices), 18 takes, 1,526 characters, about $0.12, every take keeping every word as heard back; the
  Charge's six (the advisor's two barks and his offer, Hask's, Oren's and Varek's barks), from 30 takes, 633
  characters, about $0.05, made with `tools/elevenlabs/el_v28v.py` and installed as Claude's picks.
- **Made, not installed:** `v28t_far_briefings`, the five Far Postings' briefings in the advisor's clone, 15 takes,
  2,670 characters, about $0.21, with the voices lane's picks as advice only.

### The outside review (27 Nov)

One round, RV-012, Codex, on the engine slice at ce79a3f (`docs/v28/rules.md`, "The outside review, RV-012"). One
finding, medium, in two halves; each was checked here before it was believed.

- **"Reserves refill a muddy border's column past six": rejected, by design.** Mud is six at a time, like a pass, and a
  pass has held six at a time since v1.7: reserves top a thinned column back up to six, never past it.
  `tests/test_v17.gd` pins it ("reserves storming a pass top the column up to six, never past it", 60 battles), and
  `test_v28`'s mud test pins mud's own.
- **"Two packets of six from one land into one pass or muddy land both validate": real, older than v2.8, fixed behind
  rules 25** (cbdfeb9). Each packet was checked against the column alone, so a hand-made sheet could send twelve across
  a border that holds six; under rules 21 to 24 it resolves as a melee of two fronts. Now the men ordered across one
  border, all packets together, may not exceed its column; rules 24 and under validate exactly as before. Nobody but a
  hand-made sheet writes one: the session keeps one order a border, the AI one packet per target and land, and its
  scripted sheets now keep the first of a border named twice (`Ai.staged`). No saved war changes. The director watched
  the new test fail on the old `validate.gd` (49 passed, 2 failed) and pass with the fix (51). Standard's 16-war check
  is still `c8eb04e0cf68`.
- **The arc is closed with no confirmed high.** RV-011 F1, deferred from v2.7, is fixed (16075ce; the career, above).
  The verdicts are in `docs/reviews/findings.jsonl` (24bd9e2).

### Evidence (the gate, 27 Nov, on v28 at e4ca933)

- **The full suite:** `CONCURRENT ok passed=1530 failed=0`, no SCRIPT ERROR (v2.7: 1,308). The gate ran whole twice: at 02c5eed, and again at e4ca933, the tree that ships, after the Globe's name anchors (5d23853, art data only) and the title's corner saying v2.8 (e4ca933); the same count both times
  (an earlier run on v28 at 94cd7fc, before the Charge: 1,501 passed, 0 failed).
- **Every probe, as facts:** 52 of 52, 1,598 facts, none failed (`scripts/probes.sh`, one at a time, silent; the sweep ran at bbd2674 and took 71 minutes, part of it waiting behind the lanes' own runs).
  One probe failed in the sweep, on its own stale count: v17 still asked for seven maps on the shelf (fixed in 02c5eed; 11 facts). After the name anchors v28m (34 facts) and v27m (31) ran again, and after the version in the corner v27s (137) and v28s (104).
  The new ones: v28s 104, v28r 62, v28f 43, v28w 36, v28m 35, v28t 29, v28v 13. Older ones today's work touched: v27s 137, v27w 134, v27r 119, v26 73, v23 69, v27v 65, v24m 59, v25 45, v113 36, v27t 35, v27f 34, v27m 31, v114 23, v18 19, v17 11.
- **The tests, run on v28's tree by the director at the carry:** test_v28 51, test_v28w 18, test_v28v 21, test_v28f 24,
  test_v28m 23, test_v28t 48, test_v28r 36; and the older files rerun there: test_v27 109, test_v27w 25, test_v27v 93,
  test_v27f 30, test_v27m 41, test_v27t 76, test_v27r 104, test_v17 72.
- **A war for points hasn't moved:** the same 16 AI wars give `c8eb04e0cf68` on v2.6.1, v2.7 and v2.8 (an export of
  v28 at 7939f06, 0 repairs, 0 violations; again after the RV-012 fix). On the final tree, at both runs of the gate: `c8eb04e0cf68`.
- **The export smoke:** 16 of 16, 0 failed, no SCRIPT ERROR (a war started on 8 of 8 maps inside a pack, the Globe among them)
- **The export:** the Windows build, 611,972,728 bytes
- **The first-time walk:** `tools/first_war.gd` inside the exported game on a fresh user folder, both launches, 0 failed at both runs of the gate (133 s, then 215 s, on the build that ships)
- **The exe boots and quits clean:** exit 0, no SCRIPT ERROR, no other error
- **The Ludo balance:** 3,966.7 credits available, 28 used this period (read from the account at the gate)

### Open at the time of writing

- **Six seats on the Globe.** The map is ready for six (its pools have a 6, the test plays a six-seat war, the fairness
  is measured at six), but the game has five seats; a sixth is the roster, the bar's chips, the colours and the setup
  rows at 1440×900 (`docs/v28/map.md`, needs 1).
- **The draft's last chooser at four seats and up.** On the Globe, with the AI drafting, the last of four choosers
  wins most (3 · 5 · 18 · 34 of 60 by place in the draft, `tools/study/alps.gd`); dealt at random it is near even. It is
  v2.7's known draft fault, in how a war opens, not in the map. A first reading on the final Globe (the arena's four
  seats, Standard, seed 1000, 60 wars each): straight 2 8 16 34, snake 5 6 13 36, so **a snake draft doesn't fix it**.
  In Standard the first claim is the capital, so the last chooser founds his after seeing everyone's. What the rules
  lane would try first, each an arena switch on the same seeds before any rule (rules 26): capitals named at deployment
  in every war (what fixed the Ring's Capital war in v2.7), then the AI's draft variety with the closeness measured
  beside it (`docs/v28/rules.md`, "For the trip"; `docs/v28/map.md`, Fairness).
- **The medals that ask for restraint** (the Quarrel's patience, the Treaty's promise) can't be measured on the bench,
  where no brain holds back: judgment calls for Alex's walk (`docs/v28/tour.md`).
- **Nobody has heard the new voices and sounds or looked at the new pictures.** Fifteen voiced lines and three sounds
  are installed as Claude's picks, chosen by measurement, and so are the weather's three signs, the two How to Play
  paintings and four medal pictures (`v28v_voices`, `v28f_sounds`, `v28w_signs`, `v28s_weather`, `v28s_charge`,
  `v28r_road`, `v27r_medals`; the lanes' notes in `docs/v28/`).
- **The Road's spoken briefings wait on Alex's own word:** v2.7's nine picks (`v27t_briefings`) and the five Far
  Postings' (`v28t_far_briefings`), made and not installed (`docs/v28/tour.md`, Open; `docs/v28/voices.md`).
- **Two combat decisions not built.** Of the first-hour lane's three, the Charge is built; the defender's withdrawal
  (*Give ground*) and pursuit or hold when a column falls back are for Alex to choose (`docs/v28/first.md`).
- **Whether a preset takes the Charge,** once Alex has played it (`docs/v28/rules.md`, the preset answer).
- **The tutorial's ending changed from what Alex walked:** On to the Road now comes before Now a real war when the
  tutorial earned a medal (`docs/v28/tour.md`, The ending and the Road).
- **CLAUDE.md's rules table has no rows for 24 or 25.** It is Alex's file, and it stops at rules 23.
- **The Globe's weather arena rows were measured on its first cut** (be0f139's 47 lands), not the final map
  (`docs/v28/rules.md`, Evidence).
- **The Globe's coastlines are a first cut** in places: Siberia and China big blocks, Arabia, the British Isles, and the
  islands drawn as two discs (`docs/v28/map.md`, The picture). On the 3D land at the fit, New Zealand's name sits partly
  under the view buttons.
- **LAN play** is not started (v2.7's Open).
- **The Mac's VoiceStudio batch `vs_lines`** (the commanders' lines in the chosen voices; v1.13.2, "Voices: every line
  in the chosen voices") was never installed and can only be reviewed there.

## v2.7 — 25 Nov 2026: the war around the war (rules 24)

v2.6's wars were the best thing in the game, and nothing stood around them: an ending that was a table and "Play
again", one way to win, rivals with voices and no memory, a player knocked out in round 3 left to watch seven
rounds. A fresh-eyes review of a first-time player's first hour also found that the tutorial could be lost in round
1. Eight lanes built what stands around the war (the plan: `docs/V27_PLAN.md`; each lane's notes, with every table:
`docs/v27/`). One rule protected it: **a Standard war from New War resolves exactly as v2.6 did.** Rules 24 for
domination gives the same world hash every round as rules 23 on three wars recorded before any change
(`tests/test_v27.gd`), and every save replays by its own rules. What rules 24 adds is chosen at the table or by a
posting. In a Standard war the AI commanders draft and plan exactly as under rules 23 (`Ai.leans`: the grudge's lean
and the draft by lot are the two new ways to win's only): the same 16 AI wars give the arena's fingerprint
`c8eb04e0cf68` on v2.6.1 and on v2.7, and a 120-war Standard arena under rules 24 gives rules 23's fingerprint on
the Known World, the Ring and the Wide World (below).

### The first hour

- **The tutorial is a designed war** (`game/core/tutorial.gd`, through the scenario seam below): the same position
  every time, five rounds, a fixed seed (1831), so the dice are the same too. We hold Harbor (the capital), Docks and
  The Gate (6 men, the choke); Captain Oren holds Ridge and Mill (his capital); the locals at Beacon and Quarry never
  march. It opens on round 1's recruits: no claiming, no deployment.
  - **Round 1, his triumph.** The lessons teach where recruits go before any can vanish, then the game's one idea:
    every order happens at once. Oren has his eye on Beacon; his staged sheet empties Ridge onto it, and nine march
    from The Gate into the one man left. The regroup names it: "That was a walk-in".
  - **Round 2, his danger.** About to empty Ridge beside Oren's men, the advisor stops the seal, once: Ridge ringed
    with its minus, Oren's column drawn coming in from Beacon, "Ridge would keep 1", and **Hold Ridge** (lit: Enter
    takes it), **Seal anyway**, **Go back**. Oren's staged sheet throws Beacon's men at Ridge: they break on a Ridge
    that kept its men.
  - Through the whole tutorial, a sheet that leaves the capital for the taking is stopped (once a turn). The board's
    marks arrive with their lessons, and rounds 1 and 2 say neither "shield" nor "dug in" before round 3 teaches it.
    Rounds 3 to 5 teach digging in, Fortune, the ≤ and the surge, and that only land counts.
  - **The study** (`tools/tutorial_study.gd`, 40 seeds each, on the real seam):

    | who | won | capital held | walked into Ridge, round 1 | Ridge held after round 2 |
    |---|---|---|---|---|
    | follows the lessons, Oren staged | 40 | 40 | 40 | 35 |
    | seals anyway at the stop | 39 | 40 | 40 | 0 |
    | follows the lessons, Oren's own brain (no script) | 40 | 40 | 37 | 29 |

    The Gate starts with 6, not 4: with 4, seven marched on Ridge's lone man, and he held them off in 1 seed of 40.
    From round 3 Oren plays his own game, and a tutorial is a war for points, so his plans lean on no grudge: 11
    attacks in 40 wars, 5 of our lands taken, the same 40 wins (the table was run with his grudges on from round 3,
    as first built: 11 attacks, 4 lands taken, the same 40 wins).
- **A first battle he can read** (`battle_theater.gd`, every war): one plain line under the odds bar at 19 px (17 on
  a laptop), "The higher throw wins the volley; the loser loses a man." The formula is its tooltip and in **? Dice**,
  with the battle's edge; a storm from more than one land keeps its reason line under the odds too (what the column
  still fighting faces), at 17 px. "How a throw is scored" no longer opens by itself over the rival's name and dice
  in the first two battles: **? Dice** opens it. **Fortune's plate is honest about a long shot:** under 15% it says
  "still a long shot", its button reads "Throw it again anyway" and doesn't shine; above, "That exchange cost you
  dear: 92% → 50%. Thrown again, you're back to 92%." ("dear" only for a drop of ten points or more). **At 90% or
  more after the exchange it isn't offered:** the exchange stands, as LET IT STAND makes it stand (the tutorial had
  offered it for 99% → 96%, a round before the lesson says to save it); the engine's pause is untouched, so a war
  replays as played. Its top line says what Fortune is, every time it's offered.
- **The order card leads with what matters** (`order_card.gd`): the slider, then "5 go · Wold keeps 1 at home" at 19
  bold (crimson when a rival could walk in, with "Varek could bring up to 7 from Shoal." under it), the odds, then
  **More ▾** for the rest (the odds if they reinforce, with their numbers, Fortune, the reserves, *If it turns*,
  *Surge onward…*), open or shut as left for the session.
- **The odds word is the number's** (`game/ui/odds_said.gd`): near certain at 95 and over (never "lock"), likely 61 to
  94, a toss-up 40 to 60, unlikely 15 to 39, a long shot under 15. The order card had read "TOSS-UP 70%". The order
  card, the land card's Attack, the battle's call plate, the orders panel and the advisor's drafted plan all take it;
  `Combat.odds_word` and the AI keep their bands. **No land's tip while a land card or an order card is open.**
- **The board isn't wearing five marks a land** (`game/board/board_marks.gd`): a land whose men all stay home wears its
  shield on its face with the count in it (the walk: "his capital reads a big 0 with four men in it"). The sword plate
  points where it matters: before the first battles only on the capital; while placing, on the two lands in the worst
  danger and the capital; in the orders, on the lands the sheet marches out of. The ≤ stays where v1.13.2 put it.
- **Recruits with no room say so, and why:** "3 placed · 2 can't fit", and under it "A land holds 1 recruit, plus 1
  for each land of yours beside it." (It read "3 of 5 recruits placed · 2 no room" while his advisor said "All
  placed".) **His first claim is his capital,** said before he makes it ("Pick Dad's capital" over "The land you claim
  first is your capital: +2 recruits a round.") and as he does (♛ CAPITAL rises off the land). In a Capital war,
  where it isn't, the first pick reads "No capital yet: each is named at deployment, sealed."
- Evidence: `tests/test_v27f.gd` 30 checks; probe `v23`, 69 facts (the tutorial at 1366×705 at Large, clicked as the
  screen says: the walk-in with 9, the stop once with Hold Ridge lit and given by Enter, Ridge held, every lesson in
  its round, won 8 to 1 after 5 rounds; the first battle opens no panel; round 2's 99% → 96% offers no Fortune; the
  cards read NEAR CERTAIN 97% and LIKELY 86%; no tip over an open card; no "shield" or "dug in" in the 24 lines of
  rounds 1 and 2; sealing anyway, Oren takes Ridge); probe `v27f`, 34 facts (a Standard war's first round at three
  screens: one sword plate, shields on their faces, the card's home line, LIKELY 70%, the battle's line and a storm's,
  Fortune's plate, and at 99% after the exchange no plate at all); `tools/first_war.gd` step 1 on a fresh folder in
  the lane's tree, 0 failed.

### Ways to win (rules 24; `engine/victory.gd`)

The setup screen's Rules row has two new presets beside Standard: **Capital War** and **Secret Orders** (the "Way to
win" rule, first on the Customize card).

- **Capital War.** The capitals stand where they were founded and never flee. Take one and it's yours: its walls (the
  fortress line, one deeper dug in), its treasury (2 recruits a round for every crown held) and its crown. A Capital
  war always has capitals. With the lands claimed in turn they're named at deployment, sealed and all at once (the
  first claim is no capital), so the last to claim no longer places his crown knowing where the others stand (the
  Ring's last chooser had won 46 of 120 four-seat Capital wars; 30 of 100 after).
- **Secret Orders.** Once the lands are settled and before a man is placed, every commander is dealt a sealed order by
  lot from the seed: **The Wide Realm** (hold what you start with and a quarter of the map more), **Two Regions** (a
  named region and one more of your choosing), **The Reckoning** (3+ seats: take a named rival's capital and hold it;
  the order follows his court if another takes it, and is replaced if another puts him out), **The Strongholds** (the
  Ring, the Marches) or **The Harbours** (the Thousand Isles). No order is nearly done at the deal (126 deals on six
  maps checked). Only you see yours.
- **The claim, held a round.** One rule ends both: the commander who reaches the goal as a round ends has made his
  claim (more than half the crowns: both in a duel, three at three to five seats; or his order done). The table is
  told, and in Secret orders the claim reveals the order. Still standing as the next round ends, the war is his. If
  no claim stands by the last round: in a Capital war the most crowns win, points breaking a tie; in Secret orders an
  order completed in that last round wins (ties by score), and with nobody's order done, points.
- **The map comes first.** Four-fifths of the map, or standing alone, ends every war first: a Capital war's crowns and
  a sealed order count only when nobody holds the map; and at the last round of Secret orders, a claim that has stood
  its round wins before an order completed only then (the outside review, RV-008, below).
- **Why the claim:** without it, the first Capital war arenas ended by round 3 one war in ten, and Secret orders seven
  wars in forty. How the Capital war got here (Known World, 40 wars each):

  | version | decided by the crowns | median round of a crown win | decided by round 3 |
  |---|---|---|---|
  | more than half the crowns as a round ends wins at once | 16 of 40 | 5 | 4 |
  | + a claim held a round | 10 of 40 | 6 | 0 |
  | + the last round counts the crowns | 40 of 40 | 8 | 0 |

- **The draft's chairs** (rules 24; `engine/ai.gd`). With every commander claiming his very best land, one place in
  the draft's order lost on every map (all-AI, three seats, 100 wars: the Ring's first chooser won 2, the Wide World's
  third 4). In a Capital war and Secret orders the AI commanders now take any claim within half their best's worth,
  by lot: so drafting, every place won 26 to 40 of 100 on the Ring, the Known World and the Wide World (measured in
  wars for points, before the variety was kept to the new ways to win). A Standard war's draft
  is v2.6's, fault and all (four seats, 120 wars: the Ring's first chooser wins 1, the Wide World's 8), for the reason
  under Rivals who remember. The advisor's PICK for a human's first claim, his capital, is one of the map's quietest
  lands in every way to win (2.0 borders on average, where it was 4.7).
- **The arena** (`seats=general,veteran,recruit,hask deal=draft levee=3 seed=1000`, 40 wars each, four seats, the same
  seeds; Standard's median length and won from behind in brackets). Re-run on 26 Nov on the engine as it ships, after
  the draft by lot, capitals at deployment and the outside review's three fixes:

  | | decided by the way to win | median length | decided in the last third | claims a war (of them broken) | won from behind | seat wins |
  |---|---|---|---|---|---|---|
  | Capital War, Known World | 38 of 40 (2 by four-fifths) | 8 (8) | 36 | 0.38 (0.07) | 37% (27%) | 9 9 11 11 |
  | Capital War, the Ring | 40 of 40 | 10 (10) | 39 | 0.17 (0.07) | 27% (25%) | 9 9 14 8 |
  | Capital War, Wide World | 39 of 40 (1 by four-fifths) | 10 (10) | 35 | 0.47 (0.03) | 30% (25%) | 8 11 10 11 |
  | Secret Orders, Known World | 25 of 40 | 8 (8) | 18 | 0.90 (0.30) | 27% (27%) | 9 9 11 11 |
  | Secret Orders, the Ring | 20 of 40 (1 by four-fifths) | 10 (10) | 12 | 0.78 (0.33) | 52% (25%) | 6 9 15 10 |
  | Secret Orders, Wide World | 27 of 40 (1 by four-fifths) | 8 (10) | 12 | 0.88 (0.17) | 15% (25%) | 4 12 12 12 |

  Fingerprints, in that order: `b246d16fab93`, `930d4cd5c01e`, `62087d8f0e73`, `afecbaeca722`, `8b1c660f0d2b`,
  `caa3fc453301`; no violations. The outside review's fixes moved no winner in the four runs that could be compared
  war for war with the runs before them (the same fingerprints): they only name the wars won by a commander holding
  four-fifths of the map as that. What moved from the table first printed here is the draft: on the Known World Secret
  orders decides 25 wars of 40 where it decided 17, and on the Wide World wars won from behind fell from 30% to 15%.
  The orders aren't equal: Two Regions is the hardest on the Known World (about 7%: six regions of four, all
  contested), the Harbours the easiest on the Isles.
- **By seat, over 120 wars** (the two findings open at the merge, both closed): a Capital war on the Ring gives its
  seats 29, 24, 34 and 33 wins (it read 36% against 16%) and its draft places 25, 29, 32 and 34; on the Known World
  the first chooser wins 27 of 120 (places 27, 36, 29, 28), where a 40-war block had shown 4. One 40-war cell is still
  low and not yet run longer: Secret orders on the Wide World, the first seat 4 of 40.

### The scenario seam, and staged orders (rules 24)

`config["scenario"]` (absent in an ordinary war) gives the Marshal's Road and the tutorial what they need: a fixed
**start** that opens on round 1's reinforcements (no deal, no claiming, no deployment), a handicap of recruits a round
either way (**income**, never below 1), a length (**rounds**), fixed **orders**, a **pact** of AI seats that leave one
another be while anyone outside it stands, and a **script**: on the rounds it names, an AI seat seals that sheet in
place of its own plan, made legal the way its own plans are (what can't be is dropped). It's saved with the war like
any sheet. A posting saved after 3 rounds replays and ends as the uninterrupted war did (`test_v27`); a posting's war
plays to the same hashes with and without its `config["tour"]` (`test_v27t`).

### Rivals who remember

- **Grudges in the AI** (rules 24, a Capital war and Secret orders only; `engine/story.gd`, `engine/ai.gd`). The war
  keeps its story round by round
  (`session.history[i]["story"]`: who took what from whom, a walk-in, a capital fallen, a region won, the lead
  changing, a battle against the odds, a claim made or broken), and from it the feuds: a capital taken weighs 4, a
  claim broken 2, a walk-in 1.5, a land 1, and each cools by a fifth a round. A commander leans toward the one who has
  hurt him most, by his temper (Hask 1.0, Ysolde and Oren 0.8, down to Varek 0.25), and only against a rival who
  stands level with him or higher: revenge, not piling on the weak. **The effect on targeting is small by design**
  (`tools/study/v27_grudges.gd`, 30 wars): of the lands a commander attacked beside the rival he held his hottest
  grudge against, that rival's share went from 52% to 55% (Known World) and stayed at 52% (Wide World); with a hot
  grudge, 53% to 57% and 55% to 56%. The commanders already went after whoever had hurt them about half the time.
- **Not in a Standard war** (the director's call, 26 Nov; docs/v27/rules.md, call 13). As first built the lean and
  the draft by lot applied in every war: over 360 Standard wars on the Known World they took the close finishes from
  28.0% to 21.8% and the wins from behind from 22% to 19%, and neither alone gave it back. So in a war for points the
  commanders plan and draft exactly as v2.6's did: their grudges are in their voices, not their plans. A Standard
  arena run under rules 24 gives rules 23's fingerprint on the Known World (`9f7f539724eb`), the Ring and the Wide
  World, 120 wars each.
- **The voices speak a grudge only on a march** (`game/core/banter.gd`, staged by `game/ui/table_talk.gd`). As the
  orders open, the one rival with cause who is marching on the one who gave it says so, once (a grudge against the
  player before a quarrel, the hottest feud first, one a round): "You are sitting in my capital, Commander. Stand
  up." In a Standard war, where nobody's plans lean, the march is the deed: he speaks on the round his orders go for
  the one who hurt him. In a Capital war and Secret orders the grudge he speaks of is the one his plans leaned on
  (`session.grudge_of`), so what he says is what he does: over seven whole AI wars, 9 grudges were spoken on the march
  in the three wars for points (`grudge_of` named nobody in their 54 rivals' rounds), and 6 in the four Capital and
  Secret orders wars, every one of their 51 rivals' rounds matching `grudge_of` (22 leaning on someone). There a
  rival far above the one who hurt him leans on nobody and says nothing; in a war for points he speaks. **Quarrels:**
  a rival marching on another who hurt him (heat 2 or more) has words the table overhears ("To Hask: You are on my
  ground. Get off it."), every other round at most, and is answered, by the same rule.
- **The turns that passed in silence:** a rival's region (a beat of its own in the report, his word, the advisor once),
  a rival's fall (the one with the hottest feud has a view), the comeback (last at the halfway mark, leading now), the
  last stand (down to your last 2 lands from 4 or more: the next round opens on LAST STAND), and the war's last round
  ("The war's last orders"). A capital taken back is said. A rival you've met greets you by your record against him
  ("Met once before: you lost.").
- **The claim's moment:** the report says it, large ("Grand Marshal Varek claims the war with 3 of the 4 crowns. Take
  one back next round, or it's over."), the claimant has his word, and the next round opens on a banner (BREAK THE
  CLAIM, HOLD THE CROWNS, HOLD YOUR ORDERS), a drumroll and the advisor saying what must be done; a broken claim brings
  his relief. It comes before anything else the advisor would say as a round opens.
- **The round's report says why** (`recap.gd`, from the review of the first hour: "the report says who, never why").
  Your own lines first, your triumphs larger and in gold; your fights with their numbers ("You held Quarry against
  Captain Oren, 5 against 3."); a land you lost reads as your loss, in red; "Walk-in! You marched into Docks while
  Captain Oren was away."; and the round's best line from the table quoted at its foot. Its colours say what a line
  is to you, never whose seat it is: a gain green, a loss the loss colour, the others' lines parchment (in a red seat,
  the default, the player's gains had been his seat colour lightened, the same pink as a loss). A land lost in a
  melee, or in the spoils after, says how many against how many and who stormed it with the taker. A rival taking the
  lead comes right after your own lines; your own lead and any claim on the war stay above them.
- **165 new lines** (`game/data/lines.json`), in the cast's ElevenLabs voices: 163 speak, installed as Claude's picks
  of two takes each (batch `v27v_voices`, on Alex's word: he reviews after), and two of Viceroy Ysolde's
  (`grudge_walkin`, `region`) are still words without sound, listed under `"unvoiced"` (both takes ended rising). A
  line with no voice yet shows its bubble (the advisor's over his head) and holds the floor for a reading time, 1.8 to
  6.5 s by its length, in silence, inside the voice queue's rules. Once the war is over no bubble is drawn over the
  ending, and a line queued by a screen since freed is dropped quietly (`audio.gd`). Two timing faults the installed
  voices showed are fixed: a new line hidden by the last one's fade, and the advisor's word dropped after a long line.
- Evidence: `tests/test_v27.gd` (the grudge's lean and its reason), `tests/test_v27v.gd` 93 checks (the claim's lines
  word for word, the seven wars above, the report's colours and numbers), probe `v27v` 65 facts. Display only, beyond
  the AI's lean: every war replays as before.

### The war's screen

- **Your sealed order on the table** (Secret orders; `objective_plate.gd`, `objective_reveal.gd`, `objective_bar.gd`).
  At the deployment it comes folded under a wax seal; the seal cracks and the parchment opens ("For Dad's eyes only", with the player's own name).
  Then it sits on a plate under the round's own, with a bar and its progress in words ("6 of 9 lands held"); point at
  it to read it whole with its lands lit, click to keep it open. Rivals' orders stay sealed (a wax seal on each face
  in the roll call), and the advisor may say a rival is close to something, once a rival a war, never what. Hotseat:
  each sees only their own, on their own turn.
- **The crowns** (Capital war): THE CROWNS · 3 TO WIN, a row a crown, who holds it, a crown pointed at lights its land,
  each changing hands on the plate as it falls in the report. One crown short, the plate turns crimson, a banner
  crosses the map as the orders open, and the advisor names the crowns to take back. Before the deployment is sealed,
  when no crown stands yet, the plate says what is coming: each commander names one at deployment, unseen.
- **The claim is a third state, louder than one short:** VAREK CLAIMS THE CROWNS with his crowns marked and "Take back
  Cairn, Dune or Sound this round."; in Secret orders his revealed order under your plate with what breaks it ("Break
  it this round: take 2 lands from Grand Marshal Varek."); ours in gold, YOUR CLAIM STANDS. Said once a round: the
  banner is the voices' stage's, and this plate raises its own only where the stage hasn't spoken. The advisor's page
  quotes the rival's order as his, then the one thing to do ("To break it, take 2 lands from Varek this round, or the
  war is lost when it ends."): it had read as two orders to the player.
- **A knocked-out player's three ways on** (`war_watch.gd`; the play critic on cd3b208: out in round 3, "spectating 7
  of 10 rounds"). The moment the last human falls, the game asks: **Watch on** (lit: the reports run by themselves at
  speed, no battlefield, a plate to hold them or go to the end), **See how it ends** (the commanders finish the war in
  moments, the map turning round by round, then the ending), or **A new war** (**Back to the Road** after a posting).
  Esc watches on. Every round of either is resolved, saved and kept as a watched one is: "See how it ends" played 7
  rounds in 6 s and logged 8 rounds with 8 hashes; Watch on told 15 moments in 14 s, against 37 s or more at the
  normal pace.
- **The planning clock on the bar** (`command_bar.gd`): a brass ring runs down round the dial with its minutes on a
  plate beneath; amber for the last half minute, crimson and ticking for the last ten seconds. It was only in the review
  drawer.
- **The seal's walk-in warning** (`seal_warning.gd`; the play critic on 0b2fe07). Orders that leave a land bare to a
  neighbour you aren't attacking stop the seal once: the land ringed, his column drawn coming in, "Marsh is the
  walk-in. Your orders leave 1 man in Marsh. Grand Marshal Varek could bring up to 6 from Throne and stroll in."
  **Go back** (lit: Enter or Space takes it) or **Seal anyway**. **Never over the advisor's own plan:** his plan
  leaves a walk-in most rounds (measured: 6 of 6 rounds on two maps), and his dispatches already say it. After "Seal
  anyway" twice in a war it names the land in the dispatches and doesn't wait. In a tutorial war it stands aside: the tutorial's own stop asks first,
  in the advisor's words.
- **The roster and the orders panel** (the gate's pre-walk): with two or three commanders a trimmed name takes the
  strip's spare room (a duel's roster had cut "Grand Marsha…" with half the strip empty). The orders panel's Attack
  chips, their tooltip (with the number now), the review drawer and "if they reinforce" say the order card's odds
  word: no row reads "lock".
- Evidence: `tests/test_v27w.gd` 25 checks; the claim states driven through the real engine (Secret orders on seed
  278: Varek close, his claim made and broken, Dad's made and held, winner red by orders; a Capital war on seed 280:
  one short, a claim, broken); probe `v27w`, 130 facts or more.

### The ending and the service record

- **The ending is a ceremony** (`game_over.gd`). Under the headline, how the war was won in a sentence that names the
  winner, for all five ways a war ends ("Hask held three of the four crowns from round 5 to the end of round 6. The
  claim stood."), and what was said over it, printed. The standings in plain words (Points, Lands taken, Walked into,
  Battles won, and whether the dice were kind or cruel); the tutorial's and a duel's are shorter. A Capital war's
  ending names who holds each crown; a Secret orders war's opens every commander's order, ticked or crossed.
- **The chronicle:** "The war, as it will be told", six to ten lines written in one after another (the round it swung,
  a capital fallen, a walk-in, who drove whom out, a claim made or broken), the same words every time for the same war
  (where they run past the panel the newest stays in sight, and it comes to rest on a whole line):
  > R5 Pass, Oren's capital, fell to Varek.
  > R5 And again: Varek walked into two more lands their own commanders had left empty.
  > After six rounds the count stood 25 to 9 to 2. The war was Varek's.
- **The map played back** (`chronicle.gd`): the game's own board, each round's world from the replay, lands taking
  their new colour, a ledger with sliding bars, a reel to scrub (a diamond for a chronicle line, a crown for a fallen
  capital, a red seal for a claim made or broken). A line of the chronicle opens it at its round. A replay that doesn't
  hold its hashes is thrown away, and the war is told from the story instead.
- **The way on:** Play again, **Rematch** (the same seed), Service record, Main menu. After the tutorial, **Now a real
  war** first; after a posting, **Back to the Road** first.
- **The service record** (`career.gd`, `service_record.gd`, the title's new door): wars fought and won, the rank, the
  case of decorations, the six commanders with the score against each ("3 – 1", how the last war went, the trophy taken
  off him), and the wars fought, newest first. **Ranks** by merit: Ensign 0, Lieutenant 1, Captain 5, Major 12, Colonel
  22, Brigadier 35, General 50, Marshal 70 and the Marshal's Road walked to its end. A war seen through is 1 merit; a win
  adds each rival beaten (easy 1, medium 2, hard 3); a decoration 2 the first time; a posting's medal 1 to 3. A rank
  once held is kept. The tutorial counts: won, it is about 10 merit, a Captain. The ending lets the Road write a
  posting's medal before it counts the war, so a General one bronze short who wins the Road's last posting is shown
  General to Marshal (it showed General to General). A record or a Road that couldn't be written claims nothing: no
  promotion, the plate at the rank the war began at under NOT KEPT, and a posting's medal "(not kept)" with nothing
  said to have opened. A war's words in the service record wrap whole at Large text.
- **29 decorations**, pinned on in the ceremony (dropped in with a drum and a glint; the plate counts up through each
  rank passed, then PROMOTED): The Latchkey (three undefended lands walked into in one war), The Forlorn Hope (a battle
  won at worse than one chance in four), The Restoration Cross (a capital lost and taken back), The Sealed Packet, The
  Throne Room, **The Reprieve** (a rival's claim broken by your hand), a trophy off each commander, and more. Each is a
  hand-painted picture (`assets/medals/`, 29, installed as Claude's picks from batch `v27r_medals`, two of them image
  edits; Alex reviews after, and a reject takes the picture out so the drawing in `medal.gd` comes back). A posting's
  medal is still drawn. "And N more" comes in only once the last decoration shown is pinned.
- **Whose career:** a war with one human is that human's; an all-AI war writes nothing; **a hotseat war is the
  table's** (listed, no merit, no honours). A war is counted once, by its `war_id`. `user://career.json` is written only
  when the save slot is the player's own.
- Evidence: `tests/test_v27r.gd` 103 checks (among them twelve Capital wars and twelve Secret orders wars read back:
  the claim in the sentence, the crowns counted from the story, every order opened; the Road's medal before the rank,
  watched failing first; a record that can't be written); probe `v27r`, 119 facts (endings at 1440 and at Large,
  nothing of the war showing through, every decoration its picture, the chronicle at rest on a whole line, NOT KEPT,
  the playback, the record, the player's own career and Road untouched).

### The Marshal's Road (`game/tour/`, `game/ui/tour_*.gd`, the title's other new door)

Ten postings, each a war with a briefing, a task and three medals. The medals build: silver asks bronze's terms and
its own, gold all three, and the best is kept. Every posting won is open, and so are the first two not yet won, so a
posting that beats you can wait. All ten won is the marshal's baton, and the service record's last rank. Progress in
`user://tour.json`, written only for the player's own wars. **No rule change**: a posting is a war's config, and the
engine never reads `config["tour"]`.

| | Posting | Where | Against | Task |
|---|---|---|---|---|
| I | First Command | The Isthmus | Captain Oren | Win your first war. |
| II | The Open Door | The Ring | Commodore Hask, Captain Oren | Punish the walk-in. |
| III | The Company's Ledger | The Wide World | Governor Quill, Captain Oren | Keep a region to the end. |
| IV | The Pass at Highford | The Marches, the lands already held | Commodore Hask, massed opposite the pass | Hold a pass against the odds. |
| V | A Crown for the Taking | The Known World, a Capital war | Quill, Hask, Oren | Win a Capital war. |
| VI | The Duel | The Marches, a recruit a round more for us | Viceroy Ysolde | Beat a hard commander, one against one. |
| VII | Sealed Orders | The Thousand Isles, Secret orders | Admiral Imre, Governor Quill | Carry out secret orders. |
| VIII | A Third of the Map | The Wide World, the lands already held, +2 us / −3 him | Grand Marshal Varek, twenty lands to our ten | Win a war begun from behind. |
| IX | The Crown Besieged | The Ring, the lands already held | Ysolde, Imre, Hask, Quill, sworn together | Outlast a coalition. |
| X | The Marshal's Baton | Breckenridge and Vail, even | Varek, Ysolde, Imre | Beat the three hard commanders together. |

- **How the medals were balanced** (`game/tour/trial.gd`): every posting fought many times through the real Session
  with a brain in our seat (recruit, veteran and general: the game's Easy, Medium and Hard; 30 wars a row unless
  marked). The aim: bronze there for the veteran, gold hard for the general. Wherever a silver or gold held in nearly
  every war won, it was replaced (First Command's "hold The Gate" held in 100% of wins), so each medal is a step. Wins,
  recruit / veteran / general: First Command 60 / 70 / 70%; The Open Door 23 / 33 / 50%; The Pass at Highford 3 / 20 /
  47% (and Highford held at the end in 53 / 57 / 67%: Highford and The Crown Besieged give bronze without a win); The
  Duel, with its recruit a round, 33% and 70% for the veteran and the general (even, 10–23% and 47–53%); A Third of the
  Map 10 / 30 / 67% (without the handicap the general's brain lost every war by round 5); The Marshal's Baton on
  Breckenridge and Vail 23% for the veteran and 25% for the general (44 wars).
- **Benched again on the final rules** (26 Nov: a war for domination on v2.6's commanders; a Capital war and Secret
  orders with the draft by lot, the grudges and, in a Capital war, the capitals named at deployment): every posting in
  its band, nothing changed. A Crown for the Taking 25 / 37% for the veteran and the general (60 wars), Sealed Orders
  27 / 43%, The Crown Besieged a win 20 / 10% with the Throne held at the end 53 / 37%.
- **Two medals given only when earned** (the outside review, RV-009): the Marshal's Baton's "put them out" counts only
  rivals the war's story says we put out, each once (silver 14 / 7%, gold 2 / 2% over the same 44 wars), and the
  Company's Ledger's gold "from the seventh round" needs round 7 to have been played.
- On the Road: the medal struck into its place, the next seal cracking and falling away, the next posting pulsing; a
  sketch map on each posting's page drawn from the map's own lands (an open posting whose lands are claimed as the war
  begins gets its regions in muted tones, and every land a briefing names is written on it). A briefing is spoken
  only once its voice is installed: the batch `v27t_briefings` is made (three takes of each in the advisor's clone;
  nine picked by measure, A Third of the Map left as words) and waits on Alex to install it. When `tour.json` can't be
  replaced the Road says so (`Tour.war_ended` reports "unsaved"), and the file that was there stands.
- Evidence: `tests/test_v27t.gd` 76 checks (every config and fixed start, unlocking, each medal's condition, progress
  never lowered, counted once, a save that fails, every posting played to its end headless); probe `v27t`, 35 facts
  (the Road not begun, half walked, after a war won and lost, walked to the baton, the sketches, at four screen sizes).

### Breckenridge and Vail (`maps/alps23.json`)

A seventh map, and the first for a duel that lasts, named for where Alex and his dad ski (Alex, 26 Nov:
"Breckenridge and Vail"). Every land is a real place, spelt as the place spells it, and Vail sits north-west of
Breckenridge as on the ground. 23 lands in 5 regions, for 2 to 4 commanders, 10 rounds. Four valleys, each the mirror
image of the others (Gore Creek, Vail's; the Tenmile; the Eagle River; the Blue River, Breckenridge's: 5 lands worth 3,
each with its town, a pass and a fortress: Riva Ridge, Mount Royal, Battle Mountain, Imperial Bowl), round the Divide
(worth 2: Vail Pass, Camp Hale and Fremont Pass, all passes; Camp Hale, where the 10th Mountain Division trained, is
reached only from the two passes and held by a neutral five in a duel). Two long lakes part the north valleys from the
south. No new rules. Second in the map list: "Four valleys under the Divide, and every way up takes six men at a
time." (It was built as "the High Passes" with invented names; the ground didn't move when it was renamed.)

- **The duel against the Marches** (`tools/study/alps.gd`, the same seeds, 200 wars, the veteran brain in both chairs):

  | | median rounds | conquest | won from behind | finishes within 3 | walk-ins | capitals fallen a war |
  |---|---|---|---|---|---|---|
  | The Marches | 8 | 162 of 200 | 7% | 9 of 38 | 11.2 | 2.19 |
  | Breckenridge and Vail | 10 of 10 | 15 of 200 | 25% | 61 of 185 | 4.2 | 0.32 |

  By chair, every seat count is fair (2 seats 100 · 100; 3 seats 67 · 64 · 69; 4 seats 40 · 58 · 52 · 50). The hard
  brain conquers in 9 duels of 40. (Rerun after the rename to real names, which put the lands in another order of
  ids; under the working names the duel conquered 12 times in 200, 28% won from behind.) Its shape came from the
  arena: a first draft's half-turn left two big valleys whose capitals won 38 of 40 four-seat wars, and a Roof worth 4
  that touched all four forts won its holder 151 of 151 duels.
- **The names sit where the places do** (26 Nov, after a fresh-eyes read of the map: Boreas Pass had been put where
  Fremont Pass is). Six display names changed and nothing else: the land ids, their order, the roads and the art are
  byte for byte the same, so the AI's draft and the fairness numbers above stand. `boreaspass` reads Fremont Pass (the
  pass between Tennessee and Hoosier, south of Copper; the real Boreas is south-east of Breckenridge, off the map),
  `fremontpass` reads Searle Pass (Copper's climb toward Camp Hale), Minturn and Red Cliff changed places (up the Eagle
  it runs Minturn, Battle Mountain, Red Cliff, Camp Hale, Tennessee Pass), and so did Lionshead and the Back Bowls.
  The ids are pinned in `tools/mapgen/alps23.py`, and `tests/test_v27m.gd` holds the ground by name (who borders whom,
  which way is north and east).
- **A duel opens with every land in supply** (`tools/study/alps_opening.gd`: a New War as the session plays it, lands
  claimed in turn, the advisor claiming for the player): no land CUT OFF as round 1 begins in 100 of 100 duels. A
  random deal averages 5.5 a war, which is what the probe's opening shot shows. At 3 seats 1.8 a war (seven claims
  don't fit a five-land valley); at 4 seats some land is cut off in 12 of 60 wars, against the Ring's 43 of 60.
- **On the land it is the Alps** (`game/world3d/`, only for a map whose art asks): valley floors under peaks, snow from
  the snow line up, dark pines to a tree line, glacier-green lakes, a star fort on each fortress, a blockhouse on all
  seven passes, Camp Hale's tents by its blockhouse. The six other maps' land is unchanged (heights, ground colours and terrain
  weights compared: identical on all six). It costs what the Marches' does to draw (4.2 ms a frame at the fit, the
  Marches 4.2; 6.6 against 6.6 on a busier run).
- **The bonus label, on every map** (`map_board.gd` `_bonus_spot`): the search prices a region's own name, the land
  names and the tokens together, so the "+3 ●●○○○" keeps off its own letters and off the tokens both (the Ring's
  Crown at 23% of a token's box, 32% in v2.6; every alpine region clear of every name at both text sizes).
- Evidence: `tests/test_v27m.gd` 41 checks (the graph, the four valleys the same shape, the names where they sit on
  the ground, the art agreeing with the graph, the data texture on Keep File, three whole wars at 2, 3 and 4 seats
  replayed to their hashes); probe `v27m`, 31 facts (the map's name whole on one line on its card at 1440 and at
  Large); the
  six maps' land probes (`v20`, `v201`, `v204`, `board3d`) unchanged; in the map lane's tree, the export smoke in a pack
  started a war on all 7 maps (`tools/export_smoke.gd` now reads the maps from the setup screen's list).

### The shell

- **The title** (`title_screen.gd`): two new doors, **The Marshal's Road** (a card of its own, the tallest thing in the
  column, its ten postings as a row of medals: "3 of 10 won. Next: The Pass at Highford."; a fresh Road's "Ten
  postings, from a first command to the baton." whole on one line, and a longer line wraps) and **Service Record**,
  each shown only when its screen is in the build. The button you most likely want is lit: Continue with a war saved,
  else "First time? Play the Tutorial" for a first-timer. The rest stand two to a row. "v2.7" in the corner with the
  credit. (A dedication stood at the foot for an evening; Alex: "keep it like a normal game", and it came off.)
- **Screens arrive instead of cutting** (`main.gd` `_swap`): a picture of the screen being left fades and slides over
  the new one, 0.28 s, and 0.5 s into or out of a war. The new screen is live under it from its first frame, so a click
  is never eaten. Films set to Still paintings turns it off; probes see no fade unless they ask.
- **One dialog** (`confirm.gd`): every question the game asks, the pause menu and "N recruits still unplaced" among
  them. The screen behind goes soft and dark, the answers stand in a column with the first lit, Enter gives it, the
  arrows move the light, Esc goes back; a key in its first 0.35 s answers nothing. "Start a new war?" offers **Keep my
  war** first. A card that builds its own buttons (the tutorial's stop, the seal's warning) gets the same through
  `ConfirmDialog.answers`: the first, safe answer lit, and Enter or Space gives it.
- **New War** (`setup_screen.gd`): one game is a war everywhere (the title's New War, the screen headed New War, its
  button Begin the War; it said New Game and New Campaign). **"To win"** under the Rules row says how this war is won,
  counting the crowns for this table ("Take three of the five crowns and hold them a round: the table is told, and gets
  one round to stop you. Otherwise the most crowns at the last round."; for both new ways it adds that 80% of the map,
  or standing alone, still wins at once, and for Secret orders that in the last round carrying it out is enough
  unless a claim already stands), and a preset is summed up in a sentence (the list only for Custom: the setup screen
  was where a first-timer met "levée" before the tutorial taught it). Two seats can no longer be the same AI
  commander. On a short screen the column gives way a step at a time (it ran 41 px off a 783-high screen with five
  commanders and a two-line "To win"). Every map's name is whole at every size: at Large text it had been cut at its
  card's edge ("BRECKENRII"), and now all seven cards put the name across the top.
- **How to Play** (`howto_screen.gd`): pages for Capital war, Secret orders, the Marshal's Road and the service record,
  and any page about something the build doesn't have is left out. The pages the tutorial teaches from say what the
  card, the shield and the sword plate now show. Each mode's page says how it gets its capital (in a Capital war the
  crowns are chosen unseen at deployment), that four-fifths of the map or standing alone wins at once whichever way to
  win is chosen, and, for Secret orders, that an order completed in the last round wins too unless a claim has
  already stood its round. The pass and port paintings are used at last.
- Evidence: probe `v27s`, 136 facts (the doors, the lit button, the fades and the click through one, every question's
  keys, a card's own row through `answers()`, the setup's crowns counted as `engine/victory.gd` counts them for two to
  six crowns, every map's name whole, all 23 How to Play pages fitting at 1440×900, at Large and on the laptop, and the
  soft backdrop on OpenGL); probes `v25` and `v26`.

### Tools

- **Every test run is silent:** `tools/probe.gd` and `tools/first_war.gd` mute the master bus (`PROBE_ARGS=--sound`, or
  `sound` after the walk's step, to hear one).
- **Probes take turns, machine-wide:** `scripts/probes.sh` (and `shot.sh` through it) runs one probe at a time across
  every checkout and worktree of the clone; a second run waits, and a turn whose holder has gone is taken over. Two
  windows opening at once had hung a probe (v13) and put a walk's window on the wrong screen (v2.6.1). One waiter at a
  time clears a dead holder's turn (the outside review, RV-010: with eight waiters on a dead turn two probes ran
  together in 2 runs of 3; 0 of 11 after).
- **`PROBE_SCREEN=N`** opens the windows on screen N, out of the way of whoever is working at the machine.
- New: `tools/arena.gd` `victory=` (and `vt=` to try other measures; it prints how each war was decided and when, seat
  wins, orders completed by kind, claims); `tools/study/v27_golden.gd`, `v27_orders.gd`, `v27_grudges.gd`, `alps.gd`;
  `game/tour/trial.gd` (`posting=<id> n=30 brains=recruit,veteran,general`); `tools/tutorial_study.gd`.

### The outside review and the pre-walk (26 Nov)

Once the gate was green the whole of v2.7 went to a model from another lab (Codex, rounds RV-007 to RV-010, in three
slices: the rules core; the lasting data and the ending; the rest), and the gate's screenshots to a fresh model
that hadn't built any of it, reading them as Dad's first evening. Every finding was checked here before it was
believed, and each fix went to the lane that owns the file.

- **A Capital war could be lost by the commander holding the map** (high, RV-008). The crowns were settled before the
  four-fifths check: on the Known World, Red holding 20 of 24 lands lost to Blue's three crowns at the last round, to
  two crowns against one with no claim at all, and mid-war to a claim held. `resolve.gd` `_upkeep` checks the map
  first again, as v2.6 did, and `Victory.settle` runs only when nobody holds it. A war for points runs v2.6's lines.
- **A Reckoning credited the wrong commander** (medium, RV-007). When a rival fell to two takers in one round, both
  were credited, and with capitals on the order recorded a capital its holder never took. It is done only by the
  commander who himself took the capital (capitals off: he alone took the last land); anyone else is dealt new
  orders, and the order's words say so.
- **An order first completed in the last round could beat a claim that had stood its round** (RV-008), on the score
  tie-break. A standing claim wins first.
- **Two Road medals were given unearned** (medium, RV-009): the Marshal's Baton's "put them out" counted rivals another
  commander put out, and the Company's Ledger's gold "from the seventh round" was given for a war won before round 7.
- **The ending worked out the rank before the Road's medal was written** (medium, RV-009), so winning the Road's last
  posting one bronze short of Marshal showed "General to General". `Career.war_and_road` reads the rank, lets the Road
  write, then counts the war.
- **A record or a Road that couldn't be written was silent** (medium, RV-009): the old file was never harmed, but the
  ending claimed the award. Both writers now say so, and the ending claims nothing it couldn't keep.
- **Two probes could run at once after one died** (medium, RV-010; Tools, above).
- **From the pre-walk, each seen on a screenshot first:** a red seat's gains in the round report read as losses (the
  default seat is red); the map names on New War were cut at Large text ("BRECKENRII"), which is what a laptop opens
  with; the title's Road card line was cut on a laptop; the stops' answers had none lit, so Enter did nothing where
  the readme promised it; a rival's claim read as two orders to the player; a duel's roster cut "Grand Marsha…" with
  half the bar empty; Boreas Pass stood where Fremont Pass is (the map section, above); and the first battle's dice
  help, the tutorial's Fortune offer, the order card's odds word, tooltips over open cards and two words used before
  their lesson (the first hour, above).

### Evidence (the gate, 26 Nov, on `v27` at f982e22)

The director's own runs on the tree as it ships, after every fix above:
- **The full suite:** `CONCURRENT ok passed=1308 failed=0`, no SCRIPT ERROR (v2.6: 830; the merge on 25 Nov: 1,246).
- **Every probe, as facts:** 45 of 45, 1,275 facts, none failed (`scripts/probes.sh`, one at a time, silent). The new
  ones: v27s 136, v27w 134, v27r 119, v23 69, v27v 65, v27t 35, v27f 34, v27m 31. Older ones today's work touched: v26
  73, v25 45, v113 36, v18 19, v17 11.
- **A war for points hasn't moved:** the same 16 AI wars on the Known World give the arena's fingerprint `c8eb04e0cf68`
  on v2.6.1 and here, re-run after the outside review's fixes (`arena.gd -- map=known24 n=16
  seats=general,veteran,recruit,hask deal=draft levee=3 seed=500`).
- **The export:** the smoke inside a pack started a war on all seven maps (14 of 14); the Windows export built
  (605,671,112 bytes); the first-time walk (`tools/first_war.gd`) inside the exported game on a fresh user folder, both
  launches, 0 failed (113 s, then 279 s); the real exe boots and quits clean.
- **The outside review:** rounds RV-007 to RV-010 (Codex), nine findings, one a confirmed high; all nine fixed, each
  with a test watched failing first or a run that reproduced it (`docs/reviews/findings.jsonl`). A confirmation round on the fixes themselves (RV-011, the diff from 0b80dd0 to
  f982e22) found no high: one medium in part, deferred (below), and the earlier repros re-run on f982e22 all come out
  right.
- **The pre-walk:** a model that built none of it read the gate's screenshots (at 0b80dd0) against the nine steps of
  Alex's walk: twelve findings, each seen on its screenshot here before it went to its lane, each fixed with a probe
  fact.

### Open at the time of writing

- **Alex has not walked it.** WALK-V27, nine steps on the exported build; the first four are Dad's first evening.
- **Nobody has heard the new voices.** 163 lines are installed as Claude's picks, chosen by measurement (Alex's call:
  install the picks, review after); `docs/v27/voices.md` marks the ones to listen to first. Two of Viceroy Ysolde's
  lines are words alone. The 29 medal pictures are installed the same way. The batches wait in their lanes' worktrees
  (`review/v27v_voices`, `review/v27r_medals`).
- **The Road's briefings are words alone.** Thirty takes are made and nine picked (A Third of the Map has no pick yet);
  installing them waits on Alex's word in the tour lane's session (`review/v27t_briefings`).
- **A posting's medal on the ending is drawn, not painted** (the 29 decorations are painted).
- **A Standard war's draft in all-AI wars is v2.6's, kept with its fault:** at four seats over 120 wars the Ring's
  first chooser wins 1 and the Wide World's 8. The draft by lot that mends it cost Standard its close finishes, so it
  is in the two new ways to win only. A player's own draft has the advisor's pick.
- **Secret orders on the Wide World, the first seat: 4 wins of 40.** Not yet run longer. (The last 4 of 40, the Known
  World's Capital war first chooser, was 27 of 120.)
- **Probe v25's OpenGL fact** "the land kept every effect through the war's opening" failed for the shell lane under
  machine load on 25 Nov. It has passed in every gate run since.
- **Seen and left:** v114's staged Ring has the Crown's "+7" under a CUT OFF plate; the tutorial's land card says "1 in
  the garrison" in round 1, before round 3 teaches digging in; one v23 run had The Gate miss its first click (the probe
  says so when it clicks again; cause not found).
- **The outside review's replies for RV-008 on aren't in git:** they carry the reviewing machine's temp paths, and the
  repository is public. Their verdicts are in `docs/reviews/findings.jsonl`.
- **A ceremony shown twice after a disk fault can miss its promotion** (RV-011, medium, deferred). If the Road's file
  can't be written when a posting's ending is first shown and can when the same ending is shown again, the second
  ceremony shows no promotion. The service record itself shows the right rank. It takes a filesystem fault between two
  showings of one war.
- **A claim the map overrides is never said to have fallen:** when four-fifths of the map ends a war over a standing
  claim, no ClaimBroken is written. The war is over and the ending says how it was won.
- **LAN play** (Alex's pick for what comes next) is a card, not started.

## v2.6.1 — 9 Nov 2026: B-018 again, and the bots' loop on the PC (no rule change: rules 23)

Tools only: nothing in `game/`, `engine/` or `session.gd` changed, so Dad's v2.6 build stands as it is.

- **B-018, again.** On `f43f499` the bot's box still tripped `tools/first_war.gd`'s "stood still for 30 s":
  - step 1 in round 3's report, a battle over and the report waiting on it (`done`, beat 6 of 10);
  - step 2 in round 8's report, before its first beat (`-1/6`).

  v2.6 had counted the report's beats as the war moving on, and that wasn't the cause.
  - **The cause: under 7.5 frames a second, Godot gives each frame about 0.13 s of game time, however long the frame
    took.** Measured on the PC with `--frame-delay`: 0.12 to 0.15 s a frame, at one second a frame and at three.
    So on the bot's box the game's own waits run many times slower than the clock: the report's opening banner
    (1.5 s), and a battle's last word (up to 12 s). The walk acts every 10 or 15 frames, so once a frame takes 2 s
    it waits more than 30 s between turns.
  - **The fix:** the walk calls the war still only after 30 s *and* 120 frames with nothing moving (eight of its
    turns). Its message says for how long, over how many frames, at what rate, and whether a film had paused the
    report.
  - **Its limits now leave the bot's box room:** the tutorial gets 15 minutes (3 before), and the first two rounds
    90 (15), as many as step 2 has for the war. They're backstops: the watchdog catches a stall.
  - **Reproduced on the PC with `--frame-delay 3000`** (a frame every 3 s; slower than the bot's box, which reached
    round 3's report in 11 minutes): `f43f499`'s walk called the war still twice, in the tutorial's first orders
    and in the war's draft. Both times the watchdog fired between the walk's own turns: 9 failed in 664 s.
  - **The new walk at the same speed** ran 56 minutes with no stall. It ran out of its old 45 minutes for two rounds
    in round 2, which is why that limit is 90 now.
  - **And step 2 at 2.5 s a frame** played from round 3 to round 8 in its 90 minutes, with no stall either. At the
    bot's box's pace (about five minutes a round), 90 minutes hold some 18 rounds. Its other FAIL was the PC's:
    when the walk looked (40 frames, 100 s at that speed) the window was on the smaller of its three screens, taller
    than it. Two walks had opened windows at once. Run again alone, the launch opened on the main screen and passed.
  - **A war that runs out of time ends the walk there.** It used to wait 1200 frames for an ending that couldn't
    come (50 minutes at 2.5 s a frame), then fail the ending's four facts after the one that mattered.
- **The bots' loop on the PC** (Alex's C19). `scripts/await_bots.sh` ran `python3`, which on Windows is the
  Microsoft Store's stub, so the loop's `--claim` and `--done` failed there without a word. Also, `sync_main.sh`'s
  digest of what the bots said never showed. Both now find a Python that runs, as `check.sh` and `review.sh` do.
- **The walk said "the project" when it ran inside the exported pack:** Godot keeps `--main-pack` out of the
  arguments a script sees. It now asks whether `res://` is a folder on disk.

## v2.6 — 3 Nov 2026: the war's chips, a laptop's size (no rule change: rules 23)

Alex's call C17 (v2.5): the war's small chips were 22 to 24 px tall on a 1366×768 laptop, so "raise them to about
32 px, in a pass of their own". They're 32 there now, and the bar they sit in is re-laid out to hold them. Nothing
in `engine/` or `session.gd` changed: every save replays as it was played. Dad's zip is rebuilt from v2.6 (Alex, 5
Nov: "Land and rebuild"), with the bot's two new bugs on v2.5 fixed on the way (both in our tools, below).

### The chips

Every chip on the war's bar and under the battle's dice stands 36 design px tall (`Style.CHIP_H`; 25 before), its
words at 16 (14). Heights measured by the new probe `v26` (every phase's chips, in each screen's own pixels; v2.5's
bar measured by the same probe):

| chips | 1440×900 | 1440×900, Large | 1366×768 laptop, Large | 1920×1080 at 150%, Large |
|---|---|---|---|---|
| Auto-place, Clear, Cards, Review, ◀ Recruits, Advisor's pick, Hurry ▶▶, Advisor's marches | 25 → 36 | 28.7 → 41.4 | 22.5 → 32.4 | 31.5 → 45.3 |
| ❚❚ / ▶, Skip ▶▶ (the battle report) | 30 → 36 | 34.5 → 41.4 | 27 → 32.4 | 37.8 → 45.3 |
| ✦ Advisor's plan | 31 → 36 | 35.6 → 41.4 | 27.9 → 32.4 | 39 → 45.3 |
| Auto-roll ▶, Skip battles ▶▶ | 26.6 → 36 | 30.6 → 41.4 | 24 → 32.4 | 33.5 → 45.3 |
| ? Dice | 24.6 → 36 | 28.3 → 41.4 | 22.2 → 32.4 | 31 → 45.3 |

- One design height for every screen keeps the chips about the same size in the hand on both of Dad's possible
  laptops: 32 px on a 1366×768 14-inch is 7.3 mm, and 45 px on a 1080p 14-inch at 150% is 7.2 mm (30 px as Windows
  counts there).
- **The pages of his advice** (‹ ›) were bare arrows on buttons 42 px tall at 1440, with no edge to show where to
  click. They're 36 px square chips now, on the same line as his plan.
- Their bigger ways round still work, and `v26` clicks each: the dial (PICK, SEAL, ORDERS, MARCH), Space, Esc, C.

### The bar was full

The bigger chips needed room the bar didn't have. `v26` found, on v2.5's bar:
- **At 1440×900 with Large text** (1252 design px wide, the narrowest the war is drawn), the advisor's advice ran
  to four and five lines. It pushed ✦ Advisor's plan off the foot of the screen in round 1's recruits (its top at
  764 of 782). In the regroup it cut his last dispatches.
- **The tutorial's round-2 lesson** (330 characters, the longest he has) pushed ✦ Advisor's plan wholly below the
  screen on all four screens. At 1440 Large it took its own last lines with it.

Now:
- **One line under his words** (`command_bar.gd`): his plan, the latest dispatches, the pages of his advice. The
  pages stood beside his words, which they made narrower, and the plan stood under the dispatches. Where neither
  his plan nor his pages are up, the dispatches follow his words as they did.
- **The bar holds its words on every screen** (`_fit`):
  1. The dispatches give way first, where they stand under his words alone.
  2. Then his advice, a point at a time, never below 14 px on the screen.
  3. At the last it's cut short at a word, every word in its tooltip.

  The tally's hint does the same in its column, and steps aside where not a word of it fits. The words are measured
  with their font, and each label is set once a fit.
  - The longest lesson now reads in full on all four screens: at 16 on the laptop (14 px), 13 at 1440 Large (15 px),
    and 16 at 1440 and at 1080p 150%.
  - Everyday advice stays at 18 on all four screens. So does the tally at its longest, late in a war ("12 of 12
    recruits placed · 2 no room" over "3 cards in hand · Click your lands…"), its hint at 15.
  - Only words longer than the game has get cut: twice the longest lesson (cut on three screens, whole at 15 px at
    1080p 150%), and a hint three times the longest (cut on all four).
- **A dispatch too long for its room ends in "…"**: it was cut mid-word ("Deploy yo").
- **A refreshed bar's old chips leave its row at once.** They stood beside the new ones until the end of the frame.
- **On the way:** the fit's first draft cut the advice by switching its label's overrun and line limit, and then
  set its font size, in one call. Godot 4.7.1 crashed there (signal 11, in `add_theme_font_size_override`).
  The fit measures with the font now, and sets each label once (CLAUDE.md, gotchas).

### The battle's foot

- **The ROLL dial hung 4 px below the foot of the screen**, on every screen: its strip was 80 px tall for a 96 px
  dial (v2.5 at 1440×900: the dial at y 808 to 904).
- The strip is the dial's height now, its chips 36 (`game/ui/battle_controls.gd`, peeled out of
  `battle_theater.gd`).

### The bot's verdict on v2.5 (`ec97c35`): B-013 to B-016 fixed, B-017 and B-018 new

The playtest bot confirmed v2.4.2's four fixes on its box and found two new bugs, both in our tools. Neither is in
the game.
- **B-017** (`v204`, "and sits in the land": 0 of 33 and 0 of 52 on the bot's box). The probe still expected every
  building's seating coat, which v2.5 took off on the Compatibility renderer (OpenGL, where it drew them
  near-black), and `v25_gl` holds them uncoated there. On any box that draws with OpenGL the two probes disagreed.
  Reproduced on the PC with `--rendering-driver opengl3`: the same 0 of 33 and 0 of 52. `v204` now expects no coat
  on Compatibility and every coat elsewhere: 6 of 6 on OpenGL, 6 of 6 on Vulkan.
- **B-018** (`tools/first_war.gd` step 2: "the war stood still for 30 s" in round 6's report, and the four failures
  after it). The walk took the war for stuck when nothing it watched changed for 30 s, and it didn't watch the
  report's beats. On the bot's box, about a frame a second, a long round's report runs past 30 s beat by beat. The
  report's beat now counts as the war moving on (its `index` and `beats` in the walk's mark): a report that stops
  still fails in 30 s. Step 2's limit is 90 minutes, from 40 (a round takes about five minutes on the bot's box).
  - Reproduced on the PC with Godot's `--frame-delay 1000`, a frame a second: the old walk stood still in round
    3's report (`5|3|orders|-|24|false`), then failed the same four facts after it as on the bot.
  - The new walk at `--frame-delay 500`: 0 failed, the war played to its end in round 9, in 1735 s.

### Evidence on the merged branch (5 Nov)

`v26`: main at `ba5a415` (the bot's verdict), the C17 commit on it, then the two fixes. On the PC:
- `check.sh` green, and `v204` 6 of 6 on OpenGL and on Vulkan.
- **The full suite:** 830 of 831. The one is a timing guard, `general plans a 5-seat world30 turn` under 1500 ms,
  which took 1794 ms. Three Iron Veil runs from other sessions held the PC at 100% then: two test hosts and a
  120-campaign sim. v2.6 changes nothing it measures (no change in `engine/`). Rerun alone under the same load it
  took 1418 to 2986 ms. With the PC quiet, on the C17 branch, the suite was 831 of 831.
- **The Windows export** (592 MB) loads every map's art and data, starts a war on all six, and keeps its own war
  record (rules 23). The real `.exe` boots with no error.

### Evidence

On the PC (Godot 4.7.1, Forward+):
- **Probe `v26`, 73 facts, all passing.** It walks a war from the claims to the regroup and a second round's battle.
  At each step it checks four screens: 1440×900 at Normal and at Large, a 1366×768 laptop's maximized window
  (1366×705) at Large, and a 1920×1080 laptop's at 150% (1920×985) at Large. On each, as facts:
  - every chip at least 30 px tall;
  - none off the screen, or over another, the dial or the bar's words;
  - the dial whole;
  - the bar's words all inside the bar, his advice at 14 px or more and in full.

  It does the same with the longest lesson, the tally at its longest, and the two oversized cases above. It also
  clicks every chip, the dial, Space, Esc and C, and checks what each does.
- **The same probe on v2.5's bar** (before its last three cases, in a throwaway worktree at `ec97c35`) fails:
  - all nine height facts;
  - the plan off the screen, in round 1's recruits at 1440 Large, and with the longest lesson on all four screens;
  - the ROLL dial;
  - the bar's words, with the longest lesson and in the regroup at 1440 Large.

  Its other word facts read the bar's new `_said` and don't apply there.
- **Every probe, windowed, one at a time: 38 of 38**, 702 facts:
  - 36 passed in the full run, v25 (45) and v26 (73) among them.
  - v21 failed there at its big battle: the shot at that fact shows the pause menu over round 2's regroup. The battle
    had been left and the menu opened, which takes Esc or a click, and v21 sends neither. Run alone it passes, 13
    of 13.
  - v24p failed there by one frame: its swoop fact allows 6 frames drawn twice, and it saw 7 of 197. Run alone it
    passes (6 of 196), and on v2.5's code it sits at the same edge (6 of 138, 6 of 194).
- **The full suite:** `CONCURRENT ok passed=831 failed=0`, no SCRIPT ERROR (no test changed: this is the screen's,
  held by its probe). **`check.sh`:** green.

## v2.5 — 3 Nov 2026: Dad's laptop (no rule change: rules 23)

Alex: "let's address these bugs, start another general pass, and then let's be ready with a final version i
can hand off to my dad to start playing". A first-time player's pass aimed at Dad's PC (Alex, 11-03: a
Lenovo laptop, 13 to 14 inches; likely integrated graphics, a 1920×1080 or 1366×768 screen), built beside
v2.4.2 and merged with it. Nothing in `engine/` changed: every save replays as it was played, and the
arena's fingerprint is main's. The pass's full notes, every number in them: `docs/v25/v25-pass.md`.

### Will it start on his PC? (the renderer)

- **The fallback is on.** Godot's defaults go Vulkan, then Direct3D 12, then OpenGL 3.3, then ANGLE for old
  drivers. Nothing held that before; `test_v25` does now. A whole war plays on OpenGL, and the real `.exe`
  starts there.
- **On OpenGL the land looked broken:** every building near-black (v2.0.2's seating coat) and the land and sea
  grey (the haze). On the Compatibility renderer only, the buildings now go without the coat and the land
  without the haze (`scenery.gd`, `world_view.gd`). Vulkan and Direct3D 12 are untouched.
- **On OpenGL the land stepped itself down for nothing:** that renderer reports no timings, so a first-draw
  hitch (100 to 600 ms, a material compiled) counted in full against it. A frame now counts a tenth of a
  second at most (`land.gd` `_watch_speed`); a land slow for real still steps down.

### Will it fit his screen?

- **The window ran off a 1366×768 laptop's screen.** Its least size plus its borders put the title bar above
  the top of the screen, out of reach. The window now keeps its least size inside the screen and is centred
  with its borders counted (`game/core/window_fit.gd`, peeled out of `main.gd`). On a screen under about
  1390×850, as Windows shows it, it opens maximized, and F11 comes back to maximized. That covers a 1366×768
  laptop and a 1080p one at 125% or 150%.
- **A 14-inch 1080p laptop runs Windows at 150%, and the game ignored it:** every word three-fifths the size
  of everything else. **A laptop's first launch now reads Large text** (only before a text size was ever
  saved, so Alex's machines and the probes keep theirs). On 1366×768 the words go from 78% to 90% of their
  design size; at 1080p 150%, from 111% to 128%.
- **Extra large text hid the ORDERS dial.** Text size is now Normal or Large, and a saved Extra large reads as
  Large. The settings panel scrolls on a short screen, its Done always in reach.
- **The land drew 1.6 times a small window's pixels.** It now draws the window's own.

### A first-time player's war, end to end

- **`tools/first_war.gd` walks it as Dad meets it, in two launches.** The first: title, tutorial, New Game on
  the readme's war, two rounds, quit. The second: settings back, F11, Continue, played to the end. Both wars
  are kept and replay to every round's hash. Results:
  - 22 of 22 in the project, and 22 of 22 from the exported `.exe`'s pack;
  - 23 of 23 on OpenGL;
  - the real `.exe` opens on its title at 85% of the screen, with its title bar on the screen.
- **The words, audited against rules 23, and fixed:**
  - "(ties go to the attacker)" on the battle card;
  - the "Your lands" hint and the orders' "click again to add a recruit";
  - the tutorial's "gold shield" (brass since v2.4);
  - the final round's advice: it said to spend every soldier, and now says to keep enough at home to hold
    what you have;
  - "so every volley is even";
  - "at most 5 a side" at a capital or fortress (6 there);
  - a scramble's "fired again";
  - How to Play on digging in, the levée and the regroup, and the README on digging in;
  - "Save & quit to title" promised a save it doesn't make: it's "Quit to title".

### Soaks, and the land on a laptop's graphics

- **A whole war on the land on each of the six maps,** every battle opened, and the Wide World again on
  OpenGL: no script error and no leak. The nodes that grow are v2.4's figure pool, which stops at the biggest
  battle so far; memory rises 17 to 22 MB over a war.
- **The land's own GPU time on the RTX 3070 at 1080p**, step 0 to step 4: 5.3 ms to 2.2 ms on the board, 4.1
  ms to 1.8 ms in a battle. An Iris Xe draws roughly an eighth of that, so about 40 ms and 18 ms (an
  estimate).
- **On integrated graphics the land now starts two steps down** (no SSAO, no MSAA, two shadow splits). Every
  machine also starts its land on the step it settled on last time, less one, and a minute of smooth play
  remembers the better step, so a capable laptop climbs back over a few wars (`game/world3d/adapter.gd`,
  `land.gd`, settings key `land_quality`). On a graphics card nothing changes.

### Anything else that would make Dad stop playing

- **A new war silently replaced the saved one:** "Tutorial", or New Game then Begin, ended a war played over
  three evenings at one click. Now the game asks first, "Start the new war" or "Keep my war"
  (`game/ui/confirm.gd`). The old war is kept in `wars/` either way.
- **A save cut short** (a crash, a power cut) or written by a newer build left a Continue to nowhere. The
  save is now written whole beside the slot, then put in place. One that can't be read is set aside
  (`savegame.unreadable.json`, kept for Alex), with a line on the title.
- **Dad's readme** now says to extract the zip first; on a laptop, Text size Large and F11 if the words are
  small, and L for the flat chart if the land is slow; and that a new war ends the saved one, so the game asks.

### Evidence (the merged branch: v2.4.2 and v2.5 on v2.4.1)

On the PC, branch `v25` (v2.4.2's `1953944` and the pass's `e6ffbc1`, merged without a conflict; the one line
both changed in `land.gd`, the watchdog's, was the same in each):
- `check.sh` green, and the full suite `CONCURRENT ok passed=831 failed=0` (815, and `test_v25`'s 16);
- every probe, windowed: **37 of 37**, among them v25 (45 facts), the whole tutorial (v23, 45) and v2.4.2's four
  (v202 34, v21 13, v22 19, v24p 30);
- the export: the Windows pack (483 MB) loads every map's art and data and starts a war on all six, and the
  exported game kept its own war record (rules 23).

### Alex's calls (C12-C17)

Open when v2.5 was built, each with the pass's pick, which the coordinator shared. Alex took the pick on all
six (3 Nov, after the build), so v2.5 stands as built and C17's chips get a pass of their own:
- **C12: Extra large text is gone** (it hid the ORDERS dial). a) leave it so, the pick; b) rework the bar,
  How to Play, the settings and the setup to fit bigger text. **Alex: leave it so.**
- **C13: the setup's map cards cut their names at Large text** (the chosen map's is whole). a) leave it, the
  pick; b) rework the card. **Alex: leave it.**
- **C14: the final round's voiced line** ("Throw in everything. Leave nothing in the barracks.") now says the
  opposite of the advice under it. a) keep the advisor's voice, the pick; b) a new take.
  **Alex: keep the voice.**
- **C15: OpenGL's first-use hitches** (100 to 600 ms, the first time a battle's pieces are drawn, once a
  launch). a) leave them, the pick: they no longer cost the land its quality; b) draw every battle material
  once, offscreen, while the land is built. **Alex: leave them.**
- **C16: small words left:** the hotseat's "Pass the computer to You", two map blurbs that overstate, a few
  subtitles' stray commas. a) leave them, the pick; b) fix the words. **Alex: leave them.**
- **C17: the war's chips are 22 to 24 px on a laptop** (Auto-place, Clear, Cards, Review, ◀ Recruits, ? Dice,
  Auto-roll, Skip battles). a) raise them to about 32 px in a pass of their own, the pick: the command bar is
  full, so it's a re-layout; b) leave them (each has a bigger way round: the dial, Space, Esc).
  **Alex: raise them, in a pass of their own**: v2.6, which Dad's zip was rebuilt from (5 Nov).

## v2.4.2 — 3 Nov 2026: the bot's four probes on a slow box (no rule change: rules 23)

The playtest bot's verdicts on v2.4 (`d6c1f58`) and v2.4.1 (`91128e7`) left four open bugs, B-013 to B-016,
all in probes on its box, which draws in software (llvmpipe). Three were frame-rate traps. One was the Godot
version. Under them was one thing in the game: the land's watchdog couldn't see a slow machine while a probe
held the clock.

- **B-013** (`v202`: one fact in 5,400 s on `d6c1f58`, none in 900 s on `91128e7`). Two causes:
  - **The land's watchdog judged the machine by the game's clock.** Since v2.3.1, `p.steady()` holds the
    game to a 60th of a second a frame, so a frame that took seconds looked like a 60th. The land never gave
    up its dearest effects: on the bot's box it drew SSAO, 2× MSAA and four shadow splits in software
    through every held moment. It now judges the machine's own frame (`land.gd`: the frame's delta over the
    clock's rate). The game never changes that rate, so play is untouched. Shown with the new `--slow=100`
    on the Compatibility renderer (about 9 frames a second, held a 60th): the land stepped from quality 0
    to 4 within 100 frames. Before the change it stayed at 0.
  - **The whole probe was held a 60th of a second a frame**: 4,114 frames at `--box=40`. Now a frame moves
    the game a quarter of a second at most, which changes nothing on a machine that draws faster than that.
    It drops to a 60th only from the clash's charge to the winner carrying on, for the swoop, and for a
    second of the battle. Waits that meant seconds are now seconds (`p.secs()`).
- **B-014** (`v22`): "then Dad's assault on Mill from Ridge" failed after 18 facts (`91128e7`, and here at
  `--box=40`, to the fact). A finished battle moves on by itself 2.6 s after its end (v2.4), and the probe
  waited 40 frames there before pressing on: a minute on the box. By then the melee had gone and the assault
  on Mill had opened, so the probe's press fought that too, and the battle it waited for next never came. The
  wait is two-thirds of a second of game time now. The shots are watched at a 20th of a second (six frames
  to a ball's flight; a 60th tripled the frames and saw no more), and the fall-timing volleys at a 60th.
  - **Found on the way:** `steady()` takes hold from the next frame, because Godot sets a frame's step before
    any script runs. The probe ordered its first timed volley in the frame it asked for a 60th, and that frame
    still moved a quarter of a second. The first men fired and their balls landed unseen, so the first fall
    looked early (4 runs in 6). It now waits a frame.
  - **The crash** (signal 11 after about 630 s, once, on `d6c1f58`) didn't reproduce here in 15 runs (NVIDIA;
    Forward+ and Compatibility; full speed, `--box=40` and `--box=120`), and the bot's run on `91128e7` didn't
    crash. It isn't called fixed: PLAYTEST asks for a backtrace if it comes back.
- **B-015** (`v21`: "-1 left standing", 3 runs in 3; reproduced here at `--box=40`). The same trap: the probe
  waited 90 frames at a battle's end before counting the loser's pieces, and on the box the battle had closed
  and its field was gone. That wait is now held a 60th of a second a frame (1.5 s, inside the 2.6 s before
  the battle moves on), and the rest of the probe a quarter at most. The clash on Ridge's border, which failed
  once on the bot (Harbor's column "-1"), is watched a 60th too: Ridge's column stands aside until the shove
  is over, and the clash is gone a quarter of a second later.
- **B-016** (`v24p`: the token meshes "19.6/255 apart"). It wasn't llvmpipe or the renderer: it was the Godot
  version.
  - Godot 4.4 on the PC's RTX 3070 gives the bot's numbers: 19.6/255 over 177,507 pixels (the bot's 177,518),
    26.2% off, 28.85% two pixels across (28.84%). Godot 4.7.1 gives 4.0/255 on Forward+, Compatibility, ANGLE
    and D3D12.
  - The meshes draw pixel for pixel the same on 4.4 and 4.7.1; the old drawing doesn't. Before 4.7 an
    antialiased line comes out about a pixel wider than asked (a 2 px line covers 3.24 px on 4.4 and 2.20 on
    4.7.1), and the meshes were matched to 4.7's lines.
  - On Godot 4.7 or later the meshes are still held to the old drawing. On any Godot they're held to their
    own 4.7 picture, `tools/shots/ref/v24p_tokens.webp` (lossless, 94 KB, kept out of the import): 0.00/255
    on 4.4 and 4.7.1, 0.42 on Compatibility, 0.88 on ANGLE. Five planted faults fail it on both Godots: a
    token a pixel too big (1.9/255, half a percent off), its edge a pixel too thin (10/255, 15%), its sheen or
    its shadow gone (3.2/255 and 8%; 1.7/255 and 4%), its face a shade lighter (5.3/255). The probe logs
    the Godot, the renderer and how wide this Godot draws its lines. `PROBE_ARGS=--ref ./scripts/probes.sh
    v24p` writes the picture afresh, on 4.7 or later and only while the meshes match the old drawing.
  - On an older Godot (the Mac's 4.5.1, and the bot's) the tokens' lines are now 4.7's, about a pixel
    thinner than v2.3 drew them there. On the PC and in Dad's build (4.7.1) they look as they always did.
  - **Also caught at `--box=40`:** "musket balls are seen to fly (0 streaks)", the bot's "once under load".
    v24p's battles are now held a quarter of a second a frame, and a 20th until six streaks have been seen
    in each of the first two.
- **The probe harness** (`tools/probe.gd`):
  - `p.steady(on, step)` with a coarse step costs a fast machine nothing and keeps a slow one from leaping over
    a moment. Its floor is now a thousandth (was a hundredth), so a 60th holds on a box as slow as 16 s a frame.
  - `p.secs(t)` waits t seconds of game time.
  - `p.lap(part)` logs the frames and seconds a part took.
  - `--slow=MS` makes every frame take MS longer, as a slow box's do. `--box` only moves the game on.
- **Evidence** (the PC, Godot 4.7.1, with the v2.5 session's soak and suite running alongside). Frames as the
  bot's box (`--box=40`) before and after, every fact passing after:

  | probe | facts | `--box=40` before → after | `--box=120` | full speed |
  |---|---|---|---|---|
  | v202 | 34 | 4,114 → 2,234 | 2,048 | 6,440 |
  | v21 | 13 | 1,647, FAIL → 1,246 | 1,238 | 6,743 |
  | v22 | 19 | 4,181, FAIL → 1,692 | 1,705 | 5,784 |
  | v24p | 30 | about 800, FAIL (0 streaks) → 1,243 | 1,273 | 3,160 |

  Here a frame also waits on things that take real time (the land is built on a worker thread), which cost
  this PC more frames than they will cost the bot. `check.sh` green.
- The merged branch's full gate is in v2.5's entry.

## v2.4.1 — 22 Oct 2026: the review round in, and Dad's build (no rule change: rules 23)

Alex folded in the two batches that had waited since v2.3, and every take was accepted.
- **`el_lines` (3 of 3)**, three lines in the cast's own ElevenLabs voices. Before, one was a broken clip and
  two had words but no voice:
  - Imre's "Check." (`taunt_v4`; it was a 0.24 s clip);
  - the advisor's "Fortune, favour us now! Throw again!" (`fortune_us`);
  - Quill's Fortune line (`fortune_v2`).
- **`v20_diorama` (25 of 25)**: the land's B models, the quarry and the oasis, in the game since v2.3, are kept.
  Their pictures now sit beside them (`assets/models/land/*_b.png`), as the A models' do.
- **`review.py lessons --write` only counts this machine's batches** (`review/` is gitignored). On the PC
  (three batches) it rewrote PROMPTING.md's Lessons from those alone and wiped the Mac's history: caught and
  reverted, and CLAUDE.md now says to write lessons on the Mac only. This round adds no lesson: every take
  was kept first time, with no notes.
- **Evidence, on the main checkout with the new assets:**
  - `check.sh` green; the full suite 815 passed, 0 failed.
  - Every probe, 36 of 36. The tutorial probe (v23) won its war in round 3 once under load and skipped the
    last lessons. Two reruns played the full tutorial, all ten lessons to round 6.
  - The export smoke on all six maps, and an exported war kept.
- **Dad's build:** `build/CONCURRENT-windows.zip` (512 MB: `CONCURRENT.exe` 589 MB, and `Read me first.txt`),
  from this tree with Godot 4.7.1.
  - The game inside the exe starts a war on all six maps, and keeps its war record.
  - The real exe boots headless and quits cleanly, with the user folder and settings untouched.
  - The v2.3 zip is kept beside it.

## v2.4 — 21 Oct 2026: Alex's playtest of v2.3.1 (rules 23)

Alex played v2.3.1 on the PC and left notes (`concurrent_playtest_notes.txt`, 10-21): "the polish worked
great for the most part. main thing is performance, not sure why but the zoom in between the main map and
battle map on 3d absolutely chugs … if this is chugging on this pc we're doing something wrong in the code."
Four sessions built it at once, each on its own files (v24-3d, v24-battles, v24-map, v24-faces), and the
coordinator added the war records and merged them. Each session's full notes, with every number, are in
`docs/v24/`. **Rules 23** for new games: a commander's fronts call together, and a melee's even volley is
fired again. Every older game replays as it was played: test_v24's rules-22 golden hashes, and a rules-22
war kept by the game replayed on the rules-23 code to every round's hash.

### The chug was the board, not the 3D (v24-3d)

Measured before anything changed (`tools/study/swoop.gd`, the real client on the land as Alex plays it, every
frame's real length and what ran in the slow ones). On this PC (RTX 3070) render and GPU took 1-6 ms a frame.
The cost was the board's 2D overlay drawn over the land:
- **The region bonus labels** re-searched their spots every 0.15 s while the view moved: up to 2,673 spots a
  region, each un-projected through the 3D camera three times. That cost 20-415 ms a draw.
- **The tokens** were ~15 canvas shapes each, at 17-33 µs apiece: 20-25 ms a draw.
- **It drew twice a frame** while a tween moved the view.
- **It went on drawing under the battlefield**, unseen, through the battle's camera.
- **The land's quality watchdog** blamed the land for those frames and stepped it down to no shadows by the
  second battle.

Now:
- The battlefield rests the board while it covers the screen.
- The bonus labels are placed again only once the view rests.
- The swoop draws the board once a frame.
- Tokens, shields and the road-home ring are drawn from meshes made once a look (`game/board/token_mesh.gd`,
  peeled out of `map_board.gd`): 9,375 tokens through two battles from 18 meshes, 4.0/255 from the old
  drawing on average.
- A battle's models, shaders and sounds load with the land.
- Figures are reused between battles.
- The battle camera's sight test takes 3.5-6 ms (was 35-50).
- The watchdog steps the land down only when the land is what's slow.

The first battle, worst frame and frames a second:

| | board swoops down | battlefield tips down | the fight | battlefield rises | board swoops back |
|---|---|---|---|---|---|
| v2.3.1 | 252 ms, 9 fps | 320 ms, 17 fps | 289 ms, 64 fps | 281 ms, 39 fps | 130 ms, 17 fps |
| v2.4 | **20 ms, 116 fps** | **17 ms, 175 fps** | 96 ms, 182 fps | **16 ms, 178 fps** | **17 ms, 128 fps** |

The fight's few slow frames left are its first (the battle's setup loads the flat field's hidden backdrop:
`battle_theater.gd` `_setup_engagement`) and the first throw.

- **Bullet paths** ("a little too polygon-y and wide"): the musket ball's streak was a six-sided cone 2.7
  wide. It's now a camera-facing ribbon (`game/world3d/tracer.gdshader`), 0.9 wide at the ball, tapering and
  soft, in the firer's colour, its tail never behind the muzzle. The cannon ball is round.
- **A fight at a fort:** the fort stays on the table and is the fight's heart. Each defending group lines the
  wall facing its foe, two deep, its commander inside, and the attacking columns halt facing that wall. When
  the defenders win a volley, the fort's guns fire too. The ground under every fort is levelled: Redgate stood
  half buried in 36 of slope (`terrain.gd` `level`, `tests/test_v24d.gd`). Staging only.

### Battles (v24-battles, rules 23)

- **"Imre was dual invading … decided to fall back, but then nothing changed."** Since rules 21 a
  commander's columns from two lands are two fronts, and calls come front by front. Officers judged each
  front alone against the defenders' whole firing line, where each column of a two-sided storm looks lost. So
  one column fell back, the other fought on, and a later call took the rest. The battle screen never took the
  column that left off the count ("7 + 5" stayed). Reproduced: Imre's 7 + 5 at a Gate of 10, 200 seeds, a
  column fell back alone 104 times.
  - **The picture (all rules):** the column that falls back leaves the field. Its men come off the count as
    gone home ("6  ↩4"), and the odds count only the men still fighting. The line says which column went and
    which fights on. A commander whose whole attack fell back gets his retreat as the verdict, and the report's
    melee line names who fell back.
  - **The AI (rules 23):** a commander's fronts under one standing order make one call together, on all his
    fronts' odds (`Combat.fronts_doctrine`). Over the same 200 storms, columns falling back alone went
    104 → 0, and The Gate was taken 49 → 98 times.
  - **The arena:** 240 wars on known24 with no violations, and split retreats per game went from 0.6-1.0 to
    0. Hask (never falls back) won more in all three tables, 26 → 37 of 120: each table within noise, but
    worth watching in play.
  - **Your own two columns** are still asked one at a time. The plate prices both together: "both columns
    together: long shot — 36%".
- **"Rerolls in dual invasions don't re-roll if they tie":** a melee's even volley cost nobody but counted
  as one of the exchange's three, never fired again. Rules 23 fires it again within its salvo, under "EVEN
  VOLLEYS ARE FIRED AGAIN", as an assault's has been since Amendment 18. The fronts' price follows (`Combat.refire`).
- **A battle closes by itself** once the lines are over (the winner's, the loser's, the advisor's verdict).
  It had waited for Space whenever you rolled yourself and had men left on the field. That's every win, hold
  and retreat, hence "only when the advisor has something to say". Space still moves on at once.
- **The charge bugle once, 3 dB lower:** on the land it sounded as the land rose and again once it had
  opened. The level is in `levels.json` through the new `EAR` trim in `tools/audio/levels.py`.
- A plain assault's pause now carries the officers' own call (the fortress's longer line counted), so a
  battle watched on auto-roll calls exactly as one skipped. The shield's words follow the ranked shields.

### The map and its table (v24-map)

1. **The music waits for the intro film**, then starts when it ends or is skipped. The advisor's counsel waits too.
2. **OK lets go of the land:** OK and Enter on an order deselect the land it came from. ✕ and Esc keep it.
3. **The "left bare" warning** leaves out every neighbour the land is marching on. An enemy it attacks has
   to beat its column first.
4. **A loaded war comes back on the view it was left on.** The land takes ~2.5 s to rebuild, so the board
   showed the chart meanwhile, and a click on "2D" then turned the land off for good. Now a "Laying out the
   land…" veil shows, then the land comes. The chip shows the current view lit.
5. **Who's there, who's leaving, who's coming in:** in the regroup phase a token's number is the men who can
   still march. Men marching in ride a dashed "+5" tab of their own, and the tooltip and land card spell it out.
6. **The introductions are the roll for the order:** each rival's card on the war table, their greeting in
   their own voice, their die falling as they speak, your throw last. The roll opens on the first rival: the
   bar says what the roll is for, and the advisor's 5 s line before it is cut. A dealt war gets the cards
   before the deployment. Esc skips them.
7. **The garrison shield shows its depth** ("ranked", the default): plain wood for the man held back, then
   brass, steel and gold, gold on crimson at a fortress's four, the number kept. The old number shield and
   chevrons were made to compare (`docs/v24/v24-map.md` has them side by side). Alex chose ranked, so the G key
   that cycled them is gone, and the `shields` setting keeps the others in settings.cfg only.

### Faces that move (v24-faces)

- **"Do away with the 'eyes blazing' animations"**: a face's reactions now play as animated loops (win,
  lose, taunt, a fall that stays down), made like the talk loops from each portrait and returning to it. That
  covers the six commanders, the advisor and the six faces a player wears.
- **46 reactions, two takes each**, wait in the review batch `v24_faces`, plus a new idle for the Lioness,
  who breathed in her old khaki coat. **The game is unchanged until Alex accepts takes**: no reaction
  installed means today's still and bump.
- **834 Ludo credits** (3,682 → 2,848), a 54-credit pilot first.
- **`tools/ludo/ludo.py`** no longer abandons a paid job when Ludo says `cancelled`/`error` or the connection
  drops while polling (`tools/ludo/test_ludo.py`).
- **`scripts/review.sh`** finds a Python that runs, so the review table opens on the PC.

### Every war is kept (v24-wars)

- Every save is also written to `user://wars/<when it began>-<seed>.json`, a file of the war's own that is
  never cleared, so finished and abandoned wars replay exactly, battles and all (`game/core/war_records.gd`).
  Alex: "savegame.json going away is dumb … this we way can track and simulate games over time".
- **Bring them in:** `python tools/wars/collect.py` brings a machine's wars, or a folder or zip someone
  sent, into the repo's `wars/`.
- **Replay one:** `tools/wars/replay.gd` replays a war and checks every round's hash.
- Only a player's wars are kept: anything that moves the save slot aside keeps none.
- A 6-round, 3-commander war is 8 KB. `test_v24w` (14 facts).

### Evidence (the merged branch)

On the PC, branch `v24` (all five merged, with Alex's 46 accepted reactions installed):

- **Tests:** `check.sh` green, and the full suite `CONCURRENT ok passed=815 failed=0`.
- **Old saves:** a rules-22 war kept by the game replays on the rules-23 code to every round's hash.
- **Every probe, windowed: 36 of 36.** Two failed in the first sweep and were fixed in the probes:
  - **v13** drives the report itself, moving on whenever it isn't waiting, so under load (another Godot on the
    GPU) it could skip the clash's beat before the board marked it. It now holds steady while it watches, and
    passes at full speed and as the bot's box (`--box=40`).
  - **v24f** tested "a face with no taunt" on Varek, who has a real taunt now that the takes are installed.
    It now sets his aside the way it already did for its other no-reaction cases.
- **The export:** the Windows pack loads every map's art and data and starts a war on all six, and the
  exported game kept its own war record (rules 23). The pack is 477 MB, up from 371 MB, mostly the 46 reactions.

### Alex's calls (10-21: "we'll go with your picks for now i will review later")

- **C3:** a "fall back with every column" button for your own split storm: **parked**. The officers now
  retreat together, and your own columns take F twice.
- **C4:** the shield: **ranked** stays the default.
- **C5:** the G key that compared the shields: **taken out** now that one is chosen. The `shields` setting
  keeps the others reachable from settings.cfg only.
- **C6:** the advisor's 5 s "every commander throws a die" line before the rivals: **cut**. The bar's text
  says it.
- **C7:** the rivals' cards before a dealt war's deployment: **kept**.
- **C9:** greetings, Fortune and reserves keep the **win** reaction (no "pleased" reactions yet).
- **C10:** the Lioness's old-coat stills: her accepted lose and fall reactions retire them; remade only if
  her takes are rejected.
- **Still Alex's:** C8, review the `v24_faces` batch (from the v24 checkout until v2.4 is on main).

## v2.3.1 — 20 Oct 2026: the bot's two probes on a slow box (no rule change: rules 22)

The owner merged the v2.3 pass (`d7a840b`). The playtest bot's report on it had two open bugs, both in
probes, neither in the game. Its box draws about a frame a second (llvmpipe, software GL), so a moment
that lasts half a second can begin and end between two frames.

- **B-013** (`v202`, the border clash): the shove after the dice lasts 0.65 s (`CLASH_PUSH`), and the
  board stops drawing the clash when it's over, so a one-second frame never showed a winner. The probe's
  next line then read `drawn_clash["meet"]` from the empty picture: a SCRIPT ERROR, and headless Godot
  hung until it was killed. Now the probe holds the game to a 60th of a second a frame through the clash,
  the pictures and the swoop ("Show my battles", the next moment a slow box missed once the clash got
  through), and an empty picture is a FAIL line, never a script error (two reads guarded).
- **B-014** (`v22`, shots between the fronts): a musket ball is in the air about a third of a second, so
  it could be fired and land between two frames ("0 seen"). And the timer that drops the first man runs
  before the frame moves the ball, so a long frame showed him down before his ball arrived ("1 early").
  Both stretches are held to a 60th of a second a frame now.
- **The probe harness:** `p.steady(true)` holds the game to `step` of a second a frame however slow the
  box (it sets `Engine.time_scale` from the slowest recent frame). `--box=K` plays every frame as K/60 of
  a second, as a box at 60/K frames a second does, to see the bot's box here
  (`PROBE_ARGS=--box=40 ./scripts/probes.sh v202 v22`; `probes.sh` passes `PROBE_ARGS` on). With
  `--box=40` both bugs reproduced on the PC before the change (`v22`: "0 seen"; `v202` died on a script
  error). After it, both probes pass at `--box=40` (34 and 19 facts) and at full speed. The price on a
  slow box is frames: at `--box=40` `v202` took 3,859 of them and `v22` 2,234 (a probe's `done` line
  says how many now), so at a frame a second `v202` is about an hour.
- **`check.sh` on the PC:** it took the Microsoft Store's `python3` stub for Python (so the tool tests
  "failed") and didn't know where the PC's Godot is (so it skipped every Godot check). It now finds a
  Python that runs, and the PC's Godot. And `await_bots.sh --claim` died on the PC (WinError 193:
  Windows can't run `sync_main.sh` itself); it runs it through `sh` now.

## v2.3 — 14 Oct 2026: the handoff pass (no rule change: rules 22)

The owner: "we're getting to a point where i want to hand this off to my dad to start letting him
playtest/have fun. time to take a full polish pass on what we've built… throw the kitchen sink at
testing this every which way and fix what you find along the way." Done on the Windows PC, on
**Godot 4.7.1** (the owner: "ultimately this is going to be built on the latest version"). No rule
changes: new games still play rules 22, nothing in `resolve.gd` or the world's hash changed, and every
save replays as it was played.

### What was thrown at it

- **The suite under 4.7.1:** 719 passed, 0 failed, no SCRIPT ERROR (the project still says 4.5; it
  compiles and runs unchanged on 4.7.1, Forward+ on an RTX 3070).
- **Determinism across machines and engines:** the bot's arena command printed `548347c5f849` on the
  PC under 4.7.1, the Mac's fingerprint under 4.5.1, before anything here changed the AI.
- **Every probe**, windowed: all passed but `v113`, whose How to Play page ran off the foot of the
  screen (below). 220 AI wars on all six maps (0 violations), the text CLI, the monkey (1,000 games,
  nothing leaked), and two read-only audits: every sound, voice, sheet and model the code asks for, and
  every word a first-time player reads against what the engine does under rules 22.
- **A new probe, `v23`: the tutorial played start to finish as a first-time player meets it**, on a
  fresh install's defaults (the land, his own battles, his own dice), with real clicks for the title's
  button, every recruit placed and every attack ordered: every lesson in its round, 13 battles opened
  on the land and closed, the ending, and the title with nothing left to continue. A watchdog fails
  it if the war ever stands still for 15 s, and it found the two below in its first runs.
- **A probe's ear** (`Audio.tracing`): a sound that isn't on disk plays as silence, so nobody notices
  it missing. With tracing on, every sound the game asks for is written down; `v23` checks the whole
  tutorial's 1,000-odd requests exist (sfx, field, music, ambience, voices, and lines with words but
  no voice), that the mix's levels are applied (the music playing sits at its take's level), and that
  the master bus has its limiter.
- **Soaks:** a whole war in the real client on the land, every battle opened and auto-rolled, on four
  maps (Known World 7 rounds, Wide World 9, Thousand Isles 9, the Ring 9; 8 to 12 minutes each): no
  script or runtime error on any of them.
- **After the pass:** the full suite 738 passed (719 + `test_v23`'s 19, before its last three cases),
  `test_v23` 22, the tool tests 21 + 7, and the touched probes re-run.
- **Outside review (RV-006).** Grok wasn't signed in on the PC and Codex isn't installed there, so a fresh
  Claude reviewer read only the rubric and the packet (less independent than either; it said "packet
  only"). 8 findings, no high: 7 held up, all fixed. The two mediums: three fronts were priced by
  folding the small ones together, kind by 7 to 9 points (now exact, `test_v23` watched failing on the
  fold); and "the AI is unchanged under rules 20" had no proof (now the `rules=20` fingerprint above).
  It also caught `session.warnings()` still calling no-room recruits "not placed yet", review-table
  actions swapped to the table's own Python on the Mac too (now Windows only), the Ludo ledger getting
  Windows paths and a lock that could give up after the asset was paid for. Rejected: models missing
  from the ledger (the packet was built while the last four generated). `docs/reviews/findings.jsonl`.

### Fixed: what a first-time player would have tripped on

- **"1 troop still unplaced" on the tutorial's very first SEAL** (`session.income_total`). The Isthmus
  deals 15 starting armies to a shore whose three lands hold 4, 6 and 4; the 15th could only ever be
  lost, and the game asked about him. On some Isthmus deals only 10 of 15 fit. Deployment now offers
  what the lands can take ("0 of 14"). The world after deployment is the same either way.
- **"2 recruits still unplaced" every round, with nothing to be done** (`session.placeable_left`). Lands
  that border none of yours take one recruit each, so a deal of three lone lands places 3 of 5, and
  the other 2 only ever went home; the game asked every round, and "Place them for me" did nothing.
  Recruits with no room are now said once in the log ("2 recruits have no room on our lands and go
  home") and never asked about; the tally reads "3 of 5 recruits placed · 2 no room". Tests:
  `test_v23` (both deals).
- **The tutorial's first lesson contradicted the banner** ("Name your capital…" over "First, place your
  starting armies"): it now says what the crown is, and, once everything is placed, to press SEAL
  (`t-open2`). The regroup phase's counsel says how (drag, or Advisor's marches, then MARCH). The
  "fresh troops wait" counsel in the orders step said to click a land (a click only selects there): it
  says to press ◀ Recruits.
- **How to Play's "Reading the map" ran off the screen** at 1440×900 (Windows' fonts set a little taller
  than the Mac's): a page too long now shrinks its words (23 down to 16) to fit. `v113` passes.
- **The words, checked against the engine.** How to Play said two attacks on one land "join together
  into one force" (not since rules 21); that one decisive roll gives "the same odds" (not with the
  firing line: 10 against 8 is 71% roll by roll, 83% in one roll); that two to one "wins almost always"
  (2 against 1 is 79%); that supply runs from "the largest run of your lands" (from the capital, when
  there is one); and to choose the deal "in Settings" (it's on the setup screen). The dice help said "at
  most five a side" (six behind a fort's or a capital's walls). The README said the defenders "split
  their strength across the fronts", "both styles give the same odds", "? Rules", and offered a
  colourblind switch that isn't one (shapes are always on). The rules label "Every man counts (v1.5)"
  lost its version number. All corrected.
- **The seat called "You", again:** "You seiz Varek's war chest" (`Style.says` stripped "zes" from
  "seizes"), "— You is owed for it" (v2.2's rebate line), "You raise 3 fresh troops in the city and
  carries off…", "Victory for You!". Also "1 of those holds the garrison and never leave", "1 more from
  Ridge join its garrison", "(1 + your 1 neighboring lands)", "Each plans… then pass it on". New
  `Style.verb_for` for a second verb in one sentence. Tests: every verb the game hands `says`.
- **Keys nobody could find:** the Cards chip names C, and Skip battles names Esc.
- **The dice help covered the Fortune button.** In a first battle the dice help opens by itself, over the
  right end of the call plate, which is where "✦ Fortune: throw it again" sits; and the exchange's
  shout ("ONE MAN LEFT") was printed across the plate's words. When a call plate opens for you, both now
  give way (? Dice brings the help back). `v23` states it at the first Fortune offered.
- **"Your sealed orders for this round"** headed the Review drawer while you were still writing them:
  "Your orders for this round: secret until everyone seals". The war's tally showed a luck of "-0.0".
- **The window fits the screen it opens on** (Windows and Linux): 85% of the usable screen at 16:10,
  centred, so a 1366×768 laptop isn't overrun and a 4K monitor isn't a postage stamp. This PC's 2560×1440
  screen opens it at 1904×1190. The Mac sizes in points and is left as it was; probes and fullscreen too.

### Two lands at one land, priced as they fight

Since rules 21 a commander's columns from two lands are two fronts, and the defenders' whole line
answers each, but every odds the game quoted still added them up as one force (the v2.1 entry: "The AI
still plans a joined attack as one force's odds"). `tools/study/fronts.gd` stormed The Gate with every
split, 400 seeds each: 11 against 9 is 70% as one force, 58% as 6 + 5 from two lands.

- **`Combat.fronts_capture_rate`**: the exact chance for up to three fronts (each salvo every front
  fires one volley at the defenders' line); a fourth or more fold the two smallest together, and a fight
  too big to count (over 20,000 states) is priced scaled down. Two fronts within 2–4 points of the
  battles across the whole table; three lands at a Gate of 7 (4 + 3 + 3) priced 0.59, taken 0.61 of 300
  times; nothing is fought by it. Its worst first pricing is about 50 ms (two 40s against 40).
- **Where the game quotes odds:** the order card ("LIKELY (11 in all, from 2 lands: each a front)"), the
  dispatch's odds word and its tooltip, and the advisor's plan.
- **The AI** prices a split as the fronts it is, tries every land that could carry the attack alone, and
  brings more men to a split it still wants (The Gate held by 6: 12 men a split attack, against 10).
  Gated on rules ≥ 21: the arena under `rules=20` prints the same fingerprint, `f782eba38886`, from a
  clean worktree of the code before this pass and from this one, so older games' AI is untouched.
  Arena, one front-aware commander against old-style ones (`fronts=false`; their search still predicts
  front-aware enemies), same seeds and chairs rotated, with the final pricing: Known World veterans 15 of
  80 (20 expected), Wide World veterans 15 of 50 (10), Known World generals 25 of 80 (20); with the first
  pricing, the Ring's generals 14 of 60 (12). Neutral to slightly stronger, and it no longer walks into a
  split it can't win. The bot's arena command now prints `fingerprint 9890d7d7a2ad`.

### The mix

The audit measured all 555 sounds (EBU R128). Effects ran from -27 to -5 LUFS against the voices'
-21 (melee, border clash, charge, surge and hurrah 14–16 LU over the speech), 13 of them peaked over
0 dBFS, a music take sat 8 LU off another in its own playlist, the commanders' new ElevenLabs casts
spread 4 LU (Quill -17.7, Ysolde -21.8), and the tent's ambience measured -41 LUFS: under its bus,
silence.

- **`game/data/levels.json`**, written by `tools/audio/levels.py`, is added to each sound at play time
  (the files aren't touched; run it again when sounds change): every speaker's lines to one level
  (inside a speaker the performance is kept), every music take to the takes' middle, a hot effect down
  to -12 LUFS (quiet ones stay quiet), the tent's bed up, and no boost past a -1 dBTP peak. 386 of 555
  moved.
- **A limiter on the master bus**, so twelve muskets, a cannon and a cheer in one frame never clip.
- **The land-claim thud** started 0.58 s after the click (silence at the head of `flag_plant.wav`):
  trimmed, so it lands on the click.

### A Windows build for Dad

`build/CONCURRENT-windows.zip` (389 MB): `CONCURRENT.exe` (the whole game in one file, made with Godot
4.7.1's export templates, checked against the release's SHA-512) and "Read me first.txt"
(`scripts/dad_readme.txt`). `./scripts/export.sh windows` builds it on the PC now (it only knew the Mac's
template folder).

- **Three of the six maps were broken in every exported build.** `map_art.gd` reads each map's data image
  (which land every pixel is) as raw bytes, and the Marches', the Ring's and the Thousand Isles' were set to
  import as textures, so the build shipped compressed textures and no raw file: "map data texture
  missing", nothing to click. The editor has the raw file on disk, so no probe could see it. They import as
  "Keep File" now, like the other three, and a smoke test run inside the exported pack itself
  (`--main-pack`) loads all six maps' data and starts a war on each.
- **The Ludo ledger shipped inside the game** (Godot exports every `.json`): excluded.
- **The board asked the land for heights before it was built** (`land.gd`): starting wars back to back
  threw "Nonexistent function 'height_at' in base 'Nil'" (986 in one stress run, before this pass too); the
  land is flat until it's built now.
- **The crash when the game was closed** (signal 11, before this pass too), after a war was left in its
  first second or two for a war on another map. The war being left lives to the end of its frame, and it
  heard the new war start: it loaded the new map and began building that land too, and `land.gd` dropped
  its first build for the second without waiting for it. Godot frees a task nobody waited for at
  shutdown, after GDScript has gone, and freeing the map that build held died on GDScript's lock (a Godot
  4.7.1 debug build under lldb: `Main::cleanup` → `WorkerThreadPool::finish` → the build's lambda →
  `~GDScriptInstance`). No button reached it (Play again keeps the map, and a single frame of the title
  between two wars frees the first): back-to-back wars from a script did, as the stress run's and
  `quit_early.gd`'s. Now the war being left takes up nothing (`game_screen.gd`), and the land waits for
  every build it started, a replaced one too, each handing its land over rather than writing into the
  node (`land.gd`). `tools/study/quit_early.gd` closes clean in every case it crashed in and every one it
  didn't, headless and windowed; probe `v23b` holds it (the war left behind keeps its own map, every build
  is waited for, and `probes.sh` fails on the exit code). Saves and rules untouched.
- The real `.exe` opens on its title at 1904×1190 on this PC's 2560×1440 screen and plays the intro film.

### Assets

- **Voices (ElevenLabs, the cast's own voices):** Imre's "Check." (`taunt_v4`) was a 0.24 s clip; the
  advisor's first "Fortune, favour us now!" and Quill's "A clerical error! Again!" had words and no
  voice. Three takes each, in the review batch `el_lines` on the PC (198 characters, about $0.02). The
  tool's loudness match took the broken 0.24 s take's -70 LUFS as its target and made the first takes
  silent: a reference it can't measure now falls back to the voices' level.
- **The land's models (Ludo):** 25 were never made (every B variant but four, the quarry and the oasis:
  the Isthmus's Quarry, the Known World's Oasis and the Wide World's Mirage and Kelwell had no landmark).
  By now their pictures had expired on Ludo's storage, so each was drawn again and modelled
  (`v20_content.py` REDRAWN), into the review batch `v20_diorama` on the PC.
- **The tools run on Windows:** `.env.local` there is written `KEY: value`; the Ludo ledger's lock was
  Unix-only (`fcntl`) and its swap needed a retry; the voice tools named the Mac's ffmpeg, and wrote
  their batches in the Windows code page (the review table couldn't read the "·" in a label); a take's
  path came out with backslashes. **The review table on Windows:** its actions say `python3`, which
  there is the Microsoft Store's stub, so nothing ran: the table now runs them with its own Python;
  Cancel took down the action but not its children, which held the output open so the run never ended
  (`taskkill /T` now); a child's CRLF double-spaced the run log. `test_review.py` (21) and
  `test_notes.py` (7) pass on the PC; three of them failed there before.

## v2.2 — 10 Oct 2026: Fortune owes you for an exchange it took (rules 22); which dice are rolling where

The owner: "if you have fortune used against you and get screwed out of good rolls that should give
you a little fortune score to tip the scales back." And: "there needs to be more identification for
which dice are rolling where - either bullet animations or some sort of a UI effect indicating which
shots are going where." **Rules 22**: new games play it, and every save replays under its own rules.

- **The rebate** (`resolve.gd`, `fortune.gd`, gated `map.rules >= 22`). When a commander calls on
  Fortune, the exchange thrown away had gone the other side's way. Fortune's ledger never booked it
  (an exchange Fortune throws away isn't luck), so the side it was taken from got nothing for it. Now the
  battle carries a `rebate`: what the exchange was worth to them (the change in their chance of winning
  the battle), half of it, in hundredths of a battle, booked into their ledger at the round's end like
  any bad luck. In a melee every front that stood in the exchange is owed its share, by its men; a
  defender who loses an exchange to an invader's favour is owed the same way. The spender isn't
  charged anything more than the favour. The battle says it: "Varek calls on Fortune: that exchange
  never happened — Dad is owed for it" (the line shrinks to fit between the faces, so two full titles
  don't run under a speech bubble).
- Tests: `test_v22` (9 cases). An assault: Varek's favour throws away an exchange that had gone Dad's
  way, and Dad's ledger under 22 is ahead of 21 by exactly the rebate on the battle (every seed where it
  was spent and neither the floor nor the bar bites). Varek's ledger is the same under both. Rules 21 has
  no rebate. A melee: every invader whose front stood in the thrown exchange is owed, none other, never
  the spender. Whole wars on known24 and isles24 under 22 replay, conserve and rebuild.
- **Arena** (known24, general/veteran/recruit/hask, 40 wars, same seeds, rules 21 → 22 with the whole
  worth → 22 with half). Favours earned a game 9.6 → 14.7 → 11.8, spent 9.8 → 12.7 → 11.3. Won from
  behind 20% → 30% → 27%; finishes within 3 on score 5 → 10 → 9 of 36; lead changes 1.5 → 1.8 → 1.7.
  Wins within noise each way. The whole worth was more Fortune than "a little" (half again as many
  favours), and half keeps most of the comebacks for under half the inflation: `Fortune.REBATE_22 = 50`
  (try another with `frebate=`).
- **Which dice are rolling where** (the owner, on two fronts of one colour). In a melee or a free-for-all:
  - **Every pair on the table carries a tag** on the far rail naming its front ("from Ridge"), and that
    front's plate on the field carries the same name ("9 from Ridge"). The defenders' plate has none.
  - **A throw's pairs lie as their fronts stand**, left to right, so a front's dice sit under it.
  - **As a pair is read, a thread runs from its tag up to its front's plate**, a spark running along it,
    and the plate swells (`game/ui/front_marks.gd`, peeled from the theater). The thread is in the
    colours of whoever won the pair, parchment for an even one (the owner, after seeing it: "let's make
    the color of the arrows connecting the dice to the target reflect the winner's color").
  - **The shots are seen to fly** (`diorama.gd` `_tracer`): every musket fired leaves a short hot streak
    in the firer's colour, flying at a man in the group across from it, and kicks up dust where it lands; a
    gun's round shot arcs over. A man falls when the first ball reaches him, not before.
  - The "−1" and "tie!" over a pair rise above its tag instead of over it.
- Probe `v22` (19 facts): his two columns carry their names on their plates; 30 tags in three
  exchanges, each over its own pair and naming its front; pairs in field order; threads end on their own
  front's plate (0 px off) for both fronts, each in its pair winner's colours (red, blue and an even
  parchment one seen); 85 shots, each at the group facing its shooter; the tags gone
  with the battle, and nothing of the melee (plate names, shots, tags) on the plain assault after it;
  the first man falls as the first ball lands (8 volleys, 0 early); a free-for-all's pairs name both
  armies and lie in field order; and the "Dad is owed for it" line, fitting between the faces, after
  Varek spends his favour.
- **The critics, calibrated (RV-005, `docs/reviews/RV-005-calibration.md`).** The owner asked whether
  the hostile reviews find real things or invent them. Grok and Codex reviewed one packet with three
  bugs planted in it (high, medium, low). Grok caught all three, Codex two (it missed the low one).
  Neither reported anything that isn't there. Between them they found three real bugs nobody planted,
  each confirmed by me and by a blind second verifier, and all fixed:
  - **Each Fortune call names whom it owes** (Grok F3 = Codex F4). The narration read the battle's
    summed rebate, so in a melee with two calls, one call named a commander owed for the other. Each
    call now carries its own `owed` (the battle's `rebate` is still the sum, for the ledger; outcomes
    and hashes are unchanged), and a call answered live finds its own in the re-resolved event.
    `test_v22` `_each_call_its_own`: Varek and Dad both call in one melee (31 seeds), and Dad's call
    owes Varek alone. It fails without the fix.
  - **A free-for-all's pairs lie in field order too** (Codex F3), by the middle of their two armies.
  - **The fall waits for the first ball actually fired** (Codex F5): the time is each man's own
    trigger plus his ball's flight, not an estimate from the group's centre.
  Over five rounds Grok has invented 5 of 17 findings, all confident "X never happens" misreads of a
  big diff. The verify step is what makes the reviews safe to act on.

## v2.1 — 8 Oct 2026: one commander's columns are separate fronts (rules 21); big battles

The owner: "if i'm attacking from two places, rather than have my army show up as one large force,
let's use the same logic for when two opponents are attacking a third opponent. both in terms of
visuals and how the combat is structured. this matches risk 2's same time rules and i think it adds
an interesting tactical layer. it allows for a pesky defender to hold out a huge force by separating
the power between two different places." **Rules 21**: new games play it, and every save replays
under the rules it was played with.

- **Separate fronts** (`resolve.gd`, gated `map.rules >= 21`). A commander's columns into one land
  from different lands used to be merged into one army before anything was fought
  (`_merge_same_owner`). Now each is its own front, exactly as two commanders' would be:
  - **A land stormed from two sides is a melee.** The defenders' whole firing line faces every front
    in every salvo, so a front smaller than the line fires fewer men than the defenders do. Calls,
    reserves and falling back are per front, from that front's own land.
  - **A border clash is fought only by the column on that border.** A merged attack used to drag
    every column bound for the land into the clash on one border.
  - **One commander's fronts never fight each other.** Whichever stand when the walls fall join up
    and take the land together; columns into an empty land walk in together. Surges are fronts too.
  - Tests: `test_v21` (18 cases). Ridge and Harbor on The Gate make one melee of two fronts (9 and 9)
    under 21, one invasion of 18 under 20. The defenders' line faces both fronts in every salvo. The
    fronts join and take it with every man standing (36 of 40 seeds; the defenders hold the other 4).
    The clash on Ridge's border is fought by Ridge's column (9, not 18). Two columns walk into an
    empty land together, and two fronts push on with the land's one surge (20 of 20 seeds). Whole five-commander wars on two maps replay, conserve and rebuild under 21
    (7 and 13 lands stormed from two sides by one commander).
- **Arena** (known24, general/veteran/recruit/hask, draft, levée 3, 40 wars on the same seeds, rules 20
  → 21). Wins 8/14/10/8 → 8/14/11/7 (noise). Domination 3/40 → 1/40. The attacker took even fights 61% →
  56%, and capitals fell 3.73 → 3.27 a game: the stubborn defender the owner asked for, without a new
  favourite. Melees 2.4 → 11.4 a game, walk-ins 6.67 → 10.05. Won from behind 5% → 7%. The AI still
  plans a joined attack as one force's odds. It isn't hurt in the arena, but it doesn't yet know that
  splitting has a price.
- **On screen.** The report says "The Gate from two sides" and "Dad storms Varek's 9 from Ridge (9) and
  Harbor (9) at once". The battle shows one face for him, his fronts' men side by side on his count ("9 +
  9"; a third ring in that row ran into the words in the middle), his columns on the land coming at the
  defenders from two sides, and the call plate names the front ("Dad's call, the front from Harbor"). Last round's fate marks know each front's own fate.
  And the melee's words now say what the firing line does: the battle's odds line said the defenders
  "must split themselves across every front", its scoring line spoke of "the defenders' share of the
  wall", and How to Play said they "split their strength". That's how melees worked before v1.6. Since
  the firing line, the defenders' whole line answers every front, which is why a stubborn defender can
  hold off a split force. The old words stay for games without the firing line.
- **Big battles bring their train** (the owner chose to see "what we can do with a big battle"). An
  army brings horse and guns *as well as* its men: two horsemen from 14, a third from 26; a gun (with
  its crew) from 18, a second from 30 (`Diorama.battle_train`). They stand with its biggest group, fire
  and charge with it, and fall only when the army does. They aren't its count: no casualty takes one,
  so "one die, one man" still holds for the counting pieces (a horse for 5, a gun for 10 past 12 men).
- **The battle's words are wiped when it ends** (the owner: "the 'Last Man Standing' and 'Fall Back'
  text remain into the next battle"). The theater's fade restored every piece of its UI to full when
  it closed, the faded shout included, so the last shout was still up when the next battle opened. The
  shout now keeps its own fade and is wiped at every engagement's start, at the close and on a skip.
- **A soak: a whole war in the client on the land**, every battle opened and auto-rolled, the advisor
  drafting Dad's sheets (Known World, four commanders, 7 rounds, 559 s). It finished with no script
  error and no crash. It did log 266 "Invalid polygon data, triangulation failed" errors. While a
  battle has the land's camera down among the troops, lands behind it project to a far-off sentinel
  point, and the board still drew their arrows and tokens there as shapes of no size. The board now
  draws nothing whose point is behind that camera (`MapBoard.behind`), and no arrowhead on an arrow of
  no length. A second soak (world30, 9 rounds) still logged 23, from points just in front of the
  camera's near plane thrown absurdly far off the screen; the guard covers those too. A third soak of
  the same war: no errors at all.
- Probe `v21` (13 facts): two fronts of his own on the land, the faces and words; a big battle's train
  with the counting pieces still the count three exchanges in, and the loser destroyed to the last
  piece, train and all; the shout wiped.
- **Outside review** (Grok, red team, `docs/reviews/`). Round 1 found 3 things; 2 held up. F1 (high) was
  partial. Its claim that joining a commander's fronts drops a column's surge was disproved: a surge
  belongs to the land, and every column into it carries the same one, which `test_v21` now pins. But
  the join and the empty-land merge are now gated on rules 21, so older saves take literally the old
  code path, and the joined side is built the way merged columns always were. F2 (the train not
  falling with a destroyed army) was rejected: `_cull` already topples a group's non-counting figures
  when its count reaches nothing, and `v21` now states it. F3 (a region won and lost in one report kept
  flaring) was confirmed and fixed; `v202` states it.
  Round 2 found 6 things; 3 held up:
  - **F1 (high), confirmed.** The report's clash still treated all of a commander's columns into the land
    as the clash column. Under rules 21 the other column's arrow vanished, or wore the clash's survivor
    count. Only the column on the clash's border is settled now. `v21` states it, and was watched failing
    without the fix: Harbor's column showed the clash's 6 rather than its own 7.
  - **The class:** last round's fate marks did the same, keying a lost clash by commander and land. Under
    rules 21 they key it by column (`LastRound.ghosts` takes the rules). `test_v21` was watched failing
    under the old keying.
  - **F5, partial.** A report skipped mid-swoop left the camera in the battle's frame. The swoop's tween is
    now kept, and a skip stops it. `v202` states it: skipped at zoom 1.22, back at the fit.
  - **F6, confirmed.** The train fell with its group while its army fought on. It now falls only with the
    army.
  - Rejected: F2 (the surge belongs to the land; only the random test bot can make columns disagree, and
    they get rules 20's treatment). F3 (the lift has always hidden the figure; `v203` now checks the node is
    hidden). F4 (`fromIds` predates this change).
  Round 3 found 3 things; 2 held up:
  - **F1 (high), confirmed.** A front that fell back or was destroyed, while the same commander's other
    front took the land, was marked as having taken it. Under rules 21 each column is now checked against
    its own front (`LastRound._own_front`). `test_v21` was watched failing without the check: Ridge's front
    destroyed, Harbor's taking The Gate, 51 seeds.
  - **F2, confirmed.** An old save's clash (rules 20, columns merged) was drawn with one column's count,
    not the army that fought it. The clash is now told with the event's sizes. `v202` loads a rules 20 game:
    18 on the map, as in the event.
  - **F3, rejected.** The settings panel is freed when it closes, so a hidden one never takes Esc. The
    guard was added anyway.
  - **The class:** the round's report said "held The Gate against Dad and Dad at once", and the war's
    tally counted a two-front storm as two battles (and two won). A commander is now named once and
    counted once per battle. `test_v21`: 1 battle, 1 won.
  Round 4 found 2 things; both held up:
  - **F1 (high).** In an old save's clash, both of a commander's columns now stand aside while their merged
    army is told. Since round 3 the clash road carried that army's 18, and his other column still showed
    its 9 beside it. `v202` states it.
  - **F2.** A mixed melee is now titled by commanders: "2 armies storm it from three sides at once" (Dad
    from Ridge and Harbor, Ysolde from Docks). `v21` states it. Its picture showed one thing more: the
    "and from Harbor" ring, a third in the row of faces, ran into the scoring words in the middle at
    1440×900. A commander's other fronts now stand on his own count instead ("8 + 8"). `v21` also checks
    that all four armies on that field stand between the words and the dice.
  - The arc ended at its four rounds, each with a high finding that held up; all are fixed. Every
    finding, upheld or rejected, is in `docs/reviews/findings.jsonl`, and Grok's answers are in
    `docs/reviews/inbox/`. The fourth round's findings were all in the "one commander, many columns"
    class, now looked for across the report, the marks, the tally and the battle. Whether to run more
    rounds is the owner's call.

## v2.0.2 — 8 Oct 2026: the battle report on the land, made to feel like one

No rule changes (rules 20); nothing in `engine/` or `session.gd`. The owner, after playing v2.0: "playing
the game is great, feels very smooth… we've proven the 3d concept works and is better than the 2d, now
let's make it feel great", starting with "make sure border clashes show both arrows colliding, with the
winner's carrying through". Every item is a fact in the new probe `v202` (known24, on the land).

- **A border clash, told on the map.** It used to be a starburst at the middle of the line, over two
  arrows lying on top of each other (both bent to the same side), and when the dice landed the loser's
  arrow vanished. Now (`MapBoard.clash_fx`, `_draw_clash`) the two columns' arrows charge down the road
  between their lands, gathering speed, and meet head-on, each carrying its count. The tokens take the
  shock and the crash sounds as they meet (it used to sound as they set off). They push there, the meeting
  point swaying and sparks flying, for at least 0.45 s. When the dice land (`clash_won`, from the
  cinema's `_settle_arrows`) the winner's arrow drives the loser's back into its own land. The loser's
  goes dark and splintered and fades, and the winner's runs on to the land it marched on, its count
  falling to the men still standing (13 → 5 in the probe). Then the winner's own arrow carries on. The
  same happens on the chart, and when the player's own clash opens the battle on the land, the arrows meet
  as the camera swoops down and the winner carries through as it rises. Probe: they meet head-on 4 px
  from the middle of a 118 px border, the meeting point is driven 56 → 37 px toward the loser's land, and
  afterward the winner's arrow (5) is the only one left. Tests: `test_v20` (6 cases): each column runs its
  half of the road; dice that land early wait for the meeting; a clash is won once; a clash settled after
  the report moved on breaks at once.
- **The tin columns on the land do it too** (`marches.gd`). The two columns march to the middle of the road
  and stand there face to face (they used to march through each other on a loop). At the break, the
  loser's men topple backwards and sink, and the winner's march on through, with the men it lost falling
  out of the column. Probe: both columns hold at the middle; the loser's figures down; the winners past
  the middle.
- **The report's camera leans in on the fights** (on the land; `lean_in`, `stand_back`). Every fight,
  walk-in, surge and fallen or new capital gets a glide in to about 1.9× the fit, framed in the clear band
  between the caption and the battle card. Fights far apart get a small hop out and back in between them.
  It stands back for each new stage, and at the end it gives back the view the report found. Before, the
  camera never moved at the fit zoom: Cairn and Wold's whole clash fit in 40 px between their tokens.
  Films set to "Still paintings" keeps the camera still. Skipping the report puts the view back at once.
  Probe: zoom 0.64 against the fit's 0.44, both lands on screen and 29 px clear of the card. Skipped: back at the
  fit. Stills: it never moves. `v20b` measured the camera's handoff 40 frames after the report closed,
  which is now mid-glide (27 units off); it waits for the glide home (`camera_moving`) and then holds the
  same fact.
- **A land taken changes colour as you watch.** Its new owner's colour spreads over it in 0.7 s, on the
  chart and on the ground under the board (`_ink`), and its token pops with a ring in its new colours. It
  used to swap in a frame. Probe: Wold on its way, then wholly red 27 frames later.
- **A count that changes bumps.** A token whose number changes (men placed, men lost) swells for a moment,
  gold going up and red going down. A token under the cursor lifts a little.
- **A region won whole is a moment.** When the report hands every land of a region to one commander, the
  region's name flares in their colours and a ring sweeps over each of its lands. Until now only a line
  in the log said so, after the round. Probe: a region falling to red in the report.
- **Arrows on the land cast a shadow**, so they ride over the ground rather than lying painted on it. At
  "Orders revealed" every column's arrow grows out of its land at once.
- **An order being dragged looks like the order.** It used to be a pale line to the cursor. Now it is the
  arrow in the commander's colours (a march dashed), snapped onto the bordering land under the cursor.
- **Surges that clash** (two surges running at each other's lands) are told the same way. Their columns
  have no arrows of their own on the board (each is drawn on from the land just taken), so the clash takes
  both columns from its event and hides the surges' own legs while it's told. Probe: both columns drawn.
- **A stage's banner gives way.** "THE ASSAULTS" sat over the middle of the map through the first
  assault (it holds 2.3 s; the stage beat is 1.5 s), hiding the fight the camera had just leaned in on.
  It now slides up and out as the stage's first moment is told.
- **A question about the planning goes with it.** With a turn timer, the clock could seal the orders while
  "5 recruits still unplaced" was up. The question stayed over the whole battle report. In hotseat, the
  next commander could answer it and place their own recruits. Planning questions now close when the phase
  moves on (`_drop_planning_question`). Probe: gone after the timer seals each commander's orders.
- **A crash at exit, closing a game while its land was still being built.** The land is built on a worker
  thread, and the build writes into the land when it finishes. Nothing waited for it, so a game freed in
  its first second or two (quit to the title or the desktop right after starting) could crash at exit
  (signal 11 in `scenery.gd`). `v202` hit it: every fact passed, then exit 134. The land now waits for its
  build before it's freed (`land.gd`, `NOTIFICATION_PREDELETE`). `v202` exits clean.

### Round two: the garrisons kept, the army swelling, the land made solid

The owner, on round one: "this all looks great. one quick fix - when troops are added it resets all of
them in a region marching every time. it should be a seamless +1/-1 at each point… let's take a pass
on the look of the 3d assets in game… make the map look and feel more solid… i also want to add in
cavalry and cannons to the map and battles once forces gain enough size. not to replace soldiers, but
as additions." Facts in the new probes `v203` (the garrisons and the train) and `v204` (the land's look,
from the same cameras every time).

- **A garrison keeps its men** (`Diorama.regarrison`, `_muster`). A land whose count changed used to free
  every figure and re-form, so each recruit placed made the whole garrison march in again. The same
  happened every half second while the camera zoomed, because a garrison's spot follows its token's
  size; round one's report camera made that constant. Now the same commander's garrison keeps its men.
  A new one steps in from just behind (0.8 s), one gone is lifted off the table, and the rest shuffle to
  their places (0.6 s), on dry ground. A land that changes hands still marches in afresh in its new
  colours. Probe: two recruits on Cairn keep both men standing and add one from just behind; nobody
  comes from afar; Firth next door doesn't stir; taken back, the extra man is lifted off; zoomed in, all
  42 figures on the map are the same 42.
- **An army brings its train.** A land's garrison shows its men (one for every two, five at most), as
  ever, and now horse and guns *as well*: a horseman from 10 men, a gun from 16, a second horseman from
  22, a second gun from 30 (`LandBoard.train_for`). The guns stand in front and the horsemen behind them,
  beside the men on the side away from the token. They don't count as men, so "one figure for every two"
  still holds. A column on the march in the report has a horseman riding at its head from 10 and a gun
  rolling at its tail from 16 (`marches.gd`). In a clash they fall with their column, or march on with
  it. Battles already field horse and guns once a group passes 12 (a horse for 5, a gun for 10, with 8 to
  12 men always standing), and that's unchanged: there they are the count. Probe: a land of 20 stands
  its 5 men, a horseman and a gun; a land of 34, two of each; a column of 18 has both.
- **Every building stands on its own shadow** (`Scenery._contact`): a soft dark pool on the ground round
  its foot, reaching a little up its walls (a decal: Forward+ draws it, Compatibility doesn't).
- **And sits in the land** (`seat.gdshader`, a second coat over each model's own material, which is kept).
  The lime-green grass plate of a model (the villages of the moors) is toned toward the land's greens.
  A chalet's near-black shingles, which read as a hole in the mountains from the board's height, are
  lifted a little. The foot of every wall is darkened where it meets the ground.
- **A fuller countryside** (`props.gd`). The oak's crown is four lumps (it was two), and the pine has four
  tiers (it had three). Both are shaded darker underneath, so they read round from above. Lone trees
  come twice as often, some in copses of two to four, still off the roads, the buildings and every land's
  battlefield. Known World: 831 → 1169 trees and rocks.
- **Firmer light** (`world_view.gd`): the sun at 1.7 (1.55), the sky's fill at 0.62 (0.75), ambient
  occlusion deeper (2.1, from 1.6) and a little of it in the sunlight too, so the relief and every
  contact read with more weight.
- Probes: `v203` (10 facts), `v204` (6 facts: every building grounded and coated on two maps, 1169 and 1070
  trees and rocks, none on any land's battlefield).

## v2.0.1 — 3 Oct 2026: the play critic's crowding notes on e5764ba

No rule changes (rules 20); nothing in `engine/` or `session.gd`. The playtester found no open bugs on
e5764ba (0 open, 4 fixed). The play critic's review (`playtest/reviews/2026-10-03-e5764ba-v114-polish.md`)
called v1.14 "keep" and asked for three crowding fixes at the fit zoom; all three are in, each a fact in
the new probe `v201` (a 1280×800 window, the Ring at the fit zoom, on the chart and on the land).

- **A capital's crown keeps off the other lands' names** (the critic: crowns hid "Greywatch" and
  "Cinderhow"). `MapBoard.crown_rect`: on the token's brow, unless that covers another land's name; then
  slid along the brow; then smaller and lower on it. Where no spot clears (the Ring's middle, where
  Goldmarch's name sits about 30 px above the Throne's token), the name it touches is written again over
  the crown. Probe: every land on all six maps crowned in turn. On five maps no crown touches a name (17
  set aside from the brow's middle). On the Ring, 4 of 26 still touch one, and every one of those names is
  written over the crown. Crowns now count among the tokens' boxes, so a region's bonus keeps off them too.
- **A region's bonus and pips keep off the names on the land too** (the critic: the Greyfell's "+3"
  pips on "Grey Gate"). The bonus's spot was found again only when the zoom changed. On the land the
  camera tips and swings with no zoom change, so the spot it found while the land rose went stale.
  `v201` reproduced it, with the Greyfell's bonus on Stonehold's name. The spot is now found again whenever
  the lands move against each other on the screen (`_layout`). Probe: the Ring at the fit zoom, 6 bonuses,
  none on a name or a crown, on the chart and on the land.
- **Two fate marks of one kind that would touch are one mark with its count** (the critic: two red crosses
  at Cinderhow's walls ran into one red blob). `_queue_fate` merges them, and the disc carries a cream
  "×2" tab. Probe: 17 columns thrown back on the Ring make 14 marks, no two of a kind touching, 3 of them
  "×n", and the counts add up to all 17.
- **A land's tip goes when a report or a dialog opens** (the critic: Fenmoor's tip stayed up through a
  whole round's report and the next round's battles). It used to hide only when the board heard the cursor
  leave a land. A report or a battle that opens over the board takes the mouse, so the board never heard.
  `LandTip.stale` now hides it when the cursor isn't on the board, when the phase turns, or the moment a
  report, battle, film or dialog opens. Pointing at a land again brings the tip back. Tests: `test_v20`
  (3 cases). Probe: shown on pointing, gone under the pause menu, back on pointing again, and never up
  through the battles and the report with the cursor left where it was. Without the fix, the tip was up
  in RESOLVING.
- **Esc on Settings, not reproduced.** The critic's Esc once left the Settings up. It closes them every
  way tried: opened directly, from the pause menu, and with focus on each of the panel's 16 controls, on
  the chart and on the land. The panel now takes Esc in `_input`, ahead of everything under it, rather
  than waiting its turn in `_unhandled_input`. v114's fact still holds.

## v2.0 (draft) — 2 Oct 2026: the map and its battles on the land

No rule changes: new games still play **rules 20**, nothing in `engine/` or `session.gd` changed, and
every save replays as it was played. Pure presentation. The owner, after playing v1.14: "the one thing
that's obvious to me to improve is the combat visuals… what I really want is something that has the
weight, the grit of the Risk 2 combat. The way it took the map to the battle." The answer: battles are
fought on the map's own land, in 3D, generated from the map for any map, and the battle screen's UI
(the faces, the odds, the dice tray, the calls, the words) is untouched over it. Then, on seeing the
board's own UI over the land ("once you put our interface over it it all came together"): the board
itself stands on the land, with the chart one key away.

### Round two: the board on the land (`land.gd`, `land_board.gd`)

- **One world a game.** `land.gd` builds the map's land once, in a background thread when the map
  loads (the terrain, where every building goes, and their models), and both the board and the battles
  look at it through the same camera. A battle tips down out of whatever the board shows (the chart, or
  the land) and rises back to it; the camera ends where the board looks (probe: 0.1–0.3 units off).
- **The board's UI is untouched.** Tokens, arrows, names, ceilings, fates, region pips, the land card:
  `map_board.gd` draws them through its projector, at each land's point on the ground. Straight down it
  is the chart to the pixel; then the land rises and the camera tips back (58° over the whole map, 42°
  zoomed all the way in). Probe `v20b` on three maps: every token on screen, and a click on every token
  comes back to its own land, whole map and zoomed in (0 wrong). A click on a token is its land even
  when a hill stands in front of its ground (`land_at`). A zoom keeps the land under the cursor (0.3–0.5
  px), and a drag pans the ground under your hand.
- **The highlights are on the ground:** the selected land's gold rim, the hovered land, the pulsing
  targets, the battle's lands, the regions view, the day's light (`ground.gdshader` mirrors the chart's).
  The sea is the chart's own navy and grid, matte; it shines only in a battle.
- **Living lands.** Every held land's garrison stands by its token, a tin soldier for every two men (five
  at most), repainted when the land changes hands and re-formed when it grows or shrinks. In the battle
  report every live arrow has its **column marching it** (rowed over a sea lane in a longboat), as the
  chart's chevrons run.
- **L**, or the 3D/2D chip over the zoom buttons, switches between the land and the chart at any moment
  (Settings → *The land in 3D*: the map, the battles). The chart is exactly v1.14's.
- **Fixed: the land never found its borders.** `terrain.gd` gathered each border's cells into a
  `PackedVector2Array` held in a dictionary, and `(pts[key] as PackedVector2Array).append()` appends to a
  copy (Godot 4's packed arrays are values). Every border kept no points, so round one's land had no
  crossings, no roads and no passes, and a column halted halfway between the two lands' hearts instead of
  at their border. Now an `Array`: the Known World has its 25 crossings (16 of them bridged over a
  lowland river), every road and every pass.
- **What it costs:** on the owner's Mac (1440×900 at 2×), the board on the land runs 74 fps over the
  whole map and 89 zoomed in (the chart: 180). A slower machine sheds the dearest effects a step at a
  time when it runs under 40 fps for three seconds (`land.gd` `set_quality`: shadow splits and SSAO,
  then the woods' shadows and MSAA, then shadows, then a 0.7 render scale). Under Compatibility (forced
  on the Mac, as a Linux machine without Vulkan would be) the land draws and `v20b` passes.
- **Close to, the land is heard:** wind over the fields, surf when the view's middle is near a shore, a
  ship's timbers as one sails by (`Audio.land_bed`); silent over the whole map and on the chart.

### The land's buildings, from its names and its rules (`scenery.gd`)

Wargame terrain pieces (Ludo: a hand-painted picture of each, then image to 3D), placed for any map by
a plan seeded by the map (`Scenery.plan`, 6–26 ms a map, off the main thread with the terrain):

- **A village in every land**, in its region's terrain: thatched cottages in the lowlands, log lodges in
  the forests, a crofter's cottage on the moors, fishermen's cottages on the coast, adobe in the
  desert, log cabins under snow, an alpine chalet, blackened ruins in the ash. Beside the stage, on the
  side away from every border and beach a battle can come from (`test_v20`: every land, on six maps).
  Ploughed fields round the lowland villages.
- **A landmark where the name calls for one:** the Mill's windmill, the Beacon's and every Watch's
  tower, a Gate's gatehouse, a Hold's or Keep's keep, a Spire's church, the Quarry, a Field's farm, the
  Cairn's standing stones, the Oasis (a "light" far inland is a beacon tower).
- **The rules as buildings:** a star fort on a fortress, a blockhouse on a pass, a quay on a port's
  shore, a palace where a commander keeps a capital (it takes the village's place, flying its
  commander's colours, and moves when the capital does), an earthwork redoubt round a garrison dug in
  two deep, and the colours carried in a capital's garrison.
- **Bridges** where a road crosses a lowland river; **ships** where the chart paints them (the chart's
  painted ships give way to them on the land), and a **frigate plying every sea lane**.
- Nobody forms up inside a wall (`clear_of`), and the battle camera counts a church as a hill.

- **The table is cleared for a battle.** The buildings standing where a fight will be (a small land with
  four neighbours has no room to spare: the Isthmus's Gate) shrink off the table as the camera comes
  down and come back as it rises (probe `v20b`: two lifted at the Gate, all back after).

### Battles: the rest of a fight's life

New poses, each an edit of the same tin soldier: cheering the victory (and they keep cheering), the
front rank reloading after it fires, running away with a look back, the fallen lying where they fell
(the toppled toy becomes a fallen man), a gunner touching off his cannon and then ramming the next
charge home, and the **commander himself, mounted, behind his army**. New sounds: a company's hurrah, a
troop galloping, steel on steel at the charge, a beaten army's running feet, a fort's or a capital's
guns on the walls when its defenders win a volley, the wind and surf and ship's timbers of the land.

### The land, for any map (`game/world3d/terrain.gd`)

Generated from what every map already carries (mapgen's data texture: which land each pixel is, the
coast and border distances; and each region's terrain), seeded by the map so a map always has the same
land: beaches, cliffs where mountains meet the sea, rolling hills by terrain, ridged ranges with
foothills rolling into the lands below, dunes, snowfields with drifts, river valleys on the borders
between lowland lands, a level stage round every token, and a **road** from each land's heart over the
middle of every border it shares (in the hills, a pass). 0.5–2 s a map, built in a background thread
when a game's map loads (the probe: ready before the first battle). Model-railway woods, pines and
rocks (`props.gd`), off the roads and the stages.

Round two: the ground wears Ludo's **terrain mats** (ten seamless textures: grass, forest floor, heather,
sand, desert, snow, ash, rock, a dirt road, a ploughed field), laid as a ratio over the painted colour
so the land keeps its palette and gains its grain; rock on the cliffs from the side they face, sand on
the beaches. A land's stage now eases out to nothing at its border, so a small land in the hills is a
mountain rather than a raised block with cliffs where its neighbours begin (the Isthmus's Gate).

### Into the battle and back (`land_field.gd`, the theater's hooks)

- **The handoff is exact.** The 3D camera stands where the board's view is (straight down, nearly
  orthographic, a dolly zoom); the ground shader paints exactly what `map.gdshader` paints at
  `realism` 0. Probe: the battle land's token is **0.0 px** from where the land has it. Then the map
  tips up, the land rises and the camera comes down on the fight. At the end the pieces are lifted off
  the table, the land sinks back into the chart, and the board is under it.
- **Everyone stands where they came from.** A column at the middle of the border it crossed; a column
  over a sea lane rowed ashore in **longboats** (they ground on the beach and the men wade out); the
  defender split into a group facing each front, in proportion, as the rule splits him; a border clash
  on the border itself.
- **The camera** takes the side from which the armies spread across the screen rather than towards it
  (the band the battle's words leave clear is about 1320 × 360), rises until no hill hides anyone, and
  centres the fight in that band.
- **One die, one man.** The theater's calls are the same (`setup`, `volley`, `set_count`…): the front
  rank drops to aim (standing or kneeling) and fires, a crack and a flash per musket; the man falls as
  the shot lands and stays down. Probe: the figures standing match the count after every exchange (18
  exchanges at the Gate, 5 at the landing, 0 off).
- **Sound:** a ragged volley (a crack per musket, `Audio.field`, its own pool: no 60 ms guard, no stolen
  players), a fall on the ground's own material (grass, mud, sand, snow, stone), a cannonball's impact,
  the drum that quickens as an army nears breaking, oars, a boat grounding, men wading ashore.
- **Setting:** Battlefield: On the land (3D) / Painted field. The painted field is the fallback (and
  what every older probe watches).

### The pieces (Ludo, `tools/ludo/v20_content.py`, review batch `v20_diorama`)

Nine painted tin figures, each an edit of the v1.9 infantry or hussar picture, then image to 3D: aiming,
kneeling, bayonet charge, marching, an officer with his sword up, a drummer, an artilleryman with his
rammer, the hussar at full gallop, and a longboat. Thirteen sounds, two takes each. The coat is
repainted in the commander's colour by its own hue (`tin.gdshader`), so the sky-blue hussar takes every
seat's colour too (v1's spike left every army's cavalry sky blue). Spent 87.5 credits (6,822.1 to
6,734.6), the drum stroke rolled twice (its first takes came back 53 ms long).

### The pieces, round two (Ludo, `tools/ludo/v20_content.py`, the same review batch `v20_diorama`)

- **25 land models in** (every village style, the landmarks, the rules' buildings, the bridge, the ship
  of the line and the frigate), with a second variant of each still building on Ludo; the game uses every
  variant in the folder (a land picks one by its name), and the batch's *Take the rejected out of the
  game* removes the ones you reject. The lowland village failed twice on Ludo ("try with different
  inputs") and the alpine chalet's second variant once: their pictures were simplified (two cottages; a
  plain chalet) and rolled again.
- **Seven more figures:** cheering, reloading, running, fallen, the gunner firing and ramming, the
  mounted general.
- **Ten ground textures** (seamless: a 2×2 tiling shows no seam), a second take of each beside it.
- **Nine sounds**, two takes each.
- **Slimmed for the repo:** every model's textures as JPEG (`glb_slim.py`), embedded on import instead of
  extracted beside the model: round one's figures went from 85 MB (with their PNG copies) to 12 MB for
  sixteen; the land's 25 pieces are 16 MB, the textures 1.4 MB.
- **Spent** 185 credits so far (6,734.6 to 6,549.6), the second variants still running. Ludo runs about
  two jobs at a time on this account and a building takes 9–25 minutes, so the run goes in order of what
  the land shows most (`--make ordered`: the textures, the villages, the ships, the bridges, the rules).

### Forward+

The project renders with Forward+ (the owner's call). **Probes are held to 60 fps** (`probe.gd`):
Forward+ on Metal runs at the display's rate (120 Hz on a ProMotion screen), and the probes count
frames, so `calls` and `v13` failed under Forward+ (and passed on Compatibility, and with the cap).

### Proof that it could all go 3D (`tools/spike/board3d.tscn`)

The real board, its whole UI unchanged (a projection hook in `map_to_screen`/`screen_to_map`), drawn
over the land: the chart, the land under the chart, tilted, and living (every land's garrison on its
ground). Probe `board3d`: straight down, every token is where the flat chart has it; tilted, a click on
every token comes back to its own land.

## v1.14 — 2 Oct 2026: a senior pass on the polish

No rule changes: new games still play **rules 20**, nothing in `engine/` changed, and every save
replays as it was played. The owner asked for a fresh pair of eyes, "as a senior game dev seeing it
for the first time", on polish rather than mechanics. Every screenshot probe was run and looked at,
and two read-only audits went through the client's input handling and its words.

### Fixed: the playtest bot's report on `cd3b208`

All four were the human seat called "You" (the play critic's report, confirmed by the playtester).

- **B-009:** the land tooltip's region line read "You holds it all" / "You holds 5 of 6". Now "You
  hold it all"; a rival still "holds".
- **B-010:** the defeat notice read "YOU HAS BEEN DEFEATED". Now "You have been defeated"
  (`GameScreen.defeat_title`; two people: "Dad and Mum have been defeated"). The fallen card that
  follows reads "YOU HAVE FALLEN".
- **B-011:** claiming read "You's pick" in the command bar and the top-left plate. Now "Your pick".
- **B-012:** the recap's lead change read "Captain Oren takes the lead from You." and "You takes the
  lead…". Now "…from you." and "You take the lead…" (`Recap.lead_said`).

The sweep for the same mistake found more, now fixed the same way (`Style.says/who/owns`): the battle
report ("You raises 3 fresh troops", "You's capital falls!", "Fortune owes You a favour", "Cards drawn
by You", "storm You's 6", "You is left standing", "You's new capital. They may move it…"), a melee
call ("You's call"), the roster's tooltip ("You raises"), and the dice-help and Fortune tooltips.

### The play critic's notes on the fate marks

- **The scramble's mark is a broken banner**, not crossed swords: the swords were the threat plate's
  symbol, so "⚔17 at Silvermarch" and a scramble lost on the road read as one thing.
- **Every fate mark is half as big again** (12.5 px against 8.3 at the fit zoom), on a solid disc, and
  the fell-back chevrons are brighter and thicker.
- **A fate mark keeps off the lands' names.** One that came in from below sat on the name plate
  ("…en Spar"); it now slides back along its arrow, or onto the rim of the land's token.
- **CUT OFF keeps clear of a fate mark.** The words sat above the token, exactly where an arrow ends,
  so last round's cross covered them. They're on a dark plate now, and move under the land's name
  when a mark is there.

### The board keeps its marks off each other

- **A region's bonus and its pips find a clear spot.** They were placed blind under the region's
  name: on the Known World, Eastshore's pips covered Steppe's name (it read "…e") and Crownlands' sat
  on Throne's crown; Midsea's "+4" hid behind Reef. Now they take the nearest spot to the name that
  covers no token, no land's name and no other bonus, on the region's own lands (or in the water off
  them, never on a neighbour's land, so they still read as the region's). Found once per zoom, so
  panning costs nothing.
- **The roster never squeezes a name to nothing.** On a map without cards the short "3 lands · +7"
  left the stars and the crown nothing for the name: "Da", and for the crowned Varek an empty line.

### Keys and dialogs

- **A dialog over the table takes the keys.** ⌘↩ sealed your sheet behind the pause menu; C, V and
  Enter worked through the menu, the rules, the cards and the advisor's plan. Esc still closes them.
- **Esc closes Settings** (in a game it opened the pause menu, hidden behind them), **the advisor's
  plan** (keeping your own; it put the pause menu over the plan), and **the dice help** (it skipped
  every battle left).
- **⌘↩ / Ctrl+Enter does what the dial does.** In the reinforcement phase it sealed a sheet with no
  orders at all, without asking; now it moves on to the orders, as the dial does. It seals the
  regroup's marches too, which it ignored.
- **C twice no longer stacks two hands of cards.**
- **Space or Enter goes on from the round's report**, as it did through the battles, but not in its
  first 0.9 s, so a Space still being pressed through the battles doesn't skip it unread.
- **A call's letter is a bare key:** macOS's fullscreen shortcut (⌃⌘F) during a call sounded the
  retreat. The films and the intro let F11 through.
- **Clicking an enemy land that doesn't border your selected one says so** ("Vale does not border
  Moor: pick one of our lands beside it."), as a drag already did.
- **Claiming in hotseat:** a quick second click right after a claim could claim a land for the next
  person. It waits for their turn to be announced now.
- **How to Play's "Play the Tutorial"** marks the tutorial seen, as the title's button does.
- **The dice help stays on top** of a melee's fronts (in a five-way scramble, Varek's name and number
  were drawn over it).

### Words

- Counts of one: "1 of those holds the garrison", "1 fresh troop waits", "1 recruit still unplaced",
  "With the 1 reserve thrown in", "1 land · +3", "against 1 defender", "share out the card", "Spend a
  favour (your only one)".
- **The tutorial's battle rule** said "plus its armies… ties go to the attacker". The tutorial plays
  the firing line, so it now says the men in the firing line (at most five), and an even volley is
  fired again (the old words stay for a game without it).
- How to Play: the fate marks (a broken banner), "Hover any other enemy land to see its ceiling
  too" (it read "to see its."), and Fortune weighs "every fight you are in" (it said assaults, then
  every fight). README: six maps, not three; T calls on Fortune; the keys above.

`tests/test_v114.gd` checks B-009 to B-012 on a live session (the tooltip's region line with You
holding all of a region, then most of it, and a rival's), and the lines the sweep found. Probe `v114`
checks, on all six maps at 1440×900, that no region's bonus covers a land's name or (but on the Ring's
packed Crown, at most a third) a token; the three fate marks and their size; CUT OFF clear of a cross
at its walls; no fate mark on a name; the roster's names on the Isthmus; and the keys, pressed for
real: ⌘↩ and C behind the pause menu, C twice, Esc on the cards, the settings and the plan, ⌘↩ in the
reinforcement phase, and Space on the round's report, at once and a moment later.

**Tooling:** `scripts/test.sh` fails on a `SCRIPT ERROR` now. The runner kept counting when a test
file failed to compile or died halfway, and printed `failed=0` over it (this version's first test
preloaded `game_screen.gd`, which names an autoload: `check.sh` passed it, the full runner didn't).

For the owner, not done here (they add behaviour): the critic's ideas that a cut-off land lose a man a
round, and that a click on an enemy ceiling pin its threat line.

## v1.13.2 — 29 Sep 2026: the play critic's trims to reading the map

No rule changes (rules 20). The playtest bot's play critic reviewed v1.13's map
(`playtest/reviews/2026-09-28-0b2fe07-v113-reading-the-map.md`). Its verdict: "keep, and trim
it". The words are right, but by round 2 there's too much on the map at once. Its four UI notes:

- **Enemy ceilings (`≤N`) only where you could march.** They sat on every enemy land (the critic
  counted about 20 numbers on the ring). Now an enemy land shows its ceiling when it borders one of
  yours, or while you hover it. On probe `v113`'s map that's one badge (Vanewick) out of five enemy
  lands that could show one. The settings toggle now reads "Show enemy ceilings (≤) at your borders".
- **"N ways in" names its region.** The line lists the region's entrances, so every land in the
  region said the same thing, as if it were about the land. Now it reads "2 ways into Great Vane:
  Morrowfen → Vane Strand, …", and an entrance at the hovered land says "(here)".
- **The tooltip keeps off the middle of the map.** It sits beside its land on the outer side (a land
  left of centre gets it on the left). With no room there, it goes above or below the land, reaching
  toward the edge. Only after that does it take the inner side, and it never covers the land. Past
  400 px its words wrap, so the box stays narrow. The code moved out of `game_screen.gd` into
  `LandTip.show()` and `LandTip.place()`.
- **Each fate has its own mark.** "You can tell it failed, but not how." Thrown back is still a red
  cross. Fell back is a pale double chevron pointing the way the survivors went. Beaten in a scramble
  (or the fight for the spoils) is crossed swords. A column beaten in a border clash still stops
  halfway, under a cross.

`tests/test_v113.gd` places the tooltip for 799 land positions on a 1440×900 screen. It never
comes over its land or leaves the screen, and it never takes the inner side while the outer side,
above or below, has room. Probe `v113` checks the three marks on one map (`02b_three_fates`), that
the ceilings sit exactly on the enemy lands bordering yours (plus the one you hover), and that the
tooltip keeps clear of Vanefell and off the middle.

The critic's three bigger ideas add behaviour, so they wait for the owner: a "likely" threat read
from what a rival actually did, a walk-in preview when you seal, and opening the map on the round's
biggest cross.

### Voices: every line in the chosen voices (batch `vs_lines`)

The owner's picks from the auditions were Oren A, Varek B, Imre C and Hask's own voice. Quill and
Ysolde get both their own voice and the recast they kept (Quill E, Ysolde F), to compare line by line.
`tools/voicestudio/vs_lines.py` speaks all 41 lines per commander (the Fortune lines included) at
3 takes each. It also speaks every v1.11 lab iteration (pauses, falls, emphasis) in the new voices,
except `[pause]` and `<break>`, which get read aloud. That's 1,328 takes, free, about 5 hours on
this Mac.
- **Quill's "tsk"** (the owner's note on the first pass) is a short burst before the first word,
  16–21 dB under the line. It's cut, along with lip smacks after the last word. A burst at the
  voice's own pitch is a word ("Hm.") and stays.
- **The first pass's notes** steer those lines in every voice ("Deerly", "...ME...", "NOT").
- **Checks before anyone listens:** a take off its voice's pitch, swinging wildly, or too long or
  short for its words is rolled again.

## v1.13.1 — 28 Sep 2026: the bot's report on v1.13, and free voices on the Mac

No rule changes (rules 20).

### Fixed: the playtest bot's report on `0b2fe07`

- **B-005:** a human seat named "You" read "You's column" and "while You was away". There's now
  `Style.owns()` ("Varek's", but "your"/"Your") and `Style.who()` ("you" mid-sentence). The recap,
  the columns' fates and the land tooltip use them: "Grand Marshal Varek took your capital", "You
  have been eliminated", "Your 7 took it".
- **B-006:** while one of your battles waited for a call, the round banner read a round behind. It
  assumed the world had already moved on. It now shows the round being fought (the world before the
  battles).
- **B-007:** Esc while the camera swooped down to a battle opened the battlefield anyway. Nothing
  took the key: the report ignores keys while it waits, and the battlefield wasn't up yet. It now
  does what Esc on the battlefield does: the battles are skipped and the report goes on.
- **B-008:** one commander's columns bound for one land fight as one (the engine merges them), but the
  tooltip told each origin separately: "You's 7 took it. You's 3 took it." Now it's one sentence:
  "Your 10 (from Silvermarch and The Throne) took it." (`LastRound.merged`)

`tests/test_v113.gd` checks B-005 and B-008. Probe `v113` checks B-005 on the recap, and B-006 and
B-007 with a real Esc key during a real pause (the banner says "Round 2" while round 2's battle waits).

### VoiceStudio: voices made on this Mac, free

The owner found VoiceStudio (OmniVoice, local). `tools/voicestudio/` drives it; `docs/ASSETS.md`
covers the tools.

- **Clones of our own voices** (batch `vs_voices`): "genuinely much higher quality both in performance
  and in the audio itself", and three takes per line is "gold". Their endings fall more reliably, and
  they hold each voice's pitch (`docs/PROMPTING.md`).
- **New voices designed from traits** (`vs_designs`, then `vs_casting` for round 2): Varek B and Imre
  C were keepers. Russian came out American, `whisper` really whispers, and one identity per commander
  was junk.
- **Casting round 2** rolls 5 seeds per trait mix and throws out junk before anyone listens: a pitch
  outside the gender's range or swinging past 14 semitones, or Whisper not hearing the words. It
  found that pitch spread doesn't predict "flat" (the owner's flat voices measured the same as their
  favourites), so ears still choose the performance.
- Nothing is installed in the game until the owner accepts it.

## v1.13 — 28 Sep 2026: the map says what the engine knows, and the big moments land

No rule changes: new games still play **rules 20**, nothing in `engine/` changed, and every save
replays as it was played.

The owner asked Grok to review the game and how it's built. Its verdict: the kernel is sound and
tested, the client is the soft part ("a three-way fight can be correct in the engine and wrong on the
table"), and the next good version is "the one where the table never disagrees with the kernel", with
moments "played harder, not new toys". No new systems (AI diplomacy is parked as a nice-to-have).
Two read-only audits of the code set the list: what the planning screen leaves out that the engine
already knows, and which moments the game detects but plays thin.

### Last round's columns carry their fate

The planning map drew last round's marches as faint arrows, all alike: one thrown back from the walls
looked like one that took its land, and a column beaten in a border clash was simply gone. Now
(`game/core/last_round.gd`, peeled out of `session._absorb`):

- a **red cross** where a column was thrown back, fell back, or lost the scramble;
- a column beaten in a **border clash stops halfway**, where the columns met, with a cross there
  (and a surge beaten by another surge, the same on its leg);
- a land's **tooltip** says it: "Varek's 7 were thrown back by Dad." / "Dad's 5 were beaten by
  Varek; 2 fell back to Ridge." / "…never got there: Hask's column met them on the border."

The engine marches all of a commander's columns bound for one land as one (their first origin names
it), and a clash names side A's origin and target while B's target is one of A's origins. The first
matching took those literally and left 15% of failed columns unexplained. Matching them the engine's
way, whole AI wars on three maps (`tests/test_v113.gd`, 4 commanders, rules 20):

| map | took | thrown back | fell back | outfought | died in a clash | unexplained |
|---|---|---|---|---|---|---|
| Thousand Isles | 48 | 6 | 3 | 4 | 8 | **0** |
| Known World | 30 | 2 | 1 | 1 | 4 | **0** |
| The Ring | 30 | 3 | 4 | 4 | 2 | **0** |

Every fate agrees with the world after the round, and every border clash is matched to the column
that died in it.

### What could land on you, the road home, who holds the regions

From `game/core/board_facts.gd` (pure functions of a world; the counsel's threat estimate moved there
so the map and the advisor agree), on the world as it will stand when you seal:

- **A sword plate** on a land of yours that could be outnumbered next round (the most one enemy
  could bring: every man they can march from their bordering lands plus the most they could place
  there, shown at about 1.5× your men and 3 more). **Your capital rings crimson** as soon as it
  could be outnumbered at all. It updates as you place and order.
- **An amber dashed ring** on a land that holds the road home for others (supply maps). Sealing an
  order that leaves one with a single man says so: "…It holds the road home for Vane Tor: lose it
  and that land is cut off."
- **Region pips** beside each bonus: one per land in its holder's colour, and a pulsing ring on the
  last land someone needs. Drawn over the tokens (under them a crown hid three of Great Vane's seven).
- **The tooltip** (`game/ui/land_tip.gd`, peeled out of `game_screen.gd`) adds who holds the region
  ("Varek holds 5 of 7") and, for three ways in or fewer, where they are: Great Vane's two, Morrow
  Fen → Vane Strand and Reach Rock → Vanewick.
- **The roster** shows each commander's recruits for next round (+N).

### Numbers that disagreed with the engine

- The recruits' breakdown (the orders drawer) left out the capital's treasury and the levée, and
  counted cut-off lands. Its parts now add up to the total; `tests/test_v113.gd` checks every round
  of a live war.
- Clicking a cut-off land in the reinforcement phase said "can take at most 0 (1 + your -1
  neighboring lands)". It now says the land is cut off.
- The recap skipped melees held, scrambles won, fall-backs and capitals taken, and named a border
  clash "at" one end of the road. It tells them all now, and names the road.

### The moments, played harder

From the audit: capitals and eliminations were staged in full; lead changes, upsets, the last man
standing and the end-of-war music had lines and sounds that were barely used.
(`game/ui/moments.gd` finds them.)

- **Against all odds.** A battle won with under a 30% chance (the advisor's own upset line), whoever
  fought, now gets a gold shout, a fanfare, and "Decided, against 8% odds." under the bar. Before,
  only a human beating an AI one on one got the advisor's line. The report's cards say "Against the
  odds!" too.
- **The last man.** A side down to one man against three or more: "ONE MAN LEFT" and a drum roll
  (`drumroll`, unused until now); winning with him: "THE LAST MAN STANDING!". The advisor's
  close-call lines no longer sit behind the 60% gate.
- **The lead.** A new sole leader on points opens the recap ("Dad takes the lead from Grand Marshal
  Varek."), with the flag snap (`banner`, unused until now); the roster's crown pops across as it
  changes hands; the advisor's `leader` / `behind` lines play at that moment. A capital won back by
  the commander who lost it is told too.
- **The endgame carries through.** The last rounds' music used to drop back to the regroup theme,
  the battle theme and the plan theme between planning phases. The regroup and the recap keep the
  hot mood, and the battles play the endgame's (`Audio.heat`). The ending's music now starts with the
  tally, after the film, instead of ducked under it; when an AI wins, the advisor's defeat line
  follows theirs (it never played).
- **A capital's fall on film:** the commander's line plays after the film (the film's line used to
  cut it off, its bubble hidden). The court fleeing raises its flag (a sound; it was silent). The
  capital-choosing line is voiced (it never was).

Not done here, and the owner's call: 16 Fortune voice takes accepted in `review/v18b_voices` on
27 Sep were never installed (the review table's *Install accepted*), and 5 rejected ones wait for
*Redo rejected*. Until then every Fortune line is a subtitle.

### Working

- **`scripts/check.sh`**, the short check before a commit (~10 s): compile, the tool tests, the
  newest `test_vNN.gd` and any test file changed (plus the view, properties and match tests when
  `engine/` or `session.gd` changed), each time-boxed, and failing on `SCRIPT ERROR`: `test_one`
  prints `failed=0` over a runtime error. It is the git pre-commit hook
  (`scripts/githooks/pre-commit`, set up with `./scripts/check.sh --install`).
- **`scripts/probes.sh`** runs every probe (or the ones named) and fails on any `FAIL`, `SCRIPT
  ERROR` or hang. The baseline before this version: 18 of 18. The bot is asked to run it (PLAYTEST.md).
- **The review table is one double-click away:** `Review Table.command` in the repo folder (or
  `./scripts/review.sh`) starts it and opens it in the browser, or just opens it if it's running.
- **`tools/test_one.gd` fences the save slot** as `tests/runner.gd` does. It didn't: a test that
  plays a session, run through it, wrote the game's own `user://savegame.json` and cleared it at game
  over.
- **Probe `v112` checks where the armies stand** (no two sharing a side, each ring over its own army),
  in a three-way and now a five-way scramble on the World, not just how many there are.
- **Probe `v19` waits for the film's fade** instead of 40 frames: at 114 fps, 40 frames is 0.35 s,
  shorter than the 0.4 s fade, so it failed whenever the machine ran fast.
- **CLAUDE.md**: one writer (the bot writes only `playtest/`), a version is a session, peel don't
  rewrite, probes assert facts, no new systems until a play session asks.

Tests: 648 passed (`tests/test_v113.gd`: 29). Every probe passes (`probes.sh`: 19 of 19; `v113`:
28 facts). The arena fingerprints are unchanged (`known24` → `f782eba38886`, `world30` →
`d9f01fe55802`): nothing that decides a battle moved. v1.13 was built in a `git worktree` beside the
owner's checkout, so the Godot they were playing v1.12 in never reloaded half-done scripts.

## v1.12 — 28 Sep 2026: the fled court, a fairer Thousand Isles, and a war you can hear

New games play **rules 20**. v1.11 saves (rules 19) and older replay exactly as they were
played, on the map as it was.

### Three commanders on one empty land

The owner: "three players all trying to invade an undefended piece of land … adding a 1v1v1v1
combat option or some other solution." The rules already had that: several arrivals on an empty
land fight one scramble, every army duelling every other at once. What broke was the picture.
The battlefield stood the armies by `i % 2`, so the first and third stood on the same side and
looked allied, and the third army's ring stood beside the lead's. Now each army has its own
ground: the lead on the left, the next on the right, and any others in a row at the back, in the
middle. The back row turns to face whoever it fires at, and each ring stands over its own army.
Probe `v112` shows it.

### A fallen capital (rules 20)

The owner: "an enemy losing their capital shouldn't get that many fresh troops automatically upon
simply choosing their new capital — maybe 1 or 2 while automatically maxing out the garrison."
Measured first (`tools/study/capitals.gd`, 24 AI wars on the Isles, 86 capitals fell). Nothing
gave the loser troops. The AI put 1.2 recruits on average on its new capital the round after,
and never moved it. But the new capital was picked by `3·friends − 2·foes + troops`, so the court
always fled to the biggest stack, and "NEW CAPITAL" flashed over a land that already looked like
an army. Now:

- **The court flees deep, not to the biggest stack.** Friends and foes decide; troops only break a
  tie.
- **It arrives with its guard.** One fresh troop, and the garrison dug in to the full at once. The
  events for both (`courtGuard`, and an Entrenched with `added`) keep the counts and the report
  true. The report says: "the court's guard arrives (+1) and 4 dig in behind the walls".

Arena, the same seeds, 4 commanders with Standard rules, rules 19 → 20:

| | wins general / veteran / hask / recruit | lead changes | won from behind | within 3 at the end | capitals fell |
|---|---|---|---|---|---|
| Known World, 40 wars | 12/11/10/7 → **10/10/10/10** | 1.4 → **1.8** | 30% → **35%** | 8 → **12** | 3.5 → 3.4 |
| Thousand Isles, 40 wars | 12/9/12/7 → 14/7/10/9 | 2.0 → **2.5** | 22% → **27%** | 12 → **15** | 4.6 → 3.5 |

### The Thousand Isles: Great Vane pays 3 (rules 20)

The owner: "whoever gains control of the west continent wins pretty easily. maybe add a third
crossing point from either the northern continent or the eastern one." Great Vane is 7 lands with
a fortress and two gates to guard, and it paid 4. Measured (`tools/study/isles.gd`, 60 wars each
on the same seeds, 4 AI commanders): a commander who held Vane for 3+ rounds won 63% of those
wars (25% would be even).

| variant | Vane's holder wins | wars ended by conquest |
|---|---|---|
| as drawn | 63% | 11 / 60 |
| + a crossing Vaneholt ⇄ Kestrel Port (the nearest strait, 140 px) | 73% | 24 / 60 |
| + the crossing, the fortress moved inland | 71% | 24 / 60 |
| **Great Vane pays 3** | **40%** | 11 / 60 |
| + the crossing, fortress moved, pays 3 | 73% | 26 / 60 |

The crossing made Vane a launch pad into the Kestrel Isles: more wins for its holder, and twice the
conquests. The bonus was the lever. Thale, the eastern continent, lies across the whole map. So
Great Vane now pays 3, and stays a two-gate continent.

**Map amendments** carry the change. A map's `amendments` list (`{since, lanes, regionBonus, why}`)
is applied whenever `map.rules` is set (a setter on `MapDef.rules`), so a rules 19 save replays with
Vane paying 4. A lane added by an amendment is drawn only under the rules that added it.
`tools/study/lane.gd` finds the closest coast points for a new lane and can paint it on a preview.

### Border clashes: the beaten column's arrow goes

The owner: "at the very least we need to remove the arrows of forces that get destroyed after a
border clash." Reproduced (`v112`, both battle settings). With **Battles: mine**, a clash between
two AI commanders is a quick card, and the loser's arrow went only when that card's dice landed.
Skip past the card first (Space, or the fast pace) and the arrow stayed for the rest of the report.
Now every clash already told is settled whenever a beat shows, whichever path it came by.

### The war around you

The owner: "end game music escalation is sweet, let's see what other little things like that we
can throw in to make the game feel more alive."

- **The war beyond the tent.** While you plan and regroup, now and then a far cannon, volley, drum,
  bugle or cheer, on the ambience slider. Every 20–45 s normally; every 9–20 s and louder when your
  capital is under the guns or the war is near its end (the same test as the besieged and endgame
  music).
- **Smoke over the fighting.** Every land that changed hands in the last battles smoulders through
  the regroup and reinforcement phases, a column of smoke drifting off in the wind.
- **The day wears on.** The map's light runs from a cool morning in the first rounds, through noon
  and a golden afternoon, to a red dusk in the last round (in a conquest game, by the leader's
  progress toward the lands that end it). It falls full on the sea and lightly on the land, so every
  commander's colour still reads true.

### Fixes

- **B-004** (the playtest bot's first automatic report): the lessons test only passed on a machine
  with review batches that had "pause" notes. The bot's clean clone has none, and the test's own
  batch was skipped for its `_` name. `lessons()` now takes the batches to mine, and the test mines
  only its own. Checked in a clean clone.
- An eliminated commander's capital stayed in the report's world (the engine clears it without an
  event). The report now clears it on elimination. Display only; `tests/test_v112.gd` checks that
  capitals match.

### Working with the bot

- `scripts/sync_main.sh` fast-forwards local main from GitHub (over SSH when https has no
  credentials in the terminal). It never merges and never touches uncommitted work. The project hooks
  (`.claude/settings.json`) run it at the start of every session and before every prompt, and it
  speaks only when something came in, naming new `playtest/` files first.

## v1.11 — 27 Sep 2026: the review table learns

No rule changes: games still play **rules 19**, and every save replays as before. This version is
about how the game gets made, plus two fixes that came from it.

### Notes that reach the next take

The owner: "what are we doing to improve generation prompting over time?" Until now the honest
answer was nothing systematic. A redo re-rolled the same text and ignored the note, and v1.8's
redos were right as often as they were thanks to a fresh roll plus the owner's own word edits.
Now:

- **A redo reads the note** (`tools/ludo/notes.py`).
  - **A voice line** keeps its words, which are the subtitle. The note becomes direction in what
    the voice is asked to say (the manifest's `speak`, shown in the table as *spoken as*).
  - **A picture, animation or film** gets its prompt rewritten, unless the owner edited the prompt
    themselves.
  - Claude writes both (`claude -p`, one call per redo, no tools) when the `claude` command is
    installed. A rewrite that changes a line's words is refused, and the plain rules apply instead.
- **Three takes per voice redo** (`ludo.py --takes N`, about 1 credit each), with the rejected take
  kept beside them. In the table, `←`/`→` or `1`–`9` move between takes, `A` keeps the one you're
  on (recorded as the item's `pick`; install, "In game" and reconcile use it), and `0` plays what
  the game has now.
- **Note chips.** The note box offers the notes written most often, in fixed wording, so they sort
  into themes.
- **Lessons** (`W`, `review.py lessons`) sums up every batch: first takes kept by kind and by voice,
  and what the notes ask for. From 10 batches: voices keep 68% of first takes (Quill 40%, Varek
  50%, the advisor 87%), pictures 79%, films 78%. The notes ask most for more feeling (18), more
  pause between sentences (13) and a falling end (12).
- **`docs/PROMPTING.md`**, the playbook: the loop, the voice rules, the cast, rules for pictures and
  film drawn from the notes, costs, and the lessons block. The redo hands its sections to Claude.

### The speech lab

The cloned-voice endpoint takes only text and a sample, so the text is the only lever. What does
it respond to? A measured test: 228 clips of four voices (228 credits; `tools/ludo/lab_speech.py`,
batch `v111_lab`):

- **Pause:** only an ellipsis works, `A... B.`: +0.10 s between sentences, longer in 75% of pairs.
  Dashes and blank lines do nothing. `<break>` tags and `[pause]` are **read aloud**.
- **A falling end can't be written.** The endings `.`, `...` and `!` differ by less than a third of
  what two takes of the same text do, and `!` and `...` raise the whole line.
- **Stars and CAPITALS** barely change a stressed word.
- **Cloning from an emotional take** made endings rise.

So a voice redo now **measures its takes** (`tools/ludo/voice_measure.py`, stdlib, about 0.3 s a
clip). When the note asked for a falling end, more pause or a lower voice, the best-measured take
becomes take 1, and each take's chip in the table says what was measured ("falls 3.1 st, pause
0.49 s"). The rules are in `docs/PROMPTING.md`, which is also what Claude reads when it writes a
redo's direction.

### Fixes found on the way

- **The redone volley sheets had lost their shot marks.** When the owner redid the standing and
  kneeling volleys, the new moves began already aiming. The mark finder wanted a shouldered start,
  found nothing (`marks {}` in the run log), and the install went ahead without them, so the flash
  fell back to default timing. The finder now looks for the aim hold wherever it starts: the shot is
  the last frame before the recoil (frame 7 standing, 11 kneeling). A sheet with no marks now says
  "NO SHOT/FALL MARKS" in its review check, and `v19_content.py --remark` re-reads them without
  touching the verdict. `tests/test_v111.gd` checks every firing sheet's marks, and the `v111`
  probe shows the smoke leaving the muzzle.
- **Speech bubbles showed `*stars*`.** Fifteen lines mark a stressed word for the voice, and the
  bubble printed the stars. `Lines.text()` now strips them (`Lines.subtitle`).
- **A redone film came back twice the size.** The pipeline encoded Theora at q7, while v1.10's
  re-encode used q5. The pipeline now uses q5, and the eliminated film went from 7.7 to 4.6 MB.

### Storage, and the playtest bot

- **No Git LFS, for now** (`docs/ASSETS.md`, "Storage"). The packed history is 338 MB. The game as
  it stands is 267 MB, and old versions of assets add only about 70 MB. LFS would make a fresh
  clone download both. It would also meter the bot's clones (10 GiB a month free, at 30–90 pushes
  a month), and serve pointer files once over quota. In a test clone, adding the LFS rules made
  85 unchanged files show as modified. Plain git keeps every clone complete. `scripts/repo_size.sh`
  watches the size; the switch comes when the history nears ~1 GB, with the owner.
- **`PLAYTEST.md`** is the testers' brief: getting and running the whole game, what is by design,
  and per version what changed and what to poke at. CLAUDE.md's feature checklist gained step 7
  (update it after meaningful gameplay changes, or add a `playtest:` line to the commit).
- **`arena.gd` prints a `fingerprint`**: a hash of every war's winner, length and final scores.
  It should match on any machine, since saves are shared between players. The Mac's values are in
  PLAYTEST.md.
- The tracked `__pycache__` files are gone (and ignored).

## v1.10 — 27 Sep 2026: Fortune in every fight, the second wave, and nobody cut off

New games play **rules 19**. v1.9 saves (rules 18) and older replay exactly as they were
played.

### Fortune, fixed where it didn't fire

The owner: "fortune doesn't seem to fire off correctly." Three things were wrong.

- **Auto-roll declined every offer.** With Auto-roll on, or Settings → "Roll the dice
  yourself" off, the battlefield answered every call by the standing order, which never
  spends a favour. So a Fortune offer passed by without being shown. Now an offer always
  stops and waits for you, even on auto-roll.
- **Only one-on-one assaults counted.** Clashes, melees and the scramble for the spoils
  never fed the ledger. In a five-handed war those are a large share of the dice a
  commander throws, so the end-of-war Luck column could say "cursed" while no favour came.
  Now every fight counts (rules 19):
  - Clashes and fights for the spoils are fought to the end, so each is its outcome less
    its odds.
  - A melee books each exchange's swing on the whole attack (the attackers together, shared
    by their numbers; the defender the opposite).
  - A scramble books each army's outcome less its chance of being the last standing
    (`Combat.scramble_odds`, simulated from a fixed seed, so the same fight always quotes
    the same odds).
  - The Luck column now weighs the same fights.
- **No Fortune in melees.** Now anyone in a melee can call on her after a bad exchange: the
  defender (beset from two sides is exactly when you want it) or the commander of any front.
  That exchange is thrown again for everyone in it, once a battle for each commander. The
  AI calls it by the same doctrine, and a watching human is asked. Clashes and scrambles
  still have no calls; their stars show dimmed, with "no calls in a free-for-all".

Arena, the same 30–40 wars (favours earned per commander per war):

| | rules 18 | rules 19 |
|---|---|---|
| Known World, 4 commanders | 1.55 | 1.79 |
| Wide World, 5 commanders | 1.83 | 2.11 |
| battles a favour was spent in, won by the spender | 48–49% | 47–48% |

The hard commander still leads both. The bar stays at half a battle.

### Melees and scrambles look like every other battle

- **The scramble for the spoils** draws an odds bar split into every army's chance of
  being the last standing, in its colours (it had none).
- **Fortune's stars** show in melees and scrambles.
- **The painted pieces** stand beside the table in melees and scrambles too, and the flag
  goes up (and the loser's piece topples) when they end.

### The second wave (rules 19)

A surge into a land you also attack directly can't fight alongside that assault: the surge
only marches once its own land has fallen. So it is a second wave.

- If the land held, the surge storms what's left (as before).
- If the first assault took it, the second wave now **marches in to hold it**, where it used
  to stay where it broke through.
- The surge's order card says which will happen.

### Dice, sound and voices

- **Even volleys are fired again as a throw of their own.** An exchange used to throw every
  volley at once, re-fired ties included, so a battle could show four or five pairs of dice
  with no explanation. Now three pairs are thrown, and any ties are re-fired in a second
  throw under "EVEN VOLLEYS ARE FIRED AGAIN".
- Every throw on any table plays the dice leaving the hand and settling (`dice_throw`,
  `dice_settle`, generated earlier but never wired in), besides each knock.
- **Charges are heard:** a hurrah when the foot press on, hooves (and sometimes a neigh)
  when the horse do.
- **Nobody is cut off.** A taunt or a callout used to be cut off by whatever the game did
  next. Now:
  - A line the game starts by itself waits for the one being spoken, and is dropped if it
    waited over five seconds.
  - A line that follows your own click or keypress may cut in, and Space or Enter skips a
    line.
  - A portrait's bubble shows when its line starts.
  - The battle report and auto-rolled battles hold a few seconds for a line to finish.

### The final chart

- It draws the same size in all three modes. The longer "Armies" title used to widen the
  panel off the screen, so switching modes resized the graph.
- Markers stay inside the chart, and the names at the lines' ends are stacked so they
  never overlap.

### The review table

- **In game.** After a successful Install run (not a dry run), every take that was
  accepted when the run began is marked **In game**, with its own tab, count and Finish
  tile. It stays so until a new take replaces its file.
- `review.py reconcile` (also run when the server starts) marks accepted takes whose
  installed copies already match: the 176 v1.8 lines installed earlier show as in game.

### Playtest bot findings (f5ee031), all fixed

- **B1:** the v13 probe closed the cards dialog after turning a set in had already freed it.
  Turning in closes it; `_close()` now ignores a second call, and the probe only closes a
  dialog still open.
- **B2:** the text CLI treated the end of stdin as a blank line and looped forever. Now a
  run of empty reads is the end of input: it prints "(end of input)" and quits without
  playing on.
- **B3:** the `ui` probe's fast-forward stalled in the regroup phase and screenshotted
  round 2 as "game over". It now passes the regroup phase and checks that it reached the
  end.

### Tools

- `tools/test_one.gd` runs one test file.
- `tests/test_v110.gd` covers every fight's luck, melee Fortune for a watching defender, a
  watching attacker and the AI, the old rules untouched, the second wave, and five-handed
  wars replaying.
- The `v110` probe checks melees, scrambles, a defender's offer, and the chart in all three
  modes.

## v1.9 — 27 Sep 2026: Fortune comes back, the chest is divided, the table gets dressed

New games play **rules 18**. Saves from v1.8 (rules 17) replay exactly as they were played.

### Fortune comes back (rules 18)

The complaint: "Fortune doesn't seem to come back after the first time each player uses it."
It was right, for two reasons.

- **The ledger only ever ran one way for attackers.** v1.8 weighed a battle's outcome against
  the odds it began with, but skipped every battle the attacker fell back from. The fights
  that went badly (the ones you retreat from) were never booked, while every fight that
  went well was booked as luck. Using Fortune made it worse: the rethrow that saved a battle
  was then counted as the dice being kind.
- **The bar was too high.** A favour cost three-quarters of a battle's bad luck, with a
  lucky streak remembered down to −1.5 battles. In the arena a commander earned about
  **0.6 favours in a whole war**, so most never saw one again.

The fix:

- **Luck is measured exchange by exchange.** Every invasion now carries `luck`: the sum,
  over the exchanges that stood, of how much each one moved the attacker's chances
  (`capture_rate` after it, less before). Reserves and falling back are choices, not luck,
  and don't count. An exchange Fortune threw away never happened, so it doesn't count
  either. A battle pressed to the end comes to exactly its outcome less its odds (checked in
  `tests/test_v19.gd`), and across many battles the swing averages to zero.
- **The bar is half a battle** (`Fortune.BATTLE_18 = 50`), and a lucky streak is held against
  you only a little (`FLOOR_18 = −20`).

Arena, 4 commanders, lands claimed in turn, levée on:

| | v1.8 ledger | v1.9 ledger |
|---|---|---|
| Known World (40 wars): favours earned per commander per war | 0.63 | **1.55** |
| Wide World (30 wars, 5 commanders) | 0.68 | **1.83** |
| battles a favour was spent in, won by the spender | 45–47% | 48–49% |
| hard commander's wins, Known World | 9 of 40 | 11 of 40 |

Settings tried on the same seeds (Known World, per commander per war): 60/−60 → 1.01,
50/−50 → 1.29, 60/0 → 1.48, 45/−20 → 1.70, 40/−40 → 1.70, 50/0 → 1.84. We chose
50/−20: a favour or two back per war, not a rethrow every battle.

**Seeing it.**

- **On the roster**, every commander's favours show as gold stars beside their name, and
  the next empty star fills with gold from the bottom as the dice owe them. Hover it for the
  numbers.
- **In a battle**, each side's stars sit under its dice.
  - They glow when that commander can call on Fortune right now.
  - They dim to "called on Fortune" once used this battle.
  - An AI holding one reads "may call on Fortune".
- **The Fortune button** wears the star.
- **Calling on her** plays her own chime, and a favour banked plays a softer one.

### A war chest divided (rules 18)

When several commanders take a fallen commander's last lands in the same round (they all
fell at once), the chest no longer goes to whoever happened to be last in the queue.

- Each taker throws a die, and the cards are shared out **in proportion to the throws**. The
  highest thrower takes what's left over, and the cards are drawn by lot.
- A lone taker still gets it all.
- The report throws the dice on the map, in each victor's colour, then flies each share
  across.
- Tests: every card handed out, the higher throw never getting fewer cards, conservation,
  the report agreeing, and replays.

### The table

- **Card troops on the map fade.** The gold "+1" star on a land a card is paying for now
  pops in, pulses and fades after about four seconds. It only ever meant "the troops
  appeared here".
- **The dice tray is dressed** in generated seamless baize, mahogany and brass. The
  rails have a rounded top and a brass inlay, the corner posts have finials, and the lamp
  pools light on the cloth. Each texture's own grain becomes a normal map at run time.
- **Score plates.** Each duel's totals now sit on a brass plate hung on the front rail
  ("25 vs 30", the winner's number in their colour, an even volley reads "even"). They
  replace the "2×5+5=15" labels that sat on top of the dice. Hover a plate for the working.
- **Painted pieces on the table.** A hand-painted tin miniature stands beside the tray for
  each side, on a plinth in its colour (generated 3D models, `assets/models`). It's the Risk
  piece the army is worth (a cannon for ten, a horse for five, a man), and it changes as the
  men fall. When the battle ends, the winner's piece becomes the colour-bearer and the
  loser's topples.
- The roll seal's label shrinks to fit ("PRESS ON", "LET IT STAND" no longer spill off it).
- **Capitals on the final chart.** Every capital taken is marked on the lands chart: a
  crown on the line of the commander who lost it, ringed in the captor's colour.

### The battlefield

- **Moves keyframed through our own poses.** The volley, the volley from the knee, the
  charge, the cheer, the reload, the cannon firing and the cavalry charge were made with
  Ludo's keyframe animation. It starts from our stand pose, passes through our exact aim
  pose, and ends back at the stand, so the figures stay on-model.
  - The raise is hurried, so the shot lands with the dice.
  - The lowering plays at its own pace.
- **The Guard.** An army of fifteen or more (a Brigade's dice) fields grenadiers in
  bearskins and cuirassiers in helmets and breastplates. They idle, march, volley and charge
  in their own dress: Ludo re-skinned our own sheets, so the motion is the same. The dress is
  used only when the whole set is on disk, so nobody swaps hats mid-volley.
- **A real fall.** A man hit falls backward and lies flat (keyframed to a generated
  "fallen" pose). Before, the standing figure was toppled in code.
- **Painted smoke, blasts and dust**, untinted and separate from the figures: musket smoke
  from the muzzle, a cannon's blast, dust kicked up where a man falls, a gun blown apart.
- **A capital burns.** Take a capital and the city burns behind its fallen defenders, and on
  the map behind its token.
- The Hydra **talk loops** (35 frames, real mouth shapes, a blink) replace the old
  mouth-flaps for the advisor and all six commanders, each at its own frame rate.
- Fortune's stars sit under each commander's dice in battle, and the order card says who
  holds favours before you attack.

### Films

- **Living paintings.** The title, victory and defeat screens are generated films that
  loop seamlessly over their paintings, with their own room tone
  (`game/ui/living_painting.gd`).
- **Cutscenes** at a war's big moments (`game/ui/cutscene.gd`):
  - the war beginning;
  - a capital taken or lost;
  - a rival wiped out;
  - victory and defeat.

  Each plays once a war, the battle report waits for it, and any key skips. They carry
  music and effects but no speech: the advisor speaks over them in his own voice.
- Settings → **Films** picks cutscenes and living paintings, living paintings only, or
  stills.
- **Music follows the war.** When a rival's army at least as big as your capital's
  garrison sits next door, the planning music turns to *besieged*. In the last rounds, or
  when someone is near a conquest, it's *endgame*. The victory screen alternates its fanfare
  with a sung march, and defeat with a lament.

### Tools

- **The review table finishes the job.** Finish review (F) shows the counts and runs the
  batch's own actions from the page, with a live log: Install accepted, and Redo rejected
  (which asks first, since it spends credits). It plays video, loops it, and measures the loop
  seam. Details in `tools/review/README.md`.
- `ludo.py` gained keyframes, motion transfer, sheet edits, video (image, references,
  upscale), 3D models, audio remixes and Hydra. The v1.9 production run
  (`tools/ludo/v19_content.py`, seven review batches) cost **376.9 credits**, leaving
  7,338.5. The breakdown by group, and what worked and failed, is in
  `docs/LUDO_CAPABILITIES.md`.
- `CLAUDE.md` holds the working rules and gotchas; `docs/ASSETS.md` covers the asset
  pipeline and every format the code reads.
- The arena takes `levee=`, `fbar=` and `ffloor=`, and reports favours per commander.

## v1.8 — 27 Sep 2026: capitals, Fortune, and the war we balance around

### Capitals

Every commander keeps a seat of government, marked with a crown on its token.

- **Choosing it.** After a random deal you name yours at deployment: the advisor pencils
  one in (deep in your own lands) and "Make this our capital" on any land's card moves it.
  The others' choices stay sealed until deployment ends. When the lands are claimed in
  turn, your first claim is your capital.
- **What it does.** It pays the treasury, **+2 recruits a round** while you hold it. It is a
  fortress: its defenders fire a line of six and one more man may dig in (a fortified
  capital is no stronger than either: a pip is five men, so one is the whole effect). On
  supply maps the road home runs to your capital.
- **When it falls.** The captor plunders it: **half the fallen commander's cards** (rounded
  up, drawn by lot) and **3 fresh troops** raised in the city on the spot. The court flees at
  once to the fallen commander's strongest land, and in their next reinforcement phase
  they may move it anywhere they hold (the AI keeps the one it was given).
- **In the report** a capital's fall is its own beat, "X's capital falls!", with a tolling
  bell and cannon; then "The court flees to Y".
- Setup → **Capitals** turns it off. Saves from before v1.8 have none and replay untouched;
  a world without capitals serializes and hashes exactly as before.

Measured (arena, seed 3000, the AI planner valuing enemy capitals and guarding its own):

| | without | with capitals |
|---|---|---|
| Known World, hard commander's wins (180 wars) | 39% | 34% |
| Known World, wars won outright before the last round (of 180) | 32 | 25 |
| The Ring, hard commander's wins (40) | 30% | 35% |
| The Thousand Isles, hard commander's wins (30) | 27% | 33% |
| capitals falling per war (Ring / Isles / Marches) | — | 4.0 / 3.7 / 1.2 |

A little less blitz and a lot more drama: about four capitals change hands in a
four- or five-handed war.

### Fortune: bad luck banks a throw-again

The dice keep no memory, but Fortune keeps a ledger. Every assault a commander fights is
weighed against the odds quoted as it began (the same sum as the luck column), in hundredths
of a battle; each time the dice have cost you **three-quarters of a battle's worth**, she owes
you a favour, ✦. Everyone starts with one and holds at most three; the count is beside every
name in the roster (hover for how close the next one is).

**Spend it in a battle you are watching.** After an exchange that went badly for you — it
ended the battle, or cost you two more men than it cost them — the call plate offers
**✦ Fortune (T)**: that exchange never happened, the fallen stand again, and the dice fly
once more. Once a battle for each side, attacker *or* defender (defenders are asked only
when it applies). The plate says what the exchange cost you ("69% → 39%").

Rules that keep it from being bullshit:

- **Your favours are only ever spent by you.** Skip the battle, or let it auto-roll, and they
  stay in your pocket. (The sheet carries `fortune_auto` only for AI commanders.)
- **It can only undo a disaster of your own**, never target a good exchange of theirs.
- **The AI follows the same limits** and spends by doctrine: only when the exchange swung a
  battle worth having (a quarter or better) by a fifth of its chances.
- Everyone's ✦ is visible, and Fortune paying out is its own beat in the report.

Engine: the choice is a battle call (`F` spend, `n` let it stand) recorded on the sheet, so
a save replays it exactly; the defender's choices go on the defender's sheet. Arena (Known
World, 30 wars): about 1.5 favours earned and 3.5 spent a war; the side that spent one won
the battle 56–59% of the time — a real swing, not a guarantee.

### The rules, and the war we balance around

The setup screen's five rule rows became one **Rules** row: **Standard**, **Recruit**,
**Classic**, or **Custom**, with **Customize…** opening every rule with what it does written
beside it. The table's rules are saved with the game (`game/core/rules.gd`).

| | Standard (the full war) | Recruit (a first war) | Classic (Risk II) |
|---|---|---|---|
| lands | claimed in turn | dealt | dealt |
| capitals | yes | — | — |
| Fortune | yes | yes | — |
| levée en masse | yes | yes | — |
| battle odds | firing line | firing line | every man counts |
| surges | yes | — | yes |
| fortresses, passes, ports, supply | yes | — | — |
| regroup phase, cards | yes | yes | yes |

**Why Standard is Standard.** The arena learned to measure fun, not just who wins: lead
changes, wins from behind, how close the finish was, upsets. Known World, general v two
veterans, 60 wars each, one rule changed at a time:

| | Standard | lands dealt | no capitals | no Fortune | v1.7 rules | classic odds |
|---|---|---|---|---|---|---|
| wars won outright before the last round | **2** | 12 | 11 | 10 | 10 | 17 |
| lead changes a war | **1.6** | 1.4 | 1.2 | 1.1 | 0.9 | 1.1 |
| won from behind | **18%** | 10% | 6% | 5% | 6% | 11% |
| finishes within 3 points | **27%** | 20% | 13% | 19% | 12% | 15% |
| the hard commander's wins | 43% | 38% | 42% | 33% | 47% | 40% |

Capitals and Fortune each add drama; **claiming the lands in turn is the biggest lever of
all** — wars stop ending in early knockouts and turn into close fights that swing. On the
Thousand Isles it doubles the lead changes (1.5 → 3.3 a war) and wins from behind go from
16% to 43%, because a random deal on a supply map scattered everyone's lands.

**Levée en masse** (new): a recruit for every three lands you trail the leader by, up to four a
round. A gentle hand for whoever is losing. It is the most debatable rule in Standard, so the
evidence: the Wide World's outright conquests fall from 13 in 40 wars to 2, the Ring's
finishes within 3 points go from 5 of 28 to 10 of 29, and the hard commander's share is
unchanged everywhere (the Known World is a wash). Wars go the distance and finish close;
skill still wins.

### The Marches: a duel is a duel

Asked to make the duel last: it can't be done with the dials. Every variant ended 34–39 of
40 wars in conquest, usually by round six — starting with 6 or 9 lands instead of 3,
stronger neutrals, a bigger opening pool, needing 90% or 100% of the map (elimination: still
37 of 40, by round seven), and the levée at full strength. Two commanders with nobody else at
the table snowball; whoever gets ahead rolls the other up. The Marches stays the short,
brutal duel. Maps may now ask for a different domination share (`"dominate"`), which it
turned out this one doesn't need.

### Generation, explored

`docs/LUDO_CAPABILITIES.md` inventories what Ludo can make (36 tools; CONCURRENT used 10),
with costs and 25 sample generations (86.5 credits) in the review batch `ludo_explore`.
The best finds: keyframe animation for the tin soldiers (stand → aim → fire → shoulder arms
on the same base figure the game tints), image-to-video "living paintings" for the title
and victory screens, portraits that speak their line (Hydra), and untinted smoke sheets.
The account balance is **6,759 credits** (the ledger undercounts: background removals were
never recorded).

### The spoils are no longer yours to roll

Defend a land alone against two commanders, lose, and the victors then fought over it in
a scramble — with you pressing ROLL for their dice. The battle screen decided "you roll"
once for the whole field. Now you roll only while you have men standing on it: once
you're out, their dice roll themselves, and when nothing left on that field is yours the
screen closes and the map shows who took the spoils. (Probe: `v18`.)

### A war that talks back

**260 new voice lines.** Every line may now have takes: `lines.json` holds a list, take 1 is
`<key>.mp3` and take n `<key>_v<n>.mp3`. Takes are dealt from a shuffled bag, so none
repeats until the rest have been heard, never twice in a row, and only takes with a voice
are ever shown, so subtitles always match the audio.

- The **advisor** gains 92: new takes of everything he says every round (the seal, the
  reveal, the orders, the regroup, every battle call), and lines that were written in v1.2
  but never wired to anything (a land taken, a garrison that held, a land lost, the lead
  taken, falling behind, a crushing exchange).
- **When the dice mock the odds, he says so.** Win a battle you were likely to lose, or lose
  one you were very likely to win, and you hear about it ("Blast those dice! That was a
  certainty on paper."). One man left standing gets its own line too.
- **The six commanders** gain 28 each: new takes of attack, win, lose, walk-in, retreat,
  reserves, claim and cash; lines for taking and losing a capital; and **taunts** — when the
  orders open, a commander marching on you may have a word for you.
- Only the upsets always speak; the everyday verdicts speak six times in ten, so the
  advisor never becomes a metronome.

### Review before it ships: `tools/review`

Generated assets now go through a review queue before they reach the game. The 260 new
takes were generated into `review/v18_voices/`, and none is in the game until it has been
accepted:

    python3 tools/review/review.py serve --open     # listen, accept, reject, fix the words
    python3 tools/ludo/v18_content.py --install     # accepted takes go into the game (and get imported)
    python3 tools/ludo/v18_content.py --regen       # rejected takes are re-rolled (new words kept)

The tool is general: any batch of audio or images with a `batch.json` (see
`tools/review/README.md`).

### The luck ledger

The end-of-war standings gain a **Luck** column: every one-on-one battle (assaults and
border clashes; retreats are a choice, not a roll) against the odds quoted when it began.
+2 means the dice handed you two battles you should have lost; the tooltip gives the
numbers ("Won 14 of 22; the odds said 16.3"). Not a rule change: a way to settle the
argument.

### Also

- The capital's crown, the Capitals rules page (with new art), and the setup option.
- A falling capital has its own sound (a tolling bell under cannon fire).
- `tools/arena.gd`: `capitals=` (default on) and a "capitals fell per game" line.
- `tools/review`'s demo batch speaks real words now (the Mac's own voices), not tone babble.
- 21 Fortune voice lines in their own review batch, `v18b_voices` (`tools/ludo/v18b_content.py`).
- The arena's new lines: `capitals`, `fortune`, and `drama` (lead changes, wins from behind,
  upsets, finishing margin).
- 567 checks; probes v13–v18 clean.

## v1.7 — 26 Sep 2026: the fresh pass

A pass over the whole game with fresh eyes: the rules re-derived from scratch and checked
against the code, three new maps, land that has a character of its own, supply lines, and
a face for the commander who had none.

### The review (27 Sep): what the first pass got wrong

The pass below was reviewed line by line before anyone played it. Amendment 18 was a real
find and stands. Around it:

- **Amendment 18 rewrote old saves.** The fix applied to every game, so a war saved under
  v1.6 replayed with different dice outcomes than it was fought with, and its later sheets
  stopped matching the world. The fix now belongs to games begun under v1.7 rules
  (`rules` 17, the default for new games); older games replay exactly as fought, and their
  battle report now shows the even volley going to the defender, as it did.
- **The AI couldn't count to six at a pass.** The planner didn't know the column cap, so any
  attack of seven or more into a pass failed the sheet check, and the repair step then
  struck *every* surge and dropped attacks from the end until the sheet passed: 11 to 31
  hobbled sheets a war on The Ring, 14 in one war on The Marches. The Ring and Marches
  ladders below were measured with that bug in. The planner now sends at most six from
  any one land into a pass, surges into one with six, and fears six a road into its own;
  a test holds the repair count at zero.
- **Nor could you.** "Attack with all" and the strength slider ignored the cap too, so the
  order was simply refused at the seal. Orders into a pass now stop at six, and the card
  says why.
- **The pass leaked.** Only the order was capped: a surge into a pass took every survivor,
  and the reserves could pour in without limit. Both now hold to six a road (games begun
  under v1.7 rules). And the text promised that two columns make "the defenders split";
  they never did, because one commander's columns into one land always merge into a single
  assault. So the rule now reads as it plays: six from each land you attack from.
- **Ports only worked for the AI's validator.** The regroup phase in the client still asked
  for a land border, so the sea march the rules page describes was impossible to order.
  It can be ordered now (the land card marks the crossing "by sea"), and the AI's own
  regroup ships men between its harbours too.
- **Deployment obeyed supply.** A land dealt away from your main cluster had room 0, so it
  couldn't take a single starting soldier. The lands were dealt, not conquered, and
  nothing is cut off before the war begins; the opening ignores supply now.
- **The AI couldn't see supply.** Every new map uses it and the planner didn't know it
  existed. It now values a conquest by what it does to the roads home: rejoining stranded
  lands, not stranding the conquest itself, cutting a rival's chain. Weighted by how well
  a commander reads the board: the recruit never sees it, the general sees it all.
- **The fortress was quoted open-ground odds in the planner's own sizing.** `_needed` took
  the fort's bonus as a parameter and was never passed it. It is now, and the battle bar's
  "both fire a full line of five" no longer says so inside a fortress.
- **The setup screen lost its start button.** Six maps in an unscrolled list made the page
  taller than the window, so "Begin the Campaign" sat at y 1070 of a 900-high screen, out
  of reach in fullscreen. The map list scrolls now (the last map you played is scrolled
  into view), the page fits with five commanders seated, and the v17 probe fails if the
  button ever leaves the screen again.
- **The emblems sat on the names.** On the Isles nearly every harbour's name lost its first
  letters under the anchor. They sit off the token's left flank now. The Marches read
  "2–2 players", and two map blurbs ran out of their cards.

**And the balance.** Amendment 18 changed every map, not only the new ones: the v1.6 that
was played and liked was quietly giving the defender every even volley. With honest
dice the whole table was a touch too bold, because v1.6 had made every commander 7 points
bolder to make up for dice that lied. Only the hard commanders keep that nerve now:

| Known World, general v two veterans, 60 wars | v1.6 as played | v1.7, all bold | v1.7, as shipped |
|---|---|---|---|
| won outright before the last round | 11 | 17 | 10 |
| the hard commander's wins | 47% | 52% | 47% |
| walk-ins a war | 5.4 | 5.7 | 5.1 |

### Amendment 18: the even volley is fired again — everywhere

v1.6's headline rule says an even volley costs nobody and is fired again. The combat
kernel did that. **The resolve queue did not.** In `_invade` a refired tie came back with
no winner recorded, and the loop's `else` branch took a man off the *attacker*. So:

- every battle actually fought ran at **41.7% a volley** where the sheet, the advisor, the
  battle bar and the AI's planner all quoted **50%**;
- and a fortress was worth *exactly nothing*, because the only thing its extra man did was
  turn a tie the attacker already lost into a loss by one pip.

The two faults hid each other, which is why the first fortress simulation came back
byte-for-byte identical with the fort on and off — the giveaway that started the hunt.

How it was found: the rules were re-implemented from the prose in this changelog, in
Python, with exact rational arithmetic, and the two were compared. The kernel agreed to
the last decimal on all sixteen quoted matchups. The queue did not.

| | quoted | fought, v1.6 | fought, v1.7 |
|---|---|---|---|
| 9 v 9, open ground | 50% | 34% | 50% |
| 12 v 9, open ground | 78% | 61% | 76% |
| 9 v 9, in a fortress | 36% | 34% | 38% |
| 6 v 9, open ground | 16% | 11% | 17% |

`tests/test_v17.gd` now fights six hundred battles through the queue at each of three
matchups and fails if the result drifts more than six points from the quoted odds, so the
sheet and the battlefield can never disagree again.

**And a band in this document has been meaningless since v1.0.** The arena reports "even
fights, attacker took X%", and that number has wandered between 41% and 79% across
versions while being read as a check on the combat rule. It never was one. Which even
fights a tournament produces is chosen by the commanders, not the dice — the AI sizes an
attack against the defence it *predicts*, so the fights that happen to come out equal are
a selected handful (53 of them in a forty-game tournament), not a sample of the rule.

The rule is now checked where a rule can actually be checked: the same matchup fought
through the real queue, 800 times, at eight sizes, on a map with no traits on it.

| through the queue | 1v1 | 2v2 | 3v3 | 4v4 | 5v5 | 6v6 | 8v8 | 12v12 |
|---|---|---|---|---|---|---|---|---|
| attacker takes it | 47.9% | 52.4% | 53.0% | 50.1% | 51.0% | 51.8% | 51.1% | 49.9% |

The arena still prints the band, now labelled as the selected sample it is, and also
reports the subset fought as they started — reserves thrown in mid-battle make the
attacker bigger than the record says, and a fall-back is scored as a loss the dice never
dealt.

### Land with a character of its own

Three traits a map may give a land. They are off unless the map asks for them, so the
Isthmus, the Known World and the Wide World have none. (Amendment 18 does touch them: it is
the combat rule itself.)

- **Fortress** — its defenders fire a line of six instead of five, and one more man than
  usual may dig in there.
- **Pass** — no more than six may storm it from any one land, however many you have
  there: surges and reserves included. The answer to a pass is to come at it from two
  lands at once.
- **Port** — two of your own ports are joined by sea: troops may march between them in the
  regroup phase, and supply runs along them. You cannot attack down a sea link.

**The fortress bonus is one, and one is the whole of it.** A pip is worth five men, so a
line of six, seven, eight or nine all score exactly the same against a line of five: the
next real step would be ten. Tested before a line of game code was written. It also means
a fortress is worth what you garrison it with — five men fire five wherever they stand —
which happens to be true of fortresses.

| ten against ten | open ground | fort +1 | fort +2 | fort +3 |
|---|---|---|---|---|
| attacker takes it | 50.0% | 34.2% | 34.2% | 34.1% |

### Supply

A map may ask that an army have a road home. Your largest connected body of lands — joined
by land borders, or by your own ports — is in supply. Anything cut off from it pays no
income and takes no recruits. It still fights, still holds, still digs in; it simply feeds
nobody until you join it up again. The map says CUT OFF across it.

It is a real lever, measured on the Thousand Isles over the same seeds:

| | walk-ins per game | the hard commander's share of 24 |
|---|---|---|
| supply off | 10.5 | 3 |
| supply on | 6.8 | 11 |

It costs some of the game's cheerful chaos and pays for it in generalship: overreaching
is punished, and cutting a neighbour's chain in the middle can strand half their empire
without fighting for a single one of those lands.

### Three new maps

| | lands | seats | what it is for |
|---|---|---|---|
| **The Marches** | 18 | 2 | The duel. Two crowns and a frontier that interlocks, so every march land faces two or three of the enemy's. One fortress and one pass each. |
| **The Ring** | 26 | 3–5 | Five realms around one crown. Every road in goes through a pass, and the Throne at the centre is a fortress. |
| **The Thousand Isles** | 24 | 2–5 | Five island groups and nothing but sea between them. Every crossing is a harbour; supply runs on ships. |

Every map is generated from a rules graph that is checked before it is drawn — undirected,
connected, no land without a way in, regions the right size, and the symmetry the map
claims — and `mapgen` then refuses to draw a border the graph denies or a sea lane that
would cross land. It refused twice while the Isles were being laid out, both times
correctly.

### Bands after v1.7 (arena, same rules on every map)

After the review (seed 3000; these replace the first pass's table, which was measured
with the AI hobbled at every pass and under the old `rules` default):

| map / seats | rounds (median) | ended in conquest | walk-ins per game | AI ladder |
|---|---|---|---|---|
| The Marches, 2 | 7 | 36/40 | 4.6 | general 22 / veteran 18 of 40 |
| The Ring, 5 | 10 | 8/40 | 10.3 | general 12, hask 10, veteran 8, quill 6, oren 4 of 40 |
| The Thousand Isles, 4 | 10 | 5/30, 7/30 | 8.7 | general 17 of 60 over two seed sets (a fair share is 15) |
| Known World, 3 | 8 | 17/60 | 5.1 | general 28 of 60 |
| Wide World, 4 | 10 | 9/40 | 9.6 | general 18 of 40 |

The Isles are the luckiest map: supply plus a random deal scatters everyone's lands, so the
early game is decided more by the deal than by generalship.

The first pass's table, for the record:

| map / seats | rounds (median) | ended in conquest | walk-ins per game | AI ladder |
|---|---|---|---|---|
| The Marches, 2 | 6 | 35/40 | 3.4 | general 23 / veteran 17 of 40; general 30 / recruit 10 |
| The Ring, 5 | 10 | 5/40 | 9.0 | veteran 12, hask 10, general 10, quill 7, oren 1 of 40 |
| The Thousand Isles, 4 | 10 | 8/30 | 9.1 | general 12, veteran 7, quill 6, hask 5 of 30 |
| Known World, 3 | 8 | 17/40 | 5.9 | — |
| Wide World, 4 | 10 | 12/30 | 10.0 | — |

The Ring is the one to watch and the best of the three: almost every war goes the full ten
rounds and is decided on score rather than conquest, with a walk-in somewhere on the board
nearly every round, and the easy commander is properly buried.

**The Marches is honest about what it is.** It fixed what it was built to fix — 3.4
walk-ins a game against the Narrow Sea's 0.9 — and its ladder is right. But 35 wars in 40
still end in outright conquest, usually by round six of ten. Two commanders on one map
with a frontier between them tend to finish each other off; that is arguably what a duel
is for, and it is left as it is rather than tuned into something limper.

**The Narrow Sea did not survive its own simulations.** A first draft of the duel map put
two realms either side of a sea with three crossings. It read beautifully and played badly:
78% of wars ended in outright conquest, by round five of eight, with **0.9 walk-ins a
game** on a game whose whole hook is the walk-in. Two realms across a sea barely touch, and
what does not touch cannot be walked into. It was replaced by The Marches, whose frontier
interlocks on purpose.

### A face for the commander

The human seat was a black silhouette beside six painted faces — it read as a missing
asset rather than a choice. There are now six commanders to be: the Iron Duke, the Corsair,
the Lioness, the Scholar, the Rajah and the Grenadier, each with the same triumphant,
angry and defeated faces the AI commanders have, and an idle loop that breathes. The old
anonymous silhouette is still the first choice for anyone who liked being nobody in
particular. Click the portrait on the setup screen to change it.

### The rules where you can see them

- A land's character shows **on the land**: small brass emblems along the token, and on its
  card in the words the rules use.
- A land out of supply is ringed in crimson and says **CUT OFF**.
- The order card, the advisor, the live battle bar and the AI's planner all quote the
  fortress's odds on a fortress. An odds figure that ignores the fort is a lie told to the
  commander at the moment they commit.
- Two new How to Play pages: *Fortresses, passes and ports*, and *Supply*.

### Tools and checks

- `tests/test_v17.gd`: the traits, the supply rule, Amendment 18, the map files' topology,
  and whole wars on all three new maps replaying to the same hash.
- `tools/contact.gd` builds a contact sheet from a glob of images, so a whole art batch can
  be judged at once instead of one file at a time. It caught three portraits where "eyes
  blazing with victory" had been taken literally.
- The arena learned `supply=` and `traits=` so a rule can be measured against the very same
  seeds without a second map file.

## v1.6 — 26 Sep 2026: the polish pass

### Amendment 17: the firing line

You asked whether attackers have too much edge ("7 having a huge advantage over 6"). They did, for two reasons:

- **Ties went to the attacker.** That gave every even fight to the attacker, 58.7% at 12 against 12.
- **Every man added to every volley's score.** So a bigger army won almost every volley, and a small lead compounded over a long fight: 25 against 20 was 98%.

Now, for new games:

> Each volley, both sides score pips × 5 + the men in their firing line: **at most five fire at once.** The higher total wins; the loser loses a man. **An even volley is fired again.**

A big army no longer wins every volley. Its extra men are its staying power, the men it can lose after the other side runs out. Numbers still tell: two to one wins almost always, and a lone holdout firing one man against five needs a miracle.

| Attackers v defenders | v1.5 | v1.6 |
|---|---|---|
| 6 v 6 | 58.3% | 50.0% |
| 7 v 6 | 73.7% | 64.2% |
| 9 v 6 | 90.8% | 83.6% |
| 12 v 6 | 99.4% | 95.9% |
| 12 v 12 | 58.7% | 50.0% |
| 16 v 12 | 94.4% | 80.1% |
| 25 v 20 | 97.8% | 78.7% |
| 30 v 20 | 100.0% | 93.4% |

**The candidates.** Tested exactly in `tools`-style Python before any game code was touched:
- ties to the defender, as in Risk
- a bigger pip
- "bloody" volleys that kill both sides on a near tie
- 2d6
- firing lines of 5 to 10

The firing line of five with refired ties was the flattest curve that still keeps two to one decisive. Ties to the defender made big even battles hopeless for the attacker (20 v 20: 19%), which would have turned the game into turtling.

**Garrisons are untouched.** The cap stays at three, and the defence comes from the combat rule instead.

**In a melee** the defenders' whole firing line faces every front, and an even volley costs nobody. A dogpile keeps the same loss ratio as one combined attack. `tests/test_v16.gd` checks a 6 + 6 on 8 (held 22%) against one attack of 12 (15%).

**On the battlefield:**
- The sums under the dice use the firing line.
- The bar explains it: "14 men against 9: both fire a full line of 5, so every volley is even; Varek has 5 more to lose".
- **? Dice** and How to Play explain the rule.

**Choose it.** It's the default for new games. Setup → **Battle odds** can switch back to "Every man counts" (the v1.5 odds). Old saves keep the old combat. `Combat.use_rules(map)` sets the rule from the game's map for the resolve queue, the AI and the table alike.

**What it does to a war.** Arena, same seeds:

| | v1.5 | v1.6 |
|---|---|---|
| General vs two Veterans, Known World (coin flip 33%) | 47% | 40% |
| General vs three Veterans, Wide World (coin flip 25%) | 40% | 40% |
| Known World 3-seat wars won by conquest (before the last round) | 50% (34%) | 30% (20%) |
| Wide World 4-seat wars won by conquest | 22/60 | 16/60 |
| Walk-ins per game, Known World | 7.3 | 5.8 |

- **Fewer conquests.** Stronger defence means fewer wars end in outright conquest. That's the trade for fairer fights.
- **Bolder AI.** Under the firing line every attack is a longer shot. Left alone, the commanders sat still and the hard AI fell to 38%, so every commander now accepts 7 points less certainty before attacking.
- **Line size.** Lines of 8 or 10 kept more conquests (37–40%) but fixed less of the steepness: 7 v 6 at 68%.

### Campaign cards name a land

Every land has one card of a fixed kind, dealt evenly over the map at the start of a war. Rules:
- **Drawing.** A card already in someone's hand can't be drawn.
- **Free soldiers.** Turning in a card whose land you hold puts **a free soldier there**, on top of the set's troops. The best set now picks the one that brings the most free soldiers, for you and for the AI.
- **Marching.** The free soldier can march the same round.

What you see:
- **The table** shows each card's land and "★ yours: +1 soldier there". Hovering a card lights its land on the map.
- **Turning in.** The three cards fly off the table into your recruit coin, the table closes, and the coin swells with +N. It takes you back to the reinforcement phase if you were writing orders. Each free soldier's land gets a gold star and a +1.
- **In the report**, a turn-in shows which lands got a free soldier.
- **The C key** opens your cards, and **Enter** moves on from the recruits to the orders. The cards are laid out by kind, so sets are easy to spot.

### The numbers along the top are always true

The roster's lands, scores and card counts now follow the battle report beat by beat, instead of jumping to the end of the round the moment the report starts. The hands follow too: the report's view of the world now applies turn-ins, draws and war chests. While you write orders, your own count takes away the cards you're turning in.

### Dice in their commanders' colours

Every tier now wears its commander's colour, and a glow of that colour sits under each die on the felt:

| Tier | Colour |
|---|---|
| Wood | stained |
| Bone | coloured pips and painted edges |
| Ivory | coloured pips and painted edges |
| Lacquer | the colour itself |
| Gold | coloured edges and gem pips |

### Arrows that tell the truth

- **In the battle report,** a column beaten in a border clash loses its arrow the moment the clash is decided, and the winner's arrow shows only the men still standing.
- **Next round's ghost arrows** leave out columns that never arrived and surges that never set off.

### The end of the war

The chart switches between **lands, armies and score**. Every set of cards turned in is marked on it: a little card in the commander's colour, on their line, at the round they turned it in, with its worth.

### Tools and checks

- **Tests.** `tests/test_v16.gd` has 16 checks. With them the suite is 456 checks, all passing. They cover:
  - the firing-line odds, and battles fought matching the quoted odds (7 v 6: 63.9% won of 4,000 against 64.2% quoted)
  - the melee loss ratio
  - the land deck: even kinds, no duplicates, the best set, free soldiers, conservation, and the report's hands matching the world
  - whole wars under v1.6 rules, replaying exactly
  - each test section starts from the classic battle rules
- **Probes.**
  - `tools/shots/v16.gd`: the land cards, the flying turn-in, the roster's count, and the end-of-war chart.
  - `tools/shots/v13.gd` now checks that the loser of a border clash loses its arrow.
- **Arena.** New argument: `line=` sets the firing-line size (0 is off).

## v1.5 — 25 Sep 2026: the phases pass

### Dice with real physics

- **How a throw works.** Every throw is now a rigid-body simulation of all the dice together (`game/ui/dice_stage.gd`):
  - The dice are tossed in over the far rail, tumble on the felt, bounce off the rails and knock into each other.
  - They come to rest on whatever face the physics says, and a dealer then squares each pair up so the sums line up.
  - Every knock on the felt, a rail or another die plays its sound, as hard as it hit.
- **Landing on the engine's roll.** The throw is simulated before it plays, 8–48 ms for up to ten dice. Then each die's pips are turned by a symmetry of the cube until the face that came up is the engine's roll. The shape and the tumble never change, only which face carries which number.
- **Why the engine still decides.** Saves replay, AI battles resolve instantly, and hotseat stays fair, so the number has to come from the seeded engine. The physics decides how the die rolls, not what it shows.
- **Checked.** `tools/shots/dice.gd` throws 1,000 dice and checks every one shows its roll.
- **Everywhere.** The commanders' order dice in the land draft fall onto the map the same way and stay where they land. So does the deciding throw on a map battle card.
- **Melees and scrambles** now throw up to four duels at once. A two-army scramble throws three pairs like any exchange, not one die at a time.

### The round, in four phases

Every round is now four phases, each opening with a banner and a drum-and-brass sting:

| Phase | What happens |
|---|---|
| **Reinforcement** | Click your lands to place recruits (one click, one man; right-click takes one back) and turn in cards. The dial says **ORDERS**. |
| **Orders** | Attacks and surges, then **SEAL**. **◀ Recruits** goes back. |
| **The Battles** | Everyone's orders at once. |
| **Regroup** | What v1.3 called the reinforcement phase: marching troops one land toward the front. |

- **The sheet is the same.** Each commander still places and orders in secret; the split is only the screen, so hotseat and the AI are unchanged.
- **The battle report announces its stages:** border clashes, the assaults, the surges (all at once, after every other battle) and the reckoning. The chief of staff calls the surges.
- **Card turn-ins are news.** When anyone turns in a set, the report opens with it: the three cards rise from the table into the commander's ring, with a +N and a line. Every commander has one, and the chief of staff speaks for you or warns you about a rival.

### Amendment 16: surges

- **Head-on surges clash.** Two surges running at each other's freshly taken lands used to pass in the night and each fight the other's leftovers. Now they meet in a border clash, like any two columns marching at each other.
- **A count.** A surge carries a count (`Sheet.surge_n`): up to N men push on, and the rest hold the land just taken. With no count, it's all who survive but one, as before.
- **Ordered like any march.** Drag from the land you're attacking on to the next one, or use **Surge onward…**. It draws as a full arrow labelled "all" or "≤N", and clicking the arrow opens its card to set the count.
- **Old saves** keep the old surges (`config.rules` is 0 for them).

### Garrisons: three deep, and the shield shows who stays home

- **Dig-in reaches three** for new games (v1.4 capped it at two). Alone, this tested neutral.
- **The shield always shows who stays home.** On a land with nobody dug in yet, the one man who must stay behind stands on the shield with the garrison. The big number is exactly who can march. This is how the table now teaches the old Risk rule "one army must stay behind".
- **The literal version: tried and left off.** Taken literally, the man left behind would be locked in the garrison for good. The arena says that costs a marching man on every land:

  | Wide World, 4 seats | v1.4 | cap 3 | man locked in | both |
  |---|---|---|---|---|
  | Wars won by conquest | 21/60 | 22/60 | 13/60 | 4/60 |
  | Walk-ins per game | 13.2 | — | 9.4 | — |
  | Hard AI wins (coin flip 25%) | 37% | 40% | 30% | 25% |

  So the lock-in is an engine switch (`config.first_digs_in`), off by default.

### Battles

- **Formations.** Armies draw up in formation instead of a crowd:
  - the foot in a line at the front of their ground, four abreast, rank behind rank
  - the horse behind the foot
  - the guns in a battery in the far lanes, three deep, so nothing stands in front of a muzzle

  An army too big for its half of the field closes ranks.
- **Sound.**
  - Muskets now fire with a violent black-powder crack and boom (three volley takes and two single shots), and one man firing is a shot, not a volley.
  - Cavalry charges and gallops in a real three-beat rhythm.
  - A quiet battle beyond the battle plays underneath: far cannon, far volleys, drums, a bugle, a distant roar, one every few seconds.
- **The odds bar.**
  - It ends on the verdict ("You take The Gate · Decided"). Before, it kept the last odds, like 10%, after the fight was over.
  - An even fight explains its lean: "12 men against 12: even numbers, the dice decide · ties go to the attacker". The attacker's 58.7% at 12 against 12 is right, and a simulation of 20,000 battles agrees.
- **Grammar for "You".** "You hold", "You take", "You throw", not "You holds".

### Bands after v1.5

Same seeds as v1.4. The pace and the hard commander's edge hold:

| | v1.4 | v1.5 |
|---|---|---|
| General vs two Veterans, Known World (coin flip 33%) | 51% | 47% |
| General vs three Veterans, Wide World (coin flip 25%) | 37% | 40% |
| Known World 3-seat wars won by conquest (before the last round) | 51% (34%) | 50% (34%) |
| Wide World 4-seat wars won by conquest | 21/60 | 22/60 |

### Tools and checks

- **Tests.** `tests/test_v15.gd` covers:
  - head-on surges clashing (40/40), with the old rule kept for old saves
  - surge counts, their validation and the save
  - the garrison display, and the literal lock-in switch
  - dig-in reaching three
  - whole wars under v1.5 rules
  - reinforcement, then orders, then back
- **Probes.**
  - `tools/shots/v15.gd`: the phases, a dragged surge with a count, the physics dice in battle, the stages of the report, the regroup phase and a set turned in.
  - `tools/shots/field.gd`: formations at every size.
  - `tools/shots/dice.gd`: 1,000 physics dice.
- **Audio.** `tools/ludo/v15_content.py` has the new sounds and lines, and `tools/ludo/prep_sfx.py` cuts them (it can now cut named sounds only).
- **Arena.** New arguments: `rules=`, `first=`.

## v1.4 — 25 Sep 2026: the dice pass

### Balance: what the arena says, and what changed

A balance study measured 200 seeded games in each of four setups: the Known World with 3 and 4 seats, and the Wide World with 4 and 5. It then tried nine rule tweaks on the same seeds. The instrumented runner and raw data stayed out of the repo.

**What it found.**
- **It isn't a turtle game.** Attackers still take 86–88% of assaults on dug-in land. They just bring about twice the men.
- **The problem is free dig-in.** From round 4 on, dug-in men are about 60% of every man on the board. Most of them sit on interior lands no enemy touches (70–76% by the end), where they are dead weight that thickens the board and slows the late war.
- **Snowballing is strong on the Known World with 3 seats** (the round-3 leader wins 78%) and moderate elsewhere (55–67%). Region bonuses drive it, at 36% of income there. The only levers that reduce it (half region income, catch-up income) also halve the decisive finishes, so they stay out: a merciless game should snowball.
- **Card sets** swell late income on the Wide World, but capping them changed nothing measurable.
- **The loss order** was already right: the field army falls first and the dug-in men behind the walls last. The code comments said the opposite and are fixed.

**Amendment 15: nobody digs in deeper than two.** New games cap the dug-in defenders on any land at two. A land with no neighbour of yours stays at one, unless you hold its whole region. Fronts dig in exactly as before in the first rounds; only the interior stockpiles go. In the study:
- more wars ended by conquest
- more assaults late in the game
- about 25% fewer men per land from round 4
- more comebacks
- no loss of attacker odds

Old saves keep the old ceiling (`config.dig_cap` is 0 for them).

**The hard commanders march to strike.** Every commander used to march the same way in the reinforcement phase, one step toward the nearest threat. Varek, Ysolde and Imre (and your chief of staff's *Advisor's marches*) now march on the front that faces the richest, weakest prey:
- a region to finish or break
- a rival down to their last lands, and their war chest
- thinly held ground

A quiet front also lends its spare men to the neighbour that will attack next.

**Not changed:** marches stay one land per soldier, as you asked for in v1.3. The study found two-land marches make wars more decisive still, so it's an option for later.

**Bands after v1.4** (arena, same seeds; the column before is v1.4's other rules with the old march planner). The arena now counts games decided *before* the last round separately. v1.3's "45% end early" also counted conquests completed in the final round.

| | before | v1.4 |
|---|---|---|
| General vs two Veterans, Known World (coin flip 33%) | 45% | 51% |
| General vs three Veterans, Wide World (coin flip 25%) | 35% | 37% |
| Known World 3-seat wars won by conquest (before the last round) | 46% | 51% (34%) |
| Wide World 4-seat wars won by conquest (before the last round) | 28% | 35% (22%) |
| General vs two Veterans, lands claimed in turn, Known World | 36% | 43% |
| General vs three Veterans, lands claimed in turn, Wide World | 38% | 43% |

In drafted games everyone starts on a clean block, so there is less for the hard commander to exploit. Its one-turn lookahead on the claims won back most of its edge.

### Dice you can hear

- **Real dice on a real table.** Every throw in the battlefield is a pair of 3D dice per duel. They fly in from each side over the armies, bounce, tumble edge over edge across a baize tray and settle on the engine's own roll. Each die knocks on the table as it lands (`game/ui/dice_stage.gd`, `game/ui/dice.gdshader`).
  - The motion is planned backwards from the face that must come up, so every throw looks loose and still always lands on the right number.
  - An exchange of three volleys is one throw of three pairs. A melee or a scramble throws each salvo, with one pair per front.
  - The dice keep the battle speed from Settings and hurry a little in auto-roll.
- **Dice by army size.** The dice an army throws are made of what it can afford, and they change mid-battle as it bleeds:

  | Army | Dice |
  |---|---|
  | Lone holdout (1–2) | whittled wood, burnt pips |
  | Company (3–6) | old bone |
  | Regiment (7–14) | ivory, pips in the commander's colours, brass trim |
  | Brigade (15–29) | lacquer in the commander's colours, brass edges |
  | Grand army (30+) | gold, gem pips, the imperial star on the one |

  Wood knocks, bone and ivory click, and gold lands with a heavy clunk.
- **The sums, in plain sight.** Under every die the table shows what it made: `4×5 + 14 = 34`. The winner's sum is in gold, and the loser's die goes dark with a −1.
  - Above the field, a tug-of-war bar gives your chance of taking the land from here, updated every volley.
  - Under it sits the reason: "14 men against 9: Varek throws with a 5-man edge (1 pip on every throw)".
  - **? Dice** opens the scoring rules and the dice ladder.
- **Battles on the map** (the ones you don't open) drop their deciding throw onto the battle card. The card now shows each side's men in and men left.

### Amendment 14: the scramble

When the defenders of a melee fall, or two or more commanders' columns march into the same empty land, the survivors no longer fight a ladder of duels. That ladder let the order of the duels decide too much when three armies met. Now:

> Every army duels every other at once. Each salvo, every pair still standing throws a duel: score = 5 × die + this army's weight against that foe, where an army splits its men across its foes in proportion to their size (weight = mine × theirs ÷ all my foes). The loser of a duel loses one man, and a tie costs nobody. Duels in a salvo run in a fixed order, and a man already down fights no more that salvo, so someone is always left standing. The last army standing takes the land.

- **Two armies** fight exactly a volley fight. `tests/test_v14.gd` measures a 6-vs-4 scramble won 83.3% of the time against the exact 82.8%.
- **The same rule** settles surges that converge on one land, and a surge into a held land by two commanders is a melee.
- **Owner's columns.** Under the new rules, an owner's own columns arriving at a land under attack join its defence before anyone fights.
- **On the battlefield,** the victors turn on each other on both sides of the field ("Every man for himself!"), throwing one pair of dice per duel.
- **Old saves** keep the ladder of duels (`config.scramble` is false for them).

### The war chest

Take a commander's last land and every card they held is yours. The rule was there, but it looked for the fallen commander's lands from the start of the round, so a last land they had only just captured never counted. Now the very last land they lose decides it. The moment has its own beat: the fallen commander's cards fly across the table into your ring, with a chest-and-brass sting and a line from the chief of staff.

### Lands claimed in turn

A new game can deal the lands at random, as before, or have the commanders claim them in turn (Setup → Lands, or Settings → Lands in new games).

- **The order.** Every commander's die drops onto the map, in their colours. The highest throw chooses first, and ties throw again among themselves.
- **The claims.** Round the table in that order, each claims one free land until everyone holds what the deal would give. The two-seat neutral doorstop is pinned first, and unclaimed lands are left exactly as the deal leaves them.
- **The AI picks** for regions it can still finish, friends next door, few borders and room to grow. It avoids lands ringed by rivals and takes the last free land of a region a rival is about to own. Sloppier commanders pick sloppier.
- **The hard commanders** (and your advisor's **PICK**) look one turn ahead. For each of their best claims, they let the rivals who choose before them next take what they would take, then judge the board that's left.
- **You click** a free land. **PICK** takes the advisor's choice, and **Hurry** speeds up the others.
- **Checked by** `tests/test_v14.gd`:
  - the order roll: everyone placed once, highest first, ties re-thrown
  - the claims matching the deal's counts on every map
  - drafted wars that are legal and finish
  - a drafted session that claims every land and opens on deployment
- **The arena** plays drafts with `deal=draft`.

### Soldiers who aim the right way

The v1.2 firing loops had the musket held butt-first, and a second musket still hung at the soldier's side. Now:

- **New poses.** The infantry have Ludo poses for aiming standing and aiming from the knee, drawn as proper side views with the barrel and bayonet level to the right.
- **The shot is drawn in code:** the snap up to the shoulder, the shot, a recoil kick, and back to the stance. The muzzle flash is a hot, untinted star at the real muzzle, and the smoke follows it.
- **Why not the animations.** The generated firing animations baked the flash and smoke into the figure, where they took the army's colour, so they're not used.

### Sound

- **Cheers scale with the winners.** A handful of men cheer for a handful, a company for a company, and a grand army roars. The takes are levelled by loudness, so bigger sounds fuller, not louder. Battles on the map get a distant cheer.
- **Dice.** A cup rattle before each throw, and single knocks in wood, bone and brass for every bounce. The dice have their own small pool of players, so a clatter never steals a volley's sound.
- **The draft.** A flag planted for every claim, and a fanfare for the order.
- **Voices.** The second take of the commanders' voices is now the default. Captain Oren was recast closer to his original voice (a cocky young hussar, not a princess), and Viceroy Ysolde is now Russian. The classic takes are still in Settings. New lines:
  - each commander's claim in the draft
  - the chief of staff on the order roll, your first pick, a war chest seized, and the victors turning on each other
- `tools/ludo/prep_sfx.py` cuts Ludo's raw sounds into game-ready WAVs: the loudest single hit for a knock, and loudness-levelled cheers.

### On the map

- **Surges march like any other column.** A surge is drawn as a full arrow from the land being taken to the next, in the same style as any attack and labelled "all". In the battle report its arrow appears only when the surge sets off, and it draws itself out from the captured land while the arrow that took it stays lit, so A → B → C reads as one march.
- **Columns on the move.** In the battle report, marching chevrons run along every live arrow.

### Tools and checks

- **Tests.** `tests/test_v14.gd` has 24 checks. With them the suite is 423 checks, all passing.
- **Probes.**
  - `tools/shots/v14.gd` plays a melee that ends in a scramble on the dice table (and replays it), then a whole land draft.
  - `tools/shots/v14b.gd` covers a surge from plan to hop, a battle card's dice, and a war chest.
  - `tools/shots/dice.gd` shows every tier of dice, on the tray and dropped onto the map.
- **Arena.** New arguments: `deal=draft`, `scramble=`, `dig=`. It reports scrambles, and conquests before the last round.
- **Ludo.**
  - `tools/ludo/v14_content.py` holds the poses, sounds, voices, new lines and How to Play art. `tools/ludo/prep_sfx.py` cuts the sounds.
  - Ludo credits this pass: about 50, for 53 generations, including the failed pose edits and the unused firing loops.

## v1.3 — 25 Sep 2026: the campaign pass

### Amendment 10: the melee

Before, when two commanders invaded the same land, they fought the defender one at a time, in an order set by a hash. The first invader soaked up the defenders, and the second often just mopped up. Now:

> When invaders of two or more commanders storm a held land, they fight it at once. Every salvo, each invader fights its own volley against the defenders, who split their strength across the fronts in proportion to the invaders: *score = 5 × die + defenders × this invader ÷ all invaders*. The loser of each volley loses one, so a defender can lose a man on every front in a single salvo, or win them all. Battle calls still come after every exchange, front by front. When the defenders fall, the surviving invaders fight each other for the spoils.

**Why split, not full strength on every front?** `tools/melee_sim.py` measured three candidate rules. With the split, a dogpile hits exactly like one combined attack of the same total, so being attacked from two sides is as dangerous as it should be. With full strength on every front, a defender held about as often as under the old one-at-a-time rule.

| 6 + 6 invaders vs 8 defenders | Defender holds |
|---|---|
| One at a time (v1.2) | ~40% |
| Split (v1.3) | 7% |
| One attack of 12 | 5% |

- **Where it applies.** A lone invader still fights an ordinary assault. The decisive-roll battle style keeps the old sequence.
- **Checked by** `tests/test_v13.gd`:
  - 300 melees, each with army conservation and the replay agreeing
  - both double losses and double wins seen in a single salvo
  - a live melee pausing for each watching invader's call and replaying from the saved sheets

### Amendment 11: the reinforcement phase

After the battles, everyone marches troops between their own neighbouring lands at the same time, before the next orders.

- **One land per soldier.** Only soldiers who were there when the phase began may leave, so nobody moves twice.
- **What stays.** Dug-in defenders never march, and a land with no dug-in defender keeps one soldier.
- **Simultaneous.** Moves only touch your own lands, so everyone's marches land together. Hotseat players each get the pass screen.
- **It replaces the old one-move regroup.** That regroup was written on the orders sheet before the battles. Old saves keep it.
- **The AI marches too.** Quiet lands send every spare man one step toward the front, and a well-held front lends to a hard-pressed neighbour.
- **The record.** The marches are saved with the round. A game saved between the battles and the marches resumes in the reinforcement phase.
- **Checked by:**
  - 10 session checks, covering clamping, no chaining, no marching into enemy land, the save, and replay to the same hash
  - AI marches that are legal and conserving on every map
  - whole wars replayed with their marches

### Amendment 12: surges belong to the land being taken

A surge is now ordered from the land you are attacking, not from each attack's origin (`Sheet.surges`). Every army converging on that land, from any direction, pushes on together with everything but one man.

- **The bug this fixes.** A second attack added after the surge was ordered used to cancel the surge.
- **Checked by:** armies converging from two lands surge on together (59 of 59 captures). A surge from a land nobody attacks is refused.

### Amendment 13: men, horses and cannon

New games deal campaign cards in three kinds: infantry, cavalry and artillery. There are no wild cards. Three alike or one of each turn in. Any five cards still always hold a set, and `test_v13` checks all 243 hands. Old saves keep their wild cards.

### Bands after v1.3

Arena, 60 games per matchup on the Known World and 30 on the Wide World, under all v1.3 rules:

| | v1.2 | v1.3 |
|---|---|---|
| General vs two Veterans (coin flip 33%) | 42% | 40% |
| Recruit vs two Veterans | 17% | 7% |
| General vs three Veterans, Wide World (coin flip 25%) | 37% | 43% |
| Melees per game (3 seats / 4 / 5) | — | 2.3 / 3.7 / 4.9 |
| Known World 3-seat games ending early by domination | 18% | 45% |

The reinforcement phase lets armies mass at the front, so wars are more decisive. More Known World games now end in domination before the last round, and the recruit, who plans without looking ahead, is punished harder.

### Seeing the war

- **Fights on the map.** Every fight in the battle report rings its lands in fire and dims everyone else, and only the arrows in play stay bright.
- **Border clashes.** Two columns meeting head on get a starburst with crossed swords on the border between them, a "BORDER CLASH!" banner and a drum-and-steel crash.
- **The camera swoops.** When your own troops fight, attacking or defending, the map rings the battle, pans and zooms in on it, and the battlefield opens out of the map. It eases back out afterwards.
- **Garrisons have their own number.**
  - A land's big number is its army, the soldiers who can march.
  - Dug-in defenders sit on a gold shield beside it.
  - A faint empty shield means nobody is dug in yet.
  - Cards and tips say "3 armies · 1 dug in" instead of adding them together.
- **Orders.** Attack and march cards have a ✓ OK button (and Enter) as well as the ✕.
- **Cards on the table.** The Cards button opens your hand as painted cards. Pick three, or let it pick the best set, and turn them in. It says what a set is worth right now.
- **Wording.** Placing new troops is now "recruits", so "reinforcement" means the phase after the battles.

### The battlefield grows up

- **Risk pieces.** Armies are counted in Risk pieces: a cannon for every 10, a cavalryman for every 5, and infantry for the rest.
  - A loss that can't come from the men topples a horse, and four men march up to make change.
  - The same goes for a cannon: it becomes a horse and four men.
- **New tin figures and moves** (Ludo):
  - A dragoon on a base plate that idles, gallops, charges and rears.
  - A field gun with crew that idles, fires with a big smoke burst and reloads.
  - Infantry now also kneel and fire, reload, charge with the bayonet, and cheer.
  - Every sheet is checked for clipping and loop seams. The breathing idles play back and forth where their loops weren't seamless. Kneel-and-fire and the cheer rise out of the stance, played in a custom frame order.
- **Melees on the field.** Several invaders share the left of the field, each army in its own band with its own ring, count, dice and calls.
- **Victory.** Winners cheer, and horses rear.

### Sound

- **Music that doesn't restart.** Each mood is now a playlist of takes. A take plays through once, and six seconds before its ending it crossfades into another take of the same mood. It never snaps from a crescendo back to a quiet opening.
- **New tracks.** Eight were written as steady loops with no intro or ending:
  - a second anthem
  - two war-council takes
  - two battle marches
  - two cavalry charges
  - a marching tune for the reinforcement phase
- **New sounds.** Melee, border clash, the march, a war horse, a heavy gun, cards fanned out and turned in, and the camera's swoop.
- **New lines.** The chief of staff now has lines for the reinforcement phase and for melees.
- **Commander voices, second take.** Settings → Commander voices → *New take*. The advisor's clone had a long, calm sample line, and the commanders' had short shouted ones. The new takes are cloned from long, natural samples. The originals remain the default.

### Tools

- `tools/melee_sim.py`: compares melee rule candidates.
- `tools/shots/v13.gd`: the v1.3 probe. It plays a three-way melee with live calls and replays it, then runs the reinforcement phase, a border clash and the cards.
- The arena counts melees and follows the v1.3 rules by default (`moves=1 wild=0`).
- `tools/ludo/v13_content.py`: the figures, music and sound, and the second voice take.
- Ludo credits this pass: about 150, for 91 generations. The running total is about 560.

## v1.2 — 25 Sep 2026: the empire pass

### Amendment 9: battle calls — press on, reserves, or fall back

v1.1 let you watch a battle roll by roll, but you could only watch. Now an assault is fought in exchanges, and the attacker decides between them:

> An assault runs in exchanges of three volleys. After each exchange, if both sides still stand, the attacker calls:
> - **Press on.** Roll the next exchange.
> - **Reserves** (once per battle). Every soldier still at home who could march (the attack's origin keeps its last man, or only its dug-in defenders) joins the fight.
> - **Fall back.** The survivors march home and add to its army; the defender holds. If home has fallen, they fall back to the attacker's strongest land next to the battle. With nowhere to go, they're cut off and fight on.
>
> Border clashes and fights for the spoils have no calls; they are fought to the end. The decisive-roll style has no calls.

**Who makes the call.**

- **You**, if you're watching your own battle. The round pauses at the call. The battlefield shows the odds from here and the odds with the reserves, plus three buttons: PRESS ON (Space), RESERVES (R) and FALL BACK (F). The chief of staff reads the opening exchange aloud: "A bloody opening. Fall back now and save the men, or press on and pray."
- **Your officers** otherwise, when you auto-roll, skip, or turn battle scenes off. They follow the *standing order* sealed on each attack (the order card's "If it turns:"):
  - **Officer's judgment** (the default): calls the reserves when they'd lift the odds by 15 points and the fight is under 65%, and falls back under 20%.
  - **To the last man:** never calls, exactly v1.1.
  - **All in:** throws in the reserves whenever the fight is under 80%, and never falls back.
  - **Fall back if it turns:** falls back under 30%.
- **AI commanders** have a temperament:
  - Hask (the Bear never retreats) and Ysolde fight **all in**.
  - Quill cuts his losses (**careful**).
  - Oren fights **to the last man**.
  - Varek and Imre use **judgment**.

**Still one deterministic lock.**

- Calls made live are recorded on the attacker's sheet (`calls`: battle key → the calls in order), so a save replays every called battle exactly.
- The engine stops at a live call and returns the log so far with `pending`. The session puts the answer on the sheet and resolves the whole round again. Same inputs give the same prefix, so nothing already shown ever changes.
- An order with no stance and no calls fights the v1.1 battle volley for volley. Old saves replay unchanged, and sheets serialize exactly as before.
- Checked by `tests/test_calls.gd` (27 checks) and the `calls` probe, which plays a real battle through the client, calls reserves then a fall-back, and replays the saved round to the same world hash.

**Bands** (arena, volleys, 90 games per ladder):

| | v1.1 | v1.2 |
|---|---|---|
| General vs two Veterans, Known World | 50% | 42% (a coin-flip seat: 33%) |
| Recruit vs two Veterans | 20% | 17% |
| General vs Recruit, Isthmus | 77% | 80% |
| General vs three Veterans, Wide World | — | 37% (coin flip: 25%) |
| Assaults where the reserves are called / the attacker falls back | — | 10% / 4–5% |
| Evenly matched assaults won by the attacker | 58% | 69% |

The last row is the point of the amendment. An attacker with men at home now has a second wave, and a defender needs its dug-in garrison and its neighbours. Walk-ins stay the hook: 8 per game on the Known World (3 seats) and 12.5 on the Wide World (4 seats).

### The imperial re-theme

Everything was repainted as an empire at the height of its power. The new art direction is 18th-century history painting and Age of Sail maritime art in crimson, navy, gilt and ivory (`tools/ludo/v12_content.py`).

- **Commanders.** Grand Marshal Varek, Viceroy Ysolde, Governor Quill of the Company, Captain Oren of the Hussars, Commodore Hask ("the Old Bear"), Admiral Imre and the Chief of Staff.
  - **New portraits.** Every portrait after the first was painted with the first as its style reference (Ludo's style endpoint), so the set reads as one series.
  - **Faces.** New triumphant, furious and defeated faces, all cut out.
  - **Saved setups.** Saved setups pick up the new titles.
- **Voice.** All 87 lines were rewritten for conquest ("Every inch of it is ours for the taking", "Burn their boats!"). This adds 16 new lines: the chief of staff on the opening exchange, reserves, retreat and being cut off, plus every commander's own retreat and reserves calls. The same cloned voices speak them.
- **Music.** New tracks:
  - an imperial anthem for the title
  - a war-council march for planning
  - a full fife-and-drum battle march
  - a cavalry-charge theme for the battlefield
  - a triumphal victory and a funeral march for defeat
- **Sound.** New sounds for the capture fanfare, the walk-in sting, the cannon salute for a fallen empire, the retreat bugle, the reserves' drums, a regiment's hurrah and galloping hooves.
- **The chart.** Every map is dressed as an admiral's chart:
  - a compass rose
  - a gilded cartouche with the map's name
  - ships of the line riding the swell
  - All are placed from the map's own coastline data in the widest open water, clear of land and sea lanes.
- **The table.** Gilded laurel rings with a crown, a wax-seal dial in a baroque rim, gold coins, a silk banner.
- **Other art.** A new title painting (the map room), victory (a star fort's salute), defeat (a burning flagship), battlefields with forts and landing beaches, and the rules plates.
- **Cards.** Now infantry, cavalry and artillery, with a crowned wild card. The rules are unchanged.
- **Every flag is invented.** One defeat painting came back flying something close to a real-world flag, and it was regenerated.

### Living portraits

Every commander and the chief of staff breathe at rest and move their mouths while speaking. They react with the emotional face first, then talk for the rest of the line.

- **No clipping.** Each loop was generated at the portrait's exact size and position ("true size"), so frames never crop or shift. The worst drift was 2.8 px on a 1024 px frame.
- **No reset.** Each loop was generated to end on its first frame, and that duplicate frame is dropped when packing. If the step from the last kept frame back to the first is still larger than any step inside the loop, the loop plays back and forth instead (one loop, Imre's idle). `tools/ludo/pack_anims.py` checks and decides this for every sheet.
- **Smooth.** Frames crossfade at display rate, and switching between breathing, talking and a mood fades over a fifth of a second.

### The battlefield, alive

- **Soldiers.** New tin soldiers on a shared padded canvas, so smoke and falls have room and every sheet lines up.
  - They march in from their own edge, breathe (a ping-pong idle, so there's no seam), and fire.
  - The volley plays raise, aim, fire, then shoulder arms. Before, the figure snapped back to its stance.
  - They topple stiffly backwards when hit, drawn in code. Ludo's generated fall flipped the figure upside down and was unusable.
  - They turn and march off when you fall back, colours and all. Reserves march up behind the line.
- **Big calls.** "RESERVES! +9" and "FALL BACK!" across the field, with the drums, the hurrah or the bugle.
- **Smoke.** Powder smoke is now soft layered clouds instead of flat grey discs.
- **Names.** Long titles shrink to fit under the ring.

### Fixed

- **Probes muted the game.** The screenshot probes mute audio in memory, and a settings save during a probe wrote that into the player's own settings file. The game could start silent. Settings now have a `persist` switch the probes turn off. This machine's music, effects, ambience and map view were restored to their defaults.
- **The input probe on a Retina screen.** It now converts its clicks through the viewport's transform. The game itself was always right.
- **The generator.**
  - `ludo.py` is version-aware: an asset whose prompt changed is rebuilt even though its file exists.
  - Anything built from it waits for the new version, so a re-themed face is never edited from the old portrait.
  - Ledger writes are locked across processes.

### Tools

- `tools/sheet_tool.gd`: spritesheet checks (edge contact, drift, loop seam), packing, padding and contact sheets.
- `tools/ludo/pack_anims.py`: turns the animation masters into game sheets. The masters live in `assets/raw`, not in git; `--fetch` re-downloads them.
- `tools/shots/calls.gd`: the battle-calls probe.
- The arena reports how often reserves are called and attackers fall back.
- Ludo credits this pass: about 210, for 154 generations (20 of them animations). The running total is about 410.

## v1.1 — 24 Sep 2026: the feel pass

### Fixed

- **"Forces heading out of a land that gets captured vanish."** The engine was right; the battle replay was wrong. When a dug-in land moved every mobile soldier out, the replay treated the land as abandoned, showing it empty and unowned with its dug-in defenders gone. Across 268 AI rounds the replay disagreed with the engine on 234 land checks. It now agrees on all of them.
  - `tests/test_ai.gd` now checks that the replay matches the engine on every land, every round, on all three maps.
  - `engine/autoplay.gd` now checks army accounting (P2) on every map and seat count, not just the 2-player Isthmus.

### Amendment 8: roll-by-roll battles (the default for new games)

v0.2 made combat one decisive roll so the odds would stay readable. v1.1 adds a volley mode with the same odds, so a battle can be watched and rolled by hand:

> Each volley, both sides roll a die, multiply it by five and add their armies. The lower score loses one army (ties go to the attacker; in clashes and spoils, ties reroll). Fight until one side is gone.

Why ×5: a die worth five armies makes size matter exactly as much as it does in one decisive roll. Whole-number "+1 per N armies" bonuses snowball: even fights drift to 70–80% at large sizes. Measured with `tools/battle_sim.py` and in `tests/test_volleys.gd`:

| Matchup | Decisive | Volleys | Band |
|---|---|---|---|
| 1v1 | 58% | 58% | 55–60 |
| 4v4 / 8v8 / 20v20 | 58–59% | 58–59% | 55–60, stable |
| 6v4 (3:2) | 83% | 86% | ~80 |
| 8v5 | 92% | 91% | high 80s |
| 5v8 | 17% | 12% | ≤ 25 |
| 10v5 (2:1) | 100% | 98% | ~95 |
| survivors, 8v8 / 12v12 | 4.0 / 6.0 | 4.1 / 5.9 | same bloodiness |

The one difference is that tiny defenders fold faster (3v1: 93% instead of 84%). The AI plans with exact volley odds (dynamic programming, `Combat.capture_rate`), and every volley is on the event record, so the battle scene shows the engine's own dice. The decisive roll stays available as a setup option. Saves record which style they were played with.

AI ladder under volleys: General wins 50% against two Veterans (a coin-flip seat would win 33%), Recruit wins 20%, and General beats Recruit 77% on the Isthmus.

### The table, rebuilt around Risk II

- **Full-bleed map.** The side panel is gone.
- **The command bar.**
  - Left: the commander's medallion in a brass ring, with the reinforcements coin.
  - Middle: the advisor's dispatches, with counsel, a running log and *Advisor's plan*.
  - Next to that: the order tally.
  - Right: the big wax-seal dial (SEAL / NEXT / ROLL) with brass coin buttons for View, Rules and Menu.
- **Floating cards on the map.** The land card places itself where it hides none of the neighbors you'll click next. The order card has a strength slider, odds as words, the odds if they reinforce fully, surge, and cancel. Click an arrow's number to edit that order.
- **Commander strip along the top.** It sits in the space the map keeps clear, so it never covers a land. Hovering a commander lights up their lands.
- **Continents you can see.**
  - Heavy region borders with a gold core, plus a band of each region's own color along its outline and coast.
  - Region names painted across the land.
  - A **View** mode (V) that paints the land by region, with each owner shown as a band inside its borders.

### Battles you can watch

- **The battlefield scene.** When a battle involves you, it opens over the map on region-matched terrain (grassland, forest, mountains, desert, snow, coast, ash, moor). Toy soldiers are tinted to each commander, one figure per army (battalions for big stacks). They fire and fall with animated sprites.
- **Rolling.** You press ROLL: three volleys per roll, dice from the event log, each score shown ("Dad 5×4 + 3 = 23 vs …").
- **Controls.** Auto-roll and "Skip battles" are always there. Several fights at one land play back to back.
- **Settings.** Show my battles / every battle / map only, and roll yourself or auto.

### Leaders who react

- **Faces.** Every AI commander has triumphant, angry and defeated portraits (Ludo edits of their originals). The advisor has alarmed and pleased.
- **Voices.** 76 voiced lines from 7 designed voices, using Ludo voice design plus voice cloning, so each character sounds the same in every line. The subtitles and the audio come from one table (`game/data/lines.json`).
- **When they speak.**
  - A greeting as the commanders take their seats.
  - A battle cry when they attack.
  - A cheer or a curse after every engagement, and a flinch for every volley lost.
  - A taunt when they walk into a land you left empty.
  - A farewell card when they fall.
  - A victory line if they win.
- **The advisor now reads the board.**
  - Enemy punches that could land on your lands.
  - Lands that would complete a region.
  - Nearly empty neighbors.
  - Cards to trade, and the final round.
- **Advisor's plan.** It drafts a whole sheet in plain words ("Attack Steppe with 3 from Lantern — likely"), and you can adopt it with one click.

### Tools

- `tools/compile_check.gd` loads every script headless; it catches client compile errors in seconds.
- `tools/ludo/v11_content.py` is the single source for lines and v1.1 asset prompts. `ludo.py` learned image edits, sprite animation, voice design and voice cloning, with lanes that wait on their sources.
- `mapgen` places region labels where they have room, clear of tokens.

## v1.0 — 24 Sep 2026: from kernel to game

The wheel is unchanged: simultaneous commit, attackers vacate, convergence, the fixed queue, the placement cap, and hidden intent on a public map. Combat is still size + 1d6 with ties to the attacker on invasion. v1.0 builds the rest of a game around it.

### New

- **2–5 seats, any mix of humans and AI.** `Setup.deal(map, seats, seed)` deals evenly and leaves the leftovers unoccupied (3.1). Two seats still get the Neutral doorstop (3.9). Player pools are set per map and player count (`pools` in each map file).
- **AI commanders** (`engine/ai.gd`). A heuristic planner reads only the public map. It cashes sets, regroups toward the front, and picks attacks by expected value (region swings, cards, kills, the leader) minus expected losses and the risk of being walked in an emptied origin. It surges breakthroughs, then places for defense and staging. In the final round it goes all in. Hard commanders draft several sheets and play each one out against predicted enemy sheets with invented dice, never the match seed, then keep the best.
  - Arena, Isthmus: Veteran beats Recruit 67%, General beats Recruit 72%.
  - Arena, Known World 3p: General wins 48% against two Veterans, where a coin-flip seat would win 33%.
  - `tests/test_ai.gd`: every AI sheet is legal across all maps and seat counts, and matches are deterministic.
- **Cards** (3.7), on the Known World and the Wide World. They are drawn from a seeded stream, so the deck needs no state on World. The rules follow bible 3.7; see the amendments below.
- **The Wide World**, 30 lands in 6 regions (L4: 28–32 / 5–6). The Heartlands are the rich but leaky center (+5, five doors). Every other region has three doors.
- **Painted geography for every map** (`tools/mapgen`). The rules graph is authoritative: two lands that are not adjacent never share a land border, because a channel is carved between them, and adjacent pairs that don't touch become dashed sea lanes. `mapgen` fails loudly if the geography would contradict the graph.
- **The client:**
  - title, setup and the game table
  - an order sheet with odds as words, which also shows the odds if the enemy fully reinforces
  - the battle cinema with dice, round reports, the end-of-war chart
  - illustrated rules, a scripted tutorial on the Isthmus, and the advisor
  - hotseat cover screens, a planning clock, settings, autosave/continue, music and sound
- **Assets** from Ludo.ai: 42 images and 27 audio files. The prompts are in `tools/ludo/manifest.json`.

### Amendments

1. **Known World: Crest–Silk became Crest–Steppe.**
   - **Why:** Crest–Silk and Haven–Steppe crossed each other in the Eastshore, so one of them had to be drawn as a sea lane running over land. The map would have lied about its own graph.
   - **Effect:** Eastshore keeps three ways in (Peak, Crest and Reef) and still has exactly two frontier lands.
   - **Checked by:** `mapgen known24` reports no crossings, and `tests/test_maps.gd` (west↔east, the northern route, the Southern Rim) still holds.

2. **The opening's two placement passes fold into one sheet with twice the cap.** Bible 3.1 already calls for a second simultaneous pass after a scattered deal. Both passes are sealed before any reveal, so one sheet at 2 × (1 + friendly neighbors) is the same game with half the clicks.
   - **Checked by:** `test_cards.gd` checks the opening cap, and `test_maps.gd` places the full 21 on a Known World 2p deal. With a single capped pass, scattered deals left armies with nowhere to go.

3. **Sets cashed in the same round all pay the table value at lock**, and the counter then advances by the number cashed.
   - **Why:** ordering by seat would pay the first seat less for a simultaneous act.
   - **Checked by:** `test_cards.gd` has two players trading in the same round, and both receive 4.

4. **An eliminated player's hand goes to whoever captured their last land**, meaning the latest capture of one of their lands in queue order (3.1). If the last land was only emptied, the hand is discarded. `test_cards.gd` covers this.

5. **Hand limit: at 5 cards you don't draw.** There is no forced cash. The sheet warns, and five cards always hold a set (proved in `test_cards.gd`).

6. **Neutral leftovers can be deeper than 1** (`neutralLeftoverArmies`). The Wide World 2p uses 2, so ten Neutral lands aren't free walk-ins.

7. **Game length is a setup option.** The default is the map's rounds: 5 for the Isthmus, 8 for the Known World, 10 for the Wide World. Short (×0.75), long (×1.5) and conquest (no limit) are also available. Domination at 80% still ends the game early.

### Bands after v1 (arena, `tools/arena.gd`)

| Map / seats | Rounds (median) | Early ends | Walk-ins per game | Even-fight attacker win |
|---|---|---|---|---|
| Known World, 5 AI | 8 | 1/30 | 11.4 | 64% |
| Wide World, 4 AI | 10 | 2/30 | 12.1 | 58% |
| Wide World, 5 commanders | 10 | 2/30 | 16.5 | 52% |
| Known World, 2p + Neutral | 7 | 28/40 | 3.5 | 55% |

Walk-ins, the game's hook, happen many times a game on the full maps. Two-player Known World often ends in domination before round 8. Nothing needs changing for v1, but watch it.

### Fixed while building

- The cinema's replay ignored that dug-in defenders absorb losses first, so it could show the wrong count on a held land (`game/view_events.gd`).
- The `.mp3` that Ludo sometimes returns is really a WAV. The generator now trusts the bytes.
