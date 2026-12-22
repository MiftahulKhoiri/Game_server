# Game_server

Platform multi-game Android: **satu APK launcher (Godot 4.7)** + **server Go + SQLite** yang bisa dipasang di
PC/STB/Raspberry Pi Linux apa pun. Game dikirim sebagai **paket PCK bertanda tangan** yang diunduh launcher dari
server, diverifikasi, lalu bisa dimainkan tanpa internet.

[![CI](https://github.com/MiftahulKhoiri/Game_server/actions/workflows/ci.yml/badge.svg)](https://github.com/MiftahulKhoiri/Game_server/actions/workflows/ci.yml)
[![Klien Android](https://github.com/MiftahulKhoiri/Game_server/actions/workflows/client.yml/badge.svg)](https://github.com/MiftahulKhoiri/Game_server/actions/workflows/client.yml)

Daftar isi: [Ringkasan](#1-ringkasan--arsitektur) · [Persyaratan](#2-persyaratan) ·
[Instalasi](#3-instalasi-cepat) · [Konfigurasi](#4-konfigurasi) · [Mengelola layanan](#5-mengelola-layanan) ·
[Akses dari HP](#6-akses-dari-hp) · [Mesin editor & paket game](#7-mesin-editor-vs-server-paket-game) ·
[Pengembangan](#8-pengembangan) · [Pemecahan masalah](#9-pemecahan-masalah) · [Lisensi](#10-lisensi--kontribusi)

## 1. Ringkasan & arsitektur

```
 HP Android (APK launcher)  ──HTTP(S) LAN/Funnel─▶  server Go (bin/gameserver, :8090)
   launcher, akun, unduh &                            ├─ akun, sesi, simpan permainan (SQLite data/game.db)
   verifikasi paket, pembaruan                        ├─ logika game The Last Dragon (server = sumber kebenaran)
                                                      ├─ katalog game: catalog/ (paket .pck + manifest bertanda tangan)
                                                      └─ patch klien: patches/
 Mesin editor (Godot 4.7 + kunci penerbit) ──make game-pack──▶ catalog/ ──dikirim──▶ server
```

| Bagian | Isi |
|--------|-----|
| **Server** (`cmd/gameserver`, `internal/`) | Go 1.24, SQLite tanpa cgo (`modernc.org/sqlite`). Akun (nama/email + kata sandi, sesi berbatas waktu), simpan posisi, pertarungan langsung, pahlawan & gaya senjata, pendamping, toko, tempa, bank, peti, dagang antarpemain, misi, pencapaian, jam dunia, serbuan desa, katalog game, progres game, cadangan otomatis. Kontrak API: [docs/API.md](docs/API.md), [docs/API_DOCUMENTATION.md](docs/API_DOCUMENTATION.md) |
| **Launcher APK** (`client/`) | Godot 4.7: launcher (`client/launcher`), mesin platform (`client/core`: unduh, verifikasi tanda tangan & SHA-256, pemuat paket, rollback), skrip bersama (`client/shared`). APK dibangun GitHub Actions: [Releases](https://github.com/MiftahulKhoiri/Game_server/releases/latest) |
| **Paket game** (`client/games/<id>`) | `adventure` — **The Last Dragon** (RPG 3D fantasi; progres di server) · `education_sd` — **Petualangan Ilmu SD** · `education_smp` — **Game Pembelajaran SMP**. Diperbarui lewat tombol UPDATE di launcher, tanpa APK baru |

Detail: [arsitektur](docs/ARCHITECTURE.md) · [format paket PCK](docs/PCK_PACKAGE_FORMAT.md) ·
[sistem unduh](docs/DOWNLOAD_SYSTEM.md) · [keamanan paket](docs/SECURITY.md) · [desain game](docs/GAME_DESIGN.md).

## 2. Persyaratan

**Server:** Linux dengan systemd (Debian/Ubuntu/Armbian/Raspberry Pi OS, Fedora, Arch, openSUSE; Alpine tanpa
systemd hanya dibangun), amd64/arm64/armv6-7/386/riscv64, akses `sudo`, internet saat memasang.
Semua prasyarat (git, make, curl, python3, tar, Go sesuai `go.mod`) **dipasang otomatis** oleh pemasang.
Opsional: [Tailscale](https://tailscale.com/download) untuk akses dari luar rumah (IP 100.x, atau Funnel publik tanpa aplikasi Tailscale di HP).

**Mesin editor** (membangun paket game / APK): Godot 4.7.2 + export templates, Python 3, OpenSSL, kunci
penerbit (lihat [bagian 7](#7-mesin-editor-vs-server-paket-game)); Android SDK + JDK untuk APK.

## 3. Instalasi cepat

```bash
git clone https://github.com/MiftahulKhoiri/Game_server
cd Game_server
sudo ./install.sh --funnel           # HTTPS publik lewat Tailscale Funnel (HP tanpa aplikasi Tailscale)
# atau: sudo ./install.sh --tailscale (HTTPS khusus tailnet) · sudo ./install.sh (hanya LAN)
```

Clone sebagai pengguna biasa (bukan root): layanan berjalan sebagai pemilik folder repo. Satu perintah, tanpa
pertanyaan, aman diulang. Pemasang: memasang prasyarat yang kurang → memakai Go sistem bila cukup baru, kalau
tidak paket distro, kalau tidak Go resmi go.dev ke `/usr/local/go` → membangun `bin/gameserver` → membuat
`/etc/game_server/gameserver.env` → memasang & menyalakan layanan `gameserver` + jadwal cadangan mingguan →
memeriksa `/healthz` → (opsional) `tailscale serve`/`tailscale funnel` → ringkasan (alamat, status, cara mencopot).
**Build pertama di mesin ARM lemah (STB/Pi) bisa ±10 menit.**

| Opsi | Variabel | Guna |
|------|----------|------|
| `--port N` | `PORT=N` | port server (bawaan 8090) |
| `--tailscale` | `TAILSCALE=1` | HTTPS khusus tailnet `https://<host>:8443` (`tailscale serve`, bukan funnel) |
| `--funnel` | `FUNNEL=1` | sama seperti `--tailscale` tetapi **publik** (`tailscale funnel`): HP mana pun, tanpa aplikasi Tailscale |
| `--tailscale-port N` | `TS_PORT=N` | port HTTPS (bawaan 8443; untuk `--funnel` hanya 443, 8443, atau 10000) |
| `--no-backup-timer` | | tanpa jadwal cadangan mingguan |
| `--dry-run` | | tampilkan langkah tanpa mengubah apa pun (boleh tanpa sudo) |

Contoh: `sudo PORT=8091 ./install.sh --tailscale` · `sudo make install ARGS=--tailscale` · `./install.sh --dry-run`.
Detail lengkap: [docs/INSTALL.md](docs/INSTALL.md).

Periksa: `curl -s localhost:8090/healthz` dan `curl -s localhost:8090/v1/version`.

## 4. Konfigurasi

Berkas: **`/etc/game_server/gameserver.env`** (dibuat dari [`deploy/gameserver.env.example`](deploy/gameserver.env.example),
tidak pernah ditimpa pemasang). Setelah mengubah: `sudo systemctl restart gameserver`. Path relatif dihitung dari
folder repo. Sumber: [`internal/config/config.go`](internal/config/config.go).

| Variabel | Bawaan | Arti |
|----------|--------|------|
| `GAME_ADDR` | `:8090` | alamat dengar HTTP (`127.0.0.1:8090` = hanya mesin ini / lewat Tailscale serve) |
| `GAME_DB` | `data/game.db` | database SQLite pemain (harus di dalam `data/`: hanya folder itu yang boleh ditulis layanan) |
| `GAME_CATALOG_DIR` | `catalog` | folder katalog game (`catalog.json`, `catalog.sig`, `<id>/manifest.json` + `.pck`) |
| `GAME_PATCH_DIR` | `patches` | folder patch klien (`latest.json` + `.pck`) |
| `GAME_BACKUP_DIR` | `data/backup` | cadangan otomatis database oleh server; `off` = mati |
| `GAME_BACKUP_HOURS` | `24` | jarak antar cadangan otomatis (jam) |
| `GAME_BACKUP_KEEP` | `7` | jumlah cadangan otomatis yang disimpan |
| `GAME_MIN_CLIENT` | dari `internal/version` | klien di bawah versi ini wajib update |
| `GAME_LATEST_CLIENT` | dari `internal/version` | versi klien terbaru (pemberitahuan update) |
| `GAME_UPDATE_URL` | halaman Releases | alamat unduh APK yang ditampilkan ke pemain |
| `GAME_TRUSTED_PROXIES` | `127.0.0.0/8,::1` | proxy tepercaya untuk IP asli (IP/CIDR dipisah koma; `none` = tidak ada) |
| `GAME_DB_CHECK` | `strict` | `strict` = menolak menyala bila database rusak; `warn` = tetap menyala (darurat) |
| `BACKUP_DEST` | `~/cadangan_game` | tujuan cadangan lengkap mingguan (`gameserver-backup.timer`) |
| `BACKUP_KEEP` | `8` | jumlah arsip cadangan lengkap yang disimpan |

## 5. Mengelola layanan

| Perintah | Guna |
|----------|------|
| `./scripts/info.sh` / `make info` | ringkasan: folder, alamat server, pemain aktif, game, cadangan, RAM/suhu |
| `systemctl status gameserver` / `make status` | status layanan |
| `journalctl -u gameserver -f` / `make logs` | log |
| `sudo systemctl restart gameserver` | mulai ulang (mis. setelah mengubah berkas env) |
| `git pull && sudo ./install.sh` | **perbarui**: bangun ulang + mulai ulang; database & pengaturan tetap |
| `make restart` | bangun ulang dari kode lokal lalu mulai ulang |
| `make smoke` | uji asap server yang berjalan (hanya membaca, tidak membuat akun) |
| `make backup` · `make backup-all` · `make restore FILE=...` | cadangan database · cadangan lengkap · pulihkan ([docs/BACKUP.md](docs/BACKUP.md)) |
| `systemctl list-timers gameserver-backup` | jadwal cadangan lengkap (Minggu 03:00) |
| `sudo ./scripts/uninstall.sh` | **copot**: layanan, entri tailscale serve/funnel buatan pemasang, `bin/`. Database & pengaturan tetap |
| `sudo ./scripts/uninstall.sh --hapus-data` | ikut menghapus `data/` (setelah cadangan lengkap); `--hapus-config` menghapus `/etc/game_server`; `--coba` melihat dulu |

## 6. Akses dari HP

Aplikasi (APK 0.87.0 ke atas) **tidak membawa alamat server bawaan**. Saat pertama dibuka (atau bila alamat
tersimpan adalah server Pi lama yang sudah mati) launcher menampilkan layar **Sambungkan ke server**: isi
alamat, tekan **Tes server** (memanggil `/healthz`, menampilkan versi server atau galat yang jelas), lalu
**Simpan**. Alamat bisa diganti kapan saja di **Pengaturan > Alamat server**. Alamat server tampil di mesin server
dengan `make info`.

Ada 3 cara (semuanya tampil di `make info`):

| Cara | Alamat di HP | Syarat |
|------|--------------|--------|
| 1. Wifi yang sama (LAN) | `http://<IP LAN server>:8090` (cukup ketik `192.168.x.x`, port 8090 ditambahkan otomatis) | HP & server satu jaringan. IP LAN bisa berubah bila router memberi IP baru |
| 2. IP Tailscale | `http://100.x.y.z:8090` | HP memasang & menyalakan aplikasi Tailscale (akun tailnet yang sama). IP 100.x tetap |
| 3. Funnel (publik) | `https://<host>.<tailnet>.ts.net:8443` | pasang server dengan `--funnel`. **HP tidak perlu aplikasi Tailscale**, cukup internet; alamat tetap |

Funnel (`sudo ./install.sh --funnel`) memakai `tailscale funnel`: alamat HTTPS bisa dibuka **siapa pun di
internet** yang tahu alamatnya (akun game tetap butuh kata sandi). Funnel hanya boleh port 443, 8443, atau 10000;
butuh HTTPS aktif di tailnet (admin console > DNS > HTTPS Certificates) dan atribut `funnel` di kebijakan
tailnet (Access controls). Entri serve/funnel lain tidak diubah; bila port itu sudah dipakai entri lain,
pemasang berhenti (pilih `--tailscale-port 10000`). Menjalankan ulang `--funnel` saat entrinya sudah benar
tidak mengubah apa pun.

Tanpa Funnel (`--tailscale`, `tailscale serve`): alamat `https://<host>.<tailnet>.ts.net:8443` **khusus tailnet**
— hanya HP yang menyalakan aplikasi Tailscale, dengan **MagicDNS aktif**, dan di Android **Private DNS
dimatikan** (Pengaturan > Jaringan > DNS Pribadi = Mati), karena nama `.ts.net` tailnet hanya dikenal DNS
Tailscale. Bila nama tidak bisa dibuka, pakai cara 2 (IP 100.x). `<host>` = nama Tailscale mesin (tampil di
ringkasan pemasang & `make info`, ditandai "publik (Funnel)" atau "khusus tailnet").

Akun tersimpan di database server: server baru = **daftar akun baru**. APK lama (≤ 0.85.0) masih menunjuk
server Pi lama: isi alamat server baru sekali di **Pengaturan > Alamat server > Simpan**, lalu perbarui aplikasi
di **Pengaturan > Pembaruan aplikasi** (lihat [docs/VERSIONING.md](docs/VERSIONING.md)).

## 7. Mesin editor vs server (paket game)

Server hanya **menyajikan** folder `catalog/`. Paket dibangun & ditandatangani di **mesin editor** yang
memiliki Godot 4.7 dan **kunci privat penerbit** `~/.config/game_server/publisher_private.pem`; pasangan kunci
publiknya (`client/config/publisher_public.pem`) tertanam di APK.

> **Jangan membuat kunci baru** (`make game-keys` / `FORCE=1`) bila kunci sudah ada: APK yang sudah terpasang
> akan menolak semua paket yang ditandatangani kunci baru. Cadangkan kunci privat di tempat aman, jangan di-commit.

```bash
# di mesin editor
make game-pack GODOT=/path/ke/godot                 # semua game; atau GAMES="education_sd"
tar -C catalog -czf /tmp/katalog.tgz . && sha256sum /tmp/katalog.tgz
# kirim ke server (scp, atau http.server sementara lewat Tailscale), lalu di server sebagai pemilik repo:
cd ~/Game_server && mkdir catalog.baru && tar -C catalog.baru -xzf /tmp/katalog.tgz
rm -rf catalog.lama; [ -d catalog ] && mv catalog catalog.lama; mv catalog.baru catalog
curl -s localhost:8090/v1/games                     # langsung terbaca, tanpa restart
```

Langkah lengkap & cara kirim tanpa SSH: [docs/INSTALL.md](docs/INSTALL.md#katalog-game-paket-pck-dari-mesin-editor).
Membuat game baru: [docs/GAME_MODULE_GUIDE.md](docs/GAME_MODULE_GUIDE.md). Patch bagian APK (launcher, `core/`)
tanpa APK baru: `make patch` ([docs/PATCH.md](docs/PATCH.md)).

## 8. Pengembangan

```
cmd/gameserver/      program server            internal/api/      HTTP, auth, batas laju, katalog
internal/game/       logika game (server)      internal/store/    SQLite, migrasi, sesi, cadangan
internal/catalog/    pembaca katalog paket     internal/config/   pengaturan dari env
internal/version/    versi server & klien      client/            proyek Godot (launcher, core, shared, games/)
scripts/             build paket/patch, uji, cadangan, uninstall      deploy/   templat layanan + env, Android
tools/               genmaps, gamepack (cek & tanda tangan), generator aset      docs/   dokumentasi
install.sh           pemasang server
```

| Perintah | Guna |
|----------|------|
| `make run` | jalankan server di terminal (:8090, `data/game.db`) tanpa layanan |
| `make check` | gofmt + vet + semua tes server (sama dengan CI) |
| `make test` · `make bench` · `make cover` | tes · tolok ukur · cakupan |
| `make maps` | bentuk ulang petak peta server dari `maps.gd` (wajib bila peta berubah) |
| `make client-test GODOT=...` | uji ujung-ke-ujung klien Godot ↔ server |
| `make platform-test GODOT=...` · `make sd-test GODOT=...` | uji platform multi-game · uji game SD |
| `make game-pack GODOT=...` · `make patch GODOT=...` | paket game · patch klien |

Tes yang bergantung kecepatan mesin: batas p95 `TestServerLatencyUnderLoad` bawaan 500 ms, atur dengan
`GAME_TEST_P95_MS`. **APK**: dibangun CI saat tag `v*` (lihat [docs/ANDROID_BUILD.md](docs/ANDROID_BUILD.md));
lokal: `godot --headless --path client --export-release Android out.apk`. Versi & rilis:
[docs/VERSIONING.md](docs/VERSIONING.md) · [CHANGELOG](docs/CHANGELOG.md) · [pengujian](docs/TESTING.md).

## 9. Pemecahan masalah

| Gejala | Penyebab & solusi |
|--------|-------------------|
| `GAGAL: port 8090 sudah dipakai program lain` | `sudo PORT=8091 ./install.sh` (atau hentikan program itu: `sudo ss -ltnp 'sport = :8090'`) |
| Go terlalu tua / build gagal mengunduh | pemasang memasang Go resmi ke `/usr/local/go` otomatis; pastikan internet ke `go.dev` & `proxy.golang.org` |
| `server tidak menjawab /healthz` | `journalctl -u gameserver -n 50`. Sering: `database rusak` → pulihkan cadangan ([docs/BACKUP.md](docs/BACKUP.md)); `GAME_DB` di luar `data/` → pindahkan ke `data/` |
| Layanan mati setelah boot | `systemctl is-enabled gameserver` harus `enabled`; ulangi `sudo ./install.sh` |
| `/v1/games` kosong / `404` saat unduh | `catalog/` belum dikirim dari mesin editor atau salah folder (`GAME_CATALOG_DIR`); lihat [bagian 7](#7-mesin-editor-vs-server-paket-game) |
| Launcher menolak paket (tanda tangan) | paket ditandatangani kunci yang bukan pasangan kunci publik di APK; bangun ulang dengan kunci penerbit asli |
| HP tidak tersambung | Wifi: `http://<IP LAN>:8090` & HP di jaringan yang sama. IP Tailscale: aplikasi Tailscale di HP menyala, `http://100.x:8090`. Funnel: `https://<host>.<tailnet>.ts.net:8443`, cek `tailscale funnel status` di server. Nama `.ts.net` tanpa Funnel: HP perlu Tailscale + MagicDNS, Private DNS Android dimatikan. Pesan di layar **Tes server** menyebut penyebabnya |
| `port Tailscale 8443 sudah dipakai entri lain` | `sudo ./install.sh --tailscale --tailscale-port 8444` (funnel: `--funnel --tailscale-port 10000`) |
| `Tailscale Funnel hanya boleh port 443, 8443, atau 10000` | pilih salah satu port itu untuk `--tailscale-port` |

## 10. Lisensi & kontribusi

Kode: [GPL-3.0](LICENSE). Aset 3D: model CC0 KayKit, Quaternius & OpenGameArt; "Grasshopper" oleh Poly by Google
(CC-BY 3.0); lisensi di `client/assets/models/LISENSI_*.txt`. Repo publik dan terbuka untuk kolaborasi: baca
[CONTRIBUTING.md](CONTRIBUTING.md).
