import sys
from PIL import Image
import numpy as np, scipy.ndimage as nd
# NR-TOD (11/12/2026): cuts the time-of-day buttons from Stefano's sheet. Use: python taglia_tod.py NR-TOD_Source.png assets/ui/time_of_day
SRC, DST = sys.argv[1], sys.argv[2]
src = Image.open(SRC).convert("RGBA"); A = np.array(src)
# final windows (x0,y0,x1,y1), right/bottom excluded: checked on the alpha (empty rows 176-202 and 513-530;
# row 1 frames touch only through a faint glow, alpha <= 10, split at the thinnest columns 599 and 1172)
FIN = {"NR-TOD-006_Header": (0, 0, 1774, 190), "NR-TOD-001_Day": (0, 190, 599, 522), "NR-TOD-002_Dawn": (599, 190, 1172, 522),
       "NR-TOD-003_Sunset": (1172, 190, 1774, 522), "NR-TOD-004_Night": (0, 522, 887, 887), "NR-TOD-005_Random": (887, 522, 1774, 887)}
out = {}
for name, (x0, y0, x1, y1) in FIN.items():
    w = A[y0:y1, x0:x1].copy()
    m = w[:, :, 3] > 8
    lab, n = nd.label(m)
    sizes = nd.sum(m, lab, range(1, n + 1))
    main = lab == (1 + int(np.argmax(sizes)))
    keep = nd.binary_dilation(main, iterations=6)      # the main frame plus its own soft glow
    dropped = int((m & ~keep).sum())
    w[:, :, 3] = np.where(keep, w[:, :, 3], 0)
    im = Image.fromarray(w)
    bb = Image.fromarray((w[:, :, 3] > 2).astype(np.uint8) * 255).getbbox()
    im = im.crop(bb)
    out[name] = (im, (x0 + bb[0], y0 + bb[1], x0 + bb[2], y0 + bb[3]), n, dropped)
M = 8
for name, (im, box, n, dropped) in out.items():
    if name.endswith("Header"):
        c = Image.new("RGBA", (im.width + 2 * M, im.height + 2 * M), (0, 0, 0, 0)); c.alpha_composite(im, (M, M))
    else:
        W, H = 640, 360; k = min((W - 2 * M) / im.width, (H - 2 * M) / im.height)
        r = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
        c = Image.new("RGBA", (W, H), (0, 0, 0, 0)); c.alpha_composite(r, ((W - r.width) // 2, (H - r.height) // 2))
        print(name, "visibile %dx%d" % r.size, end=" ")
    c.save("%s/%s.png" % (DST, name), optimize=True)
    print(name, "ritaglio", box, "pezzi", n, "pixel estranei tolti", dropped, "tela", c.size)
