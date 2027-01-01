"""Limitador de ancho: contra la 1.1, contra la correlacion pedida y contra las reglas del mono. --senales crea las entradas."""
import numpy as np, soundfile as sf, pathlib, re, sys
from scipy import signal as sg
from limitador_modelo import *
D = pathlib.Path(__file__).parent / "out"; S = pathlib.Path(__file__).parent / "signals"; FC = (200, 1500, 6000); bad = 0
if "--senales" in sys.argv:
    r = np.random.default_rng(5); n = 14 * SR; t = np.arange(n) / SR; M = r.normal(0, .05, n); Z = r.normal(0, .05 * 3 ** -.5, n)      # s/m = 1/3: correlacion +0.5
    b3 = sg.sosfilt(sg.butter(6, (1500, 6000), "band", fs=SR, output="sos"), r.normal(0, .05 * (10 / 3) ** .5, n)) * ((t >= 4) & (t < 9))  # de 4 a 9 s, banda 3 a -0.57
    w = lambda k, m, s: sf.write(S / f"{k}.wav", np.stack([m + s, m - s], 1), SR, "FLOAT")
    w("lim_ruido", M, Z + b3); q = r.normal(0, .1, 5 * SR); w("lim_inv", 0 * q, q); w("lim_pan", q / 2, q / 2)
    x = sf.read(S / "inst.wav")[0][:, :2]; x = np.tile(x, (int(np.ceil(15 * SR / len(x))), 1))[:15 * SR]; sf.write(S / "lim_musica.wav", x * .4, SR, "FLOAT"); sys.exit()
T = (D / "limitador_log.txt").read_text(); db = lambda x: 20 * np.log10(np.abs(x).max() + 1e-20)
R = lambda n: sf.read(D / f"l_{n}.wav")[0]; I = lambda n: sf.read(S / f"{n}.wav")[0][:16 * SR, :2]; MM = lambda x: (x[:, 0] + x[:, 1]) / 2; SS = lambda x: (x[:, 0] - x[:, 1]) / 2
def ok(n, c, x=""):
    global bad
    print("OK " if c else "MAL", n, x); bad += not c
ok("sin errores de REAPER", "ERROR" not in T, "".join(re.findall("ERROR.*", T)))
e = max(db(R(f"v0_{k}") - R(f"v1_{k}")) for k in (1, 3, 17, 22, 24, "todo")); ok("apagado = 1.1", e < -300, f"{e:.0f} dB")
x = I("lim_ruido"); seg = lambda y, a, b: y[int(a * SR):int(b * SR)]
def co(y, a, b): return corr(*medir(seg(y, a, b), FC, 1e9 if 0 else 2)[-1].T)
def nivel(y, a, b, f0, f1): f, p = sg.welch(SS(seg(y, a, b)), SR, nperseg=8192); q = (f > f0) & (f < f1); return 10 * np.log10(p[q].sum())
Bm = ((40, 100), (400, 800), (2400, 3800), (9000, 16000))
for k, q in (("ruido", 0), ("ruido3", .3), ("ruidom", -.3)):
    y = R(k); c = co(y, 6, 9); g = [nivel(y, 6, 9, *b) - nivel(x, 6, 9, *b) for b in Bm]; v = [nivel(y, 13, 14, *b) - nivel(x, 13, 14, *b) for b in Bm]
    d = db(seg(y, .5, 3.9) - seg(x, .5, 3.9)) - db(seg(x, .5, 3.9)); ok(f"ruido, minimo {q:+.1f}: antes de abrirse " + ("pasa intacto" if q <= 0 else "casi no actua"), d < (-140 if q <= 0 else -30), f"{d:.0f} dB")   # +0.5 con ruido oscila: a +0.3 puede rozar
    ok(f"    banda 3 {co(x, 6, 9)[2]:+.2f} -> {c[2]:+.2f}", abs(c[2] - q) < .08, f"lados en el centro de cada banda: {np.round(g, 1)} dB"); ok("    las otras bandas no bajan", max(abs(g[0]), abs(g[1]), abs(g[3])) < .7); ok("    vuelve sola", abs(np.array(v)).max() < .3, f"{np.round(v, 2)} dB 4 s despues")
y = R("invertida"); g = 20 * np.log10(SS(seg(y, 2, 5)).std() / SS(seg(I("lim_inv"), 2, 5)).std()); ok("todo fuera de fase: baja el tope y no borra el sonido", abs(g + 18) < .3, f"{g:.1f} dB")
ok("sonido mono paneado a la izquierda: intacto", db(R("paneada") - I("lim_pan")) < -140)
mu = I("lim_musica"); ok("el mono no cambia (musica x2, limitando)", max(db(MM(R(k)) - MM(mu)) for k in ("x2", "x2_3", "x1")) < -130, f"{db(MM(R('x2_3')) - MM(mu)):.0f} dB")
for k, q in (("x2", 0), ("x2_3", .3)):
    a, b = medir(R("x2_sin"), FC), medir(R(k), FC); o = []
    for i in range(4):
        t = a[:, i, 0] + a[:, i, 1]; z = (t > t.max() * 1e-3) & (np.arange(len(t)) > 20); ca, cb = corr(*a[z, i].T), corr(*b[z, i].T); o.append((np.percentile(ca, 10), np.percentile(cb, 10), np.median(ca), np.median(cb)))
    o = np.array(o); ok(f"musica x2, minimo {q:+.1f}: percentil 10 de cada banda cerca del minimo", (o[:, 1] > q - .15).all(), " ".join(f"{p:+.2f}->{r:+.2f}" for p, r, _, _ in o))
a, b = medir(mu, FC), medir(R("x1"), FC); g = 10 * np.log10(b[20:, :, 1] / (a[20:, :, 1] + 1e-12) + 1e-12); print("    musica sin ensanchar, minimo 0: baja mas de 0.5 dB el", np.round(100 * np.mean(g < -.5, 0)), "% del tiempo por banda")
x2, y = SS(R("x2_sin")), SS(R("boton")); hp = sg.butter(6, 12000, "high", fs=SR, output="sos"); z = lambda t: np.abs(sg.sosfilt(hp, y - x2))[int(t * SR) - 200:int(t * SR) + 9600].max(); ok("encender y apagar sin clic", db(y[:5 * SR - 100] - x2[:5 * SR - 100]) < -140 and max(z(5), z(10)) < 1.2 * np.abs(sg.sosfilt(hp, x2)).max())
ok("preset 25: mono igual", db(MM(R("p25")) - MM(I("inst_voz4"))) < -130)
print(re.search("CPU.*", T)[0]); print("FALLAS:", bad); sys.exit(bad > 0)
