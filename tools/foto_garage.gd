extends Node
## Photo of the first page of the menu (garage with the car) (5/12/2026, for the light calibration).
## Use (WITH a window): Godot.exe --path <project> --resolution 1280x720 res://tools/foto_garage.tscn -- --out=C:/.../garage.png
func _ready() -> void:
	var out := "user://garage.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	var m: Node = (load("res://scenes/menu.tscn") as PackedScene).instantiate()
	add_child(m)
	for f in 90: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
