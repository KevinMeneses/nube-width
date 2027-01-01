"""Ancho por bandas contra la version 1.0, contra el modelo (bandas_modelo.py) y contra las reglas del mono."""
import numpy as np, soundfile as sf, pathlib, re, sys
from bandas_modelo import H, SR
D = pathlib.Path(__file__).parent / "out"; S = pathlib.Path(__file__).parent / "signals"; T = (D / "bandas_log.txt").read_text(); bad = 0
db = lambda x: 20 * np.log10(np.abs(x).max() + 1e-20)
R = lambda n: sf.read(D / f"b_{n}.wav")[0]; I = lambda n: sf.read(S / f"{n}.wav")[0][:16 * SR, :2]
M = lambda x: (x[:, 0] + x[:, 1]) / 2; L = lambda x: (x[:, 0] - x[:, 1]) / 2
def ok(n, c, x=""):
    global bad
    print("OK " if c else "MAL", n, x); bad += not c
ok("sin errores de REAPER", "ERROR" not in T, "".join(re.findall("ERROR.*", T)))
d = {k: db(R(f"v0_{k}") - R(f"v1_{k}")) for k in [*range(1, 22), "todo"]}; ok("proyectos de la 1.0: 21 presets y todo al maximo, diferencia maxima", max(d.values()) < -300, f"{max(d.values()):.0f} dB")
mix = I("mix"); ok("bandas al 100 % = entrada", db(R("cien") - mix) < -140, f"{db(R('cien') - mix):.0f} dB"); ok("apagado con valores guardados = entrada", db(R("apagado") - mix) < -140)
ok("las cuatro en 0 % = mono exacto", db(L(R("cero"))) < -300, f"{db(L(R('cero'))):.0f} dB"); e = db(L(R("todas150")) - 1.5 * L(mix)); ok("las cuatro en 150 % = lados x 1.5", e < -130, f"{e:.0f} dB")
n = 48000; imp = I("impulse_L")[:n]; f = np.fft.rfftfreq(n, 1 / SR)[20:20001]; fi = lambda x: np.fft.rfft(x[:n])[20:20001]
C = {"h_b1": ((0, 1, 1, 1), (200, 1500, 6000)), "h_b2": ((1, 0, 1, 1), (200, 1500, 6000)), "h_b3": ((1, 1, 0, 1), (200, 1500, 6000)), "h_b4": ((1, 1, 1, 0), (200, 1500, 6000)),
     "h_mezcla": ((.3, 1, 1.3, 2), (200, 1500, 6000)), "h_extremo": ((3, 0, 3, 0), (80, 300, 9000)), "h_juntos": ((.5, 2, .2, 1.5), (1000, 1500, 2250)),
     "h_orden": ((.5, 2, .2, 1.5), (1000, 1500, 2250)), "h_tope": ((1, 3, .5, 1.2), (200, 1500, 6000))}
for k, (g, fc) in C.items():
    x = R(k); kw = 2 if k == "h_tope" else 1; h = fi(L(x)) / fi(L(imp)) / kw; m = H(f, g, fc, kw); e = np.abs(h - m).max() / np.abs(m).max()
    ok(f"{k[2:]:8s} lados = modelo (modulo y fase); centro intacto", e < 1e-3 and db(M(x)[:n] - M(imp)) < -140, f"error {20 * np.log10(e):.0f} dB")
b = 20 * np.log10(np.abs(H(np.array([63, 548, 3000, 10950.]), (1, 0, 1, 1), (200, 1500, 6000)))); print("    banda 2 en 0 %, en el centro de cada banda:", b.round(1))
x = R("m_bandas"); e = db(M(x) - M(mix) * 10 ** (-12 / 20)); ok("con todo encendido el mono no cambia", e < -130, f"{e:.0f} dB")
y = I("inst_voz4"); co = lambda x: np.sum(x[:, 0] * x[:, 1]) / np.sqrt(np.sum(x[:, 0] ** 2) * np.sum(x[:, 1] ** 2))
for p in (22, 23, 24):
    x = R(f"p{p}"); e = db(M(x) - M(y)); ok(f"preset {p}: mono igual", e < -130, f"{e:.0f} dB, correlacion {co(y):.2f} -> {co(x):.2f}, pico {db(x):.1f} dBFS (entrada {db(y):.1f})")
# clics: fuera del tono de 1.2 kHz no debe saltar nada brusco (energia sobre 6 kHz en cada tramo de 2 ms contra el tono)
from scipy import signal as sg
hp = sg.butter(6, 6000, "high", fs=SR, output="sos")
for k in ("clic_ancho", "clic_boton", "clic_corte"):
    x = L(R(k)); z = np.abs(sg.sosfilt(hp, x))[4800:-4800]; e = db(z) - db(x); cambia = np.ptp([np.abs(x[i:i + 4800]).max() for i in range(4800, len(x) - 9600, 4800)]); ok(f"{k}: sin clic al mover", e < -50 and cambia > .05, f"{e:.0f} dB bajo el tono, el nivel cambia {cambia:.2f}")
print(re.search("CPU.*", T)[0]); print("FALLAS:", bad); sys.exit(bad > 0)
