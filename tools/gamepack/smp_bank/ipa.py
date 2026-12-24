"""Bank IPA SMP (kelas 7–9). Semua soal ditulis sendiri. g = 10 m/s² bila diperlukan (selalu disebut di soal)."""
from ._alat import Mapel, angka as n, pilih

M = Mapel("ipa")


def sat(u):
    """Pembuat teks 'angka satuan' untuk pilih()."""
    return lambda x: f"{n(x)} {u}"


# =========================================================== KELAS 7 ===========================================
# ---------------------------------------------------------------- metode ilmiah
t = M.topik(
    "metode_ilmiah", 7, "Metode Ilmiah dan Pengukuran",
    "Warga menuduh pupuk baru membuat padi layu. Tuduhan boleh, tetapi bukti harus diuji.",
    ("Satuan Bersama Dunia", "Sistem Internasional memakai tujuh besaran pokok: panjang, massa, waktu, suhu, kuat arus, jumlah zat, dan intensitas cahaya."),
    "Keterampilan proses: merancang percobaan, variabel, dan pengukuran",
    dict(title="Dari Dugaan ke Bukti",
         intro="Pak Karyo bilang padinya layu karena pupuk. Bu Marni bilang karena kurang air. Siapa yang benar? Ilmuwan tidak memilih suara terbanyak. Mereka merancang uji.",
         points=["Alurnya: mengamati, bertanya, menyusun hipotesis, menguji, menganalisis data, menyimpulkan, dan mengomunikasikan.",
                 "Variabel bebas sengaja diubah, variabel terikat diamati akibatnya, variabel kontrol dijaga tetap sama.",
                 "Hipotesis adalah dugaan yang bisa diuji. Hipotesis yang ternyata keliru tetap memberi pengetahuan.",
                 "Besaran pokok dalam SI antara lain panjang (meter), massa (kilogram), waktu (sekon), dan suhu (kelvin).",
                 "Pengukuran diulang untuk mengurangi pengaruh kesalahan acak, lalu dirata-rata.",
                 "Di laboratorium: kenali simbol bahaya, pakai pelindung, dan jangan pernah mencicipi bahan."],
         example="Menguji pupuk: 10 pot diberi pupuk, 10 pot tidak. Air, cahaya, tanah, dan jenis padi disamakan. Bila tinggi berbeda nyata, pupuk layak diduga sebagai penyebabnya.",
         real_life="Membandingkan dua merek baterai, menguji resep, atau mencari penyebab motor mogok memakai cara berpikir yang sama.",
         misconception="Mengubah banyak hal sekaligus agar cepat. Akibatnya kita tidak tahu perubahan mana yang menyebabkan hasil."))
t.mc(1, "Dugaan sementara yang dapat diuji lewat percobaan disebut …", ["hipotesis", "kesimpulan", "variabel", "data"], "Hipotesis adalah jawaban sementara yang masih harus dibuktikan dengan data.", "Istilah ini muncul sebelum percobaan dilakukan.")
t.urut(1, "Susun langkah penyelidikan ilmiah.", ["Mengamati gejala", "Merumuskan pertanyaan", "Menyusun hipotesis", "Melakukan percobaan", "Menganalisis data", "Menarik kesimpulan"], "Pertanyaan lahir dari pengamatan, dan kesimpulan baru dibuat setelah data dianalisis.", "Apa yang membuat seseorang bertanya?")
t.match(1, "Pasangkan besaran pokok dengan satuan SI-nya.", [("panjang", "meter"), ("massa", "kilogram"), ("waktu", "sekon"), ("suhu", "kelvin")], "Derajat Celsius dan gram memang sering dipakai, tetapi satuan SI-nya kelvin dan kilogram.", "Yang ditanya satuan baku internasional, bukan satuan sehari-hari.")
t.classify(1, "Besaran pokok atau besaran turunan?", {"Besaran pokok": ["massa", "waktu", "panjang"], "Besaran turunan": ["luas", "kecepatan", "volume"]}, "Besaran turunan tersusun dari besaran pokok, misalnya luas = panjang × panjang.", "Bisakah besaran itu dihitung dari besaran lain?")
t.tf(1, "Hipotesis yang tidak terbukti berarti percobaannya gagal dan sia-sia.", False, "Data yang menolak hipotesis tetap memberi pengetahuan: satu kemungkinan sudah bisa disingkirkan.", "Apakah kita tidak belajar apa-apa dari dugaan yang keliru?")
t.tf(1, "Gelas kimia di laboratorium boleh dipakai minum bila sudah dicuci.", False, "Sisa bahan yang tak terlihat bisa tertinggal. Alat laboratorium tidak pernah dipakai untuk makan atau minum.", "Bisakah mata memastikan tidak ada sisa bahan?")
S = "Raka ingin tahu apakah jenis air memengaruhi pertumbuhan kangkung. Ia memakai 3 kelompok, masing-masing 10 pot.\nKelompok | Disiram dengan | Rata-rata tinggi 14 hari\nA | air sumur | 18 cm\nB | air cucian beras | 23 cm\nC | air sabun | 9 cm\nTanah, banyak air, dan tempatnya sama."
t.mc(1, "Variabel bebas pada percobaan itu adalah …", ["jenis air", "tinggi kangkung", "jenis tanah", "banyak air"], "Variabel bebas adalah yang sengaja dibuat berbeda antarkelompok.", "Apa yang sengaja dibedakan Raka?", stim=S)
t.mc(2, "Mengapa banyak air untuk semua pot disamakan?", ["Agar beda tinggi bisa dikaitkan dengan jenis airnya", "Agar kangkung dari semua pot tumbuh sama tinggi", "Agar percobaan selesai lebih cepat dari 14 hari", "Agar hasilnya sesuai dengan hipotesis Raka"], "Bila banyak airnya ikut berbeda, kita tidak tahu apakah penyebabnya jenis atau jumlah air.", "Apa yang terjadi jika dua hal berubah bersamaan?", stim=S)
t.mc(3, "Kesimpulan yang paling sesuai dengan data adalah …", ["Pada percobaan ini, kangkung kelompok B tumbuh paling tinggi", "Air cucian beras terbukti sebagai pupuk terbaik untuk semua jenis tanaman", "Air sabun selalu mematikan semua jenis tumbuhan", "Air sumur Sukajati mengandung racun bagi kangkung"], "Kesimpulan tidak boleh melampaui data: hanya kangkung, 14 hari, dan tiga jenis air yang diuji.", "Pilih yang tidak menambah klaim di luar percobaan.", stim=S)
t.angka(2, "Berapa sentimeter selisih rata-rata tinggi kelompok tertinggi dan terendah?", 14, "cm", "23 − 9 = 14 cm antara kelompok B dan C.", "Bandingkan kelompok B dan C.", cek="23-9", stim=S)
S = "Naya mengukur panjang meja lima kali: 120,2 cm; 120,4 cm; 120,3 cm; 112,3 cm; 120,1 cm."
t.mc(2, "Apa yang sebaiknya dilakukan terhadap data 112,3 cm?", ["Memeriksa ulang pengukurannya karena jauh berbeda", "Memakainya sebagai hasil akhir karena paling kecil", "Menghapus semua data lalu menebak panjang meja", "Mengubahnya diam-diam menjadi 120,3 cm"], "Data yang menyimpang jauh mungkin salah baca. Yang jujur adalah mengukur ulang dan mencatatnya, bukan mengubah angka.", "Bagaimana memperlakukan data janggal dengan jujur?", stim=S)
t.angka(2, "Data 112,3 cm dinilai janggal dan tidak dipakai. Berapa sentimeter rata-rata empat data lainnya?", 120.25, "cm", "(120,2 + 120,4 + 120,3 + 120,1) : 4 = 481 : 4 = 120,25 cm.", "Jumlahkan empat data yang berdekatan lalu bagi empat.", cek="(120.2+120.4+120.3+120.1)/4", stim=S)
t.tf(3, "Mengulang pengukuran dapat memperbaiki hasil walaupun penggarisnya sendiri salah cetak skala.", False, "Pengulangan mengurangi kesalahan acak. Kesalahan alat berulang dengan arah yang sama, sehingga alatnya yang harus diganti atau dikalibrasi.", "Bila alatnya keliru, apakah setiap ulangan ikut keliru?", stim=S)
t.mc(1, "Alat yang paling tepat untuk mengukur volume air 25 mL adalah …", ["gelas ukur", "neraca", "termometer", "penggaris"], "Gelas ukur memiliki skala volume, misalnya dalam mililiter.", "Yang diukur adalah banyaknya ruang yang ditempati cairan.")
t.angka(1, "Berapa gram 2,75 kg gula?", 2750, "g", "1 kg = 1.000 g, jadi 2,75 × 1.000 = 2.750 g.", "Kilo berarti seribu.", cek="2.75*1000")
t.angka(3, "Kelajuan perahu 36 km/jam. Berapa m/s kelajuan itu?", 10, "m/s", "36.000 m : 3.600 s = 10 m/s.", "Ubah km ke meter dan jam ke sekon.", cek="36*1000/3600")
t.sort(2, "Urutkan panjang ini (dalam mm) dari yang terpendek: 5 cm, 0,2 m, 45 mm, dan 3 dm. Nilainya 50, 200, 45, dan 300.", [50, 200, 45, 300], "45 mm < 50 mm (5 cm) < 200 mm (0,2 m) < 300 mm (3 dm).", "Setelah satuannya sama, bandingkan angkanya.")
t.fill(1, "Saat membaca gelas ukur, mata harus sejajar dengan ___ cairan agar tidak terjadi kesalahan paralaks.", ["permukaan", "warna", "alas", "massa"], "Melihat dari atas atau bawah membuat skala tampak bergeser. Itulah kesalahan paralaks.", "Bagian cairan mana yang dibaca pada skala?")
t.classify(2, "Hasil pengamatan atau simpulan?", {"Pengamatan": ["daun berwarna kuning", "suhu air 28 °C", "terdengar bunyi mendesis"], "Simpulan/dugaan": ["tanaman kekurangan nitrogen", "air ini aman diminum", "kompornya rusak"]}, "Pengamatan langsung ditangkap indra atau alat; simpulan adalah tafsiran yang masih perlu bukti.", "Apakah itu langsung terlihat, terdengar, atau terukur?")
S = "Iklan: '9 dari 10 pengguna lebih segar setelah minum Jamu Kilat!' Di bawahnya tertulis kecil: survei terhadap 10 karyawan perusahaan."
t.mc(3, "Alasan terkuat untuk meragukan iklan itu adalah …", ["Respondennya sedikit dan punya kepentingan", "Angka 9 dari 10 tidak bisa dijadikan persen", "Jamu tidak pernah boleh diteliti", "Tulisannya terlalu kecil untuk dibaca"], "Sepuluh orang terlalu sedikit, dan karyawan bisa saja condong memuji. Tidak ada pula kelompok pembanding.", "Siapa yang ditanya, dan berapa banyak?", stim=S)
t.mc(2, "Apa yang perlu ditambahkan agar klaim itu bisa diuji dengan adil?", ["kelompok pembanding yang minum minuman tanpa jamu", "gambar yang lebih menarik pada iklannya", "harga jamu yang lebih murah", "lebih banyak testimoni dari karyawan perusahaan itu"], "Tanpa pembanding, rasa segar bisa saja karena sugesti, istirahat, atau airnya.", "Dibandingkan dengan apa?", stim=S)
t.mc(2, "Simbol bahaya bergambar nyala api pada botol berarti bahan itu …", ["mudah terbakar", "beracun", "korosif", "radioaktif"], "Nyala api menandakan bahan mudah terbakar, sehingga harus dijauhkan dari sumber api.", "Perhatikan apa yang digambarkan simbolnya.")
t.mc(3, "Bima menguji sepatu mana yang membuat larinya lebih cepat. Ia memakai sepatu merah pada pagi hari dan sepatu biru setelah latihan berat. Kelemahan percobaannya adalah …", ["kelelahan ikut memengaruhi, jadi variabel kontrol tidak dijaga", "warna kedua sepatu seharusnya sama agar hasilnya dianggap sah", "berlari tidak bisa diukur waktunya", "hipotesisnya harus terbukti lebih dahulu"], "Waktu tempuh kedua bisa lebih lama karena lelah, bukan karena sepatunya.", "Apa lagi yang berbeda selain sepatunya?")
t.tf(2, "Variabel terikat adalah variabel yang diamati atau diukur sebagai akibat.", True, "Nilainya 'bergantung' pada variabel bebas yang diubah.", "Kata 'terikat' berarti bergantung pada sesuatu.")

# ---------------------------------------------------------------- zat
t = M.topik(
    "zat", 7, "Zat dan Perubahannya",
    "Es Mbah Lastri lenyap dari gelas, tetapi beratnya tidak hilang. Ke mana perginya?",
    ("Es Mengapung", "Saat membeku, air justru memuai sehingga es lebih renggang dan terapung di air."),
    "Pemahaman IPA: wujud zat, model partikel, perubahan fisika–kimia, dan massa jenis",
    dict(title="Partikel yang Selalu Bergerak",
         intro="Bau sambal dari dapur sampai ke jalan tanpa ada yang membawanya. Partikelnya sendiri yang berjalan.",
         points=["Partikel zat padat rapat dan bergetar di tempat; zat cair berdekatan tetapi dapat berpindah; gas berjauhan dan bergerak bebas.",
                 "Perubahan wujud: mencair, membeku, menguap, mengembun, menyublim, dan mengkristal (deposisi).",
                 "Perubahan fisika tidak menghasilkan zat baru; perubahan kimia menghasilkan zat baru.",
                 "Tanda perubahan kimia antara lain muncul gas, endapan, perubahan suhu, atau perubahan warna. Tandanya perlu diperiksa, bukan bukti mutlak.",
                 "Massa jenis ρ = m : V. Benda yang massa jenisnya lebih kecil dari zat cair akan mengapung."],
         example="Batu 270 g bervolume 100 cm³: ρ = 270 : 100 = 2,7 g/cm³. Lebih besar dari air (1 g/cm³), jadi tenggelam.",
         real_life="Menjemur ikan, membuat es, memisahkan minyak, dan memilih bahan pelampung.",
         misconception="Mengira gelembung pada air mendidih berisi udara. Sebagian besar isinya uap air."))
t.mc(1, "Partikel yang rapat, teratur, dan hanya bergetar di tempatnya adalah ciri zat …", ["padat", "cair", "gas", "uap"], "Gaya tarik antarpartikel zat padat kuat, sehingga bentuknya tetap.", "Zat mana yang bentuknya tidak berubah saat dipindah wadah?")
t.match(1, "Pasangkan perubahan wujud dengan contohnya.", [("mencair", "cokelat meleleh di saku"), ("mengembun", "titik air di luar gelas es"), ("menguap", "baju basah menjadi kering"), ("menyublim", "kapur barus mengecil di lemari")], "Mencair: padat ke cair. Mengembun: gas ke cair. Menguap: cair ke gas. Menyublim: padat langsung ke gas.", "Tentukan wujud awal dan wujud akhirnya.")
t.classify(1, "Perubahan fisika atau kimia?", {"Fisika": ["es mencair", "garam larut dalam air", "kayu dipotong"], "Kimia": ["kertas terbakar", "besi berkarat", "susu menjadi asam"]}, "Perubahan kimia menghasilkan zat baru, misalnya abu, karat, dan asam laktat.", "Apakah terbentuk zat yang berbeda?")
t.tf(1, "Titik air di luar gelas berisi es berasal dari air yang merembes menembus kaca.", False, "Uap air di udara mendingin saat menyentuh gelas lalu mengembun.", "Apakah titik air muncul juga di gelas berisi air biasa?")
t.tf(2, "Saat air dalam wadah tertutup rapat menguap seluruhnya, massa totalnya tetap.", True, "Partikel air hanya berubah wujud, jumlahnya tetap karena tidak ada yang keluar.", "Adakah partikel yang meninggalkan wadah?")
t.angka(1, "Sebuah balok bermassa 240 g memiliki volume 300 cm³. Berapa g/cm³ massa jenisnya?", 0.8, "g/cm³", "ρ = m : V = 240 : 300 = 0,8 g/cm³.", "Massa dibagi volume.", cek="240/300")
t.mc(2, "Balok bermassa jenis 0,8 g/cm³ dimasukkan ke air (1 g/cm³). Balok itu akan …", ["mengapung, sebagian besar terendam", "tenggelam sampai dasar", "melayang di tengah air", "mengapung tanpa terendam sama sekali"], "Massa jenisnya lebih kecil dari air sehingga mengapung, dengan 80% volumenya terendam.", "Bandingkan massa jenisnya dengan air.")
S = "Massa jenis (g/cm³): air 1,00; minyak kelapa 0,92; gliserin 1,26; plastik uji 0,95; kayu jati kering 0,70; aluminium 2,70."
t.urut(2, "Ketiga cairan dituang pelan ke satu gelas. Susun lapisannya dari paling bawah.", ["gliserin", "air", "minyak kelapa"], "Zat cair yang massa jenisnya lebih besar berada di bawah: 1,26 lalu 1,00 lalu 0,92.", "Yang paling rapat ada di mana?", stim=S)
t.mc(3, "Air, minyak kelapa, dan gliserin dituang ke satu gelas sampai berlapis. Plastik uji yang dijatuhkan ke dalamnya akan berhenti …", ["di antara minyak dan air", "di permukaan minyak", "di antara air dan gliserin", "di dasar gelas"], "0,95 lebih besar dari minyak (0,92) sehingga tenggelam melewatinya, tetapi lebih kecil dari air (1,00) sehingga terapung di atas air.", "Bandingkan 0,95 dengan tiap cairan dari atas ke bawah.", stim=S)
t.angka(2, "Berapa gram massa 50 cm³ aluminium?", 135, "g", "m = ρ × V = 2,7 × 50 = 135 g.", "Balik rumus massa jenis.", cek="2.7*50", stim=S)
S = "Raka memanaskan es dan mencatat suhunya\nMenit | Suhu (°C) | Wujud\n0 | −6 | es\n2 | 0 | es dan air\n4 | 0 | es dan air\n6 | 0 | air\n8 | 22 | air"
t.mc(2, "Mengapa suhu tetap 0 °C dari menit ke-2 sampai ke-6 padahal terus dipanaskan?", ["Kalor dipakai untuk mengubah es menjadi air", "Kompornya mati pada menit ke-2", "Termometer tidak bisa membaca di atas 0 °C", "Es menolak kalor sampai semuanya habis"], "Selama melebur, energi dipakai melepas ikatan antarpartikel, bukan menaikkan suhu.", "Apa yang sedang berubah pada menit-menit itu selain suhu?", stim=S)
t.tf(2, "Pada menit ke-4, es dan air berada bersama pada suhu yang sama.", True, "Selama peleburan, es dan air sama-sama bersuhu 0 °C.", "Baca baris menit ke-4.", stim=S)
t.angka(2, "Berapa derajat kenaikan suhu dari menit ke-0 sampai ke-8?", 28, "°C", "Suhu akhir dikurangi awal: 22 − (−6) = 28 °C.", "Hati-hati, suhu awalnya negatif.", cek="22-(-6)", stim=S)
t.mc(1, "Bau masakan menyebar ke seluruh rumah karena partikel gas …", ["bergerak bebas ke segala arah", "tertarik ke lubang hidung", "lebih berat daripada udara", "berubah menjadi zat padat"], "Partikel gas bergerak acak sehingga menyebar sendiri. Peristiwa ini disebut difusi.", "Ingat jarak dan gerak partikel gas.")
t.fill(1, "Perubahan wujud dari gas langsung menjadi padat, seperti terbentuknya bunga es di dinding pembeku, disebut ___.", ["mengkristal (deposisi)", "membeku", "mengembun", "menyublim"], "Uap air langsung menjadi es tanpa melalui wujud cair.", "Ini kebalikan dari peristiwa pada kapur barus.")
t.mc(3, "Dua alat suntik (spuit) tanpa jarum ditutup ujungnya. Yang berisi udara mudah ditekan, yang berisi air hampir tidak bisa. Penjelasannya …", ["jarak antarpartikel udara jauh lebih renggang", "partikel udara lebih lunak daripada partikel air", "partikel air tidak bergerak sama sekali", "udara tidak tersusun atas partikel"], "Menekan udara berarti mendekatkan partikel yang berjauhan. Partikel air sudah berdekatan.", "Apa yang ada di antara partikel-partikelnya?")
S = "Naya menimbang lilin 50 g, membakarnya 20 menit, lalu menimbang lagi: 41 g."
t.mc(3, "Ke mana 9 g massa lilin itu?", ["Bereaksi dengan oksigen menjadi gas yang lepas ke udara", "Musnah karena seluruhnya berubah menjadi cahaya dan panas", "Pindah ke dalam sumbu lilin", "Berubah menjadi panas sehingga tak bermassa"], "Pembakaran menghasilkan karbon dioksida dan uap air yang menyebar ke udara. Massanya tidak hilang.", "Zat baru apa yang dihasilkan pembakaran?", stim=S)
t.classify(2, "Pada lilin yang menyala, mana perubahan fisika dan mana perubahan kimia?", {"Fisika": ["lilin padat meleleh", "lelehan membeku kembali"], "Kimia": ["uap lilin terbakar", "sumbu menjadi arang"]}, "Meleleh dan membeku hanya mengubah wujud. Terbakar dan menjadi arang menghasilkan zat baru.", "Bisakah kembali menjadi lilin semula hanya dengan didinginkan?", stim=S)
t.mc(2, "Garam dapur larut dalam air tergolong perubahan fisika karena …", ["garamnya dapat diperoleh kembali", "garam hilang sehingga tidak ada zat baru", "air berubah menjadi garam cair", "larutan garam selalu bening"], "Zatnya tetap garam dan air; hanya bercampur merata.", "Bagaimana petani garam mendapatkan garamnya?")
t.sort(1, "Titik didih lima zat (°C). Urutkan dari yang terendah.", [100, 78, 357, 56, -33], "Terendah −33 °C (amonia), lalu 56 (aseton), 78 (alkohol), 100 (air), 357 (raksa).", "Bilangan negatif berada paling awal.")
t.angka(3, "Gelas ukur berisi 40 mL air. Setelah batu 75 g dicelupkan, permukaannya di 70 mL. Berapa g/cm³ massa jenis batu itu? (1 mL = 1 cm³)", 2.5, "g/cm³", "Volume batu 70 − 40 = 30 cm³. ρ = 75 : 30 = 2,5 g/cm³.", "Volume batu sama dengan kenaikan air.", cek="75/(70-40)")
t.mc(1, "Tanda yang menunjukkan kemungkinan terjadi perubahan kimia adalah …", ["muncul gelembung gas saat cuka dicampur soda kue", "air bergejolak dan mengeluarkan uap saat dipanaskan", "gula menyebar saat diaduk dalam teh", "kawat bengkok saat ditekuk"], "Gelembung pada cuka dan soda kue adalah karbon dioksida, zat baru hasil reaksi.", "Gelembung mana yang berisi zat baru?")
t.tf(3, "Sebongkah es 10 g yang mencair menghasilkan air dengan volume lebih kecil dari volume esnya.", True, "Massanya tetap 10 g, tetapi massa jenis air lebih besar dari es, sehingga volumenya lebih kecil.", "Mengapa es mengapung di air?")
t.mc(1, "Zat cair bentuknya mengikuti wadah tetapi volumenya tetap karena partikelnya …", ["dapat berpindah tetapi tetap berdekatan", "tidak dapat berpindah tempat", "berjauhan dan bebas memenuhi ruang", "membesar mengikuti ukuran wadah"], "Partikel zat cair bisa bergeser satu sama lain, namun gaya tariknya menjaga jaraknya tetap dekat.", "Bandingkan dengan pasir basah yang dituang.")

# ---------------------------------------------------------------- suhu kalor
t = M.topik(
    "suhu_kalor", 7, "Suhu, Kalor, dan Pemuaian",
    "Air mandi terlalu panas, teh terlalu dingin. Mbah Lastri selalu tahu campuran yang pas. Sekarang kita hitung.",
    ("Logam Terasa Dingin", "Logam dan kayu di ruangan yang sama bersuhu sama. Logam terasa lebih dingin karena cepat mengambil kalor dari tanganmu."),
    "Pemahaman IPA: suhu, kalor, perpindahan kalor, dan pemuaian",
    dict(title="Panas Itu Berpindah",
         intro="Sendok logam di dalam sup jadi panas, sendok kayu tidak. Sup yang sama, api yang sama. Bedanya ada pada cara kalor lewat.",
         points=["Suhu menunjukkan derajat panas benda (energi gerak rata-rata partikel); kalor adalah energi yang berpindah karena beda suhu.",
                 "Kalor untuk menaikkan suhu: Q = m × c × ΔT. Kalor untuk mengubah wujud: Q = m × L.",
                 "Asas Black: kalor yang dilepas benda panas sama dengan kalor yang diterima benda dingin bila tidak ada yang lepas ke lingkungan.",
                 "Konduksi lewat zat tanpa perpindahan zatnya, konveksi lewat aliran zat, radiasi tanpa memerlukan zat perantara.",
                 "Kebanyakan zat memuai saat dipanaskan. Pemuaian panjang ΔL = L₀ × α × ΔT."],
         example="200 g air 80 °C dicampur 200 g air 20 °C. Massanya sama, jadi suhu akhirnya tepat di tengah: 50 °C.",
         real_life="Termos, panci bergagang kayu, celah rel kereta, dan angin laut.",
         misconception="Selimut dianggap menghasilkan panas. Selimut hanya menghambat kalor tubuh keluar."))
t.mc(1, "Alat untuk mengukur suhu adalah …", ["termometer", "barometer", "kalorimeter", "neraca"], "Termometer memanfaatkan sifat zat yang berubah karena suhu. Kalorimeter dipakai mengukur kalor.", "Bukan alat pengukur tekanan, bukan pula pengukur massa.")
t.match(1, "Pasangkan cara perpindahan kalor dengan contohnya.", [("konduksi", "ujung sendok logam menjadi panas"), ("konveksi", "air di panci berputar saat dipanaskan"), ("radiasi", "hangat Matahari sampai ke Bumi")], "Konduksi lewat zat padat yang diam, konveksi lewat aliran, radiasi dapat melewati ruang hampa.", "Adakah zat yang mengalir? Adakah zat perantaranya?")
t.classify(1, "Konduktor atau isolator kalor?", {"Konduktor": ["aluminium", "tembaga", "besi"], "Isolator": ["kayu", "gabus", "udara diam"]}, "Logam menghantarkan kalor dengan baik. Kayu, gabus, dan udara yang terperangkap menghambatnya.", "Mana yang cocok untuk gagang panci?")
t.tf(1, "Kalor berpindah dengan sendirinya dari benda bersuhu tinggi ke benda bersuhu rendah.", True, "Perpindahan berlangsung sampai suhu keduanya sama (kesetimbangan termal).", "Apa yang terjadi pada teh panas di meja?")
t.tf(2, "Es yang dibungkus kain wol lebih cepat mencair daripada yang dibiarkan terbuka.", False, "Wol menghambat kalor dari udara masuk ke es, jadi es justru lebih lama mencair.", "Wol menghasilkan panas atau menghambat kalor?")
S = "Mbah Lastri mencampur air panas dan air dingin di baskom. Anggap tak ada kalor yang lepas.\nPercobaan | Air panas | Air dingin\n1 | 2 kg, 80 °C | 2 kg, 20 °C\n2 | 1 kg, 90 °C | 3 kg, 30 °C"
t.angka(1, "Berapa °C suhu akhir Percobaan 1?", 50, "°C", "Massanya sama, sehingga suhu akhir berada di tengah: (80 + 20) : 2 = 50 °C.", "Massa kedua air sama.", cek="(2*80+2*20)/4", stim=S)
t.angka(2, "Berapa °C suhu akhir Percobaan 2?", 45, "°C", "(1 × 90 + 3 × 30) : 4 = 180 : 4 = 45 °C, lebih dekat ke air yang massanya lebih banyak.", "Kalikan tiap suhu dengan massanya, jumlahkan, lalu bagi massa total.", cek="(1*90+3*30)/4", stim=S)
t.mc(3, "Pada kenyataannya Percobaan 1 hanya mencapai 47 °C. Penyebab yang paling mungkin adalah …", ["sebagian kalor diserap baskom dan udara", "air dingin menciptakan dingin tambahan", "massa air berkurang saat diaduk", "kalor jenis air berubah menjadi nol"], "Hitungan menganggap kalor tidak lepas. Nyatanya baskom dan udara ikut menerima kalor.", "Benda apa lagi yang bersentuhan dengan air?", stim=S)
t.angka(2, "Kalor jenis air 4.200 J/(kg·°C). Berapa joule kalor untuk memanaskan 0,5 kg air dari 25 °C ke 75 °C?", 105000, "J", "Q = m × c × ΔT = 0,5 × 4.200 × 50 = 105.000 J.", "Cari dulu kenaikan suhunya.", cek="0.5*4200*(75-25)")
S = "Kalor jenis (J/kg·°C): air 4.200; minyak goreng 2.000; aluminium 900; besi 450. Masing-masing 1 kg diberi kalor yang sama."
t.mc(2, "Zat mana yang suhunya naik paling banyak?", ["besi", "aluminium", "minyak goreng", "air"], "ΔT = Q : (m × c). Makin kecil kalor jenis, makin besar kenaikan suhunya.", "Zat dengan kalor jenis kecil mudah atau sulit berubah suhu?", stim=S)
t.mc(3, "Mengapa air dipilih sebagai pendingin mesin?", ["Menyerap banyak kalor dengan sedikit kenaikan suhu", "Selalu bersuhu lebih rendah daripada mesin", "Tidak dapat menerima kalor dari logam", "Kalor jenisnya paling kecil di antara zat lain"], "Kalor jenis air besar, jadi 1 kg air menyerap 4.200 J untuk naik 1 °C saja.", "Lihat angka kalor jenis air.", stim=S)
t.tf(2, "Untuk kenaikan suhu yang sama, 1 kg air membutuhkan kalor lebih dari dua kali 1 kg minyak goreng.", True, "Bandingkan kalor jenisnya: 4.200 : 2.000 = 2,1 kali.", "Bagi kedua kalor jenisnya.", stim=S)
t.angka(1, "Suhu 27 °C sama dengan berapa kelvin? (gunakan 273)", 300, "K", "K = °C + 273 = 27 + 273 = 300 K.", "Skala kelvin bergeser 273 dari Celsius.", cek="27+273")
t.angka(2, "Suhu tubuh 37 °C sama dengan berapa derajat Fahrenheit?", 98.6, "°F", "37 × 9/5 + 32 = 66,6 + 32 = 98,6 °F.", "Kalikan 9/5 lalu tambah 32.", cek="37*9/5+32")
t.mc(1, "Celah kecil pada sambungan rel kereta dibuat agar …", ["rel tidak melengkung saat memuai", "kereta melaju lebih pelan", "air hujan mudah mengalir", "rel lebih hemat bahan"], "Rel memuai pada siang yang panas. Tanpa celah, rel saling mendorong dan melengkung.", "Apa yang terjadi pada panjang logam saat panas?")
t.angka(3, "Batang aluminium 2 m dipanaskan dari 20 °C ke 120 °C (α = 0,000024/°C). Berapa milimeter pertambahan panjangnya?", 4.8, "mm", "ΔL = 2 × 0,000024 × 100 = 0,0048 m = 4,8 mm.", "Hitung dalam meter, lalu ubah ke milimeter.", cek="2*0.000024*100*1000")
S = "Termos memiliki dinding ganda dengan ruang hampa di antaranya, lapisan mengilap seperti cermin, dan tutup dari bahan plastik/gabus."
t.match(2, "Pasangkan bagian termos dengan perpindahan kalor yang terutama dihambatnya.", [("ruang hampa", "konduksi dan konveksi lewat dinding"), ("lapisan mengilap", "radiasi"), ("tutup rapat", "uap dan udara panas yang keluar")], "Tanpa zat tidak ada konduksi dan konveksi; permukaan mengilap memantulkan radiasi; tutup mencegah udara panas naik keluar.", "Perpindahan kalor mana yang tidak bisa terjadi tanpa zat?", stim=S)
t.mc(2, "Apakah termos juga dapat menjaga es tetap dingin?", ["Ya, karena kalor dari luar sulit masuk", "Ya, karena termos menghasilkan dingin", "Tidak, karena termos hanya untuk minuman panas", "Tidak, karena ruang hampa menyimpan panas"], "Termos menghambat perpindahan kalor ke dua arah, dari dalam ke luar maupun sebaliknya.", "Ke arah mana kalor bergerak bila isinya es?", stim=S)
t.mc(2, "Pada siang hari angin bertiup dari laut ke darat karena …", ["udara di atas darat lebih panas dan naik", "udara di atas laut lebih panas dan naik", "laut mendorong udara dengan ombaknya", "darat menarik udara dengan gravitasi"], "Daratan lebih cepat panas. Udaranya memuai dan naik, lalu digantikan udara sejuk dari laut.", "Mana yang lebih cepat panas, pasir atau air laut?")
t.fill(1, "Kalor yang berpindah tanpa zat perantara disebut perpindahan secara ___.", ["radiasi", "konduksi", "konveksi", "evaporasi"], "Radiasi berupa gelombang, sehingga dapat melewati ruang hampa antariksa.", "Bagaimana panas Matahari sampai ke Bumi?")
t.sort(1, "Suhu lima benda (°C). Urutkan dari yang terpanas.", [28, 95, -5, 37, 60], "95 °C (air hampir mendidih) sampai −5 °C (es dari pembeku).", "Bilangan terbesar lebih dulu.", desc=True)
t.urut(2, "Susun kejadian saat air dalam panci dipanaskan dari bawah.", ["Air di dasar panci menerima kalor", "Air di dasar memuai dan menjadi lebih renggang", "Air panas naik", "Air yang lebih dingin turun menggantikannya", "Terbentuk arus konveksi"], "Pemuaian menurunkan massa jenis, sehingga air panas naik dan air dingin turun.", "Bagian mana yang pertama kali bersentuhan dengan sumber panas?")
t.mc(3, "Kursi besi dan bangku kayu berada semalaman di teras yang sama. Pagi hari, besi terasa lebih dingin. Pernyataan yang benar …", ["Suhunya sama, besi lebih cepat mengambil kalor tangan", "Suhu besi lebih rendah daripada suhu kayu", "Kayu menghasilkan panas sendiri sepanjang malam", "Tangan kita mengalirkan dingin ke besi"], "Keduanya sudah setimbang dengan udara. Besi konduktor, sehingga kalor tangan cepat mengalir ke besi.", "Rasa dingin bergantung pada kecepatan kalor meninggalkan tangan.")
t.mc(1, "Teko logam sebaiknya diberi gagang dari kayu atau plastik karena bahan itu …", ["sulit menghantarkan kalor", "mudah menghantarkan kalor", "memuai lebih besar daripada logam", "memantulkan semua panas"], "Isolator menghambat kalor sampai ke tangan.", "Sifat apa yang melindungi tanganmu?")

# ---------------------------------------------------------------- gerak gaya
t = M.topik(
    "gerak_gaya", 7, "Gerak dan Gaya",
    "Gerobak pasar macet di tanah becek. Mendorong lebih kuat bukan satu-satunya jalan.",
    ("Massa dan Berat", "Di Bulan massamu tetap, tetapi beratmu hanya sekitar seperenam berat di Bumi."),
    "Pemahaman IPA: gerak lurus, resultan gaya, dan hukum Newton",
    dict(title="Mengapa Benda Bergerak dan Berhenti",
         intro="Saat mobil direm mendadak, tubuhmu terlempar ke depan. Tidak ada yang mendorong. Lalu mengapa?",
         points=["Jarak adalah panjang lintasan; perpindahan adalah perubahan posisi dari awal ke akhir beserta arahnya.",
                 "Kelajuan rata-rata = jarak : waktu. Percepatan = perubahan kecepatan : waktu.",
                 "Hukum I Newton: bila resultan gaya nol, benda diam tetap diam dan benda bergerak tetap lurus dengan kecepatan tetap.",
                 "Hukum II Newton: a = ΣF : m. Gaya lebih besar mempercepat, massa lebih besar memperlambat perubahan.",
                 "Hukum III Newton: aksi dan reaksi sama besar, berlawanan arah, dan bekerja pada dua benda berbeda.",
                 "Berat w = m × g, dalam newton. Massa dalam kilogram."],
         example="Gerobak 50 kg didorong 120 N, gesekannya 20 N. ΣF = 100 N, jadi a = 100 : 50 = 2 m/s².",
         real_life="Sabuk pengaman, rem sepeda, pelumas mesin, dan alur pada ban.",
         misconception="Mengira benda selalu butuh gaya agar terus bergerak. Yang menghentikannya justru gaya gesek."))
t.mc(1, "Satuan SI untuk gaya adalah …", ["newton", "joule", "kilogram", "pascal"], "Satu newton adalah gaya yang mempercepat massa 1 kg sebesar 1 m/s².", "Diambil dari nama ilmuwan yang merumuskan hukum gerak.")
t.match(1, "Pasangkan peristiwa dengan hukum Newton.", [("penumpang terdorong ke depan saat bus direm", "Hukum I"), ("gerobak kosong lebih mudah dipercepat", "Hukum II"), ("dayung mendorong air, perahu maju", "Hukum III")], "Hukum I tentang kelembaman, Hukum II tentang gaya–massa–percepatan, Hukum III tentang aksi–reaksi.", "Cari kata kuncinya: tetap bergerak, massa, atau pasangan dorongan.")
t.classify(1, "Gaya sentuh atau gaya tak sentuh?", {"Gaya sentuh": ["gaya gesek", "dorongan tangan", "tarikan tali"], "Gaya tak sentuh": ["gaya gravitasi", "gaya magnet", "gaya listrik statis"]}, "Gaya tak sentuh bekerja walaupun kedua benda tidak bersinggungan.", "Apakah kedua benda harus bersinggungan?")
t.tf(1, "Benda yang bergerak lurus dengan kecepatan tetap memiliki resultan gaya nol.", True, "Tanpa percepatan berarti gaya-gayanya saling meniadakan (Hukum I Newton).", "Adakah perubahan kecepatan?")
t.tf(2, "Gaya aksi dan reaksi saling meniadakan sehingga benda tidak bisa bergerak.", False, "Keduanya bekerja pada benda yang berbeda, jadi tidak saling meniadakan.", "Pada benda mana masing-masing gaya bekerja?")
t.angka(1, "Naya bersepeda 6 km dalam 0,5 jam. Berapa km/jam kelajuan rata-ratanya?", 12, "km/jam", "v = s : t = 6 : 0,5 = 12 km/jam.", "Jarak dibagi waktu.", cek="6/0.5")
t.angka(2, "Raka berjalan 30 m ke timur, lalu 40 m ke utara. Berapa meter perpindahannya?", 50, "m", "Jaraknya 70 m, tetapi perpindahannya garis lurus awal–akhir: √(30² + 40²) = 50 m.", "Tarik garis lurus dari titik awal ke titik akhir.", cek="sqrt(30**2+40**2)")
S = "Gerobak pasar bermassa 60 kg (dengan muatan).\nPermukaan | Gaya gesek\nsemen | 30 N\ntanah kering | 60 N\ntanah becek | 120 N\nPak Tarno mendorong mendatar dengan gaya 150 N."
t.angka(1, "Di atas semen, berapa m/s² percepatan gerobak?", 2, "m/s²", "ΣF = 150 − 30 = 120 N. a = 120 : 60 = 2 m/s².", "Kurangi dorongan dengan gesekan, lalu bagi massa.", cek="(150-30)/60", stim=S)
t.mc(2, "Di tanah becek, percepatannya menjadi …", pilih(0.5, 2.5, 4.5, 2, f=sat("m/s²")), "ΣF = 150 − 120 = 30 N; a = 30 : 60 = 0,5 m/s².", "Cari resultan gayanya dulu.", cek="(150-120)/60", stim=S)
t.mc(3, "Cara mana yang membuat percepatan di tanah becek menjadi 1,5 m/s² tanpa mengurangi muatan?", ["dibantu teman yang mendorong 60 N searah", "dibantu teman yang mendorong 90 N searah", "mendorong dari sisi depan gerobak", "menambah muatan 20 kg agar stabil"], "Perlu ΣF = 60 × 1,5 = 90 N, sehingga dorongan 90 + 120 = 210 N, yaitu tambahan 60 N.", "Hitung dulu resultan gaya yang diperlukan.", stim=S)
t.tf(2, "Di tanah kering, bila Pak Tarno mendorong tepat 60 N saat gerobak sudah bergerak, gerobak melaju dengan kecepatan tetap.", True, "Dorongan sama besar dengan gesekan, sehingga resultannya nol.", "Berapa resultan gayanya?", stim=S)
t.angka(1, "Berapa newton berat karung beras 25 kg? (g = 10 m/s²)", 250, "N", "w = m × g = 25 × 10 = 250 N.", "Berat adalah gaya gravitasi pada benda.", cek="25*10")
S = "Data perjalanan sepeda Raka\nWaktu (s) | Jarak dari rumah (m)\n0 | 0\n10 | 50\n20 | 100\n30 | 100\n40 | 180"
t.mc(2, "Apa yang terjadi antara detik ke-20 dan ke-30?", ["Raka berhenti", "Raka melaju tetap", "Raka pulang ke rumah", "Raka bertambah cepat"], "Jaraknya tetap 100 m, artinya posisinya tidak berubah.", "Apakah jaraknya berubah?", stim=S)
t.angka(2, "Berapa m/s kelajuan rata-rata Raka selama 40 detik?", 4.5, "m/s", "180 m : 40 s = 4,5 m/s, termasuk waktu berhenti.", "Pakai jarak total dan waktu total.", cek="180/40", stim=S)
t.mc(3, "Pada selang mana Raka paling cepat?", ["detik 30–40", "detik 0–10", "detik 10–20", "detik 20–30"], "Selang 30–40: 80 m dalam 10 s = 8 m/s. Dua selang pertama hanya 5 m/s.", "Hitung jarak yang ditempuh tiap 10 detik.", stim=S)
t.angka(2, "Mobil dari keadaan diam mencapai 20 m/s dalam 8 detik. Berapa m/s² percepatannya?", 2.5, "m/s²", "a = (20 − 0) : 8 = 2,5 m/s².", "Perubahan kecepatan dibagi waktu.", cek="20/8")
t.mc(1, "Saat bus tiba-tiba maju, penumpang yang berdiri terdorong ke belakang karena …", ["tubuh cenderung tetap diam", "bus mendorong udara ke belakang", "gravitasi berubah arah", "berat penumpang bertambah"], "Kaki ikut bus, sedangkan tubuh bagian atas cenderung tetap diam. Itulah kelembaman.", "Tubuh tadinya diam atau bergerak?")
t.fill(1, "Alur pada ban dibuat untuk ___ gaya gesek dengan jalan.", ["menambah", "menghilangkan", "mengurangi", "membalik"], "Alur membuang air sehingga karet tetap mencengkeram jalan. Gesekan di sini menguntungkan.", "Apakah kamu ingin ban mudah tergelincir?")
t.classify(2, "Gesekan menguntungkan atau merugikan?", {"Menguntungkan": ["rem sepeda", "sol sepatu di lantai", "menulis dengan pensil"], "Merugikan": ["poros roda gerobak yang aus", "mesin yang cepat panas", "lambung kapal yang menahan laju"]}, "Gesekan membantu saat kita ingin mencengkeram atau berhenti, dan merugikan saat membuang energi atau mengikis bagian mesin.", "Apakah kita ingin menambah atau mengurangi gesekannya?")
t.sort(1, "Kelajuan lima kendaraan (km/jam). Urutkan dari yang paling lambat.", [60, 15, 90, 5, 40], "5, 15, 40, 60, 90. Satuannya sama sehingga bisa langsung dibandingkan.", "Mulai dari yang seperti orang berjalan kaki.")
t.mc(3, "Dua tim tarik tambang: tim kiri 420 N, tim kanan 380 N. Resultan gaya pada tali adalah …", ["40 N ke kiri", "800 N ke kiri", "40 N ke kanan", "400 N ke kanan"], "Gaya berlawanan arah dikurangkan: 420 − 380 = 40 N, searah gaya yang lebih besar.", "Arahnya berlawanan, jadi dijumlah atau dikurang?")
t.mc(2, "Astronaut bermassa 70 kg di Bulan (g = 1,6 m/s²) memiliki …", ["massa 70 kg dan berat 112 N", "massa 11,2 kg dan berat 70 N", "massa 70 kg dan berat 700 N", "massa 112 kg dan berat 70 N"], "Massa tidak berubah. Beratnya 70 × 1,6 = 112 N.", "Yang bergantung pada gravitasi hanya salah satunya.")
t.mc(1, "Perahu maju ketika dayung mendorong air ke belakang. Gaya yang mendorong perahu ke depan berasal dari …", ["reaksi air terhadap dayung", "berat dayung", "angin yang ditimbulkan dayung", "gesekan udara"], "Dayung mendorong air ke belakang (aksi), air mendorong dayung ke depan (reaksi).", "Bila dayung mendorong air, apa balasan air?")
t.urut(3, "Gaya 100 N mendorong empat benda tanpa gesekan. Susun dari yang percepatannya paling kecil.", ["lemari 100 kg", "gerobak 50 kg", "sepeda 20 kg", "kotak 5 kg"], "a = F : m, yaitu 1; 2; 5; dan 20 m/s². Massa besar sulit dipercepat.", "Gaya sama; siapa yang paling sulit dipercepat?")
S = "Jarak berhenti sepeda motor yang sama\nKelajuan | Jalan kering | Jalan basah\n30 km/jam | 13 m | 18 m\n60 km/jam | 36 m | 55 m"
t.mc(2, "Mengapa jarak berhenti di jalan basah lebih panjang?", ["Gaya gesek antara ban dan jalan berkurang", "Massa motor bertambah karena air", "Gravitasi lebih lemah saat hujan", "Motor melaju lebih cepat di jalan basah"], "Lapisan air mengurangi gesekan, sehingga perlambatannya lebih kecil.", "Gaya apa yang menghentikan motor?", stim=S)
t.tf(3, "Bila kelajuan digandakan, jarak berhentinya hanya menjadi dua kali.", False, "Di jalan kering 13 m menjadi 36 m, hampir tiga kali. Karena itu mengebut jauh lebih berbahaya daripada dugaan orang.", "Bandingkan 13 m dengan 36 m.", stim=S)

# ---------------------------------------------------------------- klasifikasi
t = M.topik(
    "klasifikasi", 7, "Klasifikasi Makhluk Hidup",
    "Naya memotret dua puluh makhluk di sawah. Tanpa pengelompokan, albumnya hanya tumpukan foto.",
    ("Nama Dua Kata", "Nama ilmiah terdiri atas genus dan penunjuk spesies, misalnya Oryza sativa untuk padi."),
    "Pemahaman IPA: ciri makhluk hidup, klasifikasi, dan kunci determinasi",
    dict(title="Merapikan Keanekaragaman",
         intro="Paus menyusui anaknya, kelelawar terbang, dan pinguin tak bisa terbang. Kalau dikelompokkan hanya dari tempat hidup, semuanya akan salah tempat.",
         points=["Ciri makhluk hidup antara lain bernapas, bergerak, memerlukan makanan, peka rangsang, tumbuh, berkembang biak, dan mengeluarkan zat sisa.",
                 "Klasifikasi mengelompokkan makhluk hidup berdasarkan persamaan dan perbedaan ciri.",
                 "Tingkatannya dari terbesar: kingdom, filum/divisi, kelas, ordo, famili, genus, spesies. Makin ke bawah makin banyak persamaannya.",
                 "Lima kingdom yang umum dipelajari: Monera, Protista, Fungi, Plantae, dan Animalia.",
                 "Kunci determinasi memuat pasangan pernyataan berlawanan untuk mengenali makhluk hidup.",
                 "Vertebrata: ikan, amfibi, reptil, burung, dan mamalia."],
         example="Kelelawar punya rambut dan menyusui anaknya, maka termasuk mamalia walaupun bisa terbang.",
         real_life="Mengenali jamur beracun, memilih pestisida yang tepat, dan mendata satwa langka.",
         misconception="Jamur dikira tumbuhan. Jamur tidak berklorofil dan tidak berfotosintesis, sehingga masuk kingdom sendiri."))
t.urut(1, "Susun tingkat klasifikasi hewan dari yang terbesar.", ["Kingdom", "Filum", "Kelas", "Ordo", "Famili", "Genus", "Spesies"], "Makin ke bawah, anggotanya makin sedikit dan persamaannya makin banyak.", "Mulai dari kelompok yang memuat semua hewan.")
t.mc(1, "Dua makhluk hidup dalam genus yang sama pasti juga berada dalam … yang sama.", ["famili", "spesies", "habitat", "ukuran"], "Genus adalah bagian dari famili, sehingga segenus berarti sefamili. Spesiesnya bisa berbeda.", "Tingkat mana yang lebih besar daripada genus?")
t.classify(1, "Kelompokkan hewan vertebrata ini.", {"Mamalia": ["paus", "kelelawar"], "Burung": ["pinguin", "bebek"], "Reptil": ["penyu", "biawak"], "Amfibi": ["katak", "kodok"]}, "Mamalia menyusui, burung berbulu, reptil bersisik keras, amfibi berkulit lembap dan bermetamorfosis.", "Perhatikan penutup tubuh dan cara merawat anaknya, bukan tempat hidupnya.")
t.match(1, "Pasangkan kingdom dengan contohnya.", [("Monera", "bakteri"), ("Protista", "amoeba"), ("Fungi", "jamur tiram"), ("Plantae", "paku"), ("Animalia", "cacing tanah")], "Monera belum memiliki membran inti; Fungi tidak berklorofil; Plantae berfotosintesis; Animalia memakan makhluk lain.", "Mulai dari yang paling kamu kenal.")
t.tf(1, "Paus termasuk ikan karena hidup di laut.", False, "Paus bernapas dengan paru-paru dan menyusui anaknya, sehingga termasuk mamalia.", "Bagaimana paus bernapas dan memberi makan anaknya?")
t.tf(1, "Nama ilmiah Oryza sativa ditulis dengan huruf awal kapital hanya pada kata pertama.", True, "Genus berawal kapital, penunjuk spesies huruf kecil, dan keduanya dicetak miring atau digarisbawahi.", "Perhatikan penulisan namanya di soal.")
t.mc(1, "Jamur tidak dimasukkan ke kingdom Plantae karena …", ["tidak dapat membuat makanan sendiri", "tumbuh di tempat yang lembap", "ukurannya lebih kecil daripada tumbuhan", "tidak pernah berkembang biak"], "Jamur tidak berfotosintesis; ia menyerap zat organik dari lingkungannya.", "Dari mana jamur memperoleh makanannya?")
S = "Kunci determinasi hewan sawah\n1a. Memiliki tulang belakang → 2\n1b. Tidak memiliki tulang belakang → 4\n2a. Tubuh berbulu → burung blekok\n2b. Tubuh tidak berbulu → 3\n3a. Kulit bersisik → ular sawah\n3b. Kulit licin tanpa sisik → katak\n4a. Bercangkang → keong\n4b. Tidak bercangkang → belalang"
t.mc(2, "Hewan dengan rumus 1a–2b–3b adalah …", ["katak", "ular sawah", "burung blekok", "keong"], "Bertulang belakang, tidak berbulu, dan berkulit licin menuju katak.", "Ikuti langkahnya satu per satu.", stim=S)
t.fill(2, "Rumus determinasi untuk keong adalah ___.", ["1b–4a", "1b–4b", "1a–2b–3a", "1a–4a"], "Keong tidak bertulang belakang (1b → 4) dan bercangkang (4a).", "Mulai dari ada tidaknya tulang belakang.", stim=S)
t.mc(3, "Naya menemukan ikan gabus dan mengikuti kunci itu sampai 'ular sawah'. Perbaikan yang tepat pada kunci adalah …", ["menambah pilihan bersirip atau tidak setelah 3a", "menghapus pernyataan 1a dan 1b", "mengganti nama ular sawah menjadi ikan", "menambah pilihan warna tubuh pada langkah 1"], "Ikan dan ular sama-sama bersisik. Ciri sirip/insang memisahkan keduanya dengan jelas; warna mudah berubah-ubah.", "Ciri tetap apa yang membedakan ikan dan ular?", stim=S)
S = "Hewan | Penutup tubuh | Alat napas | Cara berkembang biak\nP | rambut | paru-paru | beranak, menyusui\nQ | bulu | paru-paru | bertelur\nR | sisik | insang | bertelur\nS | kulit lembap | paru-paru dan kulit | bertelur di air"
t.mc(2, "Hewan S termasuk kelompok …", ["amfibi", "reptil", "ikan", "mamalia"], "Kulit lembap yang membantu bernapas dan telur di air adalah ciri amfibi dewasa seperti katak.", "Hewan apa yang bernapas dengan paru-paru sekaligus kulit?", stim=S)
t.mc(2, "Hewan mana yang paling mungkin adalah burung?", ["Q", "P", "R", "S"], "Bulu hanya dimiliki burung. Banyak kelompok lain juga bertelur, jadi bertelur saja tidak cukup.", "Ciri mana yang hanya dimiliki burung?", stim=S)
t.tf(3, "Karena Q, R, dan S sama-sama bertelur, ketiganya harus dimasukkan dalam satu kelas.", False, "Satu persamaan tidak cukup. Penutup tubuh dan alat napasnya berbeda, sehingga kelasnya berbeda.", "Apakah satu ciri yang sama sudah cukup?", stim=S)
t.mc(1, "Robot bisa bergerak dan memerlukan energi, tetapi bukan makhluk hidup karena robot tidak …", ["tumbuh dan berkembang biak", "bergerak dari satu tempat ke tempat lain", "memerlukan energi dari baterai", "merespons sentuhan pada sensornya"], "Makhluk hidup menunjukkan seluruh ciri kehidupan secara bersama, termasuk tumbuh dan berkembang biak.", "Ciri mana yang tidak mungkin dilakukan robot?")
t.classify(2, "Tumbuhan monokotil atau dikotil?", {"Monokotil": ["padi", "jagung", "kelapa"], "Dikotil": ["mangga", "kacang tanah", "cabai"]}, "Monokotil: satu keping biji, tulang daun sejajar atau melengkung, akar serabut. Dikotil: dua keping biji, tulang daun menyirip atau menjari, akar tunggang.", "Bayangkan bentuk akar dan tulang daunnya.")
t.mc(2, "Harimau (Panthera tigris) dan macan tutul (Panthera pardus) …", ["satu genus, berbeda spesies", "satu spesies, berbeda genus", "berbeda famili", "sama sekali tidak berkerabat"], "Kata pertama menunjukkan genus yang sama, kata kedua menunjukkan spesies yang berbeda.", "Bandingkan kata pertama dan kata kedua namanya.")
t.angka(1, "Serangga dewasa memiliki berapa pasang kaki?", 3, "pasang", "Serangga berkaki 6, yaitu 3 pasang. Laba-laba berkaki 8, jadi bukan serangga.", "Hitung kaki belalang, lalu bagi dua.", cek="6/2")
t.mc(2, "Laba-laba tidak termasuk serangga karena …", ["kakinya delapan, bukan enam", "hidupnya tidak pernah di air", "memakan hewan lain", "ukurannya terlalu besar"], "Serangga berkaki enam, punya sepasang antena, dan tubuhnya terbagi tiga bagian.", "Hitung kakinya.")
S = "Di waduk Sukajati ditemukan makhluk bersel satu, berwarna hijau, bergerak dengan bulu cambuk, dan memiliki membran inti."
t.mc(3, "Makhluk itu paling tepat dimasukkan ke kingdom …", ["Protista", "Monera", "Plantae", "Animalia"], "Bersel satu dan memiliki membran inti: bukan Monera (tanpa membran inti), bukan pula tumbuhan atau hewan yang bersel banyak. Contohnya Euglena.", "Ciri 'memiliki membran inti' menyingkirkan satu kingdom.", stim=S)
t.tf(2, "Warna hijau saja cukup untuk menggolongkan makhluk itu sebagai tumbuhan.", False, "Beberapa protista dan bakteri juga memiliki klorofil. Jumlah sel dan struktur lain harus diperiksa.", "Adakah makhluk hijau yang bukan tumbuhan?", stim=S)
t.angka(3, "Kunci determinasi yang setiap langkahnya bercabang dua dapat membedakan paling banyak berapa jenis setelah 4 langkah?", 16, "jenis", "Tiap langkah melipatduakan cabang: 2⁴ = 16 jenis.", "Setelah 1 langkah ada 2 cabang, setelah 2 langkah ada 4.", cek="2**4")
t.sort(1, "Banyak kaki pada kepiting, belalang, ayam, dan cacing adalah 10, 6, 2, dan 0. Urutkan dari yang paling sedikit.", [10, 6, 2, 0], "Cacing 0, ayam 2, belalang 6, kepiting 10 (termasuk sepasang capit).", "Hewan mana yang tidak berkaki?")
t.mc(3, "Mengapa ilmuwan memakai nama ilmiah, bukan nama daerah?", ["Satu makhluk bisa punya banyak nama daerah", "Nama ilmiah lebih pendek dan mudah diucapkan", "Nama daerah selalu salah secara ilmiah", "Nama ilmiah berubah di setiap negara"], "Singkong disebut ubi kayu, ketela pohon, atau pohung; nama ilmiahnya satu, Manihot esculenta, di seluruh dunia.", "Apa yang terjadi bila satu tumbuhan punya lima sebutan?")
t.fill(1, "Hewan yang tidak memiliki tulang belakang disebut ___.", ["invertebrata", "vertebrata", "mamalia", "amfibi"], "Awalan in- berarti tidak. Contohnya serangga, cacing, dan ubur-ubur.", "Lawan dari kelompok hewan bertulang belakang.")

# ---------------------------------------------------------------- ekologi
t = M.topik(
    "ekologi", 7, "Ekologi dan Keanekaragaman Hayati",
    "Ular dibunuh, tikus meledak, padi habis. Sawah Sukajati memberi pelajaran yang mahal.",
    ("Garis Wallace", "Fauna Indonesia bagian barat mirip Asia, bagian timur mirip Australia, dan di tengahnya ada wilayah peralihan yang unik."),
    "Pemahaman IPA: interaksi makhluk hidup, aliran energi, dan pelestarian lingkungan",
    dict(title="Semua Saling Terhubung",
         intro="Warga membasmi ular karena takut. Tiga bulan kemudian mereka justru takut tidak panen. Di ekosistem, mencabut satu benang bisa mengurai seluruh kain.",
         points=["Ekosistem terdiri atas komponen biotik (makhluk hidup) dan abiotik (air, tanah, cahaya, suhu).",
                 "Urutan satuan: individu, populasi, komunitas, ekosistem, bioma, biosfer.",
                 "Produsen membuat makanan sendiri, konsumen memakan makhluk lain, dekomposer mengurai sisa menjadi zat hara.",
                 "Energi berkurang tiap naik tingkat; kira-kira hanya 10% yang tersimpan di tingkat berikutnya.",
                 "Simbiosis: mutualisme (untung–untung), komensalisme (untung–netral), parasitisme (untung–rugi).",
                 "Keanekaragaman hayati Indonesia tinggi, tetapi terancam perusakan habitat, perburuan, pencemaran, dan spesies asing invasif."],
         example="Rumput 10.000 kJ → belalang 1.000 kJ → katak 100 kJ → ular 10 kJ. Itu sebabnya ular jauh lebih sedikit daripada belalang.",
         real_life="Burung hantu dipelihara petani sebagai pengendali tikus alami.",
         misconception="Pemangsa dianggap selalu merugikan. Padahal pemangsa menjaga jumlah mangsa tetap seimbang."))
t.mc(1, "Sekelompok tikus sawah di satu petak pada waktu yang sama disebut …", ["populasi", "komunitas", "ekosistem", "individu"], "Populasi adalah kumpulan individu sejenis di tempat dan waktu yang sama.", "Kelompok ini hanya terdiri atas satu jenis.")
t.urut(1, "Susun satuan kehidupan dari yang terkecil.", ["individu", "populasi", "komunitas", "ekosistem", "biosfer"], "Populasi sejenis; komunitas kumpulan berbagai populasi; ekosistem menambahkan lingkungan tak hidup.", "Mulai dari satu ekor saja.")
t.classify(1, "Komponen biotik atau abiotik?", {"Biotik": ["cacing tanah", "lumut", "bakteri"], "Abiotik": ["cahaya matahari", "kelembapan udara", "batu"]}, "Biotik adalah makhluk hidup, sekecil apa pun; abiotik adalah lingkungan tak hidup.", "Apakah ia makhluk hidup?")
t.match(1, "Pasangkan interaksi dengan jenis simbiosisnya.", [("lebah dan bunga", "mutualisme"), ("anggrek dan pohon inang", "komensalisme"), ("benalu dan pohon mangga", "parasitisme")], "Lebah dan bunga sama-sama untung; anggrek menumpang tanpa merugikan; benalu menyerap air dan mineral dari pohon.", "Siapa yang untung, siapa yang rugi?")
t.tf(1, "Dekomposer seperti jamur dan bakteri mengembalikan zat hara ke tanah.", True, "Sisa makhluk hidup diurai menjadi zat sederhana yang diserap lagi oleh tumbuhan.", "Apa yang terjadi pada daun gugur setelah beberapa bulan?")
S = "Jaring-jaring makanan sawah: padi → tikus, padi → belalang, belalang → katak, katak → ular, tikus → ular, ular → elang, tikus → elang."
t.mc(1, "Produsen pada jaring-jaring itu adalah …", ["padi", "tikus", "elang", "belalang"], "Padi membuat makanannya sendiri lewat fotosintesis.", "Siapa yang tidak memakan siapa pun?", stim=S)
t.mc(2, "Bila semua ular dibasmi, dampak pertama yang paling mungkin adalah …", ["tikus dan katak bertambah", "tikus dan padi bertambah", "belalang dan elang bertambah", "padi dan katak berkurang"], "Pemangsa tikus dan katak berkurang, sehingga keduanya bertambah lebih dulu. Akibat lanjutannya, padi berkurang karena tikus.", "Siapa saja yang dimakan ular?", stim=S)
t.mc(3, "Petani memasang rumah burung hantu, pemakan tikus. Mengapa cara ini lebih berkelanjutan daripada racun tikus?", ["Racun dapat ikut membunuh ular dan elang pemakan tikus", "Burung hantu menghabiskan seluruh tikus selamanya", "Racun membuat padi tumbuh terlalu cepat", "Burung hantu juga memakan belalang dan padi"], "Racun berpindah lewat rantai makanan sehingga pemangsa alami ikut mati, dan tikus kembali meledak.", "Siapa yang memakan tikus beracun?", stim=S)
t.angka(2, "Bila padi menyimpan 20.000 kJ dan hanya 10% berpindah tiap tingkat, berapa kJ yang sampai ke ular lewat tikus?", 200, "kJ", "Padi 20.000 → tikus 2.000 → ular 200 kJ.", "Hitung satu tingkat demi satu tingkat.", cek="20000*0.1*0.1", stim=S)
t.tf(2, "Tikus pada jaring-jaring itu berperan sebagai konsumen tingkat I.", True, "Tikus memakan padi (produsen) secara langsung.", "Apa makanan tikus di sini?", stim=S)
S = "Hasil pendataan sawah\nTahun | Ular | Tikus | Panen (ton)\n2023 | 40 | 200 | 12\n2024 | 15 | 520 | 9\n2025 | 6 | 900 | 5"
t.mc(2, "Hubungan yang ditunjukkan data adalah …", ["ular berkurang, tikus bertambah, panen turun", "ular dan tikus sama-sama berkurang", "panen naik setiap kali jumlah tikus bertambah", "banyak ular tidak berubah tiap tahun"], "Ketiga kolom bergerak bersama: 40 → 6, 200 → 900, dan 12 → 5.", "Baca tiap kolom dari atas ke bawah.", stim=S)
t.angka(2, "Berapa ton panen berkurang dari 2023 ke 2025?", 7, "ton", "12 − 5 = 7 ton selama dua tahun.", "Bandingkan baris pertama dan terakhir.", cek="12-5", stim=S)
t.tf(3, "Data itu sudah membuktikan bahwa berkurangnya ular adalah satu-satunya penyebab panen turun.", False, "Data menunjukkan hubungan yang sejalan, tetapi kekeringan, hama lain, atau pupuk juga bisa berperan. Perlu penyelidikan lanjutan.", "Adakah faktor lain yang tidak tercatat?", stim=S)
t.mc(1, "Hubungan harimau dan rusa di hutan adalah contoh …", ["predasi", "kompetisi", "mutualisme", "komensalisme"], "Predasi adalah hubungan pemangsa dan mangsa.", "Apa yang dilakukan harimau terhadap rusa?")
t.fill(1, "Dua ekor kambing jantan berebut rumput yang sedikit. Interaksi ini disebut ___.", ["kompetisi", "simbiosis", "predasi", "netralisme"], "Kompetisi terjadi bila sumber daya terbatas diperebutkan.", "Keduanya menginginkan hal yang sama.")
t.mc(2, "Komodo hanya hidup alami di beberapa pulau di Nusa Tenggara. Hewan seperti ini disebut …", ["endemik", "invasif", "domestik", "migran"], "Spesies endemik hanya ditemukan alami di wilayah tertentu, sehingga lebih rentan punah.", "Istilah untuk spesies yang asli dan terbatas di satu wilayah.")
t.classify(2, "Pelestarian in situ atau ex situ?", {"In situ (di habitat asli)": ["taman nasional", "cagar alam", "suaka margasatwa"], "Ex situ (di luar habitat asli)": ["kebun raya", "kebun binatang", "bank benih"]}, "In situ melindungi makhluk hidup beserta habitatnya; ex situ memindahkannya ke tempat yang diawasi.", "Apakah makhluk itu tetap di habitat aslinya?")
S = "Eceng gondok, tumbuhan asing, menutup 70% permukaan waduk. Air di bawahnya gelap dan ikan mulai mati."
t.mc(3, "Rangkaian penyebab yang paling masuk akal adalah …", ["cahaya terhalang, tumbuhan air mati, pembusukan menghabiskan oksigen", "eceng gondok memakan ikan pada malam hari", "akar eceng gondok menaikkan suhu air waduk sampai ikan kepanasan", "eceng gondok menambah terlalu banyak oksigen di air"], "Tanpa cahaya, fotosintesis di bawah air berhenti; bakteri pengurai memakai oksigen terlarut.", "Apa yang dibutuhkan tumbuhan di dalam air untuk menghasilkan oksigen?", stim=S)
t.mc(2, "Tindakan yang mengatasi masalah sekaligus bermanfaat bagi warga adalah …", ["memanen eceng gondok untuk kerajinan dan kompos", "menambah pupuk ke dalam waduk", "membiarkannya sampai menutup seluruh waduk", "membuang ikan mati ke tengah waduk"], "Pemanenan mengurangi tutupan dan memberi bahan baku. Menambah pupuk justru menyuburkan eceng gondok.", "Pilihan mana yang benar-benar mengurangi tumbuhan itu?", stim=S)
t.sort(2, "Energi pada lima tingkat piramida (kJ). Urutkan dari produsen ke konsumen puncak.", [100, 10000, 1, 1000, 10], "Energi terbesar ada pada produsen dan terus mengecil: 10.000, 1.000, 100, 10, 1.", "Energi terbesar ada di dasar piramida.", desc=True)
t.angka(3, "Seekor burung hantu memakan rata-rata 3 tikus per malam. Berapa tikus yang dimakan sepasang burung hantu dalam 30 malam?", 180, "tikus", "Dua ekor × 3 tikus × 30 malam = 180 tikus.", "Sepasang berarti dua ekor.", cek="2*3*30")
t.mc(1, "Contoh kegiatan manusia yang membantu menjaga keanekaragaman hayati adalah …", ["menanam kembali mangrove yang rusak", "membuka hutan untuk satu jenis tanaman", "melepas ikan asing ke sungai", "menangkap ikan dengan racun"], "Mangrove menjadi tempat berkembang biak ikan dan burung. Ikan asing bisa menyingkirkan jenis asli.", "Pilihan mana yang memulihkan habitat?")
t.mc(3, "Mengapa rantai makanan jarang lebih dari lima tingkat?", ["Energi yang tersisa di tingkat atas terlalu sedikit", "Hewan pemangsa tidak suka makan pemangsa lain", "Produsen selalu lebih sedikit daripada konsumen", "Dekomposer memakan semua hewan di puncak"], "Tiap tingkat kehilangan sekitar 90% energi sebagai panas, gerak, dan sisa.", "Hitung sisa energi setelah lima kali dikali 10%.")
t.tf(1, "Jumlah individu di puncak rantai makanan umumnya paling sedikit.", True, "Energi yang sampai ke puncak tinggal sedikit, sehingga hanya cukup untuk sedikit individu.", "Bandingkan banyaknya elang dan belalang di sawah.")

# ---------------------------------------------------------------- tata surya
t = M.topik(
    "tata_surya", 7, "Bumi dan Tata Surya",
    "Kakek Arsa menulis: 'Lihat ke atas dulu sebelum menunduk ke peta.' Malam di Sukajati sangat gelap dan penuh bintang.",
    ("Delapan Planet", "Sejak 2006 Pluto digolongkan sebagai planet kerdil, sehingga tata surya memiliki delapan planet."),
    "Pemahaman IPA: tata surya, gerak Bumi dan Bulan, serta pengaruhnya",
    dict(title="Rumah Kita di Antariksa",
         intro="Kamu merasa diam, padahal Bumi membawamu mengelilingi Matahari sekitar 30 kilometer setiap detik.",
         points=["Matahari adalah bintang di pusat tata surya. Delapan planet mengitarinya: Merkurius, Venus, Bumi, Mars, Jupiter, Saturnus, Uranus, Neptunus.",
                 "Empat planet dalam berbatu; Jupiter dan Saturnus raksasa gas; Uranus dan Neptunus raksasa es.",
                 "Rotasi Bumi (sekitar 24 jam) menyebabkan siang–malam dan gerak semu harian Matahari.",
                 "Revolusi Bumi (sekitar 365¼ hari) bersama kemiringan sumbunya (sekitar 23,5°) menyebabkan pergantian musim.",
                 "Fase Bulan terjadi karena bagian terang Bulan yang tampak dari Bumi berubah saat Bulan mengitari Bumi, sekitar 29,5 hari.",
                 "Gerhana Matahari: Bulan di antara Matahari dan Bumi. Gerhana Bulan: Bumi di antara Matahari dan Bulan."],
         example="Bumi berputar 360° dalam 24 jam, jadi 15° tiap jam. Beda bujur 30° berarti beda waktu 2 jam.",
         real_life="Zona waktu, kalender, pasang surut laut, dan arah kiblat atau navigasi nelayan.",
         misconception="Musim dikira terjadi karena jarak Bumi–Matahari berubah. Penyebab utamanya kemiringan sumbu Bumi."))
t.urut(1, "Susun empat planet terdekat dari Matahari.", ["Merkurius", "Venus", "Bumi", "Mars"], "Keempatnya planet berbatu. Setelah Mars terdapat sabuk asteroid, lalu Jupiter.", "Planet kita berada di urutan ketiga.")
t.angka(1, "Berapa banyak planet dalam tata surya menurut penggolongan saat ini?", 8, "planet", "Ada 8 planet. Pluto digolongkan sebagai planet kerdil sejak 2006.", "Pluto tidak dihitung sebagai planet.", cek="4+4")
t.mc(1, "Siang dan malam terjadi akibat …", ["rotasi Bumi", "revolusi Bumi", "revolusi Bulan", "gerak Matahari mengelilingi Bumi"], "Bumi berputar pada porosnya sehingga bagian yang menghadap Matahari berganti-ganti.", "Gerakan mana yang memakan waktu sekitar 24 jam?")
t.match(1, "Pasangkan benda langit dengan cirinya.", [("Jupiter", "planet terbesar"), ("Venus", "planet terpanas"), ("Saturnus", "cincinnya paling tampak"), ("Mars", "permukaannya kemerahan karena oksida besi")], "Venus lebih panas daripada Merkurius karena atmosfernya tebal dan memerangkap panas.", "Yang terdekat dengan Matahari belum tentu yang terpanas.")
t.classify(1, "Planet berbatu atau planet raksasa?", {"Berbatu": ["Merkurius", "Venus", "Mars"], "Raksasa (gas atau es)": ["Jupiter", "Uranus", "Neptunus"]}, "Empat planet dalam berbatu dan kecil; empat planet luar jauh lebih besar dan banyak tersusun dari gas atau es.", "Letaknya di dalam atau di luar sabuk asteroid?")
t.tf(1, "Bulan memancarkan cahayanya sendiri.", False, "Bulan memantulkan cahaya Matahari. Karena itu bagian terangnya berubah-ubah menurut posisinya.", "Mengapa ada bagian Bulan yang gelap?")
t.tf(2, "Venus lebih panas daripada Merkurius walaupun lebih jauh dari Matahari.", True, "Atmosfer Venus yang kaya karbon dioksida menimbulkan efek rumah kaca yang sangat kuat.", "Apa yang dimiliki Venus tetapi hampir tidak dimiliki Merkurius?")
S = "Zona waktu Indonesia: WIB = UTC+7, WITA = UTC+8, WIT = UTC+9. Setiap 15° bujur berselisih 1 jam."
t.mc(1, "Saat di Jakarta pukul 09.00 WIB, di Jayapura (WIT) pukul …", ["11.00", "07.00", "10.00", "09.00"], "WIT lebih cepat 2 jam daripada WIB karena letaknya lebih ke timur.", "Daerah yang lebih timur lebih dulu mengalami pagi.", stim=S)
t.angka(2, "Dua kota berbeda bujur 45°. Berapa jam selisih waktu mataharinya?", 3, "jam", "45° : 15° per jam = 3 jam.", "Bumi berputar 15° setiap jam.", cek="45/15", stim=S)
t.mc(3, "Pertandingan dimulai pukul 19.00 WITA dan berlangsung 2 jam. Penonton di Medan (WIB) melihatnya selesai pukul …", ["20.00 WIB", "21.00 WIB", "22.00 WIB", "18.00 WIB"], "Mulai 18.00 WIB, ditambah 2 jam menjadi 20.00 WIB.", "Ubah dulu waktu mulainya ke WIB.", stim=S)
S = "Planet | Jarak dari Matahari (SA) | Kala revolusi\nVenus | 0,7 | 225 hari\nBumi | 1 | 365 hari\nMars | 1,5 | 687 hari\nJupiter | 5,2 | 12 tahun\n(1 SA = jarak rata-rata Bumi–Matahari, sekitar 150 juta km)"
t.mc(2, "Pola yang tampak pada tabel adalah …", ["makin jauh dari Matahari, makin lama revolusinya", "makin jauh dari Matahari, makin singkat revolusinya", "semua planet berevolusi sama lama", "planet yang lebih besar selalu lebih cepat"], "Planet jauh menempuh lintasan lebih panjang dan bergerak lebih lambat.", "Baca kedua kolom dari atas ke bawah.", stim=S)
t.angka(2, "Berapa juta kilometer jarak rata-rata Mars dari Matahari?", 225, "juta km", "1,5 × 150 juta = 225 juta km.", "Kalikan jarak dalam SA dengan 150 juta.", cek="1.5*150", stim=S)
t.mc(3, "Seorang anak berumur 24 tahun Bumi. Bila dihitung dengan tahun Jupiter, umurnya sekitar …", pilih(2, 12, 288, 36, f=sat("tahun Jupiter")), "Satu tahun Jupiter = 12 tahun Bumi, jadi 24 : 12 = 2.", "Berapa kali Jupiter mengitari Matahari dalam 24 tahun?", cek="24/12", stim=S)
t.mc(2, "Penyebab utama pergantian musim di belahan utara dan selatan Bumi adalah …", ["sumbu Bumi miring saat mengitari Matahari", "jarak Bumi ke Matahari berubah jauh", "Matahari berubah-ubah suhunya", "Bulan menghalangi cahaya Matahari"], "Kemiringan membuat tiap belahan bergantian menerima cahaya lebih tegak dan siang lebih panjang.", "Mengapa Australia musim panas saat Eropa musim dingin?")
t.fill(1, "Saat Bulan berada di antara Matahari dan Bumi pada satu garis lurus, terjadi gerhana ___.", ["Matahari", "Bulan", "Bumi", "bintang"], "Bayangan Bulan jatuh ke sebagian Bumi sehingga Matahari tampak tertutup.", "Benda mana yang tampak tertutup dari Bumi?")
t.urut(2, "Susun fase Bulan mulai dari bulan baru.", ["bulan baru", "sabit awal", "kuartal pertama", "cembung awal", "purnama"], "Bagian terang yang tampak terus bertambah sampai purnama, lalu berkurang lagi.", "Bagian terangnya bertambah sedikit demi sedikit.")
S = "Catatan nelayan: pasang tertinggi biasanya terjadi di sekitar bulan baru dan purnama."
t.mc(3, "Penjelasan yang tepat adalah …", ["tarikan gravitasi Bulan dan Matahari saling menguatkan", "Bulan purnama memanaskan air laut hingga memuai", "angin selalu lebih kencang pada malam purnama", "jumlah air laut bertambah pada tanggal itu"], "Pada kedua fase itu Matahari, Bumi, dan Bulan hampir segaris sehingga pengaruh gravitasinya bergabung (pasang purnama).", "Bagaimana letak Matahari, Bumi, dan Bulan pada kedua fase itu?", stim=S)
t.mc(2, "Bila purnama terjadi pada suatu malam, purnama berikutnya terjadi …", ["sekitar 30 hari kemudian", "sekitar 7 hari kemudian", "sekitar 15 hari kemudian", "sekitar 90 hari kemudian"], "Satu siklus fase Bulan memakan waktu sekitar 29,5 hari.", "Ingat asal kata 'bulan' pada kalender.", stim=S)
t.tf(2, "Gerhana Matahari aman dilihat langsung tanpa pelindung asalkan sebentar.", False, "Cahaya Matahari tetap dapat merusak retina tanpa terasa sakit. Gunakan kacamata gerhana berstandar atau cara proyeksi.", "Apakah mata bisa merasakan kerusakan saat itu juga?")
t.sort(1, "Kala revolusi lima planet (hari): 687, 88, 365, 225, 4333. Urutkan dari yang tercepat.", [687, 88, 365, 225, 4333], "Merkurius 88, Venus 225, Bumi 365, Mars 687, Jupiter 4.333 hari.", "Yang tercepat berarti harinya paling sedikit.")
t.mc(1, "Benda langit yang mengitari planet disebut …", ["satelit", "komet", "asteroid", "bintang"], "Bulan adalah satelit alami Bumi. Asteroid dan komet mengitari Matahari.", "Contohnya Bulan bagi Bumi.")
t.angka(3, "Cahaya menempuh 300.000 km tiap detik. Jarak Bumi–Matahari 150 juta km. Berapa detik cahaya Matahari sampai ke Bumi?", 500, "detik", "150.000.000 : 300.000 = 500 detik, sekitar 8,3 menit.", "Jarak dibagi kelajuan.", cek="150000000/300000")
t.mc(3, "Mengapa di Indonesia panjang siang hampir sama sepanjang tahun?", ["letaknya dekat khatulistiwa", "letaknya di belahan timur", "wilayahnya berupa kepulauan", "gunung apinya banyak"], "Di sekitar khatulistiwa, lama siang selalu mendekati 12 jam. Makin dekat kutub, bedanya makin besar.", "Perhatikan letak lintangnya.")
t.tf(1, "Satu tahun kabisat memiliki 366 hari karena revolusi Bumi sekitar 365¼ hari.", True, "Seperempat hari terkumpul menjadi satu hari kira-kira setiap empat tahun.", "Berapa seperempat hari dikali empat?")

# =========================================================== KELAS 8 ===========================================
# ---------------------------------------------------------------- sel
t = M.topik(
    "sel", 8, "Sel, Penyusun Kehidupan",
    "Air Teluk Biru tampak bening. Di bawah mikroskop, setetes saja sudah ramai seperti pasar.",
    ("Sel Telur dan Sel Saraf", "Bentuk sel mengikuti tugasnya: sel saraf panjang untuk menghantarkan pesan, sel darah merah pipih untuk mengangkut oksigen."),
    "Pemahaman IPA: mikroskop, struktur dan fungsi sel, organisasi kehidupan",
    dict(title="Bata Terkecil Kehidupan",
         intro="Kamu, pohon kelapa, dan plankton tampak tidak mirip. Perbesar ribuan kali, dan kalian ternyata tersusun dari satuan yang sama.",
         points=["Sel adalah satuan struktur dan fungsi terkecil makhluk hidup.",
                 "Membran sel mengatur keluar-masuk zat, nukleus menyimpan materi genetik dan mengatur kegiatan sel, mitokondria menghasilkan energi.",
                 "Sel tumbuhan memiliki dinding sel, kloroplas, dan vakuola besar; sel hewan tidak memiliki dinding sel dan kloroplas.",
                 "Sel prokariotik (bakteri) tidak memiliki membran inti; sel eukariotik memilikinya.",
                 "Urutan organisasi: sel, jaringan, organ, sistem organ, organisme.",
                 "Perbesaran mikroskop = perbesaran lensa okuler × lensa objektif."],
         example="Okuler 10× dan objektif 40× memberi perbesaran 10 × 40 = 400 kali.",
         real_life="Pemeriksaan darah, pembuatan tempe dan yogurt, serta kultur jaringan anggrek.",
         misconception="Semua sel dikira bulat dan berukuran sama. Kenyataannya sel sangat beragam bentuk dan ukurannya."))
t.mc(1, "Bagian sel yang mengatur keluar-masuknya zat adalah …", ["membran sel", "nukleus", "kloroplas", "ribosom"], "Membran sel bersifat selektif: tidak semua zat boleh lewat.", "Bayangkan penjaga gerbang di tepi sel.")
t.match(1, "Pasangkan organel dengan fungsinya.", [("nukleus", "mengatur kegiatan sel"), ("mitokondria", "menghasilkan energi lewat respirasi"), ("kloroplas", "tempat fotosintesis"), ("ribosom", "membuat protein")], "Setiap organel punya tugas khusus, seperti bagian-bagian dalam sebuah pabrik.", "Mulai dari organel yang hanya ada pada tumbuhan hijau.")
t.classify(1, "Hanya pada sel tumbuhan atau ada pada sel tumbuhan dan hewan?", {"Hanya sel tumbuhan": ["dinding sel", "kloroplas"], "Keduanya": ["membran sel", "nukleus", "mitokondria"]}, "Dinding sel memberi bentuk kaku dan kloroplas untuk fotosintesis; hewan tidak memilikinya.", "Apa yang membuat batang kaku dan daun hijau?")
t.urut(1, "Susun tingkat organisasi kehidupan dari yang terkecil.", ["sel", "jaringan", "organ", "sistem organ", "organisme"], "Kumpulan sel sejenis membentuk jaringan, lalu organ, sistem organ, dan tubuh utuh.", "Beberapa sel sejenis bersatu menjadi apa?")
t.angka(1, "Lensa okuler 10× dan objektif 45×. Berapa kali perbesaran mikroskop?", 450, "kali", "Perbesaran = 10 × 45 = 450 kali.", "Kedua lensa bekerja bersama, jadi perbesarannya dikalikan.", cek="10*45")
t.tf(1, "Sel hewan memiliki dinding sel dari selulosa.", False, "Dinding selulosa hanya ada pada sel tumbuhan. Sel hewan hanya dibatasi membran sel sehingga lebih lentur.", "Mengapa tubuh hewan lebih lentur daripada batang pohon?")
t.tf(2, "Akar yang berada di dalam tanah umumnya tidak memiliki kloroplas.", True, "Akar tidak terkena cahaya sehingga tidak berfotosintesis; ia mendapat makanan dari daun.", "Apakah akar berwarna hijau?")
S = "Hasil pengamatan tiga sel\nCiri | P | Q | R\nDinding sel | ada | tidak | ada\nMembran inti | ada | ada | tidak\nKloroplas | ada | tidak | tidak"
t.mc(2, "Sel R paling mungkin berasal dari …", ["bakteri", "daun kelapa", "kulit katak", "otot ikan"], "Tidak memiliki membran inti berarti prokariotik, yaitu bakteri. Bakteri juga memiliki dinding sel.", "Ciri mana yang membedakan prokariotik dan eukariotik?", stim=S)
t.mc(2, "Sel P dan Q berturut-turut berasal dari …", ["tumbuhan dan hewan", "hewan dan tumbuhan", "bakteri dan jamur", "hewan dan bakteri"], "P memiliki dinding sel dan kloroplas (tumbuhan); Q tidak memiliki keduanya (hewan).", "Kloroplas menunjukkan sel jenis apa?", stim=S)
t.tf(3, "Sebuah sel yang berdinding sel sudah pasti sel tumbuhan.", False, "Sel R juga berdinding sel tetapi bakteri. Jamur pun berdinding sel. Perlu lebih dari satu ciri.", "Lihat sel P dan R.", stim=S)
S = "Raka merendam irisan kentang selama 1 jam. Massa awal semua irisan 10 g.\nLarutan | Massa akhir\nair murni | 11,2 g\ngaram encer | 10,0 g\ngaram pekat | 8,1 g"
t.mc(2, "Mengapa kentang di air murni bertambah massanya?", ["Air masuk ke dalam sel kentang", "Garam masuk ke dalam sel kentang", "Sel kentang membelah dengan cepat", "Kentang membuat makanan sendiri"], "Isi sel lebih pekat daripada air murni, sehingga air berpindah masuk lewat membran (osmosis).", "Zat apa yang berpindah, dan ke arah mana?", stim=S)
t.angka(2, "Berapa persen penurunan massa pada garam pekat?", 19, "%", "(10 − 8,1) : 10 = 0,19 = 19%.", "Bandingkan massa yang hilang dengan massa awal.", cek="(10-8.1)/10*100", stim=S)
t.mc(3, "Berdasarkan percobaan itu, mengapa ikan asin awet?", ["Garam menarik air dari sel bakteri pembusuk", "Garam membuat ikan memiliki dinding sel", "Garam menambah jumlah air dalam daging ikan", "Garam memberi makan bakteri baik"], "Seperti kentang di garam pekat, sel bakteri kehilangan air sehingga sulit hidup.", "Apa yang terjadi pada sel di larutan yang sangat pekat?", stim=S)
t.mc(1, "Kumpulan sel yang bentuk dan fungsinya sama disebut …", ["jaringan", "organ", "organisme", "sistem organ"], "Contohnya jaringan otot dan jaringan saraf.", "Satu tingkat di atas sel.")
t.fill(1, "Bagian mikroskop yang berada paling dekat dengan mata pengamat adalah lensa ___.", ["okuler", "objektif", "cembung", "kondensor"], "Okuler dekat mata, objektif dekat objek yang diamati.", "Lensa satunya dekat dengan objek.")
t.mc(2, "Bayangan huruf 'p' yang diamati dengan mikroskop cahaya biasa tampak seperti …", ["d", "p", "b", "q"], "Bayangan mikroskop terbalik atas–bawah dan kiri–kanan, setara diputar 180°. Huruf p menjadi d.", "Putar huruf itu setengah putaran.")
t.classify(2, "Tingkat organisasi mana?", {"Jaringan": ["epidermis daun", "otot polos"], "Organ": ["jantung", "daun", "lambung"], "Sistem organ": ["pencernaan", "peredaran darah"]}, "Organ tersusun dari berbagai jaringan; sistem organ tersusun dari beberapa organ yang bekerja sama.", "Apakah ia tersusun dari satu jenis sel, banyak jaringan, atau banyak organ?")
t.mc(2, "Sel otot memiliki lebih banyak mitokondria daripada sel kulit karena …", ["membutuhkan banyak energi", "berukuran lebih kecil", "harus menyimpan lebih banyak air", "melakukan fotosintesis"], "Mitokondria menghasilkan energi. Sel yang bekerja berat membutuhkannya lebih banyak.", "Apa yang dihasilkan mitokondria?")
t.sort(1, "Perbesaran mikroskop yang mungkin: 400, 40, 1000, 100. Urutkan dari yang terkecil.", [400, 40, 1000, 100], "40, 100, 400, 1.000 kali. Pengamatan dimulai dari perbesaran terkecil agar objek mudah ditemukan.", "Bandingkan jumlah angkanya.")
t.urut(2, "Susun langkah mengamati preparat.", ["Pasang objektif perbesaran lemah, lalu letakkan preparat di meja mikroskop", "Putar pemutar kasar sampai objek terlihat", "Perjelas dengan pemutar halus", "Ganti ke objektif perbesaran kuat bila perlu"], "Bidang pandang perbesaran lemah lebih luas sehingga objek mudah dicari.", "Lebih mudah mencari kampung dari peta besar atau peta rinci?")
t.angka(3, "Panjang sebuah sel 0,05 mm. Pada perbesaran 400×, berapa milimeter panjang bayangannya?", 20, "mm", "0,05 × 400 = 20 mm, atau 2 cm.", "Kalikan ukuran asli dengan perbesaran.", cek="0.05*400")
t.mc(3, "Sel darah merah manusia matang tidak berinti dan berbentuk pipih cekung. Keuntungannya adalah …", ["lebih banyak ruang untuk membawa oksigen", "dapat membelah diri lebih cepat", "dapat membuat makanan sendiri", "lebih mudah melawan kuman"], "Tanpa inti ada lebih banyak tempat untuk hemoglobin; bentuk cekung memperluas permukaan pertukaran gas.", "Hubungkan bentuknya dengan tugas mengangkut oksigen.")
S = "Plankton Teluk Biru: sel berukuran 0,02 mm membelah menjadi dua setiap hari pada cuaca cerah."
t.angka(3, "Dari 5 sel, berapa banyak sel setelah 6 hari?", 320, "sel", "5 × 2⁶ = 5 × 64 = 320 sel.", "Tiap hari jumlahnya digandakan.", cek="5*2**6", stim=S)
t.mc(2, "Bila satu sel tampak sepanjang 8 mm di bawah mikroskop, perbesaran yang dipakai adalah …", pilih(400, 160, 40, 800, f=sat("kali")), "Perbesaran = ukuran bayangan : ukuran asli = 8 : 0,02 = 400 kali.", "Bagi ukuran bayangan dengan ukuran asli.", cek="8/0.02", stim=S)

# ---------------------------------------------------------------- tubuh manusia
t = M.topik(
    "tubuh_manusia", 8, "Sistem Organ Manusia",
    "Klinik Teluk Biru penuh: sakit perut, sesak, dehidrasi. Tiap keluhan menunjuk sistem organ yang berbeda.",
    ("Usus yang Panjang", "Permukaan dalam usus halus berlipat-lipat dan ditutupi vili sehingga sari makanan terserap jauh lebih banyak."),
    "Pemahaman IPA: pencernaan, peredaran darah, pernapasan, dan ekskresi",
    dict(title="Kerja Sama di Dalam Tubuh",
         intro="Sesuap nasi masuk, beberapa jam kemudian kakimu punya tenaga untuk berlari. Empat sistem organ ikut bekerja di antaranya.",
         points=["Pencernaan: mulut → kerongkongan → lambung → usus halus → usus besar → anus. Sari makanan terutama diserap di usus halus.",
                 "Enzim memecah makanan: amilase untuk karbohidrat, pepsin dan tripsin untuk protein, lipase untuk lemak.",
                 "Peredaran darah: arteri membawa darah keluar jantung, vena membawa darah menuju jantung, kapiler tempat pertukaran zat.",
                 "Pernapasan: oksigen masuk ke darah dan karbon dioksida keluar melalui alveolus.",
                 "Ekskresi: ginjal mengeluarkan urine, kulit keringat, paru-paru CO₂ dan uap air, hati menghasilkan empedu dan mengubah amonia menjadi urea."],
         example="Nadi 18 denyut dalam 15 detik berarti 18 × 4 = 72 denyut per menit.",
         real_life="Membaca label gizi, mengatur minum saat olahraga, dan mengenali tanda dehidrasi.",
         misconception="Arteri dikira selalu berisi darah kaya oksigen. Arteri pulmonalis justru membawa darah miskin oksigen ke paru-paru."))
t.urut(1, "Susun jalur makanan dalam tubuh.", ["mulut", "kerongkongan", "lambung", "usus halus", "usus besar", "anus"], "Penyerapan sari makanan terjadi di usus halus, penyerapan air sisa di usus besar.", "Setelah ditelan, makanan melewati saluran sempit dulu.")
t.match(1, "Pasangkan enzim dengan zat yang dicernanya.", [("amilase", "karbohidrat (amilum)"), ("pepsin", "protein"), ("lipase", "lemak")], "Tiap enzim bekerja khusus untuk satu jenis zat.", "Kata 'lipid' berarti lemak.")
t.classify(1, "Zat gizi makro atau mikro?", {"Makro (perlu banyak)": ["karbohidrat", "protein", "lemak"], "Mikro (perlu sedikit)": ["vitamin C", "zat besi", "yodium"]}, "Zat gizi makro dibutuhkan dalam gram dan memberi energi atau bahan pembangun; mikro dalam miligram atau kurang tetapi tetap penting.", "Mana yang kebutuhannya hanya beberapa miligram?")
t.mc(1, "Tempat pertukaran oksigen dan karbon dioksida di paru-paru adalah …", ["alveolus", "trakea", "bronkus", "laring"], "Alveolus berdinding sangat tipis dan dikelilingi kapiler darah.", "Bentuknya seperti gelembung-gelembung kecil.")
t.mc(1, "Pembuluh yang membawa darah dari jantung ke seluruh tubuh adalah …", ["aorta", "vena cava", "vena pulmonalis", "kapiler limfa"], "Aorta adalah arteri terbesar, keluar dari bilik kiri.", "Pembuluh ini keluar dari bilik kiri.")
t.tf(1, "Vena selalu membawa darah menuju jantung.", True, "Vena didefinisikan dari arah alirannya, bukan dari kandungan oksigennya.", "Ingat: arteri keluar, vena …")
t.tf(2, "Semua arteri membawa darah yang kaya oksigen.", False, "Arteri pulmonalis membawa darah miskin oksigen dari bilik kanan ke paru-paru.", "Ke mana darah harus pergi untuk mengambil oksigen?")
S = "Denyut nadi Raka selama 15 detik\nKeadaan | Denyut\nduduk | 18\nberjalan | 24\nsetelah lari | 36"
t.angka(1, "Berapa denyut per menit nadi Raka saat duduk?", 72, "denyut/menit", "18 × 4 = 72 denyut, karena satu menit = 4 × 15 detik.", "Berapa kali 15 detik dalam semenit?", cek="18*60/15", stim=S)
t.mc(2, "Mengapa denyut meningkat setelah berlari?", ["Otot memerlukan lebih banyak oksigen dan sari makanan", "Darah menjadi lebih kental sehingga sulit mengalir ke otot", "Paru-paru berhenti mengambil oksigen", "Jantung mengecil saat tubuh panas"], "Jantung memompa lebih cepat agar oksigen sampai ke otot dan CO₂ segera dibuang.", "Apa yang diperlukan otot saat bekerja keras?", stim=S)
t.angka(3, "Bila tiap denyut memompa 70 mL darah saat duduk, berapa liter darah dipompa dalam 1 menit?", 5.04, "liter", "72 × 70 mL = 5.040 mL = 5,04 liter.", "Pakai denyut per menit, bukan per 15 detik.", cek="18*4*70/1000", stim=S)
S = "Label gizi sebungkus mi instan (1 sajian): energi 380 kkal, lemak 14 g, protein 8 g, natrium 1.500 mg. Anjuran batas natrium 2.000 mg per hari."
t.angka(2, "Berapa persen batas natrium harian yang terpenuhi oleh sebungkus mi?", 75, "%", "1.500 : 2.000 = 0,75 = 75%.", "Bandingkan natrium mi dengan batas hariannya.", cek="1500/2000*100", stim=S)
t.mc(3, "Bima makan dua bungkus sehari. Risiko yang paling berkaitan dengan data label adalah …", ["tekanan darah tinggi bila menjadi kebiasaan", "kekurangan yodium sampai gondok", "rabun senja akibat kelebihan vitamin A", "sariawan akibat kelebihan vitamin C"], "Dua bungkus = 3.000 mg natrium, melebihi batas. Natrium berlebih dalam jangka panjang berkaitan dengan hipertensi.", "Zat mana pada label yang melewati batas?", stim=S)
t.tf(2, "Menambahkan sayur dan telur serta memakai separuh bumbu membuat menu itu lebih seimbang.", True, "Natrium berkurang karena kebanyakan ada di bumbu, sedangkan serat, vitamin, dan protein bertambah.", "Di bagian mana sebagian besar garamnya?", stim=S)
t.mc(2, "Empedu membantu pencernaan lemak dengan cara …", ["memecah gumpalan lemak menjadi butiran kecil", "mengubah lemak menjadi protein", "membunuh kuman di dalam lambung", "menyerap lemak langsung ke pembuluh darah"], "Butiran kecil memperluas permukaan sehingga lipase bekerja lebih cepat. Empedu dibuat oleh hati.", "Seperti sabun pada piring berminyak.")
t.fill(1, "Organ yang menyaring darah dan menghasilkan urine adalah ___.", ["ginjal", "hati", "limpa", "pankreas"], "Jutaan nefron pada ginjal menyaring darah, menyerap kembali zat berguna, dan membuang sisanya sebagai urine.", "Bentuknya seperti kacang, sepasang di pinggang.")
t.classify(2, "Kelompokkan zat sisa menurut organ utama pengeluarnya.", {"Paru-paru": ["karbon dioksida"], "Ginjal": ["urea", "kelebihan garam mineral"], "Kulit": ["keringat"]}, "Paru-paru mengeluarkan CO₂ dan uap air, ginjal urine yang mengandung urea dan garam, kulit mengeluarkan keringat.", "Zat mana yang berbentuk gas?")
S = "Warna urine | Kemungkinan keadaan\nkuning pucat | cukup minum\nkuning tua | kurang minum\nHari ini Naya mengikuti lomba dayung 3 jam di siang terik dan hanya minum segelas air. Urinenya kuning tua."
t.mc(2, "Saran terbaik untuk Naya adalah …", ["minum air sedikit demi sedikit lebih sering", "menahan minum agar tidak sering buang air", "minum kopi kental sebagai pengganti air", "berjemur agar racun keluar lewat keringat"], "Urine pekat menandakan tubuh menghemat air. Keringat selama lomba harus diganti.", "Apa yang hilang lewat keringat?", stim=S)
t.mc(3, "Mengapa urine menjadi lebih pekat saat kurang minum?", ["Ginjal menyerap kembali lebih banyak air ke darah", "Ginjal berhenti menyaring darah", "Usus besar mengirim zat warna ke kandung kemih", "Jantung memompa urea lebih banyak"], "Agar darah tidak kekurangan air, ginjal mengembalikan lebih banyak air sehingga zat sisa terlarut dalam sedikit urine.", "Bagaimana tubuh menghemat air?", stim=S)
t.mc(2, "Asap rokok merusak silia di saluran napas. Akibat langsungnya adalah …", ["debu dan lendir menumpuk", "darah tidak dapat membeku", "makanan sulit ditelan", "jumlah alveolus bertambah"], "Silia menyapu lendir berisi debu dan kuman. Bila rusak, kotoran menumpuk dan infeksi lebih mudah terjadi.", "Silia adalah rambut getar yang bertugas menyapu.")
t.sort(1, "Nadi lima orang (denyut/menit). Urutkan dari yang paling lambat.", [96, 72, 120, 60, 84], "60, 72, 84, 96, 120. Atlet terlatih sering memiliki nadi istirahat lebih rendah.", "Cari angka terkecil lebih dulu.")
t.angka(2, "Seseorang bernapas 16 kali per menit, tiap napas 0,5 liter udara. Berapa liter udara dihirup dalam 10 menit?", 80, "liter", "16 × 0,5 × 10 = 80 liter udara.", "Hitung dulu udara per menit.", cek="16*0.5*10")
t.urut(3, "Susun aliran darah mulai dari tubuh kembali ke tubuh.", ["vena cava", "serambi kanan", "bilik kanan", "paru-paru", "serambi kiri", "bilik kiri", "aorta"], "Darah miskin oksigen masuk sisi kanan, ke paru-paru, lalu kembali ke sisi kiri dan dipompa ke tubuh.", "Sisi kanan jantung menuju paru-paru.")
t.mc(1, "Penyakit akibat kekurangan zat besi yang membuat tubuh lemas dan pucat adalah …", ["anemia", "maag", "asma", "batu ginjal"], "Zat besi diperlukan membuat hemoglobin. Bila kurang, pengangkutan oksigen terganggu.", "Berkaitan dengan hemoglobin.")
t.tf(1, "Mengunyah makanan termasuk pencernaan mekanis.", True, "Gigi memecah ukuran makanan tanpa mengubah zatnya. Pencernaan kimiawi dilakukan enzim.", "Apakah zatnya berubah saat dikunyah?")

# ---------------------------------------------------------------- usaha energi
t = M.topik(
    "usaha_energi", 8, "Usaha, Energi, dan Pesawat Sederhana",
    "Peti ikan 200 kg harus naik ke truk. Derek rusak. Papan, tali, dan sedikit fisika bisa menggantikannya.",
    ("Tidak Ada yang Gratis", "Pesawat sederhana memperkecil gaya, tetapi jaraknya bertambah. Usahanya tidak berkurang."),
    "Pemahaman IPA: usaha, energi, daya, dan keuntungan mekanis",
    dict(title="Kerja Cerdas dengan Tuas",
         intro="Seorang anak bisa mengangkat batu besar dengan sebatang bambu. Bukan karena ia kuat, melainkan karena ia tahu di mana harus menaruh tumpuan.",
         points=["Usaha W = F × s bila gaya searah perpindahan. Satuannya joule. Mendorong tembok yang diam: usahanya nol.",
                 "Energi kinetik Ek = ½mv²; energi potensial gravitasi Ep = mgh. Jumlah keduanya disebut energi mekanik.",
                 "Energi tidak dapat diciptakan atau dimusnahkan, hanya berubah bentuk.",
                 "Daya P = W : t, satuannya watt.",
                 "Tuas: beban × lengan beban = kuasa × lengan kuasa. Keuntungan mekanis KM = beban : kuasa.",
                 "Bidang miring: KM = panjang : tinggi. Katrol tetap KM 1, katrol bergerak KM 2 (tanpa gesekan)."],
         example="Beban 600 N, lengan beban 0,5 m, lengan kuasa 2 m: kuasa = 600 × 0,5 : 2 = 150 N, KM = 4.",
         real_life="Gerobak, gunting, tangga landai, dongkrak, dan tuas rem sepeda.",
         misconception="Mengira pesawat sederhana mengurangi usaha. Yang dikurangi hanya gayanya, jaraknya justru lebih panjang."))
t.mc(1, "Seseorang mendorong dinding sekuat tenaga tetapi dinding tidak bergerak. Usaha pada dinding adalah …", ["nol", "sangat besar", "sama dengan gayanya", "negatif"], "W = F × s dan perpindahannya 0, jadi usahanya 0 menurut fisika.", "Berapa perpindahan dindingnya?")
t.angka(1, "Peti ditarik dengan gaya 80 N sejauh 5 m searah gaya. Berapa joule usahanya?", 400, "J", "W = F × s = 80 × 5 = 400 J.", "Gaya dikali perpindahan.", cek="80*5")
t.match(1, "Pasangkan alat dengan jenis pesawat sederhana.", [("linggis", "tuas"), ("tangga landai", "bidang miring"), ("kerekan bendera", "katrol"), ("setir mobil", "roda berporos")], "Sekrup dan baji juga termasuk keluarga bidang miring.", "Perhatikan apa yang berputar, menumpu, atau melandai.")
t.classify(2, "Golongan tuas berdasarkan apa yang di tengah.", {"Tumpuan di tengah (I)": ["gunting", "jungkat-jungkit"], "Beban di tengah (II)": ["gerobak dorong satu roda", "pembuka botol"], "Kuasa di tengah (III)": ["pinset", "sekop"]}, "Golongan I: tumpuan di tengah; II: beban di tengah; III: kuasa di tengah.", "Tentukan letak tumpuan, beban, dan tanganmu.")
t.tf(1, "Energi dapat berubah bentuk tetapi tidak dapat dimusnahkan.", True, "Itulah hukum kekekalan energi. Energi yang 'hilang' sebenarnya berubah menjadi panas atau bunyi.", "Ke mana energi bola yang akhirnya berhenti memantul?")
t.tf(2, "Katrol tetap memperkecil gaya yang diperlukan menjadi setengahnya.", False, "Katrol tetap hanya mengubah arah gaya (KM = 1). Yang membagi dua gaya adalah katrol bergerak.", "Bandingkan kerekan bendera dengan katrol yang ikut naik bersama beban.")
S = "Memindahkan peti ikan seberat 1.800 N ke bak truk setinggi 1,2 m. Gesekan diabaikan.\nCara | Alat\nA | diangkat tegak\nB | papan miring 3,6 m\nC | papan miring 6 m"
t.angka(2, "Berapa newton gaya dorong pada cara B?", 600, "N", "KM = 3,6 : 1,2 = 3. F = 1.800 : 3 = 600 N.", "Hitung keuntungan mekanis papannya.", cek="1800*1.2/3.6", stim=S)
t.mc(2, "Usaha pada ketiga cara itu …", ["sama, yaitu 2.160 J", "terbesar pada cara C", "terbesar pada cara A", "terkecil pada cara B"], "A: 1.800 × 1,2 = 2.160 J. B: 600 × 3,6 = 2.160 J. C: 360 × 6 = 2.160 J.", "Hitung gaya × jarak untuk tiap cara.", stim=S)
t.mc(3, "Dua pekerja masing-masing mampu mendorong paling besar 200 N. Cara mana yang bisa mereka pakai?", ["hanya C", "hanya B", "B dan C", "A, B, dan C"], "Berdua 400 N. A perlu 1.800 N, B 600 N, C 360 N. Hanya C yang di bawah 400 N.", "Jumlahkan kemampuan mereka lalu bandingkan dengan gaya tiap cara.", stim=S)
S = "Batu 900 N di dermaga akan diungkit dengan linggis sepanjang 2 m. Tumpuan diletakkan 0,2 m dari batu."
t.angka(2, "Berapa newton kuasa yang diperlukan di ujung lain?", 100, "N", "Lengan kuasa 1,8 m. F = 900 × 0,2 : 1,8 = 100 N.", "Lengan kuasa = panjang linggis dikurangi lengan beban.", cek="900*0.2/(2-0.2)", stim=S)
t.mc(3, "Bila tumpuan digeser menjadi 0,4 m dari batu, kuasanya menjadi …", pilih(225, 50, 200, 180, f=sat("N")), "Lengan kuasa 1,6 m. F = 900 × 0,4 : 1,6 = 225 N, lebih berat.", "Kedua lengan berubah, bukan hanya lengan beban.", cek="900*0.4/(2-0.4)", stim=S)
t.tf(2, "Mendekatkan tumpuan ke beban membuat pekerjaan mengungkit terasa lebih ringan.", True, "Lengan beban memendek dan lengan kuasa memanjang sehingga keuntungan mekanisnya bertambah.", "Bandingkan 0,2 m dan 0,4 m.", stim=S)
t.angka(2, "Kelapa 2 kg berada 8 m di atas tanah. Berapa joule energi potensialnya? (g = 10 m/s²)", 160, "J", "Ep = mgh = 2 × 10 × 8 = 160 J.", "Kalikan massa, gravitasi, dan ketinggian.", cek="2*10*8")
t.angka(2, "Sepeda dan pengendaranya bermassa 60 kg melaju 5 m/s. Berapa joule energi kinetiknya?", 750, "J", "Ek = ½ × 60 × 5² = 30 × 25 = 750 J.", "Kuadratkan kelajuannya dulu.", cek="0.5*60*5**2")
t.mc(3, "Kelajuan kendaraan menjadi dua kali. Energi kinetiknya menjadi …", ["4 kali", "2 kali", "8 kali", "tetap"], "Ek sebanding dengan v², sehingga 2² = 4 kali. Itu sebabnya kecelakaan kecepatan tinggi jauh lebih parah.", "Perhatikan pangkat pada v.")
t.angka(1, "Pompa melakukan usaha 6.000 J dalam 20 detik. Berapa watt dayanya?", 300, "W", "P = W : t = 6.000 : 20 = 300 W.", "Daya adalah usaha tiap detik.", cek="6000/20")
t.mc(1, "Perubahan energi pada kipas angin yang dinyalakan terutama dari …", ["listrik menjadi gerak", "gerak menjadi listrik", "kimia menjadi cahaya", "panas menjadi gerak"], "Motor kipas mengubah energi listrik menjadi gerak; sebagian kecil menjadi panas dan bunyi.", "Dari mana energinya, dan apa yang ingin dihasilkan?")
t.fill(1, "Energi yang tersimpan pada karet ketapel yang ditarik adalah energi potensial ___.", ["elastis", "gravitasi", "kimia", "listrik"], "Benda yang diregangkan atau ditekan menyimpan energi potensial elastis (pegas).", "Berkaitan dengan sifat karet yang bisa kembali.")
t.urut(2, "Susun perubahan energi pada PLTA.", ["energi potensial air di waduk", "energi kinetik air yang jatuh", "energi gerak putar turbin", "energi listrik dari generator"], "Air jatuh, memutar turbin, dan turbin memutar generator.", "Air masih diam di ketinggian pada awalnya.")
t.sort(1, "Daya lima alat (watt). Urutkan dari yang terbesar.", [350, 10, 1000, 60, 750], "1.000, 750, 350, 60, 10 watt. Alat pemanas umumnya paling besar dayanya.", "Yang jumlah angkanya paling banyak lebih dulu.", desc=True)
S = "Ayunan dilepas dari titik A (tinggi 0,8 m), melewati titik terendah B, lalu naik ke C. Hambatan udara diabaikan. g = 10 m/s²."
t.mc(2, "Kelajuan terbesar terjadi di titik …", ["B", "A", "C", "A dan C"], "Di B energi potensial paling kecil, sehingga energi kinetiknya paling besar.", "Di mana energi potensialnya paling kecil?", stim=S)
t.angka(3, "Berapa m/s kelajuan di titik B?", 4, "m/s", "mgh = ½mv² → v² = 2 × 10 × 0,8 = 16 → v = 4 m/s. Massa tidak berpengaruh.", "Samakan energi potensial di A dengan energi kinetik di B.", cek="sqrt(2*10*0.8)", stim=S)
t.mc(1, "Keuntungan mekanis tuas dengan lengan kuasa 150 cm dan lengan beban 30 cm adalah …", pilih(5, 0.2, 120, 180), "KM = lengan kuasa : lengan beban = 150 : 30 = 5.", "Bagi lengan kuasa dengan lengan beban.", cek="150/30")
t.mc(2, "Jalan ke bukit dibuat berkelok-kelok agar …", ["lintasannya lebih panjang tetapi lebih landai", "usaha yang dilakukan mesin kendaraan menjadi nol", "gaya gravitasinya berkurang", "jaraknya menjadi lebih pendek"], "Jalan berkelok berfungsi sebagai bidang miring panjang, sehingga gaya mesin yang diperlukan lebih kecil.", "Hubungkan dengan keuntungan mekanis bidang miring.")

# ---------------------------------------------------------------- gelombang cahaya
t = M.topik(
    "gelombang_cahaya", 8, "Getaran, Gelombang, dan Cahaya",
    "Kapal penyelamat memetakan dasar laut dengan gema, dan mercusuar menembus kabut dengan lensa.",
    ("Guntur Datang Belakangan", "Cahaya jauh lebih cepat daripada bunyi. Hitung jeda kilat–guntur untuk menaksir jarak petir."),
    "Pemahaman IPA: getaran, gelombang, bunyi, pemantulan, pembiasan, dan alat optik",
    dict(title="Pesan yang Merambat",
         intro="Lumba-lumba 'melihat' dengan suara, kamu membaca dengan cahaya. Keduanya memakai gelombang yang memantul.",
         points=["Frekuensi f = banyak getaran : waktu (Hz); periode T = 1 : f (sekon).",
                 "Cepat rambat v = λ × f. Gelombang memindahkan energi, bukan memindahkan zatnya.",
                 "Gelombang transversal: arah getar tegak lurus arah rambat. Longitudinal: searah, contohnya bunyi.",
                 "Bunyi memerlukan zat perantara. Tinggi nada ditentukan frekuensi, keras-lemah oleh amplitudo.",
                 "Jarak pantulan (sonar): s = v × t : 2, karena bunyi menempuh jarak pergi-pulang.",
                 "Pemantulan: sudut datang = sudut pantul. Pembiasan: cahaya berbelok saat berpindah medium. Miopia ditolong lensa cekung, hipermetropia lensa cembung."],
         example="Sonar kembali setelah 0,4 s, v = 1.500 m/s: s = 1.500 × 0,4 : 2 = 300 m.",
         real_life="USG, sonar kapal, kacamata, kamera, serat optik, dan instrumen musik.",
         misconception="Mengira air laut ikut berjalan bersama ombak sampai ke pantai. Di laut lepas, air terutama bergerak naik-turun dan berputar di tempat."))
t.angka(1, "Bandul bergetar 40 kali dalam 20 detik. Berapa hertz frekuensinya?", 2, "Hz", "f = 40 : 20 = 2 Hz, artinya dua getaran setiap detik.", "Banyak getaran tiap detik.", cek="40/20")
t.angka(1, "Frekuensi getaran 5 Hz. Berapa sekon periodenya?", 0.2, "s", "T = 1 : f = 1 : 5 = 0,2 s.", "Periode adalah kebalikan frekuensi.", cek="1/5")
t.angka(2, "Gelombang tali berpanjang gelombang 0,6 m dan frekuensi 4 Hz. Berapa m/s cepat rambatnya?", 2.4, "m/s", "v = λ × f = 0,6 × 4 = 2,4 m/s.", "Kalikan panjang gelombang dengan frekuensinya.", cek="0.6*4")
t.match(1, "Pasangkan besaran bunyi dengan yang kita dengar.", [("frekuensi", "tinggi-rendah nada"), ("amplitudo", "keras-lemah bunyi"), ("bentuk gelombang", "warna bunyi (timbre) alat musik")], "Nada sama dari suling dan gitar terdengar berbeda karena bentuk gelombangnya berbeda.", "Apa yang berubah saat volume radio dinaikkan?")
t.classify(1, "Gelombang mekanik atau elektromagnetik?", {"Mekanik (perlu medium)": ["bunyi", "gelombang tali", "gelombang air"], "Elektromagnetik": ["cahaya", "gelombang radio", "sinar-X"]}, "Gelombang elektromagnetik dapat merambat di ruang hampa, gelombang mekanik tidak.", "Bisakah ia sampai dari Matahari ke Bumi?")
t.tf(1, "Bunyi dapat merambat di ruang hampa.", False, "Bunyi memerlukan partikel yang bergetar. Di ruang hampa tidak ada partikelnya.", "Apa yang bergetar untuk meneruskan bunyi?")
t.tf(2, "Bunyi merambat lebih cepat di dalam air daripada di udara.", True, "Di air sekitar 1.500 m/s, di udara sekitar 340 m/s, sebab partikel air lebih rapat.", "Partikel yang lebih rapat lebih cepat meneruskan getaran.")
S = "Kapal survei mengirim bunyi ke dasar laut. Cepat rambat bunyi di air laut 1.500 m/s.\nTitik | Waktu pergi-pulang (s)\nA | 0,10\nB | 0,16\nC | 0,06"
t.angka(1, "Berapa meter kedalaman di titik A?", 75, "m", "s = v × t : 2 = 1.500 × 0,10 : 2 = 75 m.", "Waktu itu untuk perjalanan pergi dan pulang.", cek="1500*0.10/2", stim=S)
t.mc(2, "Selisih kedalaman titik B dan C adalah …", pilih(75, 150, 120, 45, f=sat("m")), "B: 120 m. C: 45 m. Selisihnya 75 m.", "Hitung kedua kedalaman dulu.", cek="1500*(0.16-0.06)/2", stim=S)
t.mc(3, "Sebuah kapal memerlukan kedalaman minimal 50 m. Titik mana yang tidak aman?", ["C", "A", "B", "A dan C"], "Kedalaman C hanya 1.500 × 0,06 : 2 = 45 m, kurang dari 50 m.", "Titik dengan waktu tersingkat adalah yang paling dangkal.", stim=S)
S = "Kilat terlihat, lalu guntur terdengar 6 detik kemudian. Cepat rambat bunyi di udara 340 m/s, cahaya dianggap sampai seketika."
t.angka(2, "Berapa meter jarak petir itu?", 2040, "m", "s = 340 × 6 = 2.040 m. Tidak dibagi dua karena bunyi hanya menempuh satu arah.", "Apakah bunyinya pergi-pulang atau hanya datang?", cek="340*6", stim=S)
t.mc(3, "Lima menit kemudian jedanya 3 detik. Tindakan yang tepat adalah …", ["segera berlindung di dalam bangunan", "tetap memancing karena petirnya menjauh", "berteduh di bawah pohon tinggi", "berbaring di perahu terbuka"], "Jeda memendek berarti jaraknya tinggal sekitar 1.020 m. Pohon tinggi dan perahu terbuka rawan tersambar.", "Jeda lebih singkat berarti petir lebih dekat atau lebih jauh?", stim=S)
t.mc(1, "Sinar datang ke cermin datar dengan sudut datang 35°. Sudut pantulnya …", pilih(35, 55, 70, 145, f=lambda x: n(x) + "°"), "Hukum pemantulan: sudut datang sama dengan sudut pantul, keduanya diukur dari garis normal.", "Ingat hukum pemantulan.")
t.mc(2, "Dasar kolam tampak lebih dangkal daripada sebenarnya karena cahaya …", ["dibiaskan saat keluar dari air ke udara", "dipantulkan seluruhnya oleh permukaan air", "diserap oleh dasar kolam", "merambat lebih lambat di udara"], "Cahaya dari dasar kolam membelok menjauhi normal, sehingga mata mengira asalnya lebih dekat.", "Apa yang terjadi pada cahaya di batas air dan udara?")
t.mc(1, "Kaca spion kendaraan memakai cermin cembung karena …", ["bidang pandangnya luas", "bayangannya diperbesar", "bayangannya terbalik", "memantulkan lebih sedikit cahaya"], "Bayangan cermin cembung diperkecil dan tegak, sehingga daerah yang terlihat lebih luas.", "Pengemudi ingin melihat daerah yang sempit atau luas?")
S = "Hasil pemeriksaan mata di klinik keliling\nWarga | Keluhan\nPak Darto | jelas melihat jauh, kabur membaca dekat\nBima | jelas membaca dekat, kabur melihat papan tulis"
t.mc(2, "Kacamata yang tepat untuk Bima berlensa …", ["cekung", "cembung", "datar", "prisma"], "Bima rabun jauh (miopia): bayangan jatuh di depan retina. Lensa cekung menyebarkan cahaya agar jatuh tepat di retina.", "Bima rabun jauh atau rabun dekat?", stim=S)
t.tf(2, "Keluhan Pak Darto dapat dibantu dengan lensa cembung.", True, "Lensa cembung mengumpulkan cahaya sehingga benda dekat terlihat jelas.", "Ia sulit melihat benda dekat. Cahaya perlu dikumpulkan atau disebarkan?", stim=S)
t.fill(1, "Jarak antara dua puncak gelombang yang berurutan disebut ___.", ["panjang gelombang", "amplitudo", "frekuensi", "periode"], "Panjang gelombang (λ) diukur dalam meter, antara dua titik yang sefase.", "Besaran ini diukur dengan satuan meter dan dilambangkan λ.")
t.urut(2, "Susun jalannya bunyi di telinga.", ["daun telinga", "saluran telinga", "gendang telinga", "tulang-tulang pendengaran", "koklea", "saraf pendengaran"], "Gelombang bunyi menggetarkan gendang, diperkuat tulang pendengaran, lalu diubah menjadi sinyal di koklea.", "Mulai dari bagian yang terlihat dari luar.")
t.sort(1, "Frekuensi lima nada (Hz). Urutkan dari yang terendah.", [440, 262, 880, 330, 196], "196, 262, 330, 440, 880 Hz. Frekuensi besar terdengar lebih tinggi.", "Nada rendah berarti frekuensi kecil.")
t.mc(3, "Manusia umumnya mendengar bunyi 20–20.000 Hz. Kelelawar memakai 50.000 Hz. Bunyi itu tidak terdengar oleh kita karena …", ["termasuk ultrasonik, di atas batas pendengaran", "termasuk infrasonik, di bawah batas pendengaran", "amplitudonya selalu terlalu kecil", "tidak merambat di udara"], "50.000 Hz berada di atas 20.000 Hz sehingga disebut ultrasonik.", "Bandingkan dengan kedua batas pendengaran.")
t.angka(3, "Benda 10 cm di depan lensa cembung berfokus 5 cm. Dengan 1/f = 1/s + 1/s', berapa sentimeter jarak bayangannya?", 10, "cm", "1/s' = 1/5 − 1/10 = 1/10, sehingga s' = 10 cm.", "Kurangkan 1/s dari 1/f.", cek="1/(1/5-1/10)")
t.mc(2, "Pelangi terbentuk karena cahaya Matahari dalam titik air mengalami …", ["pembiasan, penguraian, dan pemantulan", "penyerapan semua warna kecuali warna merah", "pemantulan pada awan gelap saja", "perubahan menjadi gelombang bunyi"], "Tiap warna dibiaskan dengan sudut sedikit berbeda, lalu dipantulkan di dalam titik air dan keluar terpisah.", "Mengapa warnanya terpisah-pisah?")
t.tf(1, "Cahaya merambat lurus dalam medium yang seragam.", True, "Bukti sederhananya adalah bayangan dengan tepi tajam dan berkas senter yang lurus.", "Mengapa benda memiliki bayangan?")
S = "Naya memetik senar gitar. Senar A bergetar 330 kali per detik, senar B 110 kali per detik. Keduanya dipetik sama kuat."
t.mc(2, "Pernyataan yang benar adalah …", ["nada senar A lebih tinggi", "nada senar B lebih tinggi", "bunyi senar A pasti lebih keras", "keduanya bernada sama"], "Tinggi nada ditentukan frekuensi. Keras-lemah bergantung pada kuatnya petikan (amplitudo).", "Bandingkan frekuensinya.", stim=S)

# ---------------------------------------------------------------- unsur campuran
t = M.topik(
    "unsur_campuran", 8, "Unsur, Senyawa, dan Campuran",
    "Tambak garam menghasilkan kristal yang kotor. Memisahkannya perlu tahu sifat tiap zat.",
    ("Air Bukan Unsur", "Air adalah senyawa H₂O: dua atom hidrogen dan satu atom oksigen yang terikat secara kimia."),
    "Pemahaman IPA: penggolongan materi dan pemisahan campuran",
    dict(title="Membongkar Isi Laut",
         intro="Air laut tampak seperti satu zat, padahal di dalamnya ada air, garam, pasir, dan mineral. Bagaimana memisahkannya tanpa membuang yang berguna?",
         points=["Unsur tersusun dari satu jenis atom, misalnya Fe, O₂, dan C.",
                 "Senyawa tersusun dari dua unsur atau lebih yang bergabung secara kimia dengan perbandingan tetap, misalnya H₂O dan NaCl.",
                 "Campuran tersusun dari beberapa zat tanpa reaksi kimia; perbandingannya bebas dan bisa dipisahkan secara fisika.",
                 "Campuran homogen (larutan) tampak merata; campuran heterogen masih bisa dibedakan, termasuk suspensi.",
                 "Metode pemisahan: filtrasi (ukuran partikel), evaporasi/kristalisasi (zat terlarut), distilasi (titik didih), kromatografi (kecepatan merambat), sublimasi, magnet."],
         example="Pasir + garam + serbuk besi: tarik besi dengan magnet, larutkan garam dalam air, saring pasirnya, lalu uapkan airnya.",
         real_life="Penyaringan air minum, pembuatan garam, penyulingan minyak atsiri, dan daur ulang logam.",
         misconception="Mengira larutan jernih adalah zat murni. Air gula jernih tetaplah campuran."))
t.classify(1, "Unsur, senyawa, atau campuran?", {"Unsur": ["besi", "oksigen", "emas murni"], "Senyawa": ["air murni", "garam dapur murni"], "Campuran": ["udara", "air laut", "kuningan"]}, "Udara terdiri atas berbagai gas; kuningan campuran tembaga dan seng. Air murni H₂O adalah senyawa.", "Bisakah ditulis dengan satu lambang, satu rumus, atau tidak keduanya?")
t.mc(1, "Lambang unsur natrium adalah …", ["Na", "N", "Nt", "Ne"], "Na dari natrium. N adalah nitrogen dan Ne adalah neon.", "Garam dapur ditulis …Cl.")
t.match(1, "Pasangkan rumus kimia dengan nama zatnya.", [("H₂O", "air"), ("CO₂", "karbon dioksida"), ("NaCl", "garam dapur"), ("O₂", "oksigen")], "CO₂ terdiri atas satu karbon dan dua oksigen; NaCl natrium klorida.", "Uraikan huruf-hurufnya menjadi unsur.")
t.angka(1, "Berapa jumlah seluruh atom dalam satu molekul glukosa C₆H₁₂O₆?", 24, "atom", "6 karbon + 12 hidrogen + 6 oksigen = 24 atom.", "Jumlahkan angka-angka indeksnya.", cek="6+12+6")
t.tf(1, "Air gula yang jernih adalah campuran homogen.", True, "Gula tersebar merata sehingga tidak bisa dibedakan dari air, tetapi keduanya tidak bereaksi.", "Bisakah kamu melihat butiran gulanya setelah larut?")
t.tf(2, "Komponen senyawa dapat dipisahkan dengan penyaringan.", False, "Unsur dalam senyawa terikat secara kimia, sehingga hanya bisa dipisahkan lewat reaksi kimia seperti elektrolisis.", "Bisakah oksigen dalam air disaring keluar?")
S = "Tambak garam Teluk Biru mengolah 1.000 liter air laut dengan kadar garam rata-rata 35 g per liter. Setelah disaring dan diuapkan, diperoleh 28 kg garam."
t.angka(2, "Berapa kilogram garam yang seharusnya terkandung dalam air laut itu?", 35, "kg", "1.000 × 35 g = 35.000 g = 35 kg.", "Kalikan volume dengan kadarnya lalu ubah satuannya.", cek="1000*35/1000", stim=S)
t.angka(2, "Berapa persen garam yang berhasil diperoleh?", 80, "%", "28 : 35 = 0,8 = 80% dari garam yang tersedia.", "Bandingkan hasil dengan kandungan sebenarnya.", cek="28/35*100", stim=S)
t.mc(3, "Mengapa air laut disaring lebih dulu sebelum diuapkan?", ["Agar pasir dan lumpur tidak ikut tertinggal bersama garam", "Agar garam yang terlarut tertahan semuanya di kain saring", "Agar air laut menjadi tawar", "Agar garam lebih cepat menguap"], "Saat air menguap, semua yang tidak menguap akan tertinggal, termasuk lumpur. Garam terlarut lolos dari saringan.", "Apa saja yang tertinggal setelah air menguap?", stim=S)
S = "Raka menjatuhkan toples berisi campuran pasir, garam, dan paku kecil besi ke lantai."
t.urut(2, "Susun langkah memisahkan ketiganya.", ["Ambil paku dengan magnet", "Tambahkan air dan aduk", "Saring untuk mendapatkan pasir", "Uapkan air saringan untuk mendapatkan garam"], "Tiap langkah memakai satu sifat berbeda: sifat magnet, kelarutan, ukuran partikel, dan titik didih.", "Mulai dari benda yang paling mudah ditarik.", stim=S)
t.mc(3, "Campuran itu sudah dipisahkan dan air garamnya diuapkan, tetapi garam yang diperoleh kecokelatan. Langkah perbaikan yang paling tepat adalah …", ["larutkan lagi, saring lebih halus, lalu kristalkan ulang", "tambahkan pasir baru, aduk rata, lalu saring sekali lagi", "dekatkan magnet lebih lama", "panaskan sampai garamnya mencair"], "Warna cokelat berarti kotoran halus masih ikut. Melarutkan dan menyaring ulang memisahkannya.", "Kotoran apa yang masih ikut, dan bagaimana menahannya?", stim=S)
t.mc(2, "Memperoleh air tawar dari air laut sekaligus menampung airnya dilakukan dengan …", ["distilasi", "filtrasi", "kromatografi", "penyaringan dengan magnet"], "Air diuapkan lalu uapnya didinginkan dan ditampung; garamnya tertinggal.", "Air harus diuapkan DAN diembunkan kembali.")
t.fill(1, "Pemisahan zat warna pada tinta spidol dengan kertas saring disebut ___.", ["kromatografi", "distilasi", "sublimasi", "evaporasi"], "Tiap zat warna merambat dengan kecepatan berbeda di kertas sehingga terpisah.", "Awalan namanya berarti warna.")
S = "Titik didih: alkohol 78 °C, air 100 °C. Campuran keduanya dipanaskan perlahan dan uapnya didinginkan."
t.mc(2, "Zat yang lebih banyak tertampung lebih dulu adalah …", ["alkohol", "air", "keduanya sama banyak", "tidak ada yang menguap"], "Zat dengan titik didih lebih rendah menguap lebih dahulu.", "Mana yang mendidih lebih dulu?", stim=S)
t.mc(3, "Agar tampungan pertama tidak banyak bercampur air, suhu sebaiknya dijaga …", ["sekitar 78 °C", "tepat 100 °C", "di atas 120 °C", "di bawah 30 °C"], "Pada sekitar 78 °C alkohol mendidih sedangkan air belum, sehingga uapnya sebagian besar alkohol.", "Di suhu berapa hanya salah satu yang mendidih?", stim=S)
t.classify(2, "Campuran homogen atau heterogen?", {"Homogen": ["air teh yang sudah disaring", "udara bersih", "perunggu"], "Heterogen": ["es campur", "air sungai keruh", "minyak dan air"]}, "Homogen tampak seragam di semua bagian; heterogen masih terlihat bagian-bagiannya.", "Apakah sendok pertama dan sendok terakhir sama isinya?")
t.mc(1, "Perbedaan utama senyawa dan campuran adalah …", ["perbandingan unsur senyawa tetap", "campuran hanya terdiri atas satu zat", "senyawa selalu berwujud cair", "campuran tidak dapat dipisahkan"], "Dalam air selalu ada 2 atom H untuk 1 atom O. Pada air gula, takaran gula bebas.", "Bisakah kamu mengubah takaran hidrogen dalam air?")
t.sort(1, "Titik didih lima zat dalam campuran (°C). Urutkan dari yang lebih dulu menguap.", [100, 78, 56, 118, 35], "Titik didih terendah menguap lebih dulu: 35, 56, 78, 100, 118.", "Yang menguap lebih dulu titik didihnya lebih rendah.")
t.angka(2, "Sebanyak 20 g garam dilarutkan dalam 180 g air. Berapa persen kadar massa garamnya?", 10, "%", "Massa larutan 200 g. 20 : 200 = 0,1 = 10%.", "Pembaginya massa larutan, bukan massa air.", cek="20/(20+180)*100")
t.mc(3, "Dua gelas berisi cairan bening. Cara yang aman untuk mengetahui mana yang air garam adalah …", ["menguapkan sedikit dari keduanya", "mencicipi keduanya", "menyaring keduanya dengan kertas saring", "mencium baunya dari dekat"], "Air garam meninggalkan kristal. Di laboratorium tidak boleh mencicipi, dan garam terlarut lolos dari saringan.", "Apa yang tertinggal bila airnya habis?")
t.tf(1, "Karat besi adalah senyawa, bukan campuran besi dan oksigen.", True, "Besi bereaksi dengan oksigen dan air membentuk oksida besi terhidrasi yang sifatnya berbeda dari besi.", "Apakah karat masih mengilap dan ditarik magnet seperti besi?")
t.mc(1, "Partikel terkecil suatu unsur yang masih memiliki sifat unsur itu disebut …", ["atom", "sel", "larutan", "kristal"], "Atom emas tetap emas. Bila atomnya dipecah, sifat emasnya hilang.", "Bukan bagian makhluk hidup.")
S = "Penjernih air sederhana: lapisan kerikil, pasir, arang, dan kapas. Air sungai keruh dituang dari atas dan keluar bening."
t.mc(3, "Air bening hasil alat itu tetap harus direbus sebelum diminum karena …", ["kuman dapat lolos dari lapisan penyaring", "arang mengubah air menjadi asam", "air bening selalu beracun", "kerikil menambah garam ke dalam air"], "Bening berarti bebas partikel besar, bukan bebas bakteri. Perebusan mematikan kuman.", "Apakah semua yang berbahaya terlihat mata?", stim=S)
t.mc(2, "Fungsi arang pada alat itu adalah …", ["menyerap bau dan zat warna", "menahan batu berukuran besar", "membuat air mendidih", "menambah oksigen bagi kuman"], "Arang berpori sangat banyak sehingga zat penyebab bau dan warna menempel di permukaannya.", "Arang juga dipakai menghilangkan bau di lemari.", stim=S)

# ---------------------------------------------------------------- struktur bumi
t = M.topik(
    "struktur_bumi", 8, "Struktur Bumi dan Mitigasi Bencana",
    "Tanah bergetar. Warga berlari ke pantai untuk melihat laut yang surut. Kamu tahu itu berbahaya.",
    ("20-20-20", "Gempa terasa ≥ 20 detik di pantai, segera evakuasi dalam 20 menit ke tempat setinggi ≥ 20 meter."),
    "Pemahaman IPA: lapisan Bumi, lempeng tektonik, gempa, gunung api, dan mitigasi",
    dict(title="Bumi yang Tidak Pernah Diam",
         intro="Lempeng di bawah kakimu bergeser beberapa sentimeter tiap tahun, kira-kira secepat kukumu tumbuh. Selama jutaan tahun, itu cukup untuk membangun gunung.",
         points=["Lapisan Bumi dari luar: kerak, mantel, inti luar (cair), dan inti dalam (padat).",
                 "Litosfer terpecah menjadi lempeng yang bergerak. Batasnya konvergen (bertumbukan), divergen (saling menjauh), atau transform (bergesekan).",
                 "Indonesia berada di pertemuan lempeng besar Eurasia, Indo-Australia, dan Pasifik sehingga banyak gempa dan gunung api.",
                 "Hiposentrum adalah sumber gempa di dalam Bumi; episentrum titik di permukaan tepat di atasnya.",
                 "Magnitudo menyatakan ukuran energi gempa (satu nilai); intensitas (skala MMI) menyatakan guncangan yang dirasakan di suatu tempat.",
                 "Mitigasi: bangunan tahan gempa, jalur evakuasi, latihan, dan mengikuti informasi resmi BMKG serta PVMBG."],
         example="Gelombang P tiba 10 detik lebih awal dari gelombang S. Makin lama selisihnya, makin jauh pusat gempanya.",
         real_life="Latihan 'merunduk, berlindung, bertahan' dan membaca papan jalur evakuasi tsunami.",
         misconception="Laut yang surut tiba-tiba setelah gempa dikira aman dan menarik dilihat. Itu tanda tsunami mungkin datang."))
t.urut(1, "Susun lapisan Bumi dari luar ke dalam.", ["kerak", "mantel", "inti luar", "inti dalam"], "Kerak paling tipis, mantel paling tebal; inti luar cair dan inti dalam padat.", "Kita berpijak di lapisan yang pertama.")
t.match(1, "Pasangkan jenis batas lempeng dengan gerakannya.", [("konvergen", "saling mendekat"), ("divergen", "saling menjauh"), ("transform", "saling bergesekan ke samping")], "Konvergen membentuk palung dan gunung api, divergen membentuk punggung laut, transform membentuk sesar geser.", "Kata 'konvergen' berarti menuju satu titik.")
t.classify(1, "Bagian mana yang padat dan mana yang cair?", {"Sebagian besar padat": ["kerak", "inti dalam", "mantel"], "Cair": ["inti luar"]}, "Mantel sebagian besar batuan padat yang dapat mengalir sangat lambat. Inti luar cair, dan geraknya menghasilkan medan magnet Bumi.", "Hanya satu lapisan utama yang cair.")
t.mc(1, "Titik di permukaan Bumi tepat di atas sumber gempa disebut …", ["episentrum", "hiposentrum", "seismograf", "kaldera"], "Awalan epi- berarti di atas. Hiposentrum adalah sumbernya di dalam Bumi.", "Bedakan 'di atas' dan 'di bawah'.")
t.tf(1, "Inti dalam Bumi berwujud padat walaupun sangat panas.", True, "Tekanannya luar biasa besar sehingga besi dan nikel tetap padat.", "Selain suhu, apa yang memengaruhi wujud zat?")
t.tf(2, "Satu gempa memiliki magnitudo yang berbeda-beda di setiap kota.", False, "Magnitudo satu gempa satu nilai karena menyatakan energinya. Yang berbeda-beda adalah intensitasnya (MMI).", "Mana yang bergantung pada tempat: energi sumber atau guncangan yang dirasakan?")
S = "Info gempa (contoh latihan)\nMagnitudo 6,1; kedalaman 10 km; pusat di laut 45 km barat daya Teluk Biru.\nIntensitas: Teluk Biru V MMI, Kota Tunas III MMI."
t.mc(2, "Mengapa guncangan di Teluk Biru lebih kuat daripada di Kota Tunas?", ["letaknya lebih dekat ke pusat gempa", "magnitudonya lebih besar di Teluk Biru", "penduduk Teluk Biru lebih sedikit", "gempa di laut tidak terasa di kota"], "Energi gelombang gempa berkurang seiring jarak. Jenis tanah juga berpengaruh, tetapi magnitudonya tetap satu.", "Apa yang terjadi pada getaran saat menjauh dari sumbernya?", stim=S)
t.mc(3, "Gempa terasa kuat selama 25 detik di tepi pantai dan belum ada pengumuman. Tindakan terbaik adalah …", ["segera menuju tempat tinggi tanpa menunggu sirene", "menunggu kepastian dari pesan berantai di grup warga", "turun ke pantai memeriksa air laut", "mengendarai mobil menyusuri pantai"], "Gempa kuat atau lama di pantai adalah peringatan alami. Tsunami bisa tiba dalam hitungan menit.", "Ingat pedoman 20-20-20.", stim=S)
t.tf(3, "Angka V dan III MMI pada info itu berarti energi gempanya berbeda di dua tempat.", False, "MMI menggambarkan guncangan dan dampak yang dirasakan setempat, bukan energi sumber gempanya.", "Apa yang diukur skala MMI?", stim=S)
S = "Seismograf mencatat gelombang P pada pukul 10.02.05 dan gelombang S pada pukul 10.02.30. Pada daerah itu jarak pusat gempa kira-kira 8 km untuk tiap 1 detik selisih."
t.angka(2, "Berapa kilometer perkiraan jarak pusat gempanya?", 200, "km", "Selisih 25 detik × 8 km = 200 km.", "Hitung selisih waktu datangnya dulu.", cek="(30-5)*8", stim=S)
t.mc(3, "Dari satu stasiun saja, letak tepat pusat gempa belum dapat ditentukan karena …", ["hanya diketahui jaraknya, belum arahnya", "gelombang S tidak bisa dicatat", "gelombang P selalu tiba terlambat", "seismograf hanya mencatat kedalaman"], "Jarak 200 km membentuk lingkaran di sekitar stasiun. Diperlukan minimal tiga stasiun untuk menemukan titik potongnya.", "Semua titik berjarak 200 km dari stasiun membentuk apa?", stim=S)
t.mc(1, "Alat pencatat getaran gempa adalah …", ["seismograf", "barometer", "anemometer", "termograf"], "Rekamannya disebut seismogram.", "Dua pilihan lain mengukur tekanan udara dan kecepatan angin.")
t.fill(1, "Magma yang keluar ke permukaan Bumi disebut ___.", ["lava", "lahar", "kerak", "mantel"], "Magma berada di dalam Bumi; begitu mencapai permukaan namanya lava. Lahar adalah campuran material gunung api dan air.", "Bukan yang bercampur dengan air hujan.")
t.mc(2, "Banjir lahar dingin paling mungkin terjadi ketika …", ["hujan deras mengguyur endapan abu letusan", "kawah gunung tertutup salju sepanjang tahun", "gempa kecil terjadi di laut dalam", "lava membeku menjadi batu"], "Air hujan mengangkut material lepas hasil letusan menuruni lereng lewat sungai.", "Apa yang harus bercampur dengan material gunung api?")
t.classify(2, "Tindakan sebelum, saat, atau setelah gempa?", {"Sebelum": ["menyiapkan tas siaga", "mengenali jalur evakuasi"], "Saat": ["merunduk di bawah meja kokoh", "menjauhi kaca jendela"], "Setelah": ["memeriksa luka dan kebocoran gas", "mewaspadai gempa susulan"]}, "Persiapan dilakukan sebelum, perlindungan diri saat guncangan, dan pemeriksaan setelahnya.", "Bayangkan kamu berada di kelas dan lantai mulai bergoyang.")
S = "Status gunung api di Indonesia\nTingkat | Nama\nI | Normal\nII | Waspada\nIII | Siaga\nIV | Awas"
t.mc(2, "Status sebuah gunung naik dari II ke III. Warga di zona bahaya sebaiknya …", ["bersiap mengungsi sesuai arahan resmi", "mendaki untuk memotret kawah", "mengabaikannya karena belum tingkat IV", "menutup kawah dengan tanah"], "Siaga berarti kegiatan meningkat dan letusan mungkin terjadi. Persiapan dilakukan sebelum terlambat.", "Seberapa dekat tingkat III dengan tingkat tertinggi?", stim=S)
t.tf(1, "Tingkat tertinggi status gunung api adalah Awas.", True, "Urutannya Normal, Waspada, Siaga, Awas. Pada tingkat Awas, letusan segera atau sedang terjadi.", "Lihat baris terakhir tabel.", stim=S)
t.mc(2, "Pegunungan Himalaya terbentuk karena …", ["tumbukan dua lempeng benua", "dua lempeng saling menjauh", "endapan lava dari satu gunung", "terkikisnya dasar laut"], "Lempeng India menumbuk Eurasia sehingga keraknya terlipat dan terangkat, bahkan sampai sekarang.", "Gerakan apa yang bisa melipat kerak ke atas?")
t.angka(3, "Dua lempeng saling menjauh 4 cm per tahun. Berapa kilometer jarak bertambah selama 5 juta tahun?", 200, "km", "4 × 5.000.000 = 20.000.000 cm = 200 km.", "1 km = 100.000 cm.", cek="4*5000000/100000")
t.sort(1, "Suhu perkiraan pada empat lapisan (°C): 1000, 5400, 15, 3500. Urutkan dari permukaan ke pusat.", [1000, 5400, 15, 3500], "Suhu Bumi meningkat ke arah pusat: 15 di permukaan sampai sekitar 5.400 °C di inti dalam.", "Makin dalam makin panas.")
t.mc(1, "Banyaknya gunung api di Indonesia terutama disebabkan oleh …", ["penunjaman lempeng samudra ke bawah lempeng lain", "letaknya yang tepat di garis khatulistiwa", "curah hujan yang tinggi", "banyaknya pulau kecil"], "Lempeng yang menunjam melepas air ke mantel, sebagian mantel meleleh menjadi magma, lalu naik membentuk gunung api.", "Apa yang terjadi di batas konvergen?")
t.mc(3, "Rumah di daerah rawan gempa sebaiknya …", ["ringan dan rangkanya saling terikat", "seberat mungkin agar tidak bergoyang", "beratap genteng tebal tanpa pengikat", "dibangun tinggi tanpa pondasi"], "Rumah berat menerima gaya guncangan lebih besar. Rangka yang terikat bergerak bersama tanpa runtuh.", "Hubungkan massa bangunan dengan besar gaya (F = m × a).")
t.angka(2, "Tsunami melaju 720 km/jam di laut dalam. Berapa menit untuk menempuh 120 km?", 10, "menit", "120 : 720 = 1/6 jam = 10 menit. Waktu evakuasi sangat singkat.", "Waktu = jarak : kelajuan, lalu ubah ke menit.", cek="120/720*60")
t.mc(2, "Manfaat gunung api bagi petani adalah …", ["tanah di sekitarnya subur", "suhu udara di lerengnya lebih panas", "tidak pernah turun hujan di lerengnya", "gempanya menggemburkan tanah tiap hari"], "Abu dan batuan gunung api melapuk menjadi tanah kaya mineral.", "Mengapa lereng gunung api banyak dijadikan kebun?")
S = "Dua pantai di Teluk Biru\nPantai | Kondisi\nUtara | mangrove lebat 200 m, bukit 300 m dari permukiman\nSelatan | mangrove ditebang, bukit 2 km dari permukiman"
t.mc(2, "Warga pantai mana yang lebih rentan terhadap tsunami?", ["Selatan, tanpa mangrove dan bukitnya jauh", "Utara, karena mangrove menarik gelombang", "Utara, karena bukitnya terlalu dekat", "Sama saja di kedua pantai itu"], "Mangrove dapat meredam sebagian energi gelombang, dan bukit yang dekat mempersingkat evakuasi.", "Bandingkan pelindung dan jarak evakuasinya.", stim=S)
t.angka(2, "Warga berjalan cepat 100 m per menit. Berapa menit warga pantai selatan mencapai bukit?", 20, "menit", "2 km = 2.000 m. 2.000 : 100 = 20 menit, sangat mepet untuk tsunami lokal.", "Ubah kilometer ke meter dulu.", cek="2000/100", stim=S)


# =========================================================== KELAS 9 ===========================================
# ---------------------------------------------------------------- tumbuh kembang
t = M.topik(
    "tumbuh_kembang", 9, "Pertumbuhan dan Perkembangan",
    "Kebun atap Kota Tunas penuh kecambah. Dan kamu sendiri? Celana tahun lalu sudah menggantung.",
    ("Ujung yang Bekerja", "Tumbuhan bertambah panjang terutama di ujung akar dan ujung batang, tempat sel-selnya aktif membelah."),
    "Pemahaman IPA: pertumbuhan dan perkembangan manusia, hewan, dan tumbuhan",
    dict(title="Bertambah Besar, Bertambah Matang",
         intro="Suara Raka tiba-tiba pecah saat presentasi. Teman-teman tertawa, tetapi semua orang dewasa di ruangan itu pernah mengalaminya.",
         points=["Pertumbuhan adalah pertambahan ukuran dan jumlah sel yang tidak kembali dan bisa diukur; perkembangan adalah proses menuju kematangan fungsi.",
                 "Tahap hidup manusia: bayi, kanak-kanak, remaja, dewasa, lanjut usia.",
                 "Pubertas dipicu hormon. Waktunya berbeda tiap orang, dan perbedaan itu wajar.",
                 "Metamorfosis sempurna: telur, larva, pupa, dewasa. Tidak sempurna: telur, nimfa, dewasa.",
                 "Pertumbuhan primer memanjangkan tumbuhan (meristem ujung); pertumbuhan sekunder membesarkan batang (kambium).",
                 "Pertumbuhan dipengaruhi gen, hormon, gizi, air, cahaya, dan suhu."],
         example="Kecambah 4 cm menjadi 10 cm dalam 3 hari: laju tumbuhnya (10 − 4) : 3 = 2 cm per hari.",
         real_life="Mengukur tinggi di posyandu, memilih gizi remaja, dan memutus siklus nyamuk pada tahap jentik.",
         misconception="Kecambah di tempat gelap dikira tumbuh lebih baik karena lebih tinggi. Batangnya justru lemah dan pucat (etiolasi)."))
t.classify(1, "Pertumbuhan atau perkembangan?", {"Pertumbuhan": ["tinggi badan bertambah 5 cm", "massa tubuh bertambah", "daun melebar"], "Perkembangan": ["bayi mulai bisa berbicara", "tanaman mulai berbunga", "mampu mengendalikan emosi"]}, "Pertumbuhan bisa diukur dengan angka ukuran; perkembangan berkaitan dengan kemampuan dan kematangan fungsi.", "Bisakah diukur dengan penggaris atau timbangan?")
t.urut(1, "Susun metamorfosis kupu-kupu.", ["telur", "larva (ulat)", "pupa (kepompong)", "dewasa (imago)"], "Metamorfosis sempurna memiliki tahap pupa, saat tubuh ulat disusun ulang.", "Apa yang keluar dari telur kupu-kupu?")
t.mc(1, "Hewan yang mengalami metamorfosis tidak sempurna adalah …", ["belalang", "nyamuk", "lalat", "kupu-kupu"], "Belalang: telur, nimfa, dewasa, tanpa pupa. Tiga lainnya memiliki tahap pupa.", "Cari hewan yang anaknya sudah mirip induknya.")
t.match(1, "Pasangkan bagian tumbuhan dengan perannya dalam pertumbuhan.", [("meristem ujung", "menambah panjang akar dan batang"), ("kambium", "membesarkan batang"), ("biji", "menyimpan embrio dan cadangan makanan"), ("hormon auksin", "merangsang pemanjangan sel")], "Pertumbuhan primer di ujung, pertumbuhan sekunder oleh kambium pada tumbuhan dikotil.", "Bedakan yang memanjangkan dan yang membesarkan.")
t.tf(1, "Setiap remaja pasti mulai pubertas pada umur yang tepat sama.", False, "Waktunya dipengaruhi gen, gizi, dan kesehatan. Lebih cepat atau lebih lambat dari teman umumnya wajar.", "Apakah semua temanmu tumbuh tinggi pada tahun yang sama?")
t.tf(2, "Kelapa, seperti kebanyakan monokotil, tidak memiliki kambium yang terus membesarkan batangnya.", True, "Karena itu batang kelapa tidak bertambah besar seperti pohon mangga dan tidak memiliki lingkaran tahun.", "Bandingkan batang kelapa dengan batang mangga.")
S = "Naya menumbuhkan 20 kacang hijau. Rata-rata tinggi (cm):\nHari | Tempat terang | Tempat gelap\n2 | 1 | 2\n4 | 4 | 9\n6 | 8 | 17\nDaun di tempat gelap pucat dan batangnya rebah."
t.angka(1, "Berapa sentimeter per hari laju tumbuh kecambah di tempat terang dari hari ke-2 sampai ke-6?", 1.75, "cm/hari", "(8 − 1) : (6 − 2) = 7 : 4 = 1,75 cm per hari.", "Pertambahan tinggi dibagi banyak hari di antaranya.", cek="(8-1)/(6-2)", stim=S)
t.mc(2, "Mengapa kecambah di tempat gelap lebih tinggi?", ["Auksin tidak terurai cahaya sehingga batang cepat memanjang", "Fotosintesisnya lebih banyak daripada di tempat terang", "Akarnya menyerap lebih banyak cahaya dari tanah", "Bijinya memiliki gen yang berbeda"], "Tanpa cahaya, kerja auksin pada pemanjangan batang lebih kuat. Tumbuhan 'mencari' cahaya dengan cadangan bijinya.", "Hormon apa yang memanjangkan sel?", stim=S)
t.mc(3, "Bila dibiarkan sebulan di tempat gelap, kecambah itu kemungkinan besar …", ["mati setelah cadangan makanannya habis", "tumbuh menjadi pohon yang lebih besar", "berubah hijau dengan sendirinya", "berhenti memerlukan air"], "Tanpa cahaya tidak ada fotosintesis. Setelah cadangan biji habis, tidak ada sumber energi.", "Dari mana kecambah memperoleh makanan selama ini?", stim=S)
S = "Tinggi rata-rata dua anak (cm)\nUmur | Sari (putri) | Dimas (putra)\n10 | 138 | 137\n12 | 152 | 147\n14 | 158 | 162\n16 | 160 | 170"
t.mc(2, "Pertambahan tinggi terbesar Dimas terjadi pada umur …", ["12–14 tahun", "10–12 tahun", "14–16 tahun", "sama di setiap rentang"], "10–12: 10 cm; 12–14: 15 cm; 14–16: 8 cm.", "Hitung selisih tiap dua tahun.", stim=S)
t.mc(2, "Pernyataan yang didukung data ini adalah …", ["Sari mengalami percepatan tumbuh lebih awal daripada Dimas", "semua anak putri selalu lebih tinggi daripada anak putra", "tinggi badan berhenti bertambah pada umur 12", "Dimas selalu lebih tinggi daripada Sari"], "Lonjakan Sari 14 cm pada 10–12, sedangkan Dimas 15 cm pada 12–14. Data dua anak tidak mewakili semua anak.", "Kapan lonjakan terbesar masing-masing?", stim=S)
t.tf(3, "Data dua anak ini cukup untuk menyimpulkan pola tumbuh semua remaja Indonesia.", False, "Dua anak terlalu sedikit. Diperlukan sampel besar yang beragam dari banyak daerah.", "Berapa banyak anak yang diukur?", stim=S)
t.classify(2, "Perubahan pubertas: umum pada putra, umum pada putri, atau keduanya?", {"Putra": ["jakun tampak", "suara menjadi berat"], "Putri": ["menstruasi pertama", "pinggul melebar"], "Keduanya": ["tinggi bertambah pesat", "kulit lebih berminyak"]}, "Testosteron dan estrogen menimbulkan perubahan berbeda, tetapi keduanya sama-sama mengalami percepatan tumbuh.", "Hormon yang dominan berbeda, tetapi beberapa akibatnya sama.")
t.mc(1, "Cara yang tepat menghadapi keringat dan bau badan saat pubertas adalah …", ["mandi teratur dan mengganti pakaian bersih", "mengurangi minum agar tidak berkeringat", "berhenti berolahraga sampai dewasa", "memakai baju yang sama agar terbiasa"], "Kelenjar keringat lebih aktif saat pubertas. Kebersihan mengurangi bakteri penyebab bau.", "Bau muncul karena bakteri di kulit. Bagaimana menguranginya?")
t.fill(1, "Zat kimia dalam tubuh yang memicu perubahan pada masa pubertas disebut ___.", ["hormon", "enzim", "vitamin", "antibodi"], "Hormon dihasilkan kelenjar dan dibawa darah ke organ sasaran.", "Contohnya estrogen dan testosteron.")
t.mc(2, "Memutus siklus nyamuk dengan menguras bak mandi seminggu sekali efektif karena …", ["jentik dan pupa hidup di air sebelum menjadi dewasa", "nyamuk dewasa hanya minum air bak", "telur nyamuk menetas di udara, bukan di dalam air", "nyamuk tidak bisa terbang bila lantai kering"], "Perkembangan telur sampai dewasa sekitar 7–10 hari. Menguras seminggu sekali membuangnya sebelum sempat terbang.", "Pada tahap apa nyamuk masih berada di air?")
t.sort(1, "Tinggi satu tanaman cabai tiap pekan (cm), tercatat tidak urut: 22, 8, 35, 15, 41. Urutkan dari pekan pertama.", [22, 8, 35, 15, 41], "Tinggi hanya bertambah (tidak kembali), jadi urutannya 8, 15, 22, 35, 41.", "Pertumbuhan tidak berbalik.")
t.urut(2, "Susun peristiwa perkecambahan.", ["Biji menyerap air", "Enzim aktif memecah cadangan makanan", "Akar lembaga keluar", "Batang lembaga muncul ke permukaan", "Daun pertama berfotosintesis"], "Air mengaktifkan enzim; akar tumbuh lebih dulu untuk menyerap air.", "Mengapa biji kering tidak berkecambah?")
S = "Paku yang ditancapkan setinggi 1 m pada batang pohon mangga dilihat lagi 10 tahun kemudian. Pohonnya kini 4 m lebih tinggi."
t.mc(3, "Di mana paku itu sekarang?", ["tetap sekitar 1 m, tertanam lebih dalam", "sekitar 5 m dari tanah, terbawa batang yang meninggi", "sekitar 3 m dari tanah", "lebih rendah, mendekati tanah"], "Batang bertambah tinggi di ujungnya, bukan di pangkal. Kambium menambah tebal sehingga paku makin terbenam.", "Bagian mana dari batang yang memanjang?", stim=S)
t.mc(1, "Lingkaran tahun pada batang pohon dikotil terbentuk oleh kegiatan …", ["kambium", "meristem ujung akar", "stomata", "bunga"], "Kambium menghasilkan kayu baru dengan kecepatan berbeda menurut musim sehingga tampak bergaris.", "Jaringan mana yang menebalkan batang?", stim=None)
t.angka(2, "Bayi lahir 3,2 kg. Pada umur 5 bulan beratnya dua kali berat lahir. Berapa kilogram beratnya?", 6.4, "kg", "2 × 3,2 = 6,4 kg pada umur 5 bulan.", "Dua kali berat lahirnya.", cek="2*3.2")
t.mc(3, "Dua kelompok ayam bergen sama diberi pakan berbeda; berat akhirnya 1,8 kg dan 1,2 kg. Kesimpulan yang tepat …", ["gizi memengaruhi pertumbuhan walaupun gennya sama", "gen sama sekali tidak memengaruhi pertumbuhan", "ayam yang lebih berat memiliki gen lebih banyak", "pakan mengubah gen kedua kelompok"], "Gennya disamakan, sehingga perbedaan berat berkaitan dengan pakan. Itu tidak berarti gen tidak penting.", "Apa yang disamakan dan apa yang dibedakan?")
t.tf(1, "Katak muda (berudu) bernapas dengan insang.", True, "Berudu hidup di air dan bernapas dengan insang; katak dewasa memakai paru-paru dan kulit.", "Di mana berudu hidup?")
t.mc(2, "Teman sekelas mengejek suara Raka yang pecah. Tanggapan yang paling tepat secara ilmiah dan sopan adalah …", ["menjelaskan bahwa pita suara sedang membesar dan itu wajar", "menyuruh Raka diam sampai suaranya normal", "menyarankan Raka minum obat agar suaranya kembali seperti dulu", "membalas dengan mengejek tubuh teman lain"], "Pada pubertas laring dan pita suara membesar sehingga nada sempat tidak stabil. Mengejek perubahan tubuh dapat melukai orang.", "Apa yang sedang terjadi di laring?")
S = "Kebun atap Kota Tunas: selada A mendapat cahaya 4 jam, B 8 jam per hari. Setelah 30 hari beratnya A 90 g, B 150 g."
t.angka(2, "Berapa persen selada B lebih berat dibandingkan selada A? Bulatkan ke satuan terdekat.", 67, "%", "(150 − 90) : 90 = 0,667, dibulatkan 67%.", "Bandingkan selisihnya dengan berat A.", cek="(150-90)/90*100", tol=0.5, stim=S)

# ---------------------------------------------------------------- koordinasi
t = M.topik(
    "koordinasi", 9, "Koordinasi, Reproduksi, dan Homeostasis",
    "Bola melayang ke arah wajahmu. Tanganmu bergerak sebelum kamu sempat berpikir.",
    ("Refleks Lebih Cepat", "Pada gerak refleks, perintah datang dari sumsum tulang belakang (atau batang otak) tanpa menunggu keputusan otak besar."),
    "Pemahaman IPA: sistem saraf, hormon, indra, reproduksi, dan homeostasis",
    dict(title="Ruang Kendali di Dalam Tubuh",
         intro="Tubuhmu mengatur suhu, gula darah, dan keseimbangan sepanjang hari tanpa pernah meminta izinmu.",
         points=["Sistem saraf bekerja cepat lewat impuls listrik; sistem hormon lebih lambat lewat darah tetapi efeknya lebih lama.",
                 "Jalur gerak sadar: reseptor → saraf sensorik → otak → saraf motorik → otot. Refleks memintas otak besar.",
                 "Otak besar untuk berpikir dan gerak sadar, otak kecil untuk keseimbangan, batang otak untuk napas dan detak jantung.",
                 "Insulin menurunkan gula darah, glukagon menaikkannya.",
                 "Sistem reproduksi menghasilkan sel kelamin: sperma di testis, sel telur di ovarium. Pembuahan umumnya di tuba falopi, embrio tumbuh di rahim.",
                 "Homeostasis adalah kemampuan menjaga keadaan dalam tubuh tetap stabil, misalnya berkeringat saat panas."],
         example="Kaki menginjak duri: reseptor kulit → saraf sensorik → sumsum tulang belakang → saraf motorik → otot kaki mengangkat. Rasa sakit baru disadari sesudahnya.",
         real_life="Mengapa tidak boleh menyetir saat mengantuk, dan mengapa penyandang diabetes memantau gula darahnya.",
         misconception="Mengira mata yang 'melihat'. Mata menangkap cahaya, sedangkan otak yang menafsirkan gambarnya."))
t.urut(1, "Susun jalur gerak sadar.", ["reseptor", "saraf sensorik", "otak", "saraf motorik", "otot"], "Sensorik membawa informasi ke pusat; motorik membawa perintah ke otot.", "Sensorik berkaitan dengan indra, motorik dengan gerak.")
t.match(1, "Pasangkan bagian otak dengan tugasnya.", [("otak besar", "berpikir dan gerak sadar"), ("otak kecil", "keseimbangan"), ("batang otak", "mengatur napas dan detak jantung")], "Karena batang otak mengatur fungsi hidup, cedera di bagian itu sangat berbahaya.", "Bagian mana yang dipakai pesenam di atas balok?")
t.mc(1, "Hormon yang menurunkan kadar gula darah adalah …", ["insulin", "glukagon", "adrenalin", "tiroksin"], "Insulin dari pankreas membantu sel mengambil glukosa dari darah.", "Hormon ini disuntikkan pada sebagian penyandang diabetes.")
t.classify(1, "Gerak refleks atau gerak sadar?", {"Refleks": ["berkedip saat debu mendekat", "menarik tangan dari panci panas", "bersin"], "Sadar": ["menulis surat", "menendang bola ke gawang", "mengangkat tangan untuk bertanya"]}, "Refleks terjadi otomatis dan cepat tanpa diputuskan lebih dulu.", "Apakah kamu memutuskannya dulu?")
t.tf(1, "Sistem hormon biasanya bekerja lebih lambat daripada sistem saraf.", True, "Hormon beredar lewat darah, sedangkan impuls saraf merambat sebagai sinyal listrik yang cepat.", "Mana yang lebih cepat: pesan lewat kabel atau lewat aliran darah?")
t.tf(2, "Rasa sakit disadari lebih dulu, baru tangan ditarik dari benda panas.", False, "Perintah menarik tangan berasal dari sumsum tulang belakang; sinyal ke otak tiba sedikit kemudian.", "Mana jalur yang lebih pendek?")
S = "Gula darah Pak Wiryo (mg/dL)\nWaktu | Kadar\npuasa | 90\n1 jam setelah makan | 145\n3 jam setelah makan | 95"
t.mc(2, "Apa yang menyebabkan kadarnya turun lagi setelah 3 jam?", ["Insulin membantu sel mengambil glukosa", "Glukagon menambah glukosa ke darah", "Ginjal membuang semua glukosa", "Lambung menyerap kembali glukosa"], "Kenaikan gula darah merangsang pankreas mengeluarkan insulin, sehingga kadarnya kembali stabil.", "Hormon mana yang bekerja saat gula darah naik?", stim=S)
t.angka(1, "Berapa mg/dL kenaikan gula darah dari puasa ke 1 jam setelah makan?", 55, "mg/dL", "145 − 90 = 55 mg/dL setelah satu jam.", "Bandingkan dua baris pertama.", cek="145-90", stim=S)
t.mc(3, "Pada seseorang yang insulinnya tidak bekerja dengan baik, kadar pada jam ke-3 kemungkinan …", ["tetap tinggi", "turun jauh di bawah 90", "tepat 95 seperti Pak Wiryo", "menjadi nol"], "Tanpa kerja insulin, glukosa sulit masuk ke sel sehingga menumpuk di darah. Itulah yang terjadi pada diabetes.", "Ke mana glukosa pergi bila sel tidak bisa mengambilnya?", stim=S)
S = "Uji penggaris jatuh: teman menjatuhkan penggaris, Raka menangkapnya. Jarak jatuh rata-rata:\nKeadaan | Jarak (cm)\nsegar | 16\nmengantuk | 27\nsambil membalas pesan | 34"
t.mc(2, "Semakin jauh penggaris jatuh berarti waktu tanggapnya …", ["semakin lama", "semakin singkat", "tetap", "tidak berhubungan"], "Penggaris jatuh terus sampai ditangkap, jadi jarak lebih jauh berarti reaksi lebih lambat.", "Apa yang terjadi selama Raka belum bereaksi?", stim=S)
t.mc(3, "Pelajaran keselamatan yang paling sesuai dengan data adalah …", ["jangan berkendara sambil memakai ponsel", "tangkap benda jatuh dengan dua tangan", "tidur siang membuat reaksi melambat", "penggaris panjang lebih mudah ditangkap"], "Reaksi saat membalas pesan paling lambat, sehingga jarak berhenti kendaraan menjadi jauh lebih panjang.", "Keadaan mana yang jaraknya terbesar?", stim=S)
t.tf(2, "Agar adil, penggaris harus dijatuhkan dari ketinggian yang sama pada semua keadaan.", True, "Itu variabel kontrol. Bila berbeda, jarak jatuhnya tidak bisa dibandingkan.", "Apa yang harus dijaga tetap sama?", stim=S)
t.mc(1, "Tempat sperma dihasilkan adalah …", ["testis", "ovarium", "rahim", "ginjal"], "Testis menghasilkan sperma dan hormon testosteron. Ovarium menghasilkan sel telur dan estrogen.", "Organ yang juga menghasilkan testosteron.")
t.fill(1, "Pertemuan sel sperma dan sel telur sehingga terbentuk zigot disebut ___.", ["pembuahan (fertilisasi)", "ovulasi", "menstruasi", "persalinan"], "Zigot kemudian membelah menjadi embrio dan menempel di rahim.", "Ovulasi adalah lepasnya sel telur, bukan pertemuannya.")
t.urut(2, "Susun perkembangan awal kehidupan manusia.", ["sel sperma dan sel telur bertemu", "zigot", "embrio", "janin", "bayi lahir"], "Zigot membelah menjadi embrio, dan sejak sekitar pekan ke-9 disebut janin sampai lahir.", "Zigot adalah sel pertama hasil pertemuan.")
t.mc(2, "Menstruasi terjadi karena …", ["lapisan dinding rahim yang menebal luruh", "sel telur dibuahi lalu dikeluarkan", "darah kotor dari seluruh tubuh dibuang keluar", "tubuh kelebihan zat besi"], "Dinding rahim disiapkan tiap siklus. Bila tidak ada kehamilan, hormon turun dan lapisannya luruh. Itu proses normal, bukan penyakit atau 'darah kotor'.", "Untuk apa dinding rahim menebal?")
t.angka(2, "Siklus menstruasi Kak Rini rata-rata 28 hari dan hari pertamanya tanggal 3 Maret. Tanggal berapa di bulan Maret perkiraan hari pertama berikutnya?", 31, "Maret", "3 + 28 = 31, jadi sekitar 31 Maret. Siklus tiap orang bisa berbeda.", "Tambahkan panjang siklus pada tanggal mulai.", cek="3+28")
t.classify(2, "Tanggapan tubuh saat kepanasan atau kedinginan?", {"Kepanasan": ["berkeringat", "pembuluh darah kulit melebar"], "Kedinginan": ["menggigil", "pembuluh darah kulit menyempit"]}, "Keringat yang menguap membawa kalor pergi; menggigil menghasilkan panas dari kerja otot.", "Tubuh ingin membuang atau menahan panas?")
t.mc(3, "Pada hari terik dan sangat lembap, tubuh lebih mudah kepanasan karena …", ["keringat sulit menguap", "keringat berhenti diproduksi", "udara lembap lebih panas dari darah", "kulit berhenti memiliki pembuluh darah"], "Yang mendinginkan tubuh adalah penguapan keringat. Udara yang sudah penuh uap air menghambatnya.", "Apa yang sebenarnya mendinginkan kulit?")
S = "Impuls saraf merambat hingga 100 m/s. Jarak dari ujung kaki ke otak Raka sekitar 1,5 m."
t.angka(3, "Berapa milisekon waktu tempuh impuls itu? (1 s = 1.000 ms)", 15, "ms", "t = 1,5 : 100 = 0,015 s = 15 ms.", "Waktu = jarak : kelajuan, lalu ubah satuannya.", cek="1.5/100*1000", stim=S)
t.sort(1, "Detak jantung seseorang (per menit) saat tidur, duduk, berjalan, dan berlari tercatat 60, 75, 100, 150 secara acak. Urutkan dari kegiatan paling ringan.", [100, 60, 150, 75], "Makin berat kegiatan makin cepat detaknya: 60 (tidur), 75 (duduk), 100 (berjalan), 150 (berlari).", "Kegiatan ringan berarti detaknya lebih pelan.")
t.mc(1, "Adrenalin yang dilepas saat terkejut menyebabkan …", ["jantung berdetak lebih cepat", "tubuh langsung tertidur", "gula darah turun menjadi nol", "pupil mata mengecil"], "Adrenalin menyiapkan tubuh menghadapi bahaya: jantung cepat, napas cepat, pupil melebar.", "Ingat perasaanmu saat hampir terjatuh.")
S = "Teman menawarkan pil 'penambah fokus' tanpa label kepada Naya sebelum lomba. Katanya, 'Cuma sekali, tidak akan kecanduan.'"
t.mc(2, "Alasan ilmiah untuk menolak adalah …", ["zatnya dapat mengganggu otak dan menimbulkan ketergantungan", "semua pil penambah fokus pasti hanya bekerja pada orang dewasa", "pil selalu terasa pahit", "fokus tidak diatur oleh sistem saraf"], "Isi dan dosisnya tidak diketahui. Otak remaja masih berkembang sehingga lebih rentan terhadap zat psikoaktif.", "Apa yang tidak diketahui dari pil itu?", stim=S)
t.mc(3, "Cara menolak yang tegas sekaligus aman adalah …", ["berkata tidak, pergi, dan memberi tahu guru", "menerimanya lalu membuangnya diam-diam", "meminumnya separuh saja agar tidak menyinggung", "menyebarkan foto teman itu di media sosial"], "Menolak dengan jelas melindungi diri, dan orang dewasa dapat membantu teman itu juga tanpa mempermalukannya.", "Pilihan mana yang melindungi semua orang?", stim=S)
t.tf(1, "Indra pengecap manusia dapat mengenali rasa umami.", True, "Rasa dasar yang dikenali: manis, asam, asin, pahit, dan umami (gurih).", "Gurihnya kaldu termasuk rasa apa?")

# ---------------------------------------------------------------- tekanan
t = M.topik(
    "tekanan", 9, "Tekanan Zat",
    "Dongkrak kecil mengangkat bus sekolah. Seseorang menekan dengan satu tangan, dan zat cair mengerjakan sisanya.",
    ("Paku dan Kasur Paku", "Seseorang bisa berbaring di atas ratusan paku karena beratnya terbagi ke banyak titik."),
    "Pemahaman IPA: tekanan zat padat, cair, dan gas serta penerapannya",
    dict(title="Gaya yang Dibagi Luas",
         intro="Sepatu hak runcing bisa melubangi lantai kayu, sedangkan kaki gajah tidak. Siapa yang menekan lebih kuat?",
         points=["Tekanan p = F : A, satuannya pascal (N/m²). Luas kecil membuat tekanan besar.",
                 "Tekanan hidrostatis p = ρ × g × h: bergantung pada kedalaman dan massa jenis, bukan bentuk wadah.",
                 "Hukum Pascal: tekanan pada zat cair tertutup diteruskan sama besar ke segala arah, F₁ : A₁ = F₂ : A₂.",
                 "Hukum Archimedes: gaya apung = berat zat cair yang dipindahkan, Fa = ρ × g × V tercelup.",
                 "Tekanan udara berkurang bila tempat makin tinggi.",
                 "Tekanan juga bekerja di tubuh dan tumbuhan: tekanan darah, daya kapiler, dan daya isap daun."],
         example="Dongkrak: A₁ = 10 cm², A₂ = 500 cm², F₁ = 100 N → F₂ = 100 × 500 : 10 = 5.000 N.",
         real_life="Ban berisi udara, dinding bendungan yang menebal ke bawah, kapal baja, dan tensimeter.",
         misconception="Mengira benda berat pasti tenggelam. Kapal baja terapung karena bentuknya memindahkan banyak air."))
t.angka(1, "Gaya 200 N bekerja pada bidang 0,5 m². Berapa pascal tekanannya?", 400, "Pa", "p = F : A = 200 : 0,5 = 400 Pa.", "Gaya dibagi luas.", cek="200/0.5")
t.mc(1, "Pisau tajam lebih mudah memotong karena …", ["luas sentuhnya menjadi lebih kecil", "beratnya bertambah saat diasah", "gaya tangannya bertambah besar", "logamnya menjadi lebih dingin"], "Dengan gaya sama, luas yang lebih kecil menghasilkan tekanan lebih besar.", "Apa yang berubah saat pisau diasah?")
t.match(1, "Pasangkan alat dengan prinsip yang dipakai.", [("dongkrak hidrolik", "hukum Pascal"), ("kapal selam", "hukum Archimedes"), ("dinding bendungan menebal ke bawah", "tekanan hidrostatis"), ("minum dengan sedotan", "tekanan udara")], "Pada sedotan, tekanan udara luar mendorong minuman naik saat tekanan di mulut berkurang.", "Siapa yang mengapung, siapa yang meneruskan tekanan?")
t.classify(1, "Memperbesar atau memperkecil tekanan?", {"Memperbesar": ["ujung paku runcing", "mata kapak tajam"], "Memperkecil": ["roda truk berjumlah banyak", "tali ransel yang lebar", "sepatu salju"]}, "Luas sentuh kecil memperbesar tekanan; luas sentuh besar menyebarkannya.", "Luas sentuhnya dibuat kecil atau besar?")
t.tf(1, "Tekanan air di dasar bak bergantung pada kedalaman, bukan pada lebar bak.", True, "p = ρgh. Lebar bak tidak muncul dalam rumusnya.", "Besaran apa saja dalam ρgh?")
t.tf(2, "Benda yang seluruhnya tercelup mendapat gaya apung lebih besar bila diletakkan lebih dalam.", False, "Gaya apung bergantung pada volume yang tercelup dan massa jenis zat cair. Volumenya tetap, jadi gaya apungnya tetap.", "Apakah volume air yang dipindahkan berubah?")
S = "Dongkrak bengkel Kota Tunas: penampang kecil 20 cm², penampang besar 800 cm². Bus kecil yang akan diangkat seberat 24.000 N bertumpu pada penampang besar."
t.angka(2, "Berapa newton gaya yang diperlukan pada penampang kecil?", 600, "N", "F₁ = 24.000 × 20 : 800 = 600 N.", "Bandingkan luas kedua penampang.", cek="24000*20/800", stim=S)
t.mc(3, "Agar cukup dengan gaya 300 N, perubahan yang tepat adalah …", ["penampang besar diganti 1.600 cm²", "penampang besar diganti 400 cm²", "penampang kecil diganti 40 cm²", "minyaknya diganti udara"], "Rasio luas harus 24.000 : 300 = 80 kali. 20 × 80 = 1.600 cm². Udara tidak cocok karena mudah termampatkan.", "Berapa rasio luas yang diperlukan?", stim=S)
t.angka(3, "Bila penampang kecil ditekan turun 40 cm, berapa sentimeter penampang besar naik?", 1, "cm", "Volume minyak sama: 20 × 40 = 800 × h → h = 1 cm. Gaya kecil dibayar jarak yang panjang.", "Volume minyak yang pindah sama besar.", cek="20*40/800", stim=S)
t.angka(2, "Penyelam berada 12 m di bawah permukaan air tawar (ρ = 1.000 kg/m³, g = 10 m/s²). Berapa pascal tekanan hidrostatisnya?", 120000, "Pa", "p = 1.000 × 10 × 12 = 120.000 Pa.", "Kalikan massa jenis, gravitasi, dan kedalaman.", cek="1000*10*12")
t.angka(2, "Batu bervolume 0,002 m³ tercelup seluruhnya dalam air (ρ = 1.000 kg/m³, g = 10 m/s²). Berapa newton gaya apungnya?", 20, "N", "Fa = ρgV = 1.000 × 10 × 0,002 = 20 N.", "Gaya apung = berat air yang dipindahkan.", cek="1000*10*0.002")
S = "Raka menimbang patung dengan neraca pegas.\nKeadaan | Terbaca\ndi udara | 27 N\ntercelup dalam air | 17 N\n(ρ air = 1.000 kg/m³, g = 10 m/s²)"
t.angka(1, "Berapa newton gaya apung pada patung?", 10, "N", "27 − 17 = 10 N. Itulah gaya ke atas dari air.", "Bandingkan kedua pembacaan.", cek="27-17", stim=S)
t.mc(3, "Massa jenis patung itu adalah …", pilih(2700, 1700, 1588, 1000, f=sat("kg/m³")), "Volume = 10 : (1.000 × 10) = 0,001 m³; massa 2,7 kg. ρ = 2.700 kg/m³, sesuai dengan aluminium.", "Dari gaya apung cari volumenya, dari berat di udara cari massanya.", cek="(27/10)/(10/(1000*10))", stim=S)
t.tf(2, "Berat patung sebenarnya berkurang karena gravitasi di dalam air lebih kecil.", False, "Gaya gravitasinya tetap 27 N. Yang berubah adalah pembacaan neraca, karena air ikut menopang ke atas.", "Apakah massa atau gravitasinya berubah?", stim=S)
t.classify(2, "Bandingkan massa jenis benda dengan air (1.000 kg/m³): apa yang terjadi?", {"Mengapung": ["gabus 240 kg/m³", "es 917 kg/m³"], "Melayang": ["telur dalam air garam yang ρ-nya sama"], "Tenggelam": ["besi 7.900 kg/m³", "batu 2.600 kg/m³"]}, "Mengapung bila ρ benda lebih kecil, melayang bila sama, tenggelam bila lebih besar.", "Bandingkan dua massa jenis.")
t.mc(1, "Kapal baja dapat terapung karena …", ["massa jenis rata-ratanya lebih kecil dari air", "baja murni selalu lebih ringan daripada air laut", "mesin kapal mendorongnya ke atas", "air laut menolak semua logam"], "Badan kapal penuh udara. Volumenya besar sehingga memindahkan air seberat kapal itu.", "Apa isi bagian dalam kapal?")
t.fill(1, "Makin tinggi suatu tempat, tekanan udaranya makin ___.", ["kecil", "besar", "tetap", "panas"], "Kolom udara di atasnya makin tipis, sehingga tekanannya berkurang.", "Mengapa kemasan keripik menggembung di gunung?")
t.sort(2, "Kedalaman lima titik ukur bendungan (m). Urutkan dari yang tekanan airnya terbesar.", [4, 15, 9, 1, 22], "Tekanan sebanding dengan kedalaman: 22, 15, 9, 4, 1 m.", "Makin dalam makin besar tekanannya.", desc=True)
S = "Tekanan pada tubuh\nIstilah | Arti\nsistolik | tekanan saat jantung memompa\ndiastolik | tekanan saat jantung mengendur\nHasil Pak RT: 120/80 mmHg. Hasil Pak Joko: 160/100 mmHg."
t.mc(2, "Angka 160 pada hasil Pak Joko menunjukkan …", ["tekanan saat jantungnya memompa", "denyut nadinya per menit", "tekanan saat jantungnya mengendur", "banyak darah dalam mililiter"], "Angka pertama adalah sistolik. Nilainya di atas normal sehingga perlu diperiksa ulang di fasilitas kesehatan.", "Angka pertama itu sistolik atau diastolik?", stim=S)
t.mc(3, "Mengapa satu kali pengukuran belum cukup untuk memastikan seseorang hipertensi?", ["Tekanan darah berubah-ubah karena aktivitas dan stres", "Alat tensi hanya bekerja pada malam hari", "Tekanan darah selalu sama seumur hidup", "Hasil pertama selalu lebih rendah dari sebenarnya"], "Petugas biasanya mengulang pada waktu berbeda setelah pasien beristirahat.", "Apa saja yang bisa menaikkan tekanan sesaat?", stim=S)
t.mc(1, "Air naik dari akar ke daun terutama dibantu oleh …", ["daya isap daun karena penguapan", "tekanan ban di dalam batang", "berat daun yang menekan akar", "gravitasi yang menarik air ke atas"], "Penguapan di daun (transpirasi) menarik kolom air di xilem, dibantu kapilaritas dan tekanan akar.", "Apa yang terjadi di stomata daun pada siang hari?")
t.angka(3, "Balok 60 N berukuran alas 0,2 m × 0,3 m. Berapa pascal tekanannya pada lantai?", 1000, "Pa", "A = 0,06 m². p = 60 : 0,06 = 1.000 Pa.", "Hitung luas alasnya dulu.", cek="60/(0.2*0.3)")
t.urut(2, "Susun cara kerja sedotan.", ["Kita mengisap udara dari sedotan", "Tekanan di dalam sedotan berkurang", "Tekanan udara luar menekan permukaan minuman", "Minuman terdorong naik ke mulut"], "Minuman bukan ditarik, melainkan didorong tekanan udara luar yang lebih besar.", "Apa akibat pertama dari mengisap?")
t.tf(1, "Penyelam yang naik ke permukaan terlalu cepat dapat celaka karena tekanan turun mendadak.", True, "Gas nitrogen yang larut dalam darah membentuk gelembung, seperti minuman bersoda yang dibuka.", "Apa yang terjadi pada soda saat tutupnya dibuka?")
S = "Sebuah balon mainan diikat rapat. Di pantai volumenya 3 liter. Saat dibawa ke puncak gunung, tanpa ditambah udara, volumenya 3,6 liter."
t.mc(2, "Balon mengembang di gunung karena …", ["tekanan udara luar lebih kecil", "udara di dalam balon bertambah massanya", "suhu gunung selalu lebih panas", "gravitasi menarik balon ke segala arah"], "Tekanan luar yang mengecil membiarkan udara di dalam memuai sampai tekanannya seimbang.", "Bandingkan tekanan udara di pantai dan di gunung.", stim=S)
t.angka(2, "Berapa persen pertambahan volume balon itu?", 20, "%", "(3,6 − 3) : 3 = 0,2 = 20%.", "Bandingkan pertambahannya dengan volume semula.", cek="(3.6-3)/3*100", stim=S)

# ---------------------------------------------------------------- listrik magnet
t = M.topik(
    "listrik_magnet", 9, "Listrik, Magnet, dan Energi Terbarukan",
    "Tagihan listrik rumah susun melonjak. Seseorang menyambung kabel sembarangan, dan lampu lorong terus padam.",
    ("Listrik Menghasilkan Magnet", "Kawat berarus dapat membelokkan jarum kompas. Penemuan ini melahirkan motor dan generator."),
    "Pemahaman IPA: listrik statis dan dinamis, kemagnetan, serta sumber energi",
    dict(title="Arus yang Menghidupkan Kota",
         intro="Satu lampu lorong putus dan semuanya ikut mati. Kesalahannya bukan pada lampunya, melainkan pada cara menyambungnya.",
         points=["Muatan sejenis tolak-menolak, berlainan jenis tarik-menarik. Benda bermuatan negatif bila kelebihan elektron.",
                 "Hukum Ohm: V = I × R (volt, ampere, ohm).",
                 "Seri: arus sama, hambatan dijumlahkan, satu putus semua padam. Paralel: tegangan sama, tiap cabang bekerja sendiri.",
                 "Daya P = V × I (watt). Energi = daya × waktu; tagihan dihitung dalam kWh.",
                 "Kutub magnet senama tolak-menolak, tak senama tarik-menarik. Elektromagnet menguat bila lilitan atau arusnya ditambah.",
                 "Sumber terbarukan: Matahari, angin, air, panas bumi, biomassa. Tak terbarukan: batu bara, minyak, gas alam."],
         example="Lampu 10 W menyala 6 jam per hari selama 30 hari: 10 × 6 × 30 = 1.800 Wh = 1,8 kWh.",
         real_life="Sekring, stopkontak berpentanahan, bel, motor kipas, dan panel surya.",
         misconception="Mengira arus 'habis dipakai' lampu. Pada rangkaian seri, arus sebelum dan sesudah lampu sama besar; yang berubah bentuk adalah energinya."))
t.mc(1, "Dua balon yang sama-sama bermuatan negatif didekatkan. Keduanya akan …", ["tolak-menolak", "tarik-menarik", "diam tanpa gaya", "saling meniadakan muatan"], "Muatan sejenis selalu saling menolak, yang berlainan jenis saling menarik.", "Muatannya sejenis atau berlainan jenis?")
t.angka(1, "Lampu berhambatan 6 ohm dihubungkan ke baterai 12 V. Berapa ampere arusnya?", 2, "A", "I = V : R = 12 : 6 = 2 A.", "Gunakan hukum Ohm.", cek="12/6")
t.match(1, "Pasangkan besaran dengan satuannya.", [("tegangan", "volt"), ("kuat arus", "ampere"), ("hambatan", "ohm"), ("daya", "watt")], "Tegangan dalam volt, kuat arus dalam ampere, hambatan dalam ohm, dan daya dalam watt. Satuan kWh dipakai untuk energi, bukan daya.", "Bola lampu biasanya mencantumkan dayanya.")
t.classify(1, "Sumber energi terbarukan atau tak terbarukan?", {"Terbarukan": ["cahaya Matahari", "angin", "panas bumi"], "Tak terbarukan": ["batu bara", "minyak bumi", "gas alam"]}, "Bahan bakar fosil terbentuk selama jutaan tahun, jauh lebih lama daripada pemakaiannya.", "Apakah akan tersedia lagi dalam waktu singkat?")
t.tf(1, "Pada rangkaian paralel, bila satu lampu putus, lampu di cabang lain tetap menyala.", True, "Tiap cabang memiliki jalur arus sendiri menuju sumber.", "Apakah jalur arus cabang lain ikut terputus?")
t.tf(2, "Batang magnet yang dipotong dua menghasilkan satu kutub utara saja dan satu kutub selatan saja.", False, "Tiap potongan menjadi magnet utuh dengan kutub utara dan selatan sendiri.", "Bayangkan magnet tersusun dari banyak magnet kecil.")
S = "Lampu lorong rumah susun: 3 lampu, masing-masing 12 ohm, sumber 12 V. Rangkaian lama: seri. Usulan Naya: paralel."
t.angka(2, "Pada rangkaian seri, berapa ohm hambatan totalnya?", 36, "ohm", "R = 12 + 12 + 12 = 36 ohm.", "Hambatan seri dijumlahkan.", cek="12*3", stim=S)
t.angka(3, "Pada rangkaian paralel, berapa ampere arus total dari sumber?", 3, "A", "Tiap cabang 12 : 12 = 1 A. Tiga cabang 3 A.", "Tegangan tiap cabang sama dengan sumber.", cek="12/12*3", stim=S)
t.mc(2, "Dengan rangkaian paralel, lampu menjadi …", ["lebih terang dibandingkan saat seri", "lebih redup dibandingkan saat seri", "sama terang tetapi berkedip", "padam semua bila satu putus"], "Pada paralel tiap lampu mendapat 12 V penuh; pada seri hanya 4 V.", "Berapa volt yang diterima tiap lampu pada masing-masing rangkaian?", stim=S)
S = "Alat di unit 3B (tarif Rp1.500 per kWh, 30 hari)\nAlat | Daya | Pemakaian per hari\nTV | 100 W | 5 jam\nPenanak nasi | 400 W | 2 jam\nKipas | 50 W | 10 jam\nDispenser | 350 W | 8 jam"
t.angka(1, "Berapa kWh energi TV dalam 30 hari?", 15, "kWh", "100 × 5 × 30 = 15.000 Wh = 15 kWh.", "Kalikan daya, jam, dan hari; lalu bagi 1.000.", cek="100*5*30/1000", stim=S)
t.mc(2, "Alat yang paling boros energi per hari adalah …", ["dispenser", "penanak nasi", "TV", "kipas"], "Dispenser 2.800 Wh, penanak 800 Wh, TV 500 Wh, kipas 500 Wh. Daya besar belum tentu paling boros bila sebentar dipakai.", "Kalikan daya dengan lama pemakaiannya.", stim=S)
t.angka(3, "Bila dispenser hanya dinyalakan 3 jam per hari, berapa rupiah hemat dalam 30 hari?", 78750, "rupiah", "Hemat 5 jam: 350 × 5 × 30 = 52.500 Wh = 52,5 kWh. 52,5 × 1.500 = 78.750 rupiah.", "Hitung energi dari jam yang dikurangi saja.", cek="350*(8-3)*30/1000*1500", stim=S)
t.mc(1, "Sekring atau MCB dipasang untuk …", ["memutus arus bila terlalu besar", "menambah tegangan listrik", "menyimpan energi listrik", "mengubah listrik menjadi cahaya"], "Arus berlebih bisa memanaskan kabel dan menimbulkan kebakaran. MCB memutusnya otomatis.", "Apa bahayanya arus yang terlalu besar?")
t.mc(3, "Colokan bertumpuk: setrika 350 W, pemanas 900 W, dan oven 800 W pada satu stopkontak 220 V dengan batas 6 A. Keadaan ini …", ["berbahaya, arusnya sekitar 9,3 A", "aman, arusnya sekitar 3 A", "aman, karena tegangannya tetap 220 V", "berbahaya, tegangannya menjadi 2.050 V"], "P total 2.050 W. I = 2.050 : 220 ≈ 9,3 A, melebihi 6 A sehingga kabel bisa panas dan terbakar.", "Jumlahkan dayanya, lalu cari arusnya.")
t.fill(1, "Bagian magnet yang gaya tariknya paling kuat adalah ___.", ["kutub", "bagian tengah", "warna merahnya", "sudutnya saja"], "Garis gaya magnet paling rapat di kedua ujungnya.", "Di mana paku paling banyak menempel?")
t.mc(2, "Cara memperkuat elektromagnet adalah …", ["menambah jumlah lilitan kawat", "mengganti inti besi dengan kayu", "mengurangi arus listriknya", "memakai kawat tanpa arus"], "Lilitan lebih banyak, arus lebih besar, atau inti besi lunak menambah kekuatannya.", "Apa yang menghasilkan medan magnetnya?")
t.classify(2, "Alat yang mengubah listrik menjadi gerak atau gerak menjadi listrik?", {"Listrik → gerak": ["kipas angin", "blender", "motor pompa"], "Gerak → listrik": ["generator PLTA", "dinamo sepeda", "turbin angin"]}, "Motor memakai arus untuk berputar; generator memakai putaran untuk menghasilkan arus (induksi elektromagnetik).", "Apa yang masuk ke alat itu, dan apa yang keluar?")
t.urut(2, "Susun kerja PLTB (angin) sampai lampu menyala.", ["Angin memutar baling-baling", "Poros memutar generator", "Generator menghasilkan arus listrik", "Listrik disalurkan lewat kabel", "Lampu menyala"], "Energi gerak angin diubah generator menjadi energi listrik.", "Mulai dari sumber energinya.")
t.sort(1, "Daya lima lampu (watt). Urutkan dari yang paling hemat.", [18, 5, 40, 9, 12], "Untuk waktu yang sama, daya kecil berarti energi kecil: 5, 9, 12, 18, 40 W.", "Hemat berarti dayanya kecil.")
t.angka(2, "Setrika bekerja pada 220 V dengan arus 1,5 A. Berapa watt dayanya?", 330, "W", "P = V × I = 220 × 1,5 = 330 W.", "Kalikan tegangan dengan arus.", cek="220*1.5")
S = "Atap rumah susun dipasangi 20 panel surya, masing-masing menghasilkan rata-rata 1,2 kWh per hari."
t.angka(1, "Berapa kWh yang dihasilkan seluruh panel per hari?", 24, "kWh", "20 × 1,2 = 24 kWh setiap hari.", "Kalikan banyak panel dengan hasil tiap panel.", cek="20*1.2", stim=S)
t.mc(3, "Mengapa sistem itu tetap memerlukan baterai atau sambungan PLN?", ["Panel tidak menghasilkan listrik pada malam hari", "Panel surya hanya menghasilkan panas", "Listrik dari panel tidak bisa dipakai lampu", "Panel surya menghabiskan lebih banyak listrik"], "Produksi bergantung pada cahaya, sedangkan kebutuhan puncak penghuni justru sering pada malam hari.", "Kapan penghuni paling banyak memakai lampu?", stim=S)
t.tf(2, "Kaki yang menyeret di karpet lalu tersengat saat memegang gagang pintu logam adalah contoh listrik statis.", True, "Gesekan memindahkan elektron ke tubuh, lalu elektron berpindah tiba-tiba ke logam.", "Muatan terkumpul karena apa?")
t.mc(1, "Sikap yang aman di dekat listrik adalah …", ["mengeringkan tangan sebelum mencabut steker", "mencabut steker dengan menarik kabelnya", "memasukkan kawat ke lubang stopkontak", "memperbaiki lampu saat sakelar masih menyala"], "Air di kulit menurunkan hambatan tubuh sehingga arus lebih mudah mengalir. Tarik bagian steker, bukan kabelnya.", "Apa yang membuat tubuh lebih mudah dialiri listrik?")

# ---------------------------------------------------------------- reaksi kimia
t = M.topik(
    "reaksi_kimia", 9, "Reaksi Kimia, Asam, dan Basa",
    "Apel yang dibelah menjadi cokelat, pagar berkarat, adonan mengembang. Dapur dan jalanan kota penuh reaksi.",
    ("Massa Tidak Hilang", "Dalam wadah tertutup, massa zat sebelum dan sesudah reaksi selalu sama."),
    "Pemahaman IPA: reaksi kimia, persamaan reaksi, asam–basa, energi, dan laju reaksi",
    dict(title="Atom Bertukar Pasangan",
         intro="Kayu bakar menjadi abu yang ringan. Seolah-olah kayunya lenyap, padahal atom-atomnya hanya pindah ke udara.",
         points=["Pada reaksi kimia, pereaksi (kiri) berubah menjadi hasil reaksi (kanan); atomnya disusun ulang, bukan musnah.",
                 "Hukum kekekalan massa (Lavoisier): massa total sebelum = sesudah reaksi dalam wadah tertutup. Persamaan harus setara.",
                 "Asam: pH < 7, lakmus biru menjadi merah. Basa: pH > 7, lakmus merah menjadi biru. Netral: pH 7.",
                 "Asam + basa → garam + air (netralisasi).",
                 "Eksoterm melepas kalor (pembakaran); endoterm menyerap kalor (fotosintesis menyerap energi cahaya).",
                 "Laju reaksi dipercepat oleh suhu tinggi, konsentrasi besar, permukaan luas, dan katalis."],
         example="2H₂ + O₂ → 2H₂O. Kiri: 4 H dan 2 O. Kanan: 4 H dan 2 O. Setara.",
         real_life="Obat maag, pengembang kue, pengawetan makanan dalam kulkas, dan pencegahan karat dengan cat.",
         misconception="Mengira asam selalu berbahaya. Jeruk dan yogurt bersifat asam dan aman; yang berbahaya adalah asam atau basa kuat pekat."))
t.mc(1, "Larutan dengan pH 3 bersifat …", ["asam", "basa", "netral", "garam"], "pH di bawah 7 menunjukkan sifat asam.", "Bandingkan dengan pH air murni.")
t.classify(1, "Asam atau basa?", {"Asam": ["cuka", "air jeruk", "yogurt"], "Basa": ["air sabun", "obat maag", "larutan soda kue"]}, "Asam umumnya terasa masam; basa umumnya licin. Jangan menguji bahan laboratorium dengan lidah.", "Mana yang rasanya masam dan mana yang licin?")
t.match(1, "Pasangkan zat dengan kegunaannya.", [("magnesium hidroksida", "menetralkan asam lambung"), ("asam asetat", "mengasamkan acar"), ("kapur pertanian", "mengurangi keasaman tanah"), ("natrium bikarbonat", "mengembangkan kue")], "Dua di antaranya bekerja lewat netralisasi, dan soda kue menghasilkan gas CO₂.", "Asam asetat terdapat dalam cuka.")
t.tf(1, "Kertas lakmus merah berubah menjadi biru dalam larutan basa.", True, "Basa membirukan lakmus merah, asam memerahkan lakmus biru.", "Asam dan basa mengubah lakmus ke arah warna yang berlawanan.")
t.tf(2, "Setelah kertas dibakar dalam wadah tertutup rapat, massa totalnya berkurang.", False, "Asap, gas, dan abu tetap berada di dalam wadah, sehingga massanya tetap.", "Adakah yang keluar dari wadah?")
S = "Hasil uji pH\nBahan | pH\nair sumur | 6,8\nair kolam lele | 8,9\ncairan pembersih lantai | 11\nair hujan dekat pabrik | 4,5"
t.mc(1, "Bahan yang paling asam adalah …", ["air hujan dekat pabrik", "air sumur", "air kolam lele", "cairan pembersih lantai"], "pH terkecil paling asam, yaitu 4,5. Gas belerang dan nitrogen oksida dari pabrik dapat menyebabkan hujan asam.", "Cari pH yang terkecil.", stim=S)
t.mc(2, "Lele tumbuh baik pada pH 6,5–8. Tindakan yang tepat pada kolam adalah …", ["mengganti sebagian air agar pH turun perlahan", "menambah cairan pembersih lantai", "menambah kapur sebanyak mungkin", "membiarkannya karena pH tinggi berarti bersih"], "pH 8,9 terlalu basa. Kapur dan pembersih justru menaikkan pH. Perubahan dilakukan perlahan agar ikan tidak stres.", "Kolam terlalu asam atau terlalu basa?", stim=S)
t.tf(3, "Air hujan dekat pabrik sepuluh kali lebih asam bila pH-nya turun dari 4,5 menjadi 3,5.", True, "Skala pH berbasis pangkat sepuluh: turun satu satuan berarti keasamannya menjadi 10 kali.", "Skala pH bukan skala biasa; satu langkah berarti satu pangkat sepuluh.", stim=S)
t.angka(1, "Sebanyak 12 g karbon tepat bereaksi dengan 32 g oksigen dalam wadah tertutup. Berapa gram karbon dioksida yang terbentuk?", 44, "g", "Massa total tetap: 12 + 32 = 44 g.", "Gunakan hukum kekekalan massa.", cek="12+32")
t.angka(2, "Sebanyak 10 g batu kapur dipanaskan sampai habis bereaksi menjadi 5,6 g kapur tohor dan gas CO₂. Berapa gram gasnya?", 4.4, "g", "10 − 5,6 = 4,4 g CO₂ yang lepas.", "Massa hasil harus sama dengan massa awal.", cek="10-5.6")
t.fill(2, "Agar setara: ___ H₂ + O₂ → 2 H₂O", ["2", "1", "3", "4"], "Di kanan ada 4 atom H, sehingga di kiri diperlukan 2 molekul H₂.", "Hitung atom H di ruas kanan.")
t.mc(3, "Persamaan yang sudah setara adalah …", ["CH₄ + 2O₂ → CO₂ + 2H₂O", "CH₄ + O₂ → CO₂ + H₂O", "CH₄ + O₂ → CO₂ + 2H₂O", "2CH₄ + O₂ → CO₂ + 2H₂O"], "Kiri: 1 C, 4 H, 4 O. Kanan: 1 C, 4 H, 2 + 2 = 4 O.", "Hitung atom C, H, dan O di kedua ruas.")
S = "Raka melarutkan tablet berbuih 1 g dalam 100 mL air.\nPercobaan | Bentuk | Suhu air | Waktu larut\n1 | utuh | 25 °C | 80 s\n2 | bubuk | 25 °C | 30 s\n3 | utuh | 60 °C | 35 s"
t.mc(2, "Pengaruh luas permukaan dapat dilihat dengan membandingkan percobaan …", ["1 dan 2", "1 dan 3", "2 dan 3", "ketiganya sekaligus"], "Percobaan 1 dan 2 hanya berbeda bentuk; suhunya sama.", "Cari pasangan yang hanya berbeda satu hal.", stim=S)
t.mc(3, "Bila bubuk dilarutkan dalam air 60 °C, waktu yang paling mungkin adalah …", ["kurang dari 30 s", "tepat 65 s", "antara 35 s dan 80 s", "lebih dari 80 s"], "Permukaan luas dan suhu tinggi sama-sama mempercepat reaksi, jadi lebih cepat daripada masing-masing sendirian.", "Dua faktor pempercepat bekerja bersama.", stim=S)
t.tf(2, "Suhu tinggi mempercepat reaksi karena partikel bergerak lebih cepat dan lebih sering bertumbukan.", True, "Tumbukan yang lebih sering dan lebih kuat membuat lebih banyak partikel bereaksi tiap detik.", "Apa yang terjadi pada gerak partikel saat dipanaskan?", stim=S)
t.classify(2, "Eksoterm atau endoterm?", {"Eksoterm (melepas kalor)": ["kayu terbakar", "kapur tohor dicampur air", "respirasi sel"], "Endoterm (menyerap energi)": ["fotosintesis", "penguraian batu kapur dengan pemanasan"]}, "Eksoterm membuat sekitarnya lebih panas; endoterm memerlukan pasokan energi terus-menerus.", "Apakah reaksinya memberi panas atau memerlukan energi?")
t.sort(1, "Nilai pH lima larutan: 9, 2, 7, 13, 5. Urutkan dari yang paling asam.", [9, 2, 7, 13, 5], "Paling asam berarti pH terkecil: 2, 5, 7, 9, 13.", "Makin kecil pH makin asam.")
t.urut(3, "Susun bahan ini dari pH terendah.", ["asam lambung", "cuka dapur", "air murni", "air sabun"], "Kira-kira pH 1–2, 3, 7, dan 9–10.", "Mulai dari asam yang sangat kuat di tubuhmu.")
t.mc(1, "Pagar besi dicat agar tidak berkarat karena cat …", ["menghalangi oksigen dan air", "mengubah besi menjadi aluminium", "menurunkan suhu besi", "menambah massa besi"], "Karat terbentuk bila besi bertemu oksigen dan air. Cat menjadi penghalang.", "Apa saja yang diperlukan untuk membentuk karat?")
t.mc(2, "Obat maag bekerja dengan cara …", ["menetralkan kelebihan asam lambung", "menambah asam agar makanan cepat hancur", "mempercepat gerak usus", "menghilangkan semua enzim"], "Obat maag mengandung basa lemah. Asam + basa menghasilkan garam dan air.", "Obat maag bersifat asam atau basa?")
S = "Kota Tunas: nasi basi dalam 1 hari di meja, tetapi tahan 4 hari di kulkas. Buah potong cokelat dalam 1 jam, tetapi lebih lambat bila diberi air jeruk nipis."
t.mc(2, "Kulkas mengawetkan nasi karena …", ["suhu rendah memperlambat kerja mikroba", "udara dingin membunuh semua mikroba", "cahaya lampu kulkas menetralkan asam", "kulkas menghilangkan semua oksigen"], "Suhu rendah memperlambat reaksi enzim dan mikroba, tetapi tidak membunuh semuanya. Karena itu makanan tetap bisa basi.", "Hubungkan suhu dengan laju reaksi.", stim=S)
t.mc(3, "Air jeruk nipis memperlambat buah menjadi cokelat karena …", ["asamnya menghambat reaksi dengan oksigen", "gula jeruk menutup warna cokelatnya", "air jeruk menaikkan suhu buah", "jeruk bersifat basa kuat"], "Pencokelatan adalah reaksi enzim dengan oksigen. Suasana asam menghambat enzim dan vitamin C bereaksi lebih dulu dengan oksigen.", "Gas apa di udara yang menyebabkan pencokelatan?", stim=S)
t.mc(1, "Pada reaksi A + B → C, zat C disebut …", ["hasil reaksi (produk)", "pereaksi (reaktan)", "katalis", "indikator"], "Zat di kanan panah adalah yang terbentuk setelah reaksi.", "Letaknya di sebelah mana tanda panah?")
t.angka(3, "Suatu reaksi melaju dua kali lebih cepat tiap kenaikan 10 °C. Berapa kali lebih cepat bila suhu naik dari 20 °C ke 50 °C?", 8, "kali", "Naik 30 °C = 3 kali penggandaan: 2³ = 8 kali.", "Ada berapa kenaikan 10 °C?", cek="2**((50-20)/10)")
t.mc(2, "Katalis adalah zat yang …", ["mempercepat reaksi dan tidak habis", "menambah massa zat hasil reaksi", "selalu bersifat asam", "menghentikan reaksi"], "Katalis memberi jalan reaksi yang lebih mudah, dan jumlahnya tetap di akhir. Enzim adalah katalis di tubuh.", "Ingat peran enzim dalam pencernaan.")

# ---------------------------------------------------------------- pewarisan sifat
t = M.topik(
    "pewarisan_sifat", 9, "Pewarisan Sifat dan Bioteknologi",
    "Di kebun atap, bunga merah disilangkan dengan bunga putih. Semua anaknya merah. Ke mana putihnya bersembunyi?",
    ("Ditebak dengan Kacang", "Gregor Mendel menemukan pola pewarisan sifat pada abad ke-19 dengan menyilangkan ribuan tanaman ercis."),
    "Pemahaman IPA: gen, persilangan, peluang keturunan, dan bioteknologi",
    dict(title="Resep yang Diwariskan",
         intro="Kedua orang tua berambut keriting tetapi anaknya lurus? Itu bisa terjadi. Sifat bisa tersembunyi satu generasi lalu muncul lagi.",
         points=["DNA tersusun menjadi gen di dalam kromosom. Sel tubuh manusia memiliki 46 kromosom (23 pasang), sel kelamin 23.",
                 "Genotipe adalah susunan gen (AA, Aa, aa); fenotipe adalah sifat yang tampak.",
                 "Alel dominan (huruf besar) menutupi alel resesif (huruf kecil). Sifat resesif tampak bila genotipenya aa.",
                 "Persilangan Aa × Aa menghasilkan genotipe 1 AA : 2 Aa : 1 aa dan fenotipe 3 : 1 bila dominan penuh.",
                 "Perbandingan itu peluang, bukan jaminan untuk jumlah anak yang sedikit.",
                 "Bioteknologi konvensional memakai mikroorganisme (tempe, yogurt); modern melibatkan rekayasa gen (insulin rekombinan)."],
         example="Bunga Mm × mm menghasilkan ½ Mm (merah) dan ½ mm (putih). Dari 40 benih diharapkan sekitar 20 merah.",
         real_life="Pemuliaan padi, konseling penyakit keturunan, pembuatan tempe, dan produksi insulin.",
         misconception="Sifat dominan dikira pasti lebih banyak ditemukan atau lebih baik. Dominan hanya berarti menutupi alel lain."))
t.mc(1, "Susunan gen yang menentukan suatu sifat, misalnya Bb, disebut …", ["genotipe", "fenotipe", "kromosom", "gamet"], "Genotipe adalah kode gennya; fenotipe adalah sifat yang tampak.", "Yang ini tidak bisa dilihat langsung dengan mata.")
t.match(1, "Pasangkan istilah dengan artinya.", [("gen", "bagian DNA yang membawa informasi sifat"), ("alel", "bentuk lain dari gen yang sama"), ("fenotipe", "sifat yang tampak"), ("gamet", "sel kelamin")], "Gen berada pada DNA di kromosom; pasangan alel menentukan genotipe.", "Mulai dari istilah yang bisa dilihat mata.")
t.classify(1, "Homozigot atau heterozigot?", {"Homozigot": ["TT", "bb", "MM"], "Heterozigot": ["Tt", "Bb", "Mm"]}, "Homozigot memiliki dua alel sama; heterozigot dua alel berbeda.", "Apakah kedua hurufnya sama?")
t.angka(1, "Berapa banyak kromosom pada sel telur manusia normal?", 23, "kromosom", "Sel tubuh memiliki 46 kromosom; sel kelamin separuhnya, yaitu 23.", "Sel kelamin memiliki separuh dari sel tubuh.", cek="46/2")
t.tf(1, "Tanaman dengan fenotipe merah selalu bergenotipe MM.", False, "Bila merah dominan, Mm juga tampak merah.", "Apa yang tampak pada genotipe Mm?")
t.tf(2, "Dua orang tua yang tidak menampakkan sifat resesif dapat memiliki anak yang menampakkannya.", True, "Bila keduanya heterozigot (Aa × Aa), peluang anak aa adalah 1/4.", "Bagaimana bila kedua orang tua menyimpan alel resesif?")
S = "Kebun atap: bunga merah (M) dominan terhadap putih (m).\nPersilangan 1: MM × mm\nPersilangan 2: Mm × Mm\nPersilangan 3: Mm × mm"
t.mc(1, "Semua keturunan Persilangan 1 akan …", ["berbunga merah dengan genotipe Mm", "berbunga putih dengan genotipe mm", "separuh merah dan separuh putih", "berbunga merah dengan genotipe MM"], "Tiap anak menerima M dari satu induk dan m dari induk lain.", "Alel apa yang bisa diberikan masing-masing induk?", stim=S)
t.angka(2, "Pada Persilangan 2, berapa persen keturunan yang diharapkan berbunga putih?", 25, "%", "MM, Mm, Mm, mm: hanya 1 dari 4 yang putih, yaitu 25%.", "Buat tabel Punnett 2 × 2.", cek="1/4*100", stim=S)
t.angka(2, "Dari 120 benih Persilangan 3, berapa yang diharapkan berbunga merah?", 60, "benih", "Mm × mm menghasilkan ½ Mm dan ½ mm. ½ × 120 = 60 benih.", "Berapa bagian keturunan yang mendapat alel M?", cek="120/2", stim=S)
t.mc(3, "Dari 8 benih Persilangan 2 ternyata 4 berbunga putih. Penjelasan terbaik adalah …", ["jumlah benihnya terlalu sedikit", "hukum Mendel terbukti salah", "putih sebenarnya bersifat dominan", "bunga merah berubah menjadi putih karena hujan"], "Rasio 3 : 1 adalah peluang. Dengan 8 benih penyimpangan sering terjadi; dengan ribuan benih hasilnya mendekati 3 : 1.", "Ingat pelajaran peluang empiris.", stim=S)
S = "Tabel Punnett tinggi tanaman (T tinggi dominan, t pendek)\n | T | t\nT | TT | Tt\nt | Tt | tt"
t.mc(2, "Perbandingan fenotipe tinggi : pendek adalah …", ["3 : 1", "1 : 2 : 1", "1 : 1", "4 : 0"], "TT dan dua Tt tampak tinggi, tt pendek. Rasio 1 : 2 : 1 adalah rasio genotipenya.", "Yang ditanya sifat yang tampak, bukan susunan gennya.", stim=S)
t.angka(2, "Berapa peluang (desimal) keturunan bergenotipe Tt?", 0.5, "", "2 dari 4 kotak berisi Tt: 2/4 = 0,5.", "Hitung kotak yang berisi Tt.", cek="2/4", stim=S)
t.mc(3, "Petani ingin memastikan tanaman tinggi miliknya TT atau Tt. Cara terbaik adalah menyilangkannya dengan …", ["tanaman pendek (tt)", "tanaman tinggi TT", "tanaman jenis lain", "dirinya lalu menimbang buahnya"], "Uji silang: bila muncul keturunan pendek, induknya pasti Tt. Bila semuanya tinggi, kemungkinan besar TT.", "Pasangan mana yang tidak menutupi alel resesif?", stim=S)
t.classify(2, "Bioteknologi konvensional atau modern?", {"Konvensional": ["tempe", "tape singkong", "yogurt"], "Modern": ["insulin dari bakteri rekombinan", "tanaman hasil rekayasa gen", "vaksin rekombinan"]}, "Konvensional memakai kerja mikroorganisme secara alami; modern memindahkan atau mengubah gen tertentu.", "Apakah ada gen yang dipindahkan dengan sengaja?")
t.fill(1, "Tempe dibuat dari kedelai dengan bantuan jamur ___.", ["Rhizopus", "Saccharomyces", "Lactobacillus", "Penicillium"], "Rhizopus mengikat kedelai dan memecah proteinnya sehingga mudah dicerna. Saccharomyces dipakai untuk roti dan tape.", "Bukan ragi roti dan bukan bakteri yogurt.")
t.urut(2, "Susun langkah membuat tempe.", ["Kedelai dicuci dan direndam", "Kulit dilepas lalu kedelai direbus", "Ditiriskan sampai dingin dan kering", "Diberi ragi tempe", "Dibungkus dan didiamkan 1–2 hari"], "Ragi diberikan setelah dingin agar jamurnya tidak mati kepanasan.", "Apa yang terjadi pada jamur bila kedelai masih mendidih?")
S = "Perusahaan benih menawarkan jagung hasil rekayasa gen yang tahan ulat. Panen naik 20%, tetapi benih harus dibeli lagi tiap musim dan ada kekhawatiran serbuknya menyilangi jagung lokal."
t.mc(2, "Kekhawatiran terhadap jagung lokal berkaitan dengan …", ["berkurangnya keanekaragaman genetik setempat", "berubahnya warna tanah menjadi hitam", "hilangnya kebutuhan air pada jagung", "meningkatnya kandungan garam di sawah"], "Serbuk sari dapat menyebar dan mencampur gen, sehingga varietas lokal yang khas bisa hilang.", "Apa yang dibawa serbuk sari?", stim=S)
t.mc(3, "Langkah paling bijak sebelum kelompok tani memutuskan adalah …", ["membandingkan data manfaat, biaya, dan risikonya", "langsung membeli karena panennya pasti naik", "menolak karena semua hasil bioteknologi berbahaya", "mengikuti iklan yang paling sering muncul"], "Keputusan berbasis bukti menimbang semua sisi, bukan hanya satu angka atau rasa takut.", "Pilihan mana yang memakai bukti dari kedua sisi?", stim=S)
t.mc(1, "Jenis kelamin anak secara biologis ditentukan oleh …", ["kromosom X atau Y dari sperma", "kromosom Y dari sel telur", "makanan ibu saat hamil", "bulan kelahirannya"], "Sel telur selalu membawa X. Sperma membawa X (XX) atau Y (XY).", "Sel kelamin mana yang dapat membawa Y?")
t.angka(3, "Pasangan memiliki tiga anak perempuan. Berapa persen peluang anak keempat laki-laki (dianggap sama mungkin)?", 50, "%", "Tiap kelahiran saling bebas, jadi peluangnya tetap 50%.", "Apakah kelahiran sebelumnya memengaruhi yang berikutnya?", cek="1/2*100")
t.sort(1, "Banyak kromosom sel tubuh: manusia 46, lalat buah 8, ercis 14, kucing 38, anjing 78. Urutkan dari yang paling sedikit.", [46, 8, 14, 38, 78], "8, 14, 38, 46, 78. Banyak kromosom tidak menunjukkan kecerdasan atau kerumitan.", "Lalat buah paling sedikit.")
t.tf(1, "Luka bekas operasi pada ayah akan diwariskan kepada anaknya.", False, "Bekas luka tidak mengubah DNA di sel kelamin. Yang diwariskan hanyalah gen.", "Apakah luka mengubah gen pada sel kelamin?")
t.mc(3, "Persilangan bunga merah × putih menghasilkan bunga merah muda, dan merah muda disilangkan sesamanya. Rasio merah : merah muda : putih yang diharapkan …", ["1 : 2 : 1", "3 : 0 : 1", "1 : 1 : 1", "2 : 1 : 1"], "Pada dominansi tak penuh, heterozigot tampil sebagai sifat antara, sehingga rasio fenotipe sama dengan genotipenya.", "Sifat heterozigotnya kini tampak berbeda dari keduanya.")
t.mc(2, "Bakteri dipakai memproduksi insulin manusia karena …", ["cepat berkembang dan dapat disisipi gen", "bakteri secara alami juga menderita diabetes", "bakteri memiliki pankreas", "bakteri tidak memiliki DNA"], "Gen insulin disisipkan ke bakteri, lalu bakteri yang banyak dan cepat tumbuh menghasilkannya dalam jumlah besar.", "Apa kelebihan bakteri dalam berkembang biak?")

# ---------------------------------------------------------------- isu lingkungan
t = M.topik(
    "isu_lingkungan", 9, "Isu Lingkungan dan Solusinya",
    "Sampah menggunung di belakang rumah susun, udara makin gerah, dan semua orang saling menunjuk.",
    ("Metana dari Sisa Makanan", "Sampah makanan yang menumpuk tanpa udara menghasilkan metana, gas rumah kaca yang kuat."),
    "Pemahaman IPA: pencemaran, perubahan iklim, krisis energi, dan ketahanan pangan",
    dict(title="Masalah Bersama, Kerja Bersama",
         intro="Sebungkus nasi sisa tampak sepele. Kalikan dengan semua penghuni rumah susun selama setahun, dan kamu mendapat bukit sampah beserta gas yang memanaskan Bumi.",
         points=["Pencemaran terjadi bila zat, energi, atau makhluk masuk ke lingkungan melebihi kemampuannya memulihkan diri.",
                 "Efek rumah kaca alami menjaga Bumi tetap hangat. Tambahan CO₂, metana, dan gas lain akibat kegiatan manusia memperkuatnya.",
                 "Cuaca adalah keadaan udara jangka pendek; iklim adalah pola rata-rata jangka panjang (umumnya 30 tahun).",
                 "Urutan pengelolaan sampah: kurangi, pakai ulang, daur ulang, lalu olah sisanya.",
                 "Eutrofikasi: limbah pupuk atau deterjen menyuburkan alga, oksigen air habis, ikan mati.",
                 "Mitigasi mengurangi penyebab (hemat energi, menanam pohon); adaptasi menyesuaikan diri dengan dampak (sumur resapan, tanaman tahan kering)."],
         example="Satu keluarga membuang 0,4 kg sisa makanan per hari. Untuk 100 keluarga setahun: 0,4 × 100 × 365 = 14.600 kg.",
         real_life="Bank sampah, komposter rumah susun, transportasi umum, dan memilih belanja tanpa kemasan berlebih.",
         misconception="Mengira satu hari dingin membuktikan pemanasan global tidak ada. Satu hari adalah cuaca, bukan iklim."))
t.mc(1, "Gas rumah kaca berikut yang banyak dihasilkan dari pembakaran bahan bakar fosil adalah …", ["karbon dioksida", "oksigen", "nitrogen", "helium"], "Pembakaran bahan yang mengandung karbon menghasilkan CO₂ yang menyerap panas.", "Hasil pembakaran bahan yang mengandung karbon.")
t.classify(1, "Sampah organik, dapat didaur ulang, atau berbahaya (B3)?", {"Organik": ["kulit pisang", "sisa sayur"], "Dapat didaur ulang": ["botol plastik bersih", "kardus kering"], "Berbahaya (B3)": ["baterai bekas", "lampu neon pecah"]}, "Organik dikomposkan; daur ulang ke bank sampah; B3 dikumpulkan terpisah karena mengandung logam berat.", "Mana yang mudah membusuk dan mana yang mengandung zat beracun?")
t.match(1, "Pasangkan pencemar dengan akibat utamanya.", [("pupuk berlebih di danau", "ledakan alga (eutrofikasi)"), ("gas belerang dioksida", "hujan asam"), ("bising mesin terus-menerus", "gangguan pendengaran"), ("merkuri dari tambang", "keracunan lewat ikan")], "Merkuri menumpuk makin tinggi pada pemangsa puncak (biomagnifikasi).", "Pupuk menyuburkan apa di dalam air?")
t.tf(1, "Tanpa efek rumah kaca alami, suhu rata-rata Bumi akan jauh lebih dingin.", True, "Efek alami menahan sebagian panas sehingga Bumi layak huni. Masalahnya adalah penguatannya yang berlebihan.", "Apa fungsi selimut di malam yang dingin?")
t.tf(2, "Satu pekan hujan deras di musim kemarau sudah membuktikan iklim suatu daerah berubah.", False, "Itu kejadian cuaca. Perubahan iklim dilihat dari pola puluhan tahun.", "Berapa lama data yang diperlukan untuk membicarakan iklim?")
S = "Sampah harian Rumah Susun Tunas (100 keluarga)\nJenis | kg per hari\nsisa makanan | 45\nplastik | 20\nkertas/kardus | 15\nlainnya | 20"
t.angka(1, "Berapa persen sampah berupa sisa makanan?", 45, "%", "Total 100 kg, sehingga 45 kg = 45%.", "Jumlahkan semua jenis sampahnya dulu.", cek="45/(45+20+15+20)*100", stim=S)
t.mc(2, "Satu program yang paling banyak mengurangi kiriman sampah ke TPA adalah …", ["komposter bersama untuk sisa makanan", "lomba menghias tempat sampah", "membakar plastik di halaman", "mengganti kantong sampah hitam menjadi putih"], "Sisa makanan bagian terbesar (45 kg). Membakar plastik menghasilkan gas beracun.", "Jenis sampah mana yang paling besar?", stim=S)
t.angka(3, "Bila 80% sisa makanan dikomposkan dan separuh plastik serta kertas didaur ulang, berapa kilogram sampah per hari yang masih ke TPA?", 46.5, "kg", "Kompos 36 kg; plastik 10 kg; kertas 7,5 kg. Berkurang 53,5 kg, sisa 100 − 53,5 = 46,5 kg.", "Hitung pengurangan tiap jenis, lalu kurangkan dari total.", cek="100-(0.8*45+0.5*20+0.5*15)", stim=S)
S = "Rata-rata suhu tahunan sebuah kota (°C)\nPeriode | Suhu\n1961–1990 | 26,4\n1991–2020 | 27,1\nJumlah pohon jalan: dari 12.000 menjadi 5.000."
t.angka(1, "Berapa °C kenaikan rata-rata suhu antara kedua periode?", 0.7, "°C", "27,1 − 26,4 = 0,7 °C dalam rata-rata 30 tahunan.", "Kurangkan kedua nilai di tabel.", cek="27.1-26.4", stim=S)
t.mc(2, "Mengapa rata-rata 30 tahun dipakai, bukan suhu satu hari?", ["Pola jangka panjang tidak mudah tertipu cuaca sesaat", "Termometer hanya akurat setelah 30 tahun", "Suhu satu hari tidak bisa diukur", "Angka 30 selalu menghasilkan suhu lebih tinggi"], "Rata-rata panjang meredam naik-turun harian dan tahunan sehingga kecenderungannya terlihat.", "Bedakan cuaca dan iklim.", stim=S)
t.mc(3, "Seorang warga menyimpulkan, 'Kenaikan suhu kota ini 100% karena pohon ditebang.' Tanggapan yang tepat adalah …", ["pohon berperan, tetapi faktor lain juga perlu diperiksa", "benar, karena kedua data berubah bersamaan", "salah, karena pohon tidak pernah memengaruhi suhu", "benar, karena jumlah pohon berkurang 7.000"], "Dua hal yang berubah bersama belum tentu hanya berhubungan sebab-akibat tunggal. Suhu kota dipengaruhi banyak faktor.", "Adakah penyebab lain yang tidak ada di tabel?", stim=S)
t.urut(2, "Susun proses eutrofikasi.", ["Pupuk terbawa air ke danau", "Alga tumbuh sangat lebat", "Alga mati dan diuraikan bakteri", "Oksigen terlarut habis", "Ikan mati"], "Bakteri pengurai memakai banyak oksigen, dan itulah yang mematikan ikan.", "Zat hara tambahan membuat siapa tumbuh subur lebih dulu?")
t.mc(1, "Kegiatan yang termasuk 'kurangi' (reduce) adalah …", ["menolak sedotan plastik", "melebur botol menjadi biji plastik", "menjadikan kaleng sebagai pot", "mengumpulkan kardus di bank sampah"], "Reduce mencegah sampah sebelum terbentuk. Pot kaleng adalah pakai ulang, melebur botol adalah daur ulang.", "Pilihan mana yang membuat sampahnya tidak pernah ada?")
t.classify(2, "Mitigasi atau adaptasi perubahan iklim?", {"Mitigasi (mengurangi penyebab)": ["beralih ke panel surya", "naik angkutan umum"], "Adaptasi (menyesuaikan dampak)": ["menanam padi tahan genangan", "meninggikan rumah di daerah rob", "menampung air hujan untuk kemarau"]}, "Mitigasi menekan gas rumah kaca, adaptasi mengurangi kerugian dari dampak yang sudah terjadi.", "Apakah tindakannya mengurangi gas atau menyiapkan diri?")
t.fill(1, "Penumpukan zat beracun yang makin tinggi pada pemangsa puncak disebut ___.", ["biomagnifikasi", "eutrofikasi", "fotosintesis", "reboisasi"], "Zat yang tidak terurai terkumpul dari banyak mangsa yang dimakan, sehingga kadarnya makin besar di puncak.", "Zatnya tidak terurai. Apa akibatnya bagi pemangsa yang memakan banyak mangsa?")
S = "Kadar merkuri di Teluk (satuan ppm)\nplankton 0,01 → ikan kecil 0,1 → ikan sedang 0,8 → ikan pemangsa besar 6"
t.angka(2, "Berapa kali kadar merkuri pada ikan pemangsa besar dibanding ikan kecil?", 60, "kali", "6 : 0,1 = 60 kali lebih tinggi.", "Bagi kadar pada pemangsa dengan kadar pada ikan kecil.", cek="6/0.1", stim=S)
t.mc(3, "Saran makan ikan yang paling masuk akal berdasarkan data ini adalah …", ["lebih sering memilih ikan kecil", "berhenti makan semua ikan selamanya", "memilih ikan terbesar karena gizinya terbanyak", "mencuci ikan besar agar merkurinya hilang"], "Ikan kecil berkadar jauh lebih rendah dan tetap bergizi. Merkuri tersimpan di jaringan sehingga tidak hilang dengan dicuci.", "Di tingkat mana kadarnya paling rendah tetapi masih bisa dimakan?", stim=S)
t.sort(1, "Perkiraan waktu terurai (dalam tahun) yang sering dipakai pada poster: 1, 50, 450, 10, 200. Urutkan dari yang tercepat.", [50, 1, 450, 10, 200], "Tercepat berarti tahunnya paling sedikit: 1, 10, 50, 200, 450.", "Cepat terurai berarti waktunya singkat.")
t.angka(2, "Seorang siswa beralih dari motor ke sepeda untuk 6 km per hari. Bila motor mengeluarkan 80 g CO₂ per km, berapa gram emisi yang dihindari dalam 5 hari?", 2400, "g", "6 × 80 × 5 = 2.400 g, atau 2,4 kg CO₂.", "Hitung emisi sehari dulu.", cek="6*80*5")
t.mc(2, "Cara meningkatkan ketahanan pangan kota dengan lahan sempit adalah …", ["menanam sayur hidroponik di atap", "hanya mengandalkan pangan impor", "mengubah taman menjadi tempat parkir", "membuang sayur yang bentuknya jelek"], "Produksi setempat dan pangan beragam mengurangi ketergantungan, sedangkan membuang makanan memperburuk masalah.", "Pilihan mana yang menambah sumber pangan?")
t.mc(3, "Kendaraan listrik mengurangi asap di jalan, tetapi manfaat iklimnya paling besar bila …", ["listriknya berasal dari sumber terbarukan", "baterainya dibuang setiap tahun", "dipakai untuk jarak yang lebih jauh dari perlu", "listriknya berasal dari pembakaran batu bara"], "Bila listriknya dari batu bara, emisinya berpindah ke pembangkit. Sumber energinya ikut menentukan.", "Dari mana listrik untuk mengisi baterainya?")
t.mc(1, "Penyebab utama udara kota lebih panas daripada desa di sekitarnya adalah …", ["banyak aspal dan sedikit pohon", "kota lebih dekat ke Matahari", "kota tidak memiliki angin", "desa lebih banyak menghasilkan salju"], "Aspal dan beton menyimpan panas, sedangkan pohon mendinginkan lewat naungan dan penguapan. Gejala ini disebut pulau panas perkotaan.", "Bandingkan permukaan yang ada di kota dan di desa.")
t.tf(1, "Membakar sampah plastik di halaman aman karena sampahnya cepat hilang.", False, "Pembakaran terbuka menghasilkan partikel halus dan zat beracun seperti dioksin yang terhirup warga.", "Sampahnya benar-benar hilang atau berpindah ke udara?")
t.mc(2, "Sumur resapan di halaman membantu kota karena …", ["air hujan tersimpan di dalam tanah", "air limbah pabrik dapat dibuang langsung ke air tanah", "air hujan mengalir lebih cepat ke selokan dan sungai", "air tanah menguap sehingga udara menjadi lebih kering"], "Resapan mengurangi limpasan di permukaan dan mengisi cadangan air tanah untuk musim kemarau.", "Ke mana air hujan pergi bila halaman ditutup semen?")

