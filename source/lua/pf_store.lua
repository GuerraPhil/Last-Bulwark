-- pf_store.lua — synchronous key/value store for the game (localStorage replacement).
-- Data lives in memory; every write goes to a local file right away and is mirrored to the
-- TapTap cloud (clientCloud / clientScore) with a short debounce, because on the web build
-- local files live in a memory file system and are lost on refresh.
local Store = { data = {}, dirty = {}, cloud = nil, syncT = 0, busy = false, ready = false }
local FILE_NAME = "last_bulwark_store.json"
-- 本地存档放在系统给每个用户单独的存档目录里（不在游戏包内）。
-- 以前用相对路径，存档会写在游戏当前目录；在编辑器里测试时这个文件可能落在工程目录里并被一起打包，
-- 新玩家第一次启动就会读到开发者的测试存档。接口不可用时才退回相对路径。
local function storePath()
  local ok, dir = pcall(function() return fileSystem:GetAppPreferencesDir("LastBulwark", "LastBulwark") end)
  if ok and type(dir) == "string" and dir ~= "" then return dir .. FILE_NAME end
  return FILE_NAME
end
local FILE = FILE_NAME
local KEYS = { "last-bulwark-v1", "last-bulwark-v1-slot1", "last-bulwark-v1-slot2", "last-bulwark-v1-slot3" }
local log = print

local function cloudKey(k) return (k:gsub("[^%w_]", "_")) end

local function readLocal()
  local ok, res = pcall(function()
    if not fileSystem:FileExists(FILE) then return nil end
    local f = File(FILE, FILE_READ)
    if not f:IsOpen() then return nil end
    local s = f:ReadString()
    f:Close()
    return s
  end)
  if ok and res and res ~= "" then
    local ok2, t = pcall(function() return JSON:parse(res) end)
    if ok2 and type(t) == "table" then return t end
  end
  return nil
end

local function writeLocal()
  pcall(function()
    local f = File(FILE, FILE_WRITE)
    if f:IsOpen() then
      f:WriteString(JSON:stringify(Store.data))
      f:Close()
    end
  end)
end

function Store.init(logger, onDone)
  log = logger or print
  FILE = storePath()
  log("[Store] local file: " .. FILE)
  local t = readLocal()
  if t then for k, v in pairs(t) do if type(v) == "string" then Store.data[k] = v end end end
  log("[Store] local keys loaded: " .. tostring(t ~= nil))
  Store.cloud = rawget(_G, "clientCloud") or rawget(_G, "clientScore")
  if not Store.cloud then
    log("[Store] cloud API not available, local only")
    Store.ready = true
    onDone()
    return
  end
  local done = false
  local function finish(msg)
    if done then return end
    done = true
    log("[Store] cloud load: " .. msg)
    Store.ready = true
    onDone()
  end
  local ok, err = pcall(function()
    local q = Store.cloud:BatchGet()
    for _, k in ipairs(KEYS) do q = q:Key(cloudKey(k)) end
    q:Fetch({
      ok = function(values)
        local n = 0
        if type(values) == "table" then
          for _, k in ipairs(KEYS) do
            local v = values[cloudKey(k)]
            if type(v) == "string" and v ~= "" then Store.data[k] = v; n = n + 1 end
          end
        end
        writeLocal()
        finish("ok, " .. n .. " keys")
      end,
      error = function(code, reason) finish("error " .. tostring(code) .. " " .. tostring(reason)) end,
      timeout = function() finish("timeout") end,
    })
  end)
  if not ok then finish("exception " .. tostring(err)) end
  Store._deadline = 6 -- seconds; if no callback arrives, continue offline
end

function Store.update(dt)
  if not Store.ready and Store._deadline then
    Store._deadline = Store._deadline - dt
  end
  if not Store.cloud then return end
  Store.syncT = Store.syncT - dt
  if Store.syncT <= 0 and not Store.busy and next(Store.dirty) then Store.sync() end
end

function Store.sync()
  if not Store.cloud or Store.busy then return end
  local keys = {}
  for k in pairs(Store.dirty) do keys[#keys + 1] = k end
  if #keys == 0 then return end
  Store.dirty = {}
  Store.busy = true
  local ok, err = pcall(function()
    local b = Store.cloud:BatchSet()
    for _, k in ipairs(keys) do
      local v = Store.data[k]
      if v == nil then b = b:Delete(cloudKey(k)) else b = b:Set(cloudKey(k), v) end
    end
    b:Save("save", {
      ok = function() Store.busy = false end,
      error = function(code, reason)
        Store.busy = false
        for _, k in ipairs(keys) do Store.dirty[k] = true end
        Store.syncT = 10
        log("[Store] cloud save error " .. tostring(code) .. " " .. tostring(reason))
      end,
      timeout = function()
        Store.busy = false
        for _, k in ipairs(keys) do Store.dirty[k] = true end
        Store.syncT = 10
      end,
    })
  end)
  if not ok then
    Store.busy = false
    log("[Store] cloud save exception " .. tostring(err))
  end
end

function Store.get(k) return Store.data[k] end
function Store.set(k, v)
  Store.data[k] = v
  Store.dirty[k] = true
  if Store.syncT < 1.5 then Store.syncT = 1.5 end
  writeLocal()
end
function Store.remove(k)
  Store.data[k] = nil
  Store.dirty[k] = true
  if Store.syncT < 1.5 then Store.syncT = 1.5 end
  writeLocal()
end

return Store
