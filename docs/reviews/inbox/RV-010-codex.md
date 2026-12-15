EXPORT 715595701252ac7719eb6f3e8a1167a9

### F1 · impact: medium · confidence: medium · reliability

Location: [scripts/probes.sh](C:/Users/coter/AppData/Local/Temp/review-export-85LClE/scripts/probes.sh:34)

Failure: When two waiting probe runs observe the same dead lock holder, both may decide to remove its lock. If the first removes it and acquires a new lock before the second executes `rm -rf`, the second deletes the first run’s live lock and acquires it itself. Both probes can then run concurrently, risking the window interference and hangs the lock is intended to prevent.

Evidence: The script reads the PID, checks it, and removes the directory in separate operations: `holder="$(cat "$LOCK/pid" ...)"` followed by `kill -0 "$holder" ... || { rm -rf "$LOCK"; continue; }`. It does not verify that the directory still belongs to the holder it checked before removing it.

Validation: I ran an in-memory model of that interleaving; it printed `A entered probe; B entered probe; lock owner: B`. A live reproduction needs two waiters paused after reading the same stale PID, then resumed so A removes and reacquires the lock before B removes it. I could not run that filesystem-mutating reproduction in the read-only export.

Fix class: Use a lock primitive that makes ownership and stale-owner recovery atomic, so a waiter cannot remove a successor’s live lock.

assert: At most one probe owns the turn, including during stale-lock recovery ; repro: pause two waiters after they read a dead holder, let A remove and reacquire the lock, then let B resume removal ; evidence: `rm -rf "$LOCK"` acts on the current directory without verifying the observed owner.

**Limitations:** The export excludes `.git`, ignored files, media and the review trail. I did not read any file outside the export. I inspected the engine and UI callers, but did not run Godot or live probe processes because those runs write files.
