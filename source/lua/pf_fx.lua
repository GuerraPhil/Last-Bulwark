-- pf_fx.lua — native pixel effects (outline / EPX / bevel / tint / trim) on pf_raster canvases
local Raster = require("pf_raster")
local floor = math.floor
local FX = {}
local OL = 0xFF090B0E -- rgb(9,11,14)

-- outline(c, n=2, th=1): transparent pixels next to pixels with alpha >= th become dark
function FX.outline(c, n, th)
  if not c.px then return end
  n = n or 2; th = th or 1
  local W, H, px = c.width, c.height, c.px
  local last = W * H
  for pass = 0, n - 1 do
    local t = pass > 0 and 1 or th
    local add, na, mark = {}, 0, {}
    for k, v in pairs(px) do
      if ((v >> 24) & 255) >= t then
        local i = k - 1
        local y = i // W
        local x = i - y * W
        -- left, right, up, down
        if x > 0 then local q = k - 1; local u = px[q]; if (not u or ((u >> 24) & 255) < t) and not mark[q] then mark[q] = true; na = na + 1; add[na] = q end end
        if x < W - 1 then local q = k + 1; local u = px[q]; if (not u or ((u >> 24) & 255) < t) and not mark[q] then mark[q] = true; na = na + 1; add[na] = q end end
        if y > 0 then local q = k - W; local u = px[q]; if (not u or ((u >> 24) & 255) < t) and not mark[q] then mark[q] = true; na = na + 1; add[na] = q end end
        if y < H - 1 then local q = k + W; local u = px[q]; if (not u or ((u >> 24) & 255) < t) and not mark[q] then mark[q] = true; na = na + 1; add[na] = q end end
      end
    end
    for j = 1, na do px[add[j]] = OL end
  end
end

-- EPX 2x smooth upscale; returns new canvas
function FX.epx(src)
  if not src.px then local o = Raster.new(src.width * 2, src.height * 2); o.r = src.r; return o end
  local w, h, s = src.width, src.height, src.px
  local o = Raster.new(w * 2, h * 2)
  local D, W2 = o.px, w * 2
  local function at(x, y) if x < 0 or y < 0 or x >= w or y >= h then return 0 end return s[y * w + x + 1] or 0 end
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local P = s[y * w + x + 1] or 0
      local A, B, C, Dn = at(x, y - 1), at(x + 1, y), at(x - 1, y), at(x, y + 1)
      local p1, p2, p3, p4 = P, P, P, P
      if C == A and C ~= Dn and A ~= B then p1 = A end
      if A == B and A ~= C and B ~= Dn then p2 = B end
      if Dn == C and Dn ~= B and C ~= A then p3 = C end
      if B == Dn and B ~= A and Dn ~= C then p4 = Dn end
      local q = (y * 2) * W2 + x * 2 + 1
      if p1 ~= 0 then D[q] = p1 end
      if p2 ~= 0 then D[q + 1] = p2 end
      if p3 ~= 0 then D[q + W2] = p3 end
      if p4 ~= 0 then D[q + W2 + 1] = p4 end
    end
  end
  o.r = src.r
  return o
end

-- bevel: highlight top/right edges, shade bottom/left, sparse texture
function FX.bevel(c)
  if not c.px then return c end
  local W, H, px = c.width, c.height, c.px
  local s = {}
  for k, v in pairs(px) do s[k] = v end
  local function isOl(v)
    if not v then return true end
    local a = (v >> 24) & 255
    if a < 200 then return true end
    return ((v >> 16) & 255) < 24 and ((v >> 8) & 255) < 26 and (v & 255) < 30
  end
  local function diff(v, u)
    if isOl(u) then return true end
    local d = math.abs(((v >> 16) & 255) - ((u >> 16) & 255)) + math.abs(((v >> 8) & 255) - ((u >> 8) & 255)) + math.abs((v & 255) - (u & 255))
    return d > 36
  end
  local abs = math.abs
  for i, v in pairs(s) do
    if not isOl(v) then
      local i0 = i - 1
      local yy = i0 // W
      local xx = i0 - yy * W
      do
        local up = diff(v, yy > 0 and s[i - W] or nil)
        local dn = diff(v, yy < H - 1 and s[i + W] or nil)
        local lf = diff(v, xx > 0 and s[i - 1] or nil)
        local rt = diff(v, xx < W - 1 and s[i + 1] or nil)
        local mul, add = 1, 0
        if up then add = 0.2 elseif rt then add = 0.1 end
        if dn then mul = 0.74; add = 0 elseif lf and not up then mul = 0.86 end
        if not up and not dn and not lf and not rt then
          local hs = ((xx * 73856093) ~ (yy * 19349663)) & 0xFFFFFFFF
          if hs % 19 == 0 then mul = 0.9 elseif hs % 31 == 0 then add = 0.08 end
        end
        if mul ~= 1 or add ~= 0 then
          local r, g, b = (v >> 16) & 255, (v >> 8) & 255, v & 255
          r = r * mul; r = floor(r + (255 - r) * add + 0.5)
          g = g * mul; g = floor(g + (255 - g) * add + 0.5)
          b = b * mul; b = floor(b + (255 - b) * add + 0.5)
          if r > 255 then r = 255 end
          if g > 255 then g = 255 end
          if b > 255 then b = 255 end
          px[i] = (v & 0xFF000000) | (r << 16) | (g << 8) | b
        end
      end
    end
  end
  return c
end

-- tint: copy with every pixel recoloured, alpha kept
function FX.tint(c, r, g, b)
  if not c.px then local o = Raster.new(c.width, c.height); o.r = c.r; return o end
  local o = Raster.new(c.width, c.height)
  local d, s = o.px, c.px
  local rgb = (r << 16) | (g << 8) | b
  for k, v in pairs(s) do if v ~= 0 then d[k] = (v & 0xFF000000) | rgb end end
  o.r = c.r
  return o
end

-- trim transparent borders
function FX.trim(c)
  if not c.px then return c end
  local W, H, px = c.width, c.height, c.px
  local x0, y0, x1, y1 = W, H, -1, -1
  for k, v in pairs(px) do
    if v ~= 0 and ((v >> 24) & 255) > 0 then
      local i = k - 1
      local y = i // W
      local x = i - y * W
      if x < x0 then x0 = x end
      if x > x1 then x1 = x end
      if y < y0 then y0 = y end
      if y > y1 then y1 = y end
    end
  end
  if x1 < x0 then return c end
  local o = Raster.new(x1 - x0 + 1, y1 - y0 + 1)
  local ow = o.width
  for k, v in pairs(px) do
    local i = k - 1
    local y = i // W
    local x = i - y * W
    o.px[(y - y0) * ow + (x - x0) + 1] = v
  end
  o.r = c.r
  return o
end

-- downs(c, a, b): area-weighted majority downscale by b/a (e.g. 4->3); dark outline pixels weighted up
function FX.downs(src, a, b)
  local w, h = src.width, src.height
  local W2, H2 = math.ceil(w * b / a), math.ceil(h * b / a)
  local o = Raster.new(W2, H2)
  o.r = (src.r or 1) * b / a
  if not src.px then return o end
  local s, D = src.px, o.px
  local f = a / b
  for oy = 0, H2 - 1 do
    local y0, y1 = oy * f, (oy + 1) * f
    for ox = 0, W2 - 1 do
      local x0, x1 = ox * f, (ox + 1) * f
      local keys, ws, nk = {}, {}, 0
      for iy = floor(y0), math.min(h - 1, math.ceil(y1) - 1) do
        local wy = math.min(y1, iy + 1) - math.max(y0, iy)
        if wy > 0 then
          for ix = floor(x0), math.min(w - 1, math.ceil(x1) - 1) do
            local wx = math.min(x1, ix + 1) - math.max(x0, ix)
            if wx > 0 then
              local v = s[iy * w + ix + 1] or 0
              local wt = wx * wy
              if v ~= 0 then
                local r, g, bb = (v >> 16) & 255, (v >> 8) & 255, v & 255
                if r + g + bb < 120 then wt = wt * 1.2 end
              end
              local j = nil
              for q = 1, nk do if keys[q] == v then j = q break end end
              if j then ws[j] = ws[j] + wt else nk = nk + 1; keys[nk] = v; ws[nk] = wt end
            end
          end
        end
      end
      local best, bw, bl = 0, -1, 1e9
      for q = 1, nk do
        local v = keys[q]
        local l = v == 0 and 999 or (((v >> 16) & 255) + ((v >> 8) & 255) + (v & 255))
        if ws[q] > bw + 1e-6 or (math.abs(ws[q] - bw) <= 1e-6 and l < bl) then best, bw, bl = v, ws[q], l end
      end
      if best ~= 0 then D[oy * W2 + ox + 1] = best end
    end
  end
  return o
end

-- inner(c, T): 内部轮廓——相邻色块亮度差大于 T 时，把较暗一侧的像素压暗成轮廓线（忽略 1 像素的小斑点）
-- maskBy(c, m)：把 c 中在 m 里透明的像素清掉（让内部描边不改变外部剪影）
function FX.maskBy(c, m)
  if not c.px then return c end
  local mp = m.px or {}
  for k, v in pairs(c.px) do local u = mp[k]; if not u or u == 0 or (u >> 24) == 0 then c.px[k] = nil end end
  return c
end
function FX.inner(c, T)
  if not c.px then return c end
  local w, h, s = c.width, c.height, c.px
  local function L(v) return (((v >> 16) & 255) + ((v >> 8) & 255) + (v & 255)) / 3 end
  local function at(x, y) if x < 0 or y < 0 or x >= w or y >= h then return 0 end return s[y * w + x + 1] or 0 end
  local function solid(x, y, v)
    local n, lv = 0, L(v)
    for _, d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do local u = at(x + d[1], y + d[2]); if u ~= 0 and math.abs(L(u) - lv) < 18 then n = n + 1 end end
    return n >= 2
  end
  local mark = {}
  for k, v in pairs(s) do
    if v ~= 0 and (v >> 24) > 128 then
      local i = k - 1; local x, y = i % w, i // w; local lp = L(v)
      if lp > 26 then
        for _, d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
          local u = at(x + d[1], y + d[2])
          if u ~= 0 and L(u) - lp > T and solid(x + d[1], y + d[2], u) and solid(x, y, v) then mark[k] = true; break end
        end
      end
    end
  end
  for k in pairs(mark) do
    local v = s[k]; local r, g, b = (v >> 16) & 255, (v >> 8) & 255, v & 255
    r = (r * 30 + 9 * 70) // 100; g = (g * 30 + 11 * 70) // 100; b = (b * 30 + 14 * 70) // 100
    s[k] = (v & 0xFF000000) | (r << 16) | (g << 8) | b
  end
  return c
end

return FX
