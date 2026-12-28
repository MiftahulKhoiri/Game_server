#!/usr/bin/env bash
# Uji The Last Dragon offline 2: permainan di HP, simpanan, pindahan dari server, konflik, tulis terputus.
# Tiap "HP" = folder data sendiri (XDG_DATA_HOME), tiap fase = proses Godot baru (benar-benar tutup lalu buka lagi).
# Server Go sementara di port sendiri; tidak menyentuh server atau data pemain asli.
# Pakai:  GODOT=/path/ke/godot scripts/tld-offline-test.sh       (MESIN=tiruan: mesin pengganti sederhana)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
PORT="${PORT:-8091}"
TMP="$(mktemp -d)"
SERVER_PID=""
trap '[ -n "$SERVER_PID" ] && kill "$SERVER_PID" 2>/dev/null; rm -rf "$TMP"' EXIT
export GAME_URL="http://127.0.0.1:$PORT" MATI_URL="http://127.0.0.1:1" MESIN="${MESIN:-}"

go build -o "$TMP/gameserver" ./cmd/gameserver
nyala() {
	GAME_BACKUP_DIR=off GAME_ADDR="127.0.0.1:$PORT" GAME_DB="$TMP/game.db" "$TMP/gameserver" >>"$TMP/server.log" 2>&1 &
	SERVER_PID=$!
	for _ in $(seq 1 50); do curl -sf "$GAME_URL/healthz" >/dev/null && return; sleep 0.1; done
	echo "server uji tidak menyala" >&2; exit 1
}
padam() { kill "$SERVER_PID"; wait "$SERVER_PID" 2>/dev/null || true; SERVER_PID=""; }
"$GODOT" --headless --path client --import >/dev/null 2>&1 || true

fase() { # fase <nama> <hp>
	echo "### $1 (HP $2)"
	mkdir -p "$TMP/$2"
	TEST_PHASE="$1" TEST_TMP="$TMP" XDG_DATA_HOME="$TMP/$2" timeout 400 "$GODOT" --headless --path client \
		-s res://tests/tld_offline_test.gd >"$TMP/$1.log" 2>&1 || true
	grep -E '^(==|  ok|  GAGAL|HASIL|SCRIPT ERROR|USER ERROR)' "$TMP/$1.log" || true
	[ -n "${LOG_DIR:-}" ] && mkdir -p "$LOG_DIR" && cp "$TMP/$1.log" "$LOG_DIR/"
	grep -q '^HASIL: LULUS' "$TMP/$1.log" || { tail -30 "$TMP/$1.log"; exit 1; }
	# Galat skrip menghentikan fungsi uji tanpa "GAGAL": anggap gagal.
	! grep -q 'SCRIPT ERROR' "$TMP/$1.log" || { grep -A4 'SCRIPT ERROR' "$TMP/$1.log" | head -20; exit 1; }
}

# 1. Tanpa jaringan sama sekali, tanpa akun.
fase berkas a
fase tamu_main a
fase tamu_lagi a
# 2. Dibunuh (kill -9) saat menulis terus-menerus, 12 kali.
mkdir -p "$TMP/b"
for i in $(seq 1 12); do
	TEST_PHASE=tulis_terus TEST_TMP="$TMP" XDG_DATA_HOME="$TMP/b" "$GODOT" --headless --path client -s res://tests/tld_offline_test.gd >"$TMP/tulis.log" 2>&1 &
	P=$!
	for _ in $(seq 1 600); do grep -q '^MENULIS' "$TMP/tulis.log" && break; sleep 0.05; done
	sleep "0.$(( (i * 37) % 60 + 10 ))"
	kill -9 "$P"; wait "$P" 2>/dev/null || true
	tail -1 "$TMP/tulis.log" | grep -oE '[0-9]+' >"$TMP/rev_terakhir" || echo 0 >"$TMP/rev_terakhir"
	fase tulis_cek b
done
# 3. Server asli (sementara): progres 1.x yang kaya dipindah ke HP.
nyala
fase daftar c
python3 -I scripts/lib/tld_uji_db.py "$TMP/game.db" kaya "$TMP/lama.json"
fase terpisah t
python3 -I scripts/lib/tld_uji_db.py "$TMP/game.db" hapus_cadangan
python3 -I scripts/lib/tld_uji_db.py "$TMP/game.db" sama "$TMP/lama.json"
fase pindah c
python3 -I scripts/lib/tld_uji_db.py "$TMP/game.db" sama "$TMP/lama.json"
# 4. HP kedua: ambil cadangan, main, lalu HP pertama konflik.
fase hp_kedua d
fase konflik c
fase hp_kedua_kalah d
# 5. Main dulu tanpa server, lalu server punya progres lama.
fase masuk_saja e
padam
fase tanpa_server e
nyala
python3 -I scripts/lib/tld_uji_db.py "$TMP/game.db" hapus_cadangan
fase ketemu_lama e
# 6. Tamu dibawa ke akun.
fase tamu_ke_akun a
# 7. Launcher, putus jaringan di tengah main, sesi kedaluwarsa.
fase launcher c
python3 -I scripts/lib/tld_uji_db.py "$TMP/game.db" cabut_sesi
fase sesi_habis c
padam
fase server_padam c
echo "Uji The Last Dragon offline: SEMUA FASE LULUS"
