#!/usr/bin/env bash
# Ringkasan keadaan server Game_server: folder, versi, layanan, alamat, pemain, game, cadangan, mesin.
# Hanya membaca — aman dijalankan kapan saja, tidak butuh sudo.
#
#   ./scripts/info.sh        (atau: make info)
set -uo pipefail

REPO=$(cd "$(dirname "$0")/.." && pwd)
ENV_FILE=${GAME_ENV_FILE:-/etc/game_server/gameserver.env}
SERVICE=gameserver

# --- baca pengaturan dari file env (kalau ada & bisa dibaca) ---
env_val() { # env_val NAMA BAWAAN
	local v=""
	[ -r "$ENV_FILE" ] && v=$(grep -E "^[[:space:]]*$1=" "$ENV_FILE" | tail -1 | cut -d= -f2- | tr -d '"'"'")
	echo "${v:-$2}"
}
abs() { case "$1" in /*) echo "$1" ;; *) echo "$REPO/$1" ;; esac; }

ADDR=$(env_val GAME_ADDR ":8090")
PORT=${ADDR##*:}
DB=$(abs "$(env_val GAME_DB data/game.db)")
CATALOG=$(abs "$(env_val GAME_CATALOG_DIR catalog)")
BACKUP_DIR=$(env_val GAME_BACKUP_DIR data/backup)
[ "$BACKUP_DIR" != off ] && BACKUP_DIR=$(abs "$BACKUP_DIR")
URL="http://127.0.0.1:$PORT"

judul() { printf '\n\033[1;36m== %s ==\033[0m\n' "$1"; }
baris() { printf '  %-22s %s\n' "$1" "$2"; }
ada() { command -v "$1" >/dev/null 2>&1; }

echo -e "\033[1mInfo Game_server\033[0m  ($(date '+%d %b %Y %H:%M'))"

# --- Server ---
judul "Server"
baris "Folder" "$REPO"
baris "Pengaturan" "$ENV_FILE$([ -r "$ENV_FILE" ] || echo ' (tidak terbaca)')"
baris "Commit" "$(git -C "$REPO" log -1 --format='%h %cd' --date=format:'%d-%m-%Y %H:%M' 2>/dev/null || echo '-')"
VER=$(curl -s --max-time 3 "$URL/healthz" | python3 -c "import json,sys;print(json.load(sys.stdin).get('version','?'))" 2>/dev/null)
if [ -n "$VER" ]; then
	baris "Status" "$(printf '\033[1;32mMENYALA\033[0m') — versi $VER"
else
	baris "Status" "$(printf '\033[1;31mTIDAK MENJAWAB\033[0m') di $URL"
fi
if ada systemctl && systemctl list-unit-files "$SERVICE.service" >/dev/null 2>&1 \
	&& systemctl cat "$SERVICE" >/dev/null 2>&1; then
	AKTIF=$(systemctl is-active "$SERVICE" 2>/dev/null)
	BOOT=$(systemctl is-enabled "$SERVICE" 2>/dev/null)
	SEJAK=$(systemctl show -p ActiveEnterTimestamp --value "$SERVICE" 2>/dev/null)
	baris "Layanan" "$AKTIF, saat boot: $BOOT"
	[ -n "$SEJAK" ] && baris "Menyala sejak" "$SEJAK"
	RESTART=$(systemctl show -p NRestarts --value "$SERVICE" 2>/dev/null)
	[ -n "$RESTART" ] && baris "Restart otomatis" "${RESTART}x"
else
	baris "Layanan" "belum dipasang (jalankan: sudo ./install.sh)"
fi

# --- Alamat ---
judul "Alamat server (isi di Pengaturan launcher)"
baris "Lokal" "$URL"
for ip in $(hostname -I 2>/dev/null); do
	case "$ip" in
	100.*) ;; # alamat Tailscale ditampilkan di bawah
	*:*) ;;   # lewati IPv6
	*) baris "LAN" "http://$ip:$PORT" ;;
	esac
done
if ada tailscale; then
	TS=$(tailscale status --json 2>/dev/null | python3 -c "
import json,sys
d=json.load(sys.stdin); s=d.get('Self',{})
print((s.get('DNSName') or '').rstrip('.'), (s.get('TailscaleIPs') or [''])[0])" 2>/dev/null)
	TS_DNS=${TS%% *}
	TS_IP=${TS##* }
	[ -n "$TS_IP" ] && baris "Tailscale (IP)" "http://$TS_IP:$PORT"
	SERVE=$(tailscale serve status --json 2>/dev/null)
	# Keluaran: "<port> funnel" (publik) atau "<port> serve" (khusus tailnet) untuk entri yang menunjuk ke server ini.
	TS_ENTRI=$(echo "$SERVE" | python3 -c "
import json,sys
d=json.load(sys.stdin); port='$PORT'
allow=d.get('AllowFunnel') or {}
for hp,v in (d.get('Web') or {}).items():
    for h in (v.get('Handlers') or {}).values():
        if h.get('Proxy','').rstrip('/').endswith(':'+port):
            print(hp.rsplit(':',1)[1], 'funnel' if hp in allow else 'serve'); raise SystemExit
" 2>/dev/null)
	TS_PORT=${TS_ENTRI%% *}
	TS_JENIS=${TS_ENTRI##* }
	if [ -n "$TS_PORT" ] && [ -n "$TS_DNS" ]; then
		if [ "$TS_JENIS" = funnel ]; then
			baris "HTTPS publik (Funnel)" "$(printf '\033[1mhttps://%s:%s\033[0m' "$TS_DNS" "$TS_PORT")  <- HP mana pun, tanpa aplikasi Tailscale"
		else
			baris "HTTPS khusus tailnet" "$(printf '\033[1mhttps://%s:%s\033[0m' "$TS_DNS" "$TS_PORT")  <- HP perlu aplikasi Tailscale + MagicDNS"
		fi
	elif [ -n "$TS_DNS" ]; then
		baris "Tailscale (HTTPS)" "belum diaktifkan (sudo ./install.sh --funnel untuk publik, --tailscale untuk tailnet)"
	fi
fi

# --- Pemain ---
judul "Pemain"
if [ -r "$DB" ]; then
	python3 - "$DB" <<'PY'
import sqlite3, sys, datetime as dt
db = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
now = dt.datetime.now(dt.timezone.utc)
def since(**kw): return (now - dt.timedelta(**kw)).strftime("%Y-%m-%dT%H:%M:%S")
q = lambda s, *a: db.execute(s, a).fetchone()[0]
def row(k, v): print(f"  {k:<20} {v}")
row("Akun terdaftar", q("SELECT COUNT(*) FROM players"))
# updated_at berubah tiap progres disimpan -> tanda pemain sedang bermain
row("Aktif 15 menit", q("SELECT COUNT(*) FROM players WHERE updated_at >= ?", since(minutes=15)))
row("Aktif 24 jam", q("SELECT COUNT(*) FROM players WHERE updated_at >= ?", since(hours=24)))
row("Aktif 7 hari", q("SELECT COUNT(*) FROM players WHERE updated_at >= ?", since(days=7)))
row("Sesi login", q("SELECT COUNT(*) FROM sessions"))
row("Baru 7 hari", q("SELECT COUNT(*) FROM players WHERE created_at >= ?", since(days=7)))
def lokal(ts):
    try:
        t = dt.datetime.fromisoformat(ts.replace("Z", "+00:00"))
        return t.astimezone().strftime("%d-%m %H:%M")
    except Exception:
        return ts
akhir = db.execute("SELECT name, updated_at FROM players ORDER BY updated_at DESC LIMIT 5").fetchall()
if akhir:
    print("  Terakhir main:")
    for n, t in akhir:
        print(f"    - {n:<18} {lokal(t)}")
PY
	[ $? -ne 0 ] && baris "Database" "gagal dibaca"
else
	baris "Database" "tidak ditemukan / tidak terbaca: $DB"
fi

# --- Game ---
judul "Game di katalog"
if [ -r "$CATALOG/catalog.json" ]; then
	python3 - "$CATALOG/catalog.json" <<'PY'
import json, sys
d = json.load(open(sys.argv[1]))
for g in d.get("games", []):
    mb = (g.get("size") or 0) / 1e6
    ukuran = f"{mb:.1f} MB" if mb else ""
    print(f"  {g.get('name', g.get('id')):<28} v{g.get('version', '?'):<8} {ukuran}")
print(f"  (katalog dibuat {d.get('generated', '?')})")
PY
else
	echo "  Katalog kosong — kirim paket dari mesin editor (lihat docs/INSTALL.md)."
fi

# --- Data & cadangan ---
judul "Data & cadangan"
[ -f "$DB" ] && baris "Database" "$DB ($(du -h "$DB" | cut -f1))"
if [ "$BACKUP_DIR" = off ]; then
	baris "Cadangan otomatis" "mati"
elif [ -d "$BACKUP_DIR" ]; then
	LAST=$(ls -t "$BACKUP_DIR" 2>/dev/null | head -1)
	JML=$(ls "$BACKUP_DIR" 2>/dev/null | wc -l)
	if [ -n "$LAST" ]; then
		baris "Cadangan terakhir" "$LAST ($(date -r "$BACKUP_DIR/$LAST" '+%d-%m %H:%M'), total $JML)"
	else
		baris "Cadangan" "belum ada di $BACKUP_DIR"
	fi
else
	baris "Cadangan" "belum ada ($BACKUP_DIR)"
fi
if ada systemctl; then
	NEXT=$(systemctl list-timers gameserver-backup.timer --no-legend 2>/dev/null | awk '{print $1, $2, $3}')
	[ -n "$NEXT" ] && baris "Timer cadangan" "berikutnya $NEXT"
fi

# --- Mesin ---
judul "Mesin"
baris "Host" "$(hostname) — $(uname -m), $(nproc) core"
baris "Beban" "$(cut -d' ' -f1-3 /proc/loadavg)"
baris "RAM" "$(free -m | awk 'NR==2{printf "%d / %d MB terpakai", $3, $2}')"
if PID=$(systemctl show -p MainPID --value "$SERVICE" 2>/dev/null) && [ "${PID:-0}" != 0 ]; then
	baris "RAM server" "$(ps -o rss= -p "$PID" 2>/dev/null | awk '{printf "%.0f MB", $1/1024}')"
fi
T=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)
[ -n "$T" ] && baris "Suhu CPU" "$((T / 1000)) °C"
baris "Disk" "$(df -h "$REPO" | awk 'NR==2{print $3" / "$2" terpakai ("$5"), sisa "$4}')"
echo
