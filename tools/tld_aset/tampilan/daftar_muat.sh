#!/usr/bin/env bash
# Membuat ulang client/games/the_last_dragon_2/data/muat.json. Jalankan setiap aset atau pembangun peta berubah.
set -eu; cd "$(dirname "$0")/../../.."; G="${GODOT:-godot}"; T=$(mktemp -d)
for m in desa_awal perbatasan hutan_lebat gua_goblin gunung_batu gua_batu istana_kegelapan ruang_takhta toko_ramuan rumah_makan rumah_sehat toko_peralatan aula_pelatihan penginapan rumah_pemain; do
	TLD_MAP=$m TLD_VIEWS="${TITIK:-4,4,0}" TLD_SCRIPT=$PWD/client/tests/tld_daftar_muat.gd TLD_OUT=$T/$m.txt timeout 200 "$G" --headless --path client -s res://tests/tld_foto.gd >/dev/null 2>&1 || true
done
python3 - "$T" <<'P'
import sys,glob,json,os,collections
d={os.path.basename(f)[:-4]:[l.strip() for l in open(f) if l.strip()] for f in glob.glob(sys.argv[1]+'/*.txt')}
c=collections.Counter(p for v in d.values() for p in v); semua=sorted(p for p,n in c.items() if n==len(d))
o={"semua":semua}; [o.update({k:sorted(set(v)-set(semua))}) for k,v in sorted(d.items())]
json.dump(o,open('client/games/the_last_dragon_2/data/muat.json','w'),indent=0); print({k:len(v) for k,v in o.items()})
P
rm -rf "$T"
