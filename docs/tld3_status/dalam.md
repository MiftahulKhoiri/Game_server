# DUNIA-DALAM — titik aman
Bahan antara: /home/claude/kerja/bahan/dalam/ (ph/ model & tex/ tekstur Poly Haven CC0, bahan/ lapis, keluar/ mesh panggang, foto/).
Alat (di repo): tools/tld_aset/dalam/: unduh.py, tekstur.py (bahan+lembar larik), barang.py (atlas barang), dasar.py (perakit+panggang Cycles), gotik.py (perlengkapan gotik), takhta.py, jadikan.gd (json/bin -> .scn).
Hasil (di repo): client/games/adventure/assets/dalam/{bahan,shader,peta}, scripts/visual/dalam.gd.
Alur satu peta: bahan/dalam/panggang.sh takhta.py [cepat] -> bahan/dalam/jadi.sh ruang_takhta i (i = impor) -> bahan/dalam/f.sh ruang_takhta "x,z,yaw;..." nama [mutu] -> lihat bahan/dalam/foto/nama.jpg
Python butuh: pip pyoidn scikit-image opencv-python-headless bpy.
[selesai] bahan, atlas, perakit, shader, dalam.gd, takhta.py versi pertama terpanggang (cepat).
[sedang] menilai & memoles ruang_takhta.
[berikut] istana_kegelapan -> foto ke main -> gua_goblin -> gua_batu -> 7 ruangan -> peti/benda -> arena -> uji & ASSETS.md.
