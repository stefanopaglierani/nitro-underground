class_name Meteo
## METEO IN GARA, parte 1 (5/12/2026, Stefano). Prima di ogni gara si decide se c'e' brutto tempo, come col dado:
## ogni circuito ha la sua probabilita' (BASE); a ogni gara la percentuale si sposta a caso di 0-10 punti in su o in
## giu' ("in questa gara il 5% ma nella prossima sara' il 2%, il range non lo allarghiamo mai sopra al 10%"), poi si
## tira un dado da 100: se esce la soglia o meno, piove (o nevica). Es. New Delhi 60%: spostamento -5 -> soglia 55,
## dado 1-55 = pioggia.
## Tre cieli che si riconoscono subito (shaders/cielo_meteo.gdshader): sereno azzurro con poche nuvole bianche,
## pioggia grigio scuro con nuvole quasi nere, neve grigio con nuvole grigie. Col cielo coperto la luce cala: sole
## molto piu' debole, ombre leggere, foschia grigia, colori spenti.
## Parte 1 = solo l'aspetto: l'aderenza delle auto non cambia ancora (parte 2: aderenza, pioggia e neve che cadono,
## asfalto bagnato o innevato).
## PARTE 2 (6/12/2026 sera): aderenza delle gomme piu' bassa (ADERENZA, per tutte le auto in gara, e gli avversari
## rallentano in curva in proporzione), pioggia o neve che cadono intorno alla telecamera, asfalto bagnato (scuro,
## lucido, pozzanghere) o innevato, e col tempo da neve anche il terreno bianco.
## Prova senza dado: -- --meteo=sereno|pioggia|neve   (aderenza a mano: -- --aderenza=0.7)
const SERENO := "sereno"
const PIOGGIA := "pioggia"
const NEVE := "neve"
## circuito (come in Main.make_level) -> [probabilita' %, che cosa cade]. Route 66 e Puerto Rico mai.
const BASE := {
	"delhi": [60, PIOGGIA],
	"finland": [60, NEVE],
	"riviera": [10, PIOGGIA],   # 6/12: Costa Azzurra, quasi sempre sole (da confermare con Stefano)
	"isleofman": [45, PIOGGIA],   # 6/12: Isola di Man, piove spesso (da confermare con Stefano)
	"greece": [10, PIOGGIA],   # 6/12: Grecia, quasi sempre sole (da confermare con Stefano)
	"tokyo": [30, PIOGGIA],
	"dubai": [15, PIOGGIA],   # 6/12 sera: Dubai, sole quasi sempre (da confermare con Stefano)
	"sydney": [15, PIOGGIA],   # 6/12 sera: Sydney, quasi sempre sole (da confermare con Stefano)   # 6/12: Tokyo in primavera (da confermare con Stefano)
	"lakes": [30, PIOGGIA],
	"night": [30, PIOGGIA],
	"mountain": [40, NEVE],
	"highway": [40, PIOGGIA],
	"coast": [0, PIOGGIA],
	"desert": [0, PIOGGIA],
}
const SPOSTAMENTO_MAX := 10
## Aderenza delle gomme col tempo della gara (1 = asciutto).
const ADERENZA := {SERENO: 1.0, PIOGGIA: 0.8, NEVE: 0.65}

## Colori dei cieli: zenit, orizzonte, nuvole illuminate, nuvole in ombra, copertura (piu' bassa = piu' nuvole), sole.
const CIELI := {
	SERENO: [Color(0.10, 0.42, 0.93), Color(0.62, 0.82, 1.0), Color(1.0, 1.0, 1.0), Color(0.80, 0.86, 0.96), 0.62, 1.0],
	PIOGGIA: [Color(0.20, 0.21, 0.24), Color(0.36, 0.37, 0.40), Color(0.17, 0.17, 0.19), Color(0.06, 0.06, 0.07), 0.34, 0.0],
	NEVE: [Color(0.52, 0.54, 0.58), Color(0.76, 0.77, 0.80), Color(0.66, 0.67, 0.70), Color(0.47, 0.48, 0.51), 0.36, 0.0],
	"pioggia_notte": [Color(0.03, 0.03, 0.04), Color(0.13, 0.10, 0.13), Color(0.08, 0.08, 0.09), Color(0.03, 0.03, 0.035), 0.34, 0.0],
}

## Il tempo della gara in corso (lo leggera' anche la parte 2: aderenza, pioggia che cade).
static var tempo := SERENO
## Ultimo tiro, per il registro: [base, spostamento, soglia, dado].
static var tiro := []
## Aderenza della gara in corso (la legge Car._grip_boost). Torna a 1 a ogni gara col sereno.
static var aderenza := 1.0


## Tira il dado per il circuito `livello` e mette cielo e luce. Da chiamare dopo Luce.tara().
static func applica(parent: Node, livello: String, notte := false) -> String:
	tempo = decidi(livello)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--meteo="): tempo = a.substr(8)
	aderenza = float(ADERENZA.get(tempo, 1.0))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--aderenza="): aderenza = float(a.substr(11))
	print("[meteo] %s: base/spostamento/soglia/dado %s -> %s, aderenza %.2f" % [livello, tiro, tempo, aderenza])
	_strada(parent, tempo)
	_metti(parent, tempo, notte)
	if tempo != SERENO:
		_cade(parent, tempo)
	return tempo


## Asfalto bagnato o innevato (arte/shader/asfalto_manga.gdshader: bagnato, neve), sempre rimessi (anche a 0) perche' il
## materiale della strada puo' essere condiviso fra una gara e l'altra; con la neve anche il terreno si imbianca.
static func _strada(parent: Node, t: String) -> void:
	var usura := preload("res://arte/texture_dipinte/asfalto_usura.png")
	for mi: MeshInstance3D in parent.find_children("*", "MeshInstance3D", true, false):
		var mats := []
		if mi.material_override: mats.append(mi.material_override)
		if mi.mesh:
			for k in mi.mesh.get_surface_count():
				var m := mi.get_surface_override_material(k)
				if m == null: m = mi.mesh.surface_get_material(k)
				if m: mats.append(m)
		for m in mats:
			if not (m is ShaderMaterial) or (m as ShaderMaterial).shader == null: continue
			var sm := m as ShaderMaterial
			var path := sm.shader.resource_path
			if path.ends_with("asfalto_manga.gdshader"):
				if sm.get_shader_parameter("usura_tex") == null: sm.set_shader_parameter("usura_tex", usura)
				sm.set_shader_parameter("bagnato", 1.0 if t == PIOGGIA else 0.0)
				sm.set_shader_parameter("neve", 1.0 if t == NEVE else 0.0)
			elif path.ends_with("terrain.gdshader") and t == NEVE:
				sm.set_shader_parameter("snow_line", -1000.0)


## Pioggia o neve che cadono in un blocco d'aria che segue la telecamera (particelle sulla CPU: vanno col
## renderer Compatibility). Le gocce sono righe sottili verticali, i fiocchi punti bianchi che scendono piano.
static func _cade(parent: Node, t: String) -> void:
	var cam: Camera3D = null
	for c in parent.find_children("*", "Camera3D", true, false):
		cam = c; break
	if cam == null: return
	var p := CPUParticles3D.new()
	p.name = "Meteo_" + t
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.disable_fog = false
	var quad := QuadMesh.new()
	if t == PIOGGIA:
		p.amount = 2600
		p.lifetime = 0.9
		p.emission_box_extents = Vector3(32, 1, 32)
		p.position = Vector3(0, 16, -18)
		p.direction = Vector3(0.05, -1, 0)
		p.spread = 3.0
		p.initial_velocity_min = 24.0
		p.initial_velocity_max = 30.0
		p.gravity = Vector3(0, -9.8, 0)
		quad.size = Vector2(0.025, 0.75)
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		p.color = Color(0.78, 0.82, 0.9, 0.38)
	else:
		p.amount = 2600
		p.lifetime = 5.0
		p.emission_box_extents = Vector3(34, 1, 34)
		p.position = Vector3(0, 14, -16)
		p.direction = Vector3(0, -1, 0)
		p.spread = 25.0
		p.initial_velocity_min = 1.5
		p.initial_velocity_max = 3.0
		p.gravity = Vector3(0.3, -0.6, 0)
		quad.size = Vector2(0.16, 0.16)
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		p.color = Color(0.97, 0.98, 1.0, 1.0)
	p.preprocess = p.lifetime
	quad.material = mat
	p.mesh = quad
	cam.add_child(p)


static func decidi(livello: String) -> String:
	var b: Array = BASE.get(livello, [0, PIOGGIA])
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var spost := rng.randi_range(-SPOSTAMENTO_MAX, SPOSTAMENTO_MAX)
	var soglia: int = clampi(int(b[0]) + spost, 0, 100) if int(b[0]) > 0 else 0
	var dado := rng.randi_range(1, 100)
	tiro = [b[0], spost, soglia, dado]
	return String(b[1]) if dado <= soglia else SERENO


static func _metti(parent: Node, t: String, notte: bool) -> void:
	var env: Environment = null
	var sole: DirectionalLight3D = null
	for c in parent.get_children():
		if c is WorldEnvironment: env = (c as WorldEnvironment).environment
		elif c is DirectionalLight3D and sole == null: sole = c
	if env == null: return
	# Di notte col sereno resta il cielo stellato di Chicago.
	if notte and t == SERENO: return
	var k: Array = CIELI["pioggia_notte" if notte else t]
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/cielo_meteo.gdshader")
	mat.set_shader_parameter("zenith", k[0]); mat.set_shader_parameter("horizon", k[1])
	mat.set_shader_parameter("cloud_lit", k[2]); mat.set_shader_parameter("cloud_shade", k[3])
	mat.set_shader_parameter("cover", k[4]); mat.set_shader_parameter("sun_strength", k[5])
	if env.sky == null:
		env.sky = Sky.new(); env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.sky.sky_material = mat
	env.background_mode = Environment.BG_SKY
	if t == SERENO: return
	# Cielo coperto: il sole passa poco, le ombre quasi spariscono, foschia grigia, colori spenti.
	var neve := t == NEVE
	if sole:
		sole.light_energy *= 0.45 if neve else 0.3
		sole.light_color = Color(0.92, 0.95, 1.0)
		sole.shadow_opacity = 0.35
	env.ambient_light_energy *= 1.3 if neve else 1.15   # il cielo e' piu' scuro: la luce diffusa non deve sparire
	env.fog_enabled = true
	env.fog_light_color = Color(0.74, 0.76, 0.80) if neve else (Color(0.08, 0.08, 0.10) if notte else Color(0.40, 0.42, 0.46))
	env.fog_density = maxf(env.fog_density * 2.2, 0.0012)
	env.fog_sky_affect = 0.3
	env.adjustment_enabled = true
	env.adjustment_saturation *= 0.85 if neve else 0.75
	env.glow_intensity *= 0.6
