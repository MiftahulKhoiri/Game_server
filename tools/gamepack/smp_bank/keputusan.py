"""Keputusan Hidup (MATERI-2): 45 dilema remaja, 15 per bab, karangan sendiri. Bentuk Kontrak 2.

Akibat: t = tabungan, e = energi, k = kepercayaan, w = wawasan (−2..+3). Tidak ada pilihan "bodoh": tiap pilihan punya
alasan dan akibat jujur. Perundungan/keadaan bahaya selalu menyediakan jalan ke orang dewasa tepercaya.
"""
ITEMS = []


def _p(teks, t, e, k, w, hasil):
    return {"teks": teks, "akibat": {"tabungan": t, "energi": e, "kepercayaan": k, "wawasan": w}, "hasil": hasil}


def _i(bab, kunci, judul, cerita, a, b, c, pelajaran):
    ITEMS.append({"id": "kep_%d_%s" % (bab, kunci), "bab": bab, "judul": judul, "cerita": cerita,
                  "pilihan": [_p(*a), _p(*b), _p(*c)], "pelajaran": pelajaran})


# ---------------------------------------------------------------- BAB 1: DESA
_i(1, "uang_saku", "Lima Puluh Ribu Pertama", "Bu Tini memberimu Rp50.000 karena membantu di pasar. Di seberang jalan ada topi keren. Senter untuk menjelajah juga sudah lama kamu incar, tetapi harganya Rp80.000.",
   ("Beli topinya sekarang, kan hasil kerja sendiri.", -2, 2, 0, 0, "Topinya cocok dan kamu senang sepanjang hari. Senternya harus menunggu lebih lama."),
   ("Simpan semuanya untuk senter.", 3, -1, 0, 1, "Uangmu mendekati target. Melihat topi itu dipakai orang lain sedikit membuatmu iri."),
   ("Sisihkan Rp35.000, pakai Rp15.000 untuk jajan bersama teman.", 2, 1, 1, 1, "Tabungan tetap jalan dan sore itu kalian makan bakso sambil tertawa. Target tercapai sedikit lebih lambat."),
   "Menyisihkan uang di awal lebih mudah daripada berharap ada sisa di akhir. Menikmati sebagian hasil kerja juga boleh.")
_i(1, "main_atau_janji", "Bola atau Janji?", "Kamu sudah berjanji menemani Naya mencatat tinggi air pukul empat. Pukul setengah empat, Raka datang: tim bola kurang satu orang dan pertandingannya seru.",
   ("Tepati janji kepada Naya, main bola lain kali.", 0, -1, 3, 2, "Data air lengkap dan Naya merasa dihargai. Raka kecewa, tetapi mengerti."),
   ("Main satu babak, lalu menyusul Naya setelah meminta izin kepadanya.", 0, -1, 1, 1, "Naya setuju mundur setengah jam. Kamu datang berkeringat dan agak terburu-buru, tetapi catatannya tetap selesai."),
   ("Main bola sampai selesai dan minta maaf nanti.", 0, 2, -2, 0, "Pertandingannya seru sekali. Naya mencatat sendirian dan mulai ragu mengajakmu lagi."),
   "Janji bisa diubah bila dibicarakan sebelum waktunya, bukan setelah terlewat.")
_i(1, "gelas_pecah", "Gelas yang Pecah", "Saat membantu di warung, sikumu menyenggol gelas kesayangan Mbah Lastri. Tidak ada yang melihat. Kucing warung sedang duduk manis di dekat pecahannya.",
   ("Langsung mengaku dan minta maaf.", 0, -1, 3, 1, "Mbah Lastri menghela napas, lalu berterima kasih karena kamu jujur. Kalian membersihkan pecahannya bersama."),
   ("Mengaku dan menawarkan mengganti dengan uang tabungan.", -2, 0, 3, 1, "Mbah Lastri hanya menerima sebagian uangmu. Gelasnya tidak kembali, tetapi kepercayaannya bertambah."),
   ("Bersihkan diam-diam dan ceritakan besok kalau sudah berani.", 0, -2, 0, 1, "Malam itu kamu sulit tenang. Esoknya kamu bercerita juga; Mbah Lastri memaafkan, tetapi berharap diberi tahu lebih cepat."),
   "Mengaku memang tidak nyaman, tetapi menunda sering membuat bebannya makin berat.")
_i(1, "sepeda_malam", "Pulang Lewat Jalan Gelap", "Kegiatan di balai selesai pukul delapan malam. Lampu sepedamu mati. Jalan pintas lewat sawah hanya sepuluh menit, tetapi gelap dan licin.",
   ("Telepon rumah dan minta dijemput.", 0, 1, 2, 0, "Ayah datang dengan motor. Kamu menunggu dua puluh menit, tetapi pulang dengan aman."),
   ("Tuntun sepeda lewat jalan utama yang terang bersama tetangga.", 0, -2, 1, 1, "Kakimu pegal, tetapi perjalanan ramai oleh cerita. Kamu tahu lampu sepeda perlu diperiksa sebelum berangkat."),
   ("Titipkan sepeda di balai dan menumpang orang tua teman yang dikenal keluarga.", 0, 0, 1, 1, "Kamu mengabari rumah sebelum menumpang. Besok pagi kamu harus berjalan kaki mengambil sepeda."),
   "Cara pulang yang aman kadang lebih lama. Kabari rumah dan pastikan kamu terlihat di jalan.")
_i(1, "teman_diejek", "Tertawaan di Saung", "Beberapa anak menirukan cara bicara Gilang yang gagap. Semua tertawa. Gilang ikut tersenyum, tetapi tangannya meremas ujung baju.",
   ("Alihkan pembicaraan dan ajak Gilang pergi bersamamu.", 0, 0, 2, 1, "Suasana mencair dan Gilang berbisik terima kasih. Ejekan bisa muncul lagi, jadi kamu tetap waspada."),
   ("Katakan dengan tenang bahwa itu tidak lucu.", 0, -1, 2, 1, "Beberapa anak terdiam, satu orang menggerutu. Gilang tahu ada yang membelanya."),
   ("Temani Gilang bercerita kepada guru atau orang tuanya.", 0, -1, 3, 2, "Guru menindaklanjuti tanpa mempermalukan siapa pun. Gilang lega karena tidak menanggungnya sendirian."),
   "Senyum tidak selalu berarti baik-baik saja. Menemani korban dan melibatkan orang dewasa tepercaya adalah cara melindungi.")
_i(1, "botol_obat_hama", "Karung di Tepi Sawah", "Kamu melihat tetangga menumpuk botol bekas obat hama di tepi saluran air. Ia orang baik yang sering memberimu mangga.",
   ("Bicara baik-baik dan tanyakan apakah ia perlu tempat pembuangan.", 0, -1, 1, 2, "Ternyata ia tidak tahu harus membuang ke mana. Percakapannya kikuk di awal, tetapi berakhir dengan rencana."),
   ("Ceritakan kepada petugas pertanian desa.", 0, 0, 1, 2, "Petugas memberi penyuluhan kepada semua petani. Tetanggamu sempat heran, tetapi menerima penjelasannya."),
   ("Minta orang tua membantu membicarakannya di rapat RT.", 0, 0, 2, 1, "Rapatnya baru minggu depan, jadi botol itu masih di sana beberapa hari. Setelahnya, warga menyediakan tempat khusus."),
   "Wadah bahan kimia jangan disentuh atau dipungut sendiri. Untuk barang berbahaya, libatkan orang dewasa yang paham.")
_i(1, "sarapan", "Bangun Kesiangan", "Alarmmu mati. Sekolah mulai tiga puluh menit lagi. Di meja ada nasi, telur, dan pisang; perutmu keroncongan, tetapi kamu takut terlambat.",
   ("Bungkus makanan dan makan di sekolah sebelum bel.", 0, 1, 0, 1, "Kamu sempat makan di bangku dekat gerbang. Agak tergesa, tetapi pelajaran pertama terasa lebih ringan."),
   ("Sarapan sebentar di rumah dan kabari kalau terlambat.", 0, 2, 0, 0, "Kamu kenyang, tetapi terlambat beberapa menit dan harus lapor ke guru piket."),
   ("Berangkat dulu, beli makanan di kantin saat istirahat.", -1, -2, 1, 0, "Kamu tiba tepat waktu, tetapi sulit berkonsentrasi sampai istirahat."),
   "Pagi yang tenang sering dimulai dari malam sebelumnya: siapkan tas, pasang alarm, dan tidur cukup.")
_i(1, "satu_episode", "Satu Episode Lagi", "Sudah pukul sepuluh malam. Serial yang kamu tonton berhenti di bagian paling menegangkan. Besok ada praktikum pagi.",
   ("Matikan sekarang dan letakkan ponsel jauh dari kasur.", 0, 3, 0, 0, "Kamu penasaran sampai besok, tetapi bangun dengan segar."),
   ("Tonton satu episode lagi, lalu tidur.", 0, -1, 0, 0, "Penasaranmu terjawab, tetapi muncul pertanyaan baru dari episode itu. Paginya kamu menguap terus."),
   ("Simpan tontonan untuk Sabtu dan membaca sebentar sebelum tidur.", 0, 2, 0, 1, "Matamu lebih cepat mengantuk. Hari Sabtu kini punya acara yang ditunggu."),
   "Tontonan sengaja dibuat sulit dihentikan. Menentukan batas sebelum mulai jauh lebih mudah.")
_i(1, "pinjam_uang", "Raka Mau Pinjam", "Raka ingin meminjam Rp30.000 untuk membeli rantai sepeda. Bulan lalu ia pernah lupa mengembalikan pinjaman kecil.",
   ("Pinjamkan sebagian dan sepakati tanggal mengembalikan.", -1, 0, 2, 1, "Raka mencatat tanggalnya di ponsel. Ia masih harus mencari sisanya, tetapi tidak tersinggung."),
   ("Tolak dengan sopan dan jelaskan uangnya sudah ada rencana.", 1, 0, 0, 1, "Raka agak kecewa. Kamu lega karena jujur, bukan membuat alasan."),
   ("Bantu ia mencari rantai bekas di bengkel paman Damar.", 0, -1, 2, 2, "Butuh satu sore penuh, tetapi kalian menemukan rantai layak pakai yang jauh lebih murah."),
   "Menolong teman tidak selalu dengan uang. Bila meminjamkan, sepakati batas yang jelas sejak awal.")
_i(1, "bantu_panen", "Panen atau Lomba Gim", "Ibu meminta bantuan menjemur padi pada Sabtu pagi karena langit mendung. Pada jam yang sama, kamu sudah terdaftar dalam lomba gim daring.",
   ("Bantu menjemur dan kabari tim bahwa kamu mundur.", 0, -2, 2, 1, "Padi selamat sebelum hujan. Timmu mencari pengganti dan sedikit kesal karena mendadak."),
   ("Jelaskan jadwalmu dan tawarkan membantu sampai lomba mulai.", 0, -1, 2, 1, "Ibu setuju membagi waktu. Kamu lelah saat bertanding, tetapi kedua pihak tidak merasa ditinggal."),
   ("Ikut lomba, lalu ganti dengan pekerjaan rumah sepanjang sore.", 0, -1, 0, 0, "Lombamu lancar. Ibu bekerja lebih berat pagi itu, dan sebagian padi sempat kehujanan."),
   "Bicarakan jadwal sebelum semua orang telanjur berharap. Berbagi waktu membutuhkan kejujuran, bukan hanya niat baik.")
_i(1, "sungai_deras", "Berenang Setelah Hujan", "Hujan baru reda. Air sungai cokelat dan lebih cepat dari biasanya. Teman-teman menantangmu melompat dari batu besar.",
   ("Tolak dan ajak main di lapangan.", 0, 1, 1, 1, "Ada yang menyebutmu tidak seru, tetapi dua anak lain lega dan ikut denganmu."),
   ("Tunggu dan tanyakan kepada penjaga pintu air apakah aman.", 0, 0, 1, 3, "Penjaga menjelaskan arus bawah yang tidak terlihat. Hari itu tidak ada yang berenang, dan kalian pulang membawa cerita."),
   ("Ajak semuanya menjauh dari tepian dan beri tahu orang dewasa terdekat.", 0, -1, 2, 2, "Beberapa teman menggerutu karena permainan bubar. Seorang bapak memasang tanda agar anak lain tidak turun."),
   "Air yang tampak dangkal bisa berarus kuat setelah hujan. Berani menolak tantangan termasuk keberanian.")
_i(1, "nilai_ulangan", "Nilai Empat Puluh", "Ulangan matematikamu mendapat 40. Orang tua belum tahu. Malam ini mereka tampak lelah sepulang kerja.",
   ("Ceritakan malam ini beserta rencana belajarmu.", 0, 0, 3, 1, "Mereka terdiam sebentar, lalu bertanya bagian mana yang sulit. Kamu lega meski sempat gugup."),
   ("Tunggu akhir pekan saat mereka lebih santai.", 0, -1, 1, 1, "Kamu gelisah selama dua hari, tetapi percakapannya berlangsung tenang."),
   ("Tanya guru dahulu bagian yang salah, lalu cerita di rumah.", 0, -1, 2, 3, "Kamu pulang membawa penjelasan, bukan hanya angka. Orang tua menghargai usahamu."),
   "Satu nilai menggambarkan satu ulangan, bukan dirimu. Bercerita lebih awal membuka jalan untuk dibantu.")
_i(1, "mangga_tetangga", "Mangga di Balik Pagar", "Mangga matang menggantung di kebun Pak Jaya. Teman-teman bilang pemiliknya tidak akan tahu bila berkurang tiga.",
   ("Ketuk pintu dan minta izin.", 0, 0, 2, 1, "Pak Jaya tertawa dan memberi lima buah, asalkan kalian menyapu daun kering."),
   ("Tawarkan membantu memetik dengan imbalan beberapa mangga.", 1, -2, 2, 1, "Lenganmu pegal, tetapi kamu pulang membawa mangga dan sedikit uang jajan."),
   ("Tidak ikut mengambil dan pulang duluan.", 0, 0, 1, 0, "Kamu melewatkan mangga manis itu. Kamu juga tidak ikut dimarahi saat ranting pohonnya patah."),
   "Barang yang tampak berlebih tetap ada pemiliknya. Meminta izin sering lebih mudah daripada yang dibayangkan.")
_i(1, "hobi_serangga", "Hobi yang Ditertawakan", "Kamu suka mengamati serangga dan menggambarnya. Seorang teman bilang hobimu aneh. Minggu depan ada pameran hobi di sekolah.",
   ("Ikut pameran dan tampilkan buku gambarmu.", 0, -1, 1, 2, "Tanganmu dingin saat pertama ditanya. Ternyata tiga anak lain juga suka serangga."),
   ("Tunjukkan dahulu kepada Naya dan minta pendapatnya.", 0, 1, 1, 2, "Naya memberi saran jujur tentang gambarmu. Kamu belum ikut pameran, tetapi lebih percaya diri."),
   ("Simpan untuk diri sendiri; tidak semua hobi harus dipamerkan.", 0, 2, 0, 1, "Kamu tetap menikmatinya dengan tenang. Kadang kamu bertanya-tanya siapa lagi yang punya minat sama."),
   "Minat tidak perlu disukai semua orang agar berarti. Kamu boleh memilih kapan dan kepada siapa membagikannya.")
_i(1, "adik_belajar", "Adik Minta Diajari", "Adikmu menangis karena belum bisa membaca jam. Kamu sendiri sedang menyelesaikan tugas yang harus dikumpulkan besok.",
   ("Ajari sekarang sepuluh menit, lalu lanjutkan tugas.", 0, -1, 2, 1, "Adikmu berhasil membaca pukul tiga. Kamu tidur sedikit lebih malam."),
   ("Janjikan waktu setelah tugasmu selesai dan tepati.", 0, 0, 2, 1, "Ia cemberut menunggu, tetapi senang ketika kamu benar-benar datang."),
   ("Minta Kakek menemaninya sementara kamu bekerja.", 0, 1, 1, 0, "Kakek punya cara lucu dengan piring dan sumpit. Tugasmu selesai, meski kamu melewatkan keseruannya."),
   "Menolong tidak berarti harus selalu saat itu juga. Yang penting adalah batas yang jelas dan janji yang ditepati.")

# ---------------------------------------------------------------- BAB 2: PANTAI
_i(2, "lompat_dermaga", "Tantangan di Ujung Dermaga", "Beberapa anak merekam lompatan dari atap gudang ke laut. Ombak sedang tinggi. \"Sekali saja, buat video!\" kata mereka kepadamu.",
   ("Tolak dan tawarkan merekam sesuatu yang lain.", 0, 0, 1, 1, "Kalian akhirnya merekam burung camar mencuri kerupuk. Ada yang mengejek, ada yang ikut tertawa."),
   ("Tolak dan panggil petugas dermaga karena temanmu tetap mau melompat.", 0, -1, 2, 2, "Petugas menghentikan mereka tepat waktu. Seorang teman marah padamu selama dua hari."),
   ("Ajak bertanya kepada pelatih renang tentang tempat dan waktu yang aman.", 0, 0, 1, 3, "Pelatih menunjukkan batu karang di bawah air. Hari itu tidak ada video, tetapi kalian diajak ikut latihan."),
   "Video berlangsung sebentar, cedera bisa lama. Bila orang lain dalam bahaya, segera panggil orang dewasa yang berwenang.")
_i(2, "duduk_sendiri", "Kursi Kosong di Sebelah Tio", "Sejak kabar bohong tentangnya beredar, Tio makan sendirian. Kelompokmu berkata, \"Jangan dekat-dekat dia dulu.\"",
   ("Duduk bersamanya dan mengajaknya mengobrol biasa.", 0, 0, 2, 1, "Obrolannya kaku lima menit pertama. Beberapa temanmu heran, satu orang ikut pindah duduk."),
   ("Kirim pesan pribadi dan tanyakan keadaannya.", 0, 1, 1, 1, "Tio membalas pendek, lalu bercerita panjang. Di kantin ia masih sendirian, jadi kamu memikirkan langkah berikutnya."),
   ("Ajak Tio menemui guru BK atau orang dewasa yang ia percaya.", 0, -1, 3, 2, "Tio ragu, lalu mau ditemani. Guru mulai menelusuri kabar itu tanpa menyebut namamu."),
   "Dikucilkan juga termasuk perundungan. Satu teman yang hadir dan satu orang dewasa yang tahu bisa mengubah keadaan.")
_i(2, "kas_tim", "Uang Kas Tim Jejak", "Kamu memegang kas tim Rp120.000. Uang jajanmu habis dan kamu lapar. Lusa kamu menerima uang saku, jadi rasanya bisa diganti tanpa ada yang tahu.",
   ("Tidak menyentuhnya dan makan setelah tiba di rumah.", 1, -1, 2, 0, "Perutmu berbunyi sampai sore. Catatan kas tetap cocok sampai rupiah terakhir."),
   ("Telepon ketua tim dan minta izin meminjam dengan catatan.", 0, 1, 1, 1, "Naya setuju dan mencatatnya. Kamu merasa sedikit malu, tetapi semuanya terbuka."),
   ("Jujur kepada Dina bahwa kamu lapar dan patungan makanan.", 0, 1, 2, 0, "Dina membagi nasi bungkusnya. Minggu depan giliranmu yang membawa bekal lebih."),
   "Uang titipan bukan uang cadangan pribadi. Kepercayaan dijaga dengan keterbukaan, bukan dengan niat mengganti diam-diam.")
_i(2, "jaket_pelampung", "Jaket Pelampung yang Bau", "Perahu wisata akan berangkat. Jaket pelampungnya lembap dan bau. Teman-teman tidak memakainya karena ingin foto bagus.",
   ("Pakai saja jaketnya, bau atau tidak.", 0, 0, 1, 1, "Fotomu kurang keren, dan bajumu ikut bau. Saat ombak mengguncang, kamu lebih tenang."),
   ("Minta jaket lain yang layak kepada awak perahu.", 0, 0, 1, 2, "Awak perahu menukar dua jaket yang rusak. Keberangkatan mundur lima menit."),
   ("Ajak semua berfoto di dermaga dahulu, lalu memakai jaket.", 0, 0, 2, 1, "Semua mendapat foto dan naik dengan aman. Pengemudi perahu tersenyum lega."),
   "Alat keselamatan hanya melindungi bila dipakai sebelum bahaya datang.")
_i(2, "belanja_daring", "Diskon Tengah Malam", "Aplikasi belanja menampilkan hitungan mundur: sepatu diskon 70%, tersisa tujuh menit. Tabunganmu cukup, tetapi akan hampir habis.",
   ("Tutup aplikasi dan putuskan besok.", 2, 1, 0, 1, "Diskonnya berakhir. Tiga hari kemudian muncul promosi serupa, dan kamu tersenyum sendiri."),
   ("Periksa dulu ulasan toko dan bandingkan harga.", 1, 0, 0, 3, "Harga awalnya ternyata dinaikkan sebelum diskon. Waktu habis saat kamu masih membaca, tetapi kamu belajar triknya."),
   ("Beli dengan izin orang tua karena sepatu lamamu memang sobek.", -2, 1, 1, 0, "Kamu mendapat sepatu yang dibutuhkan. Rencana menabung untuk hal lain mundur dua bulan."),
   "Hitungan mundur dibuat agar kita tergesa. Tanyakan dulu: aku butuh, atau aku takut ketinggalan?")
_i(2, "foto_teman", "Foto Lucu Dina", "Kamu memotret Dina tertidur dengan mulut terbuka di perahu. Lucu sekali. Grup kelas pasti ramai kalau fotonya dikirim.",
   ("Tunjukkan kepada Dina dan tanyakan apakah boleh dibagikan.", 0, 0, 2, 1, "Dina tertawa, lalu meminta foto itu hanya untuk kalian berdua. Kamu menurutinya."),
   ("Hapus fotonya.", 0, 0, 1, 0, "Tidak ada yang tahu momen lucu itu selain kamu. Rasanya sayang, tetapi tenang."),
   ("Simpan sendiri dan ceritakan kejadiannya kepada Dina tanpa mengirim foto.", 0, 1, 1, 0, "Ceritamu membuat Dina tergelak. Ia lalu bertanya apakah fotonya masih ada, dan kamu menjawab jujur."),
   "Foto orang lain adalah bagian dari privasinya. Tanyakan izin sebelum membagikan, bukan sesudahnya.")
_i(2, "malam_mercusuar", "Jaga Malam Mercusuar", "Tim diajak melihat perbaikan lampu mercusuar sampai larut malam bersama teknisi. Besok pagi kamu ada ulangan IPA.",
   ("Ikut sampai pukul delapan, lalu pulang tidur.", 0, 1, 1, 2, "Kamu melihat bagian awal perbaikan. Momen lampu menyala hanya kamu tonton lewat video teman."),
   ("Tidak ikut dan belajar dengan santai di rumah.", 0, 2, 0, 1, "Ulanganmu berjalan baik. Cerita teman-teman membuatmu berharap ada kesempatan lain."),
   ("Ikut sampai selesai dengan izin orang tua dan belajar sore harinya.", 0, -2, 1, 3, "Kamu melihat lampu raksasa menyala lagi. Pagi harinya kepalamu berat dan beberapa soal terasa kabur."),
   "Tidur cukup membantu ingatan dan konsentrasi. Kesempatan langka tetap bisa diatur bila direncanakan sejak awal.")
_i(2, "ikan_kecil", "Jaring Ikan Kecil", "Pamanmu mendapat banyak ikan yang masih sangat kecil. \"Lumayan untuk dijual,\" katanya. Kamu baru belajar tentang ikan yang belum sempat bertelur.",
   ("Ceritakan yang kamu pelajari dengan santai.", 0, 0, 1, 2, "Paman mendengarkan sambil mengernyit. Ia belum berubah hari ini, tetapi mulai bertanya."),
   ("Tawarkan membantu memilah dan melepas yang masih hidup.", -1, -2, 2, 1, "Hasil penjualan berkurang sedikit. Paman mencatat lokasi agar tidak menjaring di sana dulu."),
   ("Ajak Paman ke pertemuan nelayan tentang ukuran jaring.", 0, -1, 1, 3, "Di sana ia bertemu nelayan lain dengan masalah sama. Keputusan mengganti jaring masih perlu waktu dan biaya."),
   "Pengetahuan lebih mudah diterima ketika disampaikan dengan hormat dan memahami kebutuhan orang lain.")
_i(2, "pinjam_akun", "Pinjam Akun Sebentar", "Sahabatmu meminta sandi akun gimmu. \"Cuma mau coba kostummu. Kalau tidak dikasih, berarti tidak percaya, dong.\"",
   ("Tolak sandinya dan ajak main bersama di perangkatmu.", 0, 1, 1, 1, "Ia cemberut sebentar, lalu asyik mencoba kostummu sambil duduk di sebelahmu."),
   ("Jelaskan bahwa kamu tidak membagikan sandi kepada siapa pun.", 0, 0, 1, 2, "Ia agak tersinggung. Besoknya ia bercerita bahwa akunnya sendiri pernah dibobol."),
   ("Tawarkan menukar giliran main: ia memakai ponselmu, kamu menonton.", 0, 0, 2, 0, "Ia senang karena bisa mencoba lama. Kamu jadi tidak sempat bermain sore itu."),
   "Percaya kepada teman tidak harus dibuktikan dengan sandi. Sandi yang hanya kamu ketahui juga melindungi temanmu dari tuduhan.")
_i(2, "terseret_arus", "Teman Terseret Arus", "Saat bermain di pantai, seorang anak tampak terseret ke tengah dan melambaikan tangan. Kamu bisa berenang, tetapi ombaknya kuat.",
   ("Teriak meminta tolong dan panggil penjaga pantai.", 0, -1, 3, 2, "Penjaga datang dengan papan penyelamat. Kamu terus menunjuk posisi anak itu sampai ia selamat."),
   ("Lempar benda yang mengapung dari tepi sambil memanggil orang dewasa.", 0, -1, 3, 2, "Ia berpegangan pada ban sampai bantuan datang. Kakimu gemetar, tetapi kamu tetap di tempat aman."),
   ("Minta teman berlari ke pos, sementara kamu menelepon bantuan darurat.", 0, -1, 3, 2, "Dua jalur bantuan bergerak bersamaan. Petugas terbantu karena keterangan lokasimu jelas."),
   "Penolong yang ikut masuk ke arus kuat bisa menjadi korban kedua. Panggil bantuan dan beri benda yang mengapung.")
_i(2, "tugas_kelompok", "Bagian yang Belum Selesai", "Damar belum mengerjakan bagiannya, padahal presentasi besok. Ia bilang sedang banyak masalah di rumah.",
   ("Tanya apa yang bisa dibantu dan bagi ulang tugasnya.", 0, -2, 3, 1, "Kalian bekerja lebih lama malam itu. Damar tetap mengerjakan satu bagian kecil dan sangat berterima kasih."),
   ("Bicarakan dengan guru untuk meminta kelonggaran.", 0, 0, 2, 1, "Guru memberi tambahan sehari dan berbicara pribadi dengan Damar. Presentasi kalian tampil terakhir."),
   ("Kerjakan yang ada dan jelaskan pembagian kerja dengan jujur.", 0, 0, 0, 1, "Presentasi berjalan dengan satu bagian kosong. Damar merasa tidak enak, tetapi tidak ada yang berbohong."),
   "Adil bukan hanya membagi tugas sama banyak. Tanyakan keadaan teman sebelum menilai, dan tetaplah jujur tentang hasil kerja.")
_i(2, "minuman_manis", "Es Warna-warni Setiap Hari", "Kedai baru di dermaga menjual minuman manis yang kamu suka. Sudah sepuluh hari berturut-turut kamu membelinya. Uang sakumu cepat habis.",
   ("Jadikan hadiah akhir pekan saja dan bawa air dari rumah.", 2, 1, 0, 1, "Hari-hari pertama terasa kurang seru. Pada hari Sabtu, rasanya justru lebih istimewa."),
   ("Beli satu bersama teman dan tuang ke dua gelas.", 1, 1, 1, 0, "Lebih hemat dan tetap seru. Kadang kalian berebut memilih rasa."),
   ("Tetap beli, tetapi kurangi jajan lainnya.", 0, 0, 0, 0, "Kamu menikmati minumannya. Uangmu pas-pasan, dan kebiasaannya belum berubah."),
   "Makanan dan minuman kesukaan boleh dinikmati; yang perlu diatur adalah seringnya. Air putih selalu bisa menjadi teman harian.")
_i(2, "dompet_turis", "Dompet Turis", "Kamu menemukan dompet berisi uang asing dan paspor di pasir. Pemiliknya tidak terlihat.",
   ("Serahkan ke pos keamanan pantai dan catat waktunya.", 0, 0, 2, 1, "Petugas menghubungi pemiliknya lewat penginapan. Kamu tidak sempat bertemu, tetapi ada kartu ucapan untukmu."),
   ("Ajak orang tua mencari pemiliknya di penginapan terdekat.", 0, -1, 2, 2, "Setelah tiga penginapan, pemiliknya ditemukan. Kamu lelah, tetapi sempat berlatih bahasa Inggris."),
   ("Tunggu sebentar di dekat situ bersama petugas pantai.", 0, -1, 2, 0, "Dua puluh menit kemudian seorang turis berlari cemas. Wajahnya berubah lega."),
   "Barang temuan paling aman diserahkan lewat petugas, dengan saksi. Paspor yang hilang bisa menyulitkan orang yang jauh dari rumah.")
_i(2, "cita_cita", "Teknisi atau Pelaut?", "Raka ingin menjadi teknisi, ayahnya berharap ia menjadi pelaut. Raka meminta pendapatmu sebelum berbicara dengan ayahnya.",
   ("Bantu Raka menulis alasan dan rencananya.", 0, -1, 2, 2, "Raka berbicara lebih tenang dengan catatan di tangan. Ayahnya belum setuju, tetapi mau mendengar."),
   ("Sarankan Raka ikut ayahnya sehari dan mengamati teknisi kapal.", 0, -1, 1, 3, "Raka menemukan bahwa kapal pun butuh teknisi. Pilihannya bertambah, dan ia makin bimbang."),
   ("Dengarkan saja ceritanya tanpa memberi saran.", 0, 1, 2, 0, "Raka lega setelah bercerita. Ia memutuskan sendiri kapan akan berbicara dengan ayahnya."),
   "Cita-cita boleh berubah dan tidak harus diputuskan sekarang. Mencoba langsung memberi gambaran yang lebih nyata daripada menebak.")
_i(2, "dua_paman", "Dua Paman Bertengkar", "Dua nelayan yang sama-sama dekat denganmu berselisih soal tempat menjaring. Masing-masing memintamu mendukungnya.",
   ("Katakan kamu menghormati keduanya dan tidak ingin memihak.", 0, 0, 1, 1, "Keduanya agak kecewa. Setidaknya, tidak ada kata-katamu yang memperkeruh suasana."),
   ("Sampaikan kepada ketua nelayan agar mereka dipertemukan.", 0, 0, 2, 2, "Pertemuannya alot, tetapi menghasilkan jadwal percobaan. Kamu tidak perlu menjadi hakim."),
   ("Dengarkan cerita masing-masing dan catat hal yang sama-sama mereka inginkan.", 0, -2, 1, 3, "Ternyata keduanya cemas soal ikan yang berkurang. Mendengarkan keduanya menguras tenagamu."),
   "Menjadi netral bukan berarti tidak peduli. Masalah orang dewasa sebaiknya ditengahi orang dewasa yang dipercaya keduanya.")

# ---------------------------------------------------------------- BAB 3: KOTA
_i(3, "kode_rahasia", "Kode Enam Angka", "Pesan masuk: \"Selamat! Kamu menang ponsel. Kirim kode 6 angka yang baru saja kamu terima untuk mengambil hadiah.\" Tepat saat itu, sebuah kode masuk ke ponselmu.",
   ("Abaikan, blokir pengirimnya, dan jangan kirim kode.", 0, 1, 0, 1, "Tidak terjadi apa-apa pada akunmu. Kamu sempat bertanya-tanya bagaimana mereka mendapat nomormu."),
   ("Tunjukkan kepada orang tua sebelum melakukan apa pun.", 0, 0, 2, 2, "Ayah mengenali modusnya dan membantumu melapor. Kalian sekalian mengaktifkan pengaman tambahan."),
   ("Ganti sandi akun, lalu peringatkan teman-teman tanpa meneruskan pesannya.", 0, -1, 2, 2, "Butuh setengah jam untuk mengurus semua akun. Dua temanmu ternyata menerima pesan yang sama."),
   "Kode verifikasi adalah kunci akunmu. Jangan berikan kepada siapa pun, termasuk yang mengaku petugas.")
_i(3, "kabar_libur", "Kabar Libur Mendadak", "Grup kelas ramai: \"Besok libur! Info valid dari sepupu guru!\" Belum ada pengumuman sekolah. Teman-teman memintamu ikut meneruskannya ke grup angkatan.",
   ("Tunggu pengumuman resmi dan jangan teruskan.", 0, 0, 1, 1, "Ada yang menganggapmu lambat. Malamnya sekolah menegaskan bahwa besok tetap masuk."),
   ("Tanya wali kelas, lalu bagikan jawabannya.", 0, 0, 3, 2, "Wali kelas menjawab setelah satu jam. Berkat pesanmu, banyak teman tetap menyiapkan pelajaran untuk besok."),
   ("Balas di grup: \"Sumbernya siapa? Ada surat resminya?\"", 0, -1, 1, 2, "Percakapan mendadak sepi. Pengirim pertama akhirnya mengaku hanya mendengar dari orang lain."),
   "Kabar menyenangkan pun perlu diperiksa. Bertanya soal sumber lebih berguna daripada menjadi yang tercepat.")
_i(3, "karya_siapa", "Karya Siapa Ini?", "Besok ada ujian dan esai harus dikumpulkan. Bima mengirimi esainya: \"Ubah sedikit saja, tidak akan ketahuan.\" Waktumu tinggal dua jam sebelum tidur.",
   ("Tulis esai pendek sendiri, lalu tinjau catatan ujian sebentar.", 0, -2, 2, 2, "Esainya sederhana, tetapi milikmu. Waktu belajar ujianmu berkurang."),
   ("Jujur kepada guru dan minta tambahan waktu.", 0, 1, 1, 1, "Guru memberi waktu sehari dengan pengurangan nilai kecil. Kamu bisa fokus pada ujian."),
   ("Baca esai Bima untuk belajar susunannya, lalu tulis gagasanmu sendiri.", 0, -1, 1, 2, "Kamu menulis lebih cepat. Kamu juga menyebut kepada guru bahwa Bima membantumu memahami bentuknya."),
   "Belajar dari contoh berbeda dengan mengaku karya orang. Mencicil tugas besar sejak beberapa hari sebelumnya mengurangi godaan menyalin.")
_i(3, "pinjaman_kilat", "Pinjaman Cair Lima Menit", "Kakak temanmu butuh uang dan melihat iklan pinjaman cepat. Aplikasinya meminta akses ke semua kontak dan foto. Ia bertanya pendapatmu.",
   ("Sarankan berhenti dan memeriksa izinnya lewat kanal resmi OJK bersama orang tua.", 0, 0, 2, 3, "Aplikasi itu ternyata tidak berizin. Kebutuhan uangnya belum selesai, tetapi masalah baru terhindar."),
   ("Ajak ia menghitung total yang harus dibayar, bukan hanya cicilannya.", 0, -1, 1, 3, "Hitungannya mengejutkan karena ada bunga dan biaya. Ia memutuskan mencari cara lain."),
   ("Temani ia berbicara terus terang kepada keluarganya.", 0, -1, 3, 1, "Percakapannya tidak mudah. Keluarga membantu mengatur biaya sedikit demi sedikit."),
   "Pinjaman yang meminta akses data berlebihan patut dicurigai. Periksa izin, hitung seluruh biaya, dan libatkan keluarga.")
_i(3, "komentar_jahat", "Seratus Komentar", "Video karyamu ramai. Kebanyakan memuji, tetapi satu akun terus menghina wajahmu dan mengajak orang lain ikut.",
   ("Jangan balas, simpan bukti, dan blokir akunnya.", 0, 1, 1, 1, "Akun itu tidak bisa lagi menghubungimu. Kata-katanya masih teringat sampai malam."),
   ("Ceritakan kepada orang tua atau guru dan laporkan bersama.", 0, 1, 3, 2, "Laporan diproses beberapa hari. Kamu merasa lebih ringan karena tidak menghadapinya sendirian."),
   ("Tutup kolom komentar sementara dan mengobrol dengan sahabat.", 0, 2, 1, 0, "Kamu kehilangan komentar baik untuk sementara. Obrolan malam itu mengingatkanmu mengapa kamu berkarya."),
   "Hinaan orang lain bukan ukuran dirimu. Simpan bukti, batasi akses pelaku, dan ceritakan kepada orang dewasa tepercaya.")
_i(3, "helm", "Cuma Dekat, Kok", "Tetangga menawarimu tumpangan motor ke toko. Jaraknya dekat, tetapi hanya ada satu helm dan jalannya ramai.",
   ("Tolak dan pilih berjalan kaki.", 0, -1, 0, 1, "Kamu tiba lima belas menit lebih lama dan berkeringat. Di jalan, kamu menemukan toko buku bekas."),
   ("Pinjam helm dahulu dari rumah sebelah.", 0, 0, 1, 1, "Kalian tertunda lima menit. Tetanggamu akhirnya menyimpan satu helm cadangan."),
   ("Naik angkutan umum.", -1, 1, 0, 1, "Uangmu berkurang sedikit, tetapi kamu duduk nyaman dan sampai dengan aman."),
   "Kecelakaan tidak menghitung jarak. Helm diperlukan untuk pengendara dan penumpang, sedekat apa pun tujuannya.")
_i(3, "listrik_kamar", "Kamar Sedingin Kulkas", "Tagihan listrik keluarga naik. Ibu tidak menyebut siapa penyebabnya, tetapi kamu sadar pendingin kamarmu sering menyala saat kosong.",
   ("Akui dan usulkan memasang pengatur waktu.", 1, 0, 3, 1, "Ibu senang kamu bicara lebih dahulu. Kamar terasa sedikit hangat menjelang pagi."),
   ("Diam-diam mulai mematikannya setiap keluar kamar.", 1, 0, 0, 1, "Tagihan bulan depan turun. Tidak ada yang tahu usahamu, dan itu tidak masalah."),
   ("Ajak keluarga mencatat pemakaian semua alat selama seminggu.", 1, -1, 2, 3, "Catatan itu mengejutkan semua orang, termasuk soal kulkas tua. Butuh kesabaran agar semua mau mencatat."),
   "Kebiasaan kecil terlihat jelas ketika dicatat. Mulai dari bagian yang bisa kamu ubah sendiri.")
_i(3, "kenalan_gim", "Kenalan Gim Ingin Bertemu", "Seseorang yang kamu kenal dari gim selama sebulan mengajakmu bertemu berdua. Ia meminta agar kamu tidak memberi tahu siapa pun.",
   ("Tolak dan ceritakan kepada orang tua.", 0, 1, 3, 2, "Orang tuamu berterima kasih karena kamu bercerita. Bersama-sama, kalian memeriksa dan melaporkan akun itu."),
   ("Berhenti membalas, simpan percakapannya, lalu tanya guru.", 0, 0, 2, 2, "Gurumu menjelaskan mengapa permintaan merahasiakan adalah tanda bahaya. Kamu lega sudah bertanya."),
   ("Jawab bahwa kamu tidak bertemu kenalan daring, lalu kabari orang rumah.", 0, 1, 2, 1, "Ia mendesak dua kali. Desakannya membuat kalian sekeluarga yakin untuk memblokirnya."),
   "Orang yang tulus tidak memintamu menyimpan rahasia dari keluarga. Beri tahu orang dewasa tepercaya bila ada ajakan seperti itu.")
_i(3, "pameran_ujian", "Pameran dan Ujian Bertabrakan", "Pameran karya tinggal seminggu, ujian juga. Timmu berharap kamu datang setiap sore, sementara catatan ujianmu masih menumpuk.",
   ("Buat jadwal: tiga sore untuk tim, sisanya untuk belajar.", 0, 0, 2, 2, "Tidak ada yang mendapat seluruh waktumu, tetapi keduanya bergerak maju. Jadwalmu sempat meleset sekali."),
   ("Minta tim menukar tugasmu dengan pekerjaan yang bisa dilakukan di rumah.", 0, 0, 1, 1, "Kamu mengerjakan label pameran dari rumah. Kamu melewatkan keseruan memasang panggung."),
   ("Ajak tim belajar bersama satu jam sebelum bekerja.", 0, -1, 3, 2, "Sebagian belajar, sebagian bercanda. Beberapa bab yang sulit jadi lebih jelas."),
   "Bila dua hal sama penting, bagi waktunya di atas kertas dan sampaikan batasmu lebih awal.")
_i(3, "laba_pertama", "Laba Pertama", "Stan timmu untung Rp300.000. Ada yang ingin langsung makan-makan, ada yang ingin menyimpannya untuk membeli bahan lagi.",
   ("Simpan sebagian besar sebagai modal, sisihkan sedikit untuk merayakan.", 2, 1, 2, 1, "Kalian makan es krim, bukan di restoran. Stok bahan untuk minggu depan aman."),
   ("Bagi rata sesuai kesepakatan awal.", 2, 1, 1, 0, "Semua orang senang membawa hasilnya. Modal produksi berikutnya harus dikumpulkan dari awal."),
   ("Sumbangkan sebagian untuk perbaikan taman dan simpan sisanya sebagai modal.", 1, 0, 3, 1, "Nama stan kalian disebut di papan taman. Modal bertambah lebih lambat dari rencana."),
   "Tidak ada satu cara membagi laba yang selalu benar. Yang penting disepakati sebelum uangnya datang dan dicatat terbuka.")
_i(3, "foto_sempurna", "Foto yang Terlalu Sempurna", "Setelah berjam-jam melihat foto orang terkenal, kamu merasa tubuhmu kurang bagus. Temanmu bilang foto-foto itu sudah diedit.",
   ("Berhenti mengikuti akun yang membuatmu merasa buruk.", 0, 2, 0, 1, "Lini masamu lebih tenang, meski kamu ketinggalan beberapa tren."),
   ("Letakkan ponsel dan main bulu tangkis bersama teman.", 0, 1, 1, 0, "Kamu pulang lelah dan tertawa. Perasaan itu tidak langsung hilang, tetapi terasa lebih ringan."),
   ("Ceritakan perasaanmu kepada orang tua atau guru BK.", 0, 1, 2, 2, "Mereka mendengarkan tanpa menertawakan. Kamu belajar bahwa tubuh remaja memang bertumbuh dengan kecepatan berbeda."),
   "Foto di layar sering dipilih dan disunting. Tubuhmu patut dirawat dengan makan beragam, bergerak, dan istirahat, bukan dibanding-bandingkan.")
_i(3, "baterai_bekas", "Laci Penuh Baterai", "Laci rumahmu penuh kabel rusak dan baterai bekas. Besok truk sampah datang. Tempat pengumpulan elektronik ada, tetapi agak jauh.",
   ("Simpan di wadah kering, lalu antar akhir pekan.", 0, -1, 1, 1, "Laci baru kosong hari Sabtu. Barangnya masuk ke tempat yang tepat."),
   ("Kumpulkan dari tetangga sekalian agar satu kali jalan.", 0, -2, 3, 2, "Karungnya berat dan kamu butuh bantuan orang dewasa. Dua belas rumah ikut terbantu."),
   ("Tanya sekolah apakah bisa menyediakan kotak pengumpulan.", 0, 0, 2, 2, "Izinnya perlu dua minggu. Setelah itu, seluruh sekolah punya tempat membuang baterai."),
   "Baterai dan alat elektronik mengandung bahan yang tidak boleh tercampur sampah biasa. Mengumpulkannya bersama membuat jarak jauh terasa ringan.")
_i(3, "kembalian_lebih", "Kembalian Berlebih", "Kasir yang sibuk memberimu kembalian Rp50.000 lebih banyak. Kamu baru sadar setelah jauh berjalan. Kakimu sudah lelah.",
   ("Kembali sekarang dan serahkan uangnya.", 0, -2, 3, 0, "Kasir itu lega sekali karena kekurangan uang harus ia ganti. Betismu protes sampai rumah."),
   ("Telepon toko dan janjikan mengantar besok pagi.", 0, 0, 2, 1, "Nomornya tertera di struk. Kamu menepati janji sebelum sekolah."),
   ("Minta kakak yang akan lewat toko untuk mengantarkannya.", 0, 1, 1, 0, "Uangnya kembali sore itu. Kamu menelepon untuk memastikan sudah diterima."),
   "Kesalahan kecil di meja kasir bisa berarti besar bagi orang yang bekerja di sana.")
_i(3, "pemalakan_halte", "Adik Kelas di Halte", "Di halte, dua anak yang lebih besar memaksa adik kelas menyerahkan uangnya. Ia melihat ke arahmu dengan wajah takut.",
   ("Panggil petugas halte atau orang dewasa terdekat.", 0, -1, 3, 1, "Kedua anak itu pergi saat petugas mendekat. Adik kelas itu berdiri di sampingmu sampai bus datang."),
   ("Minta beberapa orang dewasa ikut mendekat dan ajak adik itu ke tempat ramai.", 0, -1, 3, 1, "Keramaian membuat mereka mundur. Kalian lalu melapor bersama kepada petugas."),
   ("Jaga jarak aman, ingat ciri-cirinya, dan segera laporkan ke sekolah.", 0, 0, 1, 2, "Uangnya sempat diambil. Laporanmu membantu sekolah menjaga halte mulai keesokan harinya."),
   "Kamu tidak harus menghadapi pelaku sendirian. Dahulukan keselamatan dan minta bantuan orang dewasa.")
_i(3, "setelah_smp", "Setelah Kelas Sembilan", "Formulir pilihan sekolah harus diisi. Kamu suka menggambar, orang tuamu menyarankan jurusan lain, dan sahabatmu ingin kalian satu sekolah.",
   ("Kunjungi dua sekolah dan bandingkan kegiatannya.", 0, -1, 1, 3, "Sekolah yang tidak kamu perhitungkan ternyata punya studio gambar. Pilihanmu makin banyak, juga makin jelas."),
   ("Bicarakan minatmu dengan orang tua dan guru BK.", 0, 0, 3, 2, "Ada beda pendapat, tetapi semua melihat hasil karyamu. Kalian menyusun pilihan utama dan cadangan."),
   ("Tulis hal yang kamu sukai, kuasai, dan ingin pelajari sebelum memutuskan.", 0, 1, 0, 2, "Daftarnya membuatmu tenang. Kamu tetap perlu mencari informasi tentang sekolahnya."),
   "Persahabatan bisa bertahan di sekolah berbeda. Pilih dengan mengenal diri, mencari informasi, dan mendengar orang yang peduli.")

DATA = {"schema": 1, "items": ITEMS}
