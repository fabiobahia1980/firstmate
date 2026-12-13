import os, re, sys, subprocess
# Real 0.23 launcher argv shape: this python process IS the harness ancestor.
own = os.getpid()
rc = subprocess.run(['/bin/bash','-c','cd "$1" && FM_HOME="$2" ./bin/fm-lock.sh', 'x', os.getcwd(), os.environ['LAB']]).returncode
recorded = ''
try:
    with open(os.path.join(os.environ['LAB'],'state','.lock')) as fh:
        recorded = fh.readline().strip()
except OSError:
    pass
print('OWN_PID=%d' % own)
print('RC=%d' % rc)
print('RECORDED_PID=%s' % recorded)
