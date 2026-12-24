extends "res://games/education_smp/scripts/proyek/b_dasar.gd"
## Meja redaksi: periksa kabar, bedakan klaim dan opini, putuskan, lalu tulis klarifikasi yang santun.
## Semua kasus, akun, dan lembaga di sini rekaan.

const DEWI := {"baju": "c9743a", "jilbab": "8fc4b7"}
const ALAT := ["sumber", "tanggal", "foto", "ahli"]
const NAMA_ALAT := {"sumber": "Cek sumber", "tanggal": "Cek tanggal", "foto": "Cek gambar", "ahli": "Tanya ahli"}
const PUTUSAN := ["Benar", "Salah", "Menyesatkan", "Belum terbukti"]
const PEMBUKA := ["Halo, warga Kota Tunas. Kami sudah memeriksa kabar ini.", "Yang percaya kabar ini pasti malas berpikir!", "GAWAT!!! Baca sekarang sebelum dihapus!!!"]
const AJAKAN := ["Yuk, cek sumber dan tanggalnya sebelum membagikan kabar.", "Sebarkan ke semua grup, jangan tanya-tanya!", "Serbu akun penyebarnya supaya kapok!"]
## isi: [kalimat, true = klaim yang bisa dicek / false = opini]; pt: putusan; k: bukti terkuat; jl: [tepat, keliru, keliru]
const KASUS := {
	1: [
		{"j": "Minum ramuan ini, tinggi naik 10 cm semalam!", "a": "Info Kece Tiap Hari", "tg": "hari ini", "g": "gelas", "isi": [["Air kelapa dicampur garam menambah tinggi 10 cm dalam semalam.", true], ["Rasanya paling enak sedunia.", false], ["Sudah dicoba 3 orang.", true]],
			"b": {"sumber": "Akun ini dibuat minggu lalu. Tidak ada nama penulis atau alamat.", "tanggal": "Diunggah hari ini. Tanggalnya tidak bermasalah.", "foto": "Gambar gelas biasa dari kumpulan foto gratis.", "ahli": "Dokter puskesmas: tinggi badan bertambah perlahan lewat gen, gizi, tidur, dan gerak. Tidak bisa dalam semalam."}, "pt": 1, "k": "ahli",
			"jl": ["Menurut dokter puskesmas, tinggi badan tidak bisa bertambah 10 cm dalam semalam.", "Kabar itu bohong karena kami tidak suka air kelapa.", "Ramuan ini mungkin manjur kalau diminum lebih banyak."]},
		{"j": "Sekolah libur dua minggu mulai besok", "a": "Grup Teman Sebangku", "tg": "hari ini", "g": "surat", "isi": [["SMP Tunas libur dua minggu mulai besok.", true], ["Akhirnya, ini kabar terbaik tahun ini!", false], ["Suratnya sudah ditandatangani kepala sekolah.", true]],
			"b": {"sumber": "Laman resmi sekolah memuat surat asli: libur hanya hari Jumat untuk rapat guru.", "tanggal": "Diunggah hari ini. Surat asli juga terbit hari ini.", "foto": "Foto suratnya buram. Bagian tanggal tidak terbaca.", "ahli": "Penjaga sekolah belum mendengar kabar apa pun."}, "pt": 1, "k": "sumber",
			"jl": ["Surat resmi di laman sekolah menyebut libur hanya hari Jumat, bukan dua minggu.", "Kata teman kami, liburnya kayaknya tidak jadi.", "Sekolah tidak akan pernah libur lagi."]},
		{"j": "Pagi ini Pasar Tunas terendam banjir!", "a": "Kabar Kilat", "tg": "hari ini", "g": "banjir", "isi": [["Foto ini diambil pagi ini di Pasar Tunas.", true], ["Pemandangannya mengerikan sekali.", false], ["Air setinggi lutut menutup jalan pasar.", true]],
			"b": {"sumber": "Akun ini sering memuat ulang foto orang lain tanpa keterangan.", "tanggal": "Unggahannya baru, tetapi hari ini cuaca Kota Tunas cerah.", "foto": "Foto yang sama sudah dimuat koran kota lima tahun lalu, saat banjir lama.", "ahli": "Pedagang pasar: hari ini kami berjualan seperti biasa."}, "pt": 2, "k": "foto",
			"jl": ["Fotonya asli, tetapi diambil saat banjir lima tahun lalu, bukan pagi ini.", "Pasar Tunas tidak pernah banjir seumur hidup.", "Fotonya jelek, jadi pasti palsu."]},
		{"j": "Taman Tunas mendapat 50 pohon baru", "a": "Sahabat Taman", "tg": "kemarin", "g": "pohon", "isi": [["Lima puluh pohon ditanam di Taman Tunas kemarin.", true], ["Tamannya jadi tempat paling indah di dunia.", false], ["Penanaman dibantu 30 siswa.", true]],
			"b": {"sumber": "Laman dinas taman dan koran kota memuat berita yang sama, lengkap dengan daftar pohonnya.", "tanggal": "Kegiatan kemarin, cocok dengan jadwal dinas taman.", "foto": "Foto asli. Papan nama tamannya terlihat jelas.", "ahli": "Petugas taman ikut menghitung bibitnya."}, "pt": 0, "k": "sumber",
			"jl": ["Laman dinas taman dan koran kota membenarkan: 50 pohon ditanam kemarin.", "Kabar ini benar karena fotonya bagus.", "Ribuan pohon ditanam di seluruh kota."]}],
	2: [
		{"j": "Air dingin setelah makan membekukan lemak", "a": "Tips Sehat Kilat", "tg": "2 hari lalu", "g": "gelas", "isi": [["Air es membuat lemak makanan membeku di dalam perut.", true], ["Minum air hangat terasa lebih nikmat.", false], ["Lemak beku itu menempel di usus.", true]],
			"b": {"sumber": "Akun menjual teh pelangsing. Tidak menyebut penelitian apa pun.", "tanggal": "Tulisan yang sama beredar berulang kali sejak bertahun-tahun lalu.", "foto": "Gambar buatan komputer, bukan foto perut sungguhan.", "ahli": "Ahli gizi: tubuh segera menghangatkan air sampai kira-kira 37 °C. Lemak dicerna oleh empedu dan enzim."}, "pt": 1, "k": "ahli",
			"jl": ["Menurut ahli gizi, tubuh segera menghangatkan air dingin, jadi lemak tidak membeku di perut.", "Semua tulisan tentang kesehatan pasti bohong.", "Aman, asal air esnya jangan terlalu banyak."]},
		{"j": "Harga beras melonjak gila-gilaan!", "a": "Pantau Harga", "tg": "hari ini", "g": "grafik", "isi": [["Grafik ini memperlihatkan harga beras naik tajam bulan ini.", true], ["Belanja jadi menyebalkan.", false], ["Datanya dari catatan pasar kota.", true]],
			"b": {"sumber": "Catatan pasar kota memang ada dan angkanya benar.", "tanggal": "Datanya data bulan ini.", "foto": "Sumbu tegak grafik mulai dari Rp11.900. Harga sebenarnya naik dari Rp12.000 ke Rp12.360, yaitu 3%.", "ahli": "Pedagang beras: naik sedikit, pembeli masih ramai."}, "pt": 2, "k": "foto",
			"jl": ["Angkanya asli, tetapi grafiknya dipotong. Kenaikan sebenarnya 3%, dari Rp12.000 ke Rp12.360.", "Harga beras tidak naik sama sekali.", "Grafik selalu dipakai untuk menipu orang."]},
		{"j": "Listrik padam 3 hari 3 malam mulai besok", "a": "Teruskan dari grup sebelah", "tg": "hari ini", "g": "lampu", "isi": [["Listrik seluruh kota padam 3 hari mulai besok.", true], ["Petugasnya sungguh keterlaluan.", false], ["Pemadaman karena perbaikan kabel.", true]],
			"b": {"sumber": "Pengumuman resmi perusahaan listrik kota: padam 3 jam, pukul 09.00-12.00, hanya di Jalan Melati.", "tanggal": "Pengumuman resminya terbit kemarin.", "foto": "Gambar lampu mati dari kumpulan foto gratis.", "ahli": "Teknisi: perbaikan kabel biasanya selesai dalam beberapa jam."}, "pt": 1, "k": "sumber",
			"jl": ["Pengumuman resmi menyebut padam 3 jam di Jalan Melati, bukan 3 hari di seluruh kota.", "Tenang saja, listrik tidak akan pernah padam.", "Kami rasa kabar itu berlebihan."]},
		{"j": "Malam ini ada hujan meteor!", "a": "Klub Langit SMP", "tg": "hari ini", "g": "langit", "isi": [["Hujan meteor mencapai puncaknya malam ini.", true], ["Ini tontonan paling romantis.", false], ["Bisa dilihat tanpa teropong.", true]],
			"b": {"sumber": "Kalender lembaga astronomi mencantumkan puncak hujan meteor tahunan malam ini.", "tanggal": "Unggahan dan kalendernya cocok: malam ini.", "foto": "Fotonya contoh dari tahun lalu, dan itu ditulis di keterangan.", "ahli": "Guru IPA: bisa dilihat dengan mata telanjang bila langit gelap dan cerah."}, "pt": 0, "k": "sumber",
			"jl": ["Kalender lembaga astronomi membenarkan: puncak hujan meteor terjadi malam ini.", "Benar, karena klubnya keren.", "Ratusan bintang akan jatuh ke kota malam ini."]}],
	3: [
		{"j": "Survei membuktikan: main ponsel bikin nilai anjlok", "a": "Data Bicara", "tg": "3 hari lalu", "g": "ponsel", "isi": [["Survei menunjukkan semua anak yang main ponsel nilainya turun.", true], ["Zaman dulu anak-anak lebih baik.", false], ["Survei dilakukan pada bulan ini.", true]],
			"b": {"sumber": "Surveinya hanya bertanya kepada 12 anak di satu kelas, tanpa kelompok pembanding.", "tanggal": "Surveinya memang dibuat bulan ini.", "foto": "Foto ilustrasi biasa.", "ahli": "Guru BK: lama bermain bisa berpengaruh, tetapi tidur dan cara belajar juga berperan."}, "pt": 3, "k": "sumber",
			"jl": ["Surveinya hanya 12 anak tanpa pembanding, jadi belum cukup untuk membuktikan klaim itu.", "Ponsel terbukti tidak berpengaruh apa-apa.", "Surveinya bohong, jangan percaya angka."]},
		{"j": "Gemuruh semalam tanda gempa besar lusa!", "a": "Waspada Selalu", "tg": "hari ini", "g": "gedung", "isi": [["Gempa besar akan terjadi lusa pukul 10.00.", true], ["Suaranya bikin merinding.", false], ["Gemuruh terdengar di dekat pabrik semalam.", true]],
			"b": {"sumber": "Akun ini sudah tiga kali meramal bencana. Tidak ada yang terjadi.", "tanggal": "Diunggah hari ini, setelah suara itu terdengar.", "foto": "Foto gedung retak dari negara lain.", "ahli": "Ahli kebumian: waktu gempa belum bisa diramalkan. Suara semalam berasal dari uji mesin pabrik."}, "pt": 1, "k": "ahli",
			"jl": ["Menurut ahli kebumian, waktu gempa belum bisa diramalkan. Gemuruh itu berasal dari uji mesin pabrik.", "Kota Tunas tidak mungkin terkena gempa.", "Tunggu saja lusa, nanti juga ketahuan."]},
		{"j": "Ketua panitia: \"Aku menolak pameran!\"", "a": "Cuplikan Panas", "tg": "kemarin", "g": "video", "isi": [["Ketua panitia berkata, \"Aku menolak pameran.\"", true], ["Sikapnya sangat mengecewakan.", false], ["Ucapan itu terekam di rapat kemarin.", true]],
			"b": {"sumber": "Akun ini hanya mengunggah potongan video pendek.", "tanggal": "Rapatnya memang kemarin.", "foto": "Rekaman utuh: \"Aku menolak pameran kalau tidak ada tempat sampah.\" Videonya dipotong.", "ahli": "Peserta rapat: suasananya baik, semua setuju menambah tempat sampah."}, "pt": 2, "k": "foto",
			"jl": ["Videonya dipotong. Kalimat utuhnya: ia menolak pameran kalau tidak ada tempat sampah.", "Ketua panitia tidak pernah bicara apa pun.", "Pembuat potongan video itu harus dipermalukan."]},
		{"j": "Kebun atap membersihkan udara seluruh kota", "a": "Hijau Itu Keren", "tg": "minggu lalu", "g": "pohon", "isi": [["Satu kebun atap membersihkan udara seluruh Kota Tunas.", true], ["Semua orang pasti jatuh cinta pada kebun ini.", false], ["Kebunnya berisi 200 pot tanaman.", true]],
			"b": {"sumber": "Pengelola kebun: kami belum pernah mengukur mutu udara kota.", "tanggal": "Tulisan minggu lalu. Jumlah potnya masih sama.", "foto": "Foto asli kebun atap rumah susun.", "ahli": "Peneliti lingkungan: tanaman membantu udara di sekitarnya, tetapi pengaruhnya untuk seluruh kota belum pernah diukur."}, "pt": 3, "k": "ahli",
			"jl": ["Peneliti menyebut pengaruhnya untuk seluruh kota belum pernah diukur, jadi klaim itu belum terbukti.", "Tanaman tidak ada gunanya bagi udara.", "Benar, karena tanaman itu baik."]},
		{"j": "SATU TON sampah plastik terkumpul sebulan!!", "a": "bank_sampah_rt5", "tg": "hari ini", "g": "sampah", "isi": [["Bank sampah RT 5 mengumpulkan 1 ton plastik bulan ini.", true], ["Kami memang RT paling hebat!", false], ["Hasilnya dijual ke pabrik daur ulang.", true]],
			"b": {"sumber": "Buku timbangan dan nota pabrik daur ulang cocok: 1.012 kg bulan ini.", "tanggal": "Notanya bertanggal minggu ini.", "foto": "Fotonya miring dan gelap, tetapi asli.", "ahli": "Pengurus RT lain ikut menyetor plastik ke sana."}, "pt": 0, "k": "sumber",
			"jl": ["Buku timbangan dan nota pabrik cocok: 1.012 kg plastik terkumpul bulan ini.", "Judulnya memakai huruf besar, jadi pasti bohong.", "Seluruh sampah kota sudah habis."]}],
}

var kasus: Array = []
var kini: Dictionary
var tab := 0
var dibuka: Array = []       # alat yang sudah dipakai
var waktu := 4
var tanda: Array = []        # 0 belum, 1 klaim, 2 opini
var putus := -1
var bukti := ""
var tulis: Array = [-1, -1, -1]
var opsi: Array = []         # 3 daftar pilihan (acak urutannya)
# penyebaran
var warga: Array = []        # {p, s: 0 belum | 1 salah paham | 2 paham}
var detak := 0
var w := 0.0
var mutu_k := 0.0
var r2 := RandomNumberGenerator.new()
var _kalimat_r: Array = []


static func info() -> Dictionary:
	return {"id": "hoaks", "judul": "Meja Redaksi", "mapel": "informatika", "topik": "keamanan_digital", "kelas": 9,
		"tujuan": "Memeriksa kabar dan menerbitkan klarifikasi yang jelas serta santun.",
		"cara": ["Periksa kabar dari sumber, tanggal, gambar, dan ahli.", "Ketuk kalimatnya untuk menandai klaim atau opini, lalu putuskan.", "Tulis klarifikasi, terbitkan, dan lihat bagaimana kabarmu menyebar."],
		"konsep": "Periksa dulu, baru percaya. Bukti lebih penting daripada gaya tulisan."}


func _siapkan() -> void:
	penutur = {"nama": "Mbak Dewi", "gaya": DEWI}
	var a: Array = (KASUS[tingkat] as Array).duplicate()
	kasus = []
	for i in {1: 1, 2: 2, 3: 2}[tingkat]:
		kasus.append(a.pop_at(rng.randi_range(0, a.size() - 1)))
	babak = 0
	babak_total = kasus.size()
	mutu = []
	masalah = "Di swalayan, pelangganku ribut lagi karena sebuah kabar. Sebagian panik, sebagian saling menyalahkan. Tim redaksi sekolah diminta memeriksa kabar itu sebelum makin menyebar."
	_mulai_kasus()


func _mulai_kasus() -> void:
	kini = kasus[babak]
	tab = 0
	dibuka = []
	waktu = {1: 4, 2: 3, 3: 3}[tingkat]
	tanda = [0, 0, 0]
	putus = -1
	bukti = ""
	tulis = [-1, -1, -1]
	opsi = [PEMBUKA.duplicate(), (kini.jl as Array).duplicate(), AJAKAN.duplicate()]
	for o in opsi:
		for i in range(2, 0, -1):
			var j := rng.randi_range(0, i)
			var x = o[i]
			o[i] = o[j]
			o[j] = x
	warga = []
	tugas = "%sPeriksa kabar ini, putuskan, lalu terbitkan klarifikasi." % ("Kabar %d/%d. " % [babak + 1, babak_total] if babak_total > 1 else "")
	petunjuk = ["Klaim bisa diperiksa benar atau salahnya. Opini berisi perasaan atau penilaian, misalnya paling enak atau mengecewakan.",
		"Salah: isinya tidak sesuai bukti. Menyesatkan: bahannya asli, tetapi konteksnya diubah. Belum terbukti: datanya belum cukup.",
		"Bukti terkuatnya ada di %s. Putusannya: %s." % [str(NAMA_ALAT[kini.k]).to_lower(), PUTUSAN[kini.pt]]]


func _ganti_babak() -> void:
	_mulai_kasus()
	isi_ulang_panel()


func _buat_panel(p: VBoxContainer) -> void:
	pilihan(p, "", ["1 Periksa", "2 Tandai", "3 Putuskan", "4 Tulis"], tab, func(i):
		tab = i
		isi_ulang_panel.call_deferred(), 2)
	match tab:
		0:
			p.add_child(teks_l("Waktu redaksi tersisa: %d pemeriksaan" % waktu, 20, KUNYIT))
			for a in ALAT:
				var b := tombol(NAMA_ALAT[a] + (" (sudah)" if a in dibuka else ""), periksa.bind(a), "garis")
				b.disabled = a in dibuka or waktu <= 0
				p.add_child(b)
		1:
			p.add_child(teks_l("Ketuk tiap kalimat di unggahan sampai tandanya sesuai.", 21))
			p.add_child(tabel([], [["Klaim", "bisa dicek benar atau salahnya"], ["Opini", "pendapat atau perasaan"]]))
		2:
			pilihan(p, "Putusan redaksi", PUTUSAN, putus, func(i): putus = i, 2)
			var nm: Array = []
			for a in dibuka:
				nm.append(str(NAMA_ALAT[a]).trim_prefix("Cek ").trim_prefix("Tanya ").capitalize())
			if nm.is_empty():
				p.add_child(teks_l("Belum ada bukti. Periksa dulu di langkah 1.", 20, BATA.lightened(0.35)))
			else:
				pilihan(p, "Bukti terkuat", nm, dibuka.find(bukti), func(i): bukti = dibuka[i], 2)
		3:
			p.add_child(teks_l("Ketuk untuk mengganti kalimat.", 20, REDUP))
			for i in 3:
				var b := tombol("", ganti_tulis.bind(i), "garis")
				b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.name = "Tulis%d" % i
				b.text = _teks_tulis(i)
				b.custom_minimum_size.y = 96
				p.add_child(b)
	atur_jalankan("Terbitkan")


func _teks_tulis(i: int) -> String:
	if tulis[i] < 0:
		return ["Pembuka: ketuk untuk memilih", "Penjelasan: ketuk untuk memilih", "Ajakan: ketuk untuk memilih"][i]
	return opsi[i][tulis[i]]


func ganti_tulis(i: int) -> void:
	if fase != "atur":
		return
	sfx("klik")
	tulis[i] = (tulis[i] + 1) % 3
	var b := panel.find_child("Tulis%d" % i, true, false)
	if b != null:
		b.text = _teks_tulis(i)


func periksa(a: String) -> void:
	if fase != "atur" or a in dibuka or waktu <= 0:
		return
	sfx("buka")
	waktu -= 1
	dibuka.append(a)
	percik(_catatan(ALAT.find(a)).get_center(), "kilau", 10)
	isi_ulang_panel.call_deferred()


# --- sentuh ----------------------------------------------------------------------------------------------------------

func _sentuh(jenis: String, pos: Vector2) -> void:
	if jenis != "tekan":
		return
	for i in _kalimat_r.size():
		if _kalimat_r[i].has_point(pos):
			tandai(i)


func tandai(i: int) -> void:
	sfx("klik")
	tanda[i] = tanda[i] % 2 + 1


func _boleh_jalan() -> String:
	if dibuka.is_empty():
		return "Belum ada yang diperiksa. Mulai dari langkah 1."
	if 0 in tanda:
		return "Masih ada kalimat yang belum ditandai klaim atau opini. Ketuk kalimat di unggahan."
	if putus < 0 or bukti == "":
		return "Tentukan putusan dan bukti terkuatnya di langkah 3."
	if -1 in tulis:
		return "Klarifikasinya belum lengkap. Pilih pembuka, penjelasan, dan ajakan di langkah 4."
	return ""


# --- penyebaran ------------------------------------------------------------------------------------------------------

func periksa_semua() -> Dictionary:
	var salah_t := 0
	for i in 3:
		if (tanda[i] == 1) != bool(kini.isi[i][1]):
			salah_t += 1
	return {"tanda": salah_t, "putus": putus == int(kini.pt), "bukti": bukti == str(kini.k),
		"isi": opsi[1][tulis[1]] == kini.jl[0], "santun": opsi[0][tulis[0]] == PEMBUKA[0] and opsi[2][tulis[2]] == AJAKAN[0]}


func _mulai_jalan() -> void:
	w = 0.0
	detak = 0
	r2.seed = hash([_benih, tingkat, babak])
	var h := periksa_semua()
	mutu_k = 0.0
	for k in ["putus", "bukti", "isi", "santun"]:
		mutu_k += 0.22 if h[k] else 0.0
	mutu_k += 0.12 if h.tanda == 0 else 0.0
	warga = []
	for i in 36:
		var kol := i % 9
		var brs := i / 9
		warga.append({"p": Vector2(0.09 + kol * 0.1025 + (0.03 if brs % 2 else 0.0), 0.3 + brs * 0.165) + Vector2(r2.randf() - 0.5, r2.randf() - 0.5) * 0.03, "s": 1 if i in [4, 12, 23, 31] else 0, "u": 0.0})
	warga[18].s = 2


func _langkah(dt: float) -> void:
	w += dt
	if w < detak * 0.42 + 1.0:
		return
	detak += 1
	# tiap detak: orang bercerita ke tetangga dekat
	var baru: Array = []
	for a in warga:
		baru.append(a.s)
	for i in warga.size():
		var hijau := false
		var merah := false
		for j in warga.size():
			if j != i and warga[i].p.distance_to(warga[j].p) < 0.2:
				hijau = hijau or warga[j].s == 2
				merah = merah or warga[j].s == 1
		var x := r2.randf()
		if warga[i].s != 2 and hijau and x < 0.05 + 0.85 * mutu_k * mutu_k * mutu_k:
			baru[i] = 2
		elif warga[i].s == 0 and merah and x > 0.55:
			baru[i] = 1
		elif warga[i].s == 2 and merah and mutu_k < 0.7 and x > 0.8 and i != 18:
			baru[i] = 1
	for i in warga.size():
		warga[i].s = baru[i]
	if detak >= 14:
		_nilai()


func _persen(s: int) -> float:
	var n := 0
	for a in warga:
		n += 1 if a.s == s else 0
	return 100.0 * n / maxf(warga.size(), 1)


func _nilai() -> void:
	var h := periksa_semua()
	var d := [["Klaim/opini", "tepat" if h.tanda == 0 else "%d keliru" % h.tanda], ["Putusan", "tepat" if h.putus else "belum"], ["Bukti", "kuat" if h.bukti else "lemah"], ["Penjelasan", "jelas" if h.isi else "belum"], ["Nada", "santun" if h.santun else "belum"], ["Warga paham", "%d%%" % int(_persen(2))]]
	var s := ""
	if h.tanda > 0:
		s = "Ada kalimat yang salah ditandai. Tanyakan: bisakah kalimat ini diperiksa dengan bukti?"
	elif not h.putus:
		s = "Putusan \"%s\" tidak cocok dengan buktinya. Baca ulang catatan di papan." % PUTUSAN[putus]
	elif not h.bukti:
		s = "Putusannya tepat, tetapi buktinya kurang kuat. Bukti mana yang langsung menjawab klaim utama?"
	elif not h.isi:
		s = "Penjelasanmu tidak sesuai bukti. Klarifikasi harus menyebut apa yang benar dan dari mana kita tahu."
	elif not h.santun:
		s = "Isinya benar, tetapi nadanya membuat warga tersinggung atau panik, jadi mereka berhenti membaca."
	if s != "":
		gagal(s, d)
	else:
		babak_selesai(3, "Klarifikasimu dipercaya. %d%% warga di jaringan ini sudah paham duduk perkaranya." % int(_persen(2)), d)


func _siap_lagi() -> void:
	warga = []
	if not (str(kini.k) in dibuka):
		waktu = maxi(waktu, 1)
	isi_ulang_panel()


# --- gambar ----------------------------------------------------------------------------------------------------------

func _gambar_latar(c: CanvasItem) -> void:
	G.gradasi(c, Rect2(-10, -300, L + 20, 960), Color("4d6a75"), Color("2f4752"))
	# jendela malam & rak
	G.kotak(c, Rect2(L * 0.5 - 20, 0, L * 0.5 + 10, 656), 0, Color("8a6a4a"))
	for i in 40:
		G.bulat(c, Vector2(L * 0.5 + G.acak(i) * L * 0.5, G.acak(i + 50) * 650), 1.6, Color("6f5238"))
	c.draw_rect(Rect2(L * 0.5 - 26, 0, 8, 656), Color("5f4630"))


func _post() -> Rect2:
	return Rect2(16, 12, L * 0.5 - 56, 632)


func _catatan(i: int) -> Rect2:
	var x := L * 0.5 + 4
	return Rect2(x, 58 + i * 148, L - x - 18, 138)


func _gambar(c: CanvasItem) -> void:
	_gambar_post(c)
	G.teks(c, Vector2(L * 0.75, 30), "Papan bukti", 24, Color("fff3dc"), 1)
	for i in 4:
		var r := _catatan(i)
		var a: String = ALAT[i]
		if a in dibuka:
			var ku := bukti == a
			G.kotak(c, r, 4, [Color("fff4b8"), Color("d6eefb"), Color("ffe0d1"), Color("dff3d8")][i], BATA if ku else Color(0, 0, 0, 0), 4 if ku else 0, 7)
			G.teks(c, r.position + Vector2(16, 20), NAMA_ALAT[a], 20, Color("8a4a2a"))
			paragraf(c, r.position + Vector2(16, 34), r.size.x - 28, str(kini.b[a]), 20, LATAR)
		else:
			G.kotak(c, r, 4, Color(0, 0, 0, 0.13), Color(1, 1, 1, 0.25), 2)
			G.teks(c, r.get_center(), NAMA_ALAT[a] + ": belum diperiksa", 20, Color("e8d6ba"), 1)
		G.bulat(c, Vector2(r.get_center().x, r.position.y + 3), 7, BATA)


func _gambar_post(c: CanvasItem) -> void:
	var r := _post()
	G.kotak(c, r, 22, Color("17232a"), Color("0c1519"), 5, 10)
	var x := r.position.x + 14
	var lb := r.size.x - 28
	G.kotak(c, Rect2(x - 4, 24, lb + 8, r.size.y - 24), 14, Color("fbfaf6"))
	G.bulat(c, Vector2(x + 24, 50), 18, LANGIT)
	G.teks(c, Vector2(x + 24, 50), str(kini.a).left(1).to_upper(), 22, TEKS, 1)
	G.teks(c, Vector2(x + 52, 41), kini.a, 20, LATAR)
	G.teks(c, Vector2(x + 52, 64), "Diunggah %s" % kini.tg, 20, Color("6b7d85"))
	_gambar_foto(c, Rect2(x + 4, 82, lb - 8, 142), kini.g)
	var y := 234.0
	y += paragraf(c, Vector2(x + 8, y), lb - 16, kini.j, 23, LATAR) + 8
	_kalimat_r = []
	for i in 3:
		var s: String = kini.isi[i][0]
		var tg := tinggi_paragraf(lb - 30, s, 20)
		var q := Rect2(x + 2, y, lb - 4, tg + 38)
		_kalimat_r.append(q)
		var ww: Color = [Color("d9dedf"), LANGIT, KUNYIT][tanda[i]]
		G.kotak(c, q, 10, ww.lerp(Color.WHITE, 0.72), ww.darkened(0.1), 2)
		paragraf(c, q.position + Vector2(13, 5), lb - 30, s, 20, LATAR)
		G.teks(c, Vector2(q.end.x - 14, q.end.y - 16), ["ketuk untuk menandai", "klaim", "opini"][tanda[i]], 20, ww.darkened(0.5), 2)
		y += tg + 45


func _gambar_foto(c: CanvasItem, r: Rect2, j: String) -> void:
	G.kotak(c, r, 8, Color("a9c9d3"))
	var m := r.get_center()
	var b := r.end.y
	match j:
		"gelas":
			G.gradasi(c, r, Color("f7d9a0"), Color("e8b060"))
			G.poli(c, PackedVector2Array([m + Vector2(-30, -48), m + Vector2(30, -48), m + Vector2(22, 54), m + Vector2(-22, 54)]), Color(1, 1, 1, 0.75))
			G.poli(c, PackedVector2Array([m + Vector2(-27, -26), m + Vector2(27, -26), m + Vector2(21, 50), m + Vector2(-21, 50)]), Color("9fd6ea"))
			for i in 3:
				G.kotak(c, Rect2(m + Vector2(-18 + i * 13, -22 + (i % 2) * 16), Vector2(14, 14)), 3, Color(1, 1, 1, 0.8))
			for k in [-1, 1]:
				G.bintang(c, m + Vector2(k * 100, -20), 20, true, BATA)
		"surat":
			G.gradasi(c, r, Color("7f8f96"), Color("5f6f76"))
			G.kotak(c, Rect2(m + Vector2(-70, -60), Vector2(140, 122)), 3, Color("fbfaf6"))
			for i in 5:
				c.draw_rect(Rect2(m + Vector2(-54, -40 + i * 17), Vector2(108 if i != 4 else 52, 6)), Color("9aa5aa"))
			G.jalur(c, G.kurva(m + Vector2(14, 48), m + Vector2(32, 26), m + Vector2(56, 48), 8), Color("2f5f9f"), 3)
		"banjir":
			G.gradasi(c, r, Color("8c9aa0"), Color("b4bfc2"))
			for i in 4:
				var q := Vector2(r.position.x + r.size.x * (0.14 + i * 0.24), b - 34)
				c.draw_rect(Rect2(q + Vector2(-30, -44), Vector2(60, 50)), Color("8a6a4a"))
				G.poli(c, PackedVector2Array([q + Vector2(-40, -42), q + Vector2(40, -42), q + Vector2(32, -64), q + Vector2(-32, -64)]), [BATA, LANGIT, DAUN, KUNYIT][i])
			G.gradasi(c, Rect2(r.position.x, b - 42, r.size.x, 42), Color("9c8360"), Color("7a6242"))
			G.riak(c, Rect2(r.position.x + 6, b - 34, r.size.x - 46, 28), t, 9)
		"pohon":
			G.gradasi(c, r, Color("a9d8ea"), Color("dff0d8"))
			c.draw_rect(Rect2(r.position.x, b - 24, r.size.x, 24), Color("7fae57"))
			for i in 6:
				G.pohon(c, Vector2(r.position.x + r.size.x * (0.1 + i * 0.16), b - 14 + (i % 2) * 6), 0.62 + (i % 3) * 0.1, t)
		"grafik":
			G.kotak(c, r, 8, Color("fbfaf6"), Color("c9cfd1"), 1)
			var a := PackedVector2Array()
			for i in 7:
				a.append(Vector2(r.position.x + 90 + i * (r.size.x - 120) / 6.0, b - 22 - pow(i / 6.0, 1.6) * 96))
			G.jalur(c, a, BATA, 6)
			G.garis(c, Vector2(r.position.x + 80, r.position.y + 12), Vector2(r.position.x + 80, b - 16), LATAR, 2)
			G.garis(c, Vector2(r.position.x + 80, b - 16), Vector2(r.end.x - 14, b - 16), LATAR, 2)
			G.teks(c, Vector2(r.position.x + 74, r.position.y + 24), "12.400", 20, LATAR, 2)
			G.teks(c, Vector2(r.position.x + 74, b - 26), "11.900", 20, LATAR, 2)
		"lampu":
			G.gradasi(c, r, Color("1b2733"), Color("2f4254"))
			for i in 7:
				G.gedung(c, Rect2(r.position.x + 8 + i * (r.size.x - 16) / 7.0, b - 50 - G.acak(i) * 50, (r.size.x - 30) / 7.0, 50 + G.acak(i) * 50), i, Color("34485a"), 0.0)
			G.bulat(c, m + Vector2(0, -30), 18, Color("6d7f8c"))
			G.garis(c, m + Vector2(-26, -56), m + Vector2(26, -4), BATA, 6)
		"langit":
			G.gradasi(c, r, Color("0b1c33"), Color("2c4a68"))
			for i in 30:
				G.bulat(c, r.position + Vector2(8 + G.acak(i) * (r.size.x - 16), 6 + G.acak(i + 8) * 120), 1.4, Color(1, 1, 0.9, 0.8))
			for i in 4:
				var q := r.position + Vector2(r.size.x * (0.2 + i * 0.2), 24 + (i % 2) * 26)
				G.garis(c, q, q + Vector2(34, 26), Color(1, 1, 0.85, 0.7), 3)
		"ponsel":
			G.gradasi(c, r, Color("d7c5ec"), Color("a98fd0"))
			G.kotak(c, Rect2(m + Vector2(-38, -62), Vector2(76, 126)), 10, Color("22292d"))
			G.kotak(c, Rect2(m + Vector2(-32, -52), Vector2(64, 104)), 4, Color("7fc8e8"))
			G.panah(c, m + Vector2(90, -40), m + Vector2(110, 44), BATA, 8)
		"gedung":
			G.gradasi(c, r, Color("c99a7a"), Color("e8cfae"))
			G.gedung(c, Rect2(m + Vector2(-60, -52), Vector2(120, 122)), 3, Color("8a8f93"), 0.0)
			G.jalur(c, PackedVector2Array([m + Vector2(-8, -52), m + Vector2(10, -18), m + Vector2(-14, 12), m + Vector2(12, 40), m + Vector2(0, 68)]), Color("2a2320"), 5)
		"video":
			G.gradasi(c, r, Color("5a6f8a"), Color("8a9fb0"))
			G.wajah(c, m + Vector2(-70, -12), 36, {"baju": "3f8f86"}, t)
			G.bulat(c, m, 25, Color(0, 0, 0, 0.55))
			G.poli(c, PackedVector2Array([m + Vector2(-8, -13), m + Vector2(-8, 13), m + Vector2(14, 0)]), Color.WHITE)
			G.label(c, Vector2(r.end.x - 40, b - 20), "0:03", 20)
		"sampah":
			G.gradasi(c, r, Color("bcd6b0"), Color("8fae84"))
			for i in 5:
				var q := Vector2(r.position.x + r.size.x * (0.14 + i * 0.18), b - 12)
				G.poli(c, PackedVector2Array([q + Vector2(-28, 0), q + Vector2(-32, -46), q + Vector2(-8, -66), q + Vector2(8, -66), q + Vector2(32, -46), q + Vector2(28, 0)]), [Color("4f8fb0"), Color("e9efe9"), Color("5fa86a")][i % 3])
				G.garis(c, q + Vector2(-9, -64), q + Vector2(9, -64), Color("5b4a33"), 4)


func _gambar_atas(c: CanvasItem) -> void:
	if warga.is_empty() or not (fase in ["jalan", "akibat"]):
		return
	var r := Rect2(16, 12, L - 32, 632)
	G.kotak(c, r, 18, Color(LATAR, 0.985), TEPI, 2)
	G.teks(c, Vector2(L * 0.5, 40), "Kabar menyebar di jaringan warga Kota Tunas", 24, TEKS, 1)
	var u := r.size
	var o := r.position
	for i in warga.size():
		for j in range(i + 1, warga.size()):
			if warga[i].p.distance_to(warga[j].p) < 0.2:
				var a: Vector2 = o + warga[i].p * u
				var b: Vector2 = o + warga[j].p * u
				var sm: bool = warga[i].s == warga[j].s and warga[i].s > 0
				c.draw_line(a, b, Color(DAUN if warga[i].s == 2 else BATA, 0.55) if sm else Color(TEPI, 0.45), 3 if sm else 1.5, true)
	for i in warga.size():
		var p: Vector2 = o + warga[i].p * u
		var ww: Color = [Color("56707b"), BATA, DAUN][warga[i].s]
		G.bulat(c, p, 27 if i != 18 else 34, ww)
		G.wajah(c, p + Vector2(0, 3), 14 if i != 18 else 18, DEWI if i == 18 else {"baju": "3f8f86", "rambut": ["2b211d", "4a3528"][i % 2], "kulit": ["c98f62", "a8764c", "dba87c"][i % 3]}.merged({"jilbab": "e6d3c0"} if i % 4 == 1 else {}), t + i, false)
	var y := 606.0
	G.kotak(c, Rect2(36, y - 14, L - 72, 28), 14, TEPI)
	var f2 := _persen(2) / 100.0
	var f1 := _persen(1) / 100.0
	if f2 > 0.03:
		G.kotak(c, Rect2(36, y - 14, (L - 72) * f2, 28), 14, DAUN)
	if f1 > 0.03:
		G.kotak(c, Rect2(L - 36 - (L - 72) * f1, y - 14, (L - 72) * f1, 28), 14, BATA)
	G.teks(c, Vector2(36, 128 - 52), "Paham %d%%" % int(f2 * 100), 22, DAUN.lightened(0.3))
	G.teks(c, Vector2(L - 36, 128 - 52), "Salah paham %d%%" % int(f1 * 100), 22, BATA.lightened(0.3), 2)


func _konsep() -> String:
	return "Sebelum percaya atau membagikan kabar, periksa empat hal: [b]siapa sumbernya, kapan kejadiannya, apakah gambarnya asli dan utuh, serta apa kata ahlinya[/b].\n[color=#f2b33d]Klaim[/color] bisa diuji dengan bukti, jadi bisa benar atau salah. [color=#f2b33d]Opini[/color] adalah penilaian atau perasaan. Opini boleh berbeda, tetapi tidak bisa dipakai sebagai bukti.\nKabar menyesatkan sering memakai bahan asli: foto lama, grafik yang dipotong, atau kutipan yang tidak utuh.\nPada kabar tadi, bukti terkuatnya: [color=#f2b33d]%s[/color]\nKlarifikasi yang baik menyebut fakta dan sumbernya, tidak menghina, dan mengajak orang memeriksa.\n[color=#a9c0c6]Penyederhanaan: semua kabar dan akun di sini rekaan, dan penyebaran di jaringan warga hanya model. Pemeriksaan sungguhan sering butuh lebih dari satu sumber. Kalau ragu, jangan bagikan dulu.[/color]" % kini.b[kini.k]


func _cek() -> Array:
	var o: Array = [["Film itu membosankan.", "Film itu berdurasi 95 menit.", "Film itu diputar pukul 19.00."], ["Warna seragam baru jelek.", "Seragam baru berwarna biru.", "Seragam baru dijual di koperasi."], ["Taman kota lebih menyenangkan daripada pasar.", "Taman kota buka pukul 06.00.", "Taman kota punya dua gerbang."]][rng.randi_range(0, 2)]
	return [
		{"q": "Kalimat mana yang merupakan opini?", "pilihan": o, "benar": 0, "jelas": "Kalimat itu berisi penilaian. Dua lainnya bisa diperiksa benar atau salahnya."},
		{"q": "Kamu menerima kabar mengejutkan di grup keluarga. Apa langkah pertama yang paling baik?", "pilihan": ["Memeriksa sumber dan tanggalnya sebelum meneruskan", "Meneruskan dulu supaya semua waspada", "Memarahi pengirimnya di grup"], "benar": 0, "jelas": "Kabar yang salah menyebar cepat. Memeriksa beberapa menit bisa mencegah banyak orang panik."}]


func _isi_benar() -> void:
	periksa(kini.k)
	for i in 3:
		while tanda[i] == 0 or (tanda[i] == 1) != bool(kini.isi[i][1]):
			tandai(i)
	putus = kini.pt
	bukti = kini.k
	_isi_tulis([PEMBUKA[0], kini.jl[0], AJAKAN[0]])


func _isi_tulis(a: Array) -> void:
	for i in 3:
		while tulis[i] < 0 or opsi[i][tulis[i]] != a[i]:
			ganti_tulis(i)


func _isi_salah() -> void:
	var lain := "tanggal"
	periksa(lain)
	for i in 3:
		while tanda[i] != 1:
			tandai(i)
	putus = (int(kini.pt) + 1) % 4
	bukti = lain
	_isi_tulis([PEMBUKA[1], kini.jl[1], AJAKAN[2]])
