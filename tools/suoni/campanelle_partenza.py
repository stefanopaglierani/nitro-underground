# Conto alla rovescia di partenza, sintetizzato da noi (nessun suono di terzi).
# 10/12/2026: campanelle La-Do#-Mi salendo. 11/12 (Stefano: "invertiamo le note... suono piu' cupo e non cosi' squillante,
# avviciniamoci alle trombe da stadio"): trombe tipo "air horn" da stadio, note basse che SCENDONO e al VIA un accordo pieno,
# piu' lungo (poi alzate di un tono, vedi in fondo).
# Ogni tromba: armoniche da ottone (ampiezza ~1/k, piu' brillanti all'attacco), due voci appena stonate (coro),
# vibrato lento, attacco morbido, un po' di saturazione (la "grana" della tromba ad aria).
# Uso: python tools/suoni/campanelle_partenza.py  ->  assets/audio/conto_3.wav, conto_2.wav, conto_1.wav, conto_via.wav
import math, os, struct, wave

SR = 44100
DEST = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio")

def tromba(note, durata, volume=0.6):
    n = int(SR * durata)
    out = [0.0] * n
    attacco, rilascio = 0.06, 0.18
    for f0 in note:
        for stona in (0.996, 1.004):
            fase = [0.0] * 13
            for i in range(n):
                t = i / SR
                vib = 1.0 + 0.003 * math.sin(2 * math.pi * 5.2 * t)
                # brillantezza: piu' armoniche nel primo decimo di secondo, poi il suono si scurisce un po'
                chiaro = 0.55 + 0.45 * math.exp(-t * 6.0)
                v = 0.0
                for k in range(1, 13):
                    fase[k] += 2 * math.pi * f0 * stona * k * vib / SR
                    v += math.sin(fase[k]) / (k ** 0.9) * (chiaro ** (k * 0.35))
                out[i] += v
    for i in range(n):
        t = i / SR
        inv = min(1.0, t / attacco) * min(1.0, (durata - t) / rilascio)
        out[i] = math.tanh(out[i] * 0.35) * inv
    picco = max(abs(x) for x in out)
    return [x / picco * volume for x in out]

def salva(nome, campioni):
    with wave.open(os.path.join(DEST, nome), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, x)) * 32767)) for x in campioni))

# 11/12 pomeriggio (Stefano: "alzare di un tono le note"): Si3, Sol#3, Mi3 e al VIA Mi3 + Si3 + Mi4
SI3, SOL3D, MI3, MI4 = 246.94, 207.65, 164.81, 329.63
salva("conto_3.wav", tromba([SI3], 0.6))
salva("conto_2.wav", tromba([SOL3D], 0.6))
salva("conto_1.wav", tromba([MI3], 0.6))
salva("conto_via.wav", tromba([MI3, SI3, MI4], 1.6, 0.7))
print("fatto")
