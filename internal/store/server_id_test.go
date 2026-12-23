package store

import (
	"context"
	"path/filepath"
	"regexp"
	"testing"
	"time"
)

func TestServerIDPermanent(t *testing.T) {
	ctx, dir := context.Background(), t.TempDir()
	open := func(p string) *Store {
		st, err := Open(p)
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(func() { st.Close() })
		return st
	}
	id := func(st *Store) string {
		v, err := st.ServerID(ctx)
		if err != nil {
			t.Fatal(err)
		}
		return v
	}
	a := open(filepath.Join(dir, "a.db"))
	first := id(a)
	if !regexp.MustCompile(`^[0-9a-f]{32}$`).MatchString(first) || id(a) != first {
		t.Fatalf("pengenal: %q lalu %q", first, id(a))
	}
	var ver int
	if err := a.db.QueryRow(`PRAGMA user_version`).Scan(&ver); err != nil || ver != schemaVersion {
		t.Errorf("versi skema berubah: %d %v", ver, err)
	}
	backup, err := a.Backup(ctx, filepath.Join(dir, "b"), 1, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	a.Close()
	if got := id(open(filepath.Join(dir, "a.db"))); got != first {
		t.Errorf("setelah dibuka ulang: %q", got)
	}
	if got := id(open(backup)); got != first {
		t.Errorf("setelah dipulihkan dari cadangan: %q", got)
	}
	if got := id(open(filepath.Join(dir, "lain.db"))); got == first {
		t.Error("server lain harus punya pengenal lain")
	}
}
