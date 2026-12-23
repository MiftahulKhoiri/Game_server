package store

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"fmt"
)

// ServerID: pengenal acak permanen server ini (v0.89.0), dibuat sekali dan disimpan di database sehingga ikut
// cadangan/pemulihan bersama akunnya. Klien memakainya untuk tahu bahwa dua alamat (LAN dan internet) menunjuk
// server yang SAMA. Bukan rahasia dan bukan bukti identitas: siapa pun bisa membaca dan menirunya.
//
// Tabel server_meta sengaja dibuat tanpa menaikkan user_version: server versi lama mengabaikannya, jadi mundur
// versi tetap aman.
func (s *Store) ServerID(ctx context.Context) (string, error) {
	if _, err := s.db.ExecContext(ctx, `CREATE TABLE IF NOT EXISTS server_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL)`); err != nil {
		return "", fmt.Errorf("siapkan server_meta: %w", err)
	}
	b := make([]byte, 16)
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	if _, err := s.db.ExecContext(ctx, `INSERT OR IGNORE INTO server_meta (key, value) VALUES ('server_id', ?)`, hex.EncodeToString(b)); err != nil {
		return "", fmt.Errorf("simpan pengenal server: %w", err)
	}
	var id string
	if err := s.db.QueryRowContext(ctx, `SELECT value FROM server_meta WHERE key = 'server_id'`).Scan(&id); err != nil {
		return "", fmt.Errorf("baca pengenal server: %w", err)
	}
	return id, nil
}
