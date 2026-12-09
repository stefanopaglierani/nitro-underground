extends SceneTree
## OSTACOLI INVISIBILI (4/12/2026, Stefano: "la tua macchina si stava scontrando contro qualcosa di invisibile").
## Costruisce un circuito e cerca tutte le forme di collisione (StaticBody3D e corpi rigidi fermi) che toccano la
## carreggiata (entro ROAD_HALF + VERGE dal centro del tracciato), esclusi terreno e strada. Per ognuna stampa il
## nodo, la posizione, la misura e se ha qualcosa di visibile vicino. Uso:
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
		if sh is ConcavePolygonShape3D or sh is HeightMapShape3D: continue      # terreno e strada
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
			print("[OSTACOLO] %s  a %s  dist %.1f  raggio %.1f  %s  mesh nel corpo: %d  nome: %s" % [corpo.get_class(), p.round(), dmin, r, sh.get_class(), vis, corpo.name])
	print("[OSTACOLI] %s: %d forme sulla carreggiata" % [livello, trovati])
	quit()
	return true
