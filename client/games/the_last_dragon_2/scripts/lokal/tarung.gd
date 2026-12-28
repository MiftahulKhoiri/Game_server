extends RefCounted
## Pertarungan: terjemahan internal/game battle.go, ai.go, boss.go, tahap.go, adapt.go, party.go, enemy.go.
## `b` = Battle lengkap (bentuk.gd; soldier_hp null = belum diisi), `s` = State. Waktu dalam milidetik.

const K = preload("res://games/the_last_dragon_2/scripts/lokal/konst.gd")
const D = preload("res://games/the_last_dragon_2/scripts/lokal/data.gd")
const Bentuk = preload("res://games/the_last_dragon_2/scripts/lokal/bentuk.gd")
const Dasar = preload("res://games/the_last_dragon_2/scripts/lokal/dasar.gd")
const Gerak = preload("res://games/the_last_dragon_2/scripts/lokal/gerak.gd")
const Kisah = preload("res://games/the_last_dragon_2/scripts/lokal/kisah.gd")
const Aturan = preload("res://games/the_last_dragon_2/scripts/lokal/aturan.gd")


# --- memilih musuh (enemy.go) ---

static func _in_zone(e: Dictionary, map_id: String) -> bool:
	return e.Zones.is_empty() or map_id in e.Zones


static func pick_enemy(level: int, map_id: String, acak: RefCounted) -> Dictionary:
	var eligible := []
	var in_map := []
	for e: Dictionary in D.d.musuh:
		if e.Boss or not _in_zone(e, map_id) or not Dasar.time_allows(e, Dasar.unix):
			continue
		in_map.append(e)
		if e.MinLevel <= level:
			eligible.append(e)
	if not eligible.is_empty():
		return eligible[acak.intn(eligible.size())]
	if in_map.is_empty():
		for e: Dictionary in D.d.musuh:
			if not e.Boss and not e.Raid:
				in_map.append(e)
	var weakest: Dictionary = in_map[0]
	for e: Dictionary in in_map:
		if e.MinLevel < weakest.MinLevel:
			weakest = e
	return weakest


static func _pick_for(level: int, map_id: String, want: String, acak: RefCounted) -> Dictionary:
	var e: Variant = D.musuh.get(want)
	if e != null and not e.Boss and _in_zone(e, map_id) and Dasar.time_allows(e, Dasar.unix):
		if e.MinLevel <= level:
			return e
		var lowest := -1
		for x: Dictionary in D.d.musuh:
			if not x.Boss and _in_zone(x, map_id) and (lowest < 0 or x.MinLevel < lowest):
				lowest = x.MinLevel
		if e.MinLevel == lowest:
			return e
	return pick_enemy(level, map_id, acak)


# --- memulai pertarungan ---

static func _new_battle(s: Dictionary, e: Dictionary, now: int) -> Dictionary:
	var b := Bentuk.isi("Battle", null)
	b.soldier_hp = null
	b.enemy_id = e.ID
	b.enemy_name = e.Name
	b.enemy_hp = e.HP
	b.enemy_max_hp = e.HP
	b.round = 1
	b.next_enemy_ms = now + K.FirstHitDelayMs
	b.next_ally_ms = now + K.AllyFirstMs
	b.attack_ms = Dasar.cooldown(s, K.ActionAttack)
	b.night = Dasar.outdoors(s.map) and Dasar.is_night(Dasar.unix)
	return b


static func start_with(s: Dictionary, want: String, acak: RefCounted, now: int) -> Dictionary:
	var e := _pick_for(s.level, s.map, want, acak)
	var b := _new_battle(s, e, now)
	_strengthen(b, s, e)
	_adapt(b, s, e)
	return b


## Bos di petak pemain, atau bos wilayah ujian: [battle, galat].
static func start_boss(s: Dictionary, now: int) -> Array:
	for t: Dictionary in D.d.bos:
		if t.Map == s.map and t.X == s.x and t.Y == s.y:
			var err := Kisah.story_boss_allowed(s, t.EnemyID)
			if err != "":
				return [{}, err]
			return [_new_battle(s, D.musuh[t.EnemyID], now), ""]
	var r := Kisah.hutan_boss(s)
	if r[1] != "":
		return r
	return [_new_battle(s, r[0], now), ""]


static func start_hutan_boss(s: Dictionary, now: int) -> Array:
	var r := Kisah.hutan_boss(s)
	if r[1] != "":
		return r
	var e: Dictionary = r[0]
	var b := _new_battle(s, e, now)
	var t: Variant = D.ujian.get(s.map)
	if t != null and t.BossLevel > 0 and e.Boss:
		var gap := mini(K.BossLevelMax, maxi(0, s.level - t.BossLevel))
		if gap > 0:
			b.enemy_hp = e.HP * (100 + gap * K.BossLevelHP) / 100
			b.enemy_max_hp = b.enemy_hp
			b.atk_pct = 100 + gap * K.BossLevelAtk
	return [b, ""]


static func _map_pct(s: Dictionary, e: Dictionary) -> int:
	if e.Boss or e.Raid or not D.d.kuat_peta.has(s.map):
		return 100
	var h := 100
	if not e.Zones.is_empty():
		h = D.d.kuat_asal.get(e.Zones[0], 100)
	return maxi(100, D.d.kuat_peta[s.map] * 100 / h)


static func _strengthen(b: Dictionary, s: Dictionary, e: Dictionary) -> void:
	var mp := _map_pct(s, e)
	var t := 0
	if not e.Boss and not e.Raid and D.ujian.has(s.map):
		t = mini(Gerak.trial(s, s.map).wave, K.HutanWaves - 1) + 1
	if t == 0 and mp == 100:
		return
	var hp_pct := mp
	var atk_pct := 100 + (mp - 100) * 3 / 5
	var rew_pct := mp
	if t > 0:
		var gap := mini(K.TahapLevelMax, maxi(0, s.level - e.MinLevel))
		hp_pct = hp_pct * D.d.tahap_hp[t - 1] / 100 * (100 + gap * K.TahapLevelHP) / 100
		atk_pct = atk_pct * D.d.tahap_atk[t - 1] / 100 * (100 + gap * K.TahapLevelAtk) / 100
		rew_pct = rew_pct * D.d.tahap_hadiah[t - 1] / 100
		b.tahap = t
		b.enemy_name = "%s Lv %d" % [e.Name, t]
	b.atk_pct = atk_pct
	b.reward_pct = rew_pct
	b.enemy_hp = e.HP * hp_pct / 100
	b.enemy_max_hp = b.enemy_hp


## Luka dari penjaga desa pada penyerbu (hanya di Desa Awal selama serbuan).
static func guard_wounds(b: Dictionary, n: int, map_id: String) -> void:
	if n <= 0 or map_id != K.MapDesaAwal or not Dasar.raid_active(Dasar.unix) or not D.musuh[b.enemy_id].Raid:
		return
	n = mini(n, K.MaxGuardWounds)
	b.enemy_hp = maxi(1, mini(b.enemy_hp, b.enemy_max_hp * (100 - K.GuardWoundPct * n) / 100))


# --- adaptive difficulty (adapt.go) ---

static func _adapt_factor(s: Dictionary) -> int:
	if s.adapt == null or s.adapt.factor == 0:
		return K.AdaptNeutral
	return clampi(s.adapt.factor, K.AdaptMin, K.AdaptMax)


static func _adaptive(s: Dictionary, e: Dictionary) -> bool:
	if e.Boss or e.Raid:
		return false
	var st := Kisah.story_now(s)
	return st.is_empty() or st.kind != K.StoryKill or st.enemy != e.ID


static func _adapt(b: Dictionary, s: Dictionary, e: Dictionary) -> void:
	if not _adaptive(s, e):
		return
	var f := _adapt_factor(s)
	if f == K.AdaptNeutral:
		return
	b.enemy_hp = maxi(1, b.enemy_max_hp * f / 1000)
	b.enemy_max_hp = b.enemy_hp
	b.atk_pct = maxi(1, (b.atk_pct if b.atk_pct > 0 else 100) * f / 1000)
	b.adapt = f


static func _record_adapt(s: Dictionary, e: Dictionary, outcome: String) -> void:
	if not _adaptive(s, e):
		return
	if s.adapt == null:
		s.adapt = {"factor": 0, "recent": ""}
	var a: Dictionary = s.adapt
	a.recent = (a.recent + outcome).right(K.AdaptWindow)
	var f := _adapt_factor(s)
	var n: int = a.recent.length()
	if n >= K.AdaptMinHistory:
		var easy: int = a.recent.count(K.OutcomeEasy)
		var hard: int = a.recent.count(K.OutcomeLose)
		if hard * 100 > n * K.AdaptHardPct:
			f -= K.AdaptStepDown
		elif hard == 0 and easy * 100 >= n * K.AdaptEasyPct:
			f += K.AdaptStepUp
		elif f > K.AdaptNeutral:
			f = maxi(K.AdaptNeutral, f - K.AdaptDrift)
		elif f < K.AdaptNeutral:
			f = mini(K.AdaptNeutral, f + K.AdaptDrift)
	f = clampi(f, K.AdaptMin, K.AdaptMax)
	a.factor = 0 if f == K.AdaptNeutral else f


# --- AI musuh (ai.go) ---

static func _hp_pct(s: Dictionary) -> int:
	return 100 if s.max_hp <= 0 else s.hp * 100 / s.max_hp


static func _helpers(b: Dictionary, s: Dictionary) -> int:
	var n: int = 0 if b.soldier_hp == null else b.soldier_hp.size()
	for id: String in s.party:
		if Aturan.ally_hp(s, id) > 0:
			n += 1
	return n


static func _assess(b: Dictionary, e: Dictionary, prof: Dictionary, player_pct: int, helpers: int) -> Dictionary:
	var plan := {"tactic": K.TacticNormal, "dmg": 100, "iv": 100, "extra": 0, "area": false, "no_perfect": false, "ally_first": false}
	if prof.IntervalPct > 0:
		plan.iv = prof.IntervalPct
	var own := 100
	if b.enemy_max_hp > 0:
		own = b.enemy_hp * 100 / b.enemy_max_hp
	if prof.RetreatPct > 0 and not e.Boss and not b.retreated and own < prof.RetreatPct and b.round > 1:
		plan.tactic = K.TacticRetreat
		plan.dmg = 0
		plan.iv = 60
		return plan
	if prof.Ambush > 0 and b.round == 1:
		plan.tactic = K.TacticAmbush
		plan.dmg = prof.Ambush
	elif prof.HeavyEvery > 0 and _heavy_due(b, prof, player_pct):
		plan.tactic = K.TacticHeavy
		plan.dmg = prof.HeavyPct
		plan.extra = prof.RecoverMs
		plan.area = prof.HeavyArea
		plan.no_perfect = prof.HeavyRanged
		if prof.HeavyRanged:
			plan.tactic = K.TacticRanged
		elif prof.HeavyArea:
			plan.tactic = K.TacticArea
	elif prof.QuickPct > 0:
		plan.tactic = K.TacticQuick
		plan.dmg = prof.QuickPct
		plan.iv = plan.iv * prof.QuickIvPct / 100
	if prof.Pack and helpers > 0 and b.round % 2 == 0:
		plan.ally_first = true
	return plan


static func _heavy_due(b: Dictionary, prof: Dictionary, player_pct: int) -> bool:
	var every: int = prof.HeavyEvery
	if prof.Press and player_pct < 35 and every > 2:
		every = 2
	return b.round % every == 0


static func _next_intent(b: Dictionary, e: Dictionary, s: Dictionary) -> String:
	var prof: Dictionary = e.Profile
	if _generic_boss(e) and _boss_special(e, b.round, b.phase) != "":
		return K.IntentSpecial
	if _generic_boss(e) and _boss_area(b.round, b.phase):
		return K.TacticArea
	if not e.Boss and _special(e, b.round) != "":
		return K.IntentSpecial
	if prof.ID == "biasa" or prof.ID == "malzareth":
		return ""
	var t: String = _assess(b, e, prof, _hp_pct(s), _helpers(b, s)).tactic
	return "" if t == K.TacticNormal else t


# --- pola bos (boss.go, story.go) ---

static func _generic_boss(e: Dictionary) -> bool:
	return e.Boss and e.ID != K.MalzarethID


static func _special(e: Dictionary, putaran: int) -> String:
	var every: int = K.BossSpecialEvery if e.Boss else K.SpecialEvery
	return e.Special if putaran % every == 0 else ""


static func _boss_special(e: Dictionary, putaran: int, phase: int) -> String:
	return e.Special if putaran % (2 if phase >= 3 else K.BossSpecialEvery) == 0 else ""


static func _boss_area(putaran: int, phase: int) -> bool:
	return phase == 2 and putaran % K.BossAreaEvery == 0


static func _phase_of(b: Dictionary) -> int:
	if b.enemy_hp * 3 > b.enemy_max_hp * 2:
		return 1
	return 2 if b.enemy_hp * 3 > b.enemy_max_hp else 3


static func _boss_phase(b: Dictionary, res: Dictionary) -> int:
	var phase := _phase_of(b)
	if phase > b.phase:
		if phase > 1:  # fase 1 tidak diumumkan
			var teks := "%s murka! (Fase 2: Hantaman Area)" if phase == 2 else "%s mengerahkan seluruh kekuatannya! (Fase 3)"
			res.log.append(teks % b.enemy_name)
			res.events.append({"who": "enemy", "kind": "phase", "skill": "Fase %d" % phase, "tactic": "phase%d" % phase})
		b.phase = phase
	return b.phase


## Malzareth: [jenis, nama] kemampuan khusus serangan ini.
static func _malzareth_phase(b: Dictionary, res: Dictionary) -> Array:
	var phase := _phase_of(b)
	if phase > b.phase:
		if phase == 2:
			res.log.append("Malzareth memanggil sisa pasukan terkutuk! (Fase 2: Panggilan Monster)")
		elif phase == 3:
			res.log.append("Malzareth mengerahkan seluruh kekuatannya! (Fase 3: Kutukan Terakhir)")
		b.phase = phase
	if phase == 1:
		if b.round % 3 == 0:
			return [K.SpecialGempa, "Gelombang Sihir Hitam"]
	elif b.round % 2 == 0:
		return [K.SpecialTerkam, "Panggilan Monster"] if phase == 2 else [K.SpecialKutukan, "Kutukan Terakhir"]
	return ["", ""]


# --- tampilan ---

static func _enemy_interval(e: Dictionary) -> int:
	if e.IntervalMs > 0:
		return e.IntervalMs
	return K.BossIntervalMs if e.Boss else K.EnemyIntervalMs


static func _interval(b: Dictionary, e: Dictionary) -> int:
	var iv := _enemy_interval(e)
	return iv * 3 / 4 if e.Boss and b.enemy_hp * 2 < b.enemy_max_hp else iv


static func view(b: Dictionary, now: int) -> Dictionary:
	var v := Bentuk.isi("BattleView", null)
	for k: String in ["enemy_id", "enemy_name", "enemy_hp", "enemy_max_hp", "round", "phase", "tahap", "ai_state", "adapt"]:
		v[k] = b[k]
	v.enemy_next_ms = maxi(0, b.next_enemy_ms - now)
	v.ally_next_ms = maxi(0, b.next_ally_ms - now)
	v.ally_interval_ms = K.AllyIntervalMs
	v.enemy_interval_ms = K.EnemyIntervalMs
	v.guard_ms = maxi(0, b.guard_until - now)
	v.shield_ms = maxi(0, b.shield_until - now)
	v.combo_ms = maxi(0, b.combo_until - now)
	v.combo = 0 if v.combo_ms == 0 else b.combo_n
	v.soldier_hp = b.soldier_hp
	v.enemy_intent = b.intent
	v.enemy_guard_ms = maxi(0, b.enemy_guard_until - now)
	var e: Variant = D.musuh.get(b.enemy_id)
	if e != null:
		v.enemy_interval_ms = _enemy_interval(e)
		if e.Profile.ID != "biasa":
			v.ai_profile = e.Profile.ID
	for a: String in D.d.isi_ulang:
		v.cooldown_max[a] = b.attack_ms if a == K.ActionAttack and b.attack_ms > 0 else D.d.isi_ulang[a]
		v.cooldowns[a] = maxi(0, b.ready.get(a, 0) - now)
	return v


# --- aksi pemain ---

static func _hasil() -> Dictionary:
	return {"status": K.StatusOngoing, "log": [], "events": [], "rewards": null}


## Menyelesaikan serangan yang jatuh tempo: [hasil, galat].
static func sync(b: Dictionary, s: Dictionary, now: int, acak: RefCounted) -> Array:
	var e: Variant = D.musuh.get(b.enemy_id)
	if e == null:
		return [{}, K.ErrCorrupt]
	var res := _hasil()
	_settle(b, s, e, now, acak, res)
	return [res, ""]


static func act(b: Dictionary, s: Dictionary, action: String, now: int, acak: RefCounted) -> Array:
	if not D.musuh.has(b.enemy_id):
		return [{}, K.ErrCorrupt]
	var e: Dictionary = D.musuh[b.enemy_id]
	if not D.d.isi_ulang.has(action):
		return [{}, K.ErrBadAction]
	var style := Dasar.style(s)
	b.attack_ms = style.attack_ms
	var res := _hasil()
	if _settle(b, s, e, now - K.LagGraceMs, acak, res):
		return [res, ""]
	var left: int = b.ready.get(action, 0) - now
	if left > 0:
		return [{}, "%s (%d ms lagi)" % [K.ErrCooldown, left]]
	var siap: int = now + Dasar.cooldown(s, action)
	match action:
		K.ActionAttack:
			b.combo_n = b.combo_n + 1 if b.combo_n > 0 and now <= b.combo_until else 1
			b.ready[action] = siap
			b.combo_until = siap + K.ComboWindowMs
			var kind := "attack"
			if b.combo_n >= K.ComboHits:
				kind = "combo"
				b.combo_n = 0
			Dasar.gain_energy(s, K.EnergyPerAttack)
			if _strike(b, s, e, style, Dasar.attack(s) * style.damage_pct / 100, kind, now, acak, res):
				return [res, ""]
		K.ActionDodge:
			b.ready[action] = siap
			b.dodge_press = now
			res.events.append({"who": "player", "kind": "dodge"})
			res.log.append("Kamu melompat menghindar.")
		K.ActionAir:
			b.ready[action] = siap
			b.dodge_press = now - K.DodgeMs + K.AirDodgeMs
			Dasar.gain_energy(s, K.EnergyPerAir)
			if _strike(b, s, e, style, Dasar.attack(s) * style.damage_pct / 100 * K.AirMult / 10, "udara", now, acak, res):
				return [res, ""]
		K.ActionPetir:
			b.ready[action] = siap
			if _strike(b, s, e, style, Dasar.attack(s) * K.PetirMult / 10, "petir", now, acak, res):
				return [res, ""]
		K.ActionSkill1:
			if not Dasar.spend_energy(s, Dasar.skill_cost(s, K.Skill1Energy)):
				return [{}, K.ErrNoEnergy]
			b.ready[action] = siap
			if _strike(b, s, e, style, Dasar.attack(s) * K.Skill1Mult / 10, "skill1", now, acak, res):
				return [res, ""]
		K.ActionDefend:
			b.ready[action] = siap
			b.guard_press = now
			b.guard_until = now + K.GuardMs
			res.events.append({"who": "player", "kind": "guard"})
			res.log.append("Kamu bersiap bertahan.")
		K.ActionSkill2:
			if not Dasar.spend_energy(s, Dasar.skill_cost(s, K.Skill2Energy)):
				return [{}, K.ErrNoEnergy]
			b.ready[action] = siap
			var heal := mini(maxi(1, s.max_hp * K.Skill2HealPercent / 100), s.max_hp - s.hp)
			s.hp += heal
			b.shield_until = now + K.ShieldMs
			res.events.append({"who": "player", "kind": "skill2", "heal": heal})
			res.log.append("%s! +%d HP, kerusakan berkurang sesaat." % [Dasar.hero_by_id(s.hero).get("skill2", ""), heal])
		K.ActionPotion:
			if s.hp >= s.max_hp:
				return [{}, K.ErrFullHP]
			if not Dasar.remove_item(s, K.PotionID, 1):
				return [{}, K.ErrNoPotion]
			b.ready[action] = siap
			var heal := mini(K.PotionHeal, s.max_hp - s.hp)
			s.hp += heal
			res.events.append({"who": "player", "kind": "potion", "heal": heal})
			res.log.append("Kamu minum ramuan: +%d HP." % heal)
		K.ActionFlee:
			b.ready[action] = siap
			if acak.intn(100) < K.FleeChance:
				res.status = K.StatusFled
				_end_buffs(s)
				_record_adapt(s, e, K.OutcomeFlee)
				res.log.append("Kamu berhasil kabur.")
				return [res, ""]
			res.log.append("Gagal kabur!")
	_settle(b, s, e, now, acak, res)
	return [res, ""]


## Serangan pemain; true bila musuh tumbang.
static func _strike(b: Dictionary, s: Dictionary, e: Dictionary, style: Dictionary, power: int, kind: String, now: int, acak: RefCounted, res: Dictionary) -> bool:
	var def: int = e.Defense - e.Defense * style.pierce_def / 100
	var r := _roll(power, def, acak, Dasar.crit_percent(s) + style.crit_bonus)
	var dmg: int = r[0]
	var crit: bool = r[1]
	if kind == "combo":
		dmg = dmg * K.ComboPct / 100
	if (kind == "skill1" or kind == "udara") and e.Profile.Evasive:
		dmg = maxi(1, dmg * K.EvadePct / 100)
		res.log.append("%s melompat menghindar sebagian!" % b.enemy_name)
	if now < b.enemy_guard_until:
		dmg = maxi(1, dmg / 2)
	b.enemy_hp -= dmg
	if crit and kind == "combo":
		res.log.append("Kombo kritis!")
	elif crit and kind == "attack":
		kind = "crit"
	res.events.append({"who": "player", "kind": kind, "dmg": dmg})
	match kind:
		"skill1": res.log.append("%s! %s kehilangan %d HP." % [Dasar.hero_by_id(s.hero).get("skill1", ""), b.enemy_name, dmg])
		"udara": res.log.append("Serangan udara! %s kehilangan %d HP." % [b.enemy_name, dmg])
		"petir": res.log.append("SAMBARAN PETIR! %s kehilangan %d HP." % [b.enemy_name, dmg])
		"combo": res.log.append("Pukulan Kombo! %s kehilangan %d HP." % [b.enemy_name, dmg])
		"crit": res.log.append("Serangan kritis! %s kehilangan %d HP." % [b.enemy_name, dmg])
		_: res.log.append("Kamu menyerang %s: -%d HP." % [b.enemy_name, dmg])
	if b.enemy_hp <= 0:
		_win(b, s, e, acak, res)
		return true
	return false


## (serang - pertahanan) x 80..120%, minimal 1; [kerusakan, kritis].
static func _roll(atk: int, def: int, acak: RefCounted, crit_pct: int) -> Array:
	var dmg := maxi(1, maxi(1, atk - def) * (80 + acak.intn(41)) / 100)
	if crit_pct > 0 and acak.intn(100) < crit_pct:
		return [dmg * 3 / 2, true]
	return [dmg, false]


# --- giliran musuh & pendamping ---

static func _enemy_attack(b: Dictionary, e: Dictionary) -> int:
	return e.Attack if b.atk_pct <= 0 else e.Attack * b.atk_pct / 100


static func _ensure_soldiers(b: Dictionary, s: Dictionary) -> void:
	var n := maxi(0, s.soldiers - s.soldiers_rest)
	if b.soldier_hp == null and n > 0:
		b.soldier_hp = []
		b.soldier_hp.resize(n)
		b.soldier_hp.fill(K.SoldierBaseHP + K.SoldierHPLevel * (Aturan.squad_level(s) - 1))
	if b.soldier_hp != null:
		if b.soldier_hp.size() > n:
			b.soldier_hp.resize(n)
		if b.soldier_hp.is_empty():
			b.soldier_hp = null


static func _soldiers(b: Dictionary) -> int:
	return 0 if b.soldier_hp == null else b.soldier_hp.size()


static func _soldier_down(s: Dictionary) -> void:
	s.soldiers = maxi(0, s.soldiers - 1)
	s.soldiers_rest = mini(s.soldiers_rest, s.soldiers)


static func _tank_up(s: Dictionary) -> bool:
	return "ksatria" in s.party and Aturan.ally_hp(s, "ksatria") > 0


static func _taunt_target(s: Dictionary) -> String:
	if _tank_up(s):
		return "ksatria"
	var fallback := ""
	for id: String in s.party:
		if Aturan.ally_hp(s, id) <= 0:
			continue
		if D.d.peran.get(id, "") == K.RoleRanged:
			fallback = id
			continue
		return id
	return fallback


static func _formation(s: Dictionary) -> Dictionary:
	return D.formasi.get(s.formation, D.d.formasi[0])


static func _hero_name(id: String) -> String:
	return D.pahlawan[id].name if D.pahlawan.has(id) else id


## Menjalankan semua serangan yang jatuh tempo sampai `upto`. true bila pertarungan selesai.
static func _settle(b: Dictionary, s: Dictionary, e: Dictionary, upto: int, acak: RefCounted, res: Dictionary) -> bool:
	var iv := _interval(b, e)
	if b.next_enemy_ms == 0:
		b.next_enemy_ms = upto + K.FirstHitDelayMs
	var lag: int = upto - b.next_enemy_ms
	if lag > K.maxCatchUpHits * iv:
		b.next_enemy_ms += lag - K.maxCatchUpHits * iv
	Aturan.ensure_ally_health(s)
	_ensure_soldiers(b, s)
	var prof: Dictionary = e.Profile
	if b.ai_state == "" and b.round == 1:
		b.ai_state = K.AIApproach
	var ally_on := _soldiers(b) > 0
	for id: String in s.party:
		ally_on = ally_on or Aturan.ally_hp(s, id) > 0
	if ally_on:
		if b.next_ally_ms == 0:
			b.next_ally_ms = upto + K.AllyFirstMs
		lag = upto - b.next_ally_ms
		if lag > K.AllyIntervalMs:
			b.next_ally_ms += lag - K.AllyIntervalMs
	while true:
		var enemy_due: bool = b.next_enemy_ms <= upto
		var ally_due: bool = ally_on and b.next_ally_ms <= upto
		if not enemy_due and not ally_due:
			break
		if ally_due and (not enemy_due or b.next_ally_ms < b.next_enemy_ms):
			if _ally_strike(b, s, e, acak, res):
				return true
			continue
		if _enemy_strike(b, s, e, prof, acak, res):
			return true
	return false


## Satu serangan musuh; true bila pemain pingsan.
static func _enemy_strike(b: Dictionary, s: Dictionary, e: Dictionary, prof: Dictionary, acak: RefCounted, res: Dictionary) -> bool:
	var t: int = b.next_enemy_ms
	var plan := _assess(b, e, prof, _hp_pct(s), _helpers(b, s))
	var atk := _enemy_attack(b, e)
	if b.night:
		atk = maxi(atk + 1, atk * K.NightAttack / 100)
	var dmg: int = _roll(atk, Dasar.defense(s), acak, 0)[0]
	var kind := "hit"
	var iv := _interval(b, e)
	if plan.tactic == K.TacticRetreat:
		b.retreated = true
		b.ai_state = K.AIRetreat
		b.enemy_guard_until = t + K.RetreatGuardMs
		b.round += 1
		b.next_enemy_ms = t + iv * plan.iv / 100
		b.intent = _next_intent(b, e, s)
		res.events.append({"who": "enemy", "kind": "retreat", "tactic": K.TacticRetreat})
		res.log.append("%s mundur dan bertahan!" % b.enemy_name)
		return false
	var next: int = t + iv * plan.iv / 100 + plan.extra
	var sp := _special(e, b.round)
	var sp_name: String = e.SpecialName
	if e.ID == K.MalzarethID:
		var r := _malzareth_phase(b, res)
		sp = r[0]
		sp_name = r[1]
	elif e.Boss:
		var ph := _boss_phase(b, res)
		sp = _boss_special(e, b.round, ph)
		if sp == "" and _boss_area(b.round, ph):
			plan.tactic = K.TacticArea
			plan.area = true
			plan.dmg = maxi(plan.dmg, 120)
	if sp != "":
		plan.dmg = 100
	if plan.dmg != 100:
		dmg = maxi(1, dmg * plan.dmg / 100)
	var healed := 0
	match sp:
		K.SpecialKutukan: dmg = dmg * 2
		K.SpecialTerkam: dmg = dmg * 16 / 10
		K.SpecialGempa: dmg = dmg * 18 / 10
		K.SpecialRacun: dmg += maxi(1, _enemy_attack(b, e) / 4)
		K.SpecialBatu:
			healed = mini(b.enemy_max_hp - b.enemy_hp, maxi(1, b.enemy_max_hp * 8 / 100))
			b.enemy_hp += healed
	var guarded: bool = t >= b.guard_press - K.LagGraceMs and t <= b.guard_until and b.guard_until > 0
	var dodged: bool = b.dodge_press > 0 and t >= b.dodge_press - K.LagGraceMs and t <= b.dodge_press + K.DodgeMs
	if dodged:
		dmg = 0
		kind = "miss"
	elif guarded and t - b.guard_press <= K.PerfectMs and not plan.no_perfect:
		dmg = 0
		kind = "perfect"
		next += K.PerfectDelayMs
	elif t < b.shield_until:
		dmg = maxi(1, dmg * K.ShieldPercent / 100)
		kind = "shield"
	elif guarded:
		dmg = maxi(1, dmg / K.DefendDivisor)
		kind = "guard"
	b.round += 1
	b.next_enemy_ms = next
	b.pushed = 0
	b.ai_state = K.AIRecover if plan.tactic in [K.TacticHeavy, K.TacticArea, K.TacticRanged] else K.AIWindup
	var tactic: String = "" if plan.tactic == K.TacticNormal else plan.tactic
	var kena := kind != "miss" and kind != "perfect"
	if plan.area and kena:
		_area_splash(b, s, dmg, res)
	var tank := _tank_up(s)
	var giliran: bool = (b.round - 1) % (2 if tank else 3) == 0
	var target := ""
	if kena and not plan.area and (giliran or plan.ally_first):
		target = _taunt_target(s)
	var form := _formation(s)
	if target == "" and kena and not plan.area and _soldiers(b) > 0 and ((b.round - 1) % 3 < form.share or plan.ally_first):
		dmg = maxi(1, dmg * form.taken_pct / 100)
		if tank:
			dmg = maxi(1, dmg * K.TankGuardPct / 100)
		b.soldier_hp[0] -= dmg
		if b.soldier_hp[0] <= 0:
			b.soldier_hp.remove_at(0)
			_soldier_down(s)
			res.events.append({"who": "ally", "kind": "down", "dmg": dmg, "hero": "prajurit_1", "tactic": tactic})
			res.log.append("Seorang prajurit gugur! Tersisa %d prajurit." % s.soldiers)
		else:
			res.events.append({"who": "ally", "kind": "hit", "dmg": dmg, "hero": "prajurit_1", "tactic": tactic})
			res.log.append("Prajurit terdepan terkena serangan: -%d HP (tersisa %d)." % [dmg, b.soldier_hp[0]])
		b.intent = _next_intent(b, e, s)
		return false
	if target != "":
		var sisa := Aturan.damage_ally(s, target, dmg)
		var down := sisa == 0
		res.events.append({"who": "ally", "kind": "down" if down else "hit", "dmg": dmg, "hero": target, "tactic": tactic})
		if down:
			res.log.append("%s tumbang! Gunakan ramuan kesehatan untuk menyembuhkannya." % _hero_name(target))
		else:
			res.log.append("%s terkena serangan: -%d HP (tersisa %d)." % [_hero_name(target), dmg, sisa])
		b.intent = _next_intent(b, e, s)
		return false
	s.hp -= dmg
	if dmg > 0 and kind != "guard" and kind != "shield":
		b.combo_n = 0
	b.intent = _next_intent(b, e, s)
	var ev := {"who": "enemy", "kind": kind, "dmg": dmg, "tactic": tactic}
	if sp != "":
		ev["skill"] = sp_name
		ev["heal"] = healed
	res.events.append(ev)
	var baris: String
	if kind == "perfect":
		baris = "Tangkisan sempurna! Serangan %s tidak berefek." % b.enemy_name
	elif kind == "miss":
		baris = "Kamu menghindar! Serangan %s meleset." % b.enemy_name
	elif sp != "" and healed > 0:
		baris = "%s memakai %s: -%d HP, ia pulih %d HP." % [b.enemy_name, sp_name, dmg, healed]
	elif sp != "":
		baris = "%s memakai %s! -%d HP." % [b.enemy_name, sp_name, dmg]
	elif tactic != "":
		baris = "%s %s: -%d HP." % [b.enemy_name, D.d.kata_taktik.get(tactic, ""), dmg]
	else:
		baris = "%s menyerang: -%d HP." % [b.enemy_name, dmg]
	res.log.append(baris)
	if s.hp <= 0:
		_record_adapt(s, e, K.OutcomeLose)
		_lose(s, res)
		return true
	return false


static func _area_splash(b: Dictionary, s: Dictionary, dmg: int, res: Dictionary) -> void:
	var splash := maxi(1, dmg * K.AreaPct / 100)
	for id: String in s.party:
		if Aturan.ally_hp(s, id) <= 0:
			continue
		var sisa := Aturan.damage_ally(s, id, splash)
		res.events.append({"who": "ally", "kind": "down" if sisa == 0 else "hit", "dmg": splash, "hero": id, "tactic": K.TacticArea})
	var fell := 0
	var i := 0
	for hit: int in K.areaSoldiers:
		if i >= _soldiers(b):
			break
		b.soldier_hp[i] -= splash
		if b.soldier_hp[i] <= 0:
			b.soldier_hp.remove_at(i)
			_soldier_down(s)
			fell += 1
			res.events.append({"who": "ally", "kind": "down", "dmg": splash, "hero": "prajurit_1", "tactic": K.TacticArea})
			continue
		res.events.append({"who": "ally", "kind": "hit", "dmg": splash, "hero": "prajurit_%d" % (i + 1), "tactic": K.TacticArea})
		i += 1
	if _soldiers(b) == 0:
		b.soldier_hp = null
	if fell > 0:
		res.log.append("Serangan area menumbangkan %d prajurit! Tersisa %d prajurit." % [fell, s.soldiers])


## Penyihir: kawan dengan persen HP terendah di bawah batas; null = tidak ada, "" = pemain.
static func _heal_target(s: Dictionary) -> Variant:
	var best: int = K.MageHealBelow
	var id: Variant = null
	if s.max_hp > 0 and s.hp * 100 / s.max_hp < best:
		best = s.hp * 100 / s.max_hp
		id = ""
	for a: String in s.party:
		var hp := Aturan.ally_hp(s, a)
		if hp > 0 and hp * 100 / K.AllyMaxHP < best:
			best = hp * 100 / K.AllyMaxHP
			id = a
	return id


static func _ally_strike(b: Dictionary, s: Dictionary, e: Dictionary, acak: RefCounted, res: Dictionary) -> bool:
	var kini: int = b.next_ally_ms
	b.next_ally_ms += K.AllyIntervalMs
	for id: String in s.party:
		if Aturan.ally_hp(s, id) == 0:
			continue
		var role: String = D.d.peran.get(id, "")
		var def: int = e.Defense
		var pct := 100
		match role:
			K.RoleTank: pct = K.TankAtkPct
			K.RoleHeavy, K.RoleMagic: def = e.Defense / 2
			K.RoleRanged:
				if e.Profile.Evasive or e.Profile.ID == "naga":
					pct = K.RangedVsAirPct
		var power: int = Dasar.attack_for_level(s.level) * (K.AllyPercent + 10 * (Aturan.hero_level(s, id) - 1)) / 100 + K.AllyBonus
		var dmg: int = _roll(power * pct / 100, def, acak, 0)[0]
		if role == K.RoleMagic:
			var who: Variant = _heal_target(s)
			if who != null:
				var heal := maxi(1, dmg * K.MageHealPct / 100)
				var nama := "kamu"
				if who == "":
					heal = mini(heal, s.max_hp - s.hp)
					s.hp += heal
				else:
					var sebelum := Aturan.ally_hp(s, who)
					Aturan.heal_ally(s, who, heal)
					heal = maxi(0, Aturan.ally_hp(s, who) - sebelum)
					nama = _hero_name(who)
				res.events.append({"who": "ally", "kind": "heal", "heal": heal, "hero": id, "tactic": K.RoleHeal, "skill": who})
				res.log.append("%s menyembuhkan %s: +%d HP." % [_hero_name(id), nama, heal])
				continue
		if kini < b.enemy_guard_until:
			dmg = maxi(1, dmg / 2)
		b.enemy_hp -= dmg
		if role == K.RoleQuick and b.pushed < K.QuickPushMaxMs:
			var push := mini(K.QuickPushMs, K.QuickPushMaxMs - b.pushed)
			b.next_enemy_ms += push
			b.pushed += push
		res.events.append({"who": "ally", "kind": "attack", "dmg": dmg, "hero": id, "tactic": role})
		res.log.append("%s membantu: %s -%d HP." % [_hero_name(id), b.enemy_name, dmg])
		if b.enemy_hp <= 0:
			_win(b, s, e, acak, res)
			return true
	var form := _formation(s)
	var kuat: int = Dasar.attack_for_level(s.level) * (K.SoldierPercent + 5 * (Aturan.squad_level(s) - 1)) / 100 + K.SoldierBonus
	kuat = kuat * form.atk_pct / 100
	var pasukan := _soldiers(b)
	if form.first_pct > 0 and not b.charged and pasukan > 0:
		kuat = kuat * form.first_pct / 100
		res.log.append("Pasukan menyerbu!")
	if pasukan > 0:
		b.charged = true
	var total := 0
	for n: int in range(1, pasukan + 1):
		var dmg: int = _roll(maxi(1, kuat), e.Defense, acak, 0)[0]
		b.enemy_hp -= dmg
		total += dmg
		if n <= K.maxSoldierEvents:
			res.events.append({"who": "ally", "kind": "attack", "dmg": dmg, "hero": "prajurit_%d" % n})
		if b.enemy_hp <= 0:
			b.enemy_hp = 0
			res.log.append("Pasukan %d prajurit menyerang: %s -%d HP." % [n, b.enemy_name, total])
			_win(b, s, e, acak, res)
			return true
	if total > 0:
		res.log.append("Pasukan %d prajurit menyerang: %s -%d HP." % [pasukan, b.enemy_name, total])
	return false


# --- selesai ---

static func _end_buffs(s: Dictionary) -> void:
	if s.power_left > 0:
		s.power_left -= 1


static func _reward(b: Dictionary, v: int) -> int:
	return v if b.reward_pct <= 0 else v * b.reward_pct / 100


static func _win(b: Dictionary, s: Dictionary, e: Dictionary, acak: RefCounted, res: Dictionary) -> void:
	b.enemy_hp = 0
	var mudah: bool = s.max_hp > 0 and s.hp * 100 >= s.max_hp * K.AdaptEasyHPPct
	_record_adapt(s, e, K.OutcomeEasy if mudah else K.OutcomeWin)
	var xp := _reward(b, e.XP)
	var gold := _reward(b, e.Gold)
	if b.night:
		xp = xp * K.NightXP / 100
	var rw := {"xp": xp, "gold": gold, "drop": "", "leveled_up": false, "new_level": 0}
	res.status = K.StatusWon
	_end_buffs(s)
	res.rewards = rw
	res.log.append("%s kalah! +%d XP, +%d emas." % [b.enemy_name, xp, gold])
	if b.night:
		res.log.append("Bonus malam: XP +25%.")
	s.xp += xp
	Dasar.gain_gold(s, gold)
	Dasar.gain_energy(s, K.EnergyPerWin)
	while s.level < K.MaxLevel and s.xp >= Dasar.xp_to_next(s.level):
		s.xp -= Dasar.xp_to_next(s.level)
		s.level += 1
		s.max_hp = Dasar.max_hp_now(s)
		s.hp = s.max_hp
		s.energy_used = 0
		rw.leveled_up = true
		rw.new_level = s.level
	if rw.leveled_up:
		res.log.append("Naik level! Sekarang level %d, HP pulih penuh." % s.level)
	if e.DropID != "" and acak.intn(100) < e.DropPercent and Dasar.add_item(s, e.DropID, 1):
		rw.drop = e.DropID
		res.log.append("%s menjatuhkan: %s." % [b.enemy_name, e.DropID])
	if acak.intn(100) < K.KartuDropPercent and Dasar.add_item(s, K.KartuKeahlianID, 1):
		res.log.append("Kamu menemukan Kartu Keahlian!")
		if rw.drop == "":
			rw.drop = K.KartuKeahlianID
	s.wins += 1
	if e.Raid:
		res.log.append(Kisah.record_raid(s))
	for a: String in Dasar.check_achievements(s):
		res.log.append("Pencapaian baru: " + a + "!")
	res.log.append_array(Kisah.record_kill(s, e.ID))
	res.log.append_array(Kisah.record_hutan(s, e))
	res.log.append_array(Kisah.story_kill(s, e.ID))
	res.log.append_array(Kisah.advance_story(s))


static func _lose(s: Dictionary, res: Dictionary) -> void:
	var lost: int = s.gold / 2
	s.gold -= lost
	if lost > 0:
		Dasar.record(s, K.LedgerBattle, "Pingsan saat bertarung: separuh emas hilang (tabungan di bank aman)", -lost)
	s.hp = maxi(1, s.max_hp / 2)
	s.map = K.SpawnMap
	s.x = K.SpawnX
	s.y = K.SpawnY
	s.fx = s.x + 0.5
	s.fz = s.y + 0.5
	s.yaw = 0.0
	_end_buffs(s)
	res.status = K.StatusLost
	res.log.append("Kamu pingsan... dibawa pulang ke desa (emas hilang: %d)." % lost)


## Battle dari tampilan GET /v1/battle (pindahan pertama dari server). Yang tidak dikirim server ke klien
## (penguatan serangan/hadiah, malam) dihitung ulang seperti saat pertarungan dimulai; kosong bila musuh tak dikenal.
static func dari_tampilan(v: Dictionary, s: Dictionary, now: int) -> Dictionary:
	var e: Variant = D.musuh.get(str(v.get("enemy_id", "")))
	if e == null:
		return {}
	var b := _new_battle(s, e, now)
	if e.Boss:
		var r := start_hutan_boss(s, now)
		if r[1] == "" and r[0].enemy_id == e.ID:
			b = r[0]
	else:
		_strengthen(b, s, e)
		_adapt(b, s, e)
	var w := Bentuk.isi("BattleView", v)
	for k: String in ["enemy_name", "enemy_hp", "enemy_max_hp", "round", "phase", "tahap", "ai_state", "adapt"]:
		b[k] = w[k]
	b.combo_n = w.combo
	b.intent = w.enemy_intent
	b.soldier_hp = null if w.soldier_hp.is_empty() else w.soldier_hp
	b.next_enemy_ms = now + w.enemy_next_ms
	b.next_ally_ms = now + w.ally_next_ms
	for k: String in ["guard", "shield", "combo", "enemy_guard"]:
		if w[k + "_ms"] > 0:
			b[k + "_until"] = now + w[k + "_ms"]
	for a: String in w.cooldowns:
		if w.cooldowns[a] > 0:
			b.ready[a] = now + w.cooldowns[a]
	return b
