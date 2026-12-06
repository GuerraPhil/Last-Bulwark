-- stubs.lua — fake UrhoX engine API for local testing (rendering is forwarded to Python/cairo)
local PY = PY  -- injected python bridge table

-- ---------- core ----------
graphics = { w = 2340, h = 1080 }
function graphics:GetWidth() return self.w end
function graphics:GetHeight() return self.h end
function graphics:GetDPR() return 2 end

local handlers = {}
function SubscribeToEvent(name, fn) handlers[name] = fn end
function __fire(name, data) local f = handlers[name]; if f then _G[f](name, data) end end
local function V(kind, v) return { GetFloat = function() return v end, GetInt = function() return math.floor(v) end } end
function __ed(t) local o = {}; for k, v in pairs(t) do o[k] = V(nil, v) end; return o end

input = { mousePosition = { x = 0, y = 0 }, numTouches = 0 }
MOUSEB_LEFT = 1; KEY_ESCAPE = 27

function Color(r, g, b, a) return { r = r, g = g, b = b, a = a or 1 } end

-- ---------- Image / Texture2D (pure Lua) ----------
Image = {}
Image.__index = Image
function Image:new() return setmetatable({ w = 0, h = 0, px = {} }, Image) end
function Image:SetSize(w, h, c) self.w = w; self.h = h; self.px = {} ; return true end
function Image:Clear() self.px = {} end
function Image:SetPixelInt(x, y, v) self.px[y * self.w + x + 1] = v end
function Image:GetPixel(x, y)
  local v = self.px[y * self.w + x + 1] or 0
  return { r = (v & 255) / 255, g = ((v >> 8) & 255) / 255, b = ((v >> 16) & 255) / 255, a = ((v >> 24) & 255) / 255 }
end
function Image:SavePNG() return true end
Texture2D = {}
Texture2D.__index = Texture2D
function Texture2D:new() return setmetatable({}, Texture2D) end
function Texture2D:SetData(img)
  -- pack as RGBA bytes (ABGR ints -> r,g,b,a little endian)
  local parts = {}
  local px, n = img.px, img.w * img.h
  local pack = string.pack
  local chunk = {}
  for i = 1, n do
    chunk[#chunk + 1] = pack("<I4", px[i] or 0)
    if #chunk >= 4096 then parts[#parts + 1] = table.concat(chunk); chunk = {} end
  end
  parts[#parts + 1] = table.concat(chunk)
  self.data = table.concat(parts); self.w = img.w; self.h = img.h
  if self.handle then PY.update_texture(self.handle, self.w, self.h, self.data) end
  return true
end
FILTER_NEAREST = 0
function nvgCreateVideo(vg, tex)
  tex.handle = PY.create_texture(tex.w, tex.h, tex.data)
  return tex.handle
end

-- ---------- files ----------
local FS = {}
fileSystem = {}
function fileSystem:FileExists(n) return FS[n] ~= nil end
FILE_READ, FILE_WRITE = 0, 1
function File(name, mode)
  local f = { name = name, mode = mode, buf = {} }
  function f:IsOpen() return true end
  function f:ReadString() return FS[self.name] or "" end
  function f:WriteString(s) self.buf[#self.buf + 1] = s end
  function f:Close() if self.mode == FILE_WRITE then FS[self.name] = table.concat(self.buf) end end
  return f
end
function __fsGet(n) return FS[n] end
function __fsSet(n, v) FS[n] = v end

-- ---------- NanoVG -> python ----------
NVG_ALIGN_LEFT, NVG_ALIGN_CENTER, NVG_ALIGN_RIGHT = 1, 2, 4
NVG_ALIGN_TOP, NVG_ALIGN_MIDDLE, NVG_ALIGN_BOTTOM, NVG_ALIGN_BASELINE = 8, 16, 32, 64
NVG_CW = 2
function nvgRGBA(r, g, b, a) return { r / 255, g / 255, b / 255, a / 255 } end
for _, name in ipairs({ "nvgCreate", "nvgCreateFont", "nvgBeginFrame", "nvgEndFrame", "nvgSave", "nvgRestore", "nvgResetTransform",
  "nvgTransform", "nvgTranslate", "nvgRotate", "nvgScale", "nvgIntersectScissor", "nvgResetScissor", "nvgBeginPath", "nvgRect", "nvgMoveTo", "nvgLineTo",
  "nvgClosePath", "nvgArc", "nvgCircle", "nvgEllipse", "nvgFill", "nvgStroke", "nvgStrokeWidth", "nvgFontFace", "nvgFontSize",
  "nvgTextAlign", "nvgText", "nvgTextLetterSpacing", "nvgGlobalAlpha" }) do
  local f = PY[name]
  _G[name] = function(vg, ...) return f(...) end
end
function nvgFillColor(vg, c) PY.nvgFillColor(c[1], c[2], c[3], c[4]) end
function nvgStrokeColor(vg, c) PY.nvgStrokeColor(c[1], c[2], c[3], c[4]) end
function nvgImagePattern(vg, ox, oy, ex, ey, ang, img, alpha) return { ox, oy, ex, ey, img, alpha } end
function nvgFillPaint(vg, p) PY.nvgFillPaint(p[1], p[2], p[3], p[4], p[5], p[6]) end
function nvgTextBounds(vg, x, y, s) local w = PY.nvgTextWidth(s); return x, y - 10, x + w, y + 4 end
