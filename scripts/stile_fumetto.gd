class_name StileFumetto
## "MODERN AMERICAN COMIC" STYLE (11/12/2026, Stefano: "NITRO RACERS - ART DIRECTION UPDATE"). Reference: the
## new loading pages (assets/ui/loading). From style B2 (manga, soft colours) to full, saturated colours,
## darker and crisper shadows, bold black outlines, stylised highlights on glossy surfaces, lively vegetation.
## It does not touch geometry, physics or gameplay: only the global shader values (arte/shader/toon_luce and friends),
## sun, sky and environment adjustments, plus (optionally) an ink pass on the edges (shaders/inchiostro).
## Tried on Alpine and approved by Stefano (11/12: "perfect the way you worked it... on all the rest of the
## circuits"): ON by default on all the circuits. To go back to the old B2: ATTIVO = false, or for a test
## -- --stileb2. Test without the ink pass: -- --senzainchiostro
const ATTIVO := true

## Palette of each setting: same art direction, its own colours, taken from the loading pages.
## Each circuit changes only the entries it needs; the rest comes from DEFAULT.
##   ombra: tint added in the shaded areas; forza_ombra: how much (lower = darker shadows)
##   foglie / terreno: colour push of the crowns and the lawn; verde: push of the terrain's green
##   zenit / orizzonte: clear daytime sky; sat / contrasto: final adjustment of the image
const DEFAULT := {
	"ombra": Color(0.20, 0.26, 0.62), "forza_ombra": 0.24,
	"foglie": Color(0.86, 1.10, 0.66), "terreno": Color(1.0, 1.02, 0.98), "verde": 1.12,
	"ambiente": Color(0.64, 0.66, 0.78),
	"zenit": Color(0.02, 0.24, 0.86), "orizzonte": Color(0.42, 0.72, 1.0),
	"sat": 1.06, "contrasto": 1.1, "sole": Color(1.0, 0.97, 0.92),
}
const PALETTE := {
	# Alps: cobalt blue sky, emerald green meadows, blue-grey rocks, cold blue-violet shadows
	"mountain": {
		"ombra": Color(0.18, 0.24, 0.62), "forza_ombra": 0.22,
		"foglie": Color(0.80, 1.04, 0.66), "terreno": Color(1.0, 1.02, 0.98), "verde": 1.18,
		"ambiente": Color(0.62, 0.66, 0.80),
		"zenit": Color(0.0, 0.20, 0.84), "orizzonte": Color(0.40, 0.70, 1.0),
		"sat": 1.06, "contrasto": 1.12, "sole": Color(1.0, 0.98, 0.95),
	},
	# Caribbean (Puerto Rico): turquoise sea, colourful facades, full green palms, warm light
	"coast": {"ombra": Color(0.22, 0.26, 0.64), "foglie": Color(0.84, 1.08, 0.60), "verde": 1.14,
		"zenit": Color(0.0, 0.28, 0.90), "orizzonte": Color(0.45, 0.80, 1.0), "ambiente": Color(0.66, 0.68, 0.80),
		"sole": Color(1.0, 0.96, 0.88)},
	# Chicago at night: neon and blue shadows, the starry sky stays
	"night": {"ombra": Color(0.20, 0.20, 0.55), "foglie": Color(0.84, 1.02, 0.72), "verde": 1.04},
	# Route 66 (Arizona): rocce rosse, ombre viola, cielo profondo
	"desert": {"ombra": Color(0.32, 0.22, 0.58), "forza_ombra": 0.26, "foglie": Color(0.90, 1.02, 0.60),
		"terreno": Color(1.04, 1.0, 0.94), "verde": 1.0, "zenit": Color(0.02, 0.26, 0.86),
		"orizzonte": Color(0.55, 0.78, 1.0), "ambiente": Color(0.72, 0.66, 0.74), "sole": Color(1.0, 0.95, 0.86)},
	# Autobahn Foresta Nera: abeti scuri, verdi profondi, luce fresca
	"highway": {"ombra": Color(0.16, 0.24, 0.52), "foglie": Color(0.78, 1.0, 0.66), "verde": 1.12,
		"zenit": Color(0.04, 0.26, 0.82), "ambiente": Color(0.60, 0.66, 0.76)},
	# Laghi italiani: acqua blu, ville chiare, giardini verdi
	"lakes": {"ombra": Color(0.20, 0.26, 0.62), "foglie": Color(0.82, 1.04, 0.64), "verde": 1.14,
		"zenit": Color(0.02, 0.24, 0.88)},
	# New Delhi: warm, dusty colours, warm violet shadows
	# (semplifica 0.72: Delhi's scanned facades with more detail looked dirty)
	"delhi": {"semplifica": 0.72, "ombra": Color(0.32, 0.24, 0.52), "forza_ombra": 0.26, "foglie": Color(0.88, 1.04, 0.62),
		"terreno": Color(1.04, 1.0, 0.92), "verde": 1.04, "zenit": Color(0.06, 0.30, 0.84),
		"orizzonte": Color(0.70, 0.82, 0.95), "ambiente": Color(0.72, 0.66, 0.70), "sole": Color(1.0, 0.94, 0.84)},
	# Finland: cold, clean light, birches and firs, dark blue lakes
	"finland": {"ombra": Color(0.18, 0.26, 0.62), "foglie": Color(0.78, 1.0, 0.70), "verde": 1.08,
		"terreno": Color(0.98, 1.0, 1.02), "zenit": Color(0.04, 0.28, 0.84), "ambiente": Color(0.60, 0.66, 0.80),
		"sole": Color(1.0, 0.98, 0.96)},
	# Costa Azzurra: mare blu intenso, pini marittimi, luce mediterranea
	"riviera": {"ombra": Color(0.24, 0.24, 0.62), "foglie": Color(0.84, 1.06, 0.62),
		"zenit": Color(0.0, 0.26, 0.88), "orizzonte": Color(0.45, 0.75, 1.0), "sole": Color(1.0, 0.96, 0.88)},
	# Isle of Man: very green meadows, stone walls, Atlantic sky
	"isleofman": {"ombra": Color(0.18, 0.24, 0.58), "foglie": Color(0.80, 1.06, 0.68), "verde": 1.16,
		"zenit": Color(0.06, 0.30, 0.82), "orizzonte": Color(0.55, 0.76, 0.95), "ambiente": Color(0.62, 0.66, 0.78)},
	# Greece: white houses, full blue sea and sky, grey-green olive trees
	# (lighter terrain: with the new shadows the dry grass turned dark brown)
	"greece": {"ombra": Color(0.22, 0.28, 0.66), "forza_ombra": 0.30, "foglie": Color(0.86, 1.02, 0.60),
		"terreno": Color(1.12, 1.08, 0.94), "verde": 1.10, "zenit": Color(0.0, 0.24, 0.90), "orizzonte": Color(0.42, 0.72, 1.0), "sole": Color(1.0, 0.97, 0.90)},
	# Tokyo: modern city, cherry trees, blue-violet shadows
	# (less violet shadows: the white houses in shadow turned lilac; neutral crowns: the cherry trees stay pink)
	"tokyo": {"ombra": Color(0.20, 0.25, 0.52), "forza_ombra": 0.26, "foglie": Color(1.0, 0.98, 0.92), "zenit": Color(0.04, 0.28, 0.86),
		"ambiente": Color(0.64, 0.66, 0.80)},
	# Kangaroo Canyon: terra rossa, eucalipti, cielo profondo
	"sydney": {"ombra": Color(0.30, 0.22, 0.58), "forza_ombra": 0.26, "foglie": Color(0.86, 1.0, 0.60),
		"terreno": Color(1.04, 0.98, 0.92), "verde": 1.0, "zenit": Color(0.0, 0.26, 0.88),
		"orizzonte": Color(0.50, 0.76, 1.0), "ambiente": Color(0.72, 0.66, 0.74), "sole": Color(1.0, 0.95, 0.86)},
	# Dubai: golden sand, glass and steel, clear sky
	"dubai": {"ombra": Color(0.24, 0.26, 0.58), "foglie": Color(0.88, 1.04, 0.62), "terreno": Color(1.04, 1.0, 0.92),
		"verde": 1.0, "zenit": Color(0.04, 0.30, 0.86), "orizzonte": Color(0.62, 0.80, 0.98),
		"ambiente": Color(0.72, 0.68, 0.74), "sole": Color(1.0, 0.95, 0.86)},
}

static var _letto := false
static var _attivo := false

static func attivo() -> bool:
	if not _letto:
		_letto = true
		var args := OS.get_cmdline_user_args()
		_attivo = (ATTIVO or args.has("--fumetto")) and not args.has("--stileb2")
	return _attivo

static func palette(livello: String) -> Dictionary:
	var p: Dictionary = DEFAULT.duplicate()
	p.merge(PALETTE.get(livello, {}), true)
	return p

## Global shader values (registered by StileB2.install): it starts from B2 and pushes it towards the modern comic.
static func globali(g: Dictionary, livello: String) -> void:
	var p := palette(livello)
	g["manga_saturazione"] = 1.36          # B2 1.15: full colours, no pastel
	g["manga_contrasto"] = 1.22            # new: lights lighter, darks darker inside the texture
	g["manga_semplifica"] = p.get("semplifica", 0.55)   # B2 0.75: more of the texture's character (bricks, wood, rock)
	g["manga_soglia"] = 0.12
	g["manga_morbidezza"] = 0.008          # crisp light/shadow edge, cel-shading style
	g["manga_mezzatinta"] = 0.45           # B2 0.7: less intermediate band, more contrast
	g["manga_tinta_ombra"] = p.ombra
	g["manga_forza_ombra"] = p.forza_ombra # B2 0.28: deeper shadows
	g["manga_rim"] = 0.16                  # thread of light on the edges (B2 0.1)
	g["manga_spec"] = 1.0                  # new: crisp highlights on car bodies and metals
	g["manga_linea"] = Color(0.02, 0.015, 0.03)
	g["manga_spessore"] = 0.0015           # B2 0.0013: outlines a touch stronger, not thick
	g["manga_tinta_foglie"] = p.foglie
	g["manga_tinta_terreno"] = p.terreno
	g["manga_verde"] = p.verde

## Sun, sky and final adjustments, after Luce / Meteo / Ora (main.gd).
static func ambiente(parent: Node, livello: String, notte := false) -> void:
	var p := palette(livello)
	# clear day: full palette. At night and in bad weather the sky, light and colours of the weather/time stay:
	# only saturation, contrast and shadows are raised (global shader values).
	var sereno_giorno := not notte and Meteo.tempo == Meteo.SERENO
	for c in parent.get_children():
		if c is WorldEnvironment and (c as WorldEnvironment).environment:
			var env := (c as WorldEnvironment).environment
			env.adjustment_enabled = true
			env.adjustment_saturation *= p.sat
			env.adjustment_contrast = maxf(env.adjustment_contrast, 1.0) * p.contrasto
			# diffuse light of a fixed palette colour, not taken from the sky: with the cobalt sky the grey
			# asphalt turned blue. A little less strong: more contrast between sun and shade.
			if sereno_giorno and (env.ambient_light_source == Environment.AMBIENT_SOURCE_SKY or env.ambient_light_source == Environment.AMBIENT_SOURCE_BG):
				env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
				env.ambient_light_color = p.ambiente
			if notte:
				continue
			env.ambient_light_energy *= 0.9
			if Meteo.tempo == Meteo.SERENO:
				env.fog_density *= 0.6           # less milky haze: clean colours even in the distance
			env.glow_enabled = true              # slight glow on the highlights (Compatibility: low cost)
			env.glow_intensity = maxf(env.glow_intensity, 0.35)
			env.glow_hdr_threshold = minf(env.glow_hdr_threshold, 1.1) if env.glow_hdr_threshold > 0.0 else 1.1
			if env.sky and env.sky.sky_material is ShaderMaterial:
				var m := env.sky.sky_material as ShaderMaterial
				if m.shader and m.shader.resource_path.ends_with("cielo_meteo.gdshader"):
					var z: Variant = m.get_shader_parameter("zenith")
					if z is Color and sereno_giorno and (Ora.scelta == "" or Ora.scelta == Ora.GIORNO):
						# clear day: the palette's cobalt blue
						m.set_shader_parameter("zenith", p.zenit)
						m.set_shader_parameter("horizon", p.orizzonte)
					elif z is Color and Meteo.tempo == Meteo.SERENO:
						# dawn/sunset/overcast: same colours, more saturated
						m.set_shader_parameter("zenith", _satura(z, 1.3))
						var h: Variant = m.get_shader_parameter("horizon")
						if h is Color: m.set_shader_parameter("horizon", _satura(h, 1.25))
		elif c is DirectionalLight3D and not notte:
			var s := c as DirectionalLight3D
			s.light_energy *= 1.12
			if sereno_giorno and (Ora.scelta == "" or Ora.scelta == Ora.GIORNO):
				s.light_color = p.sole   # full white light: the snow stays white, not peach-coloured
			s.shadow_opacity = maxf(s.shadow_opacity, 0.95)

static func _satura(c: Color, k: float) -> Color:
	var l := c.r * 0.299 + c.g * 0.587 + c.b * 0.114
	return Color(clampf(l + (c.r - l) * k, 0, 1), clampf(l + (c.g - l) * k, 0, 1), clampf(l + (c.b - l) * k, 0, 1))

## Full-screen ink pass (shaders/inchiostro.gdshader): dark lines where the depth jumps,
## so mountains, rocks and terrain too (which have no hull outline) get the comic stroke.
static func inchiostro(camera: Camera3D) -> void:
	if OS.get_cmdline_user_args().has("--senzainchiostro"):
		return
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	quad.flip_faces = true
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/inchiostro.gdshader")
	mat.render_priority = Material.RENDER_PRIORITY_MAX
	quad.material = mat
	var mi := MeshInstance3D.new()
	mi.name = "Inchiostro"
	mi.mesh = quad
	mi.extra_cull_margin = 16384.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(mi)
