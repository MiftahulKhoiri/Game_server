extends Node3D
## Penanda tujuan di dunia: tiang cahaya lembut + kotak parkir di tanah.

var _tiang: MeshInstance3D
var _kotak: MeshInstance3D


func _ready() -> void:
	visible = false
	_tiang = MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 1.0
	c.bottom_radius = 1.0
	c.height = 26.0
	c.radial_segments = 24
	c.rings = 1
	c.cap_top = false
	c.cap_bottom = false
	_tiang.mesh = c
	_tiang.position.y = 13.0
	_tiang.material_override = _bahan("res://games/juragan_cargo/shader/tiang.gdshader")
	add_child(_tiang)
	_kotak = MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(3.6, 7.4)
	_kotak.mesh = q
	_kotak.position.y = 0.09
	_kotak.material_override = _bahan("res://games/juragan_cargo/shader/parkir.gdshader")
	add_child(_kotak)
	for m in [_tiang, _kotak]:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _bahan(p: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(p)
	return m


func di(t: Transform3D) -> void:
	visible = true
	global_transform = t


func sembunyi() -> void:
	visible = false


func _process(_dt: float) -> void:
	if not visible:
		return
	# tiang memudar saat kendaraan sudah dekat supaya tidak menghalangi
	var k := get_viewport().get_camera_3d()
	if k != null:
		var d := k.global_position.distance_to(global_position)
		(_tiang.material_override as ShaderMaterial).set_shader_parameter("kuat", clampf((d - 9.0) / 22.0, 0.0, 1.0))
