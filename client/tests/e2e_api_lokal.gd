extends "res://scripts/api.gd"
## Dipakai e2e.gd dengan E2E_LOKAL=1: panggilan permainan dijawab mesin lokal (satu mesin per pemain), panggilan akun
## tetap ke server Go. Alamat selain server uji (uji "jaringan putus" / "server lambat") tetap lewat HTTP asli.

const ApiLokal := preload("res://games/the_last_dragon_2/scripts/lokal/api_lokal.gd")

var url_baik := ""
var geser_jam := 0.0
var dijawab := 0       # panggilan yang dijawab mesin
var _mesin := {}       # id pemain -> mesin
var _pemilik := {}     # token -> id pemain


func _call(method: HTTPClient.Method, path: String, body: Variant, auth: bool) -> Dictionary:
	var dasar := path.get_slice("?", 0)
	if base_url != url_baik or ApiLokal.AKUN.has(dasar) or ApiLokal.ANTARPEMAIN.has(dasar) or (auth and token == ""):
		return await super._call(method, path, body, auth)
	if not _pemilik.has(token):
		var me: Dictionary = await super._call(HTTPClient.METHOD_GET, "/v1/players/me", null, true)
		if not me.ok:
			return me
		var id := str(me.data.id)
		if not _mesin.has(id):
			var m: RefCounted = load("res://games/the_last_dragon_2/scripts/lokal/mesin.gd").new()
			m.jam = func() -> float: return Time.get_unix_time_from_system() + geser_jam
			m.siapkan(me.data, null, {})
			_mesin[id] = m
		_pemilik[token] = id
	var badan: Variant = null if body == null else JSON.parse_string(JSON.stringify(body))
	var r: Dictionary = _mesin[_pemilik[token]].panggil({HTTPClient.METHOD_GET: "GET", HTTPClient.METHOD_PUT: "PUT"}.get(method, "POST"), path, badan)
	dijawab += 1
	await get_tree().process_frame
	var st := int(r.status)
	if st >= 200 and st < 300:
		return {"ok": true, "status": st, "data": r.data}
	return {"ok": false, "status": st, "data": r.data, "error": str(r.data.get("error", "Kesalahan %d" % st))}
