# DUNIA-DALAM — titik aman
Bahan antara: /home/claude/kerja/bahan/dalam/ (ph/ model & tex/ tekstur Poly Haven CC0, bahan/ lapis, keluar/ mesh panggang, foto/).
Alat (di repo): tools/tld_aset/dalam/: unduh.py, tekstur.py (bahan+lembar larik), barang.py (atlas barang), dasar.py (perakit+panggang Cycles), gotik.py (perlengkapan gotik), takhta.py, jadikan.gd (json/bin -> .scn).
Hasil (di repo): client/games/adventure/assets/dalam/{bahan,shader,peta}, scripts/visual/dalam.gd.
Alur satu peta: bahan/dalam/panggang.sh takhta.py [cepat] -> bahan/dalam/jadi.sh ruang_takhta i (i = impor) -> bahan/dalam/f.sh ruang_takhta "x,z,yaw;..." nama [mutu] -> lihat bahan/dalam/foto/nama.jpg
Python butuh: pip pyoidn scikit-image opencv-python-headless bpy.
[selesai] bahan, atlas, perakit, shader, dalam.gd, takhta.py versi pertama terpanggang (cepat).
[sedang] menilai & memoles ruang_takhta.
[berikut] istana_kegelapan -> foto ke main -> gua_goblin -> gua_batu -> 7 ruangan -> peti/benda -> arena -> uji & ASSETS.md.
[selesai] dasar istana.py & gua.py (SDF gua, gua_dasar.py), bongkah.py. [sedang] panggang penuh istana+takhta (antre.sh), nilai gua
[selesai ditulis, belum dinilai] benteng.py (gua_batu), desa.py (7 ruangan). Panggang: panggang.sh benteng.py|gua.py|istana.py|takhta.py|"desa.py cepat toko_ramuan"
[ditulis] arena.py (4 arena). Koreksi koordinator (netral, hangat, patri titik terang) diterapkan di istana/takhta; panggang takhta penuh + gua cepat berjalan 12:54
[17:25] lanjut setelah jeda: antre cepat takhta,istana,arena,gua
[17:55] takhta cepat v2 terpasang & bagus; perbaikan: sapu() terbalik sudah betul, 'halang' = penghalang cahaya saja, desa beratap halang. Antre cepat: istana benteng gua arena desa -> lalu jadi.sh + foto tiap peta
[17:58] peti.py + chest.gd baru; gua cepat <1 GB berjalan (gua.log); berikut: jadi.sh MESH_PETI, foto peti, arena+desa cepat, uji
[18:23] gua cepat jadi+terpasang; desa+arena cepat berjalan
[25 Des 00:32] lanjut: antre desa,arena,benteng cepat lewat flock; gua cepat sudah terpasang + batas jarak (82-89 draw, 142-185 rb)
[00:37] genangan & sungai gua bagus; foto di /tmp/bukti_tld3/dalam; menunggu desa cepat
[00:44] koreksi koordinator diterapkan di skrip/shader (karpet, kristal, tengkorak pindaian, genangan, pudar, tungku, peti). Atlas barang BERUBAH -> SEMUA peta & bongkah.py/MESH harus dipanggang ulang
[00:59] arena 4 buah terpasang & bagus
[01:10] 7 ruangan+benteng cepat terpasang, bagus. PANGGANG PENUH berjalan berurutan (antre2.sh): takhta istana benteng desa arena gua -> tiap selesai (log_<nama>.py.log berisi 'selesai') jalankan jadi.sh <peta> i. Gua/istana/takhta di repo sekarang masih memakai atlas LAMA sampai dipasang ulang
[01:19] uji baru client/tests/tld_dalam_test.gd; e2e.gd disesuaikan 2 pemeriksaan bentuk
[01:19] antre penuh pindah ke antre3.sh (tanpa flock krn <1 GB, ada penjaga); catatan di antre3.log
