extends SceneTree
## Pembuat tokoh remaja & guru Petualangan Hidup SMP (alat pengembang; hasilnya masuk git di assets/tokoh/).
## Badan dari model warga (MakeHuman CC0, lihat juragan_cargo/ASSETS.md); rok panjang, kerah, dan tas dibuat di sini;
## warna seragam dilukis smp_peta.tokoh.py menurut letak 3D yang diekspor skrip ini.
## Pakai: godot --headless --path client -s <repo>/tools/gamepack/smp_peta.tokoh.gd   lalu   python3 tools/gamepack/smp_peta.tokoh.py

const SUMBER := "res://games/education_smp/assets/dunia/model/orang_%s.res"
const HASIL := "res://games/education_smp/assets/tokoh/%s.res"
const PUTIH := Color(0.76, 0.77, 0.79)
const NAVY := Color(0.050, 0.078, 0.225)
const TOKOH := {
	"putra": {"dari": "anak_b", "kerah": PUTIH, "tas": Color(0.36, 0.045, 0.03)},
	"raka": {"dari": "anak_a", "kerah": PUTIH, "tas": Color(0.05, 0.22, 0.11)},
	"bima": {"dari": "pemuda", "kerah": PUTIH, "tas": Color(0.03, 0.03, 0.04)},
	"putri": {"dari": "anak_c", "kerah": PUTIH, "rok": NAVY, "tas": Color(0.34, 0.07, 0.17)},
	"naya": {"dari": "ibu_b", "buang": true, "kerah": PUTIH, "rok": NAVY, "tas": Color(0.72, 0.36, 0.04)},
	"putri_kerudung": {"dari": "ibu", "rok": NAVY, "kerudung": PUTIH, "tas": Color(0.10, 0.20, 0.42)},
	"guru_putri": {"dari": "ibu", "rok": Color(0.34, 0.24, 0.13), "kerudung": Color(0.62, 0.47, 0.30)},
	"guru_putra": {"dari": "bapak"},
	# warga berkerudung: hanya kerudungnya dirapikan (tekstur tetap dari assets/dunia/orang)
	"ibu": {"dari": "ibu", "warga": true}, "nenek": {"dari": "nenek", "warga": true}, "bu_sayur": {"dari": "bu_sayur", "warga": true},
	"bu_pasar": {"dari": "bu_pasar", "warga": true, "kerudung": Color(0.30, 0.055, 0.075)},
}
const N := 40

var v: PackedVector3Array
var n: PackedVector3Array
var c: PackedColorArray
var u: PackedVector2Array
var b: PackedInt32Array
var w: PackedFloat32Array
var ix: PackedInt32Array
var tb := {}                     # nama tulang -> [indeks, letak]
var tm: TriangleMesh             # badan + baju
var kain: TriangleMesh          # batang badan saja (tanpa kepala, rambut, lengan, tangan)
var bungkus: TriangleMesh       # batang badan + kerudung (tali tas di atasnya)
var n_asli := 0


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/smp_tokoh")
	for nama: String in TOKOH:
		_buat(nama, TOKOH[nama])
	quit()


func _buat(nama: String, d: Dictionary) -> void:
	var a: Node3D = (load(SUMBER % d.dari) as PackedScene).instantiate()
	var sk: Skeleton3D = a.find_children("*", "Skeleton3D", true, false)[0]
	var mi: MeshInstance3D = a.find_children("*", "MeshInstance3D", true, false)[0]
	tb.clear()
	for i in sk.get_bone_count():
		tb[sk.get_bone_name(i)] = [i, sk.get_bone_global_rest(i).origin]
	var r := mi.mesh.surface_get_arrays(0)
	v = r[Mesh.ARRAY_VERTEX]
	n = r[Mesh.ARRAY_NORMAL]
	c = r[Mesh.ARRAY_COLOR]
	u = r[Mesh.ARRAY_TEX_UV]
	b = r[Mesh.ARRAY_BONES]
	w = r[Mesh.ARRAY_WEIGHTS]
	ix = PackedInt32Array()
	var badan := PackedVector3Array()
	var btg := PackedVector3Array()
	var luar_k := PackedVector3Array()
	var bahu: float = tb.upperarm_l[1].x
	var ekspor := []
	var dk := {}                     # titik kerudung
	var w_ker := Color.WHITE
	if d.has("kerudung") or d.has("warga"):
		var yt := -1.0
		for i in v.size():
			if u[i].x > 1984.0 / 2048.0 and u[i].y > 0.9375 and v[i].y > yt:
				yt = v[i].y
				w_ker = c[i]
	var ai: PackedInt32Array = r[Mesh.ARRAY_INDEX]
	for i in range(0, ai.size(), 3):
		var q := u[ai[i]]
		var polos := q.x > 1984.0 / 2048.0 and q.y > 960.0 / 1024.0
		if polos:
			var rok: bool = v[ai[i]].y < tb.neck_01[1].y - 0.20
			for k in 3:
				rok = rok or v[ai[i + k]].y < tb.neck_01[1].y - 0.32
			var ker: bool = c[ai[i]].is_equal_approx(w_ker) and v[ai[i]].y > tb.pelvis[1].y + 0.05 or dk.has(ai[i])
			if not d.has("warga") and (d.get("buang", false) or rok):
				continue          # celemek dan rok lama dibuang
			for k in 3:
				if ker:
					dk[ai[i + k]] = true
				if d.has("warga"):
					continue
				if v[ai[i]].y < tb.neck_01[1].y + 0.02:
					luar_k.append(v[ai[i + k]])
		else:
			for k in 3:
				badan.append(v[ai[i + k]])
			var pt := (v[ai[i]] + v[ai[i + 1]] + v[ai[i + 2]]) / 3.0
			if (q.x > 0.5 and q.y < 0.625 and q.x < 0.8125 and absf(pt.x) < bahu * 1.25) or (q.x <= 0.5 and pt.y < tb.pelvis[1].y and absf(pt.x) < bahu * 1.3):
				for k in 3:
					btg.append(v[ai[i + k]])
			if q.x > 0.5 and q.x < 1664.0 / 2048.0 and q.y < 640.0 / 1024.0:      # baju: ekspor untuk dilukis
				for k in 3:
					var e := v[ai[i + k]]
					ekspor.append([u[ai[i + k]].x, u[ai[i + k]].y, e.x, e.y, e.z, n[ai[i + k]].z])
		var tg := (v[ai[i]].y + v[ai[i + 1]].y + v[ai[i + 2]].y) / 3.0      # kaki di balik rok panjang tidak perlu digambar
		if d.has("rok") and not polos and tg < tb.pelvis[1].y + 0.02 and tg > tb.foot_l[1].y + 0.16 and absf(v[ai[i]].x) < bahu * 1.4:
			continue
		for k in 3:
			ix.append(ai[i + k])
	tm = TriangleMesh.new()
	tm.create_from_faces(badan)
	if not dk.is_empty():
		for i: int in dk:
			c[i] = d.get("kerudung", w_ker)
		_kerudung(dk, c[dk.keys()[0]])
		luar_k.clear()
		for i in range(0, ix.size(), 3):
			if dk.has(ix[i]) and v[ix[i]].y < tb.neck_01[1].y + 0.02:
				for k in 3:
					luar_k.append(v[ix[i + k]])
	for i in v.size():       # kulit di balik kain dikempiskan sedikit supaya tidak menembus baju
		if u[i].x > 0.5 or v[i].y > tb.neck_01[1].y - 0.03 or v[i].y < tb.pelvis[1].y - 0.05 or absf(v[i].x) > bahu * 2.1:
			continue
		for k in range(0, ekspor.size(), 2):
			var e: Array = ekspor[k]
			if absf(e[2] - v[i].x) < 0.022 and absf(e[3] - v[i].y) < 0.022 and absf(e[4] - v[i].z) < 0.022:
				v[i] -= n[i] * 0.010
				break
	if not d.has("warga"):
		_ramah()
	if d.has("rok"):          # kaus kaki/legging gelap di balik rok
		for i in v.size():
			if u[i].x <= 0.5 and v[i].y < tb.pelvis[1].y - 0.05 and absf(v[i].x) < bahu * 1.5:
				c[i] = Color(0.06, 0.07, 0.12)
	kain = TriangleMesh.new()
	kain.create_from_faces(btg)
	if luar_k.size() % 3 != 0:
		luar_k.resize(luar_k.size() / 3 * 3)
	btg.append_array(luar_k)
	bungkus = TriangleMesh.new()
	bungkus.create_from_faces(btg)
	n_asli = v.size()
	if d.has("rok"):
		_rok(d.rok)
	if d.has("kerah"):
		_kerah(d.kerah)
	if d.has("tas"):
		_tas(d.tas)
	var f := FileAccess.open("/tmp/smp_tokoh/%s.json" % nama, FileAccess.WRITE)
	f.store_string(JSON.stringify({"dari": d.dari, "leher": tb.neck_01[1].y, "panggul": tb.pelvis[1].y, "bahu": tb.upperarm_l[1].x, "rok": d.has("rok"), "segitiga": ekspor}))
	f.close()
	# buang titik tak terpakai, lalu tingkat rinci
	var peta := {}
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	var nv := PackedVector3Array()
	var nn := PackedVector3Array()
	var nc := PackedColorArray()
	var nu := PackedVector2Array()
	var nb := PackedInt32Array()
	var nw := PackedFloat32Array()
	var ni := PackedInt32Array()
	for i in ix:
		if not peta.has(i):
			peta[i] = nv.size()
			nv.append(v[i])
			nn.append(n[i])
			nc.append(c[i])
			nu.append(u[i])
			for k in 4:
				nb.append(b[i * 4 + k])
				nw.append(w[i * 4 + k])
		ni.append(peta[i])
	o[Mesh.ARRAY_VERTEX] = nv
	o[Mesh.ARRAY_NORMAL] = nn
	o[Mesh.ARRAY_COLOR] = nc
	o[Mesh.ARRAY_TEX_UV] = nu
	o[Mesh.ARRAY_BONES] = nb
	o[Mesh.ARRAY_WEIGHTS] = nw
	o[Mesh.ARRAY_INDEX] = ni
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, o)
	im.generate_lods(25.0, 60.0, [])
	mi.mesh = im.get_mesh()
	a.name = nama
	for q in a.find_children("*", "", true, false):
		q.owner = a
	var ps := PackedScene.new()
	ps.pack(a)
	var e := ResourceSaver.save(ps, HASIL % nama, ResourceSaver.FLAG_COMPRESS)
	print(nama, " ", error_string(e), " segitiga ", ni.size() / 3, " tingkat ", im.get_surface_lod_count(0))
	a.free()


## Kerudung: puncak dibulatkan, tepi bahu diletakkan di atas baju, dan kain tipis merapat ke dahi-pipi-dagu.
func _kerudung(dk: Dictionary, wr: Color) -> void:
	var kulit := PackedVector3Array()
	var ker := PackedVector3Array()
	var zt := 0.0
	for i in v.size():
		if u[i].x <= 0.5:
			zt = maxf(zt, v[i].y)
	var s := zt / 1.66
	var pusat := Vector2(0.0, tb.head[1].z)
	for i: int in dk:
		var p := v[i]
		if p.y > zt - 0.055 * s:
			var k := 1.0 - pow(p.x / (0.082 * s), 2.0) - pow((p.z - pusat.y) / (0.102 * s), 2.0)
			if k > 0.0:
				v[i].y = maxf(p.y, zt - 0.075 * s + 0.095 * s * sqrt(k))
		elif p.y < tb.neck_01[1].y - 0.02:
			var h := tm.intersect_ray(Vector3(p.x, tb.neck_01[1].y + 0.03, p.z), Vector3.DOWN)
			if not h.is_empty() and h.position.y > p.y - 0.012 and h.position.y - p.y < 0.30:
				v[i].y = h.position.y + 0.014 * s
	# arah hadap segitiga dan normal kain dihitung ulang (titik berimpit dirata-rata)
	var nr := {}
	for i in range(0, ix.size(), 3):
		if not dk.has(ix[i]):
			continue
		var g := (v[ix[i + 2]] - v[ix[i]]).cross(v[ix[i + 1]] - v[ix[i]])
		var t := (v[ix[i]] + v[ix[i + 1]] + v[ix[i + 2]]) / 3.0
		var luar := Vector3(t.x, maxf(0.0, t.y - (zt - 0.12 * s)) * 1.5 if t.y > zt - 0.2 * s else 0.10, t.z - pusat.y)
		if g.dot(luar) < 0.0:
			g = -g
			var tk := ix[i + 1]
			ix[i + 1] = ix[i + 2]
			ix[i + 2] = tk
		for k in 3:
			var kk := v[ix[i + k]].snapped(Vector3.ONE * 0.0005)
			nr[kk] = nr.get(kk, Vector3.ZERO) + g
	for i: int in dk:
		var g: Vector3 = nr.get(v[i].snapped(Vector3.ONE * 0.0005), Vector3.ZERO)
		if g.length() > 1e-9:
			n[i] = g.normalized()
	for i in range(0, ix.size(), 3):
		var tj := ker if dk.has(ix[i]) else kulit
		if dk.has(ix[i]) or u[ix[i]].x <= 0.5:
			for k in 3:
				tj.append(v[ix[i + k]])
		if dk.has(ix[i]):
			ker = tj
		else:
			kulit = tj
	var mk := TriangleMesh.new()
	mk.create_from_faces(kulit)
	var mj := TriangleMesh.new()
	mj.create_from_faces(ker)
	var m := 56
	var R := [0.90, 0.95, 1.01, 1.08, 1.15, 1.22, 1.29]
	var zz := []
	var dasar := []
	for q in R.size():
		var br := []
		for i in m:
			var a := TAU * i / m
			var o := Vector3(sin(a) * 0.066 * s * R[q], zt - 0.140 * s + cos(a) * 0.094 * s * R[q], 1.0)
			var h1 := mk.intersect_ray(o, Vector3.FORWARD)
			var h2 := mj.intersect_ray(o, Vector3.FORWARD)
			var z1: float = h1.position.z if not h1.is_empty() else -1.0
			var z2: float = h2.position.z if not h2.is_empty() else -1.0
			if maxf(z1, z2) < tb.head[1].z - 0.03:       # sinar meleset di sisi kepala: lanjutkan dari lingkar sebelumnya
				br.append(zz[q - 1][i] - 0.012 * s if q > 0 else tb.head[1].z)
				continue
			br.append(z1 + 0.0025 if q < 2 else maxf(z1 + 0.004, z2 + (0.0050 if q < 5 else (0.0030 if q == 5 else -0.004))))
		zz.append(br)
		dasar.append(br.duplicate())
	for it in 6:
		var t := zz.duplicate(true)
		for q in range(0, R.size() - 1):
			for i in m:
				var rt: float = (zz[q][(i + 1) % m] + zz[q][(i + m - 1) % m] + zz[maxi(q - 1, 0)][i] + zz[q + 1][i]) * 0.25
				t[q][i] = maxf(dasar[q][i], rt) if q > 0 else (dasar[q][i] if absf(dasar[q][i] - rt) < 0.02 * s else rt)
		zz = t
	var bt := [[tb.head[0], 1.0]]
	var id := []
	for q in R.size():
		var br := []
		for i in m:
			var a := TAU * i / m
			br.append(_titik(Vector3(sin(a) * 0.066 * s * R[q], zt - 0.140 * s + cos(a) * 0.094 * s * R[q], zz[q][i]), Vector3(sin(a) * lerpf(0.25, 0.75, q / 6.0), cos(a) * lerpf(0.25, 0.75, q / 6.0), 0.8).normalized(), wr * (0.88 if q == 0 else 1.0), bt))
		id.append(br)
	for q in R.size() - 1:
		for i in m:
			var k := (i + 1) % m
			_muka(id[q][i], id[q][k], id[q + 1][k])
			_muka(id[q][i], id[q + 1][k], id[q + 1][i])


## Raut lebih ramah: sudut bibir naik sedikit, pangkal alis terangkat (geser titik kulit wajah, UV tetap).
func _ramah() -> void:
	var zt := 0.0
	for i in v.size():
		if u[i].x <= 0.5:
			zt = maxf(zt, v[i].y)
	var s := zt / 1.66
	for i in v.size():
		if v[i].z < tb.head[1].z + 0.03 * s or v[i].y < zt - 0.23 * s:
			continue
		var x := absf(v[i].x)
		if u[i].x <= 0.5:
			var g := exp(-(pow((x - 0.025 * s) / (0.011 * s), 2.0) + pow((v[i].y - (zt - 0.181 * s)) / (0.012 * s), 2.0)))
			v[i].y += 0.0062 * s * g
			v[i].x += signf(v[i].x) * 0.0022 * s * g
		elif u[i].x < 0.625 and u[i].y > 0.625:          # alis
			v[i].y += 0.0017 * s * smoothstep(0.034 * s, 0.010 * s, x)


func _titik(p: Vector3, nr: Vector3, wr: Color, bobot: Array) -> int:      # bobot: [[tulang, w], ...]
	v.append(p)
	n.append(nr)
	c.append(wr)
	u.append(Vector2(2016.0 / 2048.0, 992.0 / 1024.0))
	for k in 4:
		b.append(int(bobot[k][0]) if k < bobot.size() else 0)
		w.append(float(bobot[k][1]) if k < bobot.size() else 0.0)
	return v.size() - 1


func _bobot_dekat(p: Vector3) -> Array:
	var best := INF
	var bi := 0
	for i in n_asli:
		if u[i].x > 1984.0 / 2048.0:
			continue
		var d := v[i].distance_squared_to(p)
		if d < best:
			best = d
			bi = i
	var o := []
	for k in 4:
		o.append([b[bi * 4 + k], w[bi * 4 + k]])
	return o


## Titik terluar badan pada arah `ar` dari `o` (sinar dari luar ke dalam).
func _luar(o: Vector3, ar: Vector3, jauh := 0.5, m: TriangleMesh = null) -> float:
	var h := (tm if m == null else m).intersect_ray(o + ar * jauh, -ar)
	return 0.0 if h.is_empty() else (h.position - o).dot(ar)


func _muka(a: int, q: int, r: int) -> void:      # searah jarum jam dari luar (kaidah Godot)
	var nr := (v[q] - v[a]).cross(v[r] - v[a])
	if nr.dot(n[a] + n[q] + n[r]) > 0.0:
		ix.append_array([a, r, q])
	else:
		ix.append_array([a, q, r])


func _rok(wr: Color) -> void:
	var y0: float = tb.pelvis[1].y + 0.085 * tb.head[1].y
	var y1: float = tb.foot_l[1].y + 0.045
	var cz: float = tb.pelvis[1].z
	var m := 20
	var rr := []
	for i in m + 1:
		var y := lerpf(y0, y1, i / float(m))
		var b0 := []
		for j in N:
			var a := TAU * j / N
			var ar := Vector3(sin(a), 0, cos(a))
			b0.append(clampf(_luar(Vector3(0, y, cz), ar, 0.5, kain), 0.06, 0.24))
		rr.append(b0)
	for i in range(1, m + 1):
		for j in N:
			rr[i][j] = maxf(rr[i][j], rr[i - 1][j] * (1.012 if i > 3 else 1.0))
	for it in 3:
		var t := rr.duplicate(true)
		for i in m + 1:
			for j in N:
				t[i][j] = (rr[i][j] * 4.0 + rr[i][(j + 1) % N] * 2.0 + rr[i][(j + N - 1) % N] * 2.0 + rr[maxi(i - 1, 0)][j] + rr[mini(i + 1, m)][j]) / 10.0
		rr = t
	var id := []
	var pr: float = tb.pelvis[1].y
	var lutut: float = tb.calf_l[1].y
	for i in m + 1:
		var y := lerpf(y0, y1, i / float(m))
		var baris := []
		for j in N:
			var a := TAU * j / N
			var t := i / float(m)
			var r: float = rr[i][j] + 0.012 + 0.010 * t * (0.5 + 0.5 * cos(a * 10.0))      # rempel halus
			var p := Vector3(sin(a) * r, y, cz + cos(a) * r)
			var kaki := smoothstep(pr + 0.03, pr - 0.22, y)
			var betis := smoothstep(lutut + 0.06, lutut - 0.10, y) * kaki * 0.75
			var kiri := smoothstep(-0.10, 0.10, p.x)
			var paha := kaki - betis
			var bb := [[tb.pelvis[0], 1.0 - kaki + 0.0], [tb.thigh_l[0], (paha + betis * 0.0) * kiri], [tb.thigh_r[0], paha * (1.0 - kiri)], [tb.calf_l[0] if kiri > 0.5 else tb.calf_r[0], betis]]
			if betis > 0.0:       # di tengah, betis kedua kaki dirata-rata lewat paha supaya kain tidak robek
				var g := absf(kiri - 0.5) * 2.0
				bb[1][1] += betis * (1.0 - g) * kiri
				bb[2][1] += betis * (1.0 - g) * (1.0 - kiri)
				bb[3][1] = betis * g
			var lipat := 0.86 + 0.14 * cos(a * 10.0) if i > 0 else 0.7
			baris.append(_titik(p, Vector3(sin(a), 0.08, cos(a)).normalized(), Color(wr.r * lipat, wr.g * lipat, wr.b * lipat), bb))
		id.append(baris)
	for i in m:
		for j in N:
			var k := (j + 1) % N
			_muka(id[i][j], id[i][k], id[i + 1][k])
			_muka(id[i][j], id[i + 1][k], id[i + 1][j])


func _kerah(wr: Color) -> void:
	var s: float = tb.head[1].y / 1.377
	var y: float = tb.neck_01[1].y - 0.004 * s
	var cz: float = tb.neck_01[1].z + 0.004
	var m := 26
	var dlm := []
	var lp := []
	var lr := []
	for i in m + 1:
		var a := lerpf(0.13, TAU - 0.13, i / float(m))
		var ar := Vector3(sin(a), 0, cos(a))
		var dpn := smoothstep(0.9, 0.13, minf(a, TAU - a))
		var r0 := clampf(_luar(Vector3(0, y + 0.018 * s, cz), ar, 0.12 * s), 0.040 * s, 0.075 * s) + 0.007
		var r1 := r0 + lerpf(0.026, 0.040, dpn) * s
		var pa := Vector3(0, y + (0.010 - 0.030 * dpn) * s, cz) + ar * r0
		var pb := pa + ar * 0.010 * s + Vector3.UP * 0.003 * s
		var pc := Vector3(0, y, cz) + ar * r1
		var h := tm.intersect_ray(pc + Vector3.UP * 0.25 * s, Vector3.DOWN)
		pc.y = minf((h.position.y if not h.is_empty() else y - 0.02) + 0.007, pb.y - 0.010 * s)
		if dpn > 0.3:
			var q := _luar(Vector3(0, pc.y - 0.018 * s * dpn, cz), ar)
			pc = Vector3(0, pc.y - 0.018 * s * dpn, cz) + ar * (q + 0.006)
		var bt := _bobot_dekat(pc)
		dlm.append(_titik(pa, (ar + Vector3.UP * 0.4).normalized(), wr * 0.80, bt))
		lp.append(_titik(pb, (ar * 0.6 + Vector3.UP).normalized(), wr, bt))
		lr.append(_titik(pc, (ar + Vector3.UP * 0.8).normalized(), wr * 0.92, bt))
	for i in m:
		_muka(dlm[i], dlm[i + 1], lp[i + 1])
		_muka(dlm[i], lp[i + 1], lp[i])
		_muka(lp[i], lp[i + 1], lr[i + 1])
		_muka(lp[i], lr[i + 1], lr[i])


## Tas ransel sekolah + dua tali bahu.
func _tas(wr: Color) -> void:
	var s: float = tb.head[1].y / 1.377
	var t3 := [[tb.spine_03[0], 1.0]]
	var atas: float = tb.upperarm_l[1].y + 0.035 * s
	var bawah: float = atas - 0.335 * s
	var z0 := 0.0
	for k in 5:
		z0 = maxf(z0, _luar(Vector3(0, lerpf(atas - 0.05, bawah + 0.06, k / 4.0), 0), Vector3.BACK * -1.0, 0.5, kain))
	z0 = -z0 - 0.004
	# badan tas: kotak bersudut tumpul (superelips) + saku depan
	for e in [[Vector3(0, (atas + bawah) * 0.5, z0 - 0.062 * s), Vector3(0.122, 0.168, 0.060) * s, wr], [Vector3(0, bawah + 0.115 * s, z0 - 0.122 * s), Vector3(0.094, 0.080, 0.027) * s, wr * 0.82], [Vector3(0, atas - 0.075 * s, z0 - 0.112 * s), Vector3(0.100, 0.007, 0.010) * s, Color(0.35, 0.35, 0.34)]]:
		var m := 14
		var k := 20
		var id := []
		for i in m + 1:
			var f := PI * i / m - PI * 0.5
			var br := []
			for j in k:
				var a := TAU * j / k
				var q := Vector3(_pk(cos(f)) * _pk(cos(a)), _pk(sin(f)), _pk(cos(f)) * _pk(sin(a)))
				var nr := Vector3(cos(f) * cos(a), sin(f), cos(f) * sin(a))
				var g: float = 0.82 + 0.18 * (q.y * 0.5 + 0.5)
				br.append(_titik(e[0] + q * e[1], nr, Color(e[2].r * g, e[2].g * g, e[2].b * g), t3))
			id.append(br)
		for i in m:
			for j in k:
				var l := (j + 1) % k
				_muka(id[i][j], id[i][l], id[i + 1][l])
				_muka(id[i][j], id[i + 1][l], id[i + 1][j])
	var pusat_y := atas - 0.115 * s
	for sisi in [-1.0, 1.0]:
		var lalu := []
		for i in 33:
			var t := i / 32.0
			var a := deg_to_rad(lerpf(-58.0, 200.0, t))      # depan bawah -> atas bahu -> belakang
			var ar := Vector3(0, sin(a), cos(a))
			var x: float = sisi * (lerpf(0.088, 0.070, smoothstep(0.0, 0.6, t)) + 0.035 * smoothstep(0.22, 0.0, t)) * s
			var br := []
			var r := 0.0
			for g in [-1.0, -0.4, 0.4, 1.0]:
				r = maxf(r, _luar(Vector3(x + g * 0.017 * s, pusat_y, 0.0), ar, 0.4, bungkus))
			r += 0.010
			for g in [-1.0, 1.0]:
				var o := Vector3(x + g * 0.017 * s, pusat_y, 0.0)
				br.append(_titik(o + ar * r, ar, Color(wr.r * 0.55, wr.g * 0.55, wr.b * 0.55), _bobot_dekat(o + ar * r)))
			if not lalu.is_empty():
				_muka(lalu[0], lalu[1], br[1])
				_muka(lalu[0], br[1], br[0])
			lalu = br


func _pk(x: float) -> float:
	return signf(x) * pow(absf(x), 0.45)
