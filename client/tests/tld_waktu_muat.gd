extends RefCounted
## Ukur waktu pindah peta dan macet terpanjang (alat pengembang). Lewat tld_foto.gd: PETA="hutan_lebat,istana_kegelapan" LAMA=1 = cara langsung.
var maks := 0
func run(tree: SceneTree, w: Node, _snap: Callable) -> void:
	var Mu = load("res://games/the_last_dragon_2/scripts/visual/muat.gd")
	load("res://games/the_last_dragon_2/scripts/visual/mutu.gd").otomatis = false
	await tree.create_timer(2.0).timeout
	for m in OS.get_environment("PETA").split(","):
		var t0 := Time.get_ticks_msec()
		var lalu := t0
		maks = 0
		if OS.get_environment("LAMA") != "":
			Mu._pegang.clear()
			Mu._pegang_peta = ""
			w._pindah_peta(m, Vector2i(10, 20))
		else:
			w._go_to_map(m, Vector2i(10, 20))
		for i in 400:
			await tree.process_frame
			var k := Time.get_ticks_msec()
			maks = maxi(maks, k - lalu)
			lalu = k
			if i > 4 and not w._pindah: break
		var t1 := Time.get_ticks_msec()
		for i in 4:
			await tree.process_frame
			var k := Time.get_ticks_msec()
			maks = maxi(maks, k - lalu)
			lalu = k
		print("MUAT %s total=%dms macet=%dms vram=%dMB" % [m, t1 - t0, maks, RenderingServer.get_rendering_info(5) / 1048576])
		await tree.create_timer(1.0).timeout
