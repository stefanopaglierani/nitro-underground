class_name AlpineCircuit
extends Mountain
## ALPINE CIRCUIT CON IL TAGLIO E LE DUE FATTORIE (9/12/2026, Stefano sulla minimappa segnata: "organizzerei un taglio
## circuito anche per l'Alpine... alla fine del quarto tornante potrebbe nascere una stradina che taglia fino al
## rettilineo lungo"; zone verdi: "aziende agricole vive e credibili, stile alpino").
## - Il taglio: una stradina stretta a livello del terreno che parte all'uscita del 4o tornante del serpentone, scende a
##   sud-est con una S leggera e si innesta da nord-est nel lungo rettilineo in basso. Il giro conta lo stesso (Main:
##   chi rientra sul circuito piu' avanti riprende da li'). Il guardrail e' aperto ai due capi.
## - Le due fattorie, una per lato della stradina, dentro l'anello: campi arati, di grano e di erba medica con le
##   staccionate di legno, un casolare di pietra e larice, il fienile, il silo, il trattore col rimorchio carico di
##   balle, balle tonde nei prati, cataste di legna, l'abbeveratoio. La stradina e' quella che serve le due aziende.
## Le coordinate vengono dalla minimappa segnata (1400 px = 1408 m, centro 0,0), poi i capi si agganciano al tracciato.

const PX_A_METRI := 1408.0 / 1400.0
## Il taglio come l'ha disegnato Stefano (pixel della minimappa 0812), dal 4o tornante al rettilineo in basso.
const TAGLIO_PX := [Vector2(680, 770), Vector2(760, 860), Vector2(830, 950), Vector2(865, 1030), Vector2(800, 1092)]
## Le due zone verdi (pixel): [x0, y0, x1, y1].
const ZONE_PX := [[680.0, 875.0, 850.0, 1045.0], [860.0, 880.0, 1020.0, 1035.0]]
const TAGLIO_MEZZA := 2.7      # mezza larghezza della stradina (m)
const SPIANA := 36.0           # il terreno si raccorda alla stradina entro questi metri

var taglio: PackedVector3Array = []    # la linea della stradina, un punto ogni 2 m, con la quota
var _taglio_rado: PackedVector2Array = []   # la stessa ogni 8 m, in pianta (per le distanze, veloce)
var _taglio_y: PackedFloat32Array = []
var zone: Array[Rect2] = []
var _ka := -1
var _kb := -1
var _scatola := Rect2()


func _init() -> void:
	super._init()
	scenery_trees = Mountain.ALPINE_TREES   # 4/12/2026 sera: kit Alpine Circuit nostro


static func _metri(p: Vector2) -> Vector2:
	return (p - Vector2(700, 700)) * PX_A_METRI


func build_steps() -> Array:
	var passi := super.build_steps()
	for i in passi.size():
		if passi[i][0] == "Houses, cones and signs":
			passi.insert(i, ["Farms", _costruisci_fattorie])
			break
	return passi


# ---------- La linea del taglio ----------

## La linea del taglio si fa subito dopo il tracciato (prima del terreno, che si spiana intorno), nello stesso passo:
## gli strumenti di controllo costruiscono solo i primi due passi (tracciato e terreno).
func _make_road_line() -> void:
	super._make_road_line()
	_prepara_taglio()


func _prepara_taglio() -> void:
	var b := _metri(TAGLIO_PX[TAGLIO_PX.size() - 1])
	# Il capo nord: la stradina esce dal rettilineo che segue il 4o tornante (verso est), 50 m prima del punto del
	# circuito piu' vicino al primo punto del disegno, cosi' se ne stacca con un angolo dolce (circa 45 gradi) e non
	# attraversa la pista.
	var primo := _metri(TAGLIO_PX[1])
	_ka = _k(nearest(Vector3(primo.x, 0, primo.y)) - 25)
	_kb = nearest(Vector3(b.x, 0, b.y))
	var lato_a := signf((Vector3(primo.x, 0, primo.y) - pts[_ka]).dot(_right(_ka)))
	var lato_b := signf((Vector3(b.x, 0, b.y) - pts[_kb]).dot(_right(_kb)))
	var guida: Array[Vector2] = []
	guida.append(Vector2(pts[_ka].x, pts[_ka].z))
	var pa := pts[_k(_ka + 8)] + _right(_k(_ka + 8)) * lato_a * 9.0
	guida.append(Vector2(pa.x, pa.z))
	for i in range(1, TAGLIO_PX.size() - 1):
		guida.append(_metri(TAGLIO_PX[i]))
	var prima_b := pts[_k(_kb - 14)] + _right(_k(_kb - 14)) * lato_b * 26.0
	guida.append(Vector2(prima_b.x, prima_b.z))
	guida.append(Vector2(pts[_kb].x, pts[_kb].z))
	# Catmull-Rom sui punti guida, poi un punto ogni 2 m
	var fitta: Array[Vector2] = []
	for i in guida.size() - 1:
		var p0 := guida[maxi(i - 1, 0)]; var p1 := guida[i]; var p2 := guida[i + 1]; var p3 := guida[mini(i + 2, guida.size() - 1)]
		var passi := maxi(2, int(p1.distance_to(p2) / 1.0))
		for j in passi:
			var t := float(j) / passi
			var t2 := t * t; var t3 := t2 * t
			fitta.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	fitta.append(guida[guida.size() - 1])
	# ricampiona ogni 2 m
	var lungo := 0.0
	var acc: Array[float] = [0.0]
	for i in range(1, fitta.size()):
		lungo += fitta[i].distance_to(fitta[i - 1]); acc.append(lungo)
	var ya := pts[_ka].y; var yb := pts[_kb].y
	taglio.clear(); _taglio_y.clear(); _taglio_rado.clear()
	var j := 0
	var s := 0.0
	while s <= lungo:
		while j < acc.size() - 2 and acc[j + 1] < s: j += 1
		var t := (s - acc[j]) / maxf(acc[j + 1] - acc[j], 0.001)
		var q := fitta[j].lerp(fitta[j + 1], t)
		var y := lerpf(ya, yb, smoothstep(0.0, 1.0, s / lungo))
		taglio.append(Vector3(q.x, y, q.y))
		s += 2.0
	for i in range(0, taglio.size(), 4):
		_taglio_rado.append(Vector2(taglio[i].x, taglio[i].z)); _taglio_y.append(taglio[i].y)
	_taglio_rado.append(Vector2(taglio[taglio.size() - 1].x, taglio[taglio.size() - 1].z)); _taglio_y.append(taglio[taglio.size() - 1].y)
	zone.clear()
	for z in ZONE_PX:
		var p0 := _metri(Vector2(z[0], z[1])); var p1 := _metri(Vector2(z[2], z[3]))
		zone.append(Rect2(p0, p1 - p0))
	_scatola = Rect2(_taglio_rado[0], Vector2.ZERO)
	for p in _taglio_rado: _scatola = _scatola.expand(p)
	for z in zone: _scatola = _scatola.merge(z)
	_scatola = _scatola.grow(SPIANA + 30.0)
	print("[alpine] taglio: %.0f m, dal punto %d (quota %.1f) al punto %d (quota %.1f), pendenza media %.1f%%" % [lungo, _ka, ya, _kb, yb, absf(yb - ya) / lungo * 100.0])


## [distanza dal taglio in pianta, quota del taglio nel punto piu' vicino]
func _vicino_taglio(p: Vector2) -> Vector2:
	var best := INF; var y := 0.0
	for i in _taglio_rado.size() - 1:
		var a := _taglio_rado[i]; var b := _taglio_rado[i + 1]
		var ab := b - a
		var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
		var d := p.distance_to(a + ab * t)
		if d < best:
			best = d; y = lerpf(_taglio_y[i], _taglio_y[i + 1], t)
	return Vector2(best, y)


func _in_zona(p: Vector2, margine := 0.0) -> bool:
	for z in zone:
		if z.grow(margine).has_point(p): return true
	return false


# ---------- Terreno, guardrail, piante ----------

## Il terreno si spiana alla stradina e alle fattorie DOPO che il circuito ha fatto le sue scarpate (se lo si
## facesse nel terreno naturale, le scarpate del circuito vicino lo tirerebbero di nuovo su e giu'). Si fa una volta,
## prima del primo pezzo di terreno; vicino all'asfalto del circuito non si tocca niente.
var _spianato := false
var _n_spianati := 0

func _terrain_chunk(x0: int, z0: int, mat: Material) -> ArrayMesh:
	if not _spianato:
		_spianato = true
		_spiana()
	return super._terrain_chunk(x0, z0, mat)


func _spiana() -> void:
	if _taglio_rado.is_empty(): return
	# la quota della stradina: quella del terreno (con le scarpate del circuito) lungo la linea, lisciata su 30 m,
	# cosi' dove corre accanto al circuito sta alla sua quota e in mezzo ai campi segue il pendio dolce
	var h := PackedFloat32Array()
	for c in taglio: h.append(ground_height(c.x, c.z) + 0.1)
	h[0] = pts[_ka].y; h[h.size() - 1] = pts[_kb].y
	for giro in 4:
		var m := h.duplicate()
		for i in range(1, h.size() - 1):
			var somma := 0.0; var n := 0
			for j in range(maxi(i - 8, 0), mini(i + 9, h.size())):
				somma += h[j]; n += 1
			m[i] = somma / n
		h = m
		h[0] = pts[_ka].y; h[h.size() - 1] = pts[_kb].y
	for i in taglio.size():
		taglio[i].y = h[i]
	_taglio_y.clear()
	for i in range(0, taglio.size(), 4): _taglio_y.append(taglio[i].y)
	_taglio_y.append(taglio[taglio.size() - 1].y)
	var flat_r := rail_offset + 4.0
	var gx0 := clampi(floori((_scatola.position.x - _min.x) / cella), 0, _gw - 1)
	var gx1 := clampi(ceili((_scatola.end.x - _min.x) / cella), 0, _gw - 1)
	var gz0 := clampi(floori((_scatola.position.y - _min.y) / cella), 0, _gw - 1)
	var gz1 := clampi(ceili((_scatola.end.y - _min.y) / cella), 0, _gw - 1)
	for gz in range(gz0, gz1 + 1):
		for gx in range(gx0, gx1 + 1):
			var x := _min.x + gx * cella; var z := _min.y + gz * cella
			var p := Vector2(x, z)
			var v := _vicino_taglio(p)
			var w := 1.0 - smoothstep(TAGLIO_MEZZA + 3.0, TAGLIO_MEZZA + SPIANA, v.x)
			for zr in zone:
				var dx := maxf(maxf(zr.position.x - x, x - zr.end.x), 0.0)
				var dz := maxf(maxf(zr.position.y - z, z - zr.end.y), 0.0)
				w = maxf(w, 1.0 - smoothstep(0.0, 30.0, Vector2(dx, dz).length()))
			if w <= 0.0: continue
			var i := gz * _gw + gx
			# accanto al circuito resta il suo letto (10 cm sotto l'asfalto): li' comanda lui
			w *= smoothstep(flat_r, flat_r + 14.0, _road_d[i])
			var campo := v.y - 0.08 + _noise.get_noise_2d(x * 4.0, z * 4.0) * 0.5 * smoothstep(TAGLIO_MEZZA + 6.0, TAGLIO_MEZZA + 20.0, v.x)
			_heights[i] = lerpf(_heights[i], campo, w)
			_n_spianati += 1
	print("[alpine] terreno spianato: %d vertici" % _n_spianati)


var _uscite: Array[Vector3] = []   # i due punti dove la stradina esce dal ciglio del circuito

func _rail_skip(k: int, side: float) -> bool:
	if taglio.is_empty(): return false
	if _uscite.is_empty():
		for verso in [1, -1]:
			var i := 0 if verso == 1 else taglio.size() - 1
			while i >= 0 and i < taglio.size() and _dist_strada_vera(taglio[i].x, taglio[i].z) < rail_offset + 1.0:
				i += verso
			_uscite.append(taglio[clampi(i, 0, taglio.size() - 1)])
	var q := pts[k] + _right(k) * side * rail_offset
	for u in _uscite:
		if Vector2(q.x - u.x, q.z - u.z).length() < 11.0:
			return true
	return false


func _libero(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	if _taglio_rado.is_empty() or not _scatola.has_point(p): return true
	if _in_zona(p, 6.0): return false
	return _vicino_taglio(p).x > TAGLIO_MEZZA + 6.0


func _plant_ok(x: float, z: float, _h: float) -> bool:
	return _libero(x, z)


func _kit_ok(x: float, z: float) -> bool:
	return _libero(x, z)


# ---------- La stradina ----------

func _costruisci_taglio() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bordo := SurfaceTool.new(); bordo.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := taglio.size()
	var prima := []
	var lungo := 0.0
	for i in n:
		var c := taglio[i]
		var avanti := taglio[mini(i + 1, n - 1)] - taglio[maxi(i - 1, 0)]
		avanti.y = 0.0
		var dx := Vector3(-avanti.z, 0, avanti.x).normalized()
		# dentro l'asfalto del circuito la stradina non si disegna
		var d_strada := _dist_strada_vera(c.x, c.z)
		if d_strada < road_half - 0.5:
			prima = []
			continue
		var y := -INF
		for o: float in [-TAGLIO_MEZZA, 0.0, TAGLIO_MEZZA]:
			y = maxf(y, ground_height(c.x + dx.x * o, c.z + dx.z * o))
		y += 0.06
		# vicino al circuito si raccorda alla quota dell'asfalto
		var kk := nearest(c)
		y = lerpf(pts[kk].y + 0.015, y, smoothstep(rail_offset, rail_offset + 8.0, d_strada))
		var riga := [c + Vector3(0, y - c.y, 0) - dx * TAGLIO_MEZZA, c + Vector3(0, y - c.y, 0) + dx * TAGLIO_MEZZA]
		var erba := [riga[0] - dx * 0.9 + Vector3(0, -0.03, 0), riga[1] + dx * 0.9 + Vector3(0, -0.03, 0)]
		if not prima.is_empty():
			var u0 := lungo / 6.0; lungo += 2.0; var u1 := lungo / 6.0
			# tutte e due le facce: l'asfalto manga taglia il retro, e il verso dei triangoli cambia col verso della linea
			for v in [[prima[0][0], 0.0, u0], [prima[0][1], 1.0, u0], [riga[1], 1.0, u1], [prima[0][0], 0.0, u0], [riga[1], 1.0, u1], [riga[0], 0.0, u1],
					[prima[0][0], 0.0, u0], [riga[1], 1.0, u1], [prima[0][1], 1.0, u0], [prima[0][0], 0.0, u0], [riga[0], 0.0, u1], [riga[1], 1.0, u1]]:
				st.set_normal(Vector3.UP); st.set_uv(Vector2(v[1], v[2])); st.add_vertex(v[0])
			for lato in 2:
				var a0: Vector3 = prima[0][lato]; var a1: Vector3 = riga[lato]; var b0: Vector3 = prima[1][lato]; var b1: Vector3 = erba[lato]
				for v in [a0, b0, b1, a0, b1, a1, a0, b1, b0, a0, a1, b1]:   # due versi: lo stile B2 rifa' il materiale a una faccia
					bordo.set_normal(Vector3.UP); bordo.add_vertex(v)
		prima = [riga, erba]
	# 9/12 sera: lo stesso asfalto "manga" del circuito (senza righe), non l'asfalto PBR che da lontano veniva blu scuro
	var asfalto: ShaderMaterial = preload("res://scripts/stradina.gd").materiale_asfalto(Color(1.08, 1.05, 1.0))
	var mesh := st.commit()
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = asfalto
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.name = "Taglio"
	add_child(mi)
	var ghiaia := CarModel.mat(Color(0.36, 0.33, 0.27), Color.BLACK, 0.0, 0.0, 1.0)
	ghiaia.cull_mode = BaseMaterial3D.CULL_DISABLED
	var bm := MeshInstance3D.new(); bm.mesh = bordo.commit(); bm.material_override = ghiaia
	bm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; bm.name = "TaglioBanchina"
	add_child(bm)
	var corpo := StaticBody3D.new(); corpo.name = "CollisioneTaglio"; add_child(corpo)
	# Segnaposto senza urti (strato 0) lungo la stradina: Roadside li vede come "occupato" e non ci pianta pali della
	# luce, alberi o case sopra.
	var posto := StaticBody3D.new(); posto.name = "SegnapostoTaglio"; posto.collision_layer = 0; posto.collision_mask = 0
	add_child(posto)
	for i in range(0, n - 4, 4):
		var a := taglio[i]; var b := taglio[i + 4]
		var dir := Vector3(b.x - a.x, 0, b.z - a.z)
		if dir.length() < 0.1: continue
		var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3((TAGLIO_MEZZA + 2.5) * 2.0, 1.0, 8.0)
		cs.shape = bx
		cs.transform = Transform3D(Basis.looking_at(dir.normalized(), Vector3.UP), (a + b) / 2.0)
		posto.add_child(cs)
	var forma := mesh.create_trimesh_shape(); forma.backface_collision = true
	var col := CollisionShape3D.new(); col.shape = forma; corpo.add_child(col)


# ---------- Le fattorie ----------

func _costruisci_fattorie() -> void:
	_costruisci_taglio()
	var rng := RandomNumberGenerator.new(); rng.seed = 912
	var corpo := StaticBody3D.new(); corpo.name = "Fattorie"; add_child(corpo)
	var posa := {}   # modello -> [transform]
	var campi := {"arato": SurfaceTool.new(), "arato_scuro": SurfaceTool.new(), "grano": SurfaceTool.new(),
		"grano_scuro": SurfaceTool.new(), "medica": SurfaceTool.new(), "medica_scuro": SurfaceTool.new(), "aia": SurfaceTool.new()}
	for k in campi: (campi[k] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
	var colori_trattore := [Color(0.72, 0.1, 0.08), Color(0.16, 0.42, 0.16)]
	for zi in zone.size():
		var zr: Rect2 = zone[zi]
		var centro := zr.get_center()
		# l'aia: un piazzale di ghiaia accanto alla stradina, dal lato della fattoria
		var v := _punto_taglio_vicino(centro)
		var su_taglio: Vector2 = v[0]; var dir_t: Vector2 = v[1]
		var verso_campi := signf((centro - su_taglio).dot(Vector2(-dir_t.y, dir_t.x)))
		var nrm := Vector2(-dir_t.y, dir_t.x) * verso_campi   # dal taglio verso l'interno della fattoria
		var aia_c := su_taglio + nrm * (TAGLIO_MEZZA + 1.0 + 24.0)
		var aia := Rect2(aia_c - Vector2(24, 24), Vector2(48, 48))
		_piastra(campi["aia"], aia_c, dir_t, nrm, 24.0, 25.0, 0.05)
		# il casolare guarda la stradina, il fienile di fronte sull'altro lato dell'aia, il silo accanto al fienile
		var casa := "nostro_chalet_004" if zi == 0 else "nostro_chalet_005"
		var fienile := "nostro_fienile_001" if zi == 0 else "nostro_fienile_003"
		var p_casa := aia_c + dir_t * -11.0 + nrm * 4.0
		var p_fien := aia_c + dir_t * 12.0 + nrm * 9.0
		var p_silo := aia_c + dir_t * 21.0 + nrm * -4.0
		_metti(corpo, posa, casa, 11.34, p_casa, -nrm, true)
		_metti(corpo, posa, fienile, 8.34, p_fien, -dir_t, true)
		_silo(corpo, p_silo, rng)
		_metti(corpo, posa, "nostro_catasta", 1.3, p_casa + dir_t * -7.5 + nrm * 2.0, dir_t, true)
		_metti(corpo, posa, "nostro_fontana", 1.6, aia_c + dir_t * -1.0 + nrm * -10.0, nrm, true)
		# trattore col rimorchio parcheggiato nell'aia, balle accanto al fienile
		_trattore(corpo, aia_c + dir_t * 2.0 + nrm * 8.0, nrm.rotated(0.6 if zi == 0 else -0.5), colori_trattore[zi], rng)
		for b in 5:
			var pb := p_fien + dir_t * -7.5 + nrm * (-4.0 + b * 1.9)
			_metti(corpo, posa, "nostro_balla_fieno", 1.5, pb, dir_t, false)
		# alberi intorno all'aia (larici e un abete), fuori dai campi
		for a in 4:
			var pa := aia_c + dir_t * rng.randf_range(-22.0, 22.0) + nrm * rng.randf_range(20.0, 24.0)
			var hh := ground_height(pa.x, pa.y)
			posa.get_or_add("nostro_larice", []).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.85, 1.15)), Vector3(pa.x, hh - 0.1, pa.y)))
		# i campi: lotti lungo la stradina, a strisce, con la staccionata intorno
		var tipi := ["arato", "grano", "medica", "prato"]
		var lato_lotto := 34.0
		var nx := ceili(zr.size.x / lato_lotto); var nz := ceili(zr.size.y / lato_lotto)
		var lotto_i := 0
		for gz in nz:
			for gx in nx:
				var r := Rect2(zr.position + Vector2(gx, gz) * zr.size / Vector2(nx, nz), zr.size / Vector2(nx, nz)).grow(-2.0)
				var rc := r.get_center()
				if r.grow(3.0).intersects(aia): continue
				if _vicino_taglio(rc).x < TAGLIO_MEZZA + 6.0 + r.size.length() * 0.5:
					# taglia il lotto sul lato della stradina: tiene solo la parte lontana
					var ok := true
					for ang in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
						if _vicino_taglio(ang).x < TAGLIO_MEZZA + 5.0: ok = false
					if not ok: continue
				if _dist_strada_vera(rc.x, rc.y) < rail_offset + 12.0 + r.size.length() * 0.5: continue
				var tipo: String = tipi[(lotto_i + zi) % tipi.size()]
				lotto_i += 1
				if tipo != "prato":
					_campo(campi[tipo], campi[tipo + "_scuro"], r, (lotto_i % 2) == 0)
				else:
					for b in rng.randi_range(4, 7):
						var pb := Vector2(rng.randf_range(r.position.x + 3, r.end.x - 3), rng.randf_range(r.position.y + 3, r.end.y - 3))
						_metti(corpo, posa, "nostro_balla_fieno", 1.5, pb, Vector2.from_angle(rng.randf() * TAU), false)
					if zi == 1:
						for pc in 5:
							var pp := Vector2(rng.randf_range(r.position.x + 3, r.end.x - 3), rng.randf_range(r.position.y + 3, r.end.y - 3))
							_metti(corpo, posa, "nostro_pecora", 0.9, pp, Vector2.from_angle(rng.randf() * TAU), false)
				_staccionata(posa, r)
	var colori := {"arato": Color(0.42, 0.29, 0.18), "arato_scuro": Color(0.3, 0.2, 0.12), "grano": Color(0.86, 0.72, 0.32),
		"grano_scuro": Color(0.74, 0.6, 0.24), "medica": Color(0.36, 0.58, 0.2), "medica_scuro": Color(0.27, 0.47, 0.15), "aia": Color(0.3, 0.27, 0.22)}
	for k in campi:
		var mesh := (campi[k] as SurfaceTool).commit()
		if mesh.get_surface_count() == 0: continue
		var m := CarModel.mat(colori[k], Color.BLACK, 0.0, 0.0, 1.0)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m; mi.name = "Campi_" + k
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 900.0
		add_child(mi)
	for modello in posa:
		Paesino._semina(self, modello, _alto_di(modello), posa[modello], 600.0 if modello.begins_with("nostro_chalet") or modello.begins_with("nostro_fienile") else 260.0)


const ALTEZZE := {"nostro_balla_fieno": 1.5, "nostro_pecora": 0.9, "nostro_catasta": 1.3, "nostro_fontana": 1.6,
	"nostro_staccionata": 1.1, "nostro_larice": 12.0}

func _alto_di(modello: String) -> float:
	if ALTEZZE.has(modello): return ALTEZZE[modello]
	if modello.begins_with("nostro_chalet"): return 11.34
	return 8.34


## Il punto della stradina piu' vicino a p e la sua direzione (in pianta), lontano dai capi.
func _punto_taglio_vicino(p: Vector2) -> Array:
	var best := INF; var bi := 0
	for i in range(20, taglio.size() - 20):
		var d := p.distance_to(Vector2(taglio[i].x, taglio[i].z))
		if d < best: best = d; bi = i
	var a := taglio[bi - 2]; var b := taglio[bi + 2]
	return [Vector2(taglio[bi].x, taglio[bi].z), Vector2(b.x - a.x, b.z - a.z).normalized()]


## Un modello della libreria posato a terra, col davanti (+z) verso `verso`; i solidi hanno la loro scatola d'urto.
func _metti(corpo: StaticBody3D, posa: Dictionary, modello: String, alto: float, p: Vector2, verso: Vector2, solido: bool) -> void:
	if not Scenery.exists(modello): return
	var basis := Basis.looking_at(-Vector3(verso.x, 0, verso.y), Vector3.UP)
	var box := AABB(); var primo := true
	for part in Scenery.parts(modello, alto):
		var b: AABB = (part[1] as Transform3D) * (part[0] as Mesh).get_aabb()
		box = b if primo else box.merge(b); primo = false
	# a terra sul punto piu' basso dell'impronta (niente case sospese)
	var h := ground_height(p.x, p.y)
	for o in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var q := Vector3(o.x * box.size.x * 0.5, 0, o.y * box.size.z * 0.5)
		q = basis * q
		h = minf(h, ground_height(p.x + q.x, p.y + q.z))
	var xf := Transform3D(basis, Vector3(p.x, h - 0.08, p.y))
	posa.get_or_add(modello, []).append(xf)
	if solido and box.size.y > 1.0:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new(); sh.size = box.size * Vector3(0.95, 1.0, 0.95); cs.shape = sh
		cs.transform = xf * Transform3D(Basis.IDENTITY, box.get_center())
		corpo.add_child(cs)


func _staccionata(posa: Dictionary, r: Rect2) -> void:
	if not Scenery.exists("nostro_staccionata"): return
	var largo := Paesino._largo_di("nostro_staccionata", 1.1)
	var angoli := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		var a: Vector2 = angoli[i]; var b: Vector2 = angoli[(i + 1) % 4]
		var quanti := maxi(1, int(a.distance_to(b) / largo))
		var dir := (b - a).normalized()
		for j in quanti:
			if j == quanti / 2 and i == 0: continue    # il cancello: un varco per lato
			var p := a.lerp(b, (j + 0.5) / quanti)
			if _vicino_taglio(p).x < TAGLIO_MEZZA + 2.5: continue
			var basis := Basis.looking_at(Vector3(dir.y, 0, -dir.x), Vector3.UP)   # la staccionata corre lungo il lato
			posa.get_or_add("nostro_staccionata", []).append(Transform3D(basis, Vector3(p.x, ground_height(p.x, p.y) - 0.05, p.y)))


## Un campo a strisce (solchi o file) che segue il terreno, 6 cm sopra.
func _campo(chiaro: SurfaceTool, scuro: SurfaceTool, r: Rect2, lungo_x: bool) -> void:
	var largo := 1.6
	var lungo := r.size.x if lungo_x else r.size.y
	var traverso := r.size.y if lungo_x else r.size.x
	var file := int(traverso / largo)
	var passi := maxi(1, int(lungo / 4.0))
	for f in file:
		var st := chiaro if f % 2 == 0 else scuro
		var su := 0.06 if f % 2 == 0 else 0.1
		for j in passi:
			var q := []
			for c in [[j, f], [j + 1, f], [j + 1, f + 1], [j, f + 1]]:
				var a: float = lungo * float(c[0]) / passi; var b: float = largo * float(c[1])
				var p := r.position + (Vector2(a, b) if lungo_x else Vector2(b, a))
				q.append(Vector3(p.x, ground_height(p.x, p.y) + su, p.y))
			for v in [q[0], q[1], q[2], q[0], q[2], q[3]]:
				st.set_normal(Vector3.UP); st.add_vertex(v)


## Una piastra quadrata (l'aia) orientata sulla stradina.
func _piastra(st: SurfaceTool, c: Vector2, u: Vector2, v: Vector2, mu: float, mv: float, su: float) -> void:
	var passi := 12
	for i in passi:
		for j in passi:
			var q := []
			for o in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
				var p := c + u * lerpf(-mu, mu, float(o[0]) / passi) + v * lerpf(-mv, mv, float(o[1]) / passi)
				q.append(Vector3(p.x, ground_height(p.x, p.y) + su, p.y))
			for w in [q[0], q[1], q[2], q[0], q[2], q[3]]:
				st.set_normal(Vector3.UP); st.add_vertex(w)


# ---------- Silo e trattore, fatti da noi ----------

func _pezzo(padre: Node3D, mesh: Mesh, m: Material, pos: Vector3, rot := Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m
	mi.position = pos; mi.rotation = rot
	mi.visibility_range_end = 450.0
	padre.add_child(mi)


func _cil(r: float, h: float, lati := 16) -> CylinderMesh:
	var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = h; c.radial_segments = lati; c.rings = 1
	return c


func _scat(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new(); b.size = s
	return b


func _silo(corpo: StaticBody3D, p: Vector2, rng: RandomNumberGenerator) -> void:
	var n := Node3D.new(); n.name = "Silo"
	var h := ground_height(p.x, p.y)
	n.position = Vector3(p.x, h - 0.1, p.y)
	add_child(n)
	var cemento := CarModel.mat(Color(0.78, 0.76, 0.72), Color.BLACK, 0.0, 0.0, 0.95)
	var lamiera := CarModel.mat(Color(0.55, 0.58, 0.6), Color.BLACK, 0.0, 0.5, 0.5)
	var ruggine := CarModel.mat(Color(0.5, 0.3, 0.2), Color.BLACK, 0.0, 0.2, 0.8)
	var alto := rng.randf_range(11.0, 13.0)
	_pezzo(n, _cil(2.5, alto, 20), cemento, Vector3(0, alto / 2.0, 0))
	for k in 4:   # cerchiature
		_pezzo(n, _cil(2.58, 0.25, 20), lamiera, Vector3(0, 1.5 + k * (alto - 2.0) / 3.0, 0))
	var tetto := CylinderMesh.new(); tetto.top_radius = 0.3; tetto.bottom_radius = 2.7; tetto.height = 1.6; tetto.radial_segments = 20
	_pezzo(n, tetto, ruggine, Vector3(0, alto + 0.8, 0))
	# la scaletta di lato
	_pezzo(n, _scat(Vector3(0.08, alto, 0.08)), lamiera, Vector3(2.62, alto / 2.0, -0.3))
	_pezzo(n, _scat(Vector3(0.08, alto, 0.08)), lamiera, Vector3(2.62, alto / 2.0, 0.3))
	for k in int(alto / 0.6):
		_pezzo(n, _scat(Vector3(0.06, 0.05, 0.6)), lamiera, Vector3(2.62, 0.4 + k * 0.6, 0))
	var cs := CollisionShape3D.new(); var sh := CylinderShape3D.new(); sh.radius = 2.6; sh.height = alto
	cs.shape = sh; cs.position = n.position + Vector3(0, alto / 2.0, 0); corpo.add_child(cs)


## Trattore anni '60 (senza marchi) col rimorchio carico di balle; `verso` e' dove guarda il muso.
func _trattore(corpo: StaticBody3D, p: Vector2, verso: Vector2, colore: Color, rng: RandomNumberGenerator) -> void:
	var n := Node3D.new(); n.name = "Trattore"
	n.position = Vector3(p.x, ground_height(p.x, p.y), p.y)
	n.basis = Basis.looking_at(Vector3(verso.x, 0, verso.y), Vector3.UP)   # muso verso -z locale
	add_child(n)
	var vernice := CarModel.mat(colore, Color.BLACK, 0.0, 0.1, 0.5)
	var nero := CarModel.mat(Color(0.08, 0.08, 0.08), Color.BLACK, 0.0, 0.0, 0.9)
	var cerchio := CarModel.mat(Color(0.85, 0.82, 0.75), Color.BLACK, 0.0, 0.2, 0.6)
	var grigio := CarModel.mat(Color(0.3, 0.3, 0.32), Color.BLACK, 0.0, 0.6, 0.4)
	var legno := CarModel.mat(Color(0.5, 0.36, 0.22), Color.BLACK, 0.0, 0.0, 0.9)
	var fieno := CarModel.mat(Color(0.88, 0.76, 0.4), Color.BLACK, 0.0, 0.0, 1.0)
	# cofano e motore
	_pezzo(n, _scat(Vector3(0.9, 0.85, 1.9)), vernice, Vector3(0, 1.25, -0.9))
	_pezzo(n, _scat(Vector3(0.7, 0.55, 1.6)), grigio, Vector3(0, 0.75, -0.8))
	_pezzo(n, _scat(Vector3(0.95, 0.12, 0.08)), grigio, Vector3(0, 1.3, -1.86))   # griglia
	_pezzo(n, _cil(0.06, 1.0, 8), nero, Vector3(0.3, 2.0, -1.4))                  # scarico
	# sedile, volante, parafanghi
	_pezzo(n, _scat(Vector3(0.6, 0.12, 0.55)), nero, Vector3(0, 1.55, 0.55))
	_pezzo(n, _scat(Vector3(0.6, 0.6, 0.1)), nero, Vector3(0, 1.85, 0.85))
	_pezzo(n, _cil(0.22, 0.04, 12), nero, Vector3(0, 1.9, 0.1), Vector3(-0.9, 0, 0))
	for lato: float in [-1.0, 1.0]:
		_pezzo(n, _scat(Vector3(0.5, 0.08, 1.4)), vernice, Vector3(lato * 0.85, 1.75, 0.55))
		# ruote dietro grandi, davanti piccole
		_pezzo(n, _cil(0.82, 0.45, 18), nero, Vector3(lato * 0.85, 0.82, 0.55), Vector3(0, 0, PI / 2.0))
		_pezzo(n, _cil(0.48, 0.47, 14), cerchio, Vector3(lato * 0.85, 0.82, 0.55), Vector3(0, 0, PI / 2.0))
		_pezzo(n, _cil(0.45, 0.28, 14), nero, Vector3(lato * 0.62, 0.45, -1.45), Vector3(0, 0, PI / 2.0))
		_pezzo(n, _cil(0.26, 0.3, 12), cerchio, Vector3(lato * 0.62, 0.45, -1.45), Vector3(0, 0, PI / 2.0))
		_pezzo(n, _scat(Vector3(0.1, 0.1, 0.1)), CarModel.mat(Color(1, 0.95, 0.8), Color(1, 0.95, 0.8), 0.6), Vector3(lato * 0.35, 1.45, -1.87))
	# il rimorchio dietro, col timone
	var r0 := 1.6
	_pezzo(n, _scat(Vector3(0.12, 0.12, 1.4)), grigio, Vector3(0, 0.75, r0 + 0.4))
	_pezzo(n, _scat(Vector3(2.0, 0.22, 4.0)), legno, Vector3(0, 1.05, r0 + 3.0))
	for lato: float in [-1.0, 1.0]:
		_pezzo(n, _scat(Vector3(0.08, 0.5, 4.0)), legno, Vector3(lato * 0.98, 1.4, r0 + 3.0))
		_pezzo(n, _cil(0.45, 0.3, 14), nero, Vector3(lato * 0.9, 0.45, r0 + 3.0), Vector3(0, 0, PI / 2.0))
	_pezzo(n, _scat(Vector3(2.0, 0.5, 0.08)), legno, Vector3(0, 1.4, r0 + 1.0))
	_pezzo(n, _scat(Vector3(2.0, 0.5, 0.08)), legno, Vector3(0, 1.4, r0 + 5.0))
	# balle quadre sul rimorchio, su due piani
	for piano in 2:
		for k in (4 if piano == 0 else 3):
			for lato in 2:
				if piano == 1 and rng.randf() < 0.25: continue
				_pezzo(n, _scat(Vector3(0.88, 0.48, 0.95)), fieno, Vector3(-0.47 + lato * 0.94, 1.42 + piano * 0.5, r0 + 1.6 + k * 0.97 + piano * 0.45))
	var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = Vector3(2.1, 2.0, 7.2)
	cs.shape = sh; cs.transform = n.transform * Transform3D(Basis.IDENTITY, Vector3(0, 1.0, 1.4)); corpo.add_child(cs)


## Il nome dei file del circuito (strada cotta assets/strade/mountain.scn e il resto) resta quello di prima.
func _id_circuito() -> String:
	return "mountain"


## Il guardrail del circuito, con le due aperture del taglio. Alle aperture il guardrail non finisce di testa (nella
## prima gara di prova due avversari larghi in uscita ci sono rimasti incastrati): negli ultimi 16 m prima e dopo
## l'apertura si allarga verso l'esterno fino a 2,5 m, come i terminali svasati veri, e un'auto che lo tocca scivola via.
func _build_rails() -> void:
	var steel := CarModel.mat(Color(0.72, 0.74, 0.76), Color.BLACK, 0.0, 0.85, 0.35)
	var n := pts.size()
	var sections := []
	for side: float in [-1.0, 1.0]:
		var saltati := PackedInt32Array()
		for k in range(0, n, 2):
			if _rail_skip(k, side): saltati.append(k)
		var fuori := func(e: int) -> float:
			var vicino := 99
			for s in saltati:
				var d := absi(e - s); d = mini(d, n - d)
				vicino = mini(vicino, d)
			return 2.5 * pow(1.0 - vicino / 8.0, 2.0) if vicino <= 8 else 0.0
		for k in range(0, n, 2):
			if saltati.has(k): continue
			var k2 := _k(k + 2)
			if k2 == k: continue
			sections.append([pts[k] + _right(k) * side * (rail_offset + fuori.call(k)), pts[k2] + _right(k2) * side * (rail_offset + fuori.call(k2))])
	var rails := GuardRails.new()
	add_child(rails)
	rails.build(sections, steel)
