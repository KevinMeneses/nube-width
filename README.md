<!-- en -->
# Nube Width

A free, mono-safe stereo width tool for [REAPER](https://www.reaper.fm), written as a JSFX (macOS / Windows / Linux), part of the
[Nube plugins](https://github.com/KevinMeneses/nube-plugins).

![Nube Width](docs/captura.png)

Mid/Side width, **width per band** (four draggable points, 0–300 % each), a **width limiter** (new in 1.2, what others call a phase limiter: when a band gets too wide, it turns down the sides only there), a synthetic side that cancels in mono (Haas-style widener), mono bass below a frequency, a "vocal pocket" that
dips only the center in the vocal range (always or keyed by the vocal on channels 3/4), goniometer, live mid/side spectrum,
correlation and side/mid meters, mono / side-only listening and 25 presets. Every control only touches the side signal except
the vocal pocket, so **the mono fold-down never changes** (verified sample by sample). ~0.5 % CPU, ~1.2 % with the bands on, ~1.5 % with the limiter working.

**Install** — with [ReaPack](https://reapack.com): *Extensions → ReaPack → Import repositories*, paste
`https://github.com/KevinMeneses/nube-plugins/raw/main/index.xml`, then install **Nube Width**. Or copy `nube_width.jsfx`
into `REAPER/Effects/Nube Width/` (on macOS `./install.sh` links it). It shows up as **JS: Nube Width**. The interface is in Spanish.

**How it was made** — designed and built with [Claude Code](https://claude.com/claude-code). Since an AI can't
listen, every feature is verified by rendering test cases inside REAPER and comparing them with the theory and with the
original JSFX it replaces (`tests/run.sh`), plus mouse-driven UI tests (`tests/ui_test.py`).

**License** — GPL-3.0-or-later (see `LICENSE`).

---

## Español
Ancho estéreo para REAPER (JSFX, macOS/Windows/Linux), hermano de [Nube EQ](https://github.com/KevinMeneses/nube-eq), [Nube Comp](https://github.com/KevinMeneses/nube-comp),
[Nube De-Ess](https://github.com/KevinMeneses/nube-deess) y los demás. Une en uno solo los tres JSFX que usé en "Nube baja"
(`claude_widener`, `claude_width` y `claude_center_carve`) y suena **idéntico** a esa cadena con los mismos ajustes.

![Nube Width](docs/captura.png)

Procesa en Mid/Side, en este orden (el mismo de la cadena del Rhodes):

1. **Side sintético** (el widener): una copia del centro, retrasada (2–30 ms) y con pasa-altos, se suma a L y se resta en R.
   Abre sonidos mono. En mono (L+R) se cancela exacto.
2. **Ancho**: sube o baja los lados reales (0 % = mono, 100 % = igual, hasta 300 %).
3. **Ancho por bandas** (1.1, apagado por defecto): cuatro puntos sobre el espectro, cada uno de 0 % (esa banda en mono) a 300 %.
4. **Graves en mono**: debajo de la frecuencia elegida los lados se van (Linkwitz-Riley de 24 dB/oct, −6 dB en la
   frecuencia). Solo se filtran los lados: el centro y el mono no se tocan.
5. **Hueco en el centro**: una campana que baja solo el centro en la zona de la voz (frecuencia, cantidad y ancho Q).
   Los lados quedan igual o se suben con **Lados**. Puede actuar **siempre** o **solo cuando hay voz** (la voz entra por
   los canales 3/4 de la pista, con umbral). Es lo único que cambia el mono, y lo cambia exactamente con esa campana.

6. **Limitador de ancho** (1.2, apagado por defecto): al final de los lados; si una banda se abre de más, los baja solo ahí.

Además: **goniómetro**, **espectro en vivo** del centro (turquesa) y de los lados (naranjo) con las curvas encima,
**correlación** de entrada y salida (con la mínima reciente), **lados/centro** en dB, cuánto baja el volumen **en mono**,
y botones para **escuchar en mono** o **solo los lados**. Ayuda en el pie de la ventana para todo lo que tienes bajo el mouse.

### Ancho por bandas

Arrastra un punto hacia arriba para ensanchar esa zona y hacia abajo para cerrarla; las manijas naranjas de abajo mueven los cortes
(200 Hz, 1.5 kHz y 6 kHz al empezar). Solo toca los lados, así que el mono queda igual con cualquier ajuste.

- Con las cuatro bandas al 100 % no hace nada (salida = entrada). Los proyectos hechos con la 1.0 suenan igual.
- Una banda sola al 0 % baja sus lados 40 dB en el centro de la banda; cerca del corte el paso es gradual (24 dB/oct).
  Las cuatro al 0 % dan mono exacto.
- Se multiplica con el ancho general, con un tope de 300 % en total por banda.
- Cerca de un corte entre dos bandas muy distintas también gira la fase de los lados, como en cualquier EQ.

### Limitador de ancho

Es lo que otros plugins llaman "limitador de fase" (*phase limiter*): no gira la fase, baja los lados cuando la correlación cae de más.

![Limitador de ancho](docs/captura_limitador.png)

Eliges una **correlación mínima** (0 al empezar). Cuando una de las cuatro bandas queda por debajo, el limitador baja los lados solo en
esa banda, lo justo para volver al mínimo. En la gráfica se ve en rojo; en el panel, la línea blanca es la correlación antes y la
barra, después. Usa los mismos cortes que las bandas, aunque las bandas estén apagadas.

- **No recupera lo que se pierde en mono**: bajar los lados no cambia L+R. Sirve para que el estéreo no quede exagerado y para que el
  volumen no caiga tanto al pasar a mono.
- Mide ~300 ms, baja en ~60 ms y vuelve en ~600 ms. Baja 18 dB como máximo, así un sonido fuera de fase no desaparece.
- Un sonido mono paneado a un lado no cuenta como ancho y pasa intacto. Mientras no hay nada que frenar, los lados pasan iguales.
- El 0 sale de medir masters reales: sin ensanchar, cada banda baja de 0 entre el 0 y el 13 % del tiempo; con el ancho al doble,
  hasta el 97 %. Más arriba (0.2–0.3) ya cierra partes normales de una mezcla.

## Instalar

```sh
./install.sh
```

Crea un enlace en `~/Library/Application Support/REAPER/Effects/Nube Width/`. En REAPER aparece como
**JS: Nube Width**. Si cambias el código, vuelve a insertar el FX.

## Cómo se usa

| Acción | Cómo |
|---|---|
| Ancho | Perilla, o **arrastra arriba/abajo** en el goniómetro o en el panel de frecuencias (rueda también) |
| Hueco | **Arrastra el punto**: izquierda/derecha = frecuencia, arriba/abajo = cantidad; **rueda = Q**; doble clic = sin hueco |
| Ancho de una banda | **Arrastra el punto 1–4**: arriba = más ancho, abajo = más cerrado, al fondo = mono; rueda = fino; doble clic = 100 % |
| Cortes entre bandas | Arrastra la manija naranja de abajo; doble clic = valor por defecto |
| Limitador de ancho | Botón *Limitador apagado* y deslizador *Mínimo* bajo el goniómetro; doble clic en el deslizador = 0 |
| Comparar las bandas | Botón *Encendidas / Apagadas* (guarda los valores); *Todas a 100* las reinicia |
| Graves en mono | **Arrastra la línea gris**; todo a la izquierda = apagado; doble clic = 120 Hz / apagado |
| Tono del side sintético | Arrastra la línea naranja punteada |
| Perillas | Arrastra arriba/abajo o rueda; **Shift** = fino; **doble clic** = valor por defecto |
| Presets | Botón *Presets* o clic derecho en las gráficas |
| Medidores | Clic = reiniciar la correlación mínima |

Para revisar el mono: pon **Escuchar → Mono**. Debe sonar igual de fuerte que con el plugin apagado (solo cambia el
hueco, si lo usas). **Solo lados** muestra lo que desaparece en mono: no debería quedar bajo ni bombo ahí.
Correlación: +1 = mono, ~0.5–0.8 = ancho normal de una mezcla, cerca de 0 = muy ancho, negativa = fuera de fase.

## Parámetros

| # | Parámetro | Rango | Por defecto |
|---|---|---|---|
| 1 | Ancho | 0–300 % | 100 % |
| 2 | Side sintético | 0–100 % | 0 (apagado) |
| 3 | Retardo del side | 2–30 ms | 14 ms |
| 4 | Tono del side (pasa-altos) | 80–1000 Hz | 250 Hz |
| 5 | Graves en mono hasta | 20–500 Hz (20 = apagado) | apagado |
| 6 | Hueco: frecuencia | 200–6000 Hz | 1.2 kHz |
| 7 | Hueco: cantidad | −15–0 dB | 0 (sin hueco) |
| 8 | Hueco: ancho (Q) | 0.2–4 | 0.6 |
| 9 | Lados | ±6 dB | 0 |
| 10 | Hueco: modo | Siempre / Solo con voz (3/4) | Siempre |
| 11 | Umbral de voz | −70–0 dB | −40 |
| 12 | Activo desde (s) | 0–600 s | 0 |
| 13 | Salida | ±12 dB | 0 |
| 14 | Escuchar | Normal / Mono / Solo lados | Normal |
| 16 | Ancho por bandas | Apagado / Encendido | Apagado |
| 17–20 | Ancho de las bandas 1 a 4 | 0–300 % | 100 % |
| 21–23 | Cortes entre bandas | 40–16000 Hz | 200, 1500 y 6000 Hz |
| 24 | Limitador de ancho | Apagado / Encendido | Apagado |
| 25 | Correlación mínima | −0.5–0.9 | 0 |

Por defecto no hace nada (la salida es idéntica a la entrada, bit a bit). *Activo desde* existe para reproducir la mezcla
de Nube baja: antes de ese tiempo el hueco y *Lados* no actúan (el ancho y el side sintético sí, como en el original).

## Presets

| Preset | Qué hace |
|---|---|
| Nube baja - Rhodes (cadena completa) | La cadena del Rhodes: side sintético 40 % (14 ms, 250 Hz), ancho 160 %, hueco 1.2 kHz −5 dB Q0.6, lados +1.5, solo con voz, desde 12.8 s |
| Nube baja - Hook (voz) | Side sintético 35 % (14 ms, 250 Hz), el de la voz del hook |
| Pads / acordes anchos | Ancho 140, sintético 30 % (15 ms, 300 Hz), graves mono 150, hueco 1.5 kHz −3 |
| Melodía / lead ancho | Ancho 120, sintético 35 % (12 ms, 400 Hz), graves mono 150 |
| Coros y dobles | Ancho 150, graves mono 200, hueco 1.2 kHz −4 |
| Voz principal (centrada) | Ancho 80, graves mono 200 |
| 808 / bajo (todo mono) | Ancho 0 |
| Bajo con armónicos anchos | Ancho 120, graves mono 200 |
| Hi-hats / percusión | Ancho 120, sintético 30 % (9 ms, 1 kHz), graves mono 300 |
| Clap / snare | Sintético 25 % (9 ms) — el del clap de Nube baja |
| Guitarra / stab (dancehall) | Sintético 35 % (14 ms, 300 Hz), graves mono 150 |
| Órgano (dancehall) | Sintético 30 % (14 ms), graves mono 150 |
| Pluck / kalimba | Ancho 130, sintético 25 % (11 ms, 400 Hz), hueco 1.2 kHz −3 |
| Silbido / flauta | Sintético 25 % (11 ms), hueco 1.5 kHz −3 |
| Reverb o delay (retorno) | Ancho 130, graves mono 300, hueco 1.5 kHz −3 |
| Instrumental: hueco para la voz | Ancho 110, graves mono 120, hueco 1.5 kHz −3 Q0.5, lados +1 |
| Instrumental: hueco solo con voz (3/4) | Ancho 110, graves mono 120, hueco 1.2 kHz −6, lados +1.5, solo con voz |
| Master: un poco más ancho | Ancho 115, graves mono 120 |
| Master: más angosto | Ancho 70, graves mono 150 |
| Todo mono | Ancho 0 |
| Por defecto | Nada |
| Master: agudos más anchos (bandas) | 50 / 100 / 110 / 140 %, cortes 150, 1500 y 6000 Hz |
| Instrumental: medios abiertos (bandas) | 40 / 100 / 150 / 120 %, cortes 150, 1000 y 5000 Hz |
| Pad / synth: aire muy ancho (bandas) | 30 / 100 / 130 / 200 % |
| Master: ancho seguro (limitador) | Ancho 115, graves mono 120, limitador con mínimo 0 |

## Pruebas

```sh
NUBE_PY=~/Music/ClaudeBeats/.venv-ai/bin/python tests/run.sh      # y tests/bandas.sh, tests/limitador.sh, tests/bandas_ui.sh
```

`tests/run.sh` renderiza ~50 casos en un REAPER aparte y `tests/check.py` los compara con la teoría y con
los JSFX originales (necesita numpy, scipy y soundfile; las señales salen de la instrumental de Nube baja). Resultados:

- **Igual a los originales**: widener, ancho, hueco, hueco con voz, la cadena completa del Rhodes y el preset
  "Nube baja" (con *desde 12.8 s*): diferencia máxima −138 dBFS (el último bit del WAV de 24 bit) o 0.
- **Por defecto**: salida = entrada, bit a bit.
- **Mono**: con todo al máximo (ancho 300 %, sintético 100 %, graves mono 200 Hz, lados +6) el (L+R)/2 de salida es igual al
  de entrada (−144 dBFS) y la loudness en mono cambia 0.00 LU, aunque la correlación baja a −0.89. Side sintético 100 % sobre
  audio mono: L +0.8 LU, R +2.0 LU, mono −0.000 LU.
- **Graves en mono**: centro plano ±0.000 dB; lados = Linkwitz-Riley teórico ±0.05 dB (50 Hz −38 dB, 100 Hz −16, 150 Hz −6).
- **Hueco**: el centro sigue la campana RBJ ±0.02 dB; los lados quedan planos ±0.000 dB.
- **Presets** sobre la instrumental de Nube baja: el mono de salida es exactamente el mono de entrada pasado por la campana
  del hueco (error ≤ −119 dB). No hay filtrado de peine ni otro cambio de timbre en mono.

- **Ancho por bandas** (`tests/bandas.sh`): los 21 presets y un caso con todo al máximo dan cero de diferencia contra la 1.0; 9 curvas
  iguales al modelo en numpy (módulo y fase, error ≤ −145 dB); el mono no cambia (≤ −166 dB); sin clics al automatizar.
  `tests/bandas_ui.sh` prueba los puntos, los cortes, el limitador y los botones con un mouse simulado.
- **Limitador de ancho** (`tests/limitador.sh`): apagado da cero de diferencia contra la 1.1. Con ruido que se abre hasta −0.55 en la
  banda 3 y mínimo 0 / 0.3 / −0.3 queda en +0.01 / +0.31 / −0.29, sin bajar las otras bandas. El mono no cambia (−175 dB).

Interfaz: `NUBE_PRESET=3 tests/reopen.sh` abre una demo (`NUBE_SHOT=archivo.png` captura solo la ventana del FX, sin traerla
al frente). `tests/ui_test.py` prueba con el mouse (cliclick): trae REAPER al frente, así que no lo corras mientras usas la Mac.
CPU: `tests/perf.lua`.
