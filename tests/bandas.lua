-- Renders del ancho por bandas (1.1). Lo corre tests/bandas.sh en un REAPER propio.
local ROOT = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$"); local OUT = ROOT .. "/out"
local logf = io.open(OUT .. "/bandas_log.txt", "w"); local function log(...) logf:write(table.concat({...}, " "), "\n"); logf:flush() end
local NEW, OLD = "JS:Nube Width Dev/nube_width.jsfx", "JS:Nube Width Dev/nube_width_10.jsfx"
-- rango y medio de los sliders con forma :log (van normalizados)
local LOGP = {[4] = {80, 1000, 300}, [5] = {20, 500, 120}, [6] = {200, 6000, 1200}, [8] = {0.2, 4, 1}, [21] = {40, 16000, 800}, [22] = {40, 16000, 800}, [23] = {40, 16000, 800}}
local tr
local function norm(s, v) local a, b, m = table.unpack(LOGP[s]); local r = ((b - a) / (m - a) - 1) ^ 2; return math.log((v - a) / (b - a) * (r - 1) + 1) / math.log(r) end
local function poner(fx, p)
  if p[15] then reaper.TrackFX_SetParam(tr, fx, 14, p[15]) end
  for s, v in pairs(p) do if s ~= 15 then if LOGP[s] then reaper.TrackFX_SetParamNormalized(tr, fx, s - 1, norm(s, v)) else reaper.TrackFX_SetParam(tr, fx, s - 1, v) end end end
end
local function pista(sig)
  while reaper.CountTracks(0) > 0 do reaper.DeleteTrack(reaper.GetTrack(0, 0)) end
  reaper.InsertTrackAtIndex(0, false); tr = reaper.GetTrack(0, 0); reaper.SetMediaTrackInfo_Value(tr, "I_NCHAN", 4)
  local it = reaper.AddMediaItemToTrack(tr); local src = reaper.PCM_Source_CreateFromFile(ROOT .. "/signals/" .. sig); reaper.SetMediaItemTake_Source(reaper.AddTakeToMediaItem(it), src)
  reaper.SetMediaItemInfo_Value(it, "D_LENGTH", math.min(reaper.GetMediaSourceLength(src), 16)); reaper.SetMediaItemInfo_Value(it, "D_FADEINLEN", 0); reaper.SetMediaItemInfo_Value(it, "D_FADEOUTLEN", 0)
end
local function render(n)
  os.remove(OUT .. "/b_" .. n .. ".wav"); local t = reaper.time_precise()
  for k, v in pairs({RENDER_SETTINGS = 0, RENDER_BOUNDSFLAG = 1, RENDER_SRATE = 48000, RENDER_CHANNELS = 2, RENDER_TAILFLAG = 0}) do reaper.GetSetProjectInfo(0, k, v, true) end
  reaper.GetSetProjectInfo_String(0, "RENDER_FILE", OUT, true); reaper.GetSetProjectInfo_String(0, "RENDER_PATTERN", "b_" .. n, true)
  reaper.GetSetProjectInfo_String(0, "RENDER_FORMAT", "ZXZhdyAAAQ==", true); reaper.Main_OnCommand(42230, 0); log("caso", n); return reaper.time_precise() - t
end
local function add(n) local k = reaper.TrackFX_AddByName(tr, n, false, -1); if k < 0 then log("ERROR no cargo", n) end; return k end
local function uno(n, sig, p, fx) pista(sig); poner(add(fx or NEW), p); return render(n) end
local function auto(n, par, pts)   -- escalones de automatizacion
  local e = reaper.GetFXEnvelope(tr, 0, par - 1, true); reaper.DeleteEnvelopePointRange(e, -1, 100)
  for _, q in ipairs(pts) do reaper.InsertEnvelopePoint(e, q[1], q[2], 1, 0, false, true) end; reaper.Envelope_SortPoints(e); render(n)
end
local function ba(a, b, c, d, x, y, z, mas) local p = {[16] = 1, [17] = a, [18] = b, [19] = c, [20] = d, [21] = x or 200, [22] = y or 1500, [23] = z or 6000}; for k, v in pairs(mas or {}) do p[k] = v end; return p end
local function run()
  reaper.Main_OnCommand(40859, 0); reaper.GetSetProjectInfo(0, "PROJECT_SRATE", 48000, true); reaper.GetSetProjectInfo(0, "PROJECT_SRATE_USE", 1, true)
  for i = 1, 21 do uno("v0_" .. i, "inst_voz4.wav", {[15] = i}, OLD); uno("v1_" .. i, "inst_voz4.wav", {[15] = i}) end
  uno("v0_todo", "mix.wav", {[1] = 300, [2] = 70, [3] = 20, [4] = 400, [5] = 200, [6] = 2000, [7] = -7, [8] = 1.5, [9] = -3, [13] = -12}, OLD)
  uno("v1_todo", "mix.wav", {[1] = 300, [2] = 70, [3] = 20, [4] = 400, [5] = 200, [6] = 2000, [7] = -7, [8] = 1.5, [9] = -3, [13] = -12})
  uno("cien", "mix.wav", ba(100, 100, 100, 100)); uno("apagado", "mix.wav", ba(0, 50, 200, 300, 200, 1500, 6000, {[16] = 0})); uno("cero", "mix.wav", ba(0, 0, 0, 0)); uno("todas150", "mix.wav", ba(150, 150, 150, 150))
  uno("h_b1", "impulse_L.wav", ba(0, 100, 100, 100)); uno("h_b2", "impulse_L.wav", ba(100, 0, 100, 100)); uno("h_b3", "impulse_L.wav", ba(100, 100, 0, 100)); uno("h_b4", "impulse_L.wav", ba(100, 100, 100, 0))
  uno("h_mezcla", "impulse_L.wav", ba(30, 100, 130, 200)); uno("h_extremo", "impulse_L.wav", ba(300, 0, 300, 0, 80, 300, 9000)); uno("h_juntos", "impulse_L.wav", ba(50, 200, 20, 150, 1000, 1500, 2250))
  uno("h_orden", "impulse_L.wav", ba(50, 200, 20, 150, 1000, 300, 200)); uno("h_tope", "impulse_L.wav", ba(100, 300, 50, 120, 200, 1500, 6000, {[1] = 200}))
  uno("m_bandas", "mix.wav", ba(0, 250, 40, 300, 150, 1000, 5000, {[1] = 180, [2] = 60, [5] = 120, [9] = 3, [13] = -12}))
  for i = 22, 24 do uno("p" .. i, "inst_voz4.wav", {[15] = i}) end
  pista("side1200.wav"); poner(add(NEW), ba(100, 100, 100, 100)); auto("clic_ancho", 18, {{0, 100}, {0.5, 0}, {0.9, 300}, {1.3, 100}})
  pista("side1200.wav"); poner(add(NEW), ba(100, 0, 300, 100)); auto("clic_boton", 16, {{0, 0}, {0.5, 1}, {1.2, 0}})
  pista("side1200.wav"); poner(add(NEW), ba(100, 0, 100, 100, 200, 800)); auto("clic_corte", 22, {{0, norm(22, 800)}, {0.5, norm(22, 3000)}, {1.2, norm(22, 800)}})
  pista("inst_voz4.wav"); local t0 = render("cpu0"); for _ = 1, 20 do poner(add(OLD), {[15] = 3}) end; local t1 = render("cpu1")
  pista("inst_voz4.wav"); for _ = 1, 20 do poner(add(NEW), {[15] = 3}) end; local t2 = render("cpu2")
  pista("inst_voz4.wav"); for _ = 1, 20 do local k = add(NEW); poner(k, {[15] = 3}); poner(k, ba(30, 100, 130, 200)) end; local t3 = render("cpu3")
  local L = reaper.GetProjectLength(0) * 20 / 100
  log(string.format("CPU por copia: 1.0 %.2f %% | 1.1 sin bandas %.2f %% | 1.1 con bandas %.2f %%", (t1 - t0) / L, (t2 - t0) / L, (t3 - t0) / L))
  reaper.Main_SaveProjectEx(0, OUT .. "/t.rpp", 0); log("done")
end
local ok, e = xpcall(run, debug.traceback); if not ok then log("ERROR", e, "done") end
