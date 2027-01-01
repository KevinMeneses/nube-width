-- Prueba los puntos de las bandas con un mouse simulado (la copia de prueba lo lee de gmem). Lo corre tests/bandas_ui.sh.
local ROOT = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$"); local OUT = ROOT .. "/out"
local logf = io.open(OUT .. "/bandas_ui.txt", "w"); local function log(...) local t = {...}; for i = 1, #t do t[i] = tostring(t[i]) end; logf:write(table.concat(t, " "), "\n"); logf:flush() end
reaper.gmem_attach("NubeWidthPrueba"); local tr, fx; local mal = 0
local function esp(s) local t = reaper.time_precise(); while reaper.time_precise() - t < s do coroutine.yield() end end
local function V(s) local _, v = reaper.TrackFX_GetFormattedParamValue(tr, fx, s - 1, ""); return tonumber((v:gsub(",", "."):match("^-?[%d.]+"))) or v end
local function ok(n, c, ...) log(c and "OK " or "MAL", n, ...); if not c then mal = mal + 1 end end
local function m(x, y, cap) reaper.gmem_write(1, x); reaper.gmem_write(2, y); reaper.gmem_write(3, cap or 0); esp(0.09) end
local function donde(id)
  local r; for i = 0, reaper.gmem_read(10) - 1 do local b = 100 + i * 5; if reaper.gmem_read(b + 4) == id then r = {reaper.gmem_read(b) + reaper.gmem_read(b + 2) / 2, reaper.gmem_read(b + 1) + reaper.gmem_read(b + 3) / 2} end end
  if not r then ok("control " .. id .. " en pantalla", false); return 1, 1 end; return r[1], r[2]
end
local function clic(id) local x, y = donde(id); m(x, y); m(x, y, 1); m(x, y); esp(0.4) end
local function doble(id) local x, y = donde(id); m(x, y); m(x, y, 1); m(x, y); m(x, y, 1); m(x, y); esp(0.4) end
local function arr(id, dx, dy) local x, y = donde(id); m(x, y); m(x, y, 1); m(x + dx / 2, y + dy / 2, 1); m(x + dx, y + dy, 1); m(x + dx, y + dy); esp(0.4) end
local function rueda(id, n) local x, y = donde(id); m(x, y); reaper.gmem_write(4, n * 120); esp(0.2) end
local function foto(n) m(-10, -10); esp(1.5); local f = io.open(OUT .. "/foto_pide", "w"); f:write(n); f:close(); for _ = 1, 40 do esp(0.2); local g = io.open(OUT .. "/foto_pide"); if not g then return end; g:close() end end
local function preset(n) reaper.TrackFX_SetParam(tr, fx, 14, n); esp(0.5) end
local function run()
  esp(1.5); reaper.Main_OnCommand(40859, 0); reaper.SetMediaTrackInfo_Value(reaper.GetMasterTrack(0), "B_MUTE", 1)
  reaper.InsertTrackAtIndex(0, false); tr = reaper.GetTrack(0, 0); local s = reaper.PCM_Source_CreateFromFile(ROOT .. "/signals/inst.wav"); local it = reaper.AddMediaItemToTrack(tr)
  reaper.SetMediaItemTake_Source(reaper.AddTakeToMediaItem(it), s); reaper.SetMediaItemInfo_Value(it, "D_LENGTH", reaper.GetMediaSourceLength(s))
  fx = reaper.TrackFX_AddByName(tr, "JS:Nube Width Dev/prueba.jsfx", false, -1); if fx < 0 then log("MAL no cargo") mal = 1 return end
  reaper.TrackFX_Show(tr, fx, 3); esp(2); ok("la ventana dibuja", reaper.gmem_read(11) > 10); reaper.GetSetRepeat(1); reaper.OnPlayButton(); foto("apagadas")
  ok("empieza apagado y al 100", V(16) == "Apagado" and V(17) == 100 and V(20) == 100)
  clic(121); ok("un clic sin mover no cambia nada", V(16) == "Apagado" and V(18) == 100, V(16), V(18))
  for i = 0, 3 do
    arr(120 + i, 0, -60); local a = V(17 + i); arr(120 + i, 0, 120); local b = V(17 + i); rueda(120 + i, 2); local c = V(17 + i); arr(120 + i, 0, 600); local d = V(17 + i); arr(120 + i, 0, -60); local e = V(17 + i); doble(120 + i)
    ok("banda " .. (i + 1) .. ": arriba, abajo, rueda, al fondo = 0, vuelve a subir, doble clic = 100", a > 140 and b < 75 and c == b + 10 and d == 0 and e > 0 and V(17 + i) == 100, a, b, c, d, e, V(17 + i))
  end
  ok("mover un punto lo enciende", V(16) == "Encendido")
  for i = 0, 2 do local a = V(21 + i); arr(130 + i, 30, 0); local b = V(21 + i); arr(130 + i, -50, 0); local c = V(21 + i); doble(130 + i); ok("corte " .. (i + 1) .. ": derecha, izquierda y doble clic", b > a and c < b and V(21 + i) == a, a, b, c, V(21 + i)) end
  arr(130, 500, 0); ok("un corte no pasa al siguiente", V(21) <= V(22) / 1.5 + 1 and V(21) > 900, V(21), V(22)); doble(130)
  arr(120, 0, 100); local b1 = V(17); clic(60); local x = V(16); ok("apagar conserva los valores", x == "Apagado" and V(17) == b1, x, V(17)); clic(60); clic(61); ok("Todas a 100", V(16) == "Encendido" and V(17) == 100)
  local w = V(1); arr(1, 0, -30); ok("la perilla Ancho sigue igual", V(1) > w, w, V(1)); doble(1)
  preset(3); ok("un preset de la 1.0 apaga las bandas", V(16) == "Apagado" and V(1) == 140)
  local h = V(7); arr(110, 0, 30); ok("el punto del hueco sigue igual", V(7) < h, h, V(7)); arr(111, 30, 0); ok("la linea de graves en mono sigue igual", V(5) > 150, V(5))
  preset(24); ok("preset 24", V(16) == "Encendido" and V(20) == 200 and V(17) == 30); esp(2); foto("bandas")
  preset(16); arr(122, 0, -40); arr(120, 0, 600); foto("todo")
  preset(21); ok("limitador: empieza apagado", V(24) == "Apagado" and V(25) == 0); clic(70); ok("limitador: el boton lo enciende", V(24) == "Encendido")
  arr(71, 30, 0); local a = V(25); arr(71, -60, 0); local b = V(25); rueda(71, 2); local c = V(25); arr(71, 900, 0); local d = V(25); doble(71); ok("minimo: derecha, izquierda, rueda, tope y doble clic = 0", a > 0.15 and b < 0 and math.abs(c - b - 0.1) < 0.001 and d == 0.9 and V(25) == 0, a, b, c, d, V(25))
  clic(72); ok("clic en los medidores no cambia nada", V(24) == "Encendido" and V(25) == 0); arr(131, 30, 0); ok("mover un corte con el limitador no enciende las bandas", V(16) == "Apagado" and V(22) > 1500, V(16), V(22)); doble(131)
  reaper.TrackFX_SetParam(tr, fx, 0, 250); esp(3); foto("limitador"); clic(70); ok("limitador: el boton lo apaga", V(24) == "Apagado"); preset(25); ok("preset 25", V(24) == "Encendido" and V(1) == 115 and V(5) == 120); reaper.OnStopButton()
end
local co = coroutine.create(run)
local function go()
  local b, e = coroutine.resume(co); if not b then log("MAL ERROR", e); mal = mal + 1 end
  if coroutine.status(co) == "dead" then log("FALLAS:", mal); reaper.Main_SaveProjectEx(0, OUT .. "/t.rpp", 0); log("done") else reaper.defer(go) end
end
reaper.defer(go)
