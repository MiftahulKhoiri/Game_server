#!/bin/bash
# SATU perintah untuk memulai/melanjutkan semua produksi 3D: bash gen/jalan.sh  (melewati yang sudah jadi; aman diulang; daftar gen/semua.txt dibaca ulang tiap langkah)
cd /tmp/monster 2>/dev/null || { ln -sfn /home/claude/kerja/bahan/monster /tmp/monster; cd /tmp/monster; }
exec 8>/tmp/monster_jalan.lock; flock -n 8 || exit 0
PY="nice -n 5 /tmp/venv/bin/python -W ignore"
[ -f gen/tekssudah ] || { flock /tmp/berat.lock $PY gen/teks.py gen/semua.txt > gen/teks.log 2>&1 8>&- && touch gen/tekssudah; }
gagal=0
while [ $gagal -lt 4 ]; do kerja=0
 while IFS= read -r l; do [ -z "$l" ] && continue; a=$(echo "$l"|cut -d'|' -f1); n=${a}_$(echo "$l"|cut -d'|' -f2)
  [ -f tri/$a.npz ] && continue; g=$(cat gen/pilih_$a.txt 2>/dev/null || echo konsep/$n.png); kerja=1
  if [ ! -f $g ]; then t=gambar; echo "$l" > gen/satu.txt; flock /tmp/berat.lock $PY gen/gambar.py gen/satu.txt > gen/gambar.log 2>&1 8>&-; k=$?
  else [ -f tri/${a}_k.pt ] && { [ -f tri/${a}_c.pt ] && { [ -f tri/${a}_z.pt ] && t=jala || t=laten; } || t=bentuk; } || t=kond
   flock /tmp/berat.lock $PY gen/tri.py $t "$a=$g" >> gen/tri_$a.log 2>&1 8>&-; k=$?; fi
  echo "$(date +%H:%M) $a $t kode $k" >> gen/hasil3d.log; [ $k = 0 ] && gagal=0 || gagal=$((gagal+1)); sleep 4; break
 done < gen/semua.txt
 [ $kerja = 0 ] && break
done
