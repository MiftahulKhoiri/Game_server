extends Node3D
## Akar arena: menyelaraskan langit, basah, dan malam dengan Atmosphere/Environment arena (battle.gd tidak perlu tahu).
var _t := 0.0


func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.5
	var A: GDScript = load("res://games/the_last_dragon_2/scripts/atmosphere.gd")
	(load("res://games/the_last_dragon_2/scripts/visual/luar.gd") as GDScript).suasana(self, A.night())
