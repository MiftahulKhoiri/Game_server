package main

import (
	"fmt"

	"github.com/MiftahulKhoiri/Game_server/internal/game"
)

// Permintaan acak berbenih: setiap ±120 permintaan dimulai dari state acak yang sah, lalu campuran permintaan yang
// sebagian besar masuk akal (memakai isi state) dan sebagian ngawur.

func pilih[T any](k *rekam, l []T) T { return l[k.r.IntN(len(l))] }

func (k *rekam) stateAcak() game.State {
	r := k.r
	s := game.NewState()
	s.Level = 1 + r.IntN(100)
	if r.IntN(3) == 0 {
		s.Level = 1 + r.IntN(12)
	}
	s.XP = r.IntN(20 * s.Level)
	s.Gold = []int{r.IntN(300), r.IntN(20_000), r.IntN(1_000_000)}[r.IntN(3)]
	s.Hero = pilih(k, game.Heroes).ID
	sisa := s.Level - 1
	s.Talent = map[string]int{}
	for _, t := range game.Talents {
		if t.Needs != "" && s.Talent[t.Needs] < t.NeedRank {
			continue
		}
		n := min(sisa, r.IntN(t.Max+1))
		if n > 0 {
			s.Talent[t.ID] = n
			sisa -= n
		}
	}
	s.MaxHP = s.MaxHPNow()
	s.HP = 1 + r.IntN(s.MaxHP)
	s.EnergyUsed = r.IntN(101)
	s.PowerLeft = r.IntN(4)
	s.Inventory = nil
	for _, it := range game.Items() {
		if r.IntN(2) == 0 {
			s.Inventory = append(s.Inventory, game.Item{ID: it.ID, Qty: 1 + r.IntN(20)})
		}
		if it.Slot != "" && r.IntN(3) == 0 && s.Equip(it.ID) == nil {
			continue
		}
	}
	s.Story = r.IntN(game.StoryEnd + 1)
	s.Hutan = game.HutanProgress{Wave: r.IntN(4), Kills: r.IntN(46), Briefed: r.IntN(3) > 0}
	s.Trials = map[string]game.HutanProgress{}
	for _, m := range []string{"gua_goblin", "gunung_batu"} {
		if r.IntN(3) > 0 {
			s.Trials[m] = game.HutanProgress{Wave: r.IntN(4), Kills: r.IntN(101)}
		}
	}
	for _, m := range game.ExploreMaps {
		if r.IntN(3) == 0 {
			s.Visited = append(s.Visited, m)
		}
	}
	s.House = r.IntN(2) == 0
	for _, h := range game.Heroes {
		if r.IntN(2) == 0 {
			s.Allies = append(s.Allies, h.ID)
			if len(s.Party) < 3 && r.IntN(3) > 0 {
				s.Party = append(s.Party, h.ID)
			}
			if r.IntN(3) == 0 {
				if s.AllyHP == nil {
					s.AllyHP = game.HPMap{}
				}
				s.AllyHP[h.ID] = r.IntN(31)
			}
			if r.IntN(3) == 0 {
				if s.HeroLevels == nil {
					s.HeroLevels = map[string]int{}
				}
				s.HeroLevels[h.ID] = 1 + r.IntN(20)
			}
		}
	}
	if r.IntN(2) == 0 {
		s.Soldiers = r.IntN(51)
		s.SoldiersRest = r.IntN(s.Soldiers + 1)
		s.SoldierLevel = r.IntN(21)
		s.Formation = pilih(k, game.Formations).ID
	}
	if r.IntN(2) == 0 {
		s.Adapt = &game.Adapt{Factor: 900 + r.IntN(251)}
		for i := r.IntN(9); i > 0; i-- {
			s.Adapt.Recent += string("EEEEWLLF"[r.IntN(8)])
		}
	}
	for _, q := range game.Quests() {
		if r.IntN(3) == 0 {
			s.Quests = append(s.Quests, game.QuestProgress{ID: q.ID, Status: "active", Progress: r.IntN(q.Count)})
		}
	}
	if r.IntN(2) == 0 {
		s.Bank, s.BankDay = r.IntN(60_000), k.ms/hari-int64(r.IntN(12))
	}
	m := pilih(k, petaMain)
	if m == "rumah_pemain" {
		s.House = true
	}
	s.Map = m
	s.X, s.Y = k.petakAcak(m)
	s.PlaceAtTileCenter()
	return s
}

var petaMain = []string{"desa_awal", "desa_awal", "perbatasan", "perbatasan", "hutan_lebat", "hutan_lebat", "gua_goblin", "gunung_batu", "gua_batu", "istana_kegelapan",
	"ruang_takhta", "toko_ramuan", "aula_pelatihan", "rumah_pemain"}

func (k *rekam) petakAcak(m string) (int, int) {
	for {
		x, y := k.r.IntN(180), k.r.IntN(72)
		if game.Walkable(m, x, y) {
			return x, y
		}
	}
}

func (k *rekam) barangAcak() string {
	if len(k.st.Inventory) > 0 && k.r.IntN(3) > 0 {
		return pilih(k, k.st.Inventory).ID
	}
	return pilih(k, game.Items()).ID
}

func (k *rekam) acakan(n int) {
	k.catat("acak")
	r := k.r
	aksi := []string{"attack", "attack", "attack", "defend", "skill1", "skill2", "potion", "flee", "dodge", "udara", "petir"}
	toko := []string{"", "toko", "makan", "peralatan"}
	awal := k.n
	batas := 0
	for k.n-awal < n {
		if k.n >= batas {
			batas = k.n + 60 + r.IntN(120)
			k.ms += r.Int64N(4 * 3_600_000)
			k.set(k.stateAcak(), nil)
		}
		if k.bt != nil && r.IntN(12) > 0 { // teruskan pertarungan
			k.ms += []int64{90, 400, 900, 1300, 2600, 9000}[r.IntN(6)] + r.Int64N(200)
			if r.IntN(5) == 0 {
				k.do("GET", "/v1/battle", nil)
			} else {
				k.aksi(pilih(k, aksi))
			}
			continue
		}
		k.ms += []int64{0, 60, 300, 1500, 20_000, 400_000}[r.IntN(6)] + r.Int64N(100)
		if r.IntN(300) == 0 {
			k.ms += r.Int64N(9 * hari)
		}
		s := &k.st
		switch r.IntN(34) {
		case 0, 1, 2, 3, 4:
			b := M{}
			switch r.IntN(4) {
			case 0:
				b["boss"] = true
			case 1:
				b["enemy"] = pilih(k, musuh)
			case 2:
				b["wounds"] = r.IntN(6)
			}
			k.do("POST", "/v1/battle/start", b)
		case 5, 6: // gerak dekat atau jauh
			m, x, y := s.Map, s.X+r.IntN(13)-6, s.Y+r.IntN(13)-6
			if r.IntN(3) == 0 {
				m = pilih(k, petaMain)
				x, y = k.petakAcak(m)
				k.ms += r.Int64N(60_000)
			}
			k.gerak(m, max(0, x), max(0, y), r.Float64()*3)
		case 7, 8, 9:
			var obj []M
			for i := 0; i < 1+r.IntN(4); i++ {
				obj = append(obj, M{"kind": pilih(k, []string{"pohon", "batu", "rumput"}), "x": s.X + r.IntN(9) - 4, "z": s.Y + r.IntN(9) - 4})
			}
			k.do("POST", "/v1/world/break", M{"map": s.Map, "fx": s.FX, "fz": s.FZ, "yaw": s.Yaw, "objects": obj})
		case 10:
			c := pilih(k, game.Chests())
			if r.IntN(2) == 0 {
				k.ubah(func(s *game.State) { s.Map, s.X, s.Y = c.Map, c.X, c.Y; s.PlaceAtTileCenter() })
			}
			k.do("POST", "/v1/world/chest", M{"id": c.ID, "map": s.Map, "fx": s.FX, "fz": s.FZ, "yaw": 0})
		case 11, 12:
			it := pilih(k, game.Items())
			b := M{"shop": it.Shop, "item": it.ID, "qty": 1 + r.IntN(6)}
			if r.IntN(2) == 0 {
				b["request_id"] = fmt.Sprint("a", r.IntN(6))
			}
			k.do("POST", "/v1/shop/"+pilih(k, []string{"buy", "buy", "barter"}), b)
		case 13:
			k.do("POST", "/v1/shop/sell", M{"shop": pilih(k, toko), "item": k.barangAcak(), "qty": 1 + r.IntN(6)})
		case 14, 15:
			k.do("POST", "/v1/inventory/"+pilih(k, []string{"use", "equip"}), M{"item": k.barangAcak()})
		case 16:
			k.do("POST", "/v1/inventory/unequip", M{"slot": pilih(k, []string{"weapon", "armor", "helmet", "boots", "offhand"})})
		case 17:
			k.do("POST", "/v1/rest", nil)
		case 18:
			k.do("POST", "/v1/bank/"+pilih(k, []string{"deposit", "withdraw", "interest"}), M{"amount": r.IntN(5000)})
		case 19:
			k.do("POST", "/v1/storage/"+pilih(k, []string{"put", "take"}), M{"item": k.barangAcak(), "qty": 1 + r.IntN(9)})
		case 20:
			k.do("POST", "/v1/craft", M{"recipe": pilih(k, game.Recipes).ID, "qty": r.IntN(4)})
		case 21:
			k.do("POST", "/v1/talent", M{"talent": pilih(k, game.Talents).ID})
		case 22:
			k.do("POST", "/v1/achievements/claim", M{"achievement": pilih(k, game.Achievements).ID})
		case 23:
			k.do("POST", "/v1/allies/"+pilih(k, []string{"buy", "heal"}), M{"hero": pilih(k, game.Heroes).ID})
		case 24:
			p := []string{}
			for i := r.IntN(4); i > 0; i-- {
				p = append(p, pilih(k, game.Heroes).ID)
			}
			k.do("POST", "/v1/party", M{"party": p})
		case 25:
			if r.IntN(2) == 0 {
				k.do("POST", "/v1/soldiers/buy", M{})
			} else {
				k.do("POST", "/v1/soldiers/deploy", M{"count": r.IntN(max(1, s.Soldiers+1))})
			}
		case 26:
			k.do("POST", "/v1/soldiers/formation", M{"formation": pilih(k, game.Formations).ID})
		case 27:
			k.do("POST", "/v1/train/"+pilih(k, []string{"start", "claim"}), M{"kind": pilih(k, []string{"pahlawan", "prajurit"}), "target": pilih(k, game.Heroes).ID})
		case 28:
			q := pilih(k, game.Quests())
			k.do("POST", "/v1/quests/"+pilih(k, []string{"accept", "claim"}), M{"quest": q.ID})
		case 29:
			st, ok := s.StoryNow()
			if ok && st.Kind == "talk" && r.IntN(2) == 0 {
				k.ubah(func(s *game.State) { s.Map, s.X, s.Y = st.Map, st.X, st.Y+1; s.PlaceAtTileCenter() })
			}
			k.do("POST", "/v1/story/talk", M{"npc": pilih(k, []string{st.NPC, st.NPC, "elara"})})
			k.do("POST", "/v1/hutan/brief", nil)
		case 30:
			k.do("POST", "/v1/warga/talk", M{"warga": pilih(k, game.WargaIDs)})
			k.do("POST", "/v1/players/me/hero", M{"hero": pilih(k, game.Heroes).ID})
		case 31:
			c := pilih(k, game.Cosmetics)
			k.do("POST", "/v1/wardrobe/buy", M{"item": c.ID, "request_id": fmt.Sprint("w", r.IntN(9))})
			l := M{"face": "bulat", "width": r.IntN(7) - 3}
			if c.Category == "skin" {
				l["skin"] = c.ID
			} else if c.Category == "aksesori" {
				l["accessories"] = []string{c.ID}
			}
			k.do("POST", "/v1/players/me/look", M{"look": l})
		case 32:
			k.do("POST", "/v1/world/raid/claim", nil)
			k.do("POST", "/v1/world/secret", M{"id": pilih(k, game.Secrets).ID})
			k.do("POST", "/v1/house/buy", nil)
		case 33:
			k.do("GET", pilih(k, []string{"/v1/players/me", "/v1/quests", "/v1/story", "/v1/world/events", "/v1/time", "/v1/world?map=" + s.Map, "/v1/battle"}), nil)
		}
	}
}
