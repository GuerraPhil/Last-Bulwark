-- pf_text.lua — text wrapping and simple rich text (<b>…</b>) for the canvas UI
local T = {}
local screen = nil
function T.init(scr) screen = scr end

-- split into tokens: runs of ASCII word chars stay together, every other UTF-8 char is its own token
local function tokens(s)
  local out = {}
  for _, cp in utf8.codes(s) do
    local ch = utf8.char(cp)
    local n = #out
    local isWord = cp < 128 and ch:match("[%w%p]") ~= nil and ch ~= " "
    if isWord and n > 0 and out[n].w then out[n].t = out[n].t .. ch
    else out[n + 1] = { t = ch, w = isWord } end
  end
  return out
end

function T.wrap(s, size, maxW)
  local lines = {}
  if s == nil then return lines end
  s = tostring(s)
  for para in (s .. "\n"):gmatch("(.-)\n") do
    local line, lw = "", 0
    for _, tk in ipairs(tokens(para)) do
      local tw = screen:textWidth(tk.t, size)
      if lw + tw > maxW and line ~= "" then
        lines[#lines + 1] = line
        if tk.t == " " then line, lw = "", 0 else line, lw = tk.t, tw end
      else
        line = line .. tk.t; lw = lw + tw
      end
    end
    lines[#lines + 1] = line
  end
  return lines
end

function T.parseRich(s, col, bcol)
  local segs = {}
  s = tostring(s)
  local pos = 1
  while true do
    local a, b = s:find("<b>", pos, true)
    if not a then
      if pos <= #s then segs[#segs + 1] = { s:sub(pos), col } end
      break
    end
    if a > pos then segs[#segs + 1] = { s:sub(pos, a - 1), col } end
    local c, d = s:find("</b>", b + 1, true)
    if not c then segs[#segs + 1] = { s:sub(b + 1), bcol }; break end
    segs[#segs + 1] = { s:sub(b + 1, c - 1), bcol }
    pos = d + 1
  end
  return segs
end

function T.richWidth(ctx, segs, size)
  local w = 0
  for _, sg in ipairs(segs) do w = w + screen:textWidth(sg[1], size) end
  return w
end

-- draws wrapped multi-colour text, returns used height
function T.drawRich(ctx, segs, x, y, maxW, size, lh)
  local cx, cy = x, y
  local lines = 1
  local vg = screen.vg
  for _, sg in ipairs(segs) do
    local col = sg[2]
    for _, tk in ipairs(tokens(sg[1])) do
      local tw = screen:textWidth(tk.t, size)
      if cx + tw > x + maxW and cx > x then cx = x; cy = cy + lh; lines = lines + 1 end
      ctx.font = size .. "px sans"; ctx.textAlign = "left"; ctx.textBaseline = "middle"; ctx.fillStyle = col
      ctx:fillText(tk.t, cx, cy + lh / 2)
      cx = cx + tw
    end
  end
  return lines * lh
end

return T
