extends SceneTree
## INVISIBLE OBSTACLES (4/12/2026, Stefano: "your car was crashing into something invisible").
## Builds a circuit and looks for all the collision shapes (StaticBody3D and resting rigid bodies) that touch the
## carriageway (within ROAD_HALF + VERGE of the track centre), terrain and road excluded. For each one it prints the
## node, the position, the size and whether it has something visible nearby. Use:
##   Godot_console.exe --headless --path <progetto> -s res://tools/cerca_ostacoli.gd -- --level=coast
var livello := "coast"
var f := 0

func _process(_d):
	f += 1
	if f < 2: return false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
	var city: Track = Main.make_level(livello)
	root.add_child(city)
	for s in city.build_steps(): (s[1] as Callable).call()
	var m := city as Mountain
	var pts: Array = m.pts
	var bordo := Mountain.ROAD_HALF + Mountain.VERGE
	var trovati := 0
	for cs in city.find_children("*", "CollisionShape3D", true, false):
		var corpo := cs.get_parent()
		if not (corpo is StaticBody3D or corpo is RigidBody3D): continue
		var sh: Shape3D = (cs as CollisionShape3D).shape
		if sh is ConcavePolygonShape3D or sh is HeightMapShape3D: continue      # terrain and road
		var p: Vector3 = (cs as CollisionShape3D).global_position
		var dmin := INF
		for i in range(0, pts.size(), 2):
			dmin = minf(dmin, Vector2(p.x - pts[i].x, p.z - pts[i].z).length())
		var r := 0.0
		if sh is BoxShape3D: r = maxf((sh as BoxShape3D).size.x, (sh as BoxShape3D).size.z) / 2.0
		elif sh is CylinderShape3D: r = (sh as CylinderShape3D).radius
		elif sh is SphereShape3D: r = (sh as SphereShape3D).radius
		elif sh is CapsuleShape3D: r = (sh as CapsuleShape3D).radius
		if dmin - r < bordo:
			trovati += 1
			var vis := corpo.find_children("*", "GeometryInstance3D", true, false).size()
			print("[OSTACOLO] %s  at %s  dist %.1f  radius %.1f  %s  meshes in the body: %d  name: %s" % [corpo.get_class(), p.round(), dmin, r, sh.get_class(), vis, corpo.name])
	print("[OSTACOLI] %s: %d shapes on the carriageway" % [livello, trovati])
	quit()
	return true
