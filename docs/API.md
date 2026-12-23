# Kontrak API (v1)

Server berbicara JSON lewat HTTP. Alamat bawaan `http://<ip-pi>:8090`.
Dokumen ini adalah **sumber kebenaran** antara server dan klien (APK):
ubah dokumen ini bersamaan dengan kode.

Semua error berbentuk `{"error": "pesan"}`.

## Autentikasi

Akun dibuat dengan **nama + email + kata sandi** (`POST /v1/players`). Kata sandi disimpan
di database sebagai hash PBKDF2-HMAC-SHA256 dengan garam acak (`pbkdf2-sha256$<iterasi>$<garam>$<hash>`),
tidak pernah sebagai teks asli, dan tidak pernah dikirim balik oleh server.

Daftar dan login (`POST /v1/login`) sama-sama menjawab dengan `token` sesi. Klien menyimpannya
dan mengirimnya di setiap permintaan yang butuh login:

```
Authorization: Bearer <token>
```

- Server hanya menyimpan hash token (tabel `sessions`). Satu akun boleh punya beberapa token
  sekaligus (beberapa HP); paling banyak 10, yang tertua dibuang otomatis.
- Token hilang bukan lagi akhir akun: cukup login ulang dengan nama/email dan kata sandi,
  progress tetap ada.
- **Masa berlaku (v0.61.0):** token kedaluwarsa bila 30 hari tidak dipakai, atau 180 hari setelah
  dibuat walau terus dipakai. Jawabannya `401 {"error": "sesi kedaluwarsa; silakan masuk lagi"}` dan
  token dihapus; klien kembali ke beranda untuk masuk lagi.
- Hash kata sandi PBKDF2-SHA256 600.000 putaran; hash lama dengan putaran lebih sedikit diperbarui
  otomatis saat pemain berhasil masuk.
- Klien **tidak boleh** menyimpan kata sandi di HP, hanya token.
- Percobaan login yang gagal dibatasi (lihat `429` di bawah).

## Alamat server

Sejak APK 0.87.0 aplikasi **tidak membawa alamat server bawaan** (server bisa dipasang di PC Linux mana pun,
lihat [INSTALL.md](INSTALL.md)). Pemain mengisi alamat di layar "Sambungkan ke server" (launcher) atau di
Pengaturan > Alamat server; satu sumber untuk semua bagian klien (`client/scripts/server_address.gd`, disimpan di
`user://settings.cfg` `[server] url`). Isian dirapikan: tanpa skema → `https://` untuk `*.ts.net`, selain itu
`http://`; tanpa port → `:8090` (http) atau `:8443` (`*.ts.net`). Tombol Tes server memanggil `GET /v1/version`.

- Wifi/LAN: `http://<IP LAN>:8090`. Tailscale: `sudo ./install.sh --tailscale` lalu
  `https://<mesin>.<tailnet>.ts.net:8443` (`tailscale serve`, hanya tailnet, meneruskan ke `127.0.0.1:8090`).
- Alamat tersimpan tidak pernah diganti diam-diam. Bila alamat tersimpan adalah alamat bawaan APK lama (server di
  Pi: `https://raspberrypi.<tailnet>.ts.net:8443` atau `http://192.168.225.3:8090`) dan tidak menjawab, layar
  sambung tampil dengan pesan bahwa server lama tidak bisa dihubungi.
- Unduhan paket game lewat `http://` hanya untuk alamat lokal/LAN/Tailscale (127.x, 10.x, 172.16–31.x,
  192.168.x, 100.64–127.x); tanda tangan paket tetap diperiksa.

## Versi klien

Klien mengirim versinya di setiap permintaan:

```
X-Client-Version: 0.3.0
```

Jika versinya di bawah `min_client` server, semua endpoint (kecuali `/healthz`
dan `/v1/version`) menjawab `426 Upgrade Required`:

```json
{"error": "Versi aplikasi 0.1.0 sudah terlalu lama (minimal 0.2.0). Silakan update.",
 "min_client": "0.2.0", "update_url": "https://github.com/.../releases/latest"}
```

Header yang tidak ada diabaikan (klien lama, sebelum header ini ada; mereka tidak bisa dipaksa update lewat
header). Sejak v0.77.0 header yang **formatnya salah** (bukan `MAJOR.MINOR.PATCH`, boleh berawalan `v`;
lebih dari 32 karakter; angka meluap) ditolak `400` dengan isi yang sama seperti `426`. `/healthz` dan
`/v1/version` selalu boleh. Aturan lengkap: [VERSIONING.md](VERSIONING.md).

## Badan permintaan (JSON)

Badan permintaan harus **tepat satu** objek JSON (spasi di belakangnya boleh): JSON rusak/terpotong/kosong,
kolom yang tidak dikenal, objek kedua, atau karakter sisa di belakang objek ditolak `400`. Badan lebih dari
64 KiB ditolak `413`. Semua galat berbentuk `{"error": "..."}`.

## Batas laju umum

Sejak v0.77.0 setiap IP boleh 120 permintaan sekaligus lalu 60 per detik, dan setiap akun (setelah login)
60 sekaligus lalu 20 per detik. Lebih dari itu dijawab `429` dengan header `Retry-After` (detik). Klien normal
memakai ±1-3 permintaan per detik. `/healthz` tidak dibatasi.

## Endpoint

### `GET /healthz`
Cek server dan database hidup. `200 {"status":"ok","version":"0.3.0"}`, atau `503`.

### `GET /v1/version`
Info versi, tanpa login. Selalu terbuka, juga untuk klien yang terlalu lama.

```json
{"server": "0.3.0", "commit": "d8f256d", "api": 1,
 "min_client": "0.1.0", "latest_client": "0.3.0",
 "update_url": "https://github.com/MiftahulKhoiri/Game_server/releases/latest",
 "server_id": "32 digit heksa"}
```

`server_id` (0.89.0): pengenal acak permanen server; sama di semua alamatnya, ikut cadangan database. Bukan rahasia
dan bukan bukti identitas.

### `POST /v1/players`
Daftar akun baru.

Body: `{"name": "Petualang", "email": "budi@contoh.id", "password": "sandi-rahasia"}`

- `name`: 3-20 karakter: huruf, angka, `_`. Tidak membedakan huruf besar/kecil.
- `email`: alamat polos (tanpa nama tampilan), maksimal 254 karakter, disimpan huruf kecil.
  Unik, tidak membedakan huruf besar/kecil. Saat ini hanya untuk identitas akun (login lewat
  email dan rencana pemulihan); server belum mengirim email.
- `password`: 8-128 byte, tidak boleh hanya spasi, tidak boleh sama dengan nama atau email.

| Status | Arti |
|--------|------|
| 201 | Berhasil: `{"player": {...}, "token": "..."}` |
| 400 | JSON rusak atau ada field asing |
| 409 | Nama sudah dipakai, atau email sudah terdaftar |
| 422 | Nama / email / kata sandi tidak memenuhi aturan |
| 429 | Terlalu banyak pendaftaran dari alamat yang sama (20 per jam) |

### `POST /v1/login`
Masuk ke akun yang sudah ada. Menghasilkan token **baru**; token lain milik akun ini tetap berlaku.

Body: `{"login": "Petualang", "password": "sandi-rahasia"}`. `login` boleh nama ATAU email.

| Status | Arti |
|--------|------|
| 200 | Berhasil: `{"player": {...}, "token": "..."}` |
| 401 | Nama/email atau kata sandi salah (pesan sama untuk akun yang tidak ada, agar akun tidak bisa ditebak) |
| 422 | Isian kosong |
| 429 | Terlalu banyak percobaan gagal; header `Retry-After` berisi detik tunggu |

Pembatas: 5 kegagalan per nama/email dan 30 per alamat IP dalam 15 menit. Login yang berhasil
mereset hitungan nama. Akun lama (dibuat sebelum v0.16.0) yang belum punya kata sandi tidak bisa
login lewat endpoint ini.

### `POST /v1/logout`  (login)
Mencabut token yang dipakai permintaan ini (token di perangkat lain tetap hidup). `204` tanpa isi,
`401` bila token tidak valid.

### `POST /v1/logout/others`  (login, v0.61.0)
Mencabut semua token akun ini **kecuali** token permintaan ini. `200 {"revoked": N}`.

### `GET /v1/sessions`  (login, v0.61.0)
`200 {"sessions": [{"created", "last_used", "current"}], "idle_days": 30}` (tanpa token), terbaru dipakai di atas.

### `POST /v1/players/me/password`  (login, v0.61.0)
Body `{"old": "...", "new": "..."}`. `204` berhasil: semua sesi lain dicabut (token ini tetap). `401` kata sandi
lama salah (dibatasi 5 kali / 15 menit, lalu `429`), `422` kata sandi baru tidak memenuhi aturan atau sama.

### `POST /v1/players/me/account`  (login, v0.88.0)
Ganti nama dan email. Body `{"name": "...", "email": "...", "password": "kata sandi saat ini"}`; aturan nama/email
sama dengan pendaftaran. `200` = objek pemain; token tetap berlaku, versi data tidak naik.

| Status | Arti |
|--------|------|
| 401 | Token tidak sah / sesi berakhir |
| 403 | Kata sandi salah (5 kali / 15 menit, jatah bersama login & ganti kata sandi, lalu `429`) |
| 409 | Nama sudah dipakai, atau email sudah terdaftar (tanpa beda huruf besar/kecil) |
| 422 | Nama / email tidak memenuhi aturan |
| 429 | Terlalu banyak percobaan (juga: 20 percobaan per akun per jam) |

### `POST /v1/players/me/avatar`  (login, v0.88.0)
Body `{"avatar": "naga"}`; ID harus ada di `internal/game/avatar.go`, `""` = gambar bawaan. `200` = objek pemain
(`state.avatar`), `409` sedang bertarung, `422` ID tidak dikenal. Tidak perlu kata sandi.

### Kesalahan umum (v0.61.0)
Semua kesalahan berbentuk JSON `{"error": "..."}`, termasuk jalur tidak dikenal (`404`) dan kesalahan tak
terduga di server (`500`, dicatat di log beserta jejaknya; server tetap berjalan). Badan permintaan maksimal
64 KiB dan kolom tak dikenal ditolak `400`.

### `GET /v1/players/me`  (login)
Mengambil data pemain beserta progress. `200` berisi objek pemain (termasuk `email` milik sendiri), `401` jika token salah.

### `PUT /v1/players/me/save`  (login)
Menyimpan **posisi** pemain. Sejak v0.3.0 server otoritatif: hanya `map`, `x`,
`y` yang diterapkan; sejak v0.13.0 juga posisi halus dunia 3D `fx`, `fz` (satuan
petak, `x <= fx < x+1`, `y <= fz < y+1`) dan arah hadap `yaw` (radian). Posisi halus
di luar petak `x,y` (atau klien lama yang tidak mengirimnya) diganti tengah petak;
nilai bukan angka (NaN/Inf) ditolak `422`. Kalah bertarung memulangkan pemain ke
tengah petak awal.

**Gerakan diperiksa server (v0.77.0).** Posisi baru hanya diterima bila bisa dicapai dari posisi tersimpan
terakhir dalam waktu sejak posisi itu diterima: jarak jalan menyusuri petak yang bisa diinjak (tembok, air, dan
lava tidak bisa dilewati; lewat pintu antarpeta bila pindah peta, sama dengan `EXITS` di `client/scripts/maps.gd`)
paling jauh `9 petak/detik x waktu + 8 petak`. Posisi di petak yang tidak bisa diinjak ditolak. Pintu yang masih
terkunci (gerbang wilayah ujian sebelum ketiga bosnya kalah, gerbang cerita, rumah milik orang lain) tidak bisa
dilewati. Posisi yang ditolak tidak mengubah apa pun dan menjawab `422` (`posisi tidak sah: ...`); penolakan
dicatat di log server sebagai `posisi ditolak`. Server mencatat waktu gerakan terakhir di `state.pose_ms`
(hanya diubah server). Level, XP, HP, emas, dan tas hanya berubah lewat aksi
server (pertarungan) dan nilai kiriman klien untuk field itu diabaikan.

Body: `{"version": 1, "state": { ... }}`

`version` adalah versi terakhir yang diterima klien. Jika berbeda dengan versi
di server, simpanan ditolak (`409`) agar data lama tidak menimpa data baru.
Klien harus mengambil `GET /v1/players/me` lalu menggabungkan.

| Status | Arti |
|--------|------|
| 200 | Tersimpan; respons berisi pemain dengan `version` naik 1 |
| 401 | Token tidak valid |
| 409 | Versi tidak cocok |
| 426 | Versi aplikasi di bawah `min_client` |
| 422 | State tidak masuk akal, posisi tidak bisa dicapai secepat itu / wilayah masih terkunci (v0.77.0), atau posisi di luar peta / peta tidak dikenal (peta: `desa_awal`, `perbatasan`, `hutan_lebat`, `gua_goblin`, `gunung_batu`, `gua_batu`, Desa Awal 85x50, Hutan Lebat 170x50, Gua Goblin 61x72, Gunung Berapi 180x50, lainnya 45x50 (Gua Batu 15x20)) |

## Pertarungan (v0.3.0)

Real-time dengan cooldown (sejak v0.18.0) dan sepenuhnya dihitung server. Musuh menyerang
sendiri tiap beberapa detik tanpa menunggu pemain; pemain memakai aksi yang masing-masing punya
cooldown. Satu pemain hanya punya satu pertarungan aktif; pertarungan tersimpan di database
sehingga bisa dilanjutkan setelah aplikasi ditutup. Server "malas": serangan musuh yang jatuh
tempo dihitung saat ada permintaan (aksi atau `GET /v1/battle`), jadi klien perlu menyapa
server kira-kira saat `enemy_next_ms` habis. Bila klien lama tidak menyapa, serangan susulan
dibatasi (maksimal 2) supaya pemain tidak mati saat aplikasi ditutup.

### `GET /v1/battle`  (login)
Pertarungan yang sedang berjalan sekaligus **sinkronisasi**: serangan musuh yang sudah jatuh
tempo diselesaikan dan dilaporkan di `log`/`events`. `200` berisi respons pertarungan, `404`
bila tidak ada. Pemain bisa kalah di sini (`status: "lost"`).

### `POST /v1/battle/start`  (login)
Body boleh kosong. `{"boss": true}` melawan bos di petak pemain; `422` bila tidak ada bos di sana. Di singgasana wilayah ujian (lihat "Wilayah ujian") bos hanya ada bila musuh tahap itu sudah cukup dikalahkan (25/75/100), selain itu `422`.
Mulai melawan musuh acak sesuai level pemain dan peta tempat ia berada (peta terakhir yang disimpan). `201` berisi respons pertarungan,
`409` bila sudah ada pertarungan aktif. Musuh pertama menyerang 3 detik setelah mulai.

### `POST /v1/battle/action`  (login)
Body: `{"action": "attack"}`. Aksi dan cooldown:

| Aksi | Efek | Cooldown |
|------|------|----------|
| `attack` | serangan biasa (10% kritis); serangan ke-3 berturut-turut = **Pukulan Kombo** x1,5 | menurut gaya senjata (pedang 0,9 d) |
| `defend` | jendela bertahan 1,2 d: serangan musuh yang tiba di dalamnya dikurangi separuh; bila tiba ≤ 0,45 d setelah ditekan = **tangkisan sempurna** (0 kerusakan, serangan musuh berikutnya tertunda 0,6 d) | 1,8 d |
| `skill1` | Tebasan Kuat: kerusakan 2,2x serangan | 5 d |
| `skill2` | Perisai Cahaya: pulihkan 25% HP maks dan hanya menerima 30% kerusakan selama 3 d | 14 d |
| `potion` | pulihkan 15 HP (memakai 1 ramuan) | 2,5 d |
| `flee` | peluang 60% kabur | 3 d |
| `dodge` | menghindar (v0.57.0): serangan musuh yang tiba ≤ 0,5 d setelah ditekan meleset (`kind: "miss"`) | 2,5 d |

**Gaya senjata (v0.57.0)** menurut pahlawan aktif, dihitung server:

| Gaya | Pahlawan | Isi ulang `attack` | Kerusakan | Lainnya |
|------|----------|--------------------|-----------|---------|
| `pedang` | Ksatria | 0,9 d | 100% | — |
| `kapak` | Pendekar Kapak | 1,2 d | 128% | — |
| `busur` | Pemanah | 0,95 d | 100% | +8% kritis |
| `tombak` | Pendekar Tombak | 0,75 d | 92% | — |
| `sihir` | Penyihir | 1,05 d | 95% | abaikan 50% pertahanan musuh |

**Kombo:** tiap `attack` yang dikirim paling lambat 1,5 d setelah isi ulang serangan sebelumnya selesai
menambah hitungan; serangan ke-3 menjadi `kind: "combo"` (x1,5) lalu hitungan mulai lagi. Terkena serangan
musuh secara telak (bukan ditahan/perisai) memutus kombo.

Serangan musuh: tiap 2 d (bos 1,6 d). Server memberi kelonggaran jaringan 250 ms: aksi
dianggap terjadi sedikit lebih awal.

| Status | Arti |
|--------|------|
| 200 | Aksi diproses |
| 404 | Tidak ada pertarungan |
| 422 | Aksi tidak dikenal, belum siap (cooldown), tidak punya ramuan, atau HP sudah penuh |

Respons:

```json
{
  "status": "ongoing",
  "battle": {"enemy_id": "tikus_sawah", "enemy_name": "Tikus Raksasa",
             "enemy_hp": 4, "enemy_max_hp": 10, "round": 2,
             "enemy_next_ms": 1350, "enemy_interval_ms": 2000,
             "cooldowns": {"attack": 900, "defend": 0, "skill1": 0, "skill2": 0, "potion": 0, "flee": 0},
             "cooldown_max": {"attack": 900, "defend": 1800, "skill1": 5000, "skill2": 14000, "potion": 2500, "flee": 3000},
             "guard_ms": 0, "shield_ms": 0, "combo": 1, "combo_ms": 2400},
  "log": ["Kamu menyerang Tikus Raksasa: -6 HP.", "Tikus Raksasa menyerang: -2 HP."],
  "events": [{"who": "player", "kind": "attack", "dmg": 6}, {"who": "enemy", "kind": "hit", "dmg": 2}],
  "rewards": null,
  "player": { "...": "objek pemain" }
}
```

Semua waktu di `battle` adalah **sisa milidetik relatif sekarang** (jam klien tidak perlu sama
dengan jam server). `events` untuk animasi: `who` `player`/`enemy`; `kind` `attack`, `crit`,
`combo`, `skill1`, `skill2`, `guard`, `dodge`, `potion` (pemain) atau `hit`, `guard`, `shield`, `perfect`,
`miss` (musuh; v0.57.0). `cooldown_max.attack` mengikuti gaya senjata. `combo` = serangan berturut-turut saat
ini, `combo_ms` = sisa waktu agar kombo berlanjut.

Kemampuan khusus musuh (v0.53.0): serangan musuh ke-4 (bos: ke-3) memakai kemampuannya bila punya. Kejadiannya
tetap `{"who":"enemy","kind":"hit"|"guard"|"shield",...}` ditambah `"skill":"Terkaman"` dan, untuk Kulit Batu /
Kobaran Lava, `"heal":N` (HP yang dipulihkan musuh). Jenis: terkam (x1,6), racun (+serangan/4), kulit batu (pulih 8%),
gempa (bos, x1,8). Bos yang HP-nya di bawah separuh menyerang 25% lebih cepat.

`status`: `ongoing`, `won`, `lost`, atau `fled`. Saat selesai `battle` bernilai
`null`. `rewards` (menang) berisi `xp`, `gold`, `drop`, `leveled_up`, `new_level`.
Kalah: emas berkurang separuh, HP pulih separuh, dan pemain dipulangkan ke titik
awal desa. Klien harus **menggabungkan** `player` ke data lokal: statistik dan tas
ikut server, sedangkan posisi tetap milik klien (kecuali setelah kalah).

Daftar musuh dan rumusnya ada di [GAME_DESIGN](GAME_DESIGN.md).

## Pahlawan (v0.19.0)

Pemain memilih pahlawan (penampilan model 3D, nama skill, dan gaya senjata; statistik dasar sama untuk semua).
`state.hero` berisi id pilihan (`ksatria` bawaan; akun lama tanpa isian dianggap `ksatria`).
Klien **tidak** bisa mengubahnya lewat `PUT /v1/players/me/save` (hanya posisi yang diterima).

### `GET /v1/heroes`  (login)
`200 {"heroes": [{"id", "name", "weapon", "skill1", "skill2", "price", "style"}], "default": "ksatria"}`.
Pahlawan: `ksatria`, `pendekar_kapak`, `pemanah`, `pendekar_tombak`, `penyihir` (v0.57.0).

### `POST /v1/players/me/hero`  (login)
Body: `{"hero": "pemanah"}`. `200` berisi pemain terbaru (versi naik), `422` bila id tidak
dikenal, `409` bila sedang bertarung. Nama skill di `log` pertarungan mengikuti pahlawan.

### Kemajuan (v0.56.0): tempa, pohon kemampuan, pencapaian
- `GET /v1/progress` → `{"recipes":[{id, needs:[{id,qty}]}], "talents":[{id,name,max,per,needs,need_rank}], "achievements":[{id,name,gold}]}`.
- Bahan alam: setiap benda yang dihancurkan (`POST /v1/world/break`) memberi 1 bahan: pohon `kayu`, batu `bongkah_batu`, rumput `serat`.
- `POST /v1/craft` `{"recipe":"pedang_besi","qty":1}` (hanya di desa/ruangannya) → Player. `422` bahan kurang / resep asing / di luar desa.
- `POST /v1/talent` `{"talent":"tajam"}` → Player. Poin = level − 1 − peringkat terpakai. `state.talent` = {id: peringkat}.
  Efek: tajam +2 serang, kulit_tebal +2 tahan, vitalitas +10 HP maks, mata_elang +4% kritis (butuh tajam 3),
  hemat_tenaga −3 biaya jurus (butuh vitalitas 2), benteng +5 HP maks dan +1 tahan (butuh kulit_tebal 3).
- Pencapaian terbuka otomatis (`state.achievements`), hadiah emas diambil lewat `POST /v1/achievements/claim`
  `{"achievement":"level_5"}` (`state.achievements_taken`). `state.wins` = total kemenangan, `state.crafted` = total tempa.
- Katalog barang (`GET /v1/shop`) membawa `rarity`: `biasa`, `langka`, `epik`.

### `POST /v1/house/buy`  (login, v0.55.0)
Membeli rumah di Desa Awal (pintu 15,39) seharga 500 emas; pemain harus berada di `desa_awal`. `state.house` jadi
`true`. `422` bila emas kurang, sudah punya, atau tidak di desa. Peta `rumah_pemain` hanya boleh disimpan sebagai
posisi oleh pemiliknya (`PUT /v1/players/me/save` lainnya `422`). Istirahat (`POST /v1/rest`) juga boleh di
`rumah_pemain` dan `penginapan`.

### `POST /v1/warga/talk`  (login, v0.52.0)
Body: `{"warga": "bu_sari"}`. Server mencatat pembicaraan di `state.reputation[id] = {"p": poin, "t": kali bicara,
"l": detik terakhir poin naik}`. Poin +1 paling sering sekali per 600 d; menyelesaikan misi dari warga itu +5;
berbelanja di toko +1 untuk penjaganya. Tingkat: Kenalan (0-2), Teman (3-9), Sahabat (10+). Sahabat penjaga toko
mendapat potongan 10% di tokonya (dihitung server di `POST /v1/shop/buy`). `422` bila id warga tidak dikenal.

### `POST /v1/players/me/outfit`  (login, v0.50.0)
Body: `{"outfit": 2}`. Variasi warna pakaian pahlawan `0..3` (`0` = warna asli), hanya tampilan.
Disimpan di `state.outfit`. `200` berisi pemain terbaru, `422` bila di luar rentang.

## Pahlawan pendamping (v0.38.0)

Pemain boleh membeli pahlawan (harga = `price` di `GET /v1/heroes`: ksatria 250, pemanah 300, pendekar_tombak 300,
pendekar_kapak 350 emas) lalu memasangnya berbaris di belakang. `state.allies` = yang sudah dibeli,
`state.party` = yang dipasang (maks 3, urutan = urutan berbaris). Keduanya hanya diubah server.
Selama bertarung tiap pendamping yang dipasang menyerang otomatis tiap 2,4 d (kerusakan = serangan dasar
level pemain x 70% + 2, tanpa kritis); kejadiannya `{"who":"ally","kind":"attack","dmg":N,"hero":"pemanah"}`
dan `battle.ally_next_ms` / `ally_interval_ms` memberi jadwal serangan berikutnya.

### `POST /v1/allies/buy`  (login)
Body: `{"hero": "pemanah"}`. `200` berisi pemain terbaru (emas berkurang, pahlawan masuk `allies`, dan langsung
masuk `party` bila masih ada tempat). `422` bila id tidak dikenal, sudah dibeli, atau emas kurang;
`409` bila sedang bertarung.

### `POST /v1/party`  (login)
Body: `{"party": ["pemanah", "pendekar_kapak"]}` (boleh kosong). `200` berisi pemain terbaru. `422` bila lebih
dari 3, ada yang belum dibeli, atau ada yang dobel; `409` bila sedang bertarung.

## Misi (v0.6.0)

Misi "kalahkan N musuh". Kemajuan dihitung server setiap pemain **menang** dalam
pertarungan (kalah atau kabur tidak dihitung), lalu hadiah diambil dari NPC pemberi
misi. Kemajuan dan hadiah disimpan di `state.quests` (hanya server yang mengubahnya).

### `GET /v1/quests`  (login)
`200 {"quests": [{"id", "title", "giver", "description", "target_ids", "target_count",
"reward_gold", "reward_items", "reward_text", "requires", "status", "progress"}]}`.
`status`: `locked` (misi prasyarat `requires` belum diambil hadiahnya), `available`, `active`, `done`, `claimed`.

Jenis misi (v0.20.0): "kalahkan N musuh" (`target_ids` terisi) dan "antar barang" (`collect_id` terisi,
`target_ids` kosong). Pada misi antar barang, `progress` = jumlah barang yang sedang dibawa (maksimal
`target_count`) dan `status` menjadi `done` begitu cukup; barang diambil dari tas saat hadiah diklaim.
Klaim ditolak `422` bila barangnya kurang.

### `POST /v1/quests/accept` dan `POST /v1/quests/claim`  (login)
Body: `{"quest": "selamatkan_nenek"}`. `200 {"player": {...}, "quests": [...], "reward_gold": 40}`
(`reward_gold` dan `reward_text` hanya pada klaim).

| Status | Arti |
|--------|------|
| 404 | Misi tidak dikenal |
| 409 | Sudah diterima / hadiah sudah diambil / sedang bertarung |
| 422 | Klaim padahal misi belum selesai, misi masih terkunci, atau tas penuh saat hadiah berisi barang (tidak ada yang berubah) |

Saat menang, `log` pertarungan memuat baris kemajuan misi, mis. `Misi "Selamatkan Nenek": 2/5.`

## Toko (v0.5.0)

Semua harga ditentukan server. Transaksi atomik: bila gagal, emas dan tas tidak berubah.
Tidak bisa berdagang saat ada pertarungan aktif (`409`).

### `GET /v1/shop?shop=toko|makan|semua`  (login)
Katalog satu toko (v0.39.0): `toko` (bawaan) = Toko Ramuan (ramuan, ramuan kekuatan, senjata, pelindung; membeli semua
selain makanan), `makan` = Rumah Makan (makanan; hanya membeli makanan), `semua` = seluruh daftar barang (untuk ransel).
Toko lain: `404`. Klien membuka toko lewat penjaga di bangunannya (bukan dari Menu).
`200 {"shop": "toko", "items": [{"id", "name", "kind", "buy_price", "sell_price", "shop", "heal"}, ...]}`.
`shop` = toko yang menjual barang itu; `heal` = HP yang dipulihkan saat dimakan (`kind` `food`).
`buy_price` 0 = tidak dijual toko; `sell_price` 0 = toko tidak membeli.
`kind`: `consumable`, `material`, `treasure`, `equipment`, `food`. Perlengkapan juga membawa
`slot` (`weapon`/`armor`/`helmet`), `attack`, `defense` (bonus). Slot `helmet` (v0.50.0):
`helm_kulit` (+1), `helm_besi` (+3) di toko peralatan; `state.equipment.helmet` kosong bila tak dipakai. Penjualan perlengkapan yang sedang
dipakai (salinan terakhir) ditolak `422`.

### `POST /v1/shop/buy` dan `POST /v1/shop/sell`  (login)
Body: `{"shop": "toko", "item": "ramuan", "qty": 1}` (qty 1..99; `shop` kosong = `toko`). `200` berisi objek pemain terbaru.
Membeli barang di toko yang tidak menjualnya, atau menjual ke toko yang tidak membelinya, ditolak `422`; `shop` asing `404`.

| Status | Arti |
|--------|------|
| 404 | Barang tidak dikenal |
| 409 | Sedang bertarung |
| 422 | Jumlah salah, emas tidak cukup, barang kurang, tas penuh, atau barang tidak dijual / tidak dibeli |

Sejak v0.58.0 membeli juga ditolak `422` (tas penuh) bila tumpukan barang akan melewati 999, sehingga emas
tidak pernah terbayar untuk barang yang tidak masuk; menjual ditolak `422` bila emas dibawa akan melewati 99.999.999.

Sejak v0.82.0 `POST /v1/shop/buy` menerima `request_id` (opsional, maks 64 karakter, unik per ketukan Beli).
Permintaan dengan `request_id` yang sudah diproses (30 terakhir diingat per pemain) menjawab `200` dengan pemain
terbaru **tanpa membeli lagi**, jadi ketukan yang terkirim ulang karena jaringan tidak membayar dua kali.

## Character Creator, perlengkapan, dan toko kosmetik (v0.82.0)

Rancangan lengkap: `docs/CHARACTER_CREATOR.md`. Semua jawaban `200` berisi objek pemain terbaru
(kecuali katalog), `409` saat bertarung, `404` barang/kosmetik tidak dikenal, `422` aturan dilanggar.
Klien hanya mengirim id; harga, level, saldo, dan kepemilikan dari server.

| Endpoint | Body | Efek |
|----------|------|------|
| `GET /v1/wardrobe` | - | Katalog: `cosmetics` (id, name, desc, category, tier, price, level, color, glow, shape), `categories`, `options` (gender, face, eyes, nose, mouth, brow, beard, body), `hair_colors`, `skin_colors`, `eye_colors`, `tiers`, `body_min`/`body_max` (-3/3), `max_acc` (4), `gear` (perlengkapan tempur yang dijual), `gear_shop` |
| `POST /v1/wardrobe/buy` | `{"item":"rambut_ikal","request_id":"..."}` | Beli kosmetik: emas dikurangi dan kosmetik masuk `state.wardrobe` dalam satu transaksi. `422` bila sudah dimiliki, gratis, emas kurang, level kurang; `404` bila tidak dikenal; kolom lain (mis. `price`) ditolak `400` |
| `POST /v1/players/me/look` | `{"look":{...}}` | Simpan penampilan. Semua id diperiksa; kosmetik harus dimiliki (`422`). `state.look.made` jadi `true` |

`state.look`: `gender` (`pria` | `wanita`, v0.83.0; kosong = pria; untuk `wanita` server mengosongkan `beard`), `skin`, `hair`, `hair_color`, `skin_color`, `face`, `eyes`, `eye_color`, `nose`, `mouth`, `brow`,
`beard`, `body`, `height`/`width`/`muscle`/`head`/`torso` (bilangan bulat -3..3), `clothes`, `pants`, `gloves`,
`hat`, `cape`, `accessories` (maks 4). Kosong = tampilan bawaan (akun lama). Memilih `skin` bawaan
(`skin_asli/merah/hijau/biru`) juga mengisi `outfit` lama; `POST /v1/players/me/outfit` mengosongkan `look.skin`.

Perlengkapan tempur baru (`GET /v1/shop?shop=peralatan`, slot baru `boots` dan `offhand`): senjata punya `style`
(gaya pahlawan yang boleh memakai; kosong = semua), `speed_pct` (waktu isi ulang serangan, 100 = biasa), `crit`,
`level` (level minimal), `tier` (common, uncommon, rare, epic, legendary, mythic), `desc`. Memasang senjata/perisai
yang tidak cocok dengan pahlawan atau level kurang ditolak `422`; berganti pahlawan melepas senjata/perisai yang
tidak cocok. Perisai hanya untuk gaya pedang, kapak, tombak.

## Ekonomi (v0.58.0, roadmap no. 171-185)

Mata uang: **emas** (`state.gold`, dibawa) dan **berlian** (barang `berlian`, nilai 500 emas, untuk barter).
State pemain menambah `bank` (emas tabungan), `storage` (peti simpan di rumah, `[{id, qty}]`, maks 30 tumpukan),
dan `ledger` (30 transaksi terakhir: `{at, kind, note, gold}`; `at` detik Unix, `gold` perubahan emas dibawa).
Semua hanya diubah server. Setiap perubahan state diperiksa lagi sebelum disimpan (emas 0..99.999.999, bank
0..99.999.999, tumpukan 1..999 tanpa kembar): pelanggaran membatalkan seluruh transaksi.

| Endpoint | Body | Efek |
|----------|------|------|
| `POST /v1/bank/deposit` | `{"amount": 100}` | Menabung (harus di Desa Awal atau bangunannya). Tabungan **tidak** hilang saat kalah bertarung |
| `POST /v1/bank/withdraw` | `{"amount": 100}` | Mengambil tabungan |
| `POST /v1/bank/interest` | kosong | (v0.79.0) Mengkreditkan bunga yang tertunda ke tabungan (harus di Desa Awal) |
| `POST /v1/storage/put` | `{"item": "roti", "qty": 2}` | Ransel → peti simpan (harus di `rumah_pemain` dan punya rumah; perlengkapan terpakai terakhir ditolak) |
| `POST /v1/storage/take` | `{"item": "roti", "qty": 2}` | Peti simpan → ransel |

Semua `200` berisi objek pemain; `409` saat bertarung; `422` bila melanggar aturan.

**Bunga bank (v0.79.0, no. 181).** 1% sehari (hari UTC jam server) untuk 20.000 emas tabungan pertama, paling banyak 7
hari tertunda yang dihitung (maks 200 emas sehari). Bunga dikreditkan sebelum setiap aksi bank dan lewat
`POST /v1/bank/interest`, jadi emas yang baru disimpan baru berbunga mulai hari berikutnya. Hari terakhir dicatat di
`state.bank_day` (opsional; kosong = belum pernah, sentuhan pertama hanya memulai hitungan). Riwayat mencatat
"Bunga tabungan +N emas" dengan `gold: 0` (emas dibawa tidak berubah).

### Teman dan pemain aktif (v0.79.0, no. 176)

| Endpoint | Body | Efek |
|----------|------|------|
| `POST /v1/friends` | `{"name": "budi"}` | Tambah teman (nama harus pemain yang ada; disimpan dengan ejaan aslinya di `state.friends`, maks 30). `404` tidak ada, `422` diri sendiri/kembar/penuh |
| `POST /v1/friends/remove` | `{"name": "Budi"}` | Hapus teman. `422` bila bukan teman |
| `GET /v1/players/recent` | — | `{"players": ["Budi", ...]}`: nama pemain lain yang bermain 7 hari terakhir (maks 20). Hanya nama; email/id tidak |

Daftar teman hanya diubah lewat endpoint ini (simpan dari klien tidak mengubahnya).

### Perdagangan antarpemain

| Endpoint | Body | Efek |
|----------|------|------|
| `POST /v1/trades` | `{"to": "Budi", "item": "permata_merah", "qty": 2, "price": 120}` | Tawarkan barang (dititipkan: langsung keluar dari ransel penjual). `201` objek pemain penjual |
| `GET /v1/trades` | — | `{"trades": [{"id", "from", "to", "item", "qty", "price", "status", "created"}]}`: semua yang `pending` lalu 10 terakhir yang selesai |
| `POST /v1/trades/accept` | `{"id": 7}` | Penerima membayar `price` emas dan menerima barang; penjual menerima emas |
| `POST /v1/trades/cancel` | `{"id": 7}` | Penjual membatalkan (`cancelled`) atau penerima menolak (`declined`); barang kembali ke penjual |

`status`: `pending`, `done`, `cancelled`, `declined`. Kedua pemain diubah dalam satu transaksi database, jadi
permintaan bersamaan tidak bisa menggandakan barang/emas (hanya satu yang berhasil, sisanya `404`). Maksimal 10
tawaran `pending` per penjual; harga 0..1.000.000; barang khusus (Radar Musuh) tidak bisa diperdagangkan.
`404` pemain/tawaran tidak ada; `409` sedang bertarung; `422` diri sendiri, barang/emas kurang, tas penuh, harga salah.

## Dunia yang hidup (v0.59.0, roadmap no. 186-200)

**Jam dunia bersama:** jam permainan dihitung dari jam server, `jam = (unix mod 720) / 720 x 24`
(12 menit nyata = 1 hari), sehingga semua pemain melihat siang/malam yang sama. Klien menyelaraskan jam lewat
`GET /v1/time`. Malam = 19.00-05.00. Cuaca per blok 150 detik: hujan bila
`(((blok x 7919 + 13) mod 1000003) x 2654435761) & 0xFFFFFFFF) mod 100 < 30`.

- **Malam di luar ruangan** (Desa, Perbatasan, Hutan Lebat, Gunung Batu): serangan musuh 110% (minimal +1),
  XP kemenangan 125% (`battle.night` di data pertarungan). Gua dan bangunan tidak terpengaruh.
- **Musuh siang/malam:** Tikus Raksasa dan Kancil Hutan hanya siang, Serigala Hitam hanya malam (kelonggaran 30
  detik). Bila klien meminta musuh yang tidak sesuai jamnya, server memilih musuh lain di peta itu.
- **Serbuan Goblin:** malam hari ke-`d` dengan `d mod 3 == 1`. Selama serbuan `goblin_penyerbu` / `orc_penyerbu`
  (Lv 4+) bisa dilawan di Desa Awal. Setiap kemenangan menambah `state.raid.kills` (`state.raid = {id, kills, claimed}`,
  `id` = hari mulai malam itu). Setelah 5 kemenangan, `POST /v1/world/raid/claim` (selama serbuan) memberi 200 emas dan
  menambah `state.defended`. `422`: tidak ada serbuan / belum 5 / sudah diambil.
- **Hari Pasar:** hari `d mod 3 == 2`, jam 8-17: potongan 10% di semua toko (bertambah dengan potongan sahabat).
- **Penjelajahan:** server mencatat peta yang dikunjungi di `state.visited` saat posisi disimpan (6 wilayah).
- **Tempat rahasia:** `POST /v1/world/secret` `{"id": "batu_bertulis"}`: pemain (posisi tersimpan) harus berada ≤ 2 petak
  dari tempatnya; hadiah emas + barang sekali saja, dicatat di `state.secrets`. `422` jauh / sudah ditemukan / tidak dikenal.
- Pencapaian baru: `penjelajah` (semua wilayah, 100 emas), `pembela_desa` (menghalau serbuan, 80), `pencari_rahasia`
  (semua tempat rahasia, 150).

### `GET /v1/world/events`  (login)
`200 {"unix", "hour", "day", "night", "raining", "events": [{"kind": "serbuan"|"pasar", "name", "active", "ends_in", "next_in"}],
"zones": [{"map", "danger": "aman"|"waspada"|"berbahaya", "level"}], "secrets": [{"id", "name", "map", "x", "y", "hint", "found"}],
"raid": {"id", "kills", "claimed"}, "raid_goal": 5, "raid_reward": 200, "visited", "explore"}`.

## Tas & perlengkapan (v0.11.0)

Semua aksi atomik dan mengembalikan `200` berisi objek pemain terbaru. `409` bila sedang
bertarung, `404` bila barang tidak dikenal, `422` bila melanggar aturan.

| Endpoint | Body | Efek |
|----------|------|------|
| `POST /v1/inventory/use` | `{"item":"ramuan"}` | Minum ramuan (+15 HP), makan makanan (`roti` +10, `sup_ayam` +25, `daging_bakar` +50 HP), atau minum `ramuan_kekuatan` (isi energi 60 + serangan x1,3). `422` bila HP penuh / tidak punya |
| `POST /v1/inventory/equip` | `{"item":"pedang_besi"}` | Pasang dari tas; yang lama kembali ke tas. `422` bila bukan perlengkapan / tidak dimiliki |
| `POST /v1/inventory/unequip` | `{"slot":"weapon"}` (`armor`, `helmet`, `boots`, `offhand`) | Lepas ke tas. `422` bila slot kosong / tas penuh |
| `POST /v1/rest` | - | Istirahat gratis, HP dan energi penuh; hanya di `desa_awal` (`422` di tempat lain atau bila HP dan energi sudah penuh) |

Bonus perlengkapan ditambahkan ke serang/tahan dari level, dan dipakai dalam pertarungan.

## Objek

```json
{
  "id": "52269f1b6c7a6e9f",
  "name": "Petualang",
  "version": 1,
  "created_at": "2026-11-05T12:11:01Z",
  "updated_at": "2026-11-05T12:11:01Z",
  "state": {
    "level": 1, "xp": 0, "hp": 30, "max_hp": 30, "gold": 0,
    "map": "desa_awal", "x": 5, "y": 5, "fx": 5.5, "fz": 5.5, "yaw": 0,
    "inventory": [{"id": "ramuan", "qty": 3}],
    "equipment": {"weapon": "", "armor": ""}
  }
}
```

## Rencana

Server sudah otoritatif untuk statistik dan pertarungan. Berikutnya, aksi
lain (beli, pakai item, misi) mengikuti pola yang sama: klien mengirim aksi,
server menghitung hasilnya. Server belum mengenal peta, jadi posisi masih
dipercaya dari klien dan pemicu pertemuan masih dari klien.

## Energi (v0.39.0)

`state.energy_used` (0..100): energi yang terpakai; energi = 100 - `energy_used` (0 = penuh, field hilang di data lama).
Skill 1 memakai 20 dan Skill 2 memakai 25 energi (`422` "energi tidak cukup" bila kurang); serangan biasa +4, menang +15,
naik level dan istirahat penuh, Ramuan Kekuatan +60.

## Peta ruangan (v0.40.0)

Peta baru yang dikenal server untuk posisi tersimpan: `toko_ramuan`, `rumah_makan`, `rumah_sehat` (masing-masing 9x8 petak,
ruangan di dalam bangunan Desa Awal). `POST /v1/rest` sah di `desa_awal` dan ketiga ruangan itu. Isi ruangan (rak, meja,
penjaga) hanya hiasan klien; aturan belanja tetap di `/v1/shop`.

## Toko Peralatan (v0.41.0)

Toko ketiga: `shop=peralatan`. `GET /v1/shop?shop=peralatan` memuat pedang besi, pedang baja, baju kulit, dan zirah besi
(beli) serta semua perlengkapan (jual). Membeli perlengkapan di toko lain ditolak 422 (`toko ini tidak menjual barang itu`);
toko ramuan (`toko`) kini hanya ramuan dan harta, rumah makan (`makan`) hanya makanan. Peta baru `toko_peralatan` (9x8) dikenal
server untuk posisi tersimpan, dan `POST /v1/rest` sah di sana.

## Prajurit biasa (v0.42.0)

`POST /v1/soldiers/buy` (perlu token) membeli satu prajurit seharga 60 emas; maksimum 50 (v0.66.0, dulu 5). Hasil: `{state, ...}` dengan
`state.soldiers` (jumlah). `409` saat bertarung, `422` bila emas kurang atau sudah penuh, `401` tanpa token. Prajurit
menyerang sebagai pasukan terpisah di tiap giliran sekutu (event `Who:"ally"`, `Hero:"prajurit_n"`); daya serang = 20% serangan
dasar + 1, tidak memakai slot party.

`POST /v1/soldiers/deploy` (v0.49.1, perlu token) memasang `{"count": n}` prajurit untuk ikut bertarung (`0 <= n <= state.soldiers`);
sisanya menunggu di kem dan dicatat di `state.soldiers_rest` (kosong/0 = semua ikut, jadi akun lama tidak berubah). Hanya prajurit yang
dipasang menyerang (`Hero:"prajurit_1".."prajurit_<n>"`). Prajurit yang baru dibeli langsung ikut. `409` saat bertarung, `422` bila `n`
di luar rentang, `401` tanpa token. Membalas `Player`.

**Prajurit bisa gugur (v0.66.0).** Tiap prajurit yang dipasang punya HP = 40 + 20 x (level pasukan - 1), dicatat di
`battle.soldier_hp` (satu angka per prajurit, prajurit terdepan pertama). Serangan musuh yang tidak mengenai pahlawan
pendamping, dua dari tiga, mengenai prajurit terdepan (event `Who:"ally"`, `Kind:"hit"`/`"down"`, `Hero:"prajurit_1"`).
HP 0 = prajurit gugur selamanya: `state.soldiers` berkurang satu. Yang selamat pulih penuh di pertarungan berikutnya.
Serangan pasukan dijumlah di satu baris log; event serangan dikirim untuk 8 prajurit pertama saja. Klien menggambar paling
banyak 6 prajurit dan memulai pertarungan sendiri bila musuh berada 5 petak dari pemain selama ada prajurit terpasang.

## Aula Pelatihan (v0.43.0)

Pelatihan hanya sah saat pemain berada di peta `aula_pelatihan` (11x8, termasuk `InVillage` sehingga istirahat gratis juga sah).
Dua tempat latihan: `pahlawan` (satu pahlawan pembantu yang sudah dibeli) dan `prajurit` (seluruh pasukan). Tiap tempat
menjalankan satu latihan sekaligus.

- `POST /v1/train/start` `{kind, target}`: `kind` = `pahlawan` (target = id pahlawan) atau `prajurit`. Dari level L ke L+1 biayanya
  pahlawan 80xL emas, prajurit 40xL emas, ditambah 1 `kartu_keahlian` dan energi (pahlawan 30, prajurit 20), dibayar saat mulai.
  Lama: pahlawan 600xL detik, prajurit 300xL detik. `422` bila di luar aula, tempat latihan sibuk, level sudah 20, emas/kartu/energi
  kurang, atau pahlawan belum dibeli / belum punya prajurit. `409` saat bertarung.
- `POST /v1/train/claim` `{kind}`: mengambil hasil bila `ready_at` (detik Unix) sudah lewat; level naik. `422` bila belum selesai atau tidak ada latihan.
- `GET /v1/time`: `{"unix": detik}` jam server, untuk menghitung sisa waktu.

State pemain: `hero_levels` (id pahlawan -> level, kosong = 1), `soldier_level` (0 = 1), `training` (daftar `{kind, target, to_level, ready_at}`).
Serangan pahlawan = serangan dasar x (70 + 10 x (Lv-1))% + 2; prajurit = serangan dasar x (20 + 5 x (Lv-1))% + 1.
Item `kartu_keahlian`: dijual di toko `peralatan` (60 emas), dijual kembali 20 emas di toko ramuan, dan dijatuhkan musuh dengan peluang 8% saat menang.

## Tukar Berlian dan isi peti (v0.44.0)

`POST /v1/shop/barter` `{shop, item, qty}`: menukar `berlian` dengan barang yang dijual toko itu (aturan toko sama dengan `/v1/shop/buy`,
tetapi tanpa emas). Biaya = ceil(harga beli x qty / 500) berlian (`DiamondGold` = 500, juga harga jual berlian). `422` bila berlian kurang,
toko salah, atau barang tidak dijual; `409` saat bertarung.

`POST /v1/world/chest` kini mengundi 3 hadiah berbeda dari: emas (bobot 36), ramuan x2 (20), ramuan kekuatan (12), kartu keahlian (9),
koin kuno (8), permata merah (7), berlian (3 + 2 x tingkat peti).

## Hutan Lebat (v0.46.0)

State pemain punya `hutan: {"wave": 0..3, "kills": 0..100, "briefed": bool}`: `wave` = jumlah bos Goblin yang sudah kalah, `kills` = binatang kalah di tahap ini.
Server menaikkan `kills` tiap kemenangan atas binatang di `hutan_lebat` (sampai 25/75/100 sesuai tahap sejak v0.65.0, dulu 100; lalu bos `goblin_hutan_<wave+1>` bisa dilawan di (142,47));
mengalahkan bos menaikkan `wave` dan mengosongkan `kills`. `POST /v1/state` menolak nilai di luar rentang dengan `422`.

Sejak v0.47.0 bos hutan dilawan di dunia: `POST /v1/battle/start {"enemy":"goblin_hutan_<wave+1>"}` memulai pertarungan dengan Goblin tahap ini bila
pemain di `hutan_lebat` dalam 20 petak dari singgasana (142,47) dan binatang tahap ini sudah cukup; selain itu `422`. Id bos tahap lain ditolak `422`.

### Wilayah ujian bertingkat (v0.65.0)

Hutan Lebat, Gua Goblin, dan Gunung Batu memakai aturan yang sama: tahap 1 kalahkan **25** musuh, tahap 2 **75**,
tahap 3 **100**; tiap tahap ditutup satu bos. Setelah ketiga bos kalah, gerbang ke peta berikutnya terbuka
(Hutan Lebat → Gua Goblin → Gunung Batu → Gua Batu; gerbang dikunci klien).

| Peta | Bos | Singgasana | Gerbang terbuka ke |
|------|-----|-----------|--------------------|
| `hutan_lebat` | `goblin_hutan_1..3` | (142,47) | `gua_goblin` |
| `gua_goblin` | `kepala_goblin_1..3` | (30,61) | `gunung_batu` |
| `gunung_batu` | `ogre_gunung_1..3` | (160,41) | `gua_batu` |

Kemajuan Hutan Lebat tetap di `state.hutan`; peta lain di `state.trials: {"gua_goblin": {"wave","kills"}, "gunung_batu": {...}}`
(hanya diubah server; kunci lain / nilai di luar rentang ditolak `422`). `kills` naik tiap kemenangan atas musuh biasa di peta itu
sampai kebutuhan tahap; bos dilawan lewat `POST /v1/battle/start {"enemy":"<bos tahap ini>"}` dalam 20 petak dari singgasana.
Pemain lama yang sudah pernah sampai ke peta sesudahnya (`state.visited`) dianggap lulus ujian peta sebelumnya.

Sejak v0.49.0 pertarungan di `hutan_lebat` (`POST /v1/battle/start`, musuh biasa maupun bos) baru boleh setelah pemain bicara dengan Kapten Rimba:
sebelum itu `422`. Pemain yang sudah punya kemajuan (`wave > 0` atau `kills > 0`) dianggap sudah diarahkan.

### Cerita utama The Last Dragon (v0.67.0)

`state.story` = langkah cerita yang sedang dijalani (0..12, 12 = tamat), hanya diubah server (lihat
docs/GAME_DESIGN.md, "Penerapan di game").

- `GET /v1/story` -> `{"story": {"step", "total", "done", "current": {...langkah...}}, "steps": [...]}`.
- `POST /v1/story/talk` `{"npc": "kepala_suku" | "penjaga_hutan" | "batu_sihir" | "orc_tua"}` -> Player. Langkah
  sekarang harus bertipe bicara dengan NPC/benda itu dan posisi tersimpan pemain harus di dekatnya; hadiah langkah
  masuk ransel (bila ransel penuh: 422, tidak ada yang berubah). Salah NPC / bukan waktunya / terlalu jauh: 422.
- Langkah lain maju sendiri: arahan Kapten Rimba (`POST /v1/hutan/brief`), ujian wilayah tuntas, dan menang melawan
  bos cerita (`log` pertarungan memuat kalimat ceritanya).
- `POST /v1/battle/start` `{"boss": true}` di singgasana Aldragor/Malzareth sebelum atau sesudah langkahnya: 422.
  Pertarungan Malzareth punya `battle.phase` (1..3).

### `POST /v1/hutan/brief` (v0.49.0)

Bicara dengan Kapten Rimba di kem hutan. Pemain harus ada di `perbatasan` dalam 8 petak dari Kapten (23,4), kalau tidak `422`.
Server mengisi `state.hutan.briefed = true` dan memberi barang khusus `radar_musuh` (Radar Musuh, jenis `special`, tidak dijual; klien memakainya
untuk menampilkan titik musuh di hutan). Aman diulang (radar yang hilang diberikan lagi, selain itu tidak berubah). `422` bila ransel penuh.
`409` saat bertarung. Membalas `Player`.

## Patch isi game (v0.47.3)

Tanpa autentikasi dan tanpa gerbang versi (dipasang sebelum `/v1/*` lain). Pemuat di klien memakainya
saat aplikasi dibuka. Rincian: [PATCH.md](PATCH.md).

- `GET /v1/patch?apk=0.47.3` -> `{"id","sha256","size","version","min_apk","built","url"}`.
  Objek kosong `{}` bila tidak ada patch, atau versi APK di luar `min_apk..version`.
- `GET /v1/patch/{id}.pck` -> berkas patch (`application/octet-stream`, di-cache lama; id berubah tiap build).
- Folder patch: env `GAME_PATCH_DIR` (bawaan `patches`) berisi `latest.json` dan `<id>.pck`.


## Pendamping: HP dan penyembuhan

- Data pemain dapat memuat `state.ally_hp`, berupa objek dari ID pahlawan pendamping ke HP saat ini (0..30). Jika properti tidak ada pada akun lama, klien harus menganggap pendamping sehat dengan HP 30.
- Serangan musuh ketiga dalam siklus serangan diarahkan ke pendamping sehat pertama dalam party. Pendamping dengan HP 0 tidak menyerang lagi.
- `POST /v1/allies/heal` menerima JSON `{"hero":"ksatria"}`. Satu ramuan `ramuan` memulihkan 15 HP, termasuk menghidupkan pendamping yang HP-nya 0. Endpoint ditolak saat pertarungan berlangsung, jika target bukan anggota party, jika HP penuh, atau jika ramuan tidak tersedia.
- Respons sukses adalah objek pemain terbaru, termasuk HP pendamping dan inventaris yang sudah dikurangi satu ramuan.

## AI hybrid musuh, peran pendamping, formasi, dan adaptive difficulty (v0.78.0)

Semua dihitung server (`internal/game/ai.go`, `party.go`, `boss.go`, `adapt.go`); klien hanya menampilkan. Semua
kunci baru **opsional** (`omitempty`): klien lama mengabaikannya, data pemain dan pertarungan lama tetap sah.

**Respons pertarungan (`battle`)** mendapat kunci baru:

| Kunci | Isi |
|-------|-----|
| `ai_profile` | profil perilaku musuh: `goblin`, `orc`, `serigala`, `ular`, `babi`, `kelelawar`, `belalang`, `golem`, `naga`, `malzareth` (kosong = biasa) |
| `ai_state` | keadaan FSM musuh: `approach`, `windup`, `recover`, `retreat` |
| `enemy_intent` | taktik serangan musuh berikutnya, untuk ancang-ancang di klien: `heavy`, `quick`, `ambush`, `area`, `ranged`, `special`, `retreat` (kosong = biasa) |
| `enemy_guard_ms` | sisa waktu musuh bertahan setelah mundur (kerusakan yang diterimanya separuh) |
| `adapt` | faktor adaptive difficulty pertarungan ini dalam permil (900..1150); kosong = netral |

**Event (`events[]`)** mendapat kunci `tactic` dan jenis baru:

| Event | Arti |
|-------|------|
| `who:"enemy"`, `tactic:"heavy"/"quick"/"ambush"/"area"/"ranged"` | serangan musuh memakai taktik itu (`area`: pendamping sehat dan 3 prajurit terdepan ikut terkena 50%) |
| `who:"enemy"`, `kind:"retreat"` | musuh mundur bertahan (sekali per pertarungan, bukan bos) |
| `who:"enemy"`, `kind:"phase"`, `skill:"Fase N"`, `tactic:"phaseN"` | bos masuk fase baru (HP di bawah 2/3 dan 1/3) |
| `who:"ally"`, `kind:"heal"`, `hero:"penyihir"`, `heal:N`, `skill:<id>` | Penyihir menyembuhkan pendamping `<id>` (kosong = pemain) |
| `who:"ally"`, `kind:"attack"`, `tactic:<peran>` | serangan pendamping dengan perannya: `tank`, `heavy`, `ranged`, `quick`, `magic` |

**Peran pendamping** (tetap, per id pahlawan): `ksatria` tank (memancing serangan, menahan kerusakan), `pendekar_kapak`
heavy, `pemanah` ranged (unggul lawan musuh lincah/terbang, jarang diincar), `pendekar_tombak` quick (mendorong jadwal
serangan musuh mundur sedikit), `penyihir` magic (menembus separuh pertahanan, menyembuhkan kawan di bawah 50% HP).
Daftarnya juga di `GET /v1/progress` (`roles`).

### `POST /v1/soldiers/formation`  (login)

Body: `{"formation": "perisai"}`. Pilihan (juga di `GET /v1/progress`, kunci `formations`):

| id | Nama | Efek |
|----|------|------|
| `""` | Barisan | seimbang (bawaan; akun lama) |
| `perisai` | Dinding Perisai | kerusakan diterima -30%, serangan -20% |
| `tombak` | Formasi Tombak | serangan +25%, kerusakan diterima +15% |
| `pemanah` | Formasi Pemanah | jarang diincar (1 dari 3 serangan), serangan -10% |
| `lingkaran` | Lingkaran | mengepung pemain, kerusakan diterima -10%, serangan -20% |
| `serbu` | Serbuan | serbuan pembuka x2, kerusakan diterima +15% |

Membalas `Player` (`state.formation`). `422` bila formasi tidak dikenal, `409` saat bertarung, `401` tanpa token.

### Adaptive difficulty

`state.adapt` (opsional) = `{"factor": 1050, "recent": "EEWEE"}`. Setelah tiap pertarungan melawan musuh biasa server
mencatat hasilnya (`E` menang dengan HP >= 70%, `W` menang, `L` pingsan, `F` kabur; 8 terakhir). Mulai pertarungan ke-5:
menang mudah >= 75% tanpa kalah -> +10 permil; kalah > 50% -> -20 permil; selain itu kembali pelan ke 1000. Faktor
selalu 900..1150 dan hanya mengubah **HP dan serangan musuh biasa**. Hadiah (XP, emas, jarahan) tidak pernah berubah;
bos, musuh raid, dan musuh sasaran cerita tidak disesuaikan. Kabur tidak menurunkan kesulitan (supaya tidak bisa
dipakai melemahkan musuh dengan gratis). Klien tidak bisa mengubah `state.adapt` (simpan hanya menerapkan posisi).

## Platform multi-game (v0.84.0)

Katalog game unduhan dan progres per game: lihat [API_DOCUMENTATION.md](API_DOCUMENTATION.md).
