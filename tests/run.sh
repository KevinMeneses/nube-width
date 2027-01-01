#!/bin/zsh
# Renderiza los casos en un REAPER propio y verifica la respuesta.
cd "$(dirname "$0")/.."
PY=${NUBE_PY:-python3}   # necesita numpy, scipy y soundfile
[ -f tests/signals/inst_voz4.wav ] || $PY tests/make_signals.py
mkdir -p tests/out; tests/reaper_propio.sh "$PWD/tests/render_cases.lua" "$PWD/tests/out/log.txt" >/dev/null || exit 1   # REAPER propio: no toca el abierto
grep -i error tests/out/log.txt
$PY tests/check.py
