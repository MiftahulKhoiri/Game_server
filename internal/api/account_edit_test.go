package api

import (
	"encoding/json"
	"net/http"
	"reflect"
	"strings"
	"testing"
)

const accountPath = "/v1/players/me/account"

func accountBody(name, email, password string) map[string]string {
	return map[string]string{"name": name, "email": email, "password": password}
}

func TestUpdateAccount(t *testing.T) {
	ts := newTestServer(t)
	me := register(t, ts, "Sekar")
	before := playerOf(t, second(do(t, "GET", ts.URL+"/v1/players/me", me.Token, nil)))

	resp, data := do(t, "POST", ts.URL+accountPath, me.Token, accountBody(" Sekar_Baru ", "Baru@Contoh.ID", testPassword))
	p := playerOf(t, data)
	if resp.StatusCode != http.StatusOK || p.Name != "Sekar_Baru" || p.Email != "baru@contoh.id" || p.ID != me.Player.ID {
		t.Fatalf("ganti nama+email: %d %s", resp.StatusCode, data)
	}
	if strings.Contains(string(data), testPassword) || strings.Contains(string(data), "pbkdf2") {
		t.Errorf("jawaban membocorkan kata sandi: %s", data)
	}
	// Token lama tetap berlaku; progres, versi, dan tanggal bergabung tidak berubah.
	after := playerOf(t, second(do(t, "GET", ts.URL+"/v1/players/me", me.Token, nil)))
	if after.Name != "Sekar_Baru" || after.Version != before.Version || !after.CreatedAt.Equal(before.CreatedAt) ||
		!reflect.DeepEqual(after.State, before.State) {
		t.Errorf("data berubah setelah ganti nama:\n%+v\n%+v", before, after)
	}
	for login, want := range map[string]int{"sekar_baru": 200, "BARU@contoh.id": 200, "Sekar": 401, "sekar@contoh.id": 401} {
		if resp, _ := postJSON(t, ts.URL+"/v1/login", map[string]string{"login": login, "password": testPassword}, nil); resp.StatusCode != want {
			t.Errorf("login %q setelah ganti: %d, mau %d", login, resp.StatusCode, want)
		}
	}
	// Ejaan huruf nama sendiri boleh diganti; email tetap.
	resp, data = do(t, "POST", ts.URL+accountPath, me.Token, accountBody("SEKAR_baru", "baru@contoh.id", testPassword))
	if resp.StatusCode != http.StatusOK || playerOf(t, data).Name != "SEKAR_baru" {
		t.Errorf("ganti ejaan nama sendiri: %d %s", resp.StatusCode, data)
	}
	// Nama & email lama bebas dipakai akun baru.
	register(t, ts, "Sekar")
}

func TestUpdateAccountRejects(t *testing.T) {
	ts := newTestServer(t)
	me := register(t, ts, "Sekar")
	register(t, ts, "Bayu")
	cases := []struct {
		name  string
		token string
		body  any
		want  int
		msg   string
	}{
		{"tanpa token", "", accountBody("Lain", "lain@contoh.id", testPassword), 401, ""},
		{"nama dipakai (beda huruf)", me.Token, accountBody("BAYU", "lain@contoh.id", testPassword), 409, "nama sudah dipakai"},
		{"email dipakai (beda huruf)", me.Token, accountBody("Lain", "BAYU@contoh.id", testPassword), 409, "email sudah terdaftar"},
		{"nama rusak", me.Token, accountBody("a b", "lain@contoh.id", testPassword), 422, "nama harus"},
		{"email rusak", me.Token, accountBody("Lain", "lain", testPassword), 422, "email"},
		{"kata sandi salah", me.Token, accountBody("Lain", "lain@contoh.id", testPassword+"x"), 403, "kata sandi salah"},
		{"tanpa kata sandi", me.Token, accountBody("Lain", "lain@contoh.id", ""), 403, "kata sandi salah"},
		{"kolom asing", me.Token, map[string]any{"name": "Lain", "email": "lain@contoh.id", "password": testPassword, "id": "x"}, 400, ""},
	}
	for _, c := range cases {
		resp, data := do(t, "POST", ts.URL+accountPath, c.token, c.body)
		if resp.StatusCode != c.want || !strings.Contains(string(data), c.msg) {
			t.Errorf("%s: %d %s, mau %d %q", c.name, resp.StatusCode, data, c.want, c.msg)
		}
	}
	if p := playerOf(t, second(do(t, "GET", ts.URL+"/v1/players/me", me.Token, nil))); p.Name != "Sekar" || p.Email != "sekar@contoh.id" {
		t.Errorf("akun berubah walau ditolak: %+v", p)
	}
}

func TestUpdateAccountRateLimit(t *testing.T) {
	ts := newTestServer(t)
	me := register(t, ts, "Sekar")
	for i := 0; i < 5; i++ {
		if resp, _ := do(t, "POST", ts.URL+accountPath, me.Token, accountBody("Lain", "lain@contoh.id", "salah-salah")); resp.StatusCode != 403 {
			t.Fatalf("percobaan %d: %d", i, resp.StatusCode)
		}
	}
	// Setelah 5 sandi salah, sandi benar pun ditahan; jatahnya sama dengan ganti sandi dan login.
	if resp, _ := do(t, "POST", ts.URL+accountPath, me.Token, accountBody("Lain", "lain@contoh.id", testPassword)); resp.StatusCode != 429 || resp.Header.Get("Retry-After") == "" {
		t.Errorf("ganti nama setelah 5 gagal: %d", resp.StatusCode)
	}
	if resp, _ := do(t, "POST", ts.URL+"/v1/players/me/password", me.Token, map[string]string{"old": testPassword, "new": "sandi-lain-123"}); resp.StatusCode != 429 {
		t.Errorf("ganti sandi harus berbagi jatah: %d", resp.StatusCode)
	}

	// Menebak nama/email akun lain lewat jawaban 409 juga dibatasi.
	b := register(t, ts, "Bayu")
	last := 0
	for i := 0; i < 21; i++ {
		resp, _ := do(t, "POST", ts.URL+accountPath, b.Token, accountBody("Sekar", "bayu@contoh.id", testPassword))
		last = resp.StatusCode
	}
	if last != 429 {
		t.Errorf("percobaan ke-21: %d, mau 429", last)
	}
}

// Ganti nama tidak merusak teman, tawaran dagang, pertarungan, maupun sesi pemain mana pun.
func TestRenameKeepsRelations(t *testing.T) {
	ts := newTestServer(t)
	a, b, c := register(t, ts, "Sekar"), register(t, ts, "Bayu"), register(t, ts, "Citra")
	mustOK := func(resp *http.Response, data []byte) []byte {
		t.Helper()
		if resp.StatusCode >= 300 {
			t.Fatalf("%s %s: %d %s", resp.Request.Method, resp.Request.URL.Path, resp.StatusCode, data)
		}
		return data
	}
	for _, n := range []string{"Citra", "Sekar"} {
		mustOK(do(t, "POST", ts.URL+"/v1/friends", b.Token, map[string]string{"name": n}))
	}
	mustOK(do(t, "POST", ts.URL+"/v1/friends", a.Token, map[string]string{"name": "Bayu"}))
	mustOK(do(t, "POST", ts.URL+"/v1/trades", a.Token, map[string]any{"to": "Bayu", "item": "ramuan", "qty": 1, "price": 0}))
	mustOK(do(t, "POST", ts.URL+"/v1/battle/start", c.Token, nil))
	bBefore := playerOf(t, second(do(t, "GET", ts.URL+"/v1/players/me", b.Token, nil)))

	mustOK(do(t, "POST", ts.URL+accountPath, a.Token, accountBody("Sekar_Baru", "sekar@contoh.id", testPassword)))
	mustOK(do(t, "POST", ts.URL+accountPath, c.Token, accountBody("Citra2", "citra@contoh.id", testPassword)))

	bAfter := playerOf(t, second(do(t, "GET", ts.URL+"/v1/players/me", b.Token, nil)))
	if got := strings.Join(bAfter.State.Friends, ","); got != "Citra2,Sekar_Baru" {
		t.Errorf("daftar teman Bayu: %q", got)
	}
	if bAfter.Version != bBefore.Version || !bAfter.UpdatedAt.Equal(bBefore.UpdatedAt) {
		t.Errorf("versi/waktu Bayu berubah: %+v -> %+v", bBefore, bAfter)
	}
	bAfter.State.Friends = bBefore.State.Friends
	if !reflect.DeepEqual(bAfter.State, bBefore.State) {
		t.Errorf("isi state Bayu selain teman berubah")
	}
	mustOK(do(t, "GET", ts.URL+"/v1/battle", c.Token, nil)) // pertarungan Citra masih ada

	var tr struct {
		Trades []struct {
			ID   int64  `json:"id"`
			From string `json:"from"`
		} `json:"trades"`
	}
	data := mustOK(do(t, "GET", ts.URL+"/v1/trades", b.Token, nil))
	if json.Unmarshal(data, &tr) != nil || len(tr.Trades) != 1 || !strings.Contains(string(data), "Sekar_Baru") || strings.Contains(string(data), "@") {
		t.Fatalf("tawaran setelah ganti nama: %s", data)
	}
	mustOK(do(t, "POST", ts.URL+"/v1/trades/accept", b.Token, map[string]any{"id": tr.Trades[0].ID}))

	// Akun baru yang memakai nama lama tidak otomatis menjadi teman siapa pun.
	register(t, ts, "Dewi")
	d := register(t, ts, "Eka")
	mustOK(do(t, "POST", ts.URL+accountPath, d.Token, accountBody("Citra", "eka@contoh.id", testPassword)))
	bAfter = playerOf(t, second(do(t, "GET", ts.URL+"/v1/players/me", b.Token, nil)))
	if got := strings.Join(bAfter.State.Friends, ","); got != "Citra2,Sekar_Baru" {
		t.Errorf("daftar teman Bayu setelah nama lama dipakai orang lain: %q", got)
	}
	mustOK(do(t, "POST", ts.URL+"/v1/friends/remove", b.Token, map[string]string{"name": "sekar_baru"}))
}

func TestAvatar(t *testing.T) {
	ts := newTestServer(t)
	a, b := register(t, ts, "Sekar"), register(t, ts, "Bayu")
	path := ts.URL + "/v1/players/me/avatar"
	resp, data := do(t, "POST", path, a.Token, map[string]string{"avatar": "naga"})
	if resp.StatusCode != http.StatusOK || playerOf(t, data).State.Avatar != "naga" {
		t.Fatalf("pilih avatar: %d %s", resp.StatusCode, data)
	}
	if resp, data := do(t, "POST", path, a.Token, map[string]string{"avatar": "tidak_ada"}); resp.StatusCode != 422 {
		t.Errorf("avatar tidak dikenal: %d %s", resp.StatusCode, data)
	}
	if resp, _ := do(t, "POST", path, "", map[string]string{"avatar": "naga"}); resp.StatusCode != 401 {
		t.Errorf("tanpa token: %d", resp.StatusCode)
	}
	// Tersimpan per akun, ikut saat ganti nama, dan tidak bisa diubah lewat simpan dari klien.
	do(t, "POST", ts.URL+accountPath, a.Token, accountBody("Sekar_Baru", "sekar@contoh.id", testPassword))
	me := playerOf(t, second(do(t, "GET", ts.URL+"/v1/players/me", a.Token, nil)))
	st := me.State
	st.Avatar = "palsu"
	do(t, "PUT", ts.URL+"/v1/players/me/save", a.Token, saveRequest{Version: me.Version, State: st})
	me = playerOf(t, second(do(t, "GET", ts.URL+"/v1/players/me", a.Token, nil)))
	other := playerOf(t, second(do(t, "GET", ts.URL+"/v1/players/me", b.Token, nil)))
	if me.State.Avatar != "naga" || other.State.Avatar != "" {
		t.Errorf("avatar Sekar %q, Bayu %q", me.State.Avatar, other.State.Avatar)
	}
}

func TestVersionHasServerID(t *testing.T) {
	read := func(ts string) string {
		_, data := do(t, "GET", ts+"/v1/version", "", nil)
		var v struct {
			ID string `json:"server_id"`
		}
		_ = json.Unmarshal(data, &v)
		return v.ID
	}
	a, b := newTestServer(t), newTestServer(t)
	if id := read(a.URL); len(id) != 32 || id != read(a.URL) || id == read(b.URL) {
		t.Errorf("server_id: %q, ulang %q, server lain %q", id, read(a.URL), read(b.URL))
	}
}

func second(_ *http.Response, data []byte) []byte { return data }
