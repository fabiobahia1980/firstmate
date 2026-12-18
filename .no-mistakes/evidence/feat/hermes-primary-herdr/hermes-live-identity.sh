#!/usr/bin/env bash
# Live driver: a REAL detached interpreter whose argv is the Hermes 0.23
# launcher shape (`python -I -c <bootstrap program>`), asking the real product
# (bin/fm-harness.sh ancestry, bin/fm-lock.sh) what it makes of that process.
# No fake ps, no fake harness: the identity evidence is the kernel argv of the
# process itself.
set -u
ROOT={run-worktree}
LAB=$1
OUT=$2
cd "$ROOT" || exit 1
python3 -I -c "import os, re, sys
import subprocess
# The steady-state 0.23 launcher program, reproduced verbatim in shape.
_hermes_token = 'from hermes_bootstrap import launch'
if os.fork() > 0:
    os._exit(0)
os.setsid()
if os.fork() > 0:
    os._exit(0)
own = os.getpid()
env = dict(os.environ, FM_HOME='$LAB')
def run(*cmd):
    p = subprocess.run(list(cmdung := cmd), capture_output=True, text=True, env=env)
    return p.returncode, p.stdout, p.stderr
rc_anc, out_anc, err_anc = run('bash', 'bin/fm-harness.sh', 'ancestry', str(own))
rc_own, out_own, err_own = run('bash', 'bin/fm-harness.sh')
rc_lock, out_lock, err_lock = run('bash', 'bin/fm-lock.sh')
recorded = ''
try:
    with open(os.path.join('$LAB', 'state', '.lock')) as fh:
        recorded = fh.readline().strip()
except OSError:
    pass
with open('$OUT', 'w') as fh:
    fh.write('OWN_PID=%d\n' % own)
    fh.write('ANCESTRY_RC=%d\nANCESTRY=%s\n' % (rc_anc, out_anc.strip()))
    fh.write('SELF_RC=%d\nSELF=%s\n' % (rc_own, out_own.strip()))
    fh.write('LOCK_RC=%d\nLOCK_OUT=%s\n' % (rc_lock, (out_lock + err_lock).strip().replace(chr(10), ' | ')))
    fh.write('RECORDED_PID=%s\n' % recorded)
" >/dev/null 2>&1
