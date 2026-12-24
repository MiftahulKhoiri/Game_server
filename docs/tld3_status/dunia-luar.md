# DUNIA-LUAR: titik aman (baca ini untuk melanjutkan)
Bahan antara: /home/claude/kerja/bahan/luar/ (tex, alfa, model, kartu, alat). Skrip pembuat: tools/tld_aset/luar/. Berat -> flock /tmp/berat.lock
Rancangan: satu bahan padat berlarik (bahan.gd) utk semua benda keras; flora larik RGBA 1024 (kulit+kartu daun); pohon MultiMesh + impostor;
tanah satu shader splat; bangunan & benda python->biner->.res; dipanggang per petak-besar 16x16.
SELESAI: assets/bahan + bahan.gd + rakit_bahan.gd + padat.gdshader; larik tanah assets/alam/tanah_{d,n}.jpg; penyalur ke dalam.gd di world_build.gd
SEDANG: kartu daun (kartu.py) -> larik flora -> tumbuhan
BERIKUTNYA: bangunan desa, tanah, penempatan (luar.gd), langit, desa_awal, foto; lalu hutan, perbatasan, gunung, arena
[12:55] SELESAI: larik flora (flora_larik.py), pohon & rumput (tumbuhan.py -> assets/alam/flora/*.res), 16 bangunan (bangunan.py -> assets/bangunan/*.res). Alur: python3 X.py /home/claude/kerja/bahan/luar/bin/<flora|bangunan|benda>; /home/claude/kerja/bahan/luar/alat/luar/impor.sh <bin> res://...
SEDANG: benda.py (palisade, gapura, tenda, batu, dst), lalu luar.gd (penempatan), tanah.gd, langit
[13:10] SELESAI: benda.py -> assets/bangunan/benda/*.res (pagar, gapura, tenda, batu, dst.; benda.json berisi titik asap/lampu).
SEDANG: scripts/visual/tanah.gd (tanah+air+lava), luar.gd (penempatan pohon/batu/bangunan), langit.gd; panggang ke assets/alam/peta/<peta>.res (MeshLibrary)
[13:25] SELESAI: tanah.py (assets/alam/peta/*.png + bin/peta), shader tanah/air/lava/padang/langit/pohon_jauh/asap/api, tanah.gd, langit.gd, atlas pohon_jauh.webp (jauh.gd).
SEDANG: luar.gd + panggang.gd (gabung bin/peta + benda statis -> assets/alam/peta/<peta>.res), sambungkan world_build.gd
[17:25] world_build.gd SUDAH menyalurkan 4 peta luar ke scripts/visual/luar.gd (desa_awal tampil bagus). Foto: /home/claude/kerja/bahan/luar/alat/f.sh <peta> <keluar> "x,z,yaw,jam,hujan;..." [mutu]; hitung segitiga: seg.sh; panggang ulang: tools/tld_aset/luar/panggang.sh
SEDANG: poles desa (rumput helai, genangan, segitiga <=250rb Seimbang) -> kirim lembar ke main -> hutan -> perbatasan -> gunung (butuh mesh gunung_api di benda.py) -> luar_arena.gd (masih kosong) -> sesuaikan e2e -> ASSETS.md -> laporan
[18:00] hutan tampil; koreksi koordinator: pohon penghalang hilang utuh, malam hutan (kunang-kunang/obor), birch, rumput datar hutan, tepi alun-alun organik, tanaman ladang, segitiga desa<=250rb
[18:40] perbatasan OK, bayangan pohon pakai mesh *_bayang; sedang gunung, lalu arena, lalu e2e
