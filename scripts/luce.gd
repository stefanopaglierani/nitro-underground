class_name Luce
## TARATURA DELLE LUCI (5/12/2026, Stefano: "bisogna verificare i lumen utilizzati per creare la luce in gioco, sembrano
## sempre molto alti, la luminosita' e' davvero troppa").
## Misura (foto in gara di tutti i circuiti, autotest --shots): i circuiti di giorno avevano il sole a 1,1-1,45 e la
## luce del cielo (ambiente) a 0,8-1,0, cioe' l'ombra riceveva il 65-75% della luce del sole. Nella realta' a mezzogiorno
## il sole da' circa 100.000 lux e il cielo 15-25.000: in ombra arriva un quinto-un quarto della luce. In piu' la luce
## "a fasce" dello stile B2 (arte/shader/toon_luce) illumina ogni faccia rivolta al sole come se lo guardasse di fronte,
## quindi muri e strade prendevano tutto il sole pieno + quasi altrettanto cielo: colori slavati e tanti bianchi bruciati.
## Qui, dopo setup_environment() del circuito, si riportano sole, cielo ed esposizione a valori realistici (prove con
## tools/foto_luce: luminosita' media della scena da 0,55-0,70 a 0,45-0,52, pixel bruciati da 5-20% a 2-6%), tenendo le
## differenze fra i circuiti (il deserto resta piu' forte della Finlandia). Un solo punto: per tornare indietro basta
## mettere ATTIVA = false.
## Prova di altri valori senza toccare il codice: -- --luce=sole,cielo,esposizione (fattori, es. --luce=0.8,0.4,1.0).
const ATTIVA := true
## Di giorno: il sole scende a questa frazione del valore del circuito, il cielo (ambiente) a quest'altra.
const SOLE := 0.75
const CIELO := 0.4
const ESPOSIZIONE := 0.85
## Di notte (Chicago): luna e cielo un po' meno, esposizione piu' bassa (lampioni e fari non bruciano piu' l'asfalto).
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
