-- pf_color.lua — CSS colour strings -> packed ARGB integer + alpha (cached)
local floor = math.floor
local cache = {}
local C = {}

local function clamp255(v) v = floor(v + 0.5); if v < 0 then return 0 elseif v > 255 then return 255 end return v end

-- returns r,g,b (0-255 ints), a (0..1 float)
function C.parse(s)
  local e = cache[s]
  if e then return e[1], e[2], e[3], e[4] end
  local r, g, b, a = 0, 0, 0, 1
  if type(s) == "string" then
    local c1 = s:sub(1, 1)
    if c1 == "#" then
      local h = s:sub(2)
      if #h == 3 then
        r = tonumber(h:sub(1, 1), 16) * 17; g = tonumber(h:sub(2, 2), 16) * 17; b = tonumber(h:sub(3, 3), 16) * 17
      elseif #h >= 6 then
        r = tonumber(h:sub(1, 2), 16); g = tonumber(h:sub(3, 4), 16); b = tonumber(h:sub(5, 6), 16)
        if #h == 8 then a = tonumber(h:sub(7, 8), 16) / 255 end
      end
    else
      local inner = s:match("%((.-)%)")
      if inner then
        local vals = {}
        for v in inner:gmatch("[^,%s]+") do vals[#vals + 1] = tonumber(v) end
        r = clamp255(vals[1] or 0); g = clamp255(vals[2] or 0); b = clamp255(vals[3] or 0)
        if vals[4] then a = vals[4] end
      end
    end
  end
  cache[s] = { r, g, b, a }
  return r, g, b, a
end

function C.pack(r, g, b, a255) return ((a255 << 24) | (r << 16) | (g << 8) | b) end

return C
