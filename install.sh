#!/usr/bin/env bash
# Pemasang server Game_server untuk PC Linux apa pun (Debian/Ubuntu/Armbian/Raspberry Pi OS, Fedora, Arch, ...).
#
#   git clone https://github.com/MiftahulKhoiri/Game_server && cd Game_server && sudo ./install.sh
#
# Yang dilakukan (aman diulang; dipakai juga untuk memperbarui: git pull && sudo ./install.sh):
#   1. pasang prasyarat yang belum ada (git, make, curl, python3, tar) lewat apt / dnf / pacman / zypper / apk
#   2. pakai Go sistem bila versinya cukup (lihat go.mod); kalau tidak, dari paket distro bila cukup;
#      kalau tidak, unduh Go resmi dari go.dev ke /usr/local/go (sha256 diperiksa)
#   3. bangun server (bin/gameserver) sebagai pemilik folder repo, bukan root
#   4. buat /etc/game_server/gameserver.env (tidak menimpa yang sudah ada)
#   5. pasang & nyalakan layanan sistem gameserver.service (+ jadwal cadangan mingguan), periksa /healthz
#   6. (opsional) --tailscale: HTTPS khusus tailnet lewat `tailscale serve` (bukan funnel/publik)
#      atau --funnel: HTTPS PUBLIK lewat `tailscale funnel` (HP tidak perlu aplikasi Tailscale)
#
# Opsi (boleh juga lewat variabel lingkungan):
#   --port N            port server (PORT=N; bawaan 8090)
#   --tailscale         sediakan https://<nama-mesin>.<tailnet>.ts.net:8443 khusus perangkat di tailnet
#   --funnel            sama seperti --tailscale tetapi PUBLIK (internet) lewat Tailscale Funnel;
#                       HP cukup buka https://<nama-mesin>.<tailnet>.ts.net:8443 tanpa aplikasi Tailscale
#   --tailscale-port N  port HTTPS tailnet (TS_PORT=N; bawaan 8443; untuk --funnel hanya 443/8443/10000)
#   --no-backup-timer   jangan pasang jadwal cadangan mingguan
#   --dry-run           hanya tampilkan apa yang akan dilakukan (boleh tanpa sudo)
#   -h, --help          bantuan ini
# Copot: sudo ./scripts/uninstall.sh   (database TIDAK dihapus kecuali --hapus-data)
set -euo pipefail

ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$ROOT"

PORT=${PORT:-}
TAILSCALE=${TAILSCALE:-0}
FUNNEL=${FUNNEL:-0}
TS_PORT=${TS_PORT:-8443}
BACKUP_TIMER=1
DRY=${DRY_RUN:-0}
ETC_DIR=${GAME_ETC_DIR:-/etc/game_server}
ENV_FILE="$ETC_DIR/gameserver.env"
STATE_FILE="$ETC_DIR/install.state"
UNIT_DIR=${GAME_UNIT_DIR:-/etc/systemd/system}
GO_DIR=${GAME_GO_DIR:-/usr/local/go}

while [ $# -gt 0 ]; do
	case "$1" in
	--port) PORT=${2:?--port butuh angka}; shift ;;
	--port=*) PORT=${1#*=} ;;
	--tailscale) TAILSCALE=1 ;;
	--funnel) TAILSCALE=1; FUNNEL=1 ;;
	--tailscale-port) TS_PORT=${2:?--tailscale-port butuh angka}; shift ;;
	--tailscale-port=*) TS_PORT=${1#*=} ;;
	--no-backup-timer) BACKUP_TIMER=0 ;;
	--dry-run | --coba) DRY=1 ;;
	-h | --help) sed -n '2,27p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
	*) echo "Opsi tidak dikenal: $1 (lihat --help)" >&2; exit 2 ;;
	esac
	shift
done

# ---------- tampilan ----------
if [ -t 1 ]; then B=$'\e[1m'; G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'; N=$'\e[0m'; else B='' G='' Y='' R='' N=''; fi
LANGKAH=0
langkah() { LANGKAH=$((LANGKAH + 1)); echo; echo "${B}[$LANGKAH/7] $*${N}"; }
info() { echo "  $*"; }
ok() { echo "  ${G}ok${N} $*"; }
warn() { echo "  ${Y}PERINGATAN:${N} $*"; }
gagal() { echo; echo "${R}GAGAL:${N} $*" >&2; exit 1; }
# Jalankan perintah yang mengubah sistem (dalam --dry-run hanya ditampilkan).
jalan() {
	if [ "$DRY" = 1 ]; then echo "  [coba] $*"; else "$@"; fi
}

case "$PORT" in "" | *[!0-9]*) [ -z "$PORT" ] || gagal "PORT harus angka: $PORT" ;; esac
case "$TS_PORT" in "" | *[!0-9]*) gagal "port Tailscale harus angka: $TS_PORT" ;; esac
[ "$FUNNEL" = 1 ] && TAILSCALE=1
if [ "$FUNNEL" = 1 ]; then
	case "$TS_PORT" in 443 | 8443 | 10000) ;; *) gagal "Tailscale Funnel hanya boleh port 443, 8443, atau 10000 (diminta: $TS_PORT)" ;; esac
fi

if [ "$(id -u)" -ne 0 ] && [ "$DRY" != 1 ]; then
	gagal "jalankan dengan sudo:  sudo ./install.sh  (atau lihat dulu: ./install.sh --dry-run)"
fi

# ---------- pemilik repo: server berjalan sebagai pengguna ini, bukan root ----------
OWNER=${SUDO_USER:-}
if [ -z "$OWNER" ] || [ "$OWNER" = root ]; then OWNER=$(stat -c %U "$ROOT"); fi
[ "$(id -u)" -ne 0 ] && OWNER=$(id -un)
OWNER_GROUP=$(id -gn "$OWNER")
OWNER_HOME=$(getent passwd "$OWNER" | cut -d: -f6)
[ -n "$OWNER_HOME" ] || OWNER_HOME=$ROOT
# Perintah sebagai pemilik repo (git/go di repo milik orang lain sebagai root ditolak git & merusak izin berkas).
sebagai() {
	if [ "$(id -u)" -ne 0 ] || [ "$OWNER" = root ]; then
		env HOME="$OWNER_HOME" "$@"
	elif command -v runuser >/dev/null 2>&1; then
		runuser -u "$OWNER" -- env HOME="$OWNER_HOME" "$@"
	else
		sudo -u "$OWNER" env HOME="$OWNER_HOME" "$@"
	fi
}

echo "${B}Pemasang Game_server${N}"
info "folder   : $ROOT"
info "pengguna : $OWNER (server berjalan sebagai pengguna ini)"
[ "$OWNER" = root ] && warn "folder repo milik root; server akan berjalan sebagai root. Lebih aman: clone sebagai pengguna biasa."
[ "$DRY" = 1 ] && info "mode     : ${Y}--dry-run${N} (tidak ada yang diubah)"
[ "$FUNNEL" = 1 ] && warn "--funnel: server akan bisa diakses PUBLIK dari internet (siapa pun yang tahu alamatnya)"

MULAI=$(date +%s)

# ---------- 1. sistem & prasyarat ----------
langkah "Memeriksa sistem & prasyarat"
DISTRO=unknown
DISTRO_NAME=Linux
if [ -r /etc/os-release ]; then
	# shellcheck disable=SC1091
	. /etc/os-release
	DISTRO=${ID:-unknown}
	DISTRO_NAME=${PRETTY_NAME:-$DISTRO}
fi
case "$(uname -m)" in
x86_64 | amd64) GOARCH=amd64 ;;
aarch64 | arm64) GOARCH=arm64 ;;
armv7* | armv6* | armhf) GOARCH=armv6l ;;
i386 | i686) GOARCH=386 ;;
riscv64) GOARCH=riscv64 ;;
ppc64le) GOARCH=ppc64le ;;
*) gagal "arsitektur $(uname -m) belum didukung pemasang ini" ;;
esac
info "sistem   : $DISTRO_NAME, $(uname -m)"

PKG=
if command -v apt-get >/dev/null 2>&1; then PKG=apt
elif command -v dnf >/dev/null 2>&1; then PKG=dnf
elif command -v pacman >/dev/null 2>&1; then PKG=pacman
elif command -v zypper >/dev/null 2>&1; then PKG=zypper
elif command -v apk >/dev/null 2>&1; then PKG=apk
fi

APT_UPDATED=0
pasang_paket() {
	[ $# -gt 0 ] || return 0
	info "memasang: $*"
	case "$PKG" in
	apt)
		if [ "$APT_UPDATED" = 0 ]; then jalan env DEBIAN_FRONTEND=noninteractive apt-get update -qq; APT_UPDATED=1; fi
		jalan env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends "$@" ;;
	dnf) jalan dnf install -y -q "$@" ;;
	pacman) jalan pacman -S --needed --noconfirm "$@" ;;
	zypper) jalan zypper --non-interactive install "$@" ;;
	apk) jalan apk add --no-cache "$@" ;;
	*) gagal "pengelola paket tidak dikenal; pasang sendiri: $*" ;;
	esac
}

KURANG=()
for c in git make curl python3 tar; do
	command -v "$c" >/dev/null 2>&1 || KURANG+=("$c")
done
[ -d /etc/ssl/certs ] || KURANG+=(ca-certificates)
if [ ${#KURANG[@]} -gt 0 ]; then
	pasang_paket "${KURANG[@]}"
else
	ok "git, make, curl, python3, tar sudah ada"
fi
HAS_SYSTEMD=0
[ -d /run/systemd/system ] && command -v systemctl >/dev/null 2>&1 && HAS_SYSTEMD=1
if [ "$HAS_SYSTEMD" = 1 ]; then ok "systemd ada"; else warn "systemd tidak ditemukan: server dibangun, tetapi layanan tidak dipasang"; fi

# ---------- 2. Go ----------
langkah "Memeriksa Go"
GO_NEED=$(awk '$1 == "go" {print $2; exit}' go.mod)
# versi_ge A B: benar bila A >= B (format 1.24.4).
versi_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]; }
versi_go() { "$1" env GOVERSION 2>/dev/null | sed 's/^go//'; }
GO=
cari_go() {
	GO=
	local c v
	for c in "$(command -v go 2>/dev/null || true)" "$GO_DIR/bin/go" /usr/lib/go/bin/go /usr/lib/go-*/bin/go /usr/lib/golang/bin/go; do
		[ -n "$c" ] && [ -x "$c" ] || continue
		v=$(GOTOOLCHAIN=local versi_go "$c")
		if [ -n "$v" ] && versi_ge "$v" "$GO_NEED"; then GO=$c; return 0; fi
	done
	return 1
}
if cari_go; then
	ok "Go $(GOTOOLCHAIN=local versi_go "$GO") di $GO (butuh >= $GO_NEED)"
else
	info "Go >= $GO_NEED belum ada"
	# Coba paket distro dulu, bila versinya cukup.
	CAND=
	case "$PKG" in
	apt)
		[ "$APT_UPDATED" = 1 ] || { jalan env DEBIAN_FRONTEND=noninteractive apt-get update -qq; APT_UPDATED=1; }
		CAND=$(apt-cache policy golang-go 2>/dev/null | awk '/Candidate:/ {print $2}' | sed -E 's/^[0-9]+://; s/[~+-].*//') ;;
	dnf) CAND=$(dnf -q info golang 2>/dev/null | awk -F': *' '/^Version/ {print $2; exit}') ;;
	pacman) CAND=$(pacman -Si go 2>/dev/null | awk -F': *' '/^Version/ {print $2; exit}' | sed -E 's/^[0-9]+://; s/-.*//') ;;
	esac
	# Paket distro sering hanya mencantumkan 1.24 (tanpa patch); versi sebenarnya diperiksa lagi setelah dipasang.
	if [ -n "$CAND" ] && versi_ge "$CAND" "$(echo "$GO_NEED" | cut -d. -f1,2)"; then
		info "paket distro menawarkan Go $CAND"
		case "$PKG" in apt) pasang_paket golang-go ;; dnf) pasang_paket golang ;; pacman) pasang_paket go ;; esac
		[ "$DRY" = 1 ] || cari_go || true
	fi
	if [ -z "$GO" ]; then
		TARBALL="go$GO_NEED.linux-$GOARCH.tar.gz"
		info "mengunduh Go resmi $TARBALL dari go.dev ke $GO_DIR"
		if [ "$DRY" = 1 ]; then
			echo "  [coba] unduh https://go.dev/dl/$TARBALL, periksa sha256, ekstrak ke $GO_DIR"
			GO=$GO_DIR/bin/go
		else
			TMPGO=$(mktemp -d)
			trap 'rm -rf "$TMPGO"' EXIT
			SUM=$(curl -fsSL "https://go.dev/dl/?mode=json&include=all" | python3 -c '
import json, sys
name = sys.argv[1]
for rel in json.load(sys.stdin):
    for f in rel.get("files", []):
        if f.get("filename") == name:
            print(f["sha256"]); sys.exit(0)
sys.exit(1)' "$TARBALL") || gagal "tidak menemukan $TARBALL di go.dev (periksa internet)"
			CURL_PROG=-sS; [ -t 1 ] && CURL_PROG=--progress-bar
			curl -fL "$CURL_PROG" -o "$TMPGO/$TARBALL" "https://go.dev/dl/$TARBALL" || gagal "unduhan Go gagal"
			echo "$SUM  $TMPGO/$TARBALL" | sha256sum -c --quiet - || gagal "sha256 Go tidak cocok"
			rm -rf "$GO_DIR.baru"
			mkdir -p "$GO_DIR.baru"
			tar -C "$GO_DIR.baru" --strip-components=1 -xzf "$TMPGO/$TARBALL"
			rm -rf "$GO_DIR"
			mv "$GO_DIR.baru" "$GO_DIR"
			rm -rf "$TMPGO"
			trap - EXIT
			cari_go || gagal "Go di $GO_DIR tidak bisa dijalankan"
		fi
	fi
	ok "memakai Go di $GO"
	if [ "$GO" = "$GO_DIR/bin/go" ]; then info "(tambahkan ke PATH bila ingin memakai go sendiri: export PATH=\$PATH:$GO_DIR/bin)"; fi
fi

# ---------- 3. bangun ----------
langkah "Membangun server (bin/gameserver)"
case "$GOARCH" in arm64 | armv6l | riscv64)
	[ -d "$OWNER_HOME/.cache/go-build" ] || warn "build pertama di mesin ARM lemah (STB/Pi) bisa ±10 menit; harap tunggu" ;;
esac
COMMIT=$(sebagai git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo dev)
if [ "$DRY" = 1 ]; then
	echo "  [coba] (sebagai $OWNER) CGO_ENABLED=0 go build -o bin/gameserver ./cmd/gameserver"
else
	T0=$(date +%s)
	sebagai mkdir -p "$ROOT/bin" "$ROOT/data"
	sebagai env PATH="$(dirname "$GO"):$PATH" CGO_ENABLED=0 GOTOOLCHAIN=local \
		"$GO" build -trimpath -ldflags "-X github.com/MiftahulKhoiri/Game_server/internal/version.Commit=$COMMIT" \
		-o "$ROOT/bin/gameserver.baru" ./cmd/gameserver || gagal "build gagal (lihat pesan di atas)"
	mv -f "$ROOT/bin/gameserver.baru" "$ROOT/bin/gameserver"
	ok "bin/gameserver ($COMMIT) dibangun dalam $(($(date +%s) - T0)) detik"
fi

# ---------- 4. konfigurasi ----------
langkah "Konfigurasi $ENV_FILE"
port_dari_env() { sed -nE 's/^[[:space:]]*GAME_ADDR=[^:]*:([0-9]+).*/\1/p' "$1" 2>/dev/null | tail -n1; }
OLD_PORT=
[ -f "$ENV_FILE" ] && OLD_PORT=$(port_dari_env "$ENV_FILE")
if [ -z "$PORT" ]; then PORT=${OLD_PORT:-8090}; fi

SVC_ACTIVE=0
[ "$HAS_SYSTEMD" = 1 ] && systemctl is-active --quiet gameserver.service 2>/dev/null && SVC_ACTIVE=1
# Port terpakai oleh program lain? (gameserver kita sendiri di port yang sama tidak dihitung)
if command -v ss >/dev/null 2>&1 && [ -n "$(ss -ltnH "sport = :$PORT" 2>/dev/null)" ]; then
	if [ "$SVC_ACTIVE" = 1 ] && [ "$PORT" = "${OLD_PORT:-8090}" ]; then
		ok "port $PORT dipakai gameserver yang sedang berjalan (akan dimulai ulang)"
	else
		PEMAKAI=$(ss -ltnpH "sport = :$PORT" 2>/dev/null | grep -o 'users:(("[^"]*"' | head -n1 | cut -d'"' -f2)
		gagal "port $PORT sudah dipakai program lain (${PEMAKAI:-tidak diketahui}). Pakai port lain: sudo PORT=8091 ./install.sh"
	fi
else
	ok "port $PORT bebas"
fi

if [ -f "$ENV_FILE" ]; then
	ok "$ENV_FILE sudah ada, tidak ditimpa"
	if [ "$PORT" != "${OLD_PORT:-8090}" ]; then
		info "mengubah GAME_ADDR di $ENV_FILE menjadi :$PORT"
		if grep -qE '^[[:space:]]*GAME_ADDR=' "$ENV_FILE"; then
			jalan sed -i -E "s|^[[:space:]]*GAME_ADDR=.*|GAME_ADDR=:$PORT|" "$ENV_FILE"
		else
			jalan sh -c "echo 'GAME_ADDR=:$PORT' >> '$ENV_FILE'"
		fi
	fi
else
	info "membuat $ENV_FILE dari deploy/gameserver.env.example (port $PORT)"
	jalan mkdir -p "$ETC_DIR"
	if [ "$DRY" != 1 ]; then
		sed -E "s|^GAME_ADDR=.*|GAME_ADDR=:$PORT|; s|@HOME@|$OWNER_HOME|g" deploy/gameserver.env.example > "$ENV_FILE"
		chmod 644 "$ENV_FILE"
	fi
fi

# ---------- 5. layanan systemd ----------
langkah "Layanan sistem gameserver.service"
render() { sed -e "s|@USER@|$OWNER|g; s|@GROUP@|$OWNER_GROUP|g; s|@ROOT@|$ROOT|g; s|@HOME@|$OWNER_HOME|g; s|@ENV_FILE@|$ENV_FILE|g" "$1"; }
pasang_unit() { # pasang_unit <template> <nama>; kembali 0 bila berubah
	local baru
	baru=$(render "$1")
	if [ -f "$UNIT_DIR/$2" ] && [ "$(cat "$UNIT_DIR/$2")" = "$baru" ]; then
		ok "$UNIT_DIR/$2 sudah terbaru"
		return 1
	fi
	info "menulis $UNIT_DIR/$2"
	[ "$DRY" = 1 ] || printf '%s\n' "$baru" > "$UNIT_DIR/$2"
	return 0
}
if [ "$HAS_SYSTEMD" = 1 ]; then
	# Pemasangan lama (layanan tingkat pengguna) bentrok di port yang sama: matikan dulu.
	OLD_USER_UNIT="$OWNER_HOME/.config/systemd/user/gameserver.service"
	if [ -f "$OLD_USER_UNIT" ] && [ "$OWNER" != root ]; then
		warn "ada layanan pengguna lama ($OLD_USER_UNIT); dimatikan & dilepas (diganti layanan sistem)"
		UID_OWNER=$(id -u "$OWNER")
		for u in gameserver-backup.timer gameserver.service; do
			jalan sebagai env XDG_RUNTIME_DIR="/run/user/$UID_OWNER" systemctl --user disable --now "$u" >/dev/null 2>&1 || true
		done
		jalan rm -f "$OLD_USER_UNIT" "$OWNER_HOME/.config/systemd/user/gameserver-backup.service" "$OWNER_HOME/.config/systemd/user/gameserver-backup.timer"
	fi
	pasang_unit deploy/gameserver.service.in gameserver.service || true
	if [ "$BACKUP_TIMER" = 1 ]; then
		pasang_unit deploy/gameserver-backup.service.in gameserver-backup.service || true
		pasang_unit deploy/gameserver-backup.timer gameserver-backup.timer || true
	fi
	jalan systemctl daemon-reload
	jalan systemctl enable --quiet gameserver.service
	# Selalu dimulai ulang: program baru dibangun / konfigurasi mungkin berubah.
	jalan systemctl restart gameserver.service
	[ "$BACKUP_TIMER" = 1 ] && jalan systemctl enable --now --quiet gameserver-backup.timer

	if [ "$DRY" != 1 ]; then
		SEHAT=0
		for _ in $(seq 1 40); do
			if curl -fsS --max-time 2 "http://127.0.0.1:$PORT/healthz" >/dev/null 2>&1; then SEHAT=1; break; fi
			sleep 0.5
		done
		if [ "$SEHAT" = 1 ]; then
			ok "server menjawab http://127.0.0.1:$PORT/healthz"
		else
			journalctl -u gameserver.service -n 20 --no-pager >&2 || true
			gagal "server tidak menjawab /healthz. Lihat: journalctl -u gameserver -n 50"
		fi
	fi
else
	info "lewati (tanpa systemd). Jalankan manual: cd $ROOT && set -a && . $ENV_FILE && set +a && ./bin/gameserver"
fi

# ---------- 6. Tailscale (opsional) ----------
if [ "$FUNNEL" = 1 ]; then
	langkah "Tailscale Funnel (HTTPS publik)"
	TS_MODE=funnel TS_CMD=funnel TS_KET="PUBLIK lewat internet"
else
	langkah "Tailscale (HTTPS khusus tailnet)"
	TS_MODE=serve TS_CMD=serve TS_KET="hanya tailnet, bukan funnel"
fi
TS_URL=
TS_LABEL=
if [ "$TAILSCALE" != 1 ]; then
	info "lewati (tambahkan --tailscale untuk https://<mesin>.<tailnet>.ts.net:$TS_PORT khusus tailnet,"
	info "        atau --funnel untuk alamat yang sama tetapi publik tanpa aplikasi Tailscale di HP)"
elif ! command -v tailscale >/dev/null 2>&1; then
	warn "perintah tailscale tidak ada; pasang & login Tailscale dulu (https://tailscale.com/download/linux), lalu ulangi"
else
	TS_HOST=$(tailscale status --json 2>/dev/null | python3 -c 'import json,sys
d = json.load(sys.stdin)
print(d.get("Self", {}).get("DNSName", "").rstrip(".") if d.get("BackendState") == "Running" else "")' 2>/dev/null || true)
	if [ -z "$TS_HOST" ]; then
		warn "Tailscale belum login/berjalan (sudo tailscale up), bagian ini dilewati"
	else
		[ "$FUNNEL" = 1 ] && warn "Funnel membuka https://$TS_HOST:$TS_PORT ke INTERNET; akun game tetap butuh kata sandi"
		SEBELUM=$(tailscale serve status --json 2>/dev/null || echo '{}')
		TARGET="http://127.0.0.1:$PORT"
		# Periksa entri yang sudah ada di port ini:
		#   serve-kita / funnel-kita = sudah menunjuk ke server ini (tailnet / publik), lain = milik layanan lain, kosong.
		CEK=$(printf '%s' "$SEBELUM" | python3 -c 'import json,sys
d = json.loads(sys.stdin.read() or "{}") or {}
host, port, target = sys.argv[1], sys.argv[2], sys.argv[3]
key = "%s:%s" % (host, port)
web = (d.get("Web") or {}).get(key)
funnel = key in (d.get("AllowFunnel") or {})
if web:
    h = web.get("Handlers") or {}
    kita = list(h) == ["/"] and h["/"].get("Proxy", "").rstrip("/") == target
    print(("funnel-kita" if funnel else "serve-kita") if kita else "lain")
elif funnel or port in (d.get("TCP") or {}):
    print("lain")
else:
    print("kosong")' "$TS_HOST" "$TS_PORT" "$TARGET")
		PASANG=0
		case "$TS_MODE:$CEK" in
		serve:serve-kita) ok "tailscale serve :$TS_PORT -> $TARGET sudah ada (khusus tailnet)" ;;
		funnel:funnel-kita) ok "tailscale funnel :$TS_PORT -> $TARGET sudah ada (publik)" ;;
		funnel:serve-kita) info "entri serve :$TS_PORT -> $TARGET sudah ada (khusus tailnet); dijadikan publik (funnel)"; PASANG=1 ;;
		serve:funnel-kita) gagal "port $TS_PORT sudah PUBLIK (funnel) ke server ini. Pakai: sudo ./install.sh --funnel
       atau jadikan khusus tailnet dulu: sudo tailscale funnel --https=$TS_PORT off" ;;
		*:kosong) PASANG=1 ;;
		*) gagal "port Tailscale $TS_PORT sudah dipakai entri lain ($CEK). Pilih port lain: --tailscale-port 8444 (funnel: 443/8443/10000)" ;;
		esac
		if [ "$PASANG" = 1 ]; then
			info "tailscale $TS_CMD --bg --https=$TS_PORT $TARGET ($TS_KET)"
			if [ "$DRY" != 1 ]; then
				tailscale "$TS_CMD" --bg --yes --https="$TS_PORT" "$TARGET" >/dev/null 2>&1 \
					|| tailscale "$TS_CMD" --bg --https="$TS_PORT" "$TARGET" >/dev/null \
					|| { [ "$FUNNEL" = 1 ] && warn "Funnel butuh HTTPS & atribut \"funnel\" di kebijakan tailnet (admin console > Access controls)"
						gagal "tailscale $TS_CMD gagal"; }
				SESUDAH=$(tailscale serve status --json 2>/dev/null || echo '{}')
				# Semua entri lama harus tetap sama persis; entri baru harus sesuai mode (funnel / bukan funnel).
				SEBELUM="$SEBELUM" SESUDAH="$SESUDAH" python3 -c 'import json,os,sys
a = json.loads(os.environ["SEBELUM"].strip() or "{}") or {}
b = json.loads(os.environ["SESUDAH"].strip() or "{}") or {}
def walk(x, y, path):
    if isinstance(x, dict):
        if not isinstance(y, dict): sys.exit("berubah: " + path)
        for k in x: walk(x[k], y.get(k), path + "/" + k)
    elif x != y:
        sys.exit("berubah: " + path)
walk(a, b, "")
key, mode, target = sys.argv[1], sys.argv[2], sys.argv[3]
h = ((b.get("Web") or {}).get(key) or {}).get("Handlers") or {}
if list(h) != ["/"] or h["/"].get("Proxy", "").rstrip("/") != target: sys.exit("entri baru tidak menunjuk ke " + target)
publik = key in (b.get("AllowFunnel") or {})
if mode == "serve" and publik: sys.exit("port baru ikut terbuka ke internet (funnel)")
if mode == "funnel" and not publik: sys.exit("funnel belum aktif untuk " + key)
lain = set(b.get("AllowFunnel") or {}) - set(a.get("AllowFunnel") or {}) - {key}
if lain: sys.exit("funnel baru di luar port ini: " + ", ".join(sorted(lain)))' "$TS_HOST:$TS_PORT" "$TS_MODE" "$TARGET" \
					|| gagal "pemeriksaan tailscale $TS_CMD: entri lama berubah! Periksa: tailscale serve status"
				ok "entri serve/funnel lain tidak berubah"
			fi
		fi
		if [ "$DRY" != 1 ]; then
			mkdir -p "$ETC_DIR"
			printf 'TS_HOST=%s\nTS_PORT=%s\nTS_TARGET=%s\nTS_MODE=%s\n' "$TS_HOST" "$TS_PORT" "$TARGET" "$TS_MODE" > "$STATE_FILE"
		fi
		TS_URL="https://$TS_HOST:$TS_PORT"
		if [ "$FUNNEL" = 1 ]; then TS_LABEL="publik (Funnel), HP tanpa aplikasi Tailscale"; else TS_LABEL="khusus tailnet, HP perlu aplikasi Tailscale"; fi
	fi
fi

# ---------- 7. ringkasan ----------
langkah "Selesai"
LAN=$(hostname -I 2>/dev/null | tr ' ' '\n' | grep -E '^[0-9]+\.' | grep -v '^100\.' | head -n1 || true)
STATUS="(tidak dipasang)"
[ "$HAS_SYSTEMD" = 1 ] && STATUS="$(systemctl is-active gameserver.service 2>/dev/null || true), $(systemctl is-enabled gameserver.service 2>/dev/null || true)"
VER=$(curl -fsS --max-time 2 "http://127.0.0.1:$PORT/v1/version" 2>/dev/null | python3 -c 'import json,sys;d=json.load(sys.stdin);print(d["server"], "("+d["commit"]+")")' 2>/dev/null || echo "?")
cat <<EOF
  Versi server : $VER
  Layanan      : gameserver.service ($STATUS), berjalan sebagai $OWNER
  Lokal        : http://127.0.0.1:$PORT
EOF
[ -n "$LAN" ] && echo "  Jaringan     : http://$LAN:$PORT   (isi di HP: Sambungkan ke server / Pengaturan > Server; HP di wifi yang sama)"
[ -n "$TS_URL" ] && echo "  HTTPS        : ${B}$TS_URL${N}   [$TS_LABEL]"
cat <<EOF
  Database     : $ROOT/data/game.db
  Konfigurasi  : $ENV_FILE   (ubah lalu: sudo systemctl restart gameserver)
  Katalog game : $ROOT/catalog   (salin dari mesin editor, lihat docs/INSTALL.md)
  Log          : journalctl -u gameserver -f
  Perbarui     : git pull && sudo ./install.sh
  Copot        : sudo ./scripts/uninstall.sh   (database tetap; --hapus-data untuk ikut menghapus)
  Waktu pasang : $(($(date +%s) - MULAI)) detik
EOF
[ "$DRY" = 1 ] && echo "  ${Y}Mode --dry-run: tidak ada yang diubah.${N}"
exit 0
