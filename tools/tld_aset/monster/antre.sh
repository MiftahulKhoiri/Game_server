cd /tmp/monster
flock /tmp/berat.lock nice -n 5 /tmp/venv/bin/python gen/teks.py gen/semua.txt > gen/teks.log 2>&1
grep -v '^#' gen/semua.txt | while IFS= read -r l; do
  n=$(echo "$l" | cut -d'|' -f1)_$(echo "$l" | cut -d'|' -f2); [ -z "$l" ] || [ -f konsep/$n.png ] && continue
  echo "$l" > gen/satu_$n.txt; flock /tmp/berat.lock nice -n 5 /tmp/venv/bin/python gen/gambar.py gen/satu_$n.txt > gen/gambar.log 2>&1; grep ^gambar gen/gambar.log >> gen/hasil.log; rm gen/satu_$n.txt; sleep 3
done
