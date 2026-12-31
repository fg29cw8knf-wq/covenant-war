#!/bin/bash
# sheets.sh out.jpg clips cols name...: several creatures side by side
o=$1; c=$2; k=$3; shift 3; for n in "$@"; do python3 sheet.py $n /tmp/_s_$n.jpg $c ${ROT:--30} $k ${ZOOM:-1} 2>&1 | grep -v 404; done
python3 - "$o" "$@" <<'P'
import sys; from PIL import Image
a=[Image.open(f'/tmp/_s_{n}.jpg') for n in sys.argv[2:]]; W=Image.new('RGB',(sum(x.width for x in a)+8*(len(a)-1),max(x.height for x in a))); x0=0
for x in a: W.paste(x,(x0,0)); x0+=x.width+8
f=min(1,2000/W.width); W.resize((int(W.width*f),int(W.height*f)),Image.LANCZOS).save(sys.argv[1],quality=82)
P
