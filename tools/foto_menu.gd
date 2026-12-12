extends Node
## Photo of the menu with the row of circuits open (4/12/2026). Use (WITH a window):
## Godot.exe --path <progetto> --resolution 1600x900 res://tools/foto_menu.tscn -- --out=C:/.../menu.png [--scorri=600]
## --scorri: moves the scrolling row by that many pixels before the photo.
func _ready() -> void:
	var out := "user://menu.png"
	var scorri := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scorri="): scorri = int(a.substr(9))
	var m: Node = (load("res://scenes/menu.tscn") as PackedScene).instantiate()
	add_child(m)
	for f in 40: await get_tree().process_frame
	m.call("_mostra_circuiti", true)
	for f in 10: await get_tree().process_frame
	for sc in m.find_children("*", "ScrollContainer", true, false):
		(sc as ScrollContainer).scroll_horizontal = scorri
	for f in 10: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
