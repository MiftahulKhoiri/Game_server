extends Control
## Layar pertarungan REAL-TIME dengan cooldown (seperti game konsol).
## Semua hasil dihitung SERVER (docs/API.md): musuh menyerang sendiri tiap beberapa detik,
## pemain memilih Serang / Bertahan / Skill 1 / Skill 2 / Ramuan / Kabur. Layar ini hanya
## mengirim aksi, menghitung mundur cooldown dari waktu relatif server, dan menganimasikan
## kejadian (events) dari jawaban server.
## Arena 3D memenuhi layar (3.0.0): kamera sinematik di balik bahu pahlawan, mendekat saat jurus, mengikuti siapa yang menyerang.

const Sambung := preload("res://games/the_last_dragon_2/scripts/lokal/sambung.gd")
const WORLD_SCENE := "res://games/the_last_dragon_2/scenes/world3d.tscn"
const Models = preload("res://games/the_last_dragon_2/scripts/models.gd")
const WorldBuild = preload("res://games/the_last_dragon_2/scripts/world_build.gd")
const Heroes = preload("res://games/the_last_dragon_2/scripts/heroes.gd")
const Perf = preload("res://scripts/perf.gd")
const HeroFx = preload("res://games/the_last_dragon_2/scripts/hero_fx.gd")
const Mutu = preload("res://games/the_last_dragon_2/scripts/visual/mutu.gd")
const Muat = preload("res://games/the_last_dragon_2/scripts/visual/muat.gd")
const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")
const Maps = preload("res://games/the_last_dragon_2/scripts/maps.gd")
const Monster = preload("res://games/the_last_dragon_2/scripts/visual/monster.gd")
const Atmosphere = preload("res://games/the_last_dragon_2/scripts/atmosphere.gd")
const POTION_ID := "ramuan"
const MAX_LOG_LINES := 4
const SAFE_STEPS_AFTER_BATTLE := 3
const SYNC_LATE_MS := 80      # lewat sekian ms dari jadwal serangan musuh -> minta sinkron
const POLL_MS := 4000         # sinkron berkala bila tidak ada kabar
const EVENT_STAGGER := 0.32   # jeda animasi antar kejadian dalam satu jawaban
const READY_SLACK_MS := 150   # toleransi tombol ditekan sedikit sebelum cooldown habis
const HERO_X := -1.0          # posisi dasar ksatria dan musuh di arena (sumbu x)
const ENEMY_X := 1.0
const CHEST_Y := 0.72          # tinggi dada: tempat percikan muncul
const LUNGE_MS := 0.12        # waktu penyerang maju sampai kena; efek kena menunggu sebentar

## Tombol utama: aksi -> [judul, subjudul].
const MAIN_ACTIONS := [
	["attack", "Serang", ""],
	["defend", "Bertahan", ""],
	["skill1", "Skill 1", ""],   # subjudul = nama skill pahlawan (lihat _skill_name)
	["skill2", "Skill 2", ""],
]

## Biaya energi jurus (sama dengan Skill1Energy / Skill2Energy di internal/game/energy.go).
const SKILL_ENERGY := {"skill1": 20, "skill2": 25}

var _enemy_id := ""
var _hero_rig: Node3D
var _enemy_rig: Node3D
var _enemy_name: Label
var _enemy_bar: ProgressBar
var _telegraph: ProgressBar
var _enemy_view: SubViewportContainer
var _fx: Control
var _flash: ColorRect          # kilat layar (merah saat pemain kena)
var _vp: SubViewport           # dunia 3D arena (tempat percikan ditambahkan)
var _cam: Camera3D             # kamera arena (digetarkan saat kena)
var _log: Label
var _panggung: Node3D          # tempat efek ditambahkan di dunia arena
var _ex := ENEMY_X             # letak musuh (musuh besar mundur supaya tidak bertumpuk)
var _tinggi := 1.0             # tinggi badan musuh
var _cam_t := 0.0
var _cam_fokus := 0.0          # -1 pahlawan .. +1 musuh, kembali ke 0
var _cam_maju := 0.0           # 0..1 mendekat (jurus, kritis)
var _cam_kini := Transform3D.IDENTITY
var _pop_n := 0
var _sudut_dasar := -22.0      # di ruangan lebih datar: arena dalam hanya berdinding di belakang
var _player_label: Label
var _player_bar: ProgressBar
var _player_energi: ProgressBar
var _energi_label: Label
var _buttons: Dictionary = {}  # aksi -> Button
var _controls: Control
var _btn_continue: Button
var _lines: Array[String] = []

var _busy := false            # ada permintaan ke server yang belum dijawab
var _pending := ""            # satu aksi yang menunggu giliran kirim
var _finished := false
var _result := ""

# Waktu (Time.get_ticks_msec) tempat kejadian dijadwalkan; diturunkan dari selisih relatif server.
var _enemy_at := 0
var _ally_at := 0           # serangan pendamping berikutnya (jam lokal, ms; 0 = tanpa pendamping)
var _ally_rigs: Dictionary = {}  # id pahlawan -> model pendamping di arena
var _enemy_iv := 2000
var _ready_at: Dictionary = {}
var _cd_max: Dictionary = {}
var _guard_until := 0
## Seruan bos cerita The Last Dragon di awal pertarungan (docs/STORY.md).
const BOSS_TAUNTS := {
	"raja_goblin": "Panglima Orc Batu: \"Batu Sihir milik tuanku tak akan kau sentuh, manusia!\"",
	"aldragor": "Aldragor meraung! Matanya gelap oleh sihir Malzareth. Kalahkan dia tanpa membunuhnya!",
	"malzareth": "Malzareth: \"Semua makhluk tunduk kepadaku! Goblin, Orc, binatang, bahkan naga terakhir! Kau tidak akan mengubah apa pun!\"",
}
var _shield_until := 0
var _last_sync := 0
var _next_ask := 0


func _ready() -> void:
	if Session.battle.is_empty():
		# Tidak ada pertarungan (mis. dibuka langsung dari editor): kembali ke peta.
		get_tree().change_scene_to_file.call_deferred(WORLD_SCENE)
		return
	_enemy_id = str(Session.battle.get("enemy_id", ""))
	_build_ui()
	_read_view(Session.battle, Time.get_ticks_msec())
	_add_lines(["%s muncul!" % str(Session.battle.get("enemy_name", "Musuh"))])
	if BOSS_TAUNTS.has(_enemy_id):
		_add_lines([str(BOSS_TAUNTS[_enemy_id])])
	_refresh()
	_ask("")  # selaraskan jam dengan server sebelum musuh menyerang


# --- komunikasi dengan server ---

func _on_action(action: String) -> void:
	if _finished:
		return
	if _cooldown_left(action) > READY_SLACK_MS:
		return  # belum siap; tombol sudah tampak mati
	if SKILL_ENERGY.has(action) and Session.energy() < int(SKILL_ENERGY[action]):
		return  # energi kurang; tombol sudah tampak mati
	if action == "potion" and (_potion_count() <= 0 or int(Session.player.state.hp) >= int(Session.player.state.max_hp)):
		return
	if _busy:
		_pending = action
		return
	# Cooldown langsung terasa; jawaban server menyetel ulang nilai persisnya.
	_ready_at[action] = Time.get_ticks_msec() + int(_cd_max.get(action, 1000))
	_ask(action)


## Kirim aksi (atau sinkron bila action kosong) dan terapkan jawabannya.
func _ask(action: String) -> void:
	_busy = true
	_next_ask = Time.get_ticks_msec() + 300
	var res: Dictionary
	if action == "":
		res = await Sambung.api().battle_get()
	else:
		res = await Sambung.api().battle_action(action)
	if not is_inside_tree():
		return
	_busy = false
	_apply(res)
	if _pending != "" and not _finished:
		var next := _pending
		_pending = ""
		_on_action(next)


func _apply(res: Dictionary) -> void:
	var now := Time.get_ticks_msec()
	_last_sync = now
	if not res.ok:
		var msg := str(res.error)
		# "belum siap" hanya berarti jam kita meleset sedikit: cukup selaraskan lagi.
		if msg.find("belum siap") < 0:
			_add_lines([msg])
		_next_ask = now + 150
		_refresh()
		return

	var data: Dictionary = res.data
	var status := str(data.get("status", "ongoing"))
	# Jika kalah, server memulangkan pemain ke desa: posisi ikut diambil dari server.
	Session.merge_server_player(data.player, status == "lost")
	var next_battle: Variant = data.get("battle")
	Session.battle = next_battle if next_battle is Dictionary else {}
	if not Session.battle.is_empty():
		_read_view(Session.battle, now)

	var lines: Array[String] = []
	for line in data.get("log", []):
		lines.append(str(line))
	_add_lines(lines)
	_play_events(data.get("events", []))
	if status != "ongoing":
		_finish(status)
	_refresh()


## Ubah tampilan relatif server menjadi jadwal di jam lokal.
func _read_view(v: Dictionary, now: int) -> void:
	_enemy_at = now + int(v.get("enemy_next_ms", 2000))
	_ally_at = now + int(v.get("ally_next_ms", 2400)) if not _ally_rigs.is_empty() else 0
	_enemy_iv = maxi(1, int(v.get("enemy_interval_ms", 2000)))
	var left: Dictionary = v.get("cooldowns", {})
	for a: String in left:
		_ready_at[a] = now + int(left[a])
	_cd_max = v.get("cooldown_max", _cd_max)
	_guard_until = now + int(v.get("guard_ms", 0))
	_shield_until = now + int(v.get("shield_ms", 0))


func _cooldown_left(action: String) -> int:
	return maxi(0, int(_ready_at.get(action, 0)) - Time.get_ticks_msec())


## Kamera sinematik: sudut tiga perempat dari balik bahu pahlawan, bergeser pelan, condong ke penyerang, mendekat saat jurus.
func _gerak_kamera(delta: float) -> void:
	if _cam == null or not is_instance_valid(_cam):
		return
	_cam_t += delta
	_cam_fokus = move_toward(_cam_fokus, 0.0, delta * 1.1)
	_cam_maju = move_toward(_cam_maju, 0.0, delta * 1.3)
	var besar := clampf((_tinggi - 0.9) / 1.9, 0.0, 1.0)
	var lihat := Vector3(lerpf(0.16, 0.75, besar) + _cam_fokus * 0.30, lerpf(0.50, 1.02, besar), 0.0)
	var sudut := deg_to_rad(_sudut_dasar + sin(_cam_t * 0.17) * (2.0 if _sudut_dasar == 0.0 else 5.0) + _cam_fokus * 7.0)
	var jarak := lerpf(3.75, 6.6, besar) * maxf(1.0, _tinggi / 2.8) * (1.0 - 0.17 * smoothstep(0.0, 1.0, _cam_maju))
	var mata := lihat + Vector3(sin(sudut) * jarak, lerpf(0.42, 0.30, besar) + sin(_cam_t * 0.23) * 0.05, cos(sudut) * jarak)
	var mau := Transform3D(Basis.looking_at(lihat - mata), mata)
	_cam_kini = mau if _cam_kini == Transform3D.IDENTITY else _cam_kini.interpolate_with(mau, minf(1.0, delta * 5.0))
	_cam.transform = _cam_kini


func _process(delta: float) -> void:
	_gerak_kamera(delta)
	if _finished or _enemy_bar == null:
		return
	var now := Time.get_ticks_msec()
	var until_hit := _enemy_at - now
	_telegraph.value = clampf(1.0 - float(until_hit) / float(_enemy_iv), 0.0, 1.0)
	# Saat musuh jatuh tempo menyerang (atau lama tak ada kabar): tanya server.
	var ally_due := _ally_at > 0 and now - _ally_at > SYNC_LATE_MS
	if not _busy and now >= _next_ask and (until_hit < -SYNC_LATE_MS or ally_due or now - _last_sync > POLL_MS):
		_ask("")
	_update_buttons(now)


# --- animasi ---

func _play(rig: Node3D, method: String) -> void:
	if rig != null and is_instance_valid(rig) and rig.has_method(method):
		rig.call(method)


func _play_events(events: Array) -> void:
	for i in events.size():
		if i == 0:
			_play_event(events[i])
		else:
			get_tree().create_timer(EVENT_STAGGER * i).timeout.connect(_play_event.bind(events[i]))


## Satu kejadian dari server: siapa menyerang, siapa kena, berapa banyak.
func _play_event(e: Dictionary) -> void:
	if not is_inside_tree():
		return
	var kind := str(e.get("kind", ""))
	var dmg := int(e.get("dmg", 0))
	var heal := int(e.get("heal", 0))
	if str(e.get("who", "")) == "ally" and kind == "heal":  # Penyihir menyembuhkan (v0.78.0)
		var healer: Node3D = _ally_rigs.get(str(e.get("hero", "")))
		if healer != null:
			_play(healer, "play_attack")
		HeroFx.magic_circle(_panggung, _kaki(true), Color("8fe08f"), 0.9, 0.8)
		_pop("+%d" % heal, Color("7be06b"), true, 34)
		return
	if str(e.get("who", "")) == "enemy" and (kind == "phase" or kind == "retreat"):  # AI hybrid (v0.78.0)
		if kind == "phase":
			_screen_flash(Color(1.0, 0.35, 0.2, 0.18))
			_shake(0.08)
			_sorot(1.0, 1.0)
			HeroFx.ring(_panggung, _kaki(false), Color("ff4a2a"), 3.0, 0.7)
			_pop("%s!" % str(e.get("skill", "Fase baru")), Color("ff5a5a"), false, 50)
		else:
			_lunge(_enemy_rig, _ex, 0.4)
			_pop("MUNDUR!", Color("9fd0ff"), false, 44)
		return
	if str(e.get("who", "")) == "ally":
		var rig: Node3D = _ally_rigs.get(str(e.get("hero", "")))
		if rig != null:
			_play(rig, "play_attack")
			_lunge(rig, float(rig.get_meta("bx", rig.position.x)), 0.5)
		_after(LUNGE_MS, func() -> void:
			_play(_enemy_rig, "play_hurt")
			if str(e.get("hero", "")) == "ametis":
				HeroFx.pecahan(_panggung, _enemy_pos(), HeroFx.UNGU, 10)
				HeroFx.kilat_kena(_panggung, _enemy_pos(), HeroFx.UNGU, 0.9)
			else:
				_burst(_enemy_pos(), Color("ffe2a8"), 8, 3.0))
		if str(e.get("hero", "")) == "ametis" and rig != null:
			HeroFx.bolt(_panggung, rig.position + Vector3(0.2, 0.8, 0), _enemy_pos(), HeroFx.UNGU, "kristal")
		_pop("-%d" % dmg, Color("9fd8ff"), false, 30)
		return
	if str(e.get("who", "")) == "player":
		match kind:
			"attack", "crit", "skill1", "combo":
				_play(_hero_rig, "play_attack")
				_lunge(_hero_rig, HERO_X, 0.55)
				# Efek kena muncul saat pukulan mendarat: tebasan, kilat, percikan, getar.
				var hero_id := str(Heroes.current().id)
				var hit_color := Color("fff0cf")
				var burst := 8
				var power := 0.022
				if kind == "skill1":
					hit_color = HeroFx.UNGU if hero_id == "ametis" else Color("ff9a3c")
					burst = 18
					power = 0.075
					_sorot(0.55, 1.0)
				elif kind == "crit":
					hit_color = Color("ffc84a")
					burst = 18
					power = 0.07
					_sorot(0.4, 0.8)
				elif kind == "combo":
					hit_color = Color("ffb0d8")
					burst = 18
					power = 0.06
					_sorot(0.3, 0.6)
				if kind != "skill1" and str(Heroes.current().get("style", "")) not in ["busur", "sihir"]:
					HeroFx.swoosh(_panggung, _kaki(true) + Vector3(0.45, 0.72, 0), PI / 2.0, 1.9, hit_color, [0.7, -0.6, 0.25][_pop_n % 3])
				elif kind != "skill1":
					var jenis := "panah" if str(Heroes.current().get("style", "")) == "busur" else ("kristal" if hero_id == "ametis" else "sihir")
					HeroFx.bolt(_panggung, _hero_pos() + Vector3(0.3, 0, 0), _enemy_pos(), Color("f2e6c8") if jenis == "panah" else HeroFx.UNGU, jenis)
				_after(LUNGE_MS, func() -> void:
					_play(_enemy_rig, "play_hurt")
					_flash_rig(_enemy_rig, hit_color)
					if kind == "skill1":
						HeroFx.jurus(_panggung, hero_id, "skill1", _kaki(true), _kaki(false), _tinggi)
					else:
						HeroFx.kilat_kena(_panggung, _enemy_pos(), hit_color, 0.8 if kind == "attack" else 1.4)
					_burst(_enemy_pos(), hit_color, burst, 3.5)
					if Session.fx_blood:  # percikan tambahan (Pengaturan)
						HeroFx.blood(_panggung, _enemy_pos(), 6 if kind == "attack" else 12)
					_shake(power))
				if kind == "skill1":
					_pop("%s! -%d" % [_skill_name("skill1"), dmg], Color("ff9a3c"), false, 44)
				elif kind == "crit":
					_pop("KRITIS -%d" % dmg, Color("ffd23c"), false, 44)
				elif kind == "combo":
					_pop("KOMBO -%d" % dmg, Color("ff6ad5"), false, 46)
				else:
					_pop("-%d" % dmg, Color("ffffff"), false, 38)
			"guard":
				HeroFx.kubah(_panggung, _kaki(true), Color("8fc4ff"), 0.8, 0.7)
				_pop("Bertahan", Color("6ec6ff"), true, 36)
			"dodge":
				_lunge(_hero_rig, HERO_X, -0.45)
				HeroFx.debu(_panggung, _kaki(true), Color("9c8a6c"), 6)
				_pop("Menghindar", Color("f2e6c8"), true, 36)
			"skill2":
				_sorot(-0.8, 0.8)
				HeroFx.jurus(_panggung, str(Heroes.current().id), "skill2", _kaki(true), _kaki(false), _tinggi)
				_pop("%s  +%d HP" % [_skill_name("skill2"), heal], Color("a8e08a"), true, 38)
			"potion":
				HeroFx.kilau(_panggung, _kaki(true), Color("a8e88a"), 18, 0.5, 1.0)
				_pop("+%d HP" % heal, Color("7be06b"), true, 38)
	else:
		_play(_enemy_rig, "play_attack")
		_lunge(_enemy_rig, _ex, -0.55)
		_sorot(-0.45, 0.25)
		match str(e.get("tactic", "")):  # taktik AI musuh (v0.78.0)
			"heavy", "area", "ranged":
				_after(LUNGE_MS, func() -> void:
					HeroFx.ring(_panggung, _kaki(true), Color("ff8a3c"), 1.8, 0.45)
					_shake(0.06))
				if str(e.get("tactic", "")) == "ranged" and _naga():
					HeroFx.fire_breath(_panggung, Vector3(_ex - 0.5, _tinggi * 0.62, 0), _hero_pos())
				elif _enemy_id == "malzareth":
					HeroFx.bolt(_panggung, Vector3(_ex - 0.3, _tinggi * 0.7, 0), _hero_pos(), Color("8a3cff"), "sihir_besar")
			"ambush":
				_pop("SERGAP!", Color("ffb36b"), false, 44)
		if str(e.get("skill", "")) != "":  # kemampuan khusus musuh (roadmap no. 85-86)
			_pop("%s!" % str(e.skill), Color("ff9a3c"), false, 46)
			if int(e.get("heal", 0)) > 0:
				_pop("+%d HP" % int(e.heal), Color("7be06b"), false, 36)
		match kind:
			"miss":
				_pop("MELESET!", Color("f2e6c8"), true, 48)
			"perfect":
				_after(LUNGE_MS, func() -> void:
					_burst(_hero_pos() + Vector3(0.3, 0, 0), Color("ffe2a0"), 20, 4.0)
					HeroFx.kilat_kena(_panggung, _hero_pos() + Vector3(0.35, 0.1, 0), Color("bfe8ff"), 1.8)
					_screen_flash(Color(0.8, 0.94, 1.0, 0.14))
					_shake(0.04))
				_pop("TANGKIS!", Color("6ef0ff"), true, 48)
			"guard":
				_play(_hero_rig, "play_hurt")
				_after(LUNGE_MS, func() -> void:
					_flash_rig(_hero_rig, Color("6ec6ff"))
					_burst(_hero_pos() + Vector3(0.3, 0, 0), Color("ffe2a0"), 10, 2.8)
					_shake(0.03))
				_pop("Ditahan -%d" % dmg, Color("6ec6ff"), true, 38)
			"shield":
				_play(_hero_rig, "play_hurt")
				_after(LUNGE_MS, func() -> void:
					_flash_rig(_hero_rig, Color("ffe08a"))
					HeroFx.kubah(_panggung, _kaki(true), Color("ffd27a"), 0.85, 0.6)
					_shake(0.03))
				_pop("Perisai -%d" % dmg, Color("ffe08a"), true, 38)
			_:
				_play(_hero_rig, "play_hurt")
				# Makin besar kerusakan (dibanding HP maksimum), makin kuat getarannya.
				var share := clampf(float(dmg) / maxf(1.0, float(Session.player.state.max_hp)), 0.0, 1.0)
				_after(LUNGE_MS, func() -> void:
					_flash_rig(_hero_rig, Color("ff5a40"))
					HeroFx.kilat_kena(_panggung, _hero_pos(), Color("ff9a5a"), 0.8 + share * 2.0)
					_burst(_hero_pos(), Color("ffb070"), 8 + int(share * 18.0), 3.2)
					_screen_flash(Color(0.75, 0.05, 0.03, 0.10 + share * 0.26))
					_shake(0.04 + share * 0.12))
				_pop("-%d" % dmg, Color("ff5c5c"), true, 44)


# --- efek kena ---

func _hero_pos() -> Vector3:
	return Vector3(HERO_X, CHEST_Y, 0)


func _enemy_pos() -> Vector3:
	return Vector3(_ex - minf(0.5, _tinggi * 0.14), clampf(_tinggi * 0.55, 0.45, 1.6), 0)


## Titik di tanah: kaki pahlawan / musuh.
func _kaki(hero: bool) -> Vector3:
	return Vector3(HERO_X if hero else _ex, 0.03, 0)


## Tinggi musuh diukur dari tulang paling atas (model bertanduk/bersayap bisa jauh lebih tinggi dari datanya).
func _ukur_musuh() -> void:
	if _enemy_rig == null or not is_instance_valid(_enemy_rig):
		return
	var y := 0.0
	for n in _enemy_rig.find_children("*", "Skeleton3D", true, false):
		var sk := n as Skeleton3D
		for b in sk.get_bone_count():
			y = maxf(y, (sk.global_transform * sk.get_bone_global_pose(b)).origin.y)
	if y * 1.06 > _tinggi:
		_tinggi = minf(y * 1.22, 4.5)
		_ex = ENEMY_X + clampf((_tinggi - 1.2) * 0.38, 0.0, 1.3)
		_enemy_rig.position.x = _ex


func _naga() -> bool:
	return _enemy_id == "aldragor" or _enemy_id.begins_with("naga") or _enemy_id.begins_with("ogre_gunung")


## Kamera condong ke `fokus` (-1 pahlawan .. 1 musuh) dan mendekat.
func _sorot(fokus: float, maju: float) -> void:
	_cam_fokus = fokus
	_cam_maju = maxf(_cam_maju, maju)


## Jalankan fn setelah detik `seconds` (aman bila layar sudah ditutup).
func _after(seconds: float, fn: Callable) -> void:
	get_tree().create_timer(seconds).timeout.connect(func() -> void:
		if is_inside_tree():
			fn.call())


## Penyerang maju sebentar lalu kembali ke tempat semula.
func _lunge(rig: Node3D, base_x: float, toward: float) -> void:
	if rig == null or not is_instance_valid(rig):
		return
	var tween := create_tween()
	tween.tween_property(rig, "position:x", base_x + toward, LUNGE_MS).set_ease(Tween.EASE_OUT)
	tween.tween_property(rig, "position:x", base_x, 0.22).set_ease(Tween.EASE_IN_OUT)


static var _tepi: Shader = null


## Kilat kena pukul: hanya tepi siluet yang menyala, badan tetap terlihat bahannya.
static func _shader_tepi() -> Shader:
	if _tepi == null:
		_tepi = Shader.new()
		_tepi.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform vec4 warna : source_color = vec4(1.0);
void fragment() {
	float f = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0);
	ALBEDO = warna.rgb;
	ALPHA = f * 0.75;
}
"""
	return _tepi


## Kilatan warna sesaat di tepi model (lapisan di atas bahan aslinya).
func _flash_rig(rig: Node3D, color: Color) -> void:
	if rig == null or not is_instance_valid(rig):
		return
	var mat := ShaderMaterial.new()
	mat.shader = _shader_tepi()
	mat.set_shader_parameter("warna", color)
	var meshes := rig.find_children("*", "MeshInstance3D", true, false)
	for m: Node in meshes:
		(m as MeshInstance3D).material_overlay = mat
	_after(0.13, func() -> void:
		for m: Node in meshes:
			if is_instance_valid(m):
				(m as MeshInstance3D).material_overlay = null)


## Percikan sekali ledak di titik `at` (dunia arena).
func _burst(at: Vector3, color: Color, amount: int, speed: float) -> void:
	if _panggung != null and is_instance_valid(_panggung):
		HeroFx.burst(_panggung, at, color, amount, speed)


## Getar kamera arena; power 0.03 ringan, 0.12 kuat.
func _shake(power: float) -> void:
	if _cam == null or not is_instance_valid(_cam):
		return
	var tween := create_tween()
	for i in 7:  # ayunan bergantian arah yang mereda, bukan lompatan acak
		var k := power * pow(1.0 - float(i) / 7.0, 1.6) * (1.0 if i % 2 == 0 else -1.0)
		tween.tween_property(_cam, "h_offset", k * 0.8, 0.045).set_trans(Tween.TRANS_SINE)
		tween.parallel().tween_property(_cam, "v_offset", k * (0.6 if i % 3 == 0 else -0.5), 0.045).set_trans(Tween.TRANS_SINE)
	tween.tween_property(_cam, "h_offset", 0.0, 0.05)
	tween.parallel().tween_property(_cam, "v_offset", 0.0, 0.05)


## Kilat warna di seluruh layar yang memudar.
func _screen_flash(color: Color) -> void:
	if _flash == null:
		return
	_flash.color = color
	var tween := _flash.create_tween()
	tween.tween_property(_flash, "color:a", 0.0, 0.3)


## Tulisan melayang di atas kepala pahlawan (hero=true) atau musuh; angka kerusakan membesar sekejap lalu naik dan memudar.
## Tulisan beruntun digeser selang-seling supaya tidak bertumpuk.
func _pop(text: String, color: Color, hero: bool, size: int) -> void:
	if _enemy_view == null or _cam == null:
		return
	_pop_n += 1
	var angka := text.begins_with("-") or text.begins_with("+")
	var label := _make_label(text, int(size * (1.0 if angka else 0.82)))
	label.add_theme_font_override("font", Tema.huruf_tebal() if angka else Tema.huruf_judul())
	label.add_theme_color_override("font_color", color.lerp(Color.WHITE, 0.18))
	label.add_theme_color_override("font_outline_color", Color(0.07, 0.03, 0.02, 0.95))
	label.add_theme_constant_override("outline_size", 9)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.add_child(label)
	label.reset_size()
	var kepala := Vector3(HERO_X, 1.12, 0) if hero else Vector3(_ex, clampf(_tinggi, 0.7, 1.7) + 0.08, 0)
	var layar := _enemy_view.global_position + _cam.unproject_position(kepala)
	var sela := Vector2([0.0, 46.0, -46.0][_pop_n % 3], [0.0, -34.0, -17.0][_pop_n % 3])
	var at := layar + sela - label.size * 0.5
	var vs := get_viewport_rect().size
	at.x = clampf(at.x, 12.0, vs.x - label.size.x - 12.0)
	at.y = clampf(at.y, 184.0, vs.y * 0.62)  # tulisan naik 62: tetap di bawah bilah nyawa musuh
	label.global_position = at
	label.pivot_offset = label.size * 0.5
	label.scale = Vector2.ONE * 0.5
	var tween := label.create_tween()
	tween.tween_property(label, "scale", Vector2.ONE * 1.22, 0.09).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "scale", Vector2.ONE, 0.11)
	tween.parallel().tween_property(label, "global_position:y", at.y - 62.0, 0.95).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.45).set_delay(0.5)
	tween.tween_callback(label.queue_free)


func _finish(status: String) -> void:
	_finished = true
	_result = status
	Session.safe_steps = SAFE_STEPS_AFTER_BATTLE
	_controls.visible = false
	_telegraph.visible = false
	_btn_continue.visible = true
	_btn_continue.text = "Kembali ke desa" if status == "lost" else "Lanjut"
	if status == "won":
		_play(_enemy_rig, "play_die")
		_burst(_enemy_pos(), Color("ffd23c"), 24, 4.0)
		HeroFx.ring(_panggung, _kaki(false), Color("ffd27a"), 2.6, 0.7)
		HeroFx.debu(_panggung, _kaki(false), Color("9c8a6c"), 10, 0.6, 1.0)
		_sorot(0.6, 1.0)
		_shake(0.08)
	elif status == "lost":
		_play(_hero_rig, "play_die")
		HeroFx.debu(_panggung, _kaki(true), Color("9c8a6c"), 10, 0.6, 0.9)
		_screen_flash(Color(0.6, 0.0, 0.0, 0.35))


func _on_continue() -> void:
	Muat.ke_dunia(get_tree())


# --- tampilan ---

func _add_lines(lines: Array[String]) -> void:
	_lines.append_array(lines)
	while _lines.size() > MAX_LOG_LINES:
		_lines.pop_front()
	if _log:
		_log.text = "\n".join(_lines)


func _refresh() -> void:
	var b: Dictionary = Session.battle
	if not b.is_empty():
		_enemy_name.text = str(b.get("enemy_name", ""))
		_enemy_bar.max_value = int(b.get("enemy_max_hp", 1))
		_enemy_bar.value = int(b.get("enemy_hp", 0))
	elif _finished:
		_enemy_bar.value = 0 if _result == "won" else _enemy_bar.value

	var st: Dictionary = Session.player.state
	_player_label.text = "%s   Lv %d      HP %d/%d" % [Session.player.name, st.level, st.hp, st.max_hp]
	_player_energi.max_value = Session.MAX_ENERGY
	_player_energi.value = Session.energy()
	_energi_label.text = "Energi %d/%d" % [Session.energy(), Session.MAX_ENERGY]
	_player_bar.max_value = int(st.max_hp)
	_player_bar.value = int(st.hp)
	_update_buttons(Time.get_ticks_msec())


func _update_buttons(now: int) -> void:
	if _buttons.is_empty():
		return
	for entry: Array in MAIN_ACTIONS:
		var action := str(entry[0])
		var button := _buttons[action] as Button
		var left := _cooldown_left(action)
		var sub := _skill_name(action) if str(entry[2]) == "" and action.begins_with("skill") else str(entry[2])
		if left > READY_SLACK_MS:
			sub = "%.1f d" % (left / 1000.0)
		elif action == "defend" and now < _guard_until:
			sub = "Menahan!"
		elif action == "skill2" and now < _shield_until:
			sub = "Perisai aktif"
		var no_energy: bool = SKILL_ENERGY.has(action) and Session.energy() < int(SKILL_ENERGY[action])
		if no_energy and left <= READY_SLACK_MS:
			sub = "Energi kurang"
		button.text = str(entry[1]) if sub == "" else "%s\n%s" % [entry[1], sub]
		button.disabled = left > READY_SLACK_MS or no_energy
	var potions := _potion_count()
	var potion_button := _buttons["potion"] as Button
	var potion_left := _cooldown_left("potion")
	potion_button.text = "Ramuan (%d)" % potions if potion_left <= READY_SLACK_MS else "Ramuan %.1f d" % (potion_left / 1000.0)
	potion_button.disabled = potions <= 0 or int(Session.player.state.hp) >= int(Session.player.state.max_hp) or potion_left > READY_SLACK_MS
	var dodge_button := _buttons["dodge"] as Button
	var dodge_left := _cooldown_left("dodge")
	dodge_button.text = "Hindar" if dodge_left <= READY_SLACK_MS else "Hindar %.1f d" % (dodge_left / 1000.0)
	dodge_button.disabled = dodge_left > READY_SLACK_MS
	var flee_button := _buttons["flee"] as Button
	var flee_left := _cooldown_left("flee")
	flee_button.text = "Kabur" if flee_left <= READY_SLACK_MS else "Kabur %.1f d" % (flee_left / 1000.0)
	flee_button.disabled = flee_left > READY_SLACK_MS


func _skill_name(action: String) -> String:
	return str(Heroes.current().get(action, ""))


func _potion_count() -> int:
	for item: Dictionary in Session.player.state.inventory:
		if item.id == POTION_ID:
			return int(item.qty)
	return 0


func _build_ui() -> void:
	theme = Tema.tema()
	_enemy_view = _build_arena()
	add_child(_enemy_view)
	_enemy_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Bingkai gelap lembut di tepi layar: pandangan terkumpul ke tengah dan tulisan tetap terbaca.
	var tepi := TextureRect.new()
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.04), Color(0, 0, 0, 0.62)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.45)
	gt.fill_to = Vector2(1.08, 0.95)
	tepi.texture = gt
	tepi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tepi.stretch_mode = TextureRect.STRETCH_SCALE
	tepi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tepi)
	tepi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Tengah atas: nama musuh, bar nyawa, dan penunjuk waktu serangan berikutnya (penuh = musuh menyerang).
	var atas := VBoxContainer.new()
	atas.add_theme_constant_override("separation", 3)
	atas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(atas)
	atas.anchor_left = 0.5
	atas.anchor_right = 0.5
	atas.offset_left = -290
	atas.offset_right = 290
	atas.offset_top = 12
	_enemy_name = Tema.judul(_make_label("", 27), Tema.EMAS_TERANG)
	_enemy_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	atas.add_child(_enemy_name)
	_enemy_bar = _make_bar(Color("c23a2c"), 24)
	atas.add_child(_enemy_bar)
	_telegraph = _make_bar(Color("eba33a"), 11)
	_telegraph.max_value = 1.0
	_telegraph.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_telegraph.custom_minimum_size.x = 380
	atas.add_child(_telegraph)

	# Kiri bawah: catatan pertarungan dan keadaan pemain.
	var kiri := VBoxContainer.new()
	kiri.add_theme_constant_override("separation", 6)
	kiri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kiri.alignment = BoxContainer.ALIGNMENT_END
	add_child(kiri)
	kiri.anchor_top = 1.0
	kiri.anchor_bottom = 1.0
	kiri.offset_left = 24
	kiri.offset_right = 24 + 400
	kiri.offset_top = -300
	kiri.offset_bottom = -18
	_log = _make_label("", 20)
	_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_log.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_log.add_theme_constant_override("outline_size", 5)
	kiri.add_child(_log)
	var papan := PanelContainer.new()
	papan.add_theme_stylebox_override("panel", Tema.kotak("panel_kecil"))
	kiri.add_child(papan)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation", 4)
	papan.add_child(isi)
	_player_label = _make_label("", 20)
	_player_label.add_theme_font_override("font", Tema.huruf_tebal())
	isi.add_child(_player_label)
	_player_bar = _make_bar(Color("6da343"), 22)
	isi.add_child(_player_bar)
	_player_energi = _make_bar(Color("e2a52a"), 16)
	isi.add_child(_player_energi)
	_energi_label = _make_label("", 17)
	_energi_label.add_theme_color_override("font_color", Tema.REDUP)
	isi.add_child(_energi_label)

	# Kanan bawah: tombol aksi.
	var kanan := VBoxContainer.new()
	kanan.alignment = BoxContainer.ALIGNMENT_END
	kanan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kanan)
	kanan.anchor_left = 1.0
	kanan.anchor_right = 1.0
	kanan.anchor_top = 1.0
	kanan.anchor_bottom = 1.0
	kanan.offset_left = -24 - 430
	kanan.offset_right = -24
	kanan.offset_top = -330
	kanan.offset_bottom = -18
	_controls = VBoxContainer.new()
	_controls.add_theme_constant_override("separation", 8)
	_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kanan.add_child(_controls)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_controls.add_child(grid)
	var gambar := {"attack": "tangan", "defend": "perisai", "skill1": "boost", "skill2": "bintang", "potion": "ramuan", "dodge": "kaki", "flee": "kabur"}
	for entry: Array in MAIN_ACTIONS:
		var button := _make_button(str(entry[1]), 21, 82)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.x = 205
		button.icon = Tema.ikon(gambar[entry[0]])
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_on_action.bind(str(entry[0])))
		grid.add_child(button)
		_buttons[str(entry[0])] = button
	Tema.utama(_buttons["attack"])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_controls.add_child(row)
	for entry: Array in [["potion", "Ramuan"], ["dodge", "Hindar"], ["flee", "Kabur"]]:
		var small := _make_button(str(entry[1]), 18, 60)
		small.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		small.icon = Tema.ikon(gambar[entry[0]])
		small.add_theme_constant_override("icon_max_width", 24)
		small.add_theme_constant_override("h_separation", 5)
		small.pressed.connect(_on_action.bind(str(entry[0])))
		row.add_child(small)
		_buttons[str(entry[0])] = small
	_btn_continue = _make_button("Lanjut", 28, 84)
	_btn_continue.visible = false
	Tema.utama(_btn_continue)
	_btn_continue.pressed.connect(_on_continue)
	kanan.add_child(_btn_continue)

	# Lapisan teks melayang (angka kerusakan) di atas segalanya.
	_fx = Control.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx)
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash = ColorRect.new()
	_flash.color = Color(1, 0, 0, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.add_child(_flash)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Arena 3D di dalam SubViewport layar penuh: pahlawan di kiri, musuh di kanan.
func _build_arena() -> SubViewportContainer:
	var holder := SubViewportContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.stretch = true
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.size = Vector2i(1280, 720)
	vp.scaling_3d_scale = Mutu.skala()
	vp.msaa_3d = Viewport.MSAA_2X if Session.quality >= 2 else Viewport.MSAA_DISABLED
	holder.add_child(vp)

	# Arena mengikuti peta tempat pertarungan terjadi: hutan, desa, gunung batu, atau gua.
	var map_id := str(Session.player.state.get("map", "desa_awal"))
	var we := WorldEnvironment.new()
	we.environment = WorldBuild.environment_for(map_id)
	Atmosphere.redam(we.environment, map_id)
	vp.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-48), deg_to_rad(-30), 0)
	sun.light_energy = WorldBuild.light_energy_for(map_id) + 0.15
	sun.light_color = WorldBuild.light_color_for(map_id)
	sun.shadow_enabled = Session.quality >= 1 and Mutu.hemat < 2
	sun.directional_shadow_max_distance = 14.0
	vp.add_child(sun)
	# Waktu dan cuaca dunia berlaku juga di arena (kecuali gua).
	Atmosphere.apply(we.environment, sun, Atmosphere.capture(we.environment, sun), map_id)
	var rain_fx := Atmosphere.make_rain(Vector3(5, 0.2, 3), Atmosphere.rain_amount(Session.quality) / 2)
	rain_fx.position = Vector3(0, 6.5, 0)
	vp.add_child(rain_fx)
	Atmosphere.set_rain(rain_fx, map_id)

	vp.add_child(WorldBuild.build_arena(map_id))

	var cam := Camera3D.new()
	cam.fov = 40.0
	vp.add_child(cam)
	_panggung = Node3D.new()
	vp.add_child(_panggung)
	cam.current = true
	_vp = vp
	_cam = cam

	_hero_rig = Models.create(str(Heroes.current().id))
	Models.dress_current(_hero_rig)
	_hero_rig.position = Vector3(HERO_X, 0, 0)
	_hero_rig.rotation.y = PI / 2.0  # menghadap +x
	vp.add_child(_hero_rig)
	var slots := [Vector3(-0.75, 0, -0.70), Vector3(-1.35, 0, -0.15), Vector3(-0.20, 0, -1.55)]
	var party: Array = Session.player.get("state", {}).get("party", [])
	for i in mini(party.size(), slots.size()):
		var ally: Node3D = Models.create(str(party[i]))
		ally.position = Vector3(HERO_X, 0, 0) + (slots[i] as Vector3)
		ally.rotation.y = PI / 2.0
		ally.set_meta("bx", ally.position.x)
		vp.add_child(ally)
		_ally_rigs[str(party[i])] = ally
	# Pasukan prajurit biasa (tenda hijau): berbaris dua lapis di belakang pendamping.
	var sol_slots := [Vector3(-1.25, 0, -1.35), Vector3(-0.70, 0, -2.1), Vector3(-1.95, 0, -0.9), Vector3(-1.80, 0, -2.0), Vector3(-2.45, 0, -1.5)]
	var soldiers := Session.active_soldiers()
	for n in mini(soldiers, sol_slots.size()):
		var sold: Node3D = Models.create("prajurit")
		sold.position = Vector3(HERO_X, 0, 0) + (sol_slots[n] as Vector3)
		sold.rotation.y = PI / 2.0
		sold.set_meta("bx", sold.position.x)
		vp.add_child(sold)
		_ally_rigs["prajurit_%d" % (n + 1)] = sold
	_enemy_rig = Models.create(Models.skin(_enemy_id, map_id))
	var kulit: String = Models.skin(_enemy_id, map_id)
	_tinggi = Monster.tinggi(kulit, map_id) if Monster.ada(kulit) else float(Models.HEIGHTS.get(kulit, 1.1))
	_ex = ENEMY_X + clampf((_tinggi - 1.2) * 0.38, 0.0, 1.3)
	_enemy_rig.position = Vector3(_ex, 0, 0)
	if map_id == Maps.ISTANA or map_id == Maps.TAKHTA:
		_sudut_dasar = 0.0  # dinding arena istana hanya selebar layar
	elif not Atmosphere.langit_terbuka(map_id):
		_sudut_dasar = -10.0
	_enemy_rig.rotation.y = -PI / 2.0  # menghadap -x
	vp.add_child(_enemy_rig)
	_ukur_musuh.call_deferred()
	return holder


func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _make_bar(fill: Color, tinggi := 24) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, tinggi)
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := Tema.kotak("bar_isi").duplicate() as StyleBoxTexture
	style.modulate_color = fill
	style.set_expand_margin_all(-3.0)
	bar.add_theme_stylebox_override("fill", style)
	return bar


func _make_button(text: String, font_size: int, height: int) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", font_size)
	button.custom_minimum_size = Vector2(0, height)
	button.focus_mode = Control.FOCUS_NONE
	return button
