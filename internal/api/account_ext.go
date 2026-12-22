package api

import (
	"errors"
	"net/http"
	"strings"
	"time"

	"github.com/MiftahulKhoiri/Game_server/internal/auth"
	"github.com/MiftahulKhoiri/Game_server/internal/game"
	"github.com/MiftahulKhoiri/Game_server/internal/store"
)

// Manajemen akun & sesi (roadmap no. 221-223).

func tokenFrom(r *http.Request) string {
	h, _ := r.Context().Value(tokenKey{}).(string)
	return h
}

// listSessions: perangkat yang sedang masuk ke akun ini.
func (s *Server) listSessions(w http.ResponseWriter, r *http.Request) {
	list, err := s.store.Sessions(r.Context(), playerFrom(r).ID, tokenFrom(r))
	if err != nil {
		s.fail(w, r, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]any{"sessions": list, "idle_days": int(storeIdleDays())})
}

// logoutOthers: keluarkan akun dari semua perangkat lain (token permintaan ini tetap berlaku).
func (s *Server) logoutOthers(w http.ResponseWriter, r *http.Request) {
	n, err := s.store.RevokeOthers(r.Context(), playerFrom(r).ID, tokenFrom(r))
	if err != nil {
		s.fail(w, r, err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]int{"revoked": n})
}

type passwordRequest struct {
	Old string `json:"old"`
	New string `json:"new"`
}

// changePassword: ganti kata sandi (wajib kata sandi lama). Sesi di perangkat lain dicabut.
func (s *Server) changePassword(w http.ResponseWriter, r *http.Request) {
	var req passwordRequest
	if !decode(w, r, &req) {
		return
	}
	p := playerFrom(r)
	if s.tooMany(w, s.loginByName, "id:"+p.ID) {
		return
	}
	hash, err := s.store.PasswordHash(r.Context(), p.ID)
	if err != nil {
		s.fail(w, r, err)
		return
	}
	if hash == "" || len(req.Old) > auth.MaxPassword || !auth.Verify(req.Old, hash) {
		s.loginByName.Fail("id:" + p.ID)
		writeError(w, http.StatusUnauthorized, "kata sandi lama salah")
		return
	}
	if err := auth.ValidatePassword(req.New); err != nil {
		writeError(w, http.StatusUnprocessableEntity, err.Error())
		return
	}
	if req.New == req.Old {
		writeError(w, http.StatusUnprocessableEntity, "kata sandi baru harus berbeda")
		return
	}
	nh, err := auth.Hash(req.New)
	if err != nil {
		s.fail(w, r, err)
		return
	}
	if err := s.store.SetPassword(r.Context(), p.ID, nh, tokenFrom(r)); err != nil {
		s.fail(w, r, err)
		return
	}
	s.loginByName.Reset("id:" + p.ID)
	w.WriteHeader(http.StatusNoContent)
}

type accountRequest struct {
	Name     string `json:"name"`
	Email    string `json:"email"`
	Password string `json:"password"` // kata sandi saat ini
}

// updateAccount: ganti nama dan/atau email akun sendiri (v0.88.0). Aturan isian sama dengan pendaftaran; wajib
// kata sandi saat ini. Kata sandi salah = 403 (bukan 401) supaya klien bisa membedakannya dari sesi berakhir.
func (s *Server) updateAccount(w http.ResponseWriter, r *http.Request) {
	var req accountRequest
	if !decode(w, r, &req) {
		return
	}
	p := playerFrom(r)
	acct := "id:" + p.ID
	if s.tooMany(w, s.loginByName, acct) || s.tooMany(w, s.accountEdits, p.ID) {
		return
	}
	hash, err := s.store.PasswordHash(r.Context(), p.ID)
	if err != nil {
		s.fail(w, r, err)
		return
	}
	if hash == "" || len(req.Password) > auth.MaxPassword || !auth.Verify(req.Password, hash) {
		s.loginByName.Fail(acct)
		writeError(w, http.StatusForbidden, "kata sandi salah")
		return
	}
	s.loginByName.Reset(acct)
	name, email, ok := accountFields(w, req.Name, req.Email, req.Password)
	if !ok {
		return
	}
	// Setiap percobaan yang sampai ke database dihitung: jawaban 409 tidak bisa dipakai menebak-nebak
	// nama/email akun lain tanpa batas.
	s.accountEdits.Fail(p.ID)
	out, err := s.store.UpdateAccount(r.Context(), p.ID, name, email)
	switch {
	case errors.Is(err, store.ErrNameTaken):
		writeError(w, http.StatusConflict, "nama sudah dipakai")
	case errors.Is(err, store.ErrEmailTaken):
		writeError(w, http.StatusConflict, "email sudah terdaftar")
	case errors.Is(err, store.ErrNotFound):
		writeError(w, http.StatusNotFound, "pemain tidak ditemukan")
	case err != nil:
		s.fail(w, r, err)
	default:
		writeJSON(w, http.StatusOK, out)
	}
}

type avatarRequest struct {
	Avatar string `json:"avatar"`
}

// setAvatar: ganti avatar profil (ID dari game.Avatars, "" = bawaan). Tidak perlu kata sandi.
func (s *Server) setAvatar(w http.ResponseWriter, r *http.Request) {
	var req avatarRequest
	if !decode(w, r, &req) {
		return
	}
	s.applyToState(w, r, func(st *game.State) error { return st.SetAvatar(req.Avatar) })
}

// accountFields merapikan dan memeriksa nama + email (dipakai pendaftaran dan ganti nama/email). false berarti
// jawaban 422 sudah dikirim.
func accountFields(w http.ResponseWriter, rawName, rawEmail, password string) (name, email string, ok bool) {
	name = strings.TrimSpace(rawName)
	if !nameRe.MatchString(name) {
		writeError(w, http.StatusUnprocessableEntity, "nama harus 3-20 karakter: huruf, angka, atau _")
		return "", "", false
	}
	email, err := auth.NormalizeEmail(rawEmail)
	if err != nil {
		writeError(w, http.StatusUnprocessableEntity, err.Error())
		return "", "", false
	}
	if strings.EqualFold(password, name) || strings.EqualFold(password, email) {
		writeError(w, http.StatusUnprocessableEntity, "kata sandi tidak boleh sama dengan nama atau email")
		return "", "", false
	}
	return name, email, true
}

func storeIdleDays() float64 { return storeSessionIdle().Hours() / 24 }

func storeSessionIdle() time.Duration { return store.SessionIdle }
