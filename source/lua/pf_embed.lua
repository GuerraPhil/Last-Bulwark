-- pf_embed.lua — 从 scripts/lb_sounds.lua 里的内嵌数据加载音效。
-- TapTap 工程只自动同步 scripts/ 的 Lua，资源文件要手动上传；工程里缺某个 ogg 时用这里的数据兜底。
-- 依次尝试两种方式（不同引擎版本的 Lua 绑定可能不同），都会在日志里打印结果，方便在真机上确认：
--   1) 写进内存缓冲 VectorBuffer，再用 Sound:LoadOggVorbis 解码
--   2) 写到用户存档目录下的文件，再从资源缓存 / Sound:Load 读取
local M = {}
local DATA = nil
local method = nil -- 记住第一次成功的方式，后面直接用
local disabled = false -- 两种方式都不支持时，不再为后面的音效重复尝试
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local DEC = {}
for i = 1, 64 do DEC[B64:byte(i)] = i - 1 end

local function data()
  if DATA == nil then
    local ok, t = pcall(require, "lb_sounds")
    DATA = (ok and type(t) == "table") and t or false
  end
  return DATA
end

-- base64 -> 字节数组（数字表），避免拼接大字符串
local function decode(s)
  local out, n = {}, 0
  local len = #s
  for i = 1, len, 4 do
    local a, b, c, d = DEC[s:byte(i)], DEC[s:byte(i + 1)], DEC[s:byte(i + 2)], DEC[s:byte(i + 3)]
    local v = (a << 18) | (b << 12) | ((c or 0) << 6) | (d or 0)
    n = n + 1; out[n] = (v >> 16) & 255
    if c then n = n + 1; out[n] = (v >> 8) & 255 end
    if d then n = n + 1; out[n] = v & 255 end
  end
  return out, n
end
M._decode = decode

local function viaBuffer(bytes, n)
  local buf = VectorBuffer()
  for i = 1, n do buf:WriteUByte(bytes[i]) end
  buf:Seek(0)
  local snd = Sound()
  if snd:LoadOggVorbis(buf) then return snd end
  return nil
end

local embDir = nil
local function viaFile(name, bytes, n)
  if not embDir then
    embDir = fileSystem:GetAppPreferencesDir("LastBulwark", "LastBulwark") .. "lbsounds_emb/"
    fileSystem:CreateDir(embDir)
  end
  local path = embDir .. name .. ".ogg"
  local f = File(path, FILE_WRITE)
  for i = 1, n do f:WriteUByte(bytes[i]) end
  f:Close()
  local snd = cache:GetResource("Sound", path)
  if snd then return snd end
  local s2 = Sound()
  local f2 = File(path, FILE_READ)
  local ok = s2:Load(f2)
  f2:Close()
  if ok then return s2 end
  return nil
end

function M.sound(name, log)
  log = log or print
  if disabled then return nil end
  local d = data()
  local b = d and d[name]
  if not b then return nil end
  local bytes, n = decode(b)
  local tries = method and { method } or { "buffer", "file" }
  for _, m in ipairs(tries) do
    local ok, snd = pcall(function()
      if m == "buffer" then return viaBuffer(bytes, n) end
      return viaFile(name, bytes, n)
    end)
    if ok and snd then
      if not method then log("[Embed] 内嵌音效可用，方式: " .. m) end
      method = m
      return snd
    end
    if not method then log("[Embed] 方式 " .. m .. " 不可用: " .. tostring(snd)) end
  end
  if not method then disabled = true; log("[Embed] 内嵌音效在此引擎上不可用，请手动上传 assets/lbsounds/ 的音效") end
  return nil
end

-- 诊断信息（设置界面显示）：内嵌数据是否读到、用哪种方式解码
function M.status()
  local d = data()
  if not d then return "缺少 lb_sounds.lua" end
  if disabled then return "引擎不支持内嵌" end
  return method and ("可用(" .. method .. ")") or "未用过"
end

-- 工程里的音效文件是不是旧版：大小和内嵌版本不同就算旧版（TapTap 不会自动同步资源文件，改过的音效只能靠内嵌数据更新）
local staleLogged = false
function M.stale(name, log)
  log = log or print
  if disabled then return false end
  local d = data()
  local want = d and d.__size and d.__size[name]
  if not want then return false end
  local ok, sz = pcall(function()
    local f = cache:GetFile("lbsounds/" .. name .. ".ogg")
    if not f then return nil end
    local n = f:GetSize(); pcall(function() f:Close() end)
    return n
  end)
  if not ok or not sz then return false end
  if sz ~= want then
    log("[Embed] 工程里的 " .. name .. ".ogg 是旧版（" .. tostring(sz) .. " 字节，新版 " .. tostring(want) .. " 字节），改用内嵌新版")
    return true
  end
  if not staleLogged then staleLogged = true; log("[Embed] 工程音效与内嵌版本一致：" .. name) end
  return false
end

return M
