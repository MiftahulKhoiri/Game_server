#!/usr/bin/env bash
# Peta Juragan Cargo (peta/<id>/dunia.scn, 26-41 MB) disimpan di Git sebagai bagian 8 MB supaya bisa dikirim
# lewat internet lambat (GitHub memutus kiriman yang terlalu lama).
#   scripts/juragan-peta.sh gabung   bagian -> dunia.scn (dipanggil otomatis oleh build-game-pack.sh)
#   scripts/juragan-peta.sh pecah    dunia.scn -> bagian (jalankan setelah peta dibangun ulang, sebelum commit)
set -euo pipefail
cd "$(dirname "$0")/../client/games/juragan_cargo/peta"
case "${1:-}" in
gabung)
	for d in */; do
		d="${d%/}"
		[ -f "$d/dunia.sha256" ] || continue
		if [ -f "$d/dunia.scn" ]; then
			(cd "$d" && sha256sum -c --quiet dunia.sha256) || {
				echo "$d/dunia.scn berbeda dari bagiannya. Bila peta memang dibangun ulang: $0 pecah" >&2; exit 1; }
			continue
		fi
		cat "$d"/dunia.scn.bagian-* >"$d/dunia.scn.tmp"
		mv "$d/dunia.scn.tmp" "$d/dunia.scn"
		(cd "$d" && sha256sum -c --quiet dunia.sha256) || { rm -f "$d/dunia.scn"; echo "Bagian peta $d rusak" >&2; exit 1; }
		echo "Peta $d disatukan"
	done ;;
pecah)
	for f in */dunia.scn; do
		d="$(dirname "$f")"
		rm -f "$d"/dunia.scn.bagian-*
		split -b 8M -d -a 2 "$f" "$d/dunia.scn.bagian-"
		(cd "$d" && sha256sum dunia.scn >dunia.sha256)
	done ;;
*) echo "Pakai: $0 gabung|pecah" >&2; exit 2 ;;
esac
