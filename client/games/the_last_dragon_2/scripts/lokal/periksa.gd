extends RefCounted
## Pemeriksaan State: terjemahan State.ValidEconomy dan State.Validate (player.go dkk.). "" = sah.

const K = preload("res://games/the_last_dragon_2/scripts/lokal/konst.gd")
const D = preload("res://games/the_last_dragon_2/scripts/lokal/data.gd")
const Dasar = preload("res://games/the_last_dragon_2/scripts/lokal/dasar.gd")
const Aturan = preload("res://games/the_last_dragon_2/scripts/lokal/aturan.gd")

static var _hex: RegEx


static func _pjg(t: String) -> int:
	return t.length() if t.length() * 4 <= 64 else t.to_utf8_buffer().size()


## Penjaga terakhir sebelum disimpan (mesin.gd memanggilnya setelah setiap perubahan).
static func ekonomi(s: Dictionary) -> String:
	if s.gold < 0 or s.gold > K.MaxGold:
		return "emas harus 0..%d" % K.MaxGold
	if s.bank < 0 or s.bank > K.MaxBank:
		return "tabungan harus 0..%d" % K.MaxBank
	if s.bank_day < 0 or s.bank_day > Aturan.today() + 1:
		return "hari bunga bank tidak sah"
	if s.storage.size() > K.StorageSlots:
		return "peti simpan maksimal %d tumpukan" % K.StorageSlots
	if s.ledger.size() > K.LedgerKeep:
		return "riwayat transaksi terlalu panjang"
	if s.inventory.size() > K.MaxInventory:
		return "inventori maksimal %d tumpukan" % K.MaxInventory
	for list: Array in [s.inventory, s.storage]:
		var seen := {}
		for it: Dictionary in list:
			if it.id == "" or _pjg(it.id) > 64 or it.qty < 1 or it.qty > K.MaxStack or seen.has(it.id):
				return "tumpukan barang tidak sah"
			seen[it.id] = true
	return ""


static func state(s: Dictionary) -> String:
	if s.level < 1 or s.level > K.MaxLevel:
		return "level harus 1..%d" % K.MaxLevel
	if s.xp < 0:
		return "xp tidak boleh negatif"
	if s.max_hp < 1:
		return "max_hp harus minimal 1"
	if s.hp < 0 or s.hp > s.max_hp:
		return "hp harus 0..max_hp"
	if s.gold < 0:
		return "gold tidak boleh negatif"
	if s.map == "" or _pjg(s.map) > 64:
		return "map wajib diisi (maksimal 64 karakter)"
	if s.x < 0 or s.y < 0:
		return "posisi tidak boleh negatif"
	if not is_finite(s.fx) or not is_finite(s.fz) or not is_finite(s.yaw):
		return "posisi halus harus bilangan biasa"
	if s.pose_ms < 0 or s.last_world_ms < 0:
		return "cap waktu tidak boleh negatif"
	if not D.formasi.has(s.formation):
		return K.ErrUnknownFormation
	if not _teman(s):
		return "daftar teman tidak sah"
	if not _adapt(s.adapt):
		return "data adaptive difficulty tidak sah"
	if s.broken.size() > K.maxBrokenKept + K.MaxBreakBatch or s.chests.size() > D.d.peti.size():
		return "catatan dunia terlalu banyak"
	if s.energy_used < 0 or s.energy_used > K.MaxEnergy:
		return "energi terpakai harus 0..%d" % K.MaxEnergy
	if s.power_left < 0 or s.power_left > K.PowerBattles:
		return "sisa ramuan kekuatan tidak sah"
	if s.inventory.size() > K.MaxInventory:
		return "inventori maksimal %d tumpukan" % K.MaxInventory
	var err := ekonomi(s)
	if err != "":
		return err
	if not _dunia(s):
		return "data penjelajahan tidak sah"
	if Dasar.hero_by_id(s.hero).is_empty() or Dasar.hero_by_id(s.hero).get("ally_only", false):
		return K.ErrUnknownHero
	err = _pendamping(s)
	if err != "":
		return err
	for id: String in s.ally_hp:
		if not id in s.allies or s.ally_hp[id] < 0 or s.ally_hp[id] > K.AllyMaxHP:
			return "data HP pendamping tidak sah"
	err = _latihan(s)
	if err != "":
		return err
	if not _ujian(s):
		return "kemajuan hutan/wilayah tidak sah"
	if s.story < 0 or s.story > K.StoryEnd:
		return "kemajuan cerita tidak sah"
	if not _kemampuan(s) or not _pencapaian(s):
		return "data kemampuan/pencapaian tidak sah"
	if not _warga(s):
		return "data keakraban warga tidak sah"
	if s.outfit < 0 or s.outfit >= K.NumOutfits:
		return K.ErrUnknownOutfit
	for slot: String in s.equipment:
		if _pjg(s.equipment[slot]) > 64:
			return "id perlengkapan terlalu panjang"
	if not _penampilan(s):
		return "data penampilan tidak sah"
	return _misi(s.quests)


static func _teman(s: Dictionary) -> bool:
	if s.friends.size() > K.MaxFriends:
		return false
	var seen := {}
	for f: String in s.friends:
		if f == "" or _pjg(f) > K.MaxFriendName or seen.has(f.to_lower()):
			return false
		seen[f.to_lower()] = true
	return true


static func _adapt(a: Variant) -> bool:
	if a == null:
		return true
	if (a.factor != 0 and (a.factor < K.AdaptMin or a.factor > K.AdaptMax)) or a.recent.length() > K.AdaptWindow:
		return false
	for c: String in a.recent:
		if not c in [K.OutcomeEasy, K.OutcomeWin, K.OutcomeLose, K.OutcomeFlee]:
			return false
	return true


static func _dunia(s: Dictionary) -> bool:
	if s.visited.size() > D.d.jelajah.size() or s.secrets.size() > D.d.rahasia.size() or s.raid.kills < 0 or s.defended < 0:
		return false
	for m: String in s.visited:
		if not m in D.d.jelajah:
			return false
	for id: String in s.secrets:
		if not D.rahasia.has(id):
			return false
	return true


static func _pendamping(s: Dictionary) -> String:
	if s.soldiers < 0 or s.soldiers > K.MaxSoldiers:
		return K.ErrSoldiersMax
	if s.soldiers_rest < 0 or s.soldiers_rest > s.soldiers:
		return K.ErrSoldiersCount
	if s.allies.size() > D.d.pahlawan.size():
		return K.ErrPartyFull
	for i: int in s.allies.size():
		if not D.pahlawan.has(s.allies[i]) or s.allies.find(s.allies[i]) < i:
			return K.ErrUnknownHero
	return Aturan.check_party(s.allies, s.party)


static func _latihan(s: Dictionary) -> String:
	if s.soldier_level < 0 or s.soldier_level > K.MaxTrainLevel:
		return "level prajurit harus 0..%d" % K.MaxTrainLevel
	if s.hero_levels.size() > D.d.pahlawan.size():
		return K.ErrTrainKind
	for id: String in s.hero_levels:
		if not D.pahlawan.has(id) or s.hero_levels[id] < 1 or s.hero_levels[id] > K.MaxTrainLevel:
			return K.ErrTrainKind
	if s.training.size() > 2:
		return K.ErrTrainKind
	var seen := {}
	for j: Dictionary in s.training:
		if not j.kind in [K.TrainHero, K.TrainSoldier] or j.to_level < 2 or j.to_level > K.MaxTrainLevel or seen.has(j.kind):
			return K.ErrTrainKind
		seen[j.kind] = true
	return ""


static func _ujian(s: Dictionary) -> bool:
	if s.trials.size() > D.d.ujian.size():
		return false
	for m: String in s.trials:
		if not D.ujian.has(m) or m == K.MapHutanLebat or not _maju(s.trials[m]):
			return false
	return _maju(s.hutan)


static func _maju(h: Dictionary) -> bool:
	return h.wave >= 0 and h.wave <= K.HutanWaves and h.kills >= 0 and h.kills <= K.HutanBeasts


static func _kemampuan(s: Dictionary) -> bool:
	var used := 0
	for id: String in s.talent:
		var r: int = s.talent[id]
		if not D.kemampuan.has(id) or r < 0 or r > D.kemampuan[id].max:
			return false
		used += r
	return used <= maxi(0, s.level - 1)


static func _pencapaian(s: Dictionary) -> bool:
	var done: Array = s.achievements
	if done.size() > D.d.pencapaian.size() or s.achievements_taken.size() > done.size():
		return false
	for id: String in s.achievements_taken:
		if not id in done:
			return false
	for id: String in done:
		if not D.pencapaian.has(id):
			return false
	return s.wins >= 0 and s.crafted >= 0


static func _warga(s: Dictionary) -> bool:
	if s.reputation.size() > D.d.warga.size():
		return false
	for id: String in s.reputation:
		var r: Dictionary = s.reputation[id]
		if not D.warga.has(id) or r.p < 0 or r.p > K.RepMax or r.t < 0:
			return false
	return true


static func _penampilan(s: Dictionary) -> bool:
	var l: Dictionary = s.look
	if not l.gender in ["", K.GenderMale, K.GenderFemale]:
		return false
	for k: String in l:
		if l[k] is String and _pjg(l[k]) > 64:
			return false
	if _hex == null:
		_hex = RegEx.create_from_string("^#[0-9a-f]{6}\\z")
	for c: String in [l.hair_color, l.skin_color, l.eye_color]:
		if c != "" and _hex.search(c) == null:
			return false
	for v: int in [l.height, l.width, l.muscle, l.head, l.torso]:
		if v < K.BodyMin or v > K.BodyMax:
			return false
	if l.accessories.size() > K.MaxAccessories or s.wardrobe.size() > K.MaxWardrobe or s.receipts.size() > K.ReceiptsKeep:
		return false
	for list: Array in [l.accessories, s.wardrobe, s.receipts]:
		for id: String in list:
			if id == "" or _pjg(id) > 64:
				return false
	return true


static func _misi(qs: Array) -> String:
	if qs.size() > K.MaxQuests:
		return "catatan misi maksimal %d" % K.MaxQuests
	var seen := {}
	for q: Dictionary in qs:
		if q.id == "" or _pjg(q.id) > 64 or seen.has(q.id):
			return "id misi kosong, terlalu panjang, atau kembar"
		seen[q.id] = true
		if not q.status in [K.QuestActive, K.QuestDone, K.QuestClaimed]:
			return "status misi tidak dikenal"
		if q.progress < 0 or q.progress > 100000:
			return "kemajuan misi tidak masuk akal"
	return ""
