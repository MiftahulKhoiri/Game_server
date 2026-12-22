extends RefCounted
## Jembatan ke android.app.DownloadManager (0.88.0): unduhan dijalankan proses sistem Android, jadi tetap jalan
## dengan notifikasi progres walau aplikasi diminimalkan, layar mati, atau aplikasi ditutup. Hanya membungkus
## panggilan Java; keputusan (kapan dipakai, kapan beralih ke pengunduh biasa) ada di download_manager.gd.
##
## Batas sistem: DownloadManager menolak http:// biasa untuk aplikasi tanpa usesCleartextTraffic (templat Godot
## tanpa gradle tidak memilikinya), jadi hanya dipakai untuk https://. Alamat LAN memakai pengunduh biasa.
##
## PENTING (sama seperti updater.gd): panggilan Java yang argumennya tidak cocok MENGHENTIKAN fungsi dan
## mengembalikan null tanpa pesan. Karena itu pemanggil menganggap hasil null = gagal, dan null tidak pernah
## dioper ke parameter String/array.

const STATUS_PENDING := 1
const STATUS_RUNNING := 2
const STATUS_PAUSED := 4
const STATUS_SUCCESSFUL := 8
const STATUS_FAILED := 16
const VISIBILITY_VISIBLE := 0  # notifikasi selama mengunduh, hilang setelah selesai


static func supported() -> bool:
	return OS.get_name() == "Android" and Engine.has_singleton("AndroidRuntime")


static func _ctx() -> Variant:
	return Engine.get_singleton("AndroidRuntime").getApplicationContext()


static func _manager() -> Variant:
	return _ctx().getSystemService("download")


## Kesalahan Java terakhir (dan membuangnya); "" bila tidak ada.
static func _java_error() -> String:
	var ex: Variant = JavaClassWrapper.get_exception()
	return "" if ex == null else str(ex.toString())


## Masukkan unduhan ke antrean sistem. {"id": int, "path": String} bila berhasil; {} / null bila gagal.
## Berkas ditulis ke folder milik aplikasi (Android/data/<paket>/files), tanpa izin penyimpanan.
func enqueue(url: String, title: String, file_name: String) -> Variant:
	_java_error()
	var ctx: Variant = _ctx()
	var dm: Variant = _manager()
	if ctx == null or dm == null:
		return {}
	var dir: Variant = ctx.getExternalFilesDir("")
	if dir == null:
		return {}
	var path := str(dir.getAbsolutePath()) + "/" + file_name
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	var Uri: Variant = JavaClassWrapper.wrap("android.net.Uri")
	var uri: Variant = Uri.parse(url)
	var Request: Variant = JavaClassWrapper.wrap("android.app.DownloadManager$Request")
	# Nama konstruktor kelas dalam memuat "$", jadi harus lewat call().
	var req: Variant = Request.call("DownloadManager$Request", uri)
	if req == null:
		return {}
	req.setTitle(title)
	req.setDescription("Game server")
	req.setNotificationVisibility(VISIBILITY_VISIBLE)
	req.setDestinationInExternalFilesDir(ctx, "", file_name)
	if _java_error() != "":
		return {}
	var id: Variant = dm.enqueue(req)
	if id == null or _java_error() != "" or int(id) <= 0:
		return {}
	return {"id": int(id), "path": path}


## Keadaan unduhan: {"status", "received", "total", "reason"}; {"status": 0} bila sudah tidak ada (mis. dihapus
## pemain dari notifikasi); null bila panggilan Java gagal.
func query(id: int) -> Variant:
	_java_error()
	var Query: Variant = JavaClassWrapper.wrap("android.app.DownloadManager$Query")
	var q: Variant = Query.call("DownloadManager$Query")
	q.setFilterById(PackedInt64Array([id]))
	var cur: Variant = _manager().query(q)
	if cur == null:
		return null
	if not bool(cur.moveToFirst()):
		cur.close()
		return {"status": 0, "received": 0, "total": 0, "reason": 0}
	var out := {}
	for pair: Array in [["status", "status"], ["received", "bytes_so_far"], ["total", "total_size"], ["reason", "reason"]]:
		out[pair[0]] = int(cur.getLong(int(cur.getColumnIndex(pair[1]))))
	cur.close()
	return out if _java_error() == "" else null


## Hentikan (bila masih jalan) dan hapus catatan + berkasnya.
func remove(id: int) -> void:
	_manager().remove(PackedInt64Array([id]))
	_java_error()
