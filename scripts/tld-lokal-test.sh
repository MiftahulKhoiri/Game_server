#!/usr/bin/env bash
# Uji mesin lokal The Last Dragon (docs/TLD_OFFLINE.md):
#   1. data & konstanta ekspor masih sama dengan sumber Go,
#   2. rekaman server Go asli (tools/tld_banding) diputar di mesin GDScript: 0 selisih,
#   3. jam HP diubah, simpan/muat, pindahan (client/tests/tld_mesin_jam_test.gd).
# Pakai:  GODOT=/path/ke/godot scripts/tld-lokal-test.sh            uji (BENIH="1 2" N=12000 bisa diganti)
#         scripts/tld-lokal-test.sh ekspor                          tulis ulang data.json dan konst.gd dari Go
#         scripts/tld-lokal-test.sh cakupan                         fungsi Go yang tidak tersentuh rekaman
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
KERJA="$(mktemp -d)"
trap 'rm -rf "$KERJA"' EXIT
N="${N:-12000}"
case "${1:-uji}" in
ekspor)
	TLD_EKSPOR=1 go test ./internal/game -count=1 -run TestEksporLokal
	git diff --stat -- client/games/the_last_dragon_2/data/lokal client/games/the_last_dragon_2/scripts/lokal/konst.gd 2>/dev/null || true
	;;
cakupan)
	go build -cover -coverpkg=./internal/game,./internal/api,./internal/store,./tools/tld_banding -o "$KERJA/banding" ./tools/tld_banding
	mkdir "$KERJA/cov"
	GOCOVERDIR="$KERJA/cov" "$KERJA/banding" -o "$KERJA/r.jsonl" -n "$N"
	go tool covdata textfmt -i="$KERJA/cov" -o "$KERJA/c.txt"
	go tool cover -func="$KERJA/c.txt" | grep -v '100.0%' || true
	;;
uji)
	go test ./internal/game -count=1 -run TestEksporLokal
	rekaman=()
	for b in ${BENIH:-1 2}; do
		go run ./tools/tld_banding -o "$KERJA/benih$b.jsonl" -n "$N" -benih "$b" >"$KERJA/benih$b.txt"
		rekaman+=("$KERJA/benih$b.jsonl")
	done
	"$GODOT" --headless --path client --import >/dev/null 2>&1 || true
	for uji in tld_mesin_test tld_mesin_jam_test; do
		"$GODOT" --headless --path client -s "res://tests/$uji.gd" -- "${rekaman[@]}" >"$KERJA/$uji.log" 2>&1 || true
		grep -E '^(==|  ok|  GAGAL|HASIL|SCRIPT ERROR|      )' "$KERJA/$uji.log" || true
		grep -q '^HASIL: LULUS' "$KERJA/$uji.log"
		! grep -q 'SCRIPT ERROR' "$KERJA/$uji.log"
	done
	;;
*)
	echo "tidak dikenal: $1" >&2
	exit 1
	;;
esac
