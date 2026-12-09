class_name Perf
## Light profile (born in v0.22 for the phone, Stefano: "alleggerire veramente tanto").
## The game is PC-only since 2026-11-22: the normal PC settings stay as they are, and this profile
## is only an option for weak PCs, started with "-- --mobile" (used by the measurements in docs/TECNICO.md).

## True only when the game is started with --mobile.
static var mobile: bool = OS.get_cmdline_user_args().has("--mobile")
## Prove sugli FPS (4/12/2026): "-- --prova=nocontorno,noombre,nomsaa,scala75,noglow,nospecchio,vista50" spegne una cosa
## alla volta per misurare quanto costa.
static var prove: PackedStringArray = _leggi_prove()

static func _leggi_prove() -> PackedStringArray:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--prova="): return a.substr(8).split(",")
	return PackedStringArray()

static func prova(nome: String) -> bool:
	return prove.has(nome)

## 3D picture drawn at this fraction of the screen resolution, then stretched (HUD stays sharp).
const RENDER_SCALE := 0.62
## Share of the camera's view distance kept on the phone; depth fog hides the cut.
const VIEW_SHARE := 0.5
## Shadows only this far from the camera (metres): enough for the cars and the nearby road side.
const SHADOW_DISTANCE := 45.0
## Share of the roadside models, trees and grass kept on the phone, and of their visibility range.
const DENSITY := 0.5
const VISIBILITY := 0.6
## Traffic cars in the --mobile mode (18 on PC, v0.29: both 25% fewer).
const TRAFFIC := 9
## Set by apply(): the race is at night (the player's headlight is only lit then on the phone).
static var night_level := false


## Multiplier for "how many copies" of decoration: 1 on PC.
static func density() -> float:
	return DENSITY if mobile else 1.0


## Multiplier for visibility ranges of decoration: 1 on PC.
static func visibility() -> float:
	return VISIBILITY if mobile else 1.0


## Called once the level, its sky and its sun exist. Does nothing on PC.
static func apply(parent: Node, camera: Camera3D, level: Node = null) -> void:
	night_level = level != null and level.get("night") == true
	if not mobile:
		_pc(parent)
		_applica_prove(parent, camera)
		return
	var vp := parent.get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = RENDER_SCALE
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	camera.far = maxf(camera.far * VIEW_SHARE, 300.0)
	if level:
		_shorten(level)
	for c in parent.get_children():
		if c is WorldEnvironment and c.environment:
			var env: Environment = c.environment
			# Glow is a blur of the whole screen in several passes: the costliest effect on the phone.
			env.glow_enabled = false
			env.ssao_enabled = false
			env.ssr_enabled = false
			env.sdfgi_enabled = false
			env.volumetric_fog_enabled = false
			# Fog by distance: clear up close, full at the end of the (shorter) view.
			if env.fog_enabled:
				env.fog_mode = Environment.FOG_MODE_DEPTH
				env.fog_depth_begin = camera.far * 0.35
				env.fog_depth_end = camera.far * 0.95
				env.fog_depth_curve = 1.0
				env.fog_density = 1.0
		elif c is DirectionalLight3D and c.shadow_enabled:
			var sun: DirectionalLight3D = c
			# One shadow map instead of two or four: the scene is drawn once less per frame.
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
			sun.directional_shadow_max_distance = minf(sun.directional_shadow_max_distance, SHADOW_DISTANCE)


## Impostazioni PC (4/12/2026 sera, Stefano: "mai sotto i 35 fps"), scelte misurando una cosa alla volta con
## --prova (risultati in docs/TECNICO.md): immagine 3D all'85% della risoluzione dello schermo (FXAA ammorbidisce),
## ombre del sole con una sola mappa fino a 60 m (prima due fino a 140) e mappa delle ombre da 2048 px.
const PC_SCALA_3D := 0.85
const PC_OMBRE_DISTANZA := 60.0
const PC_OMBRE_PX := 2048

static func _pc(parent: Node) -> void:
	if prova("pieno"): return   # --prova=pieno: come prima, per confronto
	var vp := parent.get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = PC_SCALA_3D
	RenderingServer.directional_shadow_atlas_set_size(PC_OMBRE_PX, true)
	for c in parent.get_children():
		if c is DirectionalLight3D and c.shadow_enabled:
			c.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
			c.directional_shadow_max_distance = PC_OMBRE_DISTANZA


static func _applica_prove(parent: Node, camera: Camera3D) -> void:
	if prove.is_empty(): return
	var vp := parent.get_viewport()
	if prova("nomsaa"): vp.msaa_3d = Viewport.MSAA_DISABLED
	if prova("scala75") or prova("scala85"):
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR; vp.scaling_3d_scale = 0.75 if prova("scala75") else 0.85
	if prova("vista50"): camera.far *= 0.5
	for c in parent.get_children():
		if c is WorldEnvironment and c.environment and prova("noglow"): c.environment.glow_enabled = false
		if c is DirectionalLight3D and prova("noombre"): c.shadow_enabled = false
		if c is DirectionalLight3D and prova("ombra1"):
			c.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; c.directional_shadow_max_distance = 60.0
	if prova("ombra2k"): RenderingServer.directional_shadow_atlas_set_size(2048, true)
	print("[prova] ", prove)


## Decoration that fades out at a set distance (trees, rocks, houses, poles) fades out sooner.
static func _shorten(n: Node) -> void:
	for c in n.get_children():
		if c is GeometryInstance3D and c.visibility_range_end > 0.0 and c.visibility_range_begin == 0.0:
			c.visibility_range_end *= VISIBILITY
		_shorten(c)
