extends SceneTree
## PROVA DEL DADO DEL METEO (5/12/2026): 10.000 gare per circuito, stampa quante volte piove o nevica.
## Uso: Godot_console.exe --headless --path <progetto> --script res://tools/meteo_test.gd
func _initialize() -> void:
	for l in Meteo.BASE:
		var n := 0; var smin := 100; var smax := 0
		for i in 10000:
			if Meteo.decidi(l) != Meteo.SERENO: n += 1
			smin = mini(smin, Meteo.tiro[2]); smax = maxi(smax, Meteo.tiro[2])
		print("[DADO] %-9s base %2d%% -> brutto tempo %5.1f%% delle gare, soglia fra %d e %d" % [l, Meteo.BASE[l][0], n / 100.0, smin, smax])
	quit()
