#!/bin/bash
ROOT="${RAVEN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
# buildall.sh: every preparation step and every shot .blend, in dependency order (resumable: finished steps are skipped).
#   procedural texture -> hand-grip and pinch solvers -> funeral crowd (S06) -> crimson cloak (S08) -> shots S01-S11
# progress in qa/buildall.log, each step's output in qa/build_<step>.log
cd "$ROOT"; mkdir -p qa assets/tex assets/cast blends; L=qa/buildall.log
step(){ name=$1; out=$2; shift 2
  if [ -n "$out" ] && [ -e "$out" ]; then echo "skip $name ($out exists)" >> $L; return 0; fi
  echo "start $name $(date +%H:%M:%S)" >> $L
  if TAIL=60 src/b.sh "$@" > qa/build_$name.log 2>&1 && ! grep -q "Traceback\|Error: script failed" qa/build_$name.log; then echo "ok    $name $(date +%H:%M:%S)" >> $L
  else echo "FAIL  $name $(date +%H:%M:%S) (see qa/build_$name.log)" >> $L; return 1; fi; }
step mktex  assets/tex/scroll.png src/mktex.py
step grasp  assets/grasp.json     src/grasp.py
step pinch  assets/pinch.json     src/pinch.py
step handframe assets/handframe.json src/handframe.py   # not in the published repo (see src/handframe.py)
for w in a b g w1 P e c w2 x y d; do step cast_$w assets/cast/$w.blend src/cast.py -- $w; done   # S06 loads all eleven; castall.sh left out b
step red8   assets/cast/R.blend   src/red8.py
for s in 01 02 03 04 05 06 07 08 09 10 11; do step s$s blends/S$s.blend src/s$s.py; done
echo "BUILD DONE $(date +%H:%M:%S)" >> $L
