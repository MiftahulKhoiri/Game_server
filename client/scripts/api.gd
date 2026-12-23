extends Node
## Klien HTTP untuk server Game_server. Kontrak lengkap: docs/API.md
##
## Semua fungsi mengembalikan Dictionary:
##   sukses: {"ok": true,  "status": 200, "data": {...}}
##   gagal:  {"ok": false, "status": 409, "error": "pesan", "data": {...}}  (status 0 = tidak terhubung)
## Pemakaian: var res: Dictionary = await Api.get_me()

const Version = preload("res://scripts/version.gd")
const ServerAddress := preload("res://scripts/server_address.gd")
const ServerBook := preload("res://scripts/server_book.gd")

## Alamat server yang dipakai SEMUA bagian klien (akun, progres, katalog, unduh paket, ikon, patch, pembaruan
## APK). Tidak ada alamat bawaan sejak 0.87.0: diisi pemain di layar "Sambungkan ke server" / Pengaturan dan
## dimuat Session dari user://settings.cfg. Aturan & normalisasi: res://scripts/server_address.gd
var base_url: String = ""
var token: String = ""
## Dikirim ke server di setiap permintaan; server menolak (426) bila di bawah batas minimum.
var client_version: String = Version.app_version()

## Koneksi ke server (roadmap no. 231-232): false setelah permintaan gagal karena jaringan, true lagi saat
## permintaan berikutnya berhasil. Layar dunia menampilkan pemberitahuan dan menyelaraskan ulang data.
var online := true
signal connection_changed(is_online: bool)
## Token ditolak server (sesi kedaluwarsa / dicabut dari perangkat lain): pemain harus masuk lagi.
signal session_expired(message: String)
## Jeda percobaan ulang GET saat jaringan putus (detik); 0 = tanpa ulang (dipakai uji).
var retry_delay := 1.5
## Daftar alamat server tersimpan + token per server (0.89.0).
var book := ServerBook.new()
## Alamat yang pengenal servernya sudah dicocokkan; "" = harus dicocokkan lagi sebelum token dikirim.
var _verified_url := ""
var _verifying := false
## Server di alamat aktif ternyata server lain: token sudah diganti dengan milik server itu (atau kosong).
signal server_switched
## Batas waktu satu permintaan (detik); uji "server lambat" memperkecilnya.
var timeout_sec := 10.0


## Daftar perangkat yang sedang masuk ke akun ini: {"sessions": [{created, last_used, current}], "idle_days"}.
func sessions_get() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/sessions", null, true)


## Keluarkan akun dari semua perangkat lain. {"revoked": N}
func logout_others() -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/logout/others", null, true)


## Ganti kata sandi (sesi di perangkat lain ikut dicabut). Sukses = 204.
func change_password(old_pw: String, new_pw: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/players/me/password", {"old": old_pw, "new": new_pw}, true)


## Ganti avatar profil (ID dari pengaturan/avatar.gd; server 0.88.0+). Jawaban sukses: Player.
func set_avatar(avatar: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/players/me/avatar", {"avatar": avatar}, true)


## Ganti nama dan email akun (server 0.88.0+); password = kata sandi saat ini. Jawaban sukses: Player.
## 403 = kata sandi salah, 409 = nama/email dipakai, 404 = server lama.
func update_account(player_name: String, email: String, password: String) -> Dictionary:
	var body := {"name": player_name, "email": email, "password": password}
	return await _call(HTTPClient.METHOD_POST, "/v1/players/me/account", body, true)


func health() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/healthz", null, false)


## Info versi server: {"server", "commit", "api", "min_client", "latest_client", "update_url"}
func version_info() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/version", null, false)


## Daftar akun baru. Jawaban sukses: {"player", "token"}.
func register(player_name: String, email: String, password: String) -> Dictionary:
	var body := {"name": player_name, "email": email, "password": password}
	return await _sign_in("/v1/players", body)


## Masuk dengan nama ATAU email. Jawaban sukses: {"player", "token"} (token baru untuk HP ini).
## 401 = salah, 429 = terlalu banyak percobaan (pesan error memuat lama tunggu).
func login(login_name: String, password: String) -> Dictionary:
	return await _sign_in("/v1/login", {"login": login_name, "password": password})


## Server dikenali dulu, supaya token baru tercatat milik server yang memberikannya.
func _sign_in(path: String, body: Dictionary) -> Dictionary:
	if base_url != "":
		await ensure_server(base_url)
	return await _call(HTTPClient.METHOD_POST, path, body, false)


## Mencabut token HP ini di server (token di perangkat lain tetap hidup). Sukses = 204.
func logout() -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/logout", null, true)


func get_me() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/players/me", null, true)


func save(version: int, state: Dictionary) -> Dictionary:
	var body := {"version": version, "state": state}
	return await _call(HTTPClient.METHOD_PUT, "/v1/players/me/save", body, true)


## Ganti pahlawan yang dipakai (id dari scripts/heroes.gd). 409 bila sedang bertarung.
func set_hero(hero: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/players/me/hero", {"hero": hero}, true)


## Ganti variasi pakaian pahlawan (0..3).
func set_outfit(outfit: int) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/players/me/outfit", {"outfit": outfit}, true)


## Resep tempa, pohon kemampuan, dan daftar pencapaian (roadmap no. 139, 145, 150).
func progress_get() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/progress", null, true)


func craft(recipe: String, qty := 1) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/craft", {"recipe": recipe, "qty": qty}, true)


func learn_talent(talent: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/talent", {"talent": talent}, true)


func claim_achievement(id: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/achievements/claim", {"achievement": id}, true)


## Beli rumah di Desa Awal (500 emas).
func house_buy() -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/house/buy", null, true)


# --- ekonomi (roadmap no. 171-185): bank, peti simpan, perdagangan antarpemain ---

func bank(deposit: bool, amount: int) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/bank/deposit" if deposit else "/v1/bank/withdraw", {"amount": amount}, true)


## Bunga tabungan yang tertunda masuk ke bank (no. 181, v0.79.0).
func bank_interest() -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/bank/interest", {}, true)


func storage(put: bool, item: String, qty: int) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/storage/put" if put else "/v1/storage/take", {"item": item, "qty": qty}, true)


func world_events() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/world/events", null, true)


func world_secret(id: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/world/secret", {"id": id}, true)


func raid_claim() -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/world/raid/claim", null, true)


func trades_get() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/trades", null, true)


## Teman dan pemain aktif (no. 176, v0.79.0).
func friend_add(name: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/friends", {"name": name}, true)


func friend_remove(name: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/friends/remove", {"name": name}, true)


func players_recent() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/players/recent", null, true)


func trade_offer(to: String, item: String, qty: int, price: int) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/trades", {"to": to, "item": item, "qty": qty, "price": price}, true)


## accept = true: beli tawaran masuk; false: batalkan (tawaran sendiri) / tolak (tawaran masuk).
func trade_finish(id: int, accept: bool) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/trades/accept" if accept else "/v1/trades/cancel", {"id": id}, true)


## Catat pembicaraan dengan warga (ingatan + keakraban di server).
func warga_talk(warga: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/warga/talk", {"warga": warga}, true)


## Beli pahlawan sebagai pendamping.
func buy_ally(hero: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/allies/buy", {"hero": hero}, true)


## Gunakan satu ramuan kesehatan untuk menyembuhkan pendamping yang dipasang (termasuk yang tumbang).
func heal_ally(hero: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/allies/heal", {"hero": hero}, true)


## Bicara dengan Kapten Rimba di kem hutan: server memberi Radar Musuh dan membuka pertarungan di Hutan Lebat.
## Cerita utama: bicara dengan NPC cerita / memakai benda cerita (server memeriksa posisi tersimpan).
func story_talk(npc: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/story/talk", {"npc": npc}, true)


func hutan_brief() -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/hutan/brief", {}, true)


## Pasang `count` prajurit (0..jumlah yang dimiliki) untuk ikut bertarung; sisanya menunggu di kem.
func deploy_soldiers(count: int) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/soldiers/deploy", {"count": count}, true)


## Beli satu prajurit biasa untuk pasukan.
func buy_soldier() -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/soldiers/buy", {}, true)


## Mulai latihan di Aula Pelatihan: kind "pahlawan" (target = id pahlawan) atau "prajurit".
func train_start(kind: String, target := "") -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/train/start", {"kind": kind, "target": target}, true)


## Ambil hasil latihan yang sudah selesai.
func train_claim(kind: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/train/claim", {"kind": kind}, true)


## Jam server (detik Unix), untuk menghitung sisa waktu latihan.
func server_time() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/time", null, false)


## Pilih formasi prajurit (v0.78.0): "" barisan, perisai, tombak, pemanah, lingkaran, serbu.
func set_formation(formation: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/soldiers/formation", {"formation": formation}, true)


## Tetapkan pendamping yang dipasang (urutan = urutan berbaris di belakang pemain).
func set_party(party: Array) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/party", {"party": party}, true)


## Pertarungan yang sedang berjalan (404 bila tidak ada).
func battle_get() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/battle", null, true)


## Mulai pertarungan dengan musuh acak (409 bila sudah ada yang berjalan).
## boss = true: lawan bos di petak pemain (422 bila tidak ada bos di sana).
## enemy = id musuh berkeliaran yang disentuh pemain (dipakai server bila sah di peta dan levelnya).
func battle_start(boss := false, enemy := "") -> Dictionary:
	var body: Variant = null
	if boss:
		body = {"boss": true}
	elif enemy != "":
		body = {"enemy": enemy}
	return await _call(HTTPClient.METHOD_POST, "/v1/battle/start", body, true)


## action: "attack" | "defend" | "skill1" | "skill2" | "potion" | "flee" | "dodge"
func battle_action(action: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/battle/action", {"action": action}, true)


## Pakai ramuan di luar pertarungan.
func inventory_use(item: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/inventory/use", {"item": item}, true)


## Pasang perlengkapan dari tas.
func inventory_equip(item: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/inventory/equip", {"item": item}, true)


## Lepas perlengkapan dari slot ("weapon", "armor", atau "helmet").
func inventory_unequip(slot: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/inventory/unequip", {"slot": slot}, true)


## Istirahat: HP pulih penuh, gratis, hanya di desa.
func rest() -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/rest", null, true)


## Semua misi beserta kemajuan pemain (status: available/active/done/claimed).
func quests_get() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/quests", null, true)


func quest_accept(quest: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/quests/accept", {"quest": quest}, true)


## Mengambil hadiah misi yang sudah selesai (emas langsung masuk).
func quest_claim(quest: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/quests/claim", {"quest": quest}, true)


## Benda dunia yang sedang hancur dan peti yang sudah dibuka di sebuah peta.
func world_state(map_id: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/world?map=" + map_id.uri_encode(), null, true)


## Melaporkan benda yang dihancurkan (maks. 12). `objects`: [{kind, x, z}]. Server mengundi hadiahnya.
func world_break(map_id: String, pos: Vector2, yaw: float, objects: Array) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/world/break", {"map": map_id, "fx": pos.x, "fz": pos.y, "yaw": yaw, "objects": objects}, true)


## Membuka peti harta (pemain harus dekat).
func world_chest(chest_id: String, map_id: String, pos: Vector2, yaw: float) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/world/chest", {"id": chest_id, "map": map_id, "fx": pos.x, "fz": pos.y, "yaw": yaw}, true)


## Daftar barang dan harga toko.
func shop_get(shop := "toko") -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/shop?shop=" + shop, null, true)


## Seluruh daftar barang (nama, jenis, bonus) untuk ransel, bukan katalog satu toko.
func item_catalog() -> Dictionary:
	return await shop_get("semua")


func shop_buy(item: String, qty: int, shop := "toko", request_id := "") -> Dictionary:
	var body := {"shop": shop, "item": item, "qty": qty}
	if request_id != "":
		body["request_id"] = request_id  # ketukan yang terkirim ulang tidak membeli dua kali (v0.82.0)
	return await _call(HTTPClient.METHOD_POST, "/v1/shop/buy", body, true)


# --- Character Creator, lemari, dan toko kosmetik (v0.82.0) ---

## Katalog kosmetik, pilihan wajah/tubuh, palet warna, dan perlengkapan yang dijual.
func wardrobe_get() -> Dictionary:
	return await _call(HTTPClient.METHOD_GET, "/v1/wardrobe", null, true)


## Beli satu kosmetik; harga dan saldo diperiksa server. request_id unik per ketukan Beli.
func wardrobe_buy(item: String, request_id: String) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/wardrobe/buy", {"item": item, "request_id": request_id}, true)


## Simpan penampilan (rambut, wajah, tubuh, kosmetik yang dipakai). Mengembalikan Player.
func set_look(look: Dictionary) -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/players/me/look", {"look": look}, true)


## Id permintaan acak untuk pembelian (mencegah pembelian ganda saat jaringan mengulang).
static func new_request_id() -> String:
	return "%x-%x" % [Time.get_ticks_usec(), randi()]


## Tukar Berlian dengan barang yang dijual toko itu (butuh ceil(harga / 500) berlian).
func shop_barter(item: String, qty: int, shop := "toko") -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/shop/barter", {"shop": shop, "item": item, "qty": qty}, true)


func shop_sell(item: String, qty: int, shop := "toko") -> Dictionary:
	return await _call(HTTPClient.METHOD_POST, "/v1/shop/sell", {"shop": shop, "item": item, "qty": qty}, true)


func _call(method: HTTPClient.Method, path: String, body: Variant, auth: bool) -> Dictionary:
	var res := await _call_once(method, path, body, auth)
	# GET aman diulang sekali bila jaringan sempat putus (mis. pindah Wi-Fi ke data seluler).
	if int(res.status) == 0 and method == HTTPClient.METHOD_GET and retry_delay > 0.0 and is_inside_tree():
		await get_tree().create_timer(retry_delay).timeout
		res = await _call_once(method, path, body, auth)
	_track(res, auth, path)
	return res


## Pastikan token di `token` memang milik server di `url` SEBELUM dikirim: pengenal server dibaca dulu (tanpa
## token). Server berbeda -> token lama disimpan, diganti token milik server itu (atau kosong). Diperiksa sekali per
## alamat, lalu lagi setiap koneksi sempat putus atau aplikasi kembali tampil (HP bisa pindah wifi).
## false = server tidak terjangkau; token tidak boleh dikirim.
func ensure_server(url: String) -> bool:
	while _verifying:
		await get_tree().process_frame
	if url == _verified_url:
		return true
	_verifying = true
	var p: Dictionary = await ServerAddress.probe(self, url, minf(timeout_sec, 6.0))
	_verifying = false
	if not p.ok:
		return false
	_adopt(url, str(p.id))
	return true


## Cocokkan ulang server sebelum token dikirim lagi.
func recheck_server() -> void:
	_verified_url = ""


## Pakai alamat lain yang tersimpan/ditambahkan pemain. Server dites dulu; gagal = alamat lama tetap dipakai.
## Hasil probe + "same" (server yang sama, tidak perlu masuk lagi).
func use_server(url: String) -> Dictionary:
	var p: Dictionary = await ServerAddress.probe(self, url)
	if not p.ok:
		return p
	var why := book.add(url)
	if why != "":
		p.ok = false
		p.error = why
		return p
	base_url = url
	var gm := get_node_or_null("/root/GameManager")
	if gm != null and gm.api.base_url_override != "":
		gm.api.base_url_override = url
	p["same"] = _adopt(url, str(p.id))
	_save_session()
	return p


## true = token sekarang milik server ini.
func _adopt(url: String, id: String) -> bool:
	_verified_url = url
	var ses := get_node_or_null("/root/Session")
	var mine := book.bind(url, id, token, str(ses.saved_name) if ses != null else "")
	if mine.is_empty():
		return true
	token = str(mine.token)
	if ses != null:
		ses.player = {}
		ses.saved_name = str(mine.name)
	_save_session()
	server_switched.emit()
	return false


func _save_session() -> void:
	var ses := get_node_or_null("/root/Session")
	if ses != null:
		ses.save_config()


func _track(res: Dictionary, auth: bool, path: String) -> void:
	var now_online := int(res.status) != 0
	if not now_online:
		_verified_url = ""  # bisa jadi HP pindah jaringan
	if now_online != online:
		online = now_online
		connection_changed.emit(online)
	if auth and int(res.status) == 401 and token != "" and path != "/v1/players/me/password":
		session_expired.emit(str(res.get("error", "Sesi berakhir; silakan masuk lagi")))


func _call_once(method: HTTPClient.Method, path: String, body: Variant, auth: bool) -> Dictionary:
	if auth and token != "" and base_url != "":
		if not await ensure_server(base_url):
			return {"ok": false, "status": 0, "error": "Server tidak terjangkau"}
		if token == "":  # server di alamat ini sudah berganti
			session_expired.emit("Kamu belum masuk di server ini")
			return {"ok": false, "status": 401, "data": {}, "error": "Kamu belum masuk di server ini"}
	var req := HTTPRequest.new()
	req.timeout = timeout_sec
	add_child(req)

	var headers := PackedStringArray([
		"Content-Type: application/json",
		"X-Client-Version: " + client_version,
	])
	if auth and token != "":
		headers.append("Authorization: Bearer " + token)
	var payload := "" if body == null else JSON.stringify(body)

	if base_url == "":
		req.queue_free()
		return {"ok": false, "status": 0, "error": "Alamat server belum diisi (Pengaturan > Alamat server)"}
	var err := req.request(base_url + path, headers, method, payload)
	if err != OK:
		req.queue_free()
		return {"ok": false, "status": 0, "error": "Tidak bisa mengirim permintaan (kode %d)" % err}

	var result: Array = await req.request_completed
	req.queue_free()

	var net_result: int = result[0]
	var status: int = result[1]
	var raw: PackedByteArray = result[3]
	if net_result != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "status": 0, "error": "Server tidak terjangkau"}

	var text := raw.get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(text) if text.strip_edges() != "" else null  # 204: tanpa isi
	var data: Dictionary = parsed if parsed is Dictionary else {}
	if status >= 200 and status < 300:
		return {"ok": true, "status": status, "data": data}
	# "data" ikut dikembalikan: pada 426 berisi min_client dan update_url.
	return {"ok": false, "status": status, "data": data,
			"error": str(data.get("error", "Kesalahan %d" % status))}
