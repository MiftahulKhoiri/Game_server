#!/usr/bin/env bash
# Uji "Petualangan Hidup SMP" (headless): siapkan dunia, rakit bank soal & cerita, impor, lalu uji inti (termasuk main
# otomatis tiga bab sampai tamat dengan dunia & proyek asli), uji dunia, dan uji dua puluh proyek.
# Pakai:  GODOT=/path/ke/godot scripts/smp-test.sh [inti|dunia|proyek]     (atau: make smp-test)
#   SMP_CEPAT=1  lewati main otomatis dengan dunia asli
set -euo pipefail
cd "$(dirname "$0")/.."
export GODOT="${GODOT:-godot}"
LOG_DIR="${LOG_DIR:-/tmp/smp-test}"
mkdir -p "$LOG_DIR"
bash scripts/smp-peta.sh
python3 tools/gamepack/make_smp_bank.py
python3 tools/gamepack/make_smp_misi.py
flock /tmp/impor.lock "$GODOT" --headless --path client --import >"$LOG_DIR/impor.log" 2>&1 || true
if grep -E 'SCRIPT ERROR|Parse Error' "$LOG_DIR/impor.log" | grep -q education_smp; then
	grep -E 'SCRIPT ERROR|Parse Error' "$LOG_DIR/impor.log" >&2; exit 1
fi

gagal=0
uji() {
	local nama="$1" log="$LOG_DIR/$1.log"; shift
	echo "### $nama"
	timeout "${BATAS:-1500}" "$GODOT" --headless --path client "$@" -s "res://tests/$nama.gd" >"$log" 2>&1 || true
	grep -E '^(==|  ok|  GAGAL|SMP|HASIL|SCRIPT ERROR|    )' "$log" || true
	# Galat skrip menghentikan fungsi uji di tengah jalan tanpa "GAGAL": anggap gagal.
	if ! grep -q '^HASIL: LULUS' "$log" || grep -q 'SCRIPT ERROR' "$log"; then
		echo "### $nama GAGAL (log: $log)"; gagal=1
	fi
}
bagian="${1:-semua}"
case "$bagian" in semua | inti) uji smp_test ;; esac
case "$bagian" in semua | dunia) uji smp_dunia_test --fixed-fps 60 ;; esac
case "$bagian" in semua | proyek) uji smp_proyek_a_test; uji smp_proyek_b_test ;; esac
[ "$gagal" = 0 ] && echo "SMP: SEMUA LULUS" || echo "SMP: ADA YANG GAGAL"
exit "$gagal"
