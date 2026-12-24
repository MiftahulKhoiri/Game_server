#!/bin/bash
# SATU perintah untuk memulai/melanjutkan semua produksi: bash gen/jalan.sh  (melewati yang sudah jadi; aman diulang)
cd /tmp/monster 2>/dev/null || { ln -sfn /home/claude/kerja/bahan/monster /tmp/monster; cd /tmp/monster; }
exec 8>/tmp/monster_jalan.lock; flock -n 8 || exit 0
PY="nice -n 5 /tmp/venv/bin/python -W ignore"
tiga() { # nama gambar
 for t in kond bentuk laten jala; do [ -f tri/$1.npz ] && return; flock /tmp/berat.lock $PY gen/tri.py $t "$1=$2" >> gen/tri_$1.log 2>&1 8>&-; echo "$(date +%H:%M) $1 $t kode $?" >> gen/hasil3d.log; sleep 4; done; }
[ -f gen/tekssudah ] || { flock /tmp/berat.lock $PY gen/teks.py gen/semua.txt > gen/teks.log 2>&1 8>&- && touch gen/tekssudah; }
[ -f konsep/goblin_1.png ] && tiga goblin konsep/goblin_1.png
while IFS= read -r l <&7; do [ -z "$l" ] && continue; a=$(echo "$l"|cut -d'|' -f1); n=${a}_$(echo "$l"|cut -d'|' -f2)
 [ -f konsep/$n.png ] || { echo "$l" > gen/satu.txt; flock /tmp/berat.lock $PY gen/gambar.py gen/satu.txt > gen/gambar.log 2>&1 8>&-; grep ^gambar gen/gambar.log >> gen/hasil.log; sleep 4; }
 grep -qx "$a" gen/tunda.txt 2>/dev/null || { p=$(cat gen/pilih_$a.txt 2>/dev/null || echo konsep/$n.png); tiga $a $p; }
done 7< gen/semua.txt
