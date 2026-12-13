class_name Meteo
## RACE WEATHER, part 1 (5/12/2026, Stefano). Before every race it is decided whether the weather is bad, as with a dice:
## every circuit has its own probability (BASE); at every race the percentage moves randomly by 0-10 points up or
## down ("in this race 5% but in the next it will be 2%, we never widen the range above 10%"), then a
## 100-sided dice is rolled: if it comes up at the threshold or below, it rains (or snows). E.g. New Delhi 60%: shift -5 -> threshold 55,
## dice 1-55 = rain.
## Three skies that are recognised at once (shaders/cielo_meteo.gdshader): clear blue with a few white clouds,
## rain dark grey with almost black clouds, snow grey with grey clouds. With an overcast sky the light drops: the sun
## much weaker, light shadows, grey haze, dull colours.
## Part 1 = only the look: the cars' grip does not change yet (part 2: grip, falling rain and snow,
## wet or snowy asphalt).
## PART 2 (6/12/2026 evening): lower tyre grip (ADERENZA, for all the cars in the race, and the rivals
## slow down in corners in proportion), rain or snow falling around the camera, wet asphalt (dark,
## glossy, puddles) or snowy, and with snowy weather the terrain white too.
## Test without the dice: -- --meteo=sereno|pioggia|neve   (grip by hand: -- --aderenza=0.7)
const SERENO := "sereno"
const PIOGGIA := "pioggia"
const NEVE := "neve"
## circuit (as in Main.make_level) -> [probability %, what falls]. Route 66 and Puerto Rico never.
const BASE := {
	"delhi": [60, PIOGGIA],
	"finland": [60, NEVE],
	"riviera": [10, PIOGGIA],   # 6/12: Côte d'Azur, almost always sunny (to be confirmed with Stefano)
	"isleofman": [45, PIOGGIA],   # 6/12: Isle of Man, it rains often (to be confirmed with Stefano)
	"greece": [10, PIOGGIA],   # 6/12: Greece, almost always sunny (to be confirmed with Stefano)
	"tokyo": [30, PIOGGIA],
	"dubai": [15, PIOGGIA],   # 6/12 evening: Dubai, sunny almost always (to be confirmed with Stefano)
	"sydney": [15, PIOGGIA],   # 6/12 evening: Sydney, almost always sunny (to be confirmed with Stefano)   # 6/12: Tokyo in spring (to be confirmed with Stefano)
	"lakes": [30, PIOGGIA],
	"night": [30, PIOGGIA],
	"mountain": [40, NEVE],
	"highway": [40, PIOGGIA],
	"coast": [0, PIOGGIA],
	"desert": [0, PIOGGIA],
}
const SPOSTAMENTO_MAX := 10
## Tyre grip with the race's weather (1 = dry).
const ADERENZA := {SERENO: 1.0, PIOGGIA: 0.8, NEVE: 0.65}

## Sky colours: zenith, horizon, lit clouds, shaded clouds, coverage (lower = more clouds), sun.
const CIELI := {
	SERENO: [Color(0.10, 0.42, 0.93), Color(0.62, 0.82, 1.0), Color(1.0, 1.0, 1.0), Color(0.80, 0.86, 0.96), 0.62, 1.0],
	PIOGGIA: [Color(0.20, 0.21, 0.24), Color(0.36, 0.37, 0.40), Color(0.17, 0.17, 0.19), Color(0.06, 0.06, 0.07), 0.34, 0.0],
	NEVE: [Color(0.52, 0.54, 0.58), Color(0.76, 0.77, 0.80), Color(0.66, 0.67, 0.70), Color(0.47, 0.48, 0.51), 0.36, 0.0],
	"pioggia_notte": [Color(0.03, 0.03, 0.04), Color(0.13, 0.10, 0.13), Color(0.08, 0.08, 0.09), Color(0.03, 0.03, 0.035), 0.34, 0.0],
}

## The weather of the current race (part 2 will read it too: grip, falling rain).
static var tempo := SERENO
## Last roll, for the log: [base, shift, threshold, dice].
static var tiro := []
## Grip of the current race (read by Car._grip_boost). Back to 1 at every race with clear weather.
static var aderenza := 1.0


## Rolls the dice for the circuit `livello` and sets sky and light. To be called after Luce.tara().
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


## Wet or snowy asphalt (arte/shader/asfalto_manga.gdshader: bagnato, neve), always set again (even to 0) because the
## road material can be shared between one race and the next; with snow the terrain turns white too.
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


## Rain or snow falling in a block of air that follows the camera (particles on the CPU: they work with the
## Compatibility renderer). The drops are thin vertical lines, the flakes white dots that fall slowly.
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
	# At night with clear weather the starry sky of Chicago stays.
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
	# Overcast sky: little sun gets through, the shadows almost disappear, grey haze, dull colours.
	var neve := t == NEVE
	if sole:
		sole.light_energy *= 0.45 if neve else 0.3
		sole.light_color = Color(0.92, 0.95, 1.0)
		sole.shadow_opacity = 0.35
	env.ambient_light_energy *= 1.3 if neve else 1.15   # the sky is darker: the diffuse light must not disappear
	env.fog_enabled = true
	env.fog_light_color = Color(0.74, 0.76, 0.80) if neve else (Color(0.08, 0.08, 0.10) if notte else Color(0.40, 0.42, 0.46))
	env.fog_density = maxf(env.fog_density * 2.2, 0.0012)
	env.fog_sky_affect = 0.3
	env.adjustment_enabled = true
	env.adjustment_saturation *= 0.85 if neve else 0.75
	env.glow_intensity *= 0.6
