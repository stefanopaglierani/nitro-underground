extends Node
## Test aid (11/12/2026): pictures of the loading page of each circuit at a few percentages.
## Godot --path . --resolution 1280x720 res://tools/foto_caricamento.tscn -- --out=<dir> [--ids=a,b] [--fasi=0,50,100]

func _ready() -> void:
	var out := "user://"
	var ids: Array = Main.CAMPAIGN.map(func(c): return c[0])
	var fasi := [0, 37, 100]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		if a.begins_with("--ids="):
			ids = Array(a.substr(6).split(","))
		if a.begins_with("--fasi="):
			fasi = Array(a.substr(7).split(",")).map(func(x): return int(x))
	for id in ids:
		Main.level = id
		var hud := Hud.new()
		add_child(hud)
		await get_tree().process_frame
		for f in fasi:
			hud.show_loading("Building the track", f / 100.0)
			hud._door_shown = f / 100.0
			hud._place_door(f / 100.0)
			await get_tree().process_frame
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/car_%s_%03d.jpg" % [out, id, f], 0.85)
		hud.queue_free()
		await get_tree().process_frame
	get_tree().quit()
