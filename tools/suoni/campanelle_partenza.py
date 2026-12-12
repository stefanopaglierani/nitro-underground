# Start countdown, synthesised by us (no third-party sounds).
# 10/12/2026: A-C#-E bells going up. 11/12 (Stefano: "let's invert the notes... a darker sound and not so shrill,
# let's get closer to stadium horns"): stadium "air horn" type horns, low notes that GO DOWN and at the GO a full chord,
# longer (then raised by a tone, see at the bottom).
# Each horn: brass-like harmonics (amplitude ~1/k, brighter at the attack), two slightly detuned voices (chorus),
# slow vibrato, soft attack, a little saturation (the "grain" of the air horn).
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
                # brightness: more harmonics in the first tenth of a second, then the sound darkens a little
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

# 11/12 afternoon (Stefano: "raise the notes by a tone"): B3, G#3, E3 and at the GO E3 + B3 + E4
SI3, SOL3D, MI3, MI4 = 246.94, 207.65, 164.81, 329.63
salva("conto_3.wav", tromba([SI3], 0.6))
salva("conto_2.wav", tromba([SOL3D], 0.6))
salva("conto_1.wav", tromba([MI3], 0.6))
salva("conto_via.wav", tromba([MI3, SI3, MI4], 1.6, 0.7))
print("done")
