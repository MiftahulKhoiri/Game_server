extends "res://games/education_smp/scripts/proyek/b_dasar.gd"
## Memandu wisatawan: menunjukkan arah, mengatur perjalanan kapal, dan merakit jawaban dalam bahasa Inggris.

const KOTA := Vector2i(6, 5)  # simpang
const TEMPAT := {
	"lighthouse": "mercusuar", "fish market": "pasar ikan", "clinic": "klinik", "library": "perpustakaan", "food stall": "warung makan",
	"mosque": "masjid", "post office": "kantor pos", "park": "taman", "museum": "museum", "harbour": "pelabuhan"}
const TURIS := [
	{"nama": "Emma", "gaya": {"kulit": "f0c8a4", "rambut": "b5713a", "baju": "d9705a", "kacamata": true}},
	{"nama": "Daniel", "gaya": {"kulit": "7a4e34", "rambut": "1f1815", "baju": "4a8f6a", "topi": "e8c25a"}},
	{"nama": "Yuki", "gaya": {"kulit": "f1d3b3", "rambut": "231c1e", "baju": "5a78b0"}},
	{"nama": "Lucas", "gaya": {"kulit": "e6b68e", "rambut": "5a3d28", "baju": "8a5a94", "kumis": true}}]
const KARTU_A := {"lurus1": ["Go straight", "one block"], "lurus2": ["Go straight", "for two blocks"], "lurus3": ["Go straight", "for three blocks"],
	"kiri": ["Turn left", ""], "kanan": ["Turn right", ""], "sisi_kiri": ["It's on", "your left"], "sisi_kanan": ["It's on", "your right"]}
const ARTI := {
	"excuse": "(excuse me) permisi", "how": "bagaimana / berapa", "get": "sampai / pergi ke", "where": "di mana", "could": "bisakah (sopan)", "tell": "memberi tahu", "way": "jalan / arah",
	"looking": "(looking for) mencari", "please": "tolong", "want": "ingin", "visit": "mengunjungi", "island": "pulau", "leave": "berangkat",
	"must": "harus", "after": "setelah", "before": "sebelum", "boat": "perahu", "hours": "jam (lama waktu)", "least": "(at least) paling sedikit",
	"much": "(how much) berapa harganya", "lunch": "makan siang", "open": "buka", "fresh": "segar", "spicy": "pedas",
	"swim": "berenang", "flag": "bendera", "red": "merah", "today": "hari ini", "can": "bisa", "take": "memakan waktu", "foot": "(on foot) berjalan kaki",
	"should": "sebaiknya", "bring": "membawa", "older": "lebih tua", "like": "(would like) ingin", "would": "(would like) ingin",
	"market": "pasar", "fish": "ikan", "time": "waktu / jam", "what": "apa", "need": "perlu", "yesterday": "kemarin", "better": "lebih baik", "why": "mengapa", "which": "yang mana", "class": "kelas", "beach": "pantai", "stall": "warung", "food": "makanan", "rice": "(fried rice) nasi goreng", "long": "(how long) berapa lama", "office": "kantor", "post": "pos"}
## Tanya jawab rakit kalimat. kata: urutan benar; lain: urutan benar lainnya; umpan: kartu yang tidak dipakai.
const RAKIT := {
	1: [
		{"q": "Is the fish fresh?", "kata": ["Yes,", "it", "is", "very", "fresh."], "umpan": ["are"], "id": "Ya, ikannya sangat segar."},
		{"q": "What time does the museum open?", "kata": ["It", "opens", "at", "nine", "o'clock."], "umpan": ["open"], "id": "Museum buka pukul sembilan."},
		{"q": "How much is this fried rice?", "kata": ["It", "is", "fifteen", "thousand", "rupiah."], "umpan": ["are"], "id": "Harganya lima belas ribu rupiah."},
		{"q": "Can we swim here today?", "kata": ["Yes,", "you", "can", "swim", "here."], "umpan": ["swims"], "id": "Ya, kalian bisa berenang di sini."}],
	2: [
		{"q": "Is the food at this stall spicy?", "kata": ["Yes,", "but", "you", "can", "ask", "for", "less chilli."], "umpan": ["asks"], "id": "Ya, tetapi kamu bisa minta cabainya dikurangi."},
		{"q": "Why is there a red flag on the beach?", "kata": ["You", "cannot", "swim", "because", "the waves", "are", "high."], "umpan": ["is"], "id": "Kamu tidak boleh berenang karena ombaknya tinggi."},
		{"q": "What should we bring to the island?", "kata": ["You", "should", "bring", "a hat", "and", "some water."], "lain": [["You", "should", "bring", "some water.", "and", "a hat"]], "umpan": ["brings"], "id": "Sebaiknya kalian membawa topi dan air minum."},
		{"q": "How long does it take on foot?", "kata": ["It", "takes", "about", "ten", "minutes", "on foot."], "umpan": ["take"], "id": "Kira-kira sepuluh menit berjalan kaki."}],
	3: [
		{"q": "Which is older, the lighthouse or the museum?", "kata": ["The lighthouse", "is", "older", "than", "the museum."], "umpan": ["old", "more"], "id": "Mercusuar lebih tua daripada museum."},
		{"q": "What did your class do here yesterday?", "kata": ["We", "went", "to", "the beach", "and", "picked up", "rubbish."], "umpan": ["go", "goes"], "id": "Kami pergi ke pantai dan memungut sampah."},
		{"q": "Would you like to have lunch with us?", "kata": ["Thank you,", "I", "would", "love", "to", "join", "you."], "umpan": ["loves", "joined"], "id": "Terima kasih, aku senang sekali kalau boleh ikut."},
		{"q": "Is it better to go by boat or on foot?", "kata": ["Going", "by boat", "is", "faster", "than", "walking."], "umpan": ["fast", "walk"], "id": "Naik perahu lebih cepat daripada berjalan kaki."}],
}
const TANYA := ["Excuse me, how do I get to the %s?", "Hello! Could you tell me the way to the %s, please?", "Excuse me, I'm looking for the %s. Where is it?"]

var turis: Dictionary
var bangunan := {}      # Vector2i sel -> nama tempat
var tutup: Array = []
var mulai_p := Vector2i.ZERO
var mulai_a := 0
var tujuan := ""
var kunci_arah: Array = []
var ucapan := ""
# babak arah
var susunan: Array = []
var jalan := {}
var idx := 0
var pos_t := Vector2.ZERO
var arah_t := 0.0
var w := 0.0
# babak jadwal
var jadwal: Array = []   # {pergi, tiba, pulang(menit), harga}
var syarat := {}
var kunci_kapal := 0
var p_kapal: Pilihan
var p_kalimat: Pilihan
var kalimat: Array = []
# babak rakit
var soal := {}
var ubin: Array = []     # kartu
var barisan: Array = []  # kartu tersusun
var reaksi := ""
var l_arti: Label


static func info() -> Dictionary:
	return {"id": "pemandu", "judul": "Pemandu Teluk Biru", "mapel": "inggris", "topik": "asking_help", "kelas": 8,
		"tujuan": "Membantu wisatawan dengan petunjuk arah, jadwal, dan jawaban dalam bahasa Inggris.",
		"cara": ["Baca ucapan wisatawan. Ketuk kata berwarna untuk melihat artinya.", "Susun jawabanmu, lalu lihat apa yang ia lakukan.", "Kalau ia tersesat atau bingung, perbaiki kalimatmu."],
		"konsep": "Petunjuk yang jelas: lurus berapa blok, belok ke mana, di sisi mana."}


func _siapkan() -> void:
	penutur = {"nama": "Bu Guru Maya", "gaya": {"baju": "8a5a94", "jilbab": "e9c3b0"}}
	turis = TURIS[rng.randi_range(0, 3)]
	babak = 0
	babak_total = 3
	mutu = []
	susunan = []
	barisan = []
	ubin = []
	jalan = {}
	reaksi = ""
	masalah = "Kapal wisata baru saja merapat dan %s kebingungan mencari jalan. Papan petunjuk di Teluk Biru cuma berbahasa Indonesia. Yuk, bantu pakai bahasa Inggris yang jelas dan sopan!" % turis.nama
	_buat_kota()
	_buat_jadwal()
	soal = (RAKIT[tingkat][rng.randi_range(0, 3)] as Dictionary).duplicate(true)
	_teks_babak()


func _buat_kota() -> void:
	for n in 400:
		var nm: Array = TEMPAT.keys()
		for i in range(nm.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var x = nm[i]
			nm[i] = nm[j]
			nm[j] = x
		var sel: Array = []
		for y in KOTA.y - 1:
			for x in KOTA.x - 1:
				sel.append(Vector2i(x, y))
		bangunan = {}
		for i in 8:
			bangunan[sel.pop_at(rng.randi_range(0, sel.size() - 1))] = nm[i]
		mulai_p = Vector2i(rng.randi_range(0, KOTA.x - 1), KOTA.y - 1)
		mulai_a = 0
		if tingkat >= 2:
			mulai_p = Vector2i(rng.randi_range(0, KOTA.x - 1), rng.randi_range(0, KOTA.y - 1))
			mulai_a = rng.randi_range(0, 3)
		tutup = []
		if tingkat == 3:
			for i in 5:
				var a := Vector2i(rng.randi_range(0, KOTA.x - 2), rng.randi_range(0, KOTA.y - 2))
				tutup.append([a, a + (Vector2i(1, 0) if rng.randf() < 0.5 else Vector2i(0, 1))])
		var ks: Array = bangunan.keys()
		var ts: Vector2i = ks[rng.randi_range(0, ks.size() - 1)]
		tujuan = bangunan[ts]
		kunci_arah = H.pemandu_solusi(mulai_p, mulai_a, ts, KOTA, tutup)
		var belok := kunci_arah.count("kiri") + kunci_arah.count("kanan")
		var uk := kunci_arah.size()
		if tingkat == 1 and belok == 1 and uk == 4:
			break
		if tingkat == 2 and belok >= 1 and uk >= 4 and uk <= 6 and mulai_a != 0:
			break
		if tingkat == 3 and belok >= 2 and uk >= 5 and uk <= 8:
			break
	ucapan = TANYA[rng.randi_range(0, 2)] % tujuan
	pos_t = Vector2(mulai_p)
	arah_t = mulai_a * PI / 2


static func jam12(m: int) -> String:
	var h := m / 60
	return "%d.%02d %s" % [(h + 11) % 12 + 1, m % 60, "a.m." if h < 12 else "p.m."]


static func jam24(m: int) -> String:
	return "%02d.%02d" % [m / 60, m % 60]


## Jam sudah berakhir titik (p.m.), jadi titik penutup kalimat tidak digandakan.
static func _jadwal_kal(a: String, b: String, pergi: String, pulang: String) -> String:
	return "The boat %s at %s and %s back at %s" % [a, pergi, b, pulang]


func _buat_jadwal() -> void:
	# empat kapal; hanya satu yang memenuhi semua syarat
	for n in 2000:
		jadwal = []
		var m := 60 * rng.randi_range(7, 8)
		for i in 4:
			var pergi := m + 30 * rng.randi_range(0, 1)
			var lama: int = 30 * rng.randi_range(1, 2)
			jadwal.append({"pergi": pergi, "tiba": pergi + lama, "pulang": pergi + lama + 30 * rng.randi_range(3, 9), "lama": lama, "harga": 5000 * rng.randi_range(5, 12)})
			m += 90
		syarat = {"orang": 1 if tingkat == 1 else rng.randi_range(2, 4), "awal": 60 * rng.randi_range(8, 11), "akhir": 60 * rng.randi_range(13, 17), "uang": 10000 * rng.randi_range(4, 20), "singgah": 0 if tingkat < 3 else 60 * rng.randi_range(2, 3)}
		var ok: Array = []
		var alasan := {}
		for i in 4:
			var k := periksa_kapal(jadwal[i], syarat)
			if k == "":
				ok.append(i)
			else:
				alasan[k] = true
		if ok.size() == 1 and alasan.size() >= (2 if tingkat < 3 else 3):
			kunci_kapal = ok[0]
			break
	var k: Dictionary = jadwal[kunci_kapal]
	kalimat = [_jadwal_kal("leaves", "comes", jam12(k.pergi), jam12(k.pulang)),
		_jadwal_kal("leaves", "comes", jam12(k.pulang), jam12(k.pergi)),
		_jadwal_kal("leave", "come", jam12(k.pergi), jam12(k.pulang))]
	for i in range(2, 0, -1):
		var j := rng.randi_range(0, i)
		var x = kalimat[i]
		kalimat[i] = kalimat[j]
		kalimat[j] = x


static func periksa_kapal(k: Dictionary, s: Dictionary) -> String:
	if k.pergi <= s.awal:
		return "awal"
	if k.pulang + k.lama >= s.akhir:
		return "akhir"
	if k.harga * s.orang > s.uang:
		return "uang"
	if k.pulang - k.tiba < s.singgah:
		return "singgah"
	return ""


func _teks_babak() -> void:
	match babak:
		0:
			tugas = "1/3 Pandu %s ke %s dengan kartu petunjuk bahasa Inggris." % [turis.nama, TEMPAT[tujuan]]
			var kt: Array = []
			for k in kunci_arah:
				kt.append((" ".join(KARTU_A[k])).strip_edges())
			petunjuk = ["Bayangkan kamu berjalan bersama %s. Kiri dan kanan mengikuti arah hadapnya." % turis.nama,
				"Turn left = belok kiri, turn right = belok kanan. Tutup dengan It's on your left atau right.",
				"Coba: %s." % ". ".join(kt)]
		1:
			tugas = "2/3 Pilih kapal yang cocok untuk %s, lalu kalimat yang memberi tahu jadwalnya." % turis.nama
			petunjuk = ["Cari angka di ucapannya: jam berangkat, jam kembali, dan uang.",
				"The boat (satu benda) memakai leaves dan comes. Comes back adalah jam kapal meninggalkan pulau. Tambahkan lama perjalanannya.",
				"Kapal %s memenuhi semua syaratnya." % ["A", "B", "C", "D"][kunci_kapal]]
			var o: int = syarat.orang
			ucapan = "Thank you! Now %s want to visit the island. " % ("I" if o == 1 else "we")
			ucapan += "%s must leave after %s and be back here before %s " % ["I" if o == 1 else "We", jam12(syarat.awal), jam12(syarat.akhir)]
			if syarat.singgah > 0:
				ucapan += "We need at least %s hours there. " % ["", "", "two", "three"][syarat.singgah / 60]
			ucapan += ("I have %d,000 rupiah." % (syarat.uang / 1000)) if o == 1 else ("There are %s of us, and we have %d,000 rupiah." % [["", "", "two", "three", "four"][o], syarat.uang / 1000])
		2:
			tugas = "3/3 Rakit jawaban: \"%s\"" % soal.id
			petunjuk = ["Mulai dari siapa atau apa yang dibicarakan (subjek), lalu kata kerjanya.",
				"Ada kartu yang tidak dipakai. Periksa kecocokan subjek dengan kata kerja.",
				"Kalimatnya dimulai dengan: %s ..." % " ".join((soal.kata as Array).slice(0, maxi(2, soal.kata.size() - 2)))]
			ucapan = soal.q


func _ganti_babak() -> void:
	susunan = []
	reaksi = ""
	w = 0.0
	_teks_babak()
	isi_ulang_panel()


func _buat_panel(p: VBoxContainer) -> void:
	buang_kartu(ubin)
	barisan = []
	p.add_child(_ucap())
	l_arti = teks_l("Ketuk kata biru untuk artinya.", 20, KUNYIT)
	p.add_child(l_arti)
	if babak == 0:
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", 8)
		g.add_theme_constant_override("v_separation", 6)
		p.add_child(g)
		for k in ["kiri", "kanan", "lurus1", "lurus2", "lurus3", "", "sisi_kiri", "sisi_kanan"]:
			var b: Button
			if k == "":
				b = tombol("Hapus\nterakhir", hapus_akhir, "bata")
			else:
				b = tombol("\n".join(KARTU_A[k]).strip_edges().replace("three blocks", "3 blocks").replace("two blocks", "2 blocks"), tambah.bind(k), "garis")
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			g.add_child(b)
	elif babak == 1:
		p_kapal = pilihan(p, "", ["A", "B", "C", "D"], -1, Callable(), 4)
		p_kapal.visible = false  # dipilih dengan mengetuk baris di papan jadwal
		p.add_child(teks_l("Pilih kapal di papan, lalu kalimatmu:", 20, REDUP))
		p_kalimat = pilihan(p, "", kalimat, -1, Callable(), 1)
		for b in p_kalimat._b:
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.custom_minimum_size.y = 66
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	else:
		p.add_child(teks_l("Ketuk atau seret kartu kata ke garis. Ketuk lagi untuk mengembalikannya.", 20, REDUP))
		_buat_ubin()


## Ucapan wisatawan; kata yang ada di daftar arti bisa diketuk.
func _ucap() -> Control:
	var pn := PanelContainer.new()
	pn.add_theme_stylebox_override("panel", gaya_kotak(Color("fffdf5"), 14, 12))
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.meta_underlined = false
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	r.add_theme_font_size_override("normal_font_size", 22)
	r.add_theme_color_override("default_color", LATAR)
	r.add_theme_constant_override("line_separation", 6)
	var s := ""
	for k in ucapan.split(" "):
		var bersih := k.to_lower().rstrip(".,?!")
		if ARTI.has(bersih) or TEMPAT.has(bersih):
			s += "[url=%s][color=#1f6fae]%s[/color][/url] " % [bersih, k]
		else:
			s += k + " "
	r.text = s
	r.meta_clicked.connect(func(m) -> void: arti(str(m)))
	pn.add_child(r)
	return pn


func arti(k: String) -> void:
	sfx("klik")
	l_arti.text = "%s = %s" % [k, ARTI.get(k, TEMPAT.get(k, ""))]


# --- babak arah ------------------------------------------------------------------------------------------------------

func tambah(k: String) -> void:
	if fase != "atur":
		return
	if susunan.size() >= 10:
		pesan("Petunjuknya sudah panjang. Wisatawan akan lupa! Coba lebih singkat.", BATA)
		return
	sfx("klik")
	susunan.append(k)
	reaksi = ""


func hapus_akhir() -> void:
	if fase == "atur" and not susunan.is_empty():
		sfx("geser")
		susunan.pop_back()


func _sentuh(jenis: String, pos: Vector2) -> void:
	if babak == 1 and jenis == "tekan" and pos.y > 435:
		p_kapal._tekan(clampi(int((pos.y - 435) / 50.0), 0, 3))


# --- babak rakit -----------------------------------------------------------------------------------------------------

func _buat_ubin() -> void:
	var a: Array = (soal.kata as Array) + (soal.umpan as Array)
	var r2 := RandomNumberGenerator.new()
	r2.seed = _benih * 31 + tingkat
	for i in range(a.size() - 1, 0, -1):
		var j := r2.randi_range(0, i)
		var x = a[i]
		a[i] = a[j]
		a[j] = x
	for s in a:
		ubin.append(kartu(Vector2.ZERO, Vector2(maxf(G.lebar_teks(s, 20) + 36, 72), 58), s, Callable(), s))
	_atur_ubin(true)


func _atur_ubin(langsung := false) -> void:
	var x := 40.0
	var y := 524.0
	for k in ubin:
		if x + k.size.x > L - 30:
			x = 40.0
			y += 72
		k.rumah = Vector2(x + k.size.x * 0.5, y)
		x += k.size.x + 12
	x = 36.0
	y = 366.0
	for k in barisan:
		if x + k.size.x > L - 30:
			x = 36.0
			y += 68
		k.ke(Vector2(x + k.size.x * 0.5, y), 0.0 if langsung else 0.18)
		k.set_meta("tempat", Vector2(x + k.size.x * 0.5, y))
		x += k.size.x + 10
	for k in ubin:
		if not (k in barisan):
			k.ke(k.rumah, 0.0 if langsung else 0.18)


func _tata_ulang() -> void:
	if babak == 2 and not ubin.is_empty():
		_atur_ubin(true)


func _kartu_dilepas(k: Control, pos: Vector2) -> bool:
	reaksi = ""
	if not (k in barisan):
		if pos.distance_to(k.rumah) < 16:  # diketuk
			barisan.append(k)
		elif pos.y < 480:
			_sisipkan(k, pos)
	else:
		var tp: Vector2 = k.get_meta("tempat")
		barisan.erase(k)
		if pos.distance_to(tp) >= 16 and pos.y < 480:
			_sisipkan(k, pos)
	_atur_ubin()
	return true


func _sisipkan(k: Control, pos: Vector2) -> void:
	var i := 0
	for b in barisan:
		var q: Vector2 = b.get_meta("tempat")
		if (q.y < pos.y - 34) or (absf(q.y - pos.y) <= 34 and q.x < pos.x):
			i += 1
	barisan.insert(i, k)


func _kalimat_ini() -> Array:
	var a: Array = []
	for k in barisan:
		a.append(k.data)
	return a


static func kalimat_benar(s: Dictionary, a: Array) -> bool:
	return a == s.kata or a in s.get("lain", [])


# --- jalan -----------------------------------------------------------------------------------------------------------

func _boleh_jalan() -> String:
	match babak:
		0:
			if susunan.is_empty():
				return "Belum ada petunjuk. Ketuk kartu di kanan."
			if not str(susunan[-1]).begins_with("sisi"):
				return "Akhiri dengan It's on your left atau It's on your right, supaya ia tahu harus melihat ke mana."
			for i in susunan.size() - 1:
				if str(susunan[i]).begins_with("sisi"):
					return "It's on your left/right cukup sekali, di akhir."
		1:
			if p_kapal.idx < 0 or p_kalimat.idx < 0:
				return "Pilih kapal dan kalimatmu dulu."
		2:
			if barisan.size() < 2:
				return "Susun kartu katanya dulu."
	return ""


func _mulai_jalan() -> void:
	w = 0.0
	idx = 0
	reaksi = ""
	if babak == 0:
		jalan = H.pemandu_jalan(mulai_p, mulai_a, susunan.slice(0, -1), KOTA, tutup)
		pos_t = Vector2(mulai_p)
		arah_t = mulai_a * PI / 2


func _langkah(dt: float) -> void:
	w += dt
	match babak:
		0: _langkah_arah()
		1: _langkah_kapal()
		2:
			if w > 1.6:
				if kalimat_benar(soal, _kalimat_ini()):
					reaksi = "That's very helpful. Thank you so much!"
					babak_selesai(3, "%s paham dan tersenyum lebar. Kalimatmu tepat." % turis.nama, [["Kalimat", " ".join(_kalimat_ini())]])
				else:
					reaksi = "Sorry, I don't understand. Could you say that again?"
					gagal("%s belum paham. %s" % [turis.nama, _bantu_kalimat()])


func _bantu_kalimat() -> String:
	var a := _kalimat_ini()
	for u in soal.umpan:
		if u in a:
			return "Kartu \"%s\" tidak cocok di kalimat ini." % u
	if a.size() < (soal.kata as Array).size():
		return "Masih ada kata yang kurang."
	for i in a.size():
		if a[i] != soal.kata[i]:
			return "Urutannya mulai keliru di kartu ke-%d." % (i + 1)
	return ""


func _langkah_arah() -> void:
	var jj: Array = jalan.jejak
	if idx + 1 < jj.size():
		var f := clampf(w / 0.55, 0, 1)
		pos_t = Vector2(jj[idx][0]).lerp(Vector2(jj[idx + 1][0]), f)
		arah_t = lerp_angle(jj[idx][1] * PI / 2, jj[idx + 1][1] * PI / 2, f)
		if f >= 1:
			idx += 1
			w = 0.0
		return
	if w < 0.7:
		return
	var ts: Vector2i = bangunan.find_key(tujuan)
	if jalan.tabrak:
		reaksi = "Oh, I can't go this way."
		gagal("Jalannya buntu atau sedang diperbaiki. Hitung lagi bloknya, dan ingat arah hadap %s." % turis.nama)
		return
	var s := H.pemandu_sisi(jalan.pos, jalan.arah, ts)
	if s == "":
		var lihat := _yang_dilihat(jalan.pos, jalan.arah, susunan[-1])
		reaksi = "Hmm, this is the %s." % lihat if lihat != "" else "Hmm, I can't see it here."
		gagal("%s berhenti di tempat yang salah%s. Telusuri lagi petunjukmu satu per satu." % [turis.nama, ", di dekat " + TEMPAT[lihat] if lihat != "" else ""])
	elif s != susunan[-1]:
		reaksi = "I'm looking, but it isn't on this side."
		gagal("Tempatnya sudah benar, tetapi sisinya terbalik. Dari arah hadap %s, %s ada di sebelah %s." % [turis.nama, TEMPAT[tujuan], "kiri" if s == "sisi_kiri" else "kanan"])
	else:
		reaksi = "Here it is! Thank you!"
		var lebih := susunan.size() - kunci_arah.size()
		babak_selesai(3 if lebih <= 1 else 2, "\"Here it is! Thank you!\" %s sampai di %s dengan %d petunjuk." % [turis.nama, TEMPAT[tujuan], susunan.size()])


func _yang_dilihat(p: Vector2i, a: int, sisi: String) -> String:
	for s in bangunan:
		if H.pemandu_sisi(p, a, s) == sisi:
			return bangunan[s]
	return ""


func _langkah_kapal() -> void:
	if w < 4.0:
		return
	var k: Dictionary = jadwal[p_kapal.idx]
	var s := periksa_kapal(k, syarat)
	var d := [["Berangkat", jam24(k.pergi)], ["Tiba kembali", jam24(k.pulang + k.lama)], ["Di pulau", G.angka((k.pulang - k.tiba) / 60.0) + " jam"], ["Harga semua", H.rupiah(k.harga * syarat.orang)]]
	if s != "":
		reaksi = {"awal": "Oh no, that's too early for us.", "akhir": "Oh no, that's too late for us.", "uang": "Oh, that's too expensive.", "singgah": "Hmm, we need more time there."}[s]
		if syarat.orang == 1:
			reaksi = reaksi.replace("for us", "for me").replace("we need", "I need")
		gagal({"awal": "Kapalnya berangkat terlalu pagi.", "akhir": "Kapalnya sampai kembali terlalu sore.", "uang": "Uangnya tidak cukup untuk %d orang." % syarat.orang, "singgah": "Waktu di pulau terlalu singkat."}[s] + " Baca lagi syaratnya.", d)
		return
	var kl: String = kalimat[p_kalimat.idx]
	if kl != _jadwal_kal("leaves", "comes", jam12(k.pergi), jam12(k.pulang)):
		reaksi = "Sorry, when does the boat leave?"
		gagal("Kapalnya sudah cocok, tetapi kalimatnya belum. %s" % ("The boat adalah it, jadi kata kerjanya memakai -s: leaves, comes." if "leave at" in kl else "Jam berangkat dan jam kembalinya tertukar."), d)
		return
	reaksi = "Perfect! Let's go!"
	babak_selesai(3, "Kapal %s pas untuk rencana %s." % [["A", "B", "C", "D"][p_kapal.idx], turis.nama], d)


func _siap_lagi() -> void:
	reaksi = ""
	pos_t = Vector2(mulai_p)
	arah_t = mulai_a * PI / 2
	w = 0.0


# --- gambar ----------------------------------------------------------------------------------------------------------

func _uk() -> Vector2:
	return Vector2(minf((L - 90) / 5.0, 190.0), 101.0)


func _px(q: Vector2) -> Vector2:
	var u := _uk()
	return Vector2((L - u.x * 5) * 0.5, 40) + q * u


func _gambar_latar(c: CanvasItem) -> void:
	if babak == 0:
		_latar_kota(c)
		return
	G.langit(c, L, 330, "siang" if babak == 1 else "senja")
	G.gunung(c, L, 300, 90, Color("5f97ad"), 2.0)


func _latar_kota(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-10, -900, L + 20, 1700), Color("8fbf72"))
	var u := _uk()
	for y in KOTA.y:
		c.draw_rect(Rect2(_px(Vector2(0, y)) - Vector2(17, 17), Vector2(u.x * 5 + 34, 34)), Color("e9ddc0"))
	for x in KOTA.x:
		c.draw_rect(Rect2(_px(Vector2(x, 0)) - Vector2(17, 17), Vector2(34, u.y * 4 + 34)), Color("e9ddc0"))
	for y in KOTA.y:
		for x in KOTA.x - 1:
			G.putus(c, _px(Vector2(x, y)) + Vector2(24, 0), _px(Vector2(x + 1, y)) - Vector2(24, 0), Color(1, 1, 1, 0.9), 2, 9)
	for x in KOTA.x:
		for y in KOTA.y - 1:
			G.putus(c, _px(Vector2(x, y)) + Vector2(0, 24), _px(Vector2(x, y + 1)) - Vector2(0, 24), Color(1, 1, 1, 0.9), 2, 9)
	for y in KOTA.y - 1:
		for x in KOTA.x - 1:
			var p := _px(Vector2(x + 0.5, y + 0.5))
			var s := Vector2i(x, y)
			var ok := Rect2(p - u * 0.5 + Vector2(20, 20), u - Vector2(40, 40))
			G.kotak(c, ok, 8, Color("7fb163"))
			if bangunan.has(s):
				_gedung_kecil(c, p, bangunan[s], ok)
			else:
				for i in 3:
					var q := ok.position + Vector2(18 + (ok.size.x - 36) * G.acak(x * 7 + y * 13 + i), ok.size.y - 6 - 8 * G.acak(x + y * 5 + i * 3))
					if (x + y + i) % 2:
						G.semak(c, q, 0.55)
					else:
						G.pohon(c, q, 0.36)
	for a in tutup:
		var m := _px((Vector2(a[0]) + Vector2(a[1])) * 0.5)
		G.kotak(c, Rect2(m - Vector2(24, 13), Vector2(48, 26)), 4, Color("f7f2e4"), Color("c23b2c"), 3)
		for i in 3:
			G.garis(c, m + Vector2(-18 + i * 14, 9), m + Vector2(-9 + i * 14, -9), Color("d9463a"), 5)


func _gedung_kecil(c: CanvasItem, p: Vector2, n: String, r: Rect2) -> void:
	var w0: Color = {"lighthouse": Color("cf4f3e"), "fish market": Color("4a8fb0"), "clinic": Color("d9463a"), "library": Color("b07a4c"), "food stall": Color("e0a33e"), "mosque": Color("4fa07a"), "post office": Color("d9743a"), "park": Color("5f9a4a"), "museum": Color("a78fb8"), "harbour": Color("3f6f8f")}[n]
	G.kotak(c, r, 8, w0.lerp(Color("fff6e0"), 0.66), w0, 3)
	var q := Vector2(p.x, r.position.y + 21)
	match n:
		"lighthouse":
			G.poli(c, PackedVector2Array([q + Vector2(-7, 14), q + Vector2(-4, -9), q + Vector2(4, -9), q + Vector2(7, 14)]), w0)
			c.draw_rect(Rect2(q + Vector2(-6, -2), Vector2(12, 6)), Color.WHITE)
			G.bulat(c, q + Vector2(0, -11), 5, KUNYIT)
		"clinic":
			c.draw_rect(Rect2(q + Vector2(-4, -13), Vector2(8, 26)), w0)
			c.draw_rect(Rect2(q + Vector2(-13, -4), Vector2(26, 8)), w0)
		"mosque":
			G.poli(c, G.titik_elips(q + Vector2(0, 2), 13, 13, PI, TAU, 14), w0)
			c.draw_rect(Rect2(q + Vector2(-15, 2), Vector2(30, 11)), w0.darkened(0.15))
			G.garis(c, q + Vector2(0, -10), q + Vector2(0, -16), w0.darkened(0.2), 2)
		"fish market":
			G.elips(c, q, 14, 8, w0)
			G.poli(c, PackedVector2Array([q + Vector2(-10, 0), q + Vector2(-22, -9), q + Vector2(-22, 9)]), w0)
			G.bulat(c, q + Vector2(8, -2), 2, Color.WHITE)
		"library":
			for k in [-1, 1]:
				G.poli(c, PackedVector2Array([q + Vector2(0, -8), q + Vector2(k * 18, -12), q + Vector2(k * 18, 9), q + Vector2(0, 13)]), Color("fffdf5") if k > 0 else Color("efe2c6"))
			G.garis(c, q + Vector2(0, -8), q + Vector2(0, 13), w0, 3)
		"food stall":
			G.poli(c, G.titik_elips(q, 16, 14, 0, PI, 14), Color("fffdf5"))
			G.poli(c, G.titik_elips(q + Vector2(0, 1), 13, 9, PI, TAU, 14), w0)
		"post office":
			c.draw_rect(Rect2(q + Vector2(-17, -10), Vector2(34, 22)), Color("fffdf5"))
			G.jalur(c, PackedVector2Array([q + Vector2(-17, -10), q + Vector2(0, 4), q + Vector2(17, -10)]), w0, 3)
		"park":
			G.pohon(c, q + Vector2(-10, 14), 0.24)
			G.pohon(c, q + Vector2(10, 14), 0.24)
		"museum":
			G.poli(c, PackedVector2Array([q + Vector2(-18, -4), q + Vector2(0, -14), q + Vector2(18, -4)]), w0)
			for i in 4:
				c.draw_rect(Rect2(q + Vector2(-15 + i * 8.5, -3), Vector2(4.5, 12)), w0)
			c.draw_rect(Rect2(q + Vector2(-18, 9), Vector2(36, 4)), w0)
		"harbour":
			G.garis(c, q + Vector2(0, -12), q + Vector2(0, 12), w0, 4)
			c.draw_arc(q, 12, 0.2, PI - 0.2, 14, w0, 4, true)
			G.garis(c, q + Vector2(-7, -5), q + Vector2(7, -5), w0, 4)
	G.teks(c, Vector2(p.x, r.end.y - 13), n, 20, LATAR, 1)


func _gambar(c: CanvasItem) -> void:
	match babak:
		0: _gambar_arah(c)
		1: _gambar_kapal(c)
		2: _gambar_rakit(c)


func _gambar_arah(c: CanvasItem) -> void:
	if jalan.has("jejak") and fase in ["jalan", "akibat"]:
		var a := PackedVector2Array()
		for i in mini(idx + 1, jalan.jejak.size()):
			a.append(_px(Vector2(jalan.jejak[i][0])))
		a.append(_px(pos_t))
		G.jalur(c, a, Color(LANGIT.darkened(0.3), 0.75), 8)
	var p := _px(pos_t)
	var h := Vector2.UP.rotated(arah_t)
	G.bayang(c, p + Vector2(0, 14), 20, 7)
	G.poli(c, PackedVector2Array([p + h * 44, p + h * 26 + h.orthogonal() * 14, p + h * 26 - h.orthogonal() * 14]), BATA)
	G.bulat(c, p, 25, Color("fffdf5"))
	G.cincin(c, p, 25, BATA, 4)
	G.wajah(c, p + Vector2(0, 2), 14, turis.gaya, t, false)
	# urutan petunjuk
	var y0 := 476.0
	G.kotak(c, Rect2(12, y0, L - 24, 170), 14, Color(LATAR, 0.95), TEPI, 2)
	G.teks(c, Vector2(28, y0 + 22), "Petunjukmu", 20, KUNYIT)
	if susunan.is_empty():
		G.teks(c, Vector2(28, y0 + 74), "Ketuk kartu di kanan. %s menghadap ke arah segitiga merah." % turis.nama, 20, REDUP)
	var lb := (L - 60) / 5.0
	var ak := _kartu_aktif()
	for i in susunan.size():
		var r := Rect2(26 + (i % 5) * (lb + 2), y0 + 40 + (i / 5) * 63, lb - 4, 58)
		G.kotak(c, r, 9, Color("2f6b8f") if i != ak else Color("4f9fd0"), KUNYIT, 3 if i == ak else 0)
		var k: Array = KARTU_A[susunan[i]]
		if k[1] == "":
			G.teks(c, r.get_center(), k[0], 20, TEKS, 1)
		else:
			G.teks(c, r.get_center() - Vector2(0, 13), k[0], 20, TEKS, 1)
			G.teks(c, r.get_center() + Vector2(0, 13), k[1], 20, TEKS, 1)
	if reaksi != "":
		var kiri := p.x > L * 0.55
		var x := p.x - 330 if kiri else p.x + 40
		balon(c, Vector2(clampf(x, 14, L - 330), p.y + 40 if p.y < 200 else p.y - 110), 310, reaksi, p + Vector2(-20 if kiri else 20, 24 if p.y < 200 else -24))


func _kartu_aktif() -> int:
	if fase != "jalan" or not jalan.has("jejak"):
		return -1
	var n := 0
	for i in susunan.size() - 1:
		n += int(str(susunan[i]).right(1)) if str(susunan[i]).begins_with("lurus") else 1
		if idx < n:
			return i
	return susunan.size() - 1


func _gambar_kapal(c: CanvasItem) -> void:
	G.awan_jalan(c, L, t, 3, 20)
	var k = jadwal[p_kapal.idx] if p_kapal != null and is_instance_valid(p_kapal) and p_kapal.idx >= 0 else null
	var f := clampf(w / 3.6, 0, 1) if fase in ["jalan", "akibat"] and k != null else 0.0
	G.elips(c, Vector2(L * 0.84, 312), 120, 38, Color("7fae57"))
	G.kelapa(c, Vector2(L * 0.81, 292), 0.6, t)
	G.kelapa(c, Vector2(L * 0.87, 290), 0.5, t, -20)
	G.laut(c, Rect2(-10, 304, L + 20, 420), t, Color("3aa0b8"), Color("0f4d6e"))
	G.riak(c, Rect2(0, 320, L, 40), t, 8)
	c.draw_rect(Rect2(-10, 296, 150, 14), Color("8a623c"))
	for i in 3:
		G.garis(c, Vector2(20 + i * 48, 308), Vector2(20 + i * 48, 350), Color("6b452c"), 8)
	G.orang(c, Vector2(56, 297), 0.8, turis.gaya, t)
	var x := 200.0
	var cermin := false
	if k != null and f > 0:
		var a := f * 1.1
		if a < 0.4:
			x = lerpf(200, L * 0.7, smoothstep(0, 1, a / 0.4))
		elif a < 0.7:
			x = L * 0.7
		else:
			x = lerpf(L * 0.7, 200, smoothstep(0, 1, minf((a - 0.7) / 0.4, 1)))
			cermin = true
	G.perahu(c, Vector2(x, G.ombak(x, 322, t)), 0.95, sin(t * 1.4) * 0.03, Color("d9583f"), true, cermin)
	if k != null and fase in ["jalan", "akibat"]:
		var m := int(lerpf(k.pergi, k.pulang + k.lama, f) / 5) * 5
		G.label(c, Vector2(L * 0.5, 40), jam12(m), 30, KUNYIT)
	if reaksi != "":
		balon(c, Vector2(96, 120), 380, reaksi, Vector2(70, 200))
	# papan jadwal
	var r := Rect2(16, 388, L - 32, 258)
	G.kotak(c, r, 14, Color("20313a"), Color("c9b98f"), 4, 8)
	var kol := [0.03, 0.15, 0.37, 0.59, 0.97]
	var jd := ["Boat", "Leaves", "Arrives", "Comes back", "Price (each)"]
	for i in 5:
		G.teks(c, Vector2(r.position.x + r.size.x * kol[i], r.position.y + 28), jd[i], 21, KUNYIT, 0 if i < 4 else 2)
	c.draw_line(r.position + Vector2(14, 48), r.position + Vector2(r.size.x - 14, 48), TEPI, 2)
	for j in 4:
		var y := r.position.y + 72 + j * 49
		var q: Dictionary = jadwal[j]
		if k != null and p_kapal.idx == j:
			G.kotak(c, Rect2(r.position.x + 10, y - 22, r.size.x - 20, 44), 8, Color("2c5262"), KUNYIT, 2)
		var s := [["A", "B", "C", "D"][j], jam12(q.pergi), jam12(q.tiba), jam12(q.pulang), H.rupiah(q.harga)]
		for i in 5:
			G.teks(c, Vector2(r.position.x + r.size.x * kol[i], y), s[i], 22, TEKS, 0 if i < 4 else 2)
	G.label(c, Vector2(L * 0.56, 366), "The trip back takes the same time as the trip there.", 20)


func _gambar_rakit(c: CanvasItem) -> void:
	G.matahari(c, Vector2(L * 0.6, 250), 34, Color("ffd9a0"))
	G.laut(c, Rect2(-10, 262, L + 20, 34), t, Color("e39a72"), Color("8a5a74"), 2.0)
	G.tanah(c, L, 290, Color("e6cc9a"))
	G.kelapa(c, Vector2(L * 0.93, 306), 1.0, t)
	G.orang(c, Vector2(L * 0.2, 312), 1.25, turis.gaya, t, {"angkat": "helpful" in reaksi})
	G.orang(c, Vector2(L * 0.78, 312), 1.2, penutur.gaya, t)
	balon(c, Vector2(L * 0.27, 40), L * 0.36, reaksi if reaksi != "" else soal.q, Vector2(L * 0.235, 170))
	if fase == "jalan":
		balon(c, Vector2(L * 0.56, 150), L * 0.24, ". . .".left(1 + (int(w * 4) % 3) * 2), Vector2(L * 0.745, 200))
	G.kotak(c, Rect2(16, 326, L - 32, 148), 14, Color(LATAR, 0.9), TEPI, 2)
	for i in 2:
		c.draw_line(Vector2(36, 399 + i * 67), Vector2(L - 36, 399 + i * 67), REDUP, 2)
	if barisan.is_empty():
		G.teks(c, Vector2(L * 0.5, 366), "Susun jawabanmu di sini", 22, REDUP, 1)
	G.kotak(c, Rect2(16, 484, L - 32, 164), 14, Color(LATAR, 0.72))


func _konsep() -> String:
	return "Petunjuk arah yang baik selalu punya tiga bagian: [b]berapa jauh, belok ke mana, dan di sisi mana[/b].\n[color=#f2b33d]Go straight for two blocks. Turn left. It's on your right.[/color]\nKalimat petunjuk langsung memakai kata kerja dasar: go, turn, take. Kiri dan kanan mengikuti orang yang berjalan, bukan peta.\nUntuk jadwal dan fakta, pakai simple present. Subjek tunggal (it, the boat, the museum) memakai kata kerja berakhiran -s:\n[color=#f2b33d]The boat leaves at %s It costs %d,000 rupiah.[/color]\nSupaya sopan, mulailah dengan [color=#f2b33d]Excuse me[/color] atau [color=#f2b33d]Could you ..., please?[/color]\n[color=#a9c0c6]Penyederhanaan: semua blok di peta sama panjang. Jam ditulis dengan titik seperti gaya Inggris; gaya Amerika memakai titik dua (9:30).[/color]" % [jam12(jadwal[kunci_kapal].pergi), jadwal[kunci_kapal].harga / 1000]


func _cek() -> Array:
	var b: Array = [["museum", "opens", "open", "opening"], ["bus", "leaves", "leave", "leaving"], ["shop", "closes", "close", "closing"]][rng.randi_range(0, 2)]
	var j := rng.randi_range(7, 11)
	return [
		{"q": "The %s ___ at %d.30 a.m. every day." % [b[0], j], "pilihan": [b[1], b[2], b[3]], "benar": 0, "jelas": "The %s = it (tunggal), dan ini kebiasaan setiap hari, jadi %s." % [b[0], b[1]]},
		{"q": "Wisatawan berjalan ke arah selatan (ke bawah pada peta). Kamu berkata \"Turn left\". Pada peta, ia berbelok ke mana?", "pilihan": ["Ke timur (kanan peta)", "Ke barat (kiri peta)", "Kembali ke utara"], "benar": 0, "jelas": "Saat menghadap selatan, tangan kirimu menunjuk ke timur."}]


func _isi_benar() -> void:
	match babak:
		0:
			susunan = []
			for k in kunci_arah:
				tambah(k)
		1:
			p_kapal.isi(kunci_kapal)
			var k: Dictionary = jadwal[kunci_kapal]
			p_kalimat.isi(kalimat.find(_jadwal_kal("leaves", "comes", jam12(k.pergi), jam12(k.pulang))))
		2:
			_rakit(soal.kata)


func _rakit(a: Array) -> void:
	barisan = []
	_atur_ubin(true)
	for s in a:
		for k in ubin:
			if k.data == s and not (k in barisan):
				jatuhkan(k, k.rumah)
				break


func _isi_salah() -> void:
	match babak:
		0:
			susunan = []
			tambah("kiri")
			tambah("kiri")
			tambah("sisi_kiri" if kunci_arah[-1] == "sisi_kanan" else "sisi_kanan")
		1:
			p_kapal.isi((kunci_kapal + 1) % 4)
			p_kalimat.isi(0)
		2:
			var a: Array = (soal.kata as Array).duplicate()
			a.reverse()
			_rakit(a)
