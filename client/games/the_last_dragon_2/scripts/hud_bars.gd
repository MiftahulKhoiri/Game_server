extends Control
## Tampilan pemain di pojok kiri atas (3.0.0, logam tempa dan emas):
##   (cakram level, tepinya = poin menuju level berikutnya)  nama pemain
##                                                          [=====nyawa=====]  warna menurut persentase, seperti baterai
##                                                          [====energi====]
##                                                          [---stamina---]
##                                                          koin emas dan berlian
## Nyawa turun/naik dengan gerak halus, bar terang menyusul di belakang saat nyawa berkurang; di bawah 30% berdenyut.

const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")
const BAR_X := 90.0
const BAR_W := 186.0   # bar berakhir di x=276 supaya tidak menyentuh jam di sebelah kanan
const NAME_H := 24.0   # tinggi baris nama pemain di paling atas
const XP_Y := 28.0     # cakram level (poin digambar sebagai busur di tepinya)
const XP_H := 18.0
const HP_Y := 29.0
const HP_H := 22.0
const EN_Y := 54.0     # bar energi di bawah bar nyawa
const EN_H := 16.0
const DIA_Y := 95.0    # titik tengah baris berlian (di kanan koin emas)
const COIN_Y := 95.0   # titik tengah baris koin emas
const DIA_X := 190.0
const PUSAT := Vector2(43, 48)
const EN_COLOR := Color("e2a52a")
const LOW := 0.3
# Warna bar nyawa menurut persentase (seperti ikon baterai): [persen, warna], dari kosong ke penuh.
const HP_STOPS := [
	[0.0, Color("e02020")],
	[0.25, Color("ff7a1a")],
	[0.5, Color("ffd91f")],
	[0.75, Color("a8e81c")],
	[1.0, Color("45ec1c")],
]

var level := 1
var xp := 0
var xp_need := 20
var hp := 30
var max_hp := 30
var player_name := ""
var gold := 0
var diamonds := 0
var energy := 100
var max_energy := 100
var stamina := 1.0      # 0..1 (roadmap no. 135): bar hijau tipis di bawah energi
var tired := false

var _hp_show := 1.0    # persentase nyawa yang digambar (menyusul target dengan halus)
var _hp_chip := 1.0    # bar putih yang menyusul lebih lambat saat nyawa berkurang
var _xp_show := 0.0
var _en_show := 1.0
var _en_init := false
var _init_done := false
var _t := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(BAR_X + BAR_W + 8.0, COIN_Y + 22.0)
	size = custom_minimum_size


## Memperbarui nilai. Panggilan pertama langsung memakai nilainya tanpa animasi.
func set_values(new_level: int, new_xp: int, new_xp_need: int, new_hp: int, new_max_hp: int) -> void:
	level = new_level
	xp = new_xp
	xp_need = maxi(1, new_xp_need)
	hp = new_hp
	max_hp = maxi(1, new_max_hp)
	if not _init_done:
		_init_done = true
		_hp_show = hp_fraction()
		_hp_chip = _hp_show
		_xp_show = xp_fraction()
	set_process(true)
	queue_redraw()


## Energi (kekuatan jurus), digambar sebagai bar di bawah bar nyawa.
func set_energy(new_energy: int, new_max: int) -> void:
	max_energy = maxi(1, new_max)
	energy = clampi(new_energy, 0, max_energy)
	if not _en_init:
		_en_init = true
		_en_show = energy_fraction()
	set_process(true)
	queue_redraw()


func set_stamina(v: float, is_tired: bool) -> void:
	if absf(v - stamina) > 0.002 or is_tired != tired:
		stamina = v
		tired = is_tired
		set_process(true)
		queue_redraw()


func energy_fraction() -> float:
	return clampf(float(energy) / float(max_energy), 0.0, 1.0)


## Nama pemain (di atas level), jumlah emas (di samping koin) dan jumlah berlian (di atas koin).
func set_identity(new_name: String, new_gold: int, new_diamonds := 0) -> void:
	player_name = new_name
	gold = new_gold
	diamonds = new_diamonds
	queue_redraw()


## Warna bar nyawa untuk persentase 0..1: hijau stabilo (penuh) -> kuning -> oranye -> merah.
static func hp_color(fraction: float) -> Color:
	var f := clampf(fraction, 0.0, 1.0)
	for i in range(1, HP_STOPS.size()):
		var hi: Array = HP_STOPS[i]
		if f <= float(hi[0]):
			var lo: Array = HP_STOPS[i - 1]
			var t := (f - float(lo[0])) / (float(hi[0]) - float(lo[0]))
			return (lo[1] as Color).lerp(hi[1] as Color, t)
	return HP_STOPS[HP_STOPS.size() - 1][1]


func hp_fraction() -> float:
	return clampf(float(hp) / float(max_hp), 0.0, 1.0)


func xp_fraction() -> float:
	return clampf(float(xp) / float(xp_need), 0.0, 1.0)


func _process(delta: float) -> void:
	_t += delta
	var want := hp_fraction()
	_hp_show = move_toward(_hp_show, want, delta * 0.9)
	if _hp_chip > _hp_show:
		_hp_chip = move_toward(_hp_chip, _hp_show, delta * 0.35)
	else:
		_hp_chip = _hp_show
	_xp_show = move_toward(_xp_show, xp_fraction(), delta * 0.8)
	_en_show = move_toward(_en_show, energy_fraction(), delta * 1.2)
	queue_redraw()
	var settled := is_equal_approx(_en_show, energy_fraction()) and is_equal_approx(_hp_show, want) and is_equal_approx(_hp_chip, _hp_show) and is_equal_approx(_xp_show, xp_fraction())
	if settled and want >= LOW:
		set_process(false)  # tidak ada yang bergerak: hemat tenaga


func _bar(r: Rect2, v: float, warna: Color, ekor := 0.0) -> void:
	draw_style_box(Tema.kotak("bar_bingkai"), r)
	var d := r.grow(-3.0)
	if ekor > v + 0.003:
		draw_rect(Rect2(d.position + Vector2(2, 1), Vector2((d.size.x - 4.0) * ekor, d.size.y - 2.0)), Color(1.0, 0.86, 0.7, 0.55))
	if v > 0.003:
		var w := maxf(8.0, d.size.x * v)
		draw_texture_rect_region(Tema.gambar("bar_isi"), Rect2(d.position, Vector2(w, d.size.y)), Rect2(8, 0, 48, 32), warna)
		draw_line(d.position + Vector2(w, 1), d.position + Vector2(w, d.size.y - 1.0), Color(1, 1, 1, 0.45), 1.5)


func _tengah(teks: String, pusat: Vector2, ukuran: int, warna := Color.WHITE) -> void:
	var f := Tema.huruf_tebal()
	Tema.tulis(self, f, Vector2(pusat.x - Tema.lebar(f, teks, ukuran) * 0.5, pusat.y + ukuran * 0.33), teks, ukuran, warna, 4)


func _draw() -> void:
	# --- nama pemain ---
	var fj := Tema.huruf_judul()
	var nm := player_name
	while nm.length() > 1 and Tema.lebar(fj, nm, 19) > BAR_W:
		nm = nm.substr(0, nm.length() - 1)
	Tema.tulis(self, fj, Vector2(BAR_X + 2.0, NAME_H - 5.0), nm, 19, Tema.EMAS_TERANG, 5)
	# --- cakram level; busur biru = poin menuju level berikutnya ---
	draw_texture_rect(Tema.gambar("bulat"), Rect2(PUSAT - Vector2.ONE * 44.0, Vector2.ONE * 88.0), false)
	draw_arc(PUSAT, 31.0, 0.0, TAU, 48, Color(0, 0, 0, 0.55), 5.0, true)
	if _xp_show > 0.003:
		draw_arc(PUSAT, 31.0, -PI / 2.0, -PI / 2.0 + TAU * minf(_xp_show, 1.0), 48, Color("5fb2ee"), 4.0, true)
	var lv := str(level)
	var fs := 30 if level < 10 else (27 if level < 100 else 21)
	Tema.tulis(self, fj, PUSAT + Vector2(-Tema.lebar(fj, lv, fs) * 0.5, fs * 0.36 - 4.0), lv, fs, Tema.EMAS_TERANG, 5)
	_tengah("LEVEL", PUSAT + Vector2(0, 17), 11, Tema.EMAS)
	# --- nyawa ---
	var hr := Rect2(BAR_X, HP_Y, BAR_W, HP_H)
	var isi := hp_color(_hp_show).darkened(0.10)
	if hp_fraction() < LOW:
		var p := 0.5 + 0.5 * sin(_t * 9.0)
		isi = isi.lerp(Color("ff8a70"), 0.45 * p)
		draw_rect(hr.grow(3.0), Color(0.9, 0.12, 0.08, 0.35 * p), false, 3.0)
	_bar(hr, _hp_show, isi, _hp_chip)
	_tengah("%d / %d" % [hp, max_hp], hr.get_center(), 16)
	# --- energi dan stamina ---
	var er := Rect2(BAR_X, EN_Y, BAR_W, EN_H)
	_bar(er, _en_show, EN_COLOR if _en_show >= 0.2 else EN_COLOR.darkened(0.35))
	_tengah("%d / %d" % [energy, max_energy], er.get_center(), 13)
	var sr := Rect2(BAR_X + 4.0, EN_Y + EN_H + 3.0, BAR_W - 8.0, 4.0)
	draw_rect(sr.grow(1.0), Color(0, 0, 0, 0.55))
	if stamina > 0.003:
		draw_rect(Rect2(sr.position, Vector2(sr.size.x * stamina, sr.size.y)), Color("d2503f") if tired else Color("8fbf6a"))
	# --- koin emas dan berlian ---
	var ft := Tema.huruf_tebal()
	draw_texture_rect(Tema.ikon("koin"), Rect2(BAR_X, COIN_Y - 12.0, 24, 24), false)
	Tema.tulis(self, ft, Vector2(BAR_X + 29.0, COIN_Y + 7.0), str(gold), 20, Tema.EMAS_TERANG, 5)
	var dx := maxf(DIA_X, BAR_X + 29.0 + Tema.lebar(ft, str(gold), 20) + 12.0)
	draw_texture_rect(Tema.ikon("berlian"), Rect2(dx, DIA_Y - 12.0, 24, 24), false)
	Tema.tulis(self, ft, Vector2(dx + 29.0, DIA_Y + 7.0), str(diamonds), 20, Color("bfe6fa"), 5)
