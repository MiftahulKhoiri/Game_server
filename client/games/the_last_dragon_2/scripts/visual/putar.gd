extends MeshInstance3D
## Baling kincir: berputar pelan mengikuti angin.
var laju := 0.35


func _process(delta: float) -> void:
	rotation.z -= delta * laju
