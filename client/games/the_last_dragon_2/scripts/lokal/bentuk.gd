extends RefCounted
## Bentuk JSON server (kolom, omitempty, jenis) menurut skema yang diekspor dari struct Go (data.json "skema").
## - isi(): JSON apa pun -> Dictionary lengkap (semua kolom ada, bilangan bulat = int), dipakai di dalam mesin.
## - keluar(): kebalikannya, sama dengan json.Marshal di Go. apung=true menjadikan semua angka float, persis hasil
##   JSON.parse_string yang selama ini diterima klien dari server.
## - urai(): membaca badan permintaan dengan aturan json.Decoder + DisallowUnknownFields (pesan galat sama).

enum { INT, FLOAT, BOOL, STR, LIST, MAP, PTR, STRUCT }
const KODE := {"int": INT, "float": FLOAT, "bool": BOOL, "str": STR, "list": LIST, "map": MAP, "ptr": PTR, "struct": STRUCT}

## nama struct -> [[nama kolom, jenis, omitempty, unsur (seperti kolom), nama struct, nama jenis Go], ...]
static var skema := {}


static func siapkan(mentah: Dictionary) -> void:
	if not skema.is_empty():
		return
	for nama: String in mentah:
		var kolom := []
		for f: Dictionary in mentah[nama]:
			kolom.append(_kolom(f))
		skema[nama] = kolom


static func _kolom(f: Dictionary) -> Array:
	var e: Variant = f.get("e")
	return [str(f.get("n", "")), int(KODE[f.t]), bool(f.get("o", false)), _kolom(e) if e is Dictionary else null, str(f.get("s", "")), str(f.g)]


## Kolom untuk permintaan yang strukturnya tidak ikut diekspor (jenis tak bertag di internal/api).
static func daftar(nama: String, kolom: Array) -> void:
	skema[nama] = kolom


static func nol(f: Array) -> Variant:
	match f[1]:
		INT: return 0
		FLOAT: return 0.0
		BOOL: return false
		STR: return ""
		LIST: return []
		MAP: return {}
		STRUCT: return isi(f[4], null)
	return null


static func isi(nama: String, v: Variant) -> Dictionary:
	var d: Dictionary = v if v is Dictionary else {}
	var out := {}
	for f: Array in skema[nama]:
		out[f[0]] = _isi(f, d.get(f[0]))
	return out


static func _isi(f: Array, v: Variant) -> Variant:
	if v == null:
		return nol(f)
	match f[1]:
		INT: return int(v)
		FLOAT: return float(v)
		BOOL: return bool(v)
		STR: return str(v)
		LIST:
			var l := []
			for x: Variant in v:
				l.append(_isi(f[3], x))
			return l
		MAP:
			var m := {}
			for k: Variant in v:
				m[str(k)] = _isi(f[3], v[k])
			return m
		PTR: return _isi(f[3], v)
	return isi(f[4], v)


static func keluar(nama: String, d: Dictionary, apung: bool) -> Dictionary:
	var out := {}
	for f: Array in skema[nama]:
		var n: String = f[0]
		var v: Variant = d[n]
		match f[1]:
			INT:
				if v != 0 or not f[2]:
					out[n] = float(v) if apung else v
			FLOAT:
				if v != 0.0 or not f[2]:
					out[n] = v
			BOOL:
				if v or not f[2]:
					out[n] = v
			STR:
				if v != "" or not f[2]:
					out[n] = v
			STRUCT:
				out[n] = keluar(f[4], v, apung)
			PTR:
				if v != null or not f[2]:
					out[n] = _keluar(f, v, apung)
			_:
				if f[2] and (v == null or v.is_empty()):
					continue
				out[n] = _keluar(f, v, apung)
	return out


static func _keluar(f: Array, v: Variant, apung: bool) -> Variant:
	if v == null:
		return null
	match f[1]:
		INT: return float(v) if apung else v
		LIST:
			var l := []
			var e: Array = f[3]
			if e[1] == STRUCT:
				for x: Dictionary in v:
					l.append(keluar(e[4], x, apung))
			else:
				for x: Variant in v:
					l.append(_keluar(e, x, apung))
			return l
		MAP:
			var m := {}
			var em: Array = f[3]
			if em[1] == INT:
				if not apung:
					return (v as Dictionary).duplicate()
				for k: String in v:
					m[k] = float(v[k])
			else:
				for k: String in v:
					m[k] = _keluar(em, v[k], apung)
			return m
		PTR: return _keluar(f[3], v, apung)
		STRUCT: return keluar(f[4], v, apung)
	return v


## Semua angka di JSON bebas -> float (seperti JSON.parse_string), salinan baru.
static func apungkan(v: Variant) -> Variant:
	match typeof(v):
		TYPE_INT: return float(v)
		TYPE_ARRAY:
			var l := []
			for x: Variant in v:
				l.append(apungkan(x))
			return l
		TYPE_DICTIONARY:
			var m := {}
			for k: Variant in v:
				m[k] = apungkan(v[k])
			return m
	return v


## Float yang bernilai bulat -> int (data JSON statis dan simpanan).
static func bulatkan(v: Variant) -> Variant:
	match typeof(v):
		TYPE_FLOAT: return int(v) if v == floorf(v) and absf(v) < 9.0e15 else v
		TYPE_ARRAY:
			var l := []
			for x: Variant in v:
				l.append(bulatkan(x))
			return l
		TYPE_DICTIONARY:
			var m := {}
			for k: Variant in v:
				m[k] = bulatkan(v[k])
			return m
	return v


# --- badan permintaan ---

## Mengurai `v` menjadi struct `nama`. Galat (pesan json Go) ditambahkan ke `galat`; yang pertama yang berlaku.
static func urai(nama: String, v: Variant, galat: Array) -> Dictionary:
	if v == null:
		return isi(nama, null)
	if not v is Dictionary:
		galat.append("json: cannot unmarshal %s into Go value of type %s" % [_sebut(v), "api." + nama])
		return {}
	return _urai_struct(nama, v, nama, galat)


static func _urai_struct(nama: String, v: Dictionary, jalur: String, galat: Array) -> Dictionary:
	var out := isi(nama, null)
	for k: Variant in v:
		var f: Variant = null
		for c: Array in skema[nama]:
			if c[0] == str(k):
				f = c
				break
		if f == null:
			galat.append("json: unknown field \"%s\"" % k)
			return out
		out[f[0]] = _urai(f, v[k], jalur + "." + f[0], false, galat)
		if not galat.is_empty():
			return out
	return out


static func _urai(f: Array, v: Variant, jalur: String, unsur: bool, galat: Array) -> Variant:
	if v == null:
		return nol(f)
	match f[1]:
		INT:
			# Angka bulat yang ditulis "5.0" ditolak server; di sini diterima karena Godot tidak membedakannya.
			if v is int or (v is float and v == floorf(v) and absf(v) < 9.2e18):
				return int(v)
		FLOAT:
			if v is int or v is float:
				return float(v)
		BOOL:
			if v is bool:
				return v
		STR:
			if v is String or v is StringName:
				return str(v)
		LIST:
			if v is Array:
				var l := []
				for i: int in v.size():
					l.append(_urai(f[3], v[i], "%s.%d" % [jalur, i], true, galat))
					if not galat.is_empty():
						return l
				return l
		MAP:
			if v is Dictionary:
				var m := {}
				for k: Variant in v:
					m[str(k)] = _urai(f[3], v[k], "%s.%s" % [jalur, k], false, galat)
					if not galat.is_empty():
						return m
				return m
		PTR:
			return _urai(f[3], v, jalur, unsur, galat)
		STRUCT:
			if v is Dictionary:
				return _urai_struct(f[4], v, jalur, galat)
	var apa := _sebut(v)
	if f[1] == INT and v is float:
		apa += " " + str(v)
	galat.append("json: cannot unmarshal %s into %s%s of type %s" % [apa, "" if unsur else "Go struct field ", jalur, f[5]])
	return null


static func _sebut(v: Variant) -> String:
	if v is bool:
		return "bool"
	if v is int or v is float:
		return "number"
	if v is Array:
		return "array"
	if v is Dictionary:
		return "object"
	return "string"
