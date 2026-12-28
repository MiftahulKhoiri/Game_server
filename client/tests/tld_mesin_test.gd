extends SceneTree
## Uji pembanding mesin lokal The Last Dragon: memutar rekaman server Go asli (tools/tld_banding) dan membandingkan
## status, jawaban, undian acak, versi, state, dan pertarungan setelah SETIAP permintaan.
## Pakai: scripts/tld-lokal-test.sh, atau  godot --headless --path client -s res://tests/tld_mesin_test.gd -- rekaman.jsonl

const Mesin = preload("res://games/the_last_dragon_2/scripts/lokal/mesin.gd")
const Bentuk = preload("res://games/the_last_dragon_2/scripts/lokal/bentuk.gd")
const Gerak = preload("res://games/the_last_dragon_2/scripts/lokal/gerak.gd")
const MAKS_TAMPIL := 15


## Deret acak dari rekaman: [n, hasil, n, hasil, ...].
class Pita extends RefCounted:
	var a := []
	var i := 0
	var salah := ""

	func intn(n: int) -> int:
		if i + 1 >= a.size():
			salah = "undian kelebihan: intn(%d)" % n
			return 0
		if int(a[i]) != n:
			salah = "undian ke-%d: intn(%d), server intn(%d)" % [i / 2, n, int(a[i])]
		i += 2
		return int(a[i - 1])


var _selisih := 0


func _init() -> void:
	var jalur := OS.get_cmdline_user_args()
	if jalur.is_empty():
		print("HASIL: GAGAL (rekaman tidak diberikan)")
		quit(1)
		return
	var total := 0
	for berkas: String in jalur:
		total += _putar(berkas)
	print("HASIL: %s (%d permintaan, %d selisih)" % ["LULUS" if _selisih == 0 and total > 0 else "GAGAL", total, _selisih])
	quit(0 if _selisih == 0 and total > 0 else 1)


func _putar(berkas: String) -> int:
	var f := FileAccess.open(berkas, FileAccess.READ)
	if f == null:
		print("rekaman tidak terbaca: ", berkas)
		_selisih += 1
		return 0
	var pita := Pita.new()
	var jam := [0.0]
	var m: RefCounted = null
	var st: Variant = null
	var bt: Variant = null
	var adegan := ""
	var n := 0
	var waktu := {}  # jalur -> [us]
	var semua := PackedInt64Array()
	var ambang := PackedInt64Array()  # permintaan gerak tepat di ambang batas kecepatan (dihitung cara server)
	var baris := 0
	while not f.eof_reached():
		var teks := f.get_line()
		baris += 1
		if teks == "":
			continue
		var r: Dictionary = JSON.parse_string(teks)
		if r.has("catat"):
			adegan = r.catat
			continue
		jam[0] = float(r.t) / 1000.0
		if r.has("set"):
			m = Mesin.new()
			m.jam = func() -> float: return jam[0]
			m.acak = pita
			if not m.siapkan(r["set"].player, r["set"].battle, {"ketat": true}):
				_catat(baris, adegan, "siapkan gagal")
				return n
			st = Bentuk.bulatkan(r["set"].player.state)
			bt = Bentuk.bulatkan(r["set"].battle)
			continue
		n += 1
		pita.a = r.get("a", [])
		pita.i = 0
		pita.salah = ""
		var isi: Variant = r.get("b")
		# Badan `null` (JSON) dan badan kosong tidak terbedakan di Godot; di klien null = kosong.
		if r.has("b") and isi == null:
			continue
		var teliti: int = Gerak.hitung_teliti
		var t := Time.get_ticks_usec()
		var j: Dictionary = m.panggil(r.m, r.p, isi)
		t = Time.get_ticks_usec() - t
		if Gerak.hitung_teliti > teliti:
			ambang.append(t)
		else:
			semua.append(t)
		var kunci: String = r.m + " " + str(r.p).get_slice("?", 0)
		if not waktu.has(kunci):
			waktu[kunci] = PackedInt64Array()
		if Gerak.hitung_teliti == teliti:
			waktu[kunci].append(t)
		if r.has("st"):
			st = Bentuk.bulatkan(r.st)
		if r.has("bt"):
			bt = Bentuk.bulatkan(r.bt)
		var apa := "%s %s %s" % [r.m, r.p, JSON.stringify(isi).left(160)]
		if pita.salah == "" and pita.i != pita.a.size():
			pita.salah = "undian kurang: %d dari %d" % [pita.i / 2, pita.a.size() / 2]
		var b := pita.salah
		if b == "" and int(r.s) != j.status:
			b = "status %d, server %d; %s | %s" % [j.status, int(r.s), str(j.data).left(200), str(r.r).left(200)]
		if b == "" and str(r.p).begins_with("/v1/world?"):
			_urutkan(j.data)
			_urutkan(r.r)
		if b == "":
			b = _beda(j.data, r.r, "jawaban")
		var e: Dictionary = m.ekspor()
		if b == "":
			b = _beda(e.player.state, st, "state")
		if b == "":
			b = _beda(e.battle, bt, "battle")
		if b == "" and int(r.v) != e.player.version:
			b = "versi %d, server %d" % [e.player.version, int(r.v)]
		if b != "":
			_catat(baris, adegan, apa + "\n      " + b)
	semua.sort()
	print("== ", berkas.get_file(), ": ", n, " permintaan")
	_waktu("semua", semua)
	_waktu("tepat di ambang batas gerak", ambang)
	var parah := []
	for k: String in waktu:
		var w: PackedInt64Array = waktu[k]
		w.sort()
		parah.append([w[-1], k, w[w.size() / 2]])
	parah.sort_custom(func(a: Array, c: Array) -> bool: return a[0] > c[0])
	for p: Array in parah.slice(0, 6):
		print("      %-28s terburuk %.2f ms, tengah %.2f ms" % [p[1], p[0] / 1000.0, p[2] / 1000.0])
	return n


func _waktu(apa: String, w: PackedInt64Array) -> void:
	if w.is_empty():
		return
	w.sort()
	var n := w.size()
	print("  ok  waktu panggil() %s (%dx): tengah %.2f ms, 99%% %.2f ms, terburuk %.2f ms" % [apa, n, w[n / 2] / 1000.0, w[n * 99 / 100] / 1000.0, w[-1] / 1000.0])


func _catat(baris: int, adegan: String, apa: String) -> void:
	_selisih += 1
	if _selisih <= MAKS_TAMPIL:
		print("  GAGAL  baris %d [%s] %s" % [baris, adegan, apa])


## Urutan benda hancur di jawaban server mengikuti map Go (acak): bandingkan sebagai himpunan.
func _urutkan(d: Dictionary) -> void:
	if d.get("items") is Array:
		d.items.sort_custom(func(a: Variant, b: Variant) -> bool: return str(a) < str(b))


## Selisih pertama antara a (mesin) dan b (server); "" bila sama, termasuk jenis nilainya.
func _beda(a: Variant, b: Variant, di: String) -> String:
	if typeof(a) != typeof(b):
		if (a is int or a is float) and (b is int or b is float) and di.get_slice(".", di.get_slice_count(".") - 1) in ["fx", "fz", "yaw"]:
			return "" if absf(a - b) < 1e-12 else "%s: %s, server %s" % [di, a, b]
		return "%s: %s (%s), server %s (%s)" % [di, str(a).left(80), type_string(typeof(a)), str(b).left(80), type_string(typeof(b))]
	if a is Dictionary:
		for k: Variant in b:
			if not a.has(k):
				return "%s.%s tidak ada, server %s" % [di, k, str(b[k]).left(80)]
		for k: Variant in a:
			if not b.has(k):
				return "%s.%s = %s berlebih" % [di, k, str(a[k]).left(80)]
			var s := _beda(a[k], b[k], "%s.%s" % [di, k])
			if s != "":
				return s
		return ""
	if a is Array:
		if a.size() != b.size():
			return "%s: %d unsur, server %d: %s | %s" % [di, a.size(), b.size(), str(a).left(300), str(b).left(300)]
		for i: int in a.size():
			var s := _beda(a[i], b[i], "%s[%d]" % [di, i])
			if s != "":
				return s
		return ""
	# Pecahan (fx, fz, yaw, hour): pembaca JSON Godot bisa meleset satu bit terakhir.
	if a is float and a != b and absf(a - b) < 1e-12 * maxf(1.0, absf(b)):
		return ""
	return "" if a == b else "%s: %s, server %s" % [di, a, b]
