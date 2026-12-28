# The Last Dragon: sumber aset dan lisensi

## Dunia luar & bahan bersama (`assets/bahan`, `assets/alam`, `assets/bangunan`)

Semua sumber luar berlisensi **CC0 1.0** dari Poly Haven (polyhaven.com). Diolah dengan `tools/tld_aset/luar/*.py|*.gd`.

| Dipakai untuk | Nama aset Poly Haven |
|---|---|
| Batu, bata, plester, lantai (`bahan/`) | castle_wall_slates, medieval_blocks_03, mossy_stone_wall, castle_brick_01, patterned_clay_plaster, cobblestone_floor_04, monastery_stone_floor, rock_wall_02, lichen_rock |
| Kayu, jerami, sirap, genteng | brown_planks_03, weathered_planks, weathered_brown_planks, reed_roof_04, roof_slates_02, roof_07 |
| Besi, kain, kulit | metal_plate_02, rusty_metal_04, rough_linen, brown_leather |
| Kulit pohon | bark_brown_02, pine_bark, japanese_sycamore (corak birch digambar sendiri) |
| Tanah (`alam/tanah_*`) | leafy_grass, dirt_floor, brown_mud_03, rocky_trail, forest_leaves_03, forrest_ground_01, burned_ground_01, coast_sand_01, farm_soil, lichen_rock, cobblestone_floor_04, grass_path_2 |
| Kartu daun & rumput (`alam/flora.webp`, dirender dari model) | island_tree_01, island_tree_02, tree_small_02, jacaranda_tree, fir_sapling, pine_sapling_small, fern_02, shrub_04, grass_medium_01, celandine_01, nettle_plant, dandelion_01, periwinkle_plant |
| Batu, tunggul, batang, akar (disederhanakan) | boulder_01, rock_moss_set_01, rock_moss_set_02, tree_stump_01, dead_tree_trunk, root_cluster_01 |
| Hanya di larik bahan (cadangan) | namaqualand_cliff_01, wine_barrel_01, wooden_crate_01, wooden_bucket_01, wicker_basket_01 |

Buatan sendiri: bentuk pohon, semua bangunan, pagar, gapura, tenda, benda desa, gunung berapi, medan dan peta campuran tanah, derau, shader
air/lava/langit/api/asap/rumput (`scripts/visual/*.gdshader`).

## Orang & gerak (`assets/orang`, `assets/gerak`)

Dibuat dengan `tools/tld_aset/karakter/*` (alat pengembang, tidak ikut paket). Semua sumber luar CC0 1.0 kecuali disebut.

| Dipakai untuk | Sumber | Lisensi |
|---|---|---|
| Badan, wajah, mata, alis, bulu mata, rambut, kulit dasar | MakeHuman system assets (makehumancommunity.org) | CC0 |
| Relief kulit | mindfront: Aksel skin (paket Skins 02) | CC0 |
| Jubah biarawan & tudung | donitz: monk robe (paket Suits 02/komunitas MakeHuman CC0) | CC0 |
| Sepatu | toigo: ankle boots (male); rehmanpolanski: viking boots | CC0 |
| Janggut & kumis | rehmanpolanski: beard viking, moustache viking | CC0 |
| Klip gerak | Quaternius Universal Animation Library 1 & 2 (diunduh dari OpenGameArt), KayKit Adventurers 1.0; dipindahkan ke rangka sendiri | CC0 |
| Busana pahlawan (`bs_*` di `tek/busana_*.webp`) | Gambar konsep buatan sendiri dengan FLUX.2-klein-4B (Apache-2.0) yang dijalankan di mesin sendiri, diproyeksikan ke badan | karya sendiri |
| Ametis (`data_ametis.res`, `tek/ametis_*`) | Model tokoh milik pemilik game, disederhanakan dan dipasangi rangka | milik pemilik |

Add-on Blender MPFB 2 (GPL-3.0) hanya alat bantu; kode dan berkasnya tidak ikut paket. Buatan sendiri: zirah pelat, senjata, perisai, helm, topi, jubah,
sayap, aksesori, helai rambut dahi, semua lukisan tekstur busana, shader orang, klip busur/tidur/pegangan senjata.

## Antarmuka & ikon barang (3.0.0)

| Berkas | Isi | Sumber & lisensi |
|---|---|---|
| `assets/ui/*.png`, `assets/ui/ikon/*.png` | bingkai, tombol, bilah, joystick, perkamen, ikon timbul | buatan sendiri (`tools/tld_aset/tampilan/ui.py`) |
| `assets/ui/latar.jpg` | latar dinding temaram | diolah dari `assets/bahan/batu_dinding_d.jpg` (lihat bahan) |
| `assets/items/*.png` | 96 ikon barang & kosmetik | render sendiri: perlengkapan dari model permainan (`ikon_perlengkapan.gd`), barang lain dimodelkan sendiri di Blender (`ikon_barang.py`), disusun `susun_ikon.py` |
| `assets/fonts/Cinzel.ttf` | huruf judul (tebal 760, dari huruf variabel) | Cinzel, SIL OFL 1.1 (`OFL_Cinzel.txt`) |
| `assets/fonts/AlegreyaSans-*.ttf` | huruf isi | Alegreya Sans, SIL OFL 1.1 (`OFL_AlegreyaSans.txt`) |
| `scripts/visual/` hujan, riak, daun_angin, titik_lembut, genangan, percik, asap_efek, tebas, cincin, selubung, kilat, kristal_efek, peta_perkamen `.gdshader` | cuaca & efek | tulisan sendiri |

## Musuh & makhluk (assets/monster/, 3.0.0)

Dibuat sendiri dengan `tools/tld_aset/monster/` (Blender bpy + numpy). Rangka, klip gerak, tekstur turunan, senjata, ular, ekor tikus, dan badan kerangka (prajurit, binatang, ular): buatan sendiri.

| Bahan | Sumber | Lisensi |
|---|---|---|
| tengkorak serigala, rubah & ular tulang (Wolf skull) | WirtualneMuzeaMalopolski, https://sketchfab.com/3d-models/f9430188e21f4e40a46d9e97875d6b2a (lewat Objaverse) | CC0 |
| tengkorak beruang & babi tulang (Brown Bear skull) | uod_museums, https://sketchfab.com/3d-models/e01dc94d20df4b888c7a6979bffb45a9 (lewat Objaverse) | CC0 |
| tengkorak prajurit kerangka (Chimpanzee skull) | uod_museums, https://sketchfab.com/3d-models/6ef86b9a368d4058b67f0c99a7880fb4 (lewat Objaverse) | CC0 |
| belalang raksasa (Chorthippus biguttulus) | disc3d, https://sketchfab.com/3d-models/c6477f41cdea42e89acd2b9352562c42 (lewat Objaverse) | CC0 |
| Gambar konsep goblin, serigala, orc, babi, beruang, kelelawar, tikus, kancil, ayam | dihasilkan sendiri di mesin kerja dengan model FLUX.2-klein-4B (Black Forest Labs) | model Apache-2.0 |
| Gambar konsep naga | dihasilkan dengan FLUX.1-schnell (Space publik Black Forest Labs) | model Apache-2.0 |
| Gambar -> bentuk 3D | TRELLIS-image-large (Microsoft), dijalankan sendiri; DINOv2 (Meta); FlexiCubes (NVIDIA) | MIT; Apache-2.0; Apache-2.0 |
