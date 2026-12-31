#!/bin/bash
# run.sh maker.py name...: four at a time
m=$1; shift; printf '%s\n' "$@" | xargs -P 4 -I{} sh -c "python3 $m {} > /tmp/mv_{}.txt 2>&1"; for n in "$@"; do grep -v " ok$" /tmp/mv_$n.txt | cut -c1-230; done
