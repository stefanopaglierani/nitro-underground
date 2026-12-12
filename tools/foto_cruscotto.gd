extends Node
## Test aid (11/12/2026): the HUD (minimap, dashboard V3, standings) laid out in SubViewports with the logical sizes
## the game gets on other screen shapes (base 1280x720, stretch "expand"): 16:9, 16:10, 21:9, 4:3.
## Use: Godot.exe --path <project> res://tools/foto_cruscotto.tscn -- --out=<dir>
var out := "user://"

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	var nomi := []
	for i in 10: nomi.append("DRIVER %d" % (i + 1))
	for dim in [Vector2i(1280, 720), Vector2i(1280, 800), Vector2i(1680, 720), Vector2i(1280, 960)]:
		var sv := SubViewport.new(); sv.size = dim * 2; sv.size_2d_override = dim; sv.size_2d_override_stretch = true
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(sv)
		var bg := ColorRect.new(); bg.color = Color(0.35, 0.4, 0.45); bg.size = Vector2(dim); sv.add_child(bg)
		var h := HudGuida.new(); sv.add_child(h)
		h.classifica.imposta("LAP 1/3", nomi, 9)
		await get_tree().process_frame
		h._disponi()
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		sv.get_texture().get_image().save_png("%s/hud_%dx%d.png" % [out, dim.x, dim.y])
		var c: Control = h.cruscotto
		var r := Rect2(c.position + Vector2(15, 25) * c.scale, Vector2(690, 220) * c.scale)
		var m := Rect2(h.minimappa.position, h.minimappa.size * h.minimappa.scale)
		var k := Rect2(h.classifica.position, h.classifica.size * h.classifica.scale)
		print("[cruscotto] %dx%d cornice %s  tocca minimappa %s  tocca classifica %s  dentro lo schermo %s" % [dim.x, dim.y, r, r.intersects(m), r.intersects(k), Rect2(Vector2.ZERO, Vector2(dim)).encloses(r)])
		sv.queue_free()
	get_tree().quit()
