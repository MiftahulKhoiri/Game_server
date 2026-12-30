# Juragan Cargo: sumber aset dan lisensi

Semua gambar dan model luar berlisensi **CC0 1.0** (domain publik); suara alat musik radio memakai soundfont berlisensi **MIT** (lihat Musik radio). Sisanya dibuat sendiri dengan skrip di `tools/`.

## Aset luar (CC0)

| Dipakai untuk | Sumber | Nama aset |
|---|---|---|
| Aspal, jalan tanah, rumput, tanah, batu, lantai hutan | Poly Haven (polyhaven.com) | asphalt_04, gravel_road, leafy_grass, farm_soil, rock_face_03, forest_leaves_03 |
| Genteng, seng, plester, bata, papan, kayu, beton, ubin | Poly Haven | clay_roof_tiles_02, roof_07, corrugated_iron_02, white_plaster_02, red_brick_plaster_patch_02, raw_plank_wall, weathered_planks, wood_planks, concrete_floor_worn_001, floor_tiles_06 |
| Pasir pantai, paving kota | Poly Haven | aerial_beach_01, concrete_pavers |
| Kulit batang | Poly Haven | bark_brown_02, palm_tree_bark |
| Daun pohon dan semak | ambientCG (ambientcg.com) | LeafSet022, LeafSet024 |
| Badan, kulit, mata, alis, rambut, pakaian, dan sepatu warga | MakeHuman system assets (makehumancommunity.org), dinyatakan CC0 oleh komunitas MakeHuman, September 2020 | paket makehuman_system_assets_cc0 |

Badan warga disusun dengan add-on Blender MPFB 2.0.18 (GPL-3.0). Add-on itu hanya alat bantu pengembang; kode dan berkasnya tidak ikut paket game.
Gambar bawaan pada kaus MakeHuman dihapus dan warna pakaiannya diganti.

## Buatan sendiri

- Kendaraan (Badak 4x4, Tupai, Kerbau, Banteng, Rusa Gunung, Kuda Nil, Gajah, dan tiga kendaraan lalu lintas): rancangan sendiri tanpa merek, logo, atau nama model nyata (`tools/kd_*.py`, `tools/kendaraan.py`).
- Lukisan bak dan penahan lumpur Rusa Gunung (`tools/lukisan.py`): gunung, rusa, bunga, dan tulisan keselamatan, digambar sendiri. Terpal dibuat saat bermain (`scripts/terpal.gd`, `shader/terpal.gdshader`).
- Bangunan, benda desa, jembatan, muatan, dan hewan (`tools/bangunan*.py`, `tools/muatan.py`, `tools/hewan.py`).
- Kerudung, peci, caping, helm, rompi, celemek, dan rok warga (`tools/orang.py`).
- Pohon, daun kelapa, pisang, bambu, padi, rumput, corak cat, papan nama, rambu, panel jarum (`tools/tekstur.py`, `tools/tumbuhan.gd`, `shader/`).
- Peta dan medan empat peta: Desa & Bukit, Pantai & Pelabuhan, Kota, Pegunungan & Kebun Sayur (`tools/bangun_peta.gd`, `tools/isi_pantai.gd`, `tools/isi_kota.gd`, `tools/rancang_kota.py`, `tools/isi_gunung.gd`, `tools/rancang_gunung.py`, `data/peta_*.json`). Tata jalan, nama, dan papan rancangan sendiri, tidak meniru tempat nyata.
- Bangunan, perahu, derek, kapal, peti kemas, ruko, gedung, tugu, taman, kendaraan parkir, sepeda motor (`tools/bangunan_pantai.py`, `tools/bangunan_kota.py`, `tools/bangunan_jauh.py`, `tools/bangunan_isi.py`).
- Ban, pelek, bumper, lampu hias, dan corong klakson: dibuat saat bermain oleh `scripts/variasi.gd`, rancangan sendiri. Gambar menu: `tools/ikon_var.py` (digambar) dan `client/tests/juragan_foto.gd` mode `ikonvar` (foto model game sendiri).
- Klakson truk, tiga lagu telolet (melodi karangan sendiri), suara kain dan tali terpal: `tools/klakson.py`, disintesis.
- Bangunan pegunungan: rumah gunung, pabrik teh, kandang perah, kios tani, saung, rumah plastik, jembatan lengkung (`tools/bangunan_gunung.py`); air terjun (`shader/air_terjun.gdshader`).
- Tekstur dinding samping ruko, kaca gedung, keramik, papan nama, dan rambu kota/pantai digambar sendiri (`tools/tekstur.py`).
- Ikon game, ikon HUD (`tools/konsep.py`, `scripts/ikon.gd`).
- Semua efek suara disintesis (`tools/suara.py`).
- Musik radio: lihat bagian berikut.

Semua nama toko, tempat, dan orang adalah fiktif. Tidak ada aset, kode, atau berkas yang diambil dari game lain.

## Musik radio (`assets/musik/`, dibuat oleh `tools/musik.py`)

Semua instrumental, tanpa vokal, aransemen dibuat sendiri. Tidak memakai lagu anak Indonesia yang masih dilindungi (Ibu Sud, Pak Kasur, A.T. Mahmud, Pak Dal, dan lainnya), termasuk melodinya.

| Berkas | Judul di game | Asal melodi |
|---|---|---|
| `berangkat` | Berangkat Antar Barang | orisinal untuk game ini |
| `pagi` | Pagi di Desa | orisinal untuk game ini |
| `ombak` | Ombak Menari | orisinal untuk game ini |
| `kota` | Kota Ramai | orisinal untuk game ini |
| `hujan` | Hujan Rintik | orisinal untuk game ini |
| `pulang` | Pulang ke Garasi | orisinal untuk game ini |
| `bintang` | Kelip Bintang | "Ah! vous dirai-je, maman", lagu rakyat Prancis; melodi terbit 1761, dengan syair 1774 (*Recueil de Romances*, Brussel). https://en.wikipedia.org/wiki/Ah!_vous_dirai-je,_maman |
| `jakob` | Kakak Jacques | "Frère Jacques", lagu rakyat Prancis; naskah sekitar 1780, tercetak 1811 (*La Clé du Caveau*, Paris). https://en.wikipedia.org/wiki/Fr%C3%A8re_Jacques |
| `gembira` | Nada Gembira | tema "Ode an die Freude", Ludwig van Beethoven (1770-1827), Simfoni No. 9, 1824 |
| `dayung` | Dayung Perahu | "Row, Row, Row Your Boat"; melodi yang dikenal kini terbit 1881 (*The Franklin Square Song Collection*). https://en.wikipedia.org/wiki/Row,_Row,_Row_Your_Boat |

Suara alat musik: soundfont **FluidR3 GM** (paket Debian `fluid-soundfont-gm` 3.1-5.3), Copyright (c) 2000-2002, 2008 Frank Wen, Copyright (c) 2008 Toby Smithe, lisensi MIT. Soundfont hanya dipakai saat merender; berkasnya tidak ikut paket game. Perender: libfluidsynth (LGPL-2.1), alat bantu pengembang saja.

Render ulang: `python3 tools/musik.py <FluidR3_GM.sf2> assets/musik [id...]`. Mengukur imbangan melodi: tambahkan `JC_CEK=1`.
