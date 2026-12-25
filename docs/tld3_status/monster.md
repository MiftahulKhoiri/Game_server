# MONSTER — status (diperbarui 24 Des 12:16)
Bahan antara: /home/claude/kerja/bahan/monster (= tautan /tmp/monster). Model AI (bisa diunduh ulang, gen/../dl.py): /tmp/monster_hf. venv: /tmp/venv
Cara: gambar konsep FLUX.2-klein-4B (Apache-2.0) + gambar→3D TRELLIS-image-large (MIT) + DINOv2-reg (Apache-2.0), semua DIJALANKAN SENDIRI di CPU (AMX-BF16), tanpa layanan luar.
 1. `bash gen/antre.sh` : konsep/<nama>_<benih>.png dari gen/semua.txt (lanjut sendiri dari yang belum ada; tiap gambar lewat flock)
 2. `gen/tri.py nama=gambar.png` : tri/<nama>.npz (jala + warna + gaussian)
 3. (berikutnya) olah.py bpy: rapikan, UV, panggang, rangka, gerak -> client/games/adventure/assets/monster/<nama>.glb ; scripts/visual/monster.gd
Selesai: konsep naga, goblin. Sedang: konsep lain. 
## 13:10
- SATU perintah lanjutkan produksi: `(setsid bash /tmp/monster/gen/jalan.sh >/dev/null 2>&1 &)` (melewati yang jadi; daftar gen/semua.txt; log gen/hasil3d.log, gen/hasil.log)
- Alat (repo tools/tld_aset/monster): tri.py -> sketsa.py (tandai sendi di sendi.py) -> olah.py (jala ringan+panggang) -> rangka.py (rangka+klip+glb) -> pasang.py (tekstur) -> resep di scripts/visual/monster.gd ; foto: /tmp/monster/foto.sh + lihat.gd
- Selesai penuh: ular (6 kulit). Kait Models.create sudah dipasang KARAKTER. Pi 5 diukur: ±3 jam/model, tidak dipakai.
## 18:15
- Selesai penuh (di assets/monster, resep di monster.gd): ular x6, rubah/babi/serigala/beruang_tulang (tulang.py, tengkorak pindaian museum CC0), belalang (pindaian CC0). Senjata alat_*.glb jadi (alat.py), belum dipasang.
- Kulit varian: cat.py + KULIT di sendi.py (gaya lava/batu/bayangan/kutuk); hasil olah/kulit/. Alur per model baru: sketsa.py -> SENDI & KULIT -> olah.py -> cat.py -> rangka.py -> pasang.py -> DAFTAR.
- Sedang: goblin (tri tahap jala), lalu antrean gen/semua.txt.
## 25 Des 01:20
- tri.py: ekstraksi jala kini hemat memori (2,2 GB, dulu >4 GB lalu mati). goblin.npz JADI (tri/goblin.npz). Naga = konsep/naga_11.png (empat kaki, sayap merah), tahap bentuk berjalan.
- olah.py kini: titik luar (64 pandangan) + isi padat (TUTUP=3, jala TRELLIS berdinding ganda) + warna dari gambar gaussian (lukis.c). Panggang goblin SEDANG antre di kunci berat.
- Setelah olah goblin: python3 cat.py goblin; rangka.py goblin; pasang.py goblin; tambah DAFTAR; foto.sh
- semua.txt dipangkas 15: naga serigala orc babi beruang malzareth prajurit_kutukan iblis_lava ogre_rawa kelelawar tikus orc_batu kancil ayam rubah. Varian lain = dasar + kulit + proporsi + alat.
- Semua proses >1 GB wajib lewat flock; jangan menyelonong.
## 25 Des 06:10
- MASUK GAME: goblin (4 jala, 7 kulit, alat: golok/tombak/kapak/pentung/palu, helm, mahkota, pauldron), naga (3 jala: naga, naga_berat, naga_ramping; 5 kulit), ular, *_tulang, belalang. Foto arena: arena.sh/arena.gd -> /tmp/bukti_tld3/monster/
- rangka.py punya "proporsi" (varian bentuk) & "mulut" (potong bibir + rongga + gigi). cat.py: gaya lava/batu/bayangan/kutuk + selaput.
- SENDI model berikut: lihat sketsa. Antrean jalan.sh: serigala laten -> dst.
- 06:25: naga dipoles (mata 3D celah, sisik, retakan kutuk halus), kerangka (golem_kerikil) selesai. serigala.npz jadi -> olah berikutnya. Antrean sisa: orc babi beruang kelelawar tikus kancil ayam iblis_lava. Varian: rubah<-serigala, orc_batu/orc_*<-orc, ogre<-raja goblin/orc. Malzareth & prajurit_kutukan = badan KARAKTER.
- 06:55: serigala x7 & rubah x4 masuk game. Berikut: orc (tunggu tri), dst.
- 10:50 (25 Des): ogre_rawa, golem_lava, iblis_bayangan jadi (varian goblin). Lava ditipiskan, bulu searah, mulut bergradasi. Tersisa: orc_* (orc_gua, orc_penjaga, orc_buas, orc_penyerbu, orc_kegelapan), ogre_batu + orc_batu_lava, kepala_goblin_1..3, raja_goblin(Panglima), babi_*, beruang_*, kelelawar_* x3, tikus, kancil, anak_ayam, iblis_biru, prajurit_kutukan/malzareth (KARAKTER).
- 11:50: orc x5, orc_batu (ogre_batu, kepala_goblin_1-3, raja_goblin, orc_batu_lava) jadi; uji e2e disesuaikan; _flash_rig jadi kilat tepi. Sisa 3D: babi beruang kelelawar tikus kancil ayam.
