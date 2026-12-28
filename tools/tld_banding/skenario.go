package main

import (
	"encoding/json"
	"fmt"
	"math"
	"strings"

	"github.com/MiftahulKhoiri/Game_server/internal/game"
)

const hari = int64(86_400_000)

// jamDunia memajukan jam ke jam permainan `h` pada hari dunia dengan sisa bagi 3 = `sisa` (1 malam serbuan, 2 pasar).
func (k *rekam) jamDunia(sisa int64, h float64) {
	unix := k.ms/1000 + 1
	for game.WorldDay(unix)%3 != sisa || math.Abs(game.WorldHour(unix)-h) > 0.1 {
		unix++
	}
	k.ms = unix*1000 + 7
}

// gerak menyimpan posisi (petak tengah) setelah menunggu `detik`.
func (k *rekam) gerak(peta string, x, y int, detik float64) int {
	k.ms += int64(detik * 1000)
	s := k.st
	s.Map, s.X, s.Y, s.FX, s.FZ, s.Yaw = peta, x, y, float64(x)+0.5, float64(y)+0.5, 0.25
	return k.do("PUT", "/v1/players/me/save", M{"version": k.ver, "state": s})
}

// ke: gerak ke petak yang bisa diinjak terdekat; harus berhasil.
func (k *rekam) ke(peta string, x, y int, detik float64) {
	for r := 0; r < 9; r++ {
		for dy := -r; dy <= r; dy++ {
			for dx := -r; dx <= r; dx++ {
				if game.Walkable(peta, x+dx, y+dy) {
					k.wajib(k.gerak(peta, x+dx, y+dy, detik), fmt.Sprintf("ke %s %d,%d", peta, x, y))
					return
				}
			}
		}
	}
	panic("tidak ada petak: " + peta)
}

func (k *rekam) aksi(a string) int { return k.do("POST", "/v1/battle/action", M{"action": a}) }

// tarung memulai lalu menyelesaikan satu pertarungan. Mengembalikan status akhir ("" bila tidak bisa mulai).
func (k *rekam) tarung(mulai any, jeda int64) string {
	if k.do("POST", "/v1/battle/start", mulai) != 201 {
		return ""
	}
	urut := []string{"skill1", "attack", "petir", "udara", "defend", "attack", "skill2", "dodge", "attack", "potion", "attack"}
	for i := 0; k.bt != nil; i++ {
		k.ms += jeda + k.r.Int64N(jeda+1)
		if i%9 == 8 {
			k.do("GET", "/v1/battle", nil)
		} else {
			k.aksi(urut[i%len(urut)])
		}
		if i > 5000 {
			panic("pertarungan tidak selesai")
		}
	}
	var r struct{ Status string }
	cek(json.Unmarshal(k.jawab, &r))
	return r.Status
}

func kuat(s *game.State) {
	s.Level, s.HP, s.MaxHP, s.Gold = 60, 502, 502, 50000
	s.Inventory = []game.Item{{ID: "ramuan", Qty: 900}, {ID: "pedang_legenda", Qty: 1}, {ID: "zirah_legenda", Qty: 1}, {ID: "helm_legenda", Qty: 1},
		{ID: "sepatu_legenda", Qty: 1}, {ID: "perisai_legenda", Qty: 1}, {ID: "ramuan_kekuatan", Qty: 50}, {ID: "kartu_keahlian", Qty: 40}}
	s.Equipment = game.Equipment{Weapon: "pedang_legenda", Armor: "zirah_legenda", Helmet: "helm_legenda", Boots: "sepatu_legenda", Offhand: "perisai_legenda"}
}

func (k *rekam) menang(mulai any) {
	for i := 0; i < 60; i++ {
		s := k.st
		if s.HP < s.MaxHP || s.EnergyUsed > 0 {
			k.ubah(func(s *game.State) { s.HP, s.EnergyUsed = s.MaxHP, 0 })
		}
		if k.st.PowerLeft == 0 {
			k.do("POST", "/v1/inventory/use", M{"item": "ramuan_kekuatan"})
		}
		if k.tarung(mulai, 700) == "won" {
			return
		}
		if k.st.Map != s.Map { // kalah: kembali ke tempat semula lewat jalan yang sah
			if k.gerak(s.Map, s.X, s.Y, 600) != 200 {
				panic("tidak bisa kembali: " + string(k.jawab))
			}
		}
	}
	panic(fmt.Sprintf("tidak pernah menang: %v", mulai))
}

func (k *rekam) wajib(kode int, apa string) {
	if kode != 200 {
		panic(apa + ": " + string(k.jawab))
	}
}

func (k *rekam) skenario() {
	k.catat("cerita dari awal sampai tamat")
	k.set(game.NewState(), nil)
	k.do("GET", "/v1/players/me", nil)
	k.semuaBaca()
	k.do("POST", "/v1/battle/start", nil)
	for k.bt != nil {
		k.ms += 950
		k.aksi("attack")
	}
	k.ubah(kuat)
	k.cerita()

	k.catat("semua musuh & bos")
	k.semuaMusuh()
	k.catat("ekonomi")
	k.ekonomi()
	k.catat("pendamping, prajurit, latihan")
	k.pasukan()
	k.catat("dunia: peti, benda, rahasia, serbuan, warga")
	k.dunia()
	k.catat("cabang jarang")
	k.jarang()
	k.catat("lemari pakaian")
	k.lemari()
	k.catat("gerak")
	k.gerakan()
	k.catat("badan permintaan & galat")
	k.galat()
}

func (k *rekam) semuaBaca() {
	for _, p := range []string{"/v1/players/me", "/v1/time", "/v1/quests", "/v1/heroes", "/v1/wardrobe", "/v1/progress", "/v1/story", "/v1/world/events",
		"/v1/world?map=desa_awal", "/v1/world?map=hutan_lebat", "/v1/world", "/v1/world?map=tidak%20ada", "/v1/shop", "/v1/shop?shop=toko", "/v1/shop?shop=makan",
		"/v1/shop?shop=peralatan", "/v1/shop?shop=semua", "/v1/shop?shop=ngawur", "/v1/battle"} {
		k.do("GET", p, nil)
	}
}

func (k *rekam) cerita() {
	bicara := func(npc string) int { return k.do("POST", "/v1/story/talk", M{"npc": npc}) }
	bicara("elara")
	bicara("kepala_suku") // terlalu jauh dari titik awal
	k.ke("desa_awal", 40, 9, 60)
	k.wajib(bicara("kepala_suku"), "kepala desa")
	k.gerak("istana_kegelapan", 15, 5, 600) // terkunci
	k.ke("perbatasan", 22, 5, 120)
	k.do("POST", "/v1/hutan/brief", M{})
	k.do("POST", "/v1/hutan/brief", nil)
	k.do("POST", "/v1/quests/accept", M{"quest": "kebun_babi"})
	k.do("POST", "/v1/quests/accept", M{"quest": "serigala_perbatasan"})
	k.do("POST", "/v1/quests/claim", M{"quest": "kebun_babi"})
	for i := 0; i < 4; i++ {
		k.menang(M{"enemy": "babi_hutan"})
		k.menang(M{"enemy": "serigala_hutan"})
	}
	k.do("GET", "/v1/quests", nil)
	for _, q := range []string{"kebun_babi", "serigala_perbatasan", "kebun_babi", "ramuan_nenek"} {
		k.do("POST", "/v1/quests/claim", M{"quest": q})
	}
	k.ke("hutan_lebat", 26, 5, 120)
	k.wajib(bicara("penjaga_hutan"), "penjaga hutan")
	k.do("GET", "/v1/story", nil)
	for _, t := range game.Trials {
		if t.Map != "hutan_lebat" {
			d := pintuKe(t.Map)
			k.ke(t.Map, d.AtX, d.AtY, 200)
		}
		for w := 1; w <= 3; w++ {
			k.do("POST", "/v1/battle/start", M{"enemy": fmt.Sprintf("%s%d", t.BossPrefix, w)}) // belum waktunya
			for !k.st.Trial(t.Map).BossReadyOn(t.Map) {
				if k.st.Trial(t.Map).Kills == 3 { // singkat: sisanya diisi langsung
					k.ubah(func(s *game.State) {
						p := s.Trial(t.Map)
						p.Kills = p.NeedOn(t.Map) - 2
						if t.Map == "hutan_lebat" {
							s.Hutan = p
						} else {
							s.Trials[t.Map] = p
						}
					})
				}
				k.menang(nil)
			}
			k.do("POST", "/v1/battle/start", M{"enemy": fmt.Sprintf("%s%d", t.BossPrefix, w%3+1)}) // bos tahap lain
			if k.bt != nil {
				panic("bos salah")
			}
			if t.Map == "hutan_lebat" && w == 1 {
				k.do("POST", "/v1/battle/start", M{"boss": true}) // terlalu jauh dari singgasana
				k.ke(t.Map, t.BossX, t.BossY, 200)
			}
			k.menang(M{"enemy": fmt.Sprintf("%s%d", t.BossPrefix, w)})
		}
		k.do("POST", "/v1/battle/start", M{"boss": true})
		k.do("GET", "/v1/story", nil)
	}
	k.do("POST", "/v1/quests/accept", M{"quest": "sisa_pasukan"})
	k.ke("gua_batu", 7, 14, 200)
	bicara("batu_sihir")
	k.menang(M{"boss": true})
	k.do("POST", "/v1/quests/accept", M{"quest": "sisa_pasukan"})
	k.menang(M{"boss": true}) // Panglima boleh dilawan lagi
	for i := 0; i < 5; i++ {
		k.menang(M{"enemy": []string{"orc_gua", "orc_penjaga", "orc_buas"}[i%3]})
	}
	k.do("POST", "/v1/quests/claim", M{"quest": "sisa_pasukan"})
	k.wajib(bicara("batu_sihir"), "batu sihir")
	k.gerak("istana_kegelapan", 15, 5, 300)
	k.wajib(bicara("orc_tua"), "orc tua")
	k.ke("istana_kegelapan", 15, 14, 300)
	k.gerak("ruang_takhta", 10, 13, 300)
	k.ubah(func(s *game.State) { // cukup kuat untuk dua bos terakhir
		s.Level, s.XP = 100, 0
		s.Talent = map[string]int{"tajam": 5, "kulit_tebal": 5, "vitalitas": 5, "mata_elang": 3, "hemat_tenaga": 3, "benteng": 3}
		s.MaxHP = s.MaxHPNow()
		s.Allies, s.Party = []string{"penyihir", "ksatria", "pendekar_tombak"}, []string{"penyihir", "ksatria", "pendekar_tombak"}
	})
	k.menang(M{"boss": true})
	k.do("POST", "/v1/battle/start", M{"boss": true}) // Aldragor sudah bebas
	k.ke("ruang_takhta", 10, 13, 300)
	k.menang(M{"boss": true})
	k.do("POST", "/v1/battle/start", M{"boss": true})
	k.ke("desa_awal", 40, 8, 900)
	k.wajib(bicara("kepala_suku"), "epilog")
	bicara("kepala_suku")
	if k.st.Story != game.StoryEnd {
		panic("cerita tidak tamat")
	}
	k.semuaBaca()
	for _, a := range append(game.Achievements, game.AchievementDef{ID: "ngawur"}) {
		k.do("POST", "/v1/achievements/claim", M{"achievement": a.ID})
		k.do("POST", "/v1/achievements/claim", M{"achievement": a.ID})
	}
}

func pintuKe(peta string) game.Door {
	for _, d := range game.Doors {
		if d.To == peta && d.Map != "desa_awal" {
			return d
		}
	}
	panic(peta)
}

// daftarMusuh dibaca dari kemungkinan id di semua peta (EnemyByID mengenal semuanya).
var musuh = strings.Fields(`tikus_sawah goblin_penyerbu orc_penyerbu rubah_tulang_penyerbu babi_tulang_penyerbu serigala_tulang_penyerbu
 beruang_tulang_penyerbu belalang_raksasa ular_sawah babi_hutan ular_hutan serigala_hutan serigala_alfa kancil_hutan rubah_hutan ular_belang babi_bertaring
 serigala_hitam beruang_hutan kelelawar_hutan goblin_penjaga goblin goblin_pemburu ogre_rawa ogre_batu orc_gua orc_penjaga orc_buas rubah_tulang ular_tulang
 babi_tulang serigala_tulang beruang_tulang rubah_lava ular_lava babi_lava serigala_lava beruang_lava rubah_batu ular_batu babi_batu serigala_batu beruang_batu
 rubah_bayangan ular_bayangan babi_bayangan serigala_bayangan beruang_bayangan naga_bayangan naga_api kelelawar_istana prajurit_kutukan orc_kegelapan
 iblis_bayangan kelelawar_gua golem_kerikil golem_lava goblin_hutan_1 goblin_hutan_2 goblin_hutan_3 kepala_goblin_1 kepala_goblin_2 kepala_goblin_3
 ogre_gunung_1 ogre_gunung_2 ogre_gunung_3 raja_goblin aldragor malzareth`)

func (k *rekam) semuaMusuh() {
	formasi := []string{"", "perisai", "tombak", "pemanah", "lingkaran", "serbu"}
	n := 0
	for _, id := range musuh {
		e, ok := game.EnemyByID(id)
		if !ok {
			panic("musuh tidak ada: " + id)
		}
		for _, malam := range []float64{12, 23} {
			sisa := int64(0)
			if e.Raid {
				sisa = 1
			}
			for v := 0; v < 2; v++ { // tanpa dan dengan pasukan
				k.jamDunia(sisa, malam)
				s := game.NewState()
				kuat(&s)
				s.Level = max(1, e.MinLevel) + k.r.IntN(12)
				if e.Boss {
					s.Level = 30 + k.r.IntN(60)
				}
				s.MaxHP = s.MaxHPNow()
				s.HP = s.MaxHP
				s.Story = k.r.IntN(13)
				s.Hutan = game.HutanProgress{Wave: k.r.IntN(3), Kills: k.r.IntN(12), Briefed: true}
				s.Trials = map[string]game.HutanProgress{"gua_goblin": {Wave: k.r.IntN(3), Kills: 3}, "gunung_batu": {Wave: k.r.IntN(3), Kills: 24}}
				if len(e.Zones) > 0 {
					s.Map, s.X, s.Y = e.Zones[0], 5, 5
					s.PlaceAtTileCenter()
				}
				s.Hero = game.Heroes[n%5].ID
				if s.Hero != "ksatria" {
					s.Equipment.Weapon, s.Equipment.Offhand = "pedang_naga_purba", ""
				}
				if v == 1 {
					for _, h := range game.Heroes {
						s.Allies = append(s.Allies, h.ID)
					}
					for i := 0; i < 1+n%3; i++ {
						s.Party = append(s.Party, game.Heroes[(n+i)%5].ID)
					}
					s.Soldiers = []int{0, 1, 5, 25, 50}[n%5]
					s.SoldiersRest = s.Soldiers / 5
					s.SoldierLevel = n % 7
					s.Formation = formasi[n%6]
					s.HeroLevels = map[string]int{"penyihir": 1 + n%10, "ksatria": 3}
				}
				n++
				mulai := M{"enemy": id, "wounds": n % 5}
				if e.Boss {
					for _, t := range game.Trials {
						if strings.HasPrefix(id, t.BossPrefix) {
							w := int(id[len(id)-1] - '1')
							p := game.HutanProgress{Wave: w, Kills: 100, Briefed: true}
							s.X, s.Y = t.BossX, t.BossY
							if t.Map == "hutan_lebat" {
								s.Hutan = p
							} else {
								s.Trials[t.Map] = p
							}
							if v == 0 {
								mulai = M{"boss": true}
							}
						}
					}
					if id == "raja_goblin" || id == "aldragor" || id == "malzareth" {
						s.X, s.Y = map[string]int{"raja_goblin": 7, "aldragor": 15, "malzareth": 10}[id], map[string]int{"raja_goblin": 14, "aldragor": 14, "malzareth": 13}[id]
						s.Story = map[string]int{"raja_goblin": 6, "aldragor": 9, "malzareth": 10}[id]
						mulai = M{"boss": true}
					}
					s.PlaceAtTileCenter()
				}
				k.set(s, nil)
				k.tarung(mulai, []int64{300, 900, 2500}[n%3])
			}
		}
	}
}

func (k *rekam) ekonomi() {
	s := game.NewState()
	s.Gold, s.Level = 2_000_000, 1
	k.set(s, nil)
	items := []string{"ngawur"}
	for _, it := range game.Items() {
		items = append(items, it.ID)
	}
	for _, lv := range []int{1, 50} {
		k.ubah(func(s *game.State) { s.Level = lv })
		for _, it := range items {
			def, _ := game.ItemByID(it)
			for _, shop := range []string{def.Shop, "makan", "ngawur"} {
				k.do("POST", "/v1/shop/buy", M{"shop": shop, "item": it, "qty": 2})
			}
			k.do("POST", "/v1/shop/barter", M{"shop": def.Shop, "item": it, "qty": 3})
			k.do("POST", "/v1/inventory/equip", M{"item": it})
			k.do("POST", "/v1/inventory/use", M{"item": it})
			for _, shop := range []string{"toko", "makan", "peralatan"} {
				k.do("POST", "/v1/shop/sell", M{"shop": shop, "item": it, "qty": 1})
				k.do("POST", "/v1/shop/sell", M{"shop": shop, "item": it, "qty": 1})
			}
		}
		k.ubah(func(s *game.State) { s.AddItem("berlian", 300); s.HP = 1 })
	}
	k.ubah(func(s *game.State) { s.AddItem("ramuan_kekuatan", 1); s.Hero = "ksatria"; s.EnergyUsed = 100 })
	for _, h := range []string{"penyihir", "ksatria", "pemanah", "pendekar_kapak", "pendekar_tombak", "", "ngawur"} {
		k.do("POST", "/v1/players/me/hero", M{"hero": h})
		for _, it := range game.Items() {
			if it.Slot != "" {
				k.do("POST", "/v1/inventory/equip", M{"item": it.ID})
			}
		}
	}
	for _, sl := range []string{"weapon", "armor", "helmet", "boots", "offhand", "ngawur"} {
		k.do("POST", "/v1/inventory/unequip", M{"slot": sl})
		k.do("POST", "/v1/inventory/unequip", M{"slot": sl})
	}
	for _, it := range []string{"ramuan", "roti", "sup_ayam", "ramuan_kekuatan", "ramuan_kekuatan", "kayu"} {
		k.do("POST", "/v1/inventory/use", M{"item": it})
	}
	k.do("POST", "/v1/rest", nil)
	k.do("POST", "/v1/rest", nil)
	// pembelian berulang, batas jumlah, keranjang
	for i := 0; i < 36; i++ {
		k.do("POST", "/v1/shop/buy", M{"item": "ramuan", "qty": 1, "request_id": fmt.Sprintf("r%d", i/2*2)})
	}
	k.do("POST", "/v1/shop/buy", M{"item": "ramuan", "qty": 1, "request_id": strings.Repeat("é", 33)})
	k.do("POST", "/v1/shop/buy", M{"item": "ramuan", "qty": 1, "request_id": strings.Repeat("é", 32)})
	for _, q := range []int{0, -1, 100, 99} {
		for _, op := range []string{"buy", "sell", "barter"} {
			k.do("POST", "/v1/shop/"+op, M{"item": "ramuan", "qty": q})
		}
	}
	// potongan harga: sahabat penjaga dan Hari Pasar
	k.ubah(func(s *game.State) {
		s.Reputation = map[string]game.Rep{"penjaga_toko": {Points: 9}, "penjaga_alat": {Points: 99}}
	})
	for i := 0; i < 3; i++ {
		k.do("POST", "/v1/shop/buy", M{"item": "ramuan", "qty": 7})
		k.do("POST", "/v1/shop/buy", M{"item": "pedang_besi", "qty": 1, "shop": "peralatan"})
		k.jamDunia(2, []float64{7.95, 8.05, 16.95}[i])
	}
	// tumpukan penuh, tas penuh, emas penuh, emas kurang
	k.ubah(func(s *game.State) { s.Inventory = []game.Item{{ID: "ramuan", Qty: 990}, {ID: "berlian", Qty: 9}} })
	k.do("POST", "/v1/shop/buy", M{"item": "ramuan", "qty": 10})
	k.do("POST", "/v1/shop/barter", M{"item": "ramuan", "qty": 10})
	k.do("POST", "/v1/shop/buy", M{"item": "ramuan", "qty": 9})
	k.do("POST", "/v1/shop/barter", M{"item": "ramuan_kekuatan", "qty": 99})
	k.ubah(penuh)
	k.do("POST", "/v1/shop/buy", M{"item": "roti", "shop": "makan", "qty": 1})
	k.do("POST", "/v1/shop/barter", M{"item": "roti", "shop": "makan", "qty": 1})
	k.ubah(func(s *game.State) { s.Gold = game.MaxGold - 5 })
	k.do("POST", "/v1/shop/sell", M{"item": "berlian", "qty": 1})
	k.ubah(func(s *game.State) { s.Gold = 3 })
	k.do("POST", "/v1/shop/buy", M{"item": "ramuan", "qty": 1})
	k.do("POST", "/v1/house/buy", nil)

	// bank & bunga
	k.ubah(func(s *game.State) { s.Gold, s.Inventory = 50_000, []game.Item{{ID: "serat", Qty: 900}} })
	bank := func(op string, n any) { k.do("POST", "/v1/bank/"+op, M{"amount": n}) }
	for _, n := range []int{0, -5, 60_000, 1234, 30_000} {
		bank("deposit", n)
	}
	for _, d := range []int64{0, 1, 3, 30} {
		k.ms += d * hari
		k.do("POST", "/v1/bank/interest", M{})
		k.ms += hari
		bank("withdraw", 500)
		k.ms += 2 * hari
		bank("deposit", 77)
	}
	bank("withdraw", 0)
	bank("withdraw", 90_000_000)
	k.ubah(func(s *game.State) { s.Bank, s.Gold = game.MaxBank-100, 5000 })
	bank("deposit", 101)
	k.ms += hari
	bank("deposit", 50)
	k.ubah(func(s *game.State) { s.Gold = game.MaxGold })
	bank("withdraw", 1)
	k.ubah(func(s *game.State) { s.Map, s.X, s.Y = "perbatasan", 22, 5; s.PlaceAtTileCenter() })
	for _, op := range []string{"deposit", "withdraw", "interest"} {
		if op == "interest" {
			k.do("POST", "/v1/bank/interest", nil)
		} else {
			bank(op, 5)
		}
	}
	k.do("POST", "/v1/rest", nil)
	k.do("POST", "/v1/house/buy", nil)
	k.do("POST", "/v1/craft", M{"recipe": "ramuan"})
	k.do("POST", "/v1/bank/interest", nil)

	// rumah & peti simpan
	k.ubah(func(s *game.State) {
		s.Map, s.X, s.Y, s.Gold, s.Bank = "desa_awal", 15, 41, 5000, 0
		s.PlaceAtTileCenter()
	})
	k.gerak("rumah_pemain", 4, 6, 60)
	k.do("POST", "/v1/house/buy", nil)
	k.do("POST", "/v1/house/buy", nil)
	peti := func(op, it string, n int) { k.do("POST", "/v1/storage/"+op, M{"item": it, "qty": n}) }
	peti("put", "serat", 5)
	peti("take", "serat", 5)
	k.ke("rumah_pemain", 4, 6, 60)
	k.ubah(func(s *game.State) { s.AddItem("pedang_besi", 1); s.Equipment.Weapon = "pedang_besi" })
	for _, x := range []struct {
		op, it string
		n      int
	}{{"put", "serat", 5}, {"put", "serat", 0}, {"put", "serat", 1000}, {"put", "ngawur", 1}, {"put", "kayu", 1}, {"put", "pedang_besi", 1}, {"take", "serat", 6},
		{"take", "serat", 2}, {"take", "serat", 3}, {"take", "serat", 1}, {"take", "x", 0}, {"put", "serat", 900}, {"take", "serat", 900}} {
		peti(x.op, x.it, x.n)
	}
	k.ubah(func(s *game.State) {
		s.Storage = nil
		for i := 0; i < 30; i++ {
			s.Storage = append(s.Storage, game.Item{ID: fmt.Sprintf("b%d", i), Qty: 990})
		}
		s.AddItem("b3", 5)
		s.AddItem("b4", 50)
	})
	peti("put", "serat", 1)
	peti("take", "b4", 990)
	peti("take", "b5", 990)
	k.ubah(penuh)
	peti("take", "b6", 1)

	// tempa & kemampuan
	k.ubah(func(s *game.State) {
		s.Map, s.X, s.Y = "desa_awal", 15, 41
		s.PlaceAtTileCenter()
		s.Inventory = []game.Item{{ID: "serat", Qty: 500}, {ID: "kayu", Qty: 300}, {ID: "bongkah_batu", Qty: 400}, {ID: "taring_goblin", Qty: 9}}
	})
	for _, r := range append(game.Recipes, game.Recipe{ID: "ngawur"}) {
		for _, q := range []any{nil, 2, 11, -1, 10} {
			b := M{"recipe": r.ID}
			if q != nil {
				b["qty"] = q
			}
			k.do("POST", "/v1/craft", b)
		}
	}
	k.ubah(func(s *game.State) {
		penuh(s)
		s.Inventory[0] = game.Item{ID: "serat", Qty: 6}
		s.Inventory[1] = game.Item{ID: "ramuan", Qty: 999}
	})
	k.do("POST", "/v1/craft", M{"recipe": "ramuan"})
	k.ubah(func(s *game.State) { s.Inventory[1].ID = "koin"; s.Inventory[0].Qty = 6 })
	k.do("POST", "/v1/craft", M{"recipe": "ramuan"})
	k.ubah(func(s *game.State) { s.Level, s.Talent, s.Inventory = 15, nil, nil })
	for i := 0; i < 6; i++ {
		for _, t := range append(game.Talents, game.TalentDef{ID: "ngawur"}) {
			k.do("POST", "/v1/talent", M{"talent": t.ID})
		}
		k.ubah(func(s *game.State) { s.Level += 4 })
	}
	k.do("GET", "/v1/progress", nil)

	// misi antar barang
	k.ubah(func(s *game.State) {
		s.Story, s.Quests = 7, nil
		s.Inventory = []game.Item{{ID: "taring_goblin", Qty: 2}}
	})
	for _, q := range []string{"ramuan_nenek", "permata_nenek", "kebun_babi", "ngawur"} {
		k.do("POST", "/v1/quests/claim", M{"quest": q})
		k.do("POST", "/v1/quests/accept", M{"quest": q})
		k.do("POST", "/v1/quests/accept", M{"quest": q})
		k.do("POST", "/v1/quests/claim", M{"quest": q})
	}
	k.ubah(func(s *game.State) { s.AddItem("taring_goblin", 2); s.AddItem("permata_merah", 3) })
	k.do("GET", "/v1/quests", nil)
	for _, q := range []string{"ramuan_nenek", "permata_nenek", "ramuan_nenek"} {
		k.do("POST", "/v1/quests/claim", M{"quest": q})
	}
	k.ubah(func(s *game.State) {
		penuh(s)
		s.Quests = []game.QuestProgress{{ID: "kebun_babi", Status: "done", Progress: 3}}
	})
	k.do("POST", "/v1/quests/claim", M{"quest": "kebun_babi"})
	k.ubah(func(s *game.State) {
		s.Quests = nil
		for i := 0; i < 100; i++ {
			s.Quests = append(s.Quests, game.QuestProgress{ID: fmt.Sprint("q", i), Status: "active"})
		}
	})
	k.do("POST", "/v1/quests/accept", M{"quest": "kebun_babi"})
	k.do("POST", "/v1/story/talk", M{"npc": "batu_sihir"})
	// hadiah cerita tidak muat
	k.ubah(func(s *game.State) {
		penuh(s)
		s.Story, s.Quests = 0, nil
		s.Map, s.X, s.Y = "desa_awal", 40, 9
		s.PlaceAtTileCenter()
	})
	k.do("POST", "/v1/story/talk", M{"npc": "kepala_suku"})
	k.ubah(func(s *game.State) { s.Story, s.Map, s.X, s.Y = 1, "perbatasan", 22, 5; s.PlaceAtTileCenter() })
	k.do("POST", "/v1/hutan/brief", nil)
	k.ubah(func(s *game.State) { s.Inventory = s.Inventory[:199] })
	k.do("POST", "/v1/hutan/brief", nil)
	k.ubah(func(s *game.State) { s.Map = "desa_awal" })
	k.do("POST", "/v1/hutan/brief", nil)
}

func penuh(s *game.State) {
	s.Inventory = nil
	for i := 0; i < game.MaxInventory; i++ {
		s.Inventory = append(s.Inventory, game.Item{ID: fmt.Sprintf("isi%d", i), Qty: 1})
	}
	s.Inventory[5] = game.Item{ID: "berlian", Qty: 9}
}

func (k *rekam) pasukan() {
	s := game.NewState()
	s.Gold = 900
	k.set(s, nil)
	beli := func(h string) { k.do("POST", "/v1/allies/buy", M{"hero": h}) }
	sembuh := func(h string) { k.do("POST", "/v1/allies/heal", M{"hero": h}) }
	pasang := func(h ...string) { k.do("POST", "/v1/party", M{"party": h}) }
	for _, h := range []string{"ksatria", "ksatria", "penyihir", "pemanah", "", "ngawur"} {
		beli(h)
	}
	k.ubah(func(s *game.State) { s.Gold = 100_000 })
	for _, h := range game.Heroes {
		beli(h.ID)
	}
	// Ametis: pendamping gratis, tidak bisa jadi pahlawan utama; ikut bertarung
	k.do("POST", "/v1/players/me/hero", M{"hero": "ametis"})
	pasang("ametis")
	k.ke("hutan_lebat", 26, 5, 120)
	k.ubah(kuat)
	k.do("POST", "/v1/battle/start", nil)
	for i := 0; i < 12 && k.bt != nil; i++ {
		k.ms += 1900
		k.aksi([]string{"serang", "tangkis", "skill1"}[i%3])
	}
	k.set(k.st, nil)
	k.ubah(func(s *game.State) { s.AllyHP = game.HPMap{"ametis": 3} })
	sembuh("ametis")
	pasang("ksatria", "ksatria")
	pasang("ksatria", "ngawur")
	pasang("ksatria", "penyihir", "pemanah", "pendekar_kapak")
	pasang()
	k.do("POST", "/v1/party", M{})
	pasang("pemanah", "penyihir")
	sembuh("pemanah")
	k.ubah(func(s *game.State) { s.AllyHP = game.HPMap{"pemanah": 0, "penyihir": 20, "ksatria": 5} })
	for _, h := range []string{"pemanah", "penyihir", "penyihir", "ksatria", "ngawur", "pemanah"} {
		sembuh(h)
	}
	k.do("POST", "/v1/soldiers/deploy", M{"count": 1})
	for i := 0; i < 52; i++ {
		k.do("POST", "/v1/soldiers/buy", M{})
	}
	for _, n := range []int{-1, 0, 7, 50, 51} {
		k.do("POST", "/v1/soldiers/deploy", M{"count": n})
	}
	k.ubah(func(s *game.State) { s.Gold, s.Soldiers = 10, 3; s.SoldiersRest = 0 })
	k.do("POST", "/v1/soldiers/buy", nil)
	for _, f := range game.Formations {
		k.do("POST", "/v1/soldiers/formation", M{"formation": f.ID})
	}
	k.do("POST", "/v1/soldiers/formation", M{"formation": "ngawur"})
	// latihan
	latih := func(op, kind, target string) { k.do("POST", "/v1/train/"+op, M{"kind": kind, "target": target}) }
	latih("start", "pahlawan", "ksatria")
	k.ubah(func(s *game.State) { s.Map, s.X, s.Y = "aula_pelatihan", 5, 5; s.PlaceAtTileCenter(); s.Gold = 20 })
	latih("start", "pahlawan", "ksatria")
	k.ubah(func(s *game.State) { s.Gold = 90_000 })
	latih("start", "pahlawan", "ksatria") // tanpa kartu
	k.ubah(func(s *game.State) { s.AddItem("kartu_keahlian", 200) })
	latih("claim", "pahlawan", "")
	for i := 0; i < 24; i++ {
		latih("start", "pahlawan", game.Heroes[i%2].ID)
		latih("start", "prajurit", "abaikan")
		latih("start", "prajurit", "")
		latih("claim", "prajurit", "")
		k.ms += int64(5*60) * 1000 * int64(1+i/2)
		latih("claim", "prajurit", "")
		k.ms += 3_600_000 * 3
		latih("claim", "prajurit", "")
		latih("claim", "pahlawan", "")
		if i%2 == 1 {
			k.do("POST", "/v1/rest", nil)
		}
	}
	latih("start", "ngawur", "")
	latih("claim", "ngawur", "")
	latih("start", "pahlawan", "ngawur")
	k.ubah(func(s *game.State) { s.Soldiers, s.EnergyUsed, s.HeroLevels = 0, 90, map[string]int{"ksatria": 20} })
	latih("start", "prajurit", "")
	latih("start", "pahlawan", "ksatria")
	latih("start", "pahlawan", "penyihir")
}

func (k *rekam) dunia() {
	for _, c := range game.Chests() {
		s := game.NewState()
		s.Level = 1 + k.r.IntN(60)
		s.House = true
		s.Hutan = game.HutanProgress{Wave: 3, Briefed: true}
		s.Story = 12
		s.Trials = map[string]game.HutanProgress{"gua_goblin": {Wave: 3}, "gunung_batu": {Wave: 3}}
		s.Map, s.X, s.Y = c.Map, c.X, c.Y
		s.PlaceAtTileCenter()
		k.set(s, nil)
		for _, off := range [][2]float64{{4, 0.5}, {2.5, 0.5}, {-1.5, 0.5}, {0.5, 2.5}, {0.5, -1.2}, {0.5, 1.5}} {
			k.ms += 40_000
			b := M{"id": c.ID, "map": c.Map, "fx": float64(c.X) + off[0], "fz": float64(c.Y) + off[1], "yaw": 1.5}
			k.do("POST", "/v1/world/chest", b)
			k.ms += 60
			k.do("POST", "/v1/world/chest", b)
			k.ms += 1_800_000 - 41_000
		}
		k.do("GET", "/v1/world?map="+c.Map, nil)
	}
	k.do("POST", "/v1/world/chest", M{"id": "ngawur", "map": k.st.Map, "fx": k.st.FX, "fz": k.st.FZ, "yaw": 0})
	// terlalu banyak catatan benda hancur: yang terlama dibuang (cap 7 yang terlama unik)
	s := game.NewState()
	s.Broken = map[string]int64{}
	for j := 0; j < 1507; j++ {
		s.Broken[fmt.Sprintf("hutan_lebat|pohon|%d|%d", j%170, j/170)] = k.ms/1000 - 300 + int64(min(j, 250))
	}
	k.set(s, nil)
	for i := 0; i < 3; i++ {
		k.ms += 500
		k.do("POST", "/v1/world/break", M{"map": "desa_awal", "fx": 5.5, "fz": 5.5, "objects": []M{{"kind": "batu", "x": 4 + i, "z": 5}, {"kind": "pohon", "x": 5, "z": 4 + i}}})
	}
	k.do("GET", "/v1/world?map=hutan_lebat", nil)
	// benda dunia
	for i := 0; i < 500; i++ {
		if i%60 == 0 {
			s := game.NewState()
			s.Level = 1 + k.r.IntN(50)
			s.Map, s.X, s.Y = "perbatasan", 22, 10
			s.PlaceAtTileCenter()
			if i == 120 {
				penuh(&s)
				s.Gold = game.MaxGold - 3
			}
			k.set(s, nil)
		}
		var obj []M
		n := 1 + k.r.IntN(5)
		if i%50 == 49 {
			n = 13
		}
		for j := 0; j < n; j++ {
			obj = append(obj, M{"kind": []string{"pohon", "batu", "rumput"}[k.r.IntN(3)], "x": 22 + k.r.IntN(7) - 3, "z": 10 + k.r.IntN(7) - 3})
		}
		if i%40 == 7 {
			obj[0]["kind"] = "gajah"
		}
		if i%40 == 8 {
			obj[0]["x"] = -1
		}
		if i%40 == 9 {
			obj[0]["x"] = 30
		}
		if i%40 == 10 {
			obj = nil
		}
		k.ms += []int64{100, 119, 120, 400, 5000, 200_000}[k.r.IntN(6)]
		k.do("POST", "/v1/world/break", M{"map": "perbatasan", "fx": 22.5 + float64(i%3), "fz": 10.5, "yaw": 0, "objects": obj})
		if i%20 == 0 {
			k.do("GET", "/v1/world?map=perbatasan", nil)
			k.do("GET", "/v1/world?map=hutan_lebat", nil)
		}
	}
	for _, b := range []M{{"map": "ngawur", "fx": 1, "fz": 1}, {"map": "perbatasan", "fx": 1e7, "fz": 1}, {"map": "perbatasan", "fx": -1, "fz": 1}, {}} {
		k.do("POST", "/v1/world/break", b)
		k.do("POST", "/v1/world/chest", b)
	}
	// rahasia
	for i, x := range append(game.Secrets, game.Secret{ID: "ngawur", Map: "desa_awal", X: 5, Y: 5}) {
		s := game.NewState()
		if i > 0 {
			s.Secrets = []string{"batu_bertulis"}
		}
		if i == 2 {
			s.Secrets = append(s.Secrets, "pohon_keramat")
		}
		s.Map, s.X, s.Y = x.Map, x.X-3, x.Y
		k.set(s, nil)
		k.do("POST", "/v1/world/secret", M{"id": x.ID})
		k.ubah(func(s *game.State) { s.X += 1; penuh(s) })
		k.do("POST", "/v1/world/secret", M{"id": x.ID})
		k.ubah(func(s *game.State) { s.Inventory = nil })
		k.do("POST", "/v1/world/secret", M{"id": x.ID})
		k.do("POST", "/v1/world/secret", M{"id": x.ID})
		k.do("GET", "/v1/world/events", nil)
	}
	// serbuan
	s = game.NewState()
	kuat(&s)
	k.set(s, nil)
	k.jamDunia(1, 19.5)
	k.do("POST", "/v1/world/raid/claim", nil)
	for i := 0; i < 6; i++ {
		k.menang(M{"enemy": []string{"goblin_penyerbu", "orc_penyerbu", "beruang_tulang_penyerbu"}[i%3], "wounds": i})
		k.do("POST", "/v1/world/raid/claim", nil)
		k.do("GET", "/v1/world/events", nil)
		k.jamDunia(1, []float64{19.5, 20, 21, 22, 23, 23.5}[i])
	}
	k.jamDunia(1, 21)
	k.do("GET", "/v1/world/events", nil)
	k.menang(M{"enemy": "goblin_penyerbu"})
	k.do("POST", "/v1/world/raid/claim", nil)
	for i := 0; i < 200; i++ { // jam, cuaca, kejadian
		k.ms += 47_000 + k.r.Int64N(90_000)
		k.do("GET", "/v1/world/events", nil)
	}
	// warga
	for i := 0; i < 3; i++ {
		for _, w := range append(game.WargaIDs, "ngawur") {
			k.do("POST", "/v1/warga/talk", M{"warga": w})
			k.ms += 9_000
		}
		k.ms += 200_000 * int64(i)
	}
	k.ubah(func(s *game.State) {
		s.Reputation["petani"] = game.Rep{Points: 9, Talks: 3, Last: 5}
		s.Reputation["dika"] = game.Rep{Points: 100, Talks: 3, Last: 5}
	})
	k.do("POST", "/v1/warga/talk", M{"warga": "dika"})
	k.do("POST", "/v1/warga/talk", M{"warga": "petani"})
}

func (k *rekam) lemari() {
	s := game.NewState()
	s.Gold = 9000
	k.set(s, nil)
	beli := func(id, req string) { k.do("POST", "/v1/wardrobe/buy", M{"item": id, "request_id": req}) }
	pakai := func(l M) { k.do("POST", "/v1/players/me/look", M{"look": l}) }
	coba := func() {
		for i, c := range append(game.Cosmetics, game.Cosmetic{ID: "ngawur"}) {
			beli(c.ID, fmt.Sprint("k", i))
			beli(c.ID, fmt.Sprint("k", i))
			beli(c.ID, "")
			kolom := map[string]string{"skin": "skin", "rambut": "hair", "pakaian": "clothes", "celana": "pants", "sarung": "gloves", "topi": "hat", "jubah": "cape"}[c.Category]
			if kolom != "" {
				pakai(M{kolom: c.ID})
				pakai(M{"cape": c.ID, "gender": "wanita", "beard": "kumis"})
			} else {
				pakai(M{"accessories": []string{c.ID}})
			}
		}
	}
	coba()
	k.ubah(func(s *game.State) { s.Level, s.Gold = 50, 900_000 })
	coba()
	beli("skin_naga", strings.Repeat("x", 65))
	for _, part := range []string{"gender", "face", "eyes", "nose", "mouth", "brow", "beard", "body"} {
		for _, o := range game.LookOptions[part] {
			pakai(M{part: o.ID, "height": 3, "torso": -3})
		}
		pakai(M{part: "ngawur"})
	}
	for _, l := range []M{{"hair_color": "#2a1c12", "skin_color": "#f4d2b4", "eye_color": "#141414"}, {"hair_color": "#000000"}, {"skin_color": "x"}, {"eye_color": "x"},
		{"height": 4}, {"width": -4}, {"accessories": []string{"sabuk_kulit", "sabuk_kulit"}}, {"accessories": []string{""}},
		{"accessories": []string{"sabuk_kulit", "kalung_perak", "cincin_emas", "sayap_naga"}},
		{"accessories": []string{"sabuk_kulit", "kalung_perak", "cincin_emas", "sayap_naga", "ornamen_bahu"}}, {"accessories": []string{"mahkota"}}, {}} {
		pakai(l)
	}
	for _, n := range []int{0, 1, 2, 3, 4, -1} {
		k.do("POST", "/v1/players/me/outfit", M{"outfit": n})
	}
	for _, a := range append(game.Avatars, "", "ngawur") {
		k.do("POST", "/v1/players/me/avatar", M{"avatar": a})
	}
	k.ubah(func(s *game.State) {
		s.Wardrobe = nil
		for i := 0; i < 200; i++ {
			s.Wardrobe = append(s.Wardrobe, fmt.Sprint("w", i))
		}
	})
	beli("skin_naga", "")
	k.ubah(func(s *game.State) { s.Friends = []string{"Budi", "Sari"} })
	for _, f := range []string{"budi", "budi", " SARI "} {
		k.do("POST", "/v1/friends/remove", M{"name": f})
	}
}

func (k *rekam) gerakan() {
	peta := []string{"desa_awal", "perbatasan", "hutan_lebat", "gua_goblin", "gunung_batu", "gua_batu", "istana_kegelapan", "ruang_takhta",
		"toko_ramuan", "rumah_makan", "rumah_sehat", "toko_peralatan", "aula_pelatihan", "penginapan", "rumah_pemain"}
	ukuran := map[string][2]int{}
	for _, p := range peta {
		w, h := 0, 0
		for game.ValidPosition(p, w, 0) {
			w++
		}
		for game.ValidPosition(p, 0, h) {
			h++
		}
		ukuran[p] = [2]int{w, h}
	}
	petak := func(p string) (int, int) {
		for {
			x, y := k.r.IntN(ukuran[p][0]), k.r.IntN(ukuran[p][1])
			if game.Walkable(p, x, y) {
				return x, y
			}
		}
	}
	// ambang batas: jarak jalan dihitung server, lalu waktunya dibuat tepat di sekitar batas
	for i := 0; i < 1600; i++ {
		if i%4 == 0 {
			s := game.NewState()
			s.House = k.r.IntN(2) == 0
			s.Story = k.r.IntN(13)
			s.Hutan = game.HutanProgress{Wave: k.r.IntN(5) % 4, Briefed: true}
			s.Trials = map[string]game.HutanProgress{"gua_goblin": {Wave: k.r.IntN(5) % 4}, "gunung_batu": {Wave: k.r.IntN(5) % 4}}
			if k.r.IntN(3) == 0 {
				s.Trials = nil
				s.Visited = append([]string(nil), game.ExploreMaps[:k.r.IntN(9)]...)
			}
			p := peta[k.r.IntN(len(peta))]
			if p == "rumah_pemain" {
				s.House = true
			}
			s.Map = p
			s.X, s.Y = petak(p)
			if k.r.IntN(6) == 0 { // posisi lama di petak terhalang
				s.X, s.Y = k.r.IntN(ukuran[p][0]), k.r.IntN(ukuran[p][1])
			}
			s.PlaceAtTileCenter()
			if k.r.IntN(5) > 0 {
				s.PoseMs = k.ms
			}
			if i%40 == 0 {
				s.Map = "peta_lama"
			}
			k.set(s, nil)
		}
		p := k.st.Map
		if k.r.IntN(2) == 0 || k.st.Map == "peta_lama" {
			p = peta[k.r.IntN(len(peta))]
		}
		x, y := petak(p)
		if k.r.IntN(12) == 0 {
			x, y = k.r.IntN(ukuran[p][0]), k.r.IntN(ukuran[p][1])
		}
		biaya := k.st.TravelCost(k.st.Map, k.st.FX, k.st.FZ, p, float64(x)+0.5, float64(y)+0.5)
		detik := k.r.Float64() * 30
		if !math.IsInf(biaya, 1) && k.r.IntN(5) > 0 {
			detik = max(0, (biaya-8)/9) + []float64{-0.5, -0.001, 0, 0.001, 0.5, 5}[k.r.IntN(6)]
			detik = max(0, detik)
		}
		k.gerak(p, x, y, detik)
	}
	// ketidaksesuaian versi, posisi halus, arah
	s := game.NewState()
	k.set(s, nil)
	kirim := func(ver int, x, y int, fx, fz, yaw float64) {
		k.ms += 60_000
		s := k.st
		s.X, s.Y, s.FX, s.FZ, s.Yaw = x, y, fx, fz, yaw
		k.do("PUT", "/v1/players/me/save", M{"version": ver, "state": s})
	}
	for i, yaw := range []float64{0, 1, 3.2, -3.2, 6.283185307179586, 3.141592653589793, -3.141592653589793, 9.42, 100, -1234.5, 12.566370614359172} {
		kirim(k.ver, 5+i%2, 5, 5.25+float64(i%2), 5.75, yaw)
		kirim(k.ver, 5, 6, 9.5, 6.5, yaw)
	}
	kirim(k.ver+1, 5, 5, 5.5, 5.5, 0)
	kirim(0, 5, 5, 5.5, 5.5, 0)
	kirim(-1, 5, 5, 5.5, 5.5, 0)
	kirim(k.ver, 500, 5, 5.5, 5.5, 0)
	k.do("POST", "/v1/battle/start", nil)
	kirim(k.ver, 6, 5, 6.5, 5.5, 0) // posisi boleh disimpan saat bertarung
	k.do("POST", "/v1/world/break", M{"map": "desa_awal", "fx": 6.5, "fz": 5.5, "yaw": 0, "objects": []M{{"kind": "batu", "x": 6, "z": 5}}})
	k.serbaTerkunci()
}

// serbaTerkunci: semua jalur yang ditolak saat bertarung.
func (k *rekam) serbaTerkunci() {
	for _, p := range []string{"shop/buy", "shop/sell", "shop/barter"} {
		k.do("POST", "/v1/"+p, M{"item": "ramuan", "qty": 1})
	}
	k.do("POST", "/v1/quests/accept", M{"quest": "kebun_babi"})
	k.do("POST", "/v1/quests/claim", M{"quest": "kebun_babi"})
	k.do("POST", "/v1/battle/start", nil)
	k.do("POST", "/v1/rest", nil)
	k.do("POST", "/v1/bank/deposit", M{"amount": 1})
	k.do("POST", "/v1/story/talk", M{"npc": "elara"})
	k.do("POST", "/v1/wardrobe/buy", M{"item": "sabuk_kulit"})
	k.do("GET", "/v1/battle", nil)
	k.aksi("ngawur")
	k.aksi("potion")
	k.aksi("attack")
	k.aksi("attack")
}

func (k *rekam) galat() {
	k.set(game.NewState(), nil)
	badan := []string{`{"x":1}`, `{"item":5}`, `{"item":true,"qty":3}`, `{"item":[]}`, `{"item":{}}`, `{"qty":"a"}`, `{"qty":5.5}`, `{"qty":null}`, `{"qty":true}`,
		`[]`, `"a"`, `5`, `null`, `true`, `{}`, `{"item":"ramuan","qty":1,"lebih":0}`}
	for _, b := range badan {
		k.do("POST", "/v1/shop/buy", json.RawMessage(b))
		k.do("POST", "/v1/storage/put", json.RawMessage(b))
	}
	for _, x := range [][2]string{{"/v1/party", `{"party":"x"}`}, {"/v1/party", `{"party":[1]}`}, {"/v1/party", `{"party":["ksatria",null]}`}, {"/v1/party", `{"party":{}}`},
		{"/v1/battle/start", `{"boss":1}`}, {"/v1/battle/start", `{"wounds":"a"}`}, {"/v1/players/me/look", `{"look":[]}`}, {"/v1/players/me/look", `{"look":{"zz":1}}`},
		{"/v1/players/me/look", `{"look":{"height":"a"}}`}, {"/v1/players/me/look", `{"look":{"accessories":[1]}}`}, {"/v1/players/me/look", `{"look":null}`},
		{"/v1/world/break", `{"map":"desa_awal","fx":5.5,"fz":5.5,"objects":[{"kind":1}]}`}, {"/v1/world/break", `{"objects":[5]}`}, {"/v1/world/break", `{"fx":"a"}`},
		{"/v1/world/break", `{"objects":[{"zz":1}]}`}, {"/v1/world/chest", `{"map":3}`}, {"/v1/bank/interest", `{"apa":"saja"}`}, {"/v1/rest", `[]`}} {
		k.do("POST", x[0], json.RawMessage(x[1]))
	}
	for _, p := range []string{"shop/buy", "battle/action", "party", "talent", "world/break", "quests/accept", "train/start", "craft"} {
		k.do("POST", "/v1/"+p, nil)
	}
	for _, x := range [][2]string{{"GET", "/v1/ngawur"}, {"POST", "/v1/players/me"}, {"GET", "/v1/shop/buy"}, {"DELETE", "/v1/battle"}, {"POST", "/v1/world?map=x"}} {
		k.do(x[0], x[1], nil)
	}
	// Validate: satu kolom dirusak
	for _, js := range rusak {
		s := game.NewState()
		s.Allies, s.Party = []string{"ksatria", "pemanah"}, []string{"ksatria"}
		b, _ := json.Marshal(s)
		var m M
		cek(json.Unmarshal(b, &m))
		cek(json.Unmarshal([]byte(js), &m))
		k.ms += 5000
		k.do("PUT", "/v1/players/me/save", M{"version": k.ver, "state": m})
	}
	// keadaan tersimpan yang melanggar batas ekonomi
	k.ubah(func(s *game.State) { s.Gold = game.MaxGold + 1 })
	k.do("POST", "/v1/warga/talk", M{"warga": "petani"})
	k.do("POST", "/v1/shop/sell", M{"item": "ramuan", "qty": 1})
	k.do("POST", "/v1/quests/accept", M{"quest": "kebun_babi"})
	k.do("POST", "/v1/battle/start", nil)
	k.do("POST", "/v1/world/break", M{"map": "desa_awal", "fx": 5.5, "fz": 5.5, "objects": []M{{"kind": "batu", "x": 5, "z": 5}}})
	k.gerak("desa_awal", 5, 6, 60)
	s := game.NewState()
	s.Gold = game.MaxGold + 1
	s.Story = 1
	k.set(s, &game.Battle{EnemyID: "tikus_sawah", EnemyName: "Tikus", EnemyHP: 9, EnemyMaxHP: 9, Round: 1})
	k.do("POST", "/v1/quests/accept", M{"quest": "kebun_babi"})
	k.do("GET", "/v1/battle", nil)
	k.aksi("attack")
	k.set(s, nil)
	k.do("POST", "/v1/quests/accept", M{"quest": "kebun_babi"})
	k.set(game.NewState(), &game.Battle{EnemyID: "tidak_ada", EnemyName: "?", EnemyHP: 9, EnemyMaxHP: 9, Round: 1})
	k.do("GET", "/v1/battle", nil)
	k.aksi("attack")
	k.set(game.NewState(), &game.Battle{EnemyID: "tikus_sawah", EnemyName: "Tikus", EnemyHP: 9, EnemyMaxHP: 9, Round: 4}) // data lama tanpa jadwal
	k.do("GET", "/v1/battle", nil)
	k.ms += 3 * hari
	k.do("GET", "/v1/battle", nil)
}

var rusak = strings.Split(strings.TrimSpace(`
{"level":0}
{"level":101}
{"level":"x"}
{"xp":-1}
{"max_hp":0,"hp":0}
{"hp":31}
{"hp":-1}
{"gold":-1}
{"gold":100000000}
{"map":""}
{"map":"ngawur"}
{"map":"éééééééééééééééééééééééééééééééééé"}
{"x":-1}
{"pose_ms":-1}
{"last_world_ms":-4}
{"formation":"zz"}
{"friends":["a","A"]}
{"friends":[""]}
{"adapt":{"factor":5}}
{"adapt":{"factor":1100,"recent":"EWLF"}}
{"adapt":{"recent":"EWX"}}
{"adapt":{"recent":"EEEEEEEEE"}}
{"adapt":null}
{"energy_used":101}
{"power_left":4}
{"bank":-1}
{"bank":100000000}
{"bank_day":-1}
{"bank_day":99999999}
{"inventory":[{"id":"a","qty":0}]}
{"inventory":[{"id":"a","qty":1},{"id":"a","qty":1}]}
{"inventory":[{"id":"","qty":1}]}
{"inventory":[{"id":"a","qty":1000}]}
{"inventory":null}
{"inventory":[{"id":"a","jumlah":1}]}
{"inventory":[{"id":"a","qty":"b"}]}
{"inventory":[5]}
{"storage":[{"id":"a","qty":0}]}
{"visited":["zz"]}
{"secrets":["zz"]}
{"secrets":["batu_bertulis"]}
{"raid":{"id":1,"kills":-1}}
{"defended":-1}
{"hero":"zz"}
{"hero":""}
{"soldiers":51}
{"soldiers":-1}
{"soldiers":2,"soldiers_rest":3}
{"allies":["ksatria","ksatria"]}
{"allies":["zz"],"party":[]}
{"allies":[],"party":["ksatria"]}
{"allies":["a","b","c","d","e","f"]}
{"party":["ksatria","ksatria"]}
{"party":["penyihir"]}
{"ally_hp":{"ksatria":31}}
{"ally_hp":{"penyihir":3}}
{"ally_hp":{"ksatria":30.0}}
{"soldier_level":21}
{"hero_levels":{"zz":3}}
{"hero_levels":{"ksatria":21}}
{"hero_levels":{"ksatria":"b"}}
{"training":[{"kind":"zz","to_level":2,"ready_at":1}]}
{"training":[{"kind":"prajurit","to_level":1,"ready_at":1}]}
{"training":[{"kind":"prajurit","to_level":2,"ready_at":1},{"kind":"prajurit","to_level":2,"ready_at":1}]}
{"training":[{"kind":"prajurit","to_level":2,"ready_at":1},{"kind":"pahlawan","to_level":2,"ready_at":1},{"kind":"pahlawan","to_level":2,"ready_at":1}]}
{"trials":{"zz":{"wave":1,"kills":0}}}
{"trials":{"hutan_lebat":{"wave":1,"kills":0}}}
{"trials":{"gua_goblin":{"wave":4,"kills":0}}}
{"trials":{"gua_goblin":{"wave":"x","kills":0}}}
{"hutan":{"wave":0,"kills":101}}
{"story":13}
{"story":-1}
{"talent":{"zz":1}}
{"talent":{"tajam":1}}
{"talent":{"tajam":6},"level":50}
{"achievements":["zz"]}
{"achievements_taken":["rumah"]}
{"achievements":["rumah"],"achievements_taken":["level_5"]}
{"wins":-1}
{"reputation":{"zz":{"p":1,"t":1,"l":1}}}
{"reputation":{"petani":{"p":101,"t":1,"l":1}}}
{"outfit":4}
{"equipment":{"weapon":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","armor":""}}
{"look":{"gender":"zz"}}
{"look":{"hair_color":"#ABCDEF"}}
{"look":{"height":5}}
{"look":{"accessories":["a","b","c","d","e"]}}
{"look":{"accessories":[""]}}
{"look":{"face":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}}
{"quests":[{"id":"","status":"active","progress":0}]}
{"quests":[{"id":"a","status":"zz","progress":0}]}
{"quests":[{"id":"a","status":"done","progress":-1}]}
{"quests":[{"id":"a","status":"done","progress":1},{"id":"a","status":"done","progress":1}]}
{"zz":1}
`), "\n")

// jarang: cabang aturan yang hampir tidak pernah muncul dalam permainan biasa.
func (k *rekam) jarang() {
	bersih := func(peta string, x, y int) game.State {
		s := game.NewState()
		kuat(&s)
		s.Map, s.X, s.Y = peta, x, y
		s.PlaceAtTileCenter()
		return s
	}
	// bos cerita sebelum waktunya, saatnya, dan sesudahnya
	for _, b := range []struct {
		peta string
		x, y int
	}{{"istana_kegelapan", 15, 14}, {"ruang_takhta", 10, 13}, {"gua_batu", 7, 14}} {
		for story := 0; story <= game.StoryEnd; story++ {
			s := bersih(b.peta, b.x, b.y)
			s.Story = story
			k.set(s, nil)
			k.do("POST", "/v1/battle/start", M{"boss": true})
		}
	}
	// hadiah cerita tidak muat saat bos ujian terakhir kalah; bos ujian kalah tanpa syaratnya terpenuhi
	for _, wave := range []int{0, 1, 2, 3} {
		for _, id := range []string{"kepala_goblin_3", "goblin", "kepala_goblin_1"} {
			s := bersih("gua_goblin", 30, 61)
			penuh(&s)
			s.Equipment = game.Equipment{}
			s.Story, s.Hutan = 4, game.HutanProgress{Wave: 3, Briefed: true}
			s.Trials = map[string]game.HutanProgress{"gua_goblin": {Wave: wave, Kills: 99}}
			s.Quests = []game.QuestProgress{{ID: "sisa_pasukan", Status: "active"}, {ID: "lama_sekali", Status: "active"}}
			e, _ := game.EnemyByID(id)
			k.set(s, &game.Battle{EnemyID: id, EnemyName: e.Name, EnemyHP: 1, EnemyMaxHP: e.HP, Round: 3})
			k.aksi("attack")
		}
	}
	// terlalu lemah untuk petanya: musuh terlemah di sana; peta tanpa musuh
	for _, z := range append(game.ExploreMaps, "toko_ramuan") {
		s := bersih(z, 5, 5)
		s.Level, s.Hutan.Briefed = 1, true
		k.set(s, nil)
		k.do("POST", "/v1/battle/start", nil)
	}
	// data pertarungan lama tanpa jadwal, dengan pendamping dan pasukan
	s := bersih("perbatasan", 22, 5)
	s.Allies, s.Party, s.Soldiers = []string{"penyihir"}, []string{"penyihir"}, 3
	k.set(s, &game.Battle{EnemyID: "raja_goblin", EnemyName: "Panglima", EnemyHP: 7500, EnemyMaxHP: 7500, Round: 3})
	for i := 0; i < 8; i++ {
		k.do("GET", "/v1/battle", nil)
		k.ms += 1100
	}
	k.set(game.NewState(), nil)
	k.do("POST", "/v1/inventory/use", M{"item": "ramuan_kekuatan"})
	// batas level, naik beberapa level sekaligus, emas penuh
	for _, lv := range []int{1, 99, 100} {
		s := bersih("gua_batu", 5, 5)
		s.Level, s.XP, s.Gold = lv, 20*lv-1, game.MaxGold-10
		k.set(s, &game.Battle{EnemyID: "raja_goblin", EnemyName: "Panglima", EnemyHP: 1, EnemyMaxHP: 7500, Round: 3, Night: true, RewardPct: 210})
		k.aksi("petir")
	}
	// peti simpan bertumpuk, toko ngawur, dan toko yang salah
	s = bersih("rumah_pemain", 4, 4)
	s.House = true
	k.set(s, nil)
	for i := 0; i < 3; i++ {
		k.do("POST", "/v1/storage/put", M{"item": "ramuan", "qty": 400})
		k.do("POST", "/v1/storage/put", M{"item": "kartu_keahlian", "qty": 7})
	}
	k.do("POST", "/v1/storage/take", M{"item": "kartu_keahlian", "qty": 4})
	k.do("POST", "/v1/shop/sell", M{"shop": "ngawur", "item": "ramuan", "qty": 1})
	k.ubah(func(s *game.State) { s.Level = 1; s.AddItem("berlian", 500) })
	k.do("POST", "/v1/shop/barter", M{"shop": "toko", "item": "roti", "qty": 1})
	k.do("POST", "/v1/shop/barter", M{"shop": "peralatan", "item": "pedang_legenda", "qty": 1})
	// daftar yang terlalu panjang (Validate)
	banyak := func(n int, f func(int) any) []any {
		var l []any
		for i := 0; i < n; i++ {
			l = append(l, f(i))
		}
		return l
	}
	barang := func(i int) any { return M{"id": fmt.Sprint("b", i), "qty": 1} }
	teks := func(i int) any { return fmt.Sprint("t", i) }
	peta := func(n int, v any) M {
		m := M{}
		for i := 0; i < n; i++ {
			m[fmt.Sprint("m", i)] = v
		}
		return m
	}
	for _, x := range []struct {
		kolom string
		isi   any
	}{{"inventory", banyak(201, barang)}, {"inventory", banyak(200, barang)}, {"storage", banyak(31, barang)}, {"storage", banyak(30, barang)},
		{"ledger", banyak(31, func(i int) any { return M{"at": i, "kind": "beli", "note": "", "gold": 1} })},
		{"quests", banyak(101, func(i int) any { return M{"id": fmt.Sprint("q", i), "status": "active", "progress": 0} })},
		{"broken", peta(1513, 5)}, {"broken", peta(1512, 5)}, {"chests", peta(31, 5)}, {"friends", banyak(31, teks)}, {"friends", banyak(30, teks)},
		{"visited", banyak(9, teks)}, {"secrets", banyak(4, teks)}, {"achievements", banyak(15, teks)}, {"reputation", peta(32, M{"p": 1, "t": 1, "l": 1})},
		{"trials", peta(4, M{"wave": 1, "kills": 0})}, {"hero_levels", peta(6, 2)}, {"wardrobe", banyak(201, teks)}, {"receipts", banyak(31, teks)}, {"receipts", banyak(30, teks)},
		{"friends", []any{strings.Repeat("n", 65)}}, {"quests", []any{M{"id": strings.Repeat("n", 65), "status": "active", "progress": 0}}},
		{"inventory", []any{M{"id": strings.Repeat("é", 33), "qty": 1}}}, {"inventory", []any{M{"id": strings.Repeat("é", 32), "qty": 1}}}} {
		b, _ := json.Marshal(game.NewState())
		var m M
		cek(json.Unmarshal(b, &m))
		m[x.kolom] = x.isi
		k.ms += 5000
		k.do("PUT", "/v1/players/me/save", M{"version": k.ver, "state": m})
	}
}
