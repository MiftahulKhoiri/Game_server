# Juragan Cargo: sumber aset dan lisensi

Semua aset luar berlisensi **CC0 1.0** (domain publik). Sisanya dibuat sendiri dengan skrip di `tools/`.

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

- Kendaraan (Badak 4x4, Tupai, Kerbau, Banteng, Gajah, dan tiga kendaraan lalu lintas): rancangan sendiri tanpa merek, logo, atau nama model nyata (`tools/kd_*.py`, `tools/kendaraan.py`).
- Bangunan, benda desa, jembatan, muatan, dan hewan (`tools/bangunan*.py`, `tools/muatan.py`, `tools/hewan.py`).
- Kerudung, peci, caping, helm, rompi, celemek, dan rok warga (`tools/orang.py`).
- Pohon, daun kelapa, pisang, bambu, padi, rumput, corak cat, papan nama, rambu, panel jarum (`tools/tekstur.py`, `tools/tumbuhan.gd`, `shader/`).
- Peta dan medan tiga peta: Desa & Bukit, Pantai & Pelabuhan, Kota (`tools/bangun_peta.gd`, `tools/isi_pantai.gd`, `tools/isi_kota.gd`, `tools/rancang_kota.py`, `data/peta_*.json`). Tata jalan, nama, dan papan rancangan sendiri, tidak meniru tempat nyata.
- Bangunan, perahu, derek, kapal, peti kemas, ruko, gedung, tugu, taman, kendaraan parkir, sepeda motor (`tools/bangunan_pantai.py`, `tools/bangunan_kota.py`, `tools/bangunan_jauh.py`, `tools/bangunan_isi.py`).
- Tekstur dinding samping ruko, kaca gedung, keramik, papan nama, dan rambu kota/pantai digambar sendiri (`tools/tekstur.py`).
- Ikon game, ikon HUD (`tools/konsep.py`, `scripts/ikon.gd`).
- Semua suara disintesis (`tools/suara.py`).

Semua nama toko, tempat, dan orang adalah fiktif. Tidak ada aset, kode, atau berkas yang diambil dari game lain.
