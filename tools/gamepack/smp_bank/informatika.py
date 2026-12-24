"""Bank Informatika SMP (kelas 7–9). Semua soal ditulis sendiri; tanpa merek produk nyata."""
from ._alat import Mapel, angka as n, pilih

M = Mapel("informatika")

# =========================================================== KELAS 7 ===========================================
# ---------------------------------------------------------------- berpikir komputasional
t = M.topik(
    "berpikir_komputasional", 7, "Berpikir Komputasional",
    "Panen harus dibagi, truk hanya satu, dan hujan akan turun. Raka panik. Naya mengambil kertas dan memecah masalahnya.",
    ("Tanpa Komputer Pun Bisa", "Berpikir komputasional adalah cara memecahkan masalah. Komputer hanya salah satu alat untuk menjalankannya."),
    "Berpikir komputasional: dekomposisi, pola, abstraksi, dan algoritma",
    dict(title="Memecah Masalah Besar",
         intro="Menyiapkan bazar desa terasa mustahil, sampai kamu menuliskannya sebagai sepuluh tugas kecil. Komputer juga 'berpikir' begitu.",
         points=["Dekomposisi: memecah masalah besar menjadi bagian kecil yang mudah dikerjakan.",
                 "Pengenalan pola: mencari kesamaan agar cara lama bisa dipakai lagi.",
                 "Abstraksi: mengambil informasi penting dan mengabaikan rincian yang tidak perlu.",
                 "Algoritma: langkah berurutan yang jelas untuk menyelesaikan masalah.",
                 "Data bisa diwakili dengan simbol. Komputer memakai bilangan biner, 0 dan 1."],
         example="Biner 1011 = 1×8 + 0×4 + 1×2 + 1×1 = 11.",
         real_life="Peta angkutan menghilangkan banyak rincian jalan. Itu abstraksi yang membantumu cepat menemukan rute.",
         misconception="Mengira berpikir komputasional berarti berpikir kaku seperti mesin. Justru di sini kreativitas dipakai untuk mencari cara yang lebih baik."))
t.mc(1, "Memecah persiapan bazar menjadi bagian tempat, makanan, dan promosi adalah contoh …", ["dekomposisi", "abstraksi", "pengenalan pola", "enkripsi"], "Masalah besar dibagi menjadi bagian yang lebih kecil dan mudah ditangani.", "Kata kuncinya 'memecah'.")
t.match(1, "Pasangkan unsur berpikir komputasional dengan contohnya.", [("dekomposisi", "membagi tugas kelompok per bagian"), ("pengenalan pola", "menyadari pasar ramai tiap Minggu"), ("abstraksi", "membuat denah tanpa gambar rumput"), ("algoritma", "menulis langkah membuat sambal")], "Dekomposisi memecah, pola mencari kesamaan, abstraksi menyaring, algoritma mengurutkan.", "Cari kata kerja utama pada tiap contoh.")
t.classify(1, "Untuk membuat peta rute sepeda ke sekolah, informasi mana yang penting?", {"Penting": ["nama persimpangan", "arah belokan", "jalan yang ditutup"], "Dapat diabaikan": ["warna pagar rumah warga", "jumlah daun di pohon", "nama kucing Mbah Lastri"]}, "Abstraksi memilih informasi yang membantu tujuan: menemukan rute.", "Apakah informasi itu mengubah rutemu?")
t.tf(1, "Berpikir komputasional hanya dapat dilakukan dengan komputer.", False, "Menyusun jadwal piket atau mencari rute tercepat di atas kertas juga berpikir komputasional.", "Bisakah kamu merencanakan bazar dengan kertas?")
t.angka(1, "Berapa nilai desimal bilangan biner 101?", 5, "", "Nilai tempatnya 4, 2, 1: 1×4 + 0×2 + 1×1 = 5.", "Nilai tempat dari kanan adalah 1, 2, 4.", cek="1*4+0*2+1*1")
t.angka(2, "Berapa nilai desimal bilangan biner 11010?", 26, "", "Nilai tempat 16, 8, 4, 2, 1: 16 + 8 + 0 + 2 + 0 = 26.", "Jumlahkan nilai tempat yang angkanya 1.", cek="16+8+2")
t.mc(2, "Bilangan desimal 13 dalam biner adalah …", ["1101", "1011", "1110", "1001"], "13 = 8 + 4 + 1, jadi 1101. (1011 adalah 11.)", "Pecah 13 menjadi 8, 4, 2, dan 1.")
t.mc(1, "Pola: 2, 5, 11, 23, 47, … Bilangan berikutnya adalah …", pilih(95, 94, 71, 59), "Tiap bilangan dikali 2 lalu ditambah 1: 47 × 2 + 1 = 95.", "Bandingkan tiap bilangan dengan dua kali bilangan sebelumnya.", cek="47*2+1")
S = "Truk koperasi mengangkut paling banyak 100 kg sekali jalan.\nBarang | Berat (kg) | Nilai (ribu Rp)\nberas | 50 | 60\njagung | 30 | 45\nkopi | 20 | 70\ncabai | 40 | 80"
t.mc(2, "Kombinasi mana yang melebihi daya angkut truk?", ["beras, jagung, dan cabai", "beras, jagung, dan kopi", "jagung, kopi, dan cabai", "kopi dan cabai"], "50 + 30 + 40 = 120 kg, lebih dari 100 kg.", "Jumlahkan berat tiap kombinasi.", stim=S)
t.mc(3, "Kombinasi bernilai terbesar yang masih muat adalah …", ["jagung, kopi, dan cabai", "beras, jagung, dan kopi", "beras dan cabai", "beras dan kopi"], "Jagung + kopi + cabai = 90 kg bernilai 195 ribu. Beras + jagung + kopi 100 kg bernilai 175 ribu. Muatan penuh belum tentu paling bernilai.", "Hitung nilainya, jangan hanya mengejar truk penuh.", stim=S)
t.angka(2, "Berapa ribu rupiah nilai kopi per kilogram?", 3.5, "ribu rupiah", "70 : 20 = 3,5 ribu rupiah per kg, tertinggi di antara semua barang.", "Nilai dibagi berat.", cek="70/20", stim=S)
S = "Kompor bazar hanya satu. Pekerjaan: memasak nasi (30 menit, perlu kompor), menggoreng tempe (15 menit, perlu kompor), memotong sayur (15 menit, tanpa kompor), menata meja (10 menit, tanpa kompor). Ada dua orang."
t.angka(3, "Berapa menit waktu tersingkat untuk menyelesaikan semuanya?", 45, "menit", "Kompor dipakai berurutan 30 + 15 = 45 menit. Memotong dan menata dikerjakan orang kedua pada waktu yang sama.", "Pekerjaan mana yang tidak bisa dilakukan bersamaan?", cek="max(30+15,15+10)", stim=S)
t.tf(2, "Menambah orang ketiga akan mempercepat pekerjaan itu.", False, "Penghambatnya adalah kompor yang hanya satu, bukan jumlah orang.", "Apa yang membuat pekerjaan harus menunggu?", stim=S)
t.mc(3, "Perubahan yang benar-benar mempersingkat waktu adalah …", ["meminjam satu kompor lagi", "menambah dua orang penata meja", "menata meja sebelum memotong sayur", "memotong sayur lebih halus"], "Dengan dua kompor, nasi dan tempe bisa dimasak bersamaan. Dua orang dapat menyelesaikan semuanya dalam 40 menit, bukan 45.", "Hilangkan penghambat utamanya.", stim=S)
t.urut(1, "Susun langkah mencari solusi masalah.", ["Pahami masalahnya", "Pecah menjadi bagian kecil", "Rancang langkah penyelesaian", "Jalankan langkahnya", "Periksa dan perbaiki hasilnya"], "Memahami masalah dulu mencegah kita menyelesaikan hal yang salah.", "Apa yang terjadi bila langsung bekerja tanpa memahami soalnya?")
t.sort(2, "Bilangan biner 100, 11, 1000, 1, dan 110 bernilai 4, 3, 8, 1, dan 6. Urutkan nilainya dari yang terkecil.", [4, 3, 8, 1, 6], "1 (1), 3 (11), 4 (100), 6 (110), 8 (1000).", "Bandingkan nilai desimalnya.")
t.fill(1, "Satuan data terkecil di komputer yang bernilai 0 atau 1 disebut ___.", ["bit", "byte", "piksel", "folder"], "Bit singkatan dari binary digit. Delapan bit membentuk satu byte.", "Delapan buah satuan ini membentuk satu byte.")
t.angka(2, "Dengan 4 lampu yang masing-masing bisa menyala atau padam, berapa pesan berbeda yang bisa dikirim?", 16, "pesan", "Tiap lampu 2 kemungkinan: 2 × 2 × 2 × 2 = 16 pesan.", "Satu lampu 2 pesan, dua lampu 4 pesan, …", cek="2**4")
S = "Sandi Tim Jejak: setiap huruf diganti huruf ke-3 sesudahnya (A→D, B→E, …, X→A)."
t.mc(1, "Kata 'DESA' menjadi …", ["GHVD", "AXPX", "EFTB", "GHUD"], "Tiap huruf maju tiga: D→G, E→H, S→V, A→D.", "Maju tiga huruf untuk setiap huruf.", stim=S)
t.mc(2, "Pesan 'SDVDU' berarti …", ["PASAR", "PAGAR", "KABAR", "VGYGX"], "Mundur tiga huruf: S→P, D→A, V→S, D→A, U→R.", "Untuk membaca, lakukan kebalikan dari menyandi.", stim=S)
t.tf(3, "Sandi itu mudah dipecahkan karena hanya ada 25 kemungkinan geseran.", True, "Orang bisa mencoba semua geseran 1 sampai 25. Karena itu enkripsi modern memakai kunci yang jauh lebih banyak kemungkinannya.", "Berapa banyak geseran yang harus dicoba?", stim=S)
t.mc(3, "Lima desa harus dihubungkan jalan sehingga dari tiap desa bisa ke desa mana pun. Berapa ruas jalan paling sedikit?", pilih(4, 5, 10, 3, f=lambda x: n(x) + " ruas"), "Setiap ruas baru menyambungkan satu desa lagi: 5 − 1 = 4 ruas.", "Mulai dari satu desa, lalu sambungkan satu per satu.", cek="5-1")
t.mc(2, "Naya menyadari cara menghitung ongkos kirim ke desa A, B, dan C sama, hanya jaraknya berbeda. Ia lalu membuat satu rumus. Ia memakai …", ["pengenalan pola", "percobaan acak", "enkripsi data", "pencetakan ulang"], "Menemukan kesamaan memungkinkan satu cara dipakai untuk banyak kasus.", "Apa yang sama pada ketiga perhitungannya?")
t.classify(2, "Struktur antrean atau tumpukan?", {"Antrean (masuk dulu, keluar dulu)": ["pembeli di loket", "dokumen menunggu dicetak"], "Tumpukan (masuk akhir, keluar dulu)": ["piring kotor yang disusun ke atas", "tombol urungkan (undo)"]}, "Antrean melayani yang datang pertama; tumpukan mengambil yang paling akhir diletakkan.", "Siapa yang diambil lebih dulu: yang pertama atau yang terakhir datang?")

# ---------------------------------------------------------------- perangkat
t = M.topik(
    "perangkat", 7, "Perangkat Komputer",
    "Komputer balai desa lambat sekali. Ada yang bilang virus, ada yang bilang tikusnya kurang gemuk.",
    ("CPU Bukan Kotaknya", "CPU adalah chip pemroses di dalam komputer. Kotaknya disebut casing."),
    "Sistem komputer: perangkat keras, perangkat lunak, dan interaksinya",
    dict(title="Bagian-Bagian yang Bekerja Sama",
         intro="Kamu menyentuh ikon, dan dalam sekejap aplikasi terbuka. Di balik sentuhan itu, data melewati perangkat masukan, memori, dan prosesor.",
         points=["Perangkat masukan mengirim data (papan ketik, mikrofon, sensor); perangkat keluaran menampilkan hasil (layar, speaker, printer).",
                 "CPU memproses instruksi. RAM menyimpan data sementara selama dipakai dan hilang saat daya mati.",
                 "Penyimpanan (SSD, hard disk, kartu memori) menyimpan data secara permanen.",
                 "Sistem operasi mengelola perangkat keras dan menjalankan aplikasi.",
                 "Satuan data: 8 bit = 1 byte; dalam bab ini 1 KB = 1.000 byte, 1 MB = 1.000 KB, 1 GB = 1.000 MB, kecuali disebut lain."],
         example="Foto 4 MB dan ruang kosong 2 GB: 2.000 : 4 = 500 foto.",
         real_life="Memilih HP sesuai kebutuhan: RAM untuk membuka banyak aplikasi, penyimpanan untuk foto dan video.",
         misconception="Menghapus foto dikira menambah RAM. Yang bertambah adalah ruang penyimpanan, bukan RAM."))
t.classify(1, "Perangkat masukan atau keluaran?", {"Masukan": ["papan ketik", "mikrofon", "pemindai"], "Keluaran": ["speaker", "printer", "proyektor"]}, "Masukan memberi data ke komputer; keluaran menyampaikan hasil kepada pengguna.", "Data mengalir ke komputer atau dari komputer?")
t.mc(1, "Bagian yang memproses instruksi dan disebut 'otak' komputer adalah …", ["CPU", "RAM", "monitor", "hard disk"], "CPU mengambil, menerjemahkan, dan menjalankan instruksi.", "Bukan tempat menyimpan, bukan pula alat menampilkan.")
t.match(1, "Pasangkan komponen dengan tugasnya.", [("RAM", "menyimpan data sementara saat bekerja"), ("SSD", "menyimpan berkas secara permanen"), ("CPU", "memproses instruksi"), ("sistem operasi", "mengatur perangkat dan aplikasi")], "RAM seperti meja kerja, SSD seperti lemari, CPU seperti pekerjanya.", "Bayangkan meja, lemari, dan pekerja.")
t.tf(1, "Isi RAM hilang ketika komputer dimatikan.", True, "RAM bersifat sementara (volatil). Karena itu pekerjaan harus disimpan ke penyimpanan.", "Mengapa pekerjaan yang belum disimpan lenyap saat listrik padam?")
t.tf(2, "Layar sentuh berperan sebagai perangkat masukan sekaligus keluaran.", True, "Layarnya menampilkan gambar dan sekaligus menerima sentuhan.", "Apa saja yang bisa dilakukan layar HP-mu?")
t.classify(2, "Sistem operasi, aplikasi, atau perangkat keras?", {"Perangkat keras": ["kamera", "baterai"], "Sistem operasi": ["pengelola berkas, memori, dan aplikasi"], "Aplikasi": ["pengolah kata", "peramban web", "pemutar musik"]}, "Perangkat keras bisa disentuh; sistem operasi mengelola; aplikasi mengerjakan tugas tertentu.", "Bisakah benda itu disentuh? Bila tidak, tugasnya umum atau khusus?")
t.angka(1, "Berapa bit dalam 6 byte?", 48, "bit", "1 byte = 8 bit, jadi 6 × 8 = 48 bit.", "Satu byte terdiri atas delapan bit.", cek="6*8")
S = "HP Raka: ruang penyimpanan kosong 6 GB. Satu foto 4 MB, satu menit video 120 MB. (1 GB = 1.000 MB)"
t.angka(1, "Berapa foto yang muat bila hanya dipakai untuk foto?", 1500, "foto", "6.000 MB : 4 MB = 1.500 foto.", "Ubah GB ke MB.", cek="6*1000/4", stim=S)
t.mc(2, "Berapa menit video paling lama yang bisa direkam?", pilih(50, 20, 720, 500, f=lambda x: n(x) + " menit"), "6 GB = 6.000 MB, jadi 6.000 : 120 = 50 menit.", "Bagi ruang kosong dengan ukuran video per menit.", cek="6000/120", stim=S)
t.angka(3, "Setelah merekam 30 menit video, berapa foto lagi yang masih muat?", 600, "foto", "30 × 120 = 3.600 MB. Sisa 2.400 MB : 4 = 600 foto.", "Hitung sisa ruang setelah video.", cek="(6000-30*120)/4", stim=S)
S = "Tiga laptop untuk balai desa\nLaptop | RAM | Penyimpanan | Harga\nA | 4 GB | HDD 500 GB | 4 juta\nB | 8 GB | SSD 256 GB | 5 juta\nC | 16 GB | SSD 1 TB | 11 juta\nKebutuhan: surat, lembar kerja, rapat daring. Anggaran 6 juta."
t.mc(2, "Pilihan yang paling sesuai adalah …", ["B", "A", "C", "A atau C"], "B memenuhi kebutuhan, lebih gesit karena SSD dan RAM 8 GB, dan masuk anggaran. C melebihi anggaran.", "Coret dulu yang melewati anggaran.", stim=S)
t.mc(3, "Alasan 'C pasti pilihan terbaik karena angkanya paling besar' lemah karena …", ["mengabaikan kebutuhan dan anggaran", "RAM besar membuat laptop lebih lambat", "SSD tidak bisa menyimpan surat", "harga tidak pernah perlu dipertimbangkan"], "Spesifikasi terbaik adalah yang cukup untuk kebutuhan dengan biaya wajar.", "Baca lagi baris terakhir data.", stim=S)
t.mc(1, "Perangkat lunak yang pertama kali harus berjalan agar aplikasi lain bisa dipakai adalah …", ["sistem operasi", "pengolah gambar", "pemutar video", "permainan"], "Sistem operasi menyediakan layanan dasar bagi semua aplikasi.", "Perangkat lunak ini muncul saat komputer dinyalakan.")
t.urut(1, "Susun aliran kerja saat kamu mengetik huruf dan huruf itu tampil.", ["Jari menekan tombol papan ketik", "Papan ketik mengirim kode ke komputer", "CPU memproses kode itu", "Layar menampilkan huruf"], "Alurnya masukan, proses, keluaran.", "Masukan – proses – keluaran.")
t.sort(2, "Ukuran lima berkas dalam KB adalah 2000, 350, 15000, 8, dan 720. Urutkan dari yang terkecil.", [2000, 350, 15000, 8, 720], "8; 350; 720; 2.000 (2 MB); 15.000 (15 MB).", "Satuannya sama, bandingkan angkanya.")
t.fill(1, "Berkas bernama tugas.pdf memiliki ekstensi ___.", [".pdf", "tugas", "tugas.", "pdf.tugas"], "Ekstensi adalah bagian setelah titik terakhir; ia memberi tahu jenis berkasnya.", "Lihat bagian setelah titik.")
S = "Komputer balai desa: menyala normal, tetapi sangat lambat saat membuka 12 aplikasi sekaligus. RAM terpakai 97%, penyimpanan terpakai 40%."
t.mc(2, "Penyebab yang paling mungkin adalah …", ["RAM hampir penuh", "penyimpanan hampir penuh", "layar terlalu besar", "papan ketiknya rusak"], "Bila RAM penuh, sistem memindahkan data ke penyimpanan yang lebih lambat.", "Angka mana yang mendekati batasnya?", stim=S)
t.mc(2, "Langkah pertama yang paling mudah dan gratis adalah …", ["menutup aplikasi yang tidak dipakai", "membeli komputer baru", "menghapus sistem operasi lalu memasangnya lagi", "mengganti monitor"], "Menutup aplikasi membebaskan RAM. Mulailah dari solusi yang sederhana sebelum membeli sesuatu.", "Apa yang memakan RAM?", stim=S)
t.tf(3, "Menghapus 100 GB video dari penyimpanan akan menurunkan pemakaian RAM dari 97%.", False, "Video yang tidak dibuka tidak berada di RAM. Penyimpanan dan RAM adalah dua tempat berbeda.", "Apakah video yang tersimpan memakai meja kerja atau lemari?", stim=S)
t.mc(1, "Port HDMI pada laptop biasanya dipakai untuk …", ["menyambungkan ke proyektor", "mengisi daya baterai", "menyambungkan kabel jaringan", "memasukkan kartu SIM"], "HDMI membawa gambar dan suara digital ke layar.", "Port ini sering dipakai saat presentasi.")
t.mc(3, "Mesin cuci otomatis juga memiliki sistem komputer. Yang berperan sebagai perangkat masukan adalah …", ["tombol dan sensor air", "motor pemutar tabung", "lampu penanda selesai", "bunyi bel di akhir"], "Tombol dan sensor memberi data ke pengendali; motor, lampu, dan bel adalah keluarannya.", "Bagian mana yang memberi informasi ke pengendali?")
t.mc(2, "Sebelum mencabut flashdisk, kita memilih 'keluarkan dengan aman' agar …", ["penulisan datanya tuntas", "flashdisk tidak menularkan listrik", "kapasitas flashdisk bertambah", "semua berkas terhapus otomatis"], "Sistem kadang menunda penulisan. Mencabut tiba-tiba dapat memutus proses itu.", "Apa yang mungkin masih berlangsung tanpa terlihat?")
t.mc(1, "Berkas foto liburan sebaiknya disimpan di …", ["SSD atau kartu memori", "RAM", "CPU", "kartu suara (sound card)"], "Penyimpanan permanen tetap menyimpan data walaupun daya dimatikan.", "Tempat mana yang isinya tetap ada saat perangkat mati?")
t.mc(3, "Sebuah jam pintar mengukur detak jantung lalu bergetar bila terlalu cepat. Urutan masukan–proses–keluarannya adalah …", ["sensor – prosesor – motor getar", "motor getar – sensor – prosesor", "prosesor – motor getar – sensor", "sensor – motor getar – prosesor"], "Sensor memberi data, prosesor membandingkannya dengan batas, motor getar menyampaikan hasilnya.", "Siapa yang pertama kali mendapat data dari tubuh?")

# ---------------------------------------------------------------- algoritma dasar
t = M.topik(
    "algoritma_dasar", 7, "Algoritma Dasar",
    "Robot penyiram kebun menabrak pagar. Bukan salah robotnya: ia hanya menuruti perintahmu.",
    ("Dari Nama Orang", "Kata algoritma berasal dari nama Al-Khwarizmi, matematikawan abad ke-9."),
    "Algoritma & pemrograman: urutan, percabangan, perulangan, dan penelusuran",
    dict(title="Perintah yang Tidak Bisa Disalahpahami",
         intro="Bilang 'masak nasi' pada manusia, ia mengerti. Bilang begitu pada robot, ia diam. Robot butuh langkah yang jelas dan urut.",
         points=["Algoritma adalah langkah logis yang jelas, berurutan, dan ada akhirnya.",
                 "Urutan: langkah dikerjakan satu per satu dari atas ke bawah.",
                 "Percabangan: jika syarat benar kerjakan A, jika tidak kerjakan B.",
                 "Perulangan: mengulang langkah sebanyak n kali atau selama syarat terpenuhi.",
                 "Menelusuri (tracing) berarti menjalankan langkah di kertas untuk menemukan kesalahan (bug).",
                 "Pada bagan alir, belah ketupat berarti keputusan dan jajar genjang berarti masukan/keluaran."],
         example="ulangi 4 kali: maju 5 langkah, belok kanan 90°. Hasilnya robot menggambar persegi dan kembali ke titik awal.",
         real_life="Resep masakan, petunjuk arah, dan lampu lalu lintas berjalan dengan algoritma.",
         misconception="Mengira komputer akan 'mengerti maksud kita'. Komputer menjalankan persis yang tertulis, termasuk kesalahannya."))
t.urut(1, "Susun algoritma mengirim surel: penerima dulu, lalu isi, lalu lampiran.", ["Buka aplikasi surel", "Tulis alamat penerima dan subjek", "Tulis isi pesan", "Lampirkan berkas", "Periksa kembali", "Tekan kirim"], "Pemeriksaan dilakukan sebelum dikirim karena surel yang terkirim sulit ditarik kembali.", "Langkah apa yang harus dilakukan tepat sebelum mengirim?")
t.mc(1, "Struktur 'jika hujan maka bawa payung, jika tidak maka pakai topi' adalah …", ["percabangan", "perulangan", "urutan", "variabel"], "Ada syarat yang menentukan langkah mana yang dikerjakan.", "Perhatikan kata 'jika'.")
t.match(1, "Pasangkan simbol bagan alir dengan artinya.", [("oval", "mulai atau selesai"), ("persegi panjang", "proses"), ("belah ketupat", "keputusan"), ("jajar genjang", "masukan atau keluaran")], "Simbol baku membuat bagan alir mudah dibaca siapa saja.", "Simbol mana yang punya dua jalan keluar?")
t.classify(1, "Urutan, percabangan, atau perulangan?", {"Urutan": ["cuci beras, lalu masak"], "Percabangan": ["jika nilai < 75 ikut remedial", "bila baterai < 20% nyalakan mode hemat"], "Perulangan": ["aduk 10 kali", "siram selama tanah kering"]}, "Percabangan memilih jalan, perulangan mengulang langkah, urutan hanya berjalan berurutan.", "Adakah syarat? Adakah pengulangan?")
t.tf(1, "Dua algoritma berbeda dapat menghasilkan jawaban yang sama.", True, "Misalnya menjumlahkan 1 sampai 10 satu per satu atau dengan rumus. Yang satu bisa lebih cepat.", "Apakah hanya ada satu jalan dari rumah ke sekolah?")
S = "Robot penyiram menjalankan:\nair ← 10\nulangi 3 kali:\n    air ← air − 2\ntampilkan air"
t.angka(1, "Berapa angka yang ditampilkan?", 4, "", "10 → 8 → 6 → 4 setelah tiga kali dikurangi 2.", "Catat nilai air setiap putaran.", cek="10-3*2", stim=S)
t.mc(2, "Bila 'ulangi 3 kali' diganti 'ulangi selama air > 0', berapa kali robot menyiram?", pilih(5, 4, 3, 10, f=lambda x: n(x) + " kali"), "10, 8, 6, 4, 2, 0: berhenti setelah 5 kali karena 0 tidak lebih dari 0.", "Kapan syaratnya tidak lagi benar?", cek="10/2", stim=S)
t.tf(3, "Bila syaratnya 'ulangi selama air ≠ 0' dan air mula-mula 9, robot tidak pernah berhenti.", True, "9, 7, 5, 3, 1, −1, … tidak pernah tepat 0, jadi terjadi perulangan tanpa akhir.", "Apakah 9 yang terus dikurangi 2 pernah tepat menjadi 0?", stim=S)
S = "Harga tiket museum desa:\njika umur < 6 maka harga ← 0\njika tidak, jika umur < 18 maka harga ← 5.000\njika tidak maka harga ← 10.000"
t.angka(1, "Berapa rupiah tiket untuk pengunjung berumur 13 tahun?", 5000, "rupiah", "13 tidak kurang dari 6, tetapi kurang dari 18, jadi 5.000 rupiah.", "Periksa syaratnya dari atas.", cek="0 if 13<6 else (5000 if 13<18 else 10000)", stim=S)
t.mc(2, "Berapa harga tiket untuk pengunjung yang tepat berumur 18 tahun?", ["Rp10.000", "Rp5.000", "Rp0", "Rp15.000"], "18 < 18 bernilai salah, sehingga masuk ke bagian terakhir.", "Apakah 18 kurang dari 18?", stim=S)
t.angka(3, "Satu keluarga berumur 42, 39, 15, 7, dan 4 tahun. Berapa rupiah total tiketnya?", 30000, "rupiah", "10.000 + 10.000 + 5.000 + 5.000 + 0 = 30.000 rupiah.", "Tentukan harga tiap orang satu per satu.", cek="10000+10000+5000+5000+0", stim=S)
t.fill(1, "Kesalahan pada program yang menyebabkan hasil tidak sesuai harapan disebut ___.", ["bug", "loop", "input", "cloud"], "Mencari dan memperbaiki bug disebut debugging.", "Artinya 'serangga' dalam bahasa Inggris.")
t.mc(2, "Robot diperintah: ulangi 4 kali (maju 3, belok kanan 90°). Bentuk lintasannya adalah …", ["persegi", "segitiga", "garis lurus", "lingkaran"], "Empat sisi sama panjang dengan belokan 90° membentuk persegi.", "Gambarlah langkah robot di kertas berpetak.")
t.angka(2, "Untuk menggambar segitiga sama sisi, robot mengulang 3 kali: maju, lalu belok sebesar berapa derajat?", 120, "°", "Belokan total satu putaran 360°. 360 : 3 = 120°, bukan 60°.", "Jumlah semua belokan robot harus satu putaran penuh.", cek="360/3")
S = "Resep teh dari Raka:\n1. Tunggu, lalu angkat kantong teh\n2. Minum tehnya\n3. Tuang air mendidih ke gelas berisi kantong teh\n4. Didihkan air"
t.urut(1, "Perbaiki urutannya.", ["Didihkan air", "Tuang air mendidih ke gelas berisi kantong teh", "Tunggu, lalu angkat kantong teh", "Minum tehnya"], "Langkahnya lengkap tetapi salah urut. Algoritma yang benar bergantung pada urutan.", "Apa yang harus panas lebih dulu?", stim=S)
t.mc(2, "Bagi robot, langkah 'tunggu, lalu angkat kantong teh' masih bermasalah karena …", ["lama menunggunya tidak jelas", "terlalu panjang untuk dibaca", "tidak memakai bahasa Inggris", "teh tidak bisa diangkat robot"], "Algoritma harus tidak ambigu, misalnya 'tunggu 3 menit'.", "Kapan robot tahu waktunya mengangkat?", stim=S)
t.sort(2, "Sebuah algoritma menukar dua angka bersebelahan yang salah urut sampai semua terurut naik. Susun hasil akhirnya.", [7, 2, 9, 4, 1], "Pengurutan gelembung akhirnya menghasilkan 1, 2, 4, 7, 9.", "Hasil akhirnya terurut dari kecil ke besar.")
t.mc(3, "Buku disusun menurut abjad. Cara tercepat menemukan 'Laut Biru' di antara 1.000 buku adalah …", ["buka bagian tengah, lalu pilih separuh yang mungkin", "periksa satu per satu dari buku pertama", "periksa satu per satu dari buku terakhir", "ambil buku secara acak berulang-ulang sampai ketemu"], "Pencarian biner membagi dua tiap langkah: 1.000 buku cukup sekitar 10 langkah.", "Manfaatkan kenyataan bahwa bukunya sudah terurut.")
t.angka(3, "Dengan pencarian biner, berapa langkah paling banyak untuk menemukan satu nama di antara 63 nama terurut?", 6, "langkah", "Sisa kandidat 63 → 31 → 15 → 7 → 3 → 1, jadi paling banyak 6 kali memeriksa nama tengah.", "Setelah tiap pemeriksaan, tersisa sekitar separuhnya.", cek="len([63,31,15,7,3,1])")
t.tf(2, "Algoritma yang baik harus memiliki akhir.", True, "Langkah yang tidak pernah berhenti tidak memberikan hasil. Karena itu perulangan memerlukan syarat berhenti.", "Bagaimana kamu tahu jawabannya bila prosesnya tak pernah selesai?")
S = "Telusuri:\na ← 5\nb ← 8\njika a < b maka a ← a + b\nb ← a − b\ntampilkan a dan b"
t.mc(3, "Yang ditampilkan adalah …", ["13 dan 5", "5 dan 8", "13 dan 8", "8 dan 5"], "5 < 8 benar, jadi a = 13. Lalu b = 13 − 8 = 5.", "Gunakan nilai a yang sudah berubah untuk baris berikutnya.", stim=S)
t.mc(1, "Variabel dalam program dapat dibayangkan sebagai …", ["kotak berlabel yang berisi nilai", "gambar yang tidak bisa diubah", "kabel penghubung printer", "nama lain untuk layar"], "Variabel menyimpan nilai yang bisa dibaca dan diubah selama program berjalan.", "Pikirkan skor permainan: ada namanya, dan nilainya bisa berubah.")
t.mc(1, "Menjalankan langkah program di kertas untuk memeriksa hasilnya disebut …", ["menelusuri (tracing)", "mengunduh (downloading)", "mengompres", "mengenkripsi"], "Dengan mencatat nilai variabel tiap langkah, letak kesalahan mudah ditemukan.", "Seperti mengikuti jejak langkah demi langkah.")
t.mc(2, "Lampu taman harus menyala bila gelap DAN ada orang. Dalam keadaan mana lampu menyala?", ["malam, ada pejalan kaki", "malam, taman kosong", "siang, ada pejalan kaki", "siang, taman kosong"], "Kata DAN menuntut kedua syarat terpenuhi bersamaan.", "Kedua syaratnya harus benar.")
t.tf(1, "Menukar urutan langkah dalam algoritma tidak pernah mengubah hasilnya.", False, "Memakai sepatu lalu kaus kaki jelas berbeda hasilnya dengan urutan sebaliknya. Banyak langkah bergantung pada langkah sebelumnya.", "Coba tukar langkah 'memakai kaus kaki' dan 'memakai sepatu'.")

# =========================================================== KELAS 8 ===========================================
# ---------------------------------------------------------------- spreadsheet
t = M.topik(
    "data_spreadsheet", 8, "Data dan Lembar Kerja",
    "Buku catatan pelelangan basah kena ombak. Pak Darto minta datanya dipindah ke lembar kerja yang bisa menghitung sendiri.",
    ("Alamat Sel", "Sel B3 berarti kolom B baris 3. Kolom memakai huruf dan baris memakai angka."),
    "Analisis data: rumus, fungsi, pengurutan, penyaringan, dan grafik di lembar kerja",
    dict(title="Tabel yang Bisa Menghitung",
         intro="Ubah satu harga dan semua total ikut berubah. Di buku tulis kamu perlu penghapus; di lembar kerja cukup satu rumus.",
         points=["Sel memiliki alamat kolom–baris, misalnya C5. Rentang ditulis C2:C6.",
                 "Rumus diawali tanda sama dengan: =B2*C2.",
                 "Fungsi umum: SUM (jumlah), AVERAGE (rata-rata), MAX, MIN, COUNT, dan IF. Dalam bab ini pemisah argumen memakai titik koma.",
                 "Alamat relatif berubah saat disalin; tanda $ menguncinya: $B$1.",
                 "Mengurutkan (sort) menata baris; menyaring (filter) menyembunyikan baris yang tidak memenuhi syarat tanpa menghapusnya.",
                 "COUNTIF dan SUMIF menghitung atau menjumlahkan data yang memenuhi syarat."],
         example="B2:B4 berisi 10, 20, 30. =SUM(B2:B4) menghasilkan 60 dan =AVERAGE(B2:B4) menghasilkan 20.",
         real_life="Kas kelas, stok koperasi, rekap nilai, dan jadwal piket.",
         misconception="Mengetik hasil hitungan sebagai angka biasa. Saat datanya berubah, angka itu tidak ikut berubah."))
S = "Lembar kerja pelelangan\n | A | B | C | D\n1 | Ikan | Berat (kg) | Harga/kg | Total\n2 | Tongkol | 10 | 30.000 | ?\n3 | Kembung | 15 | 24.000 | ?\n4 | Kakap | 4 | 70.000 | ?"
t.mc(1, "Rumus yang tepat di sel D2 adalah …", ["=B2*C2", "=B2+C2", "B2*C2", "=A2*C2"], "Total = berat × harga. Tanpa tanda sama dengan, tulisan itu dianggap teks.", "Rumus diawali tanda apa?", stim=S)
t.angka(1, "Berapa hasil di sel D3?", 360000, "", "D3 = B3*C3: 15 × 24.000 = 360.000.", "Kalikan isi kolom B dan C pada baris yang sama.", cek="15*24000", stim=S)
t.angka(2, "Berapa hasil =SUM(B2:B4)?", 29, "", "10 + 15 + 4 = 29 kg, jumlah isi sel B2 sampai B4.", "Titik dua berarti 'sampai dengan'.", cek="10+15+4", stim=S)
t.mc(2, "Sel D2 diisi rumus =B2*C2, lalu disalin ke D4. Rumus di D4 menjadi …", ["=B4*C4", "=B2*C2", "=B3*C3", "=D4*C4"], "Alamat relatif mengikuti pergeseran dua baris ke bawah.", "Berapa baris rumus itu berpindah?", stim=S)
t.mc(3, "Setelah diurutkan dari Total terbesar, urutan ikannya adalah …", ["Kembung, Tongkol, Kakap", "Kakap, Tongkol, Kembung", "Tongkol, Kembung, Kakap", "Kembung, Kakap, Tongkol"], "Kembung 360.000, Tongkol 300.000, Kakap 280.000. Harga per kg tertinggi belum tentu total tertinggi.", "Hitung totalnya dulu, jangan mengurutkan harga per kg.", stim=S)
t.match(1, "Pasangkan fungsi dengan kegunaannya.", [("SUM", "menjumlahkan"), ("AVERAGE", "mencari rata-rata"), ("MAX", "mencari nilai terbesar"), ("COUNT", "menghitung banyak sel berisi angka")], "Nama fungsi berasal dari kata bahasa Inggris yang menggambarkan tugasnya.", "Terjemahkan namanya.")
t.tf(1, "Sel C5 terletak pada kolom C dan baris 5.", True, "Huruf menunjukkan kolom, angka menunjukkan baris.", "Huruf untuk kolom atau baris?")
t.tf(2, "Menyaring (filter) data akan menghapus baris yang tidak ditampilkan.", False, "Baris itu hanya disembunyikan dan muncul lagi saat saringan dilepas.", "Apakah datanya kembali saat saringan dilepas?")
t.classify(1, "Teks yang benar sebagai rumus atau bukan?", {"Rumus sah": ["=A1+A2", "=SUM(B1:B9)", "=C3/2"], "Bukan rumus": ["A1+A2", "SUM(B1:B9)", "C3 dibagi 2"]}, "Lembar kerja mengenali rumus dari tanda sama dengan di awal.", "Perhatikan karakter pertamanya.")
S = "Kas kelas (ribu rupiah), kolom B: B2 = 50, B3 = 35, B4 = 60, B5 = 35, B6 = 20"
t.angka(1, "Berapa hasil =AVERAGE(B2:B6)?", 40, "", "(50 + 35 + 60 + 35 + 20) : 5 = 200 : 5 = 40.", "Jumlahkan lima sel, lalu bagi lima.", cek="(50+35+60+35+20)/5", stim=S)
t.angka(2, "Berapa hasil =MAX(B2:B6)-MIN(B2:B6)?", 40, "", "MAX = 60 dan MIN = 20, sehingga 60 − 20 = 40.", "Cari nilai terbesar dan terkecil.", cek="60-20", stim=S)
t.angka(3, "Berapa hasil =COUNTIF(B2:B6;\">=35\")?", 4, "", "Yang memenuhi: 50, 35, 60, 35, yaitu 4 sel.", "Hitung selnya, bukan jumlah uangnya. Angka 35 ikut dihitung.", cek="len([x for x in [50,35,60,35,20] if x>=35])", stim=S)
t.mc(2, "Rumus =IF(B2>=75;\"Tuntas\";\"Remedial\") dengan B2 = 75 menghasilkan …", ["Tuntas", "Remedial", "75", "TRUE"], "75 ≥ 75 benar, sehingga bagian pertama yang ditampilkan.", "Apakah 75 termasuk 'lebih dari atau sama dengan 75'?")
S = "Sel B1 berisi kurs 16.000. Kolom A3:A5 berisi harga dolar 2, 5, 10. Di B3 ditulis =A3*B1 lalu disalin ke B4 dan B5. Hasil B4 dan B5 salah."
t.mc(3, "Penyebab dan perbaikannya adalah …", ["alamat B1 ikut bergeser; tulis =A3*$B$1", "tanda * salah; ganti menjadi +", "A3 harus dikunci; tulis =$A$3*B1", "kurs harus diketik sebagai teks"], "Saat disalin ke bawah, B1 menjadi B2 dan B3. Tanda $ menguncinya agar tetap menunjuk kurs.", "Sel mana yang seharusnya tetap untuk semua baris?", stim=S)
t.angka(2, "Setelah diperbaiki, berapa hasil di B5?", 160000, "", "10 × 16.000 = 160.000 pada baris kelima.", "Kalikan harga dolar pada baris 5 dengan kurs.", cek="10*16000", stim=S)
t.fill(1, "Kelompok sel dari A1 sampai A10 ditulis ___.", ["A1:A10", "A1-A10", "A1+A10", "A(1,10)"], "Titik dua menandai rentang dari sel awal sampai sel akhir.", "Tanda bacanya sama dengan yang dipakai pada fungsi SUM.")
t.urut(1, "Susun langkah membuat grafik dari data.", ["Masukkan data dengan judul kolom", "Blok data yang akan digambar", "Pilih menu sisipkan grafik", "Pilih jenis grafik yang sesuai", "Tambahkan judul dan label sumbu"], "Program perlu tahu data mana yang dipakai sebelum menggambar grafik.", "Apa yang harus dipilih sebelum menyisipkan grafik?")
t.sort(1, "Kolom stok diurutkan dari terbesar ke terkecil (Z→A). Susun hasilnya.", [12, 45, 7, 30, 21], "Hasil urutan menurun: 45, 30, 21, 12, 7.", "Urutan menurun dimulai dari yang terbesar.", desc=True)
t.mc(1, "Untuk melihat perubahan hasil tangkapan selama 12 bulan, grafik yang paling cocok adalah …", ["garis", "lingkaran", "batang bertumpuk tanpa label", "tabel warna"], "Grafik garis menonjolkan naik-turun terhadap waktu.", "Yang diamati adalah perubahan antarbulan.")
t.mc(2, "Kolom tanggal berisi '3/4/26', '4 Mei 2026', dan 'kemarin'. Masalah utamanya adalah …", ["formatnya tidak seragam sehingga sulit diolah", "tanggal tidak boleh disimpan di lembar kerja", "kolomnya terlalu sempit", "data harus ditulis dengan huruf besar"], "Komputer memerlukan format seragam untuk mengurutkan dan menghitung. 'Kemarin' juga berubah artinya setiap hari.", "Bisakah komputer mengurutkan ketiganya?")
S = "Data tangkapan: kolom A nama nelayan, B jenis ikan, C berat. Pak Darto ingin tahu total berat tongkol saja."
t.mc(2, "Fungsi yang paling tepat adalah …", ["SUMIF", "COUNT", "MAX", "AVERAGE"], "SUMIF menjumlahkan sel yang memenuhi syarat, di sini jenis ikan = tongkol.", "Menjumlahkan dengan syarat.", stim=S)
t.mc(3, "Hasil totalnya terlalu kecil. Ternyata sebagian baris tertulis 'tongkl' dan 'Tongkol kecil'. Pelajaran yang tepat adalah …", ["seragamkan data sebelum menghitung", "ganti SUMIF dengan MAX agar lebih besar", "hapus semua baris yang salah ketik", "tambahkan angka perkiraan ke hasilnya"], "Fungsi hanya mencocokkan teks yang sesuai syarat. Menghapus baris berarti membuang data yang benar-benar ada.", "Mengapa komputer melewatkan baris-baris itu?", stim=S)
t.tf(3, "Rumus =AVERAGE(C2:C5) menghitung sel kosong sebagai nol.", False, "AVERAGE mengabaikan sel kosong. Bila seharusnya nol, angka 0 harus diketik.", "Bandingkan rata-rata 4 dan 6 dengan rata-rata 4, 6, dan 0.")
t.angka(3, "Sel A1 = 4, A2 = A1*3, A3 = A2-A1. Bila A1 diganti menjadi 10, berapa isi A3?", 20, "", "A2 = 30, lalu A3 = 30 − 10 = 20. Semua rumus dihitung ulang otomatis.", "Hitung ulang A2 dulu.", cek="10*3-10")

# ---------------------------------------------------------------- jaringan internet
t = M.topik(
    "jaringan_internet", 8, "Jaringan Komputer dan Internet",
    "Sinyal Teluk Biru putus-nyambung. Mercusuar yang mati ternyata juga menara pemancar.",
    ("Kabel di Dasar Laut", "Sebagian besar data antarbenua dikirim lewat kabel serat optik di dasar laut, bukan lewat satelit."),
    "Jaringan & internet: cara data berpindah, koneksi, dan keamanan dasar",
    dict(title="Perjalanan Sebuah Pesan",
         intro="Kamu mengirim foto ke teman di sebelah. Foto itu mungkin berkeliling ratusan kilometer dulu sebelum sampai di HP-nya.",
         points=["LAN menghubungkan perangkat di area kecil (rumah, sekolah); WAN menghubungkan area luas. Internet adalah jaringan dari banyak jaringan.",
                 "Router meneruskan data antarjaringan; switch menghubungkan perangkat dalam satu jaringan.",
                 "Data dikirim dalam paket-paket kecil yang disusun kembali di tujuan.",
                 "Setiap perangkat memakai alamat IP; DNS menerjemahkan nama situs menjadi alamat IP.",
                 "Internet adalah jaringannya; web adalah salah satu layanannya. HTTPS mengenkripsi data antara peramban dan situs.",
                 "Kecepatan diukur dalam bit per detik (Mbps); ukuran berkas dalam byte. 8 bit = 1 byte."],
         example="Berkas 40 MB = 320 megabit. Pada 16 Mbps waktu unduhnya 320 : 16 = 20 detik.",
         real_life="Memilih paket internet, menata Wi-Fi rumah, dan mengenali situs palsu.",
         misconception="Gembok HTTPS dikira menjamin situsnya jujur. HTTPS hanya mengamankan jalurnya; penipu pun bisa memasangnya."))
t.mc(1, "Jaringan komputer di dalam satu sekolah disebut …", ["LAN", "WAN", "DNS", "URL"], "LAN (Local Area Network) mencakup area kecil seperti satu gedung.", "Huruf pertamanya berarti 'lokal'.")
t.match(1, "Pasangkan istilah dengan tugasnya.", [("router", "meneruskan data antarjaringan"), ("DNS", "menerjemahkan nama situs ke alamat IP"), ("peramban", "menampilkan halaman web"), ("alamat IP", "penanda perangkat di jaringan")], "DNS mirip buku telepon: kamu tahu namanya, ia mencarikan nomornya.", "Bayangkan surat, tukang pos, dan buku alamat.")
t.tf(1, "Internet dan web adalah hal yang sama.", False, "Web adalah salah satu layanan di atas internet. Surel dan panggilan video juga memakai internet.", "Apakah mengirim surel selalu membuka halaman web?")
t.classify(1, "Koneksi kabel atau nirkabel?", {"Kabel": ["serat optik ke rumah", "kabel LAN di laboratorium"], "Nirkabel": ["Wi-Fi", "Bluetooth", "jaringan seluler"]}, "Nirkabel memakai gelombang radio; kabel memakai sinyal listrik atau cahaya.", "Adakah kabel yang menghubungkannya?")
t.urut(2, "Susun kejadian saat membuka sebuah situs.", ["Kamu mengetik alamat situs", "DNS mencari alamat IP-nya", "Peramban mengirim permintaan ke server", "Server mengirim data halaman", "Peramban menampilkan halaman"], "Alamat IP harus diketahui dulu sebelum permintaan dapat dikirim ke server.", "Komputer mengenal nama atau angka?")
S = "Raka mengunduh video pelajaran 90 MB. Kecepatan internetnya 24 Mbps. (1 byte = 8 bit)"
t.angka(2, "Berapa megabit ukuran video itu?", 720, "megabit", "90 × 8 = 720 megabit, sebab tiap byte berisi 8 bit.", "Ubah byte menjadi bit.", cek="90*8", stim=S)
t.angka(2, "Berapa detik waktu unduh tersingkatnya?", 30, "detik", "720 megabit : 24 Mbps = 30 detik.", "Samakan satuannya dulu, baru bagi.", cek="90*8/24", stim=S)
t.mc(3, "Kenyataannya butuh 80 detik. Penjelasan yang paling mungkin adalah …", ["jaringan dipakai bersama perangkat lain", "ukuran video bertambah saat diunduh", "1 byte berubah menjadi 3 bit", "video selalu diunduh dua kali"], "Kecepatan paket adalah batas atas. Pemakaian bersama, jarak ke router, dan server yang sibuk memperlambatnya.", "Apakah 24 Mbps hanya dipakai Raka?", stim=S)
S = "Wi-Fi balai nelayan\nLokasi | Sinyal\ndekat router | sangat kuat\nruang rapat (1 dinding) | kuat\ngudang es (3 dinding beton) | sangat lemah"
t.mc(2, "Cara paling tepat memperbaiki sinyal di gudang es adalah …", ["memindahkan router ke tengah", "mengganti nama Wi-Fi", "menaikkan kecerahan layar HP", "mematikan router selama jam kerja"], "Dinding beton melemahkan gelombang radio. Posisi tengah atau titik akses tambahan mengurangi halangan.", "Apa yang menghalangi gelombang?", stim=S)
t.tf(2, "Dari data itu, jumlah dan bahan dinding memengaruhi kekuatan sinyal.", True, "Sinyal menurun dari tanpa dinding, satu dinding, sampai tiga dinding beton.", "Bandingkan ketiga lokasi.", stim=S)
t.mc(1, "Data yang dikirim lewat internet dipecah menjadi bagian kecil yang disebut …", ["paket", "piksel", "sel", "folder"], "Paket bisa menempuh jalur berbeda lalu disusun kembali di tujuan. Bila satu hilang, hanya itu yang dikirim ulang.", "Seperti kiriman barang.")
t.mc(3, "Mengapa berkas besar dikirim sebagai banyak paket, bukan sekaligus?", ["Bila ada yang rusak cukup paket itu yang dikirim ulang", "Agar berkasnya menjadi lebih besar", "Karena komputer hanya mengenal satu paket sehari", "Agar penerima tidak perlu menyusunnya"], "Paket juga memungkinkan banyak pengguna berbagi jalur secara bergantian.", "Apa kerugiannya bila kiriman 1 GB gagal di detik terakhir?")
t.fill(1, "Alamat seperti https://contoh.sch.id/jadwal disebut ___.", ["URL", "DNS", "LAN", "RAM"], "URL menunjukkan protokol, nama domain, dan letak halamannya.", "Singkatan tiga huruf untuk alamat halaman web.")
S = "Pesan yang diterima Bu Marni: 'Akun bank Anda diblokir! Klik http://bank-aman.login-verif.xyz dalam 10 menit dan masukkan PIN.'"
t.mc(1, "Pesan ini paling mungkin adalah …", ["phishing", "pembaruan sistem", "iklan resmi bank", "cadangan data"], "Mendesak, meminta PIN, dan memakai alamat aneh adalah ciri phishing. Bank tidak pernah meminta PIN.", "Apa yang diminta pesan itu?", stim=S)
t.mc(2, "Tindakan pertama yang tepat adalah …", ["menghubungi bank lewat nomor resminya", "mengeklik tautan tetapi mengisi PIN palsu", "meneruskan pesan itu ke semua kontak", "membalas dan meminta tambahan waktu"], "Periksa lewat saluran resmi yang kamu cari sendiri, bukan lewat tautan pada pesan.", "Bagaimana memeriksa kebenarannya tanpa memakai tautan itu?", stim=S)
t.tf(3, "Seandainya tautan itu diawali https, berarti situsnya pasti milik bank.", False, "HTTPS hanya berarti jalurnya terenkripsi. Pemilik situs tetap harus diperiksa dari nama domainnya.", "Apa yang sebenarnya dijamin oleh HTTPS?", stim=S)
t.classify(2, "Aman atau berisiko dilakukan di Wi-Fi umum tanpa kata sandi?", {"Relatif aman": ["membaca berita", "melihat prakiraan cuaca"], "Berisiko": ["memasukkan PIN perbankan", "masuk ke akun dari situs tanpa https", "berbagi folder tugas tanpa kata sandi"]}, "Di jaringan terbuka, orang lain bisa mencoba menyadap data yang tidak terenkripsi.", "Apakah ada data rahasia yang dikirim?")
t.sort(1, "Kecepatan lima paket internet (Mbps). Urutkan dari yang tercepat.", [20, 100, 10, 50, 30], "100, 50, 30, 20, 10 Mbps. Angka lebih besar berarti lebih banyak bit tiap detik.", "Mbps lebih besar berarti lebih cepat.", desc=True)
t.angka(1, "Paket data 12 GB dipakai rata-rata 400 MB per hari. Berapa hari paket itu cukup? (1 GB = 1.000 MB)", 30, "hari", "12.000 : 400 = 30 hari pemakaian.", "Ubah GB ke MB lebih dulu.", cek="12*1000/400")
t.mc(1, "Membagikan koneksi internet HP ke laptop disebut …", ["tethering", "phishing", "hosting", "routing"], "Pada tethering, HP berperan sebagai pemancar jaringan bagi perangkat lain.", "HP berubah menjadi hotspot.")
t.mc(2, "Alamat kampus di Indonesia biasanya berakhiran …", [".ac.id", ".go.id", ".sch.id", ".mil.id"], ".ac.id untuk perguruan tinggi, .sch.id sekolah, .go.id pemerintah, .mil.id militer.", "Pilihan lain dipakai sekolah, kantor pemerintah, dan militer.")
t.mc(3, "Satu kabel laut putus akibat jangkar, tetapi internet hanya melambat. Mengapa tidak mati total?", ["Data dialihkan lewat jalur lain", "Kabel laut tidak pernah dipakai internet", "Router menyimpan seluruh isi internet", "Data kembali dikirim lewat pos"], "Internet dirancang memiliki banyak jalur; router mencari rute yang masih tersedia.", "Apa keuntungan jaringan yang bercabang banyak?")
t.tf(1, "Mode pesawat memutus koneksi nirkabel pada HP.", True, "Seluler, Wi-Fi, dan Bluetooth dimatikan, walaupun Wi-Fi dan Bluetooth bisa dinyalakan lagi secara terpisah.", "Mengapa mode ini diminta di dalam pesawat?")
t.mc(2, "Nama Wi-Fi 'Balai_Nelayan' dan 'Balai_Nelayan_GRATIS' sama-sama muncul. Sikap yang tepat adalah …", ["bertanya kepada petugas mana yang resmi", "memilih yang bertuliskan gratis", "menyambung ke keduanya bergantian", "memilih yang sinyalnya paling kuat"], "Penipu bisa membuat Wi-Fi tiruan dengan nama mirip untuk menyadap data.", "Siapa yang tahu jaringan resminya?", stim="Naya hendak mengunggah laporan tangkapan di balai nelayan. Di layar HP-nya muncul dua nama jaringan yang mirip, dan keduanya tanpa kata sandi.")

# ---------------------------------------------------------------- algoritma blok
t = M.topik(
    "algoritma_blok", 8, "Pemrograman Blok",
    "Robot kapal harus mengambil sampah laut tanpa menabrak karang. Susun bloknya, lalu lihat ia bergerak.",
    ("Rekor Perulangan", "Satu blok 'ulangi 100' menggantikan 100 baris perintah yang sama."),
    "Algoritma & pemrograman: variabel, kondisi, perulangan, dan prosedur",
    dict(title="Menyusun Blok, Menggerakkan Robot",
         intro="Dua puluh blok 'maju' memang jalan, tetapi begitu petanya berubah kamu harus menyusun ulang semuanya. Perulangan dan kondisi membuat programmu cerdas.",
         points=["Variabel menyimpan nilai yang bisa berubah: atur skor menjadi 0, ubah skor sebesar 1.",
                 "Kondisi dibentuk dengan perbandingan (<, >, =) dan operator logika: DAN, ATAU, BUKAN.",
                 "Perulangan: 'ulangi n kali' bila jumlahnya pasti, 'ulangi sampai' bila bergantung pada keadaan.",
                 "Perulangan bersarang: perulangan di dalam perulangan. Banyak langkahnya dikalikan.",
                 "Prosedur (blok buatan sendiri) membungkus langkah agar bisa dipakai berkali-kali.",
                 "Uji program dengan kasus biasa dan kasus tepi, misalnya nol atau batas nilai."],
         example="ulangi 3 { ulangi 4 { maju } belok } → maju dijalankan 3 × 4 = 12 kali.",
         real_life="Game, lampu otomatis, dan mesin penghitung koin.",
         misconception="'Ulangi sampai x' dikira berjalan selama x benar. Justru berhenti saat x menjadi benar."))
t.mc(1, "Blok yang tepat untuk mengulang gerakan tepat 8 kali adalah …", ["ulangi 8 kali", "ulangi selamanya", "jika 8 maka", "tunggu 8 detik"], "Jumlah ulangannya sudah pasti, jadi dipakai perulangan berhitung.", "Jumlah ulangannya diketahui atau tidak?")
t.match(1, "Pasangkan operator dengan kapan hasilnya benar.", [("A DAN B", "kedua-duanya benar"), ("A ATAU B", "paling sedikit satu benar"), ("BUKAN A", "A salah")], "DAN paling ketat, ATAU lebih longgar, BUKAN membalik nilai.", "Coba dengan kalimat 'punya tiket DAN punya kartu'.")
S = "Program robot kapal:\natur sampah menjadi 0\nulangi 5 kali\n    maju 1 petak\n    jika ada sampah maka ubah sampah sebesar 1\nkatakan sampah\nPetak di depan robot: kosong, sampah, sampah, kosong, sampah, sampah"
t.angka(1, "Berapa yang dikatakan robot?", 3, "", "Dalam 5 petak pertama sampah ada di petak 2, 3, dan 5, jadi 3.", "Robot hanya maju lima petak.", cek="sum([0,1,1,0,1])", stim=S)
t.mc(2, "Agar petak ke-6 ikut diperiksa, perubahan paling sederhana adalah …", ["mengganti 5 menjadi 6", "mengatur sampah menjadi 1 di awal", "menghapus blok jika", "menambah blok katakan"], "Jumlah ulangan menentukan banyak petak yang diperiksa.", "Bagian mana yang mengatur jumlah petak?", stim=S)
t.mc(3, "Bila 'atur sampah menjadi 0' diletakkan di dalam perulangan, robot akan mengatakan …", ["1", "0", "3", "5"], "Hitungan dikembalikan ke 0 tiap putaran, sehingga yang tersisa hanya petak ke-5, yaitu 1.", "Apa yang terjadi pada hitungan setiap kali putaran baru dimulai?", stim=S)
t.angka(2, "ulangi 4 { ulangi 6 { maju } belok }. Berapa kali 'maju' dijalankan?", 24, "kali", "Perulangan dalam 6 kali, diulang 4 kali: 4 × 6 = 24 kali.", "Hitung satu putaran luar dulu.", cek="4*6")
t.angka(3, "ulangi 3 { maju; ulangi 2 { belok; maju } }. Berapa kali 'maju' dijalankan seluruhnya?", 9, "kali", "Tiap putaran luar: 1 + 2 = 3 maju. Tiga putaran: 9 kali.", "Hitung 'maju' di luar dan di dalam perulangan kecil.", cek="3*(1+2)")
t.classify(2, "Perulangan berhitung atau perulangan bersyarat?", {"Ulangi n kali": ["memutar gambar 12 kali", "mencetak 30 kartu nama"], "Ulangi sampai": ["maju sampai menyentuh karang", "menebak sampai jawabannya benar", "mengisi air sampai penuh"]}, "Bila jumlahnya tidak diketahui sebelumnya, pakai syarat berhenti.", "Apakah jumlah ulangannya sudah diketahui sejak awal?")
t.tf(1, "Variabel 'skor' dapat berubah nilainya selama permainan berjalan.", True, "Itulah gunanya variabel: menyimpan nilai yang bisa diperbarui.", "Apa yang terjadi pada skor saat kamu mendapat poin?")
t.tf(2, "Jika x = 7, maka 'x > 5 DAN x < 7' bernilai benar.", False, "7 > 5 benar, tetapi 7 < 7 salah. DAN menuntut keduanya benar.", "Periksa kedua syaratnya satu per satu.")
S = "Mesin penghitung koin:\natur total menjadi 0\nulangi sampai tidak ada koin\n    jika koin = 500 maka ubah total sebesar 500\n    jika tidak maka ubah total sebesar 1.000"
t.angka(1, "Koin masuk: 500, 1.000, 500, 1.000, 1.000. Berapa rupiah totalnya?", 4000, "rupiah", "2 × 500 + 3 × 1.000 = 4.000 rupiah.", "Telusuri koinnya satu per satu.", cek="2*500+3*1000", stim=S)
t.mc(3, "Seseorang memasukkan koin 200. Apa yang terjadi?", ["Total bertambah 1.000 karena masuk bagian 'jika tidak'", "Total bertambah 200 karena mesin mengenali nilainya", "Mesin menolak koin itu secara otomatis", "Total berkurang 200 karena koinnya kecil"], "Program menganggap semua koin selain 500 sebagai 1.000. Perlu syarat tambahan untuk 1.000 dan koin lain.", "Bagian mana yang dijalankan bila koin bukan 500?", stim=S)
t.mc(2, "Kasus uji mana yang paling berguna untuk menemukan kelemahan program itu?", ["memasukkan koin selain 500 dan 1.000", "memasukkan dua koin 500", "memasukkan dua koin 1.000", "memasukkan koin 500 lalu 1.000"], "Kasus di luar dugaan perancang paling sering memunculkan kesalahan.", "Masukan apa yang tidak dipikirkan pembuatnya?", stim=S)
t.fill(1, "Kumpulan blok yang diberi nama dan bisa dipanggil berkali-kali disebut ___.", ["prosedur", "variabel", "sensor", "piksel"], "Prosedur membuat program lebih pendek dan mudah diperbaiki di satu tempat.", "Dalam beberapa aplikasi namanya 'blok saya'.")
t.urut(2, "Susun program agar kucing menghitung mundur 3, 2, 1, lalu berkata 'Mulai!'.", ["atur hitung menjadi 3", "ulangi 3 kali: katakan hitung, lalu ubah hitung sebesar −1", "katakan 'Mulai!'"], "Nilai awal diatur sebelum perulangan, dan kata penutup berada setelahnya.", "Variabel harus punya nilai sebelum dipakai.")
t.sort(2, "Program mengatakan nilai x, lalu mengubah x sebesar −4, diulang lima kali. x mula-mula 9. Susun nilai yang diucapkan dari yang pertama.", [1, 9, -7, 5, -3], "9, 5, 1, −3, −7: tiap ulangan berkurang 4.", "Nilai pertama adalah nilai awal x, lalu terus turun.", desc=True)
t.mc(1, "Perintah 'ubah skor sebesar 10' berarti …", ["skor ditambah 10", "skor menjadi tepat 10", "skor dikali 10", "skor ditampilkan 10 kali"], "'Ubah sebesar' menambah ke nilai lama; 'atur menjadi' mengganti nilainya.", "Bedakan 'ubah sebesar' dan 'atur menjadi'.")
S = "Permainan tebak angka 1–100. Program menjawab 'terlalu besar', 'terlalu kecil', atau 'benar'."
t.mc(2, "Tebakan pertama yang terbaik adalah …", ["50", "1", "100", "7"], "Menebak tengah membuang separuh kemungkinan apa pun jawabannya.", "Tebakan mana yang membuang kemungkinan paling banyak?", stim=S)
t.angka(3, "Dengan strategi membagi dua, paling banyak berapa tebakan yang diperlukan?", 7, "tebakan", "2⁶ = 64 < 100 ≤ 2⁷ = 128, jadi 7 tebakan cukup.", "Berapa kali 100 dibagi dua sampai tersisa satu?", cek="min([k for k in range(20) if 2**k>100])", stim=S)
t.mc(1, "Memperbaiki kesalahan dalam program disebut …", ["debugging", "coding ulang total", "downloading", "looping"], "Debugging meliputi mencari penyebab, memperbaiki, lalu menguji lagi.", "Penyebab kesalahannya dicari, diperbaiki, lalu diuji lagi.")
t.mc(3, "Robot harus berhenti bila melihat karang ATAU baterainya habis. Dalam keadaan mana robot terus berjalan?", ["tidak ada karang dan baterai masih ada", "ada karang dan baterai masih ada", "tidak ada karang dan baterai habis", "ada karang dan baterai habis"], "ATAU bernilai salah hanya bila kedua syaratnya salah.", "Kapan 'A ATAU B' bernilai salah?")
t.tf(1, "Blok 'ulangi sampai menyentuh tepi' berhenti ketika tepi tersentuh.", True, "'Sampai' menyatakan syarat berhenti, bukan syarat berjalan.", "Bandingkan dengan kalimat 'berjalan sampai rumah'.")
S = "Raka menulis prosedur 'segiempat(p, l)': ulangi 2 kali { maju p; belok 90°; maju l; belok 90° }."
t.angka(2, "Berapa langkah yang ditempuh robot untuk segiempat(30, 20)?", 100, "langkah", "2 × (30 + 20) = 100 langkah, sama dengan keliling persegi panjang.", "Hitung satu putaran lalu gandakan.", cek="2*(30+20)", stim=S)
t.mc(3, "Keuntungan memakai p dan l sebagai parameter adalah …", ["satu prosedur untuk banyak ukuran", "robot bergerak lebih cepat", "belokannya menjadi 45°", "program tidak perlu diuji lagi"], "Parameter membuat prosedur umum: cukup ganti angkanya, tidak perlu menulis ulang.", "Apa yang harus diubah untuk menggambar ukuran lain?", stim=S)

# =========================================================== KELAS 9 ===========================================
# ---------------------------------------------------------------- keamanan digital
t = M.topik(
    "keamanan_digital", 9, "Keamanan Digital",
    "Akun pameran Kota Tunas diambil alih orang tak dikenal. Kata sandinya? 'pameran123'.",
    ("Panjang Itu Kuat", "Kata sandi panjang dari beberapa kata acak lebih sulit ditebak daripada kata pendek dengan satu simbol."),
    "Dampak sosial informatika: melindungi data, akun, dan privasi",
    dict(title="Menjaga Kunci Rumah Digitalmu",
         intro="Kamu mengunci pintu rumah setiap malam. Bagaimana dengan akun yang menyimpan foto, percakapan, dan uangmu?",
         points=["Tiga tujuan keamanan: kerahasiaan (hanya yang berhak), keutuhan (tidak diubah sembarangan), dan ketersediaan (bisa dipakai saat perlu).",
                 "Kata sandi kuat: panjang, unik untuk tiap akun, dan tidak memakai data pribadi. Pengelola kata sandi membantu mengingatnya.",
                 "Autentikasi dua faktor (2FA) menambah bukti kedua. Kode OTP tidak boleh diberikan kepada siapa pun.",
                 "Ancaman umum: phishing, malware, ransomware, dan rekayasa sosial (memanipulasi orangnya).",
                 "Cadangan 3-2-1: tiga salinan, dua jenis media, satu di tempat lain.",
                 "Data pribadi di Indonesia dilindungi UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi."],
         example="PIN 4 angka punya 10.000 kemungkinan. PIN 6 angka 1.000.000, seratus kali lebih banyak.",
         real_life="Menolak permintaan OTP, mengatur privasi akun, dan memperbarui aplikasi.",
         misconception="'Aku bukan orang penting, tak mungkin diretas.' Banyak serangan dilakukan otomatis terhadap siapa saja."))
t.mc(1, "Kata sandi yang paling kuat di antara pilihan ini adalah …", ["kapur-Rusa7-senja-Tikar", "KotaTunasIndah17Agustus1945", "rahasia!", "12345678"], "Panjang dan tersusun dari kata acak. Nama kota, tanggal terkenal, dan urutan angka mudah ditebak meskipun panjang.", "Bandingkan panjang dan mudah-tidaknya ditebak.")
t.match(1, "Pasangkan ancaman dengan cirinya.", [("phishing", "pesan palsu yang memancing data rahasia"), ("ransomware", "mengunci berkas lalu meminta tebusan"), ("spyware", "memata-matai kegiatan pengguna diam-diam"), ("perundungan siber", "menyakiti orang berulang lewat media digital")], "Phishing, ransomware, dan spyware mengincar data; perundungan siber menyakiti orangnya.", "'Ransom' berarti tebusan, 'spy' berarti mata-mata.")
t.classify(1, "Boleh dibagikan ke publik atau harus dirahasiakan?", {"Boleh dibagikan": ["hobi membaca", "judul buku kesukaan"], "Dirahasiakan": ["kode OTP", "foto kartu identitas", "alamat rumah lengkap", "kata sandi"]}, "Data yang dapat dipakai masuk ke akun, menyamar, atau menemukan lokasimu harus dijaga.", "Bisakah data itu dipakai orang untuk menyamar atau mendatangimu?")
t.tf(1, "Petugas resmi berhak meminta kode OTP lewat telepon.", False, "OTP adalah kunci sementara akunmu. Petugas resmi tidak memerlukannya.", "Untuk siapa sebenarnya kode itu dikirim?")
t.tf(2, "Memakai kata sandi yang sama di semua akun berisiko karena satu kebocoran membuka semuanya.", True, "Penyerang biasa mencoba pasangan surel dan kata sandi yang bocor di banyak layanan lain.", "Apa akibatnya bila satu kunci cocok untuk semua pintu?")
S = "Pesan dari 'Admin Lomba': 'Selamat! Kamu juara. Kirim kode 6 angka yang baru masuk ke HP-mu untuk mencairkan hadiah. Cepat, tinggal 5 menit!'"
t.mc(1, "Kode 6 angka yang diminta kemungkinan besar adalah …", ["OTP untuk mengambil alih akun", "nomor urut peserta lomba", "nomor resi pengiriman hadiah", "kode pos sekolah"], "Penipu mencoba masuk ke akunmu, lalu meminta kode verifikasi yang terkirim ke HP-mu.", "Mengapa kodenya baru saja masuk ke HP-mu?", stim=S)
t.mc(2, "Teknik yang membuat korban tidak sempat berpikir pada pesan itu adalah …", ["mendesak dengan batas waktu", "memakai bahasa yang terlalu panjang", "mengirim gambar berukuran besar", "menyebut nama guru"], "Rasa terburu-buru dan gembira membuat orang melewatkan pemeriksaan. Itu rekayasa sosial.", "Perhatikan kalimat terakhir pesan.", stim=S)
t.urut(3, "Naya terlanjur mengirim kodenya. Susun tindakannya: rebut akses, kunci, perkuat, lalu kabari orang lain.", ["Pulihkan akses ke akun", "Ganti kata sandi dan keluarkan perangkat lain", "Aktifkan autentikasi dua faktor", "Beri tahu teman agar tidak tertipu akunnya"], "Tanpa akses, kata sandi tidak bisa diganti. Setelah pelaku dikeluarkan, akun diperkuat dan korban lain dicegah.", "Selama pelaku masih masuk, mana yang harus dihentikan lebih dulu?", stim=S)
t.angka(1, "Berapa banyak kemungkinan PIN 4 angka (0–9, boleh berulang)?", 10000, "", "10 × 10 × 10 × 10 = 10.000 kemungkinan.", "Tiap posisi punya 10 pilihan.", cek="10**4")
t.angka(2, "Sebuah program mencoba 1.000 PIN per detik. Berapa detik paling lama untuk mencoba semua PIN 6 angka?", 1000, "detik", "10⁶ : 1.000 = 1.000 detik, tidak sampai 17 menit. Karena itu akun dikunci setelah beberapa kali salah.", "Hitung dulu banyak kemungkinan PIN-nya.", cek="10**6/1000")
t.mc(3, "Dua kata sandi: 8 huruf kecil acak dan 12 huruf kecil acak. Yang kedua lebih kuat sebanyak …", ["26⁴ kali", "4 kali", "1,5 kali", "26 × 4 kali"], "26¹² : 26⁸ = 26⁴, hampir 457 ribu kali lebih banyak kemungkinan.", "Bagi 26¹² dengan 26⁸.")
S = "Aplikasi senter meminta izin: kamera (lampu kilat), kontak, lokasi, dan mikrofon."
t.mc(2, "Izin yang masuk akal untuk aplikasi itu hanyalah …", ["kamera (lampu kilat)", "kontak", "lokasi", "mikrofon (perekam suara)"], "Senter memakai lampu kilat yang dikendalikan lewat kamera. Izin lain tidak berhubungan dengan fungsinya.", "Apa yang benar-benar diperlukan untuk menyalakan lampu?", stim=S)
t.mc(3, "Mengapa aplikasi gratis kadang meminta izin berlebihan?", ["Data pengguna bernilai untuk iklan atau dijual", "Semua aplikasi wajib meminta semua izin", "Izin tambahan membuat lampu lebih terang", "Tanpa kontak, HP tidak bisa menyala"], "Data tentang kebiasaan dan lokasi dapat dimanfaatkan. Tolak izin yang tidak diperlukan atau cari aplikasi lain.", "Dari mana pembuatnya mendapat keuntungan?", stim=S)
t.tf(2, "Mengunduh aplikasi dari tautan acak lebih aman daripada dari toko aplikasi resmi.", False, "Toko resmi memeriksa aplikasi, walaupun tidak sempurna. Tautan acak sering membawa malware.", "Siapa yang memeriksa aplikasi dari tautan acak?", stim=S)
t.fill(1, "Mengubah data menjadi kode agar tidak bisa dibaca orang yang tidak berhak disebut ___.", ["enkripsi", "kompresi", "instalasi", "animasi"], "Hanya pemegang kunci yang dapat mengembalikannya (dekripsi).", "Bukan mengecilkan ukuran, melainkan menyandikan.")
t.classify(2, "Tujuan keamanan mana yang dilanggar?", {"Kerahasiaan": ["orang asing membaca pesan pribadimu", "daftar nilai bocor ke publik"], "Keutuhan": ["nilai rapor diubah diam-diam", "angka laporan kas diganti"], "Ketersediaan": ["situs sekolah lumpuh karena serangan", "berkas terkunci ransomware"]}, "Rahasia terbaca, isi berubah, atau layanan tidak bisa dipakai: tiga jenis kerugian yang berbeda.", "Apakah datanya terbaca, berubah, atau tidak bisa diakses?")
S = "Panitia menyimpan karya pameran di satu laptop saja. Laptop itu rusak sehari sebelum acara."
t.mc(2, "Penerapan aturan cadangan data 3-2-1 yang tepat seharusnya adalah …", ["laptop, hard disk luar, dan penyimpanan awan", "tiga folder berbeda di dalam laptop yang sama", "tiga flashdisk di tas yang sama", "satu salinan dicetak di kertas"], "Tiga salinan, dua jenis media, dan satu di lokasi lain sehingga satu kecelakaan tidak menghapus semuanya.", "Berapa salinan, berapa jenis media, dan di mana letaknya?", stim=S)
t.mc(3, "Mengapa tiga salinan di folder berbeda pada laptop yang sama tidak menolong?", ["Satu kerusakan menghilangkan semuanya", "Folder tidak bisa menyimpan karya", "Salinan ketiga selalu rusak", "Laptop melarang nama berkas yang sama"], "Semua salinan bergantung pada satu perangkat, yang menjadi titik kegagalan tunggal.", "Apa yang dimiliki bersama oleh ketiga salinan itu?", stim=S)
t.sort(1, "Kekuatan kata sandi dinilai dari panjangnya (karakter): 8, 20, 6, 14, 11. Urutkan dari yang terpendek.", [8, 20, 6, 14, 11], "6, 8, 11, 14, 20. Untuk susunan acak yang setara, lebih panjang berarti lebih kuat.", "Yang terpendek paling mudah ditebak.")
t.mc(1, "Memperbarui aplikasi dan sistem operasi penting karena …", ["menutup celah keamanan", "menghapus semua foto lama", "membuat baterai tidak pernah habis", "mengubah nomor telepon"], "Celah yang sudah diumumkan cepat dimanfaatkan penyerang, sehingga pembaruan sebaiknya tidak ditunda.", "Apa yang diperbaiki pembaruan selain tampilan?")
t.mc(2, "Temanmu diejek berulang kali di grup kelas. Tindakan yang paling membantu adalah …", ["mendukungnya, lalu melapor kepada guru", "ikut tertawa agar tidak menjadi sasaran", "membalas ejekan dengan ejekan yang lebih kasar", "keluar dari grup dan melupakannya"], "Dukungan mengurangi beban korban, dan bukti membantu orang dewasa menghentikannya.", "Apa yang dibutuhkan korban dan apa yang dibutuhkan pihak yang menolong?")
t.tf(1, "Foto yang sudah dihapus dari media sosial pasti tidak bisa ditemukan lagi oleh siapa pun.", False, "Orang lain mungkin sudah menyimpan atau menangkap layarnya. Jejak digital sulit dihapus sepenuhnya.", "Siapa saja yang mungkin sudah menyimpannya?")
t.mc(1, "Bukti kedua pada autentikasi dua faktor yang tepat adalah …", ["kode dari aplikasi autentikator", "kata sandi yang diketik dua kali", "nama pengguna", "tanggal lahir di profil"], "Dua faktor berarti dua jenis bukti: sesuatu yang kamu tahu dan sesuatu yang kamu miliki.", "Cari bukti yang bukan sekadar hal yang diketahui.")
t.angka(3, "Dari 500 siswa, 38% memakai satu kata sandi untuk semua akun. Bila separuhnya mengganti setelah pelatihan, berapa siswa yang masih berisiko?", 95, "siswa", "38% × 500 = 190 siswa. Separuhnya mengganti, tersisa 95 siswa.", "Hitung jumlah awalnya dulu.", cek="0.38*500/2")
S = "Raka mengunggah foto tiket pesawat, lengkap dengan kode pemesanan, dan menulis 'Rumah kosong seminggu, yeay!'"
t.mc(2, "Dua risiko utama unggahan itu adalah …", ["pemesanan bisa diubah orang dan rumah menjadi sasaran", "baterai cepat habis dan sinyal melemah", "foto menjadi buram dan warnanya pudar", "tiket menjadi lebih mahal dan pesawat terlambat"], "Kode pemesanan dapat dipakai mengakses data penerbangan, dan kabar rumah kosong mengundang pencuri.", "Informasi apa yang ia berikan kepada orang asing?", stim=S)

# ---------------------------------------------------------------- analisis data
t = M.topik(
    "analisis_data", 9, "Analisis Data",
    "Dewan kota punya ribuan baris data sensor. Yang mereka butuhkan satu halaman yang jujur.",
    ("Sampah Masuk, Sampah Keluar", "Data yang salah menghasilkan kesimpulan yang salah, secanggih apa pun alatnya."),
    "Analisis data: mengumpulkan, membersihkan, menafsirkan, dan menyajikan data",
    dict(title="Dari Angka Menjadi Keputusan",
         intro="Data berkata, 'Penjualan es krim dan orang tenggelam naik bersamaan.' Apakah es krim berbahaya? Tentu tidak. Lalu apa artinya?",
         points=["Alur: rumuskan pertanyaan, kumpulkan, bersihkan, analisis, sajikan, lalu ambil keputusan.",
                 "Membersihkan data berarti menangani data ganda, kosong, salah ketik, dan nilai tak masuk akal, sambil mencatat perubahannya.",
                 "Korelasi (berubah bersama) tidak otomatis berarti sebab-akibat. Bisa ada faktor ketiga.",
                 "Sampel harus mewakili populasi. Pertanyaan yang menggiring menghasilkan data bias.",
                 "Visualisasi yang jujur memakai skala, label, dan sumber yang jelas.",
                 "Model komputer belajar dari data. Bila datanya berat sebelah, hasilnya juga."],
         example="Dari 1.200 baris, 45 ganda dan 15 kosong. Data siap pakai: 1.200 − 45 − 15 = 1.140 baris.",
         real_life="Prakiraan cuaca, rekomendasi video, dan peta kemacetan.",
         misconception="Mengira data banyak pasti benar. Sejuta data dari satu kelompok saja tetap tidak mewakili semua orang."))
t.urut(1, "Susun alur analisis data.", ["Merumuskan pertanyaan", "Mengumpulkan data", "Membersihkan data", "Menganalisis pola", "Menyajikan hasil"], "Data kotor harus dibereskan sebelum dianalisis agar polanya tidak menipu.", "Apa yang dilakukan pada data mentah sebelum dihitung?")
t.match(1, "Pasangkan masalah data dengan contohnya.", [("data ganda", "satu warga tercatat dua kali"), ("data kosong", "kolom umur tidak diisi"), ("nilai tak masuk akal", "umur siswa 214 tahun"), ("format tidak seragam", "'Jl.' dan 'Jalan' bercampur")], "Tiap masalah ditangani berbeda: digabung, dilengkapi, diperiksa, atau diseragamkan.", "Baca contohnya: mana yang mustahil, mana yang berulang?")
t.classify(2, "Hubungan sebab-akibat yang masuk akal atau sekadar kebetulan/ada faktor lain?", {"Sebab-akibat masuk akal": ["lama lampu menyala dan energi terpakai", "dosis pupuk dan pertumbuhan tanaman uji"], "Kebetulan atau faktor lain": ["penjualan es krim dan jumlah orang tenggelam", "ukuran sepatu dan kemampuan membaca anak"]}, "Es krim dan tenggelam sama-sama naik karena cuaca panas; ukuran sepatu dan membaca sama-sama naik karena umur.", "Adakah hal ketiga yang memengaruhi keduanya?")
t.tf(1, "Dua hal yang naik bersamaan pasti saling menyebabkan.", False, "Itu baru korelasi. Bisa kebetulan atau dipengaruhi faktor ketiga.", "Penjualan es krim dan jumlah orang tenggelam naik bersamaan. Apakah es krim penyebabnya?")
t.tf(2, "Data dari kuesioner daring yang diisi sukarela bisa berat sebelah.", True, "Yang mengisi cenderung orang yang peduli atau punya akses internet, sehingga tidak mewakili semua.", "Siapa yang mungkin tidak ikut mengisi?")
S = "Sensor lalu lintas Kota Tunas mencatat 2.400 baris sehari.\nMasalah | Banyak baris\nganda | 120\nkosong | 60\nkecepatan 900 km/jam | 20"
t.angka(1, "Berapa baris yang tersisa bila semua baris bermasalah disisihkan?", 2200, "baris", "2.400 − (120 + 60 + 20) = 2.200 baris.", "Jumlahkan dulu semua baris bermasalah.", cek="2400-(120+60+20)", stim=S)
t.mc(2, "Bila 20 baris '900 km/jam' tidak disisihkan, rata-rata kecepatan akan …", ["menjadi lebih tinggi dari sebenarnya", "menjadi lebih rendah dari sebenarnya", "tidak berubah", "menjadi nol"], "Nilai ekstrem menarik rata-rata ke arahnya. Kecepatan 900 km/jam mustahil untuk mobil, jadi sensornya salah.", "Ke arah mana nilai ekstrem menarik rata-rata?", stim=S)
t.mc(3, "Mengapa jumlah baris yang disisihkan harus dilaporkan?", ["Agar orang lain dapat memeriksanya", "Agar laporannya terlihat lebih panjang", "Agar datanya tidak bisa diperiksa", "Agar sensornya tidak perlu diperbaiki"], "Keterbukaan membuat hasil bisa diuji. Tanpa itu, orang bisa curiga datanya dipilih-pilih.", "Bagaimana orang lain bisa memercayai hasilmu?", stim=S)
S = "Survei: 'Setujukah Anda dengan taman indah yang menyehatkan warga dibanding parkiran yang kumuh?' Hasil: 94% setuju. Penyebar survei: komunitas pencinta taman."
t.mc(1, "Kelemahan pertanyaannya adalah …", ["kata-katanya sudah memihak", "terlalu pendek untuk dibaca", "memakai angka persen", "tidak menyebut nama kota"], "'Indah', 'menyehatkan', dan 'kumuh' sudah memihak. Pertanyaan netral menyebut pilihannya apa adanya.", "Perhatikan kata sifat yang dipakai.", stim=S)
t.mc(2, "Pertanyaan yang lebih netral adalah …", ["'Lahan kosong ini sebaiknya dipakai untuk apa: taman, parkir, atau lainnya?'", "'Anda tentu tidak mau parkiran, bukan?'", "'Mengapa taman yang indah jauh lebih baik bagi warga daripada parkiran yang kumuh?'", "'Seberapa buruk parkiran bagi kesehatan Anda?'"], "Pertanyaan netral memberi pilihan setara tanpa menilai lebih dulu.", "Pilihan mana yang tidak membocorkan pendapat penanyanya?", stim=S)
t.mc(3, "Selain pertanyaannya, apa lagi yang membuat hasil 94% diragukan?", ["respondennya mungkin pencinta taman", "angka 94 bukan bilangan bulat", "survei tidak boleh dilakukan komunitas", "taman tidak bisa diukur dengan persen"], "Disebarkan di kalangan komunitas itu sendiri, sampelnya tidak mewakili seluruh warga.", "Kepada siapa survei itu paling banyak sampai?", stim=S)
t.fill(1, "Data tentang data, misalnya waktu dan lokasi pengambilan foto, disebut ___.", ["metadata", "malware", "algoritma", "piksel"], "Metadata berguna untuk memeriksa asal sebuah foto, tetapi juga bisa membocorkan lokasimu.", "Bukan isi fotonya, melainkan keterangan yang menyertai foto itu.")
t.sort(1, "Kecepatan lima kendaraan dari sensor (km/jam). Urutkan dari yang terkecil untuk mencari median.", [42, 35, 58, 27, 49], "27, 35, 42, 49, 58 sehingga mediannya 42 km/jam.", "Mulai dari yang paling lambat.")
S = "Pengunjung taman per jam\nJam | Hari kerja | Akhir pekan\n06.00 | 80 | 120\n12.00 | 30 | 90\n17.00 | 150 | 240"
t.angka(1, "Berapa total pengunjung pada tiga jam itu di akhir pekan?", 450, "orang", "120 + 90 + 240 = 450 orang.", "Jumlahkan kolom akhir pekan.", cek="120+90+240", stim=S)
t.mc(2, "Waktu terbaik memotong rumput dengan mesin agar paling sedikit mengganggu adalah …", ["pukul 12.00 hari kerja", "pukul 17.00 akhir pekan", "pukul 06.00 hari kerja", "pukul 12.00 akhir pekan"], "Saat itu pengunjungnya paling sedikit, hanya 30 orang.", "Cari angka terkecil di seluruh tabel.", stim=S)
t.angka(3, "Berapa kali pengunjung akhir pekan dibanding hari kerja pada pukul 12.00?", 3, "kali", "90 : 30 = 3 kali, perbedaan terbesar di antara ketiga jam.", "Bagi, jangan kurangkan.", cek="90/30", stim=S)
t.mc(1, "Diagram yang tepat untuk melihat hubungan antara suhu dan jumlah pembeli es adalah …", ["diagram pencar", "diagram lingkaran", "peta", "diagram pohon"], "Diagram pencar menampilkan pasangan nilai sebagai titik, sehingga kecenderungannya terlihat.", "Setiap hari punya sepasang angka: suhu dan pembeli.")
t.mc(3, "Aplikasi pengenal wajah dilatih hampir hanya dengan foto orang dewasa. Akibat yang paling mungkin adalah …", ["lebih sering salah mengenali anak-anak", "bekerja sama baiknya untuk semua umur", "hanya mengenali foto pemandangan", "menolak semua foto orang dewasa"], "Model belajar dari contoh yang diberikan. Kelompok yang jarang ada dalam data latihnya dikenali lebih buruk.", "Siapa yang jarang dilihat model saat belajar?")
t.classify(1, "Data kuantitatif atau kualitatif?", {"Kuantitatif": ["suhu 31 °C", "24 kendaraan per menit", "berat 2,5 kg"], "Kualitatif": ["warna cat pagar", "komentar pengunjung", "jenis pekerjaan"]}, "Kuantitatif berupa angka hasil ukur atau hitung; kualitatif berupa kategori atau uraian.", "Apakah berupa hasil ukur atau hitung?")
t.angka(2, "Dari 250 komentar, 60% positif, 28% netral, dan sisanya negatif. Berapa komentar negatif?", 30, "komentar", "Sisa 100% − 60% − 28% = 12%, yaitu 30 komentar.", "Cari dulu persentase sisanya.", cek="0.12*250")
t.mc(2, "Grafik batang menampilkan A = 98 dan B = 100 dengan sumbu mulai dari 97. Kesan yang menyesatkan adalah …", ["B tampak tiga kali A", "A tampak lebih besar daripada B", "keduanya tampak sama tinggi", "B tampak bernilai negatif"], "Tinggi yang terlihat 1 dan 3 satuan. Selisih sebenarnya hanya sekitar 2%.", "Hitung tinggi batang di atas 97.")
t.tf(3, "Rata-rata waktu tunggu 10 menit berarti tidak ada yang menunggu lebih dari 10 menit.", False, "Rata-rata menggabungkan yang singkat dan yang lama. Sebagian orang bisa menunggu 25 menit.", "Coba data 2, 3, dan 25 menit.")
t.mc(1, "Prakiraan 'peluang hujan 80%' paling tepat dipahami sebagai …", ["hujan sangat mungkin turun", "hujan pasti turun selama 80 menit", "80% kota pasti kebanjiran", "hujan turun setiap hari selama 80 hari"], "Peluang menyatakan tingkat kemungkinan, bukan kepastian atau lama hujan.", "Apakah 80% sama dengan 100%?")
t.mc(2, "Dua kolom data warga digabung memakai nama saja, dan data dua orang bernama Siti tertukar. Pencegahan terbaik adalah …", ["memakai nomor unik untuk tiap warga", "menulis semua nama dengan huruf kapital", "mengurutkan nama menurut abjad", "menghapus semua warga bernama Siti"], "Nama bisa sama, sedangkan nomor unik menunjuk tepat satu orang.", "Penanda apa yang tidak mungkin dimiliki dua orang?")

# ---------------------------------------------------------------- dampak TI
t = M.topik(
    "dampak_ti", 9, "Dampak Teknologi Informasi",
    "Loket parkir diganti mesin. Antrean hilang, tetapi Pak Joko juga kehilangan pekerjaannya.",
    ("Hak Cipta Otomatis", "Karya yang kamu buat dilindungi sejak diwujudkan, bahkan sebelum didaftarkan."),
    "Dampak sosial informatika: manfaat, risiko, etika, dan hak cipta",
    dict(title="Teknologi Punya Dua Sisi",
         intro="Aplikasi peta membantumu tidak tersesat. Aplikasi yang sama tahu ke mana saja kamu pergi. Bagaimana kita memakai yang satu tanpa menyerah pada yang lain?",
         points=["Teknologi informasi memudahkan komunikasi, layanan, dan usaha, tetapi mengubah pekerjaan dan kebiasaan.",
                 "Kesenjangan digital: tidak semua orang punya perangkat, jaringan, atau keterampilan yang sama.",
                 "Sebelum membagikan informasi: periksa sumber, tanggal, bukti, dan bandingkan dengan sumber lain.",
                 "Hak cipta melindungi karya. Pakai karya berlisensi bebas atau minta izin, dan cantumkan sumbernya.",
                 "Algoritma rekomendasi menampilkan yang serupa dengan kesukaanmu, sehingga sudut pandang bisa menyempit.",
                 "Kecerdasan artifisial bisa keliru dan terdengar yakin. Hasilnya harus diperiksa dan pemakaiannya diakui dengan jujur."],
         example="Durasi layar 4 jam per hari = 28 jam seminggu, lebih dari satu hari penuh.",
         real_life="Mengatur waktu layar, memeriksa kabar sebelum meneruskan, dan mencantumkan sumber gambar pada tugas.",
         misconception="'Kalau ada di internet, boleh dipakai bebas.' Karya di internet tetap memiliki pencipta dan lisensi."))
t.classify(1, "Dampak positif atau negatif?", {"Positif": ["konsultasi dokter dari pulau terpencil", "belajar lewat video kapan saja"], "Negatif": ["kabar bohong menyebar cepat", "kurang tidur karena menatap layar", "data pribadi bocor"]}, "Teknologi yang sama bisa membawa keduanya; cara pemakaiannya yang menentukan.", "Apakah merugikan atau membantu orang?")
t.mc(1, "Keadaan ketika sebagian warga tidak punya akses atau keterampilan digital disebut …", ["kesenjangan digital", "jejak digital", "literasi numerasi", "ekonomi kreatif"], "Kesenjangan itu bisa membuat orang tertinggal dalam pendidikan dan layanan.", "Ada jarak antara yang punya akses dan yang tidak.")
t.match(1, "Pasangkan istilah dengan artinya.", [("hoaks", "informasi bohong yang dibuat tampak benar"), ("plagiarisme", "mengakui karya orang lain sebagai milik sendiri"), ("jejak digital", "catatan kegiatan yang tertinggal di internet"), ("lisensi", "izin dan syarat memakai suatu karya")], "Memahami istilah membantu menentukan sikap yang tepat.", "Mulai dari istilah tentang mengaku-aku karya.")
t.tf(1, "Semua gambar yang muncul di mesin pencari boleh dipakai bebas.", False, "Mesin pencari hanya menampilkan. Hak ciptanya tetap milik pembuatnya, jadi periksa lisensinya.", "Siapa yang membuat gambar itu?")
t.tf(2, "Mencantumkan sumber saja selalu cukup untuk memakai karya berhak cipta secara komersial.", False, "Mencantumkan sumber itu wajib secara etika, tetapi pemakaian komersial umumnya tetap memerlukan izin atau lisensi.", "Apakah menyebut nama pemilik sepeda berarti kamu boleh menyewakannya?")
S = "Pesan berantai: 'SEBARKAN! Besok semua sekolah di Kota Tunas libur 2 minggu. Sumber: teman saya di kantor pusat.' Tidak ada tanggal dan tautan."
t.mc(1, "Tanda pertama yang membuat pesan itu mencurigakan adalah …", ["sumbernya tidak jelas", "memakai huruf kapital di awal kalimat", "menyebut nama kota", "berisi kurang dari 100 kata"], "'Teman saya' tidak bisa diperiksa. Tidak ada surat edaran, tanggal, atau tautan resmi.", "Bisakah kamu menghubungi sumbernya?", stim=S)
t.urut(2, "Susun langkah memeriksa pesan itu.", ["Tahan diri, jangan langsung meneruskan", "Kenali siapa sumbernya", "Cari pengumuman di saluran resmi, lalu bandingkan dengan sumber tepercaya lain", "Sampaikan hasil pemeriksaan di grup"], "Berhenti sebentar adalah langkah terpenting; klarifikasi membantu orang lain juga.", "Apa yang harus dilakukan sebelum bertindak apa pun?", stim=S)
t.mc(3, "Mengapa meneruskan sambil menulis 'semoga tidak benar' tetap merugikan?", ["Kabar bohongnya tetap menyebar luas", "Pesan panjang membuat HP penerima rusak", "Tulisan itu mengubah isi pesan aslinya", "Penerima tidak bisa membaca dua kalimat"], "Pembaca berikutnya sering hanya mengingat isi kabarnya. Periksa dulu, baru putuskan.", "Berapa orang lagi yang akan membaca kabar itu?", stim=S)
S = "Waktu layar Naya sepekan (jam per hari)\nBelajar daring | 1,5\nMedia sosial | 3\nPermainan | 1\nTidurnya 6 jam per malam; anjuran untuk remaja 8–10 jam."
t.angka(1, "Berapa jam waktu layar Naya per hari?", 5.5, "jam", "1,5 + 3 + 1 = 5,5 jam setiap hari.", "Jumlahkan ketiga kegiatan.", cek="1.5+3+1", stim=S)
t.angka(2, "Berapa jam waktu media sosial dalam seminggu?", 21, "jam", "3 × 7 = 21 jam, hampir satu hari penuh.", "Satu minggu tujuh hari.", cek="3*7", stim=S)
t.mc(3, "Perubahan yang paling masuk akal agar Naya cukup tidur tanpa mengorbankan belajar adalah …", ["mengurangi media sosial 2 jam dan berhenti sebelum tidur", "menghapus seluruh waktu belajar daring setiap hari", "tidur 6 jam tetapi menambah kopi", "memindahkan permainan ke tengah malam"], "Memotong 2 jam dari 3 jam media sosial memberi tidur 8 jam. Layar sebelum tidur juga mengganggu rasa kantuk.", "Kegiatan mana yang terbesar dan paling bisa dikurangi?", stim=S)
S = "Mesin parkir otomatis menggantikan 6 petugas. Pengelola menghemat biaya, antrean berkurang, tetapi warga lanjut usia kesulitan memakainya."
t.mc(2, "Solusi yang paling adil bagi semua pihak adalah …", ["melatih petugas menjadi pendamping", "melarang semua mesin di kota", "meminta warga lanjut usia tidak parkir", "menaikkan tarif parkir tanpa penjelasan"], "Pekerja memperoleh keterampilan baru dan warga lanjut usia terbantu, sementara manfaat mesin tetap ada.", "Pilihan mana yang memikirkan pekerja sekaligus pengguna?", stim=S)
t.classify(2, "Siapa yang diuntungkan atau dirugikan langsung oleh perubahan itu?", {"Diuntungkan": ["pengelola parkir", "pengemudi yang terburu-buru"], "Dirugikan": ["petugas yang kehilangan pekerjaan", "warga lanjut usia yang kesulitan"]}, "Menilai dampak teknologi berarti melihat semua pihak, bukan hanya pemiliknya.", "Baca lagi akibat bagi masing-masing pihak.", stim=S)
t.fill(1, "Karya yang boleh dipakai dan diubah bebas karena penciptanya melepas haknya berada dalam ___.", ["domain publik", "jejak digital", "akun pribadi", "mode pesawat"], "Contohnya karya berlisensi CC0 atau yang masa perlindungannya sudah habis.", "Artinya kira-kira 'milik umum'.")
t.mc(2, "Media sosial terus menampilkan pendapat yang sama dengan pendapatmu. Akibat yang perlu diwaspadai adalah …", ["kamu mengira semua orang sependapat", "kuota internetmu bertambah", "akunmu otomatis terkunci", "pendapatmu otomatis menjadi fakta"], "Algoritma rekomendasi menyajikan yang serupa sehingga sudut pandang lain jarang terlihat (ruang gema).", "Pendapat siapa yang jarang kamu lihat?")
S = "Raka memakai asisten kecerdasan artifisial untuk tugas sejarah. Jawabannya lancar, tetapi menyebut buku yang ternyata tidak pernah ada."
t.mc(2, "Pelajaran yang tepat adalah …", ["jawaban yang terdengar yakin tetap harus diperiksa", "semua jawaban kecerdasan artifisial pasti salah", "buku itu pasti dirahasiakan", "tugas sejarah tidak memerlukan sumber"], "Model bahasa menyusun kata yang mungkin, bukan menjamin kebenaran. Periksa ke sumber asli.", "Apakah lancar berarti benar?", stim=S)
t.mc(3, "Cara memakai alat itu dengan jujur adalah …", ["mencari gagasan, memeriksa fakta, dan mengakuinya", "menyalin seluruhnya dan mengganti beberapa kata", "meminta teman mengakui hasilnya", "menghapus daftar pustaka agar tidak ketahuan"], "Kamu tetap yang berpikir dan bertanggung jawab. Ikuti juga aturan guru tentang pemakaiannya.", "Pilihan mana yang membuatmu tetap belajar dan terbuka?", stim=S)
t.sort(1, "Pengguna internet sebuah kota per tahun (ribu orang): 40, 95, 62, 78, 120. Bila selalu naik, urutkan dari tahun pertama.", [40, 95, 62, 78, 120], "Karena selalu naik, urutannya 40, 62, 78, 95, 120.", "Tahun pertama yang paling sedikit.")
t.angka(2, "Satu kabar bohong diteruskan tiap orang kepada 5 orang baru. Setelah 3 kali penerusan, berapa orang baru yang menerima pada putaran ketiga?", 125, "orang", "5 × 5 × 5 = 125 orang baru hanya pada putaran ketiga.", "Putaran pertama 5, putaran kedua 25.", cek="5**3")
t.mc(1, "Cara mengurangi sampah elektronik yang tepat adalah …", ["memperbaiki perangkat yang rusak ringan", "membuang baterai ke tempat sampah biasa", "membeli HP baru setiap tahun", "membakar kabel di halaman"], "Memperpanjang masa pakai mencegah sampah. Baterai dan kabel mengandung bahan berbahaya sehingga harus dikumpulkan khusus.", "Pilihan mana yang memperpanjang umur perangkat?")
t.mc(1, "Sikap yang sesuai etika saat berkomentar di internet adalah …", ["mengkritik gagasannya, bukan menghina orangnya", "memakai akun palsu agar bebas", "membagikan nomor telepon orang yang tidak disukai", "menulis dengan marah agar diperhatikan"], "Di balik layar ada manusia nyata. Kritik yang sopan lebih mungkin didengar.", "Yang dinilai pendapatnya atau orangnya?")
t.mc(3, "Sekolah hanya mengumumkan jadwal lewat aplikasi. Lima siswa tidak punya HP. Perbaikan paling tepat adalah …", ["menempel jadwal di papan juga", "meminta kelima siswa pindah sekolah", "menghapus aplikasi untuk semua siswa", "mengirim jadwal tengah malam"], "Menyediakan dua saluran menjaga kemudahan digital tanpa meninggalkan siapa pun.", "Bagaimana agar informasi sampai ke semua orang?")
t.tf(1, "Bekerja jarak jauh dimungkinkan oleh perkembangan teknologi komunikasi.", True, "Rapat video, dokumen bersama, dan surel memungkinkan orang bekerja dari tempat berbeda.", "Alat apa yang dipakai orang untuk rapat dari rumah?")
t.mc(2, "Pak Darto menjual ikan lewat grup daring dan kini menjangkau kota lain. Manfaat teknologi yang tampak adalah …", ["pasar menjadi lebih luas", "ikan tidak bisa busuk lagi", "ongkos kirim selalu gratis", "nelayan tidak perlu melaut"], "Teknologi mempertemukan penjual dan pembeli yang berjauhan. Kesegaran dan pengiriman tetap harus diurus.", "Apa yang berubah pada jumlah calon pembelinya?")

