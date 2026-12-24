extends Control
## Motif kawung tipis di atas bidang gelap: pengikat rupa semua layar penuh.

var warna := Color(1, 1, 1, 0.05)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var u := 46.0
	for y in range(-1, int(size.y / u) + 2):
		for x in range(-1, int(size.x / u) + 2):
			var c := Vector2(x, y) * u
			for k in 4:
				var a := PI / 4 + k * PI / 2
				var o := PackedVector2Array()
				for i in 14:
					var t := TAU * i / 14.0
					o.append(c + (Vector2(u * 0.35, 0) + Vector2(cos(t) * u * 0.27, sin(t) * u * 0.13)).rotated(a))
				draw_colored_polygon(o, warna)
