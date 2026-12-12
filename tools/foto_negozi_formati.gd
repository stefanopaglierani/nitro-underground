extends Node
## Test aid (11/12/2026, NR-UI-002): opens the real window at a smaller size / other shape, then shows garage,
## dealer and workshop and saves a picture of each. Test save only.
## Use: Godot.exe --path <project> res://tools/foto_negozi_formati.tscn -- --partita=user://prova-negozi.cfg --out=<dir> --dim=1024x768
var out := "user://"

func _ready() -> void:
	var dim := Vector2i(1024, 768)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--dim="): dim = Vector2i(int(a.substr(6).get_slice("x", 0)), int(a.substr(6).get_slice("x", 1)))
	SaveGame._scegli_file()
	if not SaveGame.file.begins_with("user://prova"):
		get_tree().quit(); return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	await get_tree().process_frame
	get_window().size = dim
	await get_tree().create_timer(0.5).timeout
	for scena in ["menu", "dealer", "workshop"]:
		var s: Control = load("res://scenes/%s.tscn" % scena).instantiate()
		add_child(s)
		await get_tree().create_timer(2.5).timeout
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		print("[formati] %s %s" % [scena, im.get_size()])
		im.save_png("%s/fmt_%s_%dx%d.png" % [out, scena, dim.x, dim.y])
		s.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().quit()
