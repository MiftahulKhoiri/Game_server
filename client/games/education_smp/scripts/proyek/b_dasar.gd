extends "res://games/education_smp/scripts/proyek/dasar.gd"
## Tambahan untuk proyek PROYEK-B: beberapa babak dalam satu proyek, teks berbungkus, balon bicara.

const H := preload("res://games/education_smp/scripts/proyek/b_hitung.gd")

var babak := 0
var babak_total := 1
var mutu: Array = []  # kualitas tiap babak yang sudah selesai


## Kembali ke fase atur tanpa layar akibat. hitung=false: jalan barusan tidak dianggap percobaan.
func kembali_atur(hitung := false) -> void:
	if fase != "jalan":
		return
	fase = "atur"
	if not hitung:
		coba -= 1
	_cepat_b.visible = false
	tombol_jalan.visible = true
	tombol_petunjuk.visible = true
	_kunci_panel(false)
	_status_baru()


## Babak selesai: catat mutu lalu lanjut ke babak berikutnya, atau selesaikan proyek.
func babak_selesai(kualitas: int, teks: String, data := []) -> void:
	if babak >= babak_total - 1:
		var m := kualitas
		for q in mutu:
			m = mini(m, q)
		berhasil(m, teks, data)
		return
	mutu.append(kualitas)
	babak += 1
	sfx("benar")
	percik(Vector2(L * 0.5, 160), "konfeti", 24)
	kembali_atur()
	petunjuk_ke = mini(petunjuk_ke, 2)
	_ganti_babak()
	segarkan_latar()
	_tugas_l.text = tugas
	pesan(teks, DAUN)


func _ganti_babak() -> void: pass


func isi_ulang_panel() -> void:
	kosongkan_panel()
	_buat_panel(panel)


func buang_kartu(daftar: Array) -> void:
	for k in daftar:
		if is_instance_valid(k):
			k.queue_free()
			pentas.remove_child(k)
	daftar.clear()


## Teks berbungkus; pos = kiri atas. Mengembalikan tinggi.
static func paragraf(c: CanvasItem, pos: Vector2, lebar: float, s: String, uk := 20, w := TEKS, rata := HORIZONTAL_ALIGNMENT_LEFT) -> float:
	var f := G.font()
	var tg := f.get_multiline_string_size(s, rata, lebar, uk).y
	c.draw_multiline_string(f, pos + Vector2(0, f.get_ascent(uk)), s, rata, lebar, uk, -1, w)
	return tg


static func tinggi_paragraf(lebar: float, s: String, uk := 20) -> float:
	return G.font().get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, lebar, uk).y


## Balon bicara; pos = kiri atas, ekor = titik yang ditunjuk. Mengembalikan kotaknya.
static func balon(c: CanvasItem, pos: Vector2, lebar: float, s: String, ekor: Vector2, uk := 21) -> Rect2:
	var isi := minf(lebar - 28, G.lebar_teks(s, uk) + 4) if not "\n" in s else lebar - 28
	var r := Rect2(pos, Vector2(isi + 28, tinggi_paragraf(isi, s, uk) + 20))
	var a := Vector2(clampf(ekor.x, r.position.x + 24, r.end.x - 24), r.end.y - 2 if ekor.y > r.end.y else r.position.y + 2)
	G.kotak(c, r, 14, Color("fffdf5"), Color(0, 0, 0, 0), 0, 6)
	G.poli(c, PackedVector2Array([a + Vector2(-11, 0), a + Vector2(11, 0), ekor]), Color("fffdf5"))
	paragraf(c, r.position + Vector2(14, 10), isi, s, uk, LATAR)
	return r


func uji_sampai_akibat(benar: bool) -> void:
	super(benar)
	var n := 0
	while benar and fase == "atur" and n < 12:
		uji_cepat = true
		_isi_benar()
		tekan_jalankan()
		uji_cepat = false
		n += 1
