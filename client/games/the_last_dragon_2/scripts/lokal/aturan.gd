extends RefCounted
## Aturan di luar pertarungan: toko, bank, peti simpan, perlengkapan, tempa, kemampuan, pendamping, prajurit, latihan,
## warga, rumah, penampilan, dan hadiah dunia. Terjemahan internal/game item.go, economy.go, equipment.go,
## progress.go, ally.go, party.go, train.go, warga.go, house.go, hero.go, look.go, loot.go, avatar.go, friends.go.
## "" = berhasil, selain itu pesan galat server.

const K = preload("res://games/the_last_dragon_2/scripts/lokal/konst.gd")
const D = preload("res://games/the_last_dragon_2/scripts/lokal/data.gd")
const Dasar = preload("res://games/the_last_dragon_2/scripts/lokal/dasar.gd")


# --- toko ---

static func valid_shop(shop: String) -> bool:
	return shop == K.ShopPotion or shop == K.ShopFood or shop == K.ShopGear


static func _shop_buys(shop: String, it: Dictionary) -> bool:
	match shop:
		K.ShopFood: return it.kind == K.KindFood
		K.ShopGear: return it.kind == K.KindEquipment
	return it.kind != K.KindFood and it.kind != K.KindEquipment


static func buy_at(s: Dictionary, shop: String, id: String, qty: int) -> String:
	if shop != "" and not valid_shop(shop):
		return K.ErrUnknownShop
	if not D.barang.has(id):
		return K.ErrUnknownItem
	var def: Dictionary = D.barang[id]
	if qty < 1 or qty > K.MaxBuyQty:
		return K.ErrBadQty
	if def.buy_price <= 0:
		return K.ErrNotForSale
	if shop != "" and def.shop != shop:
		return K.ErrWrongShop
	if s.level < def.level:
		return K.ErrLevelLow
	var cost: int = def.buy_price * qty
	var disc := Dasar.shop_discount(s, def.shop)
	if disc > 0:
		cost = cost * (100 - disc) / 100
	if s.gold < cost:
		return K.ErrNoGold
	if not Dasar.can_add(s, id, qty):
		return K.ErrInventoryFull
	Dasar.add_item(s, id, qty)
	s.gold -= cost
	Dasar.record(s, K.LedgerBuy, "Membeli %s x%d" % [def.name, qty], -cost)
	Dasar.add_rep(s, D.d.penjaga_toko.get(def.shop, ""), 1)
	return ""


static func sell_at(s: Dictionary, shop: String, id: String, qty: int) -> String:
	if shop != "" and not valid_shop(shop):
		return K.ErrUnknownShop
	if not D.barang.has(id):
		return K.ErrUnknownItem
	var def: Dictionary = D.barang[id]
	if qty < 1 or qty > K.MaxBuyQty:
		return K.ErrBadQty
	if def.sell_price <= 0 or (shop != "" and not _shop_buys(shop, def)):
		return K.ErrNotBuyable
	var owned := Dasar.item_qty(s, id)
	if owned < qty:
		return K.ErrNotEnough
	if Dasar.worn(s, id) and owned - qty < 1:
		return K.ErrEquipped
	if not Dasar.add_gold(s, def.sell_price * qty):
		return K.ErrGoldMax
	Dasar.remove_item(s, id, qty)
	Dasar.record(s, K.LedgerSell, "Menjual %s x%d" % [def.name, qty], def.sell_price * qty)
	return ""


static func barter_at(s: Dictionary, shop: String, id: String, qty: int) -> String:
	if not valid_shop(shop):
		return K.ErrUnknownShop
	if not D.barang.has(id):
		return K.ErrUnknownItem
	var def: Dictionary = D.barang[id]
	if qty < 1 or qty > K.MaxBuyQty:
		return K.ErrBadQty
	if def.buy_price <= 0:
		return K.ErrNotForSale
	if def.shop != shop:
		return K.ErrWrongShop
	if s.level < def.level:
		return K.ErrLevelLow
	var need: int = (def.buy_price * qty + K.DiamondGold - 1) / K.DiamondGold
	if Dasar.item_qty(s, K.DiamondID) < need:
		return K.ErrNoDiamond
	if not Dasar.can_add(s, id, qty):
		return K.ErrInventoryFull
	Dasar.add_item(s, id, qty)
	Dasar.remove_item(s, K.DiamondID, need)
	Dasar.record(s, K.LedgerBarter, "Menukar %d berlian dengan %s x%d" % [need, def.name, qty], 0)
	return ""


## Menjalankan fn sekali untuk id permintaan `req` ("" = selalu).
static func once(s: Dictionary, req: String, fn: Callable) -> String:
	if req.to_utf8_buffer().size() > K.maxRequestID:
		return K.ErrBadRequestID
	if req != "" and req in s.receipts:
		return ""
	var err: String = fn.call()
	if err != "":
		return err
	if req != "":
		s.receipts.append(req)
		if s.receipts.size() > K.ReceiptsKeep:
			s.receipts = s.receipts.slice(s.receipts.size() - K.ReceiptsKeep)
	return ""


# --- bank ---

static func today() -> int:
	return Dasar.unix / K.realDaySeconds


static func bank_interest_due(s: Dictionary) -> int:
	if s.bank_day <= 0 or s.bank <= 0:
		return 0
	var days := mini(K.BankInterestMaxDays, maxi(0, today() - s.bank_day))
	return days * mini(s.bank, K.BankInterestCap) * K.BankInterestPermil / 1000


static func _accrue(s: Dictionary) -> void:
	var gain := mini(bank_interest_due(s), K.MaxBank - s.bank)
	if gain > 0:
		s.bank += gain
		Dasar.record(s, K.LedgerBank, "Bunga tabungan +%d emas (masuk ke bank)" % gain, 0)
	s.bank_day = today()


static func bank_claim(s: Dictionary) -> String:
	if not Dasar.in_village(s.map):
		return K.ErrBankFar
	_accrue(s)
	return ""


static func bank_deposit(s: Dictionary, amount: int) -> String:
	if amount < 1:
		return K.ErrBadAmount
	if not Dasar.in_village(s.map):
		return K.ErrBankFar
	if s.gold < amount:
		return K.ErrNoGold
	if s.bank > K.MaxBank - amount:
		return K.ErrBankFull
	_accrue(s)
	if s.bank > K.MaxBank - amount:
		return K.ErrBankFull
	s.gold -= amount
	s.bank += amount
	Dasar.record(s, K.LedgerBank, "Menabung %d emas" % amount, -amount)
	return ""


static func bank_withdraw(s: Dictionary, amount: int) -> String:
	if amount < 1:
		return K.ErrBadAmount
	if not Dasar.in_village(s.map):
		return K.ErrBankFar
	_accrue(s)
	if s.bank < amount:
		return K.ErrBankEmpty
	if s.gold > K.MaxGold - amount:
		return K.ErrGoldMax
	s.bank -= amount
	s.gold += amount
	Dasar.record(s, K.LedgerBank, "Mengambil %d emas" % amount, amount)
	return ""


# --- peti simpan ---

static func storage_put(s: Dictionary, id: String, qty: int) -> String:
	if not D.barang.has(id):
		return K.ErrUnknownItem
	if qty < 1 or qty > K.MaxStack:
		return K.ErrBadQty
	if not (s.house and s.map == K.MapRumahPemain):
		return K.ErrStorageFar
	var punya := Dasar.item_qty(s, id)
	if punya < qty:
		return K.ErrNotEnough
	if Dasar.worn(s, id) and punya - qty < 1:
		return K.ErrEquipped
	if not Dasar.can_add_to(s.storage, K.StorageSlots, id, qty):
		return K.ErrStorageFull
	Dasar.remove_item(s, id, qty)
	var ada := false
	for it: Dictionary in s.storage:
		if it.id == id:
			it.qty += qty
			ada = true
			break
	if not ada:
		s.storage.append({"id": id, "qty": qty})
	Dasar.record(s, K.LedgerStorage, "Simpan %s x%d" % [Dasar.item_name(id), qty], 0)
	return ""


static func storage_take(s: Dictionary, id: String, qty: int) -> String:
	if qty < 1 or qty > K.MaxStack:
		return K.ErrBadQty
	if not (s.house and s.map == K.MapRumahPemain):
		return K.ErrStorageFar
	if Dasar.qty_in(s.storage, id) < qty:
		return K.ErrNotStored
	if not Dasar.can_add(s, id, qty):
		return K.ErrInventoryFull
	for i: int in s.storage.size():
		if s.storage[i].id == id:
			s.storage[i].qty -= qty
			if s.storage[i].qty <= 0:
				s.storage.remove_at(i)
			break
	Dasar.add_item(s, id, qty)
	Dasar.record(s, K.LedgerStorage, "Ambil %s x%d" % [Dasar.item_name(id), qty], 0)
	return ""


# --- perlengkapan & barang ---

static func equip(s: Dictionary, id: String) -> String:
	if not D.barang.has(id):
		return K.ErrUnknownItem
	var def: Dictionary = D.barang[id]
	if def.kind != K.KindEquipment:
		return K.ErrNotEquippable
	if Dasar.item_qty(s, id) < 1:
		return K.ErrNotEnough
	if s.level < def.level:
		return K.ErrLevelLow
	if not Dasar.style_allows(def, Dasar.style_id(s)):
		return K.ErrWrongStyle
	if not s.equipment.has(def.slot):
		return K.ErrNotEquippable
	s.equipment[def.slot] = id
	return ""


static func unequip(s: Dictionary, slot: String) -> String:
	if not s.equipment.has(slot):
		return K.ErrBadSlot
	if s.equipment[slot] == "":
		return K.ErrNothingWorn
	s.equipment[slot] = ""
	return ""


static func use_item(s: Dictionary, id: String) -> String:
	if id == K.PowerPotionID:
		if Dasar.item_qty(s, id) < 1:
			return K.ErrNoPower
		Dasar.remove_item(s, id, 1)
		s.power_left = K.PowerBattles
		Dasar.gain_energy(s, K.EnergyPowerPotion)
		return ""
	if not D.barang.has(id):
		return K.ErrUnknownItem
	var heal: int = K.PotionHeal
	if D.barang[id].kind == K.KindFood:
		heal = D.barang[id].heal
		if Dasar.item_qty(s, id) < 1:
			return K.ErrNotEnough
	elif id != K.PotionID:
		return K.ErrNotUsable
	elif Dasar.item_qty(s, id) < 1:
		return K.ErrNoPotion
	if s.hp >= s.max_hp:
		return K.ErrFullHP
	Dasar.remove_item(s, id, 1)
	s.hp = mini(s.max_hp, s.hp + heal)
	return ""


static func rest(s: Dictionary) -> String:
	if not Dasar.in_village(s.map):
		return K.ErrCannotRest
	if s.hp >= s.max_hp and s.energy_used == 0:
		return K.ErrFullHP
	s.hp = s.max_hp
	s.energy_used = 0
	return ""


# --- tempa, kemampuan, pencapaian ---

static func craft(s: Dictionary, id: String, qty: int) -> String:
	if not D.resep.has(id):
		return K.ErrUnknownRecipe
	if qty < 1 or qty > K.maxCraft:
		return K.ErrBadQty
	if not Dasar.in_village(s.map):
		return K.ErrCraftFar
	var needs: Array = D.resep[id].needs
	for n: Dictionary in needs:
		if Dasar.item_qty(s, n.id) < n.qty * qty:
			return K.ErrNotEnough
	var probe := {"inventory": s.inventory.duplicate(true)}
	for n: Dictionary in needs:
		Dasar.remove_item(probe, n.id, n.qty * qty)
	if not Dasar.add_item(probe, id, qty):
		return K.ErrInventoryFull
	s.inventory = probe.inventory
	s.crafted += qty
	Dasar.check_achievements(s)
	return ""


static func learn_talent(s: Dictionary, id: String) -> String:
	if not D.kemampuan.has(id):
		return K.ErrUnknownTalent
	var t: Dictionary = D.kemampuan[id]
	if Dasar.rank(s, id) >= t.max:
		return K.ErrTalentMax
	if t.needs != "" and Dasar.rank(s, t.needs) < t.need_rank:
		return K.ErrTalentLocked
	if Dasar.talent_points(s) < 1:
		return K.ErrNoTalentPoints
	s.talent[id] = Dasar.rank(s, id) + 1
	if id == "vitalitas" or id == "benteng":
		s.max_hp = Dasar.max_hp_now(s)
	Dasar.check_achievements(s)
	return ""


static func claim_achievement(s: Dictionary, id: String) -> String:
	if not D.pencapaian.has(id):
		return K.ErrUnknownAchievement
	if not id in s.achievements:
		return K.ErrAchievementLocked
	if id in s.achievements_taken:
		return K.ErrAchievementTaken
	var a: Dictionary = D.pencapaian[id]
	s.achievements_taken.append(id)
	Dasar.gain_gold(s, a.gold)
	Dasar.record(s, K.LedgerQuest, "Hadiah pencapaian " + a.name, a.gold)
	return ""


# --- pahlawan, rumah, warga ---

static func set_hero(s: Dictionary, id: String) -> String:
	if id == "" or not D.pahlawan.has(id) or D.pahlawan[id].get("ally_only", false):
		return K.ErrUnknownHero
	s.hero = id
	var st := Dasar.style_id(s)
	for slot: String in [K.SlotWeapon, K.SlotOffhand]:
		var def: Variant = D.barang.get(s.equipment[slot])
		if def != null and not Dasar.style_allows(def, st):
			s.equipment[slot] = ""
	return ""


static func set_outfit(s: Dictionary, n: int) -> String:
	if n < 0 or n >= K.NumOutfits:
		return K.ErrUnknownOutfit
	s.outfit = n
	s.look.skin = ""
	return ""


static func set_avatar(s: Dictionary, id: String) -> String:
	if id != "" and not id in D.d.avatar:
		return K.ErrUnknownAvatar
	s.avatar = id
	return ""


static func buy_house(s: Dictionary) -> String:
	if s.house:
		return K.ErrHouseOwned
	if s.map != K.MapDesaAwal:
		return K.ErrHouseFar
	if s.gold < K.HousePrice:
		return K.ErrNoGold
	s.gold -= K.HousePrice
	s.house = true
	Dasar.record(s, K.LedgerHouse, "Membeli rumah di Desa Awal", -K.HousePrice)
	Dasar.check_achievements(s)
	return ""


static func talk_to(s: Dictionary, id: String) -> String:
	if not D.warga.has(id):
		return K.ErrUnknownWarga
	var r: Dictionary = s.reputation.get(id, {"p": 0, "t": 0, "l": 0})
	r.t += 1
	if r.l == 0 or Dasar.unix - r.l >= K.RepTalkCooldownSec:
		r.p = mini(K.RepMax, r.p + 1)
		r.l = Dasar.unix
	s.reputation[id] = r
	Dasar.check_achievements(s)
	return ""


static func remove_friend(s: Dictionary, nama: String) -> String:
	for i: int in s.friends.size():
		if s.friends[i].to_lower() == nama.to_lower():
			s.friends.remove_at(i)
			return ""
	return K.ErrNotFriend


# --- pendamping & prajurit ---

static func buy_ally(s: Dictionary, id: String) -> String:
	if id == "" or not D.pahlawan.has(id):
		return K.ErrUnknownHero
	var h: Dictionary = D.pahlawan[id]
	if id in s.allies:
		return K.ErrAllyOwned
	if s.gold < h.price:
		return K.ErrNoGold
	s.gold -= h.price
	s.allies.append(id)
	Dasar.record(s, K.LedgerPurchase, "Merekrut " + h.name, -h.price)
	if s.party.size() < K.MaxParty:
		s.party.append(id)
	return ""


static func check_party(owned: Array, party: Array) -> String:
	if party.size() > K.MaxParty:
		return K.ErrPartyFull
	for i: int in party.size():
		if not party[i] in owned:
			return K.ErrAllyNotOwn
		if party.find(party[i]) < i:
			return K.ErrPartyRepeat
	return ""


static func set_party(s: Dictionary, ids: Array) -> String:
	var err := check_party(s.allies, ids)
	if err == "":
		s.party = ids.duplicate()
	return err


static func ensure_ally_health(s: Dictionary) -> void:
	for id: String in s.allies:
		if not s.ally_hp.has(id):
			s.ally_hp[id] = K.AllyMaxHP


## HP pendamping yang dimiliki; -1 bila bukan miliknya.
static func ally_hp(s: Dictionary, id: String) -> int:
	return s.ally_hp.get(id, K.AllyMaxHP) if id in s.allies else -1


## Mengembalikan sisa HP setelah terkena serangan.
static func damage_ally(s: Dictionary, id: String, damage: int) -> int:
	ensure_ally_health(s)
	if damage >= 1 and id in s.party:
		s.ally_hp[id] = maxi(0, s.ally_hp.get(id, 0) - damage)
	return s.ally_hp.get(id, 0)


static func heal_ally(s: Dictionary, id: String, amount: int) -> String:
	if amount < 1 or not id in s.party or not id in s.allies:
		return K.ErrAllyUnavailable
	ensure_ally_health(s)
	if s.ally_hp[id] >= K.AllyMaxHP:
		return K.ErrAllyFullHP
	s.ally_hp[id] = mini(K.AllyMaxHP, s.ally_hp[id] + amount)
	return ""


## Penangan POST /v1/allies/heal: satu ramuan untuk satu pendamping.
static func heal_ally_potion(s: Dictionary, id: String) -> String:
	var hp := ally_hp(s, id)
	if hp < 0:
		return K.ErrAllyUnavailable
	if hp >= K.AllyMaxHP:
		return K.ErrAllyFullHP
	if not Dasar.remove_item(s, K.PotionID, 1):
		return K.ErrNoPotion
	return heal_ally(s, id, K.PotionHeal)


static func buy_soldier(s: Dictionary) -> String:
	if s.soldiers >= K.MaxSoldiers:
		return K.ErrSoldiersMax
	if s.gold < K.SoldierPrice:
		return K.ErrNoGold
	s.gold -= K.SoldierPrice
	s.soldiers += 1
	Dasar.record(s, K.LedgerPurchase, "Merekrut prajurit", -K.SoldierPrice)
	return ""


static func set_active_soldiers(s: Dictionary, n: int) -> String:
	if n < 0 or n > s.soldiers:
		return K.ErrSoldiersCount
	s.soldiers_rest = s.soldiers - n
	return ""


static func squad_level(s: Dictionary) -> int:
	return maxi(1, s.soldier_level)


static func set_formation(s: Dictionary, id: String) -> String:
	if not D.formasi.has(id):
		return K.ErrUnknownFormation
	s.formation = id
	return ""


# --- latihan ---

static func hero_level(s: Dictionary, id: String) -> int:
	return maxi(1, s.hero_levels.get(id, 0))


static func start_train(s: Dictionary, kind: String, target: String) -> String:
	if s.map != K.MapAula:
		return K.ErrTrainLocation
	var from := 1
	var gold: int = K.HeroTrainGold
	var energi: int = K.HeroTrainEnergy
	var sec: int = K.HeroTrainSec
	if kind == K.TrainHero:
		if not target in s.allies:
			return K.ErrAllyNotOwn
		from = hero_level(s, target)
	elif kind == K.TrainSoldier:
		if s.soldiers < 1:
			return K.ErrTrainNoSquad
		target = ""
		from = squad_level(s)
		gold = K.SoldierTrainGold
		energi = K.SoldierTrainEnergy
		sec = K.SoldierTrainSec
	else:
		return K.ErrTrainKind
	for j: Dictionary in s.training:
		if j.kind == kind:
			return K.ErrTrainBusy
	if from >= K.MaxTrainLevel:
		return K.ErrTrainMax
	gold *= from
	sec *= from
	if s.gold < gold:
		return K.ErrNoGold
	if Dasar.item_qty(s, K.KartuKeahlianID) < 1:
		return K.ErrTrainNoCard
	if Dasar.energy(s) < energi:
		return K.ErrNoEnergy
	s.gold -= gold
	Dasar.record(s, K.LedgerPurchase, "Biaya latihan", -gold)
	Dasar.remove_item(s, K.KartuKeahlianID, 1)
	Dasar.spend_energy(s, energi)
	s.training.append({"kind": kind, "target": target, "to_level": from + 1, "ready_at": Dasar.unix + sec})
	return ""


static func claim_train(s: Dictionary, kind: String) -> String:
	for i: int in s.training.size():
		var j: Dictionary = s.training[i]
		if j.kind != kind:
			continue
		if Dasar.unix < j.ready_at:
			return K.ErrTrainNotReady
		if kind == K.TrainHero:
			s.hero_levels[j.target] = j.to_level
		elif kind == K.TrainSoldier:
			s.soldier_level = j.to_level
		s.training.remove_at(i)
		return ""
	return K.ErrTrainNone


# --- penampilan ---

static func buy_cosmetic(s: Dictionary, id: String) -> String:
	if not D.kosmetik.has(id):
		return K.ErrCosmeticUnknown
	var c: Dictionary = D.kosmetik[id]
	if c.price == 0:
		return K.ErrCosmeticFree
	if id in s.wardrobe:
		return K.ErrCosmeticOwned
	if s.level < c.level:
		return K.ErrLevelLow
	if s.gold < c.price:
		return K.ErrNoGold
	if s.wardrobe.size() >= K.MaxWardrobe:
		return K.ErrWardrobeFull
	s.gold -= c.price
	s.wardrobe.append(id)
	Dasar.record(s, K.LedgerBuy, "Membeli kosmetik " + c.name, -c.price)
	return ""


static func _check_cosmetic(s: Dictionary, id: String, cat: String) -> String:
	if id == "":
		return ""
	if not D.kosmetik.has(id):
		return K.ErrCosmeticUnknown
	var c: Dictionary = D.kosmetik[id]
	if c.category != cat:
		return K.ErrWrongCategory
	if c.price != 0 and not id in s.wardrobe:
		return K.ErrCosmeticNotOwn
	return ""


static func set_look(s: Dictionary, l: Dictionary) -> String:
	for part: String in ["gender", "face", "eyes", "nose", "mouth", "brow", "beard", "body"]:
		if l[part] == "":
			continue
		var ok := false
		for o: Dictionary in D.d.pilihan[part]:
			ok = ok or o.id == l[part]
		if not ok:
			return "%s: %s" % [K.ErrUnknownLook, part]
	for p: Array in [[l.hair_color, D.d.rambut], [l.skin_color, D.d.kulit], [l.eye_color, D.d.mata]]:
		if p[0] != "" and not p[0] in p[1]:
			return K.ErrUnknownLook + ": warna"
	for v: int in [l.height, l.width, l.muscle, l.head, l.torso]:
		if v < K.BodyMin or v > K.BodyMax:
			return "%s: ukuran tubuh harus %d..%d" % [K.ErrUnknownLook, K.BodyMin, K.BodyMax]
	for p: Array in [[l.skin, K.CatSkin], [l.hair, K.CatHair], [l.clothes, K.CatClothes], [l.pants, K.CatPants], [l.gloves, K.CatGloves], [l.hat, K.CatHat], [l.cape, K.CatCape]]:
		var err := _check_cosmetic(s, p[0], p[1])
		if err != "":
			return err
	if l.accessories.size() > K.MaxAccessories:
		return "%s: aksesori maksimal %d" % [K.ErrUnknownLook, K.MaxAccessories]
	for i: int in l.accessories.size():
		var id: String = l.accessories[i]
		if l.accessories.find(id) < i or id == "":
			return K.ErrUnknownLook + ": aksesori ganda"
		var err := _check_cosmetic(s, id, K.CatAcc)
		if err != "":
			return err
	l = l.duplicate(true)
	l.made = true
	if l.gender == K.GenderFemale:
		l.beard = ""
	if l.skin != "":
		s.outfit = D.kosmetik[l.skin].outfit
	s.look = l
	return ""


# --- hadiah dunia (loot.go) ---

static func _dist(s: Dictionary, x: int, z: int) -> float:
	return Dasar.hypot(s.fx - (x + 0.5), s.fz - (z + 0.5))


static func _throttle(s: Dictionary, ketat: bool) -> String:
	if ketat and s.last_world_ms > 0 and Dasar.ms - s.last_world_ms < K.MinWorldGapMs:
		return K.ErrTooFast
	s.last_world_ms = Dasar.ms
	return ""


static func _loot_add(loot: Dictionary, id: String, qty: int) -> void:
	for it: Dictionary in loot.items:
		if it.id == id:
			it.qty += qty
			return
	loot.items.append({"id": id, "qty": qty})


static func _scale(level: int, acak: RefCounted, lo: int, hi: int) -> int:
	return (lo + acak.intn(hi - lo + 1)) * (10 + mini(level, 30)) / 10


## Undian satu benda: [emas, barang].
static func _roll_break(kind: String, level: int, acak: RefCounted) -> Array:
	var r: int = acak.intn(100)
	match kind:
		K.KindRumput:
			if r < 20: return [_scale(level, acak, 1, 3), ""]
			if r < 24: return [0, K.PotionID]
		K.KindPohon:
			if r < 35: return [_scale(level, acak, 3, 9), ""]
			if r < 43: return [0, K.PotionID]
			if r < 45: return [0, K.DiamondID]
			if r < 48: return [0, K.PowerPotionID]
		K.KindBatu:
			if r < 35: return [_scale(level, acak, 5, 14), ""]
			if r < 39: return [0, K.PotionID]
			if r < 44: return [0, K.DiamondID]
			if r < 48: return [0, K.PowerPotionID]
	return [0, ""]


const BAHAN := {K.KindPohon: K.KayuID, K.KindBatu: K.BatuID, K.KindRumput: K.SeratID}


static func _prune_broken(s: Dictionary) -> void:
	for k: String in s.broken.keys():
		if Dasar.unix - s.broken[k] >= K.BreakRespawnSec:
			s.broken.erase(k)
	while s.broken.size() > K.maxBrokenKept:
		var tua := ""
		for k: String in s.broken:
			if tua == "" or s.broken[k] < s.broken[tua]:
				tua = k
		s.broken.erase(tua)


static func break_objects(s: Dictionary, targets: Array, acak: RefCounted, loot: Dictionary, ketat: bool) -> String:
	if targets.is_empty() or targets.size() > K.MaxBreakBatch:
		return K.ErrBadObject
	if not D.d.peta_ukuran.has(s.map):
		return K.ErrBadObject
	var info: Dictionary = D.d.peta_ukuran[s.map]
	for t: Dictionary in targets:
		if not BAHAN.has(t.kind):
			return K.ErrBadObject
		if t.x < 0 or t.z < 0 or t.x >= info.Width or t.z >= info.Height:
			return K.ErrBadObject
		if _dist(s, t.x, t.z) > K.BreakReach:
			return K.ErrTooFar
	var err := _throttle(s, ketat)
	if err != "":
		return err
	_prune_broken(s)
	for t: Dictionary in targets:
		var key := "%s|%s|%d|%d" % [s.map, t.kind, t.x, t.z]
		if s.broken.has(key):
			continue
		s.broken[key] = Dasar.unix
		loot.broken += 1
		var h := _roll_break(t.kind, s.level, acak)
		loot.gold += h[0]
		if h[1] != "":
			_loot_add(loot, h[1], 1)
		_loot_add(loot, BAHAN[t.kind], 1)
	_grant(s, loot)
	return ""


static func _grant(s: Dictionary, loot: Dictionary) -> void:
	Dasar.gain_gold(s, loot.gold)
	for it: Dictionary in loot.items:
		Dasar.add_item(s, it.id, it.qty)


static func open_chest(s: Dictionary, id: String, acak: RefCounted, loot: Dictionary, ketat: bool) -> String:
	if not D.peti.has(id):
		return K.ErrUnknownChest
	var c: Dictionary = D.peti[id]
	if s.map != c.map or _dist(s, c.x, c.y) > K.ChestReach:
		return K.ErrTooFar
	var err := _throttle(s, ketat)
	if err != "":
		return err
	if s.chests.has(id) and Dasar.unix - s.chests[id] < K.ChestRespawnSec:
		return K.ErrChestEmpty
	s.chests[id] = Dasar.unix
	loot.broken = 1
	var pool: Array = D.d.isi_peti[str(c.tier)].duplicate()
	for n: int in K.ChestRewards:
		var total := 0
		for e: Dictionary in pool:
			total += e.weight
		var r: int = acak.intn(total)
		for i: int in pool.size():
			var e: Dictionary = pool[i]
			if r < e.weight:
				if e.id == "":
					loot.gold += (40 + acak.intn(41)) * c.tier * (10 + mini(s.level, 30)) / 10
				else:
					_loot_add(loot, e.id, e.qty)
				pool.remove_at(i)
				break
			r -= e.weight
	_grant(s, loot)
	return ""


static func world_view(s: Dictionary, map_id: String) -> Array:
	var out := []
	for key: String in s.broken:
		if not key.begins_with(map_id + "|"):
			continue
		var p := key.split("|")
		var left: int = K.BreakRespawnSec - (Dasar.unix - s.broken[key])
		if p.size() == 4 and left > 0:
			out.append({"kind": p[1], "x": int(p[2]), "z": int(p[3]), "left": left})
	for c: Dictionary in D.d.peti:
		if c.map == map_id and s.chests.has(c.id):
			var left: int = K.ChestRespawnSec - (Dasar.unix - s.chests[c.id])
			if left > 0:
				out.append({"id": c.id, "x": c.x, "z": c.y, "left": left})
	return out
