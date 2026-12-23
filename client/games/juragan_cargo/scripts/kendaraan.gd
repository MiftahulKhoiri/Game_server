extends RigidBody3D
## Fisika kendaraan: suspensi raycast sendiri, bebas jumlah gandar (data/kendaraan.json), roda ganda didukung.
## Masukan: gas, rem, stir (-1 kiri..1 kanan), rem_tangan. Transmisi otomatis atau manual.

signal kena_benturan(kuat: float)

const G := 9.8
const PERMUKAAN := {   # cengkeram kering, cengkeram basah, hambat gulir, getar
	"aspal": [1.0, 0.74, 0.012, 0.0], "tanah": [0.80, 0.56, 0.022, 0.012], "rumput": [0.66, 0.46, 0.045, 0.018],
	"beton": [0.98, 0.76, 0.012, 0.0], "kayu": [0.85, 0.6, 0.015, 0.006], "air": [0.5, 0.45, 0.30, 0.02],
}

var data: Dictionary
var gas := 0.0
var rem := 0.0
var stir := 0.0
var rem_tangan := false
var manual := false
var tuas := false            # true: arah dipilih tuas D/R (sentuh); false: tahan rem saat diam = mundur (papan ketik)
var mundur := false          # posisi tuas
var peka := 1.0              # kepekaan setir
var mesin_hidup := true
var hujan := 0.0             # 0..1
var massa_muatan := 0.0
var pusat_muatan := Vector3(0, 1.2, 1.3)

var gigi := 1                # -1 mundur, 0 netral, 1.. maju
var rpm := 800.0
var laju := 0.0              # m/s searah hidung (negatif = mundur)
var sudut_setir := 0.0       # radian roda depan
var selip := 0.0             # 0..1 untuk suara ban
var permukaan := "aspal"
var di_tanah := 0
var bensin := 50.0           # liter
var jarak_m := 0.0
var percepatan := Vector3.ZERO   # percepatan rangka (untuk muatan)

var roda: Array[Dictionary] = []
var _tahan_rem := 0.0
var _jeda_gigi := 0.0
var _v_lalu := Vector3.ZERO
var _massa_dasar := 1000.0
var _q := PhysicsRayQueryParameters3D.new()


func siapkan(d: Dictionary) -> void:
	data = d
	_massa_dasar = d.massa
	bensin = d.tangki
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	continuous_cd = true
	can_sleep = false
	linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	linear_damp = 0.0
	angular_damp = 0.6
	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(func(_b: Node) -> void: kena_benturan.emit((_v_lalu - linear_velocity).length()))
	collision_layer = 2
	collision_mask = 1 | 2 | 4
	var pm := PhysicsMaterial.new()
	pm.friction = 0.25
	pm.bounce = 0.05
	physics_material_override = pm
	# kotak badan dengan hidung terpotong supaya tidak tersangkut di tanjakan
	var u := _v3(d.ukuran)
	var c := _v3(d.kotak_pusat)
	var pts := PackedVector3Array()
	for sx in [-0.5, 0.5]:
		for t in [[-0.5, -0.5 + 0.16], [-0.5, 0.0], [0.5, -0.5 + 0.16], [0.5, 0.1], [-0.42, -0.5], [0.42, -0.5]]:
			pts.append(c + Vector3(sx * u.x, t[1] * u.y, t[0] * u.z))
		pts.append(c + Vector3(sx * u.x * 0.8, 0.62 * u.y, -0.08 * u.z))
		pts.append(c + Vector3(sx * u.x * 0.8, 0.62 * u.y, 0.05 * u.z))
	var bentuk := ConvexPolygonShape3D.new()
	bentuk.points = pts
	var cs := CollisionShape3D.new()
	cs.shape = bentuk
	add_child(cs)
	roda.clear()
	var amblas := G / pow(TAU * float(d.suspensi.frekuensi), 2.0)   # tekanan pegas saat kosong
	for g: Dictionary in d.gandar:
		for s in [-1.0, 1.0]:
			roda.append({
				"g": g, "sisi": s, "R": float(g.jari), "tekan": 0.0, "tekan_lalu": 0.0, "kontak": false, "putar": 0.0,
				"pasang": Vector3(s * g.x, float(g.jari) + float(d.suspensi.panjang) * 0.5 - amblas, g.z), "beban": 0.0, "permukaan": "aspal", "selip": 0.0, "titik": Vector3.ZERO,
			})
	_q.collision_mask = 1 | 4
	_q.exclude = [get_rid()]
	atur_muatan(0.0, pusat_muatan)


static func _v3(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


func atur_muatan(kg: float, pusat: Vector3) -> void:
	massa_muatan = kg
	pusat_muatan = pusat
	mass = _massa_dasar + kg
	center_of_mass = (_v3(data.pusat_massa) * _massa_dasar + pusat * kg) / mass
	var u := _v3(data.ukuran)
	var m := mass
	inertia = Vector3(m * (u.y * u.y + u.z * u.z) / 12.0, m * (u.x * u.x + u.z * u.z) / 12.0 * 0.92, m * (u.x * u.x + u.y * u.y) / 12.0 * 1.5)


func kmj() -> float:
	return absf(laju) * 3.6


func _physics_process(dt: float) -> void:
	if data.is_empty():
		return
	var b := global_transform.basis
	var naik := b.y
	laju = -linear_velocity.dot(b.z)
	percepatan = percepatan.lerp((linear_velocity - _v_lalu) / dt, 0.35)
	_v_lalu = linear_velocity
	jarak_m += absf(laju) * dt
	_setir(dt)
	_transmisi(dt)
	var dorong := _mesin(dt)
	var tukar := gigi < 0 and not manual and not tuas      # mundur otomatis: gas dan rem bertukar
	# pemilih D/R dipindah saat masih melaju ke arah lain: gas mengerem dulu sampai pelan, baru gigi berganti
	var lawan := _lawan_arah()
	var f_rem := (gas if tukar else (maxf(rem, gas * 0.8) if lawan else rem)) * float(data.rem) * mass * 0.92     # gaya rem total (N)
	var ruang := get_world_3d().direct_space_state
	var n := roda.size()
	var kg_roda := mass / n
	var pj: float = data.suspensi.panjang
	var w: float = TAU * float(data.suspensi.frekuensi)
	# kekakuan mengikuti beban sebagian supaya ambles saat bermuatan tetapi tidak mentok
	var m_pegas := lerpf(_massa_dasar, mass, 0.72) / n
	var k := m_pegas * w * w
	var c := 2.0 * float(data.suspensi.redam) * sqrt(k * kg_roda)
	di_tanah = 0
	var sel_maks := 0.0
	var tahan := rem_tangan or (absf(laju) < 0.6 and (gas < 0.05 or bensin <= 0.0) and (rem > 0.05 or gigi == 0 or not manual) and not (tukar and rem > 0.05))
	for i in n:
		var r := roda[i]
		var R: float = r.R
		var p0: Vector3 = to_global(r.pasang)
		_q.from = p0 + naik * 0.25
		_q.to = p0 - naik * (pj * 0.5 + R)
		var h := ruang.intersect_ray(_q)
		r.kontak = not h.is_empty()
		r.tekan_lalu = r.tekan
		if not r.kontak:
			r.tekan = 0.0
			r.beban = 0.0
			r.selip = 0.0
			r.putar = fmod(r.putar + laju / R * dt * 0.98, TAU)
			continue
		di_tanah += 1
		var nor: Vector3 = h.normal
		var tp: Vector3 = h.position
		r.titik = tp
		var jrk := (p0 - tp).dot(naik)
		r.tekan = clampf(pj * 0.5 + R - jrk, 0.0, pj)
		var vk := linear_velocity + angular_velocity.cross(tp - to_global(center_of_mass))
		r.permukaan = h.collider.get_meta("permukaan", "rumput")
		var pm: Array = PERMUKAAN.get(r.permukaan, PERMUKAAN.rumput)
		var naik_v := vk.dot(nor)
		var fz: float = k * r.tekan - c * naik_v
		if r.tekan > pj * 0.88:   # bantalan ujung
			fz += k * 6.0 * (r.tekan - pj * 0.88)
		# batang stabil
		var j := i + 1 if i % 2 == 0 else i - 1
		fz += k * float(data.suspensi.stabil) * (r.tekan - float(roda[j].tekan))
		fz = clampf(fz, 0.0, mass * G * 1.6)
		r.beban = fz
		# rangka kontak
		var sd: float = sudut_setir if r.g.belok else 0.0
		var maju := (-b.z).rotated(naik, -sd)
		maju = (maju - nor * maju.dot(nor)).normalized()
		var samping := maju.cross(nor).normalized()
		var v_maju := vk.dot(maju)
		var v_samp := vk.dot(samping)
		var mu: float = lerpf(pm[0], pm[1], hujan) * float(data.cengkeram) * (1.12 if r.g.ganda else 1.0)
		var batas := mu * fz
		var gx := -G * maju.y * kg_roda      # komponen berat pada arah roda
		var gy := -G * samping.y * kg_roda
		var fy := -v_samp * kg_roda / dt * 0.42 - gy
		var fx: float = dorong * float(r.g.gerak) * 0.5
		fx -= signf(v_maju) * minf(absf(v_maju) * kg_roda / dt, float(pm[2]) * fz)
		var rr: float = f_rem * float(r.g.rem) * 0.5
		if tahan:
			rr = maxf(rr, (mass * 5.5 * (0.5 if i >= 2 else 0.12)) if rem_tangan else mass * 4.0 / n)
		if rr > 0.0:
			var henti := -v_maju * kg_roda / dt * 0.8 - gx - fx
			fx += clampf(henti, -rr, rr)
		if rem_tangan and i >= 2 and absf(laju) > 3.0:
			batas *= 0.62
		var tot := sqrt(fx * fx + fy * fy)
		r.selip = 0.0
		if tot > batas and tot > 0.0:
			var sk := batas / tot
			r.selip = clampf((tot / maxf(batas, 1.0) - 1.0) * clampf(vk.length() * 0.25, 0.0, 1.0), 0.0, 1.0)
			fx *= sk
			fy *= sk
		sel_maks = maxf(sel_maks, r.selip)
		var tuas := tp - global_position
		apply_force(nor * fz + maju * fx, tuas)
		# gaya samping diberikan lebih tinggi dari tanah: badan miring wajar tetapi sulit terguling
		apply_force(samping * fy, tuas + naik * (to_local(to_global(center_of_mass)).y - to_local(tp).y) * 0.55)
		if pm[3] > 0.0 and absf(laju) > 1.5:
			apply_force(naik * randf_range(-1, 1) * float(pm[3]) * fz * minf(absf(laju) * 0.35, 3.0), tuas)
		var kunci := rem_tangan and i >= 2
		r.putar = fmod(r.putar + (0.0 if kunci else v_maju / R) * dt, TAU)
		if i == 0 or r.permukaan != "aspal":
			permukaan = r.permukaan
	selip = lerpf(selip, sel_maks, 0.25)
	# hambatan udara
	var v := linear_velocity
	apply_central_force(-v * v.length() * 0.62)
	# bantuan tegak: hanya bila mulai terguling
	var miring := naik.angle_to(Vector3.UP)
	if miring > 0.45:
		apply_torque(naik.cross(Vector3.UP) * mass * 9.0 * (miring - 0.3))


func _lawan_arah() -> bool:
	return tuas and not manual and gigi != 0 and mundur != (gigi < 0)


func _setir(dt: float) -> void:
	var t := clampf(absf(laju) / 24.0, 0.0, 1.0)
	var maks := deg_to_rad(lerpf(data.belok_maks, data.belok_cepat, 1.0 - pow(1.0 - t, 2.2)))
	var tuju := clampf(stir, -1.0, 1.0) * maks
	var cepat := deg_to_rad(float(data.laju_belok)) * peka * (1.6 if absf(tuju) < absf(sudut_setir) else 1.0) * lerpf(1.0, 0.45, t)
	sudut_setir = move_toward(sudut_setir, tuju, cepat * dt)


func _transmisi(dt: float) -> void:
	_jeda_gigi = maxf(0.0, _jeda_gigi - dt)
	if manual:
		return
	if tuas:
		if mundur and gigi >= 0 and laju < 1.5:
			gigi = -1
		elif not mundur and gigi < 0 and laju > -1.5:
			gigi = 1
	# otomatis: tahan rem saat berhenti = mundur, gas = maju
	elif gigi >= 0 and rem > 0.3 and gas < 0.05 and laju < 0.4:
		_tahan_rem += dt
		if _tahan_rem > 0.28:
			gigi = -1
			_tahan_rem = 0.0
	elif gigi < 0 and gas > 0.1 and laju > -0.5:
		gigi = 1
	elif gigi < 0 and rem < 0.05 and gas < 0.05 and absf(laju) < 0.3:
		gigi = 1
	else:
		_tahan_rem = 0.0
	if gigi < 1 or _jeda_gigi > 0.0:
		return
	var m: Dictionary = data.mesin
	var naik: float = lerpf(0.52, 0.90, gas) * m.rpm_maks
	var turun: float = lerpf(0.26, 0.46, gas) * m.rpm_maks
	if rpm > naik and gigi < (data.gigi as Array).size() and selip < 0.5:
		gigi += 1
		_jeda_gigi = 0.7
	elif rpm < turun and gigi > 1:
		gigi -= 1
		_jeda_gigi = 0.45


func ganti_gigi(arah: int) -> void:
	if manual and _jeda_gigi <= 0.0:
		var baru := clampi(gigi + arah, -1, (data.gigi as Array).size())
		if baru == -1 and laju > 1.5:
			return
		gigi = baru
		_jeda_gigi = 0.2


## Gaya dorong total di roda (N) dari torsi mesin, gigi, dan bensin.
func _mesin(dt: float) -> float:
	var m: Dictionary = data.mesin
	var R: float = data.gandar[-1].jari
	var rasio := 0.0
	if gigi > 0:
		rasio = data.gigi[gigi - 1] * data.gigi_akhir
	elif gigi < 0:
		rasio = -float(data.gigi_mundur) * data.gigi_akhir
	var injak := gas
	if not manual and gigi < 0 and not tuas:
		injak = rem
	if not mesin_hidup or bensin <= 0.0 or _lawan_arah():
		injak = 0.0
	var rpm_roda := absf(laju) / R * absf(rasio) * 60.0 / TAU
	var tuju: float = maxf(m.rpm_diam, rpm_roda) if rasio != 0.0 else m.rpm_diam + injak * (m.rpm_maks - m.rpm_diam) * 0.8
	if rasio != 0.0 and rpm_roda < m.rpm_puncak * 0.8:   # kopling selip saat mulai jalan
		tuju = maxf(tuju, m.rpm_diam + injak * (m.rpm_puncak * 0.8 - m.rpm_diam))
	if not mesin_hidup or bensin <= 0.0:
		tuju = 0.0 if rpm_roda < 300.0 else rpm_roda
	rpm = lerpf(rpm, tuju, 1.0 - exp(-dt * 9.0))
	# bensin: diam + beban
	if mesin_hidup and bensin > 0.0:
		bensin = maxf(0.0, bensin - float(data.boros) * (0.005 + 0.16 * injak * rpm / m.rpm_maks) * dt)
	if rasio == 0.0:
		return 0.0
	var x := rpm / float(m.rpm_puncak)
	var kurva := clampf(1.0 - 0.38 * (x - 1.0) * (x - 1.0), 0.35, 1.0)
	if rpm_roda > m.rpm_maks or kmj() > float(data.maks_kmj) or (gigi < 0 and kmj() > 24.0):
		injak = 0.0
	if manual and rpm_roda < m.rpm_diam * 0.45 and gigi > 2:
		kurva *= 0.35
	var potong := 0.35 if _jeda_gigi > 0.42 and not manual else 1.0
	var f: float = m.torsi * kurva * injak * potong * rasio * 0.88 / R
	# rem mesin
	if injak < 0.05 and absf(laju) > 0.5:
		f -= signf(laju) * absf(rasio) * m.torsi * 0.055 * (rpm / m.rpm_maks) / R
	return f


## Letakkan kendaraan di titik jalan, menghadap arah (rad y), roda menyentuh tanah.
func taruh(pos: Vector3, basis_baru: Basis) -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	_v_lalu = Vector3.ZERO
	percepatan = Vector3.ZERO
	sudut_setir = 0.0
	gigi = 1
	mundur = false
	global_transform = Transform3D(basis_baru.orthonormalized(), pos + Vector3.UP * 0.25)
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, global_transform)
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	reset_physics_interpolation()
