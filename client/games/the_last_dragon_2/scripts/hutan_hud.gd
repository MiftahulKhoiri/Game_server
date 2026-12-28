extends Control
## Papan misi wilayah ujian (Hutan Lebat, Gua Goblin, Gunung Batu): musuh yang sudah dikalahkan pada tahap ini
## (X/25, X/75, X/100 dengan bar), kemajuan bos (0-3), dan tiga panah penunjuk arah (singgasana bos, gerbang
## ke peta berikutnya, jalan pulang) lengkap dengan jaraknya. Panah berputar mengikuti arah kamera.

const Maps = preload("res://games/the_last_dragon_2/scripts/maps.gd")

const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")
const PANEL_SIZE := Vector2(350, 122)   # 3.0.0: lebih kecil; diketuk = ciut (hanya judul dan bar)
const KECIL := Vector2(270, 42)

static var ciut := false

var kills := 0
var wave := 0
var player := Vector2.ZERO
var cam_yaw := 0.0
var started := true      # sudah bicara dengan Kapten Rimba; bila belum, papan menyuruh menemuinya
var map_id := "hutan_lebat"


func _init() -> void:
	size = KECIL if ciut else PANEL_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Sudut panah (radian, searah jarum jam dari atas layar) ke `target`, dilihat dari kamera berarah `yaw`.
static func arrow_angle(from: Vector2, target: Vector2, yaw: float) -> float:
	var d := target - from
	var fwd := Vector2(-sin(yaw), -cos(yaw))
	var right := Vector2(cos(yaw), -sin(yaw))
	return atan2(d.dot(right), d.dot(fwd))


func update_view(k: int, w: int, p: Vector2, yaw: float, briefed := true, map := "hutan_lebat") -> void:
	started = briefed
	map_id = map
	kills = k
	wave = w
	player = p
	cam_yaw = yaw
	size = KECIL if ciut else PANEL_SIZE
	queue_redraw()


func _draw() -> void:
	var fj := Tema.huruf_judul()
	var f := Tema.huruf_tebal()
	draw_style_box(Tema.kotak("panel_kecil"), Rect2(Vector2.ZERO, size))
	var t: Dictionary = Maps.TRIALS.get(map_id, Maps.TRIALS["hutan_lebat"])
	var need: int = Maps.stage_need(map_id, wave)
	var next_name := str(Maps.NAMES.get(str(t.next), ""))
	var title: String
	if not started:
		title = "Temui Kapten Rimba"
	elif wave >= 3:
		title = "Ketiga bos kalah!"
	elif kills >= need:
		title = Maps.boss_label(map_id, wave + 1) + " menunggu!"
	else:
		title = "%s %d / %d" % [t.foe, kills, need]
	draw_texture_rect(Tema.ikon("tengkorak" if started and wave < 3 else "tujuan"), Rect2(9, 5, 22, 22), false)
	var fs := 19
	while fs > 12 and Tema.lebar(fj, title, fs) > size.x - 64.0:
		fs -= 1
	Tema.tulis(self, fj, Vector2(37, 22), title, fs, Tema.EMAS_TERANG, 4)
	# tanda buka/tutup
	var c := Vector2(size.x - 17.0, 16.0)
	var a := 4.0 if ciut else -4.0
	draw_polyline(PackedVector2Array([c + Vector2(-6, -a * 0.5), c + Vector2(0, a * 0.5), c + Vector2(6, -a * 0.5)]), Tema.EMAS, 2.0, true)
	# bar kemajuan tahap ini
	var ratio := 1.0 if (wave >= 3 or kills >= need) else clampf(float(kills) / float(need), 0.0, 1.0)
	var r := Rect2(12, 29, size.x - 24, 5)
	draw_rect(r.grow(1.0), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(r.position, Vector2(r.size.x * ratio, r.size.y)), Color("a9893f") if ratio < 1.0 else Color("e0912c"))
	if ciut:
		return
	var sub := "Dia menjaga kem di Perbatasan" if not started else ("Jalan ke %s terbuka" % next_name) if wave >= 3 else "Tahap %d dari 3  ·  bos kalah %d" % [wave + 1, wave]
	Tema.tulis(self, f, Vector2(13, 56), sub, 18, Tema.GADING, 3)
	# tiga penunjuk arah
	var items: Array = []
	var bp: Vector2i = t.boss
	if wave < 3 and started:
		items.append(["Singgasana", Vector2(float(bp.x) + 0.5, float(bp.y) + 0.5), Color("e2805a")])
	if started:
		items.append([next_name if next_name.length() <= 11 else "Gerbang", t.gate_point, Color("f0cf86") if wave >= 3 else Color("a39a8a")])
	items.append([str(t.home_name), t.home, Color("a9c98a")])
	var col_w := (size.x - 16.0) / float(items.size())
	for i in items.size():
		var cx := 8.0 + col_w * (float(i) + 0.5)
		var tgt: Vector2 = items[i][1]
		var col: Color = items[i][2]
		_arrow(Vector2(cx - 16.0, 78), arrow_angle(player, tgt, cam_yaw), col)
		Tema.tulis(self, f, Vector2(cx + 2.0, 85), str(int(round(player.distance_to(tgt)))), 20, Tema.GADING, 3)
		var nama := str(items[i][0])
		Tema.tulis(self, f, Vector2(cx - Tema.lebar(f, nama, 17) * 0.5, 109), nama, 17, col, 3)


func _arrow(c: Vector2, ang: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for p: Vector2 in [Vector2(0, -12), Vector2(9, 9), Vector2(0, 4), Vector2(-9, 9)]:
		pts.append(c + p.rotated(ang))
	var outline := pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, Color(0, 0, 0, 0.8), 4.0, true)
	draw_colored_polygon(pts, col)
