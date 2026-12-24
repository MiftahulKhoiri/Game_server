extends "res://games/education_smp/scripts/proyek/b_dasar.gd"
## Tambak garam: susun urutan alat pemisah campuran, lalu lihat partikelnya terpisah.

const KARTO := {"baju": "4f7f9a", "caping": true, "kumis": true, "kulit": "a8764c"}
const ALAT_U := ["magnet", "ayakan", "air", "saring", "corong", "uapkan", "suling"]
const LAMA := 3.0
const RESEP := {
	1: [[["pasir", "garam"], ["pasir", "garam"]], [["air", "garam", "pasir"], ["garam", "pasir"]], [["kerikil", "pasir", "besi"], ["kerikil", "pasir", "besi"]], [["minyak", "air", "pasir"], ["minyak", "air", "pasir"]]],
	2: [[["pasir", "garam", "besi"], ["pasir", "garam", "besi"]], [["air", "garam", "pasir"], ["air", "garam", "pasir"]], [["kerikil", "pasir", "garam"], ["kerikil", "pasir", "garam"]], [["minyak", "air", "garam"], ["minyak", "air", "garam"]]],
	3: [[["kerikil", "pasir", "garam", "besi"], ["kerikil", "pasir", "garam", "besi"]], [["minyak", "air", "garam", "pasir"], ["minyak", "air", "garam", "pasir"]], [["besi", "air", "garam", "pasir"], ["besi", "air", "garam", "pasir"]], [["besi", "minyak", "air", "pasir"], ["besi", "minyak", "air", "pasir"]]],
}
const CERITA := {
	"air": "Ember air laut di tambak tercampur kotoran setelah ombak besar semalam.",
	"kering": "Karung garam Pak Karto robek dan isinya tumpah ke lantai gudang.",
	"minyak": "Tumpahan minyak dapur masuk ke bak penampungan tambak.",
}

var awal: Array = []
var target: Array = []
var gram := {}
var solusi: Array = []
var dudukan: Array = []  # kartu atau null
var kartu2 := {}
var hasil := {}
var w := 0.0
var ke_i := -1
var salah_i := -1
var isi_kini: Array = []
var wadah_kini: Array = []


static func info() -> Dictionary:
	return {"id": "campuran", "judul": "Tambak Garam", "mapel": "ipa", "topik": "unsur_campuran", "kelas": 8,
		"tujuan": "Memisahkan campuran dengan urutan alat yang tepat.",
		"cara": ["Lihat bahan apa saja di dalam bejana dan sifatnya.", "Seret kartu alat ke kotak urutan, dari kiri ke kanan.", "Jalankan dan amati partikelnya. Kalau macet, tukar urutannya."],
		"konsep": "Campuran dipisahkan lewat perbedaan sifat fisika."}


func _siapkan() -> void:
	penutur = {"nama": "Pak Karto", "gaya": KARTO}
	var r: Array = RESEP[tingkat][rng.randi_range(0, 3)]
	awal = (r[0] as Array).duplicate()
	target = (r[1] as Array).duplicate()
	for z in H.ZAT:
		gram[z] = rng.randi_range(4, 9) * 5
	gram["air"] = 200
	gram["minyak"] = rng.randi_range(4, 8) * 10
	solusi = H.campuran_solusi(awal, target, ALAT_U, 5)
	isi_kini = awal.duplicate()
	wadah_kini = []
	hasil = {}
	ke_i = -1
	salah_i = -1
	var nm: Array = []
	for z in awal:
		nm.append(H.ZAT[z].nama)
	var tn: Array = []
	for z in target:
		tn.append(H.ZAT[z].nama)
	masalah = "%s Isinya sekarang: %s. Sayang kalau dibuang! Kita bisa memisahkannya lagi, asal alatnya dipakai dalam urutan yang benar." % [CERITA["minyak" if "minyak" in awal else ("air" if "air" in awal else "kering")], _daftar(nm)]
	tugas = "Pisahkan %s ke wadah sendiri-sendiri." % _daftar(tn)
	var pj: Array = []
	for a in solusi:
		pj.append(H.ALAT[a].to_lower())
	petunjuk = ["Cari sifat yang berbeda: mana yang tertarik magnet, larut dalam air, butirnya besar, atau mendidih?",
		"Alat pertama yang cocok: %s." % pj[0], "Urutannya: %s." % ", lalu ".join(pj)]


static func _daftar(a: Array) -> String:
	if a.size() < 2:
		return "" if a.is_empty() else str(a[0])
	return ", ".join(a.slice(0, -1)) + (" dan " if a.size() == 2 else ", dan ") + str(a[-1])


func _buat_panel(p: VBoxContainer) -> void:
	var b: Array = []
	for z in awal:
		var s: String = {"pasir": "tak larut, halus", "kerikil": "tak larut, butir besar", "garam": "larut dalam air", "besi": "tertarik magnet", "air": "didih 100 °C", "minyak": "mengapung di air"}[z]
		b.append([str(H.ZAT[z].nama).capitalize(), s])
	p.add_child(teks_l("Sifat bahan", 20, KUNYIT))
	p.add_child(tabel([], b))
	p.add_child(tombol("Kosongkan urutan", _kosongkan, "garis"))
	p.add_child(teks_l("Seret alat ke kotak 1 sampai 5. Ketuk kartu di kotak untuk mengembalikannya.", 20, REDUP))
	buang_kartu(kartu2.values())
	kartu2 = {}
	dudukan = [null, null, null, null, null]
	for a in ALAT_U:
		kartu2[a] = kartu(_rak(a), Vector2(114, 104), H.ALAT[a], _ikon.bind(a), a)


func _rak(a: String) -> Vector2:
	var i := ALAT_U.find(a)
	return Vector2(L * 0.5 + (i - 3) * minf(L / 7.2, 132.0), 594)


func _duduk(i: int) -> Vector2:
	return Vector2(L * 0.5 + (i - 2) * 136.0, 70)


func _tata_ulang() -> void:
	for a in kartu2:
		var k = kartu2[a]
		k.rumah = _rak(a)
		var i := dudukan.find(k)
		k.ke(_duduk(i) if i >= 0 else k.rumah, 0.0)


func _kosongkan() -> void:
	dudukan = [null, null, null, null, null]
	for a in kartu2:
		kartu2[a].pulang()


func _kartu_dilepas(k: Control, pos: Vector2) -> bool:
	var dari := dudukan.find(k)
	for i in 5:
		if pos.distance_to(_duduk(i)) < 76:
			if dari == i:
				dudukan[i] = null
				return false
			var lama = dudukan[i]
			dudukan[i] = k
			if dari >= 0:
				dudukan[dari] = lama
				if lama != null:
					lama.ke(_duduk(dari))
			elif lama != null:
				lama.pulang()
			k.ke(_duduk(i))
			return true
	if dari >= 0:
		dudukan[dari] = null
	return false


func _urutan() -> Array:
	var u: Array = []
	for k in dudukan:
		if k != null:
			u.append(k.data)
	return u


func _boleh_jalan() -> String:
	return "Belum ada alat di kotak urutan. Seret satu kartu ke atas." if _urutan().is_empty() else ""


func _mulai_jalan() -> void:
	hasil = H.campuran_jalankan(awal, _urutan())
	w = 0.0
	ke_i = 0
	salah_i = -1
	isi_kini = awal.duplicate()
	wadah_kini = []


func _langkah(dt: float) -> void:
	w += dt
	if w < LAMA:
		if int(w * 60) % 9 == 0 and hasil.langkah[ke_i].ok:
			match str(hasil.langkah[ke_i].alat):
				"uapkan": percik(_bejana() + Vector2(randf_range(-60, 60), -210), "asap", 1)
				"air": percik(_bejana() + Vector2(0, -80), "air", 1)
		return
	w = 0.0
	var l: Dictionary = hasil.langkah[ke_i]
	isi_kini = l.isi
	if not l.ok:
		salah_i = ke_i
		gagal("%s di langkah %d. %s" % [H.ALAT[l.alat], ke_i + 1, l.pesan])
		return
	if not (l.keluar as Array).is_empty():
		wadah_kini.append(l.keluar)
		sfx("jatuh")
	ke_i += 1
	if ke_i >= (hasil.langkah as Array).size():
		_nilai()


func _nilai() -> void:
	ke_i = -1
	var d: Array = []
	for i in (hasil.wadah as Array).size():
		var nm: Array = []
		for z in hasil.wadah[i]:
			nm.append(H.ZAT[z].nama)
		d.append(["Wadah %d" % (i + 1), " + ".join(nm)])
	if H.campuran_lulus(hasil.wadah, target):
		var lebih: int = _urutan().size() - solusi.size()
		berhasil(3 if lebih <= 0 else (2 if lebih == 1 else 1), "Semua terpisah dalam %d langkah%s" % [_urutan().size(), "." if lebih <= 0 else ". Ada cara yang lebih singkat, %d langkah saja." % solusi.size()], d)
	else:
		var campur := ""
		for ww in hasil.wadah:
			if ww.size() > 1:
				var nm: Array = []
				for z in ww:
					nm.append(H.ZAT[z].nama)
				campur = "Masih tercampur: %s." % _daftar(nm)
		if campur == "":
			for z in target:
				if not ([z] in hasil.wadah):
					campur = "%s ikut hilang ke udara, padahal kita membutuhkannya." % str(H.ZAT[z].nama).capitalize()
		gagal(campur + " Pikirkan sifat yang membedakannya.", d)


func _siap_lagi() -> void:
	isi_kini = awal.duplicate()
	wadah_kini = []
	ke_i = -1
	salah_i = -1


func _bejana() -> Vector2:
	return Vector2(L * 0.27, 476)


func _wadah(i: int) -> Vector2:
	return Vector2(L * 0.53 + i * minf(L * 0.112, 118.0), 476)


func _gambar_latar(c: CanvasItem) -> void:
	G.langit(c, L, 300, "pagi")
	G.matahari(c, Vector2(L * 0.86, 170), 26)
	G.gunung(c, L, 290, 80, Color("6f9fb0"), 5.0)
	G.laut(c, Rect2(-10, 282, L + 20, 60), 0.0, Color("4fb0c2"), Color("2c8aa6"), 2.0)
	# petak tambak
	G.tanah(c, L, 318, Color("b59a72"))
	for i in 4:
		for j in 2:
			var y := 326.0 + j * 34
			var x := L * (0.02 + i * 0.25) + j * 14
			G.poli(c, PackedVector2Array([Vector2(x, y), Vector2(x + L * 0.22, y), Vector2(x + L * 0.215 + 8, y + 24), Vector2(x - 8, y + 24)]), Color("a8d3da") if (i + j) % 3 else Color("e9efe9"))
	for i in 5:
		var p := Vector2(L * (0.12 + i * 0.2), 332)
		G.poli(c, PackedVector2Array([p + Vector2(-16, 0), p + Vector2(0, -20), p + Vector2(16, 0)]), Color("fbfbf6"))
	G.kelapa(c, Vector2(L * 0.05, 392), 1.1)
	G.kelapa(c, Vector2(L * 0.96, 388), 0.95, 0.0, -24)
	# meja kerja
	G.gradasi(c, Rect2(-10, 470, L + 20, 60), Color("b07a4c"), Color("85572f"))
	c.draw_rect(Rect2(-10, 468, L + 20, 6), Color("cf9c69"))
	c.draw_rect(Rect2(-10, 530, L + 20, 140), Color("20323b"))


func _gambar(c: CanvasItem) -> void:
	# bayangan redup kartu yang sedang dipakai, supaya rak tidak berlubang
	for a in kartu2:
		if kartu2[a] in dudukan:
			var rk := Rect2(_rak(a) - Vector2(57, 52), Vector2(114, 104))
			G.kotak(c, rk, 12, Color(KARTU_W, 0.8), TEPI, 2)
			G.teks(c, rk.get_center() + Vector2(0, -12), "dipakai", 20, TEPI.lightened(0.15), 1)
			G.teks(c, Vector2(rk.get_center().x, rk.end.y - 18), H.ALAT[a], 20, REDUP, 1)
	# kotak urutan
	G.kotak(c, Rect2(L * 0.5 - 344, 8, 688, 124), 16, Color(LATAR, 0.72))
	for i in 5:
		var p := _duduk(i)
		var w1 := KUNYIT if ke_i >= 0 and i == _slot_ke(ke_i) else (BATA if salah_i >= 0 and i == _slot_ke(salah_i) else TEPI)
		G.kotak(c, Rect2(p - Vector2(63, 58), Vector2(126, 116)), 14, Color(KARTU_W, 0.9), w1, 4 if w1 != TEPI else 2)
		G.teks(c, p, str(i + 1), 40, TEPI.lightened(0.2), 1)
		if i < 4:
			G.panah(c, p + Vector2(62, 0), p + Vector2(75, 0), REDUP, 4)
	var l = hasil.langkah[ke_i] if ke_i >= 0 else null
	var f := smoothstep(0.35, 0.85, w / LAMA) if l != null else 0.0
	var b := _bejana()
	if l != null and l.alat in ["uapkan", "suling"] and l.ok:
		_api(c, b + Vector2(0, 34))
	_bejana_isi(c, b, 190, 180, isi_kini, 0.0 if l == null else f, l)
	for i in wadah_kini.size():
		_bejana_isi(c, _wadah(i), 92, 96, wadah_kini[i], 0.0, null)
		_nama_wadah(c, _wadah(i), wadah_kini[i])
	if l != null and l.ok:
		_alat_gerak(c, b, str(l.alat), f, l)
		var lt := minf(G.lebar_teks(str(l.pesan)) + 6, L * 0.5)
		var tt := tinggi_paragraf(lt, str(l.pesan))
		G.kotak(c, Rect2(L * 0.68 - lt * 0.5 - 14, 144, lt + 28, tt + 14), 12, Color(LATAR, 0.88))
		paragraf(c, Vector2(L * 0.68 - lt * 0.5, 150), lt, str(l.pesan))
	elif l != null:
		G.label(c, b + Vector2(0, -210), "Macet!", 24, BATA.lightened(0.3))
	if fase != "jalan":
		_nama_wadah(c, b, isi_kini)


func _slot_ke(n: int) -> int:
	var j := -1
	for i in 5:
		if dudukan[i] != null:
			j += 1
			if j == n:
				return i
	return -1


func _nama_wadah(c: CanvasItem, p: Vector2, isi: Array) -> void:
	for i in isi.size():
		var baris := isi.size() - 1 - i
		if p == _bejana():
			G.label(c, p + Vector2(-108, -20 - baris * 36), "%s %d %s" % [H.ZAT[isi[i]].nama, gram[isi[i]], "mL" if H.ZAT[isi[i]].jenis == "cair" else "g"], 20, TEKS, Color(LATAR, 0.88), 2)
		else:
			G.label(c, p + Vector2(0, 28 - (isi.size() - 1) * 34 + i * 34 if isi.size() < 2 else -124.0 - i * 34), str(H.ZAT[isi[i]].nama), 20, DAUN.lightened(0.35) if isi.size() == 1 else BATA.lightened(0.35))


## Bejana kaca. b = tengah dasar. Zat yang keluar bergerak ke wadah baru sesuai f.
func _bejana_isi(c: CanvasItem, b: Vector2, lb: float, tg: float, isi: Array, f: float, l) -> void:
	var r := Rect2(b + Vector2(-lb * 0.5, -tg), Vector2(lb, tg))
	G.kotak(c, r.grow(3), 14, Color(0.9, 0.97, 1, 0.34))
	var alat: String = l.alat if l != null else ""
	var keluar: Array = l.keluar if l != null and l.ok else []
	var ok: bool = l != null and l.ok
	var besar := lb > 120
	var dasar := r.end.y - 4
	# cairan
	var ta := 0.0
	var tm := 0.0
	if "air" in isi:
		ta = tg * 0.55
		if ok and (alat == "uapkan" or "air" in keluar):
			ta *= 1.0 - f
	if ok and alat == "air":
		ta = tg * 0.55 * f
	if "minyak" in isi:
		tm = tg * (0.2 if "air" in isi else 0.5)
		if "minyak" in keluar:
			tm *= 1.0 - f
	if ta > 1:
		G.gradasi(c, Rect2(r.position.x + 4, dasar - ta, lb - 8, ta), Color("8fd0ee", 0.75), Color("4a9fd6", 0.8))
	if tm > 1:
		G.gradasi(c, Rect2(r.position.x + 4, dasar - ta - tm, lb - 8, tm), Color("f7da6a", 0.9), Color("e3b02e", 0.9))
	# padatan
	var padat: Array = []
	for z in isi:
		if H.ZAT[z].jenis == "padat":
			padat.append(z)
	var n := 26 if besar else 16
	var basah := ta > 6
	for k in padat.size():
		var z: String = padat[k]
		for i in n:
			var a0 := G.acak(i * 3.1 + k * 17.0)
			var a1 := G.acak(i * 5.7 + k * 9.0 + 3)
			var lapis := 0.02 + 0.13 * a1 * padat.size() * (1.0 - absf(a0 - 0.5))
			var q := Vector2(r.position.x + 12 + a0 * (lb - 24), dasar - 5 - lapis * tg * 0.62)
			var larut := 0.0
			if z == "garam" and (basah):
				larut = 1.0 if alat != "air" else f
				if alat == "uapkan" or (ok and "air" in keluar):
					larut = 1.0 - f
				var q2 := Vector2(r.position.x + 12 + fposmod(a0 * (lb - 24) + sin(t * 0.8 + i) * 9, lb - 24), dasar - 8 - a1 * maxf(ta - 14, 1) + cos(t * 0.9 + i * 2) * 3)
				q = q.lerp(q2, larut)
			var uk := (7.5 if z == "kerikil" else (4.0 if z != "besi" else 3.6)) * (1.0 if besar else 0.8)
			var al := lerpf(1.0, 0.85, larut)
			if z in keluar:
				var tuju := _wadah(wadah_kini.size()) + Vector2((a0 - 0.5) * 66, -10 - a1 * 24)
				var g := clampf(f * 1.6 - i * 0.02, 0, 1)
				if alat == "magnet" and g < 0.5:
					q = q.lerp(b + Vector2((a0 - 0.5) * 80, -tg - 22 + a1 * 8), g * 2)
				else:
					var m := g if alat != "magnet" else (g - 0.5) * 2
					var s0 := q if alat != "magnet" else b + Vector2((a0 - 0.5) * 80, -tg - 22 + a1 * 8)
					q = s0.lerp(tuju, m) + Vector2(0, -sin(m * PI) * 130)
			var ww: Color = H.ZAT[z].warna
			if larut > 0.5:
				G.bulat(c, q, 2.6, Color(1, 1, 1, 0.9))
			elif z == "garam":
				c.draw_rect(Rect2(q - Vector2(uk, uk) * 0.8, Vector2(uk, uk) * 1.6), Color(ww, al))
				c.draw_rect(Rect2(q - Vector2(uk, uk) * 0.8, Vector2(uk, uk) * 1.6), Color("b9c7cf"), false, 1.0)
			else:
				G.bulat(c, q, uk, ww.lightened(0.18 * a0) if i % 2 else ww.darkened(0.15 * a1))
	# cairan yang keluar menuju wadah
	for z in keluar:
		if H.ZAT[z].jenis == "cair" and f > 0.02:
			var p := _wadah(wadah_kini.size())
			G.gradasi(c, Rect2(p + Vector2(-42, -4 - 52 * f), Vector2(84, 52 * f)), Color(H.ZAT[z].warna, 0.75), Color(H.ZAT[z].warna, 0.95))
	if ok and not keluar.is_empty():
		var p := _wadah(wadah_kini.size())
		_kaca(c, Rect2(p + Vector2(-46, -96), Vector2(92, 96)))
	_kaca(c, r)


func _kaca(c: CanvasItem, r: Rect2) -> void:
	G.kotak(c, r, 12, Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.85), 3)
	c.draw_rect(Rect2(r.position + Vector2(9, 14), Vector2(5, r.size.y * 0.55)), Color(1, 1, 1, 0.4))
	G.kotak(c, Rect2(r.position + Vector2(-5, -5), Vector2(r.size.x + 10, 9)), 4, Color(0.92, 0.98, 1, 0.9))


func _api(c: CanvasItem, p: Vector2) -> void:
	G.kotak(c, Rect2(p + Vector2(-60, -8), Vector2(120, 20)), 6, Color("37474f"))
	for i in 7:
		var h := 20.0 + 9 * sin(t * 11 + i * 1.9)
		var q := p + Vector2((i - 3) * 15, -8)
		G.poli(c, PackedVector2Array([q + Vector2(-8, 0), q + Vector2(0, -h), q + Vector2(8, 0)]), Color("4aa3f0", 0.85))
		G.poli(c, PackedVector2Array([q + Vector2(-4, 0), q + Vector2(0, -h * 0.5), q + Vector2(4, 0)]), Color("ffd27a"))


func _alat_gerak(c: CanvasItem, b: Vector2, alat: String, f: float, l: Dictionary) -> void:
	var tuju := _wadah(wadah_kini.size())
	match alat:
		"magnet":
			var y := lerpf(-300, -212, clampf(w / 0.8, 0, 1))
			_ikon_magnet(c, b + Vector2(0, y - 18), 1.5)
		"ayakan":
			var g := sin(w * 22) * 7
			G.kotak(c, Rect2(b + Vector2(-100 + g, -212), Vector2(200, 14)), 5, Color("8a623c"))
			for i in 18:
				c.draw_line(b + Vector2(-92 + g + i * 10.8, -198), b + Vector2(-92 + g + i * 10.8, -188), Color("dfe6e8"), 2)
		"saring":
			G.poli(c, PackedVector2Array([tuju + Vector2(-54, -176), tuju + Vector2(54, -176), tuju + Vector2(8, -116), tuju + Vector2(-8, -116)]), Color("f7f2e4", 0.9))
			G.jalur(c, PackedVector2Array([tuju + Vector2(-54, -176), tuju + Vector2(0, -112), tuju + Vector2(54, -176)]), Color("b9a98a"), 3)
			G.label(c, tuju + Vector2(0, -196), "kertas saring", 20)
		"corong":
			if f > 0.0 and f < 1.0:
				G.jalur(c, G.kurva(b + Vector2(90, -120), b.lerp(tuju, 0.5) + Vector2(0, -190), tuju + Vector2(0, -50)), Color("e3b02e"), 6)
		"suling":
			var a := b + Vector2(0, -196)
			var k := tuju + Vector2(0, -190)
			G.jalur(c, PackedVector2Array([a, a + Vector2(0, -34), k + Vector2(-20, -10), tuju + Vector2(0, -88)]), Color("dff3fa", 0.9), 14)
			G.jalur(c, PackedVector2Array([a, a + Vector2(0, -34), k + Vector2(-20, -10), tuju + Vector2(0, -88)]), Color("8fc4da"), 3)
			G.label(c, a.lerp(k, 0.55) + Vector2(0, 26), "pendingin", 20, Color("bfe7f7"))
			for i in 9:
				var s := fposmod(t * 0.45 + i / 9.0, 1.0)
				var q := (a + Vector2(0, -34)).lerp(k + Vector2(-20, -10), s * 1.4) if s < 0.714 else (k + Vector2(-20, -10)).lerp(tuju + Vector2(0, -60), (s - 0.714) / 0.286)
				G.bulat(c, q, 4 if s < 0.6 else 5, Color(1, 1, 1, 0.9) if s < 0.6 else Color("4a9fd6"))
		"air":
			var g := clampf(w / 0.7, 0, 1)
			G.jalur(c, G.kurva(b + Vector2(120, -262), b + Vector2(20, -270), b + Vector2(8, -90)), Color("8fd0ee", 0.9 * (1 - f)), 12)
			G.kotak(c, Rect2(b + Vector2(110, -300) * Vector2(1, g), Vector2(70, 56)), 10, Color("4f8fb0"))
	if alat == "uapkan":
		for i in 8:
			var s := fposmod(t * 0.5 + i / 8.0, 1.0)
			G.bulat(c, b + Vector2(sin(i * 3.0 + t) * 40, -190 - s * 150), 8 + s * 12, Color(1, 1, 1, 0.35 * (1 - s)))


static func _ikon_magnet(c: CanvasItem, p: Vector2, s: float) -> void:
	c.draw_arc(p, 20 * s, PI, TAU, 20, Color("d9463a"), 13 * s, true)
	for k in [-1, 1]:
		c.draw_rect(Rect2(p + Vector2(k * 20 - 6.5, 0) * s, Vector2(13, 12) * s), Color("d9463a"))
		c.draw_rect(Rect2(p + Vector2(k * 20 - 6.5, 12) * s, Vector2(13, 9) * s), Color("dfe6e8"))


func _ikon(c: CanvasItem, r: Rect2, a: String) -> void:
	var m := r.get_center()
	match a:
		"magnet":
			_ikon_magnet(c, m + Vector2(0, -2), 1.0)
		"ayakan":
			G.poli(c, PackedVector2Array([m + Vector2(-36, -12), m + Vector2(36, -12), m + Vector2(28, 12), m + Vector2(-28, 12)]), Color("a8763f"))
			for i in 8:
				c.draw_line(m + Vector2(-24 + i * 7, 12), m + Vector2(-26 + i * 7.4, -6), Color("f0dfbf"), 1.5)
			for i in 3:
				G.bulat(c, m + Vector2(-14 + i * 14, -17), 7, Color("7f8793"))
				G.bulat(c, m + Vector2(-14 + i * 14, 24), 3, Color("c9a26b"))
		"air":
			G.poli(c, PackedVector2Array([m + Vector2(0, -28), m + Vector2(18, 6), m + Vector2(-18, 6)]), Color("4a9fd6"))
			G.bulat(c, m + Vector2(0, 8), 18.5, Color("4a9fd6"))
			G.bulat(c, m + Vector2(-7, 9), 5, Color(1, 1, 1, 0.6))
		"saring":
			G.poli(c, PackedVector2Array([m + Vector2(-30, -24), m + Vector2(30, -24), m + Vector2(5, 8), m + Vector2(5, 26), m + Vector2(-5, 26), m + Vector2(-5, 8)]), Color("9db8c2"))
			G.poli(c, PackedVector2Array([m + Vector2(-24, -24), m + Vector2(24, -24), m + Vector2(0, 5)]), Color("fffaf0"))
		"corong":
			G.elips(c, m + Vector2(0, -8), 21, 22, Color("d5eaf2"))
			G.poli(c, G.titik_elips(m + Vector2(0, -8), 19, 20, 0, PI, 14), Color("4a9fd6"))
			c.draw_rect(Rect2(m + Vector2(-18, -14), Vector2(36, 7)), Color("e3b02e"))
			G.garis(c, m + Vector2(0, 14), m + Vector2(0, 30), Color("8fb4c2"), 5)
			G.garis(c, m + Vector2(-9, 20), m + Vector2(9, 20), BATA, 5)
		"uapkan":
			G.poli(c, G.titik_elips(m + Vector2(0, -2), 28, 16, 0, PI, 12), Color("8fa3ad"))
			for i in 3:
				G.jalur(c, G.kurva(m + Vector2(-14 + i * 14, -6), m + Vector2(-6 + i * 14, -16), m + Vector2(-14 + i * 14, -28), 6), Color("9fb9c4"), 3)
				G.poli(c, PackedVector2Array([m + Vector2(-20 + i * 14, 28), m + Vector2(-14 + i * 14, 15), m + Vector2(-8 + i * 14, 28)]), Color("f08a3c"))
		"suling":
			G.bulat(c, m + Vector2(-24, 8), 15, Color("a8d6ea"))
			G.jalur(c, PackedVector2Array([m + Vector2(-24, -4), m + Vector2(-24, -24), m + Vector2(24, -4), m + Vector2(24, 8)]), Color("6f97a8"), 5)
			G.kotak(c, Rect2(m + Vector2(14, 8), Vector2(20, 20)), 4, Color("4a9fd6"))


func _konsep() -> String:
	var s := "Dalam campuran, tiap zat tetap membawa sifatnya sendiri. Karena itu campuran bisa dipisahkan tanpa reaksi kimia, cukup memakai perbedaan sifat fisika. Di percobaanmu:\n"
	var k := {"magnet": "Magnet: besi tertarik magnet, bahan lain tidak.", "ayakan": "Ayakan: memisahkan menurut ukuran butir.", "air": "Melarutkan: garam menyebar menjadi partikel sangat kecil di dalam air.", "saring": "Penyaringan: padatan tak larut tertahan, zat terlarut lolos.", "corong": "Corong pisah: dua cairan yang tidak bercampur, dibedakan massa jenisnya.", "uapkan": "Penguapan/kristalisasi: airnya pergi, kristal garam tertinggal.", "suling": "Penyulingan (distilasi): cairan diuapkan lalu diembunkan, sehingga airnya juga didapat."}
	for a in _urutan():
		s += "[color=#f2b33d]%s[/color]\n" % k[a]
	return s + "[color=#a9c0c6]Penyederhanaan: tiap langkah dianggap memisahkan sempurna. Air laut asli juga mengandung garam lain, dan suling sungguhan memakai panas. Jangan mencoba tanpa pendamping.[/color]"


func _cek() -> Array:
	return [
		{"q": "Air gula yang jernih dituang ke kertas saring. Apa yang terjadi?", "pilihan": ["Air dan gula sama-sama lolos", "Gula tertahan, air lolos", "Air tertahan, gula lolos"], "benar": 0, "jelas": "Gula yang larut tersebar menjadi molekul. Ukurannya jauh lebih kecil daripada pori kertas saring."} if rng.randf() < 0.5 else {"q": "Kenapa penyaringan harus dilakukan setelah garam dilarutkan?", "pilihan": ["Supaya garam ikut lolos bersama air", "Supaya pasir ikut larut", "Supaya garam menjadi lebih berat"], "benar": 0, "jelas": "Garam yang larut lolos kertas saring, sedangkan pasir tetap tertahan."},
		{"q": "Kita ingin mendapatkan air tawar dari air laut, bukan hanya garamnya. Alat apa yang tepat?", "pilihan": ["Suling, karena uap airnya diembunkan lagi", "Penguapan di bak terbuka", "Kertas saring yang lebih rapat"], "benar": 0, "jelas": "Di bak terbuka uap airnya hilang ke udara. Pada penyulingan, uap didinginkan menjadi air lagi."}]


func _isi_benar() -> void:
	_isi_urutan(solusi)


func _isi_salah() -> void:
	_isi_urutan(["uapkan"] if awal.has("minyak") else (["saring", "air"] if not awal.has("air") else ["ayakan"]))


func _isi_urutan(u: Array) -> void:
	_kosongkan()
	for i in u.size():
		jatuhkan(kartu2[u[i]], _duduk(i))
