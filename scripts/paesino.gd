class_name Paesino
## VILLAGES INSIDE A BOUNDARY (8/12/2026, Stefano on the marked map of Puerto Rico: "I don't like the scattered little houses.
## I would like to group them inside the red marks... as if they were the boundaries of a small town, of a village. I would like
## to build real villages with little streets that have access to the circuit, with inner little streets between the houses,
## nicely made gardens... And this will come back in all the other circuits too").
## Given a boundary (a polygon in metres, world x and z) it makes: the main street along the long side, the cross streets, one or
## two access roads up to the circuit's asphalt, the pavements, the street lamps, the houses of our library in a row on both
## sides of every street with the facade on the street, and for every house the path, the lawn, the hedge and the garden plants.
## Use (from a level that extends Mountain):
##   var piano := Paesino.piano(self, confine)        # before the guardrails: says where the access roads are
##   Paesino.costruisci(self, piano, confine, ["casa", "bungalow"], _rng)
## For the terrain: Paesino.peso(confine, punto) says how much to flatten (1 inside, 0 far away).
const MEZZA := 2.6          # half width of the street (m)
const MARCIAPIEDE := 1.2
const GIARDINO_DAVANTI := 3.0
const GIARDINO_DIETRO := 7.0
const GIARDINO_LATO := 2.2


## Distance from the boundary: positive inside, negative outside.
static func dist_bordo(pol: PackedVector2Array, p: Vector2) -> float:
	var d := INF
	for i in pol.size():
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, pol[i], pol[(i + 1) % pol.size()])))
	return d if Geometry2D.is_point_in_polygon(p, pol) else -d


## How much the terrain must be flattened at p: 1 inside the village, fading to 0 within `bordo` metres outside.
static func peso(pol: PackedVector2Array, p: Vector2, bordo := 24.0) -> float:
	return smoothstep(-bordo, 5.0, dist_bordo(pol, p))


static func scatola(pol: PackedVector2Array) -> Rect2:
	var r := Rect2(pol[0], Vector2.ZERO)
	for p in pol:
		r = r.expand(p)
	return r


static func centro(pol: PackedVector2Array) -> Vector2:
	var c := Vector2.ZERO
	for p in pol:
		c += p
	return c / pol.size()


## The stretch of line through `o` along `dir` that stays inside the boundary (`margine` metres from the edge).
static func _tratto(t: Mountain, pol: PackedVector2Array, o: Vector2, dir: Vector2, margine := 5.0) -> Array:
	var capi := []
	for verso: float in [-1.0, 1.0]:
		var s := 0.0
		while s < 600.0 and dist_bordo(pol, o + dir * verso * (s + 2.0)) > margine 				and dist_circuito(t, o + dir * verso * (s + 2.0)) > t.rail_offset + 7.0:
			s += 2.0
		capi.append(o + dir * verso * s)
	return capi


## Distance from the circuit measured on the track points (needed before the terrain exists).
static func dist_circuito(t: Mountain, p: Vector2) -> float:
	var d := INF
	for k in range(0, t.pts.size(), 2):
		d = minf(d, absf(t.pts[k].x - p.x) + absf(t.pts[k].z - p.y))   # first roughly, then the real one
	if d > 80.0:
		return d * 0.7
	d = INF
	for k in t.pts.size():
		d = minf(d, p.distance_to(Vector2(t.pts[k].x, t.pts[k].z)))
	return d


static func _dist_tratto(p: Vector2, a: Vector2, b: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))


## Streets and access roads of the village: {"strade": [[a, b, is an access road]], "accessi": [[point of the circuit road, side]]}.
static func piano(t: Mountain, pol: PackedVector2Array) -> Dictionary:
	var c := centro(pol)
	var sxx := 0.0; var szz := 0.0; var sxz := 0.0
	for p in pol:
		var d := p - c
		sxx += d.x * d.x; szz += d.y * d.y; sxz += d.x * d.y
	var ang := 0.5 * atan2(2.0 * sxz, sxx - szz)
	var u := Vector2(cos(ang), sin(ang))     # long side
	var v := Vector2(-u.y, u.x)
	if dist_bordo(pol, c) < 6.0:
		# banana-shaped boundary: the centre can fall outside; the inner point nearest the centre is taken
		var meglio := c; var md := -INF
		for i in 40:
			var q := c + v * (i - 20) * 3.0
			var dq := dist_bordo(pol, q)
			if dq > md: md = dq; meglio = q
		c = meglio
	var strade := []
	var via: Array = _tratto(t, pol, c, u)
	strade.append([via[0], via[1], false])
	var lunga: float = (via[1] as Vector2).distance_to(via[0])
	# the cross streets cover the whole long side: the first and the last 12 m from the ends, the others evenly spaced (about 46 m)
	var quante := maxi(2, roundi((lunga - 24.0) / 46.0) + 1)
	var passo := (lunga - 24.0) / (quante - 1)
	var s := 12.0
	var di_qua := []; var di_la := []; var primo := 0.0; var ultimo := 0.0; var larghezze := 0.0
	while s < lunga - 11.0:
		var tr: Array = _tratto(t, pol, (via[0] as Vector2) + u * s, v)
		if (tr[0] as Vector2).distance_to(tr[1]) > 30.0:
			strade.append([tr[0], tr[1], false])
			di_la.append(tr[1]); di_qua.push_front(tr[0])
			if di_la.size() == 1: primo = s
			ultimo = s
			larghezze += (tr[0] as Vector2).distance_to(tr[1])
		s += passo
	# 8/12 evening (Stefano: "the village streets end in nothing... something that is realistic"): a ring that
	# joins the ends of all the streets, so every street ends on another street; where the ring cannot pass (too
	# close to the circuit) the access roads or a little square for turning remain (see costruisci).
	if di_la.size() < 2:
		# narrow, long village: a single street that crosses the village and comes out on the circuit at both ends
		strade.resize(1)
	else:
		# the main street goes from the first to the last cross street (no stubs); in narrow villages (under 60 m)
		# it is not there at all, otherwise between it and the ring there would be no room left for the houses
		if larghezze / di_la.size() < 60.0 and di_la.size() > 1:
			strade.remove_at(0)
		else:
			strade[0] = [(via[0] as Vector2) + u * primo, (via[0] as Vector2) + u * ultimo, false]
		var giro := di_la + di_qua
		for i in giro.size():
			var a: Vector2 = giro[i]; var b: Vector2 = giro[(i + 1) % giro.size()]
			var lungo := a.distance_to(b)
			var ok := lungo > 6.0
			for j in int(lungo / 4.0):
				if dist_circuito(t, a.lerp(b, (j + 0.5) / int(lungo / 4.0))) < t.rail_offset + 7.0: ok = false
			if ok:
				strade.append([a, b, false])
	# the access roads: from the street ends closest to the circuit, straight to the asphalt
	var capi := []
	for st in strade:
		for e: Vector2 in [st[0], st[1]]:
			var bk := 0; var bd := INF
			for k in range(0, t.pts.size(), 2):
				var dd := e.distance_to(Vector2(t.pts[k].x, t.pts[k].z))
				if dd < bd: bd = dd; bk = k
			capi.append([bd, e, bk])
	capi.sort_custom(func(a, b): return a[0] < b[0])
	var accessi := []
	for cp in capi:
		if accessi.size() >= 3 or float(cp[0]) > 130.0:
			break
		var k: int = cp[2]
		var lontano := true
		for a in accessi:
			var dk := absi(int(a[0]) - k)
			if mini(dk, t.pts.size() - dk) < 45: lontano = false
		if not lontano:
			continue
		var e: Vector2 = cp[1]
		var r3 := t._right(k)
		var r2 := Vector2(r3.x, r3.z)
		var qui := Vector2(t.pts[k].x, t.pts[k].z)
		var lato := 1.0 if (e - qui).dot(r2) >= 0.0 else -1.0
		strade.append([e, qui + r2 * lato * (t.road_half - 0.15), true, k])
		accessi.append([k, lato])
	return {"strade": strade, "accessi": accessi, "centro": c, "lungo": u}


## Does the guardrail open in front of the access roads?
static func varco(piano_: Dictionary, k: int, lato: float, n: int) -> bool:
	for a in piano_.accessi:
		var dk := absi(int(a[0]) - k)
		if mini(dk, n - dk) <= 2 and signf(lato) == signf(float(a[1])):
			return true
	return false


## Distance of p from the nearest street of the village (to keep asphalt and pavements free).
static func dist_vie(piano_: Dictionary, p: Vector2, salta := -1) -> float:
	var d := INF
	for i in (piano_.strade as Array).size():
		if i == salta: continue
		d = minf(d, _dist_tratto(p, piano_.strade[i][0], piano_.strade[i][1]))
	return d


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for v in [a, b, c, a, c, d, a, c, b, a, d, c]:   # both windings: the style removes the faces seen from behind
		st.set_normal(Vector3.UP)
		st.add_vertex(v)


static func _semina(t: Mountain, modello: String, alto: float, xfs: Array, vista := 220.0) -> void:
	if xfs.is_empty() or not Scenery.exists(modello):
		return
	for part in Scenery.parts(modello, alto):
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = part[0]
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, (xfs[i] as Transform3D) * (part[1] as Transform3D))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.visibility_range_end = vista
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.name = "Paesino_" + modello
		t.add_child(mmi)


## Width (long side in plan) of a model `alto` metres tall.
static func _largo_di(modello: String, alto: float) -> float:
	var box := AABB(); var primo := true
	for part in Scenery.parts(modello, alto):
		var b: AABB = (part[1] as Transform3D) * (part[0] as Mesh).get_aabb()
		box = b if primo else box.merge(b); primo = false
	return maxf(box.size.x, box.size.z)


static func costruisci(t: Mountain, piano_: Dictionary, pol: PackedVector2Array, tipi: Array, rng: RandomNumberGenerator) -> int:
	var asfalto := SurfaceTool.new(); asfalto.begin(Mesh.PRIMITIVE_TRIANGLES)
	var chiaro := SurfaceTool.new(); chiaro.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prato := SurfaceTool.new(); prato.begin(Mesh.PRIMITIVE_TRIANGLES)
	var strade: Array = piano_.strade
	var lampioni := []
	# --- the streets
	for i in strade.size():
		var a: Vector2 = strade[i][0]; var b: Vector2 = strade[i][1]; var accesso: bool = strade[i][2]
		var lungo := a.distance_to(b)
		if lungo < 2.0: continue
		var d := (b - a) / lungo
		var nrm := Vector2(-d.y, d.x)
		var passi := maxi(1, int(lungo / 2.5))
		var su := 0.07 + 0.012 * (i % 3)      # crossing streets are not at the same height (no flickering)
		var prima := []
		for j in passi + 1:
			var s := lungo * j / passi
			var p := a + d * s
			var y := maxf(t.ground_height(p.x, p.y), maxf(t.ground_height(p.x + nrm.x * MEZZA, p.y + nrm.y * MEZZA), t.ground_height(p.x - nrm.x * MEZZA, p.y - nrm.y * MEZZA))) + su
			if accesso:
				y = lerpf(y, t.pts[int(strade[i][3])].y + 0.03, smoothstep(lungo - 10.0, lungo - 1.5, s))
			var riga := [Vector3(p.x - nrm.x * MEZZA, y, p.y - nrm.y * MEZZA), Vector3(p.x + nrm.x * MEZZA, y, p.y + nrm.y * MEZZA)]
			# pavements (not on the access roads and not where another street passes)
			var marc := []
			for lato: float in [-1.0, 1.0]:
				var m0 := p + nrm * lato * MEZZA; var m1 := p + nrm * lato * (MEZZA + MARCIAPIEDE)
				var libero := not accesso and dist_vie(piano_, (m0 + m1) / 2.0, i) > MEZZA + MARCIAPIEDE + 0.4
				marc.append([Vector3(m0.x, y + 0.1, m0.y), Vector3(m1.x, y + 0.1, m1.y), libero])
			if j > 0:
				_quad(asfalto, prima[0][0], prima[0][1], riga[1], riga[0])
				for q in 2:
					if marc[q][2] and prima[1][q][2]:
						_quad(chiaro, prima[1][q][0], prima[1][q][1], marc[q][1], marc[q][0])
			prima = [riga, marc]
			if not accesso and j % 12 == 6:
				var lp := p + nrm * (1.0 if (j / 12) % 2 == 0 else -1.0) * (MEZZA + 0.6)
				if dist_vie(piano_, lp, i) > MEZZA + 2.0:
					lampioni.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(lp.x, t.ground_height(lp.x, lp.y), lp.y)))
	# --- the street ends: a round patch of asphalt that blends the streets that meet; where a street is left without
	# an outlet, a wide little square for turning, with a palm in the middle
	var palme_piazza := []
	var fatti := []
	for i in strade.size():
		if strade[i][2]: continue
		for e: Vector2 in [strade[i][0], strade[i][1]]:
			var gia := false
			for f in fatti:
				if e.distance_to(f) < 1.0: gia = true
			if gia: continue
			fatti.append(e)
			var raggio := MEZZA if dist_vie(piano_, e, i) < 3.0 else 8.0
			var y := t.ground_height(e.x, e.y)
			for o in 8:
				var q := e + Vector2.from_angle(TAU * o / 8.0) * raggio
				y = maxf(y, t.ground_height(q.x, q.y))
			y += 0.11
			for o in 16:
				var q0 := e + Vector2.from_angle(TAU * o / 16.0) * raggio; var q1 := e + Vector2.from_angle(TAU * (o + 1) / 16.0) * raggio
				_quad(asfalto, Vector3(e.x, y, e.y), Vector3(q0.x, y, q0.y), Vector3(q1.x, y, q1.y), Vector3(q1.x, y, q1.y))
				if raggio > MEZZA + 1.0:   # flower bed in the middle of the little square
					var c0 := e + Vector2.from_angle(TAU * o / 16.0) * 2.2; var c1 := e + Vector2.from_angle(TAU * (o + 1) / 16.0) * 2.2
					_quad(prato, Vector3(e.x, y + 0.12, e.y), Vector3(c0.x, y + 0.12, c0.y), Vector3(c1.x, y + 0.12, c1.y), Vector3(c1.x, y + 0.12, c1.y))
			if raggio > MEZZA + 1.0:
				palme_piazza.append(Transform3D(Basis.IDENTITY, Vector3(e.x, y, e.y)))
	# --- the houses, in a row on both sides of every street
	var body := StaticBody3D.new()
	t.add_child(body)
	var zoccolo := CarModel.mat(Color(0.72, 0.68, 0.62), Color.BLACK, 0.0, 0.0, 0.9)
	var messe := []        # [centro, raggio]
	var siepi := []; var alberi := []; var cespugli := []; var fiori := []
	var largo_siepe := _largo_di("nostro_siepe", 1.0) if Scenery.exists("nostro_siepe") else 2.0
	for i in strade.size():
		if strade[i][2]: continue
		var a: Vector2 = strade[i][0]; var b: Vector2 = strade[i][1]
		var lungo := a.distance_to(b)
		var d := (b - a) / lungo
		var nrm := Vector2(-d.y, d.x)
		for lato: float in [-1.0, 1.0]:
			var s := rng.randf_range(2.0, 5.0)
			while s < lungo - 3.0:
				var mod := EdificiNostri.scegli(rng, tipi)
				if mod.is_empty(): break
				var w: float = mod.misure.x; var dpt: float = mod.misure.z; var hgt: float = mod.misure.y
				var arretra := MEZZA + MARCIAPIEDE + GIARDINO_DAVANTI + dpt / 2.0
				var c2 := a + d * (s + w / 2.0) + nrm * lato * arretra
				var raggio := Vector2(w, dpt).length() / 2.0
				var ok := dist_bordo(pol, c2) > 2.0 and dist_vie(piano_, c2, i) > raggio + MEZZA + MARCIAPIEDE + 1.0
				for m in messe:
					if c2.distance_to(m[0]) < (raggio + float(m[1])) * 0.82: ok = false
				var verso := -nrm * lato                                  # from the house to the street
				var basis := Basis.looking_at(Vector3(verso.x, 0, verso.y), Vector3.UP)  # facade towards the street
				var lo := INF; var hi := -INF
				for k2 in [Vector2(-w, -dpt), Vector2(w, -dpt), Vector2(-w, dpt), Vector2(w, dpt)]:
					var q := Vector3(c2.x, 0, c2.y) + basis * Vector3(k2.x / 2.0, 0, k2.y / 2.0)
					if t._road_dist_at(q.x, q.z) < t.rail_offset + 4.0: ok = false   # never right against the circuit
					var g := t.ground_height(q.x, q.z)
					lo = minf(lo, g); hi = maxf(hi, g)
				if not ok or hi - lo > 3.0:
					(mod.nodo as Node).free()
					s += 4.0
					continue
				var house := Node3D.new()
				t.add_child(house)
				house.transform = Transform3D(basis, Vector3(c2.x, lo, c2.y))
				var base := hi - lo
				if base > 0.12: CarModel.box(house, Vector3(w, base + 0.3, dpt), Vector3(0, (base + 0.3) / 2.0, 0), zoccolo)
				var casa: Node3D = mod.nodo; casa.position = Vector3(0, base, 0); house.add_child(casa)
				var shape := BoxShape3D.new()
				shape.size = Vector3(w, hgt + base, dpt)
				var col := CollisionShape3D.new()
				col.shape = shape
				col.transform = Transform3D(basis, Vector3(c2.x, lo + (hgt + base) / 2.0, c2.y))
				body.add_child(col)
				for g in house.find_children("*", "GeometryInstance3D", true, false):
					(g as GeometryInstance3D).visibility_range_end = 300.0
				messe.append([c2, raggio])
				# --- the garden: in house coordinates x = along the facade, negative z = towards the street
				var loc := Transform3D(basis, Vector3(c2.x, 0, c2.y))
				var x0 := -w / 2.0 - GIARDINO_LATO; var x1 := w / 2.0 + GIARDINO_LATO
				var z0 := -dpt / 2.0 - GIARDINO_DAVANTI + 0.2; var z1 := dpt / 2.0 + GIARDINO_DIETRO
				# behind: if there is another street or the boundary, the garden gets shorter
				while z1 > dpt / 2.0 + 1.5:
					var fondo: Vector3 = loc * Vector3(0, 0, z1)
					if dist_vie(piano_, Vector2(fondo.x, fondo.z), i) > MEZZA + MARCIAPIEDE + 1.0 and dist_bordo(pol, Vector2(fondo.x, fondo.z)) > -3.0 \
							and t._road_dist_at(fondo.x, fondo.z) > t.rail_offset + 2.0:
						break
					z1 -= 1.5
				var nx := 4; var nz := 5
				for gx in nx:
					for gz in nz:
						var ang := []
						for o in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
							var q: Vector3 = loc * Vector3(lerpf(x0, x1, (gx + o.x) / nx), 0, lerpf(z0, z1, (gz + o.y) / nz))
							q.y = t.ground_height(q.x, q.z) + 0.05
							ang.append(q)
						_quad(prato, ang[0], ang[1], ang[2], ang[3])
				# path from the door to the pavement
				var v0: Vector3 = loc * Vector3(-0.8, 0, -dpt / 2.0); var v1: Vector3 = loc * Vector3(0.8, 0, -dpt / 2.0)
				var v2: Vector3 = loc * Vector3(0.8, 0, z0 - 0.3); var v3: Vector3 = loc * Vector3(-0.8, 0, z0 - 0.3)
				for vv in [v0, v1]: vv.y = lo + base + 0.04
				v0.y = t.ground_height(v0.x, v0.z) + 0.09; v1.y = t.ground_height(v1.x, v1.z) + 0.09
				v2.y = t.ground_height(v2.x, v2.z) + 0.09; v3.y = t.ground_height(v3.x, v3.z) + 0.09
				_quad(chiaro, v0, v1, v2, v3)
				# hedge on both sides and at the back
				for tratto in [[Vector3(x0, 0, z0 + 1.0), Vector3(x0, 0, z1)], [Vector3(x1, 0, z0 + 1.0), Vector3(x1, 0, z1)], [Vector3(x0, 0, z1), Vector3(x1, 0, z1)]]:
					var p0: Vector3 = tratto[0]; var p1: Vector3 = tratto[1]
					var quanti := maxi(1, int(p0.distance_to(p1) / largo_siepe))
					var gira := 0.0 if absf(p1.x - p0.x) > absf(p1.z - p0.z) else PI / 2.0
					for h in quanti:
						var q: Vector3 = loc * p0.lerp(p1, (h + 0.5) / quanti)
						q.y = t.ground_height(q.x, q.z) - 0.05
						if dist_vie(piano_, Vector2(q.x, q.z)) < MEZZA + MARCIAPIEDE: continue   # never a hedge in the middle of a street
						siepi.append(Transform3D(basis.rotated(Vector3.UP, gira), q))
				# a tree at the back, bushes and flowers in front
				if z1 > dpt / 2.0 + 4.0:
					var qa: Vector3 = loc * Vector3(rng.randf_range(x0 + 1.5, x1 - 1.5), 0, z1 - 2.0)
					qa.y = t.ground_height(qa.x, qa.z) - 0.1
					alberi.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.15)), qa))
				for lx: float in [-1.0, 1.0]:
					var qf: Vector3 = loc * Vector3(lx * (w / 2.0 - 0.6), 0, -dpt / 2.0 - 1.2)
					qf.y = t.ground_height(qf.x, qf.z)
					(fiori if rng.randf() < 0.6 else cespugli).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), qf))
				s += w + 2.0 * GIARDINO_LATO + rng.randf_range(1.0, 3.0)
	# --- everything is drawn
	for dati in [[asfalto, Color(0.21, 0.21, 0.23), "Vie"], [chiaro, Color(0.5, 0.48, 0.44), "Marciapiedi"], [prato, Color(0.2, 0.4, 0.12), "Prati"]]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = dati[1]
		mat.roughness = 1.0
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var mi := MeshInstance3D.new()
		mi.mesh = (dati[0] as SurfaceTool).commit()
		if mi.mesh.get_surface_count() == 0: continue
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.name = "Paesino_" + String(dati[2])
		t.add_child(mi)
	_semina(t, "nostro_siepe", 1.0, siepi, 160.0)
	_semina(t, "nostro_palma", 8.0, alberi + palme_piazza)
	_semina(t, "nostro_oleandro", 1.8, cespugli, 160.0)
	_semina(t, "nostro_fiori", 0.6, fiori, 120.0)
	_semina(t, "nostro_lampione", 5.0, lampioni, 200.0)
	return messe.size()
