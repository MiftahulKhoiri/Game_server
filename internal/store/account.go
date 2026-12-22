package store

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
	"strings"

	"github.com/MiftahulKhoiri/Game_server/internal/game"
)

// UpdateAccount mengganti nama dan email akun (server 0.88.0) dalam SATU transaksi. email sudah dinormalkan
// (huruf kecil). Nama/email milik akun lain (tanpa beda huruf besar/kecil) -> ErrNameTaken / ErrEmailTaken dan
// tidak ada yang berubah; mengganti ejaan huruf nama sendiri boleh.
//
// Semua data pemain berkunci id (sesi, pertarungan, tawaran dagang, progres game), jadi tidak tersentuh. Satu-
// satunya salinan nama ada di daftar teman pemain lain (state.friends); salinan itu ikut diganti di transaksi
// yang sama, supaya tidak menunjuk nama yang nanti bisa dipakai orang lain. Versi data dan updated_at tidak
// dinaikkan: klien yang sedang bermain tidak mendapat 409 dan daftar "pemain aktif" tidak berubah.
func (s *Store) UpdateAccount(ctx context.Context, id, name, email string) (game.Player, error) {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return game.Player{}, fmt.Errorf("mulai transaksi: %w", err)
	}
	defer tx.Rollback()
	var old string
	err = tx.QueryRowContext(ctx, `SELECT name FROM players WHERE id = ?`, id).Scan(&old)
	if errors.Is(err, sql.ErrNoRows) {
		return game.Player{}, ErrNotFound
	}
	if err != nil {
		return game.Player{}, fmt.Errorf("baca akun: %w", err)
	}
	if _, err := tx.ExecContext(ctx, `UPDATE players SET name = ?, email = ? WHERE id = ?`, name, email, id); err != nil {
		switch {
		case strings.Contains(err.Error(), "players.email"):
			return game.Player{}, ErrEmailTaken
		case strings.Contains(err.Error(), "players.name"):
			return game.Player{}, ErrNameTaken
		}
		return game.Player{}, fmt.Errorf("simpan akun: %w", err)
	}
	if old != name {
		if err := renameInFriends(ctx, tx, old, name); err != nil {
			return game.Player{}, err
		}
	}
	p, err := scanPlayer(tx.QueryRowContext(ctx, selectPlayer+` WHERE id = ?`, id))
	if err != nil {
		return game.Player{}, err
	}
	if err := tx.Commit(); err != nil {
		return game.Player{}, fmt.Errorf("simpan transaksi: %w", err)
	}
	return p, nil
}

// renameInFriends mengganti nama lama dengan nama baru di daftar teman semua pemain. Hanya kolom friends yang
// ditulis ulang; isi state lain disalin apa adanya.
func renameInFriends(ctx context.Context, tx *sql.Tx, old, name string) error {
	rows, err := tx.QueryContext(ctx, `SELECT id, state FROM players WHERE instr(lower(state), ?) > 0`,
		`"`+strings.ToLower(old)+`"`)
	if err != nil {
		return fmt.Errorf("cari daftar teman: %w", err)
	}
	changed := map[string]string{}
	for rows.Next() {
		var pid, js string
		if err := rows.Scan(&pid, &js); err != nil {
			rows.Close()
			return fmt.Errorf("baca daftar teman: %w", err)
		}
		if out, ok := replaceFriend(js, old, name); ok {
			changed[pid] = out
		}
	}
	if err := errors.Join(rows.Err(), rows.Close()); err != nil {
		return fmt.Errorf("baca daftar teman: %w", err)
	}
	for pid, js := range changed {
		if _, err := tx.ExecContext(ctx, `UPDATE players SET state = ? WHERE id = ?`, js, pid); err != nil {
			return fmt.Errorf("simpan daftar teman: %w", err)
		}
	}
	return nil
}

// replaceFriend mengembalikan state dengan nama teman diganti; false bila tidak ada yang berubah (termasuk
// state pemain lain yang tidak terbaca: itu bukan alasan menggagalkan ganti nama).
func replaceFriend(js, old, name string) (string, bool) {
	var st map[string]json.RawMessage
	var friends []string
	if json.Unmarshal([]byte(js), &st) != nil || json.Unmarshal(st["friends"], &friends) != nil {
		return "", false
	}
	found := false
	for i, f := range friends {
		if strings.EqualFold(f, old) {
			friends[i], found = name, true
		}
	}
	if !found {
		return "", false
	}
	fj, err := json.Marshal(friends)
	if err != nil {
		return "", false
	}
	st["friends"] = fj
	out, err := json.Marshal(st)
	return string(out), err == nil
}
