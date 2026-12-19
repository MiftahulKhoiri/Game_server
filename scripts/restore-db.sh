#!/usr/bin/env bash
# Pulihkan database dari cadangan (roadmap no. 236).
#
#   bash scripts/restore-db.sh                 # daftar cadangan yang ada
#   bash scripts/restore-db.sh data/backup/game-20261110-090000.db
#
# Langkah: periksa cadangan (integrity_check) -> hentikan server -> simpan database sekarang sebagai
# data/game.db.sebelum-pulih-WAKTU -> salin cadangan -> nyalakan server -> periksa /healthz.
set -euo pipefail
cd "$(dirname "$0")/.."
DB=${GAME_DB:-data/game.db}
DIR=${GAME_BACKUP_DIR:-data/backup}
if [ $# -eq 0 ]; then
	echo "Cadangan di $DIR:"
	ls -1t "$DIR"/game-*.db 2>/dev/null || echo "  (belum ada)"
	exit 0
fi
SRC=$1
[ -f "$SRC" ] || { echo "Berkas tidak ada: $SRC"; exit 1; }
python3 - "$SRC" <<'PY'
import sqlite3, sys
c = sqlite3.connect("file:" + sys.argv[1] + "?mode=ro", uri=True)
r = c.execute("PRAGMA integrity_check").fetchone()[0]
n = c.execute("SELECT COUNT(*) FROM players").fetchone()[0]
print(f"Cadangan: integrity_check={r}, pemain={n}")
sys.exit(0 if r == "ok" else 1)
PY
# Layanan sistem (sudo ./install.sh). Dijalankan sebagai pemilik repo; systemctl lewat sudo bila perlu.
SUDO=
[ "$(id -u)" -ne 0 ] && SUDO=sudo
PORT=$(sed -nE 's/^[[:space:]]*GAME_ADDR=[^:]*:([0-9]+).*/\1/p' /etc/game_server/gameserver.env 2>/dev/null | tail -n1)
PORT=${PORT:-8090}
$SUDO systemctl stop gameserver || true
STAMP=$(date +%Y%m%d-%H%M%S)
# Simpan database sekarang BESERTA berkas -wal/-shm-nya: setelah server mati mendadak, transaksi terakhir
# bisa masih berada di -wal, jadi menyalin game.db saja bisa kehilangan data.
for ext in "" "-wal" "-shm"; do
	[ -f "$DB$ext" ] && cp "$DB$ext" "$DB.sebelum-pulih-$STAMP$ext"
done
# Salin ke berkas sementara dulu, baru ganti nama (atomik): tidak ada game.db setengah jadi bila terputus.
cp "$SRC" "$DB.pulih-tmp"
sync "$DB.pulih-tmp" 2>/dev/null || sync
rm -f "$DB-wal" "$DB-shm"
mv -f "$DB.pulih-tmp" "$DB"
# Dijalankan sebagai root: database harus tetap milik pengguna layanan.
if [ "$(id -u)" -eq 0 ]; then chown "$(stat -c %U:%G "$(dirname "$DB")")" "$DB"; fi
$SUDO systemctl start gameserver
for _ in $(seq 1 20); do
	if curl -fsS "localhost:$PORT/healthz" >/dev/null 2>&1; then
		echo "Server menyala lagi dengan database dari $SRC"
		echo "Database sebelumnya disimpan di $DB.sebelum-pulih-$STAMP"
		exit 0
	fi
	sleep 0.5
done
echo "Server belum menjawab /healthz; periksa: journalctl -u gameserver -n 50"
exit 1
