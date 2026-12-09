extends Node
## STRADA DEI CIRCUITI CON GODOT ROAD GENERATOR (4/12/2026, Stefano: "il road generator lo terrei per ultimo...
## prima creiamo tutto l'ambiente, poi gli appoggiamo sopra il road generator").
## Costruisce il circuito come in gara (per avere il tracciato `pts` e il terreno gia' fatto), poi mette un RoadPoint
## ogni 20 m esattamente sul tracciato (alla quota della strada di prima: il terreno attorno e' gia' sagomato su
## quella), 4 corsie da 3 m (12 m d'asfalto come prima) e banchine da 2,5 m, anello chiuso. Il plugin genera la
## strada; qui la si "cuoce" in mesh statiche con la collisione e il materiale B2 dell'asfalto (arte/stile/asfalto_manga.tres)
## e si salva in assets/strade/<circuito>.scn. In gara Mountain._build_road() usa questa al posto del nastro d'asfalto.
## Uso (CON finestra): Godot.exe --path <progetto> --resolution 320x200 res://tools/cuoci_strada.tscn -- --level=coast
const PASSO := 4             # un RoadPoint ogni 4 campioni (8 m): nei tornanti stretti con 20 m la strada si attorcigliava
var livello := "coast"

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
	OS.set_environment("NO_CUCINA_STRADA", "1")      # mentre si costruisce il circuito, la strada vecchia
	var city: Track = Main.make_level(livello)
	add_child(city)
	for s in city.build_steps():
		(s[1] as Callable).call()
		await get_tree().process_frame
	var mo := city as Mountain
	var conts := [await _anello(mo, 0.0)]
	# 4/12 (autostrada, Stefano): la seconda carreggiata, un altro anello di Road Generator a 4 corsie spostato di lato
	if mo.carreggiata_b != 0.0:
		conts.append(await _anello(mo, mo.carreggiata_b))
	for k in 5: await get_tree().process_frame
	# cottura: tutte le mesh della strada in un nodo statico, con collisione e asfalto B2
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
	print("[STRADA] %s: %d carreggiate, %d pezzi di strada cotti" % [livello, conts.size(), nm])
	get_tree().quit()


## Un anello chiuso di RoadPoint sul tracciato, spostato di `lato` metri a destra (0 = sul tracciato).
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
		var a: Vector3 = pts[m._k(i - 1)]; var b: Vector3 = pts[m._k(i + 1)]   # direzione vera del tracciato in quel punto
		var dir := (b - a).normalized()
		var rp = RP.new(); rp.name = "R_%04d" % i
		rp.lane_width = 3.0; rp.shoulder_width_l = 2.5; rp.shoulder_width_r = 2.5
		var td: Array[RoadPoint.LaneDir] = [RoadPoint.LaneDir.REVERSE, RoadPoint.LaneDir.REVERSE, RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD]
		if m.corsie == 2:   # 6/12: strada di campagna a 2 corsie (Rally Finland, Route 66)
			rp.lane_width = m.road_half; rp.shoulder_width_l = m.rail_offset - m.road_half - 0.1; rp.shoulder_width_r = rp.shoulder_width_l
			td = [RoadPoint.LaneDir.REVERSE, RoadPoint.LaneDir.FORWARD]
			if m.layout_id in ["riviera", "isola_man", "grecia", "tokyo", "sydney", "dubai"]:   # 6/12: in Francia la riga di mezzo e' bianca (il plugin la fa bianca solo a corsie nello stesso senso)
				td = [RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD]
		elif m.layout_id == "autostrada":   # 6/12: Autobahn, ogni carreggiata va in un solo senso: strisce tutte bianche
			td = [RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD, RoadPoint.LaneDir.FORWARD]
		rp.traffic_dir = td
		cont.add_child(rp)
		var x := Vector3.UP.cross(dir).normalized(); var y := dir.cross(x).normalized()
		rp.transform = Transform3D(Basis(x, y, dir), p + Vector3(0, 0.03, 0))
		# maniglie lunghe un terzo del tratto fino al prossimo punto (sulla carreggiata spostata le curve cambiano lunghezza)
		var j := m._k(i + PASSO)
		var mag := p.distance_to(pts[j] + m._right(j) * lato) / 3.0
		rp.prior_mag = mag; rp.next_mag = mag
		if prec != null: prec.connect_roadpoint(0, rp, 1)
		else: prima = rp
		prec = rp
	if not m.aperta: prec.connect_roadpoint(0, prima, 1)            # anello chiuso (6/12: i percorsi restano aperti)
	cont._auto_refresh = true
	cont.rebuild_segments(true)
	await get_tree().process_frame
	return cont
