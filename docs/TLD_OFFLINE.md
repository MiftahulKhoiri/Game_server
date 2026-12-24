# The Last Dragon offline (adventure 2.0.0) — rancangan & kontrak

Tujuan: seluruh The Last Dragon bisa dimainkan tanpa internet, tanpa memasang APK baru (cukup paket). Aturan permainan sama
persis dengan server Go. Progres di HP adalah yang utama, dicadangkan ke server saat tersambung.

## Bentuk
- **Mesin lokal** `client/games/adventure/scripts/lokal/`: terjemahan GDScript dari `internal/game` + penangan
  `internal/api` yang dipakai game (bukan akun/katalog). `mesin.gd` (RefCounted):
  `func siapkan(player: Dictionary, battle: Variant, opsi := {})`, `func panggil(metode: String, jalur: String, isi: Variant) -> Dictionary`
  (`{status, data}` sama bentuk & pesan galat dengan server), `func ekspor() -> Dictionary` (`{player, battle, waktu}`),
  `var acak` (antarmuka `intn(n)`, bisa diganti deret tetap untuk uji), `var jam: Callable` (waktu epoch, bisa dipalsukan).
- **Sambungan** `client/games/adventure/scripts/lokal/sambung.gd` + skrip turunan `res://scripts/api.gd` di dalam paket: saat game
  dibuka, skrip game memakai `Sambung.api()` yang dijawab mesin. Autoload Api TIDAK diganti, jadi launcher tidak terpengaruh.
  Panggilan akun/katalog tetap ke server.
- **Simpanan**: berkas lokal tulis-atomik + cadangan `.bak`, per akun (dan satu "tamu" bila belum pernah masuk). Sinkron memakai
  `GameManager.api.progress_get/put` ke slot terpisah `/v1/games/the_last_dragon/progress` dengan cek pemilik dan revisi. Server
  menolak id `adventure` di jalur itu karena `players.state` adalah progres 1.x. `GameManager.save_progress` tidak dipakai: satu
  berkas untuk semua akun dan menimpa server tanpa cek konflik. Data di atas 60 KiB dikirim gzip (terbesar terukur 27 KiB).
- **Pindahan pertama**: bila belum ada simpanan lokal maupun cadangan progres, dan server terjangkau serta sudah masuk → ambil
  `GET /v1/players/me` dan jadikan awal (`/v1/battle` tidak dipanggil karena memajukan pertarungan di server). Data server lama TIDAK diubah/dihapus. Bila punya akun tetapi server tidak
  terjangkau: beri tahu jelas, tawarkan coba lagi atau main dulu; bila nanti ditemukan progres server lama, pemain yang MEMILIH
  mana yang dipakai (tampilkan level/emas/hari), yang tidak dipilih tetap disimpan sebagai arsip. Tidak pernah menimpa diam-diam.
- **Dua HP**: bila progres server lebih baru dari cabang yang lain, tanyakan juga seperti di atas.
- **Hanya daring**: tukar barang antarpemain, teman, daftar pemain terbaru, perangkat masuk/sandi. Tukar barang bekerja pada data server
  lama, jadi dinonaktifkan dengan penjelasan yang ramah (belum pernah dipakai; 0 tukar di server).

## Aturan kerja
- Repo `/home/claude/kerja/Game_server`; jangan commit/push/stash/reset/checkout. Jangan menghapus berkas lama.
- Godot `/home/claude/tools/Godot_v4.7.2-stable_linux.x86_64`; uji Go `go test ./...`. Jangan menyentuh Pi 5/STB atau data pemain asli.
- GDScript TAB, tanpa `class_name`. Hemat kuota: ringkas keluaran, jangan baca ulang berkas besar.
