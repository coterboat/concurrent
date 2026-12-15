EXPORT 9a309a5830ffbbde1f61c6681f631da3

### F1 · impact: high · confidence: high · correctness

Location: [engine/resolve.gd](/C:/Users/coter/AppData/Local/Temp/review-export-sWN2S1/engine/resolve.gd:1385), [engine/victory.gd](/C:/Users/coter/AppData/Local/Temp/review-export-sWN2S1/engine/victory.gd:196)

Failure: In a Capital war’s last round, suppose red holds 20 of 24 lands while blue holds three of the four crowns on its remaining lands. Red has reached the four-fifths threshold, which should end the war immediately in red’s favor. The resolver instead settles the crown count first and awards the war to blue.

Evidence: `_upkeep()` calls `Victory.settle()` before checking the land threshold, then skips that check if settlement returned a winner. On the last round, `_settle_crowns()` returns the living player with the most crowns.

Validation: Inspect the two branches with `rg -n 'Victory.settle|early_end_threshold|if last and k\("final"\)' engine/resolve.gd engine/victory.gd`. A Godot test constructing the stated final board would exercise the complete resolution path; it was not run in this read-only environment.

Fix class: Define and enforce victory-condition precedence so an immediate land-threshold victory is resolved before a conflicting claim or final crown count.

assert: reaching the immediate land threshold wins despite a rival’s crown count ; repro: resolve the final round on the 24-land board described above ; evidence: `Victory.settle()` runs before the threshold loop, which breaks when `winner != ""`.

### F2 · impact: high · confidence: high · correctness

Location: [engine/victory.gd](/C:/Users/coter/AppData/Local/Temp/review-export-sWN2S1/engine/victory.gd:817)

Failure: In a Secret Orders war’s last round, a commander completes an order for the first time, without an existing claim. The stated rule requires a claim to survive the following round and otherwise settles on points at the last round. Instead, the new completion enters the winners list immediately and can win even if another commander has more points. It can also beat a previously made, still-standing claim on the score tiebreak.

Evidence: `_settle_orders()` adds every completed order to `due` when `last` is true, regardless of whether `ps.claim` was ever set; it then chooses the highest-ranked entry.

Validation: `rg -n 'if done:|or last:|due.append|_outranks' engine/victory.gd`. A Godot test with one newly completed order on the final round and a higher-scoring rival would verify the end-to-end result; it was not run here.

Fix class: Distinguish claims held from newly completed orders at the deadline, and apply the specified points fallback when no eligible held claim wins.

assert: an order completed for the first time on the last round cannot win without surviving a subsequent round ; repro: resolve a last round with a newly completed order and no prior claim ; evidence: `if ... or last: due.append(pid)`.

### F3 · impact: medium · confidence: high · correctness

Location: [engine/victory.gd](/C:/Users/coter/AppData/Local/Temp/review-export-sWN2S1/engine/victory.gd:751), [engine/victory.gd](/C:/Users/coter/AppData/Local/Temp/review-export-sWN2S1/engine/victory.gd:765)

Failure: With capitals disabled, a Reckoning orders red to take blue’s last land. In the same round, red takes one of blue’s lands while green takes blue’s final land and eliminates blue. Red should receive replacement orders because another commander eliminated the target. Instead, red’s order is marked complete and may become a winning claim.

Evidence: `takers_of()` collects **everyone** who took any land from the victim that round. On elimination, `after_round()` treats membership in that collection as taking the last land, sets `broke = true`, and sets `took` to an empty string. `progress()` then considers that order complete.

Validation: `rg -n 'func takers_of|takers_of\\(|ps.order\\["broke"\\]|holds_it' engine/victory.gd`. A Godot test resolving the three-player sequence would verify the event trace; it was not run here.

Fix class: Attribute elimination to the actual final loss and use that attribution when completing or replacing the order.

assert: a capitals-off Reckoning completes only for the commander who took the rival’s final land ; repro: red and green each take a blue land in one round, with green taking the final one ; evidence: `by = pid if takers_of(events, held, rival).has(pid) else "another"`.

**Limitations:** The export has no Git history or review trail, so I used the supplied diff and inspected the exported files and callers. I did not run Godot tests because the workspace is read-only and normal project execution can write project or user data. I checked for the existence of `C:\Users\coter\Documents\godot\Godot_v4.7.1-stable_win64_console.exe` outside the export; I did not read its contents.
