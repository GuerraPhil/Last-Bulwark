-- pf_bg.lua — native versions of the two full-screen per-pixel fills (road noise, menu sky)
local floor, sqrt, random, max, min = math.floor, math.sqrt, math.random, math.max, math.min
local B = {}

local function c8(v) v = floor(v + 0.5); if v < 0 then return 0 elseif v > 255 then return 255 end return v end

function B.roadNoise(cv, rx, ry, rw, rh)
  rx = floor(rx + 0.5); ry = floor(ry + 0.5); rw = floor(rw + 0.5); rh = floor(rh + 0.5)
  local blobs = {}
  for i = 1, 26 do
    blobs[i] = { x = random() * rw, y = random() * rh, r = 30 + random() * 90, v = random() < 0.5 and -5 or 4 }
  end
  local px, W, Hh = cv.px, cv.width, cv.height
  local row = {}
  for y = 0, rh - 1 do
    for x = 0, rw - 1 do row[x] = 54 + (random() * 10 - 5) end
    for _, bb in ipairs(blobs) do
      local dy = (y - bb.y) / (bb.r * 0.6)
      local q = 1 - dy * dy
      if q > 0 then
        local half = bb.r * sqrt(q)
        local x0, x1 = max(0, floor(bb.x - half)), min(rw - 1, floor(bb.x + half) + 1)
        for x = x0, x1 do
          local dx = (x - bb.x) / bb.r
          local dd = dx * dx + dy * dy
          if dd < 1 then row[x] = row[x] + bb.v * (1 - dd) end
        end
      end
    end
    local Y = ry + y
    if Y >= 0 and Y < Hh then
      local base = Y * W + 1
      for x = 0, rw - 1 do
        local v = row[x]
        if random() < 0.03 then v = v - 14 end
        if random() < 0.01 then v = v + 16 end
        local X = rx + x
        if X >= 0 and X < W then
          px[base + X] = 0xFF000000 | (c8(v) << 16) | (c8(v + 2) << 8) | c8(v + 6)
        end
      end
    end
  end
end

function B.menuSky(cv, WF, HF, hz)
  local st = { { 12, 9, 24 }, { 20, 13, 34 }, { 36, 17, 42 }, { 70, 26, 42 }, { 118, 42, 38 }, { 172, 74, 38 }, { 212, 118, 50 } }
  local n = #st
  local px, W = cv.px, cv.width
  for y = 0, HF - 1 do
    local base = y * W + 1
    if y < hz then
      for x = 0, WF - 1 do
        local t = y / hz * (n - 1) + (random() - 0.5) * 0.4
        if t < 0 then t = 0 elseif t > n - 1.001 then t = n - 1.001 end
        local i = floor(t)
        local fr = t - i
        local a, b = st[i + 1], st[i + 2]
        px[base + x] = 0xFF000000 | (c8(a[1] + (b[1] - a[1]) * fr) << 16) | (c8(a[2] + (b[2] - a[2]) * fr) << 8) | c8(a[3] + (b[3] - a[3]) * fr)
      end
    else
      local t = (y - hz) / (HF - hz)
      for x = 0, WF - 1 do
        local v = 28 - t * 14 + (random() * 6 - 3)
        px[base + x] = 0xFF000000 | (c8(v + 8) << 16) | (c8(v) << 8) | c8(v - 2)
      end
    end
  end
end

return B
