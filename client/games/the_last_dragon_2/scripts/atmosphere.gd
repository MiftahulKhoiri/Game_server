extends RefCounted
## Dunia hidup: siklus siang-malam dan cuaca (hujan). Murni di klien, tidak memengaruhi
## server maupun jalannya permainan. Dipakai bersama oleh dunia dan arena pertarungan,
## jadi suasana di keduanya selalu sama.
##
## Waktu berjalan dari jam aplikasi (bukan jam HP) sehingga tidak bergantung pada kapan
## pemain bermain, dan tetap lanjut saat pindah layar. Satu hari permainan = DAY_SECONDS.
## Cuaca ditentukan dari "blok waktu": tiap WEATHER_BLOCK_S detik hujan atau cerah, diundi
## dari nomor blok (tanpa data tersimpan). Gua Batu tidak terpengaruh.

const Maps = preload("res://games/the_last_dragon_2/scripts/maps.gd")

const DAY_SECONDS := 720.0      # 12 menit nyata = 24 jam permainan
const START_HOUR := 8.0         # permainan dimulai pagi hari
const WEATHER_BLOCK_S := 150.0  # lama satu "blok" cuaca
const NIGHT_FROM := 19.0       # warga masuk rumah
const NIGHT_TO := 5.0          # warga keluar lagi
const RAIN_PERCENT := 30        # peluang sebuah blok hujan (blok pertama selalu cerah)
const RAIN_BLEND_S := 8.0       # lama peralihan cerah <-> hujan

const NIGHT_TOP := Color("0a1230")
const NIGHT_HORIZON := Color("1d2a50")
const NIGHT_GROUND := Color("0d1424")
const NIGHT_AMBIENT := Color("7585c8")
const NIGHT_AMBIENT_ENERGY := 2.2   # cukup terang supaya malam tetap bisa dimainkan
const MOON_COLOR := Color("9bb4ff")
const MOON_ENERGY := 0.6
const TWILIGHT := Color("ff9a5a")
const RAIN_TOP := Color("56606c")
const RAIN_HORIZON := Color("8e98a2")
const DEFAULT_SUN_ROT := Vector3(-0.9076, -0.6109, 0.0)  # -52 dan -35 derajat

## Kekuatan hujan sekarang, 0 (cerah) sampai 1 (deras). Berlanjut antar layar.
static var rain := 0.0


## Hanya untuk uji: bila >= 0, dipakai sebagai jam permainan.
static var hour_override := -1.0

## Jam dunia bersama (roadmap no. 186): selisih jam server - jam HP (detik), dari GET /v1/time. Jam,
## cuaca, dan kejadian dunia dihitung dari jam server dengan rumus yang sama dengan internal/game/worldtime.go.
static var clock_offset := 0.0
## true setelah jam diselaraskan dengan server (sekali per jalannya aplikasi; uji menguncinya sendiri).
static var clock_locked := false
## Hanya untuk uji: "serbuan" / "pasar" / "none" memaksa kejadian dunia ("" = menurut jam).
static var event_override := ""
## Hanya untuk uji: 0 = selalu cerah, 1 = selalu hujan, -1 = menurut jam dunia.
static var weather_override := -1
const RAID_EVERY := 3      # Serbuan Goblin: malam hari ke-3 (hari % 3 == 1)
const MARKET_EVERY := 3    # Hari Pasar: siang hari % 3 == 2, jam 8-17
const MARKET_FROM := 8.0
const MARKET_TO := 17.0
const MARKET_PERCENT := 10


static func world_unix() -> float:
	return Time.get_unix_time_from_system() + clock_offset


static func hour_at(unix: float) -> float:
	return fposmod(unix / DAY_SECONDS * 24.0, 24.0)


static func day_at(unix: float) -> int:
	return int(floorf(unix / DAY_SECONDS))


## Serbuan Goblin sedang berlangsung di Desa Awal?
static func raid_active() -> bool:
	if event_override != "":
		return event_override == "serbuan"
	if hour_override >= 0.0:
		return false
	var u := world_unix()
	var h := hour_at(u)
	if not (h >= NIGHT_FROM or h < NIGHT_TO):
		return false
	var night_day := day_at(u) - (1 if h < NIGHT_TO else 0)
	return posmod(night_day, RAID_EVERY) == 1


## Nomor serbuan (hari mulai malamnya), sama dengan RaidID di server.
static func raid_id() -> int:
	var u := world_unix()
	return day_at(u) - (1 if hour_at(u) < NIGHT_TO else 0)


## Hari Pasar (potongan harga toko) sedang berlangsung?
static func market_active() -> bool:
	if event_override != "":
		return event_override == "pasar"
	if hour_override >= 0.0:
		return false
	var u := world_unix()
	var h := hour_at(u)
	return posmod(day_at(u), MARKET_EVERY) == 2 and h >= MARKET_FROM and h < MARKET_TO


## Hari permainan ke berapa (untuk tanaman yang tumbuh, roadmap no. 194).
static func world_day() -> int:
	return day_at(world_unix())


## Jam permainan sekarang, 0.0 sampai 24.0.
static func hour() -> float:
	if hour_override >= 0.0:
		return hour_override
	return hour_at(world_unix())


## Kekuatan malam untuk lampu: 0 siang .. 1 malam penuh (mengikuti langit di apply()). Gua punya obor sendiri.
static func night() -> float:
	var s := sin((hour() - 6.0) / 24.0 * TAU)
	return 1.0 - smoothstep(-0.15, 0.4, s)


## Istana & takhta: kaca patri dan kristal ungu diredam sedikit supaya tidak silau (dipanggil sesudah environment_for).
static func redam(env: Environment, map_id: String) -> void:
	if env != null and (map_id == Maps.ISTANA or map_id == Maps.TAKHTA):
		env.adjustment_enabled = true
		env.adjustment_saturation *= 0.84
		env.glow_intensity *= 0.80


## Waktu warga desa masuk rumah: dari jam 19.00 sampai 05.00.
static func is_night() -> bool:
	var h := hour()
	return h >= NIGHT_FROM or h < NIGHT_TO


## Hujan sedang/akan turun pada blok waktu ini?
static func raining_now() -> bool:
	if weather_override >= 0:
		return weather_override == 1
	return raining_block(int(floorf(world_unix() / WEATHER_BLOCK_S)))


## Rumus cuaca bersama dengan server (worldtime.go RainingAt).
static func raining_block(block: int) -> bool:
	var v := (((block * 7919 + 13) % 1000003) * 2654435761) & 0xFFFFFFFF
	return v % 100 < RAIN_PERCENT


## Majukan peralihan cuaca; dipanggil tiap bingkai oleh layar yang menampilkan dunia.
static func tick(delta: float) -> void:
	rain = move_toward(rain, 1.0 if raining_now() else 0.0, delta / RAIN_BLEND_S)


static func outdoors(map_id: String) -> bool:
	return map_id != Maps.GUA and map_id != Maps.GUA_GOBLIN and map_id != Maps.TAKHTA and not Maps.is_interior(map_id)


## Nama waktu untuk ditampilkan, mis. "Sore, hujan".
static func label() -> String:
	var h := hour()
	var part := "Malam"
	if h >= 5.0 and h < 10.0:
		part = "Pagi"
	elif h >= 10.0 and h < 15.0:
		part = "Siang"
	elif h >= 15.0 and h < 18.5:
		part = "Sore"
	var text := "%s %02d:%02d" % [part, int(h), int((h - floorf(h)) * 60.0)]
	return text + (", hujan" if rain > 0.5 else "")


## Simpan nilai dasar (suasana per peta dari world_build.gd) sebelum diubah oleh apply().
static func capture(env: Environment, sun: DirectionalLight3D) -> Dictionary:
	var mat := env.sky.sky_material as ProceduralSkyMaterial
	return {
		"top": mat.sky_top_color,
		"horizon": mat.sky_horizon_color,
		"ground": mat.ground_bottom_color,
		"ambient_color": env.ambient_light_color,
		"ambient_energy": env.ambient_light_energy,
		"fog_density": env.fog_density,
		"saturation": env.adjustment_saturation,
		"sun_energy": sun.light_energy,
		"sun_color": sun.light_color,
	}


## Kabut pagi (roadmap no. 106): paling tebal sekitar jam 6.30, hilang menjelang jam 9 dan sebelum jam 4.
static func dawn_fog() -> float:
	return clampf(1.0 - absf(hour() - 6.5) / 2.3, 0.0, 1.0)


## Kekuatan angin (no. 107): biasa 1, makin kencang saat hujan. v0.76.0: ditambah embusan yang datang dan pergi
## (gust 0..1, puncaknya kira-kira tiap 9 detik) supaya angin terasa hidup.
static func wind_strength() -> float:
	return (1.0 + 1.5 * rain) * (1.0 + 0.7 * gust())


static func gust() -> float:
	var t := Time.get_ticks_msec() / 1000.0
	var g := sin(t * 0.7) * 0.6 + sin(t * 1.9 + 1.3) * 0.4
	return clampf(g, 0.0, 1.0)


## Kotak jala berisi `n` lembar kecil untuk satu partikel hujan/riak (satu partikel = banyak garis: hemat CPU).
static func _jala_garis(n: int, sebar: Vector3, benih: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = benih
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var ix := PackedInt32Array()
	for i in n:
		var c := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * sebar
		var a := rng.randf()
		for u: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			v.append(c)
			uv.append(u)
			uv2.append(Vector2(a, 0))
		for k: int in [0, 1, 2, 0, 2, 3]:
			ix.append(i * 4 + k)
	return _jala(v, uv, uv2, ix)


static func _jala_riak(n: int, sebar: float) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var ix := PackedInt32Array()
	for i in n:
		var c := Vector3(rng.randf_range(-sebar, sebar), 0.0, rng.randf_range(-sebar, sebar))
		var fase := rng.randf()
		var r := rng.randf_range(0.06, 0.14)
		for t in 2:  # 0 = cincin rebah, 1 = percikan tegak
			var b := v.size()
			for u: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				var d := Vector2(u.x * 2.0 - 1.0, u.y * 2.0 - 1.0) * r
				v.append(c + (Vector3(d.x, 0.0, d.y) if t == 0 else Vector3(d.x * 0.7, r * 0.7 - d.y * 0.7, 0.0)))
				uv.append(u)
				uv2.append(Vector2(fase, t))
			for k: int in [0, 1, 2, 0, 2, 3]:
				ix.append(b + k)
	return _jala(v, uv, uv2, ix)


static func _jala(v: PackedVector3Array, uv: PackedVector2Array, uv2: PackedVector2Array, ix: PackedInt32Array) -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _bahan_efek(nama: String, param := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://games/the_last_dragon_2/scripts/visual/%s.gdshader" % nama)
	for k: String in param:
		m.set_shader_parameter(k, param[k])
	return m


static func _ramp(titik: Array, warna: Array) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(titik)
	g.colors = PackedColorArray(warna)
	return g


## Terang benda kecil tak berbayang (tetes, daun, debu) mengikuti siang-malam supaya tidak menyala di kegelapan.
static func _terang_efek() -> float:
	return lerpf(1.0, 0.34, night()) * (1.0 - 0.2 * rain)


## Angin (3.0.0): beberapa daun kecil berputar terbawa angin ditambah debu halus yang melayang (anak "Debu").
## Tidak ada lagi garis putih. Kecepatannya mengikuti embusan (lihat tick_wind).
static func make_wind(extents: Vector3, amount: int) -> CPUParticles3D:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.045, 0.075)
	mesh.material = _bahan_efek("daun_angin")
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = maxi(4, amount / 2)
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = extents
	p.direction = Vector3(1, 0.02, 0.18)
	p.spread = 16.0
	p.gravity = Vector3(0.1, -0.22, 0.0)
	p.initial_velocity_min = 0.9
	p.initial_velocity_max = 2.2
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.25
	p.color_initial_ramp = _ramp([0.0, 0.35, 0.7, 1.0], [Color("4a5a22"), Color("7a6a26"), Color("8a5420"), Color("5c3a1c")])
	p.color_ramp = _ramp([0.0, 0.12, 0.8, 1.0], [Color(1, 1, 1, 0.0), Color(1, 1, 1, 1.0), Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.0)])
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	var debu := _titik(Vector2(0.022, 0.022), extents + Vector3(0, 0.4, 0), amount * 2, 0.0)
	debu.name = "Debu"
	debu.lifetime = 7.0
	debu.preprocess = 7.0
	debu.direction = Vector3(1, 0.05, 0.2)
	debu.spread = 60.0
	debu.initial_velocity_min = 0.1
	debu.initial_velocity_max = 0.5
	debu.color_ramp = _ramp([0.0, 0.3, 0.7, 1.0], [Color(1.0, 0.92, 0.72, 0.0), Color(1.0, 0.92, 0.72, 0.30), Color(1.0, 0.92, 0.72, 0.24), Color(1.0, 0.92, 0.72, 0.0)])
	p.add_child(debu)
	return p


static func _titik(ukuran: Vector2, extents: Vector3, amount: int, pijar: float) -> CPUParticles3D:
	var mesh := QuadMesh.new()
	mesh.size = ukuran
	mesh.material = _bahan_efek("titik_lembut", {"pijar": pijar})
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = maxi(4, amount)
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = extents
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.5
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## Bara api yang terbawa angin (3.0.0): titik bulat kecil berpijar dan berkedip, naik berkelok, meredup jadi abu.
static func make_embers(extents: Vector3, amount: int) -> CPUParticles3D:
	var p := _titik(Vector2(0.055, 0.055), extents, amount, 1.0)
	p.lifetime = 4.2
	p.preprocess = 4.2
	p.direction = Vector3(1, 0.7, 0.15)
	p.spread = 38.0
	p.gravity = Vector3(0.05, 0.22, 0)
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.7
	p.scale_amount_min = 0.35
	p.scale_amount_max = 1.3
	p.color_ramp = _ramp([0.0, 0.12, 0.55, 1.0], [Color(1.0, 0.62, 0.20, 0.0), Color(1.0, 0.56, 0.16, 0.95), Color(1.0, 0.27, 0.05, 0.7), Color(0.55, 0.08, 0.02, 0.0)])
	p.emitting = false
	return p


## Langit terbuka: hanya di sini hujan, daun, dan debu angin boleh tampil (bukan di gua, ruangan, istana, takhta).
static func langit_terbuka(map_id: String) -> bool:
	return outdoors(map_id) and map_id != Maps.ISTANA


## Peta yang berangin (daun dan debu melayang tampil).
static func windy(map_id: String) -> bool:
	return langit_terbuka(map_id)


## Peta dengan bara api terbawa angin.
static func embers(map_id: String) -> bool:
	return map_id == Maps.GUNUNG


## Atur garis angin/bara mengikuti embusan: makin kencang = makin cepat dan rapat.
static func tick_wind(p: CPUParticles3D, base_speed := 1.0) -> void:
	if p == null or not p.emitting:
		return
	var w := wind_strength()
	p.speed_scale = base_speed * clampf(0.55 + 0.35 * w, 0.5, 2.2)
	var m := (p.mesh as PrimitiveMesh).material as ShaderMaterial
	if m != null and float(m.get_shader_parameter("pijar") if m.get_shader_parameter("pijar") != null else 0.0) < 0.5:
		m.set_shader_parameter("terang", _terang_efek())
	var debu := p.get_node_or_null("Debu") as CPUParticles3D
	if debu != null:
		debu.emitting = rain < 0.3
		((debu.mesh as PrimitiveMesh).material as ShaderMaterial).set_shader_parameter("terang", _terang_efek() * (1.0 - night()))


## Terapkan waktu dan cuaca sekarang ke lingkungan dan matahari. `base` dari capture().
static func apply(env: Environment, sun: DirectionalLight3D, base: Dictionary, map_id: String) -> void:
	if base.is_empty():
		return
	if not outdoors(map_id) or map_id == Maps.ISTANA:
		# v1.3.0: langit Istana Kegelapan selalu kelam terkutuk (tidak ikut fajar/siang yang membuatnya merah muda).
		sun.rotation = DEFAULT_SUN_ROT
		return
	var h := hour()
	# s: ketinggian matahari (-1 tengah malam, 0 terbit/terbenam, 1 tengah hari).
	var s := sin((h - 6.0) / 24.0 * TAU)
	var d := smoothstep(-0.15, 0.4, s)               # 0 malam, 1 siang
	var tw := clampf(1.0 - absf(s) / 0.28, 0.0, 1.0)  # kuat di fajar/senja
	var r := rain

	var n_top := NIGHT_TOP
	var n_hor := NIGHT_HORIZON
	var n_ground := NIGHT_GROUND
	var n_amb := NIGHT_AMBIENT
	if map_id == Maps.GUNUNG:  # 1.3.0: malam di gunung berapi tetap merah membara, bukan biru
		n_top = (base.top as Color).darkened(0.6)
		n_hor = (base.horizon as Color).darkened(0.5)
		n_ground = (base.ground as Color).darkened(0.6)
		n_amb = (base.ambient_color as Color).darkened(0.35)
	var top: Color = n_top.lerp(base.top, d)
	var hor: Color = n_hor.lerp(base.horizon, d).lerp(TWILIGHT, tw * 0.55)
	var ground: Color = n_ground.lerp(base.ground, d)
	if r > 0.0:
		top = top.lerp(RAIN_TOP.lerp(NIGHT_TOP, 1.0 - d), r * 0.8)
		hor = hor.lerp(RAIN_HORIZON.lerp(NIGHT_HORIZON, 1.0 - d), r * 0.8)
	var mat := env.sky.sky_material as ProceduralSkyMaterial
	mat.sky_top_color = top
	mat.sky_horizon_color = hor
	mat.ground_horizon_color = hor
	mat.ground_bottom_color = ground

	env.ambient_light_color = n_amb.lerp(base.ambient_color, d)
	env.ambient_light_energy = lerpf(NIGHT_AMBIENT_ENERGY, float(base.ambient_energy), d) * (1.0 + 0.30 * r)  # hujan: mendung tetapi tetap terbaca
	env.fog_light_color = hor
	env.fog_density = float(base.fog_density) * (1.0 + 0.8 * (1.0 - d) + 1.6 * r + 2.2 * dawn_fog())
	env.adjustment_saturation = float(base.saturation) * (1.0 - 0.25 * r)

	var sun_day: float = float(base.sun_energy) * (1.0 - 0.55 * r)
	sun.light_energy = lerpf(MOON_ENERGY, sun_day, d)
	var sun_color: Color = MOON_COLOR.lerp(base.sun_color, d).lerp(TWILIGHT, tw * 0.5)
	sun.light_color = sun_color
	var pitch := lerpf(-14.0, -58.0, d)
	var yaw := -35.0 + (h - 12.0) * 6.0
	sun.rotation = Vector3(deg_to_rad(pitch), deg_to_rad(yaw), 0.0)


## Pemancar hujan (3.0.0): garis tipis tembus pandang yang memudar di dekat kamera, ditambah riak dan percikan di tanah
## (anak "Riak"). Taruh di atas pemain/arena (dunia, bukan lokal) dan nyalakan lewat set_rain().
static func make_rain(extents: Vector3, amount: int) -> CPUParticles3D:
	var mesh := _jala_garis(12, Vector3(1.8, 1.2, 1.8), 41)
	mesh.surface_set_material(0, _bahan_efek("hujan"))
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = maxi(20, amount * 2 / 3)
	p.lifetime = 0.72
	p.preprocess = 0.72
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = extents + Vector3(2.0, 0.6, 2.0)
	p.direction = Vector3(0.1, -1.0, 0.03)
	p.spread = 1.0
	p.gravity = Vector3(0, -6.0, 0)
	p.initial_velocity_min = 9.5
	p.initial_velocity_max = 11.5
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	var jr := _jala_riak(9, 1.6)
	jr.surface_set_material(0, _bahan_efek("riak"))
	var r := CPUParticles3D.new()
	r.name = "Riak"
	r.mesh = jr
	r.amount = maxi(14, amount / 5)
	r.lifetime = 0.6
	r.preprocess = 0.6
	r.local_coords = false
	r.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	r.emission_box_extents = Vector3(extents.x + 1.0, 0.0, extents.z + 1.0)
	r.gravity = Vector3.ZERO
	r.spread = 0.0
	r.initial_velocity_min = 0.0
	r.initial_velocity_max = 0.0
	r.color_ramp = _ramp([0.0, 1.0], [Color(0, 0, 0, 1), Color(1, 0, 0, 1)])
	r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.emitting = false
	p.add_child(r)
	return p


## Asap tipis yang melayang pelan di gua (Gua Goblin, v0.70.0). Taruh mengikuti pemain seperti hujan.
static func make_mist(extents: Vector3, amount: int) -> CPUParticles3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	mat.albedo_texture = tex
	var mesh := QuadMesh.new()
	mesh.size = Vector2(2.6, 2.6)
	mesh.material = mat
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = amount
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = extents
	p.direction = Vector3(1, 0.15, 0.3)
	p.spread = 180.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.08
	p.initial_velocity_max = 0.25
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.6
	var ramp := Gradient.new()  # muncul dan hilang perlahan
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	ramp.colors = PackedColorArray([Color(0.62, 0.6, 0.56, 0.0), Color(0.62, 0.6, 0.56, 0.16), Color(0.62, 0.6, 0.56, 0.16), Color(0.62, 0.6, 0.56, 0.0)])
	p.color_ramp = ramp
	p.emitting = false
	return p


## Peta gua yang berasap (kabut tipis melayang).
static func misty(map_id: String) -> bool:
	return map_id == Maps.GUA_GOBLIN


## Jumlah tetesan menurut kualitas grafis (0 hemat, 1 normal, 2 tinggi).
static func rain_amount(quality: int) -> int:
	return [150, 320, 450][clampi(quality, 0, 2)]


## Nyalakan/matikan hujan sesuai kekuatan hujan sekarang.
static func set_rain(p: CPUParticles3D, map_id: String) -> void:
	if p == null or not is_instance_valid(p):
		return
	p.emitting = langit_terbuka(map_id) and rain > 0.3
	var t := _terang_efek()
	(p.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("terang", t)
	var r := p.get_node_or_null("Riak") as CPUParticles3D
	if r != null:
		r.emitting = p.emitting
		if r.is_inside_tree():
			r.global_position.y = 0.035  # di permukaan tanah, walau pemancarnya di atas
		(r.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("terang", t)
