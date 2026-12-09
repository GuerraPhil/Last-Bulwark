-- pf_raster.lua — software Canvas2D subset used for procedural pixel art.
-- Pixels are packed ARGB integers in a flat 1-based table; nil/0 = fully transparent.
local Color = require("pf_color")
local floor, ceil, min, max, sqrt = math.floor, math.ceil, math.min, math.max, math.sqrt
local parse = Color.parse

local Canvas = {}
Canvas.__index = Canvas
local nextId = 0

local function newCanvas(w, h)
  w = floor(w + 0.5); h = floor(h + 0.5)
  if w < 1 then w = 1 end
  if h < 1 then h = 1 end
  nextId = nextId + 1
  return setmetatable({
    width = w, height = h, px = {}, id = nextId,
    fillStyle = "#000", strokeStyle = "#000", globalAlpha = 1, globalCompositeOperation = "source-over",
    imageSmoothingEnabled = false, lineWidth = 1,
    _a = 1, _d = 1, _e = 0, _f = 0, _stack = {}, _clip = nil, _path = nil,
  }, Canvas)
end

function Canvas:getContext() return self end
function Canvas:drawImageFlip(img, x, y, w, h) self:save(); self:translate(x + w, 0); self:scale(-1, 1); self:drawImage(img, 0, y, w, h); self:restore() end

-- ---------- state ----------
function Canvas:save()
  local s = self._stack
  s[#s + 1] = { self._a, self._d, self._e, self._f, self.globalAlpha, self.globalCompositeOperation, self._clip, self.fillStyle }
end
function Canvas:restore()
  local s = self._stack
  local t = s[#s]
  if not t then return end
  s[#s] = nil
  self._a, self._d, self._e, self._f, self.globalAlpha, self.globalCompositeOperation, self._clip, self.fillStyle =
    t[1], t[2], t[3], t[4], t[5], t[6], t[7], t[8]
end
function Canvas:translate(x, y) self._e = self._e + self._a * x; self._f = self._f + self._d * y end
function Canvas:scale(sx, sy) self._a = self._a * sx; self._d = self._d * sy end
function Canvas:setTransform(a, b, c, d, e, f) self._a, self._d, self._e, self._f = a, d, e, f end
function Canvas:beginPath() self._path = {} end
function Canvas:rect(x, y, w, h)
  self._path = self._path or {}
  local p = self._path
  p[#p + 1] = { "rect", x, y, w, h }
end
function Canvas:arc(cx, cy, r)
  self._path = self._path or {}
  local p = self._path
  p[#p + 1] = { "arc", cx, cy, r }
end
function Canvas:moveTo() end
function Canvas:lineTo() end
function Canvas:closePath() end
function Canvas:stroke() end
function Canvas:clip()
  local p = self._path and self._path[1]
  if not p or p[1] ~= "rect" then return end
  local a, d, e, f = self._a, self._d, self._e, self._f
  local x0, x1 = a * p[2] + e, a * (p[2] + p[4]) + e
  local y0, y1 = d * p[3] + f, d * (p[3] + p[5]) + f
  if x0 > x1 then x0, x1 = x1, x0 end
  if y0 > y1 then y0, y1 = y1, y0 end
  local c = self._clip
  if c then x0 = max(x0, c[1]); y0 = max(y0, c[2]); x1 = min(x1, c[3]); y1 = min(y1, c[4]) end
  self._clip = { x0, y0, x1, y1 }
end

-- ---------- pixel blending ----------
-- returns pixel span [ix0, ix1) x [iy0, iy1) for a device-space rectangle
local function span(self, X0, Y0, X1, Y1)
  if X0 > X1 then X0, X1 = X1, X0 end
  if Y0 > Y1 then Y0, Y1 = Y1, Y0 end
  local c = self._clip
  if c then X0 = max(X0, c[1]); Y0 = max(Y0, c[2]); X1 = min(X1, c[3]); Y1 = min(Y1, c[4]) end
  local ix0, iy0 = ceil(X0 - 0.5), ceil(Y0 - 0.5)
  local ix1, iy1 = ceil(X1 - 0.5), ceil(Y1 - 0.5)
  if ix0 < 0 then ix0 = 0 end
  if iy0 < 0 then iy0 = 0 end
  if ix1 > self.width then ix1 = self.width end
  if iy1 > self.height then iy1 = self.height end
  return ix0, iy0, ix1, iy1
end

local function blendOver(dst, sr, sg, sb, sa)
  -- sa in 0..1, dst packed
  if dst == nil or dst == 0 then
    local a = floor(sa * 255 + 0.5)
    if a <= 0 then return 0 end
    return (a << 24) | (sr << 16) | (sg << 8) | sb
  end
  local da = ((dst >> 24) & 255) / 255
  local oa = sa + da * (1 - sa)
  if oa <= 0 then return 0 end
  local k = da * (1 - sa)
  local dr, dg, db = (dst >> 16) & 255, (dst >> 8) & 255, dst & 255
  local r = floor((sr * sa + dr * k) / oa + 0.5)
  local g = floor((sg * sa + dg * k) / oa + 0.5)
  local b = floor((sb * sa + db * k) / oa + 0.5)
  return (floor(oa * 255 + 0.5) << 24) | (r << 16) | (g << 8) | b
end
Canvas._blendOver = blendOver

local function fillSpan(self, ix0, iy0, ix1, iy1, r, g, b, a)
  if ix1 <= ix0 or iy1 <= iy0 then return end
  local px, W = self.px, self.width
  local op = self.globalCompositeOperation
  if op == "destination-out" then
    for y = iy0, iy1 - 1 do
      local row = y * W + 1
      for x = ix0, ix1 - 1 do
        local i = row + x
        local d = px[i]
        if d and d ~= 0 then
          if a >= 1 then px[i] = nil
          else
            local na = floor(((d >> 24) & 255) * (1 - a) + 0.5)
            px[i] = na > 0 and ((na << 24) | (d & 0xFFFFFF)) or nil
          end
        end
      end
    end
    return
  end
  if op == "source-in" then
    for y = iy0, iy1 - 1 do
      local row = y * W + 1
      for x = ix0, ix1 - 1 do
        local i = row + x
        local d = px[i]
        if d and d ~= 0 then
          local na = floor(((d >> 24) & 255) * a + 0.5)
          px[i] = na > 0 and ((na << 24) | (r << 16) | (g << 8) | b) or nil
        end
      end
    end
    return
  end
  if a >= 0.999 then
    local v = 0xFF000000 | (r << 16) | (g << 8) | b
    for y = iy0, iy1 - 1 do
      local row = y * W + 1
      for x = ix0, ix1 - 1 do px[row + x] = v end
    end
  elseif a > 0 then
    for y = iy0, iy1 - 1 do
      local row = y * W + 1
      for x = ix0, ix1 - 1 do
        local i = row + x
        local v = blendOver(px[i], r, g, b, a)
        px[i] = v ~= 0 and v or nil
      end
    end
  end
end

-- gradient objects (radial only, as used by the vignette)
local Grad = {}
Grad.__index = Grad
function Grad:addColorStop(t, col)
  local r, g, b, a = parse(col)
  self.stops[#self.stops + 1] = { t, r, g, b, a }
  table.sort(self.stops, function(p, q) return p[1] < q[1] end)
end
local function gradAt(gr, x, y)
  local dx, dy = x - gr.x1, y - gr.y1
  local d = sqrt(dx * dx + dy * dy)
  local t = (d - gr.r0) / (gr.r1 - gr.r0)
  local st = gr.stops
  if t <= st[1][1] then local s = st[1]; return s[2], s[3], s[4], s[5] end
  for i = 2, #st do
    local s1 = st[i]
    if t <= s1[1] then
      local s0 = st[i - 1]
      local k = (t - s0[1]) / max(1e-9, s1[1] - s0[1])
      return floor(s0[2] + (s1[2] - s0[2]) * k), floor(s0[3] + (s1[3] - s0[3]) * k), floor(s0[4] + (s1[4] - s0[4]) * k), s0[5] + (s1[5] - s0[5]) * k
    end
  end
  local s = st[#st]
  return s[2], s[3], s[4], s[5]
end
function Canvas:createRadialGradient(x0, y0, r0, x1, y1, r1)
  return setmetatable({ x0 = x0, y0 = y0, r0 = r0, x1 = x1, y1 = y1, r1 = r1, stops = {} }, Grad)
end

function Canvas:fillRect(x, y, w, h)
  local a, d, e, f = self._a, self._d, self._e, self._f
  local ix0, iy0, ix1, iy1 = span(self, a * x + e, d * y + f, a * (x + w) + e, d * (y + h) + f)
  local fs = self.fillStyle
  if type(fs) == "table" then
    local ga, px, W = self.globalAlpha, self.px, self.width
    for yy = iy0, iy1 - 1 do
      for xx = ix0, ix1 - 1 do
        local r, g, b, al = gradAt(fs, xx + 0.5, yy + 0.5)
        al = al * ga
        if al > 0 then
          local i = yy * W + xx + 1
          local v = blendOver(px[i], r, g, b, al)
          px[i] = v ~= 0 and v or nil
        end
      end
    end
    return
  end
  local r, g, b, al = parse(fs)
  fillSpan(self, ix0, iy0, ix1, iy1, r, g, b, al * self.globalAlpha)
end

function Canvas:clearRect(x, y, w, h)
  local a, d, e, f = self._a, self._d, self._e, self._f
  local ix0, iy0, ix1, iy1 = span(self, a * x + e, d * y + f, a * (x + w) + e, d * (y + h) + f)
  local px, W = self.px, self.width
  for yy = iy0, iy1 - 1 do for xx = ix0, ix1 - 1 do px[yy * W + xx + 1] = nil end end
end

function Canvas:fill()
  local p = self._path
  if not p then return end
  local r, g, b, al = parse(self.fillStyle)
  al = al * self.globalAlpha
  local A, D, E, F = self._a, self._d, self._e, self._f
  for _, s in ipairs(p) do
    if s[1] == "rect" then
      local ix0, iy0, ix1, iy1 = span(self, A * s[2] + E, D * s[3] + F, A * (s[2] + s[4]) + E, D * (s[3] + s[5]) + F)
      fillSpan(self, ix0, iy0, ix1, iy1, r, g, b, al)
    elseif s[1] == "arc" then
      local cx, cy, rr = A * s[2] + E, D * s[3] + F, math.abs(A * s[4])
      for yy = max(0, floor(cy - rr)), min(self.height - 1, ceil(cy + rr)) do
        local dy = yy + 0.5 - cy
        local w = rr * rr - dy * dy
        if w >= 0 then
          w = sqrt(w)
          local ix0, iy0, ix1, iy1 = span(self, cx - w, yy, cx + w, yy + 1)
          fillSpan(self, ix0, iy0, ix1, iy1, r, g, b, al)
        end
      end
    end
  end
end

-- drawImage(src, dx, dy [, dw, dh])
function Canvas:drawImage(src, dx, dy, dw, dh)
  if not src or not src.px then return end
  local sw, sh = src.width, src.height
  dw = dw or sw; dh = dh or sh
  local A, D, E, F = self._a, self._d, self._e, self._f
  local X0, Y0, X1, Y1 = A * dx + E, D * dy + F, A * (dx + dw) + E, D * (dy + dh) + F
  local flipX, flipY = X1 < X0, Y1 < Y0
  local ix0, iy0, ix1, iy1 = span(self, X0, Y0, X1, Y1)
  if ix1 <= ix0 or iy1 <= iy0 then return end
  local L, T = min(X0, X1), min(Y0, Y1)
  local kx, ky = sw / math.abs(X1 - X0), sh / math.abs(Y1 - Y0)
  local spx, dpx, DW = src.px, self.px, self.width
  local ga = self.globalAlpha
  local op = self.globalCompositeOperation
  local fast = ga >= 0.999 and op == "source-over"
  for y = iy0, iy1 - 1 do
    local sy = floor((y + 0.5 - T) * ky)
    if flipY then sy = sh - 1 - sy end
    if sy >= 0 and sy < sh then
      local srow, drow = sy * sw + 1, y * DW + 1
      for x = ix0, ix1 - 1 do
        local sx = floor((x + 0.5 - L) * kx)
        if flipX then sx = sw - 1 - sx end
        if sx >= 0 and sx < sw then
          local s = spx[srow + sx]
          if s and s ~= 0 then
            local sa = (s >> 24) & 255
            local i = drow + x
            if fast and sa == 255 then dpx[i] = s
            else
              local v = blendOver(dpx[i], (s >> 16) & 255, (s >> 8) & 255, s & 255, sa / 255 * ga)
              dpx[i] = v ~= 0 and v or nil
            end
          end
        end
      end
    end
  end
end

-- ImageData compatibility (small canvases only): data is a 1-based RGBA array
function Canvas:getImageData(x, y, w, h)
  local data, px, W = {}, self.px, self.width
  local n = 0
  for yy = y, y + h - 1 do
    for xx = x, x + w - 1 do
      local v = (xx >= 0 and yy >= 0 and xx < W and yy < self.height) and px[yy * W + xx + 1] or 0
      data[n + 1] = (v >> 16) & 255; data[n + 2] = (v >> 8) & 255; data[n + 3] = v & 255; data[n + 4] = (v >> 24) & 255
      n = n + 4
    end
  end
  return { width = w, height = h, data = data }
end
function Canvas:createImageData(w, h)
  local data = {}
  for i = 1, w * h * 4 do data[i] = 0 end
  return { width = w, height = h, data = data }
end
function Canvas:putImageData(id, x, y)
  local d, px, W = id.data, self.px, self.width
  local n = 0
  for yy = y, y + id.height - 1 do
    for xx = x, x + id.width - 1 do
      local a = floor(d[n + 4] or 0)
      if xx >= 0 and yy >= 0 and xx < W and yy < self.height then
        local i = yy * W + xx + 1
        if a > 0 then
          px[i] = (a << 24) | ((floor(d[n + 1]) & 255) << 16) | ((floor(d[n + 2]) & 255) << 8) | (floor(d[n + 3]) & 255)
        else px[i] = nil end
      end
      n = n + 4
    end
  end
end

-- direct pixel write (packed or rgb)
function Canvas:setRGB(x, y, r, g, b)
  self.px[y * self.width + x + 1] = 0xFF000000 | ((floor(r) & 255) << 16) | ((floor(g) & 255) << 8) | (floor(b) & 255)
end

return { new = newCanvas, Canvas = Canvas, blendOver = blendOver }
