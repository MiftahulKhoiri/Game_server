#!/usr/bin/env bash
# Uji Juragan Cargo (headless): fisika kendaraan, rute penuh, misi & bayaran, muatan jatuh, beli kendaraan,
# simpan/muat, bensin habis, lalu lintas. Isi: client/tests/juragan_test.gd
# Pakai:  GODOT=/path/ke/godot scripts/juragan-test.sh      (atau: make juragan-test)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
LOG="${LOG:-/tmp/juragan-test.log}"
bash scripts/juragan-peta.sh gabung
"$GODOT" --headless --path client --import >/dev/null 2>&1 || true
"$GODOT" --headless --path client --fixed-fps 60 -s res://tests/juragan_test.gd 2>&1 | tee "$LOG" | grep -E '^(==|  ok|  GAGAL|JURAGAN|HASIL|SCRIPT ERROR|ERROR|    )' || true
grep -q '^HASIL: LULUS' "$LOG"
# Galat skrip menghentikan fungsi uji di tengah jalan tanpa "GAGAL": anggap gagal.
! grep -q 'SCRIPT ERROR' "$LOG"
