extends Node
## Foto di controllo di un punto di un circuito (4/12/2026): costruisce il circuito come in gara e fotografa il punto
## --punto=x,y,z da --da=x,y,z. Mostra anche le forme di collisione (debug) per vedere cose solide e invisibili.
## Uso (CON finestra): Godot.exe --path <progetto> --resolution 1280x720 res://tools/foto_punto.tscn -- --level=coast --punto=286,26,20 --da=300,40,0 --out=C:/.../foto.png
func _v(t: String) -> Vector3:
	var p := t.split(","); return Vector3(float(p[0]), float(p[1]), float(p[2]))

func _ready() -> void:
	var livello := "coast"; var punto := Vector3.ZERO; var da := Vector3(0, 50, 0); var out := "user://punto.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
		elif a.begins_with("--punto="): punto = _v(a.substr(8))
		elif a.begins_with("--da="): da = _v(a.substr(5))
		elif a.begins_with("--out="): out = a.substr(6)
	get_tree().debug_collisions_hint = true
	StileB2.install(get_tree())
	var city: Track = Main.make_level(livello)
	add_child(city)
	for s in city.build_steps():
		(s[1] as Callable).call()
		await get_tree().process_frame
	city.setup_environment(self)
	var cam := Camera3D.new(); cam.far = 3000.0; add_child(cam); cam.current = true
	cam.global_position = da; cam.look_at(punto, Vector3.UP)
	for f in 30: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
