"""PIANTE NOSTRE (29/11/2026, Stefano: "piante, si sostituisci con modelli nostri") - texture disegnate da zero.
Niente foto ne' modelli scaricati: tutto disegnato qui con forme semplici nello stile manga tropicale (colori pieni,
2-3 toni, bordo scuro sottile). Uscite in arte/piante_nostre/texture/ (PNG con trasparenza dove serve):
 - fronda_palma.png   : fronda pinnata (rachide al centro, foglioline a V), per strisce di 1 x 4 (u = traverso, v = lungo)
 - chioma_albero.png  : grappolo di foglie larghe per le "carte" della chioma
 - cespuglio.png      : foglie piccole fitte
 - felce.png          : fronda di felce (foglioline seghettate)
 - corteccia_palma.png, corteccia_albero.png : tronchi (anelli / venature), ripetibili
 - roccia.png         : roccia a macchie, ripetibile"""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter
QUI = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(QUI, 'texture'); os.makedirs(OUT, exist_ok=True)
random.seed(2911)
SCURO = (28, 46, 22, 255)

def poly(d, pts, col, bordo=SCURO, w=2):
    d.polygon(pts, fill=col)
    d.line(pts + [pts[0]], fill=bordo, width=w)

def foglia(d, x, y, ang, L, W, col, bordo=SCURO, w=2):
    """foglia a goccia: base in (x, y), punta a distanza L lungo ang"""
    pts = []
    for k in range(13):
        t = k / 12; r = W * math.sin(math.pi * t) * (1 - 0.35 * t)
        pts.append((x + math.cos(ang) * L * t - math.sin(ang) * r, y + math.sin(ang) * L * t + math.cos(ang) * r))
    for k in range(12, -1, -1):
        t = k / 12; r = W * math.sin(math.pi * t) * (1 - 0.35 * t)
        pts.append((x + math.cos(ang) * L * t + math.sin(ang) * r, y + math.sin(ang) * L * t - math.cos(ang) * r))
    poly(d, pts, col, bordo, w)

VERDI = [(64, 122, 48, 255), (82, 140, 54, 255), (50, 104, 42, 255), (100, 152, 62, 255)]

def fronda_palma():
    W, H = 256, 1024; im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    for y in range(30, H - 20, 16):
        t = y / H; L = 122 * math.sin(math.pi * min(1, t * 1.15)) + 18
        for s in (-1, 1):
            a = math.radians(90 - s * 62 + random.uniform(-6, 6))
            ang = math.pi - a if s < 0 else a - math.radians(180) + math.pi
            dx = -1 if s < 0 else 1
            foglia(d, W / 2, y, math.atan2(-0.55, dx), L, 15, random.choice(VERDI[:3]), w=2)
    d.line([(W / 2, 0), (W / 2, H)], fill=(150, 130, 60, 255), width=7)
    d.line([(W / 2 - 3, 0), (W / 2 - 3, H)], fill=SCURO, width=2)
    im.save(os.path.join(OUT, 'fronda_palma.png'))

def chioma(nome, n, Lr, Wr, verdi, S=512):
    im = Image.new('RGBA', (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    c = S / 2
    for k in range(n):
        r = S * 0.40 * math.sqrt(random.random()); a = random.uniform(0, math.tau)
        x, y = c + r * math.cos(a), c + r * math.sin(a) * 0.85
        foglia(d, x, y, random.uniform(0, math.tau), random.uniform(*Lr), random.uniform(*Wr), random.choice(verdi))
    im.save(os.path.join(OUT, nome))

def felce():
    W, H = 256, 1024; im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    for y in range(30, H - 10, 16):
        t = y / H; L = 105 * (1 - t) ** 0.8 + 10
        for s in (-1, 1):
            # fogliolina seghettata = 3 piccole gocce in fila
            for j in range(3):
                foglia(d, W / 2 + s * j * L / 3.2, y + j * 3, math.atan2(0.35, s), L / 2.6, 6, VERDI[(j + 1) % 3], w=1)
    d.line([(W / 2, 0), (W / 2, H)], fill=(70, 110, 40, 255), width=5)
    im.save(os.path.join(OUT, 'felce.png'))

def corteccia(nome, base, scuro, anelli):
    S = 256; im = Image.new('RGBA', (S, S), base); d = ImageDraw.Draw(im)
    if anelli:
        for y in range(0, S, 32):
            d.line([(0, y + 4), (S, y + 4)], fill=scuro, width=4)
            for x in range(0, S, 16): d.line([(x, y + 8), (x + 8, y + 18)], fill=scuro, width=2)
    else:
        for x in range(0, S, 22):
            xx = x + random.randint(-4, 4)
            d.line([(xx, 0), (xx + random.randint(-6, 6), S)], fill=scuro, width=3)
    im = im.filter(ImageFilter.SMOOTH)
    im.save(os.path.join(OUT, nome))

def roccia():
    S = 256; im = Image.new('RGBA', (S, S), (128, 122, 112, 255)); d = ImageDraw.Draw(im)
    for _ in range(70):
        x, y, r = random.randint(0, S), random.randint(0, S), random.randint(6, 26)
        tono = random.choice([(110, 104, 96, 255), (146, 140, 128, 255), (98, 94, 90, 255)])
        for ox in (-S, 0, S):
            for oy in (-S, 0, S): d.ellipse([x - r + ox, y - r * 0.7 + oy, x + r + ox, y + r * 0.7 + oy], fill=tono)
    im.filter(ImageFilter.SMOOTH_MORE).save(os.path.join(OUT, 'roccia.png'))

fronda_palma()
chioma('chioma_albero.png', 90, (60, 110), (18, 30), VERDI)
chioma('cespuglio.png', 160, (34, 64), (10, 18), [(58, 118, 46, 255), (76, 134, 52, 255), (46, 100, 40, 255)])
felce()
corteccia('corteccia_palma.png', (150, 122, 86, 255), (104, 80, 56, 255), True)
corteccia('corteccia_albero.png', (112, 86, 62, 255), (78, 58, 42, 255), False)
roccia()
print("texture piante disegnate in", OUT)

# ---------------------------------------------------------------- kit Rally Finland (Nitro-Races, 4/12/2026)
NEVE = (236, 242, 250, 255); NEVE_OMBRA = (184, 200, 226, 255); INCH_NEVE = (92, 108, 140, 255)

def abete_neve():
    """palco di abete innevato, per i coni del modello (u = giro, v = 0 in punta, 1 al bordo):
    neve in alto (fino a v ~0,5, bordo a festoni), aghi verde scuro sotto, frangia di punte trasparenti in fondo"""
    W, H = 512, 256; im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    rnd = random.Random(52)
    d.rectangle([0, 0, W, int(H * 0.86)], fill=(34, 74, 50, 255))
    # aghi: trattini chiari e scuri inclinati verso il basso
    for _ in range(900):
        x, y = rnd.uniform(0, W), rnd.uniform(H * 0.3, H * 0.86)
        c = rnd.choice([(48, 96, 62, 255), (26, 58, 40, 255), (58, 108, 70, 255)])
        d.line([(x, y), (x + rnd.uniform(-5, 5), y + rnd.uniform(6, 12))], fill=c, width=2)
    # frangia: punte a dente di sega irregolari (fra una e l'altra trasparente)
    x = 0
    while x < W:
        w = rnd.uniform(10, 18); h = rnd.uniform(H * 0.07, H * 0.13)
        poly(d, [(x, H * 0.85), (x + w, H * 0.85), (x + w * 0.5, H * 0.85 + h)], (30, 66, 44, 255), SCURO, 1)
        x += w * 0.8
    # neve: festoni rotondi che scendono fino a meta', ombra azzurra sotto ogni festone, contorno d'inchiostro
    x = -10
    while x < W + 10:
        r = rnd.uniform(16, 30); fondo = H * rnd.uniform(0.42, 0.6)
        d.ellipse([x - r, fondo - r * 1.3, x + r, fondo], fill=NEVE_OMBRA, outline=INCH_NEVE, width=2)
        d.ellipse([x - r * 0.85, fondo - r * 1.45, x + r * 0.85, fondo - r * 0.25], fill=NEVE)
        x += r * 1.4
    d.rectangle([0, 0, W, H * 0.38], fill=NEVE)
    for _ in range(40):   # qualche segno di ombra sulla neve
        x, y = rnd.uniform(0, W), rnd.uniform(H * 0.05, H * 0.35)
        d.arc([x - 14, y - 6, x + 14, y + 6], 20, 160, fill=NEVE_OMBRA, width=2)
    im.save(os.path.join(OUT, 'abete_neve.png'))

def corteccia_betulla():
    """corteccia bianca con le strisce nere orizzontali della betulla, ripetibile"""
    S = 256; im = Image.new('RGBA', (S, S), (232, 230, 222, 255)); d = ImageDraw.Draw(im)
    rnd = random.Random(53)
    for _ in range(26):
        x, y = rnd.uniform(0, S), rnd.uniform(0, S); w = rnd.uniform(14, 50); h = rnd.uniform(3, 7)
        for ox in (-S, 0, S):
            for oy in (-S, 0, S):
                d.ellipse([x - w / 2 + ox, y - h / 2 + oy, x + w / 2 + ox, y + h / 2 + oy], fill=(40, 36, 36, 255))
    for _ in range(30):
        x, y = rnd.uniform(0, S), rnd.uniform(0, S)
        for ox in (-S, 0, S):
            d.line([(x + ox, y), (x + ox + rnd.uniform(6, 16), y)], fill=(196, 192, 184, 255), width=1)
    im.filter(ImageFilter.SMOOTH).save(os.path.join(OUT, 'corteccia_betulla.png'))

def rametti_betulla():
    """chioma d'inverno della betulla: rametti sottili viola-bruni che si diramano, con fiocchi di neve sopra"""
    S = 512; im = Image.new('RGBA', (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    rnd = random.Random(54)
    def ramo(x, y, ang, L, w, liv):
        if liv == 0 or L < 6: return
        x2, y2 = x + math.cos(ang) * L, y + math.sin(ang) * L
        d.line([(x, y), (x2, y2)], fill=(74, 52, 58, 255), width=max(1, int(w)))
        if liv <= 2 and rnd.random() < 0.5:
            d.ellipse([x2 - 3, y2 - 3, x2 + 3, y2 + 2], fill=NEVE)
        for _ in range(2 if liv > 1 else 3):
            ramo(x2, y2, ang + rnd.uniform(-0.6, 0.6), L * rnd.uniform(0.6, 0.78), w * 0.7, liv - 1)
    for _ in range(16):   # rami fitti e un po' spessi: da lontano la chioma resta una macchia leggibile
        a = -math.pi / 2 + rnd.uniform(-1.2, 1.2)
        ramo(S / 2 + rnd.uniform(-40, 40), S * 0.92, a, rnd.uniform(80, 120), 7, 7)
    im.save(os.path.join(OUT, 'rametti_betulla.png'))

def catasta():
    """catasta di legna: testate dei ciocchi (cerchi con gli anelli) e lato con la corteccia"""
    S = 256; im = Image.new('RGBA', (S, S), (86, 62, 44, 255)); d = ImageDraw.Draw(im)
    rnd = random.Random(55)
    r = 15
    for riga in range(9):
        for col in range(9):
            x = col * 2 * r + (r if riga % 2 else 0) + rnd.uniform(-2, 2); y = riga * 1.75 * r + r + rnd.uniform(-2, 2)
            rr = r * rnd.uniform(0.85, 1.0)
            d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=(214, 172, 116, 255), outline=(60, 40, 28, 255), width=3)
            d.ellipse([x - rr * 0.55, y - rr * 0.55, x + rr * 0.55, y + rr * 0.55], outline=(176, 132, 84, 255), width=1)
            d.line([(x, y), (x + rr * 0.6, y - rr * 0.3)], fill=(150, 110, 70, 255), width=1)
    im.save(os.path.join(OUT, 'catasta_testate.png'))
    im = Image.new('RGBA', (S, S), (104, 78, 56, 255)); d = ImageDraw.Draw(im)
    for y in range(0, S, 26):
        d.line([(0, y), (S, y)], fill=(54, 38, 28, 255), width=3)
        for x in range(0, S, 12): d.line([(x, y + 6), (x + 6, y + 6)], fill=(80, 58, 42, 255), width=2)
    im.save(os.path.join(OUT, 'catasta_lato.png'))

abete_neve()
corteccia_betulla()
rametti_betulla()
catasta()
print("texture kit Finlandia disegnate in", OUT)

# ---------------------------------------------------------------- kit New Delhi (Nitro-Races, 4/12/2026)
def chioma_neem():
    """neem: foglioline strette e appuntite, verde scuro brillante, fitte"""
    random.seed(56)
    chioma('chioma_neem.png', 260, (26, 46), (5, 9), [(46, 104, 40, 255), (62, 122, 46, 255), (36, 86, 34, 255), (78, 136, 52, 255)])

def chioma_banyan():
    """banyan: foglie larghe, ovali, verde cupo e lucido"""
    random.seed(57)
    chioma('chioma_banyan.png', 70, (70, 110), (26, 40), [(40, 86, 40, 255), (54, 104, 46, 255), (32, 72, 36, 255)])

chioma_neem()
chioma_banyan()
print("texture kit New Delhi disegnate in", OUT)

# ---------------------------------------------------------------- kit Alpine e Italian Lakes (Nitro-Races, 4/12/2026)
def palco(nome, fondo, aghi, punta, seme, rado=False):
    """palco di conifera senza neve (u = giro, v = 0 in punta, 1 al bordo): aghi a trattini, frangia di punte.
    rado = larice: ciuffi separati con trasparenza fra l'uno e l'altro (il larice e' leggero, si vede il cielo)."""
    W, H = 512, 256; im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    rnd = random.Random(seme)
    if not rado:
        d.rectangle([0, 0, W, int(H * 0.86)], fill=fondo)
        for _ in range(1100):
            x, y = rnd.uniform(0, W), rnd.uniform(0, H * 0.86)
            d.line([(x, y), (x + rnd.uniform(-5, 5), y + rnd.uniform(6, 12))], fill=rnd.choice(aghi), width=2)
        x = 0
        while x < W:
            w = rnd.uniform(10, 18); h = rnd.uniform(H * 0.07, H * 0.13)
            poly(d, [(x, H * 0.85), (x + w, H * 0.85), (x + w * 0.5, H * 0.85 + h)], punta, SCURO, 1)
            x += w * 0.8
    else:
        for _ in range(150):   # ciuffi di aghi morbidi, a ventaglio, sparsi
            x, y = rnd.uniform(0, W), rnd.uniform(H * 0.05, H * 0.92)
            r = rnd.uniform(14, 26) * (0.5 + y / H)
            d.ellipse([x - r, y - r * 0.6, x + r, y + r * 0.6], fill=fondo, outline=SCURO, width=1)
            for _k in range(10):
                a = rnd.uniform(0.3, math.pi - 0.3)
                d.line([(x, y - r * 0.2), (x + math.cos(a) * r, y + math.sin(a) * r * 0.6)], fill=rnd.choice(aghi), width=2)
        d.rectangle([0, 0, W, 6], fill=fondo)
    im.save(os.path.join(OUT, nome))

def fiori():
    """prato fiorito di montagna: ciuffi d'erba e fiori (bianchi, gialli, viola, rossi), sfondo trasparente.
    v = 1 a terra, 0 in cima"""
    W, H = 512, 256; im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    rnd = random.Random(77)
    for _ in range(260):
        x = rnd.uniform(4, W - 4); h = rnd.uniform(H * 0.3, H * 0.85)
        d.line([(x, H), (x + rnd.uniform(-10, 10), H - h)], fill=rnd.choice([(70, 128, 50, 255), (92, 146, 58, 255), (56, 108, 44, 255)]), width=3)
    for _ in range(70):
        x = rnd.uniform(8, W - 8); y = H - rnd.uniform(H * 0.45, H * 0.9)
        d.line([(x, H), (x, y)], fill=(70, 120, 50, 255), width=2)
        c = rnd.choice([(248, 248, 240, 255), (250, 214, 60, 255), (150, 110, 200, 255), (220, 70, 70, 255), (250, 250, 250, 255)])
        r = rnd.uniform(4, 8)
        for k in range(5):
            a = k * math.tau / 5
            d.ellipse([x + math.cos(a) * r * 0.8 - r * 0.6, y + math.sin(a) * r * 0.8 - r * 0.6, x + math.cos(a) * r * 0.8 + r * 0.6, y + math.sin(a) * r * 0.8 + r * 0.6], fill=c, outline=SCURO)
        d.ellipse([x - 2.5, y - 2.5, x + 2.5, y + 2.5], fill=(240, 190, 40, 255))
    im.save(os.path.join(OUT, 'fiori.png'))

def chioma_fiorita(nome, n, Lr, Wr, verdi, fiori_col, n_fiori, r_fiori, seme):
    """chioma di foglie con fiori o frutti tondi sopra (oleandro rosa, limone coi limoni)"""
    random.seed(seme)
    chioma(nome, n, Lr, Wr, verdi)
    im = Image.open(os.path.join(OUT, nome)); d = ImageDraw.Draw(im); c = 256
    for _ in range(n_fiori):
        r = 512 * 0.36 * math.sqrt(random.random()); a = random.uniform(0, math.tau)
        x, y = c + r * math.cos(a), c + r * math.sin(a) * 0.85; rr = random.uniform(*r_fiori)
        d.ellipse([x - rr, y - rr * 0.85, x + rr, y + rr * 0.85], fill=random.choice(fiori_col), outline=SCURO, width=2)
        d.ellipse([x - rr * 0.4, y - rr * 0.6, x, y - rr * 0.2], fill=(255, 255, 255, 140))
    im.save(os.path.join(OUT, nome))

palco('abete_alpino.png', (30, 70, 46, 255), [(44, 92, 58, 255), (22, 52, 36, 255), (54, 104, 66, 255)], (28, 62, 42, 255), 53)
palco('larice.png', (106, 150, 70, 255), [(132, 172, 84, 255), (90, 132, 60, 255), (150, 186, 96, 255)], (100, 140, 64, 255), 54, rado=True)
fiori()
random.seed(55); chioma('chioma_cipresso.png', 420, (16, 28), (4, 7), [(30, 66, 40, 255), (40, 80, 46, 255), (24, 56, 34, 255)])
random.seed(56); chioma('chioma_ulivo.png', 240, (30, 52), (4, 7), [(122, 140, 108, 255), (140, 158, 124, 255), (98, 118, 90, 255), (160, 170, 140, 255)])
chioma_fiorita('chioma_oleandro.png', 180, (34, 56), (5, 8), [(52, 104, 52, 255), (66, 118, 58, 255), (44, 90, 46, 255)],
               [(240, 120, 160, 255), (250, 160, 190, 255), (236, 236, 236, 255), (220, 70, 110, 255)], 70, (7, 12), 57)
chioma_fiorita('chioma_limone.png', 160, (28, 44), (8, 12), [(44, 104, 44, 255), (60, 122, 52, 255), (36, 88, 40, 255)],
               [(250, 216, 50, 255), (244, 200, 40, 255)], 30, (9, 13), 58)
print("texture kit Alpine e Italian Lakes disegnate in", OUT)

# ---------------------------------------------------------------- kit Foresta Nera / Autobahn (Nitro-Races, 6/12/2026)
from PIL import ImageFont
FONT = os.path.join(QUI, '..', '..', 'assets', 'fonts', 'ChakraPetch-Bold.ttf')   # OFL, gia' nel progetto

def chioma_faggio():
    """faggio: foglie ovali piccole verde fresco, chioma fitta e tonda"""
    random.seed(61); chioma('chioma_faggio.png', 380, (20, 32), (7, 11), [(78, 132, 48, 255), (96, 150, 58, 255), (64, 116, 42, 255), (118, 164, 70, 255)])

def cartello_autobahn():
    """cartello blu di direzione dell'autostrada (1024 x 576 = 4,5 x 2,5 m), bordo bianco, testo inglese/nomi di luogo"""
    W, H = 1024, 576; im = Image.new('RGBA', (W, H), (22, 72, 158, 255)); d = ImageDraw.Draw(im)
    d.rounded_rectangle([10, 10, W - 10, H - 10], 28, outline=(245, 245, 245, 255), width=12)
    f1 = ImageFont.truetype(FONT, 96); f2 = ImageFont.truetype(FONT, 64)
    # numero dell'autostrada in un riquadro bianco a sinistra
    d.rounded_rectangle([56, 60, 236, 190], 18, fill=(245, 245, 245, 255))
    d.text((146, 125), "A5", font=f1, fill=(22, 72, 158, 255), anchor="mm")
    righe = [("FREIBURG", "42 km"), ("BADEN-BADEN", "67 km"), ("BLACK FOREST", "EXIT 61")]
    for i, (a, b) in enumerate(righe):
        y = 290 + i * 100
        d.text((60, y), a, font=f2, fill=(245, 245, 245, 255), anchor="lm")
        d.text((W - 60, y), b, font=f2, fill=(245, 245, 245, 255), anchor="rm")
    d.line([(60, 230), (W - 60, 230)], fill=(245, 245, 245, 255), width=6)
    # freccia in alto a destra
    poly(d, [(W - 120, 70), (W - 70, 130), (W - 105, 130), (W - 105, 190), (W - 135, 190), (W - 135, 130), (W - 170, 130)], (245, 245, 245, 255), (245, 245, 245, 255), 1)
    im.save(os.path.join(OUT, 'cartello_autobahn.png'))

def barriera_antirumore():
    """pannelli fonoassorbenti di alluminio verde grigio con le nervature verticali (512 x 512 = 1 x 1 m: la barriera
    ha le UV in metri). Due pannelli alti 50 cm, una nervatura ogni 12,5 cm."""
    S = 512; im = Image.new('RGBA', (S, S), (92, 120, 104, 255)); d = ImageDraw.Draw(im)
    rnd = random.Random(62)
    for r in range(2):
        y0 = r * S / 2; c = rnd.uniform(0.95, 1.04)
        d.rectangle([0, y0, S, y0 + S / 2], fill=(int(92 * c), int(120 * c), int(104 * c), 255))
        for x in range(0, S, 64):
            d.rectangle([x + 4, y0 + 10, x + 14, y0 + S / 2 - 10], fill=(68, 92, 78, 255))
            d.rectangle([x + 16, y0 + 10, x + 22, y0 + S / 2 - 10], fill=(124, 150, 134, 255))
        d.rectangle([0, y0, S, y0 + 8], fill=(52, 68, 60, 255))
    im.save(os.path.join(OUT, 'barriera_antirumore.png'))

palco('abete_nero.png', (20, 50, 38, 255), [(30, 70, 50, 255), (14, 38, 30, 255), (38, 82, 58, 255)], (18, 46, 34, 255), 60)
chioma_faggio()
cartello_autobahn()
barriera_antirumore()
print("texture kit Foresta Nera disegnate in", OUT)

# ---------------------------------------------------------------- kit Costa Azzurra e Provenza (Nitro-Races, 6/12/2026)
def chioma_pino_domestico():
    """pino domestico (a ombrello): ciuffi di aghi verde scuro a raggiera, fitti, per le carte orizzontali della chioma piatta"""
    S = 512; im = Image.new('RGBA', (S, S), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    rnd = random.Random(70)
    for _ in range(140):
        r = S * 0.42 * math.sqrt(rnd.random()); a = rnd.uniform(0, math.tau)
        x, y = S / 2 + r * math.cos(a), S / 2 + r * math.sin(a)
        rr = rnd.uniform(18, 30)
        d.ellipse([x - rr, y - rr * 0.7, x + rr, y + rr * 0.7], fill=rnd.choice([(40, 82, 44, 255), (52, 96, 50, 255), (32, 70, 40, 255)]), outline=SCURO, width=1)
        for _k in range(9):
            b = rnd.uniform(0, math.tau)
            d.line([(x, y), (x + math.cos(b) * rr * 1.1, y + math.sin(b) * rr * 0.8)], fill=rnd.choice([(70, 120, 62, 255), (26, 58, 34, 255)]), width=2)
    im.save(os.path.join(OUT, 'chioma_pino_domestico.png'))

def lavanda():
    """filare di lavanda: cespugli tondi verde grigio con le spighe viola sopra (v = 1 a terra)"""
    W, H = 512, 256; im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    rnd = random.Random(71)
    for _ in range(90):
        x = rnd.uniform(10, W - 10); h = rnd.uniform(H * 0.35, H * 0.5)
        d.ellipse([x - 26, H - h, x + 26, H + 10], fill=rnd.choice([(108, 128, 100, 255), (92, 114, 88, 255)]), outline=SCURO, width=1)
    for _ in range(420):
        x = rnd.uniform(6, W - 6); y = H - rnd.uniform(H * 0.45, H * 0.92)
        d.line([(x, y + 22), (x + rnd.uniform(-3, 3), y)], fill=(96, 116, 86, 255), width=2)
        d.ellipse([x - 4, y - 9, x + 4, y + 6], fill=rnd.choice([(128, 98, 190, 255), (150, 116, 206, 255), (112, 82, 170, 255)]))
    im.save(os.path.join(OUT, 'lavanda.png'))

chioma_pino_domestico()
lavanda()
print("texture kit Costa Azzurra disegnate in", OUT)

# ---------------------------------------------------------------- kit Isle of Man / Irlanda (Nitro-Races, 6/12/2026)
chioma_fiorita('chioma_ginestrone.png', 260, (14, 22), (3, 5), [(52, 88, 40, 255), (64, 100, 46, 255), (42, 74, 36, 255)],
               [(250, 210, 40, 255), (244, 190, 30, 255), (252, 226, 80, 255)], 140, (5, 8), 72)
random.seed(73); chioma('chioma_frassino.png', 300, (22, 34), (5, 8), [(96, 146, 64, 255), (112, 160, 72, 255), (82, 130, 56, 255), (128, 170, 80, 255)])
random.seed(74); chioma('siepe.png', 520, (14, 24), (5, 8), [(50, 96, 42, 255), (62, 110, 48, 255), (40, 82, 36, 255)])
print("texture kit Isle of Man disegnate in", OUT)

# ---------------------------------------------------------------- kit Grecia (Nitro-Races, 6/12/2026)
def marmo():
    """marmo del Pentelico: bianco caldo con velature color miele e giunti fra i blocchi (512 px = 2 m, ripetibile)"""
    S = 512; rnd = random.Random(81)
    im = Image.new('RGB', (S, S), (226, 216, 192)); d = ImageDraw.Draw(im)
    for _ in range(260):   # velature: macchie morbide piu' chiare e piu' scure, ripetute ai bordi per non avere cuciture
        x = rnd.uniform(0, S); y = rnd.uniform(0, S); r = rnd.uniform(10, 46)
        c = rnd.choice([(234, 226, 204), (216, 202, 172), (230, 220, 196), (210, 196, 164)])
        for ox in (-S, 0, S):
            for oy in (-S, 0, S):
                d.ellipse([x + ox - r, y + oy - r * 0.6, x + ox + r, y + oy + r * 0.6], fill=c)
    im = im.filter(ImageFilter.GaussianBlur(9)); d = ImageDraw.Draw(im)
    for y in (0, S // 2):   # giunti orizzontali ogni metro (i rocchi delle colonne, i blocchi dei muri)
        d.line([(0, y + 1), (S, y + 1)], fill=(178, 164, 136), width=3)
    im.save(os.path.join(OUT, 'marmo.png'))

marmo()
print("texture kit Grecia disegnate in", OUT)

# ---------------------------------------------------------------- kit Tokyo / Giappone antico (Nitro-Races, 6/12/2026)
random.seed(91); chioma('chioma_ciliegio.png', 420, (12, 20), (6, 10), [(246, 190, 206, 255), (240, 170, 192, 255), (252, 214, 224, 255), (232, 156, 180, 255)])
print("texture kit Tokyo disegnate in", OUT)
