-- ============================================================================
-- 终焉壁垒·亡潮 —— UrhoX 入口
-- 游戏逻辑与美术生成代码由 HTML 版（JavaScript）经 TypeScriptToLua 编译为 game.lua；
-- 本文件提供平台层：NanoVG 画布、软件光栅（程序化像素美术）、存档、输入、加载流程。
-- ============================================================================
local LOG = true
local function log(...) if LOG then print(...) end end

require("jsrt")
local Raster = require("pf_raster")
local FX = require("pf_fx")
local BGF = require("pf_bg")
local Color = require("pf_color")
local Atlas = require("pf_atlas")
local ScreenM = require("pf_screen")
local Text = require("pf_text")
local Store = require("pf_store")
local Embed = require("pf_embed") -- 工程里缺音效文件时，从 scripts/lb_sounds.lua 的内嵌数据加载
-- GameGrowth（GameAlgo）数据接入层：TapTap 工程里有 ga.lua；本地/测试环境没有时用空实现，避免启动报错
local Ga do
  local okGa, mod = pcall(require, "ga")
  if okGa and type(mod) == "table" then Ga = mod
  else Ga = { Attach = function() end, Tick = function() end, Flush = function() end } end
end

local vg = nil
local screen = nil
local phase = "boot"      -- boot -> store -> gen -> pack -> run
local genCo = nil
local packList = nil
local packI = 0
local sliceStart = 0
local SLICE = 0.03        -- seconds of generation work per frame
local elapsed = 0
local loadP, loadLabel = 0, "启动中"
local pointerDown = false
local errMsg = nil

-- 激励视频广告请求状态。真实奖励只由 SDK 回调 result.success == true 决定。
local REWARDED_AD_TIMEOUT = 120.0 -- 只是兜底：SDK 文档保证一定会回调，超时后若广告才播完仍会补发奖励
---@type table|nil
local rewardedAdRequest = nil

-- ---------------------------------------------------------------- PF_* API for game.lua
function PF_newC(w, h) return Raster.new(w, h) end
function PF_outline(c, n, th) FX.outline(c, n, th) end
function PF_tint(c, col) local r, g, b = Color.parse(col); return FX.tint(c, r, g, b) end
function PF_epx(c) return FX.epx(c) end
function PF_downs(c, a, b) return FX.downs(c, a, b) end
function PF_inner(c, t) return FX.inner(c, t) end
function PF_maskBy(c, m) return FX.maskBy(c, m) end
function PF_bevel(c) FX.bevel(c) end
function PF_trim(c) return FX.trim(c) end
function PF_seal(c) Atlas.seal(c) end
function PF_letterSpacing(ctx, n) ctx.letterSpacing = n end
function PF_free(c) if c then c.px = nil end end
-- ====== 音频：assets/lbsounds/*.ogg；16 路音效 + 1 路循环背景音乐 ======
local audioScene, sfxSrc, bgmSrc, sfxI, bgmName = nil, {}, nil, 0, nil
local sndCache = {}
local function audioInit()
  if audioScene then return true end
  audioScene = Scene()
  for i = 1, 16 do
    local n = audioScene:CreateChild("sfx" .. i)
    local s = n:CreateComponent("SoundSource"); s.soundType = SOUND_EFFECT; sfxSrc[i] = s
  end
  local n = audioScene:CreateChild("bgm")
  bgmSrc = n:CreateComponent("SoundSource"); bgmSrc.soundType = SOUND_MUSIC
  return true
end
-- 新增音效的资源文件还没同步进工程时，用相近的已有音效代替，避免没声音
-- siren2：新版 Boss 警报换了文件名，工程里没有这个文件，一定走内嵌新版；内嵌不可用时退回旧的 siren
local SND_FALLBACK = { plane = "engine", rk_salvo = "rocket", siren2 = "siren" }
local sndSrc = {}
local function getSnd(name)
  local s = sndCache[name]
  if s == nil then
    s = false
    -- 优先读 scripts/sfx/（随 scripts/ 一起同步，最新）；读不到再用 assets/lbsounds/ 和内嵌数据
    s = cache:GetResource("Sound", "sfx/" .. name .. ".ogg") or false
    if s then sndSrc[name] = "scripts/sfx（最新）" end
    -- 工程里的 ogg 是旧版（TapTap 不自动同步资源文件）时，优先用 scripts/lb_sounds.lua 里内嵌的新版
    local okSt, st = false, false
    if not s then okSt, st = pcall(Embed.stale, name, log) end
    if not s and okSt and st then local ok, e = pcall(Embed.sound, name, log); s = (ok and e) or false; if s then sndSrc[name] = "内嵌新版" end end
    if not s then s = cache:GetResource("Sound", "lbsounds/" .. name .. ".ogg") or false; if s then sndSrc[name] = "工程文件" end end
    if not s then local ok, e = pcall(Embed.sound, name, log); s = (ok and e) or false; if s then sndSrc[name] = "内嵌新版" end end
    if not s and SND_FALLBACK[name] then s = getSnd(SND_FALLBACK[name]) or false; if s then sndSrc[name] = "退回 " .. SND_FALLBACK[name] .. "（" .. tostring(sndSrc[SND_FALLBACK[name]]) .. "）" end end
    if not s then sndSrc[name] = "找不到" end
    sndCache[name] = s
  end
  return s or nil
end
-- 设置界面的音效诊断：平台层版本、内嵌数据状态、某个音效实际用的是哪个来源
PF_MAIN_V = 4
function PF_sndInfo(name)
  pcall(audioInit); pcall(getSnd, name)
  local okS, st = pcall(Embed.status)
  return "平台层 v" .. PF_MAIN_V .. " · 内嵌：" .. tostring(okS and st or "出错") .. " · " .. name .. "：" .. tostring(sndSrc[name] or "未加载")
end
function PF_sfx(name, vol)
  pcall(function()
    audioInit(); local snd = getSnd(name); if not snd then return end
    local n, pick = #sfxSrc, nil
    for k = 1, n do local i = ((sfxI + k - 1) % n) + 1; if not sfxSrc[i]:IsPlaying() then pick = i; break end end
    if not pick then pick = (sfxI % n) + 1 end
    sfxI = pick; local s = sfxSrc[pick]; s.gain = vol; s:Play(snd)
  end)
end
-- ====== 激励视频广告（TapTap 接入点）======
-- 游戏层只在回调 ok=true 时发放奖励；提前关闭、失败、重复回调都不会发奖。
-- 注意：sdk:ShowRewardVideoAd 没有返回值（文档只约定回调），不能用返回值判断「是否受理」，
-- 否则广告还在加载时就会立刻判失败（提示「暂不可用」），等广告真正播完回调又被丢掉，玩家拿不到奖励。
local function hasSdk() return sdk ~= nil and sdk.ShowRewardVideoAd ~= nil end
function PF_adMode() return hasSdk() and "sdk" or "mock" end
PF_AD_V = 2 -- 游戏层看到这个标记，才把广告交给本文件的 PF_showRewardedAd；旧版平台层则由游戏直接调用 sdk

-- 回调游戏：cb(nil, {success, msg})，游戏据 msg 区分「中途关闭」和「加载失败」
local function callGame(cb, ok, tag, msg)
  if not cb then return end
  local callbackOk, callbackError = pcall(cb, nil, { success = ok == true, msg = msg and tostring(msg) or "" })
  if not callbackOk then log("[Ad] " .. tag .. " callback error: " .. tostring(callbackError)) end
end

function PF_showRewardedAd(place, cb)
  if rewardedAdRequest ~= nil then
    log("[Ad] rejected duplicate rewarded request: " .. tostring(place))
    callGame(cb, false, "duplicate", "duplicate")
    return false
  end
  if not hasSdk() then
    log("[Ad] SDK unavailable")
    callGame(cb, false, "unavailable", "unsupported platform")
    return false
  end

  local request = { elapsed = 0.0, finished = false, paid = false, callback = cb, place = place }
  rewardedAdRequest = request
  local function logResult(result)
    if type(result) == "table" then
      log("[Ad] place=" .. tostring(place) .. " success=" .. tostring(result.success) ..
        " code=" .. tostring(result.code) .. " msg=" .. tostring(result.msg))
    else
      log("[Ad] place=" .. tostring(place) .. " result: " .. tostring(result))
    end
  end
  local function finish(ok, result)
    logResult(result)
    if rewardedAdRequest == request then rewardedAdRequest = nil end
    if ok then
      -- 成功只发一次；即使之前已因超时判过失败，广告真正看完也补发
      if request.paid then return end
      request.paid = true; request.finished = true
      callGame(request.callback, true, "game", type(result) == "table" and result.msg or nil)
      return
    end
    if request.finished then return end
    request.finished = true
    callGame(request.callback, false, "game", type(result) == "table" and result.msg or tostring(result))
  end
  request.finish = finish

  log("[Ad] show place=" .. tostring(place))
  local ok, err = pcall(function()
    sdk:ShowRewardVideoAd(function(result)
      finish(type(result) == "table" and result.success == true, result)
    end)
  end)
  if not ok then
    log("[Ad] ShowRewardVideoAd error: " .. tostring(err))
    finish(false, { success = false, code = -1, msg = "调用出错: " .. tostring(err) })
    return false
  end
  return true
end
-- 当前 UrhoX 激励视频接口没有独立预加载方法，保留上游可选钩子以兼容游戏层调用。
function PF_preloadRewardedAd() end
function PF_bgm(name, vol)
  pcall(function()
    audioInit()
    if name == bgmName then bgmSrc.gain = vol; return end
    bgmName = name
    if not name or name == "" then bgmSrc:Stop(); return end
    local snd = getSnd(name); if not snd then return end
    snd.looped = true; bgmSrc.gain = vol; bgmSrc:Play(snd)
  end)
end
function PF_roadNoise(c, x, y, w, h) BGF.roadNoise(c, x, y, w, h) end
function PF_menuSky(c, w, h, hz) BGF.menuSky(c, w, h, hz) end
function PF_tick()
  if genCo and coroutine.running() == genCo and os.clock() - sliceStart > SLICE then coroutine.yield() end
end
function PF_progress(p, label) loadP = p * 0.85; loadLabel = label; log(string.format("[Load] %3d%% %s", math.floor(p * 100), label)) end
function PF_now() return elapsed * 1000 end
function PF_time() return os.time() * 1000 end
function PF_fmtTime(t) return os.date("%Y/%m/%d %H:%M", math.floor((t or 0) / 1000)) end
function PF_storeGet(k) return Store.get(k) end
function PF_storeSet(k, v) Store.set(k, v) end
function PF_storeRemove(k) Store.remove(k) end
function PF_wrapText(s, size, maxW) return Text.wrap(s, size, maxW) end
function PF_parseRich(s, col, bcol) return Text.parseRich(s, col, bcol) end
function PF_richWidth(ctx, segs, size) return Text.richWidth(ctx, segs, size) end
function PF_drawRich(ctx, segs, x, y, maxW, size, lh) return Text.drawRich(ctx, segs, x, y, maxW, size, lh) end

-- ---------------------------------------------------------------- layout
local LW, LH = 1170, 540
local function layout()
  local sw, sh = graphics:GetWidth(), graphics:GetHeight()
  local s = math.min(sw / LW, sh / LH)
  _G.S = s
  _G.OX = (sw - LW * s) / 2
  _G.OY = (sh - LH * s) / 2
  _G.SW = sw
  _G.SH = sh
  return sw, sh
end
local function toLogical(x, y) return (x - _G.OX) / _G.S, (y - _G.OY) / _G.S end

-- ---------------------------------------------------------------- loading
local function startGeneration()
  phase = "gen"
  require("lastbulwark_game")            -- defines everything (cheap); heavy work happens in GAME_INIT
  Ga.Attach()                            -- 包装玩法函数完成 GameGrowth 埋点（含 Init）
  genCo = coroutine.create(function()
    if _G.__PROFILE then
      local counts = {}
      debug.sethook(function() local info = debug.getinfo(2, "Sl"); if info then local k = info.short_src:match("[^/]*$") .. ":" .. (info.currentline or 0); counts[k] = (counts[k] or 0) + 1 end end, "", 1000)
      GAME_INIT(nil)
      debug.sethook()
      local arr = {} for k, v in pairs(counts) do arr[#arr + 1] = { k, v } end table.sort(arr, function(a, b) return a[2] > b[2] end)
      for i = 1, 25 do if arr[i] then print("PROF", arr[i][1], arr[i][2]) end end
    else GAME_INIT(nil) end
  end)
end

local function stepGeneration()
  sliceStart = os.clock()
  local ok, err = coroutine.resume(genCo)
  if not ok then
    errMsg = "生成资源失败：" .. tostring(err)
    log(errMsg)
    if debug and debug.traceback then log(debug.traceback(genCo)) end
    phase = "error"
    return
  end
  if coroutine.status(genCo) == "dead" then
    genCo = nil
    packList = GAME_PACKLIST(nil)
    packI = 0
    do local area, opq, big = 0, 0, 0
      for i = 1, __LEN(packList) do local c = packList[i]; if c and c.px then area = area + c.width * c.height; local n = 0; for _ in pairs(c.px) do n = n + 1 end; opq = opq + n; if c.width > 600 then big = big + c.width*c.height end end end
      log(string.format("[Load] canvas area %.1fM px, opaque %.1fM px, big %.1fM, lua mem %d MB", area/1e6, opq/1e6, big/1e6, math.floor(collectgarbage("count")/1024))) end
    phase = "pack"
    log("[Load] packing " .. __LEN(packList) .. " canvases")
  end
end

local function stepPack()
  local t0 = os.clock()
  local n = __LEN(packList)
  while packI < n and os.clock() - t0 < SLICE do
    packI = packI + 1
    Atlas.pack({ packList[packI] })
  end
  loadP = 0.85 + 0.1 * (packI / math.max(1, n))
  loadLabel = "上传贴图"
  if packI >= n then
    Atlas.finishLoading()
    -- big one-page canvases are never re-derived: free their CPU pixels
    for i = 1, n do
      local c = packList[i]
      if c and c._at and c._at.x == 0 and c._at.pw == c.width and c.width > 600 then c.px = nil end
    end
    packList = nil
    collectgarbage("collect")
    log("[Load] done, atlas pages = " .. Atlas.stats() .. ", lua mem = " .. math.floor(collectgarbage("count") / 1024) .. " MB")
    phase = "run"
  end
end

-- ---------------------------------------------------------------- engine entry
function Start()
  log("=== 终焉壁垒·亡潮 Start ===")
  math.randomseed(os.time())
  vg = nvgCreate(1)
  log("NanoVG context:", vg ~= nil)
  -- 游戏字体：站酷庆科黄油体（按游戏用字裁剪，assets/lbfonts/），缺字回退到引擎自带 MiSans
  local font = nvgCreateFont(vg, "sans", "lbfonts/LastBulwarkFont.ttf")
  local fb = nvgCreateFont(vg, "fallback", "Fonts/MiSans-Regular.ttf")
  log("Font id:", font, "fallback id:", fb)
  if font == nil or font < 0 then
    font = nvgCreateFont(vg, "sans", "Fonts/MiSans-Regular.ttf")
    log("[Font] game font missing, using MiSans:", font)
  elseif nvgAddFallbackFont and fb and fb >= 0 then
    pcall(nvgAddFallbackFont, vg, "sans", "fallback")
  end
  Atlas.init(vg, log)
  screen = ScreenM.new(vg, "sans")
  Text.init(screen)
  _G.ctx = screen
  SubscribeToEvent("Update", "HandleUpdate")
  SubscribeToEvent("NanoVGRender", "HandleNanoVGRender")
  SubscribeToEvent("TouchBegin", "HandleTouchBegin")
  SubscribeToEvent("TouchMove", "HandleTouchMove")
  SubscribeToEvent("TouchEnd", "HandleTouchEnd")
  SubscribeToEvent("MouseButtonDown", "HandleMouseDown")
  SubscribeToEvent("MouseButtonUp", "HandleMouseUp")
  SubscribeToEvent("MouseMove", "HandleMouseMove")
  SubscribeToEvent("MouseWheel", "HandleMouseWheel")
  SubscribeToEvent("KeyDown", "HandleKeyDown")
  phase = "store"
  Store.init(log, function() if phase == "store" then startGeneration() end end)
end

function Stop()
  Store.sync()
  Ga.Flush()
end

function HandleUpdate(eventType, eventData)
  local dt = eventData["TimeStep"]:GetFloat()
  _G.ctx = screen
  elapsed = elapsed + dt
  Store.update(dt)
  Ga.Tick(dt)
  if rewardedAdRequest ~= nil then
    rewardedAdRequest.elapsed = rewardedAdRequest.elapsed + dt
    if rewardedAdRequest.elapsed >= REWARDED_AD_TIMEOUT then
      log("[Ad] request timed out: " .. tostring(rewardedAdRequest.place))
      rewardedAdRequest.finish(false, { success = false, code = -1, msg = "广告响应超时" })
    end
  end
  if phase == "store" and Store._deadline and Store._deadline <= 0 then
    log("[Store] cloud did not answer, continuing offline")
    Store.ready = true
    startGeneration()
  elseif phase == "gen" then stepGeneration()
  elseif phase == "pack" then stepPack() end
  if phase == "run" then
    local ok, err = pcall(GAME_UPDATE_HOOK or function() end, dt)
    if not ok then log("update hook error: " .. tostring(err)) end
  end
  _G.__frameDt = dt
end

local function drawLoading(sw, sh)
  nvgBeginPath(vg); nvgRect(vg, 0, 0, sw, sh); nvgFillColor(vg, nvgRGBA(11, 14, 18, 255)); nvgFill(vg)
  local s = math.min(sw / LW, sh / LH)
  local cx, cy = sw / 2, sh / 2
  nvgFontFace(vg, "sans")
  nvgTextAlign(vg, NVG_ALIGN_CENTER + NVG_ALIGN_MIDDLE)
  nvgFontSize(vg, 56 * s); nvgFillColor(vg, nvgRGBA(192, 96, 46, 255)); nvgText(vg, cx + 4 * s, cy - 56 * s, "终焉壁垒")
  nvgFillColor(vg, nvgRGBA(232, 192, 64, 255)); nvgText(vg, cx, cy - 60 * s, "终焉壁垒")
  nvgFontSize(vg, 22 * s); nvgFillColor(vg, nvgRGBA(142, 240, 74, 255)); nvgText(vg, cx, cy - 10 * s, "亡  潮")
  local bw, bh = 420 * s, 14 * s
  nvgBeginPath(vg); nvgRect(vg, cx - bw / 2 - 3 * s, cy + 30 * s - 3 * s, bw + 6 * s, bh + 6 * s); nvgFillColor(vg, nvgRGBA(5, 8, 10, 255)); nvgFill(vg)
  nvgBeginPath(vg); nvgRect(vg, cx - bw / 2, cy + 30 * s, bw * math.max(0.02, loadP), bh); nvgFillColor(vg, nvgRGBA(70, 224, 232, 255)); nvgFill(vg)
  nvgFontSize(vg, 15 * s); nvgFillColor(vg, nvgRGBA(138, 150, 160, 255))
  nvgText(vg, cx, cy + 66 * s, (errMsg or (loadLabel .. "…  " .. math.floor(loadP * 100) .. "%")))
  if not errMsg then nvgText(vg, cx, cy + 92 * s, "首次进入需要生成全部像素美术，请稍候") end
end

function HandleNanoVGRender(eventType, eventData)
  if not vg then return end
  local sw, sh = layout()
  nvgBeginFrame(vg, sw, sh, 1.0)
  if phase ~= "run" then
    drawLoading(sw, sh)
  else
    _G.ctx = screen
    local dt = _G.__frameDt or 0.016
    _G.__frameDt = 0
    local ok, err = xpcall(GAME_frame, (debug and debug.traceback) or tostring, nil, dt)
    if not ok then
      _G.__errCount = (_G.__errCount or 0) + 1
      if _G.__errCount < 4 then log("frame error: " .. tostring(err)) end
      errMsg = tostring(err)
    end
    nvgResetTransform(vg)
    nvgResetScissor(vg)
  end
  nvgEndFrame(vg)
end

-- ---------------------------------------------------------------- input
local function down(x, y) if phase ~= "run" then return end local lx, ly = toLogical(x, y); GAME_down(nil, lx, ly) end
local function move(x, y) if phase ~= "run" then return end local lx, ly = toLogical(x, y); GAME_move(nil, lx, ly) end
local function up(x, y) if phase ~= "run" then return end local lx, ly = toLogical(x, y); GAME_up(nil, lx, ly) end
local touchActive = false
function HandleTouchBegin(eventType, eventData)
  touchActive = true
  down(eventData["X"]:GetInt(), eventData["Y"]:GetInt())
end
function HandleTouchMove(eventType, eventData) move(eventData["X"]:GetInt(), eventData["Y"]:GetInt()) end
function HandleTouchEnd(eventType, eventData) up(eventData["X"]:GetInt(), eventData["Y"]:GetInt()) end
function HandleMouseDown(eventType, eventData)
  if touchActive then return end
  if eventData["Button"]:GetInt() ~= MOUSEB_LEFT then return end
  pointerDown = true
  local p = input.mousePosition
  down(p.x, p.y)
end
function HandleMouseUp(eventType, eventData)
  if touchActive then return end
  if eventData["Button"]:GetInt() ~= MOUSEB_LEFT then return end
  pointerDown = false
  local p = input.mousePosition
  up(p.x, p.y)
end
function HandleMouseMove(eventType, eventData)
  if touchActive then return end
  local p = input.mousePosition
  move(p.x, p.y)
end
function HandleMouseWheel(eventType, eventData)
  if phase ~= "run" then return end
  GAME_wheel(nil, -eventData["Wheel"]:GetInt() * 40)
end
function HandleKeyDown(eventType, eventData)
  if phase ~= "run" then return end
  local k = eventData["Key"]:GetInt()
  if k == KEY_ESCAPE or (KEY_AC_BACK and k == KEY_AC_BACK) then GAME_key(nil, "escape") end
end
