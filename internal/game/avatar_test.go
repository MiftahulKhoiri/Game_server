package game

import (
	"os"
	"regexp"
	"slices"
	"testing"
)

func TestSetAvatar(t *testing.T) {
	st := NewState()
	if err := st.SetAvatar("naga"); err != nil || st.Avatar != "naga" {
		t.Fatalf("avatar sah: %v %q", err, st.Avatar)
	}
	for _, bad := range []string{"Naga", "../naga", "tidak_ada", "bawaan"} {
		if err := st.SetAvatar(bad); err != ErrUnknownAvatar || st.Avatar != "naga" {
			t.Errorf("avatar %q harus ditolak: %v %q", bad, err, st.Avatar)
		}
	}
	if err := st.SetAvatar(""); err != nil || st.Avatar != "" {
		t.Errorf("kembali ke bawaan: %v %q", err, st.Avatar)
	}
}

// Daftar avatar server sama dengan klien, dan setiap avatar punya gambarnya.
func TestAvatarsMatchClient(t *testing.T) {
	src, err := os.ReadFile("../../client/launcher/scripts/pengaturan/avatar.gd")
	if err != nil {
		t.Fatal(err)
	}
	var client []string
	for _, m := range regexp.MustCompile(`\["([a-z_]+)", "`).FindAllStringSubmatch(string(src), -1) {
		client = append(client, m[1])
	}
	if !slices.Equal(client, Avatars) {
		t.Errorf("daftar avatar berbeda:\nserver %v\nklien  %v", Avatars, client)
	}
	for _, id := range append(slices.Clone(Avatars), "bawaan") {
		if _, err := os.Stat("../../client/assets/avatars/" + id + ".png"); err != nil {
			t.Errorf("gambar avatar %s: %v", id, err)
		}
	}
}
