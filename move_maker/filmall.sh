#!/bin/bash
cd /home/claude/moves; ls out | sed 's/.glb//' > /tmp/fl.txt
run(){ while read n; do [ -f film/$n/0150.jpg ] && [ -f film/$n/done ] && continue; RPORT=$1 python3 film.py $n /home/claude/moves/film/$n 420 2>&1 | grep -v 404 && touch film/$n/done; done; }
awk 'NR%2==1' /tmp/fl.txt | run 8131 & awk 'NR%2==0' /tmp/fl.txt | run 8132 & wait; echo FILMED
