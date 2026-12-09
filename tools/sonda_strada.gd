extends Node
## SONDA DELLA CARREGGIATA (4/12/2026, Stefano: "la tua macchina si stava scontrando contro qualcosa di invisibile...
## eliminarle totalmente"). Costruisce il circuito come in gara e percorre tutta la strada:
##  1) per ogni campione del tracciato e ogni corsia (da -7 a +7 m) tira un raggio dall'alto e guarda cosa tocca per
##     primo: se e' il terreno sopra l'asfalto (gobba invisibile o erba che buca la strada) lo segnala;
##  2) a 0,35 m e 0,9 m sopra l'asfalto tira raggi in avanti verso il campione dopo: qualunque cosa colpisca (muro,
##     scatola, cartello, pezzo di strada storto) e' un ostacolo sulla carreggiata.
##  3) segnala i gradini dell'asfalto (salti di quota > 6 cm fra due punti vicini).
## Uso: Godot_console.exe --headless --path <progetto> res://tools/sonda_strada.tscn -- --level=coast
var livello := "coast"

func _nome(o: Object) -> String:
	if o == null: return "?"
	var n := o as Node
	var s := "%s(%s)" % [n.name, n.get_class()]
	if n.get_parent(): s = "%s/%s" % [n.get_parent().name, s]
	return s

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="): livello = a.substr(8)
	var city: Track = Main.make_level(livello)
	add_child(city)
	for s in city.build_steps():
		(s[1] as Callable).call()
		await get_tree().process_frame
	for f in 4: await get_tree().physics_frame
	var m := city as Mountain
	var pts: Array = m.pts
	var n := pts.size()
	var spazio := get_viewport().world_3d.direct_space_state
	var corpo_strada: Object = city.find_child("CollisioneStrada", true, false)
	var gobbe := 0; var ostacoli := 0; var gradini := 0; var buchi := 0
	var visti := {}
	for i in n:
		var p: Vector3 = pts[i]; var q: Vector3 = pts[(i + 1) % n]
		var dir := (q - p); dir.y = 0; dir = dir.normalized()
		var dx := Vector3.UP.cross(dir).normalized()
		var prec := NAN
		for lat in range(-7, 8):
			var a := p + dx * lat
			var rq := PhysicsRayQueryParameters3D.create(a + Vector3(0, 30, 0), a - Vector3(0, 30, 0))
			var h := spazio.intersect_ray(rq)
			if h.is_empty():
				buchi += 1; print("[BUCO] nessuna superficie a %s" % a.round()); continue
			var y: float = h.position.y
			if h.collider != corpo_strada:
				# cosa c'e' sopra l'asfalto? cerco l'asfalto sotto
				rq.exclude = [h.rid]
				var h2 := spazio.intersect_ray(rq)
				var sopra: float = y - (h2.position.y if not h2.is_empty() else y)
				if h2.is_empty() or h2.collider != corpo_strada:
					if absf(lat) <= 6:
						buchi += 1
						var su := PhysicsRayQueryParameters3D.create(a - Vector3(0, 30, 0), a + Vector3(0, 30, 0)); su.exclude = [h.rid]
						var h3 := spazio.intersect_ray(su)
						print("[BUCO] niente asfalto a %s (prima: %s a %.2f; dal basso: %s)" % [a.round(), _nome(h.collider), y, ("%s a %.2f" % [_nome(h3.collider), h3.position.y]) if not h3.is_empty() else "niente"])
				elif sopra > 0.03:
					gobbe += 1
					if gobbe <= 60 or sopra > 0.3:
						print("[GOBBA] %s %.2f m sopra l'asfalto a %s (wp ~%d, lat %d)" % [_nome(h.collider), sopra, a.round(), i, lat])
				y = h2.position.y if not h2.is_empty() else y
			if absf(lat) <= 6 and not is_nan(prec) and absf(y - prec) > 0.06:
				gradini += 1
				if gradini <= 40: print("[GRADINO] %.2f m fra corsie a %s (wp ~%d, lat %d)" % [y - prec, a.round(), i, lat])
			prec = y
			# raggi in avanti all'altezza del paraurti e del parabrezza
			if absf(lat) <= 6:
				for alt in [0.35, 0.9]:
					var b := q + dx * lat
					var from := Vector3(a.x, y + alt, a.z); var to := Vector3(b.x, y + alt + (q.y - p.y), b.z)
					var rf := PhysicsRayQueryParameters3D.create(from, to)
					var hf := spazio.intersect_ray(rf)
					if hf.is_empty(): continue
					var chiave := "%s|%s" % [hf.collider.get_instance_id(), (hf.position as Vector3).snapped(Vector3(4, 4, 4))]
					if visti.has(chiave): continue
					visti[chiave] = true
					ostacoli += 1
					var vis := (hf.collider as Node).find_children("*", "GeometryInstance3D", true, false).size()
					print("[OSTACOLO] %s a %s (wp ~%d, lat %d, alt %.2f) mesh nel corpo %d" % [_nome(hf.collider), (hf.position as Vector3).round(), i, lat, alt, vis])
	print("[SONDA] %s: %d campioni, %d gobbe di terreno, %d gradini, %d buchi, %d ostacoli in avanti" % [livello, n, gobbe, gradini, buchi, ostacoli])
	get_tree().quit()
