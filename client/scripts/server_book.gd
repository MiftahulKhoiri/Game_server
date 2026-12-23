extends RefCounted
## Buku alamat server (0.89.0): alamat yang pernah ditambahkan pemain, dan token masuk per SERVER (bukan per alamat).
## Disimpan di user://servers.json. Alamat dan token yang SEDANG dipakai tetap di settings.cfg (Session), jadi
## aplikasi/paket game versi lama tetap membacanya. Aturan bentuk alamat: server_address.gd.
##
## Satu server bisa punya beberapa alamat (wifi rumah dan internet). Tandanya: `server_id` di GET /v1/version sama.
## Kunci token: "id:<server_id>", atau "url:<alamat>" bila server belum mengirim pengenal (server < 0.89.0).
## Batas: pengenal bukan bukti identitas (bisa ditiru), karena itu token hanya dikirim ke alamat yang ditambahkan
## pemain sendiri dan setelah pengenal di alamat itu cocok. Lihat docs/SECURITY.md.

const ServerAddress := preload("res://scripts/server_address.gd")
const PATH := "user://servers.json"
const MAX := 10
const NAME_MAX := 24

## [{"name", "url", "id"}]; id "" = belum diketahui.
var servers: Array = []
## kunci server -> {"token", "name"} untuk server yang TIDAK sedang dipakai.
var tokens: Dictionary = {}
## Server pemilik token yang sedang dipakai (Api.token), dan alamat saat itu dicatat.
var active_key := ""
var active_url := ""
var path := PATH


## `url` = alamat aktif dari settings.cfg. Alamat tunggal dari versi lama masuk ke daftar; bila settings.cfg diubah
## di luar buku ini (mis. aplikasi versi lama), token di sana dianggap milik alamat di sana.
func load_book(url: String) -> void:
	servers = []
	tokens = {}
	active_key = ""
	active_url = ""
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if v is Dictionary:
		for s: Variant in v.get("servers", []):
			if s is Dictionary and ServerAddress.normalize(str(s.get("url", ""))).url == str(s.get("url", "")) and find(str(s.url)) < 0 and servers.size() < MAX:
				servers.append({"name": str(s.get("name", "")).left(NAME_MAX), "url": str(s.url), "id": str(s.get("id", ""))})
		if v.get("tokens") is Dictionary:
			tokens = v.tokens
		active_key = str(v.get("active_key", ""))
		active_url = str(v.get("active_url", ""))
	if url != active_url or active_key == "":
		active_url = url
		active_key = "url:" + url
	if url != "" and find(url) < 0:
		add(url)
	save()


func save() -> void:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"version": 1, "servers": servers, "tokens": tokens, "active_key": active_key, "active_url": active_url}, "\t"))
	f.close()
	DirAccess.rename_absolute(tmp, path)


func find(url: String) -> int:
	for i in servers.size():
		if str(servers[i].url) == url:
			return i
	return -1


func entry(url: String) -> Dictionary:
	var i := find(url)
	return servers[i] if i >= 0 else {}


func label(url: String) -> String:
	var e := entry(url)
	return str(e.name) if not e.is_empty() else url


## Tambah alamat (sudah dinormalkan). "" = berhasil / sudah ada, selain itu alasan.
func add(url: String, name := "") -> String:
	if find(url) >= 0:
		return ""
	if servers.size() >= MAX:
		return "Daftar sudah penuh (%d alamat). Hapus yang tidak dipakai dulu." % MAX
	servers.append({"name": _name_for(name, url), "url": url, "id": ""})
	save()
	return ""


## Ubah nama/alamat. "" = berhasil. Alamat baru = belum tentu server yang sama, jadi pengenalnya dikosongkan.
func change(old_url: String, url: String, name: String) -> String:
	var i := find(old_url)
	if i < 0:
		return "Alamat itu sudah tidak ada di daftar."
	if url != old_url and find(url) >= 0:
		return "Alamat itu sudah ada di daftar (%s)." % label(url)
	servers[i].name = ""  # nama sendiri tidak dihitung bentrok
	servers[i].name = _name_for(name, url)
	if url != old_url:
		servers[i].url = url
		servers[i].id = ""
		_drop_orphans()
	save()
	return ""


## Hapus alamat; yang sedang dipakai tidak bisa. Token server yang tidak punya alamat lagi ikut dibuang.
func remove(url: String) -> String:
	if url == active_url:
		return "Alamat yang sedang dipakai tidak bisa dihapus."
	var i := find(url)
	if i >= 0:
		servers.remove_at(i)
		_drop_orphans()
		save()
	return ""


func _drop_orphans() -> void:
	var used := {}
	for s: Dictionary in servers:
		used[key_of(str(s.url), str(s.id))] = true
	for k: String in tokens.keys():
		if not used.has(k):
			tokens.erase(k)


static func key_of(url: String, id: String) -> String:
	return "id:" + id if id != "" else "url:" + url


## Pengenal alamat yang belum dikenal baru diketahui: token yang tadinya terikat alamat ikut pindah ke servernya.
## Alamat yang sudah punya pengenal lain TIDAK diubah di sini (lihat bind).
func learn(url: String, id: String) -> void:
	var i := find(url)
	if i < 0 or id == "" or str(servers[i].id) != "":
		return
	servers[i].id = id
	var old := "url:" + url
	if tokens.has(old):
		if not tokens.has("id:" + id):
			tokens["id:" + id] = tokens[old]
		tokens.erase(old)
	if active_key == old:
		active_key = "id:" + id
	save()


## Alamat `url` dipakai dan servernya menjawab dengan `id`. Mengembalikan {} bila token sekarang memang milik server
## itu; selain itu token sekarang disimpan untuk server lamanya dan hasilnya {"token", "name"} milik server ini
## (kosong = belum pernah masuk di sana).
func bind(url: String, id: String, token: String, name: String) -> Dictionary:
	learn(url, id)
	var i := find(url)
	if i >= 0 and str(servers[i].id) != id and id != "":
		servers[i].id = id  # server di alamat ini sudah berganti
	var key := key_of(url, id)
	active_url = url
	if key == active_key:
		save()
		return {}
	if token != "":
		tokens[active_key] = {"token": token, "name": name}
	else:
		tokens.erase(active_key)
	active_key = key
	var mine: Variant = tokens.get(key, {})
	tokens.erase(key)
	save()
	return {"token": str(mine.get("token", "")), "name": str(mine.get("name", ""))} if mine is Dictionary else {"token": "", "name": ""}


## Alamat wifi rumah milik server yang sama dengan server aktif (untuk unduhan besar). [] bila tidak ada.
func lan_twins() -> Array:
	if not active_key.begins_with("id:"):
		return []
	return servers.filter(func(s: Dictionary) -> bool:
		return "id:" + str(s.id) == active_key and str(s.url) != active_url and ServerAddress.kind(str(s.url)) == "lan")


func _name_for(name: String, url: String) -> String:
	var base := name.strip_edges().left(NAME_MAX)
	if base != "":
		return base
	base = ServerAddress.kind_name(url)
	var out := base
	var n := 2
	while servers.any(func(s: Dictionary) -> bool: return str(s.name) == out):
		out = "%s %d" % [base, n]
		n += 1
	return out
