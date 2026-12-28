extends RefCounted
## Menerjemahkan data permainan (pahlawan, outfit, perlengkapan, state.look, Maps.WARGA) menjadi resep orang (lihat orang.gd).
## Tidak ada aturan permainan di sini: hanya tampilan. Id kosmetik/perlengkapan sama dengan server.

const LB = preload("res://games/the_last_dragon_2/scripts/look_build.gd")

const BAJA := Color("848c99")
const KULIT_BAWAAN := Color("dca982")

## Busana bawaan tiap pahlawan: kain utama, kain kedua, kulit, logam; "badan" = lapis dalam, "zirah" = lapis luar (diganti bila pelindung dipakai).
const KELAS := {
	"ksatria": {"kain": Color("4c1816"), "kulit": Color("4c3426"), "logam": Color("868e9b"), "senjata": "pedang_panjang", "perisai": "perisai_besi", "w_perisai": Color("98a0ac"),
		"badan": [["kemeja", "k_rantai", "logam"], ["celana", "c_kulit", "gelap"], ["tabir", "", "kain"]], "zirah": [["zirah_ksatria", "", "logam"], ["sabuk", "", "kulit"], ["sarung", "sg_besi", "logam"]],
		"sepatu": [["sepatu_tinggi", "st_besi", "logam"]], "jubah": [["jubah", "jb_polos", "kain"]]},
	"pendekar_kapak": {"kain": Color("5c4434"), "kulit": Color("5a3e2a"), "logam": Color("a0a6b0"), "senjata": "kapak_besar", "perisai": "", "lengan": true,
		"badan": [["rompi", "", "kulit"], ["kilt", "", "kulit"], ["celana", "c_kulit", "gelap"], ["gelang_kulit", "", "kulit"]], "zirah": [["tali_silang", "", "gelap"]],
		"sepatu": [["sepatu_tinggi", "st_kulit", "kulit"], ["bulu_betis", "", "kulit"]], "jubah": [["bulu_bahu", "", "putih"]]},
	"pemanah": {"kain": Color("4c5f3a"), "kulit": Color("5c402a"), "logam": Color("a0a6b0"), "senjata": "busur_panjang", "perisai": "",
		"badan": [["kemeja", "k_linen", "linen"], ["celana", "c_kulit", "gelap"]], "zirah": [["rompi", "", "kain"], ["rok_rompi", "", "kain"], ["gelang_kulit", "", "kulit"], ["sabuk", "", "kulit"], ["kantong", "", "kulit"]],
		"sepatu": [["sepatu_tinggi", "st_kulit", "kulit"], ["lipatan_sepatu", "", "kulit"]], "jubah": [["tudung_turun", "", "kain2"], ["tabung_panah", "", "kulit"]]},
	"pendekar_tombak": {"kain": Color("37475c"), "kulit": Color("4a3426"), "logam": Color("868e9b"), "senjata": "tombak_besi", "perisai": "",
		"badan": [["kemeja", "k_gambeson", "kain"], ["tunik", "", "kain"], ["celana", "c_kain", "gelap"]], "zirah": [["lamela", "", "logam"], ["sarung", "sg_kulit", "kulit"]],
		"sepatu": [["sepatu_tinggi", "st_kulit", "kulit"]], "jubah": []},
	"penyihir": {"kain": Color("40386a"), "kulit": Color("4e3828"), "logam": Color("a0a6b0"), "senjata": "tongkat_kristal", "perisai": "",
		"badan": [["jubah_badan", "j_kain", "kain"]], "zirah": [["selempang", "", "kain2"], ["sabuk", "", "kulit"], ["kantong", "", "kulit"]],
		"sepatu": [["sepatu_rendah", "", "gelap"]], "jubah": [["mantel_bahu", "", "kain2"], ["tudung_turun", "", "kain2"]]},
}
## Wajah khas pahlawan selama pemain belum membuat penampilan sendiri (Character Creator).
const WAJAH := {
	"ksatria": {"rambut": "pendek3", "warna": Color("3a2718"), "cukur": 0.45, "alis": "tegas", "mata": Color("4a6a8a"), "morf": {}},
	"pendekar_kapak": {"rambut": "kuncir", "warna": Color("7a3a1c"), "jenggot": ["jenggot_tebal", "kumis"], "cukur": 0.8, "alis": "tebal", "mata": Color("5a7a5a"), "morf": {"tubuh_otot": 0.6, "tubuh_lebar": 0.25, "muka_persegi": 0.5}, "umur": "paruh"},
	"pemanah": {"jk": "f", "rambut": "kepang", "warna": Color("6a3a20"), "alis": "tegas", "mata": Color("4c7a4a"), "morf": {"muka_lancip": 0.25}},
	"pendekar_tombak": {"rambut": "pendek2", "warna": Color("1e1612"), "jenggot": ["kumis"], "cukur": 0.4, "alis": "tegas", "mata": Color("4a3018"), "morf": {"mata_sipit": 0.6, "muka_persegi": 0.25}, "kulit": Color("d09a6c")},
	"penyihir": {"rambut": "panjang", "warna": Color("cfcfd6"), "jenggot": ["jenggot_penyihir", "kumis"], "alis": "tebal", "mata": Color("5a86b8"), "morf": {"hidung_mancung": 0.4}},
}
const RAMBUT := {"pendek": "pendek3", "lurus": "lurus", "panjang": "panjang", "botak": "", "gelombang": "gelombang", "ikal": "ikal", "kepang": "kepang", "kuncir": "kuncir", "jambul": "pendek2"}
const JENGGOT := {"kumis": ["kumis"], "tebal": ["jenggot_tebal"], "kambing": ["jenggot_kambing"], "lengkap": ["jenggot_tebal", "kumis"], "penyihir": ["jenggot_penyihir", "kumis"]}
const ZIRAH := {
	"baju_kulit": [["zirah_kulit", "", Color("7a5434")]],
	"zirah_besi": [["zirah_besi", "", Color("b0b8c4")]],
	"zirah_berat": [["zirah_berat", "", Color("7c8694")]],
	"zirah_legenda": [["zirah_legenda", "", Color("d8b050"), 0.10]],
}
const SEPATU := {
	"sepatu_biasa": [["sepatu_rendah", "", Color("6a5a4a")]], "sepatu_petualang": [["sepatu_tinggi", "st_kulit", Color("7a5232")], ["lipatan_sepatu", "", Color("8a6040")]], "sepatu_kulit": [["sepatu_tinggi", "st_kulit", Color("50301e")]],
	"sepatu_besi": [["sepatu_tinggi", "st_besi", Color("8a929e")]], "sepatu_armor": [["sepatu_tinggi", "st_besi", Color("b4bcc8")], ["lipatan_sepatu", "", Color("4a4038")]], "sepatu_legenda": [["sepatu_tinggi", "st_besi", Color("d8b050"), 0.12]],
}
const HELM := {"helm_kulit": Color("8a5c38"), "helm_besi": Color("aeb8c6"), "helm_baja": Color("7e8898"), "helm_ksatria": Color("c0c8d4"), "helm_legenda": Color("d8b050")}
const W_SENJATA := {"belati": Color("c4cad2"), "pedang_pendek": Color("c8ced6"), "pedang_panjang": Color("c4ccd8"), "pedang_dua_tangan": Color("a8b2c0"), "pedang_legenda": Color("f0dc9a"), "pedang_naga_purba": Color("e07048"),
	"kapak_tangan": Color("b4bac4"), "kapak_besar": Color("a4acb8"), "palu_perang": Color("868c98"), "tombak_besi": Color("bcc4ce"), "tombak_naga": Color("e06a40"), "tongkat_kayu": Color("6ad85a"), "tongkat_kristal": Color("7accff"),
	"busur_pendek": Color("808080"), "busur_panjang": Color("808080"), "tongkat_tetua": Color("808080"), "tongkat_malzareth": Color("a04cff")}
const PENDAR_SENJATA := {"pedang_legenda": 0.35, "pedang_naga_purba": 0.5, "tombak_naga": 0.45, "tongkat_kayu": 0.7, "tongkat_kristal": 0.8, "tongkat_malzareth": 0.9}
## Pedang tingkat lama mewarnai senjata bawaan pahlawan.
const TINGKAT := {"pedang_besi": [Color("ccd2da"), 0.0], "pedang_baja": [Color("9cb0dc"), 0.0], "pedang_rune": [Color("7cc4ff"), 0.45]}


## Busana utama hasil gambar konsep (tools/tld_aset/karakter/proyeksi.py); dipakai begitu potongannya ada di data.
const BUSANA := {
	"ksatria": [["busana_ksatria", "", "kain"], ["sabaton", "sr_besi", "logam"], ["sarung", "sg_besi", "logam"]],
	"penyihir": [["busana_penyihir", "", "kain"], ["sabaton", "sr_kulit", "gelap"]],
	"pemanah": [["busana_pemanah", "", "kain"], ["sabaton", "sr_kulit", Color("3e2218")]],
	"pendekar_tombak": [["busana_tombak", "", "kain"], ["sabaton", "sr_kulit", "gelap"], ["sarung", "sg_kulit", "kulit"]],
	"pendekar_kapak": [["busana_kapak", "", "kain"], ["sabaton", "sr_kulit", Color("44281a")]],
}
## Pelindung di atas busana: seluruh zirah berganti tingkat [potongan, lapisan].
const BUSANA_ZIRAH := {"zirah_besi": ["busana_ksatria", "bs_ksatria2", "sr_besi", Color("98a1ae")], "zirah_berat": ["busana_ksatria", "bs_ksatria3", "sr_besi", Color("5a616d")], "zirah_legenda": ["busana_ksatria", "bs_x", "sr_besi", Color("c8a04c")],
	"baju_kulit": ["busana_pemanah", "", "sr_kulit", Color("5a3e28")]}


static func ada_busana(n: String) -> bool:
	return (load("res://games/the_last_dragon_2/scripts/visual/orang.gd").data("m").pot as Dictionary).has(n)


static func redup(c: Color, k := 0.62, jenuh := 1.0) -> Color:
	return Color.from_hsv(c.h, clampf(c.s * jenuh, 0.0, 1.0), c.v * k)


## Warna kain dari kosmetik "skin"/Outfit: warna muda katalog menjadi kain tua yang nyata; putih = warna asli kelas.
static func _kain(asli: Color, tint: Color) -> Color:
	if tint.s < 0.02 and tint.v > 0.97:
		return asli
	return Color.from_hsv(tint.h, clampf(tint.s * 1.45, 0.0, 0.92), clampf(tint.v * (0.50 if tint.s > 0.12 else 0.86), 0.0, 1.0))


static func pahlawan(id: String, outfit: int, eq: Dictionary, look: Dictionary) -> Dictionary:
	var k: Dictionary = KELAS.get(id, KELAS.ksatria)
	var w: Dictionary = WAJAH.get(id, WAJAH.ksatria)
	var dibuat := not look.is_empty()
	var jk := "f" if LB.is_female(look) else "m"
	if not dibuat:
		jk = str(w.get("jk", "m"))
	var r := {"jk": jk}
	_wajah(r, look, w, dibuat)
	# --- warna kain ---
	var tint: Color = [Color(1, 1, 1), Color("ff9c8c"), Color("a6e09a"), Color("9cb6ff")][clampi(outfit, 0, 3)]
	var pd := 0.0
	var st := LB.skin_tint(look)
	if not st.is_empty():
		tint = st[0]
		pd = 0.10 if (st[1] as Color).a > 0.0 else 0.0
	var kain := _kain(k.kain, tint)
	var W := {"kain": kain, "kain2": kain.darkened(0.28), "kulit": k.kulit, "gelap": (k.kulit as Color).darkened(0.25), "logam": (k.logam as Color).lerp(kain, 0.0 if tint == Color(1, 1, 1) else 0.18), "linen": Color("a89c80"), "putih": Color(0.5, 0.5, 0.5)}
	var b: Array = []
	var asli: bool = tint == Color(1, 1, 1)
	var isi := func(l: Array) -> void:
		for x: Array in l:
			b.append([x[0], x[1], W[x[2]] if x[2] is String else x[2], (-1.0 if asli and str(x[0]).begins_with("busana_") else pd) if x[2] is String and str(x[2]) == "kain" else (x[3] if x.size() > 3 else 0.0)])
	# --- baju kosmetik ---
	var cb := LB.cosm(str(look.get("clothes", "")))
	var bentuk := LB.shape_of(cb)
	var wb := LB.col(cb.get("color", ""), Color(0.5, 0.5, 0.5))
	var zr: Array = ZIRAH.get(str(eq.get("armor", "")), [])
	var ada_mantel := true
	var badan_kelas := false
	var lengan := false
	var bz: Array = BUSANA_ZIRAH.get(str(eq.get("armor", "")), [])
	var baru := false   # busana konsep menggantikan seluruh lapis badan
	if bentuk in ["", "biasa"]:
		if not bz.is_empty() and ada_busana(bz[0]):
			baru = true
			var wk: Color = W.kain if str(eq.armor) != "baju_kulit" else Color("6a4a30")
			isi.call([[bz[0], bz[1], wk, -1.0 if asli else 0.0], ["sabaton", bz[2], bz[3]]] + ([["sarung", "sg_besi", bz[3]]] if bz[2] == "sr_besi" else []))
			ada_mantel = id in ["ksatria", "penyihir"]
		elif zr.is_empty() and BUSANA.has(id) and ada_busana(BUSANA[id][0][0]):
			baru = true
			isi.call(BUSANA[id])
			ada_mantel = id in ["ksatria", "pemanah"]
	if baru:
		zr = []
		badan_kelas = true
	match "-" if baru else bentuk:
		"-":
			pass
		"petualang":
			isi.call([["kemeja", "k_linen", "linen"], ["celana", "c_kulit", "gelap"]])
			if zr.is_empty():
				isi.call([["rompi", "", redup(wb, 0.62, 1.3)], ["rok_rompi", "", redup(wb, 0.55, 1.3)], ["tali_silang", "", "gelap"]])
			isi.call([["sabuk", "", "kulit"], ["kantong", "", "kulit"]])
		"jubah_pendek":
			isi.call([["kemeja", "k_linen", "linen"], ["celana", "c_kain", "gelap"], ["mantel_panjang", "", redup(wb, 0.80, 1.1)], ["sabuk", "", "kulit"]])
			if zr.is_empty():
				isi.call([["mantel_bahu", "", redup(wb, 0.70, 1.1)]])
		"jubah_panjang":
			isi.call([["jubah_badan", "j_bintang", redup(wb, 0.72, 0.9)], ["sabuk", "", "kulit"], ["selempang", "", redup(wb, 0.50, 0.9)]])
		"bangsawan":
			isi.call([["dublet", "", redup(wb, 0.85, 1.0)], ["kerah", "", redup(wb, 0.65, 1.0)], ["celana", "c_kain", redup(wb, 0.40, 0.8)], ["sabuk", "", "gelap"]])
		_:
			badan_kelas = true
			lengan = bool(k.get("lengan", false))
			isi.call(k.badan)
			if zr.is_empty():
				isi.call(k.zirah)
			elif id in ["ksatria", "pendekar_tombak"]:
				isi.call([["sabuk", "", "kulit"], ["sarung", "sg_kulit", "kulit"]])
			else:
				isi.call((k.zirah as Array).filter(func(x: Array) -> bool: return x[0] in ["sabuk", "kantong", "selempang", "tali_silang"]))
			if not zr.is_empty() and str(eq.get("armor", "")) != "baju_kulit" and id == "pendekar_kapak":
				ada_mantel = false
	if not zr.is_empty():
		isi.call(zr)
	# --- celana ---
	var cp := str(look.get("pants", ""))
	if cp != "" and cp != "celana_kain" and baru:       # celana pilihan menutup kaki busana
		var wcb := LB.col(LB.cosm(cp).get("color", ""), Color("808080"))
		b.append(["celana_luar", "c_kulit" if cp == "celana_kulit" else "c_tempur", redup(wcb, 0.80)])
	elif cp != "" and cp != "celana_kain":
		var wc := LB.col(LB.cosm(cp).get("color", ""), Color("808080"))
		for x: Array in b:
			if x[0] == "celana":
				x[1] = "c_kulit" if cp == "celana_kulit" else "c_tempur"
				x[2] = redup(wc, 0.80)
		if not b.any(func(x: Array) -> bool: return x[0] == "celana"):
			b.append(["celana", "c_kulit" if cp == "celana_kulit" else "c_tempur", redup(wc, 0.80)])
	# --- sepatu ---
	if baru:
		var sp: Array = SEPATU.get(str(eq.get("boots", "")), [])
		if not sp.is_empty():
			b.assign(b.filter(func(x: Array) -> bool: return x[0] != "sabaton"))
			isi.call(sp)
	else:
		isi.call(SEPATU.get(str(eq.get("boots", "")), k.sepatu))
	# --- sarung tangan ---
	var cg := str(look.get("gloves", ""))
	if cg != "":
		b.assign(b.filter(func(x: Array) -> bool: return x[0] != "sarung" and x[0] != "manset_besi"))
		var wg := LB.col(LB.cosm(cg).get("color", ""), Color("7a4a2a"))
		match cg:
			"sarung_besi":
				b.append_array([["sarung", "sg_besi", wg], ["manset_besi", "", wg]])
			"sarung_naga":
				b.append(["sarung", "sg_naga", wg, 0.10])
			_:
				b.append(["sarung", "sg_kulit", redup(wg, 0.95)])
	r["tangan"] = not b.any(func(x: Array) -> bool: return x[0] == "sarung")
	r["lengan"] = lengan
	# --- helm / topi ---
	var hat := LB.cosm(str(look.get("hat", "")))
	var hm := str(eq.get("helmet", ""))
	r["tutup"] = false
	if not hat.is_empty():
		var wh := LB.col(hat.get("color", ""), Color("7a5232"))
		var ph := 0.8 if LB.glow_of(hat).a > 0.0 else 0.0
		match LB.shape_of(hat):
			"topi":
				b.append(["topi_petualang", "", redup(wh, 1.0)])
				r["tutup"] = true
			"tudung":
				b.assign(b.filter(func(x: Array) -> bool: return x[0] != "tudung_turun"))
				b.append(["tudung", "", redup(wh, 1.0, 1.2)])
				r["tutup"] = true
			"mahkota":
				b.append(["mahkota", "", Color("e8404a") if ph == 0.0 else wh, ph])
	elif HELM.has(hm):
		b.append([hm, "", HELM[hm], 0.10 if hm == "helm_legenda" else 0.0])
		r["tutup"] = true
	# --- jubah punggung ---
	var cc := LB.cosm(str(look.get("cape", "")))
	var tudung_ada := b.any(func(x: Array) -> bool: return x[0] == "tudung")
	if not cc.is_empty():
		var wj := LB.col(cc.get("color", ""), Color("b8322a"))
		var bintang := LB.glow_of(cc).a > 0.0
		b.append(["jubah", "jb_bintang" if bintang else ("jb_bangsawan" if str(cc.id) == "jubah_bangsawan" else "jb_polos"), redup(wj, 0.78), 0.06 if bintang else 0.0])
		if badan_kelas and ada_mantel:
			isi.call((k.jubah as Array).filter(func(x: Array) -> bool: return x[0] != "jubah" and not (tudung_ada and x[0] == "tudung_turun")))
	elif badan_kelas and ada_mantel:
		isi.call((k.jubah as Array).filter(func(x: Array) -> bool: return not (tudung_ada and x[0] == "tudung_turun") and not (baru and x[0] in ["tudung_turun", "mantel_bahu", "bulu_bahu"])))
	if id == "pemanah" and not badan_kelas:
		b.append(["tabung_panah", "", W.kulit])
	# --- aksesori ---
	for a: Variant in look.get("accessories", []):
		var c := LB.cosm(str(a))
		var wa := LB.col(c.get("color", ""), Color("d8dce4"))
		var pa := 0.30 if LB.glow_of(c).a > 0.0 else 0.0
		match LB.shape_of(c):
			"sabuk":
				b.assign(b.filter(func(x: Array) -> bool: return x[0] != "sabuk"))
				b.append(["sabuk", "", redup(wa, 1.05)])
			"kalung":
				b.append(["kalung", "", wa, 0.35 if str(c.id) == "kalung_permata" else 0.0])
			"cincin":
				b.append(["cincin", "", Color("e84a5a"), 0.2])
			"perisai_punggung":
				b.append(["perisai_punggung", "", redup(wa, 1.0)])
			"ornamen":
				b.append(["ornamen_bahu", "", wa, pa])
			"sayap":
				b.append(["sayap_malaikat", "", wa, 0.10])
			"sayap_naga":
				b.append(["sayap_naga", "", wa, 0.12])
	# --- senjata & perisai ---
	if not bool(look.get("tanpa_senjata", false)):
		var s := str(eq.get("weapon", ""))
		if W_SENJATA.has(s):
			b.append([s, "", W_SENJATA[s], PENDAR_SENJATA.get(s, 0.0)])
		else:
			var sj := str(k.senjata)
			var t: Array = TINGKAT.get(s, [(W_SENJATA[sj] as Color).darkened(0.08), PENDAR_SENJATA.get(sj, 0.0)])
			b.append([sj, "", t[0], maxf(float(t[1]), float(PENDAR_SENJATA.get(sj, 0.0)))])
		var p := str(eq.get("offhand", ""))
		if p in ["perisai_kayu", "perisai_besi", "perisai_legenda"]:
			b.append([p, "", {"perisai_kayu": Color("9098a4"), "perisai_besi": Color("a8b0bc"), "perisai_legenda": Color("d8b050")}[p], 0.10 if p == "perisai_legenda" else 0.0])
		elif str(k.get("perisai", "")) != "":
			b.append([k.perisai, "", k.w_perisai])
	r["busana"] = b
	return r


static func _wajah(r: Dictionary, look: Dictionary, w: Dictionary, dibuat: bool) -> void:
	var wanita: bool = r.jk == "f"
	var morf := {}
	r["kulit"] = LB.col(look.get("skin_color", ""), w.get("kulit", KULIT_BAWAAN) if not dibuat else KULIT_BAWAAN)
	r["lipstik"] = 0.62 if wanita else 0.06
	r["mata"] = LB.col(look.get("eye_color", ""), w.get("mata", Color("5a3a22")) if not dibuat else Color("4a2e1a"))
	if not dibuat:
		r["rambut"] = w.rambut
		r["rambut_warna"] = w.warna
		r["jenggot"] = w.get("jenggot", [])
		r["cukur"] = float(w.get("cukur", 0.0))
		r["alis"] = w.get("alis", "tegas")
		r["umur"] = w.get("umur", "")
		r["morf"] = (w.get("morf", {}) as Dictionary).duplicate()
		return
	var sh := LB.shape_of(LB.cosm(str(look.get("hair", ""))))
	r["rambut"] = RAMBUT.get(sh, "panjang" if wanita else "pendek3")
	r["rambut_warna"] = LB.hair_color(look)
	var al := str(look.get("brow", ""))
	r["alis"] = al if al in ["tipis", "tebal", "melengkung"] else "tegas"
	if al == "melengkung":
		morf["alis_naik"] = 0.8
	var jg := str(look.get("beard", "")) if not wanita else ""
	r["jenggot"] = JENGGOT.get(jg, [])
	r["cukur"] = {"tipis": 0.85, "tebal": 0.6, "lengkap": 0.6, "kambing": 0.25, "penyihir": 0.4}.get(jg, 0.0)
	match str(look.get("face", "")):
		"bulat": morf["muka_bulat"] = 1.0
		"persegi": morf["muka_persegi"] = 1.0
		"lancip": morf["muka_lancip"] = 1.0
	match str(look.get("eyes", "")):
		"sipit": morf["mata_sipit"] = 1.0
		"besar": morf["mata_besar"] = 1.0
		"tajam": morf["mata_tajam"] = 1.0
	match str(look.get("nose", "")):
		"kecil": morf["hidung_kecil"] = 1.0
		"mancung": morf["hidung_mancung"] = 1.0
		"lebar": morf["hidung_lebar"] = 1.0
	match str(look.get("mouth", "")):
		"senyum": morf["mulut_senyum"] = 0.8
		"datar": morf["mulut_datar"] = 1.0
		"tipis": morf["mulut_tipis"] = 1.0
		"lebar": morf["mulut_lebar"] = 1.0
	var preset: Array = LB.BODY_PRESET.get(str(look.get("body", "")), [0.0, 0.0, 0.0])
	var lebar := float(look.get("width", 0)) + float(preset[0])
	var otot := float(look.get("muscle", 0)) + float(preset[1])
	if lebar > 0.0:
		morf["tubuh_lebar"] = lebar * 0.24
	elif lebar < 0.0:
		morf["tubuh_kurus"] = -lebar * 0.28
	if otot != 0.0:
		morf["tubuh_otot"] = otot * (0.34 if otot > 0.0 else 0.22)
	r["morf"] = morf


# ============ WARGA & TOKOH ============
const COKLAT := Color("5a4030")
const LINEN := Color("82785f")

## Penampilan tiap warga bernama. kunci: jk, umur, rambut, warna, jenggot, cukur, alis, mata, morf, kulit, busana, tutup, lengan, tinggi (pengali).
static func _daftar(baju: Color) -> Dictionary:
	var c := redup(baju, 0.46, 0.95)
	var g := c.darkened(0.35)
	return {
		"bu_sari": {"jk": "f", "umur": "paruh", "rambut": "kuncir", "warna": Color("2c1c12"), "morf": {"tubuh_lebar": 0.55, "muka_bulat": 0.8, "mulut_senyum": 0.5}, "busana": [["kemeja", "k_linen", LINEN], ["rok_panjang", "", c], ["rompi", "", g], ["celemek", "", Color("8c826c")], ["sepatu_rendah", "", COKLAT], ["ikat_kepala", "", Color("80745e")]]},
		"mbak_dewi": {"jk": "f", "rambut": "kuncir", "warna": Color("1e1410"), "mata": Color("3a2414"), "morf": {"mata_besar": 0.4, "mulut_senyum": 0.4}, "lipstik": 0.6, "busana": [["kemeja", "k_linen", Color("92877a")], ["rok_panjang", "", c], ["mantel_bahu", "", g], ["sabuk", "", Color("6a4430")], ["kantong", "", COKLAT], ["sepatu_rendah", "", COKLAT], ["kalung", "", Color("60a0c0"), 0.1]]},
		"pak_joko": {"jk": "m", "umur": "tua", "rambut": "pendek", "warna": Color("a8a6a2"), "jenggot": ["kumis"], "cukur": 0.4, "alis": "tebal", "morf": {"muka_tua": 0.8, "muka_persegi": 0.6}, "busana": [["kemeja", "k_gambeson", c], ["tunik", "", g], ["celana", "c_kulit", Color("4a3a2c")], ["sabuk", "", COKLAT], ["tali_silang", "", Color("4a3020")], ["sepatu_tinggi", "st_kulit", Color("4a3222")], ["gelang_kulit", "", COKLAT]]},
		"pak_budi": {"jk": "m", "umur": "paruh", "rambut": "pendek3", "warna": Color("2a1c12"), "cukur": 0.75, "kulit": Color("b07a50"), "morf": {"tubuh_kurus": 0.3, "hidung_lebar": 0.5}, "tutup": true, "busana": [["kemeja", "k_linen", c], ["celana", "c_kain", Color("5a4c3a")], ["tunik", "", redup(baju, 0.5)], ["sabuk", "", COKLAT], ["topi_jerami", "", Color("7a3a2a")], ["sepatu_rendah", "", Color("4a3626")]]},
		"rina": {"jk": "b", "rambut": "kepang", "warna": Color("3a2416"), "morf": {"mulut_senyum": 0.6}, "busana": [["kemeja", "k_linen", Color("988c76")], ["rok_panjang", "", c], ["rompi", "", c.darkened(0.2)], ["sepatu_rendah", "", COKLAT]]},
		"dika": {"jk": "a", "rambut": "pendek", "warna": Color("241810"), "morf": {}, "kulit": Color("c89468"), "busana": [["kemeja", "k_linen", c], ["tunik", "", c.darkened(0.15)], ["celana", "c_kain", Color("5a4a38")], ["sabuk", "", COKLAT], ["sepatu_rendah", "", COKLAT]]},
		"kepala_suku": {"jk": "m", "umur": "tua", "rambut": "panjang", "warna": Color("c0bcb4"), "jenggot": ["jenggot_tebal", "kumis"], "cukur": 0.5, "alis": "tebal", "morf": {"muka_tua": 0.7, "tubuh_lebar": 0.3}, "busana": [["dublet", "", Color("2a3e2e")], ["mantel_panjang", "", Color("2c4632")], ["celana", "c_kain", Color("3c342c")], ["sabuk", "", Color("5a3a24")], ["jubah", "jb_bangsawan", Color("6e241e")], ["bulu_bahu", "", Color(0.5, 0.5, 0.5)], ["kalung", "", Color("e8c050"), 0.15], ["sepatu_tinggi", "st_kulit", Color("4a3222")], ["tongkat_tetua", "", Color(0.5, 0.5, 0.5)]]},
		"mpu_karta": {"jk": "m", "umur": "paruh", "rambut": "", "warna": Color("2e2016"), "jenggot": ["jenggot_tebal", "kumis"], "cukur": 0.9, "alis": "tebal", "kulit": Color("b8845a"), "morf": {"tubuh_otot": 0.9, "tubuh_lebar": 0.35, "muka_persegi": 0.8}, "lengan": true, "busana": [["rompi", "", Color("5c4a3a")], ["celemek", "", Color("4a3222")], ["celana", "c_kulit", Color("40342a")], ["sabuk", "", Color("3a2a1c")], ["gelang_kulit", "", Color("5a3c28")], ["sepatu_tinggi", "st_kulit", Color("3a2a1e")], ["palu_tempa", "", Color("8a909c")]]},
		"pak_saleh": {"jk": "m", "umur": "tua", "rambut": "pendek2", "warna": Color("8e8a86"), "jenggot": ["kumis"], "cukur": 0.1, "morf": {"muka_tua": 0.6, "tubuh_lebar": 0.6, "muka_bulat": 0.7}, "tutup": true, "busana": [["dublet", "", Color("5a4620")], ["kerah", "", Color("5a4418")], ["mantel_panjang", "", Color("4c3a1c")], ["celana", "c_kain", Color("3a3026")], ["sabuk", "", COKLAT], ["kantong", "", Color("6a4a2a")], ["kacamata", "", Color(0.5, 0.5, 0.5)], ["kopiah", "", Color("4a3a1c")], ["sepatu_rendah", "", Color("3a2a1e")]]},
		"tuan_wira": {"jk": "m", "rambut": "pendek2", "warna": Color("1e1612"), "jenggot": ["kumis", "jenggot_kambing"], "alis": "tegas", "mata": Color("4a5a7a"), "kulit": Color("ecc6a4"), "morf": {"muka_lancip": 0.6, "hidung_mancung": 0.8}, "busana": [["dublet", "", Color("2e2046")], ["kerah", "", Color("33205a")], ["celana", "c_kain", Color("2c2438")], ["jubah", "jb_bangsawan", Color("33205a")], ["sabuk", "", Color("3a2418")], ["kalung", "", Color("c83a5a"), 0.2], ["sarung", "sg_kulit", Color("3a2a20")], ["sepatu_tinggi", "st_kulit", Color("2c201a")]]},
		"prajurit_damar": {"jk": "m", "rambut": "pendek3", "warna": Color("241810"), "cukur": 0.5, "busana": _prajurit(Color("4a5a44"))},
		"laras": {"jk": "f", "rambut": "kuncir", "warna": Color("4a2a18"), "mata": Color("4c7a4a"), "morf": {"mata_tajam": 0.5}, "busana": [["kemeja", "k_linen", LINEN], ["rompi", "", c], ["rok_rompi", "", g], ["celana", "c_kulit", Color("4a3a2a")], ["gelang_kulit", "", COKLAT], ["sabuk", "", COKLAT], ["tudung_turun", "", g], ["tabung_panah", "", COKLAT], ["sepatu_tinggi", "st_kulit", Color("4a3424")], ["busur_panjang", "", Color(0.5, 0.5, 0.5)]]},
		"nyai_sekar": {"jk": "f", "umur": "tua", "rambut": "panjang", "warna": Color("cac8ce"), "morf": {"muka_tua": 0.9, "hidung_mancung": 0.6, "tubuh_kurus": 0.4}, "busana": [["jubah_badan", "j_kain", c], ["mantel_bahu", "", g], ["sabuk", "", COKLAT], ["kantong", "", COKLAT], ["kalung", "", Color("8a5ad0"), 0.4], ["sepatu_rendah", "", Color("3a2a22")]]},
		"pak_ujang": {"jk": "m", "umur": "paruh", "rambut": "pendek", "warna": Color("2a1c12"), "jenggot": ["jenggot_kambing", "kumis"], "cukur": 0.5, "kulit": Color("bc865a"), "tutup": true, "morf": {"tubuh_lebar": 0.35, "mulut_senyum": 0.5}, "busana": [["kemeja", "k_linen", Color("887c62")], ["mantel_panjang", "", c], ["celana", "c_kain", Color("54452f")], ["sabuk", "", COKLAT], ["kantong", "", Color("7a5634")], ["tali_silang", "", COKLAT], ["topi_petualang", "", Color("6a4a30")], ["sepatu_tinggi", "st_kulit", Color("50361f")]]},
		"penjaga_toko": {"jk": "m", "umur": "paruh", "rambut": "pendek2", "warna": Color("4a3622"), "cukur": 0.35, "morf": {"muka_lancip": 0.5, "tubuh_kurus": 0.4}, "busana": [["kemeja", "k_linen", Color("8e8670")], ["rompi", "", Color("3e5a3c")], ["celemek", "", Color("6c7a58")], ["celana", "c_kain", Color("4a4034")], ["kacamata", "", Color(0.5, 0.5, 0.5)], ["kantong", "", COKLAT], ["sepatu_rendah", "", COKLAT]]},
		"penjaga_makan": {"jk": "f", "umur": "paruh", "rambut": "kuncir", "warna": Color("3a2416"), "morf": {"tubuh_lebar": 0.8, "muka_bulat": 1.0, "mulut_senyum": 0.8}, "tutup": true, "busana": [["kemeja", "k_linen", Color("948a72")], ["rok_panjang", "", Color("7a5a28")], ["celemek", "", Color("989080")], ["ikat_kepala", "", Color("8c7c64")], ["sepatu_rendah", "", COKLAT]]},
		"penjaga_alat": {"jk": "m", "umur": "paruh", "rambut": "ikal", "warna": Color("1e1612"), "jenggot": ["kumis"], "cukur": 0.8, "kulit": Color("8a5a38"), "morf": {"tubuh_otot": 0.5, "hidung_lebar": 0.8}, "lengan": false, "busana": [["kemeja", "k_linen", Color("5c6a80")], ["celemek", "", Color("5a4030")], ["celana", "c_tempur", Color("4a4a50")], ["sabuk", "", COKLAT], ["kantong", "", Color("6a4a2a")], ["gelang_kulit", "", COKLAT], ["sepatu_tinggi", "st_kulit", Color("40301f")]]},
		"kapten_kem": {"jk": "m", "umur": "paruh", "rambut": "panjang", "warna": Color("5a3018"), "jenggot": ["jenggot_tebal", "kumis"], "cukur": 0.8, "alis": "tebal", "morf": {"tubuh_otot": 0.7, "tubuh_lebar": 0.3, "muka_persegi": 0.7}, "busana": [["kemeja", "k_gambeson", Color("4a4434")], ["zirah_kulit", "", Color("5e4128")], ["bulu_bahu", "", Color(0.5, 0.5, 0.5)], ["celana", "c_kulit", Color("40342a")], ["sabuk", "", Color("3a2a1c")], ["sarung", "sg_kulit", Color("4a3424")], ["sepatu_tinggi", "st_kulit", Color("3e2c1e")], ["bulu_betis", "", COKLAT], ["kapak_besar", "", Color("a4acb8")]]},
		"penjaga_hutan": {"jk": "m", "rambut": "pendek", "warna": Color("4a2e1a"), "cukur": 0.8, "mata": Color("5a7a4a"), "busana": [["kemeja", "k_linen", Color("8a8468")], ["rompi", "", Color("42563a")], ["celana", "c_kulit", Color("463a2a")], ["ikat_kepala", "", Color("b8a898")], ["gelang_kulit", "", COKLAT], ["sabuk", "", COKLAT], ["tudung_turun", "", Color("34462e")], ["sepatu_tinggi", "st_kulit", Color("4a3424")]]},
		"elara": {"jk": "f", "rambut": "panjang", "warna": Color("8a5a2c"), "mata": Color("3a6a9a"), "kulit": Color("f0ccac"), "lipstik": 0.55, "morf": {"mata_besar": 0.35, "mulut_senyum": 0.45}, "busana": [["dublet", "", Color("2a4c36")], ["rok_panjang", "", Color("264430")], ["jubah", "jb_bangsawan", Color("c8b478")], ["tiara", "", Color("50c890"), 0.3], ["kalung", "", Color("60d0a0"), 0.3], ["sepatu_rendah", "", Color("6a4a30")]]},
		"rekrut_pahlawan": {"jk": "m", "umur": "paruh", "rambut": "pendek", "warna": Color("3a2a1e"), "jenggot": ["jenggot_kambing", "kumis"], "cukur": 0.6, "morf": {"muka_persegi": 0.6}, "busana": [["kemeja", "k_rantai", BAJA], ["celana", "c_kulit", Color("3a2c22")], ["zirah_ksatria", "", Color("8e96a4")], ["tabir", "", Color("7a1e1c")], ["jubah", "jb_bangsawan", Color("7a1e1c")], ["sabuk", "", COKLAT], ["sarung", "sg_besi", Color("8e96a4")], ["sepatu_tinggi", "st_besi", Color("8e96a4")], ["pedang_panjang", "", Color("c4ccd8")]]},
		"rekrut_prajurit": {"jk": "m", "umur": "paruh", "rambut": "pendek3", "warna": Color("241810"), "jenggot": ["kumis"], "cukur": 0.5, "morf": {"tubuh_lebar": 0.3}, "tutup": true, "busana": _prajurit(Color("3c5a36"), "helm_besi")},
		"latih_pahlawan": {"jk": "m", "umur": "tua", "rambut": "kuncir", "warna": Color("9a9894"), "jenggot": ["jenggot_tebal"], "cukur": 0.6, "alis": "tebal", "morf": {"tubuh_otot": 0.9, "muka_tua": 0.5, "muka_persegi": 0.5}, "lengan": true, "busana": [["rompi", "", Color("5a2c22")], ["rok_rompi", "", Color("48241c")], ["celana", "c_kain", Color("38302a")], ["sabuk", "", Color("3a2418")], ["gelang_kulit", "", Color("5a3c28")], ["tali_silang", "", COKLAT], ["sepatu_tinggi", "st_kulit", Color("3a2a1e")], ["pedang_dua_tangan", "", Color("a8b2c0")]]},
		"latih_prajurit": {"jk": "m", "umur": "paruh", "rambut": "", "warna": Color("241810"), "jenggot": ["kumis"], "cukur": 0.9, "kulit": Color("96643e"), "morf": {"tubuh_otot": 0.6}, "busana": _prajurit(Color("6a4a24"))},
		"penjaga_inap": {"jk": "f", "umur": "paruh", "rambut": "kuncir", "warna": Color("6a4424"), "morf": {"tubuh_lebar": 0.3, "mulut_senyum": 0.7}, "busana": [["kemeja", "k_linen", Color("968a72")], ["rok_panjang", "", Color("7a4a24")], ["rompi", "", Color("5c3018")], ["celemek", "", Color("80745c")], ["kalung", "", Color("c8a040")], ["sepatu_rendah", "", COKLAT]]},
		"penjaga_rawat": {"jk": "f", "rambut": "kuncir", "warna": Color("4a2e1a"), "mata": Color("5a7a9a"), "morf": {"mulut_senyum": 0.6}, "tutup": true, "busana": [["kemeja", "k_linen", Color("8c9094")], ["rok_panjang", "", Color("8a9cb0")], ["celemek", "", Color("a4a49e")], ["tudung", "", Color("6a7078")], ["kantong", "", COKLAT], ["sepatu_rendah", "", COKLAT]]},
		"penjaga": {"jk": "m", "rambut": "pendek3", "warna": Color("2a1c12"), "jenggot": ["kumis"], "cukur": 0.6, "tutup": true, "busana": _prajurit(Color("6a2a22"), "helm_baja")},
	}


static func _prajurit(c: Color, helm := "") -> Array:
	if ada_busana("busana_ksatria"):
		var bb := [["busana_ksatria", "bs_ksatria2", c], ["sabaton", "sr_kulit", Color("3e2c1e")], ["sarung", "sg_kulit", Color("4a3424")], ["tombak_besi", "", Color("b4bcc8")]]
		if helm != "":
			bb.append([helm, "", Color("8e96a4")])
		return bb
	var b := [["kemeja", "k_rantai", BAJA], ["tunik", "", c], ["celana", "c_kain", Color("40382e")], ["zirah_besi", "", Color("8a92a0")], ["sabuk", "", COKLAT], ["sarung", "sg_kulit", Color("4a3424")], ["sepatu_tinggi", "st_kulit", Color("3e2c1e")], ["tombak_besi", "", Color("b4bcc8")]]
	if helm != "":
		b.append([helm, "", Color("8e96a4")])
	return b


## Tokoh yang memakai busana konsep: [potongan, lapisan, warna kain, sepatu], potongan lama yang dipertahankan ditulis setelahnya.
const NAIK := {
	"rekrut_pahlawan": [["busana_ksatria", "", Color("6e1a1a")], ["sabaton", "sr_besi", Color("868e9b")], ["sarung", "sg_besi", Color("868e9b")]],
	"laras": [["busana_pemanah", "", Color("55683c")], ["sabaton", "sr_kulit", Color("4a3424")]], "penjaga_hutan": [["busana_pemanah", "", Color("3c5236")], ["sabaton", "sr_kulit", Color("4a3424")]],
	"nyai_sekar": [["busana_penyihir", "", Color("4c3270"), -1.0], ["sabaton", "sr_kulit", Color("3a2a22")]], "malzareth": [["busana_penyihir", "", Color("1c1428")], ["sabaton", "sr_kulit", Color("1c161c")]],
	"kapten_kem": [["busana_kapak", "", Color("4a3a2c")], ["sabaton", "sr_kulit", Color("3e2c1e")]], "latih_prajurit": [["busana_tombak", "", Color("6a4a24")], ["sabaton", "sr_kulit", Color("3a2c22")]],
}
const NAIK_WARGA := {"m": "busana_warga", "f": "busana_wargi"}
const NAIK_BANGSAWAN := ["tuan_wira", "pak_saleh", "kepala_suku", "pak_ujang"]
const NAIK_SIMPAN := ["tudung", "celemek", "kantong", "kerudung", "topi_jerami", "topi_petualang", "kopiah", "bulu_bahu", "tongkat_tetua", "palu_tempa", "tiara", "gelang_kulit", "pedang_dua_tangan", "jubah", "pedang_panjang", "tabung_panah", "busur_panjang", "kapak_besar", "tombak_besi", "tongkat_malzareth", "ornamen_bahu", "kalung", "kerah_tinggi", "ikat_kepala", "sarung", "kacamata"]


static func _naik(id: String, model: String, r: Dictionary) -> void:
	var k := id if NAIK.has(id) else model
	var b: Array = []
	if NAIK.has(k):
		if not ada_busana(NAIK[k][0][0]):
			return
		b = NAIK[k].duplicate(true)
	elif r.jk in ["m", "f"] and not id in ["mpu_karta", "latih_pahlawan", "pak_joko"]:      # warga biasa: warna kain dari baju lamanya
		var n: String = "busana_bangsawan" if id in NAIK_BANGSAWAN else NAIK_WARGA[r.jk]
		if not ada_busana(n) or (r.busana as Array).any(func(x: Array) -> bool: return str(x[0]).begins_with("busana_")):
			return
		var w := Color("5c5a44")
		for x: Array in r.busana:
			if x[0] in ["rompi", "tunik", "dublet", "mantel_panjang", "rok_panjang"]:
				w = x[2]
				break
		b = [[n, "", Color.from_hsv(w.h, w.s * 0.75, clampf(w.v, 0.22, 0.42))], ["sabaton", "sr_kulit", Color("4a3424")]]
	else:
		return
	for x: Array in r.busana:
		if x[0] in NAIK_SIMPAN and not b.any(func(y: Array) -> bool: return y[0] == x[0]):
			b.append(x)
	r["busana"] = b


## Warna dasar bila warga tanpa resep khusus.
const UMUM := {
	"warga_ibu": {"jk": "f", "rambut": "kuncir", "warna": Color("2c1c12")}, "warga_ibu2": {"jk": "f", "rambut": "kuncir", "warna": Color("3a2416")},
	"warga_bapak": {"jk": "m", "rambut": "pendek", "warna": Color("2a1c12"), "cukur": 0.4}, "warga_bapak2": {"jk": "m", "umur": "paruh", "rambut": "pendek2", "warna": Color("3a2818"), "jenggot": ["kumis"], "cukur": 0.4},
	"anak_desa": {"jk": "a", "rambut": "pendek", "warna": Color("2a1c12")}, "nenek_penjual": {"jk": "f", "umur": "tua", "rambut": "kuncir", "warna": Color("c8c6c4"), "morf": {"muka_tua": 1.0}, "tutup": true},
	"petani": {"jk": "m", "umur": "paruh", "rambut": "pendek3", "warna": Color("4a3624"), "jenggot": ["kumis"], "cukur": 0.7, "kulit": Color("b88258"), "tutup": true},
}


static var _nomor := -1


static func warga(id: String, model: String, baju := Color(1, 1, 1), nama := "") -> Dictionary:
	var d := _daftar(baju)
	var r: Dictionary
	if d.has(id):
		r = (d[id] as Dictionary).duplicate(true)
	elif model == "malzareth":
		r = {"jk": "m", "umur": "tua", "rambut": "panjang", "warna": Color("8a8896"), "jenggot": ["jenggot_penyihir", "kumis"], "alis": "tebal", "mata": Color("ff3a2a"), "mata_pendar": 1.2, "kulit": Color("c2b2b0"), "cukur": 0.2,
			"morf": {"muka_tua": 0.8, "muka_lancip": 0.8, "hidung_mancung": 0.9, "mata_tajam": 1.0, "tubuh_kurus": 0.3},
			"busana": [["jubah_badan", "j_kain", Color("241a34")], ["selempang", "", Color("3a1c50"), 0.04], ["kerah_tinggi", "", Color("2c1c40")], ["mantel_bahu", "", Color("1c1428")], ["ornamen_bahu", "", Color("8a40d8"), 0.4], ["jubah", "jb_bangsawan", Color("2a1238")], ["sabuk", "", Color("241a20")], ["sarung", "sg_naga", Color("4a3a5a")], ["kalung", "", Color("b040ff"), 0.8], ["sepatu_tinggi", "st_kulit", Color("1c161c")], ["tongkat_malzareth", "", Color("a04cff"), 0.9]]}
	elif model == "prajurit":
		_nomor += 1
		var n := _nomor % 8
		var helm: String = ["helm_besi", "helm_baja", "", "helm_kulit", "helm_besi", "", "helm_baja", "helm_kulit"][n]
		var pr := n in [2, 5]
		r = {"jk": "f" if pr else "m", "umur": "paruh" if n in [3, 6] else "", "rambut": ["pendek3", "pendek3", "kuncir", "pendek2", "", "kepang", "ikal", "pendek2"][n], "warna": [Color("241810"), Color("5a3a20"), Color("3a2416"), Color("8a8680"), Color("1a1410"), Color("8a5a30"), Color("1a1410"), Color("7a3a1c")][n],
			"jenggot": [] if pr else [["kumis"], [], [], ["jenggot_tebal", "kumis"], ["jenggot_kambing"], [], [], ["jenggot_tebal"]][n], "cukur": 0.0 if pr else 0.5, "kulit": [Color("d09c72"), Color("e0b088"), Color("dca47c"), Color("c08a60"), Color("96643e"), Color("e8bc94"), Color("7a4a2c"), Color("d8a880")][n],
			"tutup": helm != "", "busana": _prajurit(Color("44573c"), helm)}
		nama = "prajurit%d" % n
		r["morf"] = [{"muka_persegi": 0.9, "hidung_lebar": 0.6}, {"muka_lancip": 0.7, "hidung_mancung": 0.6}, {"mata_besar": 0.4}, {"muka_persegi": 0.7, "tubuh_lebar": 0.4}, {"hidung_lebar": 0.9, "tubuh_otot": 0.5}, {"mata_tajam": 0.6}, {"hidung_lebar": 0.8, "muka_bulat": 0.5}, {"muka_bulat": 0.8, "tubuh_kurus": 0.4}][n]
	elif UMUM.has(model):
		r = (UMUM[model] as Dictionary).duplicate(true)
		var c := redup(baju, 0.46, 0.95) if baju != Color(1, 1, 1) else Color("6a5a44")
		match model:
			"warga_ibu", "warga_ibu2":
				r["busana"] = [["kemeja", "k_linen", LINEN], ["rok_panjang", "", c], ["rompi", "", c.darkened(0.3)], ["sabuk", "", COKLAT], ["sepatu_rendah", "", COKLAT]]
			"anak_desa":
				r["busana"] = [["kemeja", "k_linen", c], ["tunik", "", c.darkened(0.2)], ["celana", "c_kain", Color("5a4a38")], ["sabuk", "", COKLAT], ["sepatu_rendah", "", COKLAT]]
			"nenek_penjual":
				r["busana"] = [["kemeja", "k_linen", Color("7c705e")], ["rok_panjang", "", Color("433a40")], ["mantel_bahu", "", Color("4c3a32")], ["celemek", "", Color("857a66")], ["tudung", "", Color("4c3e38")], ["sepatu_rendah", "", COKLAT]]
			"petani":
				r["busana"] = [["kemeja", "k_linen", Color("a8986c")], ["tunik", "", Color("6e6038")], ["celana", "c_kain", Color("5a4c38")], ["sabuk", "", COKLAT], ["topi_jerami", "", Color("6a4030")], ["sepatu_rendah", "", COKLAT]]
			_:
				r["busana"] = [["kemeja", "k_linen", LINEN], ["tunik", "", c], ["celana", "c_kain", Color("4a3e30")], ["sabuk", "", COKLAT], ["sepatu_rendah", "", COKLAT]]
	else:
		return {}
	_naik(id, model, r)
	r["rambut_warna"] = r.get("warna", Color("2a1c12"))
	r.erase("warna")
	if not r.has("lipstik"):
		r["lipstik"] = 0.50 if r.jk == "f" else (0.15 if r.jk == "b" else 0.05)
	if not r.has("kulit"):
		r["kulit"] = [Color("d8a67c"), Color("c89064"), Color("e4b894"), Color("b87e54"), Color("d09c72")][absi((id + nama).hash()) % 5].lightened(0.08 if r.jk in ["f", "b"] else 0.0)
	if not r.has("mata"):
		r["mata"] = Color("4a2e1a")
	r["tangan"] = not (r.busana as Array).any(func(x: Array) -> bool: return x[0] == "sarung")
	# ciri kecil yang tetap menurut nama, supaya tidak ada dua wajah yang sama
	var h := absi((id + "/" + nama).hash())
	var m: Dictionary = r.get("morf", {})
	for i in 4:
		var n: String = ["hidung_mancung", "muka_lancip", "mata_sipit", "hidung_lebar", "muka_bulat", "mulut_lebar", "hidung_kecil", "mulut_tipis"][(h >> (i * 5)) % 8]
		if not m.has(n):
			m[n] = 0.25 + 0.08 * float((h >> (i * 3)) % 8)
	r["morf"] = m
	return r


## Orang: id model yang digambar dengan perakit manusia.
static func ada(id: String) -> bool:
	return KELAS.has(id) or UMUM.has(id) or id in ["prajurit", "malzareth"]
