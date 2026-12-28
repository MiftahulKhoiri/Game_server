extends RefCounted
## Cerita utama, ujian wilayah, misi sampingan, dan serbuan desa. Terjemahan internal/game story.go, hutan.go,
## quest.go, worldtime.go (rahasia & serbuan). "" = berhasil, selain itu pesan galat server.

const K = preload("res://games/the_last_dragon_2/scripts/lokal/konst.gd")
const D = preload("res://games/the_last_dragon_2/scripts/lokal/data.gd")
const Dasar = preload("res://games/the_last_dragon_2/scripts/lokal/dasar.gd")
const Gerak = preload("res://games/the_last_dragon_2/scripts/lokal/gerak.gd")


# --- ujian wilayah (hutan.go) ---

static func stage_need(map_id: String, wave: int) -> int:
	wave = clampi(wave, 0, K.HutanWaves - 1)
	var t: Variant = D.ujian.get(map_id)
	if t != null and t.Kills[wave] > 0:
		return t.Kills[wave]
	return D.d.tahap[wave]


static func boss_ready(h: Dictionary, map_id: String) -> bool:
	return h.wave < K.HutanWaves and h.kills >= stage_need(map_id, h.wave)


static func hutan_started(s: Dictionary) -> bool:
	return s.hutan.briefed or s.hutan.wave > 0 or s.hutan.kills > 0


static func map_name(id: String) -> String:
	return D.d.peta_nama.get(id, id)


## Bos wilayah ujian untuk pemain ini: [musuh, galat].
static func hutan_boss(s: Dictionary) -> Array:
	var t: Variant = D.ujian.get(s.map)
	if t == null:
		return [{}, K.ErrNoBoss]
	var dx: int = s.x - t.BossX
	var dy: int = s.y - t.BossY
	if not t.Hunt and dx * dx + dy * dy > K.HutanBossRadius * K.HutanBossRadius:
		return [{}, K.ErrNoBoss]
	var h := Gerak.trial(s, s.map)
	if not boss_ready(h, s.map):
		if h.wave >= K.HutanWaves:
			return [{}, K.ErrBossNotReady]
		return [{}, "%s (%d/%d)" % [K.ErrBossNotReady, h.kills, stage_need(s.map, h.wave)]]
	var e: Variant = D.musuh.get("%s%d" % [t.BossPrefix, h.wave + 1])
	return [e, ""] if e != null else [{}, K.ErrNoBoss]


static func brief_hutan(s: Dictionary) -> String:
	if s.map != K.MapPerbatasan:
		return K.ErrNoKapten
	var dx: int = s.x - K.KaptenX
	var dy: int = s.y - K.KaptenY
	if dx * dx + dy * dy > K.KaptenRadius * K.KaptenRadius:
		return K.ErrNoKapten
	if Dasar.item_qty(s, K.RadarID) <= 0 and not Dasar.add_item(s, K.RadarID, 1):
		return K.ErrInventoryFull
	s.hutan.briefed = true
	advance_story(s)
	return ""


static func record_hutan(s: Dictionary, e: Dictionary) -> Array:
	var t: Variant = D.ujian.get(s.map)
	if t == null:
		return []
	var h := Gerak.trial(s, s.map)
	var log := _maju_ujian(s, e, t, h)
	if s.map == K.MapHutanLebat:  # Go: defer setTrial, jadi selalu tercatat
		s.hutan = h
	else:
		s.trials[s.map] = h
	return log


static func _maju_ujian(s: Dictionary, e: Dictionary, t: Dictionary, h: Dictionary) -> Array:
	if e.Boss:
		if not boss_ready(h, s.map) or e.ID != "%s%d" % [t.BossPrefix, h.wave + 1]:
			return []
		h.wave += 1
		h.kills = 0
		if h.wave >= K.HutanWaves:
			return ["Ketiga bos %s kalah! Pintu menuju %s terbuka." % [map_name(t.Map), map_name(t.Next)]]
		return ["%s kalah! Tahap %d: kalahkan %d musuh." % [e.Name, h.wave + 1, stage_need(s.map, h.wave)]]
	if h.wave >= K.HutanWaves or boss_ready(h, s.map):
		return []
	h.kills += 1
	if boss_ready(h, s.map):
		return ["Tahap %d selesai! Bos Level %d menunggu di singgasana." % [h.wave + 1, h.wave + 1]]
	return []


# --- cerita (story.go) ---

## Langkah cerita sekarang; kosong bila sudah tamat.
static func story_now(s: Dictionary) -> Dictionary:
	return D.cerita[s.story] if s.story >= 0 and s.story < D.cerita.size() else {}


## Maju satu langkah beserta hadiahnya: [log, galat].
static func _complete(s: Dictionary, strict: bool) -> Array:
	var st := story_now(s)
	if st.is_empty():
		return [[], ""]
	var log := [st.done]
	if strict:
		var probe := {"inventory": s.inventory.duplicate(true)}
		for it: Dictionary in st.reward_items:
			if not Dasar.add_item(probe, it.id, it.qty):
				return [[], K.ErrInventoryFull]
		s.inventory = probe.inventory
	else:
		for it: Dictionary in st.reward_items:
			if not Dasar.add_item(s, it.id, it.qty):
				log.append("Ransel penuh: sebagian hadiah cerita tidak terbawa.")
	if st.reward_gold > 0:
		Dasar.gain_gold(s, st.reward_gold)
		Dasar.record(s, K.LedgerQuest, "Cerita: " + st.chapter, st.reward_gold)
		log.append("Hadiah cerita: +%d emas." % st.reward_gold)
	s.story += 1
	if s.story >= K.StoryEnd:
		log.append("Kutukan Malzareth telah berakhir. Kisahmu menjadi legenda Eldoria!")
	Dasar.check_achievements(s)
	return [log, ""]


static func advance_story(s: Dictionary) -> Array:
	var log := []
	for i: int in D.cerita.size():
		var st := story_now(s)
		if st.is_empty():
			break
		var met := false
		if st.kind == K.StoryBrief:
			met = hutan_started(s)
		elif st.kind == K.StoryTrial:
			met = Gerak.trial(s, st.trial).wave >= K.HutanWaves
		if not met:
			break
		log.append_array(_complete(s, false)[0])
	return log


static func story_kill(s: Dictionary, enemy_id: String) -> Array:
	var st := story_now(s)
	if st.is_empty() or st.kind != K.StoryKill or st.enemy != enemy_id:
		return []
	var log: Array = _complete(s, false)[0]
	log.append_array(advance_story(s))
	return log


static func talk_story(s: Dictionary, npc: String) -> String:
	advance_story(s)
	var st := story_now(s)
	if st.is_empty() or st.kind != K.StoryTalk or st.npc != npc:
		return K.ErrStoryNotHere
	if s.map != st.map or absi(s.x - st.x) > st.near or absi(s.y - st.y) > st.near:
		return K.ErrStoryFar
	var r := _complete(s, true)
	if r[1] != "":
		return r[1]
	advance_story(s)
	return ""


static func story_boss_allowed(s: Dictionary, enemy_id: String) -> String:
	for i: int in D.cerita.size():
		var st: Dictionary = D.cerita[i]
		if st.kind != K.StoryKill or st.enemy != enemy_id or enemy_id == K.PanglimaID:
			continue
		if s.story < i:
			return K.ErrStoryBoss
		if s.story > i:
			return K.ErrStoryFreed
	return ""


static func story_progress(s: Dictionary) -> Dictionary:
	var v := {"step": s.story, "total": D.cerita.size(), "done": s.story >= K.StoryEnd}
	if not story_now(s).is_empty():
		v["current"] = D.d.cerita[s.story]
	return v


# --- misi (quest.go) ---

static func _quest_index(s: Dictionary, id: String) -> int:
	for i: int in s.quests.size():
		if s.quests[i].id == id:
			return i
	return -1


static func reward_text(q: Dictionary) -> String:
	var parts := PackedStringArray()
	if q.reward_gold > 0:
		parts.append("%d emas" % q.reward_gold)
	for it: Dictionary in q.reward_items:
		parts.append("%s x%d" % [Dasar.item_name(it.id), it.qty])
	return ", ".join(parts)


static func _quest_locked(s: Dictionary, def: Dictionary) -> bool:
	if s.story < def.story_min:
		return true
	if def.requires == "":
		return false
	var i := _quest_index(s, def.requires)
	return i < 0 or s.quests[i].status != K.QuestClaimed


static func quest_views(s: Dictionary) -> Array:
	var out := []
	for mentah: Dictionary in D.d.misi:
		var def: Dictionary = D.misi[mentah.id]
		var v := mentah.duplicate(true)
		if not v.has("target_ids"):
			v["target_ids"] = null
		v["status"] = K.QuestAvailable
		v["progress"] = 0
		v["reward_text"] = reward_text(def)
		var i := _quest_index(s, def.id)
		if i >= 0:
			v.status = s.quests[i].status
			v.progress = s.quests[i].progress
			if def.collect_id != "" and v.status == K.QuestActive:
				v.progress = mini(Dasar.item_qty(s, def.collect_id), def.target_count)
				if v.progress >= def.target_count:
					v.status = K.QuestDone
		elif _quest_locked(s, def):
			v.status = K.QuestLocked
		out.append(v)
	return out


static func accept_quest(s: Dictionary, id: String) -> String:
	if not D.misi.has(id):
		return K.ErrUnknownQuest
	if _quest_index(s, id) >= 0:
		return K.ErrQuestTaken
	if _quest_locked(s, D.misi[id]):
		return K.ErrQuestLocked
	if s.quests.size() >= K.MaxQuests:
		return K.ErrTooManyQuests
	s.quests.append({"id": id, "status": K.QuestActive, "progress": 0})
	return ""


static func claim_quest(s: Dictionary, id: String) -> String:
	if not D.misi.has(id):
		return K.ErrUnknownQuest
	var def: Dictionary = D.misi[id]
	var i := _quest_index(s, id)
	if i < 0:
		return K.ErrQuestNotReady
	if s.quests[i].status == K.QuestClaimed:
		return K.ErrQuestClaimed
	var probe := {"inventory": s.inventory.duplicate(true)}
	if def.collect_id != "":
		if not Dasar.remove_item(probe, def.collect_id, def.target_count):
			return K.ErrQuestNotReady
	elif s.quests[i].status == K.QuestActive:
		return K.ErrQuestNotReady
	for it: Dictionary in def.reward_items:
		if not Dasar.add_item(probe, it.id, it.qty):
			return K.ErrInventoryFull
	s.inventory = probe.inventory
	s.quests[i].status = K.QuestClaimed
	Dasar.gain_gold(s, def.reward_gold)
	if def.reward_gold > 0:
		Dasar.record(s, K.LedgerQuest, "Hadiah misi " + def.title, def.reward_gold)
	Dasar.add_rep(s, def.giver, K.RepQuestBonus)
	Dasar.check_achievements(s)
	return ""


static func record_kill(s: Dictionary, enemy_id: String) -> Array:
	var log := []
	for q: Dictionary in s.quests:
		var def: Variant = D.misi.get(q.id)
		if def == null or q.status != K.QuestActive or not enemy_id in def.target_ids:
			continue
		q.progress += 1
		if q.progress >= def.target_count:
			q.progress = def.target_count
			q.status = K.QuestDone
			log.append("Misi \"%s\" selesai! Temui pemberi misi untuk mengambil hadiah." % def.title)
		else:
			log.append("Misi \"%s\": %d/%d." % [def.title, q.progress, def.target_count])
	return log


# --- tempat rahasia & pertahanan desa (worldtime.go) ---

static func find_secret(s: Dictionary, id: String) -> String:
	if not D.rahasia.has(id):
		return K.ErrUnknownSecret
	var sec: Dictionary = D.rahasia[id]
	if id in s.secrets:
		return K.ErrSecretFound
	if s.map != sec.map or absi(s.x - sec.x) > K.SecretRange or absi(s.y - sec.y) > K.SecretRange:
		return K.ErrSecretFar
	if sec.item != "" and not Dasar.can_add(s, sec.item, 1):
		return K.ErrInventoryFull
	s.secrets.append(id)
	Dasar.gain_gold(s, sec.gold)
	if sec.item != "":
		Dasar.add_item(s, sec.item, 1)
	Dasar.record(s, K.LedgerQuest, "Menemukan " + sec.name, sec.gold)
	Dasar.check_achievements(s)
	return ""


static func record_raid(s: Dictionary) -> String:
	var id := Dasar.night_of(Dasar.unix)
	if s.raid.id != id:
		s.raid = {"id": id, "kills": 0, "claimed": false}
	s.raid.kills += 1
	if s.raid.kills == K.RaidGoal:
		return "Desa terlindungi! %d penyerbu dikalahkan: ambil hadiahmu (%d emas)." % [K.RaidGoal, K.RaidRewardG]
	return "Pertahanan desa: %d/%d penyerbu." % [mini(s.raid.kills, K.RaidGoal), K.RaidGoal]


static func claim_raid(s: Dictionary) -> String:
	if s.raid.id != Dasar.night_of(Dasar.unix):
		return K.ErrNoRaid
	if s.raid.claimed:
		return K.ErrRaidClaimed
	if s.raid.kills < K.RaidGoal:
		return K.ErrRaidGoal
	s.raid.claimed = true
	Dasar.gain_gold(s, K.RaidRewardG)
	s.defended += 1
	Dasar.record(s, K.LedgerQuest, "Hadiah pertahanan desa", K.RaidRewardG)
	Dasar.check_achievements(s)
	return ""
