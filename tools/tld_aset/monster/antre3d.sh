# bash gen/antre3d.sh nama=konsep/x.png ... : tiap tahap satu proses lewat kunci berat, bisa dilanjutkan
cd /tmp/monster; for a in "$@"; do n=${a%%=*}; f=${a#*=}; f=${f%%:*}; while [ ! -f $f ]; do sleep 20; done
 for t in kond bentuk laten jala; do [ -f tri/$n.npz ] || flock /tmp/berat.lock nice -n 5 /tmp/venv/bin/python -W ignore gen/tri.py $t "$a" >> gen/tri_$n.log 2>&1; echo "$n $t kode $?" >> gen/hasil3d.log; sleep 2; done; done
