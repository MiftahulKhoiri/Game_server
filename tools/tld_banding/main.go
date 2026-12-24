// Perekam uji pembanding mesin lokal The Last Dragon (docs/TLD_OFFLINE.md).
//
// Menjalankan penangan server ASLI (internal/api) dengan store sementara, sumber acak dan jam suntikan, lalu
// merekam setiap permintaan: badan, undian acak, jam, status, jawaban, serta state & pertarungan di database.
// client/tests/tld_mesin_test.gd memutar rekaman yang sama pada mesin GDScript dan membandingkan semuanya.
//
//	go run ./tools/tld_banding -o /tmp/rekaman.jsonl -n 12000 -benih 1
//
// Satu baris = satu JSON: {"set":{player,battle}} memulai keadaan baru, {"catat":"..."} penanda adegan, selain itu
// {"m","p","b","a":[n,hasil,...],"t":ms,"s":status,"r":jawaban,"st":state,"bt":battle}; "st"/"bt" hanya ditulis
// bila berubah sejak baris sebelumnya.
package main

import (
	"bufio"
	"bytes"
	"database/sql"
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"log"
	"log/slog"
	"math/rand/v2"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"time"

	"github.com/MiftahulKhoiri/Game_server/internal/api"
	"github.com/MiftahulKhoiri/Game_server/internal/game"
	"github.com/MiftahulKhoiri/Game_server/internal/store"
	"github.com/MiftahulKhoiri/Game_server/internal/version"
)

type M = map[string]any

type rekam struct {
	h     http.Handler
	db    *sql.DB
	out   *bufio.Writer
	r     *rand.Rand // pilihan skenario
	undi  *rand.Rand // sumber acak permainan
	pita  []int
	ms    int64
	token string
	id    string

	st     game.State // state terakhir di database
	bt     *game.Battle
	ver    int
	stJS   string
	btJS   string
	jawab  []byte
	n      int
	hitung map[string]int // "METODE jalur status" -> jumlah
	pesan  map[string]int // pesan galat -> jumlah
}

func cek(err error) {
	if err != nil {
		log.Panic(err)
	}
}

func cap(ms int64) string { return time.UnixMilli(ms).UTC().Format(time.RFC3339Nano) }

func main() {
	out := flag.String("o", "/tmp/tld_rekaman.jsonl", "berkas rekaman")
	n := flag.Int("n", 12000, "jumlah permintaan acak")
	benih := flag.Uint64("benih", 1, "benih acak")
	flag.Parse()

	dir, err := os.MkdirTemp("", "tldbanding")
	cek(err)
	defer os.RemoveAll(dir)
	path := filepath.Join(dir, "game.db")
	st, err := store.Open(path)
	cek(err)
	defer st.Close()
	db, err := sql.Open("sqlite", "file:"+path+"?_pragma=busy_timeout(5000)&_pragma=synchronous(OFF)")
	cek(err)
	defer db.Close()
	f, err := os.Create(*out)
	cek(err)

	k := &rekam{db: db, out: bufio.NewWriterSize(f, 1<<20), r: rand.New(rand.NewPCG(*benih, 7)), undi: rand.New(rand.NewPCG(*benih, 99)),
		ms: 1_800_000_000_123, hitung: map[string]int{}, pesan: map[string]int{}}
	api.IPRate, api.IPBurst, api.PlayerRate, api.PlayerBurst = 1e9, 1<<30, 1e9, 1<<30
	game.Now = func() int64 { return k.ms / 1000 }
	k.h = api.NewWithClock(st, slog.New(slog.NewTextHandler(io.Discard, nil)), version.Info{MinClient: "0.0.1"},
		game.RandFunc(func(n int) int {
			v := k.undi.IntN(n)
			k.pita = append(k.pita, n, v)
			return v
		}), func() time.Time { return time.UnixMilli(k.ms) })

	w := k.kirim("POST", "/v1/players", []byte(`{"name":"Penguji","email":"uji@contoh.test","password":"kata-sandi-uji-1"}`))
	var baru struct {
		Player game.Player `json:"player"`
		Token  string      `json:"token"`
	}
	cek(json.Unmarshal(w.Body.Bytes(), &baru))
	k.token, k.id = baru.Token, baru.Player.ID
	_, err = db.Exec(`UPDATE sessions SET created_at='2090-01-01T00:00:00Z', last_used='2090-01-01T00:00:00Z'`)
	cek(err)

	k.skenario()
	k.acakan(*n)

	cek(k.out.Flush())
	cek(f.Close())
	k.laporan()
}

func (k *rekam) kirim(m, p string, badan []byte) *httptest.ResponseRecorder {
	req := httptest.NewRequest(m, p, bytes.NewReader(badan))
	if k.token != "" {
		req.Header.Set("Authorization", "Bearer "+k.token)
	}
	w := httptest.NewRecorder()
	k.h.ServeHTTP(w, req)
	return w
}

var reUpd = regexp.MustCompile(`"updated_at":"[^"]*"`)

// do mengirim satu permintaan (badan nil = kosong) dan merekamnya. Mengembalikan status.
func (k *rekam) do(m, p string, badan any) int {
	var js []byte
	if badan != nil {
		var err error
		js, err = json.Marshal(badan)
		cek(err)
	}
	k.pita = k.pita[:0]
	w := k.kirim(m, p, js)
	verLama := k.ver
	stLama, btLama := k.stJS, k.btJS
	k.baca()
	if k.ver != verLama { // store memakai jam asli untuk updated_at: samakan dengan jam suntikan
		_, err := k.db.Exec(`UPDATE players SET updated_at=? WHERE id=?`, cap(k.ms), k.id)
		cek(err)
	}
	k.jawab = bytes.TrimSpace(reUpd.ReplaceAll(w.Body.Bytes(), []byte(`"updated_at":"`+k.upd()+`"`)))
	if !json.Valid(k.jawab) {
		log.Panicf("jawaban bukan JSON: %s %s %s", m, p, k.jawab)
	}
	b := M{"m": m, "p": p, "t": k.ms, "s": w.Code, "r": json.RawMessage(k.jawab), "v": k.ver}
	if badan != nil {
		b["b"] = json.RawMessage(js)
	}
	if len(k.pita) > 0 {
		b["a"] = k.pita
	}
	if k.stJS != stLama {
		b["st"] = json.RawMessage(k.stJS)
	}
	if k.btJS != btLama {
		b["bt"] = json.RawMessage(k.btJS)
	}
	k.tulis(b)
	k.n++
	jalur, _, _ := bytes.Cut([]byte(p), []byte("?"))
	k.hitung[fmt.Sprintf("%s %s %d", m, jalur, w.Code)]++
	if w.Code >= 400 {
		var e struct{ Error string }
		_ = json.Unmarshal(k.jawab, &e)
		k.pesan[reAngka.ReplaceAllString(e.Error, "#")]++
	}
	return w.Code
}

var reAngka = regexp.MustCompile(`\d+`)

func (k *rekam) upd() string {
	var s string
	cek(k.db.QueryRow(`SELECT updated_at FROM players WHERE id=?`, k.id).Scan(&s))
	return s
}

func (k *rekam) tulis(v any) {
	js, err := json.Marshal(v)
	cek(err)
	k.out.Write(js)
	k.out.WriteByte('\n')
}

func (k *rekam) baca() {
	cek(k.db.QueryRow(`SELECT state, version FROM players WHERE id=?`, k.id).Scan(&k.stJS, &k.ver))
	k.st = game.State{}
	cek(json.Unmarshal([]byte(k.stJS), &k.st))
	k.btJS, k.bt = "null", nil
	if err := k.db.QueryRow(`SELECT state FROM battles WHERE player_id=?`, k.id).Scan(&k.btJS); err == nil {
		k.bt = &game.Battle{}
		cek(json.Unmarshal([]byte(k.btJS), k.bt))
	}
}

// set mengganti state (dan pertarungan) di database lalu mencatatnya sebagai awal keadaan baru.
func (k *rekam) set(st game.State, bt *game.Battle) {
	if st.Inventory == nil {
		st.Inventory = []game.Item{} // server tidak pernah menyimpan null
	}
	js, err := json.Marshal(st)
	cek(err)
	_, err = k.db.Exec(`UPDATE players SET state=?, updated_at=? WHERE id=?`, string(js), cap(k.ms), k.id)
	cek(err)
	_, err = k.db.Exec(`DELETE FROM battles`)
	cek(err)
	if bt != nil {
		bjs, err := json.Marshal(bt)
		cek(err)
		_, err = k.db.Exec(`INSERT INTO battles (player_id, state, updated_at) VALUES (?,?,?)`, k.id, string(bjs), cap(k.ms))
		cek(err)
	}
	k.baca()
	var cr string
	cek(k.db.QueryRow(`SELECT created_at FROM players WHERE id=?`, k.id).Scan(&cr))
	k.tulis(M{"set": M{"player": M{"id": k.id, "name": "Penguji", "email": "uji@contoh.test", "state": json.RawMessage(k.stJS), "version": k.ver,
		"created_at": cr, "updated_at": cap(k.ms)}, "battle": json.RawMessage(k.btJS)}, "t": k.ms})
}

// ubah mengubah state sekarang (pertarungan tetap).
func (k *rekam) ubah(fn func(*game.State)) {
	fn(&k.st)
	k.set(k.st, k.bt)
}

func (k *rekam) catat(s string) { k.tulis(M{"catat": s}) }

func (k *rekam) laporan() {
	fmt.Printf("permintaan: %d\n", k.n)
	tampil := func(judul string, m map[string]int) {
		keys := make([]string, 0, len(m))
		for s := range m {
			keys = append(keys, s)
		}
		sort.Strings(keys)
		fmt.Println(judul, len(keys))
		for _, s := range keys {
			fmt.Printf("  %6d  %s\n", m[s], s)
		}
	}
	tampil("== jalur dan status:", k.hitung)
	tampil("== pesan galat:", k.pesan)
}
