EXPORT eb15632318359b8ed3f031c7fd63b86d

### F1 · impact: medium · confidence: high · correctness

Location: [engine/validate.gd](/C:/Users/coter/AppData/Local/Temp/review-export-hKoNAE/engine/validate.gd:168), [engine/resolve.gd](/C:/Users/coter/AppData/Local/Temp/review-export-hKoNAE/engine/resolve.gd:129), [engine/resolve.gd](/C:/Users/coter/AppData/Local/Temp/review-export-hKoNAE/engine/resolve.gd:310)

Failure: Mud is supposed to limit each border to six men, including reserves. If six men attack from one land and three die before the reserve call, the resolver offers room for three reserves, allowing nine men across that border. A sheet can also send two packets of six from the same source to the same muddy destination: validation checks each packet separately and accepts both, provided the source has enough men.

Evidence: `_column_room` subtracts the **surviving** attackers from the cap, and the reserve loop sends up to that room. Validation compares each packet’s strength with the cap but only totals outgoing men by source for the leftover check; it does not total them by source and destination.

Validation: The corresponding arithmetic was reproduced in PowerShell:

```powershell
$cap = 6; $initial = 6; $survivors = 3
$room = $cap - $survivors
"initial=$initial survivors=$survivors reserve_room=$room total_crossed=$($initial + $room)"
```

Output: `initial=6 survivors=3 reserve_room=3 total_crossed=9`. The duplicate-packet check likewise gives `packet_limits_pass=True total_crossed=12`. The Godot battle path was not executed in this read-only export.

Fix class: Track the number committed across each source–destination border, including casualties and reserves, and validate aggregate packets against that same per-border limit. Gate any changed resolution behavior to preserve older replays.

assert: At most six men may cross each border into mud during the assault, including reserves ; repro: six initial attackers, three casualties, then request reserves ; evidence: `reserve_room=3 total_crossed=9`

**Limitations:** I did not run Godot or the full suite: the export is read-only and lacks the project import. I read no files outside the export.
