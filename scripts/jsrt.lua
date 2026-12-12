-- jsrt.lua — JavaScript semantics helpers used by the TSTL-compiled game code.
-- Must be required before the compiled game bundle.
local L = require("lualib_bundle")
-- fast path for for..of over plain arrays (no metatable)
do
  local orig = L.__TS__Iterator
  L.__TS__Iterator = function(it)
    if type(it) == "table" and getmetatable(it) == nil then return ipairs(it) end
    return orig(it)
  end
end
local floor, ceil, mtype, fmod, huge = math.floor, math.ceil, math.type, math.fmod, math.huge
local sfmt, utf8len = string.format, utf8.len

-- ---------- number formatting like JS ----------
local rawtostring = tostring
local function jsnum(v)
  if v ~= v then return "NaN" end
  if v == huge then return "Infinity" end
  if v == -huge then return "-Infinity" end
  if mtype(v) == "integer" then return sfmt("%d", v) end
  if v == floor(v) and v > -1e15 and v < 1e15 then return sfmt("%d", v) end
  local s = sfmt("%.15g", v)
  if tonumber(s) ~= v then s = sfmt("%.17g", v) end
  return s
end
function tostring(v)
  if type(v) == "number" then return jsnum(v) end
  if v == nil then return "undefined" end
  if v == NULL then return "null" end
  return rawtostring(v)
end
_G.__JSNUM = jsnum

-- ---------- null sentinel (keeps array slots that hold JS null) ----------
NULL = setmetatable({}, {
  __tostring = function() return "null" end,
  __newindex = function() error("attempt to set a field of null") end,
  __name = "null",
})
function __ISNULL(v) return v == nil or v == NULL end

-- ---------- truthiness ----------
function __T(v)
  if v == nil or v == false or v == 0 or v == "" or v == NULL then return false end
  if v ~= v then return false end
  return true
end

-- ---------- int32 bit ops ----------
local function i32(x)
  if type(x) ~= "number" then x = tonumber(x) or 0 end
  if x ~= x or x == huge or x == -huge then return 0 end
  if mtype(x) ~= "integer" then
    x = x >= 0 and floor(x) or ceil(x)
    x = fmod(x, 4294967296)
    x = math.tointeger(x) or 0
  end
  x = x & 0xFFFFFFFF
  if x >= 0x80000000 then x = x - 0x100000000 end
  return x
end
__I32 = i32
function __TRUNC(x)
  if mtype(x) == "integer" then return x end
  if type(x) == "number" and x > -2147483648 and x < 2147483648 then
    if x >= 0 then return floor(x) end
    return ceil(x)
  end
  return i32(x)
end
function __BOR(a, b) return i32(i32(a) | i32(b)) end
function __BAND(a, b) return i32(i32(a) & i32(b)) end
function __BXOR(a, b) return i32(i32(a) ~ i32(b)) end
function __BNOT(a) return i32(~i32(a)) end
function __SHL(a, b) return i32(i32(a) << (i32(b) & 31)) end
function __SHR(a, b)
  local x, s = i32(a), i32(b) & 31
  if s == 0 then return x end
  if x >= 0 then return x >> s end
  return i32(((x & 0xFFFFFFFF) >> s) | (~(0xFFFFFFFF >> s) & 0xFFFFFFFF))
end
function __USHR(a, b) return (i32(a) & 0xFFFFFFFF) >> (i32(b) & 31) end
function __MOD(a, b)
  if mtype(a) == "integer" and mtype(b) == "integer" and b ~= 0 then return math.fmod(a, b) end
  return fmod(a, b)
end

-- ---------- relational (undefined -> false, null -> 0) ----------
local function relv(v)
  local t = type(v)
  if t == "number" then return v end
  if v == nil then return 0/0 end
  if v == NULL or v == false then return 0 end
  if v == true then return 1 end
  if t == "string" then return tonumber(v) or 0/0 end
  return 0/0
end
function __LT(a, b)
  if type(a) == "number" and type(b) == "number" then return a < b end
  if type(a) == "string" and type(b) == "string" then return a < b end
  return relv(a) < relv(b)
end
function __GT(a, b)
  if type(a) == "number" and type(b) == "number" then return a > b end
  if type(a) == "string" and type(b) == "string" then return a > b end
  return relv(a) > relv(b)
end
function __LE(a, b)
  if type(a) == "number" and type(b) == "number" then return a <= b end
  if type(a) == "string" and type(b) == "string" then return a <= b end
  return relv(a) <= relv(b)
end
function __GE(a, b)
  if type(a) == "number" and type(b) == "number" then return a >= b end
  if type(a) == "string" and type(b) == "string" then return a >= b end
  return relv(a) >= relv(b)
end

-- ---------- + ----------
function __ADD(a, b)
  local ta, tb = type(a), type(b)
  if ta == "number" and tb == "number" then return a + b end
  if ta == "string" or tb == "string" or ta == "table" or tb == "table" then
    return (ta == "string" and a or tostring(a)) .. (tb == "string" and b or tostring(b))
  end
  if ta == "boolean" then a = a and 1 or 0 elseif a == nil then a = 0/0 end
  if tb == "boolean" then b = b and 1 or 0 elseif b == nil then b = 0/0 end
  return a + b
end

-- ---------- indexing helpers ----------
function __IX(k)
  if type(k) == "number" then return k + 1 end
  return k
end
function __LEN(x)
  local t = type(x)
  if t == "string" then return utf8len(x) or #x end
  if t == "table" then
    local l = rawget(x, "length")
    if l ~= nil then return l end
    local mt = getmetatable(x)
    if mt and mt.__index and type(mt.__index) == "table" and mt.__index.length ~= nil then return x.length end
    return #x
  end
  return nil
end
function __CHAR(s, i)
  if type(i) ~= "number" then return nil end
  local p = utf8.offset(s, i + 1)
  if not p then return nil end
  local q = utf8.offset(s, i + 2) or (#s + 1)
  return s:sub(p, q - 1)
end

-- ---------- method dispatch on untyped receivers ----------
local A = {
  push = L.__TS__ArrayPush, map = L.__TS__ArrayMap, filter = L.__TS__ArrayFilter, forEach = L.__TS__ArrayForEach,
  sort = L.__TS__ArraySort, indexOf = L.__TS__ArrayIndexOf, includes = L.__TS__ArrayIncludes, join = L.__TS__ArrayJoin,
  slice = L.__TS__ArraySlice, splice = L.__TS__ArraySplice, some = L.__TS__ArraySome, every = L.__TS__ArrayEvery,
  find = L.__TS__ArrayFind, findIndex = L.__TS__ArrayFindIndex, flat = L.__TS__ArrayFlat, fill = L.__TS__ArrayFill,
  reduce = L.__TS__ArrayReduce, concat = L.__TS__ArrayConcat, reverse = L.__TS__ArrayReverse, unshift = L.__TS__ArrayUnshift,
  flatMap = L.__TS__ArrayFlatMap,
  pop = function(t) local n = #t; if n == 0 then return nil end local v = t[n]; t[n] = nil; return v end,
  shift = function(t) if #t == 0 then return nil end return table.remove(t, 1) end,
  lastIndexOf = function(t, v) for i = #t, 1, -1 do if t[i] == v then return i - 1 end end return -1 end,
}
local S = {
  split = L.__TS__StringSplit, replace = L.__TS__StringReplace, slice = L.__TS__StringSlice,
  startsWith = L.__TS__StringStartsWith, endsWith = L.__TS__StringEndsWith, padStart = L.__TS__StringPadStart,
  includes = L.__TS__StringIncludes, trim = L.__TS__StringTrim, charAt = L.__TS__StringCharAt,
  substring = L.__TS__StringSubstring,
  indexOf = function(s, sub, from) local i = string.find(s, sub, (from or 0) + 1, true); return i and (i - 1) or -1 end,
  ["repeat"] = function(s, n) return string.rep(s, n) end,
  toUpperCase = string.upper, toLowerCase = string.lower,
}
local N = { toFixed = L.__TS__NumberToFixed }
function __CM(recv, name, ...)
  local t = type(recv)
  if t == "string" then
    local f = S[name]; if f then return f(recv, ...) end
    error("string method not supported: " .. name)
  elseif t == "number" then
    local f = N[name]; if f then return f(recv, ...) end
    error("number method not supported: " .. name)
  elseif t == "table" then
    local m = recv[name]
    if type(m) == "function" then return m(recv, ...) end
    local f = A[name]; if f then return f(recv, ...) end
    error("method not found: " .. name)
  end
  error("attempt to call method '" .. name .. "' on " .. t)
end

-- ---------- JSON (JS-compatible: arrays <-> sequences, null <-> NULL) ----------
local JSONmod = {}
local escmap = { ['"'] = '\\"', ['\\'] = '\\\\', ['\b'] = '\\b', ['\f'] = '\\f', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t' }
local function esc(s) return (s:gsub('[%c"\\]', function(c) return escmap[c] or string.format("\\u%04x", c:byte()) end)) end
local function isArray(t)
  local n = #t
  if n == 0 then return next(t) == nil and "empty" or false end
  local c = 0
  for k in pairs(t) do
    if math.type(k) ~= "integer" or k < 1 or k > n then return false end
    c = c + 1
  end
  return c == n
end
local function enc(v, out)
  local t = type(v)
  if v == nil or v == NULL then out[#out + 1] = "null"
  elseif t == "boolean" then out[#out + 1] = v and "true" or "false"
  elseif t == "number" then
    if v ~= v or v == math.huge or v == -math.huge then out[#out + 1] = "null" else out[#out + 1] = jsnum(v) end
  elseif t == "string" then out[#out + 1] = '"' .. esc(v) .. '"'
  elseif t == "table" then
    local a = isArray(v)
    if a == "empty" then out[#out + 1] = (rawget(v, "__isArray") and "[]" or "{}")
    elseif a then
      out[#out + 1] = "["
      for i = 1, #v do if i > 1 then out[#out + 1] = "," end enc(v[i], out) end
      out[#out + 1] = "]"
    else
      out[#out + 1] = "{"
      local first = true
      local keys = {}
      for k in pairs(v) do if type(k) == "string" or type(k) == "number" then keys[#keys + 1] = k end end
      table.sort(keys, function(x, y) return tostring(x) < tostring(y) end)
      for _, k in ipairs(keys) do
        local val = v[k]
        if type(val) ~= "function" then
          if not first then out[#out + 1] = "," end
          first = false
          local key = type(k) == "number" and tostring(k - 1) or k
          out[#out + 1] = '"' .. esc(key) .. '":'
          enc(val, out)
        end
      end
      out[#out + 1] = "}"
    end
  else out[#out + 1] = "null" end
end
function JSONmod.stringify(self, v) local out = {}; enc(v, out); return table.concat(out) end

local function skip(s, i) local _, e = s:find("^[ \n\r\t]*", i); return e + 1 end
local dec
local function decStr(s, i)
  local out, j = {}, i + 1
  while true do
    local c = s:sub(j, j)
    if c == '"' then return table.concat(out), j + 1 end
    if c == "\\" then
      local n = s:sub(j + 1, j + 1)
      if n == "u" then
        local cp = tonumber(s:sub(j + 2, j + 5), 16)
        j = j + 6
        if cp >= 0xD800 and cp <= 0xDBFF and s:sub(j, j + 1) == "\\u" then
          local lo = tonumber(s:sub(j + 2, j + 5), 16)
          cp = 0x10000 + (cp - 0xD800) * 0x400 + (lo - 0xDC00)
          j = j + 6
        end
        out[#out + 1] = utf8.char(cp)
      else
        local m = { b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }
        out[#out + 1] = m[n] or n
        j = j + 2
      end
    elseif c == "" then error("unterminated string")
    else
      local k = s:find('[\\"]', j) or (#s + 1)
      out[#out + 1] = s:sub(j, k - 1)
      j = k
    end
  end
end
dec = function(s, i)
  i = skip(s, i)
  local c = s:sub(i, i)
  if c == "{" then
    local o = {}
    i = skip(s, i + 1)
    if s:sub(i, i) == "}" then return o, i + 1 end
    while true do
      local k; k, i = decStr(s, skip(s, i))
      i = skip(s, i)
      i = i + 1 -- :
      local v; v, i = dec(s, i)
      o[k] = v
      i = skip(s, i)
      local d = s:sub(i, i)
      i = i + 1
      if d == "}" then return o, i end
    end
  elseif c == "[" then
    local a = {}
    i = skip(s, i + 1)
    if s:sub(i, i) == "]" then return a, i + 1 end
    local n = 0
    while true do
      local v; v, i = dec(s, i)
      n = n + 1
      a[n] = v == nil and NULL or v
      i = skip(s, i)
      local d = s:sub(i, i)
      i = i + 1
      if d == "]" then return a, i end
    end
  elseif c == '"' then return decStr(s, i)
  elseif s:sub(i, i + 3) == "true" then return true, i + 4
  elseif s:sub(i, i + 4) == "false" then return false, i + 5
  elseif s:sub(i, i + 3) == "null" then return NULL, i + 4
  else
    local num = s:match("^-?%d+%.?%d*[eE]?[-+]?%d*", i)
    if not num or num == "" then error("bad json at " .. i) end
    return tonumber(num), i + #num
  end
end
function JSONmod.parse(self, s)
  local v = dec(s, 1)
  return v
end
JSON = JSONmod

-- console.log（游戏里的诊断日志，例如 [AdUI]）
if console == nil then console = { log = function(self, ...) print(...) end } end
