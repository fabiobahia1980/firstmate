#!/usr/bin/env bash
set -u
cd "$1"
. bin/fm-hermes-process-lib.sh

# genuine 0.23 launcher: clause inside the argument after -c
python3 -I -c 'import os, re, sys; _boot = "from hermes_bootstrap import launch"; import time; time.sleep(20)' &
gp=$!
# smuggle: clause only in a later argument; ps flattens byte-identically
python3 -I -c 'import os, re, sys; import time; time.sleep(20)' 'from hermes_bootstrap import launch' &
sp=$!
sleep 0.6
gflat=$(ps -o args= -p "$gp"); sflat=$(ps -o args= -p "$sp")
printf 'genuine flat: %s\n' "$gflat"
printf 'smuggle flat: %s\n' "$sflat"
[ "$gflat" = "$sflat" ] && echo "FLAT LINES IDENTICAL: yes" || echo "FLAT LINES IDENTICAL: no"

r_g_pidless=$(fm_hermes_process_matches "$gflat" && echo MATCH || echo REJECT)
r_g_pid=$(fm_hermes_process_matches '' "$gp" && echo MATCH || echo REJECT)
r_g_linepid=$(fm_hermes_process_matches "$gflat" "$gp" && echo MATCH || echo REJECT)
r_s_pidless=$(fm_hermes_process_matches "$sflat" && echo MATCH || echo REJECT)
r_s_pid=$(fm_hermes_process_matches '' "$sp" && echo MATCH || echo REJECT)
r_s_linepid=$(fm_hermes_process_matches "$sflat" "$sp" && echo MATCH || echo REJECT)
printf 'genuine: pid-less=%s pid-only=%s line+pid=%s\n' "$r_g_pidless" "$r_g_pid" "$r_g_linepid"
printf 'smuggle: pid-less=%s pid-only=%s line+pid=%s\n' "$r_s_pidless" "$r_s_pid" "$r_s_linepid"
kill "$gp" "$sp" 2>/dev/null
wait 2>/dev/null || true
