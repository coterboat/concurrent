# v2.7 voices lane: rivals who remember

The six commanders had voices, faces and temperaments, and no memory. Now a rival who has cause says so as his
columns set out against the one who gave it, once; two rivals with a feud have words the table overhears, and
the other answers; a capital taken back is said; a rival's region, a rival's fall, the comeback, the last stand
and the war's last round each get their moment; a rival you have met greets you by your record against him; and
the claim to the war (rules 24's Capital war and Secret orders) is the tensest round, told as one. Display only:
nothing here changes a war's outcome or its hashes.

## What's built

1. **Grudges, spoken** (`game/core/banter.gd`, staged by `game/ui/table_talk.gd`). As the orders open, the one
   rival with cause who is *marching on the one who gave it* speaks: you sit in his capital (`grudge_capital`),
   walked into a land he'd left bare (`grudge_walkin`, for 3 rounds), broke his region (`grudge_region`, 4
   rounds). He must still hold what he took. One grudge a round; a line once a war (twice when it has two sets
   of words; a line the voice queue drops isn't spent). It reads `session.feuds()` and `history[i]["story"]`
   (contract 2: the rules lane's M1, the numbers the rivals plan by), and only a session without them (an old
   build) falls back on the same facts worked out of the round's events (`Moments.offences`). **In a war for
   points (Standard, the war Dad plays) the rivals plan as v2.6's did** (the rules lane's call: their lean cost
   Standard its close finishes), so there his march is the deed: he speaks on the round his orders go for the
   one who hurt him (`session.rivals_lean()` is false, `grudge_of` empty). **Where the rivals plan by their
   grudges (rules 24: a Capital war, a war of Secret orders) the grudge he speaks of is the one his plans
   leaned on** as that round's orders were sealed (`session.grudge_of(pid).on`: his hottest feud, and only
   against a rival who stands level with him or higher), and his own orders march on that rival. `Banter.acting_on(s, pid)` reads it a round on, from the
   story up to the round before and the board as the round opened, exactly what `session.brain_of()` handed
   `Ai.plan` (`grudge_of` itself reads the war as it is now). A rival far above the one who hurt him leans on
   nobody and says nothing, though he marches on him; a posting's staged round says nothing either. A quarrel
   between two rivals follows the same rule. Under rules 23 (old saves) his march alone is the deed, as in a
   war for points. (`Banter.leans(s)` is `s.rivals_lean()`.)
2. **Quarrels overheard.** When a rival marches on another who has hurt him (heat 2 or more: lands, a broken
   region, a capital) the table hears it, every other round at most: "To Hask: You are on my ground. Get off
   it." and Hask answers once the first line has been heard. Two bubbles never sit on each other: the first
   gives way.
3. **Revenge.** A rival who takes the capital of the one who took his says so in place of his usual crowing;
   one who marches back into his own lost capital says it too. Ours taken back: the advisor (`capital_back`).
4. **The turns that passed in silence** (all detected in `moments.gd` as pure functions of events and history):
   - *a rival completes a region*: the report has a beat of its own (its lands lit, what it pays, the flag's
     snap), he has his word, and the advisor says once what a rival's region means; the round's report has
     the line ("Commodore Hask holds all of Crownlands: +4 recruits every round."), and a broken hold too.
   - *a rival falls*: after his last words, the rival with the hottest feud with him (else the one who
     finished him) has a view (`rival_out`); when it's you who falls, the one who finished you (`finisher`).
   - *the comeback*: last at the halfway mark, leading now. A fanfare, his word (or the advisor's,
     `comeback_us`, when it's yours), and the report says "Last at the halfway mark, first now."
   - *near-defeat*: down to your last 2 lands (from 4 or more). The report says so, and the next round opens
     on a LAST STAND banner, a drum, and the advisor (`last_lands`) in place of his remark on the standings.
   - *the war's last round*: the report's reveal says "The war's last orders" ("The last round. Only land
     counts when the smoke clears."), a drumroll, the advisor's own word (`final_reveal`) and the leading
     rival's (`last_round`).
5. **A greeting that knows the last war** (`intro.gd`). From `Career.versus(ai_id)` (contract 3): he beat you
   last time (`greet_victor`), you beat him (`greet_beaten`), or a lopsided score between you over 3+ wars
   (`greet_ahead` / `greet_behind`, every other meeting so the last war keeps its word). The card shows the
   record under his name ("Met once before: you lost.", "5 wars between you: you won 4, lost 1."). A first
   meeting, or a game without the record lane's `career.gd`, keeps today's greeting.
6. **Lines with no voice yet.** 132 new sets of words under 97 keys, in `lines.json`, listed under its new
   `"unvoiced"` while a take of theirs has no voice (since 11-26 only two of Ysolde's). Such a line shows its bubble (over the advisor's head, whose face has none) and holds the
   floor for a reading time (1.8 to 6.5 s by its length), in silence: the voice queue's rules stand around it
   (a line the game starts waits for it, is dropped after 5 s, Space skips it), and the report, the
   battlefield and the seat cards wait for it as they would for a voice.
7. **The voices**, from a review batch: 163 of the 165 lines speak now (Claude's picks, on Alex's word; see "The kept takes").
8. **The round's report** (`recap.gd`, from the review of Dad's first hour: "the report says who, never why").
   His own lines come first: his triumphs (a region won, his walk-in, a capital taken) larger and in gold, then
   the lead changing hands, then the rest of his round, then the others' moments, then the others' fights. His
   fights say how many against how many ("Captain Oren beat your column on the road between Ridge and Mill, 8
   against 9."; "You held Quarry against Captain Oren, 5 against 3."), a land he lost reads as his loss and in
   red ("Governor Quill took Dune from you, 8 against 3.", where it used to say "Governor Quill captured Dune"
   in Quill's colour), his walk-in is "Walk-in! You marched into Docks while Captain Oren was away.", and his
   region is "You hold all of Southshore! +2 recruits every round." (it was only grey log text). The round's
   best quip closes it, quoted: “Ha! A whole capital! With a palace!”  — Captain Oren (the most telling kind
   of line said in the round's report; never a greeting or chatter).
9. **The ending:** once the war is over no commander's bubble is drawn (Oren's sat over the ending's
   headline); a line already queued is still heard.
10. **`audio.gd`'s queue** keeps a waiting line's owner by its id: a line queued by a screen since freed (the war
    left mid-line) is dropped without touching the freed object (the "slot >= slot_max" noise).
11. **The claim** (rules 24: a Capital war's crowns, a Secret order done and revealed), told like the last stand:
    - *the report says it*, large, beside the lead: "Grand Marshal Varek claims the war with 3 of the 4 crowns.
      Take one back next round, or it's over." / "Grand Marshal Varek's orders are done, and revealed: Two
      Regions, to hold all of Crownlands and one more region. Break them next round, or it's over." His own is a
      triumph in gold ("Dad claims the war with 3 of the 4 crowns! Hold them through the next round to win it.").
    - *the claimant has his word* as the report comes up (`claim_crowns` / `claim_orders`), with a drum.
    - *the next round opens on it* (`table_talk.claim_at_hand()`): a banner, two short lines because it is up
      for two seconds ("BREAK THE CLAIM" / "Varek holds 3 of the 4 crowns" / "Take one back this round, or the
      war is lost"; "HOLD THE CROWNS", "HOLD YOUR ORDERS" for his own), a drumroll, and the advisor saying what
      must be done (`claim_crowns_them`, `claim_orders_them`, `claim_crowns_us`, `claim_orders_us`). It comes
      before anything else the advisor would say as the round opens, the last round's word too (a claim made in
      the second-last round is held or broken in the last). Once a claim for each commander at the table.
    - *a broken claim*: a rival's brings the advisor's relief (`claim_broken_them`) and a fanfare, then the
      claimant's word (`claim_lost`); broken by his own hand, the report's triumph ("Dad broke Grand Marshal
      Varek's claim! The war goes on."), by another, relief in green. His own broken: the rival who broke it
      tells him (`claim_breaker`), then the advisor (`claim_broken_us`), and the report in red. Who broke it is
      the story's `claim_broken` fact (else the first to take a land of his).
    - *what the table has told*, for others who would show a claim (the war lane's plate stays quiet when the
      stage has told it, so the table hears it once): `table_talk.told_claim(me, pid, since) -> bool` (has the
      commander at the table `me` been told of pid's claim, the one standing since round `since`: a round
      opened on it) and `table_talk.told_broken(pid) -> bool` (was pid's claim told as broken in the round
      being told: the report says it whatever the voices manage). The record is kept in `banter.gd`
      (`claims_told`, `broken_told`); `table_talk._claims_told` still reads, for the old reader.
12. **"Choose our capital"** (the review of Dad's first hour, finding 8: "name" read as typing one). At an
    ordinary war's deployment the advisor's card (`counsel.gd` `advice()`, its one capital line) now reads
    "Choose our capital, Commander. I have marked Lantern with the crown, deep in our lands. To move it, click
    another of our lands and choose 'Make this our capital'. It pays two recruits a round and fights like a
    fortress." (the first lane's words, with "click" as the game says it everywhere else and the move in its
    own sentence). **The voiced line stays as it is:** what he speaks with the card is `capital_choose`, voiced
    since v1.8, and its two takes never said "name" ("Choose our capital, Commander. Somewhere safe, somewhere
    central. It pays well, and it fights hard." / "Every empire needs a seat of government. Pick ours
    wisely."): the words on the page and the takes still agree, so no new take.

## The kept takes (11-26: Alex's "Install Claude's picks, I review after")

Every line of `v27v_voices` got one take, or none, and the batch's own Install put them in the game: **163 lines speak (80 first takes, 83 second), 2 stay words without a voice.** The batch and every take not chosen are where they were (`review/v27v_voices`, gitignored), and each verdict is in its `review.json` as an accept marked `"by": "claude"`, with no note, so the lessons' notes stay Alex's. Overturn any of them in the table and press Install: `el_v27v.py --pick` never touches a verdict already given. The picks and their reasons are also `review/v27v_voices/claude_picks.json`, and each take's chip in the table says how it measured ("Claude's pick · ends -3.4 st").

**How they were chosen** (no ears here, so these measures stand in for them):

- **The words, heard back.** Every take went through ElevenLabs speech-to-text (`scribe_v1`, word timings). No take drops, adds or changes a word. The only differences are the ear model's spellings (favor, harbor, capitol, around for "a round", anyone for "any one") and sound-alikes ("won"/"one", Oren's "Shan't" heard as "chant" in both takes), plus Hask's "Ha ha!" heard as a laugh. One exception decides a line: Hask's second `claim_lost` says "Ah" for "Argh".
- **The close** (`tools/ludo/voice_measure.py`, the redo's own measure: the last 350 ms against the line, in semitones). Lower wins for every voice, most for those the cast table wants falling, cold or measured (Varek, Ysolde, Imre, Quill, the advisor), least for the two who shout (Oren, Hask). It is measured against **the lines Alex has already kept in that voice**: Varek's end below +0.7 st nine times in ten, Ysolde's +0.3, Imre's +0.6, Quill's +1.5, the advisor's +1.6, Oren's +1.7, Hask's +0.9.
- **The pauses**, from the word timings. Every `...` has its air (0.38 s at the least; PROMPTING.md rule 1). A stop of 0.2 s or more where the words have no mark counts against a take (Quill's "odd mid-line pauses").
- **The pitch**: the take's median against the voice's own kept lines (higher counts against Varek, Ysolde, Oren and the advisor: "low and cold", "no Disney-prince brightness"); a pitch that swings past 14 st is a broken take (vs_casting's junk test: Quill's second `retort`); Varek's slower take wins a near tie ("rushed pacing").
- **A near tie** (no measure apart) goes to the livelier reading (the pitch moves more), Varek's to the steadier. The measures can't hear feeling, the commonest note there is, so Alex's ear may well overturn some of these.

**Left without a voice** (words and a reading time, as before; their takes are in the batch):

- `ysolde.grudge_walkin` ("You walked into my province as if it had no owner. It has."): both takes end rising (+2.1 and +3.3 st) where Ysolde's close should fall: the lines kept in that voice end below +0.3 st nine times in ten.
- `ysolde.region` ("Every province of it flies my banner. As it should."): both takes end rising (+7.2 and +6.9 st) where Ysolde's close should fall: the lines kept in that voice end below +0.3 st nine times in ten. Ysolde's `region` still speaks: the game draws only takes that have a voice, so her second set of words ("The whole region. *Mine*. Mark it on your maps.") is the one heard.

**Listen to these first** (chosen, but their close rises past what that voice usually keeps; for Oren and Hask a shout's rise may be just right): `varek.grudge_capital`, `varek.revenge`, `varek.region`, `varek.finisher`, `varek.quarrel`, `oren.greet_ahead`, `oren.grudge_capital`, `oren.finisher`, `oren.claim_lost`, `hask.grudge_walkin`, `hask.region_v2`, `hask.comeback`, `imre.rival_out`, `imre.rival_out_v2`, `imre.last_round`, `imre.claim_lost`.

**Every pick** (t1 = the take the batch shows first, t2 = `.takes/<name>.t2.mp3`):

*Varek*
- `greet_victor`: t1, ends lower (-5.2 st against -1.8)
- `greet_beaten`: t1, lower, nearer the voice's own lines (-4.1 st against -2.9)
- `greet_ahead`: t2, lower, nearer the voice's own lines (+1.9 st against +2.8)
- `greet_behind`: t2, no stray pause (the other stops 0.34 s between 'i' and 'am'); more air at the '...' (1.10 s against 1.02)
- `grudge_capital`: t1, ends lower (+1.4 st against +2.1) *(listen first: its close rises (+1.4 st))*
- `grudge_walkin`: t1, ends lower (-3.4 st against -2.4)
- `grudge_region`: t2, ends lower (-4.7 st against -3.5)
- `revenge`: t2, its last word comes down (the other's keeps rising) *(listen first: its close rises (+1.7 st))*
- `revenge_v2`: t1, a near tie; the steadier reading
- `region`: t2, a near tie; the steadier reading *(listen first: its close rises (+1.3 st))*
- `region_v2`: t2, a near tie; the livelier reading (pitch moves 10.0 st against 8.6)
- `rival_out`: t1, ends lower (-1.0 st against +0.0)
- `rival_out_v2`: t2, ends lower (-1.3 st against -0.7)
- `finisher`: t2, ends lower (+0.8 st against +1.3) *(listen first: its close rises (+0.8 st))*
- `comeback`: t1, ends lower (+0.4 st against +1.0)
- `last_round`: t2, its close can be measured and falls (-4.4 st)
- `quarrel`: t2, ends lower (+1.4 st against +2.3) *(listen first: its close rises (+1.4 st))*
- `quarrel_v2`: t2, ends lower (-5.2 st against -4.2)
- `retort`: t2, a near tie; the steadier reading
- `retort_v2`: t1, its close can be measured and falls (-5.3 st); lower, nearer the voice's own lines (-0.2 st against +0.8)
- `claim_crowns`: t2, ends lower (-8.2 st against -7.7); more air at the '...' (0.78 s against 0.66)
- `claim_orders`: t2, a near tie on every measure
- `claim_lost`: t2, a near tie; the livelier reading (pitch moves 9.4 st against 8.7)
- `claim_breaker`: t1, lower, nearer the voice's own lines (+0.1 st against +2.6)

*Ysolde*
- `greet_victor`: t2, ends lower (-6.3 st against +0.7); lower, nearer the voice's own lines (+0.7 st against +3.2)
- `greet_beaten`: t2, a near tie on every measure
- `greet_ahead`: t1, ends lower (-4.9 st against -3.0)
- `greet_behind`: t1, a near tie on every measure
- `grudge_capital`: t2, ends lower (-1.4 st against +1.9); lower, nearer the voice's own lines (-0.6 st against +0.5)
- `grudge_walkin`: **none**, words only (above)
- `grudge_region`: t2, a near tie; the livelier reading (pitch moves 9.3 st against 8.6)
- `revenge`: t2, ends lower (-1.5 st against -0.4)
- `revenge_v2`: t1, no stray pause (the other stops 0.44 s between 'now' and 'i')
- `region`: **none**, words only (above)
- `region_v2`: t1, a near tie on every measure
- `rival_out`: t2, ends lower (-3.2 st against -2.4)
- `rival_out_v2`: t2, ends lower (-3.3 st against -1.7)
- `finisher`: t1, ends lower (-1.6 st against -0.8)
- `comeback`: t1, ends lower (-1.0 st against -0.4)
- `last_round`: t1, no stray pause (the other stops 0.24 s between 'take' and 'everything')
- `quarrel`: t1, ends lower (-2.8 st against -0.9)
- `quarrel_v2`: t2, a near tie on every measure
- `retort`: t2, its last word comes down (the other's keeps rising)
- `retort_v2`: t1, a near tie on every measure
- `claim_crowns`: t2, ends lower (-1.3 st against +0.7)
- `claim_orders`: t2, ends lower (-2.9 st against -1.7)
- `claim_lost`: t1, a near tie on every measure
- `claim_breaker`: t2, ends lower (-3.8 st against -3.3); no stray pause (the other stops 0.26 s between 'until' and 'i')

*Quill*
- `greet_victor`: t1, ends lower (-2.6 st against -1.7)
- `greet_beaten`: t2, ends lower (-5.1 st against -2.0)
- `greet_ahead`: t2, a near tie on every measure
- `greet_behind`: t2, a near tie; the livelier reading (pitch moves 13.4 st against 11.5)
- `grudge_capital`: t2, ends lower (-0.4 st against +0.9)
- `grudge_walkin`: t1, ends lower (-4.3 st against -1.6)
- `grudge_region`: t2, no stray pause (the other stops 0.20 s between 'dividend' and 'every')
- `revenge`: t1, a near tie; the livelier reading (pitch moves 11.0 st against 7.7)
- `revenge_v2`: t1, ends lower (-1.0 st against -0.3)
- `region`: t2, ends lower (+0.9 st against +2.1)
- `region_v2`: t2, a near tie on every measure
- `rival_out`: t1, ends lower (-0.9 st against +1.9)
- `rival_out_v2`: t2, a near tie on every measure
- `finisher`: t1, a near tie on every measure
- `comeback`: t2, ends lower (+0.0 st against +2.4)
- `last_round`: t2, a near tie; the livelier reading (pitch moves 11.3 st against 10.8)
- `quarrel`: t1, ends lower (-2.9 st against +3.9)
- `quarrel_v2`: t2, ends lower (-8.0 st against +0.2)
- `retort`: t1, the other's pitch swings like a broken take (15 st)
- `retort_v2`: t1, ends lower (-5.5 st against -0.1)
- `claim_crowns`: t2, ends lower (-3.6 st against -2.6)
- `claim_orders`: t2, ends lower (-3.4 st against -1.7)
- `claim_lost`: t2, ends lower (-5.3 st against +1.6)
- `claim_breaker`: t2, a near tie; the livelier reading (pitch moves 9.1 st against 6.8)

*Oren*
- `greet_victor`: t1, lower, nearer the voice's own lines (-0.3 st against +0.8)
- `greet_beaten`: t1, a near tie; the livelier reading (pitch moves 9.5 st against 8.9)
- `greet_ahead`: t2, a near tie on every measure *(listen first: its close rises (+1.9 st))*
- `greet_behind`: t1, ends lower (+1.1 st against +1.9)
- `grudge_capital`: t1, a near tie on every measure *(listen first: its close rises (+4.0 st))*
- `grudge_walkin`: t1, lower, nearer the voice's own lines (-1.1 st against +0.2)
- `grudge_region`: t1, no stray pause (the other stops 0.20 s between 'you' and 'broke')
- `revenge`: t1, a near tie on every measure
- `revenge_v2`: t2, lower, nearer the voice's own lines (-1.5 st against +1.5)
- `region`: t2, ends lower (+1.6 st against +2.2); lower, nearer the voice's own lines (-0.9 st against -0.1)
- `region_v2`: t1, lower, nearer the voice's own lines (+1.6 st against +2.7)
- `rival_out`: t1, ends lower (-1.4 st against -0.8)
- `rival_out_v2`: t1, ends lower (-2.1 st against -1.5)
- `finisher`: t2, lower, nearer the voice's own lines (-1.0 st against +0.4) *(listen first: its close rises (+2.4 st))*
- `comeback`: t1, a near tie; the livelier reading (pitch moves 10.5 st against 8.2)
- `last_round`: t1, lower, nearer the voice's own lines (+0.9 st against +1.9)
- `quarrel`: t2, ends lower (+1.3 st against +3.0)
- `quarrel_v2`: t2, ends lower (-2.0 st against -1.3)
- `retort`: t2, ends lower (-2.3 st against +2.0); lower, nearer the voice's own lines (-0.3 st against +0.5)
- `retort_v2`: t2, ends lower (+0.9 st against +1.8)
- `claim_crowns`: t2, ends lower (-2.1 st against -0.6)
- `claim_orders`: t1, a near tie; the livelier reading (pitch moves 10.4 st against 8.7)
- `claim_lost`: t1, ends lower (+3.3 st against +4.1) *(listen first: its close rises (+3.3 st))*
- `claim_breaker`: t1, ends lower (-2.7 st against -1.6)

*Hask*
- `greet_victor`: t1, ends lower (+0.2 st against +2.0)
- `greet_beaten`: t2, ends lower (-5.2 st against -0.4)
- `greet_ahead`: t1, ends lower (-2.2 st against -1.5)
- `greet_behind`: t1, a near tie on every measure
- `grudge_capital`: t1, ends lower (-2.8 st against -1.9)
- `grudge_walkin`: t2, no stray pause (the other stops 0.26 s between 'now' and 'i') *(listen first: its close rises (+3.1 st))*
- `grudge_region`: t1, ends lower (-2.0 st against -0.6)
- `revenge`: t1, a near tie on every measure
- `revenge_v2`: t1, ends lower (+0.1 st against +1.4)
- `region`: t2, ends lower (+0.8 st against +2.0)
- `region_v2`: t2, ends lower (+1.4 st against +3.5) *(listen first: its close rises (+1.4 st))*
- `rival_out`: t1, ends lower (-2.8 st against -1.3)
- `rival_out_v2`: t1, ends lower (-5.4 st against +5.1)
- `finisher`: t2, a near tie; the livelier reading (pitch moves 11.1 st against 10.5)
- `comeback`: t2, ends lower (+3.2 st against +3.7) *(listen first: its close rises (+3.2 st))*
- `last_round`: t2, a near tie on every measure
- `quarrel`: t2, ends lower (-3.2 st against -1.2)
- `quarrel_v2`: t2, its close can be measured and falls (-3.4 st)
- `retort`: t1, ends lower (-2.9 st against +1.2)
- `retort_v2`: t1, ends lower (-6.1 st against +3.0)
- `claim_crowns`: t1, ends lower (-3.7 st against +1.5)
- `claim_orders`: t1, a near tie on every measure
- `claim_lost`: t1, the other drops or changes words (r:argh>ah); ends lower (-5.4 st against +4.9)
- `claim_breaker`: t2, ends lower (-3.5 st against -2.1)

*Imre*
- `greet_victor`: t1, a near tie on every measure
- `greet_beaten`: t1, ends lower (-3.2 st against -2.3); lower, nearer the voice's own lines (-2.4 st against -0.7)
- `greet_ahead`: t2, a near tie; the livelier reading (pitch moves 12.1 st against 11.7)
- `greet_behind`: t1, a near tie on every measure
- `grudge_capital`: t2, ends lower (-4.5 st against -3.8)
- `grudge_walkin`: t1, ends lower (-1.5 st against +1.1)
- `grudge_region`: t1, no stray pause (the other stops 0.44 s between 'so' and 'i'); more air at the '...' (1.00 s against 0.90)
- `revenge`: t2, ends lower (+0.1 st against +0.6)
- `revenge_v2`: t1, ends lower (-2.9 st against -1.7)
- `region`: t1, a near tie; the livelier reading (pitch moves 9.3 st against 8.8)
- `region_v2`: t1, ends lower (-2.9 st against -2.0)
- `rival_out`: t1, ends lower (+1.3 st against +1.8) *(listen first: its close rises (+1.3 st))*
- `rival_out_v2`: t2, a near tie; the livelier reading (pitch moves 9.6 st against 6.5) *(listen first: its close rises (+3.0 st))*
- `finisher`: t2, ends lower (-1.1 st against +0.6)
- `comeback`: t2, ends lower (-1.6 st against -0.3); lower, nearer the voice's own lines (-2.3 st against -1.0)
- `last_round`: t2, ends lower (+1.4 st against +2.9) *(listen first: its close rises (+1.4 st))*
- `quarrel`: t1, a near tie on every measure
- `quarrel_v2`: t2, a near tie on every measure
- `retort`: t1, ends lower (-1.6 st against -0.7)
- `retort_v2`: t1, ends lower (-2.6 st against -1.4)
- `claim_crowns`: t2, ends lower (-2.6 st against -1.8)
- `claim_orders`: t2, a near tie; the livelier reading (pitch moves 9.3 st against 8.8)
- `claim_lost`: t1, ends lower (+1.0 st against +1.8) *(listen first: its close rises (+1.0 st))*
- `claim_breaker`: t1, a near tie on every measure

*The advisor*
- `region_them`: t1, a near tie on every measure
- `region_them_v2`: t1, ends lower (-2.1 st against -1.4)
- `region_lost`: t1, a near tie on every measure
- `comeback_us`: t2, ends lower (-0.8 st against -0.1)
- `comeback_us_v2`: t1, ends lower (-1.8 st against -0.1)
- `comeback_them`: t2, ends lower (-1.8 st against -0.2)
- `last_lands`: t1, a near tie on every measure
- `last_lands_v2`: t2, no stray pause (the other stops 0.28 s between 'or' and 'we')
- `final_reveal`: t2, a near tie; the livelier reading (pitch moves 7.7 st against 7.1)
- `final_reveal_v2`: t2, lower, nearer the voice's own lines (+0.6 st against +1.7)
- `capital_back`: t2, ends lower (-1.6 st against -0.1)
- `capital_back_v2`: t1, a near tie on every measure
- `claim_crowns_us`: t2, its close can be measured and falls (-5.7 st)
- `claim_orders_us`: t1, its close can be measured and falls (-5.5 st); no stray pause (the other stops 0.24 s between 'war' and 'is'); lower, nearer the voice's own lines (+1.4 st against +2.2)
- `claim_crowns_them`: t2, ends lower (-5.3 st against -3.7)
- `claim_crowns_them_v2`: t1, ends lower (-2.1 st against -1.2); lower, nearer the voice's own lines (+2.0 st against +2.8)
- `claim_orders_them`: t2, its close can be measured and falls (-5.3 st); no stray pause (the other stops 0.32 s between 'or' and 'the')
- `claim_orders_them_v2`: t1, ends lower (-2.8 st against -0.7)
- `claim_broken_them`: t2, a near tie; the livelier reading (pitch moves 8.8 st against 7.4)
- `claim_broken_them_v2`: t2, ends lower (-1.3 st against -0.3); lower, nearer the voice's own lines (+2.5 st against +3.4)
- `claim_broken_us`: t2, a near tie; the livelier reading (pitch moves 5.1 st against 4.3)

## Evidence

- **`v113` on the rewritten report (11-27, `v27` at 5856f3c):** the probe read each report line as a pair
  (`l[1]`), and lines are `{icon, text, rank…}` now. It reads the report off the screen instead (`_report_says`:
  `show_round()` with the events, every label on it), so each v1.13 fact is about what the table reads. Its
  hand-built events now carry the numbers a real round's do, because the new report gives each fight's
  numbers ("0 against 0" before). It checks them too: "held Vaneholt against Dad and Commodore Hask at once, 9
  against 5 and 4", "Commodore Hask held Vanehead against Dad, 4 against 6 (2 fell back to Vanefell)", "Dad beat
  Grand Marshal Varek's column on the road between Vane Tor and Vaneholt, 5 against 3", and B-005's "beat your
  column on the road between The Gate and Ridge, 6 against 4". Nothing v1.13 said is gone. One more old shape
  in it wasn't mine: v2.7's `battle_theater.gd` puts "Decided, against N% odds." on the line under the bar
  (`_bar_odds` → `_score`), not on the bar's edge, so the upset fact reads it there (on screen: "Decided, against
  8% odds."). Probes `v113` **ok, 36 facts** and `v27v` **ok, 60 facts**. No other older probe or tool reads
  `recap._lines`, `Moments`, the faces, the greeting or the voice queue by an old shape (the tests' `Moments`
  and `Recap` calls are on functions whose shape didn't change).
- **The lean only in the two new wars (11-26, on the rules lane's change):** `tests/test_v27v.gd` **83 passed, 0
  failed**. Standard: Varek speaks his grudge on the march with `grudge_of` empty and `rivals_lean()` false; the
  same far-beneath march that is silent in a Capital war is spoken in a war for points and under rules 23; a
  quarrel is had and answered. A Capital war and Secret orders: the grudge spoken is the one `grudge_of` names
  (Dad, heat 3.2), a quarrel's rival is the one it names (Hask), and Dad far beneath is left unsaid. Seven AI
  wars: 9 grudges spoken on the march in the three wars for points (`grudge_of` named nobody in 54 rivals'
  rounds), 6 in the four Capital and Secret-orders wars (every one of 51 rivals' rounds matching `grudge_of`, 22
  leaning on someone). `./scripts/check.sh` **ok** (with the other lanes' current tests: test_v27 90 s, test_v27r
  73 s, test_v27t 30 s). Probe `v27v` **ok, 60 facts, 17 shots**: in a war for points Varek's own AI-planned
  orders march on Dad, `grudge_of` is empty, and he speaks of it; in a war of Secret orders, silent when Dad is
  far beneath, and with Dad level the grudge `grudge_of` names (Dad, heat 4.0, lean 0.25) is the one spoken.
- **Two timing faults the kept takes showed, fixed (11-26):** a commander's next words were hidden early when his
  last bubble's fade-out was still running (`leader_face.gd` keeps its fade and stops it for a new line; the
  probe's quarrel now always takes Varek's short line, so Hask's answer comes up over his and he gives way); and
  the advisor's word after a rival's region was dropped by the voice queue (5 s) behind Hask's 5.8 s line
  (`table_talk.gd` brings the advisor in a second before the region line ends, and a quarrel's answer likewise
  near the end of the first line, by `Audio.voice_left()`; the probe forces Hask's longest line and the advisor
  follows it).
- **With the kept takes in (11-26):** `tests/test_v27v.gd` **79 passed, 0 failed** (26 s): a new line is on the
  waiting list exactly while a take of it has no voice (125 of the 127 new keys speak; the two that don't are
  Ysolde's). `./scripts/check.sh` **ok** (compile, tool tests, test_match, test_properties, test_v24, test_v27,
  test_v27r, test_v27t, test_v27v, test_view_events). Probe `v27v` **ok, 58 facts, 17 shots** (117 s): Ysolde's
  `grudge_walkin` (no voice) shows its words and holds the floor 4.6 s in silence; Hask's `grudge_walkin` (now
  voiced) started meanwhile waits, its words not up and nothing playing, and is spoken (its mp3) when the silent
  one has had its time; a line kept waiting past 5 s is still dropped; the advisor's line with no voice puts its
  words over his head, and his `last_lands`, now voiced, is spoken with nothing over it (6.7 s). The scene picks
  its silent line from the waiting list, so it holds whatever Alex keeps.
- `tests/test_v27v.gd`: **78 passed, 0 failed** (`tools/test_one.gd`, 30 s), on the rules lane's final engine
  (rules 24). New in this pass: the grudge is the one `grudge_of` names; a grudge he doesn't act on (Dad far
  beneath him) goes unsaid though he marches; under rules 23 the march alone is the deed; the claim's report lines
  word for word (a rival's, his own, an order revealed, every kind of order, broken by him, by another, his own
  broken), who broke it, the claimant's, breaker's and broken claimant's words once a war; and **seven whole wars**
  (three Standard, two Capital wars, two Secret orders, known24, Dad's seat played by his counsel) where **every
  rival's grudge, round by round, as the table reads it matches `session.grudge_of` recorded as his orders were
  sealed (105 rivals' rounds, 49 of them leaning on someone)**, every grudge or quarrel spoken is that one and he
  marches on him, and 6 claims made and 1 broken each have their line. Earlier, on the rules lane's real `story` and
  `feuds()` and the record lane's real `career.gd`: the detectors (region won/broken, the fallen and who finished
  them, the comeback, the last lands, the last round, the round's offences), the greeting by record (a stand-in
  and the real `Career.versus` on a record file of the test's own), the table's memory (never twice, one grudge
  a round, a quarrel answered, a dropped line unspent), the report (his triumphs first, his fights with numbers,
  his lines before the others', the best quip quoted), three whole AI wars on known24 (every region won is held,
  every fallen commander out, nobody repeats himself), and the reading time.
- `./scripts/check.sh`: **green** on the rules lane's final engine (tool tests, compile 121 scripts 0 failed,
  test_match, test_properties, test_v24, test_v27, test_v27r, test_v27t 70, test_v27v 78, test_view_events).
  (My copies of the tour lane's files were stale against the new `session.gd` at first: refreshed from `v27`,
  `test_v27t` passes.)
- Probe `v27v`, this pass: **ok, 57 facts, 17 shots** (54 on the first run, then 3 more: the deployment card says "Choose our capital", and the table's `told_claim` and `told_broken` after the real flow). New facts: Dad far beneath Varek,
  `grudge_of` empty, Varek marches on him and says nothing; Dad level with him, `grudge_of` = {on: red, heat 4,
  lean 0.25} as round 4's orders are sealed, **Varek's own orders, planned by `Ai.plan` with `brain_of`, march
  on Dad's lands**, and the grudge he speaks is to the one `grudge_of` named; the quarrel with his plans leaning
  on Hask; the claim (the report's first line, large; his word; BREAK THE CLAIM and the advisor's
  `claim_crowns_them`; once a claim; broken: the advisor's relief, his word, the report's triumph; Secret
  orders: the order revealed on the banner, the advisor's `claim_orders_them`; ours broken: the breaker and the
  advisor), and the longest claim banner fitting at 1440×900 and at Large.
- Probe `v27v` (`./scripts/probes.sh v27v`): **ok, 43 facts, 13 shots** (looked at, 1440×900 and Large
  1252×783): the silent line (its words, its reading time, the queue around it, dropped past 5 s, a line queued
  by a face since freed dropped quietly), the advisor's words over his head, the greeting by the service record
  (Varek "won the last one", Imre four wars down, Hask a first meeting), the grudge (once a round), the quarrel
  and its answer (bubbles giving way), a capital for a capital, a rival's region (the report's beat, the line),
  a rival's fall, the report (his triumphs first, his fights with numbers, the quote), the comeback, the last
  stand (once), the last round, never twice, everything fitting at Large, no bubble once the war is over. No
  "slot >= slot_max" in its log. Earlier runs: 36 of 38, then 42 of 43; every miss was the probe's own
  sequencing (a scene starting while the last one's lines were still queued, so a line waited past the queue's
  5 s and was dropped, as it should be), fixed by opening each scene on a clear floor.
- Probes that drive my files through the game, on the final code: `v23` (the tutorial played end to end through
  the new report: 46 facts; its round-1 report now reads "You beat Captain Oren's column on the road between
  Ridge and Beacon, 3 against 3." / "Captain Oren held Ridge against you, 1 against 2." / "Captain Oren holds
  all of Southshore: +2 recruits every round." and quotes Oren's "Look at that! Every bit of it, mine!", and its
  ending has no bubble over the headline), `v24f` (the faces: 30), `v26` (the bar at four screens: 73): all
  **ok**; `v25` (45) ok on the code before the report's rewrite.
- The voice batch: **330 takes of 165 lines**, none out of line with its words (0.084 s a character median, no
  take outside 0.55× to 1.8× of it; the 66 claim takes 0.080).
- **The report for a red seat (11-26, the director's pre-walk of the gate's screenshots, `ui/08_recap`).** Dad sits
  red by default, and the report read wrongly for him. Fixed in `recap.gd` (display only: no rules, no replay):
  - His gains were in his seat's colour lightened, the same pink as the loss colour, so "Dad took Cape from
    Captain Oren, 3 against 3." read as a loss. Every line's colour now says what it is to the table, never whose
    seat it is: GOOD for a gain at the table, the loss colour for a loss, parchment for the others'. This covers
    his assault won, his captures, his scramble won (or lost), and Dad taking the lead. A rival's captures and a
    rival's region won were in his seat colour (Quill's green read as a gain), and a rival's last lands in the loss
    colour: now parchment.
  - "Governor Quill took Vale from Dad." had no numbers: a land taken in a melee (or in the spoils after) never
    found its fight. Now each land taken says the numbers of the fight it was taken in, between those two: "Commodore Hask took
    Harbor from Dad, 4 against 3, with Grand Marshal Varek's 2 storming it too." It also stops lending one
    commander's assault numbers to another who took the land after it in the spoils (that bug was there before).
  - A walk-in between two rivals was in the loss colour; now it is parchment unless the land was a seat's at the table.
  - The order: a rival's lead line came before Dad's own fights. Now **Dad's lead (and any claim on the war) stays high,
    above his fights; a rival taking the lead comes right after Dad's own lines, before the others' moments**
    (`Recap.RIVAL_LEAD`; the walk says "your own fights first", and that holds).
  - The claim banner's two sentences (`table_talk.gd` `claim_banner`) have their full stops; at Large they had
    read as one run.
  - `test_v27v`: **90 passed** (7 new: the gains' colour, the lost melee's numbers and the others who stormed it,
    the walk-in and captures in parchment, the rival's lead after his fights and in the loss colour, Dad's lead high
    and a gain, spoils' own numbers, a rival's region in parchment). `check.sh` green. Probe `v27v` gains a scene (`08b_red_report`) whose facts
    read the labels and their colours off the screen, and the banners' facts want the full stops.
- **The advisor's plan says the order card's word (11-26, after the first lane's `OddsSaid`).** His draft read
  "Attack X with N from Y — lock." where the order card says "near certain". `counsel.gd` `explain` now prices
  each attack as `session.odds_into` does (from two lands, two fronts: rules 21), against what the land holds now
  (`expected_defense`), and says it with `OddsSaid.word`, so his word for an attack is the card's. Display only.
  `test_v27v` **93 passed** (3 new: an attack Combat calls a lock is "near certain", as on the card; two fronts in
  the card's word, "likely"; his own plan on a live table, three attacks, each in the card's word and none "lock").
  `test_v27f` 30 passed, `check.sh` green.

## Files

Changed: `game/core/audio.gd`, `game/core/lines.gd`, `game/data/lines.json`, `game/ui/moments.gd`,
`game/ui/recap.gd` (its lines rewritten: milestone 2), `game/ui/cinema.gd`, `game/ui/leader_face.gd`,
`game/ui/intro.gd`, `game/ui/game_screen.gd` (hook lines only, below), `tools/elevenlabs/el.py`.

Added: `game/core/banter.gd`, `game/ui/table_talk.gd`, `tests/test_v27v.gd`, `tools/shots/v27v.gd`,
`tools/elevenlabs/el_v27v.py`, `docs/v27/voices.md`. (Their `.uid` files, when Godot writes them, are mine too.)

**The lean pass (11-26):** `game/core/banter.gd` (`leans()` asks `session.rivals_lean()`, and its header),
`game/ui/leader_face.gd` (the bubble's fade), `game/ui/table_talk.gd` (`_line_secs`, the region's advisor and the
quarrel's answer timed to the line before), `game/core/audio.gd` (`voice_left()`), `tests/test_v27v.gd`,
`tools/shots/v27v.gd`, this note. Copied from `v27` to test on (not mine, don't carry them from here): `engine/ai.gd`,
`engine/autoplay.gd`, `engine/setup.gd`, `engine/victory.gd`, `game/core/session.gd`, `game/core/rules.gd`,
`game/core/career.gd`, `game/ui/chronicle.gd`, `game/ui/medal.gd` (+ `.uid`), `game/tour/tour.gd`,
`tests/test_v27.gd`, `tests/test_v27r.gd`, `tests/test_v27t.gd`, `maps/alps23.json` and its `maps/art/alps23_*`.

**The kept takes (11-26), added by the batch's Install:** 163 voice files and their 163 `.import` files,
`assets/voice13/<who>/<line>.mp3` for the six commanders (24 each, Ysolde 22) and `assets/voice/advisor/<line>.mp3`
(21), 8.66 MB of mp3 (9,081,008 bytes) and 62 KB of `.import`; and `game/data/lines.json`'s `"unvoiced"` now
lists only Ysolde's `grudge_walkin` and `region`. No file that was there before was written: every target was
new, and the advisor's existing lines are untouched. The same Install ran Godot's import, which (4.7.1) also
rewrote 900 other `.import` files, wrote 59 for assets that had none and 45 `.uid` files: not mine, never carry
them. The batch folder `review/v27v_voices/` (gitignored, never committed) holds every take, `review.json` (the
verdicts) and `claude_picks.json`: copy it into the checkout where Alex reviews.

`game/core/counsel.gd`: **one line**, the deployment's capital item in `advice()` (taken from `v27`'s copy,
with the first lane's changes; `lesson()` is theirs). Carry that line, not the file, if theirs has moved since.

Not touched: the `battle_*` files, the
body of `game_screen.gd` `_confirm` (the shell lane's), `tools/ludo/v27v_content.py` (the voices are
ElevenLabs'; see Calls made).

**Copied from the director's `v27` worktree so my checkout compiles and tests on the real thing (not mine, don't
carry them from here):** `engine/types.gd`, `engine/income.gd`, `engine/setup.gd`, `engine/story.gd`,
`game/core/session.gd`, `game/core/career.gd`, `game/ui/chronicle.gd`, `game/tour/tour.gd`, `tests/runner.gd`,
and (this pass, the rules lane's final M1-M4) `engine/ai.gd`, `engine/autoplay.gd`, `engine/map.gd`,
`engine/resolve.gd`, `engine/telemetry.gd`, `engine/victory.gd`, `game/core/rules.gd`, `game/view_events.gd`,
`game/core/tutorial.gd` (the first lane's, which `v27`'s `counsel.gd` preloads), `game/tour/trial.gd`, and my
`tests/runner.gd` copy leaves out `test_v27f`/`m`/`w`, which I don't have,
`tests/test_v24.gd`, `tests/test_v27.gd`, `tests/test_v27r.gd`, `tests/test_v27t.gd`, `tools/shots/v24b.gd`, and
the base files (`CLAUDE.md`, `docs/V27_PLAN.md`, `tools/probe.gd`, `tools/first_war.gd`, `scripts/probes.sh`,
`scripts/shot.sh`).

**`game_screen.gd`, every line I added** (the war lane shares the file):
- `const TableTalk := preload("res://game/ui/table_talk.gd")` beside the other preloads;
- `var talk: Node` beside `var intro`;
- in `_ready()`, before `session.changed.connect`: `talk = TableTalk.new()`, `talk.gs = self`,
  `talk.session = session`, `add_child(talk)`;
- PLANNING branch of `_on_phase`: `else: _standing_remark()` became `elif not talk.planning(): _standing_remark()`;
- RECAP branch: `talk.round_over()` after `_recap_at = …`;
- `_on_beat`: `talk.on_beat(b)` first, and the reveal block now calls `talk.reveal()` (always) and, for a
  table with a human, `_say_once(talk.reveal_key())`, with `_taunt()` only when nobody spoke;
- `commander_says` (the capital's fall) opens with `if talk.revenge(by2, victim2): return`;
- `_show_fallen`: `talk.fallen(pid)` after the face's `react`;
- GAME_OVER branch of `_on_phase` (milestone 2): `talk.war_over()` after `Audio.ambience(false)`.
- PLANNING branch of `_on_phase` (the claim): the chain now opens with `if talk.claim_at_hand(): pass` (a
  comment beside it), so `elif session.is_last_round() and not session.conquest(): _say_once("final", "alarm")`
  and the rest follow as before. That is the only change: a claim must be told on the last round too.

## Calls made

- **The stage is a file of its own**, `game/ui/table_talk.gd`, a Node child of the war table: the plan asks new
  behaviour out of `game_screen.gd`, and `banter.gd` stays free of Nodes (it picks; table_talk stages). It's a
  new file nobody else owns.
- **No randomness.** Which rival speaks is settled by the war's story, its seed and its round (`hash()`), never
  `randf()`: the same war says the same things. (The old taunt keeps its own coin.)
- **A grudge needs a march.** A rival speaks of a hurt only on the round his own columns go for the one who did
  it, and only while he still holds what he took. That's how "what he says is what he does" holds even before
  the rules lane's AI leans on the feuds: the words follow his orders, not the other way round.
- **The grudge replaces the taunt** that round (they'd say the same kind of thing twice).
- **Quarrels every other round at most**, heat 2 or more (two lands, or a capital, or a broken region), and each
  pair once a war. Overheard, so the bubble names who it's for ("To Hask: …"); a line for you needs no name.
- **Last stand = 2 lands, from 4+.** Lower than that and it's already over; a commander who never held 4 isn't
  falling from anywhere.
- **Comeback = last at the halfway mark (by the war's length; half of what's been fought in a conquest), then
  takes the lead alone.** Rarer than a lead change, which keeps its own line.
- **The region beat is in the report** (cinema), not only the recap: it's a moment on the map.
- **The advisor's words with no voice go over his head** (his face in the bar has no bubble, so an unvoiced
  line of his would otherwise be nothing at all).
- **Voices: ElevenLabs v4, not Ludo.** `docs/ASSETS.md`: since 30 Sep the game speaks in the ElevenLabs cast
  (the advisor's own voice cloned, the commanders' designed voices in `cast.json`), and VoiceStudio is the
  Mac's. So the batch is `tools/elevenlabs/el_v27v.py`, and `tools/ludo/v27v_content.py` isn't needed. The
  advisor's new lines use his existing clone (`vPRs4GMamXRxBrbvA41J`), never a new voice.
- **The batch lives in this worktree** (`review/v27v_voices`, gitignored). Its paths are relative: copy the
  folder into any checkout's `review/` to review it there; its Install writes `assets/voice13/<who>/` (the
  advisor's `assets/voice/advisor/`) and takes the line off `"unvoiced"` once all its takes have voices.
- **Spend, this pass:** 66 takes (the 33 claim lines), 4,738 ElevenLabs characters, about **$0.38**; the batch
  is now 330 takes, about $1.57 in all. The key can't read the account (`user_read`), so no balance was checked
  before or after.
- **`el.py` finds the key in the main checkout's `.env.local`** when a worktree has none (never printed).
- **Spend, the picks (11-26):** no new takes. All 330 takes went through ElevenLabs speech-to-text once
  (`scribe_v1`), 26.8 minutes of audio: cents at ElevenLabs' hourly rate for it. The key can't read the account,
  so the exact charge isn't known here.
- **Two lines left without a voice rather than given a rising one.** The bar for "neither take": both takes break
  the voice's close (a voice that should fall rising past what Alex has kept in it, by over a semitone, and still
  rising at the end or leaping over 5 st). Only Ysolde's two meet it. Rising closes that come down on the last word,
  or that a shouting voice (Oren, Hask) can carry, are chosen and listed to hear first.
- **Words changed after the first draft**, by the playbook: the advisor's lines no longer end on "Commander"
  (the cast table: a rising end there); Quill's money word goes last ("cost you *dearly*"); `revenge` is worded
  to fit both of its moments (his own capital back, or a capital for a capital).

- **The report's order** (milestone 2): his triumphs, the lead, the rest of his round, the others' moments, the
  others' fights; within each, the round's own order. "His" is any commander at the table (hotseat: all of
  them). The numbers are the subject's first ("X held Y against Z, 5 against 3": X had 5).
- **Words match deeds by the planner's own numbers** (rules 24). The voices read what the AI planned by, not a
  copy of the rule: `acting_on` hands `Ai.aims` the profile and the heat `brain_of` would have, on the board the
  orders were sealed on; the test proves it equal to `grudge_of` round by round over seven wars. Only the
  grudge he leans on is spoken, and only on a round he marches on that rival.
- **A war for points speaks on the march** (11-26, the rules lane's change: the lean only in a Capital war or
  Secret orders). `Banter.leans` asks `session.rivals_lean()`, so in Standard the first rule stands: a rival
  speaks of a hurt on the round his orders go for the one who did it. That is the path Dad will hear most, so
  the test and the probe now prove it first (Standard: spoken on the march, `grudge_of` empty in every rival's
  round) and the lean in the two new wars.
- **The claim is told in the round's report, on the banner and in the voices only**: the board and the order
  card are the war lane's. No cinema beat of mine for it (a claim is made as the round ends, after the battles:
  the report is where it lands, then the next round's banner).
- **A rival's claim ranks beside the lead** in the report (large, in red) and his own as a triumph: it must
  never sit under "…and N more".
- **The claim comes first as a round opens**, before the last round's own word: "take one back this round, or
  the war is lost" is the more useful thing to hear then. A last stand on the same round gives way to it.
- **Hot-seat:** another commander at the table's claim is a rival's claim for the one planning (each is told
  once). The report calls any human's claim a triumph (it's the table's report).
- **Four new commander lines** (`claim_crowns`, `claim_orders`, `claim_lost`, `claim_breaker`) and six of the
  advisor's: one set of words each, two for the advisor's three that can come round twice in a war. No
  `grudge_claim`: a claim broken feeds the feud (heat 2), and he speaks of the land taken that broke it.
- **The quote is of a line said during the round's report** (from the battles opening to the report), the
  most telling kind (a revenge, a finisher, a grudge, a capital taken… down to a taunt; a greeting, a claim or
  battlefield chatter never). It's kept in `Banter.quips`, which the faces write, so `recap.gd` stays light
  enough for a test to load (`test_v114` does).

## What I need from other lanes

- **rules:** nothing new. `banter.gd` uses `session.feuds()` and `history[i]["story"]` the moment they exist
  (`has_method("feuds")`, and a history entry with `"story"`), and reads `engine/story.gd`'s `feuds()` for a
  commander already out (the session's own list leaves him out). It reads facts of kind `capital`, `walkin`,
  `took` (+`region`), `out`, with `by`, `from`, `land`, `round` (the history index, as `story.gd` does it).
- **record:** `Career.versus(ai_id)` as contract 3 has it, `won`/`lost`/`last` from *the player's* side (`last:
  "lost"` = the rival won). `banter.gd` loads `res://game/core/career.gd` only when it exists and has `versus`.
- **director:** register `tests/test_v27v.gd` in `tests/runner.gd`; the probe is `v27v`; carry the one new
  `game_screen.gd` hook line (above).
- **war lane:** nothing; if you add a beat of your own for the claim in the report, `talk.on_beat` ignores it,
  and my recap line and banner stand beside it. The banner is `gs.phase_banner`, up two seconds.

## What to poke at

- Take a rival's capital, then leave it held: the round he marches on it, he should say so. Once.
- A war of 4+ seats: watch two rivals trading lands for a few rounds; one should tell the other off, and hear back.
- Lose ground until you hold 2 lands: the report says so, and the next round opens on LAST STAND.
- Play to the last round of a Standard war: the reveal reads "The war's last orders".
- Win (or lose) a war against Varek, then start another with him at the table: his card shows the record and
  he greets you by it (needs the record lane's `career.gd`).
- Voices off: every new line still shows its words, and the report still holds for them.
- Space during a silent line skips it, as it does a spoken one.
- Take a rival's capital in a Standard war while you stand level with him: the round he comes for it he says
  so. Then grow far bigger than him and give him cause again: he comes, and says nothing (he isn't leaning on
  you: revenge isn't piling on the weak).
- A Capital war: let a rival make his claim. The report says it, he has his word, the next round opens on BREAK
  THE CLAIM and the advisor tells you to take a crown back. Take one: relief. Make your own claim and hold it.
- Secret orders: when a rival's order is done, the report and the banner reveal it in a few words.
- A claim made in the second-last round: the last round opens on it, not on the advisor's last-round line.

## Every new line, for Alex to read

Each is two takes in the batch; `*stars*` mark a word the voice leans on (they don't show in the bubble).

**The advisor**

- `region_them` (a rival completes a region): One of them holds a whole region now, Commander. It pays every round... until somebody breaks it.  /  A whole region under one flag, and it is not ours. Take one land of it back, and the bonus stops.
- `region_lost` (a rival breaks our region): They have broken our region, Commander. Its recruits stop... until we take that land back.
- `comeback_us` (last at halfway, we lead): Last at the halfway mark, and now we lead. I shall dine out on this for years.  /  From the bottom of the table to the top. I never doubted you, Commander... Well. Hardly ever.
- `comeback_them` (a rival who was last at halfway leads): They were last at the halfway mark, Commander. Now they lead. Somebody stopped watching them.
- `last_lands` (our last lands): We are down to our last lands, Commander. Hold them... Empires have come back from less.  /  Our last lands, Commander. No more clever marches... We hold, or we are finished.
- `final_reveal` (the war's last orders): The last orders of the war. Whatever stands when the smoke clears... is the map.  /  There they go, for the last time. No more rounds to mend a mistake.
- `capital_back` (our capital back): The capital is ours again, Commander. Let them try that twice.  /  Our flag is back over the capital. I never liked it anywhere else.
- `claim_crowns_us` (the round opens on our claim, the crowns): We hold the crowns, Commander. Keep them to the end of this round... and the war is ours.
- `claim_orders_us` (the round opens on our claim, our orders): Our orders are done, and now the whole table knows them. Hold on through this round, Commander... and the war is ours.
- `claim_crowns_them` (the round opens on a rival's claim, the crowns): Those crowns are a claim to the war, Commander. Take one back this round... or the war is lost.  /  One more round on those crowns and the war is theirs. Take one back, Commander. Any one will do.
- `claim_orders_them` (the round opens on a rival's orders, revealed): Their orders are out, and done. Break them before this round ends, Commander... or the war is lost.  /  Now we know what they were after, Commander. Take one land their orders need, and the claim falls.
- `claim_broken_them` (relief: a rival's claim broken): The claim is broken, Commander... and the war goes on.  /  That claim is finished. I believe I can breathe again, Commander.
- `claim_broken_us` (our claim broken): Our claim is broken, Commander. One round from it... We take it back.

**Varek (stoic, falling)**

- `greet_victor` (greeting, he beat you last time): You fell last time, Commander. I was there... I will be there again.
- `greet_beaten` (greeting, you beat him last time): You beat me last time, Commander. I have thought of little else.
- `greet_ahead` (greeting, he leads your record): We have met before, Commander. I keep the count... It favours me.
- `greet_behind` (greeting, you lead your record): You have had the better of me, Commander. Old soldiers are patient... and I am very old.
- `grudge_capital` (marching on you, who took his capital): You are sitting in my capital, Commander. Stand up.
- `grudge_walkin` (marching on you, who walked into his bare land): You walked in while my back was turned. It is not turned now.
- `grudge_region` (marching on you, who broke his region): That region was whole when I held it. I will make it whole again.
- `revenge` (a capital back, or a capital for a capital): A debt repaid. As I said it would be.  /  You took from me. I have taken from you. Remember it.
- `region` (he completes a region): A whole region under one flag. Mine. Dig in.  /  The region is mine, border to border. Next.
- `rival_out` (another rival falls): Another general for the ground. The count goes on.  /  They fought. They fell. That is the trade.
- `finisher` (he knocks you out): A hundred and one. As promised.
- `comeback` (last at halfway, he leads): You counted me out at the halfway mark. Count again.
- `last_round` (the war's last orders): The last round. No prisoners... no excuses.
- `quarrel` (to a rival who took his lands): You are on my ground. Get off it.  /  You took from me. I am coming to take it back.
- `retort` (his answer to a rival): Come, then. I have buried better.  /  Noted. Bring more men than last time.
- `claim_crowns` (his claim to the war: the crowns): The crowns are mine. One more round... and so is the war.
- `claim_orders` (his orders done and revealed: his claim): My orders are done. Now you know them... One round too late.
- `claim_lost` (his claim broken): One round from the war. Noted... It will not happen twice.
- `claim_breaker` (to you: he broke your claim): Your claim is broken, Commander. You were never going to keep it.

**Ysolde (cold menace)**

- `greet_victor` (greeting, he beat you last time): You knelt last time, Commander. You remember how.
- `greet_beaten` (greeting, you beat him last time): You beat me once, Commander. Enjoy the memory... It is all you will keep.
- `greet_ahead` (greeting, he leads your record): The record between us is *mine*, Commander. I intend to keep it.
- `greet_behind` (greeting, you lead your record): You have won more than you have lost against me. I am here to correct that.
- `grudge_capital` (marching on you, who took his capital): You sleep in *my* palace, Commander. Sleep lightly.
- `grudge_walkin` (marching on you, who walked into his bare land): You walked into *my* province as if it had no owner. It has.
- `grudge_region` (marching on you, who broke his region): You broke what was *mine*. Now I break what is yours.
- `revenge` (a capital back, or a capital for a capital): I told you that you would pay. Dearly.  /  You took what was *mine*. Now I take what is yours.
- `region` (he completes a region): Every province of it flies *my* banner. As it should.  /  The whole region. *Mine*. Mark it on your maps.
- `rival_out` (another rival falls): One house fewer. I shall not miss it.  /  Gone. Their lands will learn *my* name.
- `finisher` (he knocks you out): Your war is over, Commander. Kneel.
- `comeback` (last at halfway, he leads): You thought I was finished. I was only waiting.
- `last_round` (the war's last orders): The last round. Take everything. Leave them nothing.
- `quarrel` (to a rival who took his lands): You have something of *mine*. Return it, or I come for it.  /  I did not give you leave to touch *my* lands.
- `retort` (his answer to a rival): Then come and take it. I do not hand things back.  /  Threaten me again when you have the army for it.
- `claim_crowns` (his claim to the war: the crowns): The crowns are *mine*. Take one back, if anyone here has the stomach for it.
- `claim_orders` (his orders done and revealed: his claim): My orders, revealed. Read them closely... You have one round to stop me.
- `claim_lost` (his claim broken): My claim, broken. Remember whose it was.
- `claim_breaker` (to you: he broke your claim): You thought the war was yours, Commander? Nothing is yours until I allow it.

**Quill (a smug clerk)**

- `greet_victor` (greeting, he beat you last time): Ah, a returning customer, Commander. Last time cost you *dearly*.
- `greet_beaten` (greeting, you beat him last time): You cost me a great deal last time, Commander. I have kept the receipt.
- `greet_ahead` (greeting, he leads your record): Our account stands in my favour, Commander. I do keep the books.
- `greet_behind` (greeting, you lead your record): You are in credit with me, Commander. I intend to close the account.
- `grudge_capital` (marching on you, who took his capital): You are trespassing in my counting house, Commander. The bailiffs are on their way.
- `grudge_walkin` (marching on you, who walked into his bare land): You helped yourself to my property, Commander. Here is the bill... It is an army.
- `grudge_region` (marching on you, who broke his region): That region paid a dividend every round. You owe me the arrears.
- `revenge` (a capital back, or a capital for a capital): The account is settled, Commander. In my favour, naturally.  /  Debt collected. With interest.
- `region` (he completes a region): A whole region, bought and paid for. The dividends start at once.  /  Every parcel of it, mine. A monopoly... lovely word.
- `rival_out` (another rival falls): A competitor gone under. Buy up the assets, lads.  /  Liquidated. Such a pity. Who has their lands?
- `finisher` (he knocks you out): Your account is closed, Commander. A pleasure doing business.
- `comeback` (last at halfway, he leads): Written off at the halfway mark... and now look at the ledger.
- `last_round` (the war's last orders): Last round, gentlemen. Close the books in profit.
- `quarrel` (to a rival who took his lands): You are holding Company property. I should like it back.  /  I have an invoice for you. My army will deliver it.
- `retort` (his answer to a rival): Put it in writing. My army will file it.  /  Send your bill. I shall not be paying.
- `claim_crowns` (his claim to the war: the crowns): The crowns are in the Company vault, gentlemen. Offers close at the end of the round.
- `claim_orders` (his orders done and revealed: his claim): The contract is fulfilled. You may read the terms now... They become binding in one round.
- `claim_lost` (his claim broken): My claim, voided? On a technicality! I shall be appealing.
- `claim_breaker` (to you: he broke your claim): Your claim has been contested, Commander... and dismissed. No refunds.

**Oren (a cocky young noble)**

- `greet_victor` (greeting, he beat you last time): Oh, it is you! You lost last time! I remember, because I laughed!
- `greet_beaten` (greeting, you beat him last time): You again! Last time did not count. My horse was tired!
- `greet_ahead` (greeting, he leads your record): The score is mine, Commander! Mother has it framed!
- `greet_behind` (greeting, you lead your record): Yes, yes, you have won more. I was letting you settle in!
- `grudge_capital` (marching on you, who took his capital): That is my capital you are sitting in! Mother chose the curtains!
- `grudge_walkin` (marching on you, who walked into his bare land): You walked in when I was not looking! That is cheating! Probably!
- `grudge_region` (marching on you, who broke his region): I had a whole region! A whole one! And you broke it!
- `revenge` (a capital back, or a capital for a capital): Ha! Got you back! I said I would!  /  Revenge! Somebody write that down!
- `region` (he completes a region): A whole region! All mine! I shall name it after my horse!  /  Look at that! Every bit of it, mine!
- `rival_out` (another rival falls): Oh! One of them is out! And it was not me!  /  Bad luck, old thing! More room for the cavalry!
- `finisher` (he knocks you out): I beat you! Me! I shall write to Mother at once!
- `comeback` (last at halfway, he leads): Last? Me? Look at the board now!
- `last_round` (the war's last orders): Last round! Everybody charge! For the history books!
- `quarrel` (to a rival who took his lands): I say! That was mine! Give it back!  /  You there! Hands off my lands!
- `retort` (his answer to a rival): Come and get it, then! My horse is faster than yours!  /  Shan't! I am not afraid of you! Much!
- `claim_crowns` (his claim to the war: the crowns): I've got the crowns! Enough of them, anyway! Nobody touch anything for one round!
- `claim_orders` (his orders done and revealed: his claim): Orders done! Every bit of them! Now nobody spoil it!
- `claim_lost` (his claim broken): No! I nearly had it! That's not fair... Right. Again!
- `claim_breaker` (to you: he broke your claim): Ha! Not today! I broke your claim! Did everybody see that?

**Hask (salty)**

- `greet_victor` (greeting, he beat you last time): Ha! The little general is back! You sank last time, and I watched you go down!
- `greet_beaten` (greeting, you beat him last time): You! You beat the Bear last time! The Bear has not slept since!
- `greet_ahead` (greeting, he leads your record): The score is the Bear's, little general! Ha! Come and lose again!
- `greet_behind` (greeting, you lead your record): You have had the luck of me, little general! Luck runs out! Ask the sea!
- `grudge_capital` (marching on you, who took his capital): You are in my hall! Drinking my beer! I am coming to break the door down!
- `grudge_walkin` (marching on you, who walked into his bare land): You crept into my harbour while I was out! Now I am back!
- `grudge_region` (marching on you, who broke his region): That whole coast was mine! You broke it, and I will break you!
- `revenge` (a capital back, or a capital for a capital): Ha! The Bear pays his debts! With interest!  /  You took from the Bear! Now the Bear takes from you! Ha!
- `region` (he completes a region): The whole region! Every harbour! The Bear owns the lot! Ha ha!  /  All of it, mine! Pour the beer, lads!
- `rival_out` (another rival falls): Ha! One of them has gone under! A drink for the dead, lads... then we take the lands!  /  Sunk with all hands! I never liked that one!
- `finisher` (he knocks you out): Down you go, little general! Ha! You fought well... for a small one!
- `comeback` (last at halfway, he leads): They said the Bear was finished! Ha! Look who is on top now!
- `last_round` (the war's last orders): Last round, lads! Sink everything that floats!
- `quarrel` (to a rival who took his lands): Oi! That was mine, you thieving dog! I am coming for it!  /  You have been in my waters! Get out, or I sink you!
- `retort` (his answer to a rival): Ha! Come and try it! I eat threats for breakfast!  /  Bah! Bark all you like! The Bear bites!
- `claim_crowns` (his claim to the war: the crowns): Ha! The Bear wears the crowns! Come and knock them off my head, if you can!
- `claim_orders` (his orders done and revealed: his claim): Ha! The Bear's orders are done! Now you know them, little generals! Too late!
- `claim_lost` (his claim broken): Argh! One round! One round from the war! Bah!
- `claim_breaker` (to you: he broke your claim): Ha! There goes your claim, little general! Smashed like a barrel!

**Imre (clipped)**

- `greet_victor` (greeting, he beat you last time): Commander. Last time ended as I calculated... I have not changed the numbers.
- `greet_beaten` (greeting, you beat him last time): You beat me last time. I have found my error... You may not find yours.
- `greet_ahead` (greeting, he leads your record): The record between us favours me, Commander. That is not luck. I checked.
- `greet_behind` (greeting, you lead your record): You lead our record, Commander. A small sample... I intend to enlarge it.
- `grudge_capital` (marching on you, who took his capital): You hold my capital, Commander. I have calculated for how long... Not long.
- `grudge_walkin` (marching on you, who walked into his bare land): You walked into a land I left open. A fair move... Here is mine.
- `grudge_region` (marching on you, who broke his region): You broke my region. It was worth a great deal to me... So I am coming for it.
- `revenge` (a capital back, or a capital for a capital): We are even, Commander... No. I checked. I am ahead.  /  Balanced. As planned.
- `region` (he completes a region): The region is complete. The arithmetic is on my side now.  /  Every land of it. Exactly on schedule.
- `rival_out` (another rival falls): One variable fewer. The problem grows simpler.  /  Eliminated. I had it a round later... Close enough.
- `finisher` (he knocks you out): That is mate, Commander. You lasted longer than I predicted.
- `comeback` (last at halfway, he leads): Last at the halfway mark. First now... I did say the numbers even out.
- `last_round` (the war's last orders): The last round. Every move counts double now... Proceed.
- `quarrel` (to a rival who took his lands): You have something of mine. I have already calculated when I take it back.  /  You took from me. That was a miscalculation.
- `retort` (his answer to a rival): I have seen your plan. It does not work.  /  Your threat has been noted... and discounted.
- `claim_crowns` (his claim to the war: the crowns): I hold the crowns I need. You have one round... I have already planned it.
- `claim_orders` (his orders done and revealed: his claim): My orders are complete, and now you have read them. One round... Use it well.
- `claim_lost` (his claim broken): My claim is broken. An error in my figures... Corrected.
- `claim_breaker` (to you: he broke your claim): Your claim needed one more round, Commander. I did not give you one.

## Words for the CHANGELOG

**The round's report says why** (v2.7, from the review of Dad's first hour). Your own lines come first, your
fights say how many against how many, a land you lost reads as your loss, your walk-ins and regions won are
told large and in gold, and the round's best line from the table is quoted at the foot.

**Rivals who remember (v2.7, the voices lane).** The commanders hold grudges and say so: take Varek's capital
and sit in it, and the round his columns come for it he tells you to stand up. Rivals with a feud between them
have words the table overhears, and answer back. A capital taken back is said, a rival's region gets its moment
in the report, a rival's fall gets the others' view, the comeback (last at the halfway mark, leading now), the
last stand (down to your last two lands) and the war's last round are all told. A rival you've met greets you
by your record against him. A rival speaks of a grudge on the round he marches on the one who gave it; in a
Capital war or Secret orders, where the rivals' plans lean on their grudges, it is the one he is acting on. A claim to the war (a Capital war's crowns, a Secret order done) is told as the
war's tensest round: the report says it, the claimant has his word, the next round opens on "BREAK THE CLAIM"
(or "HOLD THE CROWNS") and the advisor says what must be done, and a broken claim brings relief. 165 new lines,
in the cast's ElevenLabs voices: 163 speak (Claude's picks of two takes each, on Alex's word; he reviews them in
the batch `v27v_voices`), and two of Ysolde's show their words for a reading time until a take of theirs is kept.
The round's report reads true for a red seat (Dad's by default): its colours say what a line is to you (a gain,
a loss, another's), never whose seat it is, so your gains are no longer the loss colour's pink. A land lost in a melee
says how many against how many and who stormed it with the taker, and a rival taking the lead comes after your own fights.
Display only: no rules change, every war replays as before.

## Words for How to Play (shell lane)

In "Capitals" (`howto_screen.gd`, the shell lane's): "After a random deal you name yours at deployment (the
advisor pencils one in; …)" might read "After a random deal you choose yours at deployment (the advisor marks one
with the crown; …)", to match the banner and the advisor.

"**Rivals remember.** A commander you've hurt (taken his capital, walked into a land he left bare, broken his
region) holds it against you, and says so when he comes for it. Two rivals at odds will tell each other so."
