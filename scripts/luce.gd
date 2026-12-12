class_name Luce
## LIGHT CALIBRATION (5/12/2026, Stefano: "we need to check the lumens used to create the light in the game, they always seem
## very high, the brightness is really too much").
## Measurement (in-race photos of all the circuits, autotest --shots): the daytime circuits had the sun at 1.1-1.45 and the
## sky light (ambient) at 0.8-1.0, i.e. the shade got 65-75% of the sunlight. In reality at noon
## the sun gives about 100,000 lux and the sky 15-25,000: in the shade a fifth to a quarter of the light arrives. Moreover the
## "banded" light of style B2 (arte/shader/toon_luce) lights every face turned to the sun as if it faced it head-on,
## so walls and roads got all the full sun + almost as much sky: washed-out colours and many blown-out whites.
## Here, after the circuit's setup_environment(), sun, sky and exposure are brought back to realistic values (tests with
## tools/foto_luce: average scene brightness from 0.55-0.70 to 0.45-0.52, blown-out pixels from 5-20% to 2-6%), keeping the
## differences between the circuits (the desert stays stronger than Finland). A single place: to go back it is enough
## setting ATTIVA = false.
## Trying other values without touching the code: -- --luce=sun,sky,exposure (factors, e.g. --luce=0.8,0.4,1.0).
const ATTIVA := true
## By day: the sun drops to this fraction of the circuit's value, the sky (ambient) to this other one.
const SOLE := 0.75
const CIELO := 0.4
const ESPOSIZIONE := 0.85
## At night (Chicago): moon and sky a little less, lower exposure (street lamps and headlights no longer blow out the asphalt).
const NOTTE_SOLE := 0.8
const NOTTE_CIELO := 0.7
const NOTTE_ESPOSIZIONE := 0.8


static func tara(parent: Node, notte := false) -> void:
	var sole := SOLE; var cielo := CIELO; var espo := ESPOSIZIONE
	if notte:
		sole = NOTTE_SOLE; cielo = NOTTE_CIELO; espo = NOTTE_ESPOSIZIONE
	var prova := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--luce="):
			var v := a.substr(7).split(",")
			if v.size() >= 3: sole = float(v[0]); cielo = float(v[1]); espo = float(v[2]); prova = true
	if not ATTIVA and not prova: return
	for c in parent.get_children():
		if c is WorldEnvironment and (c as WorldEnvironment).environment:
			var env := (c as WorldEnvironment).environment
			env.ambient_light_energy *= cielo
			env.tonemap_exposure *= espo
		elif c is DirectionalLight3D:
			(c as DirectionalLight3D).light_energy *= sole
