.PHONY: maps build run test vet fmt check client-test patch game-pack game-keys platform-test sd-test juragan-test smp-test install uninstall restart status clean backup backup-all restore bench cover smoke test-all logs info

BIN := bin/gameserver
GODOT ?= godot
COMMIT := $(shell git rev-parse --short HEAD 2>/dev/null || echo dev)
LDFLAGS := -X github.com/MiftahulKhoiri/Game_server/internal/version.Commit=$(COMMIT)

build:
	CGO_ENABLED=0 go build -ldflags "$(LDFLAGS)" -o $(BIN) ./cmd/gameserver

run: build
	./$(BIN)

test:
	go test ./...

# Bentuk petak peta untuk server (internal/game/tiles_gen.go) dari client/games/adventure/scripts/maps.gd. Jalankan setiap kali
# peta di maps.gd berubah; TestTilesMatchClient gagal bila lupa.
maps:
	go run ./tools/genmaps

vet:
	go vet ./...

# Tolok ukur endpoint & database (roadmap no. 269).
bench:
	go test ./internal/... -run '^$$' -bench . -benchmem

# Cakupan tes per paket + total.
cover:
	go test ./... -coverprofile=coverage.out >/dev/null
	go tool cover -func=coverage.out | tail -n 1

fmt:
	gofmt -w .

# Dijalankan sebelum commit / PR, sama seperti CI.
check:
	@test -z "$$(gofmt -l .)" || (echo "Jalankan 'make fmt'"; gofmt -l .; exit 1)
	go vet ./...
	go test ./...

# Uji klien Godot <-> server. Butuh Godot 4.7:  make client-test GODOT=/path/ke/godot
# Patch isi game tanpa APK baru (lihat docs/PATCH.md). Butuh Godot 4.7:  make patch GODOT=/path/ke/godot
patch:
	GODOT=$(GODOT) bash scripts/build-patch.sh

client-test:
	GODOT=$(GODOT) bash scripts/client-test.sh

# Platform multi-game (docs/PCK_PACKAGE_FORMAT.md): bangun, tandatangani, dan terbitkan paket game unduhan.
#   make game-pack GODOT=/path/ke/godot GAMES="education_sd education_smp"   (bawaan: semua game)
GAMES ?= adventure education_sd education_smp
game-pack:
	GODOT=$(GODOT) bash scripts/build-game-pack.sh $(GAMES)

# Uji platform multi-game ujung-ke-ujung (launcher, unduh, verifikasi, update, offline). Butuh Godot 4.7.
platform-test:
	GODOT=$(GODOT) bash scripts/platform-test.sh

# Uji Game Pembelajaran SD "Petualangan Pulau Ilmu" (bank soal + semua tipe soal, mode, mini-game, progres).
sd-test:
	GODOT=$(GODOT) bash scripts/sd-test.sh

# Uji game Juragan Cargo (fisika, rute, misi, bayaran, muatan, toko, hewan, simpan).
juragan-test:
	GODOT=$(GODOT) bash scripts/juragan-test.sh

# Uji Petualangan Hidup SMP: bank soal, cerita, main otomatis tiga bab, dunia, dan 20 proyek.
smp-test:
	GODOT=$(GODOT) bash scripts/smp-test.sh

# Buat (sekali) pasangan kunci penerbit paket game; kunci privat di ~/.config/game_server/.
game-keys:
	bash scripts/game-keys.sh

# Uji asap server yang sedang berjalan (hanya membaca):  make smoke [URL=http://ip:8090]
smoke:
	bash scripts/smoke-test.sh $(URL)

# Pengujian akhir lengkap (roadmap no. 275): server, klien, lalu uji asap server yang berjalan.
test-all: check client-test smoke

# Pasang / perbarui server sebagai layanan sistem (bangun dari sumber, Go dipasang otomatis bila perlu).
#   sudo make install                      (= sudo ./install.sh)
#   sudo make install PORT=8091 ARGS=--tailscale
install:
	@if [ "$$(id -u)" -ne 0 ]; then echo "Pakai: sudo make install  (lihat dulu: ./install.sh --dry-run)"; exit 1; fi
	$(if $(PORT),PORT=$(PORT)) ./install.sh $(ARGS)

# Bangun ulang lalu mulai ulang layanan (setelah mengubah kode server).
restart: build
	sudo systemctl restart gameserver

status:
	systemctl --no-pager status gameserver

# Ringkasan keadaan server: alamat, pemain aktif, game, cadangan, mesin.
info:
	@bash scripts/info.sh

# Log server (layanan sistem).
logs:
	journalctl -u gameserver -n 100 -f

backup:
	bash scripts/backup-db.sh

# Cadangan lengkap kode (git bundle) + database + patch ke ~/cadangan_game (atau BACKUP_DEST=...).
backup-all:
	bash scripts/backup-all.sh

restore:
	bash scripts/restore-db.sh $(FILE)

# Copot layanan sistem + bin/ (data tetap). Hapus data juga: sudo make uninstall ARGS=--hapus-data
# Lihat dulu tanpa mengubah: make uninstall ARGS=--coba
uninstall:
	bash scripts/uninstall.sh $(ARGS)

clean:
	rm -rf bin
