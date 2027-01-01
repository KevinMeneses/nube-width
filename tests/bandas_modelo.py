"""Modelo de las bandas de Nube Width 1.1: 3 escalones Butterworth de 4o orden en serie (fase minima) sobre los lados."""
import numpy as np
SR = 48000; K = (2 * np.cos(np.pi / 8), 2 * np.cos(3 * np.pi / 8)); PISO = 0.01
def efectivos(g, kw=1.0):
    """tope: ancho global x banda no pasa de 300 %. Devuelve (ganancias con piso, escala)"""
    g = np.array([min(x * kw, 3) / kw if kw > 0 else x for x in g], float); p = np.maximum(g, PISO); return p, min(1, g.max() / PISO)
def H(f, g, fc, kw=1.0, sr=SR):
    """respuesta compleja de las bandas (sin el ancho global)"""
    p, esc = efectivos(g, kw); w = np.tan(np.pi * np.asarray(f) / sr); h = np.full(len(w), p[3] * esc, complex)
    for i in range(3):
        y = (p[i] / p[i + 1]) ** 0.25; s = 1j * w / (np.tan(np.pi * fc[i] / sr) / np.sqrt(y))
        for k in K: h *= (s * s + k * y * s + y * y) / (s * s + k * s + 1)
    return h
