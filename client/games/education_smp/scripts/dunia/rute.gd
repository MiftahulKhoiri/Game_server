extends RefCounted
## Rute pejalan kaki: jaringan jalan (AStar3D, titik tiap ±6 m) + potong langsung di ujung. Dipakai jejak kaki, minimap, dan uji.

var a := AStar3D.new()
var _setengah: Dictionary = {}       # id titik -> setengah lebar jalan


func siapkan(jalan: Array) -> void:
	var n := 0
	var mulai: Array = []
	for j in jalan:
		var m := maxi(2, int(j.panjang / 6.0))
		var awal := n
		for i in m + (0 if j.tutup else 1):
			a.add_point(n, j.di(j.panjang * i / m))
			_setengah[n] = j.lebar * 0.5
			if n > awal:
				a.connect_points(n - 1, n)
			n += 1
		if j.tutup:
			a.connect_points(n - 1, awal)
		mulai.append([awal, n])
	for x in mulai.size():          # sambungkan jalan yang bertemu
		for y in range(x + 1, mulai.size()):
			for i in range(mulai[x][0], mulai[x][1]):
				var p := a.get_point_position(i)
				for k in range(mulai[y][0], mulai[y][1]):
					if p.distance_squared_to(a.get_point_position(k)) < 49.0:
						a.connect_points(i, k)


## Titik-titik dari `dari` ke `ke`. Lewat jalan hanya bila lebih masuk akal daripada berjalan lurus.
func cari(dari: Vector3, ke: Vector3) -> PackedVector3Array:
	var o := PackedVector3Array([dari])
	var lurus := dari.distance_to(ke)
	var i := _pangkal(dari)
	var k := _pangkal(ke)
	if lurus > 34.0 and i >= 0 and k >= 0 and dari.distance_to(a.get_point_position(i)) + ke.distance_to(a.get_point_position(k)) < lurus * 1.1:
		var id := a.get_id_path(i, k)
		# lompati pangkal/ujung yang membuat berbalik arah
		while id.size() > 2 and dari.distance_to(a.get_point_position(id[1])) < a.get_point_position(id[0]).distance_to(a.get_point_position(id[1])) + 2.0:
			id.remove_at(0)
		while id.size() > 2 and ke.distance_to(a.get_point_position(id[-2])) < a.get_point_position(id[-1]).distance_to(a.get_point_position(id[-2])) + 2.0:
			id.remove_at(id.size() - 1)
		for q in id.size():         # berjalan di tepi kiri, bukan di tengah jalan
			var p := a.get_point_position(id[q])
			var t := a.get_point_position(id[mini(q + 1, id.size() - 1)]) - a.get_point_position(id[maxi(q - 1, 0)])
			t.y = 0.0
			t = t.normalized()
			o.append(p + Vector3(t.z, 0, -t.x) * maxf(0.0, float(_setengah[id[q]]) - 0.7))
	o.append(ke)
	return o


## Titik jalan terdekat; beda tinggi berat supaya jembatan di atas kepala tidak terpilih.
func _pangkal(p: Vector3) -> int:
	var best := INF
	var id := -1
	for i in a.get_point_ids():
		var q := a.get_point_position(i)
		var d := Vector2(q.x - p.x, q.z - p.z).length() + absf(q.y - p.y) * 5.0
		if d < best:
			best = d
			id = i
	return id


## Apakah p di atas badan jalan?
func di_jalan(p: Vector3) -> bool:
	var q := a.get_closest_position_in_segment(p)
	return absf(q.y - p.y) < 2.0 and Vector2(q.x - p.x, q.z - p.z).length() < float(_setengah.get(a.get_closest_point(p), 3.7)) + 0.5


static func panjang(p: PackedVector3Array) -> float:
	var s := 0.0
	for i in p.size() - 1:
		s += p[i].distance_to(p[i + 1])
	return s
