extends Node
## Test aid (11/12/2026): the world map of the tracks drawn at other screen shapes, to check that
## dots and labels stay on the picture. -- --out=<dir>

func _ready() -> void:
	var out := "user://"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
	for dim in [Vector2i(1280, 720), Vector2i(1440, 1000), Vector2i(1600, 720), Vector2i(1024, 768)]:
		var vp := SubViewport.new()
		vp.size = dim
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)
		var bg := TextureRect.new()
		bg.texture = load("res://assets/ui/circuits_bg.jpg")
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.size = Vector2(dim)
		vp.add_child(bg)
		var root := Control.new()
		root.size = Vector2(dim)
		vp.add_child(root)
		root.add_child(MappaCircuiti.new())
		for i in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("%s/mappa_%dx%d.png" % [out, dim.x, dim.y])
		vp.queue_free()
	get_tree().quit()
