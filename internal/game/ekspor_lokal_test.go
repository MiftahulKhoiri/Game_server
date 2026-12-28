package game

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"go/ast"
	"go/constant"
	"go/parser"
	"go/token"
	"go/types"
	"math"
	"os"
	"path/filepath"
	"reflect"
	"sort"
	"strings"
	"testing"
)

// Ekspor data statis untuk mesin lokal The Last Dragon (docs/TLD_OFFLINE.md): peta, barang, musuh, cerita, bentuk
// JSON (skema), konstanta, dan pesan galat. GDScript di client/games/the_last_dragon_2/scripts/lokal/ memakai hasilnya,
// jadi tidak ada angka yang diketik dua kali. `go test ./internal/game` GAGAL bila hasil ekspor sudah tidak sama
// dengan sumber Go; perbarui dengan: TLD_EKSPOR=1 go test ./internal/game -run TestEksporLokal
const (
	eksporData  = "../../client/games/the_last_dragon_2/data/lokal/data.json"
	eksporKonst = "../../client/games/the_last_dragon_2/scripts/lokal/konst.gd"
)

func TestEksporLokal(t *testing.T) {
	data, err := json.MarshalIndent(dataLokal(t), "", " ")
	if err != nil {
		t.Fatal(err)
	}
	for path, want := range map[string][]byte{eksporData: append(data, '\n'), eksporKonst: konstLokal(t)} {
		if os.Getenv("TLD_EKSPOR") != "" {
			if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
				t.Fatal(err)
			}
			if err := os.WriteFile(path, want, 0o644); err != nil {
				t.Fatal(err)
			}
			continue
		}
		got, err := os.ReadFile(path)
		if err != nil {
			t.Fatal(err)
		}
		if !bytes.Equal(got, want) {
			t.Errorf("%s tidak cocok lagi dengan sumber Go; jalankan scripts/tld-lokal-test.sh ekspor, lalu sesuaikan mesin lokal bila ATURAN (bukan hanya data) berubah", path)
		}
	}
}

func dataLokal(t *testing.T) map[string]any {
	type musuh struct {
		Enemy
		Profile AIProfile
	}
	var list []musuh
	for _, e := range enemies {
		if e.Zones == nil {
			e.Zones = []string{}
		}
		list = append(list, musuh{e, ProfileFor(e)})
	}
	var village []string
	names := map[string]string{}
	for id := range worldMaps {
		if InVillage(id) {
			village = append(village, id)
		}
		names[id] = MapName(id)
	}
	sort.Strings(village)
	// Pintu: tempat tiba (petak bisa diinjak) dan jarak jalan dari sana ke setiap pintu di peta tujuan (-1 = putus).
	type pintu struct {
		Door
		Ax, Ay int
		Cost   map[int]float64
	}
	var doors []pintu
	for _, d := range Doors {
		x, y, ok := nearestWalkable(d.To, d.AtX, d.AtY, int(arriveSlack))
		if !ok {
			t.Fatalf("pintu %v tidak punya petak tiba", d)
		}
		p := pintu{Door: d, Ax: x, Ay: y, Cost: map[int]float64{}}
		f := cachedField(d.To, x, y)
		for j, o := range Doors {
			if o.Map == d.To {
				c := pathLen(d.To, f, o.X, o.Y)
				if math.IsInf(c, 1) {
					c = -1
				}
				p.Cost[j] = c
			}
		}
		doors = append(doors, p)
	}
	gates := []map[string]any{}
	for k, v := range storyGates {
		gates = append(gates, map[string]any{"from": k[0], "to": k[1], "step": v})
	}
	sort.Slice(gates, func(i, j int) bool { return gates[i]["step"].(int) < gates[j]["step"].(int) })
	pools := map[int]any{}
	for tier := 1; tier <= 4; tier++ {
		var p []map[string]any
		for _, e := range chestPool(tier) {
			p = append(p, map[string]any{"id": e.id, "qty": e.qty, "weight": e.weight})
		}
		pools[tier] = p
	}
	for _, c := range chests {
		if c.Tier < 1 || c.Tier > 4 {
			t.Fatal("tingkat peti baru: tambah ekspor chestPool")
		}
	}
	shops := map[string]any{}
	for _, s := range []string{ShopPotion, ShopFood, ShopGear} {
		l, err := ShopItems(s)
		if err != nil {
			t.Fatal(err)
		}
		shops[s] = l
	}
	return map[string]any{
		"catatan": "Dibuat dari sumber Go oleh internal/game/ekspor_lokal_test.go; JANGAN DIUBAH MANUAL.",
		"skema":   skemaLokal(State{}, Battle{}, BattleView{}, Loot{}, Rewards{}, Event{}, ItemDef{}, Cosmetic{}, QuestDef{}, StoryStep{}, BreakTarget{}),
		"awal":    NewState(),
		"musuh":   list, "barang": items, "toko": shops, "misi": quests, "peti": chests, "isi_peti": pools,
		"kosmetik": Cosmetics, "kategori": CosmeticCats, "pilihan": LookOptions, "tingkat": Tiers,
		"rambut": HairColors, "kulit": SkinColors, "mata": EyeColors,
		"pahlawan": Heroes, "peran": HeroRole, "formasi": Formations, "gaya": WeaponStyles, "gaya_perisai": offhandStyles,
		"resep": Recipes, "kemampuan": Talents, "pencapaian": Achievements, "cerita": Story, "gerbang": gates,
		"wilayah": Zones, "jelajah": ExploreMaps, "rahasia": Secrets, "luar": outdoorMaps,
		"pintu": doors, "ujian": Trials, "tahap": StageKills, "peta_ukuran": worldMaps, "peta_nama": names, "desa": village,
		"bos": bossSpots, "kuat_peta": mapPower, "kuat_asal": homePower,
		"tahap_hp": tahapHP, "tahap_atk": tahapAtk, "tahap_hadiah": tahapHadiah, "kata_taktik": tacticVerb,
		"warga": WargaIDs, "penjaga_toko": shopKeepers, "avatar": Avatars, "isi_ulang": CooldownMs,
		"petak": mapRows, "bisa_diinjak": walkableTiles,
	}
}

// skemaLokal: bentuk JSON (urutan kolom, omitempty, jenis) struct Go, untuk bentuk.gd.
func skemaLokal(roots ...any) map[string]any {
	out := map[string]any{}
	var jenis func(reflect.Type) map[string]any
	var tambah func(reflect.Type)
	jenis = func(rt reflect.Type) map[string]any {
		switch rt.Kind() {
		case reflect.Int, reflect.Int64:
			return map[string]any{"t": "int", "g": rt.String()}
		case reflect.Float64:
			return map[string]any{"t": "float", "g": "float64"}
		case reflect.Bool:
			return map[string]any{"t": "bool", "g": "bool"}
		case reflect.String:
			return map[string]any{"t": "str", "g": "string"}
		case reflect.Slice:
			return map[string]any{"t": "list", "e": jenis(rt.Elem()), "g": rt.String()}
		case reflect.Map:
			return map[string]any{"t": "map", "e": jenis(rt.Elem()), "g": rt.String()}
		case reflect.Pointer:
			return map[string]any{"t": "ptr", "e": jenis(rt.Elem()), "g": rt.String()}
		case reflect.Struct:
			tambah(rt)
			return map[string]any{"t": "struct", "s": rt.Name(), "g": rt.String()}
		}
		panic("jenis kolom baru di skema: " + rt.String())
	}
	tambah = func(rt reflect.Type) {
		if _, ok := out[rt.Name()]; ok {
			return
		}
		out[rt.Name()] = nil
		var f []map[string]any
		for i := 0; i < rt.NumField(); i++ {
			sf := rt.Field(i)
			name, opt, _ := strings.Cut(sf.Tag.Get("json"), ",")
			if name == "" || name == "-" {
				panic("kolom tanpa nama JSON: " + rt.Name() + "." + sf.Name)
			}
			j := jenis(sf.Type)
			j["n"] = name
			if opt == "omitempty" {
				j["o"] = true
			}
			f = append(f, j)
		}
		out[rt.Name()] = f
	}
	for _, r := range roots {
		tambah(reflect.TypeOf(r))
	}
	return out
}

type imporKosong struct{}

func (imporKosong) Import(path string) (*types.Package, error) {
	if path != "math" && path != "errors" && path != "fmt" { // hanya nama paketnya yang dibutuhkan
		return nil, errors.New("tidak dipakai")
	}
	p := types.NewPackage(path, filepath.Base(path))
	p.MarkComplete()
	return p, nil
}

// konstLokal membaca konstanta dan pesan galat langsung dari kode sumber paket ini menjadi konst.gd.
func konstLokal(t *testing.T) []byte {
	fset := token.NewFileSet()
	paths, err := filepath.Glob("*.go")
	if err != nil {
		t.Fatal(err)
	}
	sort.Strings(paths)
	var files []*ast.File
	for _, p := range paths {
		if strings.HasSuffix(p, "_test.go") || p == "tiles_gen.go" {
			continue
		}
		f, err := parser.ParseFile(fset, p, nil, 0)
		if err != nil {
			t.Fatal(err)
		}
		files = append(files, f)
	}
	info := &types.Info{Types: map[ast.Expr]types.TypeAndValue{}}
	conf := types.Config{Importer: imporKosong{}, Error: func(error) {}}
	pkg, _ := conf.Check("game", fset, files, info)
	var b strings.Builder
	b.WriteString("extends RefCounted\n## Konstanta dan pesan galat server The Last Dragon.\n## Dibuat dari sumber Go oleh internal/game/ekspor_lokal_test.go; JANGAN DIUBAH MANUAL.\n\n")
	scope := pkg.Scope()
	for _, name := range scope.Names() {
		c, ok := scope.Lookup(name).(*types.Const)
		if !ok {
			continue
		}
		v := c.Val()
		s := v.ExactString()
		basic, _ := c.Type().Underlying().(*types.Basic)
		switch {
		case basic == nil || v.Kind() == constant.Unknown:
			t.Fatalf("konstanta %s tidak terbaca", name)
		case basic.Kind() == types.UntypedRune:
			r, _ := constant.Int64Val(v)
			s = gdString(string(rune(r)))
		case v.Kind() == constant.String:
			s = gdString(constant.StringVal(v))
		case basic.Info()&types.IsFloat != 0:
			f, _ := constant.Float64Val(v)
			s = fmt.Sprint(f)
			if !strings.ContainsAny(s, ".e") {
				s += ".0"
			}
		}
		fmt.Fprintf(&b, "const %s := %s\n", name, s)
	}
	b.WriteString("\n")
	var errs []string
	for _, f := range files {
		for _, d := range f.Decls {
			g, ok := d.(*ast.GenDecl)
			if !ok || g.Tok != token.VAR {
				continue
			}
			for _, sp := range g.Specs {
				vs := sp.(*ast.ValueSpec)
				for i, n := range vs.Names {
					if !strings.HasPrefix(n.Name, "Err") {
						continue
					}
					call, ok := vs.Values[i].(*ast.CallExpr)
					if !ok {
						t.Fatalf("galat %s tidak terbaca", n.Name)
					}
					var args []any
					for _, a := range call.Args {
						v := info.Types[a].Value
						if v == nil {
							t.Fatalf("galat %s: argumen bukan konstanta", n.Name)
						}
						if v.Kind() == constant.String {
							args = append(args, constant.StringVal(v))
						} else {
							k, _ := constant.Int64Val(v)
							args = append(args, k)
						}
					}
					errs = append(errs, fmt.Sprintf("const %s := %s\n", n.Name, gdString(fmt.Sprintf(args[0].(string), args[1:]...))))
				}
			}
		}
	}
	sort.Strings(errs)
	b.WriteString(strings.Join(errs, ""))
	return []byte(b.String())
}

func gdString(s string) string {
	return `"` + strings.NewReplacer(`\`, `\\`, `"`, `\"`, "\n", `\n`).Replace(s) + `"`
}
