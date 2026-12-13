extends Node3D
## Photos of the visible damage (11/12/2026): each car clean, with light dents, heavy ones with smoke, without the hood.
## Use (WITH a window): Godot.exe --path <project> --resolution 1280x720 res://tools/foto_danni.tscn -- --out=C:/folder [--auto=id,id] [--fasi=0,1,2,3]
## Saves <out>/<id>_<phase>.png and writes in the console where it found the hood.

var cam: Camera3D

func _ready() -> void:
	var out := "user://danni"
	var auto: Array = CarCatalog.GARAGE + CarCatalog.TRAFFIC
	var fasi := [0, 1, 2, 3]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--auto="): auto = Array(a.substr(7).split(","))
		if a.begins_with("--fasi="): fasi = Array(a.substr(7).split(",")).map(func(x): return int(x))
	DirAccess.make_dir_recursive_absolute(out)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.72, 0.9)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.6, 0.62, 0.7)
	add_child(env)
	var sole := DirectionalLight3D.new(); sole.rotation_degrees = Vector3(-50, -35, 0); sole.shadow_enabled = true
	add_child(sole)
	var terra := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); terra.mesh = pm
	var tm := StandardMaterial3D.new(); tm.albedo_color = Color(0.35, 0.36, 0.38); pm.material = tm
	add_child(terra)
	var suolo := StaticBody3D.new(); suolo.collision_layer = TrafficCar.WORLD_LAYER
	var cs := CollisionShape3D.new(); var ws := WorldBoundaryShape3D.new(); cs.shape = ws; suolo.add_child(cs); add_child(suolo)
	StileB2.install(get_tree(), -sole.global_transform.basis.z)
	cam = Camera3D.new(); cam.fov = 40; add_child(cam)
	for id in auto:
		var corpo := RigidBody3D.new(); corpo.freeze = true; add_child(corpo)
		var mod := CarModel.build(Color(0, 0, 0, 0), id)
		corpo.add_child(mod)
		var t0 := Time.get_ticks_msec()
		var d := DanniVisivi.applica(corpo, mod)
		var ms := Time.get_ticks_msec() - t0
		var box: AABB = d._box
		print("%s: hood %s  (%d ms)" % [id, str(d._cofano.get("box", "NONE")), ms])
		var L := box.size.z
		cam.global_position = Vector3(box.size.x * 0.9 + 1.4, box.end.y + 1.3, box.position.z - L * 0.45 - 1.4)
		cam.look_at(box.get_center() + Vector3(0, -0.25, -L * 0.15))
		for f in [0, 1, 2, 3]:
			if f == 1:
				# light: a guardrail on the side, a 40 km/h hit at the front left
				d.colpo(mod.global_transform * Vector3(box.end.x, 0.6, box.get_center().z), 5.0)
				d.colpo(mod.global_transform * Vector3(box.position.x + 0.3, 0.5, box.position.z), 7.5)
				d.totale(12.5)
			elif f == 2:
				# heavy: three hard hits in front and one on the side, black smoke
				for k in 3: d.colpo(mod.global_transform * Vector3(box.get_center().x + 0.2, 0.6, box.position.z), 10.0)
				d.colpo(mod.global_transform * Vector3(box.position.x, 0.7, box.get_center().z + 0.5), 18.0)
				d.colpo(mod.global_transform * Vector3(box.end.x, 0.6, box.end.z - 0.4), 15.0)
				d.totale(92.0)
			elif f == 3:
				d._fronte = 100.0; d._controlla_cofano()
			if f in fasi:
				for k in (40 if f >= 2 else 8): await get_tree().process_frame
				if f == 3: for k in 4: await get_tree().physics_frame
				get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [out, id, f])
		corpo.queue_free()
		for n in get_children():
			if n is RigidBody3D and n.name.begins_with("CofanoStaccato"): n.queue_free()
		await get_tree().process_frame
	get_tree().quit()
