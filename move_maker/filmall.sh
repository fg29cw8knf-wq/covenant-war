#!/bin/bash
cd /home/claude/moves; ls out | sed 's/.glb//' | grep -v -E '^(gs_new)$' | xargs -P 2 -I{} sh -c 'python3 film.py {} /home/claude/moves/film/{} 420 2>&1 | grep -v 404'; echo FILMED
