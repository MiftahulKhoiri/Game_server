package game

import (
	"errors"
	"slices"
)

// Avatars: ID gambar profil yang boleh dipilih (v0.88.0). Gambarnya ada di aplikasi
// (client/assets/avatars/<id>.png); server hanya menyimpan ID-nya, tidak ada unggahan gambar.
// Daftar yang sama ada di client/launcher/scripts/pengaturan/avatar.gd (dijaga TestAvatarsMatchClient).
var Avatars = []string{
	"ksatria", "pemanah", "penyihir", "putri", "sopir_cargo", "penjelajah",
	"astronot", "naga", "kucing", "burung_hantu", "robot", "rubah",
}

// ErrUnknownAvatar berarti ID avatar tidak ada di Avatars.
var ErrUnknownAvatar = errors.New("avatar tidak dikenal")

// SetAvatar mengganti avatar profil; "" = kembali ke gambar bawaan.
func (s *State) SetAvatar(id string) error {
	if id != "" && !slices.Contains(Avatars, id) {
		return ErrUnknownAvatar
	}
	s.Avatar = id
	return nil
}
