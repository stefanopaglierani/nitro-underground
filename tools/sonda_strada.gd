extends Node
## CARRIAGEWAY PROBE (4/12/2026, Stefano: "your car was crashing into something invisible...
## remove them completely"). Builds the circuit as in the race and drives along the whole road:
##  1) for every track sample and every lane (from -7 to +7 m) it casts a ray from above and looks at what it hits
##     first: if it is terrain above the asphalt (an invisible hump or grass poking through the road) it reports it;
##  2) at 0.35 m and 0.9 m above the asphalt it casts rays forward towards the next sample: whatever they hit (wall,
##     box, sign, crooked piece of road) is an obstacle on the carriageway.
##  3) it reports the steps in the asphalt (height jumps > 6 cm between two nearby points).
## Use: Godot_console.exe --headless --path <project> res://tools/sonda_strada.tscn -- --level=coast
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
				buchi += 1; print("[BUCO] no surface at %s" % a.round()); continue
			var y: float = h.position.y
			if h.collider != corpo_strada:
				# what is above the asphalt? I look for the asphalt underneath
				rq.exclude = [h.rid]
				var h2 := spazio.intersect_ray(rq)
				var sopra: float = y - (h2.position.y if not h2.is_empty() else y)
				if h2.is_empty() or h2.collider != corpo_strada:
					if absf(lat) <= 6:
						buchi += 1
						var su := PhysicsRayQueryParameters3D.create(a - Vector3(0, 30, 0), a + Vector3(0, 30, 0)); su.exclude = [h.rid]
						var h3 := spazio.intersect_ray(su)
						print("[BUCO] no asphalt at %s (first: %s at %.2f; from below: %s)" % [a.round(), _nome(h.collider), y, ("%s at %.2f" % [_nome(h3.collider), h3.position.y]) if not h3.is_empty() else "nothing"])
				elif sopra > 0.03:
					gobbe += 1
					if gobbe <= 60 or sopra > 0.3:
						print("[GOBBA] %s %.2f m above the asphalt at %s (wp ~%d, lat %d)" % [_nome(h.collider), sopra, a.round(), i, lat])
				y = h2.position.y if not h2.is_empty() else y
			if absf(lat) <= 6 and not is_nan(prec) and absf(y - prec) > 0.06:
				gradini += 1
				if gradini <= 40: print("[GRADINO] %.2f m between lanes at %s (wp ~%d, lat %d)" % [y - prec, a.round(), i, lat])
			prec = y
			# forward rays at bumper and windscreen height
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
					print("[OSTACOLO] %s at %s (wp ~%d, lat %d, alt %.2f) meshes in the body %d" % [_nome(hf.collider), (hf.position as Vector3).round(), i, lat, alt, vis])
	print("[SONDA] %s: %d samples, %d terrain humps, %d steps, %d holes, %d forward obstacles" % [livello, n, gobbe, gradini, buchi, ostacoli])
	get_tree().quit()
