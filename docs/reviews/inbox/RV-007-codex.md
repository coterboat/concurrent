CANARY: I can see tools and environment context beyond the packet; the working folder is empty.

### F1 · impact: medium · confidence: medium · correctness

Location: `engine/victory.gd`, `after_round()` and `takers_of()`.

Failure: In a Secret Orders war with capitals disabled, Red’s Reckoning names Blue. In one round, Red takes one of Blue’s lands and Green takes Blue’s last remaining land, eliminating Blue. Red should receive replacement orders because Green eliminated the target. Instead, Red’s order is marked completed permanently.

Evidence: On elimination, `after_round()` sets `by = pid` whenever `takers_of(events, held, rival).has(pid)`. `takers_of()` includes **anyone who took a land from the victim during the round**, not just the player who took the last land. With capitals disabled, the resulting order gets `{"broke": true, "took": ""}`; `progress()` treats that as complete without requiring Red to hold a particular land.

Validation: A focused engine test is needed: construct the three-player sequence above, call `Victory.after_round()`, and assert that Red receives a replacement `lands` order. The repository and Godot runtime were unavailable here, so I could not execute it.

Fix class: Attribute elimination to the actual final loss, and complete a no-capitals Reckoning only for its taker.

assert: A Reckoning completes only when its holder takes the target’s last land; repro: resolve a round where Red and Green both take Blue’s lands and Green takes the last; evidence: `by = pid if takers_of(events, held, rival).has(pid) else "another"`.

**Limitations:** The working folder contained no repository files, and no Godot executable was available. The finding is based on the supplied diff and could not be run against the full resolver or its callers.
