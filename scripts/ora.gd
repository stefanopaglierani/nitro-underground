class_name Ora
## TIME OF DAY (6/12/2026 night, Stefano: "after choosing the circuit, before starting the race, put 4 options:
## day, night, sunset and dawn, and see them on all the races... for the moment let's make it manual, so we can do
## our tests"). The menu sets `scelta`; in the race, after Luce and Meteo and BEFORE style B2 (which reads the sun
## direction), `applica` changes sun, sky, diffuse light and haze. "day" does not touch the daytime circuits; Chicago (born at
## night) with "night" stays as it is and with the other three gets a new sky and sun.
## With rain or snow the weather's overcast sky stays: only the colour and strength of the light change.
## Tests without the menu: -- --ora=day|dawn|sunset|night
const GIORNO := "day"
const ALBA := "dawn"
const TRAMONTO := "sunset"
const NOTTE := "night"
const ORE := [GIORNO, ALBA, TRAMONTO, NOTTE]
const NOMI := {GIORNO: "DAY", ALBA: "DAWN", TRAMONTO: "SUNSET", NOTTE: "NIGHT"}

## "" = the circuit's own time (tests without the menu: Chicago at night, the others by day)
static var scelta := ""

## sun height (degrees), turn relative to the circuit's sun (degrees), sun colour and strength, colour and strength of the
## diffuse light, haze colour and density factor, exposure, sky [zenith, horizon, lit clouds,
## shaded clouds, coverage, strength of the sun disc]
const TABELLA := {
	GIORNO: [42.0, 0.0, Color(1.0, 0.96, 0.88), 0.95, Color(0.75, 0.83, 1.0), 0.38, Color(0.55, 0.66, 0.82), 1.0, 0.85,
		[Color(0.10, 0.42, 0.93), Color(0.62, 0.82, 1.0), Color(1.0, 1.0, 1.0), Color(0.80, 0.86, 0.96), 0.62, 1.0]],
	ALBA: [11.0, 180.0, Color(1.0, 0.78, 0.66), 0.72, Color(0.78, 0.74, 0.95), 0.36, Color(0.92, 0.78, 0.80), 2.2, 0.85,
		[Color(0.30, 0.44, 0.82), Color(1.0, 0.74, 0.70), Color(1.0, 0.86, 0.84), Color(0.60, 0.55, 0.78), 0.56, 1.0]],
	TRAMONTO: [8.0, 0.0, Color(1.0, 0.52, 0.26), 0.85, Color(0.80, 0.56, 0.62), 0.34, Color(0.95, 0.55, 0.36), 1.4, 0.85,
		[Color(0.16, 0.18, 0.50), Color(1.0, 0.52, 0.22), Color(1.0, 0.68, 0.46), Color(0.42, 0.26, 0.44), 0.56, 1.0]],
	NOTTE: [48.0, 60.0, Color(0.56, 0.66, 1.0), 0.22, Color(0.34, 0.42, 0.80), 0.36, Color(0.05, 0.07, 0.17), 1.3, 0.95, []],
}


static func e_notte() -> bool:
	return scelta == NOTTE


## Is the race in the dark? (headlights on): the chosen time, or the circuit's own if none was chosen.
static func buio(livello_di_notte: bool) -> bool:
	return livello_di_notte if scelta == "" else scelta == NOTTE


static func leggi_argomenti() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ora=") and a.substr(6) in ORE:
			scelta = a.substr(6)


static func applica(parent: Node, livello_di_notte: bool) -> void:
	leggi_argomenti()
	print("[ora] %s" % (scelta if scelta != "" else "(the circuit's own)"))
	if scelta == "":
		return
	if scelta == NOTTE and livello_di_notte:
		return   # Chicago at night is already done
	if scelta == GIORNO and not livello_di_notte:
		return   # the daytime circuits stay as they are
	var env: Environment = null
	var sole: DirectionalLight3D = null
	for c in parent.get_children():
		if c is WorldEnvironment: env = (c as WorldEnvironment).environment
		elif c is DirectionalLight3D and sole == null: sole = c
	if env == null or sole == null:
		return
	var t: Array = TABELLA[scelta]
	var coperto := Meteo.tempo != Meteo.SERENO
	var meno := 0.35 if coperto else 1.0   # under the weather's clouds little sun gets through
	sole.rotation_degrees = Vector3(-float(t[0]), sole.rotation_degrees.y + float(t[1]), 0.0)
	sole.light_color = (t[2] as Color).lerp(Color(0.9, 0.93, 1.0), 0.6 if coperto else 0.0)
	sole.light_energy = float(t[3]) * meno
	sole.shadow_opacity = 0.4 if coperto else (0.75 if scelta == NOTTE else 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = t[4]
	env.ambient_light_energy = float(t[5])
	env.tonemap_exposure = float(t[8])
	env.fog_enabled = true
	if not coperto:
		env.fog_light_color = t[6]
		env.fog_density = maxf(env.fog_density, 0.0005) * float(t[7])
	elif scelta == NOTTE:
		env.fog_light_color = Color(0.07, 0.07, 0.10)
	else:
		env.fog_light_color = env.fog_light_color.lerp(t[6], 0.35)
	if scelta == NOTTE:
		env.glow_enabled = true
		env.glow_intensity = 0.7
		env.glow_hdr_threshold = 0.95
	if coperto:
		return   # the weather's overcast sky stays
	if env.sky == null:
		env.sky = Sky.new(); env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	var mat := ShaderMaterial.new()
	if scelta == NOTTE:
		mat.shader = load("res://shaders/night_sky.gdshader")
	else:
		var k: Array = t[9]
		mat.shader = load("res://shaders/cielo_meteo.gdshader")
		mat.set_shader_parameter("zenith", k[0]); mat.set_shader_parameter("horizon", k[1])
		mat.set_shader_parameter("cloud_lit", k[2]); mat.set_shader_parameter("cloud_shade", k[3])
		mat.set_shader_parameter("cover", k[4]); mat.set_shader_parameter("sun_strength", k[5])
	env.sky.sky_material = mat
	env.background_mode = Environment.BG_SKY
