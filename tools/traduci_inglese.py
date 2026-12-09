"""TROPICAL RACE - testi del gioco in INGLESE (regola di Stefano 24/11/2026: tutto il testo dentro il gioco in inglese).
Sostituisce le scritte italiane visibili a schermo negli script del gioco. Si puo' rilanciare: le scritte gia' tradotte
non cambiano. Uso: python tools/traduci_inglese.py"""
import os
QUI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = {
 "scripts/hud.gd": [('"SENSO DI MARCIA SBAGLIATO"', '"WRONG WAY"'), ('"POLIZIA"', '"POLICE"'), ('"GARA IN PAUSA"', '"PAUSED"'),
                    ('"RIPRENDI GARA"', '"RESUME"'), ('"RIPROVA"', '"RESET CAR"'), ('"NITRO UNDERGROUND"', '"TROPICAL RACE"')],
 "scripts/aid_panel.gd": [('"interventi %d"', '"interventions %d"')],
 "scripts/menu.gd": [('"Carico l\'auto..."', '"Loading the car..."'), ('"MAPPA"', '"MAP"'), ('"SELEZIONA"', '"SELECT"'),
                     ('"LA TUA AUTO"', '"YOUR CAR"'), ('"CONFERMI?"', '"CONFIRM?"'), ('"Tocca ancora: poi non potrai più cambiarla"', '"Tap again: you will not be able to change it"'),
                     ('"%s è tua!"', '"%s is yours!"'), ('"Trazione posteriore"', '"Rear-wheel drive"'), ('"Trazione anteriore"', '"Front-wheel drive"'),
                     ('"4 ruote motrici"', '"All-wheel drive"'), ('"Velocità max %d km/h   ·   %s"', '"Top speed %d km/h   ·   %s"'),
                     ('"Prima scegli la tua auto"', '"Choose your car first"'), ('"La mappa arriverà presto"', '"The map is coming soon"')],
 "scripts/dealer.gd": [('"Carico l\'auto..."', '"Loading the car..."'), ('"LE MIE AUTO"', '"MY CARS"'), ('"IN VENDITA"', '"FOR SALE"'),
                       ('"VERNICIATURA"', '"PAINT"'), ('"VENDI"', '"SELL"'), ('"Hai già tutte le auto!"', '"You already own every car!"'),
                       ('"Trazione posteriore"', '"Rear-wheel drive"'), ('"Trazione anteriore"', '"Front-wheel drive"'), ('"4 ruote motrici"', '"All-wheel drive"'),
                       ('"Stage montati: %d / %d"', '"Stages fitted: %d / %d"'), ('"VENDI  %s $"', '"SELL  %s $"'), ('"COMPRA  %s $"', '"BUY  %s $"'),
                       ('"ACQUISTA NUOVA"', '"BUY A NEW ONE"'), ('"GUIDA QUESTA"', '"DRIVE THIS ONE"'), ('"%s è tua!"', '"%s is yours!"'),
                       ('"Guiderai la %s"', '"Now driving the %s"'), ('"SICURO? +%s $"', '"SURE? +%s $"'), ('"%s venduta: +%s $"', '"%s sold: +%s $"')],
 "scripts/main.gd": [('"Riavvio"', '"Restarting"'), ('"VIA!"', '"GO!"'),
                     ('_end(false, "TEMPO SCADUTO", "Non sei arrivato in tempo %s.\\nNiente vincita stavolta." % ("al traguardo" if player_cp == checkpoints.size() - 1 else "al checkpoint %d" % player_cp))',
                      '_end(false, "TIME UP", "You did not reach %s in time.\\nNo prize this time." % ("the finish" if player_cp == checkpoints.size() - 1 else "checkpoint %d" % player_cp))'),
                     ('"Qualcuno ha chiamato la polizia!"', '"Someone called the police!"'), ('"Torna in pista!"', '"Back on track!"'), ('"Rientro in pista"', '"Back on track"'),
                     ('"%d° POSTO" % pos, "Tempo %s\\nVincita: %d $   Reputazione: +%d"', '"%d%s PLACE" % [pos, ["ST", "ND", "RD"][pos - 1] if pos <= 3 else "TH"], "Time %s\\nPrize: %d $   Reputation: +%d"'),
                     ('"ARRESTATO", "La polizia ti ha preso.\\nNiente vincita stavolta."', '"BUSTED", "The police caught you.\\nNo prize this time."'), ('"Polizia seminata!"', '"Police lost!"')],
 "scripts/menu.gd#2": [('"INIZIO GARA"', '"START RACE"')],
 "scripts/tuning.gd": [('["Motore", "Centralina", "Scarico", "Nitro", "Freni", "Sospensioni"]', '["Engine", "ECU", "Exhaust", "Nitro", "Brakes", "Suspension"]'),
                       ('"+12% spinta per stage"', '"+12% thrust per stage"'), ('"+6% spinta e +4,5% velocità max per stage"', '"+6% thrust and +4.5% top speed per stage"'),
                       ('"+6% spinta e +3% velocità max per stage"', '"+6% thrust and +3% top speed per stage"'),
                       ('"nitro +18% più forte e +24% più lunga per stage"', '"nitro +18% stronger and +24% longer per stage"'),
                       ('"+18% frenata per stage"', '"+18% braking per stage"'), ('"+7,5% aderenza per stage"', '"+7.5% grip per stage"')],
}
for f, coppie in T.items():
    p = os.path.join(QUI, f.split('#')[0]); s = open(p, encoding='utf-8').read(); n = 0
    for a, b in coppie:
        if a in s: s = s.replace(a, b); n += 1
    open(p, 'w', encoding='utf-8').write(s)
    print(f, "tradotte", n, "di", len(coppie))
