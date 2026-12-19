#!/bin/bash
ROOT="${RAVEN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
# compall.sh "1 2 3": Double-X look over the final EXR sequences -> frames/SNN/####.png
cd "$ROOT"; frames_of(){ case $1 in 1) echo 187;; 2) echo 199;; 3) echo 235;; 4) echo 96;; 5) echo 200;; 6) echo 92;; 7) echo 70;; 8) echo 92;; 9) echo 97;; 10) echo 181;; 11) echo 96;; esac; }   # bash 3.2 (macOS) has no associative arrays
for s in $1; do S=$(printf %02d $s); rm -rf frames/S$S; mkdir -p frames/S$S; ${PYTHON_BIN:-python3} - $S $(frames_of $s) <<'P'
import os,sys,json
s,n=sys.argv[1:3]; R=os.environ.get('RAVEN_ROOT', os.getcwd()).replace('\\','/')+'/'; json.dump([dict(seq=f'{R}renders/S{s}',first=1,last=int(n),outdir=f'{R}frames/S{s}',p=json.load(open(R+'src/look.json')).get(s,{}))],open(f'{R}frames/job{s}.json','w'))
P
TAIL=5 src/b.sh src/rt/comp.py -- $ROOT/frames/job$S.json > qa/comp$S.log 2>&1; echo "S$S $(ls frames/S$S | wc -l)/$(frames_of $s)"; done
