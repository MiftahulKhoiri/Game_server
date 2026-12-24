# Daftar tempat (DUNIA → INTI)

**Status: id FINAL** (posisi dirapikan mesin saat dibangun; pakai `pos_tempat(id)`, jangan menulis angka).

Aturan main:
- id tempat = kunci `jalur.json`; warga bawaan memakai **id tempatnya** (`interaksi("npc", "rumah_lastri")`, `atur_tanda("rumah_lastri","!")`, `bicara("rumah_lastri", true)`).
- Tokoh tambahanmu (`raka`, `naya`, `bima`, …) memakai id yang kamu beri di `tambah_tokoh`. Bila idnya sama dengan warga bawaan, warga itu diganti.
- `tambah_barang(uid, {jenis, tempat|pos, label})`: `foto` → `interaksi("foto", uid)` (AKSI atau KAMERA), `rahasia` → `interaksi("rahasia", uid)`, lainnya → `interaksi("barang", uid)`. Beberapa barang di satu tempat otomatis disebar 3–6 m di titik yang bisa dijejak.
- `tempat_masuk(id)` saat pemain ≤ 14 m dari titik tempat (juga setelah `pindah(id)`).

Lain-lain: `interaksi("keluar", "ojek")` = naik ojek/perahu cepat (tampilkan pilihan, lalu `pindah(id)`). Tombol FOTO: `interaksi("foto", uid)` bila ada barang foto ≤ 7 m, selain itu `interaksi("foto", "")`.
Fungsi tambahan: `atur_gaya({baju, sepeda})`, `atur_jam(jam)`, `atur_hujan(0..1)`, `atur_suara(0..1)`, `gerak_tokoh(id, "lambai"|"tunjuk"|"bicara", detik)`, `jarak_tujuan()`, `punya_sepeda_baru(bool)`, `ada_tempat/ada_tokoh/ada_barang(id)`; `atur_tujuan` menerima Vector3, id, atau null.

## Model tokoh (`model` di `tambah_tokoh`)
| Remaja (seragam SMP) | Guru | Warga |
|---|---|---|
| `putra`, `putri`, `putri_kerudung`, `raka`, `naya`, `bima` | `guru_putra` (pak guru), `guru_putri` (bu guru, berkerudung) | bapak: `bapak`, `bapak_b` (peci, tua = **kakek**), `bapak_c`; ibu: `ibu` (kerudung), `ibu_b`; `nenek`; `pemuda`; pedagang `bu_pasar`, `bu_sayur`; `petani`, `petani_b`; `tukang`, `tukang_b`; `mandor`, `mandor_b`; `penjaga`; `petugas`; anak: `anak_a`, `anak_b`, `anak_c` |

"Inti" = dekat titik mulai, nyaman dijalani kaki. "Jauh" = sepeda atau ojek/perahu cepat (`pindah(id)`).

## desa — Desa Sukajati (mulai di `garasi`)
| id | Nama | Warga bawaan (model) | Letak |
|---|---|---|---|
| garasi | Markas Tim Jejak | – (tempat Raka/Naya) | inti |
| kelontong | Toko Kelontong Pak Darmo | Pak Darmo (bapak) | inti |
| rumah_ratna | Rumah Bu Ratna | Bu Ratna (ibu) | inti |
| toko_sayur | Toko Sayur Bu Sari | Bu Sari (bu_sayur) | inti |
| depot_air | Depot Air Tirta Lereng | Mas Dimas (pemuda) | inti |
| rumah_harjo | Rumah Pak Harjo | Pak Harjo (bapak_b) | inti |
| pasar | Pasar Sukajati | Bu Tini (bu_pasar) | inti |
| toko_bangunan | Toko Bangunan Batu Kuat | Pak Yusuf (bapak_c) | inti |
| rumah_lastri | Rumah Mbah Lastri | Mbah Lastri (nenek) | inti |
| sekolah | SMP Negeri Sukajati | Pak Guru Hadi (guru_putra) | inti |
| masjid | Masjid Nurul Falah | Pak Haji Mansur (bapak_b) | inti |
| lapangan | Lapangan Sekarwangi | – (anak bermain bola) | inti |
| kandang | Kandang Pak Warso | Pak Warso (petani) | inti |
| proyek_bagas | Proyek Rumah Mas Bagas | Mandor Joko (mandor_b) | inti |
| sawah | Sawah Terasering | Pak Darsa (petani_b) | inti |
| telaga | Telaga Sukajati | Paman Dul (tukang_b) | inti |
| padang | Padang Rumput | Ucup (anak_b) | inti |
| jembatan | Jembatan Sungai | – | inti |
| jembatan_gantung | Jembatan Gantung | – | inti |
| pom | Pom Sukajati | Mas Rio (petugas) | jauh |
| gudang | Gudang Lumbung Raya | Pak Slamet (penjaga) | jauh |
| bata_gito | Pembakaran Bata Pak Gito | Pak Gito (tukang) | jauh |
| gergaji | Penggergajian Rimba Rapi | Pak Tono (tukang_b) | jauh |
| kebun_apel | Kebun Apel Lereng Biru | Pak Wayan (petani) | jauh |
| kebun_sayur | Kebun Sayur Pak Wiryo | Pak Wiryo (petani_b) | jauh |
| warung_puncak | Warung Puncak | Bu Lilis (ibu_b) | jauh |
| proyek_asih | Proyek Rumah Bu Asih | Mandor Budi (mandor) | jauh |

## pantai — Teluk Biru (mulai di `garasi`)
| id | Nama | Warga bawaan (model) | Letak |
|---|---|---|---|
| garasi | Markas Tim Jejak | – | inti |
| kelontong_pesisir | Toko Kelontong Pak Hasan | Pak Hasan (bapak) | inti |
| masjid | Masjid Al Bahri | Pak Haji Umar (bapak_b) | inti |
| sekolah | SMP Negeri Teluk Biru | Bu Guru Maya (guru_putri) | inti |
| toko_alat | Toko Alat Laut Jangkar | Koh Lim (bapak_c) | inti |
| pasar_ikan | Pasar Ikan Segara | Bu Marni (bu_pasar) | inti |
| rumah_nelayan | Rumah Bang Jali | Bang Jali (bapak_b) | inti |
| tpi | TPI Mina Rahayu | Pak Rusdi (penjaga) | inti |
| dermaga | Dermaga Nelayan (perahu cepat) | Bang Togar (pemuda) | inti |
| dermaga_timur | Dermaga Timur | – | inti |
| pantai_pasir | Pantai Pasir Putih | Sasa (anak_c) | inti |
| muara | Muara Bakau | – | inti |
| tambak_garam | Tambak Garam Pak Karto | Pak Karto (petani) | inti |
| pom | Pom Pesisir | Mbak Wulan (petugas) | inti |
| pelabuhan | Pelabuhan Teluk Biru | Pak Samudra (mandor) | jauh |
| gudang_laut | Gudang Dingin Samudra | Pak Sakti (mandor_b) | jauh |
| koperasi | Koperasi Garam Rakyat | Bu Endah (ibu) | jauh |
| mercusuar | Mercusuar Tanjung Camar | Pak Darma (bapak_b) | jauh (perahu) |
| lapangan | Lapangan Pantai | – (anak bermain bola) | jauh |
| rm_laut | Rumah Makan Bu Tirta | Bu Tirta (ibu_b) | jauh |
| rumput_laut | Jemuran Rumput Laut Bu Wati | Bu Wati (bu_sayur) | jauh |
| rumah_ningsih | Rumah Bu Ningsih | Bu Ningsih (ibu) | jauh |
| kebun_kelapa | Kebun Kelapa Nyiur Indah | Pak Nyoman (petani_b) | jauh |
| warung_bukit | Warung Pandang Laut | Mbok Sri (nenek) | jauh |
| proyek_villa | Proyek Penginapan Bukit Biru | Mandor Agus (mandor) | jauh |

## kota — Kota Tunas (mulai di `garasi`)
| id | Nama | Warga bawaan (model) | Letak |
|---|---|---|---|
| garasi | Markas Tim Jejak | – | inti |
| swalayan | Swalayan Serba Ada | Mbak Dewi (ibu) | inti |
| elektronik | Toko Elektronik Cahaya | Koh Afung (bapak_c) | inti |
| taman | Taman Merdeka | Pak Jaya (tukang_b) | inti |
| taman_main | Taman Bermain | Nek Ijah (nenek) | inti |
| masjid | Masjid Raya An Nur | Pak Haji Salim (bapak_b) | inti |
| apotek | Apotek Sehat Selalu | Bu Apoteker Sinta (ibu) | inti |
| kantor_paket | Kantor Paket Kilat | Mas Bayu (pemuda) | inti |
| kelontong_kota | Toko Kelontong Pak Eko | Pak Eko (bapak_b) | inti |
| rusun | Rumah Susun Harapan | Pak RT Dodi (bapak_c) | inti |
| halte | Halte Jalan Merdeka | – | inti |
| pasar_induk | Pasar Induk Sumber Pangan | Bu Haji Rohmah (bu_sayur) | inti |
| sekolah_kota | SMP Tunas Kota | Bu Guru Lina (guru_putri) | inti |
| rm_kota | Rumah Makan Selera Kota | Uda Zul (bapak_b) | inti |
| bangunan_kota | Toko Bangunan Jaya Kota | Pak Rudi (bapak) | inti |
| mebel | Mebel Jati Makmur | Pak Broto (tukang_b) | inti |
| rumah_griya1 | Rumah Keluarga Wijaya | Bu Wijaya (ibu_b) | jauh |
| rumah_griya2 | Rumah Kakek Surya | Kakek Surya (bapak) | jauh |
| pom | Pom Kota Tunas | Mbak Rini (petugas) | jauh |
| terminal_sayur | Terminal Sayur Lestari | Pak Tarno (petani) | jauh |
| proyek_ruko | Proyek Ruko Baru | Mandor Hadi (mandor_b) | jauh |
| gudang_kota | Gudang Kota Sentosa | Pak Somad (penjaga) | jauh |
| pabrik_minuman | Pabrik Minuman Sari Segar | Pak Gunawan (mandor) | jauh |
