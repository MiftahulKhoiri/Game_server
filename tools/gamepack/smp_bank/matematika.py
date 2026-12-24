"""Bank Matematika SMP (kelas 7–9). Semua soal ditulis sendiri; jawaban angka dihitung ulang perakit lewat `cek`."""
from fractions import Fraction as F

from ._alat import Mapel, angka as n, pec, pilih, rp

M = Mapel("matematika")

# =========================================================== KELAS 7 ===========================================
# ---------------------------------------------------------------- bilangan bulat
t = M.topik(
    "bilangan_bulat", 7, "Bilangan Bulat",
    "Tinggi air sumur Desa Sukajati naik-turun. Papan ukurnya memakai angka di bawah nol.",
    ("Nol Bukan Kosong", "Nol pada termometer atau papan ukur adalah titik acuan. Bilangan negatif berarti berada di sisi lain acuan itu."),
    "Bilangan: operasi bilangan bulat, faktor, dan kelipatan dalam masalah nyata",
    dict(title="Di Atas dan di Bawah Nol",
         intro="Papan ukur sumur Mbah Lastri menunjukkan −2 m. Airnya hilang? Tidak: permukaannya 2 m di bawah garis acuan. Tanda minus itu petunjuk arah.",
         points=["Bilangan bulat terdiri atas bilangan negatif, nol, dan positif. Di garis bilangan, makin ke kanan makin besar, jadi −3 > −8.",
                 "Mengurangi bilangan negatif sama dengan menambah lawannya: 5 − (−3) = 5 + 3 = 8.",
                 "Perkalian atau pembagian dua bilangan bertanda sama hasilnya positif; bertanda beda hasilnya negatif.",
                 "Urutan hitung: tanda kurung, pangkat, kali/bagi (dari kiri), lalu tambah/kurang (dari kiri).",
                 "FPB dipakai untuk membagi rata sebanyak mungkin kelompok; KPK dipakai untuk mencari kapan kejadian berulang bertemu lagi."],
         example="Suhu puncak bukit −2 °C, lalu turun 5 °C, lalu naik 9 °C: −2 − 5 + 9 = −7 + 9 = 2. Suhu akhirnya 2 °C.",
         real_life="Saldo utang-piutang, kedalaman laut, selisih gol, dan suhu ruang pendingin ikan semuanya memakai bilangan negatif.",
         misconception="Banyak yang mengira −10 lebih besar dari −2 karena 10 lebih besar dari 2. Padahal −10 lebih jauh di kiri nol, jadi lebih kecil."))
t.mc(1, "Hasil dari −7 + 12 adalah …", pilih(5, -5, 19, -19), "Mulai dari −7, maju 12 langkah: 7 langkah sampai nol, sisa 5 langkah ke kanan. Hasilnya 5.", "Bayangkan garis bilangan. Berapa langkah untuk sampai ke nol dulu?", cek="-7+12")
t.mc(1, "Hasil dari 6 − (−9) adalah …", pilih(15, -3, 3, -15), "Mengurangi −9 sama dengan menambah 9, jadi 6 + 9 = 15.", "Apa lawan dari −9? Pengurangan bisa diubah menjadi penjumlahan dengan lawannya.", cek="6-(-9)")
t.tf(1, "−15 lebih kecil daripada −4.", True, "Di garis bilangan, −15 berada di sebelah kiri −4, sehingga nilainya lebih kecil.", "Mana yang letaknya lebih kiri di garis bilangan?")
t.tf(1, "Hasil kali dua bilangan negatif selalu negatif.", False, "Dua bilangan bertanda sama menghasilkan bilangan positif, misalnya (−3) × (−4) = 12.", "Coba uji dengan (−1) × (−1).")
t.sort(1, "Urutkan suhu ruang pendingin ini (°C) dari yang paling dingin.", [-4, 3, -18, 0, -9], "Yang paling dingin adalah yang paling kiri di garis bilangan: −18, −9, −4, 0, 3.", "Untuk bilangan negatif, angka yang tampak besar justru lebih dingin.")
t.sort(2, "Urutkan hasil selisih gol lima tim dari yang tertinggi.", [-3, 7, -11, 2, -6], "Dari terbesar: 7, 2, −3, −6, −11. Bilangan negatif yang paling dekat nol adalah negatif terbesar.", "Taruh yang positif dulu, lalu lihat jarak tiap bilangan negatif ke nol.", desc=True)
t.fill(1, "−8 × ___ = 56", pilih(-7, 7, -48, 64), "56 : (−8) = −7. Hasil positif berarti kedua faktor bertanda sama.", "Gunakan pembagian, lalu cek tandanya: hasilnya positif, faktor pertama negatif.", cek="56/-8")
t.angka(1, "Berapa hasil −45 : 9 + 11?", 6, "", "Pembagian didahulukan: −45 : 9 = −5, lalu −5 + 11 = 6.", "Kerjakan pembagian sebelum penjumlahan.", cek="-45/9+11")
t.angka(2, "Berapa hasil 18 − 3 × (−4 + 10) : 2?", 9, "", "Kurung dulu: −4 + 10 = 6. Lalu 3 × 6 : 2 = 9. Terakhir 18 − 9 = 9.", "Kerjakan isi kurung, lalu kali dan bagi dari kiri, baru kurangi.", cek="18-3*(-4+10)/2")
t.classify(1, "Hasilnya positif atau negatif?", {"Positif": ["(−6) × (−5)", "−3 + 10", "(−24) : (−8)"], "Negatif": ["(−7) × 4", "5 − 12", "36 : (−9)"]}, "Tanda sama pada kali/bagi menghasilkan positif, tanda beda menghasilkan negatif. Untuk tambah/kurang, lihat arah dan panjang langkahnya.", "Pisahkan dulu soal kali/bagi dari soal tambah/kurang.")
t.match(2, "Pasangkan operasi dengan hasilnya.", [("−9 + 4", "−5"), ("−9 − 4", "−13"), ("−9 × (−4)", "36"), ("9 × (−4)", "−36")], "−9 + 4 = −5; −9 − 4 = −13; (−9)(−4) = 36; 9(−4) = −36.", "Tentukan tandanya dulu, baru besar angkanya.")
S = "Papan ukur sumur Mbah Lastri (acuan 0 = bibir bak)\nHari | Tinggi air (cm)\nSenin | −120\nSelasa | −95\nRabu | −140\nKamis | −110"
t.mc(2, "Pada hari apa permukaan air paling tinggi?", ["Selasa", "Rabu", "Senin", "Kamis"], "Nilai terbesar adalah −95, yaitu yang paling dekat dengan bibir bak. Itu terjadi hari Selasa.", "Cari bilangan yang paling dekat dengan nol.", stim=S)
t.angka(2, "Berapa sentimeter permukaan air naik dari Rabu ke Kamis?", 30, "cm", "Perubahan = akhir − awal = −110 − (−140) = −110 + 140 = 30 cm.", "Kurangkan tinggi hari sebelumnya dari tinggi hari sesudahnya.", cek="-110-(-140)", stim=S)
t.mc(3, "Hari Jumat hujan, air naik 65 cm dari hari Kamis. Hari Sabtu warga memompa sehingga turun 40 cm. Berapa tinggi air pada Sabtu?", pilih(-85, -5, -215, 85, f=lambda x: n(x) + " cm"), "−110 + 65 = −45, lalu −45 − 40 = −85 cm. Airnya masih 85 cm di bawah bibir bak.", "Mulai dari data Kamis. Naik berarti tambah, turun berarti kurang.", cek="-110+65-40", stim=S)
S = "Aturan lomba cerdas cermat Karang Taruna: benar +4, salah −2, tidak dijawab −1. Jumlah soal 25."
t.angka(2, "Tim Raka menjawab 16 benar, 6 salah, dan 3 kosong. Berapa skornya?", 49, "poin", "16 × 4 = 64; 6 × (−2) = −12; 3 × (−1) = −3. Jumlahnya 64 − 12 − 3 = 49.", "Hitung sumbangan skor dari tiap jenis jawaban secara terpisah.", cek="16*4+6*-2+3*-1", stim=S)
t.mc(3, "Tim Naya menjawab 15 benar dan memperoleh skor 45. Berapa soal yang salah?", pilih(5, 10, 7, 3), "Sisa soal 25 − 15 = 10. Skor dari sisa itu 45 − 60 = −15. Jika semuanya kosong nilainya −10; tiap soal salah menambah −1 lagi, jadi ada 5 yang salah dan 5 kosong: −10 − 5 = −15.", "Skor dari 15 jawaban benar adalah 60. Berapa poin yang hilang, dan dari berapa soal?", cek="(60-45)-(25-15)", stim=S)
t.tf(3, "Menebak satu soal yang tadinya kosong lalu ternyata salah menurunkan skor sebanyak 1 poin.", True, "Kosong bernilai −1 dan salah bernilai −2. Perubahannya −2 − (−1) = −1, jadi skor turun 1 poin.", "Bandingkan nilai soal kosong dengan nilai soal salah.", stim=S)
t.mc(2, "Lampu hias pos ronda berkedip tiap 12 detik, lampu gapura tiap 18 detik. Keduanya baru saja berkedip bersamaan. Berapa detik lagi mereka berkedip bersamaan?", pilih(36, 6, 30, 216, f=lambda x: n(x) + " detik"), "Kejadian berulang bertemu lagi pada kelipatan bersama terkecil. KPK 12 dan 18 = 36.", "Tulis kelipatan 12 dan kelipatan 18, lalu cari yang pertama sama.", cek="lcm(12,18)")
t.angka(2, "Berapa FPB dari 48 dan 72?", 24, "", "48 = 2⁴ × 3 dan 72 = 2³ × 3². Faktor bersama terbesarnya 2³ × 3 = 24.", "Uraikan menjadi faktor prima, lalu ambil faktor yang sama dengan pangkat terkecil.", cek="gcd(48,72)")
S = "Ibu-ibu PKK punya 84 telur asin dan 60 jeruk. Semua akan dimasukkan ke kantong untuk warga. Isi setiap kantong harus sama persis dan tidak boleh ada sisa."
t.mc(2, "Berapa kantong paling banyak yang bisa dibuat?", pilih(12, 6, 420, 4, f=lambda x: n(x) + " kantong"), "Jumlah kantong harus membagi habis 84 dan 60. Yang terbesar adalah FPB(84, 60) = 12.", "Banyak kantong harus menjadi faktor dari kedua bilangan.", cek="gcd(84,60)", stim=S)
t.angka(3, "Bila kantong yang dibuat sebanyak mungkin, berapa butir telur di setiap kantong?", 7, "butir", "Banyak kantong terbanyak 12, sehingga 84 : 12 = 7 telur per kantong.", "Tentukan dulu jumlah kantong terbanyak, lalu bagikan telurnya.", cek="84/gcd(84,60)", stim=S)
S = "Suhu di sebuah gudang pendingin ikan\nJam | Suhu (°C)\n08.00 | −18\n10.00 | −12\n12.00 | −15\n14.00 | −9"
t.mc(2, "Dalam selang waktu mana suhu justru menurun?", ["10.00–12.00", "08.00–10.00", "12.00–14.00", "tidak pernah menurun"], "Dari −12 °C ke −15 °C suhu turun 3 °C. Pada dua selang lainnya suhu naik.", "Hitung suhu akhir dikurangi suhu awal di tiap selang, lalu lihat tandanya.", stim=S)
t.angka(3, "Ikan beku sebaiknya disimpan pada −18 °C atau lebih dingin. Berapa derajat suhu pukul 14.00 harus diturunkan agar tepat −18 °C?", 9, "°C", "Selisihnya −9 − (−18) = 9, jadi suhu harus turun 9 °C.", "Cari jarak antara dua suhu itu di garis bilangan.", cek="-9-(-18)", stim=S)
t.mc(3, "Bilangan bulat a dan b memenuhi a × b < 0 dan a + b > 0. Pernyataan mana yang pasti benar?", ["Tandanya berbeda, dan yang positif lebih jauh dari nol", "Keduanya positif, tetapi a lebih besar daripada b", "Tandanya berbeda, dan yang negatif lebih jauh dari nol", "Keduanya negatif, tetapi b lebih besar daripada a"], "Hasil kali negatif berarti tandanya beda. Jumlahnya positif berarti bilangan positifnya berjarak lebih besar dari nol, misalnya 7 dan −3.", "Syarat pertama memberi tahu tanda; syarat kedua memberi tahu siapa yang 'menang'.")
t.tf(2, "KPK dari dua bilangan asli selalu sama dengan hasil kali kedua bilangan itu.", False, "Itu hanya berlaku bila FPB-nya 1. Contoh penyangkal: KPK 4 dan 6 adalah 12, bukan 24.", "Coba dengan pasangan yang punya faktor bersama.")
t.urut(2, "Susun langkah menghitung 20 − 2 × (3 − 8).", ["Hitung 3 − 8 = −5", "Hitung 2 × (−5) = −10", "Tulis 20 − (−10)", "Ubah menjadi 20 + 10 = 30"], "Kurung lebih dulu, lalu perkalian, baru pengurangan. Mengurangi −10 sama dengan menambah 10.", "Apa yang selalu dikerjakan sebelum perkalian?")
for d, q, (a, b, c), e in [
    (2, "Penyelam kerang berada di −14 m, naik 6 m, lalu turun lagi 9 m. Di ketinggian berapa ia sekarang?", (-14, 6, -9), "m"),
    (2, "Kas kelas minus Rp12 ribu, lalu terkumpul iuran Rp35 ribu, dan dipakai membeli sapu Rp18 ribu. Berapa ribu rupiah saldonya?", (-12, 35, -18), "ribu rupiah"),
    (1, "Lift gudang berada di lantai −2, naik 7 lantai, lalu turun 4 lantai. Di lantai berapa lift itu?", (-2, 7, -4), "")]:
    h = a + b + c
    t.angka(d, q, h, e, f"Tulis berurutan: {n(a)} + {n(b)} − {n(-c)} = {n(a + b)} − {n(-c)} = {n(h)}{' ' + e if e else ''}.", "Tulis dulu kalimat matematikanya: naik atau masuk berarti tambah, turun atau keluar berarti kurang.", cek=f"{a}+{b}+{c}")
t.mc(3, "Jadwal ronda Pak Karyo tiap 4 hari, Pak Tarno tiap 6 hari, dan Pak Wiryo tiap 9 hari. Hari ini mereka ronda bersama. Berapa hari lagi ketiganya ronda bersama?", pilih(36, 19, 216, 18, f=lambda x: n(x) + " hari"), "KPK dari 4, 6, dan 9 = 2² × 3² = 36. Pada 18 hari, Pak Karyo tidak ronda karena 18 bukan kelipatan 4.", "Cari bilangan terkecil yang habis dibagi 4, 6, dan 9 sekaligus.", cek="lcm(4,6,9)")

# ---------------------------------------------------------------- bilangan rasional
t = M.topik(
    "bilangan_rasional", 7, "Bilangan Rasional",
    "Pupuk, kain, dan ladang jarang berukuran bulat. Pecahan dan desimal membuat pembagian tetap adil.",
    ("Banyak Wajah, Satu Nilai", "1/4, 0,25, dan 25% adalah bilangan yang sama. Pilih bentuk yang paling mudah untuk dihitung."),
    "Bilangan: membandingkan dan mengoperasikan bilangan rasional (pecahan, desimal, persen)",
    dict(title="Bilangan di Antara Dua Bilangan Bulat",
         intro="Separuh karung pupuk dibagi untuk tiga petak sawah. Tiap petak dapat berapa? Jawabannya bukan bilangan bulat, tetapi tetap pasti: 1/6 karung.",
         points=["Bilangan rasional adalah bilangan yang bisa ditulis a/b dengan a dan b bilangan bulat dan b ≠ 0. Contohnya −3/4, 0,2, dan 5.",
                 "Untuk membandingkan pecahan, samakan penyebutnya atau ubah semuanya menjadi desimal.",
                 "Tambah dan kurang memerlukan penyebut yang sama; perkalian langsung pembilang × pembilang dan penyebut × penyebut.",
                 "Membagi dengan pecahan sama dengan mengalikan kebalikannya: 3 : 1/2 = 3 × 2 = 6.",
                 "Persen berarti per seratus: 35% = 35/100 = 0,35."],
         example="3/4 kg gula dibungkus masing-masing 1/8 kg: 3/4 : 1/8 = 3/4 × 8 = 6 bungkus.",
         real_life="Takaran resep, diskon toko, dan pembagian hasil panen hampir selalu berupa pecahan atau persen.",
         misconception="Mengira 0,35 lebih besar dari 0,4 karena 35 lebih besar dari 4. Bandingkan persepuluhannya dulu: 4 persepuluh lebih besar dari 3 persepuluh."))
t.mc(1, "Hasil dari 2/3 + 1/4 adalah …", ["11/12", "3/7", "3/12", "2/12"], "Samakan penyebut menjadi 12: 8/12 + 3/12 = 11/12.", "Penyebut harus sama dulu. Berapa KPK dari 3 dan 4?", cek="2/3+1/4")
t.mc(1, "Bentuk desimal dari 3/8 adalah …", pilih(0.375, 0.38, 2.667, 0.83), "3 : 8 = 0,375. Bisa juga 375/1.000 yang disederhanakan menjadi 3/8.", "Garis pecahan berarti dibagi.", cek="3/8")
t.tf(1, "0,45 lebih kecil daripada 0,5.", True, "0,5 = 0,50. Lima puluh perseratus lebih besar daripada empat puluh lima perseratus.", "Samakan banyak angka di belakang koma.")
t.tf(2, "Hasil bagi suatu bilangan positif dengan pecahan antara 0 dan 1 selalu lebih kecil dari bilangan semula.", False, "Justru lebih besar. Contoh 6 : 1/2 = 12, karena dalam 6 ada 12 buah setengahan.", "Ada berapa potongan setengah di dalam 6?")
t.fill(1, "3/5 = ___/20", pilih(12, 18, 15, 9), "5 dikali 4 menjadi 20, maka 3 juga dikali 4 menjadi 12.", "Penyebut dikali berapa? Lakukan hal yang sama pada pembilang.", cek="3/5*20")
t.urut(2, "Susun bilangan ini dari yang terkecil.", ["−3/4", "−0,5", "0,2", "1/4", "30%"], "Dalam desimal: −0,75; −0,5; 0,2; 0,25; 0,3.", "Ubah semuanya ke bentuk desimal.")
t.urut(3, "Susun pecahan ini dari yang terbesar.", ["7/8", "5/6", "3/4", "2/3", "3/5"], "Desimalnya 0,875; 0,833…; 0,75; 0,667…; 0,6. Pecahan yang 'kurang sedikit lagi' menjadi satu bernilai lebih besar.", "Hitung berapa kekurangan tiap pecahan agar menjadi 1.")
t.match(1, "Pasangkan bentuk yang senilai.", [("1/5", "20%"), ("3/4", "0,75"), ("1/8", "12,5%"), ("5/4", "1,25")], "1/5 = 20%; 3/4 = 0,75; 1/8 = 0,125 = 12,5%; 5/4 = 1,25.", "Ubah pecahan ke desimal, lalu kalikan 100 untuk persen.")
t.classify(2, "Lebih dari setengah atau kurang dari setengah?", {"Lebih dari 1/2": ["4/7", "0,503", "55%"], "Kurang dari 1/2": ["5/11", "0,49", "3/8"]}, "Bandingkan pembilang dengan separuh penyebut: separuh 7 adalah 3,5 sehingga 4/7 lebih; separuh 11 adalah 5,5 sehingga 5/11 kurang.", "Separuh dari penyebutnya berapa?")
t.angka(1, "Berapa hasil 2,4 × 0,5?", 1.2, "", "Mengalikan 0,5 sama dengan mengambil setengahnya: setengah dari 2,4 adalah 1,2.", "Mengalikan dengan 0,5 sama artinya dengan mengambil separuhnya.", cek="2.4*0.5")
t.angka(2, "Berapa hasil 3/4 : 3/8?", 2, "", "3/4 : 3/8 = 3/4 × 8/3 = 24/12 = 2. Artinya ada 2 potongan tiga perdelapan dalam tiga perempat.", "Membagi dengan pecahan sama dengan mengalikan kebalikannya.", cek="(3/4)/(3/8)")
t.mc(2, "Hasil dari −1/2 − 2/3 adalah …", ["−7/6", "−3/5", "1/6", "−1/6"], "Samakan penyebut: −3/6 − 4/6 = −7/6.", "Kedua suku bergerak ke arah kiri pada garis bilangan.", cek="-1/2-2/3")
S = "Hasil panen Pak Karyo: 2,4 ton gabah.\nDipakai untuk | Bagian\nBenih musim depan | 1/12\nPersediaan keluarga | 1/4\nDijual ke koperasi | sisanya"
t.mc(2, "Bagian yang dijual ke koperasi adalah …", ["2/3", "1/3", "3/4", "5/6"], "Dipakai 1/12 + 3/12 = 4/12 = 1/3. Sisanya 1 − 1/3 = 2/3.", "Jumlahkan dulu bagian yang tidak dijual.", cek="1-1/12-1/4", stim=S)
t.angka(3, "Berapa ton gabah yang dijual ke koperasi?", 1.6, "ton", "Bagian yang dijual 2/3. Jadi 2/3 × 2,4 = 1,6 ton.", "Cari dulu bagian sisanya, baru kalikan dengan seluruh panen.", cek="2.4*(1-1/12-1/4)", stim=S)
t.angka(2, "Berapa kilogram benih yang disisihkan? (1 ton = 1.000 kg)", 200, "kg", "2,4 ton = 2.400 kg, lalu 1/12 × 2.400 = 200 kg.", "Ubah ton menjadi kilogram terlebih dahulu.", cek="2400/12", stim=S)
S = "Dua toko menjual sepatu yang sama, harga awal Rp240.000.\nToko A: diskon 25%.\nToko B: diskon 15%, lalu di kasir dipotong lagi 10% dari harga setelah diskon pertama."
t.mc(2, "Berapa harga sepatu di Toko A?", pilih(180000, 60000, 215000, 200000, f=rp), "Diskon 25% × 240.000 = 60.000, sehingga harganya 240.000 − 60.000 = Rp180.000.", "Diskon adalah potongan, bukan harga yang dibayar.", cek="240000*0.75", stim=S)
t.mc(3, "Di toko mana harganya lebih murah, dan berapa selisihnya?", ["Toko A, lebih murah Rp3.600", "Toko B, lebih murah Rp3.600", "Sama saja, karena 15% + 10% = 25%", "Toko A, lebih murah Rp24.000"], "Toko B: 240.000 × 0,85 = 204.000, lalu × 0,9 = 183.600. Toko A 180.000. Diskon kedua dihitung dari harga yang sudah turun, jadi totalnya hanya 23,5%.", "Diskon kedua di Toko B dihitung dari harga mana?", stim=S)
t.tf(3, "Bila harga naik 20% lalu turun 20%, harganya kembali seperti semula.", False, "Misal Rp100.000 naik menjadi Rp120.000, lalu turun 20% dari 120.000, yaitu 24.000, sehingga menjadi Rp96.000.", "Coba dengan harga Rp100.000. Turun 20% dari angka yang mana?")
S = "Resep wedang jahe untuk 4 gelas: 3/4 liter air, 60 g jahe, 1/8 kg gula merah."
t.mc(2, "Untuk 10 gelas, air yang diperlukan adalah …", ["1 7/8 liter", "7 1/2 liter", "3 liter", "1 1/2 liter"], "10 gelas = 2,5 kali resep. 3/4 × 2,5 = 15/8 = 1 7/8 liter.", "Berapa kali lipat 10 gelas dibanding 4 gelas?", stim=S)
t.angka(3, "Berapa gram gula merah untuk 10 gelas?", 312.5, "g", "1/8 kg = 125 g. Untuk 2,5 kali resep: 125 × 2,5 = 312,5 g.", "Ubah 1/8 kg ke gram dahulu, lalu kalikan dengan pembesaran resep.", cek="1000/8*10/4", stim=S)
S = "Tiga botol minyak goreng merek berbeda di warung\nBotol | Isi (L) | Harga\nP | 0,9 | Rp16.200\nQ | 1,8 | Rp31.500\nR | 2 | Rp36.000"
t.mc(3, "Botol mana yang paling murah per liternya?", ["Q", "P", "R", "P dan R"], "P: 16.200 : 0,9 = 18.000 per liter. Q: 31.500 : 1,8 = 17.500 per liter. R: 36.000 : 2 = 18.000 per liter.", "Harga per liter = harga dibagi isi.", stim=S)
t.angka(2, "Berapa rupiah harga per liter botol P?", 18000, "rupiah", "16.200 : 0,9 = 162.000 : 9 = 18.000 rupiah per liter.", "Kalikan pembilang dan penyebut dengan 10 agar pembaginya bulat.", cek="16200/0.9", stim=S)
t.mc(2, "Bilangan manakah yang terletak di antara 0,6 dan 2/3?", ["0,65", "0,58", "0,7", "3/5"], "2/3 = 0,666…, jadi 0,65 berada di antaranya. 3/5 sama dengan 0,6 sehingga tidak di antaranya.", "Ubah 2/3 ke desimal.")
t.mc(1, "Berapa 15% dari 80?", pilih(12, 15, 8, 65), "10% dari 80 adalah 8 dan 5%-nya 4, jadi 15% = 12.", "Mulai dari 10%, lalu tambah separuhnya.", cek="0.15*80")
for d, q, a, b, unit, c in [
    (2, "Pita sepanjang 4 1/2 m dipotong-potong 3/4 m. Berapa potong yang diperoleh?", F(9, 2), F(3, 4), "potong", "4,5 : 0,75"),
    (2, "Sebuah galon berisi 6 liter air dituang ke gelas berukuran 1/4 liter. Berapa gelas yang terisi penuh?", F(6), F(1, 4), "gelas", "6 : 1/4"),
    (3, "Tali 7 1/2 m dipakai membuat simpul, tiap simpul memerlukan 5/8 m. Berapa simpul yang bisa dibuat?", F(15, 2), F(5, 8), "simpul", "7,5 : 0,625")]:
    h = int(a / b)
    t.angka(d, q, h, unit, f"{c} = {pec(a)} × {b.denominator}/{b.numerator} = {h} {unit}.", "Pertanyaannya: ada berapa bagian kecil di dalam yang besar? Itu pembagian.", cek=f"({a})/({b})")
t.mc(3, "Hari pertama Naya membaca 1/3 buku. Hari kedua ia membaca 1/2 dari sisanya. Bagian buku yang belum dibaca adalah …", ["1/3", "1/6", "1/2", "2/3"], "Sisa setelah hari pertama 2/3. Hari kedua membaca 1/2 × 2/3 = 1/3. Belum dibaca: 2/3 − 1/3 = 1/3.", "Setengah dari sisa, bukan setengah dari seluruh buku.", cek="(1-1/3)*(1-1/2)")
t.angka(1, "Berapa hasil 1,25 + 0,8?", 2.05, "", "Luruskan komanya: 1,25 + 0,80 = 2,05.", "Tulis 0,8 sebagai 0,80 lalu jumlahkan bersusun.", cek="1.25+0.8")
t.mc(2, "Sebuah ember bocor kehilangan 0,15 liter air setiap 10 menit. Dari 6 liter air, berapa yang tersisa setelah 2 jam?", pilih(4.2, 1.8, 5.7, 5.85, f=lambda x: n(x) + " liter"), "2 jam = 12 kali 10 menit. Hilang 12 × 0,15 = 1,8 liter, sisanya 6 − 1,8 = 4,2 liter.", "Ada berapa kali 10 menit dalam 2 jam?", cek="6-0.15*12")

# ---------------------------------------------------------------- rasio
t = M.topik(
    "rasio", 7, "Rasio dan Perbandingan",
    "Jamu Mbah Lastri selalu pas rasanya, untuk 4 orang maupun 40 orang. Rahasianya rasio.",
    ("Skala Peta", "Skala 1 : 50.000 berarti 1 cm di peta mewakili 50.000 cm, yaitu 500 m di lapangan."),
    "Bilangan & aljabar: rasio, skala, laju, dan proporsi dalam masalah nyata",
    dict(title="Membandingkan dengan Adil",
         intro="Dua sendok gula di segelas teh terasa manis, tetapi di satu ember hambar. Yang menentukan rasa bukan jumlah gulanya, melainkan perbandingannya.",
         points=["Rasio a : b membandingkan dua besaran. Rasio tetap sama bila kedua angkanya dikali atau dibagi bilangan yang sama: 6 : 9 = 2 : 3.",
                 "Pada perbandingan senilai, kedua besaran naik bersama dengan faktor yang sama (jumlah barang dan harganya).",
                 "Pada perbandingan berbalik nilai, hasil kalinya tetap: makin banyak pekerja, makin sedikit hari.",
                 "Skala = jarak di peta : jarak sebenarnya, dalam satuan yang sama.",
                 "Laju membandingkan dua besaran berbeda satuan, misalnya km per jam atau rupiah per kilogram."],
         example="Uang Rp60.000 dibagi dengan rasio 2 : 3. Jumlah bagian 5, tiap bagian Rp12.000, jadi masing-masing Rp24.000 dan Rp36.000.",
         real_life="Campuran semen dan pasir, dosis pupuk, resep, dan peta desa semuanya bekerja dengan rasio.",
         misconception="Menambah angka yang sama pada kedua sisi tidak menjaga rasio. 2 : 3 tidak sama dengan 3 : 4."))
t.mc(1, "Bentuk paling sederhana dari rasio 18 : 24 adalah …", ["3 : 4", "9 : 12", "6 : 8", "4 : 3"], "FPB 18 dan 24 adalah 6. Bagi keduanya dengan 6: 3 : 4.", "Bagi kedua angka dengan faktor bersama terbesarnya.")
t.tf(1, "Rasio 4 : 6 sama dengan rasio 10 : 15.", True, "Keduanya sederhana menjadi 2 : 3 (dibagi 2 dan dibagi 5).", "Sederhanakan masing-masing.")
t.tf(1, "Rasio 2 : 5 sama dengan rasio 4 : 7 karena keduanya ditambah 2.", False, "Rasio dijaga dengan perkalian, bukan penjumlahan. 2 : 5 = 4 : 10, bukan 4 : 7.", "Kedua sisi harus dikali bilangan yang sama.")
t.fill(1, "5 : 8 = 20 : ___", pilih(32, 23, 28, 40), "5 dikali 4 menjadi 20, maka 8 juga dikali 4 menjadi 32.", "5 menjadi 20 karena dikali berapa?", cek="8*20/5")
t.match(1, "Pasangkan rasio yang senilai.", [("2 : 3", "10 : 15"), ("3 : 5", "12 : 20"), ("4 : 1", "24 : 6"), ("5 : 2", "15 : 6")], "Kalikan kedua sisi: 2 : 3 ×5, 3 : 5 ×4, 4 : 1 ×6, 5 : 2 ×3.", "Sederhanakan rasio di kanan.")
t.classify(2, "Perbandingan senilai atau berbalik nilai?", {"Senilai": ["banyak buku dan harga total", "waktu mengisi dan banyak air dari keran tetap", "jarak dan bensin yang terpakai"], "Berbalik nilai": ["banyak pekerja dan lama pekerjaan", "kecepatan dan waktu tempuh jarak tetap", "banyak ternak dan lama pakan habis"]}, "Senilai: keduanya naik bersama. Berbalik nilai: yang satu naik, yang lain turun, dan hasil kalinya tetap.", "Kalau yang satu dilipatduakan, apa yang terjadi pada yang lain?")
t.angka(1, "Harga 3 kg beras Rp42.000. Berapa rupiah harga 5 kg?", 70000, "rupiah", "Harga per kg 42.000 : 3 = 14.000. Untuk 5 kg: 5 × 14.000 = 70.000 rupiah.", "Cari harga satu kilogram dahulu.", cek="42000/3*5")
S = "Resep jamu kunyit asam Mbah Lastri (4 gelas)\nBahan | Banyak\nKunyit | 100 g\nAsam jawa | 40 g\nGula aren | 60 g\nAir | 1 liter"
t.angka(1, "Berapa gram kunyit untuk 14 gelas?", 350, "g", "14 : 4 = 3,5 kali resep. 100 × 3,5 = 350 g.", "Berapa gram kunyit untuk satu gelas?", cek="100/4*14", stim=S)
t.mc(2, "Rasio paling sederhana kunyit : asam jawa : gula aren adalah …", ["5 : 2 : 3", "10 : 4 : 6", "5 : 3 : 2", "2 : 5 : 3"], "100 : 40 : 60 dibagi 20 menjadi 5 : 2 : 3.", "Cari FPB dari 100, 40, dan 60, dan jaga urutannya.", stim=S)
t.mc(3, "Mbah Lastri hanya punya 90 g asam jawa; bahan lain melimpah. Paling banyak berapa gelas jamu dengan rasa yang sama?", pilih(9, 10, 8, 14, f=lambda x: n(x) + " gelas"), "Tiap gelas butuh 40 : 4 = 10 g asam. 90 : 10 = 9 gelas.", "Bahan yang paling terbatas menentukan jumlah gelas.", cek="90/(40/4)", stim=S)
S = "Peta Desa Sukajati berskala 1 : 25.000.\nJarak di peta: balai desa–pasar 6 cm, pasar–waduk 9 cm."
t.angka(2, "Berapa kilometer jarak sebenarnya balai desa ke pasar?", 1.5, "km", "6 × 25.000 = 150.000 cm = 1.500 m = 1,5 km.", "1 km = 100.000 cm.", cek="6*25000/100000", stim=S)
t.mc(3, "Naya bersepeda dari balai desa ke waduk lewat pasar dengan kelajuan tetap 15 km/jam. Berapa menit perjalanannya?", pilih(15, 9, 25, 6, f=lambda x: n(x) + " menit"), "Jarak peta 15 cm → 375.000 cm = 3,75 km. Waktu = 3,75 : 15 = 0,25 jam = 15 menit.", "Jumlahkan jarak di peta, ubah ke km, lalu bagi dengan kelajuan.", cek="(6+9)*25000/100000/15*60", stim=S)
t.mc(3, "Bila peta yang sama dicetak ulang berskala 1 : 50.000, jarak balai desa–pasar di peta baru menjadi …", pilih(3, 12, 6, 1.5, f=lambda x: n(x) + " cm"), "Jarak sebenarnya tetap 150.000 cm. 150.000 : 50.000 = 3 cm. Penyebut skala lebih besar berarti gambar lebih kecil.", "Jarak sebenarnya tidak berubah. Berapa cm bila 1 cm mewakili 50.000 cm?", cek="6*25000/50000", stim=S)
S = "Memperbaiki saluran irigasi: 12 orang selesai dalam 10 hari. Semua orang dianggap bekerja sama cepat."
t.angka(2, "Bila yang datang 15 orang, berapa hari pekerjaan itu selesai?", 8, "hari", "Total kerja 12 × 10 = 120 orang-hari. 120 : 15 = 8 hari.", "Hasil kali banyak orang dan hari selalu tetap.", cek="12*10/15", stim=S)
t.mc(3, "Setelah 4 hari bekerja dengan 12 orang, 4 orang pulang kampung. Berapa hari lagi sisa pekerjaan selesai?", pilih(9, 6, 15, 8, f=lambda x: n(x) + " hari"), "Sisa kerja 120 − 48 = 72 orang-hari. Dengan 8 orang: 72 : 8 = 9 hari.", "Hitung sisa kerja dalam orang-hari, lalu bagi dengan jumlah orang yang tersisa.", cek="(120-12*4)/8", stim=S)
S = "Adukan semen : pasir : kerikil untuk lantai lumbung = 1 : 2 : 3 (ember)."
t.angka(2, "Untuk 90 ember adukan kering, berapa ember pasir yang diperlukan?", 30, "ember", "Jumlah bagian 1 + 2 + 3 = 6. Pasir 2/6 × 90 = 30 ember.", "Jumlahkan seluruh bagian lebih dulu.", cek="90*2/6", stim=S)
t.mc(2, "Tukang sudah memakai 8 ember semen. Berapa ember kerikil yang harus disiapkan?", pilih(24, 16, 11, 48, f=lambda x: n(x) + " ember"), "Rasio semen : kerikil = 1 : 3, jadi 8 × 3 = 24 ember.", "Lihat hanya rasio semen dan kerikil.", cek="8*3", stim=S)
t.tf(2, "Pada campuran 1 : 2 : 3, semen adalah 1/3 dari seluruh adukan.", False, "Jumlah bagiannya 6, sehingga semen 1/6 dari seluruh adukan.", "Bandingkan dengan jumlah semua bagian, bukan dengan salah satu bahan.", stim=S)
t.mc(2, "Motor Pak Wiryo menempuh 135 km dengan 3 liter bensin. Dengan 7 liter, jarak yang ditempuh sekitar …", pilih(315, 139, 945, 405, f=lambda x: n(x) + " km"), "Tiap liter 135 : 3 = 45 km. 7 × 45 = 315 km.", "Berapa km per liter?", cek="135/3*7")
t.urut(2, "Susun langkah membagi Rp120.000 dengan rasio 3 : 5.", ["Jumlahkan bagian: 3 + 5 = 8", "Nilai satu bagian: 120.000 : 8 = 15.000", "Kalikan: 3 × 15.000 dan 5 × 15.000", "Periksa: 45.000 + 75.000 = 120.000"], "Nilai satu bagian adalah kunci; setelah itu tinggal dikalikan dan diperiksa jumlahnya.", "Sebelum tahu nilai satu bagian, apa yang harus diketahui?")
t.sort(2, "Laju lima keran (liter per jam). Urutkan dari yang paling lambat.", [240, 90, 150, 60, 210], "Urutannya 60, 90, 150, 210, 240 liter per jam. Satuan sudah sama, jadi langsung bisa dibandingkan.", "Satuannya sudah sama, tinggal bandingkan angkanya.")
t.mc(3, "Harga 250 g kopi Rp30.000, sedangkan kemasan 400 g Rp46.000. Mana yang lebih hemat per 100 g?", ["400 g, selisih Rp500 per 100 g", "250 g, selisih Rp500 per 100 g", "400 g, selisih Rp16.000 per 100 g", "Keduanya sama per 100 g"], "250 g: 30.000 : 2,5 = 12.000 per 100 g. 400 g: 46.000 : 4 = 11.500 per 100 g. Selisih Rp500.", "Hitung harga 100 g dari tiap kemasan.")
for d, q, a, b, tot, siapa in [
    (2, "Raka dan Naya patungan modal lapak dengan rasio 3 : 4. Laba Rp210.000 dibagi sesuai modal. Berapa rupiah bagian Naya?", 4, 3, 210000, "Naya"),
    (2, "Air waduk dibagi untuk dusun atas dan dusun bawah dengan rasio 5 : 7. Dari 3.600 m³, berapa m³ untuk dusun atas?", 5, 7, 3600, "Dusun atas"),
    (3, "Kelereng Bima dan Raka berbanding 7 : 4. Selisihnya 18 butir. Berapa butir kelereng Bima?", 7, 4, None, "Bima")]:
    if tot:
        h = tot * a // (a + b)
        ex = f"Jumlah bagian {a + b}; satu bagian {n(tot // (a + b))}. {siapa} mendapat {a} × {n(tot // (a + b))} = {n(h)}."
        ck = f"{tot}*{a}/{a + b}"
        hh = "Berapa nilai satu bagian?"
    else:
        h, ex, ck, hh = 42, "Selisih bagian 7 − 4 = 3 bagian = 18, jadi satu bagian 6. Bima punya 7 × 6 = 42 butir.", "18/(7-4)*7", "Selisih rasionya mewakili 18 butir."
    t.angka(d, q, h, {"Naya": "rupiah", "Dusun atas": "m³", "Bima": "butir"}[siapa], ex, hh, cek=ck)
t.fill(2, "Bila 6 ekor kambing menghabiskan pakan dalam 10 hari, maka 4 ekor menghabiskan pakan yang sama dalam ___ hari.", pilih(15, 8, 12, 6.7), "Berbalik nilai: 6 × 10 = 60 kambing-hari; 60 : 4 = 15 hari.", "Kambing lebih sedikit, pakan lebih lama habis.", cek="6*10/4")
t.mc(1, "Skala 1 : 200 pada denah rumah berarti 1 cm di denah mewakili …", ["2 m", "20 m", "200 m", "20 cm"], "1 cm mewakili 200 cm, dan 200 cm = 2 m.", "Ubah 200 cm menjadi meter.")
t.mc(1, "Di kelas ada 12 siswa putra dan 16 siswa putri. Rasio putra terhadap seluruh siswa adalah …", ["3 : 7", "3 : 4", "4 : 7", "4 : 3"], "Seluruh siswa 28. Rasio 12 : 28 = 3 : 7. Rasio 3 : 4 adalah putra terhadap putri.", "Pembandingnya seluruh siswa, bukan siswa putri.")
t.mc(2, "Cat hijau muda dibuat dari kuning dan biru dengan rasio 5 : 2. Raka terlanjur menuang 6 kaleng biru. Berapa kaleng kuning yang diperlukan?", pilih(15, 9, 12, 2.4, f=lambda x: n(x) + " kaleng"), "Biru dikali 3 (dari 2 menjadi 6), maka kuning juga dikali 3: 5 × 3 = 15 kaleng.", "2 menjadi 6 karena dikali berapa?", cek="5*6/2")
t.angka(1, "Mesin perontok menghasilkan 180 kg gabah dalam 4 jam. Berapa kilogram gabah per jam?", 45, "kg", "Laju = 180 : 4 = 45 kg tiap jam.", "Laju per jam berarti hasil untuk satu jam saja.", cek="180/4")

# ---------------------------------------------------------------- aljabar
t = M.topik(
    "aljabar", 7, "Bentuk Aljabar",
    "Buku catatan Kakek Arsa memakai huruf untuk angka yang belum diketahui. Kini giliranmu membacanya.",
    ("Asal Kata Aljabar", "Kata aljabar berasal dari al-jabr pada judul buku Al-Khwarizmi, matematikawan abad ke-9."),
    "Aljabar: unsur, operasi, dan pemodelan dengan bentuk aljabar",
    dict(title="Huruf yang Menyimpan Angka",
         intro="Harga cabai berubah tiap hari. Daripada menghitung ulang dari awal, tulis saja 3c + 5.000. Besok tinggal ganti nilai c.",
         points=["Variabel adalah lambang untuk nilai yang belum diketahui atau bisa berubah; koefisien adalah bilangan pengalinya; konstanta tidak memuat variabel.",
                 "Hanya suku sejenis (variabel dan pangkat sama) yang boleh dijumlahkan: 3x + 5x = 8x, tetapi 3x + 5y tetap.",
                 "Sifat distributif: a(b + c) = ab + ac. Kalikan ke semua suku di dalam kurung.",
                 "Tanda minus di depan kurung mengubah tanda semua suku di dalamnya: −(x − 4) = −x + 4.",
                 "Memodelkan berarti menerjemahkan cerita menjadi bentuk aljabar, lalu mensubstitusi nilainya."],
         example="2(3x − 1) − (x − 5) = 6x − 2 − x + 5 = 5x + 3. Untuk x = 2 nilainya 13.",
         real_life="Rumus di lembar kerja, tarif ojek, dan paket data memakai bentuk aljabar seperti 'biaya tetap + tarif × jumlah'.",
         misconception="2x bukan berarti angka dua lalu angka x. Bila x = 5 maka 2x = 10, bukan 25."))
t.mc(1, "Pada bentuk 7x − 3y + 9, koefisien dari y adalah …", pilih(-3, 3, 7, 9), "Koefisien adalah bilangan pengali variabel beserta tandanya, yaitu −3.", "Jangan tinggalkan tanda di depan sukunya.")
t.mc(1, "Bentuk sederhana dari 5a + 3b − 2a + b adalah …", ["3a + 4b", "7ab", "3a + 3b", "7a + 4b"], "Kumpulkan suku sejenis: 5a − 2a = 3a dan 3b + b = 4b.", "Suku b tanpa angka berarti koefisiennya 1.")
t.tf(1, "4x + 3 dapat disederhanakan menjadi 7x.", False, "4x dan 3 bukan suku sejenis. Uji x = 2: 4x + 3 = 11, sedangkan 7x = 14.", "Uji dengan satu nilai x.")
t.tf(2, "Untuk semua nilai x, 3(x + 2) = 3x + 6.", True, "Itu sifat distributif: 3 dikalikan ke x dan ke 2.", "Hitung kedua sisi untuk beberapa nilai x.")
t.fill(1, "6(2x − 5) = 12x − ___", pilih(30, 5, 11, 7), "6 × 5 = 30, jadi 6(2x − 5) = 12x − 30.", "Angka di depan kurung mengali semua suku di dalam.", cek="6*5")
t.match(1, "Pasangkan kalimat dengan bentuk aljabarnya.", [("tiga kurangnya dari n", "n − 3"), ("tiga kali n", "3n"), ("sepertiga dari n", "n/3"), ("tiga dikurangi n", "3 − n")], "Perhatikan urutan: 'tiga kurangnya dari n' mulai dari n, sedangkan 'tiga dikurangi n' mulai dari 3.", "Coba baca dengan n = 10.")
t.classify(1, "Sejenis dengan 4x atau tidak?", {"Sejenis dengan 4x": ["−7x", "x/2", "0,3x"], "Tidak sejenis": ["4y", "4x²", "4"]}, "Suku sejenis memiliki variabel dan pangkat yang sama; koefisiennya boleh berbeda.", "Abaikan angkanya, lihat variabel dan pangkatnya.")
t.angka(1, "Berapa nilai 3p − 2q bila p = 4 dan q = −5?", 22, "", "3(4) − 2(−5) = 12 + 10 = 22.", "Beri tanda kurung saat mengganti q dengan bilangan negatif.", cek="3*4-2*-5")
t.angka(2, "Berapa nilai x² − 4x + 1 bila x = −3?", 22, "", "(−3)² − 4(−3) + 1 = 9 + 12 + 1 = 22.", "Kuadrat bilangan negatif itu positif.", cek="(-3)**2-4*-3+1")
t.mc(2, "Bentuk sederhana dari 4(x − 2) − (x + 3) adalah …", ["3x − 11", "3x − 5", "3x + 1", "5x − 11"], "4x − 8 − x − 3 = 3x − 11. Minus mengenai x dan juga 3.", "Tanda minus di depan kurung berlaku untuk semua suku di dalamnya.")
t.mc(2, "Keliling persegi panjang dengan panjang (2x + 5) cm dan lebar (x − 1) cm adalah …", ["(6x + 8) cm", "(3x + 4) cm", "(6x + 4) cm", "(6x + 12) cm"], "Keliling = 2(p + l) = 2(3x + 4) = 6x + 8.", "Jumlahkan panjang dan lebar, lalu gandakan.")
S = "Tarif ojek pangkalan Pasar Sukajati: biaya buka Rp5.000, ditambah Rp2.500 tiap kilometer."
t.mc(1, "Bentuk aljabar ongkos (rupiah) untuk perjalanan k kilometer adalah …", ["5.000 + 2.500k", "7.500k", "5.000k + 2.500", "2.500(k + 5.000)"], "Biaya buka dibayar sekali (konstanta), tarif per km dikali k.", "Mana yang dibayar sekali dan mana yang berulang?", stim=S)
t.angka(2, "Berapa rupiah ongkos untuk 8 km?", 25000, "rupiah", "5.000 + 2.500 × 8 = 5.000 + 20.000 = 25.000 rupiah.", "Ganti k dengan 8.", cek="5000+2500*8", stim=S)
t.mc(3, "Dua anak menempuh rute yang sama sejauh k km. Naik satu ojek bergantian tidak bisa, jadi mereka memakai dua ojek. Total ongkos keduanya adalah …", ["10.000 + 5.000k", "5.000 + 5.000k", "10.000 + 2.500k", "15.000k"], "2(5.000 + 2.500k) = 10.000 + 5.000k. Biaya buka juga dibayar dua kali.", "Gandakan seluruh ongkos satu ojek, termasuk biaya bukanya.", stim=S)
S = "Pola lantai batu di balai desa\nGambar ke- | Banyak batu\n1 | 5\n2 | 8\n3 | 11\n4 | 14"
t.mc(2, "Rumus banyak batu pada gambar ke-n adalah …", ["3n + 2", "n + 3", "5n", "2n + 3"], "Selalu bertambah 3, jadi memuat 3n. Untuk n = 1 harus 5, maka ditambah 2.", "Bertambah berapa setiap langkah? Itulah koefisien n.", stim=S)
t.angka(2, "Berapa batu pada gambar ke-20?", 62, "batu", "Rumusnya 3n + 2, jadi 3 × 20 + 2 = 62 batu.", "Temukan rumusnya dulu daripada menggambar semuanya.", cek="5+3*19", stim=S)
t.angka(3, "Tersedia 100 batu. Gambar ke berapa yang terbesar yang bisa dibuat (satu gambar saja)?", 32, "", "3n + 2 ≤ 100 → 3n ≤ 98 → n ≤ 32,67. Jadi gambar ke-32, yang memakai 98 batu.", "Selesaikan 3n + 2 ≤ 100 dan ingat n harus bulat.", cek="(100-2)//3", stim=S)
S = "Raka menyederhanakan 5x − 2(x − 3) begini:\nBaris 1: 5x − 2x − 6\nBaris 2: 3x − 6"
t.mc(3, "Di mana letak kesalahan Raka?", ["Baris 1: seharusnya −2 × (−3) = +6", "Baris 1: seharusnya 5x − 2 dihitung lebih dulu", "Baris 2: seharusnya 5x − 2x = 7x", "Tidak ada yang salah"], "−2 dikali −3 menghasilkan +6. Bentuk yang benar 5x − 2x + 6 = 3x + 6.", "Uji dengan x = 0: nilai soal aslinya berapa?", stim=S)
t.fill(2, "Bentuk sederhana yang benar dari soal Raka adalah 3x + ___", pilih(6, -6, 3, -3), "−2 × (−3) = +6, sehingga 5x − 2x + 6 = 3x + 6.", "Hati-hati dengan hasil kali dua bilangan negatif.", cek="-2*-3", stim=S)
t.angka(2, "Umur Naya x tahun. Umur kakaknya 4 tahun lebih tua, umur ibunya 3 kali umur Naya. Bila x = 13, berapa jumlah umur mereka bertiga?", 69, "tahun", "x + (x + 4) + 3x = 5x + 4. Untuk x = 13: 65 + 4 = 69.", "Tulis tiap umur dalam x, jumlahkan, lalu substitusi.", cek="13+(13+4)+3*13")
t.urut(2, "Susun langkah menyederhanakan 3(2x + 1) − 4x.", ["3(2x + 1) − 4x", "6x + 3 − 4x", "6x − 4x + 3", "2x + 3"], "Buka kurung dengan sifat distributif, kumpulkan suku sejenis, lalu gabungkan.", "Kurung dibuka sebelum suku sejenis dikumpulkan.")
t.sort(2, "Untuk x = −2, nilai 3x, x², 5 − x, dan x − 1 berturut-turut −6, 4, 7, dan −3. Urutkan dari yang terkecil.", [-6, 4, 7, -3], "Urutannya −6 (3x), −3 (x − 1), 4 (x²), 7 (5 − x).", "Bilangan negatif berada di kiri nol.")
t.mc(2, "Harga 2 buku dan 3 pensil dinyatakan 2b + 3p. Arti 3p adalah …", ["harga tiga pensil", "banyak pensil", "tiga orang membeli pensil", "harga satu pensil ditambah 3"], "p adalah harga satu pensil, jadi 3p harga tiga pensil.", "p mewakili harga satu pensil, bukan bendanya.")
t.mc(3, "Bilangan genap berurutan dinyatakan 2n, 2n + 2, 2n + 4. Jumlah ketiganya selalu habis dibagi …", pilih(6, 4, 5, 8), "Jumlahnya 6n + 6 = 6(n + 1), jadi selalu kelipatan 6. Contoh 2 + 4 + 6 = 12 tidak habis dibagi 8.", "Jumlahkan lalu keluarkan faktor bersamanya.")
t.mc(3, "Sebuah kolam persegi bersisi s m dikelilingi jalan selebar 1 m. Sisi luar jalan membentuk persegi dengan panjang sisi …", ["s + 2", "s + 1", "2s", "s + 4"], "Jalan menambah 1 m di kiri dan 1 m di kanan, sehingga sisinya s + 2.", "Gambar sketsanya. Di berapa sisi jalan menambah lebar?")
t.angka(3, "Bila 2a + b = 11, berapa nilai 6a + 3b − 4?", 29, "", "6a + 3b = 3(2a + b) = 33, lalu 33 − 4 = 29.", "Tidak perlu tahu a dan b. Bandingkan 6a + 3b dengan 2a + b.", cek="3*11-4")
t.mc(1, "Bila x = 6, nilai 2x + 1 adalah …", pilih(13, 27, 9, 14), "2x berarti 2 × x, jadi 2 × 6 + 1 = 13.", "Tidak ada tanda di antara 2 dan x berarti dikali.", cek="2*6+1")
t.tf(3, "Bentuk (x + 3)² selalu sama dengan x² + 9.", False, "Uji x = 1: (1 + 3)² = 16, sedangkan 1 + 9 = 10. Bentuk lengkapnya x² + 6x + 9.", "Uji dengan x = 1.")
t.mc(2, "Sebuah kotak berisi m telur. Dari 5 kotak, 7 telur pecah. Telur yang masih utuh adalah …", ["5m − 7", "5(m − 7)", "7 − 5m", "5m + 7"], "Jumlah telur 5m, lalu dikurangi 7 yang pecah. Bentuk 5(m − 7) berarti 7 pecah di tiap kotak.", "Berapa telur seluruhnya sebelum ada yang pecah?")
t.mc(2, "Untuk memeriksa catatan Raka, hitung kedua ruas dengan x = 5. Berapa selisih nilai kedua ruas itu?", pilih(1, 0, 5, 24), "3x + 2x = 5x = 25, sedangkan 5x + 1 = 26. Selisihnya selalu 1, berapa pun x.", "Sederhanakan 3x + 2x dulu, baru bandingkan.", stim="Catatan Raka: 'Menurutku 3x + 2x = 5x + 1.'", cek="(5*5+1)-(3*5+2*5)")
t.angka(1, "Harga satu ikat bayam b rupiah. Bila b = 3.500, berapa rupiah nilai 4b?", 14000, "rupiah", "4b berarti 4 × b = 4 × 3.500 = 14.000 rupiah.", "Angka di depan huruf berarti perkalian.", cek="4*3500")
S = "Iuran wisata kelas: tiap siswa membayar i rupiah. Dari 30 siswa, 4 siswa dibebaskan, dan sekolah menyumbang Rp200.000."
t.mc(2, "Uang yang terkumpul seluruhnya adalah …", ["26i + 200.000", "30i + 200.000", "26i − 200.000", "30i − 4 + 200.000"], "Yang membayar 30 − 4 = 26 siswa, sehingga iurannya 26i, lalu ditambah sumbangan.", "Berapa siswa yang benar-benar membayar?", stim=S)

# ---------------------------------------------------------------- kesebangunan
t = M.topik(
    "kesebangunan", 7, "Sudut dan Kesebangunan",
    "Berapa tinggi pohon randu di tengah sawah? Kamu tidak perlu memanjat, cukup bayangannya.",
    ("Mengukur Tanpa Memanjat", "Pada saat yang sama, tinggi benda dan panjang bayangannya memiliki rasio yang tetap."),
    "Geometri: hubungan antarsudut dan kesebangunan untuk menyelesaikan masalah",
    dict(title="Bentuk Sama, Ukuran Berbeda",
         intro="Foto kecil dan poster dari gambar yang sama terlihat serupa. Matematika menyebutnya sebangun, dan sifat ini bisa dipakai mengukur pohon.",
         points=["Sudut berpelurus berjumlah 180°, sudut berpenyiku 90°, dan sudut bertolak belakang sama besar.",
                 "Bila dua garis sejajar dipotong garis lain, sudut sehadap sama besar, sudut dalam berseberangan sama besar, dan sudut dalam sepihak berjumlah 180°.",
                 "Dua bangun sebangun bila sudut yang bersesuaian sama besar dan sisi yang bersesuaian punya rasio yang sama.",
                 "Dua segitiga sudah pasti sebangun bila dua pasang sudutnya sama besar.",
                 "Bila sisi diperbesar k kali, keliling juga k kali, tetapi luas menjadi k² kali."],
         example="Tongkat 1,5 m berbayang 2 m. Pohon berbayang 12 m. Tinggi pohon = 12 × 1,5 : 2 = 9 m.",
         real_life="Maket rumah, denah, layar HP yang diperbesar, dan pengukuran menara memakai kesebangunan.",
         misconception="Semua persegi panjang dianggap sebangun karena semua sudutnya 90°. Padahal rasio sisinya juga harus sama."))
t.mc(1, "Dua sudut saling berpelurus. Salah satunya 65°. Besar sudut lainnya adalah …", pilih(115, 25, 65, 295, f=lambda x: n(x) + "°"), "Sudut berpelurus berjumlah 180°, jadi 180° − 65° = 115°.", "Dua sudut itu bersama-sama membentuk garis lurus.", cek="180-65")
t.tf(1, "Sudut yang bertolak belakang sama besar.", True, "Keduanya sama-sama pelurus dari sudut yang sama, sehingga besarnya sama.", "Lihat dua garis yang berpotongan seperti huruf X.")
t.tf(2, "Semua persegi panjang pasti sebangun karena sudut-sudutnya 90°.", False, "Rasio sisinya juga harus sama. Persegi panjang 2 × 3 dan 2 × 10 tidak sebangun.", "Bandingkan kertas buku tulis dengan penggaris panjang.")
t.angka(1, "Dua sudut sebuah segitiga 48° dan 77°. Berapa derajat sudut ketiganya?", 55, "°", "Jumlah sudut segitiga 180°: 180 − 48 − 77 = 55°.", "Jumlah ketiga sudut segitiga selalu tetap.", cek="180-48-77")
t.match(2, "Garis sejajar dipotong garis lain. Pasangkan jenis sudut dengan sifatnya.", [("sehadap", "sama besar, posisinya sama di tiap perpotongan"), ("dalam berseberangan", "sama besar, di antara garis sejajar, beda sisi"), ("dalam sepihak", "berjumlah 180°, di antara garis sejajar, satu sisi"), ("bertolak belakang", "sama besar, pada satu titik potong")], "Sudut dalam sepihak adalah satu-satunya di daftar ini yang tidak selalu sama besar; jumlahnya 180°.", "Gambar huruf F, Z, dan U pada garis sejajar.")
t.classify(2, "Pasti sebangun atau belum tentu?", {"Pasti sebangun": ["dua persegi", "dua segitiga sama sisi", "dua lingkaran"], "Belum tentu sebangun": ["dua persegi panjang", "dua segitiga siku-siku", "dua belah ketupat"]}, "Bangun yang bentuknya hanya ditentukan satu ukuran pasti sebangun. Yang lain bisa berbeda rasio sisi atau sudutnya.", "Bisakah kamu menggambar dua contoh yang bentuknya tampak berbeda?")
t.fill(1, "Dua segitiga sebangun memiliki rasio sisi 2 : 3. Bila sisi segitiga kecil 8 cm, sisi yang bersesuaian pada segitiga besar ___ cm.", pilih(12, 9, 16, 24), "8 : 2 = 4, lalu 4 × 3 = 12 cm.", "Berapa nilai satu bagian rasio?", cek="8*3/2")
S = "Pukul 09.00, tongkat setinggi 1,2 m berdiri tegak dan bayangannya 1,6 m. Pada saat yang sama bayangan pohon randu 20 m dan bayangan tiang bendera 8 m."
t.angka(2, "Berapa meter tinggi pohon randu?", 15, "m", "Rasio tinggi : bayangan = 1,2 : 1,6 = 3 : 4. Tinggi pohon 20 × 3/4 = 15 m.", "Rasio tinggi terhadap bayangan sama untuk semua benda tegak saat itu.", cek="20*1.2/1.6", stim=S)
t.angka(2, "Berapa meter tinggi tiang bendera?", 6, "m", "Rasio tinggi : bayangan tetap 3 : 4, jadi 8 × 3/4 = 6 m.", "Pakai rasio tongkat dan bayangannya.", cek="8*1.2/1.6", stim=S)
t.mc(3, "Menjelang tengah hari, bayangan tongkat memendek menjadi 0,4 m. Berapa panjang bayangan tiang bendera saat itu?", pilih(2, 6.8, 3, 1.5, f=lambda x: n(x) + " m"), "Tiang 6 m. Rasio bayangan : tinggi = 0,4 : 1,2 = 1 : 3, jadi bayangannya 6 : 3 = 2 m.", "Tinggi tiang tetap; rasio bayangannya yang berubah.", cek="8*1.2/1.6*0.4/1.2", stim=S)
S = "Foto Naya berukuran 4 cm × 6 cm. Tukang cetak menawarkan poster:\nPoster | Ukuran (cm)\nP | 20 × 30\nQ | 30 × 40\nR | 24 × 30\nS | 40 × 50"
t.mc(2, "Poster mana yang memuat foto itu tanpa dipotong dan tanpa sisa tepi?", ["P", "Q", "R", "S"], "Rasio foto 4 : 6 = 2 : 3. Hanya 20 : 30 = 2 : 3. Yang lain 3 : 4, 4 : 5, dan 4 : 5.", "Sederhanakan rasio tiap ukuran.", stim=S)
t.angka(3, "Berapa kali luas poster P dibandingkan luas foto?", 25, "kali", "Sisi diperbesar 5 kali, jadi luasnya 5² = 25 kali: 600 : 24 = 25.", "Hitung luas keduanya, jangan berhenti di perbesaran sisi.", cek="20*30/(4*6)", stim=S)
S = "Dua ruas jalan desa sejajar dipotong sebuah jalan pintas lurus. Pada perpotongan pertama, salah satu sudutnya 70°."
t.mc(2, "Besar sudut dalam sepihak dengan sudut 70° itu pada perpotongan kedua adalah …", pilih(110, 70, 20, 90, f=lambda x: n(x) + "°"), "Sudut dalam sepihak berjumlah 180°, jadi 180° − 70° = 110°.", "Dua sudut di satu sisi di antara garis sejajar membentuk pola huruf U.", cek="180-70", stim=S)
t.tf(2, "Di kedua perpotongan itu hanya ada dua ukuran sudut, yaitu 70° dan 110°.", True, "Pelurus 70° adalah 110°, lalu sifat bertolak belakang dan sehadap menyalin kedua ukuran itu ke semua posisi.", "Cari pelurusnya, lalu pakai sudut bertolak belakang dan sehadap.", stim=S)
S = "Di segitiga ABC, titik D pada AB dan E pada AC, dengan DE sejajar BC. AD = 6 cm, DB = 3 cm, DE = 8 cm."
t.angka(3, "Berapa sentimeter panjang BC?", 12, "cm", "Segitiga ADE sebangun dengan ABC. AB = 6 + 3 = 9, maka BC = 8 × 9/6 = 12 cm.", "Sisi yang bersesuaian dengan AD adalah AB, bukan DB.", cek="8*(6+3)/6", stim=S)
t.mc(3, "Seorang siswa menjawab BC = 4 cm dengan menghitung 8 × 3/6. Apa kekeliruannya?", ["Ia memakai DB, padahal harus AB", "Ia lupa mengalikan dengan 2", "Ia menganggap DE sejajar BC", "Ia menukar AD dengan DE"], "Sisi segitiga besar yang bersesuaian dengan AD adalah AB = 9 cm. DB hanya potongan sisi.", "Gambar kedua segitiga secara terpisah lalu beri ukuran.", stim=S)
t.tf(3, "Luas segitiga ADE adalah 2/3 dari luas segitiga ABC.", False, "Rasio sisinya 6 : 9 = 2 : 3, sehingga rasio luasnya 4 : 9, bukan 2 : 3.", "Luas berubah dengan kuadrat rasio sisi.", stim=S)
t.mc(2, "Manakah syarat yang cukup untuk menyimpulkan dua segitiga sebangun?", ["dua pasang sudut sama besar", "satu pasang sudut sama besar", "kelilingnya sama panjang", "satu pasang sisi sama panjang"], "Bila dua pasang sudut sama, sudut ketiga otomatis sama karena jumlahnya 180°, sehingga bentuknya sama.", "Ingat jumlah sudut segitiga selalu tetap.")
t.angka(2, "Maket rumah berskala 1 : 50. Pintu pada maket tingginya 4 cm. Berapa meter tinggi pintu sebenarnya?", 2, "m", "Tiap 1 cm mewakili 50 cm: 4 × 50 = 200 cm = 2 m.", "Kalikan dengan skala, lalu ubah satuannya ke meter.", cek="4*50/100")
t.urut(2, "Susun langkah mengukur tinggi pohon dengan bayangan.", ["Tancapkan tongkat tegak dan ukur tingginya", "Ukur bayangan tongkat dan bayangan pohon pada saat yang sama", "Tulis rasio tinggi : bayangan tongkat", "Kalikan rasio itu dengan panjang bayangan pohon"], "Bayangan harus diukur pada saat yang sama karena panjangnya berubah mengikuti posisi Matahari.", "Rasio hanya bisa dihitung setelah semua ukuran didapat.")
t.sort(1, "Urutkan besar sudut (derajat) dari yang terkecil.", [135, 60, 180, 35, 90], "35° dan 60° lancip, 90° siku-siku, 135° tumpul, 180° lurus.", "Mulai dari sudut yang paling lancip.")
t.mc(1, "Sudut penyiku dari 38° adalah …", pilih(52, 142, 62, 38, f=lambda x: n(x) + "°"), "Sudut berpenyiku berjumlah 90°: 90° − 38° = 52°.", "Berpenyiku berhubungan dengan sudut siku-siku.", cek="90-38")
t.mc(3, "Sisi persegi diperbesar menjadi 3 kali semula. Luasnya menjadi …", pilih(9, 3, 6, 27, f=lambda x: n(x) + " kali semula"), "Luas = sisi × sisi. Keduanya 3 kali, sehingga luasnya 3 × 3 = 9 kali.", "Gambar persegi 1 × 1 dan persegi 3 × 3.", cek="3**2")
for d, a, b, c, k in [(1, 6, 9, 10, "lebar bingkai"), (2, 5, 8, 15, "tinggi layar"), (2, 12, 16, 9, "panjang papan nama")]:
    h = F(b * c, a)
    t.angka(d, f"Dua persegi panjang sebangun. Yang pertama berukuran {a} cm × {b} cm. Pada persegi panjang kedua, sisi yang bersesuaian dengan {a} cm panjangnya {c} cm. Berapa sentimeter sisi lainnya ({k})?", int(h), "cm", f"Faktor skala {c}/{a}. Sisi lainnya {b} × {c}/{a} = {n(h)} cm.", "Cari faktor pembesaran atau pengecilannya dari sisi yang bersesuaian.", cek=f"{b}*{c}/{a}")
t.mc(1, "Dua bangun disebut sebangun bila …", ["sudut bersesuaian sama dan rasio sisi bersesuaian sama", "luas dan kelilingnya sama besar walaupun bentuknya berbeda", "semua sisinya sama panjang", "sama-sama memiliki sudut siku-siku"], "Sebangun berarti bentuknya sama walaupun ukurannya boleh berbeda.", "Bayangkan foto yang diperbesar.")
t.angka(3, "Orang setinggi 1,6 m berdiri 3 m dari tiang lampu, dan bayangannya 2 m. Berapa meter tinggi tiang lampu itu?", 4, "m", "Segitiga kecil: 1,6 dengan alas 2. Segitiga besar beralas 3 + 2 = 5. Tinggi = 1,6 × 5/2 = 4 m.", "Alas segitiga besar adalah jarak ke tiang ditambah panjang bayangan.", cek="1.6*(3+2)/2")
t.mc(2, "Sudut-sudut sebuah segitiga berbanding 2 : 3 : 4. Sudut terbesarnya adalah …", pilih(80, 40, 60, 90, f=lambda x: n(x) + "°"), "Jumlah bagian 9, sehingga satu bagian 180° : 9 = 20°. Terbesar 4 × 20° = 80°.", "Bagi 180° sesuai rasionya.", cek="180/9*4")
t.fill(2, "Bila dua garis sejajar dipotong garis lain, sudut sehadap dengan sudut 124° besarnya ___.", pilih(124, 56, 34, 62, f=lambda x: n(x) + "°"), "Sudut sehadap pada garis sejajar selalu sama besar, jadi juga 124°.", "Sehadap berarti menempati posisi yang sama di perpotongan lain.")
t.mc(2, "Foto dengan rasio lebar : tinggi = 3 : 4 dicetak sebangun menjadi poster selebar 45 cm. Tinggi posternya …", pilih(60, 46, 34, 48, f=lambda x: n(x) + " cm"), "45 : 3 = 15, lalu 15 × 4 = 60 cm.", "Berapa sentimeter satu bagian rasio?", cek="45/3*4")

# ---------------------------------------------------------------- data dan diagram
t = M.topik(
    "data_diagram", 7, "Data dan Diagram",
    "Pasar sepi, kata orang. Benarkah? Catatan pengunjung akan menjawab lebih jujur daripada dugaan.",
    ("Hati-hati Sumbu Terpotong", "Diagram batang yang sumbunya tidak mulai dari nol membuat selisih kecil tampak raksasa."),
    "Analisis data: mengumpulkan, menyajikan, dan membaca data dalam diagram",
    dict(title="Membuat Data Bercerita",
         intro="Bu Marni yakin pembeli sepi karena hujan. Raka menebak karena libur sekolah. Data tujuh hari bisa menunjukkan siapa yang lebih dekat dengan kenyataan.",
         points=["Investigasi data: ajukan pertanyaan, kumpulkan data, sajikan, analisis, lalu simpulkan.",
                 "Data kategorik berupa kelompok (warna, pekerjaan); data numerik berupa bilangan hasil hitung atau ukur.",
                 "Diagram batang cocok untuk membandingkan kategori, diagram garis untuk perubahan terhadap waktu, dan diagram lingkaran untuk bagian dari keseluruhan.",
                 "Pada diagram lingkaran, sudut = bagian/jumlah × 360°.",
                 "Selalu periksa judul, satuan, dan titik awal sumbu sebelum menyimpulkan."],
         example="Dari 40 siswa, 10 naik sepeda. Sudutnya pada diagram lingkaran 10/40 × 360° = 90°.",
         real_life="Laporan cuaca, hasil survei, dan grafik penjualan memakai diagram agar pola cepat terlihat.",
         misconception="Mengira semua data cocok digambar sebagai diagram lingkaran. Suhu harian misalnya bukan bagian dari satu keseluruhan."))
t.mc(1, "Diagram yang paling cocok untuk menunjukkan perubahan suhu selama sehari adalah …", ["diagram garis", "diagram lingkaran", "tabel turus", "daftar nama"], "Diagram garis memperlihatkan naik-turun nilai dari waktu ke waktu.", "Yang ingin dilihat adalah naik-turunnya terhadap waktu.")
t.tf(1, "Diagram lingkaran cocok untuk menunjukkan bagian dari keseluruhan.", True, "Seluruh lingkaran mewakili 100%, dan tiap juring mewakili bagiannya.", "Apa arti satu lingkaran penuh?")
t.tf(1, "Data warna sepeda siswa termasuk data numerik.", False, "Warna adalah kategori, bukan bilangan hasil hitung atau ukur, jadi termasuk data kategorik.", "Apakah masuk akal menghitung rata-rata warna?")
t.classify(1, "Data numerik atau kategorik?", {"Numerik": ["tinggi badan", "banyak saudara kandung", "berat panen"], "Kategorik": ["jenis pekerjaan orang tua", "golongan darah", "desa asal"]}, "Data numerik bisa dijumlahkan dan dirata-rata; data kategorik hanya bisa dikelompokkan dan dihitung banyaknya.", "Bisakah nilainya dijumlahkan dengan makna yang jelas?")
t.match(2, "Pasangkan tujuan dengan penyajian yang cocok.", [("membandingkan panen lima dusun", "diagram batang"), ("melihat harga cabai selama 12 bulan", "diagram garis"), ("melihat pembagian uang saku", "diagram lingkaran"), ("mencari nilai tepat tiap siswa", "tabel")], "Batang membandingkan kategori, garis menunjukkan tren waktu, lingkaran menunjukkan proporsi, tabel menyimpan nilai tepat.", "Kata kunci: membandingkan, selama, pembagian, tepat.")
S = "Pengunjung Pasar Sukajati selama sepekan\nHari | Orang\nSenin | 120\nSelasa | 90\nRabu | 150\nKamis | 105\nJumat | 135\nSabtu | 210\nMinggu | 240"
t.angka(1, "Berapa selisih pengunjung hari teramai dan hari tersepi?", 150, "orang", "Teramai Minggu 240, tersepi Selasa 90. Selisihnya 240 − 90 = 150 orang.", "Cari nilai terbesar dan terkecil di tabel.", cek="240-90", stim=S)
t.mc(2, "Persentase pengunjung hari Sabtu dan Minggu dari seluruh pekan kira-kira …", ["43%", "29%", "57%", "45 orang"], "Total 1.050; Sabtu + Minggu = 450. 450 : 1.050 ≈ 0,4286 atau sekitar 43%.", "Jumlahkan dulu pengunjung seluruh pekan.", stim=S)
t.mc(3, "Bu Marni hanya bisa berjualan tiga hari sepekan. Berdasarkan data, hari apa yang sebaiknya ia pilih agar bertemu pengunjung terbanyak?", ["Rabu, Sabtu, Minggu", "Jumat, Sabtu, Minggu", "Senin, Rabu, Sabtu", "Kamis, Jumat, Minggu"], "Tiga hari dengan pengunjung terbanyak adalah Minggu 240, Sabtu 210, dan Rabu 150.", "Urutkan jumlah pengunjungnya dari yang terbanyak.", stim=S)
t.tf(3, "Data satu pekan ini cukup untuk memastikan hari Selasa selalu paling sepi sepanjang tahun.", False, "Satu pekan hanya satu contoh. Hujan, tanggal muda, atau hari besar bisa mengubah pola, jadi perlu data beberapa pekan.", "Apakah satu pekan mewakili semua pekan?", stim=S)
S = "Cara 40 siswa kelas 7 berangkat sekolah\nCara | Banyak siswa\nJalan kaki | 14\nSepeda | 10\nDiantar motor | 12\nAngkutan desa | 4"
t.angka(2, "Pada diagram lingkaran, berapa derajat juring untuk yang bersepeda?", 90, "°", "10/40 × 360° = 90°, seperempat lingkaran.", "Bagian × 360°.", cek="10/40*360", stim=S)
t.mc(2, "Berapa persen siswa yang jalan kaki?", pilih(35, 14, 26, 40, f=lambda x: n(x) + "%"), "14 dari 40 siswa: 14/40 = 0,35 = 35%.", "Bandingkan dengan jumlah semua siswa.", cek="14/40*100", stim=S)
t.angka(3, "Dalam setahun, separuh siswa yang diantar motor beralih ke sepeda. Berapa persen siswa yang bersepeda sekarang?", 40, "%", "Separuh dari 12 adalah 6, jadi pesepeda 10 + 6 = 16. 16/40 = 40%.", "Hitung jumlah pesepeda baru, lalu bandingkan dengan 40 siswa.", cek="(10+12/2)/40*100", stim=S)
S = "Dua grafik penjualan minuman yang sama (dalam botol): tahun lalu 480, tahun ini 500.\nGrafik 1: sumbu tegak mulai dari 0.\nGrafik 2: sumbu tegak mulai dari 470."
t.mc(3, "Mengapa kenaikan pada Grafik 2 tampak jauh lebih besar?", ["Sumbu tegaknya tidak dimulai dari nol", "Data penjualan pada Grafik 2 lebih banyak", "Grafik 2 memakai satuan yang berbeda", "Grafik 1 salah mencatat penjualan"], "Pada Grafik 2 batangnya setinggi 10 dan 30 di atas garis awal, sehingga tampak tiga kali lipat, padahal kenaikannya hanya sekitar 4%.", "Hitung tinggi batang yang terlihat di atas garis awal.", stim=S)
t.angka(3, "Berapa kali tinggi batang tahun ini dibanding tahun lalu yang TERLIHAT pada Grafik 2?", 3, "kali", "Tinggi yang terlihat: 500 − 470 = 30 dan 480 − 470 = 10. 30 : 10 = 3 kali.", "Yang terlihat hanya bagian di atas 470.", cek="(500-470)/(480-470)", stim=S)
t.urut(1, "Susun langkah investigasi data.", ["Merumuskan pertanyaan", "Mengumpulkan data", "Menyajikan data dalam tabel atau diagram", "Menganalisis pola", "Menarik kesimpulan"], "Pertanyaan menentukan data apa yang dikumpulkan; kesimpulan baru dibuat setelah pola dianalisis.", "Tanpa apa kita tidak tahu data mana yang perlu dikumpulkan?")
t.sort(1, "Panen lima petak (kg). Urutkan dari yang paling sedikit untuk membuat diagram batang terurut.", [340, 275, 410, 298, 360], "Urutannya 275, 298, 340, 360, 410.", "Bandingkan angka ratusannya dulu.")
t.fill(1, "Pada data ukuran sepatu 36, 37, 36, 38, 36, angka 3 untuk ukuran 36 disebut ___ ukuran itu.", ["frekuensi", "satuan", "kategori", "sumbu"], "Ukuran 36 muncul 3 kali. Banyaknya kemunculan suatu data disebut frekuensi.", "Istilah untuk banyaknya kemunculan suatu data.")
t.mc(1, "Pertanyaan mana yang jawabannya memerlukan pengumpulan data?", ["Berapa rata-rata jam tidur siswa kelas 7 di sekolahmu?", "Berapa jumlah hari dalam satu pekan?", "Berapa hasil 24 dikali 15?", "Berapa derajat besar sudut dalam satu putaran penuh?"], "Jam tidur berbeda antarsiswa, jadi harus dikumpulkan. Yang lain punya jawaban tetap.", "Jawaban mana yang berbeda-beda antarorang?")
t.mc(2, "Untuk mengetahui makanan kesukaan siswa satu sekolah (600 siswa), cara mana yang paling mewakili?", ["Bertanya kepada 60 siswa yang diundi dari semua kelas", "Bertanya kepada 60 siswa yang sedang antre bakso", "Bertanya kepada semua anggota tim voli", "Bertanya kepada 5 sahabat terdekat"], "Undian dari semua kelas memberi kesempatan yang sama. Antrean bakso jelas condong ke penyuka bakso.", "Siapa yang berpeluang tidak terwakili pada tiap cara?")
S = "Uang saku Raka Rp100.000 per pekan digambar pada diagram lingkaran:\nBagian | Sudut\nJajan | 144°\nTabungan | 90°\nTransportasi | 72°\nKuota internet | 54°"
t.angka(2, "Berapa rupiah tabungan Raka tiap pekan?", 25000, "rupiah", "90/360 × 100.000 = 25.000 rupiah.", "90° itu berapa bagian dari satu putaran?", cek="90/360*100000", stim=S)
t.mc(2, "Berapa persen uang saku yang dipakai untuk jajan?", pilih(40, 14.4, 44, 36, f=lambda x: n(x) + "%"), "Satu putaran 360° mewakili seluruh uang: 144/360 = 0,4 = 40%.", "Bandingkan sudutnya dengan 360°.", cek="144/360*100", stim=S)
t.angka(3, "Raka ingin menabung Rp35.000 dan mengambil tambahannya dari uang jajan. Berapa derajat juring jajan yang baru?", 108, "°", "Jajan semula 40.000, berkurang 10.000 menjadi 30.000. Sudutnya 30.000/100.000 × 360 = 108°.", "Hitung uang jajan yang tersisa dalam rupiah dulu.", cek="(40000-(35000-25000))/100000*360", stim=S)
for d, k, jml, tot in [(1, "ayam", 9, 36), (2, "kambing", 15, 50), (2, "ikan lele", 21, 60)]:
    h = F(jml * 360, tot)
    t.angka(d, f"Dari {tot} keluarga peternak, {jml} memelihara {k} saja. Berapa derajat juringnya pada diagram lingkaran?", int(h), "°", f"Juring sebanding dengan bagiannya: {jml}/{tot} × 360° = {n(h)}°.", "Cari dulu bagiannya terhadap semua keluarga, lalu kalikan satu putaran penuh.", cek=f"{jml}/{tot}*360")
t.mc(2, "Diagram batang menunjukkan panen 2023: 6 ton, 2024: 4 ton, 2025: 7 ton. Kesimpulan yang tepat adalah …", ["Panen turun pada 2024 lalu naik pada 2025", "Panen terus naik setiap tahun", "Panen 2026 pasti lebih dari 7 ton", "Panen 2024 gagal karena hama"], "Data hanya menunjukkan naik-turunnya. Penyebab dan ramalan memerlukan data lain.", "Pilih yang benar-benar tampak di data, bukan dugaan.")
S = "Hujan bulanan di Sukajati (mm)\nBulan | Curah hujan\nMei | 140\nJuni | 80\nJuli | 35\nAgustus | 20\nSeptember | 45"
t.mc(2, "Penurunan curah hujan terbesar antarbulan berurutan terjadi dari …", ["Mei ke Juni", "Juni ke Juli", "Juli ke Agustus", "Agustus ke September"], "Mei–Juni turun 60 mm, Juni–Juli turun 45 mm, Juli–Agustus turun 15 mm, dan sesudahnya naik.", "Hitung selisih tiap dua bulan berurutan.", stim=S)
t.tf(2, "Diagram garis cocok untuk data ini karena bulan berurutan menurut waktu.", True, "Diagram garis menonjolkan arah perubahan dari waktu ke waktu, tepat untuk data bulanan.", "Apa yang ada pada sumbu mendatarnya?", stim=S)
t.angka(1, "Berapa milimeter total curah hujan Juli sampai September?", 100, "mm", "35 + 20 + 45 = 100 mm untuk tiga bulan itu.", "Jumlahkan tiga baris terakhir.", cek="35+20+45", stim=S)
t.mc(1, "Bagian diagram batang yang memberi tahu arti dan satuan tinggi batang adalah …", ["label sumbu tegak", "warna batang", "lebar batang", "jarak antarbatang"], "Label sumbu tegak menyebut besaran dan satuannya, misalnya 'panen (kg)'. Tanpa itu tinggi batang tak bermakna.", "Di mana kamu mencari satuan pada diagram batang?")


# =========================================================== KELAS 8 ===========================================
# ---------------------------------------------------------------- bilangan berpangkat
t = M.topik(
    "bilangan_berpangkat", 8, "Bilangan Berpangkat dan Bentuk Akar",
    "Jarak bintang yang dipakai nelayan Teluk Biru terlalu panjang untuk ditulis biasa. Pangkat meringkasnya.",
    ("Bentuk Baku", "Satu tahun cahaya kira-kira 9,46 × 10¹² km. Tanpa pangkat kamu harus menulis belasan angka."),
    "Bilangan: pangkat bulat, bentuk akar, dan notasi ilmiah",
    dict(title="Angka Raksasa dan Angka Renik",
         intro="Plankton di Teluk Biru lebih kecil dari sebutir debu, sedangkan bintang penunjuk arah nelayan jaraknya triliunan kilometer. Satu cara tulis bisa menampung keduanya.",
         points=["aⁿ berarti a dikalikan sebanyak n kali. Contoh 2⁵ = 32.",
                 "Basis sama: saat dikali pangkat dijumlah (aᵐ × aⁿ = aᵐ⁺ⁿ), saat dibagi pangkat dikurang, dan (aᵐ)ⁿ = aᵐⁿ.",
                 "Untuk a ≠ 0 berlaku a⁰ = 1 dan a⁻ⁿ = 1/aⁿ.",
                 "Bentuk akar disederhanakan dengan mencari faktor kuadrat: √50 = √(25 × 2) = 5√2.",
                 "Bentuk baku ditulis a × 10ⁿ dengan 1 ≤ a < 10 dan n bilangan bulat."],
         example="0,00045 = 4,5 × 10⁻⁴ karena koma digeser 4 tempat ke kanan. Sebaliknya 3,2 × 10³ = 3.200.",
         real_life="Ukuran virus, kapasitas penyimpanan, jarak planet, dan pertumbuhan bakteri ditulis dengan pangkat.",
         misconception="2⁻³ bukan bilangan negatif. Nilainya 1/2³ = 1/8, tetap positif."))
t.mc(1, "Nilai dari 3⁴ adalah …", pilih(81, 12, 64, 27), "3⁴ = 3 × 3 × 3 × 3 = 81. Pangkat bukan perkalian 3 × 4.", "Tulis angka 3 sebanyak empat kali lalu kalikan.", cek="3**4")
t.mc(1, "Bentuk sederhana dari 5³ × 5⁴ adalah …", ["5⁷", "5¹²", "25⁷", "5¹"], "Basis sama dikalikan: pangkat dijumlah, 3 + 4 = 7. Ada tujuh angka 5 yang dikalikan.", "Berapa banyak angka 5 yang dikalikan seluruhnya?")
t.tf(1, "Nilai 7⁰ adalah 0.", False, "7⁰ = 1. Misalnya 7² : 7² = 1 dan menurut aturan pangkat hasilnya 7⁰.", "Hitung 7² : 7² dengan dua cara.")
t.tf(2, "2⁻³ bernilai 1/8.", True, "Pangkat negatif berarti kebalikan: 2⁻³ = 1/2³ = 1/8.", "Lanjutkan pola 2² = 4, 2¹ = 2, 2⁰ = 1, …")
t.fill(1, "(2³)² = 2 pangkat ___", pilih(6, 5, 9, 8), "Pangkat dari pangkat dikalikan: 3 × 2 = 6. Nilainya 8² = 64 = 2⁶.", "8² = 64. Berapa kali 2 dikalikan agar menjadi 64?", cek="3*2")
t.match(1, "Pasangkan bilangan dengan bentuk bakunya.", [("45.000", "4,5 × 10⁴"), ("4.500", "4,5 × 10³"), ("0,045", "4,5 × 10⁻²"), ("0,00045", "4,5 × 10⁻⁴")], "Pangkat 10 menunjukkan berapa tempat koma bergeser; bilangan kurang dari 1 berpangkat negatif.", "Hitung berapa langkah koma bergeser sampai berada di belakang angka 4.")
t.classify(2, "Rasional atau irasional?", {"Rasional": ["√49", "√0,25", "0,333…"], "Irasional": ["√2", "√50", "√11"]}, "√49 = 7, √0,25 = 0,5, dan 0,333… = 1/3. Akar bilangan yang bukan kuadrat sempurna tidak bisa ditulis sebagai pecahan.", "Apakah bilangan di dalam akar merupakan hasil kuadrat bilangan rasional?")
t.mc(1, "√144 sama dengan …", pilih(12, 72, 14, 24), "12 × 12 = 144. Akar bukan pembagian dengan 2.", "Bilangan positif apa yang dikuadratkan menjadi 144?", cek="sqrt(144)")
t.mc(2, "Bentuk sederhana dari √72 adalah …", ["6√2", "2√6", "8√3", "36√2"], "72 = 36 × 2, dan √36 = 6, jadi √72 = 6√2.", "Cari faktor kuadrat terbesar dari 72.")
t.mc(2, "Hasil dari 3√5 + 4√5 − √5 adalah …", ["6√5", "7√5", "6√15", "7"], "Suku akarnya sejenis: (3 + 4 − 1)√5 = 6√5.", "Perlakukan √5 seperti variabel. Berapa koefisien suku terakhir?")
t.angka(2, "Berapa hasil 2⁵ × 2⁴ : 2⁶?", 8, "", "Basisnya sama, jadi pangkatnya 5 + 4 − 6 = 3, dan 2³ = 8.", "Sederhanakan pangkatnya sebelum menghitung.", cek="2**5*2**4/2**6")
t.angka(1, "Berapa hasil (−3)³?", -27, "", "(−3) × (−3) × (−3) = 9 × (−3) = −27. Pangkat ganjil menjaga tanda negatif.", "Kalikan dua yang pertama dulu.", cek="(-3)**3")
t.tf(2, "(−2)⁴ dan −2⁴ bernilai sama.", False, "(−2)⁴ = 16, tetapi −2⁴ berarti −(2⁴) = −16. Tanda kurung menentukan basisnya.", "Apakah tanda minus ikut dipangkatkan pada keduanya?")
S = "Bakteri pada ikan yang dibiarkan pada suhu ruang membelah dua setiap 20 menit. Pada pukul 08.00 ada 50 bakteri."
t.mc(2, "Banyak bakteri pada pukul 09.00 adalah …", pilih(400, 150, 300, 200), "Satu jam = 3 kali pembelahan. 50 × 2³ = 50 × 8 = 400.", "Berapa kali 20 menit dalam satu jam?", cek="50*2**3", stim=S)
t.mc(3, "Pukul berapa jumlahnya pertama kali mencapai 6.400?", ["10.20", "09.40", "10.00", "15.00"], "6.400 : 50 = 128 = 2⁷. Tujuh kali 20 menit = 140 menit = 2 jam 20 menit setelah 08.00.", "Berapa kali lipat dari 50? Tulis sebagai pangkat dua.", stim=S)
t.tf(3, "Setiap 2 jam jumlah bakteri menjadi 64 kali lipat.", True, "Dalam 2 jam ada 6 pembelahan, sehingga pengalinya 2⁶ = 64.", "Hitung banyak pembelahan dalam 2 jam.", stim=S)
S = "Jarak rata-rata dari Matahari (km)\nBumi | 1,5 × 10⁸\nJupiter | 7,8 × 10⁸\nNeptunus | 4,5 × 10⁹\nKecepatan cahaya 3 × 10⁵ km per detik."
t.mc(2, "Jarak Neptunus dari Matahari kira-kira berapa kali jarak Bumi?", pilih(30, 3, 300, 10, f=lambda x: n(x) + " kali"), "(4,5 × 10⁹) : (1,5 × 10⁸) = 3 × 10¹ = 30.", "Bagi bilangan depannya, lalu kurangkan pangkat sepuluhnya.", cek="4.5e9/1.5e8", stim=S)
t.angka(3, "Berapa detik cahaya Matahari sampai ke Bumi?", 500, "detik", "Waktu = jarak : kecepatan = (1,5 × 10⁸) : (3 × 10⁵) = 0,5 × 10³ = 500 detik, sekitar 8 menit 20 detik.", "Waktu = jarak dibagi kecepatan.", cek="1.5e8/3e5", stim=S)
t.mc(3, "Selisih jarak Jupiter dan Bumi dari Matahari dalam bentuk baku adalah …", ["6,3 × 10⁸ km", "6,3 × 10⁰ km", "6,3 × 10¹⁶ km", "9,3 × 10⁸ km"], "Pangkatnya sudah sama, jadi (7,8 − 1,5) × 10⁸ = 6,3 × 10⁸ km.", "Saat mengurangkan, pangkat sepuluh yang sama tidak ikut dikurangi.", stim=S)
S = "Ukuran benda renik (m)\nSel darah merah | 8 × 10⁻⁶\nBakteri | 2 × 10⁻⁶\nVirus | 1 × 10⁻⁷\nTebal rambut | 7 × 10⁻⁵"
t.mc(2, "Benda yang paling besar pada tabel adalah …", ["tebal rambut", "sel darah merah", "bakteri", "virus"], "10⁻⁵ lebih besar dari 10⁻⁶ dan 10⁻⁷, karena 1/100.000 lebih besar dari 1/1.000.000.", "Pangkat negatif yang lebih dekat ke nol berarti bilangan lebih besar.", stim=S)
t.angka(3, "Berapa virus yang harus dijajarkan agar sepanjang satu bakteri?", 20, "virus", "(2 × 10⁻⁶) : (1 × 10⁻⁷) = 2 × 10¹ = 20 virus.", "Bagi panjang bakteri dengan panjang virus.", cek="2e-6/1e-7", stim=S)
t.mc(2, "Ukuran virus itu dalam bentuk desimal adalah …", ["0,0000001 m", "0,000001 m", "0,00000001 m", "0,1 m"], "10⁻⁷ berarti angka 1 berada di tempat ketujuh di belakang koma.", "Hitung posisi angka 1 di belakang koma.", stim=S)
t.sort(2, "Nilai 2⁵, 5², 3³, 10¹, dan 4² adalah 32, 25, 27, 10, dan 16. Urutkan dari yang terkecil.", [32, 25, 27, 10, 16], "10 (10¹), 16 (4²), 25 (5²), 27 (3³), 32 (2⁵). Basis besar belum tentu hasilnya besar.", "Bandingkan nilainya, bukan basisnya.")
t.urut(2, "Susun dari yang terkecil.", ["3 × 10⁻³", "2 × 10⁻²", "9 × 10⁰", "1,2 × 10¹"], "Nilainya 0,003; 0,02; 9; 12.", "Bandingkan pangkat sepuluhnya dulu.")
t.angka(2, "Sebuah karung jaring berbentuk persegi luasnya 225 dm². Berapa desimeter panjang sisinya?", 15, "dm", "Sisi = √225 = 15 dm karena 15 × 15 = 225.", "Sisi persegi adalah akar dari luasnya.", cek="sqrt(225)")
t.mc(2, "√90 terletak di antara bilangan bulat …", ["9 dan 10", "8 dan 9", "44 dan 46", "10 dan 11"], "81 < 90 < 100, sehingga 9 < √90 < 10.", "Cari dua bilangan kuadrat yang mengapit 90.")
t.mc(3, "Bentuk 6/√3 setelah dirasionalkan adalah …", ["2√3", "6√3", "√3/2", "3√2"], "Kalikan dengan √3/√3: 6√3/3 = 2√3.", "Kalikan pembilang dan penyebut dengan akar yang sama agar penyebutnya bulat.")
t.angka(3, "Bila 3ˣ = 81 : 3², berapa nilai x?", 2, "", "81 = 3⁴, jadi 3⁴ : 3² = 3². Maka x = 2.", "Tulis 81 sebagai pangkat dari 3.", cek="4-2")
t.angka(1, "Satu lembar tripleks ditumpuk dua kali lipat berulang: 1, 2, 4, 8, … Berapa lembar pada tumpukan ke-7?", 64, "lembar", "Tumpukan ke-n berisi 2ⁿ⁻¹ lembar. Tumpukan ke-7: 2⁶ = 64.", "Tumpukan ke-1 adalah 2⁰. Teruskan polanya.", cek="2**6")
S = "Kapasitas penyimpanan: 1 KB = 2¹⁰ byte, 1 MB = 2¹⁰ KB, 1 GB = 2¹⁰ MB."
t.mc(2, "1 GB sama dengan … byte.", ["2³⁰", "2¹⁰⁰⁰", "2¹³", "3 × 2¹⁰"], "2¹⁰ × 2¹⁰ × 2¹⁰ = 2³⁰ karena pangkat dijumlahkan.", "Berapa kali 2¹⁰ dikalikan?", stim=S)
t.angka(3, "Satu foto mercusuar berukuran 2²² byte. Berapa foto yang muat di kartu 8 GB (2³³ byte)?", 2048, "foto", "2³³ : 2²² = 2¹¹ = 2.048 foto.", "Kurangkan pangkatnya.", cek="2**33/2**22", stim=S)

# ---------------------------------------------------------------- pythagoras
t = M.topik(
    "pythagoras", 8, "Teorema Pythagoras",
    "Kabel penahan mercusuar putus. Panjang penggantinya harus dihitung sebelum kapal kembali.",
    ("Tali 12 Simpul", "Tali berjarak simpul sama yang dibentuk segitiga 3–4–5 selalu menghasilkan sudut siku-siku. Tukang bangunan masih memakainya."),
    "Geometri: teorema Pythagoras, kebalikannya, dan penerapannya",
    dict(title="Rahasia Sudut Siku-siku",
         intro="Tinggi mercusuar dan jarak jangkar kabelnya diketahui. Panjang kabelnya bisa dihitung tanpa memanjat, asal ada sudut siku-siku.",
         points=["Pada segitiga siku-siku, kuadrat sisi miring sama dengan jumlah kuadrat kedua sisi siku-siku: c² = a² + b².",
                 "Sisi miring (hipotenusa) selalu di depan sudut siku-siku dan merupakan sisi terpanjang.",
                 "Mencari sisi siku-siku berarti mengurangkan: a² = c² − b².",
                 "Kebalikannya juga berlaku: bila c² = a² + b² maka segitiganya siku-siku. Bila c² lebih besar segitiganya tumpul, bila lebih kecil lancip.",
                 "Tripel Pythagoras seperti 3–4–5, 5–12–13, 8–15–17, dan kelipatannya mempercepat hitungan."],
         example="Tangga 5 m bersandar dengan kaki 3 m dari tembok. Tinggi yang dicapai √(5² − 3²) = √16 = 4 m.",
         real_life="Panjang kabel, ukuran layar diagonal, jarak lurus di peta, dan pemeriksaan siku bangunan memakai teorema ini.",
         misconception="Menjumlahkan sisi langsung: c = a + b. Padahal yang dijumlahkan adalah kuadratnya. Sisi 3 dan 4 memberi 5, bukan 7."))
t.mc(1, "Sisi siku-siku sebuah segitiga 6 cm dan 8 cm. Panjang sisi miringnya …", pilih(10, 14, 100, 7, f=lambda x: n(x) + " cm"), "√(6² + 8²) = √(36 + 64) = √100 = 10 cm.", "Jumlahkan kuadratnya, lalu akarkan.", cek="sqrt(6**2+8**2)")
t.mc(1, "Pada segitiga siku-siku, sisi miring selalu terletak …", ["di depan sudut siku-siku", "di samping sudut siku-siku", "di bagian bawah gambar", "di depan sudut terkecil"], "Sudut terbesar berada di depan sisi terpanjang, dan sudut siku-siku adalah sudut terbesar.", "Sisi terpanjang berhadapan dengan sudut terbesar.")
t.tf(1, "Segitiga dengan sisi 5, 12, dan 13 adalah segitiga siku-siku.", True, "5² + 12² = 25 + 144 = 169 = 13².", "Bandingkan jumlah kuadrat dua sisi pendek dengan kuadrat sisi terpanjang.")
t.tf(2, "Segitiga dengan sisi 4, 5, dan 6 adalah segitiga siku-siku.", False, "4² + 5² = 41, sedangkan 6² = 36. Tidak sama, dan karena 36 lebih kecil dari 41 segitiganya lancip.", "Kuadratkan ketiga sisinya.")
t.angka(1, "Sisi miring 17 cm dan salah satu sisi siku-siku 8 cm. Berapa sentimeter sisi lainnya?", 15, "cm", "√(17² − 8²) = √(289 − 64) = √225 = 15 cm.", "Sisi miring sudah diketahui, jadi kuadratnya dikurangi.", cek="sqrt(17**2-8**2)")
t.fill(1, "9, 12, ___ adalah tripel Pythagoras.", pilih(15, 21, 13, 14), "9–12–15 adalah 3 kali tripel 3–4–5. Cek: 81 + 144 = 225 = 15².", "Bandingkan dengan tripel 3–4–5.", cek="sqrt(9**2+12**2)")
t.classify(2, "Siku-siku, lancip, atau tumpul?", {"Siku-siku": ["7, 24, 25", "10, 24, 26"], "Lancip": ["5, 6, 7", "8, 9, 10"], "Tumpul": ["4, 5, 8", "6, 7, 11"]}, "Bandingkan kuadrat sisi terpanjang dengan jumlah kuadrat dua sisi lain: sama → siku-siku, lebih kecil → lancip, lebih besar → tumpul.", "Hitung kuadrat sisi terpanjang untuk tiap segitiga.")
t.match(1, "Pasangkan dua sisi siku-siku dengan sisi miringnya.", [("3 dan 4", "5"), ("5 dan 12", "13"), ("8 dan 15", "17"), ("20 dan 21", "29")], "Setiap pasangan memenuhi a² + b² = c², misalnya 20² + 21² = 400 + 441 = 841 = 29².", "Kuadratkan, jumlahkan, akarkan.")
S = "Mercusuar Teluk Biru tingginya 24 m. Kabel penahan dipasang dari puncak ke jangkar di tanah datar sejauh 10 m dari kaki menara."
t.angka(1, "Berapa meter panjang satu kabel penahan?", 26, "m", "√(24² + 10²) = √(576 + 100) = √676 = 26 m.", "Menara dan tanah membentuk sudut siku-siku; kabel adalah sisi miringnya.", cek="sqrt(24**2+10**2)", stim=S)
t.mc(2, "Akan dipasang 4 kabel seperti itu dan tiap kabel butuh tambahan 1 m untuk simpul. Panjang kabel yang dibeli …", pilih(108, 104, 105, 140, f=lambda x: n(x) + " m"), "Tiap kabel 26 + 1 = 27 m. Empat kabel 4 × 27 = 108 m.", "Tambahkan simpulnya pada setiap kabel, bukan hanya sekali.", cek="4*(sqrt(24**2+10**2)+1)", stim=S)
t.mc(3, "Bila jangkar digeser menjadi 18 m dari kaki menara, kabelnya menjadi …", pilih(30, 34, 42, 28, f=lambda x: n(x) + " m"), "√(24² + 18²) = √(576 + 324) = √900 = 30 m. Jarak bertambah 8 m, tetapi kabel hanya bertambah 4 m.", "Panjang kabel tidak bertambah sebanyak geserannya. Hitung ulang.", cek="sqrt(24**2+18**2)", stim=S)
S = "Perahu Pak Darto berlayar 9 km ke timur, lalu 12 km ke utara. Bensinnya cukup untuk 40 km sejak berangkat."
t.angka(2, "Berapa kilometer jarak lurus dari posisi perahu kembali ke titik awal?", 15, "km", "Timur dan utara saling tegak lurus: √(9² + 12²) = √225 = 15 km.", "Gambar jalurnya; ke timur lalu ke utara membentuk sudut 90°.", cek="sqrt(9**2+12**2)", stim=S)
t.mc(3, "Cukupkah bensinnya untuk pulang lewat jalur yang sama, dan lewat jalur lurus?", ["Lurus cukup, jalur yang sama tidak", "Keduanya cukup", "Jalur yang sama cukup, lurus tidak", "Keduanya tidak cukup"], "Sudah terpakai 21 km, sisa 19 km. Pulang lurus 15 km (cukup), lewat jalur semula 21 km (tidak cukup).", "Berapa km bensin yang tersisa setelah 21 km?", stim=S)
S = "Tukang memeriksa siku pondasi. Dari sudut, ia mengukur 60 cm pada satu sisi dan 80 cm pada sisi lain, lalu mengukur jarak kedua tanda itu."
t.angka(2, "Berapa sentimeter seharusnya jarak kedua tanda agar sudutnya tepat 90°?", 100, "cm", "60–80–100 adalah 20 kali 3–4–5. √(3.600 + 6.400) = 100 cm.", "Ini kelipatan dari tripel yang terkenal.", cek="sqrt(60**2+80**2)", stim=S)
t.mc(3, "Ternyata jaraknya terukur 104 cm. Artinya sudut pondasi itu …", ["lebih besar dari 90°", "lebih kecil dari 90°", "tepat 90°", "tidak bisa diketahui"], "104² = 10.816 lebih besar dari 10.000, sehingga segitiganya tumpul: sudutnya terbuka lebih dari 90°.", "Kalau kedua sisi dibuka lebih lebar, jarak kedua tanda bertambah atau berkurang?", stim=S)
t.mc(2, "Diagonal persegi dengan sisi 7 cm adalah …", ["7√2 cm", "14 cm", "49 cm", "7√3 cm"], "√(7² + 7²) = √98 = 7√2 cm.", "Diagonal membagi persegi menjadi dua segitiga siku-siku.")
t.angka(2, "Layar televisi warung panjangnya 80 cm dan lebarnya 39 cm. Berapa sentimeter diagonalnya?", 89, "cm", "√(80² + 39²) = √(6.400 + 1.521) = √7.921 = 89 cm.", "Panjang dan lebar adalah sisi siku-siku.", cek="sqrt(80**2+39**2)")
t.angka(3, "Jarak titik A(2, 1) dan B(8, 9) pada peta petak adalah berapa satuan?", 10, "satuan", "Selisih mendatar 6, selisih tegak 8. √(36 + 64) = 10 satuan.", "Hitung selisih x dan selisih y dulu.", cek="sqrt((8-2)**2+(9-1)**2)")
t.mc(3, "Segitiga sama sisi dengan sisi 12 cm memiliki tinggi …", ["6√3 cm", "12 cm", "6 cm", "6√2 cm"], "Tinggi membagi alas menjadi 6 cm. √(144 − 36) = √108 = 6√3 cm.", "Tinggi membelah alas sama panjang.")
t.angka(3, "Kotak kapal berukuran 12 dm × 4 dm × 3 dm. Berapa desimeter tongkat lurus terpanjang yang muat di dalamnya?", 13, "dm", "Diagonal ruang √(12² + 4² + 3²) = √(144 + 16 + 9) = √169 = 13 dm.", "Cari diagonal alasnya dulu, lalu pakai tinggi kotak.", cek="sqrt(12**2+4**2+3**2)")
t.urut(1, "Susun langkah mencari sisi miring dari sisi 5 dan 12.", ["Tulis c² = 5² + 12²", "Hitung c² = 25 + 144", "Peroleh c² = 169", "Akarkan: c = 13"], "Kuadratkan, jumlahkan, lalu akarkan. Akar diambil paling akhir.", "Akar baru dihitung setelah penjumlahan.")
t.sort(2, "Panjang kabel lima tiang (m). Urutkan dari yang terpanjang.", [26, 13, 30, 17, 25], "Dari terpanjang: 30, 26, 25, 17, 13.", "Mulai dari yang puluhannya terbesar.", desc=True)
for d, q, a, c, u, sif in [
    (1, "Tangga 10 m bersandar pada dermaga. Kaki tangga 6 m dari dinding. Berapa meter tinggi yang dicapai?", 6, 10, "m", "tinggi"),
    (2, "Layar perahu berbentuk segitiga siku-siku dengan sisi miring 25 dm dan alas 7 dm. Berapa desimeter tingginya?", 7, 25, "dm", "tinggi"),
    (2, "Seluncuran anak panjangnya 41 dm dan turun dari ketinggian 9 dm. Berapa desimeter jarak mendatarnya?", 9, 41, "dm", "jarak")]:
    b = int((c * c - a * a) ** 0.5)
    t.angka(d, q, b, u, f"{sif.capitalize()} = √({c}² − {a}²) = √{n(c * c - a * a)} = {b} {u}.", "Benda yang miring adalah sisi miring segitiga. Sisi lain diperoleh dengan mengurangkan kuadrat.", cek=f"sqrt({c}**2-{a}**2)")
t.mc(1, "Persamaan yang benar untuk segitiga siku-siku dengan sisi miring p dan sisi lain q, r adalah …", ["p² = q² + r²", "q² = p² + r²", "p = q + r", "r² = q² − p²"], "Kuadrat sisi miring sama dengan jumlah kuadrat dua sisi lainnya.", "Sisi miring berdiri sendiri di satu ruas.")
S = "Jalan setapak memotong lapangan persegi panjang 40 m × 30 m secara diagonal. Jalan kampung mengelilingi tepinya."
t.angka(2, "Berapa meter lebih pendek jalan setapak dibanding lewat dua sisi tepi?", 20, "m", "Diagonal √(1.600 + 900) = 50 m; lewat tepi 70 m. Lebih pendek 20 m.", "Bandingkan diagonal dengan jumlah panjang dan lebar.", cek="40+30-sqrt(40**2+30**2)", stim=S)
t.mc(3, "Berjalan santai 1,25 m per detik, waktu yang dihemat lewat jalan setapak adalah …", pilih(16, 25, 40, 56, f=lambda x: n(x) + " detik"), "Selisih jarak 20 m. 20 : 1,25 = 16 detik.", "Hitung selisih jaraknya, lalu bagi dengan kecepatan.", cek="(70-50)/1.25", stim=S)
t.mc(3, "Dua tiang setinggi 9 m dan 4 m berjarak 12 m. Panjang tali lurus yang menghubungkan kedua puncaknya …", pilih(13, 12, 17, 15, f=lambda x: n(x) + " m"), "Beda tinggi 5 m dan jarak mendatar 12 m: √(25 + 144) = 13 m.", "Tarik garis mendatar dari puncak tiang pendek ke tiang tinggi.", cek="sqrt((9-4)**2+12**2)")
t.mc(2, "Sebuah papan penyangga dipasang miring dari lantai ke dinding setinggi 1,5 m, dengan kaki 2 m dari dinding. Panjang papan …", pilih(2.5, 3.5, 6.25, 3, f=lambda x: n(x) + " m"), "√(1,5² + 2²) = √(2,25 + 4) = √6,25 = 2,5 m, separuh dari tripel 3–4–5.", "Bandingkan dengan tripel 3–4–5.", cek="sqrt(1.5**2+2**2)")

# ---------------------------------------------------------------- plsv
t = M.topik(
    "plsv", 8, "Persamaan dan Pertidaksamaan Linear",
    "Warga berselisih soal pembagian sewa kapal. Satu persamaan bisa menjawab lebih tenang daripada satu perdebatan.",
    ("Timbangan Setimbang", "Persamaan mirip timbangan: apa pun yang kamu lakukan di satu sisi harus dilakukan juga di sisi lain."),
    "Aljabar: menyelesaikan persamaan dan pertidaksamaan linear satu variabel",
    dict(title="Mencari Nilai yang Tersembunyi",
         intro="Sewa kapal Rp50.000 ditambah Rp8.000 per orang. Rombongan membayar Rp146.000. Berapa orang yang ikut? Kamu bisa menebak, atau menyelesaikannya dalam tiga baris.",
         points=["Persamaan linear satu variabel memuat satu variabel berpangkat satu dan tanda sama dengan.",
                 "Menambah, mengurangi, mengali, atau membagi kedua ruas dengan bilangan yang sama (bukan nol untuk kali/bagi) menghasilkan persamaan yang setara.",
                 "Pertidaksamaan memakai <, >, ≤, atau ≥ dan biasanya punya banyak penyelesaian.",
                 "Bila kedua ruas pertidaksamaan dikali atau dibagi bilangan negatif, tandanya berbalik arah.",
                 "Selalu periksa jawaban dengan memasukkannya ke soal awal, dan sesuaikan dengan cerita (misalnya banyak orang harus bulat)."],
         example="8x + 50 = 146 → 8x = 96 → x = 12. Periksa: 8 × 12 + 50 = 146. Benar.",
         real_life="Menentukan target tabungan, batas muatan lift, dan titik impas usaha memakai persamaan atau pertidaksamaan.",
         misconception="Saat 'pindah ruas', tanda berubah bukan karena sihir, tetapi karena kedua ruas dikurangi atau ditambah bilangan yang sama."))
t.mc(1, "Penyelesaian dari x + 9 = 4 adalah …", ["x = −5", "x = 5", "x = 13", "x = −13"], "Kurangi kedua ruas dengan 9: x = 4 − 9 = −5.", "Apa yang harus dilakukan agar x sendirian?")
t.angka(1, "Tentukan x bila 3x − 7 = 14.", 7, "", "3x = 21, lalu x = 7. Periksa: 21 − 7 = 14.", "Tambahkan 7 pada kedua ruas dahulu.", cek="(14+7)/3")
t.angka(2, "Tentukan x bila 5x − 8 = 2x + 13.", 7, "", "Kurangi 2x: 3x − 8 = 13. Tambah 8: 3x = 21, jadi x = 7.", "Kumpulkan suku x di satu ruas.", cek="(13+8)/(5-2)")
t.angka(2, "Tentukan x bila 4(x − 3) = 2x + 10.", 11, "", "4x − 12 = 2x + 10 → 2x = 22 → x = 11.", "Buka kurungnya lebih dulu.", cek="(10+12)/(4-2)")
t.tf(1, "x = 3 adalah penyelesaian dari 2x + 5 = 11.", True, "2 × 3 + 5 = 11, sehingga kedua ruas sama.", "Masukkan nilai x ke ruas kiri.")
t.tf(2, "Dari −2x > 6 diperoleh x > −3.", False, "Membagi dengan −2 membalik tanda: x < −3. Uji x = −4: −2(−4) = 8 > 6 benar.", "Uji satu bilangan, misalnya x = 0.")
t.fill(1, "Kalimat 'x paling sedikit 12' ditulis x ___ 12.", ["≥", "≤", ">", "<"], "Paling sedikit 12 berarti boleh 12 atau lebih, jadi x ≥ 12.", "Apakah 12 sendiri boleh?")
t.match(1, "Pasangkan kalimat dengan pertidaksamaannya.", [("muatan m kurang dari 500 kg", "m < 500"), ("muatan m maksimum 500 kg", "m ≤ 500"), ("muatan m lebih dari 500 kg", "m > 500"), ("muatan m minimum 500 kg", "m ≥ 500")], "Maksimum dan minimum memasukkan batasnya, sehingga memakai tanda dengan garis.", "Perhatikan apakah nilai 500 ikut diperbolehkan.")
t.classify(2, "Persamaan linear satu variabel atau bukan?", {"PLSV": ["3x − 5 = 10", "y/2 + 1 = 4", "7 = 2(a − 1)"], "Bukan PLSV": ["x² = 16", "2x + y = 8", "3x + 4 > 7"]}, "PLSV punya satu variabel, pangkatnya satu, dan memakai tanda sama dengan.", "Periksa tiga hal: banyak variabel, pangkat, dan tandanya.")
S = "Sewa perahu wisata Teluk Biru: Rp50.000 per perahu ditambah Rp8.000 per penumpang. Kapasitas perahu 15 penumpang."
t.angka(1, "Satu rombongan membayar Rp146.000. Berapa orang yang ikut?", 12, "orang", "50.000 + 8.000x = 146.000 → 8.000x = 96.000 → x = 12 orang.", "Kurangi dulu biaya perahunya.", cek="(146000-50000)/8000", stim=S)
t.mc(2, "Dengan uang Rp130.000, paling banyak berapa orang yang bisa ikut?", pilih(10, 16, 11, 9, f=lambda x: n(x) + " orang"), "50.000 + 8.000x ≤ 130.000 → 8.000x ≤ 80.000 → x ≤ 10.", "Susun pertidaksamaan 'paling banyak Rp130.000'.", cek="(130000-50000)//8000", stim=S)
t.mc(3, "Rombongan 22 orang ingin menyewa. Biaya minimumnya adalah …", pilih(276000, 226000, 176000, 326000, f=rp), "Kapasitas 15, jadi perlu 2 perahu: 2 × 50.000 + 22 × 8.000 = 100.000 + 176.000 = Rp276.000.", "Muatkah 22 orang dalam satu perahu?", cek="2*50000+22*8000", stim=S)
S = "Dua paket data nelayan\nPaket | Biaya tetap per bulan | Biaya per GB\nA | Rp20.000 | Rp5.000\nB | Rp50.000 | Rp2.000"
t.angka(2, "Pada pemakaian berapa GB kedua paket sama mahalnya?", 10, "GB", "20.000 + 5.000x = 50.000 + 2.000x → 3.000x = 30.000 → x = 10 GB.", "Samakan biaya paket A dan paket B.", cek="(50000-20000)/(5000-2000)", stim=S)
t.mc(3, "Pak Darto memakai 14 GB per bulan. Paket mana yang lebih hemat, dan berapa selisihnya?", ["Paket B, hemat Rp12.000", "Paket A, hemat Rp12.000", "Paket B, hemat Rp30.000", "Paket A, hemat Rp30.000"], "A: 20.000 + 70.000 = 90.000. B: 50.000 + 28.000 = 78.000. Paket B lebih hemat Rp12.000.", "Hitung biaya masing-masing untuk 14 GB.", stim=S)
t.tf(2, "Untuk pemakaian di bawah 10 GB, paket A lebih murah.", True, "Titik impasnya 10 GB. Misal 4 GB: A = 40.000, B = 58.000.", "Coba hitung untuk 4 GB.", stim=S)
S = "Lift barang gudang ikan memuat maksimum 600 kg. Operator bermassa 65 kg dan tiap peti ikan 30 kg."
t.mc(2, "Pertidaksamaan yang tepat untuk p peti adalah …", ["65 + 30p ≤ 600", "65 + 30p ≥ 600", "95p ≤ 600", "30p − 65 ≤ 600"], "Massa operator ditambah massa semua peti tidak boleh lebih dari 600 kg.", "Massa total tidak boleh melewati batas.", stim=S)
t.angka(3, "Berapa peti paling banyak dalam sekali angkut bersama operator?", 17, "peti", "30p ≤ 535 → p ≤ 17,83. Peti harus utuh, jadi 17 peti.", "Setelah membagi, bulatkan sesuai makna ceritanya.", cek="(600-65)//30", stim=S)
t.angka(3, "Untuk mengangkut 40 peti bersama operator setiap kali, berapa kali angkut paling sedikit?", 3, "kali", "Sekali angkut maksimum 17 peti. 40 : 17 = 2,35, jadi perlu 3 kali.", "Gunakan jumlah peti maksimum tiap angkut, lalu bulatkan ke atas.", cek="-(-40//((600-65)//30))", stim=S)
t.urut(1, "Susun langkah menyelesaikan 2(x + 3) = 16.", ["2(x + 3) = 16", "2x + 6 = 16", "2x = 10", "x = 5"], "Buka kurung, kurangi 6, lalu bagi 2.", "Mulai dari soal, akhiri dengan x sendirian.")
t.mc(2, "Jumlah tiga bilangan bulat berurutan adalah 72. Bilangan terkecilnya …", pilih(23, 24, 25, 22), "n + (n + 1) + (n + 2) = 72 → 3n + 3 = 72 → n = 23.", "Misalkan bilangan terkecil n, lalu tulis dua berikutnya.", cek="(72-3)/3")
t.mc(3, "Penyelesaian dari 7 − 3x ≥ 19 adalah …", ["x ≤ −4", "x ≥ −4", "x ≤ 4", "x ≥ 4"], "−3x ≥ 12. Dibagi −3 tandanya berbalik: x ≤ −4.", "Ingat apa yang terjadi pada tanda saat membagi dengan bilangan negatif.")
t.angka(3, "Tentukan x bila (x + 5)/3 = (x − 1)/2.", 13, "", "Kalikan 6: 2(x + 5) = 3(x − 1) → 2x + 10 = 3x − 3 → x = 13.", "Kalikan kedua ruas dengan KPK penyebutnya.", cek="(2*5+3)/(3-2)")
S = "Pekerjaan Bima:\nBaris 1: 6x + 4 = 2x + 20\nBaris 2: 8x + 4 = 20\nBaris 3: 8x = 16\nBaris 4: x = 2"
t.mc(2, "Kesalahan pertama Bima terjadi pada …", ["Baris 2: 2x seharusnya dikurangkan dari kedua ruas", "Baris 3: 4 seharusnya ditambahkan ke 20", "Baris 4: 16 seharusnya dikalikan 8", "Baris 1: persamaannya salah disalin"], "Untuk menghilangkan 2x di kanan, kedua ruas dikurangi 2x sehingga menjadi 4x + 4 = 20.", "Uji x = 2 pada Baris 1 dan Baris 2.", stim=S)
t.angka(2, "Berapa nilai x yang benar?", 4, "", "4x + 4 = 20 → 4x = 16 → x = 4. Periksa: 28 = 28.", "Kerjakan ulang dari Baris 1.", cek="(20-4)/(6-2)", stim=S)
for d, q, a, b, c, u in [
    (1, "Naya menabung Rp5.000 per hari dan sudah punya Rp30.000. Berapa hari lagi tabungannya mencapai Rp95.000?", 5000, 30000, 95000, "hari"),
    (2, "Sebuah tangki berisi 40 liter solar dan diisi 15 liter tiap menit. Berapa menit sampai isinya 220 liter?", 15, 40, 220, "menit"),
    (1, "Tarif parkir perahu Rp10.000 ditambah Rp3.000 per jam. Pak Darto membayar Rp28.000. Berapa jam ia parkir?", 3000, 10000, 28000, "jam")]:
    x = (c - b) // a
    t.angka(d, q, x, u, f"{n(a)}x + {n(b)} = {n(c)} → {n(a)}x = {n(c - b)} → x = {x} {u}.", "Kurangi dulu bagian yang sudah ada atau yang tetap.", cek=f"({c}-{b})/{a}")
t.sort(1, "Penyelesaian lima persamaan adalah 4, −2, 9, 0, dan −7. Urutkan dari yang terkecil.", [4, -2, 9, 0, -7], "Di garis bilangan dari kiri: −7, −2, 0, 4, 9.", "Bilangan negatif lebih dulu.")
t.mc(1, "Manakah yang memenuhi x − 4 < 2 dengan x bilangan bulat?", pilih(5, 6, 8, 7), "x < 6, sehingga 5 memenuhi. Angka 6 tidak, karena 6 − 4 = 2 tidak lebih kecil dari 2.", "Tambahkan 4 pada kedua ruas; apakah batasnya ikut?")
t.angka(2, "Umur Pak Darto 3 kali umur Bima. Jumlah umur mereka 56 tahun. Berapa umur Bima?", 14, "tahun", "x + 3x = 56 → 4x = 56 → x = 14 tahun.", "Misalkan umur Bima x, lalu nyatakan umur Pak Darto dalam x.", cek="56/(1+3)")

# ---------------------------------------------------------------- relasi dan fungsi
t = M.topik(
    "relasi_fungsi", 8, "Relasi dan Fungsi",
    "Setiap kapal punya satu nomor lambung. Kalau satu kapal punya dua nomor, petugas dermaga bingung. Itulah inti fungsi.",
    ("Mesin Fungsi", "Fungsi seperti mesin: masukan yang sama selalu memberi keluaran yang sama."),
    "Aljabar: memahami relasi, fungsi, dan berbagai cara menyajikannya",
    dict(title="Satu Masukan, Satu Keluaran",
         intro="Ketik berat ikan di timbangan digital, harga langsung keluar. Berat yang sama tidak mungkin menghasilkan dua harga. Hubungan seperti itu disebut fungsi.",
         points=["Relasi memasangkan anggota himpunan A dengan anggota himpunan B.",
                 "Fungsi adalah relasi yang memasangkan setiap anggota A dengan tepat satu anggota B.",
                 "Domain adalah himpunan asal, kodomain himpunan kawan, dan range adalah himpunan hasil yang benar-benar terpakai.",
                 "Fungsi bisa disajikan dengan diagram panah, tabel, himpunan pasangan berurutan, rumus, atau grafik.",
                 "f(3) berarti nilai fungsi f saat masukannya 3, bukan f dikali 3."],
         example="f(x) = 2x − 1 dengan domain {1, 2, 3} memiliki range {1, 3, 5}.",
         real_life="Tarif parkir, konversi suhu, dan nomor antrean bekerja sebagai fungsi.",
         misconception="Mengira fungsi melarang dua masukan punya hasil sama. Itu boleh; yang dilarang adalah satu masukan punya dua hasil."))
t.mc(1, "Himpunan pasangan berurutan mana yang merupakan fungsi?", ["{(1, 4), (2, 4), (3, 5)}", "{(1, 4), (1, 5), (2, 6)}", "{(2, 1), (2, 3), (4, 5)}", "{(3, 3), (3, 4), (3, 5)}"], "Tiap masukan 1, 2, 3 muncul tepat sekali. Hasil 4 yang dipakai dua kali tidak masalah.", "Periksa angka pertama tiap pasangan: adakah yang berulang?")
t.tf(1, "Dua anggota domain boleh memiliki hasil yang sama pada sebuah fungsi.", True, "Contohnya f(x) = x²: f(2) = f(−2) = 4. Tiap masukan tetap punya satu hasil.", "Ingat fungsi 'siswa → bulan lahir'.")
t.tf(2, "Relasi 'orang tua dari' dari himpunan orang dewasa ke himpunan anak pasti sebuah fungsi.", False, "Seseorang bisa punya dua anak, sehingga satu masukan punya lebih dari satu hasil, atau bahkan tidak punya anak.", "Bayangkan ibu yang memiliki dua anak.")
t.angka(1, "Diketahui f(x) = 4x − 5. Berapa f(3)?", 7, "", "Ganti x dengan 3: f(3) = 4 × 3 − 5 = 7.", "Ganti setiap x dengan masukannya.", cek="4*3-5")
t.angka(2, "Diketahui f(x) = 7 − 2x. Berapa f(−4)?", 15, "", "f(−4) = 7 − 2(−4) = 7 + 8 = 15.", "Hati-hati mengalikan dua bilangan negatif.", cek="7-2*-4")
t.angka(2, "Diketahui f(x) = 3x + 2 dan f(a) = 23. Berapa nilai a?", 7, "", "3a + 2 = 23 → 3a = 21 → a = 7.", "Hasilnya diketahui, yang dicari masukannya.", cek="(23-2)/3")
t.fill(1, "Himpunan semua hasil yang benar-benar terpakai pada fungsi disebut ___.", ["range", "domain", "kodomain", "variabel"], "Range (daerah hasil) adalah bagian kodomain yang memiliki pasangan dari domain.", "Bukan himpunan asal, bukan pula seluruh himpunan kawan.")
t.match(1, "Untuk f dari A = {1, 2} ke B = {3, 5, 7} dengan f(x) = 2x + 1, pasangkan istilahnya.", [("domain", "{1, 2}"), ("kodomain", "{3, 5, 7}"), ("range", "{3, 5}")], "f(1) = 3 dan f(2) = 5. Angka 7 ada di kodomain tetapi tidak terpakai.", "Hitung f(1) dan f(2).")
t.classify(2, "Fungsi atau bukan?", {"Fungsi": ["siswa → tanggal lahirnya", "kapal → nomor lambungnya", "x → 3x + 1"], "Bukan fungsi": ["tanggal → siswa yang lahir hari itu", "x → bilangan yang kuadratnya x (x > 0)", "warna → perahu berwarna itu"]}, "Fungsi memberi tepat satu hasil untuk tiap masukan. Satu tanggal atau satu warna bisa cocok dengan banyak hasil.", "Bisakah satu masukan memberi dua jawaban?")
S = "Timbangan digital di pelelangan menghitung harga tongkol\nBerat (kg) | Harga (Rp)\n1 | 32.000\n2 | 64.000\n3 | 96.000\n4 | 128.000"
t.mc(2, "Rumus fungsi harga h untuk berat b kilogram adalah …", ["h(b) = 32.000b", "h(b) = 32.000 + b", "h(b) = 64.000b", "h(b) = b/32.000"], "Setiap kilogram menambah Rp32.000 dan 0 kg berharga 0, jadi h(b) = 32.000b.", "Berapa harga untuk 1 kg?", stim=S)
t.angka(2, "Berapa rupiah harga 2,5 kg tongkol?", 80000, "rupiah", "32.000 × 2,5 = 80.000 rupiah.", "Pakai rumusnya; berat tidak harus bulat.", cek="32000*2.5", stim=S)
t.mc(3, "Pembeli membayar Rp144.000. Berapa berat tongkolnya?", pilih(4.5, 5, 4, 112, f=lambda x: n(x) + " kg"), "144.000 : 32.000 = 4,5 kg.", "Balikkan rumusnya: dari harga ke berat.", cek="144000/32000", stim=S)
S = "Tarif parkir perahu: jam pertama Rp5.000, tiap jam berikutnya Rp2.000. Waktu dihitung per jam penuh."
t.angka(2, "Berapa rupiah tarif parkir 6 jam?", 15000, "rupiah", "5.000 + 2.000 × (6 − 1) = 5.000 + 10.000 = 15.000 rupiah.", "Berapa jam yang memakai tarif lanjutan?", cek="5000+2000*5", stim=S)
t.mc(3, "Rumus tarif T(j) untuk j jam (j ≥ 1) adalah …", ["T(j) = 2.000j + 3.000", "T(j) = 2.000j + 5.000", "T(j) = 7.000j", "T(j) = 5.000j + 2.000"], "T(j) = 5.000 + 2.000(j − 1) = 2.000j + 3.000. Uji j = 1: 5.000.", "Uji tiap rumus dengan j = 1 dan j = 2.", stim=S)
t.tf(3, "Parkir 10 jam bertarif dua kali parkir 5 jam.", False, "5 jam = 13.000, 10 jam = 23.000. Karena ada biaya tetap, tarifnya tidak sebanding dengan waktu.", "Hitung kedua tarif lalu bandingkan.", stim=S)
S = "Konversi suhu: F(c) = 1,8c + 32, dengan c dalam derajat Celsius dan hasil dalam Fahrenheit."
t.angka(1, "Berapa derajat Fahrenheit untuk 30 °C?", 86, "°F", "1,8 × 30 + 32 = 54 + 32 = 86 °F.", "Kalikan dulu, baru tambah.", cek="1.8*30+32", stim=S)
t.angka(3, "Termometer turis menunjukkan 77 °F. Berapa derajat Celsius suhu itu?", 25, "°C", "1,8c + 32 = 77 → 1,8c = 45 → c = 25 °C.", "Kurangi 32 lebih dulu.", cek="(77-32)/1.8", stim=S)
t.mc(2, "Fungsi f(x) = x² dengan domain {−2, −1, 0, 1, 2} memiliki range …", ["{0, 1, 4}", "{−4, −1, 0, 1, 4}", "{−2, −1, 0, 1, 2}", "{1, 4}"], "Kuadratnya 4, 1, 0, 1, 4. Anggota kembar ditulis sekali: {0, 1, 4}.", "Kuadratkan semua anggota, lalu tulis yang berbeda saja.")
t.mc(2, "Diagram panah dari A ke B menunjukkan satu anggota A tidak punya panah. Relasi itu …", ["bukan fungsi, sebab setiap anggota A harus berpasangan", "tetap fungsi, asalkan semua anggota B berpasangan", "tetap fungsi, sebab tidak ada panah ganda", "bukan fungsi, sebab panahnya terlalu sedikit di B"], "Fungsi menuntut setiap anggota domain punya tepat satu pasangan.", "Baca lagi: 'setiap anggota A' dan 'tepat satu'.")
t.angka(3, "Fungsi f(x) = ax + b memenuhi f(0) = 4 dan f(2) = 10. Berapa f(5)?", 19, "", "b = 4 dan 2a + 4 = 10 → a = 3. f(5) = 3 × 5 + 4 = 19.", "f(0) langsung memberi nilai b.", cek="(10-4)/2*5+4")
t.angka(2, "Pada korespondensi satu-satu antara {a, b, c} dan {1, 2, 3}, ada berapa cara memasangkannya?", 6, "cara", "a punya 3 pilihan, b tinggal 2, c tinggal 1: 3 × 2 × 1 = 6 cara.", "Setelah a memilih, berapa pilihan yang tersisa untuk b?", cek="3*2*1")
t.urut(1, "Susun langkah membuat grafik f(x) = x + 2.", ["Pilih beberapa nilai x", "Hitung f(x) untuk tiap x", "Tulis pasangan (x, f(x))", "Gambar titik-titiknya pada bidang koordinat", "Hubungkan titik bila domainnya bilangan real"], "Nilai dihitung dulu, dijadikan pasangan, lalu digambar.", "Titik tidak bisa digambar sebelum pasangannya diketahui.")
t.sort(1, "Untuk f(x) = 10 − 3x, nilai f(1), f(4), f(0), f(6) adalah 7, −2, 10, −8. Urutkan dari yang terkecil.", [7, -2, 10, -8], "−8 (x = 6), −2 (x = 4), 7 (x = 1), 10 (x = 0). Makin besar x, makin kecil hasilnya.", "Mulai dari bilangan negatif yang paling jauh dari nol.")
t.mc(1, "Notasi f(5) = 12 berarti …", ["untuk masukan 5, hasilnya 12", "f dikali 5 sama dengan 12", "untuk masukan 12, hasilnya 5", "f sama dengan 12 dibagi 5"], "Bilangan di dalam kurung adalah masukan, bilangan di kanan adalah hasilnya.", "Bayangkan mesin: mana yang masuk, mana yang keluar?")
S = "Raka mencatat tinggi lilin menyala: L(t) = 20 − 1,5t (cm), t dalam jam."
t.mc(2, "Arti angka 1,5 pada fungsi itu adalah …", ["lilin memendek 1,5 cm tiap jam", "tinggi lilin mula-mula 1,5 cm", "lilin habis dalam 1,5 jam", "lilin memanjang 1,5 cm tiap jam"], "Koefisien t menunjukkan perubahan tiap jam; tanda minus berarti berkurang.", "Bandingkan L(0) dan L(1).", stim=S)
t.angka(2, "Berapa sentimeter tinggi lilin setelah 6 jam?", 11, "cm", "20 − 1,5 × 6 = 20 − 9 = 11 cm.", "Ganti t dengan 6.", cek="20-1.5*6", stim=S)
t.mc(3, "Domain yang masuk akal untuk fungsi ini adalah …", ["dari 0 sampai sekitar 13,3 jam", "semua bilangan bulat dari 0 sampai 20", "dari 0 sampai 20 jam", "semua bilangan positif"], "Tinggi tidak bisa negatif: 20 − 1,5t ≥ 0 → t ≤ 13,33. Waktu juga tidak negatif.", "Kapan lilin habis?", stim=S)
t.mc(1, "Pada relasi 'faktor dari' dari {2, 3} ke {4, 6, 9}, pasangan yang benar adalah …", ["(3, 9)", "(2, 9)", "(3, 4)", "(9, 3)"], "3 adalah faktor dari 9 karena 9 : 3 = 3 tanpa sisa. Urutan pasangan mulai dari himpunan asal.", "Bagi angka kedua dengan angka pertama, adakah sisanya?")
t.angka(1, "Fungsi g(x) = x/2 + 3. Berapa g(10)?", 8, "", "10/2 + 3 = 5 + 3 = 8 untuk masukan 10.", "Bagi dua dulu, lalu tambahkan.", cek="10/2+3")
t.mc(2, "Garis tegak yang memotong sebuah kurva di dua titik menunjukkan bahwa kurva itu …", ["bukan grafik fungsi dari x", "grafik fungsi linear", "tidak punya titik potong sumbu y", "memiliki dua domain"], "Dua titik pada garis tegak berarti satu nilai x punya dua nilai y, melanggar syarat fungsi.", "Pada garis tegak, nilai x mana yang berubah?")

# ---------------------------------------------------------------- persamaan garis lurus
t = M.topik(
    "garis_lurus", 8, "Persamaan Garis Lurus",
    "Radar pelabuhan menggambar jalur perahu sebagai garis. Salah kemiringan sedikit, karang menunggu.",
    ("Kemiringan Jalan", "Tanjakan 10% berarti naik 10 m setiap maju mendatar 100 m, yaitu gradien 0,1."),
    "Aljabar: gradien, persamaan, dan grafik garis lurus",
    dict(title="Membaca Arah dari Angka",
         intro="Di layar radar, y = 2x + 1 bukan sekadar rumus. Itu perintah: mulai dari titik 1 di sumbu tegak, lalu naik 2 tiap melangkah 1 ke kanan.",
         points=["Gradien m = perubahan tegak : perubahan mendatar = (y₂ − y₁)/(x₂ − x₁).",
                 "Pada y = mx + c, m adalah gradien dan c adalah titik potong dengan sumbu y.",
                 "m positif: garis naik ke kanan. m negatif: turun ke kanan. m = 0: mendatar. Garis tegak tidak punya gradien.",
                 "Dua garis sejajar punya gradien sama; dua garis tegak lurus hasil kali gradiennya −1.",
                 "Persamaan garis lewat (x₁, y₁) dengan gradien m: y − y₁ = m(x − x₁)."],
         example="Garis lewat (1, 3) dan (4, 9): m = (9 − 3)/(4 − 1) = 2. Lalu 3 = 2(1) + c sehingga c = 1, jadi y = 2x + 1.",
         real_life="Tarif dengan biaya tetap, kemiringan atap, dan grafik jarak–waktu semuanya garis lurus.",
         misconception="Membalik gradien menjadi mendatar : tegak. Ingat, gradien adalah 'naik berapa' untuk 'maju satu'."))
t.mc(1, "Gradien garis y = −3x + 5 adalah …", pilih(-3, 5, 3, -5), "Pada y = mx + c, m adalah koefisien x, yaitu −3.", "Lihat angka di depan x, termasuk tandanya.")
t.mc(1, "Garis y = 4x − 7 memotong sumbu y di titik …", ["(0, −7)", "(−7, 0)", "(4, 0)", "(0, 4)"], "Di sumbu y nilai x = 0, sehingga y = −7.", "Pada sumbu y, berapa nilai x?")
t.angka(1, "Berapa gradien garis yang melalui (2, 3) dan (6, 11)?", 2, "", "m = (11 − 3)/(6 − 2) = 8/4 = 2.", "Selisih y dibagi selisih x.", cek="(11-3)/(6-2)")
t.angka(2, "Berapa gradien garis yang melalui (−1, 5) dan (3, −7)?", -3, "", "m = (−7 − 5)/(3 − (−1)) = −12/4 = −3. Garisnya turun ke kanan.", "Hati-hati saat mengurangkan bilangan negatif di penyebut.", cek="(-7-5)/(3-(-1))")
t.tf(1, "Garis mendatar memiliki gradien 0.", True, "Pada garis mendatar tidak ada perubahan tegak, sehingga 0 : perubahan mendatar = 0.", "Berapa kenaikannya saat maju satu langkah?")
t.tf(2, "Garis y = 2x + 1 dan y = −2x + 1 sejajar.", False, "Gradiennya 2 dan −2, berbeda, dan keduanya berpotongan di (0, 1). Garis sejajar harus bergradien sama.", "Apa syarat dua garis sejajar?")
t.fill(1, "Garis y = 5x + 2 sejajar dengan garis y = ___x − 9.", pilih(5, -5, 2, -9), "Garis sejajar memiliki gradien yang sama, yaitu 5.", "Bandingkan koefisien x-nya.")
t.match(2, "Pasangkan persamaan dengan cirinya.", [("y = 3", "mendatar"), ("x = 3", "tegak, tanpa gradien"), ("y = 3x", "melalui titik asal, naik"), ("y = −3x + 1", "turun ke kanan")], "y tetap berarti mendatar; x tetap berarti tegak; tanpa konstanta berarti lewat (0, 0); gradien negatif berarti turun.", "Cari dua titik untuk tiap persamaan.")
t.classify(1, "Garis naik atau turun ke kanan?", {"Naik ke kanan": ["y = x − 6", "y = 0,5x + 2", "y = 4x"], "Turun ke kanan": ["y = −x + 6", "y = 3 − 2x", "x + y = 4"]}, "Tentukan gradiennya. x + y = 4 sama dengan y = −x + 4, jadi gradiennya −1 dan turun.", "Ubah dulu ke bentuk y = mx + c.")
S = "Jalur perahu Naya pada radar melalui titik (0, 2) dan (3, 8). Karang berada di (5, 12). Dermaga berada di (7, 9)."
t.mc(2, "Persamaan jalur perahu itu adalah …", ["y = 2x + 2", "y = 3x + 2", "y = 2x + 8", "y = 6x + 2"], "m = (8 − 2)/(3 − 0) = 2 dan memotong sumbu y di 2.", "Titik (0, 2) langsung memberi c.", stim=S)
t.mc(3, "Bila perahu terus lurus, apa yang terjadi?", ["Menabrak karang karena (5, 12) ada pada garis", "Lewat tepat di atas dermaga", "Lewat satu satuan di bawah karang tanpa menabrak", "Lewat satu satuan di atas karang"], "Untuk x = 5, y = 2(5) + 2 = 12, tepat di posisi karang.", "Masukkan x karang ke persamaan jalur.", stim=S)
t.angka(3, "Dari posisi (3, 8), berapa gradien jalur baru agar perahu tepat menuju dermaga? (tulis sebagai desimal)", 0.25, "", "m = (9 − 8)/(7 − 3) = 1/4 = 0,25.", "Hitung gradien antara posisi sekarang dan dermaga.", cek="(9-8)/(7-3)", stim=S)
S = "Tinggi air pasang di tiang dermaga\nPukul | Tinggi (cm)\n06.00 | 80\n07.00 | 95\n08.00 | 110\n09.00 | 125"
t.angka(1, "Berapa sentimeter air naik tiap jam?", 15, "cm", "Selisih tiap jam tetap: 95 − 80 = 15 cm.", "Kurangkan dua data yang berurutan.", cek="95-80", stim=S)
t.mc(2, "Bila t adalah jam setelah pukul 06.00, tinggi air h adalah …", ["h = 15t + 80", "h = 80t + 15", "h = 15t", "h = 95t"], "Awalnya (t = 0) 80 cm dan bertambah 15 cm tiap jam.", "Nilai saat t = 0 menjadi konstanta.", stim=S)
t.mc(3, "Dari tabel dibuat rumus h = 15t + 80 (t = jam setelah pukul 06.00), lalu dipakai untuk meramal tinggi air pukul 18.00. Mengapa ramalannya tidak dapat dipercaya?", ["Pasang surut naik-turun, tidak naik terus", "Rumusnya hanya berlaku untuk air tawar", "Data empat jam selalu salah ukur", "Garis lurus tidak bisa dihitung untuk t = 12"], "Air laut akan surut kembali setelah pasang tertinggi, sehingga pola lurus hanya berlaku pada selang pendek.", "Apa yang terjadi pada air laut beberapa jam setelah pasang?", stim=S)
t.mc(2, "Persamaan garis bergradien 3 yang melalui (2, 1) adalah …", ["y = 3x − 5", "y = 3x + 1", "y = 3x + 7", "y = 3x − 1"], "Titik (2, 1) harus memenuhi persamaan: 1 = 3(2) + c → c = −5.", "Masukkan titiknya untuk mencari c.")
t.mc(3, "Garis yang tegak lurus dengan y = 2x − 3 bergradien …", ["−1/2", "2", "1/2", "−2"], "Hasil kali gradien dua garis tegak lurus adalah −1: 2 × (−1/2) = −1.", "Bilangan apa yang dikali 2 menghasilkan −1?")
t.angka(2, "Berapa gradien garis 6x − 2y = 8?", 3, "", "−2y = −6x + 8 → y = 3x − 4, jadi gradiennya 3.", "Ubah ke bentuk y = mx + c.", cek="-6/-2")
t.angka(2, "Garis y = 3x − 12 memotong sumbu x di x = …", 4, "", "Di sumbu x nilai y = 0: 3x = 12 → x = 4.", "Berapa nilai y di sumbu x?", cek="12/3")
t.angka(3, "Titik (k, 7), (1, 3), dan (3, 11) terletak pada satu garis. Berapa nilai k?", 2, "", "Gradien (11 − 3)/(3 − 1) = 4. Lalu 7 − 3 = 4(k − 1) → k = 2.", "Gradien antara titik mana pun pada garis yang sama selalu sama.", cek="(7-3)/((11-3)/(3-1))+1")
t.urut(1, "Susun langkah mencari persamaan garis dari dua titik.", ["Hitung gradien dari kedua titik", "Tulis y = mx + c dengan m yang diperoleh", "Masukkan salah satu titik untuk mencari c", "Tulis persamaan lengkapnya", "Periksa dengan titik yang lain"], "c baru dapat dicari setelah gradien diketahui; titik kedua dipakai untuk memeriksa.", "Apa yang harus diketahui sebelum mencari c?")
t.sort(2, "Lima garis bergradien 4, −6, 1, −2, dan 3, sehingga kecuramannya (tanpa tanda) 4, 6, 1, 2, dan 3. Urutkan kecuraman itu dari yang paling landai.", [4, 6, 1, 2, 3], "Kecuraman dilihat dari jarak gradien ke nol: 1, 2, 3, 4, 6. Garis bergradien −6 paling curam.", "Tanda hanya menunjukkan arah, bukan kecuraman.")
S = "Dua kios es kelapa. Pendapatan per hari (ribu rupiah) terhadap banyak gelas x:\nKios Rini: y = 5x − 60 (sewa sudah dipotong)\nKios Joko: y = 4x − 20"
t.angka(2, "Berapa gelas minimal agar Kios Rini tidak rugi (y = 0)?", 12, "gelas", "5x − 60 = 0 → x = 12 gelas.", "Cari titik potong dengan sumbu x.", cek="60/5", stim=S)
t.angka(3, "Pada penjualan berapa gelas pendapatan kedua kios sama?", 40, "gelas", "5x − 60 = 4x − 20 → x = 40 gelas; keduanya 140 ribu rupiah.", "Samakan kedua persamaan.", cek="(60-20)/(5-4)", stim=S)
t.mc(2, "Apa arti −60 pada persamaan Kios Rini?", ["biaya sewa Rp60.000 meski tak ada penjualan", "harga segelas es kelapa Rp60.000", "harus menjual 60 gelas agar impas", "keuntungan tetap Rp60.000 per hari"], "Saat x = 0, y = −60: kios menanggung sewa 60 ribu rupiah.", "Hitung y saat x = 0.", stim=S)
for d, (x1, y1), (x2, y2) in [(1, (0, 0), (4, 12)), (1, (1, 2), (3, 12)), (2, (-2, 1), (2, -7))]:
    m = (y2 - y1) // (x2 - x1)
    t.angka(d, f"Sebuah tali layar digambar melalui titik ({n(x1)}, {n(y1)}) dan ({n(x2)}, {n(y2)}). Berapa gradiennya?", m, "", f"Selisih y {n(y2 - y1)} dibagi selisih x {n(x2 - x1)} memberi gradien {n(m)}.", "Kurangkan dengan urutan titik yang sama untuk y dan x.", cek=f"({y2}-({y1}))/({x2}-({x1}))")
t.mc(1, "Titik mana yang terletak pada garis y = 2x − 1?", ["(3, 5)", "(5, 3)", "(2, 5)", "(0, 1)"], "Untuk x = 3, y = 2(3) − 1 = 5.", "Masukkan x tiap titik, cocokkan y-nya.")
t.mc(2, "Tanjakan menuju mercusuar naik 6 m untuk jarak mendatar 40 m. Gradiennya …", pilih(0.15, 6.67, 0.34, 0.6), "Gradien = tegak : mendatar = 6 : 40 = 0,15, atau tanjakan 15%.", "Naiknya dibagi majunya.", cek="6/40")

# ---------------------------------------------------------------- statistika
t = M.topik(
    "statistika", 8, "Ukuran Pemusatan dan Penyebaran",
    "Tangkapan ikan naik-turun. Nelayan bertanya: 'Sebenarnya biasanya berapa?' Statistika punya tiga jawaban.",
    ("Rata-rata Bisa Menipu", "Satu data ekstrem dapat menarik rata-rata jauh dari kebanyakan data. Median lebih tahan."),
    "Analisis data: mean, median, modus, jangkauan, dan kuartil",
    dict(title="Satu Angka yang Mewakili",
         intro="Sembilan nelayan mendapat 10 kg, satu kapal besar mendapat 500 kg. Rata-ratanya 59 kg, padahal tak seorang pun mendapat sebanyak itu. Kapan rata-rata pantas dipercaya?",
         points=["Mean = jumlah data : banyak data. Peka terhadap data ekstrem.",
                 "Median = nilai tengah setelah data diurutkan. Bila banyak data genap, ambil rata-rata dua nilai tengah.",
                 "Modus = data yang paling sering muncul; bisa lebih dari satu atau tidak ada.",
                 "Jangkauan = data terbesar − data terkecil.",
                 "Kuartil membagi data terurut menjadi empat bagian; jangkauan interkuartil = Q₃ − Q₁ menggambarkan sebaran bagian tengah."],
         example="Data 4, 7, 7, 9, 13: mean 40 : 5 = 8, median 7, modus 7, jangkauan 13 − 4 = 9.",
         real_life="Nilai rapor, ukuran baju yang harus distok, dan waktu tempuh angkutan memakai ukuran pemusatan yang berbeda.",
         misconception="Mencari median tanpa mengurutkan data terlebih dulu. Nilai tengah hanya bermakna pada data terurut."))
t.mc(1, "Mean dari 6, 8, 9, 5, 12 adalah …", pilih(8, 9, 40, 7), "Jumlahnya 40, dibagi 5 data menjadi 8.", "Jumlahkan lalu bagi dengan banyaknya data.", cek="(6+8+9+5+12)/5")
t.mc(1, "Median dari 7, 3, 9, 4, 6 adalah …", pilih(6, 9, 5.8, 7), "Terurut: 3, 4, 6, 7, 9. Nilai tengahnya 6.", "Urutkan dulu dari kecil ke besar.", cek="sorted([7,3,9,4,6])[2]")
t.angka(1, "Berapa modus dari 36, 38, 37, 38, 40, 38, 37?", 38, "", "38 muncul tiga kali, paling sering dibanding yang lain.", "Cari data yang paling sering muncul.", cek="38")
t.angka(1, "Berapa jangkauan dari 12, 25, 9, 31, 18?", 22, "", "31 − 9 = 22, selisih data terbesar dan terkecil.", "Terbesar dikurangi terkecil.", cek="max([12,25,9,31,18])-min([12,25,9,31,18])")
t.angka(2, "Berapa median dari 14, 10, 18, 12, 20, 15?", 14.5, "", "Terurut: 10, 12, 14, 15, 18, 20. Dua nilai tengah 14 dan 15, rata-ratanya 14,5.", "Banyak data genap: ada dua nilai di tengah.", cek="(sorted([14,10,18,12,20,15])[2]+sorted([14,10,18,12,20,15])[3])/2")
t.tf(1, "Median selalu merupakan salah satu data.", False, "Bila banyak data genap, median adalah rata-rata dua nilai tengah dan bisa bukan data asli.", "Coba data 2, 4, 6, 8.")
t.tf(2, "Mengganti data terbesar dengan nilai yang jauh lebih besar tidak mengubah median.", True, "Median hanya bergantung pada posisi tengah. Data terbesar tetap di ujung kanan.", "Coba ubah 9 menjadi 900 pada 3, 5, 7, 8, 9.")
t.fill(1, "Data 5, 5, 8, 8, 9 memiliki ___ modus.", ["dua", "satu", "lima", "tidak ada"], "5 dan 8 sama-sama muncul dua kali, sehingga keduanya modus.", "Hitung frekuensi tiap nilai.")
t.match(1, "Pasangkan istilah dengan artinya.", [("mean", "jumlah data dibagi banyak data"), ("median", "nilai tengah data terurut"), ("modus", "data yang paling sering muncul"), ("jangkauan", "selisih data terbesar dan terkecil")], "Mean, median, dan modus adalah ukuran pemusatan; jangkauan adalah ukuran penyebaran.", "Mana yang memerlukan pengurutan? Mana yang memerlukan penghitungan frekuensi?")
t.classify(1, "Ukuran pemusatan atau penyebaran?", {"Pemusatan": ["mean", "median", "modus"], "Penyebaran": ["jangkauan", "jangkauan interkuartil"]}, "Pemusatan menjawab 'biasanya berapa'; penyebaran menjawab 'seberapa beragam'.", "Apakah ukuran itu menunjuk satu nilai wakil atau lebar sebaran?")
S = "Tangkapan 7 perahu hari ini (kg): 12, 15, 11, 14, 13, 12, 98."
t.angka(1, "Berapa kilogram mediannya?", 13, "kg", "Terurut: 11, 12, 12, 13, 14, 15, 98. Data keempat adalah 13 kg.", "Urutkan, lalu ambil data keempat.", cek="sorted([12,15,11,14,13,12,98])[3]", stim=S)
t.angka(2, "Berapa kilogram mean-nya?", 25, "kg", "Jumlahnya 175, dibagi 7 perahu = 25 kg.", "Jumlahkan ketujuh data.", cek="sum([12,15,11,14,13,12,98])/7", stim=S)
t.mc(3, "Nilai mana yang lebih menggambarkan hasil perahu pada umumnya, dan mengapa?", ["Median, sebab 98 kg menarik mean ke atas", "Mean, sebab memakai semua data", "Mean, sebab nilainya lebih besar", "Median, sebab lebih mudah dihitung"], "Enam dari tujuh perahu mendapat 11–15 kg. Mean 25 kg tidak menggambarkan satu pun dari mereka karena ada data ekstrem 98.", "Berapa perahu yang hasilnya mendekati 25 kg?", stim=S)
t.mc(3, "Bila perahu ber-98 kg dikeluarkan dari data, mean menjadi sekitar …", pilih(12.83, 25, 29.17, 14.67, f=lambda x: n(x) + " kg"), "175 − 98 = 77, dibagi 6 = 12,83 kg.", "Pembaginya juga berubah.", cek="round(77/6,2)", stim=S)
S = "Nilai ulangan dua kelompok belajar\nTim Raka | 70, 72, 74, 76, 78\nTim Bima | 50, 60, 74, 88, 98"
t.mc(2, "Apa yang sama dari kedua kelompok?", ["mean dan median", "jangkauan dan modus", "median dan jangkauan", "nilai tertinggi"], "Keduanya berjumlah 370 sehingga mean 74, dan mediannya 74. Jangkauannya 8 dan 48, berbeda jauh.", "Hitung mean, median, dan jangkauan tiap tim.", stim=S)
t.tf(2, "Kemampuan anggota Tim Raka lebih merata daripada Tim Bima.", True, "Jangkauan Tim Raka 8, sedangkan Tim Bima 48. Jangkauan kecil berarti nilai berdekatan.", "Bandingkan jangkauannya.", stim=S)
t.angka(3, "Anggota keenam masuk Tim Raka dan mean tim menjadi 75. Berapa nilai anggota itu?", 80, "", "Jumlah baru 6 × 75 = 450. Jumlah lama 370. Nilainya 450 − 370 = 80.", "Bandingkan jumlah nilai sebelum dan sesudah.", cek="6*75-(70+72+74+76+78)", stim=S)
S = "Ukuran sandal yang terjual sepekan di kios pantai\nUkuran | Pasang\n37 | 4\n38 | 9\n39 | 14\n40 | 8\n41 | 5"
t.mc(2, "Untuk menentukan ukuran yang paling banyak distok, penjual sebaiknya memakai …", ["modus", "mean", "jangkauan", "median"], "Modus menunjukkan ukuran yang paling sering dibeli, yaitu 39. Mean ukuran sandal bisa 39,03 yang tak bisa dijual.", "Ukuran mana yang paling sering dibeli?", stim=S)
t.angka(2, "Berapa pasang sandal terjual sepekan itu?", 40, "pasang", "4 + 9 + 14 + 8 + 5 = 40 pasang.", "Jumlahkan kolom frekuensi, bukan kolom ukuran.", cek="4+9+14+8+5", stim=S)
t.mc(3, "Median ukuran sandal yang terjual adalah …", pilih(39, 14, 38, 40), "Ada 40 data; data ke-20 dan ke-21 berada pada ukuran 39 (data ke-14 sampai ke-27).", "Jumlahkan frekuensi berurutan sampai mencapai data ke-20 dan ke-21.", cek="39", stim=S)
t.angka(2, "Mean nilai 4 ulangan Naya 82. Berapa nilai ulangan kelima agar mean-nya menjadi 84?", 92, "", "Jumlah yang diperlukan 5 × 84 = 420, jumlah sekarang 328. 420 − 328 = 92.", "Hitung jumlah nilai, bukan rata-rata dari rata-rata.", cek="5*84-4*82")
t.angka(3, "Data terurut 3, 5, 6, 8, 10, 13, 15. Berapa jangkauan interkuartilnya?", 8, "", "Median 8. Q₁ = median 3, 5, 6 = 5. Q₃ = median 10, 13, 15 = 13. Jadi 13 − 5 = 8.", "Cari median dari separuh bawah dan separuh atas.", cek="13-5")
t.urut(1, "Susun langkah mencari median.", ["Kumpulkan semua data", "Urutkan dari terkecil ke terbesar", "Tentukan posisi tengah", "Ambil nilai tengah atau rata-rata dua nilai tengah"], "Posisi tengah hanya bermakna setelah data diurutkan.", "Langkah yang paling sering dilupakan ada di urutan kedua.")
t.sort(1, "Urutkan waktu melaut (menit) agar mediannya mudah dicari.", [95, 60, 120, 75, 88], "Terurut 60, 75, 88, 95, 120 sehingga mediannya 88 menit.", "Dari yang tercepat ke yang terlama.")
for d, q, data, u in [
    (1, "Empat hari ini Raka memungut 5, 9, 6, dan 8 kantong sampah pantai. Berapa mean per hari?", [5, 9, 6, 8], "kantong"),
    (2, "Kedalaman laut di enam titik adalah 14, 18, 21, 17, 20, dan 18 meter. Berapa mean kedalamannya?", [14, 18, 21, 17, 20, 18], "m")]:
    h = sum(data) / len(data)
    h = int(h) if h == int(h) else h
    t.angka(d, q, h, u, f"Jumlahnya {sum(data)}, dibagi {len(data)} data menjadi {n(h)} {u}.", "Jumlahkan semua data lebih dulu.", cek=f"({'+'.join(map(str, data))})/{len(data)}")
t.mc(3, "Mean tinggi 12 siswa putra 160 cm dan mean 8 siswa putri 155 cm. Mean tinggi seluruhnya …", pilih(158, 157.5, 157, 159, f=lambda x: n(x) + " cm"), "(12 × 160 + 8 × 155) : 20 = (1.920 + 1.240) : 20 = 158 cm. Kelompok yang lebih besar berpengaruh lebih banyak.", "Jangan merata-rata dua mean langsung; banyak anggotanya berbeda.", cek="(12*160+8*155)/20")
t.mc(2, "Setiap nilai dalam data ditambah 5. Apa yang terjadi?", ["Mean bertambah 5, jangkauan tetap", "Mean dan jangkauan bertambah 5", "Mean tetap, jangkauan bertambah 5", "Mean dan jangkauan tetap"], "Semua data bergeser sama jauh, jadi pusatnya ikut bergeser tetapi jarak antardata tetap.", "Coba pada data 2, 4, 9.")
t.mc(2, "Pernyataan 'mean uang saku siswa Rp15.000' berarti …", ["bila dibagi rata, tiap siswa mendapat Rp15.000", "sebagian besar siswa mendapat tepat Rp15.000", "uang saku terbanyak adalah Rp15.000", "separuh siswa mendapat di bawah Rp15.000"], "Mean adalah nilai bila jumlah seluruhnya dibagi sama rata; tidak menjamin ada yang mendapat tepat sebanyak itu.", "Ingat cara menghitungnya: jumlah dibagi banyak data.")
t.mc(2, "Data 8, x, 11, 13 terurut naik dan mediannya 10,5. Nilai x adalah …", pilih(10, 9, 10.5, 9.5), "Median = (x + 11)/2 = 10,5 → x + 11 = 21 → x = 10.", "Ada empat data; median adalah rata-rata data kedua dan ketiga.", cek="2*10.5-11")


# =========================================================== KELAS 9 ===========================================
# ---------------------------------------------------------------- spldv
t = M.topik(
    "spldv", 9, "Sistem Persamaan Linear Dua Variabel",
    "Dua nota belanja, dua harga yang hilang. Panitia pameran Kota Tunas butuh jawabannya sebelum sore.",
    ("Dua Petunjuk", "Untuk menemukan dua bilangan yang belum diketahui, umumnya diperlukan dua persamaan yang berbeda."),
    "Aljabar: memodelkan dan menyelesaikan sistem persamaan linear dua variabel",
    dict(title="Dua Petunjuk, Dua Jawaban",
         intro="Nota pertama: 2 kaus dan 1 topi. Nota kedua: 1 kaus dan 1 topi. Harga satuannya tidak tertulis, tetapi selisih kedua nota sudah membocorkan harga kaus.",
         points=["SPLDV terdiri atas dua persamaan linear dengan dua variabel yang sama; penyelesaiannya pasangan (x, y) yang memenuhi keduanya.",
                 "Metode grafik: gambar kedua garis, titik potongnya adalah penyelesaian.",
                 "Metode substitusi: nyatakan satu variabel, lalu masukkan ke persamaan lain.",
                 "Metode eliminasi: samakan koefisien satu variabel, lalu jumlahkan atau kurangkan kedua persamaan.",
                 "Garis sejajar berarti tidak ada penyelesaian; garis berimpit berarti tak hingga banyak penyelesaian."],
         example="x + y = 10 dan x − y = 4. Jumlahkan: 2x = 14, jadi x = 7 dan y = 3.",
         real_life="Menentukan harga satuan dari dua nota, membandingkan tarif, dan mencampur dua bahan dengan takaran tertentu.",
         misconception="Berhenti setelah menemukan satu variabel, atau tidak memeriksa jawaban ke kedua persamaan."))
t.mc(1, "Penyelesaian dari x + y = 9 dan x − y = 3 adalah …", ["(6, 3)", "(3, 6)", "(9, 3)", "(5, 4)"], "Jumlahkan: 2x = 12 → x = 6, lalu y = 3.", "Apa yang terjadi pada y bila kedua persamaan dijumlahkan?")
t.tf(1, "(2, 5) adalah penyelesaian dari 3x + y = 11 dan x + 2y = 12.", True, "3(2) + 5 = 11 dan 2 + 2(5) = 12, keduanya terpenuhi.", "Masukkan ke KEDUA persamaan.")
t.tf(2, "(4, 1) adalah penyelesaian dari x + y = 5 dan 2x − y = 9.", False, "4 + 1 = 5 benar, tetapi 2(4) − 1 = 7, bukan 9. Penyelesaian harus memenuhi keduanya.", "Jangan berhenti di persamaan pertama.")
t.angka(1, "Diketahui y = 2x dan x + y = 18. Berapa nilai x?", 6, "", "x + 2x = 18 → 3x = 18 → x = 6.", "Ganti y dengan 2x.", cek="18/3")
t.angka(2, "Diketahui 2x + 3y = 16 dan x = y + 3. Berapa nilai y?", 2, "", "2(y + 3) + 3y = 16 → 5y = 10 → y = 2.", "Substitusikan x ke persamaan pertama.", cek="(16-6)/5")
t.angka(2, "Diketahui 3x + 2y = 19 dan 3x − y = 4. Berapa nilai y?", 5, "", "Kurangkan: 3y = 15 → y = 5, lalu x = 3.", "Koefisien x sudah sama; apa langkah tercepat?", cek="(19-4)/3")
t.fill(1, "Dua garis yang sejajar dan berbeda menunjukkan SPLDV dengan ___ penyelesaian.", ["nol", "satu", "dua", "tak hingga"], "Garis sejajar tidak pernah berpotongan, sehingga tidak ada titik yang memenuhi keduanya.", "Di mana kedua garis itu bertemu?")
t.match(2, "Pasangkan keadaan grafik dengan banyak penyelesaian SPLDV.", [("berpotongan di satu titik", "tepat satu"), ("sejajar", "tidak ada"), ("berimpit", "tak hingga banyak")], "Penyelesaian adalah titik persekutuan kedua garis.", "Hitung titik yang dimiliki bersama.")
t.classify(3, "Berapa penyelesaian SPLDV ini?", {"Tepat satu": ["x + y = 5 dan x − y = 1", "y = 2x dan y = 3x + 1"], "Tidak ada": ["x + y = 5 dan x + y = 8", "y = 2x + 1 dan y = 2x − 4"], "Tak hingga": ["x + y = 5 dan 2x + 2y = 10", "y = x − 2 dan 3y = 3x − 6"]}, "Gradien berbeda → satu; gradien sama, konstanta berbeda → tidak ada; persamaan yang satu kelipatan yang lain → tak hingga.", "Ubah ke bentuk y = mx + c lalu bandingkan m dan c.")
S = "Nota kaus panitia pameran\nNota 1: 2 kaus dan 3 topi, Rp210.000\nNota 2: 2 kaus dan 1 topi, Rp150.000"
t.angka(1, "Berapa rupiah harga satu topi?", 30000, "rupiah", "Selisih nota hanya 2 topi: 210.000 − 150.000 = 60.000, jadi satu topi 30.000 rupiah.", "Apa bedanya kedua nota itu?", cek="(210000-150000)/2", stim=S)
t.mc(2, "Harga satu kaus adalah …", pilih(60000, 75000, 30000, 120000, f=rp), "2 kaus = 150.000 − 30.000 = 120.000, jadi satu kaus Rp60.000.", "Pakai harga topi pada Nota 2.", cek="(150000-(210000-150000)/2)/2", stim=S)
t.mc(3, "Dengan uang Rp500.000 panitia ingin membeli 6 kaus dan topi sebanyak mungkin. Berapa topi yang bisa dibeli?", pilih(4, 5, 16, 8, f=lambda x: n(x) + " topi"), "6 kaus = 360.000. Sisa 140.000 : 30.000 = 4,67, jadi 4 topi.", "Kurangi biaya kaus dulu, lalu bulatkan sesuai kenyataan.", cek="(500000-6*60000)//30000", stim=S)
S = "Tempat parkir pameran memuat 40 kendaraan, terdiri atas motor (2 roda) dan mobil (4 roda). Jumlah rodanya 104."
t.mc(2, "Bila a banyak motor dan b banyak mobil, modelnya adalah …", ["a + b = 40 dan 2a + 4b = 104", "a + b = 104 dan 2a + 4b = 40", "a + b = 40 dan 4a + 2b = 104", "2a + b = 40 dan a + 4b = 104"], "Persamaan pertama menghitung kendaraan, persamaan kedua menghitung roda.", "Satu persamaan untuk banyak kendaraan, satu untuk banyak roda.", stim=S)
t.angka(2, "Berapa banyak mobil di tempat parkir itu?", 12, "mobil", "Bila semuanya motor, rodanya 80. Kelebihan 24 roda berasal dari mobil, masing-masing 2: 24 : 2 = 12 mobil.", "Andaikan semuanya motor, berapa roda yang kurang?", cek="(104-2*40)/2", stim=S)
t.angka(3, "Tarif parkir motor Rp2.000 dan mobil Rp5.000. Berapa rupiah pendapatannya?", 116000, "rupiah", "Motor 28 × 2.000 = 56.000 dan mobil 12 × 5.000 = 60.000. Jumlahnya 116.000 rupiah.", "Tentukan banyak motor dan mobil dulu.", cek="28*2000+12*5000", stim=S)
S = "Dua jasa cetak poster\nCetak Cepat: y = 2x + 30\nCetak Hemat: y = 3x + 10\n(x = banyak poster, y = biaya dalam ribu rupiah)"
t.angka(2, "Pada berapa poster kedua jasa sama biayanya?", 20, "poster", "2x + 30 = 3x + 10 → x = 20 poster, biayanya 70 ribu rupiah.", "Samakan kedua nilai y.", cek="(30-10)/(3-2)", stim=S)
t.mc(3, "Panitia mencetak 35 poster. Pilihan yang tepat …", ["Cetak Cepat, lebih murah Rp15.000", "Cetak Hemat, lebih murah Rp15.000", "Cetak Cepat, lebih murah Rp20.000", "Sama saja biayanya"], "Cepat: 2(35) + 30 = 100. Hemat: 3(35) + 10 = 115. Selisih 15 ribu rupiah.", "Hitung kedua biaya untuk x = 35.", stim=S)
t.tf(2, "Untuk 10 poster, Cetak Hemat lebih murah.", True, "Hemat: 40 ribu; Cepat: 50 ribu. Di bawah 20 poster, biaya awal yang kecil lebih menentukan.", "Hitung keduanya untuk x = 10.", stim=S)
t.mc(2, "Jumlah dua bilangan 50 dan selisihnya 14. Bilangan yang lebih besar adalah …", pilih(32, 18, 36, 64), "(50 + 14) : 2 = 32, dan bilangan lainnya 18.", "Jumlah ditambah selisih sama dengan dua kali bilangan yang besar.", cek="(50+14)/2")
t.angka(3, "Enam tahun lalu umur ayah 5 kali umur Bima. Sekarang jumlah umur mereka 54 tahun. Berapa umur Bima sekarang?", 13, "tahun", "Enam tahun lalu jumlahnya 42 = 6 bagian, jadi umur Bima saat itu 7 dan sekarang 13 tahun.", "Hitung jumlah umur mereka enam tahun lalu.", cek="(54-12)/6+6")
t.urut(1, "Susun langkah eliminasi untuk 2x + y = 7 dan x + y = 4.", ["Tulis kedua persamaan bersusun", "Kurangkan agar y hilang", "Peroleh x = 3", "Masukkan x = 3 ke x + y = 4", "Peroleh y = 1"], "Koefisien y sudah sama sehingga bisa langsung dikurangkan, lalu nilai x disubstitusikan.", "Variabel mana yang koefisiennya sudah sama?")
t.sort(1, "Penyelesaian lima SPLDV memiliki nilai x: 5, −1, 8, 2, −6. Urutkan dari yang terkecil.", [5, -1, 8, 2, -6], "Pada garis bilangan: −6, −1, 2, 5, 8.", "Mulai dari bilangan negatif.")
S = "Kebun atap memakai pupuk cair: jenis A berkadar 20%, jenis B berkadar 50%. Diperlukan 30 liter campuran berkadar 30%."
t.mc(3, "Berapa liter jenis A dan B yang dicampur?", ["A 20 liter, B 10 liter", "A 10 liter, B 20 liter", "A 15 liter, B 15 liter", "A 25 liter, B 5 liter"], "a + b = 30 dan 0,2a + 0,5b = 9. Dari situ 0,3b = 3 → b = 10 dan a = 20.", "Zat pupuknya 30% × 30 liter. Campuran lebih dekat ke kadar yang mana?", stim=S)
t.mc(1, "Untuk mengeliminasi x dari 2x + 3y = 8 dan 4x − y = 2, langkah yang tepat adalah …", ["persamaan pertama dikali 2, lalu dikurangkan", "persamaan kedua dikali 2, lalu dijumlahkan", "kedua persamaan langsung dijumlahkan", "persamaan pertama dikali 4, lalu dikurangkan"], "2x × 2 = 4x, sama dengan koefisien x pada persamaan kedua sehingga bisa dihilangkan.", "Samakan dulu koefisien x.")
t.mc(1, "Bentuk y dari persamaan 3x + y = 10 adalah …", ["y = 10 − 3x", "y = 3x − 10", "y = 10 + 3x", "y = 3x + 10"], "Kurangi kedua ruas dengan 3x sehingga y = 10 − 3x.", "Pindahkan suku x dengan mengurangkannya dari kedua ruas.")
for d, q, a1, b1, c1, a2, b2, c2, u, p1, p2 in [
    (2, "Harga 3 jeruk dan 2 apel Rp19.000; 1 jeruk dan 2 apel Rp13.000. Berapa rupiah harga satu apel?", 3, 2, 19000, 1, 2, 13000, "rupiah", "satu jeruk", "satu apel"),
    (2, "Tiket pameran: 2 dewasa dan 3 anak Rp70.000; 1 dewasa dan 3 anak Rp50.000. Berapa rupiah tiket satu anak?", 2, 3, 70000, 1, 3, 50000, "rupiah", "tiket dewasa", "tiket anak"),
    (3, "Tiga tukang dan dua pembantu dibayar Rp680.000 sehari; dua tukang dan tiga pembantu Rp620.000. Berapa rupiah upah seorang pembantu?", 3, 2, 680000, 2, 3, 620000, "rupiah", "upah tukang", "upah pembantu")]:
    D = a1 * b2 - a2 * b1
    x, y = (c1 * b2 - c2 * b1) // D, (a1 * c2 - a2 * c1) // D
    assert a1 * x + b1 * y == c1 and a2 * x + b2 * y == c2
    t.angka(d, q, y, u, f"Dari kedua persamaan diperoleh {p1} {n(x)} dan {p2} {n(y)} rupiah. Periksa: {a1} × {n(x)} + {b1} × {n(y)} = {n(c1)}.", "Hilangkan dulu variabel yang tidak ditanyakan atau yang koefisiennya mudah disamakan.", cek=f"({a1}*{c2}-{a2}*{c1})/({a1}*{b2}-{a2}*{b1})")
t.mc(3, "SPLDV 2x + ay = 6 dan 4x + 6y = 5 tidak punya penyelesaian bila a = …", pilih(3, 6, 2, -3), "Koefisien persamaan pertama harus separuh persamaan kedua: a = 6 : 2 = 3. Karena 6 bukan separuh dari 5, garisnya sejajar.", "Kapan dua garis sejajar?", cek="6/2")
t.angka(1, "Diketahui x = 4 pada persamaan 5x − 2y = 6. Berapa nilai y?", 7, "", "5(4) − 2y = 6 → 2y = 14 → y = 7.", "Masukkan nilai x lebih dulu.", cek="(5*4-6)/2")

# ---------------------------------------------------------------- bangun ruang
t = M.topik(
    "bangun_ruang", 9, "Bangun Ruang dan Lingkaran",
    "Pabrik minuman ingin kemasan yang hemat bahan. Volume sama, luas permukaannya bisa jauh berbeda.",
    ("Kerucut dan Tabung", "Volume kerucut tepat sepertiga volume tabung yang alas dan tingginya sama."),
    "Geometri & pengukuran: luas permukaan dan volume bangun ruang serta lingkaran",
    dict(title="Isi Banyak, Bungkus Sedikit",
         intro="Dua kaleng sama-sama memuat satu liter, tetapi yang satu memakai lebih banyak pelat. Mengapa pabrik tidak asal membuat bentuk?",
         points=["Lingkaran: keliling 2πr dan luas πr². Busur dan juring adalah bagian sebesar sudut/360° dari keduanya.",
                 "Volume prisma dan tabung = luas alas × tinggi. Volume limas dan kerucut = ⅓ × luas alas × tinggi.",
                 "Volume bola = 4/3 πr³ dan luas permukaannya 4πr².",
                 "Luas permukaan tabung tertutup = 2πr(r + t). Luas permukaan kerucut = πr(r + s), dengan s garis pelukis.",
                 "Bila semua ukuran dikali k, luas permukaan menjadi k² kali dan volume k³ kali."],
         example="Tabung r = 7 cm, t = 10 cm, π = 22/7: V = 22/7 × 49 × 10 = 1.540 cm³.",
         real_life="Menghitung isi galon, bahan tenda, cat tangki air, dan ukuran kardus kemasan.",
         misconception="Memakai diameter sebagai jari-jari. Diameter 14 cm berarti jari-jarinya 7 cm."))
t.mc(1, "Volume balok 8 cm × 5 cm × 4 cm adalah …", pilih(160, 17, 184, 80, f=lambda x: n(x) + " cm³"), "Volume = p × l × t = 8 × 5 × 4 = 160 cm³.", "Luas alas dikali tinggi.", cek="8*5*4")
t.mc(1, "Luas lingkaran berdiameter 14 cm (π = 22/7) adalah …", pilih(154, 616, 44, 88, f=lambda x: n(x) + " cm²"), "Jari-jarinya 7 cm: 22/7 × 7 × 7 = 154 cm².", "Diameter dibagi dua terlebih dahulu.", cek="22/7*7**2")
t.angka(1, "Berapa sentimeter keliling lingkaran berjari-jari 10 cm? (π = 3,14)", 62.8, "cm", "Keliling = 2πr = 2 × 3,14 × 10 = 62,8 cm.", "Pakai rumus keliling, bukan rumus luas.", cek="2*3.14*10")
t.angka(2, "Berapa cm³ volume tabung berjari-jari 7 cm dan tinggi 20 cm? (π = 22/7)", 3080, "cm³", "22/7 × 49 × 20 = 154 × 20 = 3.080 cm³.", "Cari luas alasnya dulu.", cek="22/7*49*20")
t.angka(2, "Berapa cm³ volume kerucut berjari-jari 6 cm dan tinggi 10 cm? (π = 3,14)", 376.8, "cm³", "⅓ × 3,14 × 36 × 10 = 376,8 cm³.", "Volume kerucut sepertiga volume tabungnya.", cek="3.14*36*10/3")
t.tf(1, "Volume limas adalah sepertiga volume prisma yang alas dan tingginya sama.", True, "Tiga limas seperti itu tepat mengisi satu prisma, sehingga V limas = ⅓ × luas alas × tinggi.", "Ingat percobaan menuang pasir dari limas ke prisma.")
t.tf(2, "Bila rusuk kubus digandakan, volumenya menjadi dua kali semula.", False, "Volumenya 2³ = 8 kali semula, karena panjang, lebar, dan tinggi sama-sama digandakan.", "Bandingkan kubus rusuk 1 dan rusuk 2.")
t.fill(1, "Tabung memiliki ___ rusuk lengkung.", ["2", "0", "3", "1"], "Rusuk lengkung tabung adalah tepi lingkaran alas dan tepi lingkaran tutupnya.", "Rusuk adalah pertemuan dua sisi. Di mana sisi datar bertemu sisi lengkung?")
t.match(1, "Pasangkan bangun dengan rumus volumenya.", [("tabung", "πr²t"), ("kerucut", "⅓πr²t"), ("bola", "4/3 πr³"), ("kubus", "s³")], "Bangun beralas sama ke atas: luas alas × tinggi; yang meruncing sepertiganya.", "Bangun mana yang meruncing ke satu titik?")
t.classify(1, "Bersisi datar semua atau punya sisi lengkung?", {"Sisi datar semua": ["prisma segitiga", "limas segi empat", "balok"], "Punya sisi lengkung": ["kerucut", "tabung", "bola"]}, "Selimut tabung dan kerucut serta permukaan bola melengkung; prisma dan limas dibatasi segi banyak datar.", "Bisakah benda itu menggelinding?")
S = "Kaleng minuman (tertutup, bentuk tabung), π = 3,14\nKaleng | Jari-jari (cm) | Tinggi (cm)\nA | 5 | 4\nB | 2 | 25"
t.angka(2, "Berapa cm³ volume masing-masing kaleng? (keduanya sama)", 314, "cm³", "A: 3,14 × 25 × 4 = 314. B: 3,14 × 4 × 25 = 314 cm³.", "πr²t untuk salah satu kaleng saja sudah cukup.", cek="3.14*5**2*4", stim=S)
t.mc(3, "Kaleng mana yang lebih hemat pelat, dan berapa selisih luasnya?", ["A, selisih 56,52 cm²", "B, selisih 56,52 cm²", "A, selisih 28,26 cm²", "Sama, karena volumenya sama"], "Luas = 2πr(r + t). A: 2 × 3,14 × 5 × 9 = 282,6. B: 2 × 3,14 × 2 × 27 = 339,12. Selisih 56,52 cm².", "Hitung 2πr(r + t) untuk keduanya.", stim=S)
t.tf(3, "Dua benda bervolume sama pasti memerlukan bahan pembungkus yang sama banyak.", False, "Kaleng A dan B sama-sama 314 cm³, tetapi luas permukaannya berbeda. Bentuk yang terlalu pipih atau terlalu jangkung boros bahan.", "Lihat perbandingan kaleng A dan B.", stim=S)
S = "Tandon air rumah susun berbentuk tabung, diameter 1,4 m dan tinggi 2 m. π = 22/7. 1 m³ = 1.000 liter."
t.angka(2, "Berapa liter air saat tandon penuh?", 3080, "liter", "r = 0,7 m. V = 22/7 × 0,49 × 2 = 3,08 m³ = 3.080 liter.", "Ubah diameter ke jari-jari, hitung m³, lalu ubah ke liter.", cek="22/7*0.7**2*2*1000", stim=S)
t.mc(3, "Bila 28 keluarga memakai rata-rata 220 liter per hari, tandon penuh cukup untuk …", ["setengah hari", "satu hari", "dua hari", "lima hari"], "Kebutuhan 28 × 220 = 6.160 liter per hari. 3.080 : 6.160 = 0,5 hari.", "Hitung kebutuhan total per hari lalu bandingkan dengan isi tandon.", stim=S)
t.mc(3, "Selimut (sisi tegak) tandon akan dicat. Luasnya adalah …", pilih(8.8, 11.88, 4.4, 17.6, f=lambda x: n(x) + " m²"), "Luas selimut = 2πrt = 2 × 22/7 × 0,7 × 2 = 8,8 m².", "Selimut tabung bila dibuka menjadi persegi panjang.", cek="2*22/7*0.7*2", stim=S)
t.mc(2, "Luas permukaan kubus dengan rusuk 6 cm adalah …", pilih(216, 144, 36, 72, f=lambda x: n(x) + " cm²"), "6 sisi × 36 cm² = 216 cm².", "Berapa banyak sisi persegi pada kubus?", cek="6*6**2")
t.angka(3, "Kerucut berjari-jari 5 cm dan tinggi 12 cm. Berapa cm² luas selimutnya? (π = 3,14)", 204.1, "cm²", "Garis pelukis s = √(25 + 144) = 13. Luas πrs = 3,14 × 5 × 13 = 204,1 cm².", "Cari garis pelukisnya dengan Pythagoras.", cek="3.14*5*sqrt(5**2+12**2)")
t.angka(2, "Berapa cm³ volume bola berjari-jari 3 cm? (π = 3,14)", 113.04, "cm³", "4/3 × 3,14 × 27 = 113,04 cm³.", "Pangkatkan tiga jari-jarinya dulu.", cek="4/3*3.14*27")
t.angka(2, "Juring dengan sudut 72° pada lingkaran berjari-jari 10 cm luasnya berapa cm²? (π = 3,14)", 62.8, "cm²", "72/360 = 1/5. Luas lingkaran 314, jadi 314 : 5 = 62,8 cm².", "72° itu berapa bagian dari lingkaran penuh?", cek="72/360*3.14*100")
t.mc(3, "Bola diperbesar sehingga jari-jarinya 3 kali semula. Bahan pelapisnya menjadi …", pilih(9, 27, 3, 6, f=lambda x: n(x) + " kali semula"), "Pelapis berkaitan dengan luas permukaan, 4πr², sehingga menjadi 3² = 9 kali. Volumenya yang 27 kali.", "Pelapis itu luas atau volume?", cek="3**2")
S = "Kardus berukuran 30 cm × 20 cm × 24 cm akan diisi kaleng berdiameter 10 cm dan tinggi 12 cm yang berdiri tegak."
t.angka(2, "Berapa kaleng yang muat?", 12, "kaleng", "Alas: 3 × 2 = 6 kaleng. Tinggi: 24 : 12 = 2 lapis. Jumlah 6 × 2 = 12 kaleng.", "Hitung satu lapis dulu, lalu banyak lapisnya.", cek="(30//10)*(20//10)*(24//12)", stim=S)
t.mc(3, "Kira-kira berapa persen ruang kardus yang terisi kaleng? (π = 3,14)", ["78,5%", "100%", "50%", "62,8%"], "12 × 3,14 × 25 × 12 = 11.304 cm³ dari 14.400 cm³ = 78,5%. Sisanya celah di antara kaleng.", "Bandingkan volume semua kaleng dengan volume kardus.", cek="12*3.14*25*12/14400*100", stim=S)
t.urut(3, "Bola, kerucut, dan tabung sama-sama berjari-jari 3 cm. Tinggi kerucut dan tabung 6 cm. Urutkan dari volume terkecil.", ["kerucut", "bola", "tabung"], "Kerucut ⅓π(9)(6) = 18π; bola 4/3 π(27) = 36π; tabung π(9)(6) = 54π. Rasionya 1 : 2 : 3.", "Hitung ketiga volumenya dan biarkan π apa adanya, lalu bandingkan angka di depannya.")
t.sort(1, "Volume lima kemasan (cm³). Urutkan dari yang terbesar.", [330, 250, 600, 180, 450], "Dari terbesar: 600, 450, 330, 250, 180.", "Bandingkan angka ratusannya.", desc=True)
t.mc(1, "Jaring-jaring tabung tertutup terdiri atas …", ["dua lingkaran dan satu persegi panjang", "satu lingkaran dan satu juring", "dua lingkaran dan satu segitiga", "satu lingkaran dan dua persegi panjang"], "Selimut tabung dibuka menjadi persegi panjang; alas dan tutupnya lingkaran.", "Bayangkan label kaleng digunting lurus lalu dibuka.")
for d, q, V, ek, u, ex in [
    (1, "Prisma segitiga beralas segitiga siku-siku 6 cm dan 8 cm, tinggi prisma 15 cm. Berapa cm³ volumenya?", 360, "6*8/2*15", "cm³", "Luas alas 6 × 8 : 2 = 24 cm². Volume 24 × 15 = 360 cm³."),
    (1, "Limas beralas persegi sisi 9 cm dan tinggi 10 cm. Berapa cm³ volumenya?", 270, "9*9*10/3", "cm³", "Volume limas ⅓ × luas alas × tinggi = ⅓ × 81 × 10 = 270 cm³."),
    (2, "Akuarium 50 cm × 30 cm × 40 cm terisi air tiga perempatnya. Berapa liter airnya?", 45, "50*30*40*0.75/1000", "liter", "Volume 60.000 cm³ = 60 liter. Tiga perempatnya 45 liter.")]:
    t.angka(d, q, V, u, ex, "Tentukan luas alasnya dulu, dan perhatikan satuan yang diminta.", cek=ek)
t.mc(2, "Dua belas tumpeng mini berbentuk kerucut dibuat dari nasi satu cetakan tabung dengan jari-jari dan tinggi yang sama dengan kerucutnya. Berapa kali cetakan tabung harus diisi?", pilih(4, 12, 36, 6, f=lambda x: n(x) + " kali"), "Satu tabung cukup untuk 3 kerucut, jadi 12 : 3 = 4 kali.", "Berapa kerucut yang bisa diisi oleh satu tabung?", cek="12/3")
S = "Topi pesta dibuat dari juring karton: jari-jari juring 21 cm (menjadi garis pelukis), jari-jari alas topi 7 cm. π = 22/7."
t.angka(3, "Berapa cm² karton untuk satu topi (tanpa alas dan tanpa sambungan)?", 462, "cm²", "Selimut kerucut πrs = 22/7 × 7 × 21 = 462 cm².", "Topi tidak punya alas, jadi hanya selimutnya.", cek="22/7*7*21", stim=S)
t.mc(3, "Berapa derajat sudut juring karton itu?", pilih(120, 90, 60, 180, f=lambda x: n(x) + "°"), "Busur juring = keliling alas. Rasio 7 : 21 = 1/3 putaran, yaitu 120°.", "Panjang busur juring sama dengan keliling alas topi.", cek="7/21*360", stim=S)

# ---------------------------------------------------------------- transformasi
t = M.topik(
    "transformasi", 9, "Transformasi Geometri",
    "Mural taman kota harus simetris. Satu motif cukup digeser, dicerminkan, dan diputar.",
    ("Rahasia Batik", "Banyak motif batik dibuat dengan mengulang satu pola lewat pergeseran, pencerminan, dan perputaran."),
    "Geometri: translasi, refleksi, rotasi, dan dilatasi pada bidang koordinat",
    dict(title="Geser, Cermin, Putar, Ubah Ukuran",
         intro="Dinding taman sepanjang 20 meter tidak dilukis motif demi motif. Satu motif disalin dengan aturan, dan aturan itu bisa ditulis dengan koordinat.",
         points=["Translasi (a, b): (x, y) → (x + a, y + b).",
                 "Refleksi: terhadap sumbu x (x, −y); sumbu y (−x, y); garis y = x (y, x); garis x = k (2k − x, y).",
                 "Rotasi berpusat O: 90° berlawanan arah jarum jam (−y, x); 180° (−x, −y); 270° berlawanan arah (y, −x).",
                 "Dilatasi berpusat O dengan faktor k: (kx, ky). Bentuk tetap, ukuran berubah.",
                 "Translasi, refleksi, dan rotasi menghasilkan bangun kongruen; dilatasi (k ≠ ±1) menghasilkan bangun sebangun."],
         example="Titik (3, 1) dicerminkan terhadap sumbu y menjadi (−3, 1), lalu digeser (5, 2) menjadi (2, 3).",
         real_life="Motif ubin dan batik, animasi game, serta fitur putar dan perbesar foto.",
         misconception="Refleksi terhadap sumbu x mengubah y, bukan x. Sumbu cerminnya tetap diam."))
t.mc(1, "Bayangan titik (4, −2) oleh translasi (−3, 5) adalah …", ["(1, 3)", "(7, 3)", "(1, −7)", "(−1, 3)"], "4 + (−3) = 1 dan −2 + 5 = 3.", "Jumlahkan komponen yang sejenis.")
t.mc(1, "Bayangan titik (5, 3) oleh refleksi terhadap sumbu x adalah …", ["(5, −3)", "(−5, 3)", "(3, 5)", "(−5, −3)"], "Cerminnya sumbu x, jadi posisi mendatar tetap dan y berubah tanda.", "Koordinat mana yang tidak berubah bila bercermin pada garis mendatar?")
t.mc(2, "Bayangan titik (2, 6) oleh rotasi 90° berlawanan arah jarum jam berpusat O adalah …", ["(−6, 2)", "(6, −2)", "(−2, −6)", "(6, 2)"], "Aturannya (x, y) → (−y, x), jadi (2, 6) → (−6, 2), di kuadran II.", "Titik di kuadran I berputar ke kuadran mana?")
t.mc(1, "Bayangan titik (3, −4) oleh dilatasi berpusat O dengan faktor 2 adalah …", ["(6, −8)", "(5, −2)", "(6, 8)", "(−6, 8)"], "Kedua koordinat dikali 2: 3 × 2 = 6 dan −4 × 2 = −8.", "Dilatasi mengalikan, bukan menambah.")
t.tf(1, "Translasi tidak mengubah ukuran bangun.", True, "Semua titik bergeser sama jauh ke arah yang sama, sehingga panjang sisi dan sudutnya tetap.", "Apakah meja yang digeser berubah ukuran?")
t.tf(2, "Rotasi 180° berpusat O sama hasilnya dengan refleksi terhadap sumbu x saja.", False, "Rotasi 180° menghasilkan (−x, −y), sedangkan refleksi sumbu x menghasilkan (x, −y). Titik (2, 1) menjadi (−2, −1) dan (2, −1).", "Uji dengan titik (2, 1).")
t.match(1, "Pasangkan transformasi dengan hasilnya untuk titik (x, y).", [("refleksi sumbu x", "(x, −y)"), ("refleksi sumbu y", "(−x, y)"), ("refleksi garis y = x", "(y, x)"), ("rotasi 180° pusat O", "(−x, −y)")], "Ikuti sumbu cermin yang diam; rotasi setengah putaran membalik keduanya.", "Uji setiap aturan dengan titik (3, 1).")
t.classify(1, "Hasilnya kongruen dengan bangun semula atau hanya sebangun?", {"Kongruen": ["translasi (4, −1)", "refleksi terhadap y = x", "rotasi 270°"], "Sebangun, tidak kongruen": ["dilatasi faktor 3", "dilatasi faktor 1/2"]}, "Translasi, refleksi, dan rotasi menjaga ukuran. Dilatasi dengan faktor selain 1 dan −1 mengubah ukuran tetapi menjaga bentuk.", "Transformasi mana yang mengubah panjang sisi?")
t.fill(1, "Translasi yang memindahkan (1, 2) ke (6, 0) adalah (5, ___).", pilih(-2, 2, 0, -5), "0 − 2 = −2: titik bergerak turun 2 satuan.", "Koordinat akhir dikurangi koordinat awal.", cek="0-2")
t.angka(1, "Titik (−7, 2) digeser 4 ke kanan. Berapa koordinat x bayangannya?", -3, "", "−7 + 4 = −3; geser ke kanan menambah x.", "Ke kanan berarti x bertambah.", cek="-7+4")
t.angka(2, "Titik (9, 5) dicerminkan terhadap garis x = 4. Berapa koordinat x bayangannya?", -1, "", "Jarak ke cermin 9 − 4 = 5, sehingga bayangannya 4 − 5 = −1.", "Jarak bayangan ke cermin sama dengan jarak benda ke cermin.", cek="2*4-9")
t.angka(2, "Segitiga berluas 6 satuan didilatasi dengan faktor 3. Berapa satuan luas bayangannya?", 54, "satuan luas", "Luas menjadi 3² = 9 kali: 6 × 9 = 54.", "Luas berubah menurut kuadrat faktornya.", cek="6*3**2")
S = "Motif daun pada mural bertitik ujung A(1, 1), B(4, 1), C(4, 3). Dinding memakai koordinat dalam desimeter."
t.mc(2, "Motif dicerminkan terhadap sumbu y. Koordinat bayangan C adalah …", ["(−4, 3)", "(4, −3)", "(−4, −3)", "(3, 4)"], "Sumbu y tetap; x berubah tanda: (4, 3) → (−4, 3).", "Cermin tegak membalik kiri dan kanan.", stim=S)
t.angka(2, "Berapa desimeter jarak antara titik B dan bayangannya oleh refleksi terhadap sumbu y?", 8, "dm", "B(4, 1) → B'(−4, 1). Jaraknya 4 − (−4) = 8 dm.", "Jarak ke cermin dihitung dua kali.", cek="4-(-4)", stim=S)
t.mc(3, "Motif semula didilatasi berpusat O faktor 2, lalu digeser (−1, −1). Titik mana yang kembali ke posisi semula?", ["hanya A", "hanya B", "A, B, dan C", "tidak ada"], "A: (2, 2) → (1, 1) kembali. B: (8, 2) → (7, 1). C: (8, 6) → (7, 5). Hanya A yang tetap.", "Kerjakan ketiga titik satu per satu.", stim=S)
S = "Karakter game berada di (2, 3) menghadap ke kanan. Perintah: geser (4, 0), refleksi terhadap sumbu x, geser (0, 5)."
t.mc(2, "Posisi akhir karakter adalah …", ["(6, 2)", "(6, 8)", "(−6, 2)", "(6, −8)"], "(2, 3) → (6, 3) → (6, −3) → (6, 2).", "Catat posisi setelah setiap perintah.", stim=S)
t.mc(3, "Bila perintah kedua dan ketiga ditukar urutannya, posisi akhirnya …", ["(6, −8)", "(6, 2)", "(6, 8)", "(−6, −8)"], "(6, 3) → geser (6, 8) → refleksi (6, −8). Urutan transformasi memengaruhi hasil.", "Kerjakan lagi dari (6, 3) dengan urutan baru.", stim=S)
t.tf(3, "Mengubah urutan transformasi tidak pernah mengubah hasil akhir.", False, "Pada contoh ini hasilnya (6, 2) dan (6, −8), berbeda. Urutan harus diperhatikan.", "Bandingkan hasil dari kedua urutan.", stim=S)
S = "Foto 6 cm × 4 cm di layar HP diperbesar dengan dua jari sehingga lebarnya menjadi 15 cm (bentuk tetap)."
t.angka(1, "Berapa faktor skala perbesarannya?", 2.5, "", "Lebar berubah dari 6 ke 15 cm: 15 : 6 = 2,5 kali.", "Ukuran baru dibagi ukuran lama.", cek="15/6", stim=S)
t.angka(2, "Berapa sentimeter tinggi foto sekarang?", 10, "cm", "4 × 2,5 = 10 cm karena bentuknya tetap.", "Tinggi dikali faktor yang sama dengan lebar.", cek="4*15/6", stim=S)
t.mc(3, "Luas foto menjadi berapa kali luas semula?", pilih(6.25, 2.5, 5, 12.5, f=lambda x: n(x) + " kali"), "2,5² = 6,25. Cek: 150 cm² : 24 cm² = 6,25.", "Hitung kedua luasnya.", cek="(15/6)**2", stim=S)
t.mc(2, "Bayangan titik (−3, 5) oleh refleksi terhadap garis y = x adalah …", ["(5, −3)", "(3, −5)", "(−5, 3)", "(3, 5)"], "Refleksi terhadap y = x menukar kedua koordinat.", "Kedua koordinat bertukar tempat, tandanya ikut terbawa.")
t.mc(3, "Titik P dirotasi 90° berlawanan arah jarum jam berpusat O menjadi (−1, 4). Koordinat P adalah …", ["(4, 1)", "(−4, −1)", "(1, 4)", "(4, −1)"], "(x, y) → (−y, x) = (−1, 4), jadi y = 1 dan x = 4.", "Putar balik: 90° searah jarum jam.")
t.mc(2, "Huruf mana yang tampak sama setelah diputar 180°?", ["N", "A", "E", "T"], "N memiliki simetri putar setengah putaran. A, E, dan T hanya punya simetri lipat.", "Putar bukumu setengah putaran.")
t.angka(1, "Berapa banyak sumbu simetri pada persegi?", 4, "", "Ada 4: satu tegak, satu mendatar, dan dua diagonal.", "Jangan lupa lipatan lewat diagonal.", cek="4")
t.angka(3, "Titik (k, 6) didilatasi berpusat O menjadi (10, 15). Berapa nilai k?", 4, "", "Faktor 15 : 6 = 2,5. Maka k = 10 : 2,5 = 4.", "Cari faktornya dari koordinat y.", cek="10/(15/6)")
t.urut(2, "Susun langkah mencerminkan segitiga terhadap sumbu y.", ["Catat koordinat ketiga titik sudut", "Ubah tanda x tiap titik", "Gambar ketiga titik bayangan", "Hubungkan titik bayangan menjadi segitiga"], "Transformasi segitiga cukup dikerjakan pada titik sudutnya, lalu dihubungkan.", "Kerjakan titik sudutnya dulu, sisi belakangan.")
t.sort(2, "Titik-titik dengan x = 5, −3, 8, −1 dicerminkan terhadap sumbu y sehingga x-nya menjadi −5, 3, −8, 1. Urutkan bayangan itu dari yang paling kiri.", [-5, 3, -8, 1], "Paling kiri berarti x terkecil: −8, −5, 1, 3. Urutannya berkebalikan dengan titik asal.", "Paling kiri berarti nilai x paling kecil.")
t.mc(1, "Dilatasi berpusat O dengan faktor 1/3 membuat bangun menjadi …", ["lebih kecil dengan bentuk tetap", "lebih besar dengan bentuk tetap", "lebih kecil dan bentuknya berubah", "sama besar tetapi terbalik"], "Faktor antara 0 dan 1 mengecilkan; sudut dan rasio sisi tetap.", "Apa yang terjadi bila panjang dikali 1/3?")
for d, x, y, a, b in [(1, 6, -1, -8, 4), (1, -5, -2, 3, 9), (2, 7, -6, -7, -6)]:
    t.angka(d, f"Stiker mural di ({n(x)}, {n(y)}) digeser dengan translasi ({n(a)}, {n(b)}). Berapa koordinat y barunya?", y + b, "", f"Koordinat y: {n(y)} + ({n(b)}) = {n(y + b)}, sedangkan x menjadi {n(x + a)}.", "Komponen kedua translasi hanya memengaruhi y.", cek=f"{y}+({b})")
S = "Petak taman memakai koordinat meter. Bangku di (−4, 2). Lampu akan dipasang sebagai bayangan bangku oleh rotasi 180° berpusat air mancur di (0, 0)."
t.mc(2, "Lampu dipasang di titik …", ["(4, −2)", "(−4, −2)", "(4, 2)", "(2, −4)"], "Rotasi 180° membalik kedua tanda: (−4, 2) → (4, −2).", "Lampu, air mancur, dan bangku terletak pada satu garis lurus.", stim=S)

# ---------------------------------------------------------------- peluang
t = M.topik(
    "peluang", 9, "Peluang dan Pemilihan Sampel",
    "Pabrik tidak membuka semua botol untuk memeriksa mutu. Mereka memilih sampel dan menghitung peluang.",
    ("Koin Tak Punya Ingatan", "Setelah lima kali muncul angka, peluang muncul angka pada lemparan berikutnya tetap 1/2."),
    "Analisis data & peluang: peluang teoretis, empiris, frekuensi harapan, dan sampel",
    dict(title="Mengukur Kemungkinan",
         intro="BMKG menyebut peluang hujan 70%. Hari itu ternyata cerah. Apakah ramalannya salah? Belum tentu, karena peluang bukan kepastian.",
         points=["Ruang sampel adalah himpunan semua hasil yang mungkin; kejadian adalah bagian darinya.",
                 "Bila semua hasil sama mungkin, P(A) = banyak hasil yang diinginkan : banyak semua hasil.",
                 "Nilai peluang dari 0 (mustahil) sampai 1 (pasti). Peluang tidak terjadinya A adalah 1 − P(A).",
                 "Peluang empiris berasal dari percobaan: frekuensi kejadian : banyak percobaan. Makin banyak percobaan, makin dekat ke peluang teoretis.",
                 "Frekuensi harapan = P(A) × banyak percobaan. Sampel yang baik dipilih acak dan mewakili populasi."],
         example="Dadu dilempar 60 kali. Frekuensi harapan muncul mata 5 adalah 1/6 × 60 = 10 kali.",
         real_life="Prakiraan cuaca, kendali mutu pabrik, survei, dan asuransi memakai peluang.",
         misconception="Mengira hasil yang lama tidak muncul 'sudah gilirannya'. Pada percobaan yang saling bebas, peluangnya tidak berubah."))
t.mc(1, "Sebuah dadu dilempar. Peluang muncul mata genap adalah …", ["1/2", "1/3", "1/6", "2/3"], "Mata genap 2, 4, 6: tiga dari enam hasil, jadi 3/6 = 1/2.", "Sebutkan semua mata genapnya.", cek="3/6")
t.mc(1, "Kejadian dengan peluang 0 adalah …", ["muncul mata 7 pada satu dadu biasa", "Matahari terbit esok pagi", "muncul gambar pada satu koin", "terambil bola merah dari kotak merah-biru"], "Dadu biasa hanya bermata 1 sampai 6, sehingga mata 7 mustahil.", "Peluang 0 berarti mustahil terjadi.")
t.tf(1, "Peluang suatu kejadian bisa bernilai 1,2.", False, "Peluang paling besar 1 (pasti). Nilai di atas 1 menandakan ada kesalahan hitung.", "Apa arti peluang 1?")
t.tf(2, "Setelah koin muncul angka 5 kali berturut-turut, peluang muncul gambar pada lemparan berikutnya lebih dari 1/2.", False, "Koin tidak mengingat hasil sebelumnya. Tiap lemparan saling bebas, peluangnya tetap 1/2.", "Apakah lemparan sebelumnya mengubah koinnya?")
t.fill(1, "Peluang hujan besok 0,35. Peluang tidak hujan adalah ___.", pilih(0.65, 0.35, 0.75, 1.35), "1 − 0,35 = 0,65 karena hujan dan tidak hujan mencakup semua kemungkinan.", "Jumlah kedua peluang itu harus 1.", cek="1-0.35")
t.angka(1, "Sebuah koin dilempar 80 kali. Berapa frekuensi harapan muncul gambar?", 40, "kali", "Peluang gambar 1/2, jadi 1/2 × 80 = 40 kali.", "Kalikan peluangnya dengan banyak lemparan.", cek="80/2")
t.angka(2, "Dua koin dilempar bersama. Berapa banyak anggota ruang sampelnya?", 4, "", "AA, AG, GA, GG: 2 × 2 = 4 hasil.", "AG dan GA adalah hasil yang berbeda.", cek="2*2")
t.mc(2, "Dua koin dilempar bersama. Peluang tepat satu gambar adalah …", ["1/2", "1/3", "1/4", "3/4"], "Yang cocok AG dan GA, 2 dari 4 hasil = 1/2.", "Daftarkan ruang sampelnya sebagai pasangan terurut.", cek="2/4")
t.mc(3, "Dua dadu dilempar. Peluang jumlah kedua matanya 7 adalah …", ["1/6", "1/12", "7/36", "1/11"], "Pasangan berjumlah 7 ada 6: (1,6), (2,5), (3,4), (4,3), (5,2), (6,1). 6/36 = 1/6.", "Ada 36 pasangan. Daftarkan yang berjumlah 7.", cek="6/36")
t.match(1, "Pasangkan nilai peluang dengan artinya.", [("0", "mustahil"), ("0,1", "jarang terjadi"), ("0,5", "sama mungkin terjadi atau tidak"), ("0,95", "hampir pasti"), ("1", "pasti terjadi")], "Makin dekat ke 1, makin besar kemungkinan terjadi.", "Letakkan angkanya di garis dari mustahil ke pasti.")
t.classify(2, "Sampelnya mewakili atau berat sebelah? (Tujuan: kebiasaan membaca siswa satu sekolah)", {"Mewakili": ["10 siswa diundi dari tiap kelas", "setiap siswa bernomor induk kelipatan 9", "undian dari daftar semua siswa"], "Berat sebelah": ["siswa yang sedang di perpustakaan", "anggota klub jurnalistik saja", "teman sebangku pewawancara"]}, "Sampel yang baik memberi kesempatan serupa kepada semua anggota populasi. Pengunjung perpustakaan cenderung lebih suka membaca.", "Adakah kelompok yang peluang terpilihnya jauh lebih besar?")
S = "Kendali mutu pabrik minuman: 200 botol diambil acak dari produksi hari ini\nHasil | Botol\nBaik | 188\nTutup longgar | 8\nLabel miring | 4"
t.angka(1, "Berapa peluang empiris sebuah botol tidak lolos (cacat apa pun)? Tulis sebagai desimal.", 0.06, "", "Cacat 8 + 4 = 12. 12/200 = 0,06.", "Jumlahkan semua botol cacat.", cek="(8+4)/200", stim=S)
t.angka(2, "Dari produksi 15.000 botol, berapa botol yang diperkirakan bertutup longgar?", 600, "botol", "8/200 = 0,04. 0,04 × 15.000 = 600 botol.", "Gunakan hanya cacat tutup longgar.", cek="8/200*15000", stim=S)
t.mc(3, "Belakangan diketahui 200 botol itu seluruhnya berasal dari jam pertama produksi. Apa kelemahan sampelnya?", ["Kerusakan mesin pada jam berikutnya tidak terwakili", "Jumlah 200 selalu terlalu sedikit untuk sampel", "Peluang empiris tidak boleh memakai botol", "Botol dari jam pertama pasti lebih banyak cacatnya"], "Sampel hanya mewakili keadaan jam pertama. Botol dari jam lain tidak punya kesempatan terpilih.", "Botol mana yang tidak mungkin terpilih?", stim=S)
S = "Raka memutar roda warna untuk percobaan peluang; ada 5 warna sama besar\nBanyak putaran | Muncul merah\n10 | 4\n100 | 23\n1.000 | 204"
t.mc(2, "Peluang empiris merah pada 100 putaran adalah …", pilih(0.23, 0.2, 0.4, 23), "Frekuensi dibagi banyak putaran: 23/100 = 0,23.", "Bagi frekuensi dengan banyak percobaannya.", cek="23/100", stim=S)
t.tf(2, "Makin banyak putaran, peluang empirisnya makin mendekati 0,2.", True, "Nilainya 0,4 → 0,23 → 0,204, mendekati peluang teoretis 1/5.", "Hitung ketiga peluang empirisnya.", stim=S)
t.mc(3, "Setelah 10 putaran, Raka berkata, 'Rodanya curang, merah muncul 40%!' Tanggapan terbaik adalah …", ["10 putaran terlalu sedikit untuk menyimpulkan", "Benar, peluang merah pasti 0,4", "Benar, sebab merah seharusnya muncul tepat 2 kali", "Salah, sebab merah tidak mungkin muncul 4 kali"], "Pada percobaan yang sedikit, hasil mudah menyimpang jauh. Data 1.000 putaran menunjukkan 0,204, dekat dengan 0,2.", "Bandingkan dengan hasil 1.000 putaran.", stim=S)
S = "Kotak doorprize berisi 5 kupon buku, 3 kupon tas, dan 12 kupon stiker. Kupon diambil acak tanpa dikembalikan."
t.mc(1, "Peluang pengambil pertama mendapat kupon tas adalah …", ["3/20", "1/3", "3/17", "1/4"], "Ada 3 kupon tas dari 5 + 3 + 12 = 20 kupon.", "Hitung seluruh kupon lebih dulu.", cek="3/20", stim=S)
t.mc(3, "Pengambil pertama mendapat kupon buku. Peluang pengambil kedua mendapat kupon buku adalah …", ["4/19", "5/20", "4/20", "5/19"], "Kupon buku tinggal 4 dan seluruh kupon tinggal 19.", "Apa saja yang berkurang setelah pengambilan pertama?", cek="4/19", stim=S)
t.angka(2, "Berapa peluang (desimal) pengambil pertama TIDAK mendapat stiker?", 0.4, "", "Bukan stiker 5 + 3 = 8 kupon. 8/20 = 0,4.", "Hitung kupon selain stiker, atau pakai 1 − P(stiker).", cek="(5+3)/20", stim=S)
t.mc(2, "Kode loker terdiri atas satu huruf (A–E) dan satu angka (1–4). Banyak kode yang mungkin …", pilih(20, 9, 25, 16), "Tiap huruf bisa dipasangkan dengan 4 angka: 5 × 4 = 20.", "Buat tabel huruf × angka.", cek="5*4")
t.angka(2, "Sebuah kelas berisi 32 siswa, 12 di antaranya berkacamata. Berapa peluang (desimal) siswa yang dipilih acak berkacamata?", 0.375, "", "12 dari 32 siswa berkacamata: 12/32 = 3/8 = 0,375.", "Sederhanakan pecahannya, lalu ubah ke desimal.", cek="12/32")
t.angka(3, "Kotak berisi bola merah dan 9 bola putih. Peluang terambil merah 0,4. Berapa banyak bola merah?", 6, "bola", "Putih mewakili 0,6 bagian = 9 bola, jadi seluruhnya 15 dan merah 6 bola.", "Peluang putih berapa? Dari situ cari jumlah semua bola.", cek="9/0.6*0.4")
t.urut(1, "Susun langkah menghitung peluang empiris.", ["Tentukan kejadian yang diamati", "Lakukan percobaan berkali-kali", "Catat frekuensi kejadian", "Bagi frekuensi dengan banyak percobaan"], "Frekuensi hanya bisa dicatat setelah percobaan dilakukan.", "Apa yang diputuskan sebelum mulai mencoba?")
t.sort(1, "Frekuensi harapan lima kejadian: 25, 10, 40, 5, 60. Urutkan dari yang paling jarang.", [25, 10, 40, 5, 60], "Paling jarang berarti frekuensi harapannya terkecil: 5, 10, 25, 40, 60.", "Jarang berarti frekuensinya kecil.")
t.urut(3, "Susun kejadian pada satu dadu dari yang peluangnya paling kecil.", ["muncul mata 6", "muncul mata kelipatan 3", "muncul mata prima", "muncul mata kurang dari 5"], "Peluangnya 1/6; 2/6 (3, 6); 3/6 (2, 3, 5); 4/6 (1–4).", "Hitung banyak mata yang cocok. Ingat 1 bukan bilangan prima.")
for d, q, p, qy, N, u in [
    (1, "Sebuah dadu dilempar 90 kali. Berapa frekuensi harapan muncul mata 4?", 1, 6, 90, "kali"),
    (2, "Sebuah dadu dilempar 120 kali. Berapa frekuensi harapan muncul mata lebih dari 4?", 2, 6, 120, "kali"),
    (2, "Peluang benih kangkung tumbuh 9/10. Berapa benih yang diharapkan tumbuh dari 250 benih?", 9, 10, 250, "benih")]:
    t.angka(d, q, p * N // qy, u, f"Peluang × banyak percobaan = {p}/{qy} × {N} = {p * N // qy} {u}.", "Tentukan peluang satu kali percobaan dulu.", cek=f"{p}/{qy}*{N}")
t.mc(1, "Kartu bernomor 1–10 diambil satu. Peluang terambil kelipatan 4 adalah …", ["1/5", "1/4", "2/5", "1/10"], "Kelipatan 4 hanya 4 dan 8: 2/10 = 1/5.", "Tulis kelipatannya yang tidak lebih dari 10.", cek="2/10")
