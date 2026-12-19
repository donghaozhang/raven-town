#!/bin/bash
ROOT="${RAVEN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
# final.sh "1 2 3": full-quality resumable render of whole shots. create qa/STOP to end after the current shot
# optional env SAMPLES (0 = each shot's own) and PCT (resolution %) for a draft; give a draft its own RAVEN_ROOT so its frames never mix with the final ones
cd "$ROOT"; frames_of(){ case $1 in 1) echo 187;; 2) echo 199;; 3) echo 235;; 4) echo 96;; 5) echo 200;; 6) echo 92;; 7) echo 70;; 8) echo 92;; 9) echo 97;; 10) echo 181;; 11) echo 96;; esac; }   # bash 3.2 (macOS) has no associative arrays
for s in $1; do [ -f qa/STOP ] && break; echo "start $s $(date +%H:%M:%S)" >> qa/final.log
  TAIL=400 src/b.sh src/render.py -- $s 1-$(frames_of $s) ${SAMPLES:-0} $ROOT/renders ${PCT:-100} > qa/final_$s.log 2>&1
  echo "end $s $(date +%H:%M:%S) frames $(ls renders/S$(printf %02d $s) | wc -l)/$(frames_of $s)" >> qa/final.log; done; echo "ALL DONE $(date +%H:%M:%S)" >> qa/final.log
