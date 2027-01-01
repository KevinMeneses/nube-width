#!/bin/zsh
# Ancho por bandas en un REAPER propio (~70 renders de hasta 16 s). NUBE_JSFX = otro archivo para probar. Uso: tests/bandas.sh
cd "$(dirname "$0")/.."; PY=${NUBE_PY:-python3}; mkdir -p tests/out; [ -f tests/signals/inst_voz4.wav ] || $PY tests/make_signals.py
DEV="$HOME/Library/Application Support/REAPER/Effects/Nube Width Dev"; mkdir -p "$DEV"; ln -sf "${NUBE_JSFX:-$PWD/nube_width.jsfx}" "$DEV/nube_width.jsfx"
git show 00e1d0f:nube_width.jsfx > tests/out/nube_width_10.jsfx; ln -sf "$PWD/tests/out/nube_width_10.jsfx" "$DEV/nube_width_10.jsfx"
tests/reaper_propio.sh "$PWD/tests/bandas.lua" "$PWD/tests/out/bandas_log.txt" | grep -v '^caso'; $PY tests/bandas.py
