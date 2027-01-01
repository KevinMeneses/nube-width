#!/bin/zsh
# Puntos de las bandas con un mouse simulado, en un REAPER propio y en silencio (no mueve el mouse). Capturas en tests/out/ui_*.png
cd "$(dirname "$0")/.."; mkdir -p tests/out
[ -f tests/signals/inst.wav ] || { echo "corre antes tests/bandas.sh"; exit 1; }
[ -x tests/out/winid_js ] || swiftc tests/winid_js.swift -o tests/out/winid_js
DEV="$HOME/Library/Application Support/REAPER/Effects/Nube Width Dev"; mkdir -p "$DEV"
python3 - <<'P' || exit 1
import os, pathlib
pathlib.Path("tests/out/foto_pide").unlink(missing_ok=True)
s = open(os.environ.get("NUBE_JSFX") or "nube_width.jsfx").read()
def r(a, b):
    global s
    assert s.count(a) == 1, (s.count(a), a); s = s.replace(a, b)
r("options:gfx_hz=60 no_meter", "options:gfx_hz=60 no_meter gmem=NubeWidthPrueba"); r("desc:Nube Width", "desc:PRUEBA Nube Width")
r("mx = mouse_x; my = mouse_y;\nlb = mouse_cap & 1; rb = mouse_cap & 2; shift = mouse_cap & 8;", "mx = gmem[1]; my = gmem[2]; _mc = gmem[3]; mouse_wheel = gmem[4]; gmem[4] = 0;\nlb = _mc & 1; rb = _mc & 2; shift = _mc & 8;")
s += "\n_i = 0; loop(hit_n * 5, gmem[100 + _i] = hitmem[_i]; _i += 1; ); gmem[10] = hit_n; gmem[11] += 1;\n"
open("tests/out/prueba.jsfx", "w").write(s)
P
ln -sf "$PWD/tests/out/prueba.jsfx" "$DEV/prueba.jsfx"
tests/reaper_propio.sh "$PWD/tests/bandas_ui.lua" "$PWD/tests/out/bandas_ui.txt" & J=$!
while kill -0 $J 2>/dev/null; do
  if [ -f tests/out/foto_pide ]; then
    n=$(<tests/out/foto_pide); p=$(pgrep -f "REAPER -newinst -nosplash $PWD/tests/bandas_ui.lua")
    screencapture -x -o -l$(tests/out/winid_js $p) "tests/out/ui_$n.png"; python3 -c 'import pathlib; pathlib.Path("tests/out/foto_pide").unlink(missing_ok=True)'
  fi
  sleep 0.2
done
grep -q "FALLAS: 0" tests/out/bandas_ui.txt
