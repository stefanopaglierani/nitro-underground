extends SceneTree
## PROVA DELLA VELOCITA' MASSIMA (4/12/2026, Stefano: "qualsiasi auto scelga il giocatore riesca ad arrivare, senza
## modifiche, tra i 250 e i 270 km/h"). Su un rettilineo piatto lunghissimo ogni auto del garage parte da ferma col
## gas a fondo (niente nitro) per 55 s; stampa la velocita' massima raggiunta e quando passa 200 e 250 km/h.
## Senza pezzi comprati: lanciarla con override.cfg (cartella utente di prova), mai sul salvataggio di Stefano.
## Uso: Godot_console.exe --headless --path <progetto> --script res://tools/velocita_test.gd [-- --body=phoenix_455]
func _initialize() -> void:
	await process_frame
	for a in ["steer_left", "steer_right", "throttle", "brake", "handbrake", "nitro"]:
		if not InputMap.has_action(a): InputMap.add_action(a)
	var bodies: Array = []
	for c in CarCatalog.CARS:
		if not String(c["id"]).begins_with("t_"): bodies.append(c["id"])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--body="): bodies = a.substr(7).split(",")
	var floor := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(200, 1, 12000)
	cs.shape = box
	cs.position = Vector3(0, -0.5, -5900)
	floor.add_child(cs)
	root.add_child(floor)
	Input.action_press("throttle")
	for b in bodies:
		Car.player_body = b
		var car := Car.new()
		root.add_child(car)
		car.setup(Car.Driver.PLAYER, Color.RED, null)
		car.frozen = false
		car.global_position = Vector3(0, 0.6, 0)
		var best := 0.0
		var t200 := -1.0
		var t250 := -1.0
		for i in 55 * 60:
			car.in_throttle = 1.0
			car.in_brake = 0.0
			car.in_steer = 0.0
			await physics_frame
			var v := Vector2(car.linear_velocity.x, car.linear_velocity.z).length() * 3.6
			best = maxf(best, v)
			if t200 < 0.0 and v >= 200.0: t200 = i / 60.0
			if t250 < 0.0 and v >= 250.0: t250 = i / 60.0
		print("VEL %-16s catalogo %3d  massima %5.1f km/h  0-200 %5.1f s  0-250 %5.1f s" % [b, CarCatalog.top_speed(b), best, t200, t250])
		car.queue_free()
		await process_frame
	quit()
