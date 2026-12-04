-- pf_atlas.lua — packs raster canvases into texture pages and uploads them for NanoVG.
-- Upload path: Image (SetPixelInt) -> Texture2D:SetData -> nvgCreateVideo(vg, texture).
local Atlas = {}
local PAGE = 2048
local PAD = 2
local BIG = 600          -- canvases larger than this get their own texture
local pages = {}
local cur = nil
local vg = nil
local order = nil        -- "abgr" (R in low byte, Urho default) or "argb"
local dirty = {}
local log = print

function Atlas.init(nvgCtx, logger)
  vg = nvgCtx
  log = logger or print
end

-- detect channel order of Image:SetPixelInt once
local function detectOrder()
  if order then return order end
  local ok, res = pcall(function()
    local img = Image:new()
    img:SetSize(1, 1, 4)
    img:SetPixelInt(0, 0, 0xFF0000FF)
    local c = img:GetPixel(0, 0)
    return c.r > 0.5 and "abgr" or "argb"
  end)
  order = ok and res or "abgr"
  log("[Atlas] SetPixelInt channel order = " .. order .. (ok and "" or " (detect failed: " .. tostring(res) .. ")"))
  return order
end

local function newPage(w, h)
  local p = { w = w, h = h, x = PAD, y = PAD, rowH = 0, img = nil, tex = nil, handle = nil, items = {} }
  local img = Image:new()
  img:SetSize(w, h, 4)
  img:Clear(Color(0, 0, 0, 0))
  p.img = img
  pages[#pages + 1] = p
  return p
end

local function bbox(c)
  local W, px = c.width, c.px
  local x0, y0, x1, y1 = c.width, c.height, -1, -1
  for k, v in pairs(px) do
    if v ~= 0 then
      local i = k - 1
      local y = i // W
      local x = i - y * W
      if x < x0 then x0 = x end
      if x > x1 then x1 = x end
      if y < y0 then y0 = y end
      if y > y1 then y1 = y end
    end
  end
  if x1 < x0 then return 0, 0, 1, 1 end
  return x0, y0, x1 - x0 + 1, y1 - y0 + 1
end

local function writePixels(p, c, ox, oy)
  local img, px, W = p.img, c.px, c.width
  local abgr = detectOrder() == "abgr"
  local set = img.SetPixelInt
  for k, v in pairs(px) do
    if v ~= 0 then
      local i = k - 1
      local y = i // W
      local x = i - y * W
      if abgr then
        v = (v & 0xFF00FF00) | ((v >> 16) & 0xFF) | ((v & 0xFF) << 16)
      end
      set(img, ox + x, oy + y, v)
    end
  end
end

local function upload(p)
  if not p.tex then
    local tex = Texture2D:new()
    pcall(function() tex:SetNumLevels(1) end)
    pcall(function() tex.filterMode = FILTER_NEAREST end)
    tex:SetData(p.img, true)
    pcall(function() tex.filterMode = FILTER_NEAREST end)
    p.tex = tex
    local h
    if nvgCreateVideo then h = nvgCreateVideo(vg, tex) end
    if not h or h <= 0 then
      -- fallback: write PNG into the user dir and load it as a NanoVG image
      local name = "pf_page_" .. tostring(#pages) .. "_" .. tostring(os.time()) .. ".png"
      p.img:SavePNG(name)
      h = nvgCreateImage(vg, name, NVG_IMAGE_NEAREST or 0)
      log("[Atlas] nvgCreateVideo unavailable/failed, fallback image " .. name .. " handle=" .. tostring(h))
    end
    p.handle = h
  else
    p.tex:SetData(p.img, true)
  end
  dirty[p] = nil
end

local function place(c)
  local tx, ty, w, h = bbox(c)
  if w > BIG or h > BIG then
    local p = newPage(w, h)
    writePixels(p, c, -tx, -ty)
    c._at = { page = p, x = 0, y = 0, pw = w, ph = h, tx = tx, ty = ty, tw = w, th = h }
    dirty[p] = true
    return
  end
  if not cur or cur.x + w + PAD > cur.w then
    if cur then cur.x = PAD; cur.y = cur.y + cur.rowH + PAD; cur.rowH = 0 end
  end
  if not cur or cur.y + h + PAD > cur.h then
    cur = newPage(PAGE, PAGE)
  end
  local x, y = cur.x, cur.y
  cur.x = cur.x + w + PAD
  if h > cur.rowH then cur.rowH = h end
  writePixels(cur, c, x - tx, y - ty)
  c._at = { page = cur, x = x, y = y, pw = cur.w, ph = cur.h, tx = tx, ty = ty, tw = w, th = h }
  dirty[cur] = true
end

-- place now and drop CPU pixels (canvas must not be read again)
function Atlas.seal(c)
  if not c or not c.px then return end
  if not c._at then place(c) end
  c.px = nil
end

-- after loading: upload everything and release the CPU copies of full pages
function Atlas.finishLoading()
  for p in pairs(dirty) do upload(p) end
  for _, p in ipairs(pages) do p.img = nil; p.sealed = true end
  cur = nil
end

-- pack a list of canvases (used after loading); calls tick() between items
function Atlas.pack(list, tick)
  for i = 1, #list do
    local c = list[i]
    if c and c.px and not c._at then place(c) end
    if tick then tick(i / #list) end
  end
end

-- returns {handle,x,y,pw,ph} for drawing, uploading dirty pages on demand
function Atlas.ensure(c)
  local at = c._at
  if not at then
    if not c.px then return nil end
    if cur and cur.sealed then cur = nil end
    place(c)
    at = c._at
  end
  local p = at.page
  if dirty[p] and p.img then upload(p) end
  if not p.handle then return nil end
  at.handle = p.handle
  return at
end

function Atlas.flush()
  for p in pairs(dirty) do upload(p) end
end

function Atlas.stats()
  return #pages
end

return Atlas
