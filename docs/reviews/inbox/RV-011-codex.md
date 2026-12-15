EXPORT 4fde547e7927616e79b4d7435afdbdb2

### F1 · impact: medium · confidence: medium · correctness

Location: [career.gd](C:/Users/coter/AppData/Local/Temp/review-export-C1lm3w/game/core/career.gd:679), [tour.gd](C:/Users/coter/AppData/Local/Temp/review-export-C1lm3w/game/tour/tour.gd:626), [game_over.gd](C:/Users/coter/AppData/Local/Temp/review-export-C1lm3w/game/ui/game_over.gd:51)

Failure: If the Road write fails but the career write succeeds, showing the same ending again after the Road becomes writable can save the medal without updating the career result for it. For example, a General completes the final posting: the first ending reports the Road failure and saves a General career result. On the second showing, the Road saves the medal, but the career returns its previously saved General result. The ending misses the Marshal promotion, and the record’s held-rank field remains General.

Evidence: `war_and_road()` calls the Road writer and then `war_ended()`, regardless of the Road write’s result. On a repeat, the Road retries because the failed write did not save its war ID. The career has saved that ID, so its `seen` branch returns the cached result before recalculating or writing the rank. `Career.rank()` can nevertheless calculate Marshal from the newly saved Road, leaving the cached ending and held-rank field behind.

Validation: The code path was inspected, but Godot was not available on `PATH` to execute it. A focused Godot test should make the Road path unwritable for the first `Career.war_and_road()` call, leave the career path writable, then restore the Road path and call it again with the same war ID. Assert that the second result and saved held rank include the medal-induced promotion.

Fix class: Reconcile both persisted results for the same war after either write is retried, preserving the original pre-war rank and applying any newly saved Road medal exactly once.

assert: A saved Road medal and the career result for the same war agree after a partial-write retry ; repro: two `Career.war_and_road()` calls with the same war ID, first with an unwritable Road path and second with a writable one ; evidence: Road failure returns `"unsaved"`, while the career’s seen-war branch returns the cached result before recalculating rank.

**Limitations:** The export excludes Git history, ignored files, media, and the review trail. I could not run the Godot tests or reproduce the partial-write sequence in the engine. No files outside the export were read.
