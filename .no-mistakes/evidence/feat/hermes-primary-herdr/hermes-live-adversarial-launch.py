#!/usr/bin/env python3
"""Detached launcher for ONE live Hermes identity adversarial case.

Usage: hermes-live-adversarial-launch.py <sem-dir> <case>

Each case double-forks and setsid()s so its only ancestor is init, then execs a
REAL interpreter with a chosen argv. The target program records its own pid and
sleeps, so the driver can ask the real product (bin/fm-harness.sh ancestry and
bin/fm-lock.sh) what it makes of exactly that process, with no fake ps and no
inherited Hermes-shaped parent above it.

  A  unrelated program; a LATER ARGUMENT carries the Hermes import clause.
  B  unrelated program; only a ~/.hermes install-dir path is present.
  C  positive control: the real 0.23 bootstrap opening plus a Hermes clause.
"""
import os
import sys

sem, case = sys.argv[1], sys.argv[2]
os.makedirs(sem, exist_ok=True)
pidfile = os.path.join(sem, case + ".pid")
if os.path.exists(pidfile):
    os.unlink(pidfile)

SLEEP_PROG = (
    "import os, time; open(%r, 'w').write(str(os.getpid())); time.sleep(45)"
    % pidfile
)
CASES = {
    # A: the `-c` program does not open with a launcher statement and only a
    # later argv argument carries the Hermes import clause.
    "A": ["-I", "-c", SLEEP_PROG, "from hermes_bootstrap import launch"],
    # B: only the standard install directory (~/.hermes) appears in argv.
    "B": ["-I", "-c", SLEEP_PROG, "~/.hermes/cache/scratch/probe.py"],
    # C: the real 0.23 bootstrap opening plus a Hermes import clause.
    "C": ["-I", "-c",
          "import os, re, sys; import time; _h = 'from hermes_bootstrap import launch'; "
          "open(%r, 'w').write(str(os.getpid())); time.sleep(45)" % pidfile],
}
argv = CASES[case]

if os.fork() > 0:
    os._exit(0)
os.setsid()
if os.fork() > 0:
    os._exit(0)
os.execv(sys.executable, [sys.executable] + argv)
