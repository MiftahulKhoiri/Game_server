#!/usr/bin/env bash
# Copot pemasangan server game (kebalikan dari `sudo ./install.sh`).
#
#   sudo ./scripts/uninstall.sh               -> hentikan & lepas layanan sistem, entri tailscale serve/funnel buatan
#                                                pemasang, dan bin/. DATABASE & PENGATURAN TETAP.
#   sudo ./scripts/uninstall.sh --hapus-data  -> sama, ditambah: cadangan lengkap terakhir (backup-all) lalu hapus data/
#   sudo ./scripts/uninstall.sh --hapus-config -> ikut menghapus /etc/game_server (gameserver.env)
#   ./scripts/uninstall.sh --coba             -> hanya tampilkan apa yang akan dilakukan (boleh tanpa sudo)
#   -y / --ya                                 -> tanpa pertanyaan konfirmasi
#
# Yang TIDAK pernah dihapus skrip ini:
#   - folder kode Game_server dan katalog game di dalamnya (hapus sendiri bila perlu)
#   - cadangan di ~/cadangan_game (atau BACKUP_DEST)
#   - Go yang dipasang pemasang di /usr/local/go
#   - kunci penerbit paket ~/.config/game_server/publisher_private.pem (tanpa kunci ini APK lama tak menerima paket baru)
#   - entri tailscale serve/funnel lain
# Memasang lagi: sudo ./install.sh  (database lama langsung dipakai lagi)
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$(pwd)

HAPUS_DATA=0
HAPUS_CONFIG=0
COBA=0
YA=0
for a in "$@"; do
	case "$a" in
	--hapus-data) HAPUS_DATA=1 ;;
	--hapus-config) HAPUS_CONFIG=1 ;;
	--coba | --dry-run) COBA=1 ;;
	-y | --ya | --yes) YA=1 ;;
	-h | --help)
		sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
		exit 0
		;;
	*)
		echo "Opsi tidak dikenal: $a (lihat --help)" >&2
		exit 2
		;;
	esac
done

if [ "$(id -u)" -ne 0 ] && [ "$COBA" = 0 ]; then
	echo "Jalankan dengan sudo: sudo ./scripts/uninstall.sh $*  (atau lihat dulu: --coba)" >&2
	exit 1
fi

ETC_DIR=${GAME_ETC_DIR:-/etc/game_server}
UNIT_DIR=${GAME_UNIT_DIR:-/etc/systemd/system}
UNITS=(gameserver-backup.timer gameserver-backup.service gameserver.service)
OWNER=${SUDO_USER:-}
if [ -z "$OWNER" ] || [ "$OWNER" = root ]; then OWNER=$(stat -c %U "$ROOT"); fi
OWNER_HOME=$(getent passwd "$OWNER" | cut -d: -f6)
OWNER_HOME=${OWNER_HOME:-$HOME}
DEST=${BACKUP_DEST:-$OWNER_HOME/cadangan_game}

jalan() {
	if [ "$COBA" = 1 ]; then
		echo "  [coba] $*"
	else
		"$@"
	fi
}
# Sama seperti jalan, tetapi keluaran perintah disembunyikan dan kegagalan diabaikan.
jalan_diam() {
	if [ "$COBA" = 1 ]; then
		echo "  [coba] $*"
	else
		"$@" >/dev/null 2>&1 || true
	fi
}
sebagai() {
	if [ "$(id -u)" -ne 0 ] || [ "$OWNER" = root ]; then
		"$@"
	else
		runuser -u "$OWNER" -- env HOME="$OWNER_HOME" "$@"
	fi
}

echo "Copot pemasangan Game_server di $ROOT"
echo "  - hentikan & nonaktifkan: ${UNITS[*]} (dari $UNIT_DIR)"
echo "  - lepas entri tailscale serve/funnel buatan pemasang (bila ada)"
echo "  - hapus program bin/"
if [ "$HAPUS_DATA" = 1 ]; then
	echo "  - CADANGAN LENGKAP terakhir ke $DEST, lalu HAPUS data/ (database pemain)"
else
	echo "  - data/ (database pemain) TIDAK dihapus"
fi
if [ "$HAPUS_CONFIG" = 1 ]; then
	echo "  - hapus $ETC_DIR (pengaturan)"
else
	echo "  - $ETC_DIR (pengaturan) TIDAK dihapus"
fi

if [ "$COBA" = 0 ] && [ "$YA" = 0 ]; then
	if [ "$HAPUS_DATA" = 1 ]; then
		read -r -p "Ketik HAPUS untuk melanjutkan: " jawab
		[ "$jawab" = "HAPUS" ] || { echo "Dibatalkan."; exit 1; }
	else
		read -r -p "Lanjutkan? [y/N] " jawab
		case "$jawab" in y | Y | ya | Ya) ;; *) echo "Dibatalkan."; exit 1 ;; esac
	fi
fi

# 1) Cadangan dulu (selagi server mungkin masih jalan; backup-all aman walau server berjalan).
if [ "$HAPUS_DATA" = 1 ] && [ -f data/game.db ]; then
	echo "Membuat cadangan lengkap terakhir..."
	if [ "$COBA" = 1 ]; then
		echo "  [coba] bash scripts/backup-all.sh"
	elif ! sebagai env BACKUP_DEST="$DEST" bash scripts/backup-all.sh; then
		echo "Cadangan GAGAL — data tidak dihapus. Perbaiki dulu lalu ulangi." >&2
		exit 1
	fi
fi

# 2) Layanan sistem.
if command -v systemctl >/dev/null 2>&1; then
	for u in "${UNITS[@]}"; do
		if [ -f "$UNIT_DIR/$u" ]; then
			echo "Menghentikan $u"
			jalan_diam systemctl disable --now "$u"
		fi
	done
fi
for u in "${UNITS[@]}"; do
	if [ -f "$UNIT_DIR/$u" ]; then
		echo "Menghapus $UNIT_DIR/$u"
		jalan rm -f "$UNIT_DIR/$u"
	fi
done
if command -v systemctl >/dev/null 2>&1; then
	jalan_diam systemctl daemon-reload
	jalan_diam systemctl reset-failed "${UNITS[@]}"
fi

# Pemasangan lama (sebelum install.sh): layanan tingkat pengguna.
OLD="$OWNER_HOME/.config/systemd/user"
if [ -f "$OLD/gameserver.service" ] || [ -f "$OLD/gameserver-backup.timer" ]; then
	echo "Melepas layanan pengguna lama di $OLD"
	for u in "${UNITS[@]}"; do
		jalan_diam sebagai env XDG_RUNTIME_DIR="/run/user/$(id -u "$OWNER")" systemctl --user disable --now "$u"
		[ -f "$OLD/$u" ] && jalan rm -f "$OLD/$u"
	done
	jalan_diam sebagai env XDG_RUNTIME_DIR="/run/user/$(id -u "$OWNER")" systemctl --user daemon-reload
fi

# 3) Entri tailscale serve/funnel yang dibuat pemasang (hanya bila masih menunjuk ke server ini).
if [ -f "$ETC_DIR/install.state" ] && command -v tailscale >/dev/null 2>&1; then
	TS_HOST=$(sed -n 's/^TS_HOST=//p' "$ETC_DIR/install.state")
	TS_PORT=$(sed -n 's/^TS_PORT=//p' "$ETC_DIR/install.state")
	TS_TARGET=$(sed -n 's/^TS_TARGET=//p' "$ETC_DIR/install.state")
	# Keluaran: "funnel" / "serve" bila entri masih milik kita, kosong bila tidak.
	TS_ENTRI=$(tailscale serve status --json 2>/dev/null | python3 -c 'import json,sys
d = json.loads(sys.stdin.read() or "{}") or {}
key = sys.argv[1] + ":" + sys.argv[2]
w = (d.get("Web") or {}).get(key) or {}
h = w.get("Handlers") or {}
if list(h) == ["/"] and h["/"].get("Proxy", "").rstrip("/") == sys.argv[3]:
    print("funnel" if key in (d.get("AllowFunnel") or {}) else "serve")' "$TS_HOST" "$TS_PORT" "$TS_TARGET" 2>/dev/null || true)
	if [ -n "$TS_PORT" ] && [ "$TS_ENTRI" = funnel ]; then
		echo "Melepas tailscale funnel :$TS_PORT -> $TS_TARGET (alamat publik)"
		jalan tailscale funnel --https="$TS_PORT" off
		# Versi tailscale lama hanya mematikan funnel-nya; lepas juga entri serve yang tersisa.
		if [ "$COBA" != 1 ] && tailscale serve status --json 2>/dev/null | python3 -c 'import json,sys
d = json.loads(sys.stdin.read() or "{}") or {}
sys.exit(0 if sys.argv[1] in (d.get("Web") or {}) else 1)' "$TS_HOST:$TS_PORT"; then
			tailscale serve --https="$TS_PORT" off
		fi
	elif [ -n "$TS_PORT" ] && [ "$TS_ENTRI" = serve ]; then
		echo "Melepas tailscale serve :$TS_PORT -> $TS_TARGET"
		jalan tailscale serve --https="$TS_PORT" off
	fi
	jalan rm -f "$ETC_DIR/install.state"
fi

# 4) Program hasil build.
if [ -d bin ]; then
	echo "Menghapus bin/"
	jalan rm -rf bin
fi

# 5) Data & pengaturan (opsional).
if [ "$HAPUS_DATA" = 1 ] && [ -d data ]; then
	echo "Menghapus data/"
	jalan rm -rf data
fi
if [ "$HAPUS_CONFIG" = 1 ] && [ -d "$ETC_DIR" ]; then
	echo "Menghapus $ETC_DIR"
	jalan rm -rf "$ETC_DIR"
fi

echo
if [ "$COBA" = 1 ]; then
	echo "Mode coba: tidak ada yang diubah."
else
	echo "Selesai. Server game sudah dicopot."
	if [ "$HAPUS_DATA" = 1 ]; then
		echo "Cadangan tersimpan di $DEST (cara memulihkan: docs/BACKUP.md)."
	fi
fi
echo "Pasang lagi: sudo ./install.sh"
