extends Node
## CIRCUIT ROADS WITH GODOT ROAD GENERATOR (4/12/2026, Stefano: "I would keep the road generator for last...
## first we create the whole environment, then we lay the road generator on top of it").
## Builds the circuit as in the race (to have the track `pts` and the terrain already made), then puts a RoadPoint
## every 20 m exactly on the track (at the height of the old road: the terrain around is already shaped on
## it), 4 lanes of 3 m (12 m of asphalt as before) and 2.5 m shoulders, closed loop. The plugin generates the
## road; here it is "baked" into static meshes with collision and the B2 asphalt material (arte/stile/asfalto_manga.tres)
## and saved in assets/strade/<circuit>.scn. In the race Mountain._build_road() uses this instead of the asphalt ribbon.
## Use (WITH a window): Godot.exe --path <project> --resolution 320x200 res://tools/cuoci_strada.tscn -- --level=coast
const PASSO := 4             # a RoadPoint every 4 samples (8 m): in tight hairpins with 20 m the road twisted
var livello := "coast"

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
	OS.set_environment("NO_CUCINA_STRADA", "1")      # while the circuit is built, the old road
	var city: Track = Main.make_level(livello)
	add_child(city)
	for s in city.build_steps():
		(s[1] as Callable).call()
		await get_tree().process_frame
	var mo := city as Mountain
	var conts := [await _anello(mo, 0.0)]
	# 4/12 (motorway, Stefano): the second carriageway, another 4-lane Road Generator loop moved sideways
	if mo.carreggiata_b != 0.0:
		conts.append(await _anello(mo, mo.carreggiata_b))
	for k in 5: await get_tree().process_frame
	# baking: all the road meshes in a static node, with collision and B2 asphalt
	var asfalto: Material = load("res://arte/stile/asfalto_manga.tres")
	var radice := Node3D.new(); radice.name = "StradaCotta"
	var corpo := StaticBody3D.new(); corpo.name = "Collisione"; radice.add_child(corpo); corpo.owner = radice
	var nm := 0
	for mi in conts.reduce(func(acc, c): return acc + c.find_children("*", "MeshInstance3D", true, false), []):
		var m: Mesh = (mi as MeshInstance3D).mesh
		if m == null: continue
		var copia := MeshInstance3D.new(); copia.mesh = m; copia.transform = (mi as MeshInstance3D).global_transform
		for s in m.get_surface_count(): copia.set_surface_override_material(s, asfalto)
		radice.add_child(copia); copia.owner = radice
		var cs := CollisionShape3D.new(); cs.shape = m.create_trimesh_shape(); cs.transform = copia.transform
		corpo.add_child(cs); cs.owner = radice; nm += 1
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/strade"))
	var ps := PackedScene.new(); ps.pack(radice)
	ResourceSaver.save(ps, "res://assets/strade/%s.scn" % livello)
	print("[STRADA] %s: %d carriageways, %d road pieces baked" % [livello, conts.size(), nm])
	get_tree().quit()


## A closed loop of RoadPoints on the track, moved `lato` metres to the right (0 = on the track).
func _anello(m: Mountain, lato: float) -> Node:
	var pts: Array = m.pts
	var n := pts.size()
	var cont = load("res://addons/road-generator/nodes/road_container.gd").new(); cont.name = "Strada%d" % get_child_count()
	add_child(cont)
	var RP = load("res://addons/road-generator/nodes/road_point.gd")
	cont._auto_refresh = false
	var prima = null; var prec = null
	for i in range(0, n - PASSO / 2, PASSO):
		var p: Vector3 = pts[i] + m._right(i) * lato
		var a: Vector3 = pts[m._k(i - 1)]; var b: Vector3 = pts[m._k(i + 1)]   # real direction of the track at that point
		var dir := (b - a).normalized()
		var rp = RP.new(); rp.name = "R_%04d" % i
		rp.lane_width = 3.0; rp.shoulder_width_l = 2.5; rp.shoulder_width_r = 2.5
		var td: Array[RoadPoint.LaneDir] = [RoadPoint.LaneDir.REVERSE, RoadPoint.LaneDir.REVERSE, RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD]
		if m.corsie == 2:   # 6/12: two-lane country road (Rally Finland, Route 66)
			rp.lane_width = m.road_half; rp.shoulder_width_l = m.rail_offset - m.road_half - 0.1; rp.shoulder_width_r = rp.shoulder_width_l
			td = [RoadPoint.LaneDir.REVERSE, RoadPoint.LaneDir.FORWARD]
			if m.layout_id in ["riviera", "isola_man", "grecia", "tokyo", "sydney", "dubai"]:   # 6/12: in France the centre line is white (the plugin makes it white only with lanes in the same direction)
				td = [RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD]
		elif m.layout_id == "autostrada":   # 6/12: Autobahn, each carriageway goes one way only: all white lines
			td = [RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD]
		rp.traffic_dir = td
		cont.add_child(rp)
		var x := Vector3.UP.cross(dir).normalized(); var y := dir.cross(x).normalized()
		rp.transform = Transform3D(Basis(x, y, dir), p + Vector3(0, 0.03, 0))
		# handles a third as long as the stretch to the next point (on the shifted carriageway the curves change length)
		var j := m._k(i + PASSO)
		var mag := p.distance_to(pts[j] + m._right(j) * lato) / 3.0
		rp.prior_mag = mag; rp.next_mag = mag
		if prec != null: prec.connect_roadpoint(0, rp, 1)
		else: prima = rp
		prec = rp
	if not m.aperta: prec.connect_roadpoint(0, prima, 1)            # closed loop (6/12: point-to-point routes stay open)
	cont._auto_refresh = true
	cont.rebuild_segments(true)
	await get_tree().process_frame
	return cont
