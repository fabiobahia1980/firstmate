#!/usr/bin/env bash
# Live fault case for the change's second lock guard: a supervision-protocol
# renderer that fails with an UNEXPECTED status (exit 1, not the exit-3 "no
# protocol" verdict) must NOT cost a supported session its fleet lock. The
# real bin/fm-session-start.sh runs against a disposable copy of the tracked
# tree whose only difference is that renderer.
set -u
FROOT=$1
LAB=$2
OUT=$3
cd "$FROOT" || exit 1
python3 -I -c "import os, re, sys
import subprocess
_hermes_token = 'from hermes_bootstrap import launch'
if os.fork() > 0: os._exit(0)
os.setsid()
if os.fork() > 0: os._exit(0)
own = os.getpid()
env = dict(os.environ, FM_HOME='$LAB', FM_ROOT_OVERRIDE='$FROOT', FM_BOOTSTRAP_NETWORK='skip')
for k in ('FM_STATE_OVERRIDE','FM_DATA_OVERRIDE','FM_CONFIG_OVERRIDE','FM_PROJECTS_OVERRIDE','FM_GATE_REFUSE_BYPASS','NO_MISTAKES_GATE'):
    env.pop(k, None)
p = subprocess.run(['bash', 'bin/fm-session-start.sh'], capture_output=True, text=True, env=env)
recorded = ''
try:
    with open(os.path.join('$LAB','state','.lock')) as fh: recorded = fh.readline().strip()
except OSError: pass
open('$OUT','w').write('OWN_PID=%d\nRC=%d\nRECORDED_PID=%s\n---STDOUT---\n%s\n---STDERR---\n%s\n' % (own, p.returncode, recorded, p.stdout, p.stderr))
" >/dev/null 2>&1
