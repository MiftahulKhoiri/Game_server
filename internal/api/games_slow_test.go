package api

import (
	"bytes"
	"io"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"
)

// Unduhan paket yang lebih lama dari WriteTimeout server tidak boleh terputus (HP dengan internet lambat).
func TestGameDownloadOutlivesWriteTimeout(t *testing.T) {
	pck := bytes.Repeat([]byte("GDPC-juragan-cargo"), 2<<20) // ±38 MB: jauh di atas penyangga soket
	base, _ := newCatalogServer(t, pck)
	srv := httptest.NewUnstartedServer(base.Config.Handler)
	srv.Config.WriteTimeout = 300 * time.Millisecond
	srv.Start()
	defer srv.Close()

	res, err := http.Get(srv.URL + "/v1/games/education_sd/download")
	if err != nil {
		t.Fatal(err)
	}
	defer res.Body.Close()
	time.Sleep(900 * time.Millisecond) // klien lambat membaca
	got, err := io.ReadAll(res.Body)
	if err != nil {
		t.Fatalf("unduhan terputus setelah %d dari %d byte: %v", len(got), len(pck), err)
	}
	if !bytes.Equal(got, pck) {
		t.Fatalf("isi unduhan berbeda: %d dari %d byte", len(got), len(pck))
	}
}
