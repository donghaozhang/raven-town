#!/bin/bash
ROOT="${RAVEN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
# batch.sh "1 2 3" : rebuild + preview frames
cd "$ROOT"; fr_of(){ case $1 in 1) echo 1,90;; 2) echo 72;; 3) echo 80;; 4) echo 14,72;; 5) echo 1,138;; 6) echo 12,66;; 7) echo 28;; 8) echo 1,80;; 9) echo 40;; 10) echo 1,60,156;; 11) echo 48;; esac; }   # bash 3.2 (macOS) has no associative arrays
for s in $1; do (src/b.sh src/s$(printf %02d $s).py && src/pv.sh $s $(fr_of $s) ${2:-64} ${3:-60}) > qa/b$s.log 2>&1; echo done $s; tail -n 3 qa/b$s.log; done
