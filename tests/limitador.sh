#!/bin/zsh
# Limitador de ancho en un REAPER propio (~30 renders de hasta 16 s). NUBE_JSFX = otro archivo para probar. Uso: tests/limitador.sh
cd "$(dirname "$0")/.."; PY=${NUBE_PY:-python3}; mkdir -p tests/out; [ -f tests/signals/inst_voz4.wav ] || $PY tests/make_signals.py
[ -f tests/signals/lim_musica.wav ] || $PY tests/limitador.py --senales
DEV="$HOME/Library/Application Support/REAPER/Effects/Nube Width Dev"; mkdir -p "$DEV"; ln -sf "${NUBE_JSFX:-$PWD/nube_width.jsfx}" "$DEV/nube_width.jsfx"
git show 8abf191:nube_width.jsfx > tests/out/nube_width_11.jsfx; ln -sf "$PWD/tests/out/nube_width_11.jsfx" "$DEV/nube_width_11.jsfx"
tests/reaper_propio.sh "$PWD/tests/limitador.lua" "$PWD/tests/out/limitador_log.txt" | grep -v '^caso'; $PY tests/limitador.py
