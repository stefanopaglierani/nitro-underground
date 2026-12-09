extends Node
## CHI C'E' QUI? (4/12/2026) Costruisce il circuito e, attorno a --punto=x,y,z, elenca le forme di collisione (con
## misura e corpo) e le cose visibili (mesh e multimesh) che ci passano entro --raggio metri. Serve a capire se un
## ostacolo trovato da tools/sonda_strada.gd ha qualcosa da vedere oppure e' invisibile.
## Uso: Godot_console.exe --headless --path <progetto> res://tools/chi_ce.tscn -- --level=coast --punto=339,14,-52
func _v(t: String) -> Vector3:
	var p := t.split(","); return Vector3(float(p[0]), float(p[1]), float(p[2]))

func _ready() -> void:
	var livello := "coast"; var punto := Vector3.ZERO; var raggio := 4.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
		elif a.begins_with("--punto="): punto = _v(a.substr(8))
		elif a.begins_with("--raggio="): raggio = float(a.substr(9))
	var city: Track = Main.make_level(livello)
	add_child(city)
	for s in city.build_steps():
		(s[1] as Callable).call()
		await get_tree().process_frame
	for f in 3: await get_tree().physics_frame
	var q := PhysicsShapeQueryParameters3D.new()
	var sf := SphereShape3D.new(); sf.radius = raggio; q.shape = sf; q.transform = Transform3D(Basis(), punto)
	q.collide_with_areas = true
	for h in get_viewport().world_3d.direct_space_state.intersect_shape(q, 64):
		var c: Node = h.collider
		var cs: Node = c.get_child(h.shape) if h.shape < c.get_child_count() else null
		var info := ""
		if cs is CollisionShape3D:
			var sh: Shape3D = (cs as CollisionShape3D).shape
			info = "%s %s a %s" % [sh.get_class(), (sh as BoxShape3D).size if sh is BoxShape3D else "", (cs as CollisionShape3D).global_position.round()]
		print("[FORMA] %s / %s (%s)  %s  script:%s" % [c.get_parent().name, c.name, c.get_class(), info, c.get_parent().get_script().resource_path if c.get_parent().get_script() else "-"])
	for g in city.find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		if not gi.is_visible_in_tree(): continue
		if gi is MultiMeshInstance3D:
			var mm := (gi as MultiMeshInstance3D).multimesh
			if mm == null or mm.mesh == null: continue
			for i in mm.instance_count:
				var xf := gi.global_transform * mm.get_instance_transform(i)
				var b: AABB = xf * mm.mesh.get_aabb()
				if b.grow(1.0).has_point(punto) or xf.origin.distance_to(punto) < raggio:
					print("[VISTO] multimesh %s #%d %s a %s" % [gi.get_parent().name + "/" + gi.name, i, mm.mesh.resource_path, xf.origin.round()])
		else:
			var b2: AABB = gi.global_transform * gi.get_aabb()
			if b2.grow(1.0).has_point(punto):
				print("[VISTO] %s (%s) aabb %s" % [gi.get_path(), gi.get_class(), b2])
	if OS.get_cmdline_user_args().has("--colonna"):
		# cosa c'e' sulla verticale del punto: triangoli delle mesh della strada e delle forme di collisione della strada
		var dall_alto := punto + Vector3(0, 50, 0)
		for mi in city.find_children("*", "MeshInstance3D", true, false):
			if mi.get_parent().name != "StradaCotta": continue
			var xf: Transform3D = (mi as MeshInstance3D).global_transform
			var f: PackedVector3Array = (mi as MeshInstance3D).mesh.get_faces()
			for i in range(0, f.size(), 3):
				var r = Geometry3D.ray_intersects_triangle(dall_alto, Vector3.DOWN, xf * f[i], xf * f[i + 1], xf * f[i + 2])
				if r != null: print("[COLONNA] mesh %s y=%.2f" % [mi.name, (r as Vector3).y])
		for cs in city.find_children("*", "CollisionShape3D", true, false):
			var sh = (cs as CollisionShape3D).shape
			if not (sh is ConcavePolygonShape3D): continue
			var xf2: Transform3D = (cs as CollisionShape3D).global_transform
			var f2: PackedVector3Array = (sh as ConcavePolygonShape3D).get_faces()
			for i in range(0, f2.size(), 3):
				var r2 = Geometry3D.ray_intersects_triangle(dall_alto, Vector3.DOWN, xf2 * f2[i], xf2 * f2[i + 1], xf2 * f2[i + 2])
				if r2 != null: print("[COLONNA] forma %s/%s y=%.2f" % [cs.get_parent().get_parent().name, cs.get_parent().name, (r2 as Vector3).y])
		var rq := PhysicsRayQueryParameters3D.create(dall_alto, punto - Vector3(0, 50, 0))
		print("[COLONNA] raggio fisico: %s" % get_viewport().world_3d.direct_space_state.intersect_ray(rq))
	if OS.get_cmdline_user_args().has("--case"):
		# per ogni scatola-casa: la mesh visibile piu' vicina (per vedere se la casa c'e' davvero)
		var mesh_tutte := city.find_children("*", "MeshInstance3D", true, false)
		for cs in city.find_children("*", "CollisionShape3D", true, false):
			var sh: Shape3D = (cs as CollisionShape3D).shape
			if not (sh is BoxShape3D) or (sh as BoxShape3D).size.y < 5.0: continue
			var c: Vector3 = (cs as CollisionShape3D).global_position
			var best := INF; var chi := ""
			for mi in mesh_tutte:
				if (mi as MeshInstance3D).get_parent().name == "StradaCotta" or (mi as MeshInstance3D).get_aabb().size.x > 100: continue
				var b: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
				var d := Vector2(b.get_center().x - c.x, b.get_center().z - c.z).length()
				if d < best: best = d; chi = "%s vis=%s" % [mi.get_path(), (mi as MeshInstance3D).is_visible_in_tree()]
			print("[CASA] scatola a %s misura %s: mesh piu' vicina a %.1f m: %s" % [c.round(), (sh as BoxShape3D).size.round(), best, chi])
	get_tree().quit()
