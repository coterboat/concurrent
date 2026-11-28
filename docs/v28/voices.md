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
- **Storm:** his lands at an end of a crossing it closed ("Dad's ships at Throne stayed in harbour.", or "Dad's
  ships stayed in harbour in 5 lands." past two).
- **Mud:** his attacks into its lands this round ("Dad's columns into Vale were held to six from each land.").
- **Snow:** his attacks into its lands ("Dad's attack on Pass had no second wave behind it.").

## The round report (`game/ui/recap.gd`)

One line for each region under weather, from the round's `Weather` event (`Types.EVENT_WEATHER`, the round's first
event, `{"weather": [{region, kind}]}`):
- "A storm over Midsea closed its crossings by sea."
- "Mud in Crownlands held every road into it to six men, like a pass."
- "Snow on The Spine: no surge went into its lands."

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

## Voices

`tools/elevenlabs/el_v28v.py` (batch `review/v28v_voices`): v2.7's `el_v27v.py`, limited to the weather's keys
(`WEATHER_KEYS`), 2 takes each, in the cast's ElevenLabs v4 voices (`cast.json`). The advisor's lines use the
advisor's existing clone (`vPRs4GMamXRxBrbvA41J`), never a new voice. Claude's picks go in and the owner reviews
after (the owner's call on v2.7, carried over by the director for tonight).

## Evidence

- `tests/test_v28v.gd` (`tools/test_one.gd`): **10 passed, 0 failed**: the three kinds' lines and the player's part
  in each, the line's rank after his fights, the seat called You, no line without the event, the advisor's words
  by the playbook, and when he forecasts.
- Probe `v28v` (`./scripts/probes.sh v28v`): **ok, 5 facts, 2 shots**: on the real war table, the storm's line
  naming Midsea and Dad's harbour, in parchment, after his fight; a weather-only round still a quiet round; at
  Large text the line wraps inside the report.
