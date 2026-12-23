extends RefCounted
## Alamat server: SATU sumber untuk seluruh klien (sejak APK 0.87.0).
##
## Aplikasi tidak lagi membawa alamat server bawaan: server bisa dipasang di PC Linux mana pun
## (`sudo ./install.sh`, lihat docs/INSTALL.md), jadi pemain mengisi alamatnya sendiri sekali di layar
## "Sambungkan ke server" (launcher) atau di Pengaturan. Alamat disimpan di user://settings.cfg [server] url
## dan dipakai bersama oleh Api (akun, progres), GameManager.api (katalog, unduh paket game, ikon),
## Patcher (patch) dan pembaruan APK (update_url dari server).

const SETTINGS := "user://settings.cfg"
## Port bawaan `install.sh` (http di LAN) dan `install.sh --tailscale` (https khusus tailnet).
const HTTP_PORT := 8090
const TAILSCALE_PORT := 8443
const EXAMPLE_TAILSCALE := "https://<nama-pc>.<tailnet>.ts.net:8443"
const EXAMPLE_LAN := "http://192.168.x.x:8090"
## Alamat bawaan APK lama (<= 0.85.0), saat server masih di Raspberry Pi. HANYA untuk mengenali alamat
## tersimpan yang mungkin sudah mati (lalu layar sambung ditampilkan); tidak pernah dipakai sebagai alamat.
const LEGACY_URLS: Array[String] = ["https://raspberrypi.tail3e263f.ts.net:8443", "http://192.168.225.3:8090"]


## Rapikan isian pemain menjadi "skema://host[:port]". Terima "host", "host:port", "http://...", "https://...".
## Tanpa skema: *.ts.net -> https, selain itu http. Tanpa port: http -> 8090, https *.ts.net -> 8443.
## Jalur (/healthz, /) dibuang. Hasil: {"url": String, "error": String} (error "" = sah).
static func normalize(text: String) -> Dictionary:
	var t := text.strip_edges()
	if t == "":
		return {"url": "", "error": "Isi alamat server dulu."}
	for ch in [" ", "\t", "\n"]:
		if t.contains(ch):
			return {"url": "", "error": "Alamat tidak boleh berisi spasi."}
	var scheme := ""
	var rest := t
	var sep := t.find("://")
	if sep >= 0:
		scheme = t.substr(0, sep).to_lower()
		rest = t.substr(sep + 3)
		if scheme != "http" and scheme != "https":
			return {"url": "", "error": "Alamat harus diawali http:// atau https://."}
	for cut in ["/", "?", "#"]:
		var i := rest.find(cut)
		if i >= 0:
			rest = rest.substr(0, i)
	if rest.contains("@"):
		return {"url": "", "error": "Alamat tidak boleh berisi nama pengguna/kata sandi."}
	var host := rest
	var port_s := ""
	if rest.begins_with("["):  # IPv6: [::1]:8090
		var close := rest.find("]")
		if close < 0:
			return {"url": "", "error": "Alamat IPv6 tidak lengkap."}
		host = rest.substr(0, close + 1)
		var after := rest.substr(close + 1)
		if after != "":
			if not after.begins_with(":"):
				return {"url": "", "error": "Alamat tidak sah."}
			port_s = after.substr(1)
	else:
		var colon := rest.find(":")
		if colon >= 0:
			host = rest.substr(0, colon)
			port_s = rest.substr(colon + 1)
	host = host.to_lower()
	if host == "" or host == "[]":
		return {"url": "", "error": "Nama atau IP server kosong."}
	if not host.begins_with("["):
		for c in host:
			if not (c in "abcdefghijklmnopqrstuvwxyz0123456789.-_"):
				return {"url": "", "error": "Nama server berisi huruf tidak sah: \"%s\"." % c}
		if host.begins_with(".") or host.ends_with(".") or host.contains(".."):
			return {"url": "", "error": "Nama server tidak sah."}
	var tailnet := host.ends_with(".ts.net")
	if scheme == "":
		scheme = "https" if tailnet else "http"
	var port := 0
	if port_s != "":
		if not port_s.is_valid_int() or int(port_s) < 1 or int(port_s) > 65535:
			return {"url": "", "error": "Port harus angka 1-65535."}
		port = int(port_s)
	elif scheme == "http":
		port = HTTP_PORT
	elif tailnet:
		port = TAILSCALE_PORT
	var url := "%s://%s" % [scheme, host]
	if port > 0:
		url += ":%d" % port
	return {"url": url, "error": ""}


## Alamat yang tersimpan di HP apa adanya ("" bila belum pernah diisi). Tidak pernah diganti diam-diam.
static func saved(path := SETTINGS) -> String:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return ""
	return str(cfg.get_value("server", "url", "")).strip_edges()


## Alamat bawaan APK lama (server di Raspberry Pi) yang mungkin sudah tidak hidup.
static func is_legacy(url: String) -> bool:
	return LEGACY_URLS.has(url.strip_edges().rstrip("/"))


## Kapan layar "Sambungkan ke server" wajib tampil. `reachable` = server di alamat itu menjawab.
## "" = tidak perlu; selain itu pesan untuk pemain.
static func connect_reason(url: String, reachable: bool) -> String:
	if url.strip_edges() == "":
		return "Belum ada alamat server. Isi alamat server game kamu untuk masuk, mengunduh game, dan menyimpan progres."
	if is_legacy(url) and not reachable:
		return ("Server lama (%s) tidak bisa dihubungi. Server game kini bisa dipasang di PC Linux mana pun; "
			+ "isi alamat server yang baru.") % url
	return ""


## Pesan jelas untuk hasil HTTPRequest yang gagal.
static func describe_failure(result: int, code: int, url: String) -> String:
	match result:
		HTTPRequest.RESULT_SUCCESS:
			if code == 404:
				return "Ada server di %s, tetapi bukan server game (404). Periksa port." % url
			return "Server menjawab kode %d, bukan server game yang sehat." % code
		HTTPRequest.RESULT_CANT_RESOLVE:
			return "Nama server tidak ditemukan. Periksa ejaan; alamat *.ts.net butuh Tailscale aktif di HP."
		HTTPRequest.RESULT_CANT_CONNECT, HTTPRequest.RESULT_CONNECTION_ERROR:
			return "Tidak bisa tersambung ke %s. Pastikan server menyala, port benar, dan HP di jaringan yang sama (atau Tailscale aktif)." % url
		HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR:
			return "Sambungan aman (https) gagal. Untuk alamat wifi/LAN pakai http://, untuk Tailscale pakai https://...ts.net:8443."
		HTTPRequest.RESULT_TIMEOUT:
			return "Server tidak menjawab (waktu habis). Pastikan alamat & jaringan benar."
		HTTPRequest.RESULT_NO_RESPONSE:
			return "Tidak ada jawaban dari %s. Mungkin port salah atau salah memakai http/https." % url
	return "Gagal menghubungi server (kode %d)." % result


## Jenis alamat: "lan" (wifi rumah), "tailscale" (IP 100.64-127.x), atau "internet".
static func kind(url: String) -> String:
	var host := url.get_slice("://", 1).get_slice("/", 0)
	if host.begins_with("["):
		return "lan"
	host = host.get_slice(":", 0)
	var p := host.split(".")
	if p.size() == 4 and host.is_valid_ip_address():
		var a := int(p[0])
		var b := int(p[1])
		if a == 100 and b >= 64 and b <= 127:
			return "tailscale"
		if a == 10 or a == 127 or (a == 192 and b == 168) or (a == 172 and b >= 16 and b <= 31) or (a == 169 and b == 254):
			return "lan"
		return "internet"
	return "lan" if p.size() == 1 or host.ends_with(".local") or host.ends_with(".lan") else "internet"


static func kind_name(url: String) -> String:
	return {"lan": "Rumah (WiFi)", "tailscale": "Tailscale"}.get(kind(url), "Internet")


## GET <url>/v1/version (tanpa token). Hasil {"ok", "version", "id", "ms", "info", "error"}; id "" = server lama tanpa
## pengenal. `parent` = node untuk HTTPRequest.
static func probe(parent: Node, url: String, timeout := 6.0) -> Dictionary:
	var out := {"ok": false, "version": "", "id": "", "ms": 0, "info": {}, "error": ""}
	if url == "" or parent == null or not parent.is_inside_tree():
		out.error = "Alamat server kosong."
		return out
	var req := HTTPRequest.new()
	req.timeout = timeout
	req.max_redirects = 0
	req.body_size_limit = 65536
	parent.add_child(req)
	var t0 := Time.get_ticks_msec()
	if req.request(url + "/v1/version", PackedStringArray(["Accept: application/json"])) != OK:
		req.queue_free()
		out.error = "Alamat tidak bisa dipakai: %s" % url
		return out
	var res: Array = await req.request_completed
	req.queue_free()
	out.ms = Time.get_ticks_msec() - t0
	if int(res[0]) != HTTPRequest.RESULT_SUCCESS or int(res[1]) != 200:
		out.error = describe_failure(int(res[0]), int(res[1]), url)
		return out
	var d: Variant = JSON.parse_string((res[3] as PackedByteArray).get_string_from_utf8())
	if not (d is Dictionary) or str(d.get("server", "")) == "" or not d.has("api"):
		out.error = "Ada server di %s, tetapi bukan server game (jawabannya tidak dikenal)." % url
		return out
	out.ok = true
	out.version = str(d.server)
	out.info = d
	var id := str(d.get("server_id", ""))
	out.id = id if RegEx.create_from_string("^[0-9a-f]{32}$").search(id) != null else ""
	return out
