# Memasang server di PC Linux

Server game (Go + SQLite) bisa dipasang di PC/STB/Raspberry Pi Linux apa pun: Debian, Ubuntu, Armbian,
Raspberry Pi OS, Fedora, Arch, openSUSE, Alpine (tanpa systemd: hanya dibangun). Arsitektur amd64, arm64,
armv6/v7, 386, riscv64.

## Pasang (satu perintah)

```bash
git clone https://github.com/MiftahulKhoiri/Game_server
cd Game_server
sudo ./install.sh                 # atau: sudo make install
```

Clone sebagai **pengguna biasa** (bukan root): server berjalan sebagai pemilik folder repo.
Pemasang tidak bertanya apa pun, aman diulang, dan menampilkan ringkasan di akhir (alamat, status layanan,
cara mencopot). Yang dilakukan:

1. Memasang prasyarat yang belum ada: `git make curl python3 tar` (apt / dnf / pacman / zypper / apk).
2. Go: memakai Go yang sudah terpasang bila versinya ≥ versi di `go.mod`; kalau tidak, paket distro bila
   cukup baru; kalau tidak, Go resmi dari go.dev (sha256 diperiksa) ke `/usr/local/go`.
3. Membangun `bin/gameserver` (tanpa cgo). **Build pertama di mesin ARM lemah (STB, Pi) bisa ±10 menit.**
4. Membuat `/etc/game_server/gameserver.env` dari [`deploy/gameserver.env.example`](../deploy/gameserver.env.example)
   (berkas yang sudah ada tidak pernah ditimpa).
5. Memasang layanan sistem `gameserver.service` (dari templat `deploy/gameserver.service.in`: pengguna & folder
   diisi otomatis), `Restart=on-failure`, menyala saat boot, lalu memeriksa `/healthz`. Juga jadwal cadangan
   mingguan `gameserver-backup.timer`.
6. Dengan `--tailscale`: HTTPS khusus tailnet lewat `tailscale serve` (lihat di bawah).

### Opsi

| Opsi | Variabel | Guna |
|------|----------|------|
| `--port N` | `PORT=N` | port server (bawaan 8090). Bila port terpakai program lain, pemasang berhenti dan menyarankan port lain |
| `--tailscale` | `TAILSCALE=1` | `https://<mesin>.<tailnet>.ts.net:8443` untuk perangkat di tailnet yang sama |
| `--tailscale-port N` | `TS_PORT=N` | port HTTPS tailnet (bawaan 8443) |
| `--no-backup-timer` | | tanpa jadwal cadangan mingguan |
| `--dry-run` | | hanya menampilkan langkah, tidak mengubah apa pun (boleh tanpa sudo) |

Contoh: `sudo PORT=8091 ./install.sh --tailscale` atau `sudo make install PORT=8091 ARGS=--tailscale`.

### Memperbarui

```bash
cd Game_server && git pull && sudo ./install.sh     # bangun ulang + mulai ulang; database & pengaturan tetap
```

## Sehari-hari

| Perintah | Guna |
|----------|------|
| `systemctl status gameserver` / `make status` | status layanan |
| `journalctl -u gameserver -f` / `make logs` | log |
| `sudo systemctl restart gameserver` | mulai ulang (mis. setelah mengubah `/etc/game_server/gameserver.env`) |
| `make restart` | bangun ulang dari kode lalu mulai ulang |
| `make smoke` | uji asap server yang berjalan (hanya membaca, tidak membuat akun) |
| `make backup` / `make backup-all` / `make restore FILE=...` | cadangan & pemulihan ([BACKUP.md](BACKUP.md)) |

## Mencopot

```bash
sudo ./scripts/uninstall.sh            # atau: sudo make uninstall ARGS=-y
```

Menghentikan & melepas layanan, entri `tailscale serve` buatan pemasang, dan `bin/`.
**Database (`data/`) dan `/etc/game_server` tetap**, jadi `sudo ./install.sh` berikutnya memakai data lama.
Ikut menghapus: `--hapus-data` (cadangan lengkap dulu, lalu hapus `data/`), `--hapus-config`.
Lihat dulu: `./scripts/uninstall.sh --coba`. Go di `/usr/local/go` dan folder repo tidak dihapus.

## Alamat untuk aplikasi

Aplikasi (APK 0.87.0+) tidak membawa alamat server; pemain mengisinya sekali (layar **Sambungkan ke server**
atau **Pengaturan > Server**). `make info` di server menampilkan alamatnya.

- **Wifi yang sama:** `http://<IP LAN server>:8090` (cukup ketik IP-nya; port 8090 ditambahkan otomatis).
- **Tailscale (dari mana saja):** server dan HP sama-sama di [Tailscale](https://tailscale.com/download), lalu
  pasang dengan `--tailscale`:

```bash
sudo ./install.sh --tailscale
# -> https://<mesin>.<tailnet>.ts.net:8443   (nama dari `tailscale status`)
curl -s https://<mesin>.<tailnet>.ts.net:8443/healthz      # dari perangkat lain di tailnet
```

Ini `tailscale serve` (hanya perangkat di tailnet Anda), **bukan funnel** (tidak terbuka ke internet).
Pemasang hanya menambah entri port 8443 dan memeriksa bahwa entri serve/funnel lain tidak berubah; bila port
8443 sudah dipakai entri lain, pemasang berhenti (pakai `--tailscale-port 8444`). Butuh HTTPS diaktifkan di
tailnet (admin console > DNS > HTTPS Certificates).

Di HP: layar **Sambungkan ke server** (muncul sendiri bila belum ada alamat) atau launcher > **Pengaturan** >
**Server** > isi alamat > **Tes server** > **Simpan**. Akun berasal dari database server; server baru = daftar
akun baru. APK lama (≤ 0.85.0) menunjuk server Pi lama: isi alamat baru sekali di Pengaturan, lalu perbarui
aplikasi dari Pengaturan > Pembaruan aplikasi.

## Katalog game (paket .pck) dari mesin editor

Paket game unduhan dibangun & ditandatangani di **mesin editor** (butuh Godot 4.7 dan kunci privat penerbit
`~/.config/game_server/publisher_private.pem`, pasangan kunci publik di APK). Server hanya menyajikan folder
`catalog/`. **Jangan** menjalankan `make game-keys` di mesin baru: kunci baru membuat APK lama menolak paket.

Di mesin editor:

```bash
make game-pack GODOT=/path/ke/godot      # semua game (adventure, education_sd, education_smp) -> catalog/
tar -C catalog -czf /tmp/katalog.tgz . && sha256sum /tmp/katalog.tgz
```

Pindahkan ke server, salah satu cara:

- SSH: `scp /tmp/katalog.tgz <pengguna>@<host>:/tmp/`
- Tanpa SSH (lewat Tailscale): di mesin editor jalankan sementara
  `python3 -m http.server 8799 --bind <IP-tailscale-editor> --directory /tmp`, lalu di server
  `curl -fo /tmp/katalog.tgz http://<IP-tailscale-editor>:8799/katalog.tgz`, dan hentikan http.server (Ctrl+C).

Di server (sebagai pemilik repo, bukan root):

```bash
sha256sum /tmp/katalog.tgz                      # harus sama dengan di mesin editor
cd ~/Game_server && mkdir -p catalog.baru && tar -C catalog.baru -xzf /tmp/katalog.tgz
rm -rf catalog.lama; [ -d catalog ] && mv catalog catalog.lama; mv catalog.baru catalog
curl -s http://127.0.0.1:8090/v1/games          # daftar game; server membaca katalog tanpa restart
```

Patch klien (`make patch`, folder `patches/`) dipindahkan dengan cara yang sama.
