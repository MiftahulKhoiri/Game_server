# Petualangan Hidup SMP (education_smp 2.0.0) — rancangan & kontrak

Pengganti kuis SMP 1.0. Game petualangan orang ketiga di dunia Indonesia realistis. Pemain remaja SMP tinggal
dan membantu warga di tiga tempat; ilmu dipakai untuk **menyelesaikan masalah nyata**, bukan menjawab kuis di menu.
100% offline setelah diunduh (tidak ada HTTPRequest di dalam game; progres lewat GameManager).

## Cerita
Pemain (nama bebas, siswa/siswi) anggota **Tim Jejak**: kelompok remaja yang meneruskan buku catatan
Kakek Arsa, penjelajah yang menyimpan "Jejak Ilmu" di tiga tempat ia pernah tinggal. Tiap bab = satu kelas.
Setiap jejak hanya terbuka setelah masalah warga di sana selesai. Teman tetap: **Raka** (jahil, suka teknik),
**Naya** (teliti, suka alam & bahasa). Saingan yang akhirnya jadi teman: **Bima**. Nada: hangat, lucu, penasaran;
tidak menggurui, tidak kekanak-kanakan. Tidak ada kekerasan, judi, pacaran, atau merek/tokoh nyata.

| Bab | Dunia (peta) | Kelas | Masalah besar |
|---|---|---|---|
| 1 | `desa` Desa Sukajati | 7 | Panen terancam: hama meledak, air menyusut, pasar sepi. Kenapa? |
| 2 | `pantai` Teluk Biru | 8 | Ikan berkurang, mercusuar padam, warga berselisih. |
| 3 | `kota` Kota Tunas | 9 | Listrik boros, sampah, hoaks; pameran karya untuk menyatukan semua jejak. |

Bab mengikuti kelas profil: bab ≤ kelas pemain langsung terbuka; bab berikutnya terbuka bila bab sebelumnya tamat.
Semua bab boleh diulang bebas (tidak ada kunci permanen).

## Lingkaran permainan
jelajah (jalan/lari/sepeda) → bertemu warga & masalah → cari petunjuk/barang/foto → **Proyek** (simulasi interaktif)
→ dampak terlihat + pembahasan → uang saku, XP, Lembar Jejak → toko/kostum/sepeda, bab berlanjut.
Ditambah: **Pos Belajar** (materi + latihan adaptif + ujian per mapel), **Duel Ilmu** lawan Bima/teman (soal cepat
tanpa hukuman), **Keputusan Hidup** (dilema remaja: uang, waktu, teman, keamanan digital, kesehatan; pilihan punya
akibat pada 4 nilai: Tabungan, Energi, Kepercayaan, Wawasan), kamera ponsel (album flora/fauna/budaya), harta rahasia.
Gagal = coba lagi dengan petunjuk; tidak pernah kehilangan barang atau uang.

## Aturan teknis (semua agen)
- Repo kerja: `/home/claude/kerja/Game_server`. **Jangan commit/push, jangan `git stash/checkout/reset`**; koordinator yang commit.
- Hanya ubah berkas milikmu (tabel di bawah). Butuh perubahan di berkas lain: tulis di laporan / SendMessage.
- Godot 4.7.2: `/home/claude/tools/Godot_v4.7.2-stable_linux.x86_64` (GDScript, indentasi TAB, tanpa `class_name`, pakai `preload`).
  Impor aset: `$G --headless --path client --import`. Jangan jalankan dua impor bersamaan (`flock /tmp/impor.lock ...`).
- Tangkapan layar: `xvfb-run -a -s "-screen 0 1280x720x24 +extension GLX" $G --path client --rendering-driver opengl3
  --audio-driver Dummy --resolution 1280x720 -s res://tests/<skrip>.gd`. **Lihat hasilnya dengan Read** dan perbaiki yang jelek.
  Berkas uji sementara diberi awalan `_` + namamu; simpan sementara di `/tmp`.
- Mesin 2 inti dipakai bersama: jangan biarkan proses Godot menggantung (pakai `timeout`).
- Semua berkas game di `res://games/education_smp/`. Dilarang merujuk `res://games/education_sd|juragan_cargo` saat berjalan.
- Teks UI Bahasa Indonesia baku-santai (kamu), ukuran huruf ≥ 20 px pada 1280×720, tombol ≥ 56 px, layar HP landscape,
  aman untuk 1280×720 sampai 1600×720 (jangkar, bukan posisi mati). Sentuhan dulu; papan ketik hanya untuk uji.
- Aset luar hanya CC0/buatan sendiri. Dilarang tokoh, logo, merek, lagu berhak cipta.
- Target HP: Samsung A18 (Mali-G57). Renderer Compatibility.

## Kepemilikan berkas (di `client/games/education_smp/` kecuali disebut)
| Agen | Berkas |
|---|---|
| DUNIA | `scripts/dunia/**`, `assets/dunia/**`, `scripts/smp-peta.sh` (akar repo), `tools/gamepack/smp_peta.*`, `client/tests/smp_dunia_test.gd` |
| PROYEK-A, PROYEK-B | `scripts/proyek/<id>.gd` masing-masing, `client/tests/smp_proyek_a_test.gd` / `_b_test.gd`; dasar `scripts/proyek/dasar.gd` milik PROYEK-A (B membaca) |
| MATERI-1, MATERI-2 | `tools/gamepack/smp_bank/<mapel>.py`, `docs/SMP_SUMBER_1.md` / `_2.md`; perakit `tools/gamepack/make_smp_bank.py` milik MATERI-1; keputusan hidup `tools/gamepack/smp_bank/keputusan.py` milik MATERI-2 |
| INTI | `main.gd`, `main.tscn`, `game.json`, `data/misi_*.json`, `data/tokoh.json`, `data/toko.json`, `scripts/inti/**`, `scripts/belajar/**`, `client/tests/smp_test.gd`, `scripts/smp-test.sh` |

## Kontrak 1 — topik (id tetap)
`mapel`: matematika, ipa, ips, bahasa, inggris, informatika, pancasila.

| Mapel | Kelas 7 | Kelas 8 | Kelas 9 |
|---|---|---|---|
| matematika | bilangan_bulat, bilangan_rasional, rasio, aljabar, kesebangunan, data_diagram | bilangan_berpangkat, pythagoras, plsv, relasi_fungsi, garis_lurus, statistika | spldv, bangun_ruang, transformasi, peluang |
| ipa | metode_ilmiah, zat, suhu_kalor, gerak_gaya, klasifikasi, ekologi, tata_surya | sel, tubuh_manusia, usaha_energi, gelombang_cahaya, unsur_campuran, struktur_bumi | tumbuh_kembang, koordinasi, tekanan, listrik_magnet, reaksi_kimia, pewarisan_sifat, isu_lingkungan |
| ips | sosialisasi, peta_ruang, kegiatan_ekonomi, keberagaman | geografi_indonesia, kolonialisme, kebangsaan, perdagangan | perubahan_sosial, globalisasi, ekonomi_kreatif, kemerdekaan |
| bahasa | teks_deskripsi, cerita_fantasi, teks_prosedur, berita, surat | teks_lho, iklan_poster, artikel_ilmiah, puisi, ulasan | teks_diskusi, pidato, cerpen, teks_eksplanasi |
| inggris | introductions, daily_routine, places, food_recipe | past_events, comparing, invitations, asking_help | procedures_en, narrative, report_en, advertisement_en |
| informatika | berpikir_komputasional, perangkat, algoritma_dasar | data_spreadsheet, jaringan_internet, algoritma_blok | keamanan_digital, analisis_data, dampak_ti |
| pancasila | sejarah_pancasila, norma_aturan, bhinneka | kedudukan_pancasila, uud_negara, gotong_royong | pancasila_kehidupan, hak_kewajiban, bela_negara |

Pembagian kelas mengikuti buku teks Kurikulum Merdeka (Fase D = satu fase kelas 7–9, sekolah boleh berbeda urutan).
Agen MATERI wajib memeriksa ke dokumen resmi; bila letak kelas salah laporkan, id tidak diganti.

## Kontrak 2 — data belajar
`data/bank_smp.json` (keluaran perakit), bentuk sama dengan bank SD: `{schema, title, regions[], topics[], questions[], type_names, badges, shop}`.
Soal: `{id, topic, subject, grade (7–9), type, q, ..., explain, hint, difficulty 1–3, competency}`; tipe:
`mc, tf, fill, match, classify, order_words, sort_numbers` (bentuk kolom sama dengan bank SD) + **`angka`** (isian angka:
`answer` number, `tolerance`, `unit`) + opsional `stimulus` (teks/tabel/data pendek untuk soal literasi–numerasi).
`data/materi_smp.json`: `{lessons: {topik: {"7": {title, intro, points[3–6], example, real_life, misconception}}}}`.
`data/keputusan.json`: `{schema, items:[{id, bab, judul, cerita, pilihan:[{teks, akibat:{tabungan,energi,kepercayaan,wawasan}, hasil}], pelajaran}]}` (akibat −2..+3).

## Kontrak 3 — Proyek (simulasi)
`scripts/proyek/dasar.gd` (`extends Control`): `signal selesai(hasil: Dictionary)` hasil = `{id, lulus: bool, bintang: 1..3, coba: int}`;
`signal batal`; `func mulai(tingkat: int, ctx: Dictionary)` (ctx: `nama`, `seed`, `sfx: Callable(nama)`); `static func info() -> Dictionary`
`{id, judul, mapel, topik, kelas, tujuan, cara[], konsep}`; `func uji_selesaikan() -> void` (menyelesaikan benar memakai jalur yang sama
dengan pemain, untuk uji otomatis); `func uji_salah()`. Alur wajib: **masalah → tebak/atur → jalankan (animasi nyata) → lihat akibat → coba lagi
→ penjelasan konsep + 2 soal cek pemahaman**. Rumus dihitung benar; satuan tampil; ≥ 3 tingkat/variasi acak berbenih.
Main bebas ("Laboratorium"): setiap proyek bisa dibuka lagi dari ponsel.

| id | Dunia | Isi | Agen |
|---|---|---|---|
| ekosistem | desa | Sawah: atur populasi padi–tikus–ular–elang, lihat grafik tiap musim | A |
| suhu | desa | Termos & adukan Mbah Lastri: campur air panas-dingin (asas Black), bahan penghantar/penyekat | A |
| gaya | desa | Gerobak pasar: massa, dorongan, gesekan permukaan, a = F/m, berhenti tepat di garis | A |
| rasio | desa | Racikan jamu/sambal untuk n porsi + skala peta | A |
| klasifikasi | desa | Kunci determinasi makhluk hidup dari foto lapangan | A |
| pasar | desa | Lapak: harga, permintaan–penawaran, modal, laba | B |
| pythagoras | pantai | Tangga/kabel mercusuar & layar segitiga siku-siku | A |
| garis | pantai | Radar perahu: y = mx + c menghindari karang ke dermaga | A |
| tuas | pantai | Derek pelabuhan: tuas, katrol, bidang miring; keuntungan mekanis | A |
| gelombang | pantai | Sonar & bunyi: s = v·t/2, amplitudo–frekuensi, petakan dasar laut | A |
| campuran | pantai | Tambak garam: pisahkan campuran (saring, uapkan, kristal, magnet, suling) | B |
| pemandu | pantai | Memandu turis berbahasa Inggris (dialog, arah, jadwal) | B |
| robot | pantai | Robot kapal: blok program urutan–perulangan–percabangan di petak | B |
| listrik | kota | Rangkaian rumah susun: seri/paralel, V = I·R, daya, tagihan kWh | B |
| tekanan | kota | Dongkrak hidrolik & kapal: Pascal, Archimedes | B |
| peluang | kota | Kendali mutu pabrik: percobaan, frekuensi relatif vs peluang, sampel | B |
| genetika | kota | Kebun atap: persilangan monohibrid (Punnett) + hasil acak | B |
| mural | kota | Mural taman: translasi, refleksi, rotasi, dilatasi pada koordinat | A |
| kemasan | kota | Pabrik minuman: volume & luas permukaan tabung/kerucut/bola, hemat bahan | A |
| hoaks | kota | Meja redaksi: periksa sumber, fakta/opini, judul, foto; terbitkan klarifikasi | B |

## Kontrak 4 — Dunia
`scripts/dunia/dunia_main.gd` (`extends Node3D`):
- `func bangun(id_peta, ctx: Dictionary)`; ctx `{hero: "putra"|"putri"|"putri_kerudung", mutu: 0..2, jam: float, sepeda: bool, posisi: [x,y,z]|null}`
- `signal interaksi(jenis: String, id: String)` jenis: `npc, tempat, barang, foto, rahasia, keluar`; `signal fokus(teks: String)`; `signal tempat_masuk(id)`
- `func tambah_tokoh(id, {nama, model, tempat|pos, arah, tanda})`, `func buang_tokoh(id)`, `func atur_tanda(id, "!"|"?"|"")`
- `func tambah_barang(uid, {jenis, tempat|pos, label})`, `func buang_barang(uid)`; `func atur_tujuan(pos|null)` (penunjuk arah + jarak + garis di minimap)
- `func pos_tempat(id) -> Vector3` (titik yang **bisa dijejak**), `func daftar_tempat() -> Array`, `func posisi_pemain()`, `func pindah(id_tempat)`
- `func aksi()`, `func naik_sepeda(bool)`, `func bicara(id, bool)` (kamera & gerak bicara), `func jeda(bool)`, `func atur_mutu(int)`
- `var kendali: Control` = joystick + kamera geser + tombol LARI/LOMPAT/AKSI/SEPEDA/KAMERA, dipasang INTI di atas dunia; minimap `var peta_mini: Control`.
- `func uji_jalan_ke(pos)` untuk uji otomatis.
Data tokoh & tempat bawaan peta ada di `client/games/juragan_cargo/peta/*/jalur.json` (`tempat`: npc_nama, pos).

## Aset turunan Juragan Cargo
Peta & model tidak digandakan di git: `scripts/smp-peta.sh` menyalin yang dipakai dari `juragan_cargo` ke
`client/games/education_smp/assets/dunia/` (diabaikan git), mengganti namespace, dan dijalankan otomatis sebelum bangun paket/uji.
