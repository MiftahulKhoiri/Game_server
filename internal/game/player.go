// Package game berisi aturan dan model data inti game RPG.
//
// Paket ini sengaja tidak tahu apa pun soal HTTP atau database, supaya
// logika game mudah diuji dan dikembangkan tanpa menyentuh lapisan lain.
package game

import (
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"slices"
	"time"
)

// Batas-batas dasar yang dipakai validasi. Angka-angka ini draf awal dan
// akan menyesuaikan desain game (lihat docs/GAME_DESIGN.md).
const (
	MaxLevel     = 100
	MaxInventory = 200
	MaxStack     = 999
)

// Item adalah satu tumpukan barang di tas pemain.
type Item struct {
	ID  string `json:"id"`
	Qty int    `json:"qty"`
}

// State adalah kemajuan permainan yang disimpan server untuk satu pemain.
type State struct {
	Level int    `json:"level"`
	XP    int    `json:"xp"`
	HP    int    `json:"hp"`
	MaxHP int    `json:"max_hp"`
	Gold  int    `json:"gold"`
	Map   string `json:"map"`
	X     int    `json:"x"`
	Y     int    `json:"y"`
	// FX, FZ, Yaw adalah posisi halus untuk dunia 3D: satuan dunia = 1 petak, jadi
	// petak (X, Y) mencakup FX di [X, X+1) dan FZ di [Y, Y+1). Yaw = arah hadap (radian).
	// Petak (X, Y) tetap yang dipakai aturan server; lihat NormalizePose.
	FX        float64 `json:"fx"`
	FZ        float64 `json:"fz"`
	Yaw       float64 `json:"yaw"`
	Inventory []Item  `json:"inventory"`
	// Hero adalah id pahlawan yang dipakai (lihat hero.go); kosong = pahlawan bawaan.
	Hero string `json:"hero,omitempty"`
	// Talent: peringkat pohon kemampuan; Done: pencapaian terbuka; Wins: total kemenangan; Crafted: total
	// barang ditempa (roadmap no. 139, 145, 150). Semua hanya diubah server (progress.go).
	Talent  map[string]int `json:"talent,omitempty"`
	Done    []string       `json:"achievements,omitempty"`
	Taken   []string       `json:"achievements_taken,omitempty"` // hadiahnya sudah diambil
	Wins    int            `json:"wins,omitempty"`
	Crafted int            `json:"crafted,omitempty"`
	// Bank: emas tabungan; Storage: peti simpan di rumah; Ledger: riwayat transaksi terakhir
	// (roadmap no. 180-182). Hanya diubah server (economy.go).
	Bank    int           `json:"bank,omitempty"`
	BankDay int64         `json:"bank_day,omitempty"`
	Friends []string      `json:"friends,omitempty"` // daftar teman untuk dagang (no. 176, v0.79.0) // hari (UTC) bunga terakhir dihitung; 0 = belum pernah (v0.79.0)
	Storage []Item        `json:"storage,omitempty"`
	Ledger  []LedgerEntry `json:"ledger,omitempty"`
	// Dunia (roadmap no. 190-199): peta yang pernah dikunjungi, tempat rahasia yang ditemukan,
	// kemajuan pertahanan desa saat Serbuan Goblin, dan jumlah serbuan yang berhasil dihalau.
	Visited  []string     `json:"visited,omitempty"`
	Secrets  []string     `json:"secrets,omitempty"`
	Raid     RaidProgress `json:"raid,omitempty"`
	Defended int          `json:"defended,omitempty"`
	// House: sudah membeli rumah di Desa Awal (roadmap no. 127), hanya diubah server (house.go).
	House bool `json:"house,omitempty"`
	// Reputation: ingatan dan keakraban tiap warga (roadmap no. 58-59), hanya diubah server (warga.go).
	Reputation map[string]Rep `json:"reputation,omitempty"`
	// Outfit: variasi warna pakaian pahlawan 0..NumOutfits-1 (roadmap no. 14); 0 = warna asli.
	Outfit int `json:"outfit,omitempty"`
	// Allies: pahlawan yang sudah dibeli sebagai pendamping; Party: yang dipasang mendampingi (maks MaxParty).
	// Keduanya hanya diubah server (lihat ally.go).
	Allies []string `json:"allies,omitempty"`
	Party  []string `json:"party,omitempty"`
	// AllyHP menyimpan HP setiap pahlawan pendamping yang dimiliki; kosong pada akun lama = HP penuh.
	AllyHP HPMap `json:"ally_hp,omitempty"`
	// Soldiers: jumlah prajurit biasa yang dibeli (maks MaxSoldiers); semuanya ikut bertarung (lihat ally.go).
	Soldiers int `json:"soldiers,omitempty"`
	// SoldiersRest: prajurit yang disimpan di kem dan tidak ikut bertarung (0..Soldiers). Yang ikut = Soldiers - SoldiersRest;
	// kosong (0) berarti semua ikut, jadi data lama tetap sama.
	SoldiersRest int `json:"soldiers_rest,omitempty"`
	// Formation: formasi prajurit (party.go, v0.78.0); "" = barisan (perilaku lama).
	Formation string `json:"formation,omitempty"`
	// Adapt: adaptive difficulty (adapt.go, v0.78.0). Opsional: nil = netral.
	Adapt *Adapt `json:"adapt,omitempty"`
	// HeroLevels: level latihan tiap pahlawan pembantu (kosong = level 1); SoldierLevel: level seluruh prajurit;
	// Training: latihan yang sedang berjalan di Aula Pelatihan. Hanya diubah server (lihat train.go).
	HeroLevels   map[string]int `json:"hero_levels,omitempty"`
	SoldierLevel int            `json:"soldier_level,omitempty"`
	Training     []TrainJob     `json:"training,omitempty"`
	// Hutan: kemajuan misi Hutan Lebat (binatang dan bos Goblin), hanya diubah server (lihat hutan.go).
	Hutan HutanProgress `json:"hutan"`
	// Trials: kemajuan ujian Gua Goblin dan Gunung Batu (bentuknya sama dengan Hutan), hanya diubah server.
	Trials map[string]HutanProgress `json:"trials,omitempty"`
	// Equipment hanya diubah server (equip/unequip).
	Equipment Equipment `json:"equipment"`
	// Look: penampilan dari Character Creator; Wardrobe: kosmetik yang sudah dibeli; Receipts: id permintaan
	// pembelian terakhir (mencegah pembelian ganda saat permintaan diulang). Hanya diubah server (look.go, v0.82.0).
	Look     Look     `json:"look"`
	Wardrobe []string `json:"wardrobe,omitempty"`
	Receipts []string `json:"receipts,omitempty"`
	// Quests hanya diubah server (terima, kemajuan, klaim hadiah).
	Quests []QuestProgress `json:"quests,omitempty"`
	// Story: langkah cerita utama "The Last Dragon" yang sedang dijalani (0..StoryEnd), hanya diubah server (story.go).
	Story int `json:"story,omitempty"`
	// Broken: benda dunia yang dihancurkan ("peta|jenis|x|z" -> detik Unix), tumbuh lagi setelah BreakRespawnSec.
	Broken map[string]int64 `json:"broken,omitempty"`
	// Chests: peti harta yang sudah dibuka (id -> detik Unix), terisi lagi setelah ChestRespawnSec.
	Chests map[string]int64 `json:"chests,omitempty"`
	// LastWorldMs: waktu permintaan hadiah dunia terakhir (milidetik), untuk membatasi kecepatan.
	LastWorldMs int64 `json:"last_world_ms,omitempty"`
	// PoseMs: jam server (milidetik) saat posisi terakhir diterima lewat MoveTo; dasar batas kecepatan gerak.
	// Hanya diubah server (nilai dari klien diabaikan). 0 = data lama (dipakai waktu updated_at pemain).
	PoseMs int64 `json:"pose_ms,omitempty"`
	// PowerLeft: sisa pertarungan dengan Ramuan Kekuatan aktif.
	PowerLeft int `json:"power_left,omitempty"`
	// EnergyUsed: energi (kekuatan) yang terpakai, 0..MaxEnergy; 0 = penuh. Disimpan sebagai
	// "terpakai" supaya data lama otomatis berenergi penuh. Lihat energy.go.
	EnergyUsed int `json:"energy_used,omitempty"`
	// Avatar: ID gambar profil akun (avatar.go); kosong = gambar bawaan. Hanya diubah server.
	Avatar string `json:"avatar,omitempty"`
}

// Player adalah pemain lengkap beserta metadata penyimpanannya.
type Player struct {
	ID        string    `json:"id"`
	Name      string    `json:"name"`
	Email     string    `json:"email,omitempty"` // kosong untuk akun lama
	State     State     `json:"state"`
	Version   int       `json:"version"`
	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
}

// NewState mengembalikan kondisi awal untuk pemain baru.
func NewState() State {
	return State{
		Level:     1,
		HP:        30,
		MaxHP:     30,
		Map:       SpawnMap,
		X:         SpawnX,
		Y:         SpawnY,
		FX:        SpawnX + 0.5,
		FZ:        SpawnY + 0.5,
		Inventory: []Item{{ID: PotionID, Qty: 2}},
		Hero:      DefaultHero,
	}
}

// PlaceAtTileCenter menaruh pemain di tengah petak (X, Y), menghadap ke bawah layar.
func (s *State) PlaceAtTileCenter() {
	s.FX, s.FZ, s.Yaw = float64(s.X)+0.5, float64(s.Y)+0.5, 0
}

// AddItem menambah qty barang ke tas. Mengembalikan false bila tas penuh.
func (s *State) AddItem(id string, qty int) bool {
	for i := range s.Inventory {
		if s.Inventory[i].ID == id {
			s.Inventory[i].Qty = min(MaxStack, s.Inventory[i].Qty+qty)
			return true
		}
	}
	if len(s.Inventory) >= MaxInventory {
		return false
	}
	s.Inventory = append(s.Inventory, Item{ID: id, Qty: min(MaxStack, qty)})
	return true
}

// RemoveItem mengurangi qty barang. Mengembalikan false bila jumlahnya kurang.
func (s *State) RemoveItem(id string, qty int) bool {
	for i := range s.Inventory {
		if s.Inventory[i].ID != id {
			continue
		}
		if s.Inventory[i].Qty < qty {
			return false
		}
		s.Inventory[i].Qty -= qty
		if s.Inventory[i].Qty == 0 {
			s.Inventory = append(s.Inventory[:i], s.Inventory[i+1:]...)
		}
		return true
	}
	return false
}

// Validate memeriksa apakah State masuk akal. Server tidak boleh percaya
// data dari klien begitu saja.
func (s State) Validate() error {
	switch {
	case s.Level < 1 || s.Level > MaxLevel:
		return fmt.Errorf("level harus 1..%d", MaxLevel)
	case s.XP < 0:
		return errors.New("xp tidak boleh negatif")
	case s.MaxHP < 1:
		return errors.New("max_hp harus minimal 1")
	case s.HP < 0 || s.HP > s.MaxHP:
		return errors.New("hp harus 0..max_hp")
	case s.Gold < 0:
		return errors.New("gold tidak boleh negatif")
	case s.Map == "" || len(s.Map) > 64:
		return errors.New("map wajib diisi (maksimal 64 karakter)")
	case s.X < 0 || s.Y < 0:
		return errors.New("posisi tidak boleh negatif")
	case !finite(s.FX) || !finite(s.FZ) || !finite(s.Yaw):
		return errors.New("posisi halus harus bilangan biasa")
	case s.PoseMs < 0 || s.LastWorldMs < 0:
		return errors.New("cap waktu tidak boleh negatif")
	case !validFormation(s.Formation):
		return ErrUnknownFormation
	case !s.validFriends():
		return errors.New("daftar teman tidak sah")
	case !s.Adapt.valid():
		return errors.New("data adaptive difficulty tidak sah")
	case len(s.Broken) > maxBrokenKept+MaxBreakBatch || len(s.Chests) > len(chests):
		return errors.New("catatan dunia terlalu banyak")
	case s.EnergyUsed < 0 || s.EnergyUsed > MaxEnergy:
		return fmt.Errorf("energi terpakai harus 0..%d", MaxEnergy)
	case s.PowerLeft < 0 || s.PowerLeft > PowerBattles:
		return errors.New("sisa ramuan kekuatan tidak sah")
	case len(s.Inventory) > MaxInventory:
		return fmt.Errorf("inventori maksimal %d tumpukan", MaxInventory)
	}
	if err := s.ValidEconomy(); err != nil {
		return err
	}
	if !s.validWorld() {
		return errors.New("data penjelajahan tidak sah")
	}
	if h, ok := HeroByID(s.Hero); !ok || h.AllyOnly {
		return ErrUnknownHero
	}
	if err := s.validateAllies(); err != nil {
		return err
	}
	for id, hp := range s.AllyHP {
		if !slices.Contains(s.Allies, id) || hp < 0 || hp > AllyMaxHP {
			return errors.New("data HP pendamping tidak sah")
		}
	}
	if err := s.validateTraining(); err != nil {
		return err
	}
	if !s.validTrials() {
		return errors.New("kemajuan hutan/wilayah tidak sah")
	}
	if !validStory(s.Story) {
		return errors.New("kemajuan cerita tidak sah")
	}
	if !s.validTalents() || !s.validAchievements() {
		return errors.New("data kemampuan/pencapaian tidak sah")
	}
	if !s.validReputation() {
		return errors.New("data keakraban warga tidak sah")
	}
	if s.Outfit < 0 || s.Outfit >= NumOutfits {
		return ErrUnknownOutfit
	}
	if len(s.Equipment.Weapon) > 64 || len(s.Equipment.Armor) > 64 || len(s.Equipment.Helmet) > 64 ||
		len(s.Equipment.Boots) > 64 || len(s.Equipment.Offhand) > 64 {
		return errors.New("id perlengkapan terlalu panjang")
	}
	if err := s.validLook(); err != nil {
		return err
	}
	if err := validateQuests(s.Quests); err != nil {
		return err
	}
	for _, it := range s.Inventory {
		if it.ID == "" || len(it.ID) > 64 {
			return errors.New("id item wajib diisi (maksimal 64 karakter)")
		}
		if it.Qty < 1 || it.Qty > MaxStack {
			return fmt.Errorf("qty item harus 1..%d", MaxStack)
		}
	}
	return nil
}

func finite(v float64) bool { return !math.IsNaN(v) && !math.IsInf(v, 0) }

// HPMap adalah peta id -> HP. Saat dibaca dari JSON ia menerima bilangan bulat yang ditulis
// dengan desimal ("30.0"), karena klien Godot menuliskan semua angka seperti itu. Angka
// pecahan sungguhan (30.5) tetap ditolak.
type HPMap map[string]int

// UnmarshalJSON mengimplementasikan json.Unmarshaler.
func (m *HPMap) UnmarshalJSON(b []byte) error {
	var raw map[string]float64
	if err := json.Unmarshal(b, &raw); err != nil {
		return err
	}
	if raw == nil {
		*m = nil
		return nil
	}
	out := make(HPMap, len(raw))
	for id, v := range raw {
		if v != math.Trunc(v) || math.Abs(v) > 1e9 {
			return fmt.Errorf("HP %q harus bilangan bulat", id)
		}
		out[id] = int(v)
	}
	*m = out
	return nil
}
