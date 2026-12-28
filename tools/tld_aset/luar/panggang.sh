#!/usr/bin/env bash
# Panggang ulang peta luar setelah maps.gd atau benda berubah. Pakai: GODOT=/path/godot tools/tld_aset/luar/panggang.sh [peta]
set -euo pipefail
cd "$(dirname "$0")/../../.."
B="${BIN:-/tmp/tld_bin_peta}"; mkdir -p "$B"
python3 tools/tld_aset/luar/tanah.py "$B" client/games/the_last_dragon_2/assets/alam/peta
"${GODOT:-godot}" --headless --path client --import >/dev/null 2>&1 || true
MASUK="$B" PETA="${1:-}" "${GODOT:-godot}" --headless --path client -s "$PWD/tools/tld_aset/luar/panggang.gd" 2>&1 | grep -E "PANGGANG|ERROR|error"
