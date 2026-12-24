extends RefCounted
## Pustaka gambar vektor untuk proyek SMP. Semua fungsi statis; `c` = CanvasItem yang sedang di _draw.
## Koordinat = koordinat pentas (tinggi 656, lebar L). Teks: pos.y adalah TENGAH huruf. t = waktu (detik) untuk gerak.

const TINTA := Color("13262f")
const PUTIH := Color("f3f6f4")
const REDUP := Color("a9c0c6")
const KUNYIT := Color("f2b33d")
const DAUN := Color("4fb286")
const BATA := Color("e0694a")
const LANGIT := Color("5aa9e6")

# --- dasar ---------------------------------------------------------------------------------------------------------

## Bilangan semu-acak tetap 0..1 dari indeks (agar gambar tidak bergetar tiap bingkai).
static func acak(i: float) -> float:
	return fposmod(sin(i * 127.1 + 11.7) * 43758.5453, 1.0)


static func font() -> Font:
	return ThemeDB.fallback_font


static func lebar_teks(s: String, uk := 20) -> float:
	return font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, uk).x


## rata: 0 kiri, 1 tengah, 2 kanan. kontur: garis tepi agar terbaca di atas gambar. Mengembalikan lebar teks.
static func teks(c: CanvasItem, pos: Vector2, s: String, uk := 20, w := PUTIH, rata := 0, kontur := false) -> float:
	var lb := lebar_teks(s, uk)
	var p := Vector2(pos.x - lb * 0.5 * rata, pos.y + uk * 0.36)
	if kontur:
		c.draw_string_outline(font(), p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, uk, 8, Color(TINTA, 0.85) if w.get_luminance() > 0.45 else Color(1, 1, 1, 0.85))
	c.draw_string(font(), p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, uk, w)
	return lb


## Teks di dalam pil. rata seperti teks(). Mengembalikan kotak pil.
static func label(c: CanvasItem, pos: Vector2, s: String, uk := 20, w := PUTIH, latar := Color(0.075, 0.15, 0.185, 0.88), rata := 1) -> Rect2:
	var lb := lebar_teks(s, uk)
	var r := Rect2(pos.x - lb * 0.5 * rata - 12, pos.y - uk * 0.8, lb + 24, uk * 1.6)
	kotak(c, r, uk * 0.5, latar)
	teks(c, Vector2(r.position.x + 12, pos.y), s, uk, w)
	return r


static func kotak(c: CanvasItem, r: Rect2, sudut: float, w: Color, garis_tepi := Color.TRANSPARENT, lebar := 0.0, bayang_px := 0.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = w
	sb.set_corner_radius_all(int(minf(sudut, minf(r.size.x, r.size.y) * 0.5)))
	if lebar > 0.0:
		sb.border_color = garis_tepi
		sb.set_border_width_all(int(ceilf(lebar)))
	if bayang_px > 0.0:
		sb.shadow_color = Color(0, 0.05, 0.08, 0.28)
		sb.shadow_size = int(bayang_px)
		sb.shadow_offset = Vector2(0, bayang_px * 0.45)
	c.draw_style_box(sb, r)


## Poligon isi rata dengan tepi halus.
static func poli(c: CanvasItem, pts: PackedVector2Array, w: Color) -> void:
	if pts.size() < 3 or Geometry2D.triangulate_polygon(pts).is_empty():
		return
	c.draw_colored_polygon(pts, w)
	if w.a > 0.95:
		var g := pts.duplicate()
		g.append(pts[0])
		c.draw_polyline(g, w, 1.0, true)


## Poligon dengan warna tiap titik (gradasi).
static func poligrad(c: CanvasItem, pts: PackedVector2Array, ws: PackedColorArray) -> void:
	if pts.size() >= 3 and not Geometry2D.triangulate_polygon(pts).is_empty():
		c.draw_polygon(pts, ws)


static func gradasi(c: CanvasItem, r: Rect2, atas: Color, bawah: Color) -> void:
	if r.size.x > 0.0 and r.size.y > 0.0:
		c.draw_primitive(PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]),
			PackedColorArray([atas, atas, bawah, bawah]), PackedVector2Array())


## Gradasi mendatar (untuk kesan tabung/silinder).
static func gradasi_x(c: CanvasItem, r: Rect2, kiri: Color, kanan: Color) -> void:
	if r.size.x > 0.0 and r.size.y > 0.0:
		c.draw_primitive(PackedVector2Array([r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)]),
			PackedColorArray([kiri, kanan, kanan, kiri]), PackedVector2Array())


static func bulat(c: CanvasItem, p: Vector2, r: float, w: Color) -> void:
	c.draw_circle(p, r, w, true, -1.0, true)


static func cincin(c: CanvasItem, p: Vector2, r: float, w: Color, lebar := 2.0) -> void:
	c.draw_circle(p, r, w, false, lebar, true)


static func titik_elips(p: Vector2, rx: float, ry: float, dari := 0.0, ke := TAU, n := 28, putar := 0.0) -> PackedVector2Array:
	var a := PackedVector2Array()
	var tutup := absf(ke - dari - TAU) < 0.001
	for i in (n if tutup else n + 1):
		var s := dari + (ke - dari) * i / n
		a.append(p + Vector2(cos(s) * rx, sin(s) * ry).rotated(putar))
	return a


static func elips(c: CanvasItem, p: Vector2, rx: float, ry: float, w: Color, putar := 0.0) -> void:
	if rx > 0.3 and ry > 0.3:
		poli(c, titik_elips(p, rx, ry, 0.0, TAU, 28, putar), w)


static func garis(c: CanvasItem, a: Vector2, b: Vector2, w: Color, lebar := 2.0, ujung_bulat := false) -> void:
	c.draw_line(a, b, w, lebar, true)
	if ujung_bulat:
		bulat(c, a, lebar * 0.5, w)
		bulat(c, b, lebar * 0.5, w)


static func jalur(c: CanvasItem, pts: PackedVector2Array, w: Color, lebar := 3.0) -> void:
	if pts.size() >= 2:
		c.draw_polyline(pts, w, lebar, true)


static func putus(c: CanvasItem, a: Vector2, b: Vector2, w: Color, lebar := 2.0, ruas := 10.0) -> void:
	if a.distance_to(b) > 1.0:
		c.draw_dashed_line(a, b, w, lebar, ruas, true, true)


## Lengkung halus (kurva kuadrat) dari a ke b dengan titik tarik k.
static func kurva(a: Vector2, k: Vector2, b: Vector2, n := 16) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in n + 1:
		var s := float(i) / n
		o.append(a.lerp(k, s).lerp(k.lerp(b, s), s))
	return o


## Panah gaya/arah dengan label opsional di dekat ujungnya.
static func panah(c: CanvasItem, a: Vector2, b: Vector2, w: Color, lebar := 6.0, s := "", uk := 20) -> void:
	var d := b - a
	if d.length() < 4.0:
		return
	var u := d.normalized()
	var n := u.orthogonal()
	var kp := minf(lebar * 3.0, d.length() * 0.7)
	garis(c, a, b - u * kp * 0.8, w, lebar)
	poli(c, PackedVector2Array([b, b - u * kp + n * kp * 0.6, b - u * kp - n * kp * 0.6]), w)
	if s != "":
		label(c, b + u * 20 + Vector2(u.x * (lebar_teks(s, uk) * 0.5 + 6), u.y * 8), s, uk, w.lightened(0.35))


## Garis ukur berujung tegak + label di tengah.
static func ukuran(c: CanvasItem, a: Vector2, b: Vector2, s: String, w := PUTIH, uk := 20) -> void:
	var d := b - a
	if d.length() < 2.0:
		return
	var n := d.normalized().orthogonal() * 8.0
	garis(c, a, b, w, 2.0)
	garis(c, a - n, a + n, w, 2.0)
	garis(c, b - n, b + n, w, 2.0)
	if s != "":
		label(c, (a + b) * 0.5, s, uk, w)


static func bintang(c: CanvasItem, p: Vector2, r: float, isi: bool, w := KUNYIT) -> void:
	var a := PackedVector2Array()
	for i in 10:
		a.append(p + Vector2.UP.rotated(i * PI / 5.0) * (r if i % 2 == 0 else r * 0.46))
	if isi:
		poli(c, a, w)
		poli(c, PackedVector2Array([a[0], a[1], p, a[9]]), w.lightened(0.3))
	else:
		a.append(a[0])
		c.draw_polyline(a, Color(w, 0.5), 2.5, true)


static func bayang(c: CanvasItem, p: Vector2, rx: float, ry := 0.0, pekat := 0.22) -> void:
	c.draw_colored_polygon(titik_elips(p, rx, ry if ry > 0.0 else rx * 0.16), Color(0.02, 0.06, 0.08, pekat))


## Angka gaya Indonesia: koma desimal, nol di belakang dibuang, titik ribuan (8.000).
static func angka(v: float, desimal := 1) -> String:
	var p := pow(10.0, desimal)
	var b := roundf(v * p) / p
	if b == 0.0:
		return "0"
	var s := String.num(absf(b), desimal)
	var kiri := s.get_slice(".", 0)
	var kanan := s.get_slice(".", 1) if "." in s else ""
	while kanan.ends_with("0"):
		kanan = kanan.left(-1)
	var o := ""
	for i in kiri.length():
		if i > 0 and (kiri.length() - i) % 3 == 0:
			o += "."
		o += kiri[i]
	return ("−" if b < 0 else "") + o + ("," + kanan if kanan != "" else "")


## "Rp8.000"
static func rupiah(v: float) -> String:
	return ("−" if v < 0 else "") + "Rp" + angka(absf(v), 0)


## Grafik garis. o: {judul, x_label, x_maks, y_maks, bagi_x, bagi_y, seri: [{warna, titik: PackedVector2Array}], target: [y, teks]}
static func grafik(c: CanvasItem, r: Rect2, o: Dictionary) -> void:
	kotak(c, r, 12, Color(0.075, 0.15, 0.185, 0.94), Color("35596a"), 1)
	var d := Rect2(r.position + Vector2(62, 54), r.size - Vector2(84, 92))
	teks(c, r.position + Vector2(14, 20), str(o.get("judul", "")), 20, PUTIH)
	teks(c, Vector2(r.end.x - 14, r.position.y + 20), str(o.get("x_label", "")), 20, REDUP, 2)
	var xm := maxf(float(o.get("x_maks", 1.0)), 0.0001)
	var ym := maxf(float(o.get("y_maks", 1.0)), 0.0001)
	var by := int(o.get("bagi_y", 2))
	var bx := int(o.get("bagi_x", 4))
	for i in by + 1:
		var y := d.end.y - d.size.y * i / by
		c.draw_line(Vector2(d.position.x, y), Vector2(d.end.x, y), Color("35596a"), 1.0)
		teks(c, Vector2(d.position.x - 8, y), angka(ym * i / by), 20, REDUP, 2)
	for i in bx + 1:
		teks(c, Vector2(d.position.x + d.size.x * i / bx, d.end.y + 20), angka(xm * i / bx), 20, REDUP, 1)
	if o.get("target") != null:
		var yt := d.end.y - d.size.y * clampf(float(o.target[0]) / ym, 0, 1)
		putus(c, Vector2(d.position.x, yt), Vector2(d.end.x, yt), KUNYIT, 2)
	for s in o.get("seri", []):
		var a := PackedVector2Array()
		for q in s.titik:
			a.append(Vector2(d.position.x + d.size.x * clampf(q.x / xm, 0, 1), d.end.y - d.size.y * clampf(q.y / ym, 0, 1)))
		jalur(c, a, s.warna, 3.0)
		if a.size() > 0:
			bulat(c, a[a.size() - 1], 5, s.warna)
	if o.get("target") != null and str(o.target[1]) != "":
		var y2 := d.end.y - d.size.y * clampf(float(o.target[0]) / ym, 0, 1)
		label(c, Vector2(d.end.x, y2 - 18 if y2 - 34 > d.position.y else y2 + 18), str(o.target[1]), 20, KUNYIT, Color(0.075, 0.15, 0.185, 0.8), 2)


# --- langit & bentang alam -------------------------------------------------------------------------------------------

## waktu: "pagi" | "siang" | "senja" | "malam". Digambar sampai jauh di atas pentas (layar tinggi aman).
static func langit(c: CanvasItem, L: float, bawah := 420.0, waktu := "siang") -> void:
	var w: Array = {"pagi": ["7cc0dd", "fbe6c0"], "siang": ["3f97cf", "cdeaf2"], "senja": ["4a5a8f", "f6b27a"], "malam": ["0b1c33", "2c4a68"]}[waktu]
	c.draw_rect(Rect2(-10, -900, L + 20, 902), Color(str(w[0])))
	gradasi(c, Rect2(-10, 0, L + 20, bawah), Color(str(w[0])), Color(str(w[1])))
	if waktu == "malam":
		for i in 46:
			bulat(c, Vector2(acak(i) * L, acak(i + 70) * bawah * 0.7), 0.8 + acak(i + 9) * 1.3, Color(1, 1, 0.9, 0.35 + acak(i + 3) * 0.55))


static func matahari(c: CanvasItem, p: Vector2, r := 34.0, w := Color("fff0bd")) -> void:
	for i in 5:
		bulat(c, p, r * (3.2 - i * 0.5), Color(w, 0.07))
	bulat(c, p, r, w)


static func awan(c: CanvasItem, p: Vector2, s := 1.0, alfa := 1.0) -> void:
	for l in 2:
		var w := Color(0.84, 0.91, 0.95, alfa) if l == 0 else Color(1, 1, 1, alfa)
		var o := Vector2(0, 5 if l == 0 else 0) * s
		for b in [[-46, 4, 20], [-22, -10, 27], [8, -18, 33], [36, -4, 25], [58, 6, 16]]:
			bulat(c, p + o + Vector2(b[0], b[1]) * s, b[2] * s, w)
		kotak(c, Rect2(p + o + Vector2(-62, 0) * s, Vector2(134, 23) * s), 12 * s, w)


## Deret awan yang bergerak pelan.
static func awan_jalan(c: CanvasItem, L: float, t: float, n := 3, y := 70.0) -> void:
	for i in n:
		awan(c, Vector2(fposmod((i + acak(i * 3 + 1) * 0.6) / n * (L + 240.0) + t * (4.0 + i * 2.0), L + 240.0) - 120.0, y + acak(i + 5) * 70.0), 0.6 + acak(i + 8) * 0.5)


## Punggung gunung/bukit; y = kaki, h = tinggi puncak.
static func gunung(c: CanvasItem, L: float, y: float, h: float, w: Color, benih := 1.0, runcing := false) -> void:
	var a := PackedVector2Array([Vector2(-10, y)])
	var ws := PackedColorArray([w.lightened(0.22)])
	var n := 44
	for i in n + 1:
		var x := float(i) / n
		var g := 0.45 + 0.3 * sin(x * 6.3 + benih) + 0.17 * sin(x * 14.0 + benih * 2.3)
		if runcing:
			g = maxf(g * 0.5, 1.0 - absf(x - 0.2 - 0.6 * acak(benih)) * 3.0 + 0.03 * sin(x * 60.0))
		a.append(Vector2(-10 + x * (L + 20), y - h * clampf(g, 0.05, 1.0)))
		ws.append(w)
	a.append(Vector2(L + 10, y))
	ws.append(w.lightened(0.22))
	poligrad(c, a, ws)


## Tanah datar dengan gradasi ke bawah pentas.
static func tanah(c: CanvasItem, L: float, y: float, w: Color, bawah := 660.0) -> void:
	gradasi(c, Rect2(-10, y, L + 20, bawah - y), w.lightened(0.07), w.darkened(0.22))


static func rumput(c: CanvasItem, p: Vector2, s := 1.0, t := 0.0, w := Color("5d9a4a")) -> void:
	for i in 5:
		var g := (i - 2) * 5.0 + sin(t * 1.7 + p.x * 0.05 + i) * 2.0
		jalur(c, kurva(p + Vector2((i - 2) * 3.0, 0) * s, p + Vector2((i - 2) * 3.0, -9) * s, p + Vector2(g, -16 - acak(i + p.x) * 7) * s, 5), w.lightened(acak(i + p.x) * 0.2), 2.2 * s)


static func semak(c: CanvasItem, p: Vector2, s := 1.0, w := Color("3f7d4a")) -> void:
	bayang(c, p, 34 * s)
	for b in [[-20, -10, 16], [18, -10, 17], [0, -20, 21], [-8, -8, 16], [10, -7, 15]]:
		bulat(c, p + Vector2(b[0], b[1]) * s, b[2] * s, w)
	for b in [[-22, -15, 9], [-3, -27, 12], [16, -16, 9]]:
		bulat(c, p + Vector2(b[0], b[1]) * s, b[2] * s, w.lightened(0.13))


static func pohon(c: CanvasItem, p: Vector2, s := 1.0, t := 0.0, w := Color("3b7a45")) -> void:
	bayang(c, p, 46 * s)
	poli(c, PackedVector2Array([p + Vector2(-9, 0) * s, p + Vector2(-5, -62) * s, p + Vector2(5, -62) * s, p + Vector2(10, 0) * s]), Color("6d4c35"))
	var g := sin(t * 0.9 + p.x) * 2.0 * s
	for b in [[-30, -72, 26], [30, -74, 27], [0, -64, 28], [-16, -102, 28], [17, -104, 27], [0, -88, 34]]:
		bulat(c, p + Vector2(b[0], b[1]) * s + Vector2(g, 0), b[2] * s, w)
	for b in [[-28, -82, 15], [-10, -114, 17], [20, -108, 14], [6, -86, 16], [32, -84, 11]]:
		bulat(c, p + Vector2(b[0], b[1]) * s + Vector2(g * 1.3, 0), b[2] * s, w.lightened(0.12))


static func kelapa(c: CanvasItem, p: Vector2, s := 1.0, t := 0.0, miring := 26.0) -> void:
	bayang(c, p, 34 * s)
	var puncak := p + Vector2(miring, -150) * s
	var b := kurva(p, p + Vector2(miring * 0.1, -90) * s, puncak, 12)
	for i in b.size() - 1:
		garis(c, b[i], b[i + 1], Color("8a6a4a") if i % 2 == 0 else Color("7b5c3f"), (13.0 - i * 0.45) * s)
	for i in 8:
		var a := -PI * 0.5 + (i - 3.5) * 0.62
		var g := sin(t * 1.3 + i + p.x) * 0.05
		var arah := Vector2(cos(a + g), sin(a + g) * 0.75) * 74.0 * s
		var ujung := puncak + arah + Vector2(0, 34) * s
		var tulang := kurva(puncak, puncak + arah * 0.7 + Vector2(0, -12) * s, ujung, 9)
		var daun := PackedVector2Array(tulang)
		for j in range(8, 0, -1):
			daun.append(tulang[j] + Vector2(0, 15.0 * sin(j / 9.0 * PI)) * s)
		poli(c, daun, Color("3d8a4c").lightened(0.1 * (i % 3)))
	for k in [[-7, 6], [6, 8], [0, 12]]:
		bulat(c, puncak + Vector2(k[0], k[1]) * s, 7 * s, Color("9a7a3c"))


## Serumpun padi. matang 0..1 (hijau ke kuning), subur 0..1 (tinggi).
static func padi(c: CanvasItem, p: Vector2, s := 1.0, t := 0.0, matang := 0.6, subur := 1.0) -> void:
	var w := Color("58a83f").lerp(Color("e6bd3f"), matang)
	var h := 30.0 * (0.35 + 0.65 * subur) * s
	for i in 4:
		var d := (i - 1.5) * 6.0 * s
		var g := sin(t * 1.6 + p.x * 0.03 + i * 0.4) * 3.0 * s
		var u := p + Vector2(d * 1.5 + g, -h)
		c.draw_line(p + Vector2(d * 0.3, 0), u, w.darkened(0.12), 2.0 * s, true)
		if subur > 0.35:
			c.draw_line(u, u + Vector2(signf(d) * 6.0 + g * 0.4, 7.0) * s, w.lightened(0.2), 3.4 * s, true)


## Tinggi permukaan air di x (untuk mengapungkan benda).
static func ombak(x: float, y: float, t: float, amp := 4.0) -> float:
	return y + sin(x * 0.021 + t * 1.4) * amp + sin(x * 0.047 - t * 1.1) * amp * 0.45


## Laut/sungai bergelombang; r = kotak air. Permukaan bergerak.
static func laut(c: CanvasItem, r: Rect2, t: float, atas := Color("3aa0b8"), bawah := Color("0f4d6e"), amp := 4.0) -> void:
	var a := PackedVector2Array()
	var ws := PackedColorArray()
	for i in 49:
		var x := r.position.x + r.size.x * i / 48.0
		a.append(Vector2(x, ombak(x, r.position.y, t, amp)))
		ws.append(atas)
	var pinggir := a.duplicate()
	a.append(r.end)
	ws.append(bawah)
	a.append(Vector2(r.position.x, r.end.y))
	ws.append(bawah)
	c.draw_polygon(a, ws)
	c.draw_polyline(pinggir, Color(1, 1, 1, 0.6), 2.5, true)


## Kilau riak mendatar di permukaan air.
static func riak(c: CanvasItem, r: Rect2, t: float, n := 18, w := Color(1, 1, 1, 0.22)) -> void:
	for i in n:
		var k := acak(i + 31)
		var p := Vector2(r.position.x + fposmod(acak(i) * r.size.x + t * (5 + k * 8), r.size.x), r.position.y + k * r.size.y)
		c.draw_line(p, p + Vector2((12.0 + 26.0 * k) * (0.6 + 0.4 * sin(t * 1.5 + i)), 0), w, 2.0, true)


# --- bangunan & tokoh ------------------------------------------------------------------------------------------------

## Rumah desa beratap limasan; p = tengah kaki.
static func rumah(c: CanvasItem, p: Vector2, s := 1.0, dinding := Color("e8d5b0"), atap := Color("a8523a")) -> void:
	bayang(c, p + Vector2(0, 2), 92 * s, 9 * s)
	gradasi(c, Rect2(p + Vector2(-70, -66) * s, Vector2(140, 66) * s), dinding.darkened(0.18), dinding)
	c.draw_rect(Rect2(p + Vector2(-70, -8) * s, Vector2(140, 8) * s), Color("8d8578"))
	kotak(c, Rect2(p + Vector2(-14, -48) * s, Vector2(28, 48) * s), 3, Color("6b452c"))
	for x in [-54.0, 30.0]:
		kotak(c, Rect2(p + Vector2(x, -46) * s, Vector2(24, 24) * s), 3, Color("6b452c"))
		kotak(c, Rect2(p + Vector2(x + 3, -43) * s, Vector2(18, 18) * s), 2, Color("ffe5a0"))
	poli(c, PackedVector2Array([p + Vector2(-90, -60) * s, p + Vector2(-46, -86) * s, p + Vector2(-30, -116) * s, p + Vector2(30, -116) * s, p + Vector2(46, -86) * s, p + Vector2(90, -60) * s]), atap)
	poli(c, PackedVector2Array([p + Vector2(-46, -86) * s, p + Vector2(-30, -116) * s, p + Vector2(30, -116) * s, p + Vector2(46, -86) * s]), atap.lightened(0.12))
	for i in 7:
		c.draw_line(p + Vector2(-24 + i * 8, -114) * s, p + Vector2(-75 + i * 25, -62) * s, Color(0, 0, 0, 0.1), 1.5, true)


## Gedung kota dengan jendela; r = kotak gedung.
static func gedung(c: CanvasItem, r: Rect2, benih := 1.0, w := Color("5b7f92"), nyala := 0.4) -> void:
	gradasi_x(c, r, w.lightened(0.08), w.darkened(0.12))
	c.draw_rect(Rect2(r.position, Vector2(r.size.x, 6)), w.lightened(0.2))
	var kol := maxi(2, int(r.size.x / 22.0))
	for i in kol:
		for j in maxi(2, int(r.size.y / 28.0)):
			var p := r.position + Vector2((i + 0.5) * r.size.x / kol - 5, 14 + j * 28.0)
			if p.y + 14 < r.end.y:
				c.draw_rect(Rect2(p, Vector2(10, 14)), Color("ffe7a3") if acak(benih * 7 + i * 3.3 + j * 5.1) < nyala else w.darkened(0.3))


## Mercusuar; p = tengah kaki, h = tinggi sampai puncak atap. nyala 0..1
static func mercusuar(c: CanvasItem, p: Vector2, h: float, nyala := 0.0, t := 0.0) -> void:
	var lb := h * 0.13
	var la := h * 0.085
	var badan := h * 0.8
	bayang(c, p, lb * 1.8)
	for i in 5:
		var a0 := lerpf(lb, la, i / 5.0)
		var a1 := lerpf(lb, la, (i + 1) / 5.0)
		var y0 := -badan * i / 5.0
		var y1 := -badan * (i + 1) / 5.0
		var w := Color("f4efe4") if i % 2 == 0 else Color("cf4f3e")
		poligrad(c, PackedVector2Array([p + Vector2(-a0, y0), p + Vector2(-a1, y1), p + Vector2(a1, y1), p + Vector2(a0, y0)]), PackedColorArray([w, w, w.darkened(0.25), w.darkened(0.25)]))
	var y := p.y - badan
	if nyala > 0.0:
		var o := Vector2(p.x, y - h * 0.06)
		for k in 2:
			var a := t * 0.5 + k * PI
			var d := Vector2(cos(a), sin(a) * 0.12) * 700.0
			var n := Vector2(0, 60.0 * absf(cos(a)) + 6.0)
			c.draw_primitive(PackedVector2Array([o, o + d - n, o + d + n]), PackedColorArray([Color(1, 0.95, 0.65, 0.55 * nyala), Color(1, 0.95, 0.65, 0), Color(1, 0.95, 0.65, 0)]), PackedVector2Array())
		bulat(c, o, la * 1.6, Color(1, 0.95, 0.7, 0.3 * nyala))
	kotak(c, Rect2(p.x - la * 1.5, y - 6, la * 3, 8), 2, Color("37474f"))
	kotak(c, Rect2(p.x - la * 0.8, y - h * 0.12 - 4, la * 1.6, h * 0.12), 3, Color("ffe9a8") if nyala > 0.0 else Color("8fa9b3"), Color("37474f"), 2)
	poli(c, PackedVector2Array([Vector2(p.x - la * 1.1, y - h * 0.12 - 3), Vector2(p.x, y - h * 0.2), Vector2(p.x + la * 1.1, y - h * 0.12 - 3)]), Color("b5402f"))


## Perahu nelayan, menghadap kanan (cermin = true ke kiri). p = garis air.
static func perahu(c: CanvasItem, p: Vector2, s := 1.0, putar := 0.0, w := Color("d9583f"), layar := false, cermin := false) -> void:
	c.draw_set_transform(p, putar, Vector2(-s if cermin else s, s))
	if layar:
		garis(c, Vector2(4, -10), Vector2(4, -104), Color("7a5636"), 4)
		poli(c, PackedVector2Array([Vector2(9, -100), Vector2(9, -24), Vector2(56, -24)]), Color("fff3dc"))
		poli(c, PackedVector2Array([Vector2(-1, -90), Vector2(-1, -24), Vector2(-34, -24)]), Color("f7c66b"))
	poli(c, PackedVector2Array([Vector2(-62, -16), Vector2(-48, 12), Vector2(44, 12), Vector2(74, -24), Vector2(50, -14), Vector2(-46, -12)]), w)
	poli(c, PackedVector2Array([Vector2(-62, -16), Vector2(-46, -12), Vector2(50, -14), Vector2(74, -24), Vector2(70, -17), Vector2(50, -7), Vector2(-46, -5), Vector2(-59, -9)]), Color("fff3dc"))
	garis(c, Vector2(-44, 4), Vector2(48, 3), w.darkened(0.25), 2)
	c.draw_set_transform(Vector2.ZERO)


static func _gab(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	var o := a.duplicate()
	o.append_array(b)
	return o


## Kepala + bahu tokoh. gaya: {kulit, baju, rambut, jilbab, caping, peci, topi, kacamata, kumis} (warna = kode heks).
static func wajah(c: CanvasItem, p: Vector2, r: float, g: Dictionary, t := 0.0, bahu := true) -> void:
	var kulit := Color(str(g.get("kulit", "c98f62")))
	var baju := Color(str(g.get("baju", "3f8f86")))
	var rambut := Color(str(g.get("rambut", "2b211d")))
	var jb: bool = g.has("jilbab")
	if bahu:
		poli(c, _gab(kurva(p + Vector2(-r * 1.6, r * 2.1), p + Vector2(-r * 1.4, r * 1.1), p + Vector2(-r * 0.3, r)), kurva(p + Vector2(r * 0.3, r), p + Vector2(r * 1.4, r * 1.1), p + Vector2(r * 1.6, r * 2.1))), baju)
	if jb:
		var w := Color(str(g.jilbab))
		poli(c, PackedVector2Array([p + Vector2(-r * 1.1, r * 0.4), p + Vector2(-r * 0.7, r * 1.45), p + Vector2(0, r * 1.8), p + Vector2(r * 0.7, r * 1.45), p + Vector2(r * 1.1, r * 0.4)]), w.darkened(0.08))
		elips(c, p + Vector2(0, -r * 0.02), r * 1.16, r * 1.22, w)
	else:
		kotak(c, Rect2(p + Vector2(-r * 0.3, r * 0.6), Vector2(r * 0.6, r * 0.65)), r * 0.25, kulit.darkened(0.12))
		elips(c, p + Vector2(0, -r * 0.16), r * 1.02, r * 1.05, rambut)
		bulat(c, p + Vector2(-r * 0.92, r * 0.12), r * 0.18, kulit.darkened(0.06))
		bulat(c, p + Vector2(r * 0.92, r * 0.12), r * 0.18, kulit.darkened(0.06))
	elips(c, p + Vector2(0, r * 0.1), r * 0.87, r * 0.93, kulit)
	if not jb:
		poli(c, PackedVector2Array([p + Vector2(-r * 0.92, r * 0.0), p + Vector2(-r * 0.78, -r * 0.66), p + Vector2(0, -r * 1.05), p + Vector2(r * 0.78, -r * 0.66), p + Vector2(r * 0.92, r * 0.0), p + Vector2(r * 0.6, -r * 0.4), p + Vector2(-r * 0.25, -r * 0.52), p + Vector2(-r * 0.6, -r * 0.36)]), rambut)
	var kedip := 0.12 if fposmod(t + p.x * 0.01, 3.7) < 0.12 else 1.0
	for x in [-0.34, 0.34]:
		elips(c, p + Vector2(x * r, r * 0.08), maxf(0.6, r * 0.095), maxf(0.4, r * 0.13 * kedip), Color("22191a"))
		if kedip > 0.5:
			bulat(c, p + Vector2(x * r + r * 0.03, r * 0.04), r * 0.03, Color.WHITE)
		jalur(c, kurva(p + Vector2((x - 0.16) * r, -r * 0.15), p + Vector2(x * r, -r * 0.25), p + Vector2((x + 0.16) * r, -r * 0.15), 6), Color("2b211d") if jb else rambut, r * 0.07)
	jalur(c, kurva(p + Vector2(-r * 0.06, r * 0.32), p + Vector2(0, r * 0.38), p + Vector2(r * 0.08, r * 0.32), 5), kulit.darkened(0.28), r * 0.05)
	if g.get("kumis", false):
		jalur(c, kurva(p + Vector2(-r * 0.28, r * 0.5), p + Vector2(0, r * 0.38), p + Vector2(r * 0.28, r * 0.5), 8), rambut, r * 0.11)
	jalur(c, kurva(p + Vector2(-r * 0.24, r * 0.58), p + Vector2(0, r * 0.78), p + Vector2(r * 0.24, r * 0.58), 8), Color("7a3329"), r * 0.07)
	if g.get("kacamata", false):
		for x in [-0.34, 0.34]:
			cincin(c, p + Vector2(x * r, r * 0.08), r * 0.25, Color("2d3a40"), r * 0.06)
		garis(c, p + Vector2(-r * 0.1, r * 0.06), p + Vector2(r * 0.1, r * 0.06), Color("2d3a40"), r * 0.06)
	if g.get("caping", false):
		poli(c, _gab(PackedVector2Array([p + Vector2(-r * 1.6, -r * 0.42), p + Vector2(0, -r * 1.55)]), kurva(p + Vector2(r * 1.6, -r * 0.42), p + Vector2(0, -r * 0.1), p + Vector2(-r * 1.5, -r * 0.4), 10)), Color("dcb873"))
		for i in 5:
			c.draw_line(p + Vector2(0, -r * 1.5), p + Vector2((i - 2) * r * 0.6, -r * 0.36), Color(0.45, 0.3, 0.1, 0.35), 1.5, true)
	elif g.get("peci", false):
		poli(c, PackedVector2Array([p + Vector2(-r * 0.98, -r * 0.42), p + Vector2(-r * 0.86, -r * 1.22), p + Vector2(r * 0.86, -r * 1.22), p + Vector2(r * 0.98, -r * 0.42)]), Color("1f2326"))
		garis(c, p + Vector2(-r * 0.84, -r * 1.18), p + Vector2(r * 0.84, -r * 1.18), Color("3c4449"), r * 0.08)
	elif g.has("topi"):
		var tp := Color(str(g.topi))
		poli(c, titik_elips(p + Vector2(0, -r * 0.42), r * 1.02, r * 0.78, PI, TAU, 16), tp)
		kotak(c, Rect2(p + Vector2(-r * 0.5, -r * 0.52), Vector2(r * 1.7, r * 0.2)), r * 0.1, tp.darkened(0.2))


## Tokoh utuh; p = telapak kaki, s = skala (tinggi ±125·s). pose: {jalan: fase, angkat: bool, dorong: bool, arah: 1|-1}
static func orang(c: CanvasItem, p: Vector2, s: float, g: Dictionary, t := 0.0, pose := {}) -> void:
	var ar: float = pose.get("arah", 1)
	var baju := Color(str(g.get("baju", "3f8f86")))
	var celana := Color(str(g.get("celana", "2f4350")))
	var kulit := Color(str(g.get("kulit", "c98f62")))
	bayang(c, p, 26 * s)
	var lg := sin(float(pose.jalan)) * 15.0 if pose.has("jalan") else 0.0
	var pinggul := p + Vector2(0, -50 + absf(lg) * 0.12) * s
	for k in [-1.0, 1.0]:
		var kaki := p + Vector2(k * 6.0 if lg == 0.0 else k * lg, minf(0.0, k * lg) * 0.25) * s
		garis(c, pinggul + Vector2(k * 5, 0) * s, kaki + Vector2(0, -4) * s, celana.darkened(0.12 if k < 0 else 0.0), 11 * s)
		kotak(c, Rect2(kaki + Vector2(-6 if ar > 0 else -10, -7) * s, Vector2(16, 7) * s), 3 * s, Color("3a2c26"))
	var condong := 9.0 * ar if pose.get("dorong", false) else 0.0
	var bh := pinggul + Vector2(condong, -36) * s
	poli(c, PackedVector2Array([pinggul + Vector2(-13, 5) * s, bh + Vector2(-16, 4) * s, bh + Vector2(-9, -5) * s, bh + Vector2(9, -5) * s, bh + Vector2(16, 4) * s, pinggul + Vector2(13, 5) * s]), baju)
	for k in [-1.0, 1.0]:
		var a := bh + Vector2(k * 13, 3) * s
		var tg := a + Vector2(k * 4 - k * lg * 0.7, 32) * s
		if pose.get("dorong", false):
			tg = a + Vector2(ar * 30 - k * 8, 10) * s
		elif pose.get("angkat", false):
			tg = a + Vector2(k * 10, -34 + sin(t * 5.0 + k) * 3.0) * s
		garis(c, a, a.lerp(tg, 0.55), baju.lightened(0.06), 10 * s, true)
		garis(c, a.lerp(tg, 0.5), tg, kulit, 7.5 * s, true)
	wajah(c, bh + Vector2(0, -21) * s, 14.5 * s, g, t, false)
