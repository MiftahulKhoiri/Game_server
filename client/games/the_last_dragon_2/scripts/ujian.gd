extends RefCounted
## Kemajuan ujian wilayah dan potongan harga. Session (di APK) memuat skrip res://games/adventure untuk ini, yang tidak
## ada bila The Last Dragon pertama tidak terpasang; karena itu game ini memakai hitungannya sendiri.
const Maps := preload("res://games/the_last_dragon_2/scripts/maps.gd")


static func _ses() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("Session")


static func kemajuan(map_id: String) -> Dictionary:
	var st: Dictionary = _ses().player.get("state", {})
	if map_id == "hutan_lebat":
		return st.get("hutan", {"wave": 0, "kills": 0})
	var tr: Dictionary = st.get("trials", {})
	if tr.has(map_id):
		return tr[map_id]
	var nxt := str(Maps.TRIALS.get(map_id, {}).get("next", ""))
	if nxt != "" and (st.get("visited", []) as Array).has(nxt):
		return {"wave": 3, "kills": 0}
	return {"wave": 0, "kills": 0}


static func trial_wave(map_id: String) -> int:
	return int(kemajuan(map_id).get("wave", 0))


static func trial_kills(map_id: String) -> int:
	return int(kemajuan(map_id).get("kills", 0))


static func trial_boss_ready(map_id: String) -> bool:
	var w := trial_wave(map_id)
	return w < 3 and trial_kills(map_id) >= int(_ses().stage_need(w))


static func shop_discount(shop: String) -> int:
	var s := _ses()
	var keeper: String = s.SHOP_KEEPERS.get(shop, "")
	var d: int = s.REP_DISCOUNT if keeper != "" and s.rep_points(keeper) >= s.REP_BEST else 0
	return d + (10 if load("res://games/the_last_dragon_2/scripts/atmosphere.gd").market_active() else 0)
