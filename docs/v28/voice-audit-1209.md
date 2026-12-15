# Voice audit, 9 Dec 2026: the shipped lines, pre-screened

**Nobody has listened to these files for this audit.** Everything below is measured, or heard by a
speech-to-text model. A flag is something to listen for, not a fault: the owner decides. No audio file was
changed, and nothing was regenerated. The advisor's cloned voice is flagged like the rest and is never
replaced.

## How it was made

- The pre-screen is `tools/ludo/prescreen.py` (rules in its header, tests in `tools/ludo/test_voice.py`).
  The rules come from the 9 Dec audio eval (coter-kit `docs/evals/2026-12-09-gemini-audio-video`). On its
  32 labelled clips, measurement alone flags 21 of the 26 planted defects with the right flag, and flags no
  clean clip. All 4 rising endings are among the 21; `voice_measure`'s old measure missed all four. It
  misses the two silent dropouts (40 ms and 60 ms) and the three wrong-word clips. The word check was run on
  two of the wrong-word clips (c31 "flag" for "banner", c32 "mine" for "ours") and named the swapped word in
  both, with no difference on a clean clip (c01).
- Run 1, measurement only: all 229 lines in `assets/voice` (`python3 tools/ludo/prescreen.py --shipped`),
  text from `game/data/lines.json`. 110 files have at least one flag:

  | flag | files |
  |---|---|
  | loud end: the last 30 ms are above -20 dB of the line, so the end may be cut | 58 |
  | no fall: the last 300 ms do not end below the line's pitch (lines ending "." only) | 34 |
  | no pause: under 0.2 s between sentences | 30 |
  | click or dropout | 7 |
  | loud start | 5 |
  | long pause: over 0.73 s | 4 |
  | clips | 0 |

- Run 2, the words: those 110 files only, through ElevenLabs speech-to-text (scribe_v1, 110 calls,
  cached by file hash under `~/.cache/concurrent/stt`). The transcript was compared with the written line
  without case or punctuation. Contractions count as the same words, and so does a name spelt as heard
  ("Isolde"). Four files differ (a fifth, "I'm" for "I am", is the same words); see the top of the table.

The "no pause" and "no fall" rules were tuned on a small set. Many lines are written short ("Ha ha ha!",
"More! Send more!"), so expect those two flags to be the weakest. Read "loud end" together with the
transcript: a cut that takes a word away shows as a missing word (`ysolde/walkin`).

## Worst first

Order: words differ, then clipping, a loud start, a loud end (louder ranks higher), a click, then pause
and ending flags. Columns: the measures are the end level, the start level, the longest pause, and the
end against the line's pitch in semitones.

| # | file | flags | measured | written | heard (speech-to-text) | words |
|---|---|---|---|---|---|---|
| 1 | `assets/voice/ysolde/walkin.mp3` | loud end | end -8 dB · start -81 dB · pause 0.32 s · end -2.4 st | An empty fort is an insult to its owner. I have corrected it. | An empty fort is an insult to its owner. I have corrected | missing "it" |
| 2 | `assets/voice/hask/reserves.mp3` | loud end | end -19 dB · start -41 dB · pause 0.35 s · end -1.1 st | More! Send more! The Bear is hungry! | More! Said more! The bear is hungry. | said "said" for "send" |
| 3 | `assets/voice/advisor/walkin_them_v4.mp3` | loud end | end -20 dB · start -81 dB · pause 0.61 s · end -6.3 st | An empty land is an invitation, Commander. They accepted. | An empty land is an invitation, Commander. They accept it. | said "accept it" for "accepted" |
| 4 | `assets/voice/advisor/capital_move.mp3` | click | end -27 dB · start -79 dB · pause 0.48 s · end -3.8 st | The court has fled, Commander. Name a new capital, or leave it where it landed. | The cord has fled, Commander. Name a new capital or leave it where it landed. | said "cord" for "court" |
| 5 | `assets/voice/hask/victory.mp3` | loud end, no pause | end -1 dB · start -51 dB · pause 0.08 s · end +2.7 st | The Bear rules land and sea! Ha ha ha! | The bear rules land and sea. Ha ha ha. | same words |
| 6 | `assets/voice/imre/greet.mp3` | loud end, long pause | end -8 dB · start -84 dB · pause 0.75 s · end -3.1 st | Admiral Imre. I have already read your plan. | Admiral Imre, I have already read your plan. | same words |
| 7 | `assets/voice/advisor/draft_first.mp3` | loud end, click, no fall | end -17 dB · start -82 dB · pause 0.38 s · end +0.7 st | Fortune smiles, Commander. We choose first. Take the land that matters most. | Fortune smiles. Commander, we choose first. Take the land that matters most. | same words |
| 8 | `assets/voice/advisor/capture_v2.mp3` | loud end, no pause | end -11 dB · start -81 dB · pause 0.10 s · end -3.2 st | It is ours! Raise the colours! | It is ours. Raise the colors. | same words |
| 9 | `assets/voice/advisor/melee.mp3` | loud end | end -6 dB · start -80 dB · pause 0.28 s · end +0.3 st | A melee, Commander! Every army piling in at once. Steady on every front! | A melee, Commander. Every army piling in at once. Steady on every front. | same words |
| 10 | `assets/voice/oren/eliminated.mp3` | loud end, no pause, no fall | end -17 dB · start -82 dB · pause 0.05 s · end -0.3 st | I will be back. With more horses. | I will be back with more horses. | same words |
| 11 | `assets/voice/advisor/capital_taken_v2.mp3` | loud end, no fall | end -12 dB · start -83 dB · pause 0.23 s · end +1.3 st | We have taken their seat of government! Half their cards, and a city full of recruits. | We have taken their seat of government, half their cards, and a city full of recruits. | same words |
| 12 | `assets/voice/advisor/press_v4.mp3` | loud end, no fall | end -13 dB · start -81 dB · pause 0.46 s · end -0.3 st | Press on! We have them now. | Press on. We have them now. | same words |
| 13 | `assets/voice/ysolde/attack.mp3` | loud end, no pause | end -13 dB · start -81 dB · pause 0.19 s · end -4.1 st | Take it. Leave nothing standing. | Take it. Leave nothing standing. | same words |
| 14 | `assets/voice/quill/retreat.mp3` | loud end, no pause, no fall | end -20 dB · start -82 dB · pause 0.08 s · end +0.4 st | Cut our losses, lads. Back to the ships. | Cut our losses, lads. Back to the ships. | same words |
| 15 | `assets/voice/hask/lose.mp3` | loud start, no fall | end -28 dB · start -21 dB · pause 0.38 s · end +1.8 st | Grr. Lucky blow. | Grr. Lucky blow. | same words |
| 16 | `assets/voice/varek/eliminated.mp3` | loud end | end -10 dB · start -27 dB · pause 0.73 s · end -2.0 st | My war is over. Remember the old soldier. | My war is over. Remember the old soldier. | same words |
| 17 | `assets/voice/advisor/capital_choose.mp3` | loud end, click | end -18 dB · start -83 dB · pause 0.41 s · end -1.6 st | Choose our capital, Commander. Somewhere safe, somewhere central. It pays well, and it fights hard. | Choose our capital, Commander. Somewhere safe, somewhere central. It pays well, and it fights hard. | same words |
| 18 | `assets/voice/advisor/press_v3.mp3` | loud end | end -10 dB · start -78 dB · pause 0.02 s · end -2.1 st | At them again, lads! | At them again, lads. | same words |
| 19 | `assets/voice/imre/attack.mp3` | loud end | end -10 dB · start -80 dB · pause 0.47 s · end -2.5 st | Exactly as planned. Proceed. | Exactly as planned. Proceed. | same words |
| 20 | `assets/voice/varek/walkin.mp3` | loud end, long pause | end -16 dB · start -44 dB · pause 0.74 s · end -1.3 st | You left it empty. I merely accepted the invitation. | You left it empty. I merely accepted the invitation. | same words |
| 21 | `assets/voice/advisor/hold_v2.mp3` | loud end | end -11 dB · start -81 dB · pause 0.39 s · end +6.3 st | They came, they bled, they went home. We hold! | They came, they bled, they went home. We hold- | same words |
| 22 | `assets/voice/advisor/capture_v4.mp3` | loud end, no fall | end -16 dB · start -80 dB · pause 0.41 s · end -0.7 st | The flag goes up. Another one for the map. | The flag goes up. Another one for the map. | same words |
| 23 | `assets/voice/advisor/orders_v2.mp3` | loud end | end -12 dB · start -80 dB · pause 0.42 s · end -2.6 st | The recruits are in position. Now choose our targets. | The recruits are in position. Now choose our targets. | same words |
| 24 | `assets/voice/advisor/maneuver_v2.mp3` | loud end, no fall | end -17 dB · start -83 dB · pause 0.44 s · end +0.4 st | The guns have gone quiet. Shift the men forward while we can. | The guns have gone quiet. Shift the men forward while we can. | same words |
| 25 | `assets/voice/varek/reserves.mp3` | loud end | end -12 dB · start -76 dB · pause 0.45 s · end -1.2 st | Bring up the reserves. End this. | Bring up the reserves. End this. | same words |
| 26 | `assets/voice/advisor/capital_lost_v3.mp3` | loud end | end -13 dB · start -78 dB · pause 0.43 s · end -3.0 st | A black day. Our capital is in enemy hands. | A black day. Our capital is in enemy hands. | same words |
| 27 | `assets/voice/varek/greet.mp3` | loud end | end -13 dB · start -81 dB · pause 0.68 s · end -2.9 st | Grand Marshal Varek. I have buried a hundred generals. You will be a hundred and one. | Grand Marshal Varek, I have buried a hundred generals. You will be a hundred and one. | same words |
| 28 | `assets/voice/varek/attack.mp3` | loud end, no fall | end -18 dB · start -78 dB · pause 0.65 s · end +0.2 st | Advance. Fix bayonets. No quarter. | Advance. Fix bayonets. No quarter. | same words |
| 29 | `assets/voice/advisor/surges_v3.mp3` | loud end | end -14 dB · start -81 dB · pause 0.03 s · end -5.5 st | Here come the surges. | Here come the surges. | same words |
| 30 | `assets/voice/advisor/lost_land_v2.mp3` | loud end | end -14 dB · start -76 dB · pause 0.30 s · end -2.7 st | We have lost it, Commander. A bitter blow. | We have lost it, Commander. A bitter blow. | same words |
| 31 | `assets/voice/imre/reserves.mp3` | loud end | end -14 dB · start -82 dB · pause 0.57 s · end -2.3 st | Commit the reserve. Now. | Commit the reserve now. | same words |
| 32 | `assets/voice/advisor/upset_loss_v5.mp3` | loud end, no fall | end -19 dB · start -85 dB · pause 0.22 s · end +1.6 st | Well. That was an outrage. Remember it, and move on. | Well, that was an outrage. Remember it and move on. | same words |
| 33 | `assets/voice/advisor/walkin_us_v2.mp3` | loud end, no pause | end -19 dB · start -82 dB · pause 0.07 s · end -1.4 st | They left the door open and we walked right in. Splendid! | They left the door open and we walked right in. Splendid. | same words |
| 34 | `assets/voice/ysolde/victory.mp3` | loud end | end -14 dB · start -59 dB · pause 0.36 s · end -3.6 st | Kneel. The empire is mine. | Kneel. The empire is mine. | same words |
| 35 | `assets/voice/oren/reserves.mp3` | loud end, no pause | end -20 dB · start -83 dB · pause 0.19 s · end +0.3 st | Everybody! Everybody charge! | Everybody, everybody charge. | same words |
| 36 | `assets/voice/advisor/capital_lost_v2.mp3` | loud end | end -15 dB · start -79 dB · pause 0.42 s · end -4.7 st | They have taken the capital, Commander. The court is fleeing. | They have taken the capital, Commander. The court is fleeing. | same words |
| 37 | `assets/voice/advisor/surges.mp3` | loud end, no pause | end -20 dB · start -83 dB · pause 0.07 s · end -1.1 st | Now the breakthroughs. Every surge charges on at once! | Now the breakthroughs, every surge charges on at once. | same words |
| 38 | `assets/voice/advisor/bad_roll_v4.mp3` | loud end | end -15 dB · start -84 dB · pause 0.10 s · end -1.6 st | Oh, come on! | Oh, come on. | same words |
| 39 | `assets/voice/varek/retreat.mp3` | loud end | end -15 dB · start -69 dB · pause 0.68 s · end -2.4 st | Fall back. Regroup. We return at dawn. | Fall back, regroup. We return at dawn. | same words |
| 40 | `assets/voice/advisor/walkin_us_v4.mp3` | loud end, long pause | end -20 dB · start -81 dB · pause 0.93 s · end -9.0 st | Empty! Oh, that is careless of them. | Empty? Oh, that is careless of them. | same words |
| 41 | `assets/voice/advisor/charge.mp3` | loud start | end -38 dB · start -19 dB · pause 0.07 s · end +0.5 st | Charge! | Charge. | same words |
| 42 | `assets/voice/advisor/opening_bad_v3.mp3` | loud end | end -15 dB · start -82 dB · pause 0.36 s · end -2.2 st | They are giving as good as they get. Your call, Commander. | They are giving as good as they get. Your call, Commander. | same words |
| 43 | `assets/voice/advisor/reveal_v5.mp3` | loud start | end -69 dB · start -13 dB · pause 0.40 s · end -3.2 st | Everyone moves at once. Somebody is about to have a very bad afternoon. | Everyone moves at once. Somebody is about to have a very bad afternoon. | same words |
| 44 | `assets/voice/hask/eliminated.mp3` | loud start | end -21 dB · start 0 dB · pause 0.26 s · end -2.7 st | Bah! Pour me a drink. I am done. | Bah! Pour me a drink. I'm done. | same words |
| 45 | `assets/voice/hask/retreat.mp3` | loud start | end -31 dB · start -3 dB · pause 0.25 s · end -7.3 st | Back to the ships! I will be back for you! | Back to the ships. I will be back for you. | same words |
| 46 | `assets/voice/advisor/close_win_v2.mp3` | loud end | end -15 dB · start -82 dB · pause 0.30 s · end -1.2 st | One man left, and the land is ours. Give that fellow a medal. | One man left, and the land is ours. Give that fellow a medal. | same words |
| 47 | `assets/voice/advisor/victory.mp3` | loud end | end -15 dB · start -80 dB · pause 0.42 s · end -3.4 st | Victory! The world bows to you, Commander. Magnificent. Utterly magnificent. | Victory. The world bows to you, Commander. Magnificent. Utterly magnificent. | same words |
| 48 | `assets/voice/advisor/fortune_us_v3.mp3` | loud end | end -16 dB · start -82 dB · pause 0.39 s · end +2.0 st | That never happened, Commander. Throw again! | That never happened, Commander. Throw again. | same words |
| 49 | `assets/voice/advisor/draft_pick.mp3` | loud end | end -16 dB · start -82 dB · pause 0.28 s · end -2.5 st | Our pick, Commander. Claim a land. | Our pick, commander. Claim a land. | same words |
| 50 | `assets/voice/advisor/region.mp3` | loud end | end -16 dB · start -82 dB · pause 0.27 s · end -5.2 st | The whole region flies our colours. Its riches will swell our ranks every round. | The whole region flies our colors. Its riches will swell our ranks every round. | same words |
| 51 | `assets/voice/advisor/hold_v4.mp3` | loud end | end -16 dB · start -83 dB · pause 0.30 s · end -6.5 st | Repulsed! Send them home with their tails between their legs. | Repulsed. Send them home with their tails between their legs. | same words |
| 52 | `assets/voice/advisor/upset_loss_v4.mp3` | loud end | end -17 dB · start -82 dB · pause 0.46 s · end -3.9 st | Sometimes the dice simply hate us, Commander. Today is one of those days. | Sometimes the dice simply hate us, Commander. Today is one of those days. | same words |
| 53 | `assets/voice/advisor/claim_broken_us.mp3` | click, no fall | end -72 dB · start -70 dB · pause 0.55 s · end -0.2 st | Our claim is broken, Commander. One round from it... We take it back. | Our claim is broken, Commander. One round from it, we take it back. | same words |
| 54 | `assets/voice/ysolde/reserves.mp3` | no pause, click | end -54 dB · start -78 dB · pause 0.11 s · end -4.4 st | Send everything. I do not lose. | Send everything I do not lose. | same words |
| 55 | `assets/voice/advisor/orders_v3.mp3` | loud end | end -18 dB · start -83 dB · pause 0.37 s · end -5.9 st | The men are ready. Point them at something worth taking. | The men are ready. Point them at something worth taking. | same words |
| 56 | `assets/voice/advisor/cards_seized.mp3` | loud end | end -18 dB · start -82 dB · pause 0.42 s · end -4.2 st | Their war chest is ours, Commander. Every card they held now fights for us. | Their war chest is ours, Commander. Every card they held now fights for us. | same words |
| 57 | `assets/voice/advisor/upset_loss.mp3` | loud end | end -18 dB · start -80 dB · pause 0.47 s · end -4.0 st | Impossible! We had them beaten three times over! | Impossible. We had them beaten three times over. | same words |
| 58 | `assets/voice/advisor/melee_v3.mp3` | loud end | end -18 dB · start -80 dB · pause 0.41 s · end -5.9 st | Everyone has come to the same party. Keep your head down. | Everyone has come to the same party. Keep your head down. | same words |
| 59 | `assets/voice/hask/win.mp3` | loud end | end -19 dB · start -35 dB · pause 0.41 s · end -1.7 st | Hah! Soft as butter! | Ha! Soft as butter. | same words |
| 60 | `assets/voice/advisor/plan.mp3` | loud end | end -19 dB · start -84 dB · pause 0.05 s · end -4.2 st | Here is what I would do, Commander. | Here is what I would do, Commander. | same words |
| 61 | `assets/voice/advisor/walkin_them_v2.mp3` | loud end | end -19 dB · start -83 dB · pause 0.30 s · end -2.9 st | Confound it! We left the door open, and they walked right in. | Confound it! We left the door open, and they walked right in. | same words |
| 62 | `assets/voice/advisor/press_v2.mp3` | loud end | end -19 dB · start -84 dB · pause 0.34 s · end -2.6 st | Forward! Do not give them a moment to breathe! | Forward! Do not give them a moment to breathe. | same words |
| 63 | `assets/voice/advisor/close_hold_v2.mp3` | loud end | end -19 dB · start -75 dB · pause 0.36 s · end -2.1 st | By the skin of our teeth, Commander. But we hold. | By the skin of our teeth, Commander, but we hold. | same words |
| 64 | `assets/voice/advisor/roll.mp3` | loud end | end -19 dB · start -78 dB · pause 0.02 s · end -3.5 st | Roll the dice, Commander. | Roll the dice, Commander. | same words |
| 65 | `assets/voice/advisor/fortune_gained_v3.mp3` | loud end | end -20 dB · start -82 dB · pause 0.25 s · end -4.2 st | A favour banked. Spend it when the dice turn on us. | A favor banked. Spend it when the dice turn on us. | same words |
| 66 | `assets/voice/advisor/bad_roll_v3.mp3` | loud end | end -20 dB · start -82 dB · pause 0.00 s · end -3.5 st | Dreadful shooting. | Dreadful shooting. | same words |
| 67 | `assets/voice/advisor/enemy_out.mp3` | no pause, no fall | end -28 dB · start -83 dB · pause 0.10 s · end +0.0 st | One less rival for the throne. Their lands are ripe for the taking. | One less rival for the throne. Their lands are ripe for the taking. | same words |
| 68 | `assets/voice/advisor/fortune_them.mp3` | no pause, no fall | end -49 dB · start -83 dB · pause 0.02 s · end +1.6 st | They have called on Fortune. The cheek of it. | They have called on fortune the cheek of it. | same words |
| 69 | `assets/voice/advisor/maneuver.mp3` | no pause, no fall | end -43 dB · start -81 dB · pause 0.14 s · end +0.0 st | The dust has settled, Commander. March the men up to the front before the next assault. | The dust has settled, Commander. March the men up to the front before the next assault. | same words |
| 70 | `assets/voice/advisor/forecast_mud_v2.mp3` | click | end -71 dB · start -70 dB · pause 0.41 s · end -4.6 st | Mud by next round, Commander. Every road in there will take six at a time, like a mountain pass. | Mud by next round, Commander. Every road in there will take six at a time, like a mountain pass. | same words |
| 71 | `assets/voice/advisor/fortune_gained.mp3` | click | end -62 dB · start -77 dB · pause 0.39 s · end -3.6 st | Fortune owes us one, Commander. The dice have been cruel. | Fortune owes us one, Commander. The dice have been cruel. | same words |
| 72 | `assets/voice/advisor/attack_hint.mp3` | no fall | end -71 dB · start -69 dB · pause 0.22 s · end -0.8 st | Select one of our lands, then click the enemy you mean to crush. | Select one of our lands, then click the enemy you mean to crush. | same words |
| 73 | `assets/voice/advisor/behind.mp3` | no pause | end -41 dB · start -82 dB · pause 0.03 s · end +2.0 st | We are falling behind. Fortune favours the bold, Commander. Attack! | We are falling behind. Fortune favors the bold, commander. Attack. | same words |
| 74 | `assets/voice/advisor/behind_v2.mp3` | no pause | end -31 dB · start -81 dB · pause 0.15 s · end -1.6 st | The others are pulling ahead. We need land, and quickly. | The others are pulling ahead. We need land, and quickly. | same words |
| 75 | `assets/voice/advisor/capital_back.mp3` | no fall | end -70 dB · start -65 dB · pause 0.41 s · end +0.1 st | The capital is ours again, Commander. Let them try that twice. | The capital is ours again, Commander. Let them try that twice. | same words |
| 76 | `assets/voice/advisor/cards.mp3` | no pause | end -24 dB · start -83 dB · pause 0.09 s · end -6.6 st | We hold a matching set of cards. Cash them in and call up the regiments. | We hold a matching set of cards, cash them in, and call up the regiments. | same words |
| 77 | `assets/voice/advisor/cash_them.mp3` | no pause | end -58 dB · start -82 dB · pause 0.04 s · end -4.8 st | They have turned in their cards. Expect a flood of fresh troops across the border. | They have turned in their cards. Expect a flood of fresh troops across the border. | same words |
| 78 | `assets/voice/advisor/cash_them_v2.mp3` | no pause | end -31 dB · start -80 dB · pause 0.05 s · end -5.2 st | They have cashed in their cards. Mind the border, Commander. | They have cashed in their cards. Mind the border, Commander. | same words |
| 79 | `assets/voice/advisor/cash_them_v3.mp3` | no pause | end -25 dB · start -81 dB · pause 0.16 s · end -7.9 st | Fresh troops for the enemy. Brace yourself. | Fresh troops for the enemy. Brace yourself. | same words |
| 80 | `assets/voice/advisor/cash_us_v3.mp3` | no pause | end -50 dB · start -82 dB · pause 0.08 s · end -5.2 st | Cashed in! Call up the regiments. | Cashed in. Call up the regiments. | same words |
| 81 | `assets/voice/advisor/claim_broken_them.mp3` | no fall | end -70 dB · start -70 dB · pause 0.62 s · end +0.7 st | The claim is broken, Commander... and the war goes on. | The claim is broken, Commander, and the war goes on. | same words |
| 82 | `assets/voice/advisor/comeback_us.mp3` | no fall | end -71 dB · start -47 dB · pause 0.42 s · end +0.1 st | Last at the halfway mark, and now we lead. I shall dine out on this for years. | Last at the halfway mark, and now we lead. I shall dine out on this for years. | same words |
| 83 | `assets/voice/advisor/enemy_out_v2.mp3` | no pause | end -28 dB · start -84 dB · pause 0.13 s · end -2.2 st | Another banner falls. The table grows smaller. | Another banner falls. The table grows smaller. | same words |
| 84 | `assets/voice/advisor/enemy_out_v3.mp3` | no pause | end -29 dB · start -84 dB · pause 0.02 s · end -7.1 st | One rival down. The rest will be nervous now. | One rival down, the rest will be nervous now. | same words |
| 85 | `assets/voice/advisor/final_reveal.mp3` | no fall | end -69 dB · start -68 dB · pause 0.65 s · end -0.4 st | The last orders of the war. Whatever stands when the smoke clears... is the map. | The last orders of the war. Whatever stands when the smoke clears is the map. | same words |
| 86 | `assets/voice/advisor/forecast_snow.mp3` | no fall | end -26 dB · start -54 dB · pause 0.52 s · end -0.8 st | Snow on the high ground by next round, Commander. Whoever goes in there goes in one wave. | Snow on the high ground by next round, Commander. Whoever goes in there goes in one wave. | same words |
| 87 | `assets/voice/advisor/forecast_storm.mp3` | no fall | end -72 dB · start -40 dB · pause 0.49 s · end -0.6 st | The glass is falling, Commander. Next round, a storm closes the crossings there... Sail now, or wait it out. | The glass is falling, Commander. Next round, a storm closes the crossings there. Sail now or wait it out. | same words |
| 88 | `assets/voice/advisor/fortune_gained_v2.mp3` | no fall | end -41 dB · start -81 dB · pause 0.43 s · end -0.7 st | The dice have robbed us once too often. Fortune is in our debt. | The dice have robbed us once too often. Fortune is in our debt. | same words |
| 89 | `assets/voice/advisor/fortune_them_v2.mp3` | no pause | end -32 dB · start -82 dB · pause 0.00 s · end -1.1 st | Fortune favours them. For now. | Fortune favors them for now. | same words |
| 90 | `assets/voice/advisor/hold.mp3` | no pause | end -26 dB · start -82 dB · pause 0.08 s · end -6.6 st | Our garrison held. Let them break their teeth on our walls. | Our garrison held. Let them break their teeth on our walls. | same words |
| 91 | `assets/voice/advisor/hold_v3.mp3` | no pause | end -62 dB · start -83 dB · pause 0.05 s · end -3.7 st | The line held, Commander. Good men, those. | The line held, Commander. Good men, those. | same words |
| 92 | `assets/voice/advisor/lost_land_v4.mp3` | no fall | end -29 dB · start -84 dB · pause 0.34 s · end -0.5 st | Gone. Mark it on the map, and mark who took it. | Gone? Mark it on the map and mark who took it. | same words |
| 93 | `assets/voice/advisor/opening_good.mp3` | no pause | end -21 dB · start -85 dB · pause 0.06 s · end -6.7 st | A glorious opening! One more push and the land is ours. | A glorious opening. One more push and the land is ours. | same words |
| 94 | `assets/voice/advisor/opening_good_v4.mp3` | no fall | end -24 dB · start -82 dB · pause 0.49 s · end -0.6 st | Good shooting! The day is ours if we hold our nerve. | Good shooting. The day is ours if we hold our nerve. | same words |
| 95 | `assets/voice/advisor/orders.mp3` | no pause | end -21 dB · start -84 dB · pause 0.04 s · end -0.5 st | The troops are placed, Commander. Now, where do we strike? | The troops are placed, Commander. Now, where do we strike? | same words |
| 96 | `assets/voice/advisor/orders_v4.mp3` | long pause | end -66 dB · start -79 dB · pause 0.84 s · end +0.9 st | Placements done. Now the interesting part. Who do we hit? | Placements done. Now, the interesting part, who do we hit? | same words |
| 97 | `assets/voice/advisor/region_them_v2.mp3` | no fall | end -71 dB · start -68 dB · pause 0.46 s · end +7.9 st | A whole region under one flag, and it is not ours. Take one land of it back, and the bonus stops. | A whole region under one flag, and it is not ours. Take one land of it back, and the bonus stops. | same words |
| 98 | `assets/voice/advisor/reserves.mp3` | no pause | end -39 dB · start -82 dB · pause 0.01 s · end -3.3 st | Send in the reserves! Every last man! | Send in the reserves, every last man. | same words |
| 99 | `assets/voice/advisor/retreat.mp3` | no fall | end -22 dB · start -83 dB · pause 0.33 s · end -0.4 st | Sound the retreat! Save the men for another day. | Sound the retreat. Save the men for another day. | same words |
| 100 | `assets/voice/advisor/sealed_v4.mp3` | no fall | end -71 dB · start -68 dB · pause 0.40 s · end +1.9 st | Signed, sealed, and out of our hands. I do love this part. | Signed, sealed, and out of our hands. I do love this part. | same words |
| 101 | `assets/voice/advisor/vacate_warn.mp3` | no fall | end -70 dB · start -68 dB · pause 0.49 s · end +0.6 st | Careful. March them all out and that land stands empty. Any jackal next door could stroll right in. | Careful. March them all out, and that land stands empty. Any jackal next door could stroll right in. | same words |
| 102 | `assets/voice/imre/lose.mp3` | no fall | end -23 dB · start -84 dB · pause 0.59 s · end +1.1 st | Interesting. I will adjust. | Interesting. I will adjust. | same words |
| 103 | `assets/voice/oren/attack.mp3` | no pause | end -36 dB · start -83 dB · pause 0.04 s · end +0.8 st | Charge! For glory! | Charge for glory. | same words |
| 104 | `assets/voice/quill/attack.mp3` | no fall | end -51 dB · start -79 dB · pause 0.20 s · end +2.1 st | An investment opportunity, lads. Go and collect. | An investment opportunity, lads. Go and collect. | same words |
| 105 | `assets/voice/quill/eliminated.mp3` | no pause | end -51 dB · start -81 dB · pause 0.09 s · end -2.5 st | Bankrupt. Well, it was lovely doing business. | Bankrupt? Well, it was lovely doing business. | same words |
| 106 | `assets/voice/quill/greet.mp3` | no fall | end -50 dB · start -83 dB · pause 0.46 s · end +0.5 st | Governor Quill, of the Company. Everything has its price, and I intend to buy the world. | Governor Quill of the company. Everything has its price, and I intend to buy the world. | same words |
| 107 | `assets/voice/quill/walkin.mp3` | no fall | end -45 dB · start -80 dB · pause 0.20 s · end -0.5 st | Unguarded goods. Finders keepers. | Unguarded goods. Finders keepers. | same words |
| 108 | `assets/voice/varek/win.mp3` | no fall | end -26 dB · start -78 dB · pause 0.00 s · end +0.4 st | As expected. | As expected. | same words |
| 109 | `assets/voice/ysolde/lose.mp3` | no pause | end -25 dB · start -82 dB · pause 0.12 s · end -6.1 st | You will pay for that. Dearly. | You will pay for that dearly. | same words |
| 110 | `assets/voice/ysolde/win.mp3` | no fall | end -73 dB · start -78 dB · pause 0.07 s · end -0.2 st | Predictable. | Predictable. | same words |
