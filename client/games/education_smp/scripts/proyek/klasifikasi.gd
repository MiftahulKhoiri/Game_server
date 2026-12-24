extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Kunci determinasi: pemain menyusun ciri ya/tidak di cabang, lalu tiap makhluk menuruni cabang menurut cirinya.

const S := preload("res://games/education_smp/scripts/proyek/satwa.gd")
const NAMA := {"katak": "Katak", "ular": "Ular", "ikan": "Ikan", "kupu": "Kupu-kupu", "laba": "Laba-laba", "siput": "Siput", "kelelawar": "Kelelawar", "ayam": "Ayam", "cacing": "Cacing", "belalang": "Belalang", "penyu": "Penyu", "padi": "Padi", "paku": "Paku", "jamur": "Jamur"}
const CATATAN := {
	"katak": "Bertulang belakang. Kulit licin berlendir. Kaki belakang panjang untuk melompat.",
	"ular": "Bertulang belakang, badan panjang, tanpa kaki, kulit kering bersisik.",
	"ikan": "Bertulang belakang, berinsang (bernapas dalam air), bersirip, tubuhnya licin berlendir.",
	"kupu": "Tanpa tulang belakang. Enam kaki beruas-ruas, dua pasang sayap.",
	"laba": "Tanpa tulang belakang. Delapan kaki beruas-ruas, tidak bersayap.",
	"siput": "Tanpa tulang belakang, badan lunak berlendir, membawa cangkang.",
	"kelelawar": "Bertulang belakang, terbang dengan sayap, menyusui anaknya.",
	"ayam": "Bertulang belakang, bersayap, badannya tertutup bulu unggas, bertelur.",
	"cacing": "Tanpa tulang belakang, badan bergelang-gelang dan berlendir, tanpa kaki.",
	"belalang": "Tanpa tulang belakang. Enam kaki beruas-ruas, bersayap, kaki belakang untuk melompat.",
	"penyu": "Bertulang belakang, bertempurung keras, kakinya seperti dayung.",
	"padi": "Tumbuhan. Membuat makanan sendiri dengan fotosintesis. Berbunga dan berbiji.",
	"paku": "Tumbuhan paku. Berfotosintesis, tidak berbunga, berkembang biak dengan spora.",
	"jamur": "Tidak berfotosintesis, menyerap makanan dari sisa makhluk hidup. Punya spora."}
const CIRI := {
	"Bertulang belakang": ["katak", "ular", "ikan", "kelelawar", "ayam", "penyu"],
	"Punya sayap": ["kupu", "kelelawar", "ayam", "belalang"],
	"Kaki beruas-ruas": ["kupu", "laba", "belalang"],
	"Berkaki delapan": ["laba"],
	"Menyusui anaknya": ["kelelawar"],
	"Berbulu unggas": ["ayam"],
	"Berfotosintesis": ["padi", "paku"],
	"Berbunga": ["padi"],
	"Punya spora": ["paku", "jamur"],
	"Berinsang": ["ikan"],
	"Bercangkang keras": ["siput", "penyu"],
	"Tubuh berlendir": ["katak", "ikan", "siput", "cacing"],
	"Kaki pelompat": ["katak", "belalang"]}
const JEBAK := ["Kelihatan lucu", "Menakutkan", "Ukurannya besar"]
const YD := [46.0, 158.0, 270.0, 384.0]

var satwa: Array = []
var tangan: Array = []
var kunci := {}          # idx simpul -> ciri
var pasang := {}         # idx simpul -> Kartu
var kartu2: Array = []
var pilih := 0
var catatan_l: Label
var foto_b: Array = []
var w := 0.0
var letak: Array = []    # per satwa: {s: simpul, dari, m: mulai, p: kemajuan, diam}
var macet := -1


static func info() -> Dictionary:
	return {"id": "klasifikasi", "judul": "Detektif Makhluk Hidup", "mapel": "ipa", "topik": "klasifikasi", "kelas": 7,
		"tujuan": "Menyusun kunci determinasi yang memisahkan setiap makhluk hidup.",
		"cara": ["Ketuk foto untuk membaca catatan lapangan Naya.", "Seret kartu ciri ke kotak cabang: kiri untuk ya, kanan untuk tidak.", "Jalankan. Setiap foto harus berakhir sendirian di kotaknya."],
		"konsep": "Kunci determinasi memakai ciri yang jelas dan bisa diamati."}


static func cocok(ciri: String, id: String) -> bool:
	return CIRI.has(ciri) and id in CIRI[ciri]


## Cari susunan ciri (kedalaman <= 3) yang memisahkan semua anggota. {} bila tak ada; kunci "ok" = penanda berhasil.
static func susun(anggota: Array, ciri: Array, simpul := 0) -> Dictionary:
	if anggota.size() <= 1:
		return {"ok": ""}
	if simpul > 6:
		return {}
	for s in ciri:
		var ya := anggota.filter(func(a): return cocok(s, a))
		if ya.is_empty() or ya.size() == anggota.size():
			continue
		var tidak := anggota.filter(func(a): return not cocok(s, a))
		var sisa := ciri.filter(func(k): return k != s)
		var kr := susun(ya, sisa, simpul * 2 + 1)
		if kr.is_empty():
			continue
		var dipakai := kr.values()
		var kn := susun(tidak, sisa.filter(func(k): return not k in dipakai), simpul * 2 + 2)
		if kn.is_empty():
			continue
		var o := kr.merged(kn)
		o[simpul] = s
		return o
	return {}


func _acak_larik(a: Array) -> Array:
	var b := a.duplicate()
	for i in range(b.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var x = b[i]
		b[i] = b[j]
		b[j] = x
	return b


func _siapkan() -> void:
	penutur = {"nama": "Paman Dul", "gaya": {"baju": "c98a3a", "kulit": "a8714a", "topi": "5f7a4a", "kumis": true}}
	pasang = {}
	kartu2 = []
	foto_b = []
	pilih = 0
	var n := 3 + tingkat
	for k in 400:
		satwa = _acak_larik(NAMA.keys()).slice(0, n)
		kunci = susun(satwa, _acak_larik(CIRI.keys()))
		if kunci.is_empty():
			continue
		kunci.erase("ok")
		if kunci.size() == n - 1:
			break
	tangan = kunci.values()
	for s in _acak_larik(CIRI.keys()):
		if tangan.size() < n + 1 and not s in tangan:
			tangan.append(s)
	tangan.append_array(_acak_larik(JEBAK).slice(0, [0, 1, 1][tingkat - 1]))
	tangan = _acak_larik(tangan)
	masalah = "Naya memotret banyak makhluk di sekitar sawah dan kali tempatku memancing, tapi fotonya tercampur semua. Kakek Arsa punya cara: ajukan pertanyaan ya atau tidak tentang cirinya, sampai setiap makhluk punya kotaknya sendiri."
	if tingkat > 1:
		masalah = "Anak-anak SD mau belajar memakai kunci buatan kalian. Raka menyumbang kartu ciri juga, tapi ada yang cuma pendapat dia. Pilih ciri yang siapa pun akan menjawab sama."
	tugas = "Susun kunci yang memisahkan %d makhluk. Bintang tiga: pakai tepat %d ciri." % [n, n - 1]
	petunjuk = [
		"Cari ciri yang membagi kelompok hampir sama banyak. Itu cocok di kotak paling atas.",
		"Setelah kotak pertama, urus kelompok kiri dan kanan sendiri-sendiri. Jangan pakai ciri yang tergantung pendapat, seperti lucu atau besar.",
		"Kotak paling atas: \"%s\"." % kunci[0] + (" Cabang ya: \"%s\"." % kunci[1] if kunci.has(1) else "") + (" Cabang tidak: \"%s\"." % kunci[2] if kunci.has(2) else "")]
	_siap_lagi()


func _buat_panel(p: VBoxContainer) -> void:
	p.add_child(teks_l("Foto lapangan (ketuk)", 20, REDUP))
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	p.add_child(g)
	for i in satwa.size():
		var b := tombol("", _ketuk_foto.bind(i), "garis")
		b.custom_minimum_size = Vector2(100, 88)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.draw.connect(func() -> void:
			G.kotak(b, Rect2(5, 5, b.size.x - 10, b.size.y - 10), 8, Color("dcebd2"), KUNYIT, 4 if pilih == i else 0)
			S.gambar(b, satwa[i], b.size * 0.5, 0.74))
		g.add_child(b)
		foto_b.append(b)
	var k := PanelContainer.new()
	k.add_theme_stylebox_override("panel", gaya_kotak(KARTU_W, 10, 12))
	catatan_l = teks_l("", 20)
	k.add_child(catatan_l)
	p.add_child(k)
	_ketuk_foto(0)
	for i in tangan.size():
		kartu2.append(kartu(Vector2.ZERO, Vector2(196, 56), tangan[i], Callable(), tangan[i]))
	_tata_ulang()


func _ketuk_foto(i: int) -> void:
	pilih = i
	catatan_l.text = "%s. %s" % [NAMA[satwa[i]], CATATAN[satwa[i]]]
	for b in foto_b:
		b.queue_redraw()


func _tata_ulang() -> void:
	for i in kartu2.size():
		var k: Kartu = kartu2[i]
		if not is_instance_valid(k):
			continue
		k.rumah = Vector2((i % 4 + 0.5) * L / 4, 536 + int(i / 4.0) * 66)
		var s = pasang.find_key(k)
		k.position = (k.rumah if s == null else _simpul(s)) - k.size * 0.5


func _simpul(i: int) -> Vector2:
	var d := 0
	var awal := 0
	while i > awal * 2:
		awal = awal * 2 + 1
		d += 1
	return Vector2(22 + (i - awal + 0.5) * (L - 44) / pow(2, d), YD[d])


static func _induk(i: int) -> int:
	return int((i - 1) / 2.0)


## Kotak cabang terbuka bila induknya sudah berisi.
func _terbuka(i: int) -> bool:
	return i == 0 or (pasang.has(_induk(i)) and _terbuka(_induk(i)))


func _kartu_dilepas(k: Control, pos: Vector2) -> bool:
	var asal = pasang.find_key(k)
	for i in 7:
		if _terbuka(i) and Rect2(_simpul(i) - Vector2(104, 50), Vector2(208, 100)).has_point(pos):
			if asal == i:
				k.ke(_simpul(i))
				return true
			var lama = pasang.get(i)
			if asal != null:
				pasang.erase(asal)
			pasang[i] = k
			k.ke(_simpul(i))
			if lama != null:
				if asal != null:
					pasang[asal] = lama
					lama.ke(_simpul(asal))
				else:
					lama.pulang()
			_rapikan()
			return true
	if asal != null:
		pasang.erase(asal)
		_rapikan()
	return false


## Cabut kartu yang kotaknya tidak lagi terhubung ke atas.
func _rapikan() -> void:
	for i in range(1, 7):
		if pasang.has(i) and not _terbuka(i):
			pasang[i].pulang()
			pasang.erase(i)


func _boleh_jalan() -> String:
	return "" if pasang.has(0) else "Kotak paling atas masih kosong. Seret satu kartu ciri ke sana."


func _siap_lagi() -> void:
	w = 0.0
	macet = -1
	letak = []


func _mulai_jalan() -> void:
	_siap_lagi()
	for i in satwa.size():
		letak.append({"s": 0, "dari": 0, "m": 0.4 + i * 0.7, "p": 0.0, "diam": false})


func _langkah(dt: float) -> void:
	w += dt
	var semua := true
	for i in letak.size():
		var o: Dictionary = letak[i]
		if o.diam:
			continue
		semua = false
		if w < o.m:
			continue
		o.p += dt / 0.6
		if o.p < 1.0:
			continue
		if not pasang.has(o.s):
			o.diam = true
			o.p = 1.0
			sfx("jatuh")
			percik(_simpul(o.s) + Vector2(0, 20), "kilau", 6)
			continue
		var s: String = pasang[o.s].data
		if s in JEBAK:
			macet = o.s
			gagal("Berhenti! \"%s\" itu pendapat, bukan ciri tetap. Orang lain bisa menjawab berbeda, jadi kuncinya tidak bisa dipakai." % s)
			return
		o.dari = o.s
		o.s = o.s * 2 + (1 if cocok(s, satwa[i]) else 2)
		o.p = 0.0
	if semua:
		_nilai()


func _nilai() -> void:
	var kotak := {}
	for i in letak.size():
		kotak[letak[i].s] = kotak.get(letak[i].s, []) + [NAMA[satwa[i]]]
	for s in kotak:
		if kotak[s].size() > 1:
			gagal("%s masih sekotak. Tambahkan ciri yang membedakan mereka%s." % [_gabung(kotak[s]), "" if s < 7 else " (cabang ini sudah penuh, jadi ubah ciri di atasnya)"], [["Kotak terisi", "%d dari %d" % [kotak.size(), satwa.size()]]])
			return
	var n := pasang.size()
	var hemat := n == satwa.size() - 1
	berhasil(3 if hemat else 2, "Setiap makhluk punya kotak sendiri! " + ("Kuncimu juga hemat: tidak ada pertanyaan yang sia-sia." if hemat else "Tapi ada pertanyaan yang tidak memisahkan siapa pun."), [["Ciri dipakai", str(n)], ["Paling hemat", str(satwa.size() - 1)]])


func _gabung(a: Array) -> String:
	return a[0] + " dan " + a[1] if a.size() == 2 else ", ".join(a.slice(0, -1)) + ", dan " + a[-1]


func _gambar_latar(c: CanvasItem) -> void:
	c.draw_rect(Rect2(-10, -900, L + 20, 1600), Color("6b4a30"))
	for i in 12:
		G.gradasi(c, Rect2(-10, i * 56, L + 20, 54), Color("94693f").lightened(G.acak(i) * 0.07), Color("825a37"))
		for j in 3:
			var x := G.acak(i * 3 + j) * L
			c.draw_line(Vector2(x, i * 56 + 14 + j * 13), Vector2(x + 90, i * 56 + 14 + j * 13), Color(0.3, 0.18, 0.08, 0.18), 2, true)
	G.kotak(c, Rect2(12, 8, L - 24, 484), 10, Color("f6efd9"), Color("d8c79a"), 2, 14)
	for i in 21:
		c.draw_line(Vector2(20, 34 + i * 22), Vector2(L - 20, 34 + i * 22), Color(0.45, 0.62, 0.7, 0.2), 1.0)
	for q in [Vector2(60, 64), Vector2(L - 70, 54)]:
		for i in 6:
			G.elips(c, q + Vector2(i * 11 - 28, sin(i * 0.8) * 8 + (8 if i % 2 else -8)), 12, 5, Color("a9c48a"), 0.6 if i % 2 else -0.6)
		G.jalur(c, G.kurva(q + Vector2(-38, 6), q + Vector2(0, -8), q + Vector2(40, 6), 10), Color("8aa86a"), 2)


func _gambar(c: CanvasItem) -> void:
	for i in 7:
		if not (pasang.has(i) and _terbuka(i)):
			continue
		for k in 2:
			var a := _simpul(i) + Vector2(0, 26)
			var b := _simpul(i * 2 + 1 + k) + Vector2(0, -30)
			var y := a.y + 22
			var wr := Color("3f9470") if k == 0 else Color("c2573b")
			G.jalur(c, PackedVector2Array([a, Vector2(a.x, y), Vector2(b.x, y), b]), wr, 5)
			G.label(c, Vector2(lerpf(a.x, b.x, 0.5 if i < 3 else 0.76), y), "ya" if k == 0 else "tidak", 20, G.PUTIH, wr)
	for i in 15:
		if not _terbuka(i) or pasang.has(i):
			continue
		var p := _simpul(i)
		var lb := 196.0 if i < 7 else minf(104.0, (L - 44) / 8.0 - 8)
		var r := Rect2(p - Vector2(lb * 0.5, 28 if i < 7 else 24), Vector2(lb, 56 if i < 7 else 88))
		G.kotak(c, r, 12, Color(1, 1, 1, 0.55), Color("b79f62"), 2)
		if fase == "atur" or fase == "buka":
			G.teks(c, r.get_center(), "taruh ciri" if i == 0 else ("ciri / kotak" if i < 7 else "kotak"), 20, Color("8d7a48"), 1)
	if macet >= 0:
		G.kotak(c, Rect2(_simpul(macet) - Vector2(108, 38), Vector2(216, 76)).grow(sin(t * 8) * 3), 16, Color(BATA, 0.35), BATA, 4)


func _jml(s: int) -> int:
	var n := 0
	for o in letak:
		if o.diam and o.s == s:
			n += 1
	return n


func _gambar_atas(c: CanvasItem) -> void:
	var isi := {}
	for i in letak.size():
		var o: Dictionary = letak[i]
		if w < o.m:
			continue
		var ke := _simpul(o.s)
		var p: Vector2
		if o.dari == o.s:
			p = Vector2(L * 0.5, -60).lerp(ke, minf(o.p, 1.0))
		else:
			var a := _simpul(o.dari)
			var bl := Vector2(ke.x, a.y + 48)
			var f: float = smoothstep(0, 1, minf(o.p, 1.0))
			p = a.lerp(Vector2(a.x, bl.y), f * 4) if f < 0.25 else (Vector2(a.x, bl.y).lerp(bl, (f - 0.25) * 2) if f < 0.75 else bl.lerp(ke, (f - 0.75) * 4))
		if o.diam:
			var n: int = isi.get(o.s, 0)
			isi[o.s] = n + 1
			p += Vector2(n * 24 - (_jml(o.s) - 1) * 12, 18 + n * 12)
		var r := Rect2(p - Vector2(46, 38), Vector2(92, 76))
		G.kotak(c, r, 8, Color("fffdf6"), Color("8d7a48"), 2, 6)
		G.kotak(c, r.grow(-5), 5, Color("dcebd2"))
		S.gambar(c, satwa[i], p, 0.62, t)
		if o.diam and _jml(o.s) == 1:
			G.label(c, p + Vector2(0, 54), NAMA[satwa[i]], 20)


func _konsep() -> String:
	return "Yang kamu susun adalah [color=#f2b33d]kunci determinasi[/color]: setiap langkah hanya punya dua jawaban, ya atau tidak. Setiap pertanyaan memecah satu kelompok menjadi dua, jadi untuk %d makhluk dibutuhkan paling sedikit %d pertanyaan.\nCiri yang baik itu [color=#f2b33d]tetap, bisa diamati, dan dijawab sama oleh semua orang[/color]: tulang belakang, jumlah kaki, cara memperoleh makanan. \"Lucu\" atau \"besar\" tidak bisa dipakai karena tergantung pendapat atau pembandingnya.\nJamur bukan tumbuhan: ia tidak berfotosintesis. Kelelawar bersayap, tetapi termasuk mamalia karena menyusui.\n[color=#a9c0c6]Penyederhanaan: ilmuwan memakai jauh lebih banyak ciri, termasuk DNA.[/color]" % [satwa.size(), satwa.size() - 1]


func _cek() -> Array:
	return [
		{"q": "Kelelawar dan ayam sama-sama bersayap. Ciri mana yang paling tepat untuk memisahkannya?", "pilihan": ["Menyusui anaknya", "Warnanya gelap", "Bertulang belakang"], "benar": 0, "jelas": "Kelelawar mamalia, menyusui anaknya; ayam tidak. Keduanya sama-sama bertulang belakang, dan warna ayam bermacam-macam."},
		[{"q": "Mana ciri yang TIDAK cocok dipakai dalam kunci determinasi?", "pilihan": ["Bentuknya indah", "Berkaki enam", "Punya cangkang"], "benar": 0, "jelas": "Indah atau tidak bergantung pada pendapat orang, jadi hasilnya bisa berbeda-beda."},
		{"q": "Kenapa jamur tidak dikelompokkan sebagai tumbuhan?", "pilihan": ["Tidak berfotosintesis", "Tidak bisa berpindah tempat", "Ukurannya kecil"], "benar": 0, "jelas": "Jamur menyerap makanan dari sisa makhluk hidup, tidak membuatnya sendiri dengan cahaya."}][rng.randi() % 2]]


func _cabut_semua() -> void:
	for i in pasang.keys():
		pasang[i].pulang()
	pasang.clear()


func _isi_benar() -> void:
	_cabut_semua()
	for i in 7:
		if kunci.has(i):
			for k in kartu2:
				if k.data == kunci[i]:
					jatuhkan(k, _simpul(i))


func _isi_salah() -> void:
	_cabut_semua()
	jatuhkan(kartu2[0], _simpul(0))
