extends RefCounted
## Gerakan pemain: petak yang bisa diinjak, jarak jalan, pintu antarpeta, batas kecepatan.
## Terjemahan internal/game movement.go, pathing.go, world.go (NormalizePose).
##
## Server menghitung seluruh medan jarak (Dijkstra). Di HP itu terlalu lambat, jadi di sini jarak dicari dengan
## AStarGrid2D bawaan Godot (jalur 8 arah, diagonal akar 2, boleh memotong sudut: sama). KEPUTUSANNYA tetap persis
## sama: bila jaraknya terlalu dekat dengan batas (kurang dari RAGU petak) dihitung ulang dengan cara server.

const K = preload("res://games/the_last_dragon_2/scripts/lokal/konst.gd")
const D = preload("res://games/the_last_dragon_2/scripts/lokal/data.gd")
const Dasar = preload("res://games/the_last_dragon_2/scripts/lokal/dasar.gd")

const RAGU := 0.01
const AKAR2 := 1.41421356237309504880

static var _kisi := {}   ## peta -> AStarGrid2D
static var _injak := {}  ## peta -> PackedByteArray (1 = bisa diinjak)
static var _medan := {}  ## "peta|x|y" -> medan jarak dari petak tujuan pintu
static var hitung_teliti := 0  ## berapa kali cara server dipakai (untuk uji)


static func punya_petak(map_id: String) -> bool:
	return D.d.petak.has(map_id)


static func _isi_injak(map_id: String) -> PackedByteArray:
	if not _injak.has(map_id):
		var a := PackedByteArray()
		for row: String in D.d.petak[map_id]:
			for c: String in row:
				a.append(1 if c in D.d.bisa_diinjak else 0)
		_injak[map_id] = a
	return _injak[map_id]


static func walkable(map_id: String, x: int, y: int) -> bool:
	if not D.d.petak.has(map_id):
		return false
	var rows: Array = D.d.petak[map_id]
	return y >= 0 and y < rows.size() and x >= 0 and x < rows[y].length() and rows[y][x] in D.d.bisa_diinjak


## Petak yang bisa diinjak paling dekat dalam r petak; (-1, -1) bila tidak ada.
static func nearest_walkable(map_id: String, x: int, y: int, r: int) -> Vector2i:
	if walkable(map_id, x, y):
		return Vector2i(x, y)
	for k: int in range(1, r + 1):
		for dy: int in range(-k, k + 1):
			for dx: int in range(-k, k + 1):
				if maxi(absi(dx), absi(dy)) == k and walkable(map_id, x + dx, y + dy):
					return Vector2i(x + dx, y + dy)
	return Vector2i(-1, -1)


static func _astar(map_id: String) -> AStarGrid2D:
	if not _kisi.has(map_id):
		var rows: Array = D.d.petak[map_id]
		var w: int = rows[0].length()
		var g := AStarGrid2D.new()
		g.region = Rect2i(0, 0, w, rows.size())
		g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
		g.default_compute_heuristic = AStarGrid2D.HEURISTIC_EUCLIDEAN
		g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		g.update()
		var a := _isi_injak(map_id)
		for i: int in a.size():
			if a[i] == 0:
				g.set_point_solid(Vector2i(i % w, i / w))
		_kisi[map_id] = g
	return _kisi[map_id]


## Jarak jalan (petak) antara dua petak; INF bila tidak terjangkau.
static func _jarak(map_id: String, a: Vector2i, x: int, y: int) -> float:
	if a.x == x and a.y == y:
		return 0.0
	if not walkable(map_id, x, y):
		return INF
	var p := _astar(map_id).get_id_path(a, Vector2i(x, y))
	if p.is_empty():
		return INF
	var lurus := 0
	var miring := 0
	for i: int in range(1, p.size()):
		if p[i].x != p[i - 1].x and p[i].y != p[i - 1].y:
			miring += 1
		else:
			lurus += 1
	return lurus + miring * AKAR2


static func door_open(s: Dictionary, d: Dictionary) -> bool:
	if not Dasar.can_enter(s, d.To):
		return false
	var t: Variant = D.ujian.get(d.Map)
	if t != null and t.Next == d.To and trial(s, d.Map).wave < K.HutanWaves:
		return false
	for g: Dictionary in D.d.gerbang:
		if g.from == d.Map and g.to == d.To and s.story < g.step and not d.To in s.visited:
			return false
	return true


## Kemajuan ujian di peta itu (salinan). Pemain lama yang sudah sampai ke peta sesudahnya dianggap lulus.
static func trial(s: Dictionary, map_id: String) -> Dictionary:
	if map_id == K.MapHutanLebat:
		return s.hutan.duplicate()
	if s.trials.has(map_id):
		return s.trials[map_id].duplicate()
	var t: Variant = D.ujian.get(map_id)
	return {"wave": K.HutanWaves if t != null and t.Next in s.visited else 0, "kills": 0, "briefed": false}


## "" bila (to, tx, tz) terjangkau dari (from, fx, fz) dengan jarak <= batas; selain itu galat server.
static func _periksa(s: Dictionary, from: String, fx: float, fz: float, to: String, tx: float, tz: float, batas: float) -> String:
	if not punya_petak(from) or not punya_petak(to):
		return _putus(travel_cost(s, from, fx, fz, to, tx, tz), batas)
	var a := nearest_walkable(from, floori(fx), floori(fz), 3)
	if a.x < 0:
		return _putus(travel_cost(s, from, fx, fz, to, tx, tz), batas)
	var g := Vector2i(floori(tx), floori(tz))
	var best := INF
	if from == to:
		best = _jarak(from, a, g.x, g.y)
		if best < batas - RAGU:
			return ""  # jalan memutar lewat pintu hanya bisa lebih pendek
	var pintu: Array = D.d.pintu
	var n := pintu.size()
	var cost := PackedFloat64Array()
	cost.resize(n)
	cost.fill(INF)
	var buka := []
	var tiba := {}
	for i: int in n:
		buka.append(door_open(s, pintu[i]))
		if buka[i] and pintu[i].Map == from:
			cost[i] = _jarak(from, a, pintu[i].X, pintu[i].Y)
	var done := {}
	while true:
		var u := -1
		for i: int in n:
			if not done.has(i) and cost[i] < INF and (u < 0 or cost[i] < cost[u]):
				u = i
		if u < 0 or cost[u] >= best:
			break
		done[u] = true
		var du: Dictionary = pintu[u]
		if du.To == to:
			var kunci := Vector2i(du.Ax, du.Ay)
			if not tiba.has(kunci):
				tiba[kunci] = _jarak(to, kunci, g.x, g.y)
			best = minf(best, cost[u] + maxf(0.0, tiba[kunci] - K.arriveSlack))
			if best < batas - RAGU:
				return ""
		for j: String in du.Cost:
			var jj := int(j)
			if done.has(jj) or not buka[jj] or du.Cost[j] < 0:
				continue
			cost[jj] = minf(cost[jj], cost[u] + float(du.Cost[j]))
	if best < INF and absf(best - batas) <= RAGU:
		hitung_teliti += 1
		best = travel_cost(s, from, fx, fz, to, tx, tz)
	return _putus(best, batas)


static func _putus(cost: float, batas: float) -> String:
	if cost == INF:
		return K.ErrMapLocked
	return K.ErrMoveTooFar if cost > batas else ""


# --- cara server (teliti, lambat): dipakai di ambang batas dan oleh uji ---

const LANGKAH := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]


## Medan jarak float32 dari petak (sx, sy); kosong bila petak awal tidak bisa diinjak. Hasil akhirnya tidak
## bergantung urutan antrean, jadi sama dengan heap di Go.
static func dist_field(map_id: String, sx: int, sy: int) -> PackedFloat32Array:
	var d := PackedFloat32Array()
	if not walkable(map_id, sx, sy):
		return d
	var a := _isi_injak(map_id)
	var w: int = D.d.petak[map_id][0].length()
	var h: int = D.d.petak[map_id].size()
	d.resize(w * h)
	d.fill(INF)
	d[sy * w + sx] = 0.0
	var akar := PackedFloat32Array([1.0, AKAR2])
	var ember := {0: [sy * w + sx]}  # antrean per jarak bulat (setiap langkah >= 1, jadi ember tidak terisi mundur)
	var e := 0
	while not ember.is_empty():
		if not ember.has(e):
			e += 1
			continue
		for i: int in ember[e]:
			if int(d[i]) != e:
				continue
			var x := i % w
			var y := i / w
			for k: int in 8:
				var nx: int = x + LANGKAH[k].x
				var ny: int = y + LANGKAH[k].y
				if nx < 0 or ny < 0 or nx >= w or ny >= h or a[ny * w + nx] == 0:
					continue
				var j := ny * w + nx
				var lama := d[j]
				var baru := d[i] + akar[0 if k < 4 else 1]
				if baru < lama:
					d[j] = baru
					if d[j] < lama:
						var b := int(d[j])
						if ember.has(b):
							ember[b].append(j)
						else:
							ember[b] = [j]
		ember.erase(e)
		e += 1
	return d


static func _path_len(map_id: String, f: PackedFloat32Array, x: int, y: int) -> float:
	var rows: Array = D.d.petak[map_id]
	var w: int = rows[0].length()
	if f.is_empty() or y < 0 or y >= rows.size() or x < 0 or x >= w:
		return INF
	return f[y * w + x]


static func travel_cost(s: Dictionary, from: String, fx: float, fz: float, to: String, tx: float, tz: float) -> float:
	var start := PackedFloat32Array()
	var petak := punya_petak(from) and punya_petak(to)
	if petak:
		var a := nearest_walkable(from, floori(fx), floori(fz), 3)
		if a.x >= 0:
			start = dist_field(from, a.x, a.y)
	petak = petak and not start.is_empty()  # selain itu: garis lurus (straightCost)
	var gx := floori(tx)
	var gy := floori(tz)
	var best := INF
	if from == to:
		best = _path_len(from, start, gx, gy) if petak else Dasar.hypot(tx - fx, tz - fz)
	var pintu: Array = D.d.pintu
	var n := pintu.size()
	var cost := PackedFloat64Array()
	cost.resize(n)
	cost.fill(INF)
	var done := {}
	for i: int in n:
		var d: Dictionary = pintu[i]
		if d.Map == from and door_open(s, d):
			cost[i] = _path_len(from, start, d.X, d.Y) if petak else Dasar.hypot(d.X + 0.5 - fx, d.Y + 0.5 - fz)
	while true:
		var u := -1
		for i: int in n:
			if not done.has(i) and cost[i] < INF and (u < 0 or cost[i] < cost[u]):
				u = i
		if u < 0 or cost[u] >= best:
			break
		done[u] = true
		var du: Dictionary = pintu[u]
		var arrive := PackedFloat32Array()
		var ax: float = du.AtX + 0.5
		var az: float = du.AtY + 0.5
		if petak:
			var kunci := "%s|%d|%d" % [du.To, du.Ax, du.Ay]
			if not _medan.has(kunci):
				_medan[kunci] = dist_field(du.To, du.Ax, du.Ay)
			arrive = _medan[kunci]
		if du.To == to:
			var akhir := _path_len(to, arrive, gx, gy) if petak else Dasar.hypot(tx - ax, tz - az)
			best = minf(best, cost[u] + maxf(0.0, akhir - K.arriveSlack))
		for j: int in n:
			var dj: Dictionary = pintu[j]
			if done.has(j) or dj.Map != du.To or not door_open(s, dj):
				continue
			var c := cost[u] + (_path_len(du.To, arrive, dj.X, dj.Y) if petak else Dasar.hypot(dj.X + 0.5 - ax, dj.Y + 0.5 - az))
			if c < cost[j]:
				cost[j] = c
	return best


# --- posisi ---

## math.Remainder(yaw, 2*PI): -PI..PI.
static func _yaw(x: float) -> float:
	var tanda := x < 0.0 or (x == 0.0 and 1.0 / x < 0.0)
	x = fmod(absf(x), TAU + TAU)
	if x > PI:
		x -= TAU
		if x >= PI:
			x -= TAU
	return -x if tanda else x


## Pose aman {map, x, y, fx, fz, yaw}; kosong bila peta/petak tidak sah.
static func normalize_pose(p: Dictionary) -> Dictionary:
	if not Dasar.valid_position(p.map, p.x, p.y) or not is_finite(p.fx) or not is_finite(p.fz) or not is_finite(p.yaw):
		return {}
	var out := p.duplicate()
	if not (p.fx >= p.x and p.fx < p.x + 1 and p.fz >= p.y and p.fz < p.y + 1):
		out.fx = p.x + 0.5
		out.fz = p.y + 0.5
	out.yaw = _yaw(p.yaw)
	return out


## State.MoveTo: menerima posisi baru bila bisa dicapai sejak gerakan terakhir. "" = diterima.
static func move_to(s: Dictionary, p: Dictionary, now_ms: int) -> String:
	if not Dasar.can_enter(s, p.map):
		return K.ErrHouseLocked
	if punya_petak(p.map) and not walkable(p.map, p.x, p.y):
		return K.ErrMoveBlocked
	var from: String = s.map
	var fx: float = s.fx
	var fz: float = s.fz
	if not Dasar.valid_position(from, s.x, s.y) or not is_finite(fx) or not is_finite(fz):
		from = K.SpawnMap
		fx = K.SpawnX + 0.5
		fz = K.SpawnY + 0.5
	var elapsed := 0.0
	if s.pose_ms > 0 and now_ms > s.pose_ms:
		elapsed = float(now_ms - s.pose_ms) / 1000
	var err := _periksa(s, from, fx, fz, p.map, p.fx, p.fz, K.MaxMoveSpeed * elapsed + K.MoveGrace)
	if err != "":
		return err
	s.map = p.map
	s.x = p.x
	s.y = p.y
	s.fx = p.fx
	s.fz = p.fz
	s.yaw = p.yaw
	s.pose_ms = now_ms
	Dasar.visit(s, p.map)
	return ""
