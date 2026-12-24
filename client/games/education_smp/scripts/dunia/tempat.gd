extends RefCounted
## Daftar tempat tiap peta untuk Petualangan Hidup SMP: nama baru, warga bawaan, dan tempat tambahan di luar peta/<id>/jalur.json.
## Kunci tempat lama = kunci `tempat` / `umum` di jalur.json. Daftar untuk penulis misi: TEMPAT.md.

const NAMA := {"desa": "Desa Sukajati", "pantai": "Teluk Biru", "kota": "Kota Tunas"}

# pusat area inti pejalan kaki (x, z) dan jari-jari (m)
const INTI := {"desa": [-120.0, 200.0, 190.0], "pantai": [40.0, 110.0, 180.0], "kota": [0.0, 0.0, 260.0]}

# ganti nama / warga untuk tempat yang sudah ada di peta
const UBAH := {
	"desa": {
		"garasi": {"nama": "Markas Tim Jejak", "npc": "", "npc_nama": ""},
		"pom": {"nama": "Pom Sukajati", "npc_nama": "Mas Rio"},
		"sekolah": {"nama": "SMP Negeri Sukajati", "npc": "guru_putra", "npc_nama": "Pak Guru Hadi"},
		"masjid": {"npc": "bapak_b", "npc_nama": "Pak Haji Mansur"},
		"lapangan": {"npc": "", "npc_nama": ""},
		"kandang": {"npc": "petani", "npc_nama": "Pak Warso"},
	},
	"pantai": {
		"garasi": {"nama": "Markas Tim Jejak", "npc": "", "npc_nama": ""},
		"pom": {"nama": "Pom Pesisir"},
		"sekolah": {"nama": "SMP Negeri Teluk Biru", "npc": "guru_putri", "npc_nama": "Bu Guru Maya"},
		"masjid": {"npc": "bapak_b", "npc_nama": "Pak Haji Umar"},
		"lapangan": {"npc": "", "npc_nama": ""},
	},
	"kota": {
		"garasi": {"nama": "Markas Tim Jejak", "npc": "", "npc_nama": ""},
		"pom": {"nama": "Pom Kota Tunas"},
		"sekolah_kota": {"nama": "SMP Tunas Kota", "npc": "guru_putri"},
		"masjid": {"npc": "bapak_b", "npc_nama": "Pak Haji Salim"},
		"pasar_induk": {"npc": "bu_sayur"},
		"taman": {"npc": "tukang_b", "npc_nama": "Pak Jaya"},
	},
}

# tempat tambahan: pos [x, z] = titik kasar, dirapikan ke titik berpijak saat dibangun
const TAMBAH := {
	"desa": {
		"sawah": {"nama": "Sawah Terasering", "jenis": "sawah", "pos": [-58, 62], "hadap": 180, "npc": "petani_b", "npc_nama": "Pak Darsa"},
		"telaga": {"nama": "Telaga Sukajati", "jenis": "telaga", "pos": [12, 78], "hadap": 100, "npc": "tukang_b", "npc_nama": "Paman Dul"},
		"padang": {"nama": "Padang Rumput", "jenis": "padang", "pos": [-22, 150], "npc": "anak_b", "npc_nama": "Ucup"},
		"jembatan": {"nama": "Jembatan Sungai", "jenis": "jembatan", "y": 9.0, "pos": [66, 235.2], "npc": "", "npc_nama": ""},
		"jembatan_gantung": {"nama": "Jembatan Gantung", "jenis": "jembatan", "pos": [64, 164], "hadap": -90, "npc": "", "npc_nama": ""},
	},
	"pantai": {
		"dermaga": {"nama": "Dermaga Nelayan", "jenis": "dermaga", "pos": [36, 176], "npc": "pemuda", "npc_nama": "Bang Togar"},
		"dermaga_timur": {"nama": "Dermaga Timur", "jenis": "dermaga", "pos": [105, 169], "npc": "", "npc_nama": ""},
		"pantai_pasir": {"nama": "Pantai Pasir Putih", "jenis": "pantai", "pos": [-58, 140], "npc": "anak_c", "npc_nama": "Sasa"},
		"muara": {"nama": "Muara Bakau", "jenis": "muara", "pos": [-88, 118], "npc": "", "npc_nama": ""},
	},
	"kota": {
		"taman_main": {"nama": "Taman Bermain", "jenis": "taman", "pos": [4, -28], "npc": "nenek", "npc_nama": "Nek Ijah"},
		"halte": {"nama": "Halte Jalan Merdeka", "jenis": "halte", "pos": [94, 122], "hadap": 90, "npc": "", "npc_nama": ""},
	},
}

# titik ojek / perahu cepat: pindah(id_tempat) di dunia_main.gd dipakai untuk semuanya
const OJEK := {"desa": "garasi", "pantai": "dermaga", "kota": "halte"}

# papan nama baru di depan papan asli yang terpotong atap atau salah tulis: [letak, arah hadap (x, z), lebar, lapisan atlas, nomor kotak]
const PAPAN := {
	"desa": [[Vector3(-106.72, 9.05, 186.99), Vector2(-0.99714, 0.07558), 5.6, 80, 10], [Vector3(-276.14, 10.92, 220.86), Vector2(0.51073, -0.85974), 7.4, 15, 14]],
	"pantai": [[Vector3(78.75, 6.62, 102.72), Vector2(0.25706, 0.96639), 5.6, 17, 10], [Vector3(29.04, 8.37, 106.10), Vector2(-0.0664, 0.99779), 7.4, 16, 14]],
	"kota": [[Vector3(-20.0, 9.48, 173.03), Vector2(0.0, -1.0), 7.4, 18, 14], [Vector3(-193.40, 8.40, 76.0), Vector2(1.0, 0.0), 6.4, 19, 13]],
}
