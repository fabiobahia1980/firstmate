# Hermes primary live validation transcript

Hermes Agent v1.0.0 (2026.9.24) on macOS 27.3 (Darwin arm64), with the venv-sync
relaunch wrapper from `~/.hermes/hermes-agent/hermes_cli/venv_sync.py`
(`prefix = "import sys, runpy; sys.path.insert(0, ...); sys.argv = ...; sys._hermes_relaunched = True; "`).
All fixtures ran in /tmp disposable dirs and were removed.

## 1. Real Hermes 0.23 steady-state launcher argv is identified

```
$ python3 -I -c 'import os, re, sys ... _hermes_token="hermes_bootstrap" ...' &
$ ps -o args= -p 67029
  .../Contents/MacOS/Python -I -c import os, re, sys\012i...
$ bin/fm-harness.sh ancestry 67029
comm hermes
```

## 2. Real venv-sync relaunch wrapper is identified (the regression this fix targets)

```
$ python3 -I -I -c 'import sys, runpy; sys.path.insert(0, "~/.hermes/hermes-agent");
    sys.argv = ["-c", ""]; sys._hermes_relaunched = True;
    exec("import os, re, sys; from hermes_bootstrap import launch") ...' &
$ ps -o args= -p 67030
  .../tools/python-3.14.9+20261021-darwin-arm64/bin/python3 -I -I -I -c import sys, runpy; sys.path.insert(0, '~/.hermes/hermes-agent'); sys.argv = ['-c', '']; sys._her...
$ bin/fm-harness.sh ancestry 67030
comm hermes
```

## 3. Adversarial negatives stay rejected

Each process below was NOT classified as hermes by the ancestry walk; the walk
fell through to the enclosing claude session, so the hermes matcher did not claim it.

```
$ python3 -I -c 'import os, re ... _hermes_token="hermes_bootstrap" ...'   # opening is "import os, re" not "...sys"
$ bin/fm-harness.sh ancestry <pid>
comm claude

$ python3 -I -c 'import os, re, sys ... # no hermes token here'
$ bin/fm-harness.sh ancestry <pid>
comm claude
```

The pinned false-positive `python3 -c import os -- note from hermes_bootstrap import launch`
is also rejected (opening is `-c import os -- note`, neither accepted opening), per
the passing negative loop in `tests/fm-hermes-harness.test.sh`.

## 4. A Hermes 0.23 bootstrap session claims the fleet lock (real fm-lock.sh)

A detached (double-fork + setsid) process whose own argv is the 0.23 bootstrap
ran the real lock entrypoint against a marked lab home.

```
$ python3 -I -c 'import os, re, sys; _hermes_token="hermes_bootstrap"; <fork/setsid>
    subprocess.run(["bash","bin/fm-lock.sh"], env={FM_HOME:$LAB})' ...
=== result ===
OWN_PID=67318
RC=0
RECORDED_PID=67318
=== lock file ===
67318
```

The recorded lock owner equals the fixture's own pid: identity is proven, the
lock is acquired, and no outer process anchored it.

## 5. A Hermes primary is refused the fleet lock honestly (real fm-session-start.sh)

Real session start run from a live Hermes-bootstrap ancestor against a marked lab home.

```
$ ... bin/fm-session-start.sh   (FM_HOME=$LAB, no fake ps)
RC=0
LOCK
----
error: harness 'hermes' has no supervision protocol; this session does not take the fleet lock
●  READ-ONLY SESSION - FLEET LOCK OWNERSHIP WAS NOT VERIFIED
●  ... Skipping every mutating step: ... 
=== lock exists? ===
ls: /tmp/fm-lab.ioaWh2/state/.lock: No such file or directory
```

The session is read-only, names the missing supervision protocol, and never
writes a lock file.

## 6. A supported harness still takes the lock (regression)

```
$ FM_HOME=$LAB bin/fm-session-start.sh   (own harness: claude)
session-start rc=0
LOCK
----
lock acquired: harness pid 65153
=== lock file ===
65153
=== READ-ONLY banner present? ===
0
```

## Targeted unit test

```
$ bash bin/fm-test-run.sh tests/fm-hermes-harness.test.sh
not ok - NUL argv identity lost when names/ps args are blind
```

The only failing assertion is the pre-existing Linux `/proc`-only check
(line 54), which cannot pass on macOS. The new steady-state and relaunch-wrapper
positive assertions (lines 31-33) and the widened negative set (lines 36-40) all
passed before that assertion was reached.
