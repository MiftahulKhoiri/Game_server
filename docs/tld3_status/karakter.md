# KARAKTER (diperbarui tiap tahap)
MULAI ULANG: bash /home/claude/kerja/bahan/karakter/siapkan.sh (memulihkan /tmp/k), lalu BLENDER_USER_RESOURCES=/tmp/k/bl python3 <skrip> di Game_server/tools/tld_aset/karakter/
## Selesai
- inti.py (rangka bersama 50 tulang, pose baku, .mhclo, morf, penulis GLB); orang_dasar.py (badan pria/wanita, target wajah); tekstur_orang.py (kulit/mata/rambut)
- kepala.py -> assets/orang/{m,f}/{kepala,tangan,rambut}.glb + tek/ ; bahan/*.gdshader (kulit, mata, rambut, alis). Wajah sudah bagus.
- gerak.py -> assets/gerak/gerak.glb (±45 klip CC0 di-retarget)
## Sedang
- memeriksa klip gerak lewat /tmp/k/kl.sh <klip,klip> (hasil /tmp/k/v.png)
## Berikutnya
1. dagu wanita berlubang (penyederhanaan simetris di kepala.py), kilap rambut pirang dikurangi
2. pakaian/zirah/senjata/helm (pakaian.py, zirah.py, senjata.py) + panggang tekstur
3. scripts/visual/orang.gd (perakit), models.gd/look_build.gd/hero_actions.gd/model_rig.gd, visual/monster.gd (kait)
4. warga & tokoh; kreator.gd; ASSETS.md; sesuaikan e2e; foto bukti
5. AMETIS (permintaan pemilik): /home/claude/kerja/bahan_pemilik/karakter_favorit.glb, id `ametis`, pendamping gaya sihir; wajah/rambut/busana tetap; <=22 rb segitiga+LOD, normal panggang, 2048, kaki+rangka bersama, tulang rambut/rok/pita, kedip; tongkat kristal ungu; bukti ametis_*
## Catatan
- Renderer Compatibility menghitung cahaya di ruang sRGB: tekstur "x2" dinormalkan di sRGB.
- MEMORI 8 GB bersama: Blender panggang lewat `flock /tmp/berat.lock` atau di Pi 5.
- idle,jalan,lari,tebas,tangkis_perisai,duduk sudah diperiksa: baik
- semua klip gerak utama diperiksa: baik. Lanjut pakaian (aset CC0 di /tmp/k/dl/pk/clothes)
## Arsitektur perakitan (diputuskan)
- Potongan (pakaian/zirah/kepala/rambut/senjata) disimpan biner buatan sendiri (assets/orang/potongan_{m,f}.bin, zlib), semua urutan tulang sama -> dirakit saat jalan (scripts/visual/orang.gd) jadi 1 mesh per bahan: kulit, mata, alis, rambut, busana = 5 draw per orang, morf dipanggang, LOD jauh terpisah.
- Semua tekstur busana 1 Texture2DArray bersama (lapisan 1024: albedo+alfa=topeng warna, normal, ORM), rambut 1 array. Warna lewat COLOR titik, lapisan lewat UV2.x.
- Zirah = panel kisi hasil sinar ke badan (panel.py), dilukis numpy (lukis.py), tanpa panggang Blender.
- panel.py, lukis.py, zirah.py jadi (zirah pelat terlihat bagus, /tmp/k/k2.sh). SEDANG: busana.py = semua potongan + lapisan tekstur, lalu bangun.py -> .res
- busana.py ditulis; berikutnya perlengkapan.py (senjata/helm/aksesori/NPC), lapisan.py (lukisan), bangun.py
- perlengkapan.py ditulis (belum dijalankan)
- SELESAI: lapisan.py + bangun.py; semua potongan pria jadi (bash /tmp/k/bgn.sh jk=m), wanita jk=f. Hasil: /home/claude/kerja/bahan/karakter/hasil/{pot,lapis}
- SEDANG: jadikan.py (pkl -> data .res) dan scripts/visual/orang.gd (perakit saat jalan)
- SELESAI: potongan m,f,a(anak lk),b(anak pr); jadikan.py -> /tmp/k/antara + assets/orang/tek/{busana_a,busana_n,busana_o,rambut}.webp (kisi lapisan). Berikut: jadikan.gd -> assets/orang/data_*.res; scripts/visual/orang.gd perakit
- PERAKIT JALAN: 5 pahlawan pria+wanita tampil bagus di pentas uji (bahan/karakter/uji/pentas.sh, p1.py). Memperbaiki: sepatu berjari, tangan gelap, jumlah segitiga
- ARAHAN BARU KOORDINATOR: busana utama pahlawan dibuat lewat FLUX->TRELLIS (skrip /home/claude/kerja/bahan/monster/gen/, antrean flock /tmp/berat.lock), urutan: ksatria pria, ksatria wanita, penyihir, pemanah, tombak, kapak, lalu Ametis. Retopo <=14rb, panggang, ikat ke rangka bersama; kepala/rambut/tangan dari sistem sendiri. Lembar foto ksatria dikirim ke "main" sebelum meneruskan. Sambil antre: integrasi game.
- Antrean busana 3D: bash /home/claude/kerja/bahan/karakter/gen3d/gen/jalan.sh (lanjut sendiri; hasil konsep/ & tri/; pilih gambar dengan menulis gen/pilih_<nama>.txt; log gen/hasil.log)
- visual/resep.gd ditulis (pahlawan, 27 warga, Malzareth). Berikut: sambungkan di models.gd, model_rig.gd, hero_actions.gd
- TERSAMBUNG ke Models/model_rig (pakai_orang), gerak_orang.gd, kait monster.gd; warga tampil semua (uji_model.gd APA=warga). Berikut: celana_bawah, warna lebih kalem, uji e2e, kreator
- 17.21 dilanjutkan setelah jeda; (1) e2e+kreator sedang dikerjakan
- e2e: 1185 ok; sisa milik agen lain + 6 sudah kusesuaikan (belum diulang). SEDANG: ametis.py (rangka bersama dari model pemilik) -> assets/orang/ametis.res
- AMETIS jalan di Models.create('ametis') (20,6 rb segitiga, LOD 5,2 rb). Tinggal cek pose, foto bukti
- KREATOR selesai ditata (studio, kamera dekat wajah otomatis). Ametis selesai. e2e diperbaiki, belum diulang penuh.
- KRITIK KOORDINATOR (kamera belakang): jubah lebih sempit/berlipat/terbelah/warna dalam; kotak putih di punggung jubah; belakang perisai spt bulu; volume rambut; bahu baja lebih gelap; variasikan wajah prajurit
- konsep ksatria_m BAGUS dan pose = badan baku (kamera acuan: FOV 9, jarak 12.8, tinggi 0.90 pria/0.86 wanita, 768px) -> bisa diproyeksikan. Tahap 3D: bash gen3d/gen/tiga.sh (latar)
- jubah/rambut/alis/wajah diperbaiki 18.10; sekarang e2e penuh
- 18.20 e2e 1189 ok; sisa gagal milik agen lain (ular/belalang, ruangan, gapura, air, peti, plang) + "tab Pendamping 5 pahlawan" (karena Ametis: perlu dicek, uji itu milik daftar pahlawan). Konsep ksatria_m DITERIMA koordinator = standar.
- KRITIK AMETIS: goresan abu di dahi (kepala lebih banyak segitiga+panggang ulang), bahu kanan robek (haluskan bobot), serpih warna kulit di bawah rok, putih terlalu terang, foto berurutan jalan & serang, tongkat menembus rok
- Ametis dipanggang ulang (UV baru; kepala 7,9 rb, badan 13,5 rb), pegangan tongkat tegak (klip pegang_tongkat/pegang_pundak di gerak.py)
- ARAHAN: busana = PROYEKSI konsep ke badan baku (proyeksi.py) sebanyak mungkin; 3D penuh hanya bagian menonjol; satu konsep per pahlawan cukup bila potongan sama. Bintik putih jubah = retak jahitan tengah (disatukan di busana.py)
- 25 Des 00.35: antrean tunggal gen3d/gen/urut.sh dinyalakan (jalan.sh/tiga.sh lama tidak dipakai lagi)
- 00.55 Ametis: gerak DITERIMA; normal muka dihaluskan + tekstur kepala 2048. Jahitan jubah sudah di data (00.33). Sisa kecil: tangan kiri mantra di rapal_tongkat
- SEKARANG proyeksi.py: konsep depan+belakang -> cangkang per anggota badan (siluet konsep menentukan jari-jari) atau jala TRELLIS bila ada
- Ametis SELESAI (wajah halus; bukti ametis_*.png). Menulis proyeksi.py (lembar depan+belakang dari siluet konsep, wanita lewat pemetaan titik badan)
- proyeksi.py BERHASIL (ksatria mirip konsep). Perintah: bash uji/pr.sh ksatria
- 00.56: 3D penuh dibatalkan (proyeksi cukup). Antrean hanya gambar depan+belakang (urut.sh, coba ulang otomatis). AWAS memori: jangan impor tekstur 8192 bersamaan bila bisa; impor lewat flock /tmp/impor.lock
- resep.gd: BUSANA/BUSANA_ZIRAH/NAIK memakai busana proyeksi otomatis bila ada; varian lapisan bs_ksatria2/3/x
- wajah: bibir terkatup, kulit 0,82; rambut diratakan. 01.06 menjalankan e2e
- 01.20 zirah ksatria proyeksi DITERIMA. Koreksi berjalan: garis rambut (kartu dahi d_*), wajah pria lebih dewasa + potret konsep diproyeksikan (konsep/wajah_{m,f}_1.png -> kulit), sabaton dari sepatu_rendah + lapisan sr_besi, pengait jubah kecil, muka prajurit berhelm lebih terang. Bug: b.filter memutus lambda isi -> pakai b.assign
- potret konsep wajah: gen3d/gen/wajah.sh (antre). proyeksi wajah ke kulit menyusul
- 01.35 ARAHAN: satu konsep per pahlawan, lepas kunci tiap gambar. gen/semua.txt baru: penyihir_g, pemanah_g, wajah_m, tombak_g, kapak_g, wajah_f, ksatria_m_b (_g = 1152x768 depan|belakang). urut.sh satu-satunya antrean. JANGAN kerja >1 GB selama gambar.py jalan (dua kali terbunuh OOM): skrip saya menunggu lewat /tmp/k/tunggu.sh
- 05.35 dilanjutkan; urut.sh dinyalakan lagi
- 05.40 rambut dahi & wajah baik; e2e ulang
- jahitan tengah jubah: hiasan tepi tidak lagi dilukis di tengah (UV disambung)
- 06.00 konsep penyihir_g jadi. Koreksi: jubah satu kain (belah hanya 16% bawah), belakang perisai kulit gelap+bingkai baja+tali, kain lebih bertekstur, warna warga kusam -> jalankan bgn.sh jk=m & f penuh, lalu lembar potret warga (APA=warga)
- penyihir proyeksi bagus; warna konsep asli dipertahankan (UV2.y mode, GAIN), lengan lebar. 3 konsep warga (warga/wargi/bangsawan) ditambah di semua.txt; perlu urut.sh diulang setelah selesai (teks baru)
- 06.12 penyihir selesai di game (warna asli). e2e terhalang tema.gd:269 (agen TAMPILAN, sudah diberi tahu). Menunggu konsep pemanah_g dst (urut.sh pid berjalan). Setelah tiap konsep: bash uji/pr.sh <nama>, lihat, simpan bukti.
- wajah.py (potret konsep pria -> kulit) BAGUS. Semua skrip uji kini memakai kunci /tmp/karakter_mem.lock (bergantian dgn gambar.py; OOM 4x krn tumpang tindih)
- 10.35 dilanjutkan; urut.sh dinyalakan
- 10.45 potret wanita diproyeksikan; kreator bertema 3.0; tab dirapatkan
- 10.46 e2e: semua pemeriksaan ORANG lulus (1194 ok); sisa gagal = monster & peti. Menunggu pemanah_g/tombak_g/kapak_g
- 11.10 gambar.py kini menyimpan .lat lalu gen/dekode.py (OOM ada di dekode); urut.sh diperbarui & dinyalakan ulang
- 11.16 jubah tidak menembus, bahu bersih, kreator berlatar dinding batu (bukti kreator.png). Menunggu gambar
- 15.56 pemanah_g & tombak_g jadi, diproyeksikan; warga batal
- atlas: 56 lapis, normal 512. Langkah akhir: flock /tmp/berat.lock bash uji/akhir.sh (kapak+kemas+lembar bukti)
- 16.12 kapak terpasang; membetulkan sela kaki & foto ulang (akhir.sh)
- 16.23 SELESAI. e2e kode 0 (1208 ok). Bukti: pahlawan_semua.png, warga_potret.png, kreator.png, ametis_*.png. Sisa: ikon rambut kreator masih wajah lama; segitiga di atas anggaran (pahlawan 18-22 rb, warga ±15 rb); tld-offline-test belum diulang; busana konsep warga batal
