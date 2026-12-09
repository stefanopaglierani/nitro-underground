extends Node
## CHI PESA DI PIU' NELLA SCENA? (4/12/2026, lavoro sugli FPS). Costruisce un circuito come in gara e somma i
## triangoli di tutto quello che si disegna (mesh e MultiMesh, copie comprese), raggruppati per nodo padre e per mesh,
## con il numero di superfici (= draw call) e la distanza di vista. Stampa i 30 gruppi piu' pesanti.
## Uso: Godot_console.exe --headless --path <progetto> res://tools/conta_scena.tscn -- --level=night
var livello := "night"
var gruppi := {}

func _tri(m: Mesh) -> int:
	var t := 0
	if m == null: return 0
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var idx = a[Mesh.ARRAY_INDEX]
		t += (idx.size() if idx != null and idx.size() > 0 else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return t

func _visita(n: Node) -> void:
	if n is GeometryInstance3D and (n as GeometryInstance3D).visible:
		var g := n as GeometryInstance3D
		var m: Mesh = null; var copie := 1
		if g is MeshInstance3D: m = (g as MeshInstance3D).mesh
		elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh:
			m = (g as MultiMeshInstance3D).multimesh.mesh; copie = (g as MultiMeshInstance3D).multimesh.visible_instance_count
			if copie < 0: copie = (g as MultiMeshInstance3D).multimesh.instance_count
		if m:
			var nome := "%s | %s" % [(str(n.get_parent().name) + "/" + str(n.name)).left(40), m.resource_path.get_file() if m.resource_path != "" else m.get_class()]
			var e: Array = gruppi.get(nome, [0, 0, 0, 0.0])
			e[0] += _tri(m) * copie; e[1] += 1; e[2] += m.get_surface_count(); e[3] = g.visibility_range_end
			gruppi[nome] = e
	for c in n.get_children(): _visita(c)

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
	var city: Track = Main.make_level(livello)
	add_child(city)
	for s in city.build_steps():
		(s[1] as Callable).call()
	_visita(city)
	var lista := gruppi.keys()
	lista.sort_custom(func(a, b): return gruppi[a][0] > gruppi[b][0])
	var tot := 0
	for k in gruppi: tot += gruppi[k][0]
	print("[CONTA] %s: %d triangoli in tutto, %d gruppi" % [livello, tot, gruppi.size()])
	for k in lista.slice(0, 30):
		var e: Array = gruppi[k]
		print("[CONTA] %9d tri  %4d nodi  %4d superfici  vista %4.0f  %s" % [e[0], e[1], e[2], e[3], k])
	get_tree().quit()
