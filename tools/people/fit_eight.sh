# fit8.sh who... : the whole fitting for each, from Tripo's mended file to the game's
cd /home/claude/cw; D=assets/models/characters; R=/home/claude/render/newm
declare -A SRC=([tam]=tam [nell]=nell2 [tilly]=tilly [hob]=hob [ned]=ned [corin_mam]=corin_mam [player_b]=dask [player_c]=wren)
declare -A NM=([tam]="Tam" [nell]="Old Nell" [tilly]="Tilly" [hob]="Hob" [ned]="Ned" [corin_mam]="Corin's Mam" [player_b]="Player B" [player_c]="Player C")
declare -A HT=([tam]=1.88 [nell]=1.50 [tilly]=1.25 [hob]=1.80 [ned]=1.72 [corin_mam]=1.66 [player_b]=1.76 [player_c]=1.68)
declare -A LAY=([tam]="--worn 700 --chest 0.17,0.25" [hob]="--worn 700 --chest 0.16,0.23" [tilly]="--chest 0.07,0.105" [corin_mam]="--worn 600 --chest 0.09,0.13" [player_b]="--worn 700 --chest 0.14,0.205" [player_c]="--worn 600 --chest 0.09,0.13" [ned]="--worn 600 --worn-from 1.03 --chest 0.11,0.16 --from 1.03" [nell]="--deep 0.07")
declare -A DOWN=([tam]="--shoulders 15 --curl 0.6 --out 58" [hob]="--shoulders 12 --curl 0.6 --out 58" [tilly]="--shoulders 8 --curl 0.5 --out 58" [corin_mam]="--shoulders 8 --curl 0.6 --out 58" [player_b]="--shoulders 14 --curl 0.6 --out 58" [player_c]="--shoulders 8 --curl 0.6 --out 58")
[ -f /tmp/fit8_over.sh ] && . /tmp/fit8_over.sh
for w in "$@"; do n=${SRC[$w]}; h=${HT[$w]}; echo "=== $w"
 git checkout -q main -- $D/$w.glb $D/${w}_atlas.png; git reset -q
 python3 tools/tripo_bones.py $R/f_$n.glb /tmp/f8_a.glb | tail -1
 python3 tools/glb_bake_turn.py /tmp/f8_a.glb /tmp/f8_b.glb | tail -1 | cut -c1-80
 args=$(python3 - "$w" "$h" "${LAY[$w]}" <<'P'
import sys; w,h,l=sys.argv[1:]; H=float(h)/{'tam':.9321,'hob':.9302}.get(w,.9995); t=l.split(); o=[]; d={'--deep':'0.045','--stiff':'0.12','--worn-to':'1.5'}
i=0
while i<len(t): d[t[i]]=t[i+1]; i+=2
for k,v in d.items(): o+= [k, v if k=='--worn' else ','.join('%.5f'%(float(x)/H) for x in v.split(','))]
print(' '.join(o))
P
)
 [ $w = nell ] && python3 tools/shawl_weights.py /tmp/f8_b.glb --at 0.01,0.72,-0.10 --middle 0.0095 --near 0.095,0.135 --arm 0.85 --rounds 45
 python3 tools/layer_weights.py /tmp/f8_b.glb $args
 [ $w = ned ] && python3 tools/hold_rigid.py /tmp/f8_b.glb LeftHand 0.125,0.1,-1,1,0.6,1 RightHand -1,0.1,-1,-0.18,0.48,1
 [ $w = nell ] && python3 tools/hold_rigid.py /tmp/f8_b.glb RightHand -1,-1,-1,-0.15,0.575,1
 if [ -n "${DOWN[$w]}" ]; then python3 tools/glb_arms_down.py /tmp/f8_b.glb /tmp/f8_c.glb ${DOWN[$w]} | grep "let down\|Traceback\|Error"; else cp /tmp/f8_b.glb /tmp/f8_c.glb; fi
 eyes=$(python3 - $w $h <<'P'
import sys; h=float(sys.argv[2])/{'tam':.9321,'hob':.9302}.get(sys.argv[1],.9995)
E={'tam':[(19.4,859.9),(-18.6,860.1)],'nell':[(10.6,906.5),(-29.3,908)],'tilly':[(26.6,893.4),(-26.6,893.4)],'hob':[(17.9,876.9),(-18.9,876.5)],'ned':[(30.1,939),(-13.1,936.3)],'corin_mam':[(20.1,923.3),(-18.9,923.3)],'player_b':[(16.7,918.4),(-16.9,918.4)],'player_c':[(19.1,917.5),(-18.8,917.4)]}[sys.argv[1]]
print(' '.join('--eye=%.4f,%.4f'%(-z/1000*h,y/1000*h) for z,y in E))
P
)
 tools/rig_person.sh $w /tmp/f8_c.glb --name "${NM[$w]}" --height $h --keep-arms --maps "$eyes" > /tmp/f8_$w.log 2>&1 || tail -5 /tmp/f8_$w.log; grep "eyeballs" /tmp/f8_$w.log
 k=$(python3 -c "import json;print(' '.join('--keep %d,%d,%d,%d'%(e['x'],e['y'],e['w'],e['h']) for e in json.load(open('/home/claude/render/ppl/p_${n}_eyes.json'))))"); a=""; [ $w = tam ] && a="--all"
 python3 tools/cloth_matte.py $w $a $k
done
python3 /tmp/sync8.py "$@"
