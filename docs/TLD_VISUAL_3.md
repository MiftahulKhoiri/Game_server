# The Last Dragon 2 — tampilan realistis (panduan seni & kontrak)

> Sejak 28 Des 2026 hasilnya menjadi game terpisah `the_last_dragon_2` (1.0.0); semua jalur `client/games/adventure/` di bawah kini
> `client/games/the_last_dragon_2/`. Sebutan "3.0.0" di dokumen dan komentar kode = pekerjaan ini.

Permintaan pemilik (pemain utamanya orang dewasa): **semua** tampilan dirombak realistis, karakter jauh lebih bagus, hasil terbaik; ukuran
besar tidak masalah (sampai ±300 MB). Aturan, cerita, misi, angka, peta petak, dan progres TIDAK berubah sedikit pun.

## Arah seni
Fantasi abad pertengahan yang realistis dan sinematik, senada gambar judul (`scripts/judul_latar.gd`): bahan nyata (baja tergores, kulit,
wol, batu berlumut, kayu lapuk, jerami), cahaya hangat–dingin yang tegas, kabut kedalaman, langit dramatis. Bukan kartun, bukan plastik,
bukan kotak-kotak. Proporsi manusia nyata (tinggi ±7,5 kepala). Monster mengancam tetapi tanpa darah/isi tubuh. Pakaian perempuan pantas.
Desain orisinal: dilarang meniru tokoh, logo, atau game lain.

| Wilayah | Suasana |
|---|---|
| Desa Awal | Desa lembah subur, rumah kayu-batu atap jerami/sirap, kincir, pasar, menara lampu; pagi keemasan |
| Perbatasan | Benteng kayu, kem prajurit, panji; padang angin dan bukit |
| Hutan Binatang | Hutan tua rapat, akar, lumut, pakis, berkas cahaya, kabut |
| Gua Goblin | Gua batu basah, stalaktit, obor, barang rampasan, jamur berpendar |
| Lereng Gunung Berapi | Batu basal, retakan lava menyala, abu dan bara, gunung meletus di kejauhan |
| Benteng Orc | Balai batu kasar, besi, tulang binatang besar, tungku |
| Istana Kegelapan & Takhta | Katedral gotik gelap, kristal ungu, jendela kaca patri, takhta Malzareth |
| Ruangan desa | Toko ramuan, rumah makan, rumah sehat, peralatan, aula, penginapan, rumah: hangat, penuh barang nyata |

Skala: **1 petak ≈ 1,75 m; tinggi manusia dewasa ≈ 1,0 petak**, goblin 0,75, orc 1,15, ogre/golem 1,5–2, naga besar 3–5 (bos boleh melebihi
petaknya selama tidak menghalangi kamera). Kamera boleh mendekat ke punggung pahlawan supaya karakter terlihat (urusan TAMPILAN).

## Yang tidak boleh berubah
`internal/**`, `client/scripts/**`, `client/core/**` (ikut APK), `scripts/lokal/**`, `data/lokal/**`, isi petak/pintu/NPC/peti di `maps.gd`
(tabrakan & jalan ditentukan petak itu). Bentuk visual mengikuti petak: yang bisa dilewati harus terlihat bisa dilewati, yang menghalangi
terlihat menghalangi, tetapi tepinya organik (tidak membentuk kotak). Semua fitur lama tetap ada: siang–malam, cuaca, obor, peti, benda
bisa dihancurkan, rahasia, gerbang terkunci, tempat duduk, warga berjalan, sekutu, prajurit, pembuatan karakter, perlengkapan terlihat.
Fungsi yang dipanggil skrip lain mempertahankan nama & arti: `WorldBuild.build/build_arena/environment_for/light_*/set_night/lapak`,
`Models.create/dress/dress_current/npc_look/create_warga/npc_face`, rig (`model_rig.gd`: play_attack, play_action, set_pose, play_hurt, play_die…).

## Anggaran (HP Samsung A18, Mali-G57, renderer Compatibility)
Tiga mutu lewat setelan yang sudah ada/ditambah: Hemat ≤ 120 rb segitiga & ≤ 150 draw call; Seimbang ≤ 250 rb & ≤ 260; Tinggi ≤ 450 rb & ≤ 400
(sekarang 175–280 rb & sampai 1.366 draw call: harus TURUN). Pahlawan ≤ 18 rb segitiga (LOD ada), warga/musuh ≤ 9 rb, bos ≤ 25 rb. Tekstur
karakter 1024–2048, dunia 1024 berulang (atlas/array bila bisa), VRAM ≤ 350 MB di Seimbang, kompresi VRAM ETC2/ASTC. Lampu nyata ≤ 4 per
pemandangan + cahaya panggang (vertex/lightmap/pendar tempel). Bayangan satu matahari. Hindari transparan bertumpuk; daun alpha-scissor.

## Aset
CC0 saja dari luar (Poly Haven, ambientCG, MakeHuman CC0, Quaternius/KayKit CC0 untuk klip gerak), atau buatan sendiri (Blender `bpy` 5.3.1
sudah terpasang untuk python3 di mesin ini; Pi 5 punya Blender 4.3 di `~/Claude/blender.sh`, kerja di `~/Claude/tld/`). Model hasil AI boleh bila model
pembuatnya berlisensi bebas (mis. TRELLIS MIT, gambar konsep FLUX.1-schnell Apache-2.0) memakai Space gratis akun ini; DILARANG layanan
berbayar (HF Jobs, Inference berbayar) dan mengunggah data pemain; batas gratis habis → pakai jalan lain, jangan diakali. Pelajari cara yang
sudah terbukti di `client/games/juragan_cargo/tools/` (orang.py, hewan.py, bangunan*.py, bangun_pohon.gd, tumbuhan.gd) dan `shader/`; paket ini
tidak boleh merujuk `juragan_cargo` saat berjalan. Tiap aset luar dicatat di `client/games/adventure/ASSETS.md` (nama, sumber, lisensi).
Berkas > 90 MB dilarang di git; pecah seperti `scripts/juragan-peta.sh`. Skrip pembuat aset masuk `tools/tld_aset/<bagian>/` (jangan ikut paket).

## Kepemilikan (dalam `client/games/adventure/` kecuali disebut)
| Agen | Berkas |
|---|---|
| KARAKTER | `scripts/look_build.gd, heroes.gd, body_shape.gd, kreator.gd, hero_actions.gd, warga*.gd (tampilan), companions.gd (tampilan)`, `models.gd` + `model_rig.gd` (pemilik; MONSTER menambah lewat `scripts/visual/monster.gd`), `assets/orang/**`, `assets/gerak/**` |
| MONSTER | `scripts/visual/monster.gd`, `assets/monster/**` |
| DUNIA-LUAR | `scripts/visual/luar*.gd`, `scripts/visual/tanah.gd`, `assets/alam/**`, `assets/bangunan/**`, `world_build.gd` (pemilik, penyalur ke pembangun baru), `gunung_dekor.gd`, `ground_fx.gd`, peta desa_awal, perbatasan, hutan_lebat, gunung_batu + arena luar |
| DUNIA-DALAM | `scripts/visual/dalam*.gd`, `interior.gd`, `istana_dekor.gd`, `chest.gd`, `breakables.gd` (tampilan), `assets/dalam/**`, peta gua_goblin, gua_batu, istana_kegelapan, ruang_takhta, 7 ruangan + arena dalam |
| TAMPILAN (tahap 2) | `world3d.gd`, `atmosphere.gd`, `battle.gd`, `world_fight.gd`, `hero_fx.gd`, HUD/menu/dialog/ikon barang, kamera, setelan mutu, prolog, `scripts/visual/mutu.gd`, versi & CHANGELOG |

Bahan bersama (tekstur batu/kayu, shader): `assets/bahan/**` + `scripts/visual/bahan.gd` milik DUNIA-LUAR, dipakai DUNIA-DALAM.
Berkas orang lain: minta lewat SendMessage (alamat di /tmp/ALAMAT_AGEN.md).

## Cara kerja
- Repo `/home/claude/kerja/Game_server`; jangan commit/push/stash/reset/checkout; jangan menghapus berkas lama (tandai di laporan). Impor: `flock /tmp/impor.lock`.
- Foto: `client/tests/tld_foto.gd` (lihat kepalanya) dengan xvfb. Foto "sebelum" di `/tmp/sebelum/`. **Lihat hasilmu dengan Read, bandingkan, dan ulangi
  sampai kamu sendiri mau memamerkannya.** Kritik diri: proporsi, kaki menancap/menembus, sambungan tekstur, pengulangan, terlalu gelap/terang, bagian melayang.
- Hemat kuota: foto digabung dalam satu lembar, keluaran ringkas, jangan membaca berkas besar utuh. Pekerjaan bisa terputus kapan saja: simpan kemajuan
  di `/tmp/tld_status/<agen>.md` (yang selesai, sedang, berikutnya) setiap tahap.
- Mesin 2 inti dipakai bersama: pakai `timeout`/`nice`, jangan meninggalkan proses. Kerja berat boleh di Pi 5 (awas suhu < 80 °C).
- Uji yang harus tetap lulus: `scripts/client-test.sh`, `scripts/tld-offline-test.sh` (uji yang memeriksa bentuk visual lama boleh disesuaikan pemilik berkasnya
  tanpa melemahkan pemeriksaan aturan).

## Kinerja terukur (25 Des 2026, komputer uji, 1600x720, `client/tests/tld_ukur.gd`)
Segitiga dan gambar sudah termasuk bayangan; kolom HUD terpisah. Titik: Desa A (22,30), Desa B alun-alun (22,8), Istana (10,20). VRAM = semua memori gambar.

| Mutu (skala render) | Segitiga A / B / Istana | Gambar A / B / Istana | HUD | VRAM desa / istana |
|---|---|---|---|---|
| Hemat (0,70) | 110 / 116 / 142 rb | 160 / 192 / 102 | 65-73 | 365 / 299 MB |
| Seimbang (0,85) | 255 / 261 / 216 rb | 204 / 251 / 223 | 65-68 | 347 / 311 MB |
| Tinggi (1,00) | 426 / 543 / 259 rb | 256 / 314 / 535 | 65-68 | 378 / 321 MB |

Sebelum tugas ini Seimbang: Desa A 355 rb, Desa B 449 rb segitiga; VRAM 411 MB dan menumpuk sampai 514 MB setelah berpindah peta. Gambar di
Istana berubah menurut musuh acak (113-396 pada Seimbang); kelelawar model lama memakai 13 panggilan gambar per ekor.
Macet terpanjang saat pindah peta (komputer, `tld_waktu_muat.gd`): hutan 773 -> 475, gunung 1.530 -> 565-683, istana 3.282 -> 336, perbatasan
1.468 -> 650-1.094, desa 402 -> 355-410 ms. Angka macet naik-turun menurut beban mesin: ukuran ulang saat mesin sibuk 1.276 (hutan), 580 (istana), 1.565 (perbatasan), 970 ms (desa).
Hemat dan Tinggi diukur sebelum atlas busana final. Paket the_last_dragon_2 hasil ekspor percobaan (28 Des): 444 MB (topeng busana dipisah dari `busana_a` ke `busana_t`, normal monster 512). FPS di HP belum pernah diukur. `data/muat.json` dibuat ulang dengan `tools/tld_aset/tampilan/daftar_muat.sh`.

