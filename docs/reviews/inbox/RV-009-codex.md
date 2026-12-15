EXPORT dc9e1d97d541c9823edcc489663148fe

### F1 · impact: medium · confidence: high · correctness

Location: [tour.gd](C:/Users/coter/AppData/Local/Temp/review-export-yExII8/game/tour/tour.gd:205), [tour.gd](C:/Users/coter/AppData/Local/Temp/review-export-yExII8/game/tour/tour.gd:552)

Failure: In The Marshal’s Baton, the player can win after two rivals eliminate each other and receive gold, even if the player eliminated neither. Gold requires the player to put two commanders out; the judge counts every rival whose `alive` flag is false, regardless of who took their last land.

Evidence: The `out` condition increments `gone` for each dead rival. The engine’s story records the eliminator as `by`, but the judge does not use it.

Validation: A read-only evaluation of the judge’s predicate with two AI-eliminated rivals returned `baton out condition with two AI-eliminated rivals: True`. A Godot end-to-end reproduction could not be run in this export.

Fix class: Count distinct rivals eliminated by the player using the recorded elimination attribution.

assert: Baton elimination medals count only rivals eliminated by the player ; repro: win Baton after two rivals eliminate each other ; evidence: `if pid2 != YOU and not ... alive: gone += 1`

### F2 · impact: medium · confidence: high · reliability

Location: [career.gd](C:/Users/coter/AppData/Local/Temp/review-export-yExII8/game/core/career.gd:159), [career.gd](C:/Users/coter/AppData/Local/Temp/review-export-yExII8/game/core/career.gd:764), [tour.gd](C:/Users/coter/AppData/Local/Temp/review-export-yExII8/game/tour/tour.gd:380)

Failure: If a record cannot be opened for writing, or the final rename fails, the ending still presents the career and Road awards as earned. The previous file remains in place, so reopening the service record or Road loses the just-announced progress. Career sets `counted` from the save-slot check before writing; neither writer reports its file or rename failure to the caller.

Evidence: Career’s `_write` returns immediately when `FileAccess.open` fails and ignores `rename_absolute`’s result. Tour’s writer likewise ignores the rename result, while `war_ended` returns the calculated award.

Validation: The failure paths are explicit in the code. Reproducing the filesystem failure in Godot requires a writable test environment with an unwritable or full destination; the export is read-only.

Fix class: Return and check persistence errors, and only report progress as saved after the replacement succeeds.

assert: An announced saved award must exist in the durable record ; repro: finish a posting with its record destination unwritable ; evidence: `result["counted"] = on()` followed by an unchecked `_write(c)`

### F3 · impact: medium · confidence: high · correctness

Location: [game_over.gd](C:/Users/coter/AppData/Local/Temp/review-export-yExII8/game/ui/game_over.gd:50), [career.gd](C:/Users/coter/AppData/Local/Temp/review-export-yExII8/game/core/career.gd:747)

Failure: When the final posting supplies the Road completion or medal merit needed for a promotion, the ending calculates the rank before saving that posting’s result. The player can finish the Road with enough merit for Marshal yet see no promotion at the ceremony. The service record subsequently computes the higher rank from the updated Road, but the career’s stored rank floor was calculated from the old Road.

Evidence: `show_result()` calls `Career.war_ended` before `_road_result`; `Career.war_ended` computes and stores `rank_after` during its call.

Validation: The call order and rank calculation are visible in the code. A Godot ceremony reproduction could not be run in this export.

Fix class: Commit the posting result before calculating the career’s final rank, while preserving the pre-war rank for the ceremony.

assert: The ending’s final rank includes the posting medal just earned ; repro: complete the last posting with at least 70 total merit ; evidence: `career = Career.war_ended(s)` precedes `road = ... _road_result()`

### F4 · impact: medium · confidence: high · correctness

Location: [tour.gd](C:/Users/coter/AppData/Local/Temp/review-export-yExII8/game/tour/tour.gd:76), [tour.gd](C:/Users/coter/AppData/Local/Temp/review-export-yExII8/game/tour/tour.gd:540)

Failure: In The Company’s Ledger, winning before round seven while holding the Heartlands awards gold, although the stated gold condition requires holding them from round seven through the end. The loop skips every history snapshot before round seven and then returns true without requiring any qualifying snapshot.

Evidence: The judge first checks current ownership, skips snapshots with `round < 7`, and returns true after the loop.

Validation: A read-only evaluation with history rounds 0–6 returned `region_from round 7 snapshots checked after round 6: 0`. A Godot end-to-end reproduction could not be run.

Fix class: Require the starting round to have occurred and verify ownership in every required snapshot through the end.

assert: A “hold from round seven” medal requires a completed round seven ; repro: win Company’s Ledger by round six while holding Heartlands ; evidence: `if ... round ... < int(c[2]) ...: continue` followed by `return true`

**Limitations**

The export has no Git history, ignored files, or media, so I could not independently reconstruct the base or inspect packaged assets. No Godot executable was found; the runtime failure paths and full game flows were not executed. I read no files outside the export.
