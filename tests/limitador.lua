-- Renders del limitador de ancho (1.2). Lo corre tests/limitador.sh en un REAPER propio.
local ROOT = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$"); local OUT = ROOT .. "/out"
local logf = io.open(OUT .. "/limitador_log.txt", "w"); local function log(...) logf:write(table.concat({...}, " "), "\n"); logf:flush() end
local NEW, OLD = "JS:Nube Width Dev/nube_width.jsfx", "JS:Nube Width Dev/nube_width_11.jsfx"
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
  os.remove(OUT .. "/l_" .. n .. ".wav"); local t = reaper.time_precise()
  for k, v in pairs({RENDER_SETTINGS = 0, RENDER_BOUNDSFLAG = 1, RENDER_SRATE = 48000, RENDER_CHANNELS = 2, RENDER_TAILFLAG = 0}) do reaper.GetSetProjectInfo(0, k, v, true) end
  reaper.GetSetProjectInfo_String(0, "RENDER_FILE", OUT, true); reaper.GetSetProjectInfo_String(0, "RENDER_PATTERN", "l_" .. n, true)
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
  for _, i in ipairs({1, 3, 17, 22, 24}) do uno("v0_" .. i, "inst_voz4.wav", {[15] = i}, OLD); uno("v1_" .. i, "inst_voz4.wav", {[15] = i}) end
  local todo = ba(0, 250, 40, 300, 150, 1000, 5000, {[1] = 180, [2] = 60, [5] = 120, [7] = -5, [9] = 3, [13] = -12}); uno("v0_todo", "mix.wav", todo, OLD); uno("v1_todo", "mix.wav", todo)
  uno("ruido", "lim_ruido.wav", {[24] = 1}); uno("ruido3", "lim_ruido.wav", {[24] = 1, [25] = 0.3}); uno("ruidom", "lim_ruido.wav", {[24] = 1, [25] = -0.3})
  uno("invertida", "lim_inv.wav", {[24] = 1}); uno("paneada", "lim_pan.wav", {[24] = 1, [25] = 0.9})
  uno("x1", "lim_musica.wav", {[24] = 1}); uno("x2_sin", "lim_musica.wav", {[1] = 200}); uno("x2", "lim_musica.wav", {[1] = 200, [24] = 1}); uno("x2_3", "lim_musica.wav", {[1] = 200, [24] = 1, [25] = 0.3})
  uno("p25", "inst_voz4.wav", {[15] = 25})
  pista("lim_musica.wav"); poner(add(NEW), {[1] = 200}); auto("boton", 24, {{0, 0}, {5, 1}, {10, 0}})
  pista("inst_voz4.wav"); local t0 = render("cpu0"); local function cpu(n, f, p, c) pista("inst_voz4.wav"); for _ = 1, c do poner(add(f), p) end; return (render(n) - t0) / c / reaper.GetProjectLength(0) * 100 end
  log(string.format("CPU por copia: 1.1 %.2f %% | 1.2 sin limitador %.2f %% | midiendo sin limitar %.2f %% | limitando %.2f %%",
    cpu("cpu1", OLD, {[15] = 18}, 10), cpu("cpu2", NEW, {[15] = 18}, 10), cpu("cpu3", NEW, {[24] = 1, [25] = -0.5}, 10), cpu("cpu4", NEW, {[24] = 1, [25] = 0.9}, 10)))
  reaper.Main_SaveProjectEx(0, OUT .. "/t.rpp", 0); log("done")
end
local ok, e = xpcall(run, debug.traceback); if not ok then log("ERROR", e, "done") end
