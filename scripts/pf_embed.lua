-- pf_embed.lua — 从 scripts/lb_sounds.lua 里的内嵌数据加载音效。
-- TapTap 工程只自动同步 scripts/ 的 Lua，资源文件要手动上传；工程里缺某个 ogg 时用这里的数据兜底。
-- 依次尝试几种方式（不同引擎版本的 Lua 绑定可能不同），结果打印在日志里，也显示在设置界面的音效诊断里：
--   load  内存缓冲 VectorBuffer + Sound:Load（Resource 的通用加载接口）
--   ogg   内存缓冲 + Sound:LoadOggVorbis
--   file  写到用户目录（相对路径）再读回 + Sound:Load
--   cache 写文件后用资源缓存 GetResource 加载
--   name  写文件后用 Sound:Load(文件名) 加载（最先尝试：TapTap 引擎上前几种都不可用）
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

local function newSound()
  local ok, snd = pcall(function() return Sound() end)
  if ok and snd then return snd end
  return Sound:new()
end

local function toBuffer(bytes, n)
  local buf = VectorBuffer()
  for i = 1, n do buf:WriteUByte(bytes[i]) end
  buf:Seek(0)
  return buf
end

-- 方式 1：内存缓冲 + Resource:Load(Deserializer)（引擎文档里 Resource 公开的接口）
local function viaLoad(name, bytes, n)
  local snd = newSound()
  if snd:Load(toBuffer(bytes, n)) then return snd end
  error("Sound:Load(VectorBuffer) 返回 false")
end
-- 方式 2：内存缓冲 + Sound:LoadOggVorbis
local function viaOgg(name, bytes, n)
  local snd = newSound()
  if snd:LoadOggVorbis(toBuffer(bytes, n)) then return snd end
  error("LoadOggVorbis 返回 false")
end
-- 方式 3：写到用户目录（相对路径，引擎自动隔离），再读回来 Load
local relDirMade = false
local function writeRel(name, bytes, n)
  if not relDirMade then relDirMade = true; pcall(function() fileSystem:CreateDir("lbsnd") end) end
  local path = "lbsnd/" .. name .. ".ogg"
  local f = File(path, FILE_WRITE)
  if not f:IsOpen() then error("无法写文件 " .. path) end
  for i = 1, n do f:WriteUByte(bytes[i]) end
  f:Close()
  return path
end
local function viaFile(name, bytes, n)
  local path = writeRel(name, bytes, n)
  local f = File(path, FILE_READ)
  if not f:IsOpen() then error("无法读回 " .. path) end
  local snd = newSound()
  local ok = snd:Load(f)
  f:Close()
  if ok then return snd end
  error("Sound:Load(File) 返回 false")
end
-- 方式 5：写文件后按文件名加载 Resource:Load(String)。TapTap 引擎的 Lua 绑定不接受 VectorBuffer/File 作为
-- Deserializer 参数（报 argument #2 is 'VectorBuffer'），但写文件本身可用，所以改传文件名
local function viaName(name, bytes, n)
  local path = writeRel(name, bytes, n)
  local snd = newSound()
  if snd:Load(path) then return snd end
  error("Sound:Load(文件名) 返回 false")
end
-- 方式 6：写文件后取引擎实际存放的完整路径（用户隔离目录），再按完整路径加载 / 把该目录加进资源目录
local function viaAbs(name, bytes, n)
  local path = writeRel(name, bytes, n)
  local f = File(path, FILE_READ)
  local full = nil
  pcall(function() full = f:GetName() end)
  pcall(function() f:Close() end)
  if not full or full == "" or full == path then error("拿不到完整路径（" .. tostring(full) .. "）") end
  local snd = newSound()
  local ok = pcall(function() return snd:Load(full) end) and snd:Load(full)
  if ok then return snd end
  snd = cache:GetResource("Sound", full)
  if snd then return snd end
  local dir = full:sub(1, #full - #path)
  if cache.AddResourceDir then
    pcall(function() cache:AddResourceDir(dir) end)
    snd = cache:GetResource("Sound", path)
    if snd then return snd end
  end
  error("完整路径 " .. full .. " 也加载不了")
end
-- 方式 4：写文件后用资源缓存加载
local function viaCache(name, bytes, n)
  local path = writeRel(name, bytes, n)
  local snd = cache:GetResource("Sound", path)
  if snd then return snd end
  local abs = fileSystem:GetProgramDir() .. path
  snd = cache:GetResource("Sound", abs)
  if snd then return snd end
  error("GetResource 找不到 " .. path)
end

local METHODS = { "name", "abs", "load", "ogg", "file", "cache" }
local FN = { name = viaName, abs = viaAbs, load = viaLoad, ogg = viaOgg, file = viaFile, cache = viaCache }
local errs = {}

function M.sound(name, log)
  log = log or print
  if disabled then return nil end
  local d = data()
  local b = d and d[name]
  if not b then return nil end
  local bytes, n = decode(b)
  local tries = method and { method } or METHODS
  for _, m in ipairs(tries) do
    local ok, snd = pcall(FN[m], name, bytes, n)
    if ok and snd then
      if not method then log("[Embed] 内嵌音效可用，方式: " .. m) end
      method = m
      return snd
    end
    local e = tostring(snd):gsub("^.-:%d+: ", "")
    if #e > 60 then e = e:sub(1, 60) .. "…" end
    errs[#errs + 1] = m .. "：" .. e
    log("[Embed] 方式 " .. m .. " 失败: " .. tostring(snd))
  end
  if not method then disabled = true; log("[Embed] 内嵌音效在此引擎上不可用，请手动上传 assets/lbsounds/ 的音效") end
  return nil
end

-- 诊断信息（设置界面显示）：内嵌数据是否读到、用哪种方式解码
function M.status()
  local d = data()
  if not d then return "缺少 lb_sounds.lua" end
  if disabled then
    return "引擎不支持内嵌（" .. table.concat(errs, "；") .. "）"
  end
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
