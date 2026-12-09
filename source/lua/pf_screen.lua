-- pf_screen.lua — Canvas2D-like screen context implemented on NanoVG
local Color = require("pf_color")
local Atlas = require("pf_atlas")
local parse = Color.parse

local Screen = {}
Screen.__index = Screen

local function newScreen(vg, fontFace)
  return setmetatable({
    vg = vg, face = fontFace or "sans",
    fillStyle = "#000", strokeStyle = "#000", lineWidth = 1, globalAlpha = 1,
    font = "14px sans", textAlign = "left", textBaseline = "alphabetic", letterSpacing = 0,
    imageSmoothingEnabled = false, lineJoin = "miter", globalCompositeOperation = "source-over",
    _stack = {}, _hasPath = false, _n = 0,
  }, Screen)
end

local function rgba(s, alpha)
  local r, g, b, a = parse(s)
  return nvgRGBA(r, g, b, math.floor(a * alpha * 255 + 0.5))
end

function Screen:save()
  local s = self._stack
  s[#s + 1] = { self.fillStyle, self.strokeStyle, self.lineWidth, self.globalAlpha, self.font, self.textAlign, self.textBaseline, self.letterSpacing }
  nvgSave(self.vg)
end
function Screen:restore()
  local s = self._stack
  local t = s[#s]
  if t then
    s[#s] = nil
    self.fillStyle, self.strokeStyle, self.lineWidth, self.globalAlpha, self.font, self.textAlign, self.textBaseline, self.letterSpacing =
      t[1], t[2], t[3], t[4], t[5], t[6], t[7], t[8]
    nvgRestore(self.vg)
  end
end
function Screen:translate(x, y) nvgTranslate(self.vg, x, y) end
function Screen:scale(x, y) nvgScale(self.vg, x, y) end
function Screen:rotate(a) nvgRotate(self.vg, a) end
function Screen:setTransform(a, b, c, d, e, f)
  nvgResetTransform(self.vg)
  nvgTransform(self.vg, a, b, c, d, e, f)
end
function Screen:beginPath() nvgBeginPath(self.vg); self._hasPath = true end
function Screen:rect(x, y, w, h) nvgRect(self.vg, x, y, w, h); self._lastRect = { x, y, w, h } end
function Screen:clip()
  local r = self._lastRect
  if r then nvgIntersectScissor(self.vg, r[1], r[2], r[3], r[4]) end
end
function Screen:moveTo(x, y) nvgMoveTo(self.vg, x, y) end
function Screen:lineTo(x, y) nvgLineTo(self.vg, x, y) end
function Screen:closePath() nvgClosePath(self.vg) end
function Screen:arc(x, y, r, a0, a1)
  if r <= 0 then return end
  if a1 - a0 >= 6.28 then nvgCircle(self.vg, x, y, r) else nvgArc(self.vg, x, y, r, a0, a1, NVG_CW or 2) end
end
function Screen:ellipse(x, y, rx, ry, rot, a0, a1)
  rx, ry = math.max(0.01, rx), math.max(0.01, ry)
  if a0 and a1 and (a1 - a0) < 6.28 then
    local n = 16
    for i = 0, n do
      local a = a0 + (a1 - a0) * i / n
      local px, py = x + math.cos(a) * rx, y + math.sin(a) * ry
      if i == 0 then nvgMoveTo(self.vg, px, py) else nvgLineTo(self.vg, px, py) end
    end
  else nvgEllipse(self.vg, x, y, rx, ry) end
end
function Screen:fill()
  self._n = self._n + 1
  nvgFillColor(self.vg, rgba(self.fillStyle, self.globalAlpha))
  nvgFill(self.vg)
end
function Screen:stroke()
  self._n = self._n + 1
  nvgStrokeColor(self.vg, rgba(self.strokeStyle, self.globalAlpha))
  nvgStrokeWidth(self.vg, self.lineWidth)
  nvgStroke(self.vg)
end
function Screen:fillRect(x, y, w, h)
  if w == 0 or h == 0 then return end
  self._n = self._n + 1
  local vg = self.vg
  nvgBeginPath(vg)
  nvgRect(vg, x, y, w, h)
  nvgFillColor(vg, rgba(self.fillStyle, self.globalAlpha))
  nvgFill(vg)
end
function Screen:strokeRect(x, y, w, h)
  local vg = self.vg
  nvgBeginPath(vg); nvgRect(vg, x, y, w, h); self:stroke()
end
function Screen:clearRect() end

-- ---------- text ----------
local function fontSize(f)
  local n = tonumber(tostring(f):match("([%d%.]+)px")) or 14
  return n
end
-- 全局字距：每个字额外加宽字号的 6%（PF_letterSpacing 设置的特殊字距在此基础上叠加）
local TRACK = 0.06
local function applyFont(self)
  local vg = self.vg
  local sz = fontSize(self.font)
  nvgFontFace(vg, self.face)
  nvgFontSize(vg, sz)
  if nvgTextLetterSpacing then nvgTextLetterSpacing(vg, (self.letterSpacing or 0) + sz * TRACK) end
  local h = (self.textAlign == "center" and NVG_ALIGN_CENTER) or (self.textAlign == "right" and NVG_ALIGN_RIGHT) or NVG_ALIGN_LEFT
  local v = (self.textBaseline == "middle" and NVG_ALIGN_MIDDLE) or (self.textBaseline == "top" and NVG_ALIGN_TOP) or
    (self.textBaseline == "bottom" and NVG_ALIGN_BOTTOM) or NVG_ALIGN_BASELINE
  nvgTextAlign(vg, h + v)
end
Screen._applyFont = applyFont
function Screen:fillText(s, x, y)
  if s == nil then return end
  s = tostring(s)
  self._n = self._n + 1
  applyFont(self)
  nvgFillColor(self.vg, rgba(self.fillStyle, self.globalAlpha))
  nvgText(self.vg, x, y, s)
end
local mcache = {}
function Screen:textWidth(s, size)
  local key = size .. "\0" .. s .. "\0" .. (self.letterSpacing or 0)
  local w = mcache[key]
  if w then return w end
  local vg = self.vg
  nvgFontFace(vg, self.face)
  nvgFontSize(vg, size)
  if nvgTextLetterSpacing then nvgTextLetterSpacing(vg, (self.letterSpacing or 0) + size * TRACK) end
  nvgTextAlign(vg, NVG_ALIGN_LEFT + NVG_ALIGN_BASELINE)
  local a, b, c = nvgTextBounds(vg, 0, 0, s)
  if c ~= nil then w = c - a elseif type(a) == "number" then w = a else w = #s * size * 0.5 end
  mcache[key] = w
  return w
end
function Screen:measureText(s)
  return { width = self:textWidth(tostring(s), fontSize(self.font)) }
end

-- ---------- images ----------
function Screen:drawImage(img, x, y, w, h)
  if not img or not img.width then return end
  w = w or img.width; h = h or img.height
  local t = Atlas.ensure(img)
  if not t then return end
  self._n = self._n + 1
  local sx, sy = w / img.width, h / img.height
  local vg = self.vg
  local paint = nvgImagePattern(vg, x + (t.tx - t.x) * sx, y + (t.ty - t.y) * sy, t.pw * sx, t.ph * sy, 0, t.handle, self.globalAlpha)
  nvgBeginPath(vg)
  nvgRect(vg, x + t.tx * sx, y + t.ty * sy, t.tw * sx, t.th * sy)
  nvgFillPaint(vg, paint)
  nvgFill(vg)
end

-- 水平镜像绘制到矩形 (x,y,w,h)：不走 save/restore 的 Lua 状态栈（每帧几百个朝左的单位，省掉大量表分配）
function Screen:drawImageFlip(img, x, y, w, h)
  if not img or not img.width then return end
  local vg = self.vg
  nvgSave(vg); nvgTranslate(vg, x + w, 0); nvgScale(vg, -1, 1)
  self:drawImage(img, 0, y, w, h)
  nvgRestore(vg)
end

-- 中途提交：把目前攒下的绘制指令交给 GPU，再开一帧接着画（游戏在战场中途和画 UI 之前调用）。
-- NanoVG 一帧的指令缓冲有限，后期几千个单位/特效会挤满缓冲，最后画的 UI 就会被丢掉；分段提交后 UI 总能拿到干净的缓冲。
-- 提交后变换、裁剪会被重置，由游戏代码重新设置。
function Screen:flushFrame()
  local vg = self.vg
  self._n = 0
  nvgEndFrame(vg)
  nvgBeginFrame(vg, _G.SW or graphics:GetWidth(), _G.SH or graphics:GetHeight(), 1.0)
end

return { new = newScreen }
