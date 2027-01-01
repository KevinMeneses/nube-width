"""Modelo del limitador de ancho: por banda, cuanto bajar los lados para no pasar de una correlacion minima.
En L = M + S, R = M - S: corr = (m - x s) / sqrt((m + x s)^2 - 4 x c^2), con m, s = energia de M y S, c = <M S>, x = ganancia de los lados al cuadrado."""
import numpy as np
SR = 48000; NF = 4096; HOP = 1024; TAU = 0.3; TOPE = 18.0
def corr(m, s, c, x=1.0): return (m - x * s) / np.sqrt(np.maximum((m + x * s) ** 2 - 4 * x * c * c, 1e-30))
def limite(m, s, c, r):
    """x (<= 1) con el que la correlacion queda en r"""
    a = s * s * (1 - r * r); b = m * s * (1 + r * r) - 2 * r * r * c * c; q = m * m * (1 - r * r); d = np.sqrt(np.maximum(b * b - a * q, 0))
    with np.errstate(all="ignore"): x = np.where(a > 0, (b + d) / a if r < 0 else q / (b + d), 1)
    return np.clip(np.nan_to_num(x, nan=1), 10 ** (-TOPE / 10), 1)
def medir(x, fc, tau=TAU):
    """energias por banda suavizadas: arreglo [cuadro, banda, (m, s, c)]"""
    M = (x[:, 0] + x[:, 1]) / 2; S = (x[:, 0] - x[:, 1]) / 2; w = np.hanning(NF + 1)[:NF]; f = np.fft.rfftfreq(NF, 1 / SR); e = [0, *fc, SR]
    B = [(f >= e[i]) & (f < e[i + 1]) & (f > 20) for i in range(4)]; k = np.exp(-HOP / SR / tau); y = np.zeros((4, 3)); out = []
    for i in range(0, len(M) - NF + 1, HOP):
        a = np.fft.rfft(M[i:i + NF] * w); b = np.fft.rfft(S[i:i + NF] * w); z = np.stack([abs(a) ** 2, abs(b) ** 2, (a * b.conj()).real], 1)
        y = k * y + (1 - k) * np.array([z[q].sum(0) for q in B]); out.append(y)
    return np.array(out)
