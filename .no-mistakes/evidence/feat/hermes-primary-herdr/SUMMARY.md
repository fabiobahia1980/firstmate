# Live validation - restore Hermes 0.23 identity + refuse fleet lock for protocol-less harness

Method: real `bin/fm-hermes-process-lib.sh` / `bin/fm-harness.sh` / `bin/fm-supervision-instructions.sh` /
`bin/fm-session-start.sh` driven in a disposable marked lab home (`bin/fm-lab-home.sh`), with a real
`python3 -I -c 'import os, re, sys; ... from hermes_bootstrap ...'` process as the session ancestor.
Host: macOS 27.3 (no /proc), Python 3.14 framework binary.

| # | Scenario | Result | Evidence |
|---|----------|--------|----------|
| 1 | Real Hermes 0.23 launcher process is recognized (identity restored) | PASS | s9-real-hermes-process.out (`ancestry 2002 -> comm hermes`), s1-session-start.out |
| 2 | Hermes primary session start refuses the fleet lock, exits 0, read-only, no .lock | PASS | s1-session-start.out + s1-session-start.rc |
| 3 | Renderer verdict: hermes=exit 3, supported harnesses=exit 0 | PASS | s8-renderer-exit-codes.out |
| 4 | Non-protocol renderer fault (exit 1) keeps the lock and warns (no strand) | PASS | s3-renderer-fault.out |
| 5 | A supported harness (claude) still takes the lock, no warning | PASS | s2-claude-lock.out |
| 6 | Real detached Hermes-shaped session claims the home lock | PASS | s6-e2e-lock.out (RC=0, lock recorded owner pid) |
| 7 | Exact procfs branch rejects a later-argument clause; real shapes still match | PASS | s5-exact-procfs-guards.out |
| 8 | Flattened fallback: rejects bare/print/comment tokens, matches real launcher shapes | PASS | s4-flattened-matcher.out |
| 9 | `~/.hermes` install path in unrelated argv does not claim the harness anchor | PASS | s5-exact-procfs-guards.out |

Known, documented limitation (human-decided, not a regression): with no /proc the flattened `ps`
line cannot separate argument boundaries, so a clause carried only by a later argument matches there
(s7-macos-flattened-live.out). The header comment and docs/verification/hermes.md now state this
explicitly; every pid-holding caller passes the pid so the exact branch decides where /proc exists.

Focused suites (all exit 0): fm-hermes-harness, fm-session-start, fm-session-lock-ancestry (35 ok),
fm-supervision-instructions, fm-harness-precedence, fm-claude-stop-autoarm, fm-cursor-primary,
fm-turnend-guard (95 ok).
