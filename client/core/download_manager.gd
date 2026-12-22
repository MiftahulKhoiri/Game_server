extends Node
## Pengunduh berkas (paket game dan APK pembaruan): streaming ke berkas sementara (.part), progres, lanjut
## (HTTP Range), batal, cek ruang penyimpanan. TIDAK memverifikasi isi; itu tugas PackageManager / Updater
## setelah unduhan selesai. Aturan: docs/DOWNLOAD_SYSTEM.md
##
## Dua cara (0.88.0):
##   1. "system": android.app.DownloadManager (system_download.gd), hanya Android + https. Tetap jalan saat
##      aplikasi diminimalkan, layar mati, atau aplikasi ditutup; ditemukan lagi lewat catatan SYSTEM_FILE.
##   2. "http": pengunduh sendiri di sini, untuk http:// LAN, selain Android, dan bila cara 1 gagal/macet.
##      Godot di Android berhenti memproses saat aplikasi tidak tampil, jadi koneksi bisa mati selama itu:
##      begitu aplikasi kembali (atau jaringan pulih) unduhan menyambung sendiri dari .part, dengan jeda dan batas.
##
## Sumber dibatasi: paket hanya dari server game yang dikonfigurasi, path di bawah /v1/games/, dan HTTPS (HTTP
## biasa hanya untuk alamat lokal/LAN: 127.x, 10.x, 192.168.x, 172.16-31.x, dan IP Tailscale 100.64-127.x — tanda
## tangan tetap diperiksa).

signal progress(id: String, received: int, total: int)
## Keterangan berubah (mis. "Koneksi putus, menyambung lagi..."); baca dengan note_of(id).
signal note_changed(id: String)
signal finished(id: String, ok: bool, error: String, path: String)

const SystemDownload := preload("res://core/system_download.gd")

const CACHE_DIR := "user://user_data/cache/downloads"
const SYSTEM_FILE := "user://user_data/cache/system_downloads.json"
const CHUNK := 64 * 1024
const CONNECT_TIMEOUT_MS := 15000
const STALL_TIMEOUT_MS := 30000
## Setelah aplikasi kembali tampil, koneksi yang diam selama ini dianggap mati dan disambung ulang.
const RESUME_GRACE_MS := 5000
## Jarak antar-_process lebih dari ini = aplikasi baru saja dibekukan.
const FROZEN_MS := 10000
const SYSTEM_POLL_MS := 500
const SYSTEM_STALL_MS := 60000
const SPACE_MARGIN := 8 * 1024 * 1024
const PATH_PREFIX := "/v1/games/"
const MAX_REDIRECTS := 5

enum Phase { CONNECTING, REQUESTING, BODY, WAITING, SYSTEM }

## Jeda percobaan ulang (detik) saat koneksi putus. Dihitung ulang dari awal setiap ada data yang masuk;
## habis = gagal, tetapi .part disimpan. Uji memperkecilnya.
var retry_delays: Array = [1, 2, 4, 8, 15, 30, 30, 30]
## Pengunduh sistem (null = tidak ada). Uji menggantinya dengan tiruan.
var system: Object = null
## id -> true bila kegagalan terakhir karena jaringan (bisa dilanjutkan).
var resumable: Dictionary = {}

var _jobs: Dictionary = {}  # id -> job (Dictionary)
var _system: Dictionary = {}  # id -> {sys_id, path, dest, expected}: unduhan yang diserahkan ke Android
var _last_process := 0
## Untuk uji: batasi byte per frame (0 = tanpa batas) dan paksa putus setelah N byte (0 = tidak).
var throttle_bytes_per_poll := 0
var fail_after_bytes := 0


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(CACHE_DIR)
	if SystemDownload.supported():
		system = SystemDownload.new()
	_load_system()
	set_process(false)


static func part_path(id: String, version: String) -> String:
	return "%s/%s-%s.part" % [CACHE_DIR, id, version]


static func is_allowed_url(base_url: String, path: String) -> String:
	if not path.begins_with(PATH_PREFIX) or path.contains("..") or path.contains("//") or path.contains("\\"):
		return "Alamat paket di luar /v1/games/"
	return _allowed_host(base_url)


static func _allowed_host(base_url: String) -> String:
	if base_url.begins_with("https://"):
		return ""
	if not base_url.begins_with("http://"):
		return "Alamat server tidak sah"
	var host := base_url.trim_prefix("http://").split("/")[0].split(":")[0]
	if host == "localhost" or host.begins_with("127.") or host.begins_with("10.") or host.begins_with("192.168."):
		return ""
	if host.begins_with("172."):
		var second := int(host.split(".")[1]) if host.split(".").size() > 1 else 0
		if second >= 16 and second <= 31:
			return ""
	if host.begins_with("100."):  # 100.64.0.0/10: IP Tailscale (jaringan pribadi terenkripsi)
		var second := int(host.split(".")[1]) if host.split(".").size() > 1 else 0
		if second >= 64 and second <= 127:
			return ""
	return "Unduhan paket wajib lewat HTTPS"


func is_active(id: String) -> bool:
	return _jobs.has(id)


## [diterima, total] unduhan yang berjalan; [] bila tidak ada.
func progress_of(id: String) -> Array:
	return [int(_jobs[id].received), int(_jobs[id].expected)] if _jobs.has(id) else []


func note_of(id: String) -> String:
	return str(_jobs[id].note) if _jobs.has(id) else ""


## Mulai / lanjutkan unduhan paket game. Mengembalikan "" atau alasan gagal langsung.
func start(id: String, base_url: String, path: String, dest: String, expected_size: int, title := "") -> String:
	var why := is_allowed_url(base_url, path)
	if why != "":
		return why
	return _start(id, base_url.trim_suffix("/") + path, dest, expected_size, title, 0)


## Unduh dari alamat lengkap yang boleh dialihkan (rilis GitHub). Tetap wajib https (atau http lokal).
func start_url(id: String, url: String, dest: String, expected_size: int, title := "") -> String:
	var why := _allowed_host(url)
	if why != "":
		return why
	return _start(id, url, dest, expected_size, title, MAX_REDIRECTS)


func _start(id: String, url: String, dest: String, expected: int, title: String, redirects: int) -> String:
	if _jobs.has(id):
		return "Sedang diunduh"
	if expected <= 0:
		return "Ukuran unduhan tidak diketahui"
	resumable.erase(id)
	DirAccess.make_dir_recursive_absolute(dest.get_base_dir())
	var have := _size(dest)
	if have > expected:
		DirAccess.remove_absolute(dest)
		have = 0
	if have == expected:
		_drop_system(id)
		finished.emit.call_deferred(id, true, "", dest)
		return ""
	var job := {"id": id, "url": url, "cur_url": url, "dest": dest, "expected": expected, "title": title,
		"redirects": redirects, "http": null, "file": null, "have": have, "received": have, "phase": Phase.WAITING,
		"started": 0, "last": Time.get_ticks_msec(), "retry_at": 0, "attempts": 0, "retried_416": false, "note": ""}
	var attached := _attach_system(job)
	if not attached:
		var space := _space_left()
		if space >= 0 and space < (expected - have) + SPACE_MARGIN:
			return "Ruang penyimpanan tidak cukup (butuh %s, tersisa %s)" % [_mb(expected - have + SPACE_MARGIN), _mb(space)]
		if not _enqueue_system(job):
			_connect(job)
	_jobs[id] = job
	_last_process = Time.get_ticks_msec()
	set_process(true)
	progress.emit(id, int(job.received), expected)
	return ""


## Batalkan unduhan dan hapus berkas sementaranya.
func cancel(id: String) -> void:
	if not _jobs.has(id):
		return
	var job: Dictionary = _jobs[id]
	_close(job)
	_drop_system(id)
	DirAccess.remove_absolute(job.dest)
	_jobs.erase(id)
	finished.emit(id, false, "Dibatalkan", "")


## Aplikasi kembali tampil: sambung ulang segera, dan jangan menghitung waktu beku sebagai "macet".
func on_resumed() -> void:
	var now := Time.get_ticks_msec()
	_last_process = now
	for id: String in _jobs:
		var job: Dictionary = _jobs[id]
		job.attempts = 0
		match int(job.phase):
			Phase.WAITING:
				job.retry_at = now
			Phase.SYSTEM:
				job.last = now
				job.retry_at = 0
			Phase.CONNECTING:
				job.started = now
			_:
				job.last = now - STALL_TIMEOUT_MS + RESUME_GRACE_MS


func _process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_process > FROZEN_MS:
		on_resumed()
	_last_process = now
	for id: String in _jobs.keys():
		if not _jobs.has(id):
			continue
		var job: Dictionary = _jobs[id]
		if job.phase == Phase.SYSTEM:
			_poll_system(job, now)
		elif job.phase == Phase.WAITING:
			if now >= int(job.retry_at):
				_connect(job)
		else:
			_poll(job)
	if _jobs.is_empty():
		set_process(false)


# --- Pengunduh sendiri (HTTPClient) ---------------------------------------------------------------

func _connect(job: Dictionary) -> void:
	var url := str(job.cur_url)
	var https := url.begins_with("https://")
	var rest := url.trim_prefix("https://").trim_prefix("http://")
	var slash := rest.find("/")
	var host := rest.substr(0, slash) if slash >= 0 else rest
	job.path = rest.substr(slash) if slash >= 0 else "/"
	var port := 443 if https else 80
	var colon := host.rfind(":")
	if colon > 0 and not host.ends_with("]"):
		port = int(host.substr(colon + 1))
		host = host.substr(0, colon)
	var http := HTTPClient.new()
	http.read_chunk_size = CHUNK
	job.http = http
	job.have = _size(job.dest)
	job.received = job.have
	job.phase = Phase.CONNECTING
	job.started = Time.get_ticks_msec()
	job.last = job.started
	if http.connect_to_host(host, port, TLSOptions.client() if https else null) != OK:
		_retry(job, "Server tidak terjangkau")


func _poll(job: Dictionary) -> void:
	var http: HTTPClient = job.http
	http.poll()
	var st := http.get_status()
	var now := Time.get_ticks_msec()
	match job.phase:
		Phase.CONNECTING:
			if st == HTTPClient.STATUS_CONNECTED:
				var headers := PackedStringArray(["Accept: application/octet-stream", "User-Agent: GamePetualang",
					"X-Client-Version: " + str(ProjectSettings.get_setting("application/config/version", ""))])
				if int(job.have) > 0:
					headers.append("Range: bytes=%d-" % int(job.have))
				if http.request(HTTPClient.METHOD_GET, job.path, headers) != OK:
					_retry(job, "Permintaan unduhan gagal dikirim")
					return
				job.phase = Phase.REQUESTING
				job.last = now
			elif st in [HTTPClient.STATUS_CANT_CONNECT, HTTPClient.STATUS_CANT_RESOLVE, HTTPClient.STATUS_CONNECTION_ERROR, HTTPClient.STATUS_TLS_HANDSHAKE_ERROR]:
				_retry(job, "Server tidak terjangkau")
			elif now - int(job.started) > CONNECT_TIMEOUT_MS:
				_retry(job, "Waktu menghubungi server habis")
		Phase.REQUESTING:
			if st == HTTPClient.STATUS_BODY or (st == HTTPClient.STATUS_CONNECTED and http.has_response()):
				_on_response(job)
			elif st != HTTPClient.STATUS_REQUESTING:
				_retry(job, "Koneksi terputus")
			elif now - int(job.last) > STALL_TIMEOUT_MS:
				_retry(job, "Server tidak menjawab")
		Phase.BODY:
			if st == HTTPClient.STATUS_BODY:
				_read_body(job, now)
			elif st == HTTPClient.STATUS_CONNECTED or st == HTTPClient.STATUS_DISCONNECTED:
				_complete(job)
			else:
				_retry(job, "Koneksi terputus")


func _read_body(job: Dictionary, now: int) -> void:
	var http: HTTPClient = job.http
	var got := 0
	while http.get_status() == HTTPClient.STATUS_BODY:
		var chunk := http.read_response_body_chunk()
		if chunk.is_empty():
			break
		if int(job.received) + chunk.size() > int(job.expected):
			_fail(job, "Server mengirim lebih banyak data daripada ukuran paket", false)
			return
		if not (job.file as FileAccess).store_buffer(chunk):
			_fail(job, "Berkas unduhan gagal ditulis (penyimpanan penuh?)", false)
			return
		job.received = int(job.received) + chunk.size()
		got += chunk.size()
		if fail_after_bytes > 0 and int(job.received) >= fail_after_bytes:
			fail_after_bytes = 0
			_retry(job, "Koneksi terputus (uji)")
			return
		if throttle_bytes_per_poll > 0 and got >= throttle_bytes_per_poll:
			break
		http.poll()
	if got > 0:
		job.last = now
		job.attempts = 0
		_note(job, "")
		progress.emit(job.id, int(job.received), int(job.expected))
	elif now - int(job.last) > STALL_TIMEOUT_MS:
		_retry(job, "Unduhan macet")


func _on_response(job: Dictionary) -> void:
	var http: HTTPClient = job.http
	var code := http.get_response_code()
	var have := int(job.have)
	if code == 206 and have > 0:
		var f := FileAccess.open(job.dest, FileAccess.READ_WRITE)
		if f == null:
			_fail(job, "Berkas sementara tidak bisa ditulis", false)
			return
		f.seek_end()
		job.file = f
		job.received = have
	elif code == 200:
		var f := FileAccess.open(job.dest, FileAccess.WRITE)  # server tidak mendukung Range: mulai dari 0
		if f == null:
			_fail(job, "Berkas sementara tidak bisa ditulis", false)
			return
		job.file = f
		job.received = 0
	elif code in [301, 302, 303, 307, 308]:
		var to := ""
		for h in http.get_response_headers():
			if h.to_lower().begins_with("location:"):
				to = h.substr(9).strip_edges()
		if int(job.redirects) <= 0 or _allowed_host(to) != "" or (str(job.cur_url).begins_with("https://") and not to.begins_with("https://")):
			_fail(job, "Pengalihan unduhan ditolak", false)
			return
		job.redirects = int(job.redirects) - 1
		_close(job)
		job.cur_url = to
		_connect(job)
		return
	elif code == 416 and not bool(job.retried_416):
		# Berkas sementara tidak cocok dengan server (mis. paket diganti): mulai ulang dari awal.
		job.retried_416 = true
		_close(job)
		DirAccess.remove_absolute(job.dest)
		_connect(job)
		return
	elif code >= 500 or code == 429 or code == 408:
		_retry(job, "Server menjawab %d" % code)
		return
	else:
		_fail(job, "Server menjawab %d" % code, false)
		return
	job.phase = Phase.BODY
	job.last = Time.get_ticks_msec()


func _complete(job: Dictionary) -> void:
	_close(job)
	var size := _size(job.dest)
	if size < int(job.expected):  # koneksi ditutup di tengah: sambung lagi dari sini
		_retry(job, "Koneksi terputus")
		return
	_jobs.erase(job.id)
	finished.emit(job.id, true, "", job.dest)


## Gangguan sementara: tunggu sebentar lalu sambung lagi dari .part. Setelah semua jatah habis baru gagal.
func _retry(job: Dictionary, why: String) -> void:
	_close(job)
	job.received = _size(job.dest)
	if int(job.attempts) >= retry_delays.size():
		_fail(job, "%s. Sudah dicoba %d kali; bagian yang terunduh (%s dari %s) disimpan dan bisa dilanjutkan." % [
			why, retry_delays.size(), _mb(job.received), _mb(job.expected)], true)
		return
	job.retry_at = Time.get_ticks_msec() + int(float(retry_delays[job.attempts]) * 1000.0)
	job.attempts = int(job.attempts) + 1
	job.phase = Phase.WAITING
	job.redirects = MAX_REDIRECTS if str(job.cur_url) != str(job.url) else job.redirects
	job.cur_url = job.url  # alamat hasil pengalihan bisa kedaluwarsa
	_note(job, "%s, menyambung lagi (%d/%d)" % [why, int(job.attempts), retry_delays.size()])


## keep_part: true = gangguan jaringan; berkas sementara disimpan agar bisa dilanjutkan.
func _fail(job: Dictionary, why: String, keep_part: bool) -> void:
	_close(job)
	_drop_system(job.id)
	_jobs.erase(job.id)
	if keep_part:
		resumable[job.id] = true
	else:
		DirAccess.remove_absolute(job.dest)
	finished.emit(job.id, false, why, "")


func _close(job: Dictionary) -> void:
	if job.file != null:
		(job.file as FileAccess).close()
		job.file = null
	if job.http != null:
		(job.http as HTTPClient).close()
		job.http = null


func _note(job: Dictionary, text: String) -> void:
	if str(job.note) != text:
		job.note = text
		note_changed.emit(job.id)


# --- Pengunduh sistem Android ----------------------------------------------------------------------

func _enqueue_system(job: Dictionary) -> bool:
	if system == null or not str(job.url).begins_with("https://"):
		return false
	var file_name := "unduh_%s_%d.bin" % [str(job.id).validate_filename(), int(Time.get_unix_time_from_system())]
	var r: Variant = system.enqueue(str(job.url), str(job.title) if str(job.title) != "" else str(job.id), file_name)
	if not (r is Dictionary) or not (r as Dictionary).has("id"):
		push_warning("[unduh] pengunduh Android tidak bisa dipakai; memakai pengunduh aplikasi")
		return false
	_system[job.id] = {"sys_id": int(r.id), "path": str(r.path), "dest": str(job.dest), "expected": int(job.expected)}
	_save_system()
	_to_system(job)
	return true


## Unduhan yang sama sudah diserahkan ke Android sebelum aplikasi ditutup: teruskan memantaunya.
func _attach_system(job: Dictionary) -> bool:
	if not _system.has(job.id):
		return false
	var rec: Dictionary = _system[job.id]
	if system == null or str(rec.dest) != str(job.dest) or int(rec.expected) != int(job.expected):
		_drop_system(job.id)  # versi lain: tidak dipakai lagi
		return false
	var q: Variant = system.query(int(rec.sys_id))
	if not (q is Dictionary) or int(q.status) in [0, SystemDownload.STATUS_FAILED]:
		_drop_system(job.id)
		return false
	_to_system(job)
	job.received = int(q.received)
	return true


func _to_system(job: Dictionary) -> void:
	job.phase = Phase.SYSTEM
	job.last = Time.get_ticks_msec()
	job.received = 0
	job.retry_at = 0  # waktu polling berikutnya
	job.errors = 0


func _poll_system(job: Dictionary, now: int) -> void:
	if now < int(job.retry_at):
		return
	job.retry_at = now + SYSTEM_POLL_MS
	var rec: Dictionary = _system.get(job.id, {})
	var q: Variant = system.query(int(rec.get("sys_id", 0))) if system != null else null
	if not (q is Dictionary):
		job.errors = int(job.errors) + 1
		if int(job.errors) >= 3:
			_system_to_http(job, "Pengunduh Android tidak menjawab")
		return
	job.errors = 0
	match int(q.status):
		0:
			_fail(job, "Unduhan dihentikan dari notifikasi Android", false)
		SystemDownload.STATUS_SUCCESSFUL:
			var ok := _size(rec.path) == int(job.expected) and DirAccess.copy_absolute(rec.path, job.dest) == OK
			if not ok:
				_system_to_http(job, "Hasil pengunduh Android tidak lengkap")
				return
			_drop_system(job.id)
			_jobs.erase(job.id)
			progress.emit(job.id, int(job.expected), int(job.expected))
			finished.emit(job.id, true, "", job.dest)
		SystemDownload.STATUS_FAILED:
			_system_to_http(job, "Pengunduh Android gagal (kode %d)" % int(q.reason))
		_:
			if int(q.received) > int(job.received):
				job.received = int(q.received)
				job.last = now
				progress.emit(job.id, int(job.received), int(job.expected))
			_note(job, "Menunggu koneksi internet" if int(q.status) == SystemDownload.STATUS_PAUSED else "")
			if now - int(job.last) > SYSTEM_STALL_MS:
				_system_to_http(job, "Pengunduh Android macet")


## Cadangan: lanjut dengan pengunduh aplikasi (dari .part bila ada).
func _system_to_http(job: Dictionary, why: String) -> void:
	push_warning("[unduh] %s: %s; memakai pengunduh aplikasi" % [job.id, why])
	_drop_system(job.id)
	_connect(job)


func _drop_system(id: String) -> void:
	if not _system.has(id):
		return
	var rec: Dictionary = _system[id]
	_system.erase(id)
	_save_system()
	if system != null:
		system.remove(int(rec.sys_id))
	if FileAccess.file_exists(rec.path):
		DirAccess.remove_absolute(rec.path)


func _load_system() -> void:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(SYSTEM_FILE)) if FileAccess.file_exists(SYSTEM_FILE) else null
	if v is Dictionary:
		for id: String in v:
			if v[id] is Dictionary and (v[id] as Dictionary).has_all(["sys_id", "path", "dest", "expected"]):
				_system[id] = v[id]


func _save_system() -> void:
	var f := FileAccess.open(SYSTEM_FILE, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_system))


static func _size(path: String) -> int:
	if not FileAccess.file_exists(path):
		return 0
	var f := FileAccess.open(path, FileAccess.READ)
	return f.get_length() if f != null else 0


static func _space_left() -> int:
	var d := DirAccess.open("user://")
	return d.get_space_left() if d != null else -1


static func _mb(bytes: int) -> String:
	return "%.1f MB" % (bytes / 1048576.0)
