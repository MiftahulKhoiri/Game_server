# DUNIA-LUAR: titik aman (baca ini untuk melanjutkan)
Bahan antara: /home/claude/kerja/bahan/luar/ (tex, alfa, model, kartu, alat). Skrip pembuat: tools/tld_aset/luar/. Berat -> flock /tmp/berat.lock
Rancangan: satu bahan padat berlarik (bahan.gd) utk semua benda keras; flora larik RGBA 1024 (kulit+kartu daun); pohon MultiMesh + impostor;
tanah satu shader splat; bangunan & benda python->biner->.res; dipanggang per petak-besar 16x16.
SELESAI: assets/bahan + bahan.gd + rakit_bahan.gd + padat.gdshader; larik tanah assets/alam/tanah_{d,n}.jpg; penyalur ke dalam.gd di world_build.gd
SEDANG: kartu daun (kartu.py) -> larik flora -> tumbuhan
BERIKUTNYA: bangunan desa, tanah, penempatan (luar.gd), langit, desa_awal, foto; lalu hutan, perbatasan, gunung, arena
