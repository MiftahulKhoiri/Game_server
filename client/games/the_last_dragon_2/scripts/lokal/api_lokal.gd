extends "res://scripts/api.gd"
## Api untuk permainan yang berjalan di HP (2.0.0): fungsi dan bentuk jawabannya sama dengan Api, tetapi panggilan
## permainan dijawab mesin lokal. Panggilan akun tetap lewat Api asli; fitur antarpemain dijawab penjelasan ramah.
## Tidak pernah menyentuh jaringan sendiri, jadi `online` selalu true dan sinyal koneksi/sesi tidak pernah terpancar.

const AKUN := ["/healthz", "/v1/version", "/v1/players", "/v1/login", "/v1/logout", "/v1/logout/others", "/v1/sessions",
	"/v1/players/me/password", "/v1/players/me/account", "/v1/players/me/avatar"]
const ANTARPEMAIN := ["/v1/trades", "/v1/trades/accept", "/v1/trades/cancel", "/v1/friends", "/v1/friends/remove", "/v1/players/recent"]
const PESAN_ANTARPEMAIN := "Tukar barang antarpemain dan teman belum tersedia, karena petualanganmu sekarang tersimpan di HP ini."
const PESAN_AKUN := "Butuh internet untuk mengurus akun. Permainan tetap jalan seperti biasa."

var sambung: Node


func _call(method: HTTPClient.Method, path: String, body: Variant, auth: bool) -> Dictionary:
	var dasar := path.get_slice("?", 0)
	if AKUN.has(dasar):
		var asli := get_node_or_null("/root/Api")
		if asli == null or (auth and str(asli.token) == ""):
			return {"ok": false, "status": 0, "data": {}, "error": "Kamu bermain sebagai tamu. Masuk lewat launcher untuk mengurus akun."}
		var jawab: Dictionary = await asli._call(method, path, body, auth)
		if int(jawab.status) == 0:
			jawab["error"] = PESAN_AKUN
		return jawab
	var res: Dictionary
	if ANTARPEMAIN.has(dasar):
		res = {"ok": false, "status": 403, "data": {}, "error": PESAN_ANTARPEMAIN}
	else:
		res = sambung.jalankan({HTTPClient.METHOD_GET: "GET", HTTPClient.METHOD_PUT: "PUT"}.get(method, "POST"), path, body)
	# Jawaban datang di bingkai berikutnya seperti dari server; pemanggil sudah mengandalkan itu.
	if is_inside_tree():
		await get_tree().process_frame
	return res
