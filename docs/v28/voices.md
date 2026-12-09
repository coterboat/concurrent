# v2.8 the voices lane: the weather's words

Weather is the rules lane's optional rule (rules 25, `engine/weather.gd`): one region a round has a storm (its sea
crossings closed), mud (every border into it holds six, like a pass) or snow (no surge into its lands), known a
round ahead. This lane gives it words: the round report's line, and the advisor's forecast in the advisor's own
cloned voice.

## What the weather stops

Nothing, once the round is fought. The sky over a round is known while its orders are given, and the order card
refuses what the weather forbids (`validate.gd`: a crossing the storm closes, a column over six into the mud, a
surge into the snow). So the report can't name an order the weather undid. It says where the weather touched the
round of a commander at the table:
- **Storm:** his lands at an end of a crossing it closed ("It shut Dad's port at Throne.", or "It shut 5 of Dad's
  ports." past two). v2.8.1: it said "Dad's ships at Throne stayed in harbour.", which read as a loss to a player
  who had ordered no ship anywhere (the play critic on b2a5766).
- **Mud:** his attacks into its lands this round ("Dad's columns into Vale were held to six from each land.").
- **Snow:** his attacks into its lands ("Dad's attack on Pass had no second wave behind it.").

## The round report (`game/ui/recap.gd`)

One line for each region under weather, from the round's `Weather` event (`Types.EVENT_WEATHER`, the round's first
event, `{"weather": [{region, kind}]}`). Each opens on the engine's own headline, `Weather.line(map, w)` (the forecast
plate's words too), and says what it did, `Weather.rule_text` in the past tense:
- "Storm over Midsea: its crossings by sea were closed."
- "Mud in Crownlands: every road into it held six at a time, like a pass."
- "Snow on the Spine: no surge went into its lands."

Where it touched a commander at the table, his sentence follows and the line is his (rank HIS, after his own fights,
since the weather lines are added after the events' lines). Otherwise it is one of the round's moments. Either
way it's in the others' parchment: a hindrance, not a loss. A round with nothing but the weather in it still says
"A quiet round. Nobody lost an inch." The icon is the port for a storm and the pass for mud and snow (there is no
weather icon; if the war lane draws one, the recap can take it).

## The advisor's forecast (`game/ui/table_talk.gd` `forecast()`, `game/ui/weather_said.gd`)

As the reinforcement phase opens, when next round's sky (`session.weather_next()`) will touch a living commander
at the table, the advisor says what it will do. A storm touches him through a land at an end of a crossing it
closes; mud or snow through a land of his in the region or next to it. The forecast plate (the war lane's) names
where; the voice can only say what, because the lines are fixed audio. Once a round. Each kind has two wordings,
and `Banter.can_say` lets a line be said as many times a war as it has wordings, so twice a war a kind at most.

Its place in the chain at the reinforcement phase (`game_screen.gd`): a claim to the war first, then the final
round, round 1's "reinforce", the last stand, then the forecast, and only then the usual remark on the standings.

The words (`game/data/lines.json`, the advisor's, on the `unvoiced` list until a take is kept):

| key | wording 1 | wording 2 |
|---|---|---|
| `forecast_storm` | The glass is falling, Commander. Next round, a storm closes the crossings there... Sail now, or wait it out. | A storm is coming in off the sea. Anything that needs a boat had better sail this round. |
| `forecast_mud` | Rain on the roads, Commander. Next round that country turns to mud... six men to a column, and no more. | Mud by next round, Commander. Every road in there will take six at a time, like a mountain pass. |
| `forecast_snow` | Snow on the high ground by next round, Commander. Whoever goes in there goes in one wave. | The passes will be white by next round. No breakthrough carries on up there... One wave, and that is all. |

By `docs/PROMPTING.md`: an ellipsis where two sentences need air; full stops and no "!" (the advisor doesn't
shout a forecast); no trailing "..."; "Commander"; "breakthrough", the advisor's own word for a surge ("A clean
breakthrough!"); "the glass is falling", the barometer, of the period.

## A rival's word on the weather (`game/core/banter.gd` `weather()`, `table_talk.gd` `reveal()`)

As the orders open, when no rival has a grudge to speak (and it isn't the war's last round), the rival whose voice
the weather sounds like, and who held land under it as the round began, says his word, once a war. One rival a kind,
only where it sounds like him (`Banter.WEATHER_VOICE`):

| kind | who | words |
|---|---|---|
| storm | Hask (the sailor: "salty, loud") | Bah! A storm, and the Bear's ships sit in harbour like ducks in a bath! |
| mud | Oren (the cavalryman and his horse) | Mud! My horse is in it up to the knees! This is not fair! |
| snow | Varek (the old marshal: "stoic, final, downward") | Snow. It will bury someone's army... Not mine. |

Hask and Oren shout, so they keep their "!" (PROMPTING.md rule 2). Varek's falls, with an ellipsis before the
verdict. A war without that rival at the table has no word for that kind; the advisor's forecast still comes.

## Voices

`tools/elevenlabs/el_v28v.py` (batch `review/v28v_voices`): v2.7's `el_v27v.py`, limited to the weather's keys
(`WEATHER_KEYS`), 2 takes each, in the cast's ElevenLabs v4 voices (`cast.json`). The advisor's lines use the
advisor's existing clone (`vPRs4GMamXRxBrbvA41J`), never a new voice. Claude's picks go in and the owner reviews
after (the owner's call on v2.7, carried over by the director for tonight).

**Made (11-27):** 12 takes (6 lines, 2 takes each), 1,178 ElevenLabs characters, about **$0.09**. The key can't
read the account (`user_read`), so no balance was checked. The words heard back (ElevenLabs speech-to-text, `scribe_v1`)
cost a few more credits.

**The kept takes** (Claude's picks, installed by the batch's own Install; each an accept marked `"by": "claude"` in
`review/v28v_voices/review.json`, the reasons in its `claude_picks.json`). They were chosen the way v2.7's were: by
measures standing in for ears. Every take kept every word as heard back. Then the close (the last 350 ms against the
line, in semitones; lower wins for the advisor, whose kept lines end below +1.6 st nine times in ten), the air at
each `...`, and the pitch against the advisor's own kept lines.
- `forecast_storm`: t2, lower, nearer the voice's own lines (+1.8 st against +3.1)
- `forecast_storm_v2`: t1, ends lower (-1.5 st against +0.6)
- `forecast_mud`: t1, a near tie on every measure
- `forecast_mud_v2`: t1, ends lower (-1.2 st against -0.3)
- `forecast_snow`: t1, ends lower (-1.5 st against -0.9)
- `forecast_snow_v2`: t2, ends lower (-3.1 st against -1.9)

The rivals' words, the same way (6 more takes, 348 characters, about $0.03; each in that commander's cast voice):
- `varek.weather_snow`: t2, ends lower (-4.4 st against -1.8)
- `oren.weather_mud`: t1, ends lower (-1.3 st against -0.3)
- `hask.weather_storm`: t1, no stray pause (the other stops 0.22 s between "a" and "storm")

All nine speak; none was left as words. **Spend in all:** 18 takes, 1,526 characters, about **$0.12**. To overturn one, open `v28v_voices` in the review table (copy the folder into
the reviewing checkout's `review/`), change the verdict, and press Install: `--pick` never touches a verdict given.

## The Charge (wave 2)

The Charge is the rules lane's new call on the battlefield (rules 25, off in Standard): one decisive throw with
bayonets settles what is left of a battle. The first-hour lane builds the call and its moment: a run-in of about 1.3 s
(the drum rolls up, the line goes in with the bayonet, the throw comes at the drum's peak). The words and voices are
this lane's.

**The report's line** (`recap.gd` `charge_said`): the rules lane's Invasion event carries `"charge"` only when a charge
settled the battle (`{at, a, d, da, db, pip, fort, w, left, rethrown}`; only the attacker charges, in a single-column
assault, so a melee never has one). Just before the battle's own line, it says who charged, the men left on each side
as the charge went in, and whether it carried or broke:
- "Dad charged with the bayonet at Vale, 6 men left against 3, and carried it." (then "Dad took Vale from Grand
  Marshal Varek, 8 against 4.": the battle's numbers from its start, the charge's after the volleys, hence "men left")
- "Grand Marshal Varek charged with the bayonet at Throne, 4 men left against 5, and the charge broke."

Its colour is what it was to the table: his charge that carried, or a rival's that broke on him, the gain colour; his
that broke, or a rival's that carried his land, the loss colour; between rivals, parchment among the others' lines.

**The barks**, agreed with the first-hour lane (its `docs/v28/first.md`): a bark plays at the start of the run-in, over
the drum, on the voice path (subtitles show), and the throw is timed by the run-in, not by the line, so no battle gets
longer. Hard cap 1.3 s. Every take is trimmed to 0.12 s after its last word (a 40 ms fade) and measured:

| key | words | heard when | length |
|---|---|---|---|
| `advisor.charge` | Charge! / At them, lads! | the player's own click of Charge (urgent, cutting in) | 0.82 s / 1.24 s |
| `hask.charge` | Over the rail! | his front charges | 1.30 s |
| `oren.charge` | Tally-ho! | his front charges | 0.98 s |
| `varek.charge` | Forward. | his front charges | 0.88 s |
| `advisor.charge_offer` | The bayonet, Commander. One throw settles it... win or lose, all of it. | once a war, as the call's buttons first offer Charge (the battle is waiting on the player: it holds nothing; never under auto-roll) | 6.08 s |

Only the commanders it sounds like have a bark: Hask (a boarding party, "over the rail"), Oren (the cavalryman's
"Tally-ho!"), Varek (one stoic word). Quill would never; Ysolde and Imre go in to the drum alone. The first wordings
ran long ("Fix bayonets! Charge!" 2.4 s, Varek's "Bayonets. Forward... and do not stop." 3.8 s) and were cut to fit.
The advisor's shout sits higher than his measured lines (+5 to +8 st): it's a shout, the one place the cast table's
"dry, measured" gives way.

**Spend:** 30 takes in all (the long first wordings, the short ones, 3 takes each for the barks), 633 characters,
about $0.05. Picks by the same measures, plus the cap: Hask's best reading (t2, level close) ran 1.32 s and was
trimmed 0.02 s more to 1.30 s, over his t1 (rising, its pitch swinging 13.6 st).

## For the other lanes

- **The tour lane's five Far Postings briefings** (its LEG2 in `game/tour/tour.gd`): read against PROMPTING.md and
  voiced into `review/v28t_far_briefings` (`tools/ludo/v28t_content.py`, the tour lane's `v27t_content.py` limited to
  LEG2, the tour lane's to keep), in the advisor's own ElevenLabs clone, 3 takes each, 15 takes, 2,670 characters,
  about **$0.21**. **Generated only, nothing installed, no verdict given**: the Road's spoken briefings wait on Alex's
  own word. Claude's picks are advice in the chips (`claude_picks.json`): quarrel t3, treaty t1, crown_retaken t1,
  long_retreat t2, ocean_road t3. No words need to change. Two optional notes went to the tour lane: treaty's "Not one
  of his lands" has no verb for the ear, and "every ocean a door" was heard as "adore" in 2 of 3 takes (t3 is clean).
  `speak` gives quarrel and long_retreat an ellipsis before their closing verdict (the words on screen unchanged).
- **The first-hour lane** wanted no barks: a voiced line holds an auto-rolled battle for up to 3 s
  (`battle_theater.gd` waits on `Audio.voice_playing`), and the night's rule was that no battle gets longer. Barks
  later would have to play on the sfx path or come with a length budget (its `docs/v28/first.md`).

## Evidence

On the director's v28 engine (4c1d74c: `engine/`, `session.gd`, `rules.gd`, `view_events.gd` checked out into this
worktree):
- `tests/test_v28v.gd` (`tools/test_one.gd`): **14 passed, 0 failed**: the three kinds' lines (each on
  `Weather.line`) and the player's part in each, the line after his fights, the seat called You, no line without the
  event; the advisor's words by the playbook and voiced; when he forecasts (a storm on his crossing, mud or snow on or
  beside his lands, not one far off); the hook's place in the reinforcement chain; each kind's rival word, over land
  he held, once a war.
- Probe `v28v` (`./scripts/probes.sh v28v`): **ok, 9 facts, 4 shots**, looked at:
  - on the real war table, the storm's line naming Midsea and Dad's harbour, in parchment, after his fight; a
    weather-only round still a quiet round; at Large text the line wraps inside the report;
  - a real five-round war with weather (rules 25): every round's report says the sky the engine's event put over it,
    naming the region (5 of 5); as the orders open the advisor gives next round's forecast exactly when it touches Dad
    (2 of 2 rounds, and 2 more where that kind's two wordings were spent and he rightly said nothing), heard in his
    own voice ("A storm is coming in off the sea..."); and nothing of a sky that touches nothing of his (1 of 1).
- `./scripts/check.sh`: ok (tool tests, compile 143 scripts, test_match, test_properties, test_v27, test_v28,
  test_view_events).
