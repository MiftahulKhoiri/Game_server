#!/usr/bin/env bash
# Siapkan dunia Petualangan Hidup SMP: salin peta, model, tekstur, dan suara yang dipakai dari juragan_cargo ke
# client/games/education_smp/assets/dunia/ (diabaikan git) dengan rujukan yang sudah diganti.
# Aman dijalankan berulang: berkas yang sudah cocok dilewati. Jalankan sebelum uji atau scripts/build-game-pack.sh.
# Pakai:  GODOT=/path/ke/godot scripts/smp-peta.sh [paksa]
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
command -v "$GODOT" >/dev/null || { echo "Godot tidak ada. Pakai: GODOT=/path/ke/godot $0" >&2; exit 1; }
bash scripts/juragan-peta.sh gabung
kosong="$(mktemp -d)"
trap 'rm -rf "$kosong"' EXIT
printf 'config_version=5\n' >"$kosong/project.godot"
"$GODOT" --headless --path "$kosong" -s "$PWD/tools/gamepack/smp_peta.gd" -- "$PWD/client" "$PWD/tools/gamepack" "${1:-}" 2>&1 | grep -vE '^(Godot Engine|$)' || true
[ -f client/games/education_smp/assets/dunia/.asal ] && [ "${PIPESTATUS[0]}" = 0 ]
