#!/usr/bin/env bash
# Live driver: a REAL detached Hermes 0.23-shaped interpreter runs the REAL
# bin/fm-session-start.sh as a child against a disposable lab home. The change
# under test must make that session refuse the fleet lock and print the
# READ-ONLY banner naming the missing supervision protocol.
set -u
ROOT={run-worktree}
LAB=$1
OUT=$2
cd "$ROOT" || exit 1
python3 -I -c "import os, re, sys
import subprocess
_hermes_token = 'from hermes_bootstrap import launch'
if os.fork() > 0:
    os._exit(0)
os.setsid()
if os.fork() > 0:
    os._exit(0)
own = os.getpid()
env = dict(os.environ, FM_HOME='$LAB', FM_BOOTSTRAP_NETWORK='skip')
for k in ('FM_ROOT_OVERRIDE','FM_STATE_OVERRIDE','FM_DATA_OVERRIDE','FM_CONFIG_OVERRIDE','FM_PROJECTS_OVERRIDE','FM_GATE_REFUSE_BYPASS','NO_MISTAKES_GATE'):
    env.pop(k, None)
p = subprocess.run(['bash', 'bin/fm-session-start.sh'], capture_output=True, text=True, env=env)
recorded = ''
try:
    with open(os.path.join('$LAB', 'state', '.lock')) as fh:
        recorded = fh.readline().strip()
except OSError:
    pass
with open('$OUT', 'w') as fh:
    fh.write('OWN_PID=%d\nRC=%d\nRECORDED_PID=%s\n' % (own, p.returncode, recorded))
    fh.write('---STDOUT---\n' + p.stdout)
    fh.write('---STDERR---\n' + p.stderr)
" >/dev/null 2>&1
