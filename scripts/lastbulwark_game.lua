local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Number = ____lualib.__TS__Number
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__ArraySort = ____lualib.__TS__ArraySort
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray
local __TS__NumberToFixed = ____lualib.__TS__NumberToFixed
local __TS__ArrayFrom = ____lualib.__TS__ArrayFrom
local __TS__ObjectValues = ____lualib.__TS__ObjectValues
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayConcat = ____lualib.__TS__ArrayConcat
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayPush = ____lualib.__TS__ArrayPush
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
function fitDraw(self, x, img, bx, by, bw, bh, maxK)
    if maxK == nil then
        maxK = 3
    end
    local k = math.min(maxK, bw / img.width, bh / img.height)
    local w = img.width * k
    local h = img.height * k
    x:drawImage(
        img,
        __ADD(bx, (bw - w) / 2),
        __ADD(by, bh) - h,
        w,
        h
    )
end
function genLevel(self, L)
    local ev = {}
    local total = math.floor(20 * 1.5 ^ (L - 1) * DR(
        _G,
        DF(_G).cnt,
        L
    ) + 0.5)
    local dur = 35 + L * 3
    local waves = math.max(
        4,
        math.floor(dur / 7 + 0.5)
    )
    do
        local w = 0
        while w < waves do
            local t = 3 + w * (dur / waves)
            local n = math.max(
                1,
                math.floor(total / waves * (0.6 + 0.8 * w / (waves - 1)) + 0.5)
            )
            do
                local i = 0
                while i < n do
                    local r = math.random()
                    local ____type = "rat"
                    local acc = 0
                    for ____, ____value in ipairs(MIX(_G, L)) do
                        local tp = ____value[1]
                        local pp = ____value[2]
                        acc = acc + pp
                        if r < acc then
                            ____type = tp
                            break
                        end
                    end
                    ev[#ev + 1] = {
                        t = t + math.random() * 2.5,
                        type = ____type,
                        lane = __TRUNC(math.random() * 5)
                    }
                    i = i + 1
                end
            end
            w = w + 1
        end
    end
    if L == MAX_LV then
        ev[#ev + 1] = {t = 13, type = "king", lane = 2}
    end
    return __TS__ArraySort(
        ev,
        function(____, a, b) return a.t - b.t end
    )
end
function checkAch(self)
    local any = false
    for ____, a in ipairs(ACH) do
        if not __T(SAVE.ach[a.id]) and __GE(
            achVal(_G, a),
            a.goal
        ) then
            SAVE.ach[a.id] = 1
            SAVE.seeds = SAVE.seeds + a.rew
            any = true
            toast(
                _G,
                ((("成就解锁：<b>" .. a.name) .. "</b>　+") .. tostring(a.rew)) .. " 芯片"
            )
        end
    end
    if any then
        persist(_G)
    end
end
function startLevel(self, L, keep)
    if not __T(keep) then
        SAVE.battle = NULL
        persist(_G)
    end
    if not __T(DIFF[SAVE.diff]) then
        SAVE.diff = "normal"
    end
    local ____ja_158 = keep
    if __T(____ja_158) then
        ____ja_158 = SAVE.battle
    end
    local ____ja_159 = ____ja_158
    if __T(____ja_159) then
        ____ja_159 = SAVE.battle.diff
    end
    local ____jo_160 = ____ja_159
    if not __T(____jo_160) then
        ____jo_160 = SAVE.diff
    end
    local dfc = DIFF[__IX(____jo_160)]
    local fenceMax = math.floor((100 + 50 * T(_G, "fence")) * dfc.fence + 0.5)
    local camp = SAVE.camp
    local function mkB(____, s)
        local ____temp_161
        if __T(s) and __T(UNIT[__IX(s.type)]) and unlocked(_G, s.type) then
            ____temp_161 = {
                type = s.type,
                lvl = clamp(
                    _G,
                    __TRUNC(s.lvl),
                    1,
                    3
                ),
                timer = UNIT[__IX(s.type)].every * 0.7,
                pulse = 0.3
            }
        else
            ____temp_161 = NULL
        end
        return ____temp_161
    end
    local grid = __TS__ArrayFrom(
        {length = ROWS},
        function() return __TS__ArrayFrom(
            {length = COLS},
            function() return NULL end
        ) end
    )
    local ____ja_162 = camp
    if __T(____ja_162) then
        ____ja_162 = camp.grid
    end
    local cg = ____ja_162
    if __T(cg) and __LEN(cg) == ROWS and __T(cg[1]) and __LEN(cg[1]) == COLS then
        do
            local r = 0
            while r < ROWS do
                do
                    local c = 0
                    while c < COLS do
                        grid[r + 1][c + 1] = mkB(_G, cg[r + 1][c + 1])
                        c = c + 1
                    end
                end
                r = r + 1
            end
        end
    elseif __T(cg) then
        local k = 0
        for ____, s in __TS__Iterator(__CM(cg, "flat")) do
            local b = mkB(_G, s)
            if __T(b) and k < ROWS * COLS then
                grid[__TRUNC(k / COLS) + 1][__MOD(k, COLS) + 1] = b
                k = k + 1
            end
        end
    end
    local tur = __TS__ArrayMap(
        {
            0,
            1,
            2,
            3,
            4
        },
        function(____, i)
            local ____temp_163
            if __T(camp) and __T(camp.tur) then
                ____temp_163 = camp.tur[i + 1]
            else
                ____temp_163 = 0
            end
            local s = ____temp_163
            if not __T(s) then
                return NULL
            end
            if type(s) == "number" then
                return newTur(
                    _G,
                    "gun",
                    clamp(_G, s, 1, 3)
                )
            end
            local ____TT_s_k_164
            if __T(TT[__IX(s.k)]) then
                ____TT_s_k_164 = newTur(
                    _G,
                    s.k,
                    clamp(
                        _G,
                        __TRUNC(s.l),
                        1,
                        3
                    )
                )
            else
                ____TT_s_k_164 = NULL
            end
            return ____TT_s_k_164
        end
    )
    local bought = {chick = 0, goose = 0, rabbit = 0, cow = 0}
    if __T(camp) and __T(camp.bought) then
        for k in pairs(bought) do
            bought[k] = __TRUNC(camp.bought[k])
        end
    end
    local ____L_168 = L
    local ____ja_165 = keep
    if __T(____ja_165) then
        ____ja_165 = SAVE.battle
    end
    local ____ja_166 = ____ja_165
    if __T(____ja_166) then
        ____ja_166 = SAVE.battle.diff
    end
    local ____jo_167 = ____ja_166
    if not __T(____jo_167) then
        ____jo_167 = SAVE.diff
    end
    G = {
        L = ____L_168,
        diff = ____jo_167,
        t = 0,
        events = NULL,
        evI = 0,
        gold = math.floor((90 + 30 * T(_G, "purse")) * dfc.gold + 0.5),
        fence = fenceMax,
        fenceMax = fenceMax,
        grid = grid,
        tur = tur,
        units = {},
        enemies = {},
        proj = {},
        rk = {},
        ep = {},
        parts = {},
        rings = {},
        fx = {},
        dying = {},
        kills = 0,
        sel = "chick",
        bought = bought,
        paused = false,
        speed = SAVE.opt.fast and 2 or 1,
        slow = 0,
        turMenu = -1,
        cdP = 0,
        cdS = 0,
        armed = false,
        shake = 0,
        flash = 0,
        banter = 4,
        over = false,
        endT = 0,
        won = false,
        cheer = false,
        decals = {},
        hitFlash = 0,
        statT = 0
    }
    G.events = genLevel(_G, L)
    G.total = __LEN(G.events)
    state = "play"
    drag = NULL
    hideAll(_G)
end
function boltPath(self, pts)
    local out = {pts[1]}
    do
        local i = 1
        while __LT(
            i,
            __LEN(pts)
        ) do
            local x0, y0 = table.unpack(pts[i - 1 + 1], 1, 2)
            local x1, y1 = table.unpack(pts[i + 1], 1, 2)
            do
                local k = 1
                while k <= 6 do
                    local t = k / 6
                    local ____temp_198
                    if k < 6 then
                        ____temp_198 = rand(_G, -6, 6)
                    else
                        ____temp_198 = 0
                    end
                    local j = ____temp_198
                    out[#out + 1] = {
                        __ADD(
                            __ADD(x0, (x1 - x0) * t),
                            j * 0.4
                        ),
                        __ADD(
                            __ADD(y0, (y1 - y0) * t),
                            j
                        )
                    }
                    k = k + 1
                end
            end
            i = i + 1
        end
    end
    return out
end
function damageFence(self, d)
    G.fence = math.max(0, G.fence - d)
    G.shake = math.min(
        1,
        __ADD(G.shake, 0.15)
    )
    G.hitFlash = 0.15
end
function finish(self)
    state = "result"
    local L = G.L
    local ____G_won_218
    if __T(G.won) then
        ____G_won_218 = __ADD(3, L)
    else
        ____G_won_218 = 0
    end
    local earned = math.floor(__ADD(
        math.floor(G.kills / 5),
        ____G_won_218
    ) * DF(_G).rew + 0.5)
    SAVE.seeds = SAVE.seeds + earned
    stAdd(_G, "chips", earned)
    if __T(G.won) and __GE(L, SAVE.maxL) and __LT(L, MAX_LV) then
        SAVE.maxL = __ADD(L, 1)
    end
    if __T(G.won) then
        stMax(_G, "maxWin", L)
        if __GE(L, 3) and __GE(G.fence, G.fenceMax) then
            stMax(_G, "perfect", 1)
        end
        SAVE.camp = {
            grid = __CM(
                G.grid,
                "map",
                function(____, row) return __CM(
                    row,
                    "map",
                    function(____, b)
                        local ____b_219
                        if __T(b) then
                            ____b_219 = {type = b.type, lvl = b.lvl}
                        else
                            ____b_219 = NULL
                        end
                        return ____b_219
                    end
                ) end
            ),
            bought = __TS__ObjectAssign({}, G.bought),
            tur = __CM(
                G.tur,
                "map",
                function(____, t)
                    local ____t_220
                    if __T(t) then
                        ____t_220 = {k = t.k, l = t.lvl}
                    else
                        ____t_220 = 0
                    end
                    return ____t_220
                end
            )
        }
    end
    SAVE.battle = NULL
    checkAch(_G)
    persist(_G)
    local ____temp_221
    if __T(G.won) and __LT(L, MAX_LV) then
        ____temp_221 = __ADD(L, 1)
    else
        ____temp_221 = L
    end
    local next = ____temp_221
    local ____G_won_222
    if __T(G.won) then
        ____G_won_222 = L == MAX_LV and "尸山巨人倒下了！" or ("第 " .. tostring(L)) .. " 夜守住了"
    else
        ____G_won_222 = "壁垒被攻破了"
    end
    local ____temp_224 = ((((("消灭敌人 " .. tostring(G.kills)) .. " 个，回收芯片 ") .. tostring(earned)) .. " 枚（共 ") .. tostring(SAVE.seeds)) .. " 枚）。"
    local ____G_won_223
    if __T(G.won) then
        ____G_won_223 = ((tostring(campCount(_G)) .. " 座营房、") .. tostring(campTur(_G))) .. " 座炮塔原样保留到下一夜。"
    else
        ____G_won_223 = "营房和炮塔恢复到这一夜开始时的样子。去避难所升级后再来，重打前几夜也能攒芯片。"
    end
    local ____temp_226 = ____temp_224 .. ____G_won_223
    local ____next_227 = next
    local ____temp_225
    if __T(G.won) and __LT(L, MAX_LV) then
        ____temp_225 = ("开始第 " .. tostring(next)) .. " 夜"
    else
        ____temp_225 = "再战一次"
    end
    resultInfo = {title = ____G_won_222, text = ____temp_226, next = ____next_227, nextLabel = ____temp_225}
    show(_G, "result")
end
function hideAll(self)
    GUI.screen = NULL
    GUI.press = NULL
end
function show(self, id)
    GUI.screen = id
    GUI.scrollY = 0
    GUI.press = NULL
    GUI.codexFi = 0
end
function goMenu(self)
    state = "menu"
    G = NULL
    drag = NULL
    show(_G, "menu")
end
function newGame(self)
    local k = DEF(_G)
    for ____, f in ipairs({"ach", "seen", "st", "opt"}) do
        k[f] = SAVE[f]
    end
    SAVE = k
    persist(_G)
    pickL = 1
end
function toast(self, html)
    local ____GUI_toastQ_228 = GUI.toastQ
    ____GUI_toastQ_228[#____GUI_toastQ_228 + 1] = html
end
function ask(self, title, msg, yes, fn)
    local ____title_230 = title
    local ____msg_231 = msg
    local ____jo_229 = yes
    if not __T(____jo_229) then
        ____jo_229 = "确定"
    end
    GUI.ask = {title = ____title_230, msg = ____msg_231, yes = ____jo_229, fn = fn}
    GUI.press = NULL
end
function uFont(self, size)
    ctx.font = (tostring(size) .. "px ") .. FONT
end
function uText(self, s, x, y, col, size, align, shadow, base)
    if align == nil then
        align = "left"
    end
    if shadow == nil then
        shadow = 0
    end
    if base == nil then
        base = "middle"
    end
    uFont(_G, size)
    ctx.textAlign = align
    ctx.textBaseline = base
    if __T(shadow) then
        ctx.fillStyle = UC.edge
        ctx:fillText(
            s,
            __ADD(x, shadow),
            __ADD(y, shadow)
        )
    end
    ctx.fillStyle = col
    ctx:fillText(s, x, y)
end
function uRect(self, col, x, y, w, h)
    ctx.fillStyle = col
    ctx:fillRect(x, y, w, h)
end
function uFrame(self, x, y, w, h, fill, edge, bw)
    if edge == nil then
        edge = UC.edge
    end
    if bw == nil then
        bw = 2
    end
    uRect(
        _G,
        edge,
        x,
        y,
        w,
        h
    )
    uRect(
        _G,
        fill,
        __ADD(x, bw),
        __ADD(y, bw),
        w - bw * 2,
        h - bw * 2
    )
end
function uWrap(self, s, size, maxW)
    return PF_wrapText(s, size, maxW)
end
function uPara(self, s, x, y, maxW, col, size, lh, align)
    if align == nil then
        align = "left"
    end
    local ls = uWrap(_G, s, size, maxW)
    __CM(
        ls,
        "forEach",
        function(____, l, i)
            local ____uText_235 = uText
            local ____G_233 = _G
            local ____l_234 = l
            local ____temp_232
            if align == "center" then
                ____temp_232 = __ADD(x, maxW / 2)
            else
                ____temp_232 = x
            end
            return ____uText_235(
                ____G_233,
                ____l_234,
                ____temp_232,
                __ADD(
                    __ADD(y, i * lh),
                    lh / 2
                ),
                col,
                size,
                align
            )
        end
    )
    return __LEN(ls) * lh
end
function uHit(self, key, x, y, w, h, fn, o)
    local ____GUI_hits_238 = GUI.hits
    local ____temp_237 = {
        key = key,
        x = x,
        y = y,
        w = w,
        h = h,
        fn = fn
    }
    local ____jo_236 = o
    if not __T(____jo_236) then
        ____jo_236 = {}
    end
    ____GUI_hits_238[#____GUI_hits_238 + 1] = __TS__ObjectAssign(____temp_237, ____jo_236)
end
function uPressed(self, key)
    local ____ja_239 = GUI.press
    if __T(____ja_239) then
        ____ja_239 = GUI.press.key == key
    end
    local ____ja_240 = ____ja_239
    if __T(____ja_240) then
        ____ja_240 = not __T(GUI.press.moved)
    end
    return ____ja_240
end
function uBtn(self, key, label, x, y, w, h, fn, cls, size, disabled)
    if cls == nil then
        cls = ""
    end
    if size == nil then
        size = 18
    end
    if disabled == nil then
        disabled = false
    end
    local ____ja_241 = uPressed(_G, key)
    if __T(____ja_241) then
        ____ja_241 = not disabled
    end
    local pr = ____ja_241
    local dy = pr and 3 or 0
    ctx.globalAlpha = disabled and 0.45 or 1
    uRect(
        _G,
        UC.edge,
        x,
        __ADD(y, 4),
        w,
        h
    )
    uRect(
        _G,
        UC.edge,
        x,
        __ADD(y, dy),
        w,
        h
    )
    local ____uRect_244 = uRect
    local ____G_243 = _G
    local ____jo_242 = BTNC[cls]
    if not __T(____jo_242) then
        ____jo_242 = UC.gold
    end
    ____uRect_244(
        ____G_243,
        ____jo_242,
        __ADD(x, 3),
        __ADD(
            __ADD(y, 3),
            dy
        ),
        w - 6,
        h - 6
    )
    local ____uText_247 = uText
    local ____array_246 = __TS__SparseArrayNew(
        _G,
        label,
        __ADD(x, w / 2),
        __ADD(
            __ADD(
                __ADD(y, h / 2),
                dy
            ),
            1
        )
    )
    local ____temp_245
    if cls == "ghost" then
        ____temp_245 = UC.ink
    else
        ____temp_245 = "#0b0e12"
    end
    __TS__SparseArrayPush(____array_246, ____temp_245, size, "center")
    ____uText_247(__TS__SparseArraySpread(____array_246))
    ctx.globalAlpha = 1
    if not disabled and __T(fn) then
        uHit(
            _G,
            key,
            x,
            y,
            w,
            __ADD(h, 4),
            fn
        )
    end
end
function uChip(self, key, label, x, y, w, h, fn, on, onCol, txtCol, size, disabled)
    if size == nil then
        size = 16
    end
    if disabled == nil then
        disabled = false
    end
    ctx.globalAlpha = disabled and 0.35 or 1
    local ____uFrame_250 = uFrame
    local ____array_249 = __TS__SparseArrayNew(
        _G,
        x,
        y,
        w,
        h
    )
    local ____on_248
    if __T(on) then
        ____on_248 = onCol
    else
        ____on_248 = UC.dark
    end
    __TS__SparseArrayPush(____array_249, ____on_248)
    ____uFrame_250(__TS__SparseArraySpread(____array_249))
    uText(
        _G,
        label,
        __ADD(x, w / 2),
        __ADD(
            __ADD(y, h / 2),
            1
        ),
        __T(on) and "#0b0e12" or txtCol,
        size,
        "center"
    )
    ctx.globalAlpha = 1
    if not disabled and __T(fn) then
        uHit(
            _G,
            key,
            x,
            y,
            w,
            h,
            fn
        )
    end
end
function uStripe(self, x, y, w, h)
    ctx:save()
    ctx:beginPath()
    ctx:rect(x, y, w, h)
    ctx:clip()
    uRect(
        _G,
        UC.edge,
        x,
        y,
        w,
        h
    )
    ctx.fillStyle = UC.gold
    do
        local i = __TS__Number(-h)
        while __LT(
            i,
            __ADD(w, h)
        ) do
            ctx:beginPath()
            ctx:moveTo(
                __ADD(x, i),
                __ADD(y, h)
            )
            ctx:lineTo(
                __ADD(
                    __ADD(x, i),
                    h
                ),
                y
            )
            ctx:lineTo(
                __ADD(
                    __ADD(
                        __ADD(x, i),
                        h
                    ),
                    8
                ),
                y
            )
            ctx:lineTo(
                __ADD(
                    __ADD(x, i),
                    8
                ),
                __ADD(y, h)
            )
            ctx:closePath()
            __CM(ctx, "fill")
            i = i + 16
        end
    end
    ctx:restore()
end
function uCard(self, w, h, bg)
    if bg == nil then
        bg = UC.panel
    end
    local ____jo_251 = GUI.ncw
    if not __T(____jo_251) then
        ____jo_251 = 0
    end
    GUI.ncw = math.max(____jo_251, w)
    local ____jo_252 = GUI.nch
    if not __T(____jo_252) then
        ____jo_252 = 0
    end
    GUI.nch = math.max(
        ____jo_252,
        __ADD(h, 5)
    )
    local x = math.floor((W - w) / 2 + 0.5)
    local y = math.floor((H - h) / 2 + 0.5)
    uRect(
        _G,
        UC.edge,
        x,
        y + 5,
        w,
        h
    )
    uRect(
        _G,
        UC.edge,
        x,
        y,
        w,
        h
    )
    uRect(
        _G,
        UC.inner,
        x + 3,
        y + 3,
        w - 6,
        h - 6
    )
    uRect(
        _G,
        bg,
        x + 6,
        y + 6,
        w - 12,
        h - 12
    )
    uStripe(
        _G,
        x,
        y,
        w,
        6
    )
    return {x = x, y = y, w = w, h = h}
end
function uTitle(self, s, c, y)
    uText(
        _G,
        s,
        __ADD(c.x, c.w / 2),
        y,
        UC.gold,
        28,
        "center",
        3
    )
end
function uDim(self)
    uRect(
        _G,
        "rgba(5,6,10,.76)",
        0,
        0,
        W,
        H
    )
    uHit(
        _G,
        "dim",
        0,
        0,
        W,
        H,
        NULL
    )
end
function uScroll(self, x, y, w, h, fn)
    ctx:save()
    ctx:beginPath()
    ctx:rect(x, y, w, h)
    ctx:clip()
    local hits0 = #GUI.hits
    local ch = fn(_G, y - GUI.scrollY)
    ctx:restore()
    do
        local i = hits0
        while i < #GUI.hits do
            local hb = GUI.hits[i + 1]
            local y0 = math.max(hb.y, y)
            local y1 = math.min(
                __ADD(hb.y, hb.h),
                __ADD(y, h)
            )
            if y1 <= y0 then
                hb.dead = true
            else
                hb.y = y0
                hb.h = y1 - y0
            end
            i = i + 1
        end
    end
    GUI.hits = __TS__ArrayFilter(
        GUI.hits,
        function(____, hb) return not __T(hb.dead) end
    )
    GUI.scrollMax = math.max(0, ch - h)
    GUI.scrollY = clamp(_G, GUI.scrollY, 0, GUI.scrollMax)
    GUI.view = {x = x, y = y, w = w, h = h}
    if GUI.scrollMax > 0 then
        local th = math.max(24, h * h / ch)
        local ty = __ADD(y, (h - th) * GUI.scrollY / GUI.scrollMax)
        uRect(
            _G,
            "rgba(255,255,255,.08)",
            __ADD(x, w) - 5,
            y,
            4,
            h
        )
        uRect(
            _G,
            UC.muted,
            __ADD(x, w) - 5,
            ty,
            4,
            th
        )
    end
end
function uMini(self, img, x, y, w, h, flip, maxK)
    ctx:save()
    if __T(flip) then
        ctx:translate(
            __ADD(x * 2, w),
            0
        )
        ctx:scale(-1, 1)
    end
    local ____fitDraw_255 = fitDraw
    local ____array_254 = __TS__SparseArrayNew(
        _G,
        ctx,
        img,
        __ADD(x, 4),
        __ADD(y, 3),
        w - 8,
        h - 6
    )
    local ____jo_253 = maxK
    if not __T(____jo_253) then
        ____jo_253 = 2
    end
    __TS__SparseArrayPush(____array_254, ____jo_253)
    ____fitDraw_255(__TS__SparseArraySpread(____array_254))
    ctx:restore()
end
function drawMenuUI(self)
    ctx.fillStyle = "rgba(5,6,10,.3)"
    ctx:fillRect(W * 0.25, 0, W * 0.5, H)
    ctx.fillStyle = "rgba(5,6,10,.15)"
    ctx:fillRect(W * 0.12, 0, W * 0.13, H)
    ctx:fillRect(W * 0.75, 0, W * 0.13, H)
    local pr = hasProg(_G)
    local cw = 560
    local ch = pr and 476 or 426
    local c = uCard(_G, cw, ch, "rgba(26,32,38,.9)")
    local y = c.y + 60
    PF_letterSpacing(ctx, 6)
    uText(
        _G,
        "终焉壁垒",
        c.x + c.w / 2 + 8,
        y,
        UC.edge,
        66,
        "center"
    )
    uText(
        _G,
        "终焉壁垒",
        c.x + c.w / 2 + 4,
        y - 4,
        UC.rust,
        66,
        "center"
    )
    uText(
        _G,
        "终焉壁垒",
        c.x + c.w / 2,
        y - 8,
        UC.gold,
        66,
        "center"
    )
    PF_letterSpacing(ctx, 22)
    uText(
        _G,
        "亡潮",
        c.x + c.w / 2 + 11,
        y + 52,
        UC.leaf,
        26,
        "center",
        2
    )
    PF_letterSpacing(ctx, 0)
    y = y + 86
    uText(
        _G,
        "2049 年，灰烬瘟疫烧光了文明。尸潮夜夜冲击荒原上的第七避难所。",
        c.x + c.w / 2,
        y,
        UC.muted,
        14,
        "center"
    )
    y = y + 22
    local bx = c.x + (c.w - 440) / 2
    local bw = 215
    if pr then
        local bt = SAVE.battle
        local ____uBtn_258 = uBtn
        local ____G_257 = _G
        local ____bt_256
        if __T(bt) then
            ____bt_256 = ("继续战斗 · 第 " .. tostring(bt.L)) .. " 夜"
        else
            ____bt_256 = ("继续征程 · 最远第 " .. tostring(SAVE.maxL)) .. " 夜"
        end
        ____uBtn_258(
            ____G_257,
            "mResume",
            ____bt_256,
            bx,
            y,
            440,
            44,
            function()
                if __T(SAVE.battle) then
                    resumeBattle(_G)
                else
                    pickL = SAVE.maxL
                    show(_G, "select")
                end
            end,
            "",
            22
        )
        y = y + 50
    end
    uBtn(
        _G,
        "mStart",
        "开始游戏",
        bx,
        y,
        440,
        44,
        function()
            local function go()
                newGame(_G)
                show(_G, "select")
            end
            if hasProg(_G) then
                ask(
                    _G,
                    "开始新游戏",
                    "开始新游戏会把一切重置：营房、炮塔、芯片、避难所升级、已解锁的夜晚和未完成的战斗都会清空（成就、图鉴和存档槽里的存档保留）。",
                    "重新开始",
                    go
                )
            else
                go(_G)
            end
        end,
        "",
        22
    )
    y = y + 50
    local grid = {
        {
            "mShop",
            "避难所升级",
            "alt",
            function()
                backTo = "menu"
                show(_G, "shop")
            end
        },
        {
            "mCodex",
            "图鉴",
            "cy",
            function() return show(_G, "codex") end
        },
        {
            "mAch",
            "成就",
            "cy",
            function() return show(_G, "ach") end
        },
        {
            "mSlots",
            "存档",
            "ghost",
            function()
                slotsFrom = "menu"
                show(_G, "slots")
            end
        },
        {
            "mHelp",
            "玩法说明",
            "ghost",
            function() return show(_G, "help") end
        },
        {
            "mSet",
            "设置",
            "ghost",
            function() return show(_G, "settings") end
        }
    }
    __TS__ArrayForEach(
        grid,
        function(____, ____bindingPattern0, i)
            local fn
            local cl
            local l
            local k
            k = ____bindingPattern0[1]
            l = ____bindingPattern0[2]
            cl = ____bindingPattern0[3]
            fn = ____bindingPattern0[4]
            return uBtn(
                _G,
                k,
                l,
                bx + __MOD(i, 2) * (bw + 10),
                y + math.floor(i / 2) * 48,
                bw,
                40,
                fn,
                cl
            )
        end
    )
    y = y + 150
    local done = #__TS__ArrayFilter(
        ACH,
        function(____, a) return SAVE.ach[a.id] end
    )
    uText(
        _G,
        ((((((("芯片 " .. tostring(SAVE.seeds)) .. " 枚　·　成就 ") .. tostring(done)) .. "/") .. tostring(#ACH)) .. "　·　最远第 ") .. tostring(SAVE.maxL)) .. " 夜",
        c.x + c.w / 2,
        y,
        UC.muted,
        14,
        "center"
    )
end
function drawSelectUI(self)
    uDim(_G)
    if not __T(DIFF[SAVE.diff]) then
        SAVE.diff = "normal"
    end
    pickL = clamp(_G, pickL, 1, SAVE.maxL)
    local c = uCard(_G, 860, 512)
    local y = c.y + 34
    uTitle(_G, "出征准备", c, y)
    y = y + 34
    uPara(
        _G,
        "选择要守的夜晚。守住一夜，营房和炮塔原样保留到下一夜；重打前几夜也能攒芯片。",
        c.x + 40,
        y - 10,
        c.w - 80,
        UC.muted,
        14,
        20,
        "center"
    )
    y = y + 26
    local dw = 78
    local dg = 6
    local dx0 = c.x + c.w / 2 - (dw * 4 + dg * 3) / 2 + 24
    uText(
        _G,
        "难度：",
        dx0 - 8,
        y + 16,
        UC.muted,
        14,
        "right"
    )
    __TS__ArrayForEach(
        DK,
        function(____, k, i)
            local d = DIFF[k]
            local on = k == SAVE.diff
            local x = dx0 + i * (dw + dg)
            uRect(
                _G,
                d.col,
                x,
                y,
                dw,
                32
            )
            local ____uRect_261 = uRect
            local ____G_260 = _G
            local ____on_259
            if on then
                ____on_259 = d.col
            else
                ____on_259 = UC.dark
            end
            ____uRect_261(
                ____G_260,
                ____on_259,
                x + 2,
                y + 2,
                dw - 4,
                28
            )
            uText(
                _G,
                d.name,
                x + dw / 2,
                y + 17,
                on and "#0b0e12" or d.col,
                15,
                "center"
            )
            uHit(
                _G,
                "d" .. k,
                x,
                y,
                dw,
                32,
                function()
                    SAVE.diff = k
                    persist(_G)
                end
            )
        end
    )
    y = y + 40
    local lw = 40
    local lg = 6
    local lx0 = c.x + c.w / 2 - (lw * MAX_LV + lg * (MAX_LV - 1)) / 2
    do
        local i0 = 1
        while i0 <= MAX_LV do
            local i = i0
            local x = lx0 + (i - 1) * (lw + lg)
            uChip(
                _G,
                __ADD("lv", i),
                tostring(i),
                x,
                y,
                lw,
                34,
                function()
                    pickL = i
                end,
                i == pickL,
                UC.cyan,
                UC.ink,
                16,
                i > SAVE.maxL
            )
            i0 = i0 + 1
        end
    end
    y = y + 44
    local L = pickL
    local dd = DIFF[SAVE.diff]
    local total = math.floor(20 * 1.5 ^ (L - 1) * DR(_G, dd.cnt, L) + 0.5)
    local kinds = {"rat"}
    if L >= 2 then
        __TS__ArrayPush(kinds, "runner", "crawler")
    end
    if L >= 3 then
        kinds[#kinds + 1] = "beetle"
    end
    if L >= 4 then
        kinds[#kinds + 1] = "crow"
    end
    if L >= 5 then
        kinds[#kinds + 1] = "spitter"
    end
    if L >= 7 then
        kinds[#kinds + 1] = "brute"
    end
    if L == MAX_LV then
        kinds[#kinds + 1] = "king"
    end
    local bw = 640
    local bh = 196
    local bxx = c.x + (c.w - bw) / 2
    uFrame(
        _G,
        bxx,
        y,
        bw,
        bh,
        UC.dark
    )
    uFont(_G, 17)
    local p1 = ("第 " .. tostring(L)) .. " 夜 · "
    local p3 = (" · 预计尸潮约 " .. tostring(total)) .. " 只"
    local w1 = ctx:measureText(p1).width
    local w2 = ctx:measureText(dd.name).width
    local w3 = ctx:measureText(p3).width
    local sx = bxx + bw / 2 - __ADD(
        __ADD(w1, w2),
        w3
    ) / 2
    uText(
        _G,
        p1,
        sx,
        y + 18,
        UC.gold,
        17
    )
    uText(
        _G,
        dd.name,
        __ADD(sx, w1),
        y + 18,
        dd.col,
        17
    )
    uText(
        _G,
        p3,
        __ADD(
            __ADD(sx, w1),
            w2
        ),
        y + 18,
        UC.gold,
        17
    )
    uText(
        _G,
        dd.desc,
        bxx + bw / 2,
        y + 40,
        UC.muted,
        13,
        "center"
    )
    local n = #kinds
    local cw = 66
    local cg = 8
    local cx0 = bxx + bw / 2 - (cw * n + cg * (n - 1)) / 2
    __TS__ArrayForEach(
        kinds,
        function(____, t, i)
            local x = cx0 + i * (cw + cg)
            uFrame(
                _G,
                x,
                y + 54,
                cw,
                54,
                "#262d34"
            )
            local img = trimC(_G, SPR[t].idle[1].c)
            if not __T(SAVE.seen[t]) then
                img = darkOf(_G, img)
            end
            uMini(
                _G,
                img,
                x + 1,
                y + 55,
                cw - 2,
                52,
                true,
                t == "king" and 1 or 2
            )
            local ____uText_264 = uText
            local ____G_263 = _G
            local ____SAVE_seen_t_262
            if __T(SAVE.seen[t]) then
                ____SAVE_seen_t_262 = ENEMY[t].name
            else
                ____SAVE_seen_t_262 = "？？？"
            end
            ____uText_264(
                ____G_263,
                ____SAVE_seen_t_262,
                x + cw / 2,
                y + 118,
                UC.muted,
                12,
                "center"
            )
        end
    )
    uPara(
        _G,
        BANTER[L],
        bxx + 16,
        y + 132,
        bw - 32,
        UC.muted,
        14,
        20,
        "center"
    )
    if L == MAX_LV then
        uText(
            _G,
            "警告：尸山巨人将在今夜出现！",
            bxx + bw / 2,
            y + 176,
            "#ff5a4a",
            14,
            "center"
        )
    end
    y = y + (bh + 12)
    local b1 = 190
    local b2 = 150
    local b3 = 150
    local gap = 10
    local tx = c.x + c.w / 2 - (b1 + b2 + b3 + gap * 2) / 2
    uBtn(
        _G,
        "bStart",
        ("出发 · 第 " .. tostring(pickL)) .. " 夜",
        tx,
        y,
        b1,
        40,
        function() return startLevel(_G, pickL) end
    )
    uBtn(
        _G,
        "bSelShop",
        "避难所升级",
        tx + b1 + gap,
        y,
        b2,
        40,
        function()
            backTo = "select"
            show(_G, "shop")
        end,
        "alt"
    )
    uBtn(
        _G,
        "bSelBack",
        "返回主菜单",
        tx + b1 + b2 + gap * 2,
        y,
        b3,
        40,
        function() return show(_G, "menu") end,
        "ghost"
    )
    local n2 = campCount(_G)
    local nt = campTur(_G)
    local ____uText_268 = uText
    local ____G_267 = _G
    local ____temp_266 = ("芯片：" .. tostring(SAVE.seeds)) .. " 枚"
    local ____temp_265
    if __T(n2) or __T(nt) then
        ____temp_265 = ((("　·　已保留营房 " .. tostring(n2)) .. " 座、炮塔 ") .. tostring(nt)) .. " 座"
    else
        ____temp_265 = ""
    end
    ____uText_268(
        ____G_267,
        ____temp_266 .. ____temp_265,
        c.x + c.w / 2,
        y + 58,
        UC.muted,
        14,
        "center"
    )
end
function drawShopUI(self)
    uDim(_G)
    local c = uCard(_G, 980, 520)
    local y = c.y + 34
    uTitle(_G, "避难所升级", c, y)
    y = y + 30
    uText(
        _G,
        ("芯片：" .. tostring(SAVE.seeds)) .. " 枚。消灭敌人、过关和成就都能拿芯片。",
        c.x + c.w / 2,
        y,
        UC.muted,
        14,
        "center"
    )
    y = y + 18
    uFont(_G, 16)
    local tws = __TS__ArrayMap(
        CATS,
        function(____, ____bindingPattern0)
            local nm
            local id = ____bindingPattern0[1]
            nm = ____bindingPattern0[2]
            return __ADD(
                ctx:measureText(nm).width,
                30
            )
        end
    )
    local tot = __ADD(
        __TS__ArrayReduce(
            tws,
            function(____, a, b) return __ADD(a, b) end,
            0
        ),
        6 * (#CATS - 1)
    )
    local tx = c.x + c.w / 2 - tot / 2
    __TS__ArrayForEach(
        CATS,
        function(____, ____bindingPattern0, i)
            local nm
            local id
            id = ____bindingPattern0[1]
            nm = ____bindingPattern0[2]
            local on = id == shopCat
            uChip(
                _G,
                "t" .. id,
                nm,
                tx,
                y,
                tws[i + 1],
                30,
                function()
                    shopCat = id
                    GUI.scrollY = 0
                end,
                on,
                UC.gold,
                UC.muted
            )
            if __TS__ArraySome(
                TAL,
                function(____, t)
                    local ____ja_272 = t.cat == id
                    if __T(____ja_272) then
                        ____ja_272 = canBuy(_G, t)
                    end
                    return ____ja_272
                end
            ) then
                uRect(
                    _G,
                    UC.edge,
                    __ADD(tx, tws[i + 1]) - 11,
                    y + 3,
                    8,
                    8
                )
                uRect(
                    _G,
                    UC.leaf,
                    __ADD(tx, tws[i + 1]) - 10,
                    y + 4,
                    6,
                    6
                )
            end
            tx = tx + __ADD(tws[i + 1], 6)
        end
    )
    y = y + 40
    local vx = c.x + 22
    local vw = c.w - 44
    local vh = __ADD(c.y, c.h) - y - 64
    uScroll(
        _G,
        vx,
        y,
        vw,
        vh,
        function(____, y0)
            local list = __TS__ArrayFilter(
                TAL,
                function(____, t) return t.cat == shopCat end
            )
            local cols = 4
            local gw = (vw - 8 - 8 * (cols - 1)) / cols
            local rowH = {}
            local hs = {}
            __TS__ArrayForEach(
                list,
                function(____, t, i)
                    local lines = __LEN(uWrap(_G, t.desc, 13, gw - 16))
                    hs[#hs + 1] = 52 + lines * 17
                end
            )
            do
                local r = 0
                while r * cols < #list do
                    rowH[#rowH + 1] = math.max(table.unpack(__TS__ArraySlice(hs, r * cols, r * cols + cols)))
                    r = r + 1
                end
            end
            local yy = y0
            __TS__ArrayForEach(
                list,
                function(____, t, i)
                    local col = __MOD(i, cols)
                    local row = math.floor(i / cols)
                    if col == 0 and row > 0 then
                        yy = yy + (rowH[row] + 8)
                    end
                    local x = vx + col * (gw + 8)
                    local hh = rowH[row + 1]
                    local r = T(_G, t.id)
                    local max = __GE(r, t.max)
                    local cost = t.cost * __ADD(r, 1)
                    local ____jo_273 = not __T(t.req)
                    if not __T(____jo_273) then
                        ____jo_273 = __GT(
                            T(_G, t.req),
                            0
                        )
                    end
                    local reqOk = ____jo_273
                    local ____ja_274 = not max
                    if __T(____ja_274) then
                        ____ja_274 = reqOk
                    end
                    local ____ja_275 = ____ja_274
                    if __T(____ja_275) then
                        ____ja_275 = SAVE.seeds >= cost
                    end
                    local can = ____ja_275
                    ctx.globalAlpha = (can or max) and 1 or 0.55
                    local ____uFrame_278 = uFrame
                    local ____array_277 = __TS__SparseArrayNew(
                        _G,
                        x,
                        yy,
                        gw,
                        hh,
                        UC.dark
                    )
                    local ____max_276
                    if max then
                        ____max_276 = UC.leaf
                    else
                        ____max_276 = UC.edge
                    end
                    __TS__SparseArrayPush(____array_277, ____max_276)
                    ____uFrame_278(__TS__SparseArraySpread(____array_277))
                    uText(
                        _G,
                        t.name,
                        x + 10,
                        __ADD(yy, 16),
                        UC.cyan,
                        16
                    )
                    local lh = uPara(
                        _G,
                        t.desc,
                        x + 10,
                        __ADD(yy, 28),
                        gw - 16,
                        UC.muted,
                        13,
                        17
                    )
                    local ____uText_281 = uText
                    local ____array_280 = __TS__SparseArrayNew(
                        _G,
                        max and "已满级" or (not reqOk and "需先解锁盾兵营" or (((tostring(cost) .. " 芯片　") .. tostring(r)) .. "/") .. tostring(t.max)),
                        x + 10,
                        __ADD(
                            __ADD(yy, 40),
                            lh
                        )
                    )
                    local ____max_279
                    if max then
                        ____max_279 = UC.leaf
                    else
                        ____max_279 = UC.ink
                    end
                    __TS__SparseArrayPush(____array_280, ____max_279, 13)
                    ____uText_281(__TS__SparseArraySpread(____array_280))
                    ctx.globalAlpha = 1
                    uHit(
                        _G,
                        "tal" .. t.id,
                        x,
                        yy,
                        gw,
                        hh,
                        function()
                            if not can then
                                return
                            end
                            SAVE.seeds = SAVE.seeds - cost
                            SAVE.tal[t.id] = __ADD(r, 1)
                            persist(_G)
                            checkAch(_G)
                        end,
                        {scroll = true}
                    )
                end
            )
            local ____list_length_282
            if __T(#list) then
                ____list_length_282 = yy - y0 + rowH[#rowH]
            else
                ____list_length_282 = 0
            end
            return ____list_length_282
        end
    )
    uBtn(
        _G,
        "bShopBack",
        "返回",
        c.x + c.w / 2 - 60,
        __ADD(c.y, c.h) - 54,
        120,
        40,
        function() return show(_G, backTo) end
    )
end
function drawResultUI(self)
    uDim(_G)
    local ____jo_283 = resultInfo
    if not __T(____jo_283) then
        ____jo_283 = {title = "", text = "", next = 1, nextLabel = "再战一次"}
    end
    local R = ____jo_283
    local nl = __LEN(uWrap(_G, R.text, 16, 540))
    local c = uCard(_G, 620, 170 + nl * 24)
    local y = c.y + 40
    uTitle(_G, R.title, c, y)
    y = y + 34
    local lh = uPara(
        _G,
        R.text,
        c.x + 40,
        y,
        c.w - 80,
        UC.ink,
        16,
        24,
        "center"
    )
    y = y + (lh + 20)
    local b1 = 170
    local b2 = 150
    local b3 = 120
    local gap = 10
    local tx = c.x + c.w / 2 - (b1 + b2 + b3 + gap * 2) / 2
    uBtn(
        _G,
        "rNext",
        R.nextLabel,
        tx,
        y,
        b1,
        40,
        function() return startLevel(_G, R.next) end
    )
    uBtn(
        _G,
        "rShop",
        "避难所升级",
        tx + b1 + gap,
        y,
        b2,
        40,
        function()
            backTo = "result"
            show(_G, "shop")
        end,
        "alt"
    )
    uBtn(
        _G,
        "rHome",
        "主菜单",
        tx + b1 + b2 + gap * 2,
        y,
        b3,
        40,
        goMenu,
        "ghost"
    )
end
function codexEntries(self)
    if codexTab == "unit" then
        return __TS__ArrayMap(
            TYPES,
            function(____, t)
                local u = UNIT[t]
                local ____jo_284 = DEV_CODEX_ALL
                if not __T(____jo_284) then
                    ____jo_284 = unlocked(_G, t)
                end
                local ok = ____jo_284
                local S1 = SPR[t .. "1"]
                local seq = {}
                do
                    local l = 1
                    while l <= 3 do
                        local SP = SPR[__ADD(t, l)]
                        for ____, f in __TS__Iterator(SP.idle) do
                            seq[#seq + 1] = f.c
                        end
                        for ____, f in __TS__Iterator(SP.walk) do
                            seq[#seq + 1] = f.c
                        end
                        for ____, f in __TS__Iterator(SP.walk) do
                            seq[#seq + 1] = f.c
                        end
                        for ____, f in __TS__Iterator(SP.atk) do
                            seq[#seq + 1] = f.c
                        end
                        l = l + 1
                    end
                end
                local function st3(____, a)
                    return table.concat(
                        __TS__ArrayMap(
                            TM,
                            function(____, m) return __TS__Number(__TS__NumberToFixed(a * m, 1)) end
                        ),
                        "/"
                    )
                end
                local ____ok_285
                if ok then
                    ____ok_285 = u.cn
                else
                    ____ok_285 = "？？？"
                end
                local ____ok_286
                if ok then
                    ____ok_286 = u.desc
                else
                    ____ok_286 = "在避难所升级「建筑」中解锁。"
                end
                local ____ok_287
                if ok then
                    ____ok_287 = ((((("1/2/3 级 生命 " .. st3(_G, u.hp)) .. " · 攻击 ") .. st3(_G, u.dmg)) .. " · 移速 ") .. spdTag(_G, u.spd)) .. (__T(u.ranged) and " · 远程" or "")
                else
                    ____ok_287 = ""
                end
                return {
                    name = ____ok_285,
                    desc = ____ok_286,
                    stats = ____ok_287,
                    lock = not ok,
                    seq = seq,
                    ax = S1.ax,
                    ay = S1.ay,
                    k = t == "cow" and 0.9 or 1.3,
                    tl = 16
                }
            end
        )
    end
    if codexTab == "enemy" then
        return __TS__ArrayMap(
            ELIST,
            function(____, t)
                local e = ENEMY[t]
                local SP = SPR[t]
                local ____jo_288 = DEV_CODEX_ALL
                if not __T(____jo_288) then
                    ____jo_288 = not not __T(SAVE.seen[t])
                end
                local ok = ____jo_288
                local seq = {}
                for ____, a in ipairs({
                    SP.idle,
                    SP.idle,
                    SP.walk,
                    SP.walk,
                    SP.atk
                }) do
                    for ____, f in __TS__Iterator(a) do
                        seq[#seq + 1] = f.c
                    end
                end
                local ____ok_289
                if ok then
                    ____ok_289 = e.name
                else
                    ____ok_289 = "？？？"
                end
                local ____ok_290
                if ok then
                    ____ok_290 = e.desc
                else
                    ____ok_290 = "尚未遭遇。"
                end
                local ____ok_291
                if ok then
                    ____ok_291 = ((((("生命 " .. tostring(e.hp)) .. " · 攻击 ") .. tostring(e.dmg)) .. " · 移速 ") .. spdTag(_G, e.spd)) .. (__T(e.fly) and " · 飞行" or "")
                else
                    ____ok_291 = ""
                end
                return {
                    name = ____ok_289,
                    desc = ____ok_290,
                    stats = ____ok_291,
                    lock = not ok,
                    flip = true,
                    seq = seq,
                    ax = SP.ax,
                    ay = SP.ay,
                    k = t == "king" and 0.45 or ((t == "beetle" or t == "brute") and 1.05 or 1.3),
                    fy = t == "crow" and -10 or 0
                }
            end
        )
    end
    if codexTab == "tur" then
        return __TS__ArrayMap(
            TKS,
            function(____, k) return {
                name = TT[k].name,
                desc = TT[k].desc,
                stats = (("造价 " .. tostring(TT[k].cost)) .. " 起 · 射程 ") .. tostring(TT[k].range),
                seq = __TS__ArrayMap(
                    {
                        0,
                        0,
                        0,
                        0,
                        0,
                        0,
                        1,
                        1,
                        1,
                        1,
                        1,
                        1,
                        2,
                        2,
                        2,
                        2,
                        2,
                        2
                    },
                    function(____, l) return TCOMP[k][l + 1] end
                ),
                fit = true,
                tur = true
            } end
        )
    end
    return __TS__ArrayMap(
        TYPES,
        function(____, t) return {
            name = UNIT[t].name,
            desc = "1 级 → 2 级 → 3 级，外观随等级变化。",
            stats = ((("造价 " .. tostring(UNIT[t].cost)) .. " 起 · 每 ") .. tostring(UNIT[t].every)) .. " 秒出兵",
            seq = __TS__ArrayMap(
                {
                    0,
                    0,
                    0,
                    0,
                    0,
                    0,
                    1,
                    1,
                    1,
                    1,
                    1,
                    1,
                    2,
                    2,
                    2,
                    2,
                    2,
                    2
                },
                function(____, l) return HUT[t][l + 1][1] end
            ),
            ax = 40,
            ay = 84,
            k = 1,
            hut = true
        } end
    )
end
function drawCodexCard(self, e, x, y, w)
    local fi = GUI.codexFi
    uFrame(
        _G,
        x,
        y,
        w,
        __ADD(0, e._h),
        UC.dark
    )
    local cx = __ADD(x, (w - 136) / 2)
    local cy = __ADD(y, 6)
    uFrame(
        _G,
        cx - 2,
        cy - 2,
        140,
        104,
        "#262d34"
    )
    ctx:save()
    ctx:beginPath()
    ctx:rect(cx, cy, 136, 100)
    ctx:clip()
    uRect(
        _G,
        "#2a323a",
        cx,
        __ADD(cy, 84),
        136,
        16
    )
    uRect(
        _G,
        "rgba(0,0,0,.35)",
        __ADD(cx, 48),
        __ADD(cy, 84),
        40,
        3
    )
    local img = e.seq[__MOD(
        fi,
        __LEN(e.seq)
    ) + 1]
    if __T(e.lock) then
        img = darkOf(_G, e.seq[1])
    end
    local ____jo_292 = e.k
    if not __T(____jo_292) then
        ____jo_292 = 1
    end
    local ek = ____jo_292
    local ____jo_293 = e.ax
    if not __T(____jo_293) then
        ____jo_293 = 0
    end
    local eax = ____jo_293
    local ____jo_294 = e.ay
    if not __T(____jo_294) then
        ____jo_294 = 0
    end
    local eay = ____jo_294
    local ____jo_295 = img.r
    if not __T(____jo_295) then
        ____jo_295 = 1
    end
    local rr = ____jo_295
    local iw = img.width * ek / rr
    local ih = img.height * ek / rr
    local X = __ADD(cx, 68) - eax * ek
    local ____jo_296 = e.fy
    if not __T(____jo_296) then
        ____jo_296 = 0
    end
    local Y = __ADD(
        __ADD(cy, 86),
        ____jo_296
    ) - eay * ek
    if __T(e.fit) then
        fitDraw(
            _G,
            ctx,
            img,
            __ADD(cx, 14),
            __ADD(cy, 8),
            108,
            78,
            2
        )
    elseif __T(e.flip) then
        ctx:save()
        ctx:translate(
            __ADD(cx, 68),
            0
        )
        ctx:scale(-1, 1)
        ctx:drawImage(
            img,
            __TS__Number(-eax) * ek,
            Y,
            iw,
            ih
        )
        ctx:restore()
    else
        ctx:drawImage(
            img,
            X,
            Y,
            iw,
            ih
        )
    end
    if __T(e.tur) or __T(e.hut) or __T(e.tl) then
        local ____MOD_result_298 = __MOD(
            fi,
            __LEN(e.seq)
        )
        local ____jo_297 = e.tl
        if not __T(____jo_297) then
            ____jo_297 = 6
        end
        local lv = math.floor(____MOD_result_298 / ____jo_297) + 1
        uRect(
            _G,
            "#05080a",
            __ADD(cx, 4),
            __ADD(cy, 4),
            40,
            19
        )
        uText(
            _G,
            tostring(lv) .. " 级",
            __ADD(cx, 8),
            __ADD(cy, 14),
            UC.gold,
            16
        )
    end
    ctx:restore()
    local yy = __ADD(cy, 114)
    local ____uText_301 = uText
    local ____array_300 = __TS__SparseArrayNew(
        _G,
        e.name,
        __ADD(x, 10),
        yy
    )
    local ____e_lock_299
    if __T(e.lock) then
        ____e_lock_299 = UC.dim
    else
        ____e_lock_299 = UC.cyan
    end
    __TS__SparseArrayPush(____array_300, ____e_lock_299, 20)
    ____uText_301(__TS__SparseArraySpread(____array_300))
    yy = yy + 15
    yy = yy + uPara(
        _G,
        e.desc,
        __ADD(x, 10),
        yy,
        w - 28,
        UC.muted,
        15,
        21
    )
    if __T(e.stats) then
        local ____uPara_304 = uPara
        local ____array_303 = __TS__SparseArrayNew(
            _G,
            e.stats,
            __ADD(x, 10),
            __ADD(yy, 3),
            w - 28
        )
        local ____e_lock_302
        if __T(e.lock) then
            ____e_lock_302 = UC.dim
        else
            ____e_lock_302 = UC.gold
        end
        __TS__SparseArrayPush(____array_303, ____e_lock_302, 15, 21)
        ____uPara_304(__TS__SparseArraySpread(____array_303))
    end
end
function drawCodexUI(self)
    uDim(_G)
    local c = uCard(_G, 1136, 524)
    local y = c.y + 34
    uTitle(_G, "图鉴", c, y)
    y = y + 30
    local seen = #__TS__ArrayFilter(
        ELIST,
        function(____, t)
            local ____jo_305 = DEV_CODEX_ALL
            if not __T(____jo_305) then
                ____jo_305 = SAVE.seen[t]
            end
            return ____jo_305
        end
    )
    local un = #__TS__ArrayFilter(
        TYPES,
        function(____, t)
            local ____jo_306 = DEV_CODEX_ALL
            if not __T(____jo_306) then
                ____jo_306 = unlocked(_G, t)
            end
            return ____jo_306
        end
    )
    uText(
        _G,
        ((((("已收录：我方 " .. tostring(un)) .. "/4 · 敌方 ") .. tostring(seen)) .. "/") .. tostring(#ELIST)) .. " · 炮塔 4/4 · 营房 4/4",
        c.x + c.w / 2,
        y,
        UC.muted,
        16,
        "center"
    )
    y = y + 18
    uFont(_G, 18)
    local tws = __TS__ArrayMap(
        CTABS,
        function(____, ____bindingPattern0)
            local nm
            local id = ____bindingPattern0[1]
            nm = ____bindingPattern0[2]
            return __ADD(
                ctx:measureText(nm).width,
                34
            )
        end
    )
    local tot = __ADD(
        __TS__ArrayReduce(
            tws,
            function(____, a, b) return __ADD(a, b) end,
            0
        ),
        6 * (#CTABS - 1)
    )
    local tx = c.x + c.w / 2 - tot / 2
    __TS__ArrayForEach(
        CTABS,
        function(____, ____bindingPattern0, i)
            local nm
            local id
            id = ____bindingPattern0[1]
            nm = ____bindingPattern0[2]
            uChip(
                _G,
                "c" .. id,
                nm,
                tx,
                y,
                tws[i + 1],
                30,
                function()
                    codexTab = id
                    GUI.scrollY = 0
                    GUI.codexFi = 0
                end,
                id == codexTab,
                UC.gold,
                UC.muted,
                18
            )
            tx = tx + __ADD(tws[i + 1], 6)
        end
    )
    y = y + 40
    local vx = c.x + 22
    local vw = c.w - 44
    local vh = __ADD(c.y, c.h) - y - 64
    uScroll(
        _G,
        vx,
        y,
        vw,
        vh,
        function(____, y0)
            local list = codexEntries(_G)
            local cols = 4
            local gw = (vw - 8 - 8 * (cols - 1)) / cols
            for ____, e in ipairs(list) do
                local d = __LEN(uWrap(_G, e.desc, 15, gw - 28))
                local ____e_stats_307
                if __T(e.stats) then
                    ____e_stats_307 = __LEN(uWrap(_G, e.stats, 15, gw - 28))
                else
                    ____e_stats_307 = 0
                end
                local s2 = ____e_stats_307
                e._h = 132 + __ADD(d, s2) * 21 + 8
            end
            local yy = y0
            local rowH = 0
            __CM(
                list,
                "forEach",
                function(____, e, i)
                    local col = __MOD(i, cols)
                    if col == 0 and __GT(i, 0) then
                        yy = yy + (rowH + 8)
                        rowH = 0
                    end
                    local rh = 0
                    do
                        local j = i - col
                        while j < math.min(
                            __LEN(list),
                            i - col + cols
                        ) do
                            rh = math.max(rh, list[j + 1]._h)
                            j = j + 1
                        end
                    end
                    e._h = rh
                    rowH = rh
                    drawCodexCard(
                        _G,
                        e,
                        vx + col * (gw + 8),
                        yy,
                        gw
                    )
                end
            )
            return yy - y0 + rowH
        end
    )
    uBtn(
        _G,
        "bCodexBack",
        "返回",
        c.x + c.w / 2 - 60,
        __ADD(c.y, c.h) - 54,
        120,
        40,
        function() return show(_G, "menu") end
    )
end
function drawAchUI(self)
    uDim(_G)
    local c = uCard(_G, 820, 520)
    local y = c.y + 34
    uTitle(_G, "成就", c, y)
    y = y + 30
    local done = #__TS__ArrayFilter(
        ACH,
        function(____, a) return SAVE.ach[a.id] end
    )
    uText(
        _G,
        ((("已达成 " .. tostring(done)) .. "/") .. tostring(#ACH)) .. "。达成后立即发放芯片奖励。",
        c.x + c.w / 2,
        y,
        UC.muted,
        14,
        "center"
    )
    y = y + 20
    local vx = c.x + 22
    local vw = c.w - 44
    local vh = __ADD(c.y, c.h) - y - 64
    uScroll(
        _G,
        vx,
        y,
        vw,
        vh,
        function(____, y0)
            local gw = (vw - 8 - 6) / 2
            local rh = 60
            __TS__ArrayForEach(
                ACH,
                function(____, a, i)
                    local x = vx + __MOD(i, 2) * (gw + 6)
                    local yy = __ADD(
                        y0,
                        math.floor(i / 2) * (rh + 6)
                    )
                    local v = math.min(
                        a.goal,
                        achVal(_G, a)
                    )
                    local ok = not not __T(SAVE.ach[a.id])
                    local ____uFrame_311 = uFrame
                    local ____G_309 = _G
                    local ____UC_dark_310 = UC.dark
                    local ____ok_308
                    if ok then
                        ____ok_308 = UC.leaf
                    else
                        ____ok_308 = UC.edge
                    end
                    ____uFrame_311(
                        ____G_309,
                        x,
                        yy,
                        gw,
                        rh,
                        ____UC_dark_310,
                        ____ok_308
                    )
                    local ____uFrame_314 = uFrame
                    local ____array_313 = __TS__SparseArrayNew(
                        _G,
                        x + 10,
                        __ADD(yy, 14),
                        30,
                        30
                    )
                    local ____ok_312
                    if ok then
                        ____ok_312 = UC.leaf
                    else
                        ____ok_312 = "#262d34"
                    end
                    __TS__SparseArrayPush(____array_313, ____ok_312)
                    ____uFrame_314(__TS__SparseArraySpread(____array_313))
                    uText(
                        _G,
                        ok and "✓" or "?",
                        x + 25,
                        __ADD(yy, 29),
                        ok and "#0b0e12" or UC.dim,
                        18,
                        "center"
                    )
                    uText(
                        _G,
                        a.name,
                        x + 50,
                        __ADD(yy, 15),
                        UC.ink,
                        16
                    )
                    uText(
                        _G,
                        a.desc,
                        x + 50,
                        __ADD(yy, 33),
                        UC.muted,
                        12
                    )
                    local bw = gw - 150
                    uRect(
                        _G,
                        UC.edge,
                        x + 50,
                        __ADD(yy, 44),
                        bw,
                        8
                    )
                    uRect(
                        _G,
                        "#262d34",
                        x + 51,
                        __ADD(yy, 45),
                        bw - 2,
                        6
                    )
                    local ____uRect_317 = uRect
                    local ____G_316 = _G
                    local ____ok_315
                    if ok then
                        ____ok_315 = UC.leaf
                    else
                        ____ok_315 = UC.cyan
                    end
                    ____uRect_317(
                        ____G_316,
                        ____ok_315,
                        x + 51,
                        __ADD(yy, 45),
                        (bw - 2) * v / a.goal,
                        6
                    )
                    uText(
                        _G,
                        ok and "已领取" or (tostring(v) .. "/") .. tostring(a.goal),
                        x + gw - 10,
                        __ADD(yy, 20),
                        UC.gold,
                        13,
                        "right"
                    )
                    uText(
                        _G,
                        ("+" .. tostring(a.rew)) .. " 芯片",
                        x + gw - 10,
                        __ADD(yy, 38),
                        UC.gold,
                        13,
                        "right"
                    )
                end
            )
            return math.ceil(#ACH / 2) * (rh + 6)
        end
    )
    uBtn(
        _G,
        "bAchBack",
        "返回",
        c.x + c.w / 2 - 60,
        __ADD(c.y, c.h) - 54,
        120,
        40,
        function() return show(_G, "menu") end
    )
end
function drawHelpUI(self)
    uDim(_G)
    local c = uCard(_G, 820, 500)
    local y = c.y + 34
    uTitle(_G, "玩法说明", c, y)
    y = y + 24
    local vx = c.x + 40
    local vw = c.w - 80
    local vh = __ADD(c.y, c.h) - y - 64
    uScroll(
        _G,
        vx,
        y,
        vw,
        vh,
        function(____, y0)
            local yy = __ADD(y0, 4)
            for ____, ____value in ipairs(HELP) do
                local b = ____value[1]
                local t = ____value[2]
                uRect(
                    _G,
                    UC.ink,
                    vx + 4,
                    __ADD(yy, 10),
                    4,
                    4
                )
                yy = yy + (PF_drawRich(
                    ctx,
                    {{b, UC.gold}, {t, UC.ink}},
                    vx + 16,
                    yy,
                    vw - 24,
                    15,
                    24
                ) + 6)
            end
            return yy - y0
        end
    )
    uBtn(
        _G,
        "bHelpBack",
        "返回",
        c.x + c.w / 2 - 60,
        __ADD(c.y, c.h) - 54,
        120,
        40,
        function() return show(_G, "menu") end
    )
end
function drawSettingsUI(self)
    uDim(_G)
    local c = uCard(_G, 460, 300)
    local y = c.y + 34
    uTitle(_G, "设置", c, y)
    y = y + 28
    local function row(____, label, key, btnLabel, fn, cls)
        local x = c.x + 40
        local w = c.w - 80
        uFrame(
            _G,
            x,
            y,
            w,
            44,
            UC.dark
        )
        uText(
            _G,
            label,
            x + 12,
            y + 22,
            UC.ink,
            16
        )
        uBtn(
            _G,
            key,
            btnLabel,
            x + w - 84,
            y + 6,
            74,
            30,
            fn,
            cls,
            15
        )
        y = y + 52
    end
    row(
        _G,
        "屏幕震动",
        "oShake",
        SAVE.opt.shake and "开" or "关",
        function()
            SAVE.opt.shake = not SAVE.opt.shake
            persist(_G)
        end
    )
    row(
        _G,
        "开局默认两倍速",
        "oFast",
        SAVE.opt.fast and "开" or "关",
        function()
            SAVE.opt.fast = not SAVE.opt.fast
            persist(_G)
        end
    )
    row(
        _G,
        "清空全部进度",
        "oReset",
        "清空",
        function() return ask(
            _G,
            "清空进度",
            "清空所有芯片、升级、营房、成就和图鉴记录？此操作无法撤销。",
            "清空",
            function()
                local opt = SAVE.opt
                SAVE = DEF(_G)
                SAVE.opt = opt
                persist(_G)
                pickL = 1
                toast(_G, "进度已清空")
            end
        ) end,
        "ghost"
    )
    uBtn(
        _G,
        "bSetBack",
        "返回",
        c.x + c.w / 2 - 60,
        y + 6,
        120,
        40,
        function() return show(_G, "menu") end
    )
end
function drawPauseUI(self)
    uDim(_G)
    local c = uCard(_G, 360, 350)
    local y = c.y + 34
    uTitle(_G, "暂停", c, y)
    y = y + 28
    uText(
        _G,
        ((("第 " .. tostring(G.L)) .. " 夜 · 已消灭 ") .. tostring(G.kills)) .. " 个敌人",
        c.x + c.w / 2,
        y,
        UC.muted,
        14,
        "center"
    )
    y = y + 18
    local x = c.x + 24
    local w = c.w - 48
    uBtn(
        _G,
        "pResume",
        "继续战斗",
        x,
        y,
        w,
        40,
        function()
            hideAll(_G)
            state = "play"
        end
    )
    y = y + 48
    uBtn(
        _G,
        "pSave",
        "保存游戏",
        x,
        y,
        w,
        40,
        function()
            if saveBattle(_G) then
                toast(_G, "战斗进度已保存，可在主菜单「继续战斗」")
            end
        end,
        "alt"
    )
    y = y + 48
    uBtn(
        _G,
        "pSlots",
        "存档",
        x,
        y,
        w,
        40,
        function()
            slotsFrom = "pause"
            show(_G, "slots")
        end,
        "cy"
    )
    y = y + 48
    uBtn(
        _G,
        "pRestart",
        "重开本夜",
        x,
        y,
        w,
        40,
        function() return startLevel(_G, G.L) end,
        "ghost"
    )
    y = y + 48
    uBtn(
        _G,
        "pHome",
        "保存并返回主菜单",
        x,
        y,
        w,
        40,
        function()
            saveBattle(_G)
            goMenu(_G)
        end,
        "ghost"
    )
end
function drawSlotsUI(self)
    uDim(_G)
    local c = uCard(_G, 820, 440)
    local y = c.y + 34
    uTitle(_G, "存档", c, y)
    y = y + 28
    uText(
        _G,
        slotsFrom == "pause" and "保存会把当前这一夜的战斗进度一起写进存档；读取存档会结束当前战斗。" or "把当前进度保存到存档位，或读取以前的存档。共 3 个存档位，互不影响。",
        c.x + c.w / 2,
        y,
        UC.muted,
        14,
        "center"
    )
    y = y + 20
    local x = c.x + 30
    local w = c.w - 60
    do
        local n0 = 1
        while n0 <= SLOTN do
            local n = n0
            local sl = readSlot(_G, n)
            local ____ja_318 = sl
            if __T(____ja_318) then
                ____ja_318 = sl.save
            end
            local sv = ____ja_318
            local rh = 86
            local ____uFrame_321 = uFrame
            local ____array_320 = __TS__SparseArrayNew(
                _G,
                x,
                y,
                w,
                rh,
                UC.dark
            )
            local ____sl_319
            if __T(sl) then
                ____sl_319 = UC.leaf
            else
                ____sl_319 = UC.edge
            end
            __TS__SparseArrayPush(____array_320, ____sl_319)
            ____uFrame_321(__TS__SparseArraySpread(____array_320))
            local ____uFrame_324 = uFrame
            local ____array_323 = __TS__SparseArrayNew(
                _G,
                x + 10,
                y + 28,
                30,
                30
            )
            local ____sl_322
            if __T(sl) then
                ____sl_322 = UC.leaf
            else
                ____sl_322 = "#262d34"
            end
            __TS__SparseArrayPush(____array_323, ____sl_322)
            ____uFrame_324(__TS__SparseArraySpread(____array_323))
            uText(
                _G,
                tostring(n),
                x + 25,
                y + 43,
                __T(sl) and "#0b0e12" or UC.dim,
                18,
                "center"
            )
            uText(
                _G,
                "存档 " .. tostring(n),
                x + 52,
                y + 20,
                UC.ink,
                16
            )
            if __T(sv) then
                local ____uText_332 = uText
                local ____G_331 = _G
                local ____sv_maxL_327 = sv.maxL
                local ____sv_seeds_328 = sv.seeds
                local ____jo_325 = sv.ach
                if not __T(____jo_325) then
                    ____jo_325 = {}
                end
                local ____temp_329 = #__TS__ObjectKeys(____jo_325)
                local ____temp_330 = #ACH
                local ____sv_battle_326
                if __T(sv.battle) then
                    ____sv_battle_326 = (" · 含进行中的第 " .. tostring(sv.battle.L)) .. " 夜"
                else
                    ____sv_battle_326 = ""
                end
                ____uText_332(
                    ____G_331,
                    ((((((("最远第 " .. tostring(____sv_maxL_327)) .. " 夜 · 芯片 ") .. tostring(____sv_seeds_328)) .. " · 成就 ") .. tostring(____temp_329)) .. "/") .. tostring(____temp_330)) .. ____sv_battle_326,
                    x + 52,
                    y + 44,
                    UC.muted,
                    12
                )
                uText(
                    _G,
                    "保存于 " .. PF_fmtTime(sl.time),
                    x + 52,
                    y + 62,
                    UC.muted,
                    12
                )
            else
                uText(
                    _G,
                    "空",
                    x + 52,
                    y + 44,
                    UC.muted,
                    12
                )
            end
            local bx = x + w - 96
            local function save()
                local function go()
                    if slotsFrom == "pause" then
                        saveBattle(_G)
                    end
                    PF_storeSet(
                        slotKey(_G, n),
                        JSON:stringify({
                            save = SAVE,
                            time = PF_time()
                        })
                    )
                    toast(
                        _G,
                        "已保存到存档 " .. tostring(n)
                    )
                end
                if __T(sl) then
                    ask(
                        _G,
                        "覆盖存档",
                        ("覆盖存档 " .. tostring(n)) .. "？",
                        "覆盖",
                        go
                    )
                else
                    go(_G)
                end
            end
            if __T(sl) then
                uBtn(
                    _G,
                    __ADD("s", n),
                    "保存",
                    bx,
                    y + 5,
                    84,
                    24,
                    save,
                    "",
                    14
                )
                uBtn(
                    _G,
                    __ADD("l", n),
                    "读取",
                    bx,
                    y + 31,
                    84,
                    24,
                    function() return ask(
                        _G,
                        "读取存档",
                        ("读取存档 " .. tostring(n)) .. "？当前进度会被替换。",
                        "读取",
                        function()
                            local o = sl.save
                            SAVE = __TS__ObjectAssign(
                                DEF(_G),
                                o
                            )
                            local ____SAVE_335 = SAVE
                            local ____DEF_result_opt_334 = DEF(_G).opt
                            local ____jo_333 = o.opt
                            if not __T(____jo_333) then
                                ____jo_333 = {}
                            end
                            ____SAVE_335.opt = __TS__ObjectAssign(____DEF_result_opt_334, ____jo_333)
                            if __T(SAVE.tal) and __T(SAVE.tal.mix) then
                                local r = SAVE.tal.mix
                                local ____SAVE_337 = SAVE
                                local ____jo_336 = SAVE.seeds
                                if not __T(____jo_336) then
                                    ____jo_336 = 0
                                end
                                ____SAVE_337.seeds = ____jo_336 + 7 * r * __ADD(r, 1) / 2
                                SAVE.tal.mix = 0
                            end
                            persist(_G)
                            toast(
                                _G,
                                "已读取存档 " .. tostring(n)
                            )
                            if __T(SAVE.battle) then
                                resumeBattle(_G)
                            else
                                pickL = SAVE.maxL
                                startLevel(_G, SAVE.maxL)
                            end
                        end
                    ) end,
                    "alt",
                    14
                )
                uBtn(
                    _G,
                    __ADD("x", n),
                    "删除",
                    bx,
                    y + 57,
                    84,
                    24,
                    function() return ask(
                        _G,
                        "删除存档",
                        ("删除存档 " .. tostring(n)) .. "？",
                        "删除",
                        function()
                            PF_storeRemove(slotKey(_G, n))
                        end
                    ) end,
                    "ghost",
                    14
                )
            else
                uBtn(
                    _G,
                    __ADD("s", n),
                    "保存",
                    bx,
                    y + 30,
                    84,
                    26,
                    save,
                    "",
                    14
                )
            end
            y = y + (rh + 8)
            n0 = n0 + 1
        end
    end
    uBtn(
        _G,
        "bSlotBack",
        "返回",
        c.x + c.w / 2 - 60,
        __ADD(c.y, c.h) - 54,
        120,
        40,
        function() return show(_G, slotsFrom == "pause" and "pause" or "menu") end
    )
end
function drawAskUI(self)
    local a = GUI.ask
    uRect(
        _G,
        "rgba(5,6,10,.76)",
        0,
        0,
        W,
        H
    )
    GUI.hits = {}
    uHit(
        _G,
        "dim",
        0,
        0,
        W,
        H,
        NULL
    )
    local lines = uWrap(_G, a.msg, 14, 380)
    local c = uCard(
        _G,
        440,
        150 + __LEN(lines) * 24
    )
    local y = c.y + 36
    uTitle(_G, a.title, c, y)
    y = y + 30
    __CM(
        lines,
        "forEach",
        function(____, l, i) return uText(
            _G,
            l,
            c.x + c.w / 2,
            y + i * 24,
            UC.muted,
            14,
            "center"
        ) end
    )
    y = y + (__LEN(lines) * 24 + 8)
    uBtn(
        _G,
        "askY",
        a.yes,
        c.x + c.w / 2 - 130,
        y,
        120,
        40,
        function()
            local f = a.fn
            GUI.ask = NULL
            if __T(f) then
                f(_G)
            end
        end
    )
    uBtn(
        _G,
        "askN",
        "取消",
        c.x + c.w / 2 + 10,
        y,
        120,
        40,
        function()
            GUI.ask = NULL
        end,
        "ghost"
    )
end
function drawToast(self)
    if not __T(GUI.toastCur) then
        return
    end
    local k = math.min(1, GUI.toastT / 0.3, (2.6 - GUI.toastT) / 0.3)
    local y = 40 + 8 * math.min(1, (2.6 - GUI.toastT) / 0.3)
    uFont(_G, 16)
    local segs = PF_parseRich(GUI.toastCur, UC.ink, UC.leaf)
    local w = PF_richWidth(ctx, segs, 16) + 32
    ctx.globalAlpha = k
    local x = W / 2 - w / 2
    uRect(
        _G,
        UC.edge,
        x,
        y + 4,
        w,
        38
    )
    uRect(
        _G,
        UC.edge,
        x,
        y,
        w,
        38
    )
    uRect(
        _G,
        UC.leaf,
        x + 3,
        y + 3,
        w - 6,
        32
    )
    uRect(
        _G,
        UC.panel,
        x + 5,
        y + 5,
        w - 10,
        28
    )
    PF_drawRich(
        ctx,
        segs,
        x + 16,
        y + 7,
        w,
        16,
        24
    )
    ctx.globalAlpha = 1
end
function drawUIInner(self, dt)
    if GUI.screen == "codex" then
        GUI.codexAcc = GUI.codexAcc + dt
        if GUI.codexAcc >= 0.14 then
            GUI.codexAcc = 0
            GUI.codexFi = GUI.codexFi + 1
        end
    end
    local s = GUI.screen
    if s == "menu" then
        drawMenuUI(_G)
    elseif s == "select" then
        drawSelectUI(_G)
    elseif s == "shop" then
        drawShopUI(_G)
    elseif s == "result" then
        drawResultUI(_G)
    elseif s == "codex" then
        drawCodexUI(_G)
    elseif s == "ach" then
        drawAchUI(_G)
    elseif s == "help" then
        drawHelpUI(_G)
    elseif s == "settings" then
        drawSettingsUI(_G)
    elseif s == "pause" and __T(G) then
        drawPauseUI(_G)
    elseif s == "slots" then
        drawSlotsUI(_G)
    end
    if __T(GUI.ask) then
        drawAskUI(_G)
    end
    drawToast(_G)
end
function snapshot(self)
    local function strip(____, o)
        local c = {}
        for k in pairs(o) do
            do
                local v = o[k]
                if not (v == NULL) and type(v) == "table" then
                    goto __continue1307
                end
                c[k] = v
            end
            ::__continue1307::
        end
        c.atkT = -1
        c.hf = 0
        return c
    end
    return {
        L = G.L,
        diff = G.diff,
        t = G.t,
        events = G.events,
        evI = G.evI,
        gold = G.gold,
        fence = G.fence,
        fenceMax = G.fenceMax,
        total = G.total,
        kills = G.kills,
        slow = G.slow,
        cdP = G.cdP,
        cdS = G.cdS,
        speed = G.speed,
        bought = __TS__ObjectAssign({}, G.bought),
        grid = __CM(
            G.grid,
            "map",
            function(____, r) return __CM(
                r,
                "map",
                function(____, h)
                    local ____h_347
                    if __T(h) then
                        ____h_347 = {type = h.type, lvl = h.lvl, timer = h.timer}
                    else
                        ____h_347 = NULL
                    end
                    return ____h_347
                end
            ) end
        ),
        tur = __CM(
            G.tur,
            "map",
            function(____, t)
                local ____t_348
                if __T(t) then
                    ____t_348 = {k = t.k, lvl = t.lvl}
                else
                    ____t_348 = NULL
                end
                return ____t_348
            end
        ),
        units = __CM(G.units, "map", strip),
        enemies = __CM(G.enemies, "map", strip)
    }
end
function saveBattle(self)
    if not __T(G) or __T(G.over) then
        return false
    end
    SAVE.battle = snapshot(_G)
    persist(_G)
    return true
end
function resumeBattle(self)
    local b = SAVE.battle
    if not __T(b) then
        return
    end
    startLevel(_G, b.L, true)
    __TS__ObjectAssign(
        G,
        {
            t = b.t,
            events = b.events,
            evI = b.evI,
            gold = b.gold,
            fence = b.fence,
            fenceMax = b.fenceMax,
            total = b.total,
            kills = b.kills,
            slow = b.slow,
            cdP = b.cdP,
            cdS = b.cdS,
            speed = b.speed,
            banter = 0,
            bought = __TS__ObjectAssign({}, b.bought)
        }
    )
    G.grid = __CM(
        b.grid,
        "map",
        function(____, r) return __CM(
            r,
            "map",
            function(____, h)
                local ____h_352
                if __T(h) then
                    local ____h_type_350 = h.type
                    local ____h_lvl_351 = h.lvl
                    local ____jo_349 = h.timer
                    if not __T(____jo_349) then
                        ____jo_349 = 0
                    end
                    ____h_352 = {type = ____h_type_350, lvl = ____h_lvl_351, timer = ____jo_349, pulse = 0}
                else
                    ____h_352 = NULL
                end
                return ____h_352
            end
        ) end
    )
    G.tur = __CM(
        b.tur,
        "map",
        function(____, t)
            local ____t_353
            if __T(t) then
                ____t_353 = newTur(_G, t.k, t.lvl)
            else
                ____t_353 = NULL
            end
            return ____t_353
        end
    )
    G.units = __CM(
        b.units,
        "map",
        function(____, u) return __TS__ObjectAssign(u, {tgt = NULL, pend = NULL, rt = 0}) end
    )
    G.enemies = __CM(
        b.enemies,
        "map",
        function(____, e) return __TS__ObjectAssign(e, {tgt = NULL, pend = NULL, rt = 0}) end
    )
end
function bossWarnT(self)
    local best = -1
    do
        local i = G.evI
        while __LT(
            i,
            __LEN(G.events)
        ) do
            local ev = G.events[__IX(i)]
            if __T(ENEMY[__IX(ev.type)].boss) then
                local dt = ev.t - G.t
                if dt <= WARN_LEAD + 0.01 and dt > -0.6 then
                    best = WARN_LEAD - dt
                end
                break
            end
            i = i + 1
        end
    end
    return best
end
function txt(self, s, x, y, col, size, align)
    if col == nil then
        col = "#e6eef0"
    end
    if size == nil then
        size = 14
    end
    if align == nil then
        align = "left"
    end
    ctx.font = (tostring(size) .. "px ") .. FONT
    ctx.textAlign = align
    ctx.textBaseline = "middle"
    ctx.fillStyle = "#05080a"
    ctx:fillText(
        s,
        __ADD(x, 1),
        __ADD(y, 1)
    )
    ctx.fillStyle = col
    ctx:fillText(s, x, y)
end
W = 1170
H = 540
HUD_H = 30
FIELD_T = 30
FIELD_B = 486
BAR_T = 488
FENCE_X = 138
WALL_W = 20
SPAWN_X = 172
MAX_LV = 10
LANE = 91
AR = (W - FENCE_X) / (960 - FENCE_X)
GX = {8, 68}
CS = 54
ROWS = 6
COLS = 2
K = 0.9
KT = 0.75
SC = K / 0.75
Z = 1
laneY = function(____, i) return FIELD_T + 45 + i * LANE end
rowY = function(____, r) return FIELD_T + 38 + r * 76 end
CY = function(____, r) return rowY(_G, r) - 27 end
ctx = NULL
S = 1
OX = 0
OY = 0
---
-- @type {(a:number,b:number)=>number}
hyp = function(____, a, b) return math.sqrt(a * a + b * b) end
---
-- @type {(a:number,b:number)=>number}
rand = function(____, a, b) return a + math.random() * (b - a) end
---
-- @type {(v:number,a:number,b:number)=>number}
clamp = function(____, v, a, b)
    local ____temp_1
    if v < a then
        ____temp_1 = a
    else
        local ____temp_0
        if v > b then
            ____temp_0 = b
        else
            ____temp_0 = v
        end
        ____temp_1 = ____temp_0
    end
    return ____temp_1
end
FONT = "\"ZCOOL QingKe HuangYou\",\"PingFang SC\",\"Microsoft YaHei\",sans-serif"
D2R = math.pi / 180
KEY = "last-bulwark-v1"
DEF = function() return {
    diff = "normal",
    seeds = 0,
    tal = {},
    maxL = 1,
    camp = NULL,
    st = {},
    ach = {},
    seen = {},
    opt = {shake = true, fast = false},
    battle = NULL
} end
SAVE = DEF(_G)
do
    pcall(function()
        local s = PF_storeGet(KEY)
        if __T(s) then
            local o = JSON:parse(s)
            SAVE = __TS__ObjectAssign(
                DEF(_G),
                o
            )
            local ____SAVE_4 = SAVE
            local ____DEF_result_opt_3 = DEF(_G).opt
            local ____jo_2 = o.opt
            if not __T(____jo_2) then
                ____jo_2 = {}
            end
            ____SAVE_4.opt = __TS__ObjectAssign(____DEF_result_opt_3, ____jo_2)
            local ____SAVE_6 = SAVE
            local ____jo_5 = o.st
            if not __T(____jo_5) then
                ____jo_5 = {}
            end
            ____SAVE_6.st = ____jo_5
            local ____SAVE_8 = SAVE
            local ____jo_7 = o.ach
            if not __T(____jo_7) then
                ____jo_7 = {}
            end
            ____SAVE_8.ach = ____jo_7
            local ____SAVE_10 = SAVE
            local ____jo_9 = o.seen
            if not __T(____jo_9) then
                ____jo_9 = {}
            end
            ____SAVE_10.seen = ____jo_9
            if __T(SAVE.tal) and __T(SAVE.tal.mix) then
                local r = SAVE.tal.mix
                local ____SAVE_12 = SAVE
                local ____jo_11 = SAVE.seeds
                if not __T(____jo_11) then
                    ____jo_11 = 0
                end
                ____SAVE_12.seeds = ____jo_11 + 7 * r * __ADD(r, 1) / 2
                SAVE.tal.mix = 0
            end
        end
    end)
end
persist = function()
    PF_storeSet(
        KEY,
        JSON:stringify(SAVE)
    )
end
T = function(____, id)
    local ____jo_13 = SAVE.tal[__IX(id)]
    if not __T(____jo_13) then
        ____jo_13 = 0
    end
    return ____jo_13
end
function newC(self, w, h)
    return PF_newC(w, h)
end
function outline(self, c, n, th)
    if n == nil then
        n = 2
    end
    if th == nil then
        th = 1
    end
    PF_outline(c, n, th)
end
function tint(self, c, col)
    return PF_tint(c, col)
end
whiteOf = function(____, c) return tint(_G, c, "#ffffff") end
function mk(self, w, h, ox, oy, fn, ol)
    if ol == nil then
        ol = true
    end
    local c = newC(_G, w, h)
    local x = c:getContext("2d")
    local function p(____, col, X, Y, Wd, Ht)
        if Wd == nil then
            Wd = 1
        end
        if Ht == nil then
            Ht = 1
        end
        if Wd <= 0 or Ht <= 0 then
            return
        end
        x.fillStyle = col
        x:fillRect(
            math.floor(__ADD(X, ox) + 0.5),
            math.floor(__ADD(Y, oy) + 0.5),
            math.max(
                1,
                math.floor(Wd + 0.5)
            ),
            math.max(
                1,
                math.floor(Ht + 0.5)
            )
        )
    end
    fn(_G, p, x)
    if ol then
        outline(_G, c)
    end
    PF_tick()
    return c
end
function epx(self, src)
    return PF_epx(src)
end
function bevel(self, c)
    PF_bevel(c)
    return c
end
HIC = __TS__New(Map)
function hiOf(self, c, r)
    local m = HIC:get(c)
    if not __T(m) then
        m = {}
        HIC:set(c, m)
    end
    if __T(m[__IX(r)]) then
        return m[__IX(r)]
    end
    local o = c
    do
        local k = 1
        while __LT(k, r) do
            o = epx(_G, o)
            k = k * 2
        end
    end
    bevel(_G, o)
    local ____o_15 = o
    local ____jo_14 = c.r
    if not __T(____jo_14) then
        ____jo_14 = 1
    end
    ____o_15.r = ____jo_14 * r
    m[__IX(r)] = o
    return o
end
ln = function(____, p, col, x0, y0, x1, y1, t)
    if t == nil then
        t = 2
    end
    local ____jo_16 = math.ceil(math.max(
        math.abs(x1 - x0),
        math.abs(y1 - y0)
    ))
    if not __T(____jo_16) then
        ____jo_16 = 1
    end
    local n = ____jo_16
    do
        local i = 0
        while i <= n do
            p(
                _G,
                col,
                __ADD(x0, (x1 - x0) * i / n) - t / 2,
                __ADD(y0, (y1 - y0) * i / n) - t / 2,
                t,
                t
            )
            i = i + 1
        end
    end
end
disc = function(____, p, col, cx, cy, r)
    do
        local j = __TS__Number(-r)
        while __LE(j, r) do
            local w = math.floor(math.sqrt(math.max(0, r * r - j * j)) + 0.5)
            p(
                _G,
                col,
                cx - w,
                __ADD(cy, j),
                w * 2 + 1,
                1
            )
            j = j + 1
        end
    end
end
function leg(self, p, x, hip, off, lift, cP, cPs, cB, cBs)
    local foot = 44 - lift
    local kneeY = foot - 3
    local span = math.max(1, kneeY - hip)
    do
        local y = hip
        while __LT(y, kneeY) do
            local xx = __ADD(
                x,
                math.floor(off * (y - hip) / span + 0.5)
            )
            p(
                _G,
                cP,
                xx,
                y,
                4,
                1
            )
            p(
                _G,
                cPs,
                xx,
                y,
                1,
                1
            )
            y = y + 1
        end
    end
    local fx = __ADD(x, off)
    p(
        _G,
        cB,
        fx - 1,
        foot - 3,
        7,
        3
    )
    p(
        _G,
        cB,
        fx,
        foot - 4,
        5,
        1
    )
    p(
        _G,
        cBs,
        fx - 1,
        foot - 1,
        7,
        1
    )
    p(
        _G,
        cBs,
        fx - 1,
        foot - 3,
        1,
        2
    )
end
function arm(self, p, sx, sy, deg, len, c, cs, ch)
    local a = deg * D2R
    local ex = __ADD(
        sx,
        math.cos(a) * len
    )
    local ey = __ADD(
        sy,
        math.sin(a) * len
    )
    ln(
        _G,
        p,
        c,
        sx,
        sy,
        ex,
        ey,
        3
    )
    ln(
        _G,
        p,
        cs,
        __ADD(sx, 0.5),
        __ADD(sy, 0.5),
        __ADD(ex, 0.5),
        __ADD(ey, 0.5),
        1
    )
    p(
        _G,
        ch,
        ex - 1.5,
        ey - 1.5,
        4,
        4
    )
    return {x = ex, y = ey}
end
function poly(self, p, col, pts)
    local y0 = 1000000000
    local y1 = -1000000000
    for ____, q in __TS__Iterator(pts) do
        y0 = math.min(y0, q[2])
        y1 = math.max(y1, q[2])
    end
    do
        local y = math.floor(y0)
        while y <= math.ceil(y1) do
            local xs = {}
            do
                local i = 0
                while __LT(
                    i,
                    __LEN(pts)
                ) do
                    local ax, ay = table.unpack(pts[i + 1], 1, 2)
                    local bx, by = table.unpack(
                        pts[__MOD(
                            i + 1,
                            __LEN(pts)
                        ) + 1],
                        1,
                        2
                    )
                    if __LE(ay, y + 0.5) and __GT(by, y + 0.5) or __LE(by, y + 0.5) and __GT(ay, y + 0.5) then
                        xs[#xs + 1] = __ADD(ax, (y + 0.5 - ay) * (bx - ax) / (by - ay))
                    end
                    i = i + 1
                end
            end
            __TS__ArraySort(
                xs,
                function(____, a, b) return a - b end
            )
            do
                local k = 0
                while k + 1 < #xs do
                    local a = math.floor(xs[k + 1] + 0.5)
                    local b = math.floor(xs[k + 1 + 1] + 0.5)
                    if b > a then
                        p(
                            _G,
                            col,
                            a,
                            y,
                            b - a,
                            1
                        )
                    end
                    k = k + 2
                end
            end
            y = y + 1
        end
    end
end
function hum(self, p, f, m, i, o)
    local ____temp_17
    if m == "atk" then
        ____temp_17 = ({-1, 2, 2, 1})[__IX(i)]
    else
        ____temp_17 = 0
    end
    local L = ____temp_17
    local cx = 17 + L
    local b = f.bob
    local sw = f.sw
    local c = {
        f = f,
        m = m,
        i = i,
        L = L,
        cx = cx,
        b = b,
        sw = sw,
        ty = __ADD(26, b),
        th = 11 - b,
        hy = __ADD(9, b),
        sh = __ADD(28, b)
    }
    if __T(o.pre) then
        o:pre(c)
    end
    leg(
        _G,
        p,
        cx - 3,
        37,
        f.fb - L,
        f.lb,
        o.lb[1],
        o.lb[2],
        o.lb[3],
        o.lb[4]
    )
    leg(
        _G,
        p,
        cx + 1,
        37,
        f.ff,
        f.lf,
        o.lf[1],
        o.lf[2],
        o.lf[3],
        o.lf[4]
    )
    o:body(c)
    o:head(c)
    if __T(o.post) then
        o:post(c)
    end
    if m == "cheer" and __T(o.ca) then
        local w = ({0, -1, 1, -1})[__IX(i)]
        local hx = cx - 10 + w
        local hy = __ADD(
            c.hy,
            ({3, 1, 2, 0})[__IX(i)]
        )
        ln(
            _G,
            p,
            "#14100c",
            cx - 4,
            c.sh - 1,
            hx + 1,
            __ADD(hy, 3),
            5
        )
        ln(
            _G,
            p,
            o.ca,
            cx - 4,
            c.sh - 1,
            hx + 1,
            __ADD(hy, 3),
            3
        )
        p(
            _G,
            "#14100c",
            hx - 2,
            hy - 2,
            6,
            6
        )
        p(
            _G,
            o.cs,
            hx - 1,
            hy - 1,
            4,
            4
        )
        p(
            _G,
            "#ffffff",
            hx - 1,
            hy - 1,
            1,
            1
        )
    end
end
SWG = function(____, c)
    local ____temp_20
    if c.m == "cheer" then
        ____temp_20 = ({{-60, -95}, {-72, -88}, {-58, -100}, {-50, -95}})[__IX(c.i)]
    else
        local ____temp_19
        if c.m == "atk" then
            ____temp_19 = ({{-130, -165}, {-15, 10}, {40, 75}, {65, -35}})[__IX(c.i)]
        else
            local ____temp_18
            if c.m == "walk" then
                ____temp_18 = {60 + c.sw * 18, -70 + c.sw * 12}
            else
                ____temp_18 = {68 + c.b * 4, -72 + c.b * 3}
            end
            ____temp_19 = ____temp_18
        end
        ____temp_20 = ____temp_19
    end
    return ____temp_20
end
BKA = function(____, c)
    local ____temp_23
    if c.m == "cheer" then
        ____temp_23 = ({-105, -118, -100, -112})[__IX(c.i)]
    else
        local ____temp_22
        if c.m == "walk" then
            ____temp_22 = 95 - c.sw * 28
        else
            local ____temp_21
            if c.m == "atk" then
                ____temp_21 = ({120, 60, 40, 70})[__IX(c.i)]
            else
                ____temp_21 = 85 + c.b * 3
            end
            ____temp_22 = ____temp_21
        end
        ____temp_23 = ____temp_22
    end
    return ____temp_23
end
SHA = function(____, c)
    local ____temp_26
    if c.m == "cheer" then
        ____temp_26 = ({{-60, -95}, {-72, -88}, {-58, -100}, {-50, -95}})[__IX(c.i)]
    else
        local ____temp_25
        if c.m == "atk" then
            ____temp_25 = ({{-120, -160}, {-20, 5}, {30, 60}, {60, 100}})[__IX(c.i)]
        else
            local ____temp_24
            if c.m == "walk" then
                ____temp_24 = {100 - c.sw * 20, 130 - c.sw * 15}
            else
                ____temp_24 = {95 + c.b * 3, 125}
            end
            ____temp_25 = ____temp_24
        end
        ____temp_26 = ____temp_25
    end
    return ____temp_26
end
function torsoBase(self, p, c, C0, C1, C2)
    p(
        _G,
        C1,
        c.cx - 5,
        c.ty,
        11,
        c.th
    )
    p(
        _G,
        C1,
        c.cx - 6,
        __ADD(c.ty, 2),
        13,
        c.th - 3
    )
    p(
        _G,
        C0,
        c.cx - 6,
        __ADD(c.ty, 2),
        2,
        c.th - 3
    )
    p(
        _G,
        C2,
        __ADD(c.cx, 4),
        __ADD(c.ty, 2),
        2,
        math.max(1, c.th - 5)
    )
end
function weap(self, p, h, deg, len, c0, c1, t)
    if t == nil then
        t = 2
    end
    local a = deg * D2R
    local ca = math.cos(a)
    local sa = math.sin(a)
    ln(
        _G,
        p,
        c0,
        h.x - ca * 2,
        h.y - sa * 2,
        __ADD(h.x, ca * len),
        __ADD(h.y, sa * len),
        t
    )
    ln(
        _G,
        p,
        c1,
        h.x - ca,
        h.y - sa,
        __ADD(h.x, ca * (len - 1)),
        __ADD(h.y, sa * (len - 1)),
        1
    )
    return {
        x = __ADD(h.x, ca * len),
        y = __ADD(h.y, sa * len),
        ca = ca,
        sa = sa,
        nx = -sa,
        ny = ca
    }
end
faceEye = function(____, p, x, y)
    p(
        _G,
        "#1c1410",
        x,
        y,
        2,
        3
    )
    p(
        _G,
        "#ffffff",
        x,
        y,
        1,
        1
    )
end
function drScav1(self, p, f, m, i)
    local SK = "#f0c6a4"
    local SK2 = "#c8987a"
    local H0 = "#7a7484"
    local H1 = "#b6b0c0"
    local H2 = "#d6d2de"
    local H3 = "#f2f0f6"
    local J0 = "#262a30"
    local J1 = "#3a4048"
    local J2 = "#525a64"
    local OR = "#e2992a"
    local OR0 = "#a8681a"
    local MK = "#2c2c32"
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            ca = J1,
            cs = SK,
            lb = {"#2a2e36", "#1e2128", "#3a3028", "#221a14"},
            lf = {"#363b44", "#2a2e36", "#4a3e32", "#2a2018"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                arm(
                    _G,
                    p,
                    cx - 2,
                    c.sh,
                    BKA(_G, c),
                    5,
                    J0,
                    J0,
                    SK2
                )
                p(
                    _G,
                    "#3a3a3c",
                    cx - 13,
                    ty - 4,
                    9,
                    13
                )
                p(
                    _G,
                    "#4e4c4a",
                    cx - 12,
                    ty - 3,
                    7,
                    11
                )
                p(
                    _G,
                    "#5e5c58",
                    cx - 12,
                    ty - 3,
                    7,
                    1
                )
                p(
                    _G,
                    "#2e2e30",
                    cx - 9,
                    ty - 1,
                    1,
                    7
                )
                p(
                    _G,
                    "#6a6660",
                    cx - 11,
                    __ADD(ty, 1),
                    3,
                    2
                )
                p(
                    _G,
                    "#5a3e28",
                    cx - 14,
                    __ADD(ty, 8),
                    10,
                    4
                )
                p(
                    _G,
                    "#7a5638",
                    cx - 14,
                    __ADD(ty, 8),
                    10,
                    1
                )
                p(
                    _G,
                    "#3e2a1a",
                    cx - 10,
                    __ADD(ty, 8),
                    1,
                    4
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                torsoBase(
                    _G,
                    p,
                    c,
                    J0,
                    J1,
                    J2
                )
                p(
                    _G,
                    J0,
                    __ADD(cx, 1),
                    __ADD(ty, 3),
                    1,
                    c.th - 4
                )
                p(
                    _G,
                    "#6a727c",
                    __ADD(cx, 2),
                    __ADD(ty, 5),
                    3,
                    3
                )
                p(
                    _G,
                    J0,
                    __ADD(cx, 2),
                    __ADD(ty, 7),
                    3,
                    1
                )
                p(
                    _G,
                    OR,
                    cx - 6,
                    ty - 1,
                    13,
                    3
                )
                p(
                    _G,
                    OR0,
                    cx - 6,
                    __ADD(ty, 1),
                    13,
                    1
                )
                p(
                    _G,
                    OR,
                    __ADD(cx, 2),
                    __ADD(ty, 2),
                    3,
                    3
                )
                p(
                    _G,
                    OR0,
                    __ADD(cx, 2),
                    __ADD(ty, 4),
                    3,
                    1
                )
                p(
                    _G,
                    "#1e2126",
                    cx - 5,
                    35,
                    11,
                    1
                )
                p(
                    _G,
                    "#2e323a",
                    cx - 6,
                    36,
                    13,
                    1
                )
            end,
            head = function(____, c)
                local hy = c.hy
                local cx = c.cx
                p(
                    _G,
                    SK,
                    cx - 4,
                    __ADD(hy, 4),
                    11,
                    10
                )
                p(
                    _G,
                    SK,
                    cx - 3,
                    __ADD(hy, 14),
                    9,
                    1
                )
                p(
                    _G,
                    SK2,
                    cx - 4,
                    __ADD(hy, 9),
                    2,
                    4
                )
                p(
                    _G,
                    MK,
                    cx - 2,
                    __ADD(hy, 11),
                    9,
                    4
                )
                p(
                    _G,
                    "#40404a",
                    cx - 1,
                    __ADD(hy, 11),
                    7,
                    1
                )
                p(
                    _G,
                    "#1a1418",
                    cx,
                    __ADD(hy, 7),
                    2,
                    3
                )
                p(
                    _G,
                    "#1a1418",
                    __ADD(cx, 5),
                    __ADD(hy, 7),
                    2,
                    3
                )
                p(
                    _G,
                    "#e8968c",
                    __ADD(cx, 5),
                    __ADD(hy, 10),
                    2,
                    1
                )
                p(
                    _G,
                    "#e8968c",
                    cx - 1,
                    __ADD(hy, 10),
                    1,
                    1
                )
                p(
                    _G,
                    H1,
                    cx - 7,
                    hy - 2,
                    15,
                    1
                )
                p(
                    _G,
                    H1,
                    cx - 8,
                    hy - 1,
                    17,
                    5
                )
                p(
                    _G,
                    H1,
                    cx - 6,
                    hy - 3,
                    12,
                    1
                )
                p(
                    _G,
                    H1,
                    cx - 4,
                    hy - 4,
                    3,
                    1
                )
                p(
                    _G,
                    H1,
                    __ADD(cx, 2),
                    hy - 4,
                    3,
                    1
                )
                p(
                    _G,
                    H1,
                    __ADD(cx, 9),
                    hy,
                    2,
                    2
                )
                p(
                    _G,
                    H1,
                    __ADD(cx, 9),
                    __ADD(hy, 3),
                    2,
                    2
                )
                p(
                    _G,
                    H1,
                    __ADD(cx, 8),
                    __ADD(hy, 5),
                    2,
                    2
                )
                p(
                    _G,
                    H1,
                    cx - 8,
                    __ADD(hy, 4),
                    4,
                    8
                )
                p(
                    _G,
                    H0,
                    cx - 8,
                    __ADD(hy, 9),
                    2,
                    4
                )
                p(
                    _G,
                    H1,
                    cx - 4,
                    __ADD(hy, 4),
                    12,
                    1
                )
                p(
                    _G,
                    H1,
                    cx - 3,
                    __ADD(hy, 5),
                    2,
                    1
                )
                p(
                    _G,
                    H1,
                    __ADD(cx, 1),
                    __ADD(hy, 5),
                    1,
                    1
                )
                p(
                    _G,
                    H1,
                    __ADD(cx, 3),
                    __ADD(hy, 5),
                    2,
                    2
                )
                p(
                    _G,
                    H1,
                    __ADD(cx, 7),
                    __ADD(hy, 5),
                    1,
                    2
                )
                p(
                    _G,
                    H2,
                    cx - 5,
                    hy - 2,
                    9,
                    2
                )
                p(
                    _G,
                    H3,
                    cx - 3,
                    hy - 2,
                    3,
                    1
                )
                p(
                    _G,
                    H2,
                    __ADD(cx, 3),
                    __ADD(hy, 1),
                    5,
                    1
                )
                p(
                    _G,
                    H2,
                    __ADD(cx, 9),
                    __ADD(hy, 3),
                    1,
                    1
                )
                p(
                    _G,
                    H0,
                    cx - 6,
                    __ADD(hy, 3),
                    2,
                    1
                )
                p(
                    _G,
                    "#2a2628",
                    cx - 7,
                    hy - 3,
                    9,
                    2
                )
                p(
                    _G,
                    "#2a2628",
                    cx - 9,
                    hy - 1,
                    2,
                    5
                )
                p(
                    _G,
                    "#2a2a30",
                    cx - 10,
                    __ADD(hy, 4),
                    6,
                    7
                )
                p(
                    _G,
                    "#44444c",
                    cx - 9,
                    __ADD(hy, 5),
                    4,
                    5
                )
                p(
                    _G,
                    OR,
                    cx - 8,
                    __ADD(hy, 7),
                    2,
                    2
                )
                p(
                    _G,
                    "#2a2628",
                    cx - 11,
                    hy - 2,
                    1,
                    7
                )
                p(
                    _G,
                    "#3a3a42",
                    cx - 12,
                    hy - 4,
                    2,
                    2
                )
            end,
            post = function(____, c)
                local sw = SWG(_G, c)
                local ____temp_28
                if c.m == "idle" then
                    ____temp_28 = 50 + c.b * 4
                else
                    local ____temp_27
                    if c.m == "walk" then
                        ____temp_27 = 45 + c.sw * 14
                    else
                        ____temp_27 = sw[1]
                    end
                    ____temp_28 = ____temp_27
                end
                local aF = ____temp_28
                local ____temp_30
                if c.m == "idle" then
                    ____temp_30 = -38 + c.b * 3
                else
                    local ____temp_29
                    if c.m == "walk" then
                        ____temp_29 = -42 + c.sw * 8
                    else
                        ____temp_29 = sw[2]
                    end
                    ____temp_30 = ____temp_29
                end
                local wA = ____temp_30
                local h = arm(
                    _G,
                    p,
                    __ADD(c.cx, 2),
                    c.sh,
                    aF,
                    5,
                    J1,
                    J2,
                    SK
                )
                p(
                    _G,
                    OR,
                    __ADD(c.cx, 1),
                    __ADD(c.sh, 1),
                    3,
                    2
                )
                local w = weap(
                    _G,
                    p,
                    h,
                    wA,
                    13,
                    "#4a4e56",
                    "#7a808a",
                    2
                )
                p(
                    _G,
                    "#c8862a",
                    w.x - 2,
                    w.y - 2,
                    4,
                    4
                )
                p(
                    _G,
                    "#ecb262",
                    w.x - 2,
                    w.y - 2,
                    2,
                    1
                )
                do
                    local k = 1
                    while k <= 4 do
                        for ____, sd in ipairs({-1, 1}) do
                            p(
                                _G,
                                k == 4 and OR0 or "#c8862a",
                                __ADD(
                                    __ADD(w.x, w.ca * k),
                                    w.nx * sd * 2
                                ) - 1,
                                __ADD(
                                    __ADD(w.y, w.sa * k),
                                    w.ny * sd * 2
                                ) - 1,
                                2,
                                2
                            )
                        end
                        k = k + 1
                    end
                end
                p(
                    _G,
                    SK,
                    h.x - 1.5,
                    h.y - 1.5,
                    3,
                    3
                )
            end
        }
    )
end
function drScav2(self, p, f, m, i)
    local M0 = "#2c3036"
    local M1 = "#4e545c"
    local M2 = "#6e767e"
    local M3 = "#949ca4"
    local OL0 = "#3a3e26"
    local OL1 = "#565c38"
    local OL2 = "#727a4c"
    local OR = "#e2902a"
    local OR0 = "#a8641a"
    local OR2 = "#ffc060"
    local BR = "#6e4c2e"
    local BR0 = "#4a321c"
    local BR2 = "#8e6a44"
    local PD = "#a8a498"
    local PD2 = "#cac6ba"
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            ca = OL1,
            cs = "#4a3a2a",
            lb = {"#363a28", "#282a1e", "#4a3a28", "#2a1e14"},
            lf = {"#44482e", "#343824", "#5a4632", "#33251a"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    "#7a4e26",
                    cx - 12,
                    ty - 2,
                    7,
                    12
                )
                p(
                    _G,
                    "#a06a34",
                    cx - 11,
                    ty - 1,
                    5,
                    10
                )
                p(
                    _G,
                    "#7a4e26",
                    cx - 11,
                    __ADD(ty, 4),
                    5,
                    1
                )
                p(
                    _G,
                    "#1c1a18",
                    cx - 15,
                    ty - 9,
                    7,
                    13
                )
                p(
                    _G,
                    "#6a5e50",
                    cx - 14,
                    ty - 8,
                    5,
                    11
                )
                p(
                    _G,
                    "#8e8070",
                    cx - 14,
                    ty - 8,
                    5,
                    1
                )
                p(
                    _G,
                    "#4a4036",
                    cx - 14,
                    __ADD(ty, 2),
                    5,
                    1
                )
                p(
                    _G,
                    "#2a2420",
                    cx - 12,
                    ty - 5,
                    1,
                    1
                )
                p(
                    _G,
                    "#2a2420",
                    cx - 12,
                    ty,
                    1,
                    1
                )
                arm(
                    _G,
                    p,
                    cx - 2,
                    c.sh,
                    BKA(_G, c),
                    5,
                    OL0,
                    OL0,
                    "#4a3a2a"
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    OL1,
                    cx - 8,
                    ty,
                    17,
                    __ADD(c.th, 1)
                )
                p(
                    _G,
                    OL1,
                    cx - 9,
                    __ADD(ty, 2),
                    19,
                    c.th - 3
                )
                p(
                    _G,
                    OL0,
                    cx - 9,
                    __ADD(ty, 2),
                    2,
                    c.th - 3
                )
                p(
                    _G,
                    OL2,
                    __ADD(cx, 7),
                    __ADD(ty, 2),
                    2,
                    c.th - 4
                )
                p(
                    _G,
                    "#2a1c10",
                    cx - 5,
                    __ADD(ty, 1),
                    12,
                    9
                )
                p(
                    _G,
                    OR,
                    cx - 4,
                    __ADD(ty, 2),
                    10,
                    7
                )
                p(
                    _G,
                    OR0,
                    cx - 4,
                    __ADD(ty, 7),
                    10,
                    1
                )
                p(
                    _G,
                    OR2,
                    cx - 3,
                    __ADD(ty, 2),
                    3,
                    1
                )
                p(
                    _G,
                    "#8a4e14",
                    __ADD(cx, 1),
                    __ADD(ty, 2),
                    1,
                    6
                )
                p(
                    _G,
                    BR0,
                    cx - 8,
                    __ADD(ty, 9),
                    17,
                    2
                )
                p(
                    _G,
                    "#c8a040",
                    cx,
                    __ADD(ty, 8),
                    2,
                    2
                )
                p(
                    _G,
                    BR,
                    cx - 9,
                    ty - 1,
                    19,
                    3
                )
                p(
                    _G,
                    BR2,
                    cx - 8,
                    ty - 1,
                    13,
                    1
                )
                p(
                    _G,
                    "#2a1c10",
                    cx - 9,
                    __ADD(ty, 2),
                    19,
                    1
                )
                p(
                    _G,
                    "#5e5a50",
                    cx - 12,
                    ty - 2,
                    8,
                    8
                )
                p(
                    _G,
                    PD,
                    cx - 11,
                    ty - 1,
                    6,
                    6
                )
                p(
                    _G,
                    PD2,
                    cx - 11,
                    ty - 1,
                    6,
                    1
                )
                p(
                    _G,
                    PD2,
                    cx - 11,
                    ty - 1,
                    1,
                    3
                )
                p(
                    _G,
                    "#7e7a70",
                    cx - 11,
                    __ADD(ty, 4),
                    6,
                    1
                )
                p(
                    _G,
                    "#5e5a50",
                    cx - 9,
                    __ADD(ty, 1),
                    1,
                    1
                )
                p(
                    _G,
                    "#2a2420",
                    cx - 6,
                    35,
                    13,
                    1
                )
            end,
            head = function(____, c)
                local hy = c.hy
                local cx = c.cx
                p(
                    _G,
                    M1,
                    cx - 8,
                    hy - 2,
                    17,
                    16
                )
                p(
                    _G,
                    M1,
                    cx - 7,
                    hy - 3,
                    15,
                    1
                )
                p(
                    _G,
                    M2,
                    cx - 7,
                    hy - 3,
                    15,
                    1
                )
                p(
                    _G,
                    M3,
                    cx - 5,
                    hy - 3,
                    6,
                    1
                )
                p(
                    _G,
                    M2,
                    cx - 8,
                    hy - 2,
                    1,
                    4
                )
                p(
                    _G,
                    M0,
                    cx - 8,
                    __ADD(hy, 2),
                    2,
                    12
                )
                p(
                    _G,
                    M2,
                    cx - 5,
                    hy,
                    1,
                    8
                )
                p(
                    _G,
                    M0,
                    cx - 8,
                    __ADD(hy, 9),
                    17,
                    1
                )
                p(
                    _G,
                    M0,
                    cx - 2,
                    __ADD(hy, 11),
                    11,
                    1
                )
                p(
                    _G,
                    "#14161a",
                    cx - 8,
                    __ADD(hy, 14),
                    17,
                    1
                )
                for ____, rx in ipairs({
                    cx - 6,
                    __ADD(cx, 7)
                }) do
                    p(
                        _G,
                        M3,
                        rx,
                        __ADD(hy, 11),
                        1,
                        1
                    )
                end
                p(
                    _G,
                    M3,
                    cx - 6,
                    __ADD(hy, 3),
                    1,
                    1
                )
                p(
                    _G,
                    M3,
                    __ADD(cx, 7),
                    hy - 1,
                    1,
                    1
                )
                p(
                    _G,
                    M3,
                    cx - 1,
                    __ADD(hy, 2),
                    11,
                    6
                )
                p(
                    _G,
                    "#c4cad0",
                    cx - 1,
                    __ADD(hy, 2),
                    11,
                    1
                )
                p(
                    _G,
                    "#121418",
                    cx,
                    __ADD(hy, 3),
                    9,
                    4
                )
                p(
                    _G,
                    OR,
                    __ADD(cx, 1),
                    __ADD(hy, 4),
                    7,
                    2
                )
                p(
                    _G,
                    OR0,
                    __ADD(cx, 1),
                    __ADD(hy, 5),
                    7,
                    1
                )
                p(
                    _G,
                    OR2,
                    __ADD(cx, 1),
                    __ADD(hy, 4),
                    2,
                    1
                )
            end,
            post = function(____, c)
                local sw = SWG(_G, c)
                local ____temp_32
                if c.m == "idle" then
                    ____temp_32 = 40 + c.b * 4
                else
                    local ____temp_31
                    if c.m == "walk" then
                        ____temp_31 = 40 + c.sw * 12
                    else
                        ____temp_31 = sw[1]
                    end
                    ____temp_32 = ____temp_31
                end
                local aF = ____temp_32
                local ____temp_34
                if c.m == "idle" then
                    ____temp_34 = -24 + c.b * 3
                else
                    local ____temp_33
                    if c.m == "walk" then
                        ____temp_33 = -26 + c.sw * 8
                    else
                        ____temp_33 = sw[2]
                    end
                    ____temp_34 = ____temp_33
                end
                local wA = ____temp_34
                local h = arm(
                    _G,
                    p,
                    __ADD(c.cx, 2),
                    c.sh,
                    aF,
                    5,
                    OL1,
                    OL2,
                    "#5a3a22"
                )
                local w = weap(
                    _G,
                    p,
                    h,
                    wA,
                    5,
                    "#6a4220",
                    "#9a7046",
                    3
                )
                local ex = __ADD(w.x, w.ca * 6)
                local ey = __ADD(w.y, w.sa * 6)
                ln(
                    _G,
                    p,
                    "#16181c",
                    w.x,
                    w.y,
                    ex,
                    ey,
                    8
                )
                ln(
                    _G,
                    p,
                    "#3a3e44",
                    w.x,
                    w.y,
                    ex,
                    ey,
                    6
                )
                ln(
                    _G,
                    p,
                    "#5a6068",
                    w.x - w.nx * 1.5,
                    w.y - w.ny * 1.5,
                    ex - w.nx * 1.5,
                    ey - w.ny * 1.5,
                    1
                )
                for ____, ____value in ipairs({
                    {1, -1, 4},
                    {3.5, -1, 4},
                    {6, -1, 4},
                    {2, 1, 4},
                    {4.5, 1, 4}
                }) do
                    local k = ____value[1]
                    local sd = ____value[2]
                    local o = ____value[3]
                    p(
                        _G,
                        PD2,
                        __ADD(
                            __ADD(w.x, w.ca * k),
                            w.nx * sd * o
                        ) - 1,
                        __ADD(
                            __ADD(w.y, w.sa * k),
                            w.ny * sd * o
                        ) - 1,
                        2,
                        2
                    )
                end
                p(
                    _G,
                    PD2,
                    __ADD(ex, w.ca * 3) - 1,
                    __ADD(ey, w.sa * 3) - 1,
                    2,
                    2
                )
                p(
                    _G,
                    PD2,
                    __ADD(
                        __ADD(ex, w.ca * 2),
                        w.nx * 3
                    ) - 1,
                    __ADD(
                        __ADD(ey, w.sa * 2),
                        w.ny * 3
                    ) - 1,
                    2,
                    2
                )
                p(
                    _G,
                    "#1c140c",
                    h.x - 2.5,
                    h.y - 2.5,
                    5,
                    5
                )
                p(
                    _G,
                    "#6a4628",
                    h.x - 1.5,
                    h.y - 1.5,
                    3,
                    3
                )
            end
        }
    )
end
function drShield1(self, p, f, m, i)
    local SK = "#f2c6a4"
    local SK2 = "#c8987a"
    local HM0 = "#30343c"
    local HM1 = "#565c66"
    local HM2 = "#7c848e"
    local V0 = "#1e5a66"
    local V1 = "#4ad8e8"
    local V2 = "#c0f8ff"
    local HR = "#5a3a26"
    local A0 = "#4e535c"
    local A1 = "#888d96"
    local A2 = "#b8bcc4"
    local OR = "#e2992a"
    local RD = "#a83a26"
    local RD0 = "#76261a"
    local ____temp_35
    if m == "atk" then
        ____temp_35 = ({-1, 3, 2, 1})[__IX(i)]
    else
        ____temp_35 = 0
    end
    local sp = ____temp_35
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            ca = A1,
            cs = "#5a5e66",
            lb = {"#363a42", "#262a30", "#3a3028", "#221a14"},
            lf = {"#444952", "#33373e", "#4a3e32", "#2a2018"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    "#4a3018",
                    cx - 11,
                    ty - 1,
                    7,
                    10
                )
                p(
                    _G,
                    "#7a5232",
                    cx - 10,
                    ty,
                    5,
                    8
                )
                p(
                    _G,
                    "#9a6c40",
                    cx - 10,
                    ty,
                    5,
                    1
                )
                p(
                    _G,
                    "#4a3018",
                    cx - 10,
                    __ADD(ty, 4),
                    5,
                    1
                )
                local aB, wA = table.unpack(
                    SHA(_G, c),
                    1,
                    2
                )
                local h = arm(
                    _G,
                    p,
                    cx - 3,
                    c.sh,
                    aB,
                    5,
                    A0,
                    A0,
                    "#4a4e56"
                )
                weap(
                    _G,
                    p,
                    h,
                    wA,
                    7,
                    "#2a2e34",
                    "#5a606a",
                    2
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                torsoBase(
                    _G,
                    p,
                    c,
                    A0,
                    A1,
                    A2
                )
                p(
                    _G,
                    A2,
                    cx - 3,
                    __ADD(ty, 3),
                    6,
                    3
                )
                p(
                    _G,
                    A1,
                    cx - 3,
                    __ADD(ty, 6),
                    6,
                    1
                )
                p(
                    _G,
                    "#5a3e24",
                    cx - 6,
                    __ADD(ty, 8),
                    13,
                    2
                )
                p(
                    _G,
                    "#c8a040",
                    cx,
                    __ADD(ty, 8),
                    2,
                    2
                )
                p(
                    _G,
                    OR,
                    cx - 7,
                    __ADD(ty, 1),
                    3,
                    2
                )
                p(
                    _G,
                    "#c47a1a",
                    cx - 7,
                    __ADD(ty, 3),
                    3,
                    1
                )
                p(
                    _G,
                    RD,
                    cx - 5,
                    ty - 1,
                    11,
                    3
                )
                p(
                    _G,
                    RD0,
                    cx - 5,
                    __ADD(ty, 1),
                    11,
                    1
                )
                p(
                    _G,
                    RD,
                    cx - 4,
                    __ADD(ty, 2),
                    3,
                    3
                )
                p(
                    _G,
                    RD0,
                    cx - 4,
                    __ADD(ty, 4),
                    3,
                    1
                )
                p(
                    _G,
                    "#2a2e34",
                    cx - 5,
                    35,
                    11,
                    1
                )
            end,
            head = function(____, c)
                local hy = c.hy
                local cx = c.cx
                p(
                    _G,
                    SK,
                    cx - 4,
                    __ADD(hy, 5),
                    11,
                    9
                )
                p(
                    _G,
                    SK,
                    cx - 3,
                    __ADD(hy, 14),
                    9,
                    1
                )
                p(
                    _G,
                    SK2,
                    cx - 4,
                    __ADD(hy, 10),
                    2,
                    4
                )
                p(
                    _G,
                    HR,
                    cx - 6,
                    __ADD(hy, 5),
                    4,
                    6
                )
                p(
                    _G,
                    HR,
                    cx - 3,
                    __ADD(hy, 5),
                    3,
                    2
                )
                p(
                    _G,
                    HR,
                    __ADD(cx, 2),
                    __ADD(hy, 5),
                    2,
                    1
                )
                p(
                    _G,
                    "#3e2618",
                    cx - 6,
                    __ADD(hy, 9),
                    2,
                    2
                )
                p(
                    _G,
                    "#1a1418",
                    __ADD(cx, 1),
                    __ADD(hy, 9),
                    2,
                    2
                )
                p(
                    _G,
                    "#1a1418",
                    __ADD(cx, 5),
                    __ADD(hy, 9),
                    2,
                    2
                )
                p(
                    _G,
                    RD,
                    cx - 4,
                    __ADD(hy, 11),
                    11,
                    5
                )
                p(
                    _G,
                    "#c4503a",
                    cx - 2,
                    __ADD(hy, 11),
                    7,
                    1
                )
                p(
                    _G,
                    RD0,
                    cx - 4,
                    __ADD(hy, 14),
                    11,
                    1
                )
                p(
                    _G,
                    RD0,
                    cx - 3,
                    __ADD(hy, 12),
                    1,
                    2
                )
                local hg = __ADD(hy, 4)
                p(
                    _G,
                    HM1,
                    cx - 9,
                    hg - 3,
                    18,
                    8
                )
                p(
                    _G,
                    HM1,
                    cx - 7,
                    hg - 5,
                    14,
                    2
                )
                p(
                    _G,
                    HM1,
                    cx - 9,
                    __ADD(hg, 5),
                    4,
                    5
                )
                p(
                    _G,
                    HM0,
                    cx - 9,
                    __ADD(hg, 8),
                    4,
                    2
                )
                p(
                    _G,
                    HM2,
                    cx - 5,
                    hg - 5,
                    8,
                    2
                )
                p(
                    _G,
                    HM2,
                    cx - 7,
                    hg - 3,
                    2,
                    2
                )
                p(
                    _G,
                    HM0,
                    cx - 9,
                    __ADD(hg, 2),
                    2,
                    3
                )
                p(
                    _G,
                    HM0,
                    cx - 3,
                    hg,
                    13,
                    5
                )
                p(
                    _G,
                    V0,
                    cx - 2,
                    __ADD(hg, 1),
                    11,
                    3
                )
                p(
                    _G,
                    V1,
                    cx - 1,
                    __ADD(hg, 1),
                    9,
                    2
                )
                p(
                    _G,
                    V2,
                    cx,
                    __ADD(hg, 1),
                    3,
                    1
                )
                p(
                    _G,
                    "#2a2628",
                    cx - 9,
                    hg - 10,
                    1,
                    8
                )
                p(
                    _G,
                    "#3a3a42",
                    cx - 10,
                    hg - 11,
                    2,
                    2
                )
            end,
            post = function(____, c)
                local cx = c.cx
                local b = c.b
                ln(
                    _G,
                    p,
                    A1,
                    __ADD(cx, 2),
                    c.sh,
                    __ADD(
                        __ADD(cx, 5),
                        sp
                    ),
                    __ADD(c.sh, 3),
                    3
                )
                local sx = __ADD(
                    __ADD(cx, 6),
                    sp
                )
                local sy = __ADD(21, b)
                local sw = 13
                local sh = 23
                p(
                    _G,
                    "#20242a",
                    sx,
                    __ADD(sy, 1),
                    sw,
                    sh - 2
                )
                p(
                    _G,
                    "#20242a",
                    __ADD(sx, 1),
                    sy,
                    sw - 2,
                    sh
                )
                p(
                    _G,
                    "#7e848c",
                    __ADD(sx, 1),
                    __ADD(sy, 1),
                    sw - 2,
                    sh - 2
                )
                p(
                    _G,
                    "#a6acb4",
                    __ADD(sx, 1),
                    __ADD(sy, 1),
                    2,
                    sh - 3
                )
                p(
                    _G,
                    "#5a6068",
                    __ADD(sx, sw) - 3,
                    __ADD(sy, 2),
                    2,
                    sh - 3
                )
                p(
                    _G,
                    "#c4c8ce",
                    __ADD(sx, 2),
                    __ADD(sy, 2),
                    3,
                    1
                )
                p(
                    _G,
                    OR,
                    __ADD(sx, 3),
                    __ADD(sy, 13),
                    7,
                    2
                )
                p(
                    _G,
                    OR,
                    __ADD(sx, 2),
                    __ADD(sy, sh) - 5,
                    8,
                    2
                )
                p(
                    _G,
                    "#b06c18",
                    __ADD(sx, 3),
                    __ADD(sy, 14),
                    7,
                    1
                )
                for ____, ____value in ipairs({
                    {
                        __ADD(sx, 6),
                        __ADD(sy, 4)
                    },
                    {
                        __ADD(sx, 3),
                        __ADD(sy, 9)
                    },
                    {
                        __ADD(sx, 8),
                        __ADD(sy, 18)
                    }
                }) do
                    local rx = ____value[1]
                    local ry = ____value[2]
                    p(
                        _G,
                        "#3e434a",
                        rx,
                        ry,
                        1,
                        1
                    )
                end
            end
        }
    )
end
function drShield2(self, p, f, m, i)
    local A0 = "#161b22"
    local A1 = "#28303a"
    local A2 = "#3c4652"
    local A3 = "#5a6672"
    local YL = "#e8b830"
    local YL0 = "#a87e1a"
    local CY = "#46e0e8"
    local CY2 = "#c0faff"
    local ____temp_36
    if m == "atk" then
        ____temp_36 = ({-1, 3, 2, 1})[__IX(i)]
    else
        ____temp_36 = 0
    end
    local sp = ____temp_36
    local ____ja_37 = m == "atk"
    if __T(____ja_37) then
        local ____jo_38 = i == 1
        if not __T(____jo_38) then
            ____jo_38 = i == 2
        end
        ____ja_37 = ____jo_38
    end
    local late = ____ja_37
    local function baton(____, c)
        local aB, wA = table.unpack(
            SHA(_G, c),
            1,
            2
        )
        local h = arm(
            _G,
            p,
            c.cx - 3,
            c.sh,
            aB,
            5,
            A1,
            A1,
            "#d08a5a"
        )
        weap(
            _G,
            p,
            h,
            wA,
            9,
            "#1c2026",
            "#454a52",
            2
        )
        p(
            _G,
            "#d08a5a",
            h.x - 1.5,
            h.y - 1.5,
            3,
            3
        )
    end
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            ca = A1,
            cs = "#d08a5a",
            lb = {"#262c34", "#1a1e24", "#1a1e24", "#0a0b0c"},
            lf = {"#343c46", "#262c34", "#262c34", "#0c0d0e"},
            pre = function(____, c)
                if not late then
                    baton(_G, c)
                end
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    A1,
                    cx - 9,
                    ty - 1,
                    18,
                    __ADD(c.th, 2)
                )
                p(
                    _G,
                    A0,
                    cx - 9,
                    ty - 1,
                    2,
                    __ADD(c.th, 2)
                )
                p(
                    _G,
                    A2,
                    cx - 4,
                    ty,
                    9,
                    4
                )
                p(
                    _G,
                    A3,
                    cx - 3,
                    ty,
                    6,
                    1
                )
                p(
                    _G,
                    A0,
                    cx - 4,
                    __ADD(ty, 4),
                    9,
                    1
                )
                p(
                    _G,
                    A2,
                    cx - 4,
                    __ADD(ty, 6),
                    8,
                    3
                )
                p(
                    _G,
                    A3,
                    cx - 4,
                    __ADD(ty, 6),
                    8,
                    1
                )
                p(
                    _G,
                    A2,
                    cx - 11,
                    ty - 1,
                    7,
                    7
                )
                p(
                    _G,
                    A3,
                    cx - 11,
                    ty - 1,
                    7,
                    1
                )
                p(
                    _G,
                    A0,
                    cx - 11,
                    __ADD(ty, 3),
                    7,
                    1
                )
                p(
                    _G,
                    "#7a828c",
                    cx - 6,
                    __ADD(ty, 7),
                    3,
                    2
                )
                p(
                    _G,
                    "#10141a",
                    cx - 7,
                    35,
                    14,
                    2
                )
            end,
            head = function(____, c)
                local hy = c.hy
                local cx = c.cx
                p(
                    _G,
                    A1,
                    cx - 8,
                    hy - 3,
                    17,
                    17
                )
                p(
                    _G,
                    A1,
                    cx - 6,
                    hy - 5,
                    13,
                    2
                )
                p(
                    _G,
                    A1,
                    cx - 9,
                    hy,
                    1,
                    11
                )
                p(
                    _G,
                    A1,
                    __ADD(cx, 9),
                    hy,
                    1,
                    10
                )
                p(
                    _G,
                    A2,
                    cx - 5,
                    hy - 5,
                    8,
                    2
                )
                p(
                    _G,
                    A3,
                    cx - 3,
                    hy - 5,
                    4,
                    1
                )
                p(
                    _G,
                    A2,
                    cx - 7,
                    hy - 3,
                    3,
                    2
                )
                p(
                    _G,
                    A0,
                    cx - 8,
                    __ADD(hy, 4),
                    2,
                    10
                )
                for ____, ox in ipairs({0, 4}) do
                    p(
                        _G,
                        YL,
                        __ADD(cx, ox),
                        hy - 4,
                        2,
                        1
                    )
                    p(
                        _G,
                        YL,
                        __ADD(
                            __ADD(cx, ox),
                            1
                        ),
                        hy - 3,
                        2,
                        1
                    )
                    p(
                        _G,
                        YL,
                        __ADD(
                            __ADD(cx, ox),
                            2
                        ),
                        hy - 2,
                        2,
                        1
                    )
                    p(
                        _G,
                        YL0,
                        __ADD(
                            __ADD(cx, ox),
                            3
                        ),
                        hy - 1,
                        1,
                        1
                    )
                end
                p(
                    _G,
                    "#9aaab8",
                    cx - 3,
                    __ADD(hy, 2),
                    14,
                    7
                )
                p(
                    _G,
                    "#c8d4de",
                    cx - 2,
                    __ADD(hy, 2),
                    12,
                    1
                )
                for ____, ____value in ipairs({
                    {
                        cx - 3,
                        __ADD(hy, 2)
                    },
                    {
                        __ADD(cx, 10),
                        __ADD(hy, 2)
                    },
                    {
                        cx - 3,
                        __ADD(hy, 8)
                    },
                    {
                        __ADD(cx, 10),
                        __ADD(hy, 8)
                    }
                }) do
                    local qx = ____value[1]
                    local qy = ____value[2]
                    p(
                        _G,
                        A1,
                        qx,
                        qy,
                        1,
                        1
                    )
                end
                p(
                    _G,
                    "#0a0e12",
                    cx - 2,
                    __ADD(hy, 3),
                    12,
                    5
                )
                p(
                    _G,
                    "#1e7a84",
                    cx - 1,
                    __ADD(hy, 4),
                    10,
                    3
                )
                p(
                    _G,
                    CY,
                    cx,
                    __ADD(hy, 4),
                    8,
                    2
                )
                p(
                    _G,
                    CY2,
                    __ADD(cx, 1),
                    __ADD(hy, 4),
                    3,
                    1
                )
                p(
                    _G,
                    A2,
                    cx,
                    __ADD(hy, 9),
                    9,
                    4
                )
                p(
                    _G,
                    A0,
                    cx,
                    __ADD(hy, 12),
                    9,
                    1
                )
                p(
                    _G,
                    A3,
                    __ADD(cx, 1),
                    __ADD(hy, 9),
                    7,
                    1
                )
                p(
                    _G,
                    A0,
                    cx - 7,
                    __ADD(hy, 14),
                    15,
                    1
                )
                disc(
                    _G,
                    p,
                    A0,
                    cx - 9,
                    __ADD(hy, 6),
                    5
                )
                disc(
                    _G,
                    p,
                    A2,
                    cx - 9,
                    __ADD(hy, 6),
                    4
                )
                disc(
                    _G,
                    p,
                    A1,
                    cx - 9,
                    __ADD(hy, 6),
                    2
                )
                p(
                    _G,
                    YL,
                    cx - 10,
                    __ADD(hy, 5),
                    2,
                    3
                )
                p(
                    _G,
                    A3,
                    cx - 11,
                    __ADD(hy, 3),
                    3,
                    1
                )
                p(
                    _G,
                    "#2a2628",
                    cx - 10,
                    hy - 10,
                    1,
                    12
                )
                p(
                    _G,
                    A3,
                    cx - 11,
                    hy - 11,
                    2,
                    2
                )
            end,
            post = function(____, c)
                local cx = c.cx
                local b = c.b
                ln(
                    _G,
                    p,
                    A1,
                    __ADD(cx, 2),
                    c.sh,
                    __ADD(
                        __ADD(cx, 5),
                        sp
                    ),
                    __ADD(c.sh, 3),
                    3
                )
                local sx = __ADD(
                    __ADD(cx, 5),
                    sp
                )
                local sy = __ADD(17, b)
                local sw = 14
                local sh = 27
                p(
                    _G,
                    "#0a0e12",
                    sx,
                    __ADD(sy, 2),
                    sw,
                    sh - 3
                )
                p(
                    _G,
                    "#0a0e12",
                    __ADD(sx, 1),
                    sy,
                    sw - 2,
                    sh
                )
                p(
                    _G,
                    "#0a0e12",
                    __ADD(sx, 2),
                    sy - 1,
                    sw - 4,
                    1
                )
                p(
                    _G,
                    A1,
                    __ADD(sx, 1),
                    __ADD(sy, 1),
                    sw - 2,
                    sh - 2
                )
                p(
                    _G,
                    A2,
                    __ADD(sx, 1),
                    __ADD(sy, 1),
                    2,
                    sh - 3
                )
                p(
                    _G,
                    A0,
                    __ADD(sx, sw) - 3,
                    __ADD(sy, 2),
                    2,
                    sh - 4
                )
                p(
                    _G,
                    A3,
                    __ADD(sx, 3),
                    __ADD(sy, 1),
                    5,
                    1
                )
                p(
                    _G,
                    "#0a0e12",
                    __ADD(sx, 7),
                    __ADD(sy, 3),
                    6,
                    3
                )
                p(
                    _G,
                    CY,
                    __ADD(sx, 8),
                    __ADD(sy, 4),
                    4,
                    1
                )
                p(
                    _G,
                    CY2,
                    __ADD(sx, 8),
                    __ADD(sy, 4),
                    1,
                    1
                )
                do
                    local k = 0
                    while k < 10 do
                        p(
                            _G,
                            k < 9 and YL or YL0,
                            __ADD(
                                __ADD(sx, 2),
                                k
                            ),
                            __ADD(sy, sh) - 6 - k,
                            3,
                            3
                        )
                        k = k + 1
                    end
                end
                if late then
                    baton(_G, c)
                end
            end
        }
    )
end
function drGun1(self, p, f, m, i)
    local SK = "#f0c4a0"
    local SK2 = "#c8967a"
    local HR0 = "#241a14"
    local HR1 = "#45312a"
    local HR2 = "#674a3a"
    local MK = "#2c2c32"
    local J0 = "#23282a"
    local J1 = "#363e40"
    local J2 = "#505a5a"
    local CY = "#46e0e8"
    local CY2 = "#c0faff"
    local ____temp_39
    if m == "atk" then
        ____temp_39 = ({-2, -1, -1, 0})[__IX(i)]
    else
        ____temp_39 = 0
    end
    local rc = ____temp_39
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            ca = J1,
            cs = SK,
            lb = {"#2e3036", "#22242a", "#3a3028", "#221a14"},
            lf = {"#3a3c44", "#2c2e34", "#4a3e32", "#2a2018"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    "#2e2012",
                    cx - 14,
                    ty - 6,
                    10,
                    17
                )
                p(
                    _G,
                    "#5a3e24",
                    cx - 13,
                    ty - 5,
                    8,
                    15
                )
                p(
                    _G,
                    "#7a5432",
                    cx - 13,
                    ty - 5,
                    8,
                    1
                )
                p(
                    _G,
                    "#4a3220",
                    cx - 13,
                    __ADD(ty, 4),
                    8,
                    1
                )
                p(
                    _G,
                    "#14161a",
                    cx - 13,
                    ty - 2,
                    5,
                    5
                )
                p(
                    _G,
                    "#1e7a84",
                    cx - 12,
                    ty - 1,
                    3,
                    3
                )
                p(
                    _G,
                    CY,
                    cx - 12,
                    ty - 1,
                    2,
                    2
                )
                p(
                    _G,
                    CY2,
                    cx - 12,
                    ty - 1,
                    1,
                    1
                )
                p(
                    _G,
                    "#2a2628",
                    cx - 12,
                    ty - 18,
                    1,
                    12
                )
                p(
                    _G,
                    "#3a3a42",
                    cx - 13,
                    ty - 20,
                    2,
                    3
                )
                ln(
                    _G,
                    p,
                    J0,
                    cx - 2,
                    c.sh,
                    __ADD(cx, 5),
                    __ADD(c.sh, 4),
                    3
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                torsoBase(
                    _G,
                    p,
                    c,
                    J0,
                    J1,
                    J2
                )
                ln(
                    _G,
                    p,
                    "#6a4a2a",
                    cx - 5,
                    ty,
                    __ADD(cx, 4),
                    __ADD(ty, 8),
                    2
                )
                p(
                    _G,
                    "#8a6a3a",
                    cx - 1,
                    __ADD(ty, 4),
                    2,
                    2
                )
                p(
                    _G,
                    "#5a3e24",
                    cx - 6,
                    __ADD(ty, 8),
                    13,
                    2
                )
                p(
                    _G,
                    "#2a2420",
                    cx - 5,
                    35,
                    11,
                    1
                )
            end,
            head = function(____, c)
                local hy = c.hy
                local cx = c.cx
                p(
                    _G,
                    SK,
                    cx - 4,
                    __ADD(hy, 5),
                    11,
                    9
                )
                p(
                    _G,
                    SK,
                    cx - 3,
                    __ADD(hy, 14),
                    9,
                    1
                )
                p(
                    _G,
                    SK2,
                    cx - 4,
                    __ADD(hy, 10),
                    2,
                    4
                )
                p(
                    _G,
                    MK,
                    cx - 3,
                    __ADD(hy, 11),
                    10,
                    4
                )
                p(
                    _G,
                    "#40404a",
                    cx - 2,
                    __ADD(hy, 11),
                    8,
                    1
                )
                p(
                    _G,
                    HR0,
                    cx,
                    __ADD(hy, 7),
                    3,
                    1
                )
                p(
                    _G,
                    HR0,
                    __ADD(cx, 5),
                    __ADD(hy, 7),
                    3,
                    1
                )
                p(
                    _G,
                    HR0,
                    __ADD(cx, 2),
                    __ADD(hy, 8),
                    1,
                    1
                )
                p(
                    _G,
                    HR0,
                    __ADD(cx, 5),
                    __ADD(hy, 8),
                    1,
                    1
                )
                p(
                    _G,
                    "#1a1418",
                    __ADD(cx, 1),
                    __ADD(hy, 8),
                    2,
                    2
                )
                p(
                    _G,
                    "#1a1418",
                    __ADD(cx, 5),
                    __ADD(hy, 8),
                    2,
                    2
                )
                p(
                    _G,
                    "#ec948a",
                    cx - 1,
                    __ADD(hy, 10),
                    1,
                    1
                )
                p(
                    _G,
                    HR1,
                    cx - 8,
                    hy - 2,
                    17,
                    7
                )
                p(
                    _G,
                    HR1,
                    cx - 7,
                    hy - 3,
                    15,
                    1
                )
                p(
                    _G,
                    HR1,
                    cx - 9,
                    __ADD(hy, 1),
                    2,
                    4
                )
                p(
                    _G,
                    HR1,
                    __ADD(cx, 9),
                    hy,
                    2,
                    3
                )
                p(
                    _G,
                    HR1,
                    __ADD(cx, 9),
                    __ADD(hy, 4),
                    2,
                    2
                )
                p(
                    _G,
                    HR1,
                    cx - 7,
                    hy - 5,
                    3,
                    2
                )
                p(
                    _G,
                    HR1,
                    cx - 3,
                    hy - 6,
                    3,
                    3
                )
                p(
                    _G,
                    HR1,
                    __ADD(cx, 2),
                    hy - 5,
                    3,
                    2
                )
                p(
                    _G,
                    HR1,
                    __ADD(cx, 6),
                    hy - 4,
                    3,
                    2
                )
                p(
                    _G,
                    HR1,
                    cx - 10,
                    hy - 1,
                    2,
                    2
                )
                p(
                    _G,
                    HR1,
                    cx - 9,
                    hy - 4,
                    2,
                    2
                )
                p(
                    _G,
                    HR1,
                    __ADD(cx, 9),
                    hy - 2,
                    2,
                    2
                )
                p(
                    _G,
                    HR1,
                    __ADD(cx, 10),
                    __ADD(hy, 2),
                    2,
                    2
                )
                p(
                    _G,
                    HR1,
                    cx - 11,
                    __ADD(hy, 3),
                    2,
                    2
                )
                p(
                    _G,
                    HR1,
                    cx,
                    hy - 7,
                    2,
                    2
                )
                p(
                    _G,
                    HR1,
                    cx - 8,
                    __ADD(hy, 5),
                    4,
                    6
                )
                p(
                    _G,
                    HR0,
                    cx - 8,
                    __ADD(hy, 8),
                    2,
                    3
                )
                p(
                    _G,
                    HR1,
                    cx - 4,
                    __ADD(hy, 5),
                    11,
                    1
                )
                p(
                    _G,
                    HR1,
                    cx - 3,
                    __ADD(hy, 6),
                    2,
                    1
                )
                p(
                    _G,
                    HR1,
                    __ADD(cx, 2),
                    __ADD(hy, 6),
                    2,
                    1
                )
                p(
                    _G,
                    HR1,
                    __ADD(cx, 6),
                    __ADD(hy, 6),
                    2,
                    2
                )
                p(
                    _G,
                    HR2,
                    cx - 5,
                    hy - 2,
                    6,
                    1
                )
                p(
                    _G,
                    HR2,
                    cx - 2,
                    hy - 5,
                    1,
                    2
                )
                p(
                    _G,
                    HR2,
                    __ADD(cx, 3),
                    hy - 1,
                    4,
                    1
                )
                p(
                    _G,
                    HR0,
                    cx - 6,
                    __ADD(hy, 3),
                    3,
                    1
                )
                p(
                    _G,
                    HR0,
                    __ADD(cx, 4),
                    __ADD(hy, 3),
                    2,
                    1
                )
            end,
            post = function(____, c)
                local cx = c.cx
                local ry = __ADD(29, c.b)
                local gx = __ADD(cx, rc)
                ln(
                    _G,
                    p,
                    J1,
                    __ADD(cx, 2),
                    c.sh,
                    __ADD(gx, 8),
                    ry,
                    3
                )
                p(
                    _G,
                    "#2a2e34",
                    __ADD(gx, 1),
                    ry - 1,
                    5,
                    3
                )
                p(
                    _G,
                    "#3a3e46",
                    __ADD(gx, 5),
                    ry - 2,
                    10,
                    4
                )
                p(
                    _G,
                    "#565c66",
                    __ADD(gx, 5),
                    ry - 2,
                    10,
                    1
                )
                p(
                    _G,
                    CY,
                    __ADD(gx, 7),
                    ry - 1,
                    6,
                    1
                )
                p(
                    _G,
                    "#2a2e34",
                    __ADD(gx, 9),
                    __ADD(ry, 2),
                    3,
                    4
                )
                p(
                    _G,
                    "#2a2e34",
                    __ADD(gx, 15),
                    ry - 1,
                    6,
                    2
                )
                p(
                    _G,
                    "#4a5058",
                    __ADD(gx, 15),
                    ry - 1,
                    6,
                    1
                )
                p(
                    _G,
                    CY,
                    __ADD(gx, 19),
                    ry - 1,
                    2,
                    2
                )
                p(
                    _G,
                    CY2,
                    __ADD(gx, 20),
                    ry - 1,
                    1,
                    1
                )
                p(
                    _G,
                    SK,
                    __ADD(gx, 7),
                    ry,
                    3,
                    3
                )
            end
        }
    )
end
function drGun2(self, p, f, m, i)
    local OL0 = "#2e3424"
    local OL1 = "#4c563a"
    local OL2 = "#6a7450"
    local D0 = "#1c2022"
    local D1 = "#2e3436"
    local D2 = "#464e50"
    local GN = "#5af09a"
    local GN0 = "#1e8a4e"
    local GN2 = "#d8ffe4"
    local ____temp_40
    if m == "atk" then
        ____temp_40 = ({-3, -2, -1, 0})[__IX(i)]
    else
        ____temp_40 = 0
    end
    local rc = ____temp_40
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            ca = D1,
            cs = "#c48a6a",
            lb = {"#283026", "#1c221a", "#22261e", "#101210"},
            lf = {"#36402e", "#283024", "#2c3226", "#141612"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                c.ry = __ADD(
                    __ADD(29, c.b),
                    c.m == "walk" and c.sw ~= 0 and 1 or 0
                )
                p(
                    _G,
                    "#14181a",
                    cx - 14,
                    ty - 6,
                    10,
                    17
                )
                p(
                    _G,
                    D1,
                    cx - 13,
                    ty - 5,
                    8,
                    15
                )
                p(
                    _G,
                    D2,
                    cx - 13,
                    ty - 5,
                    8,
                    1
                )
                p(
                    _G,
                    OL1,
                    cx - 12,
                    ty - 2,
                    5,
                    4
                )
                p(
                    _G,
                    OL0,
                    cx - 12,
                    __ADD(ty, 3),
                    6,
                    2
                )
                p(
                    _G,
                    D0,
                    cx - 13,
                    __ADD(ty, 6),
                    8,
                    1
                )
                p(
                    _G,
                    "#2a2628",
                    cx - 11,
                    ty - 20,
                    1,
                    15
                )
                p(
                    _G,
                    D2,
                    cx - 12,
                    ty - 21,
                    2,
                    2
                )
                ln(
                    _G,
                    p,
                    D0,
                    cx - 2,
                    c.sh,
                    __ADD(
                        __ADD(cx, 1),
                        rc
                    ),
                    __ADD(c.ry, 3),
                    3
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                torsoBase(
                    _G,
                    p,
                    c,
                    OL0,
                    OL1,
                    OL2
                )
                p(
                    _G,
                    D1,
                    cx - 5,
                    __ADD(ty, 1),
                    4,
                    3
                )
                p(
                    _G,
                    D1,
                    __ADD(cx, 1),
                    __ADD(ty, 5),
                    4,
                    3
                )
                p(
                    _G,
                    D0,
                    __ADD(cx, 3),
                    __ADD(ty, 1),
                    2,
                    2
                )
                p(
                    _G,
                    D1,
                    cx - 4,
                    __ADD(ty, 6),
                    3,
                    2
                )
                p(
                    _G,
                    "#7a5a3a",
                    cx - 2,
                    __ADD(ty, 7),
                    2,
                    2
                )
                p(
                    _G,
                    D2,
                    cx - 2,
                    __ADD(ty, 3),
                    3,
                    3
                )
                p(
                    _G,
                    D2,
                    __ADD(cx, 2),
                    __ADD(ty, 3),
                    3,
                    3
                )
                p(
                    _G,
                    "#5e6668",
                    cx - 2,
                    __ADD(ty, 3),
                    3,
                    1
                )
                p(
                    _G,
                    "#5e6668",
                    __ADD(cx, 2),
                    __ADD(ty, 3),
                    3,
                    1
                )
                p(
                    _G,
                    "#2a2420",
                    cx - 5,
                    35,
                    11,
                    2
                )
            end,
            head = function(____, c)
                local hy = c.hy
                local cx = c.cx
                p(
                    _G,
                    D1,
                    cx - 5,
                    __ADD(hy, 8),
                    14,
                    6
                )
                p(
                    _G,
                    D1,
                    cx - 4,
                    __ADD(hy, 14),
                    12,
                    1
                )
                p(
                    _G,
                    D0,
                    cx - 5,
                    __ADD(hy, 8),
                    2,
                    6
                )
                p(
                    _G,
                    D2,
                    cx - 3,
                    __ADD(hy, 8),
                    10,
                    1
                )
                disc(
                    _G,
                    p,
                    "#101416",
                    __ADD(cx, 4),
                    __ADD(hy, 12),
                    3
                )
                disc(
                    _G,
                    p,
                    "#5a6266",
                    __ADD(cx, 4),
                    __ADD(hy, 12),
                    2
                )
                p(
                    _G,
                    "#2a3034",
                    __ADD(cx, 3),
                    __ADD(hy, 12),
                    3,
                    1
                )
                p(
                    _G,
                    "#2a3034",
                    __ADD(cx, 4),
                    __ADD(hy, 11),
                    1,
                    3
                )
                for ____, fx in ipairs({
                    cx - 2,
                    __ADD(cx, 10)
                }) do
                    disc(
                        _G,
                        p,
                        "#101416",
                        fx,
                        __ADD(hy, 13),
                        3
                    )
                    disc(
                        _G,
                        p,
                        "#4e6656",
                        fx,
                        __ADD(hy, 13),
                        2
                    )
                    p(
                        _G,
                        "#8aa294",
                        fx - 1,
                        __ADD(hy, 12),
                        1,
                        1
                    )
                end
                p(
                    _G,
                    OL1,
                    cx - 9,
                    hy - 3,
                    19,
                    11
                )
                p(
                    _G,
                    OL1,
                    cx - 7,
                    hy - 5,
                    15,
                    2
                )
                p(
                    _G,
                    OL1,
                    cx - 5,
                    hy - 6,
                    11,
                    1
                )
                p(
                    _G,
                    OL2,
                    cx - 5,
                    hy - 6,
                    8,
                    2
                )
                p(
                    _G,
                    OL2,
                    cx - 8,
                    hy - 3,
                    4,
                    2
                )
                p(
                    _G,
                    OL0,
                    cx - 9,
                    hy,
                    19,
                    2
                )
                p(
                    _G,
                    OL0,
                    cx - 9,
                    hy - 2,
                    2,
                    10
                )
                p(
                    _G,
                    "#0a100c",
                    cx - 3,
                    __ADD(hy, 2),
                    14,
                    8
                )
                p(
                    _G,
                    "#0a100c",
                    cx - 2,
                    __ADD(hy, 1),
                    12,
                    1
                )
                p(
                    _G,
                    "#0a100c",
                    cx - 2,
                    __ADD(hy, 10),
                    12,
                    1
                )
                p(
                    _G,
                    GN0,
                    cx - 2,
                    __ADD(hy, 3),
                    12,
                    6
                )
                p(
                    _G,
                    GN0,
                    cx - 1,
                    __ADD(hy, 2),
                    10,
                    1
                )
                p(
                    _G,
                    GN0,
                    cx - 1,
                    __ADD(hy, 9),
                    10,
                    1
                )
                p(
                    _G,
                    GN,
                    cx - 1,
                    __ADD(hy, 3),
                    10,
                    5
                )
                p(
                    _G,
                    GN,
                    cx,
                    __ADD(hy, 8),
                    8,
                    1
                )
                p(
                    _G,
                    GN2,
                    cx,
                    __ADD(hy, 3),
                    4,
                    1
                )
                p(
                    _G,
                    GN2,
                    cx,
                    __ADD(hy, 4),
                    1,
                    2
                )
                p(
                    _G,
                    "#3ab878",
                    __ADD(cx, 7),
                    __ADD(hy, 6),
                    3,
                    2
                )
                disc(
                    _G,
                    p,
                    D0,
                    cx - 9,
                    __ADD(hy, 6),
                    5
                )
                disc(
                    _G,
                    p,
                    D2,
                    cx - 9,
                    __ADD(hy, 6),
                    4
                )
                disc(
                    _G,
                    p,
                    D1,
                    cx - 9,
                    __ADD(hy, 6),
                    2
                )
                p(
                    _G,
                    "#6a7476",
                    cx - 11,
                    __ADD(hy, 3),
                    2,
                    1
                )
            end,
            post = function(____, c)
                local cx = c.cx
                local ry = c.ry
                local gx = __ADD(cx, rc)
                p(
                    _G,
                    "#20262a",
                    gx - 4,
                    ry - 1,
                    14,
                    5
                )
                p(
                    _G,
                    "#3c444a",
                    gx - 4,
                    ry - 1,
                    14,
                    1
                )
                p(
                    _G,
                    GN,
                    gx - 1,
                    __ADD(ry, 1),
                    9,
                    1
                )
                p(
                    _G,
                    GN2,
                    gx,
                    __ADD(ry, 1),
                    2,
                    1
                )
                p(
                    _G,
                    "#1a1e22",
                    __ADD(gx, 2),
                    __ADD(ry, 4),
                    3,
                    3
                )
                p(
                    _G,
                    "#20262a",
                    __ADD(gx, 10),
                    ry,
                    9,
                    3
                )
                p(
                    _G,
                    "#3c444a",
                    __ADD(gx, 10),
                    ry,
                    9,
                    1
                )
                p(
                    _G,
                    "#14181a",
                    __ADD(gx, 18),
                    ry - 1,
                    2,
                    5
                )
                p(
                    _G,
                    GN,
                    __ADD(gx, 18),
                    __ADD(ry, 1),
                    1,
                    1
                )
                p(
                    _G,
                    "#1a1e22",
                    __ADD(gx, 1),
                    ry - 3,
                    6,
                    2
                )
                p(
                    _G,
                    GN,
                    __ADD(gx, 5),
                    ry - 3,
                    1,
                    1
                )
                ln(
                    _G,
                    p,
                    D1,
                    __ADD(cx, 2),
                    c.sh,
                    __ADD(gx, 9),
                    __ADD(ry, 2),
                    3
                )
                p(
                    _G,
                    "#c48a6a",
                    __ADD(gx, 8),
                    __ADD(ry, 1),
                    3,
                    3
                )
            end
        }
    )
end
function wheel(self, p, cx, cy, r, ph)
    disc(
        _G,
        p,
        "#15181c",
        cx,
        cy,
        r
    )
    disc(
        _G,
        p,
        "#2a2e34",
        cx,
        cy,
        r - 2
    )
    do
        local k = 0
        while k < 8 do
            local a = (k * 45 + ph * 22.5) * D2R
            p(
                _G,
                "#3e444c",
                __ADD(
                    cx,
                    math.cos(a) * (r - 0.5)
                ) - 0.5,
                __ADD(
                    cy,
                    math.sin(a) * (r - 0.5)
                ) - 0.5,
                1,
                1
            )
            k = k + 1
        end
    end
    do
        local s = 0
        while s < 2 do
            local a = (ph * 22.5 + s * 90) * D2R
            ln(
                _G,
                p,
                "#5a6068",
                cx - math.cos(a) * (r - 3),
                cy - math.sin(a) * (r - 3),
                __ADD(
                    cx,
                    math.cos(a) * (r - 3)
                ),
                __ADD(
                    cy,
                    math.sin(a) * (r - 3)
                ),
                1
            )
            s = s + 1
        end
    end
    disc(
        _G,
        p,
        "#e8c040",
        cx,
        cy,
        2
    )
    p(
        _G,
        "#fff0a0",
        cx - 1,
        cy - 1,
        1,
        1
    )
end
carMove = function(____, m, i)
    local ____temp_41
    if m == "atk" then
        ____temp_41 = ({-2, 6, 5, 1})[__IX(i)]
    else
        ____temp_41 = 0
    end
    local ____temp_45
    if m == "cheer" then
        ____temp_45 = ({0, -1, -2, -1})[__IX(i)]
    else
        local ____temp_44
        if m == "idle" then
            ____temp_44 = ({0, 1, 0, 1})[__IX(i)]
        else
            local ____temp_43
            if m == "walk" then
                ____temp_43 = ({0, 0, 1, 0})[__IX(i)]
            else
                local ____temp_42
                if m == "atk" then
                    ____temp_42 = ({0, 1, 1, 0})[__IX(i)]
                else
                    ____temp_42 = 0
                end
                ____temp_43 = ____temp_42
            end
            ____temp_44 = ____temp_43
        end
        ____temp_45 = ____temp_44
    end
    return {dx = ____temp_41, dy = ____temp_45, ph = m == "idle" and 0 or i}
end
function wheelX(self, p, cx, cy, r, ph)
    disc(
        _G,
        p,
        "#121418",
        cx,
        cy,
        r
    )
    disc(
        _G,
        p,
        "#262a30",
        cx,
        cy,
        r - 1
    )
    do
        local k = 0
        while k < 10 do
            local a = (k * 36 + ph * 18) * D2R
            p(
                _G,
                "#121418",
                __ADD(
                    cx,
                    math.cos(a) * (r - 0.5)
                ) - 1,
                __ADD(
                    cy,
                    math.sin(a) * (r - 0.5)
                ) - 1,
                2,
                2
            )
            k = k + 1
        end
    end
    disc(
        _G,
        p,
        "#3a3e46",
        cx,
        cy,
        r - 3
    )
    disc(
        _G,
        p,
        "#d8822a",
        cx,
        cy,
        2
    )
    p(
        _G,
        "#2a2e34",
        cx,
        cy,
        1,
        1
    )
    p(
        _G,
        "#f2b060",
        cx - 1,
        cy - 2,
        2,
        1
    )
    local a = ph * 45 * D2R
    p(
        _G,
        "#5a3010",
        __ADD(
            cx,
            math.cos(a) * 2
        ) - 0.5,
        __ADD(
            cy,
            math.sin(a) * 2
        ) - 0.5,
        1,
        1
    )
end
function drCar1(self, p, f, m, i)
    local ____carMove_result_46 = carMove(_G, m, i)
    local dx = ____carMove_result_46.dx
    local dy = ____carMove_result_46.dy
    local ph = ____carMove_result_46.ph
    local R0 = "#6a2a16"
    local R1 = "#a44a26"
    local R2 = "#c86a3a"
    local R3 = "#e08a52"
    local T0 = "#4a4e56"
    local T1 = "#7a8088"
    local T2 = "#a8aeb4"
    local y = dy
    p(
        _G,
        "#2a2628",
        dx + 5,
        -3 + y,
        1,
        16
    )
    p(
        _G,
        "#d8822a",
        dx + 4,
        -5 + y,
        3,
        3
    )
    p(
        _G,
        "#3a3e46",
        dx + 4,
        12 + y,
        8,
        7
    )
    p(
        _G,
        "#5a6068",
        dx + 5,
        13 + y,
        6,
        5
    )
    p(
        _G,
        "#7a8088",
        dx + 5,
        13 + y,
        6,
        1
    )
    p(
        _G,
        "#2a2e34",
        dx + 7,
        13 + y,
        1,
        5
    )
    p(
        _G,
        R1,
        dx + 3,
        18 + y,
        14,
        5
    )
    p(
        _G,
        R2,
        dx + 3,
        18 + y,
        14,
        1
    )
    p(
        _G,
        R1,
        dx + 3,
        22 + y,
        45,
        9
    )
    p(
        _G,
        R2,
        dx + 4,
        22 + y,
        43,
        2
    )
    p(
        _G,
        R3,
        dx + 6,
        22 + y,
        10,
        1
    )
    p(
        _G,
        R0,
        dx + 3,
        29 + y,
        45,
        2
    )
    p(
        _G,
        R1,
        dx + 33,
        19 + y,
        15,
        4
    )
    p(
        _G,
        R2,
        dx + 33,
        19 + y,
        15,
        1
    )
    p(
        _G,
        R3,
        dx + 36,
        19 + y,
        6,
        1
    )
    p(
        _G,
        "#7a3a1e",
        dx + 20,
        26 + y,
        3,
        2
    )
    p(
        _G,
        "#7a3a1e",
        dx + 38,
        27 + y,
        2,
        2
    )
    p(
        _G,
        "#7a3a1e",
        dx + 8,
        27 + y,
        2,
        1
    )
    disc(
        _G,
        p,
        "#b8601e",
        dx + 12,
        25 + y,
        3
    )
    disc(
        _G,
        p,
        "#e8a030",
        dx + 12,
        25 + y,
        2
    )
    p(
        _G,
        "#f8d070",
        dx + 11,
        24 + y,
        1,
        1
    )
    p(
        _G,
        "#2e2018",
        dx + 20,
        13 + y,
        6,
        9
    )
    p(
        _G,
        "#4a3424",
        dx + 21,
        14 + y,
        4,
        7
    )
    p(
        _G,
        "#2e2018",
        dx + 20,
        20 + y,
        11,
        2
    )
    ln(
        _G,
        p,
        T1,
        dx + 15,
        9 + y,
        dx + 15,
        21 + y,
        2
    )
    ln(
        _G,
        p,
        T1,
        dx + 26,
        9 + y,
        dx + 27,
        21 + y,
        2
    )
    ln(
        _G,
        p,
        T1,
        dx + 34,
        9 + y,
        dx + 37,
        20 + y,
        2
    )
    ln(
        _G,
        p,
        T1,
        dx + 15,
        9 + y,
        dx + 34,
        9 + y,
        2
    )
    p(
        _G,
        T2,
        dx + 16,
        8 + y,
        17,
        1
    )
    p(
        _G,
        T0,
        dx + 17,
        5 + y,
        18,
        3
    )
    p(
        _G,
        T1,
        dx + 18,
        5 + y,
        16,
        1
    )
    for ____, lx in ipairs({20, 25, 31}) do
        disc(
            _G,
            p,
            "#1a1e22",
            dx + lx,
            5 + y,
            2
        )
        p(
            _G,
            "#cfe8ee",
            dx + lx - 1,
            4 + y,
            2,
            2
        )
        p(
            _G,
            "#ffffff",
            dx + lx - 1,
            4 + y,
            1,
            1
        )
    end
    p(
        _G,
        "#262a30",
        dx + 47,
        19 + y,
        4,
        12
    )
    p(
        _G,
        T0,
        dx + 48,
        20 + y,
        2,
        10
    )
    p(
        _G,
        "#f0a040",
        dx + 48,
        21 + y,
        3,
        3
    )
    p(
        _G,
        "#fff0b0",
        dx + 49,
        21 + y,
        1,
        1
    )
    p(
        _G,
        T0,
        dx + 46,
        29 + y,
        7,
        3
    )
    p(
        _G,
        T1,
        dx + 46,
        29 + y,
        7,
        1
    )
    p(
        _G,
        T0,
        dx + 19,
        31 + y,
        15,
        2
    )
    p(
        _G,
        T1,
        dx + 19,
        31 + y,
        15,
        1
    )
    wheelX(
        _G,
        p,
        dx + 12,
        35,
        8,
        ph
    )
    wheelX(
        _G,
        p,
        dx + 40,
        35,
        8,
        ph
    )
end
function drCar2(self, p, f, m, i)
    local ____carMove_result_47 = carMove(_G, m, i)
    local dx = ____carMove_result_47.dx
    local dy = ____carMove_result_47.dy
    local ph = ____carMove_result_47.ph
    local G0 = "#46482a"
    local G1 = "#6e7042"
    local G2 = "#8c8e58"
    local G3 = "#acae76"
    local T0 = "#16181c"
    local T1 = "#2a2e34"
    local T2 = "#4a5058"
    local T3 = "#6a727c"
    local YL = "#e2a62a"
    local ____temp_48
    if m == "atk" then
        ____temp_48 = ({0, 3, 2, 0})[__IX(i)]
    else
        ____temp_48 = 0
    end
    local rcl = ____temp_48
    local y = dy
    p(
        _G,
        "#2a2628",
        dx + 8,
        -6 + y,
        1,
        18
    )
    p(
        _G,
        T3,
        dx + 7,
        -8 + y,
        3,
        3
    )
    p(
        _G,
        G1,
        dx + 10,
        5 + y,
        23,
        11
    )
    p(
        _G,
        G1,
        dx + 11,
        3 + y,
        20,
        2
    )
    p(
        _G,
        G1,
        dx + 13,
        2 + y,
        16,
        1
    )
    p(
        _G,
        G1,
        dx + 16,
        1 + y,
        10,
        1
    )
    p(
        _G,
        G1,
        dx + 33,
        7 + y,
        2,
        8
    )
    p(
        _G,
        G2,
        dx + 13,
        2 + y,
        18,
        1
    )
    p(
        _G,
        G3,
        dx + 16,
        1 + y,
        8,
        1
    )
    p(
        _G,
        G2,
        dx + 11,
        4 + y,
        3,
        6
    )
    p(
        _G,
        G0,
        dx + 10,
        14 + y,
        24,
        1
    )
    p(
        _G,
        "#1c1e12",
        dx + 10,
        15 + y,
        24,
        1
    )
    p(
        _G,
        G0,
        dx + 10,
        6 + y,
        2,
        8
    )
    p(
        _G,
        "#1c1e12",
        dx + 19,
        4 + y,
        1,
        10
    )
    p(
        _G,
        G2,
        dx + 20,
        5 + y,
        1,
        9
    )
    p(
        _G,
        "#1c1e12",
        dx + 13,
        7 + y,
        5,
        4
    )
    p(
        _G,
        G2,
        dx + 14,
        8 + y,
        3,
        2
    )
    p(
        _G,
        "#101418",
        dx + 21,
        5 + y,
        7,
        4
    )
    p(
        _G,
        "#6a9ab0",
        dx + 22,
        6 + y,
        5,
        2
    )
    p(
        _G,
        "#e0f4fa",
        dx + 22,
        6 + y,
        2,
        1
    )
    p(
        _G,
        T1,
        dx + 7,
        7 + y,
        5,
        7
    )
    p(
        _G,
        "#d8822a",
        dx + 8,
        9 + y,
        3,
        3
    )
    p(
        _G,
        T2,
        dx + 8,
        8 + y,
        3,
        1
    )
    local bx = dx + 33 - rcl
    p(
        _G,
        T1,
        bx - 1,
        6 + y,
        4,
        8
    )
    p(
        _G,
        "#d8822a",
        bx,
        7 + y,
        2,
        6
    )
    p(
        _G,
        "#f2b060",
        bx,
        7 + y,
        1,
        2
    )
    p(
        _G,
        T2,
        bx + 3,
        7 + y,
        15,
        6
    )
    p(
        _G,
        T3,
        bx + 3,
        7 + y,
        15,
        1
    )
    p(
        _G,
        T1,
        bx + 3,
        12 + y,
        15,
        1
    )
    p(
        _G,
        T0,
        bx + 17,
        6 + y,
        5,
        8
    )
    p(
        _G,
        T2,
        bx + 18,
        7 + y,
        3,
        6
    )
    p(
        _G,
        T0,
        bx + 19,
        9 + y,
        2,
        2
    )
    p(
        _G,
        G1,
        dx + 3,
        16 + y,
        46,
        9
    )
    p(
        _G,
        G2,
        dx + 4,
        16 + y,
        44,
        2
    )
    p(
        _G,
        G3,
        dx + 6,
        16 + y,
        14,
        1
    )
    p(
        _G,
        G0,
        dx + 3,
        22 + y,
        46,
        2
    )
    p(
        _G,
        "#1c1e12",
        dx + 3,
        24 + y,
        46,
        1
    )
    p(
        _G,
        G1,
        dx + 48,
        18 + y,
        3,
        6
    )
    p(
        _G,
        "#1c1e12",
        dx + 8,
        18 + y,
        10,
        5
    )
    p(
        _G,
        G2,
        dx + 9,
        19 + y,
        8,
        3
    )
    p(
        _G,
        "#c8a040",
        dx + 12,
        19 + y,
        2,
        2
    )
    p(
        _G,
        "#1c1e12",
        dx + 24,
        18 + y,
        1,
        4
    )
    p(
        _G,
        "#1c1e12",
        dx + 36,
        18 + y,
        1,
        4
    )
    for ____, rx in ipairs({21, 27, 33, 39}) do
        p(
            _G,
            G3,
            dx + rx,
            20 + y,
            1,
            1
        )
    end
    p(
        _G,
        T1,
        dx + 47,
        20 + y,
        6,
        11
    )
    p(
        _G,
        "#9aa2aa",
        dx + 48,
        21 + y,
        4,
        9
    )
    p(
        _G,
        "#c8d0d6",
        dx + 48,
        21 + y,
        1,
        9
    )
    p(
        _G,
        T2,
        dx + 48,
        25 + y,
        4,
        1
    )
    p(
        _G,
        "#fff0b0",
        dx + 50,
        22 + y,
        2,
        2
    )
    disc(
        _G,
        p,
        T0,
        dx + 8,
        31 + y,
        7
    )
    disc(
        _G,
        p,
        T0,
        dx + 42,
        31 + y,
        7
    )
    p(
        _G,
        T0,
        dx + 8,
        24 + y,
        34,
        14
    )
    p(
        _G,
        T0,
        dx + 11,
        38 + y,
        28,
        1
    )
    disc(
        _G,
        p,
        T1,
        dx + 8,
        31 + y,
        6
    )
    disc(
        _G,
        p,
        T1,
        dx + 42,
        31 + y,
        6
    )
    p(
        _G,
        T1,
        dx + 8,
        25 + y,
        34,
        12
    )
    p(
        _G,
        T1,
        dx + 11,
        37 + y,
        28,
        1
    )
    do
        local k = 0
        while k < 24 do
            local xx = dx + 3 + __MOD(
                __ADD(k * 2, ph),
                44
            )
            p(
                _G,
                "#3a3e46",
                xx,
                25 + y,
                1,
                1
            )
            if xx > dx + 10 and xx < dx + 40 then
                p(
                    _G,
                    "#3a3e46",
                    xx,
                    37 + y,
                    1,
                    1
                )
            end
            k = k + 1
        end
    end
    for ____, wx in ipairs({
        9,
        18,
        27,
        36,
        44
    }) do
        disc(
            _G,
            p,
            T0,
            dx + wx,
            32 + y,
            4
        )
        disc(
            _G,
            p,
            T2,
            dx + wx,
            32 + y,
            3
        )
        disc(
            _G,
            p,
            T3,
            dx + wx,
            32 + y,
            1
        )
    end
    do
        local k = 0
        while k < 4 do
            local xx = dx + 12 + k * 5
            do
                local r = 0
                while r < 6 do
                    p(
                        _G,
                        __T(__MOD(k, 2)) and "#c88a1a" or YL,
                        xx + 5 - r,
                        27 + y + r,
                        3,
                        1
                    )
                    r = r + 1
                end
            end
            k = k + 1
        end
    end
end
function MR(self, p, A)
    local M = 2 * A
    return {
        q = function(____, c, x, y, w, h)
            if w == nil then
                w = 1
            end
            if h == nil then
                h = 1
            end
            return p(
                _G,
                c,
                M - x - w,
                y,
                w,
                h
            )
        end,
        d = function(____, c, x, y, r) return disc(
            _G,
            p,
            c,
            M - x,
            y,
            r
        ) end,
        l = function(____, c, x1, y1, x2, y2, t) return ln(
            _G,
            p,
            c,
            M - x1,
            y1,
            M - x2,
            y2,
            t
        ) end,
        g = function(____, c, pts) return poly(
            _G,
            p,
            c,
            __CM(
                pts,
                "map",
                function(____, v) return {M - v[1], v[2]} end
            )
        ) end,
        c = function(____, c, x1, y1, x2, y2, r1, r2) return cap(
            _G,
            p,
            c,
            M - x1,
            y1,
            M - x2,
            y2,
            r1,
            r2
        ) end,
        rr = function(____, c, x, y, w, h)
            p(
                _G,
                c,
                M - x - w + 1,
                y,
                w - 2,
                h
            )
            p(
                _G,
                c,
                M - x - w,
                __ADD(y, 1),
                w,
                h - 2
            )
        end
    }
end
function eAnim(self, m, i)
    local W = m == "walk"
    local A = m == "atk"
    local ____W_50
    if W then
        ____W_50 = ({0, -1, 0, -1})[__IX(i)]
    else
        local ____temp_49
        if m == "idle" then
            ____temp_49 = ({0, 0, 1, 1})[__IX(i)]
        else
            ____temp_49 = ({0, 1, 1, 0})[__IX(i)]
        end
        ____W_50 = ____temp_49
    end
    local ____W_51
    if W then
        ____W_51 = ({-2, 0, 2, 0})[__IX(i)]
    else
        ____W_51 = 0
    end
    local ____W_52
    if W then
        ____W_52 = ({2, 0, -2, 0})[__IX(i)]
    else
        ____W_52 = 0
    end
    local ____W_53
    if W then
        ____W_53 = ({0, 1, 0, 0})[__IX(i)]
    else
        ____W_53 = 0
    end
    local ____W_54
    if W then
        ____W_54 = ({0, 0, 0, 1})[__IX(i)]
    else
        ____W_54 = 0
    end
    local ____W_55
    if W then
        ____W_55 = ({1, 0, -1, 0})[__IX(i)]
    else
        ____W_55 = 0
    end
    local ____A_56
    if A then
        ____A_56 = ({0, -2, -3, -1})[__IX(i)]
    else
        ____A_56 = 0
    end
    local ____ja_57 = A
    if __T(____ja_57) then
        local ____jo_58 = i == 1
        if not __T(____jo_58) then
            ____jo_58 = i == 2
        end
        ____ja_57 = ____jo_58
    end
    return {
        b = ____W_50,
        fl = ____W_51,
        bl = ____W_52,
        ff = ____W_53,
        bf = ____W_54,
        sw = ____W_55,
        ln = ____A_56,
        hit = ____ja_57,
        A = A
    }
end
function drZomb(self, p, f, m, i)
    local R = MR(_G, p, 24)
    local q = R.q
    local d = R.d
    local l = R.l
    local g = R.g
    local c = R.c
    local rr = R.rr
    local a = eAnim(_G, m, i)
    local b = a.b
    local L = a.ln
    local G0 = "#34482a"
    local G1 = "#4e6a3e"
    local G2 = "#668652"
    local G3 = "#86a46c"
    local CT0 = "#9a8e80"
    local CT1 = "#cfc3b2"
    local CT2 = "#e8dfd2"
    local BL = "#8e2e24"
    local BL2 = "#b84a3a"
    c(
        _G,
        G0,
        38,
        30 + b,
        40 + a.sw,
        40 + b,
        3,
        3
    )
    d(
        _G,
        G1,
        40 + a.sw,
        41 + b,
        3
    )
    q(
        _G,
        "#2a2e34",
        16 + a.fl,
        40,
        8,
        8 - a.ff
    )
    q(
        _G,
        "#1e2126",
        16 + a.fl,
        40,
        2,
        8 - a.ff
    )
    rr(
        _G,
        "#3a4a32",
        14 + a.fl,
        46 - a.ff,
        11,
        5
    )
    q(
        _G,
        "#56684a",
        15 + a.fl,
        46 - a.ff,
        9,
        1
    )
    q(
        _G,
        "#2a2e34",
        27 + a.bl,
        40,
        8,
        8 - a.bf
    )
    rr(
        _G,
        "#2e3c28",
        26 + a.bl,
        46 - a.bf,
        11,
        5
    )
    q(
        _G,
        CT1,
        14 + L,
        23 + b,
        25,
        19
    )
    q(
        _G,
        CT0,
        34 + L,
        24 + b,
        5,
        18
    )
    q(
        _G,
        CT2,
        15 + L,
        24 + b,
        5,
        16
    )
    g(_G, CT1, {{30 + L, 40 + b}, {42 + L, 40 + b}, {40 + L, 45 + b}, {33 + L, 44 + b}})
    q(
        _G,
        "#3e4448",
        21 + L,
        23 + b,
        6,
        18
    )
    q(
        _G,
        "#24282c",
        23 + L,
        24 + b,
        1,
        16
    )
    for ____, ____value in ipairs({
        {15, 30, 3, 4},
        {31, 26, 4, 3},
        {35, 36, 3, 4},
        {17, 38, 2, 2},
        {29, 33, 2, 2}
    }) do
        local x = ____value[1]
        local y = ____value[2]
        local w = ____value[3]
        local h = ____value[4]
        q(
            _G,
            BL,
            x + L,
            y + b,
            w,
            h
        )
    end
    q(
        _G,
        BL2,
        32 + L,
        26 + b,
        2,
        1
    )
    q(
        _G,
        "#f0ece4",
        28 + L,
        31 + b,
        5,
        4
    )
    q(
        _G,
        "#c8302a",
        29 + L,
        32 + b,
        3,
        2
    )
    c(
        _G,
        CT1,
        18 + L,
        28 + b,
        8 + L,
        31 + b,
        3,
        3
    )
    q(
        _G,
        CT0,
        8 + L,
        29 + b,
        6,
        1
    )
    d(
        _G,
        G1,
        5 + L,
        32 + b,
        3
    )
    q(
        _G,
        G3,
        2 + L,
        30 + b,
        2,
        1
    )
    q(
        _G,
        G3,
        1 + L,
        32 + b,
        2,
        1
    )
    q(
        _G,
        G3,
        2 + L,
        34 + b,
        2,
        1
    )
    local hx = 6 + L + (a.hit and -1 or 0)
    local hy = 1 + b
    rr(
        _G,
        G1,
        hx,
        hy + 2,
        27,
        22
    )
    q(
        _G,
        G2,
        hx + 2,
        hy + 3,
        22,
        3
    )
    q(
        _G,
        G0,
        hx + 22,
        hy + 5,
        5,
        18
    )
    q(
        _G,
        G0,
        hx + 1,
        hy + 21,
        25,
        2
    )
    q(
        _G,
        G1,
        hx + 21,
        hy - 2,
        7,
        6
    )
    q(
        _G,
        G2,
        hx + 22,
        hy - 2,
        4,
        2
    )
    q(
        _G,
        "#7a2a2a",
        hx + 5,
        hy - 1,
        15,
        5
    )
    q(
        _G,
        "#c46a6a",
        hx + 6,
        hy - 1,
        13,
        4
    )
    q(
        _G,
        "#e8a0a0",
        hx + 8,
        hy - 1,
        4,
        1
    )
    q(
        _G,
        "#7a2a2a",
        hx + 11,
        hy,
        1,
        3
    )
    q(
        _G,
        "#7a2a2a",
        hx + 15,
        hy + 1,
        1,
        2
    )
    q(
        _G,
        "#140c0a",
        hx + 3,
        hy + 10,
        8,
        8
    )
    q(
        _G,
        "#e6dab0",
        hx + 4,
        hy + 11,
        6,
        6
    )
    q(
        _G,
        "#fff6d8",
        hx + 4,
        hy + 11,
        2,
        2
    )
    q(
        _G,
        "#140c0a",
        hx + 16,
        hy + 11,
        5,
        5
    )
    q(
        _G,
        "#ff3a3a",
        hx + 17,
        hy + 12,
        3,
        3
    )
    q(
        _G,
        "#ffffff",
        hx + 17,
        hy + 12,
        1,
        1
    )
    q(
        _G,
        "#2a0606",
        hx + 5,
        hy + 18,
        14,
        a.hit and 4 or 3
    )
    for ____, tx in ipairs({6, 10, 14, 17}) do
        q(
            _G,
            "#e0d8b0",
            hx + tx,
            hy + 18,
            2,
            2
        )
    end
    q(
        _G,
        G0,
        hx + 21,
        hy + 16,
        2,
        2
    )
end
function drBloat(self, p, f, m, i)
    local R = MR(_G, p, 28)
    local q = R.q
    local d = R.d
    local l = R.l
    local g = R.g
    local c = R.c
    local rr = R.rr
    local a = eAnim(_G, m, i)
    local b = a.b
    local L = a.ln
    local G0 = "#3a4e2a"
    local G1 = "#5a7a3e"
    local G2 = "#7e9e58"
    local A0 = "#16191c"
    local A1 = "#33383e"
    local A2 = "#4e545c"
    local A3 = "#727a82"
    local RU = "#7a4a2a"
    local YL = "#e0b030"
    local GL = "#a8c050"
    local GL2 = "#d8e878"
    local RV = "#b0b6bc"
    q(
        _G,
        "#2a2e32",
        12 + a.fl,
        40,
        10,
        8 - a.ff
    )
    rr(
        _G,
        "#4a3e30",
        10 + a.fl,
        45 - a.ff,
        14,
        7
    )
    q(
        _G,
        "#6a5a46",
        11 + a.fl,
        45 - a.ff,
        12,
        1
    )
    q(
        _G,
        "#24282c",
        28 + a.bl,
        40,
        10,
        8 - a.bf
    )
    rr(
        _G,
        "#3e3428",
        27 + a.bl,
        45 - a.bf,
        14,
        7
    )
    local ____a_A_59
    if a.A then
        ____a_A_59 = ({-12, 6, 10, 4})[__IX(i)]
    else
        ____a_A_59 = a.sw * 2
    end
    local ra = ____a_A_59
    c(
        _G,
        G0,
        46,
        24 + b,
        50,
        36 + b + ra * 0.3,
        6,
        5
    )
    c(
        _G,
        G1,
        45,
        24 + b,
        49,
        35 + b + ra * 0.3,
        4,
        3
    )
    rr(
        _G,
        G1,
        44,
        38 + b + ra * 0.3,
        12,
        9
    )
    do
        local k = 0
        while k < 4 do
            q(
                _G,
                G0,
                45 + k * 3,
                45 + b + ra * 0.3,
                2,
                3
            )
            k = k + 1
        end
    end
    rr(
        _G,
        A0,
        3 + L,
        11 + b,
        44,
        31
    )
    rr(
        _G,
        A1,
        4 + L,
        12 + b,
        42,
        29
    )
    q(
        _G,
        A2,
        5 + L,
        12 + b,
        40,
        2
    )
    q(
        _G,
        RU,
        6 + L,
        36 + b,
        8,
        3
    )
    q(
        _G,
        RU,
        38 + L,
        14 + b,
        6,
        3
    )
    rr(
        _G,
        "#3a2a1a",
        9 + L,
        14 + b,
        27,
        21
    )
    q(
        _G,
        "#5a7a5a",
        11 + L,
        16 + b,
        23,
        17
    )
    q(
        _G,
        GL,
        11 + L,
        22 + b,
        23,
        11
    )
    for ____, ____value in ipairs({
        {16, 27, 4},
        {24, 28, 3},
        {29, 24, 3},
        {20, 23, 2},
        {27, 31, 2}
    }) do
        local x = ____value[1]
        local y = ____value[2]
        local r = ____value[3]
        d(
            _G,
            "#8aa040",
            x + L,
            y + b,
            r
        )
        d(
            _G,
            GL2,
            x + L - 1,
            y + b - 1,
            r - 1
        )
        q(
            _G,
            "#f4fcc0",
            x + L - 1,
            y + b - 2,
            1,
            1
        )
    end
    q(
        _G,
        "#d0ecd8",
        12 + L,
        17 + b,
        3,
        10
    )
    q(
        _G,
        "#a8c8b0",
        30 + L,
        17 + b,
        1,
        6
    )
    for ____, ____value in ipairs({
        {10, 15},
        {34, 15},
        {10, 33},
        {34, 33},
        {22, 15},
        {22, 33}
    }) do
        local x = ____value[1]
        local y = ____value[2]
        q(
            _G,
            RV,
            x + L,
            y + b,
            1,
            1
        )
    end
    q(
        _G,
        "#2a1a0c",
        3 + L,
        36 + b,
        44,
        4
    )
    q(
        _G,
        "#6a4626",
        4 + L,
        37 + b,
        42,
        2
    )
    rr(
        _G,
        A0,
        19 + L,
        35 + b,
        10,
        6
    )
    q(
        _G,
        A3,
        20 + L,
        36 + b,
        8,
        4
    )
    q(
        _G,
        A0,
        22 + L,
        37 + b,
        4,
        2
    )
    rr(
        _G,
        A0,
        1 + L,
        9 + b,
        15,
        12
    )
    q(
        _G,
        A2,
        2 + L,
        10 + b,
        13,
        9
    )
    q(
        _G,
        A3,
        2 + L,
        10 + b,
        13,
        1
    )
    for ____, x in ipairs({4, 12}) do
        q(
            _G,
            RV,
            x + L,
            13 + b,
            1,
            1
        )
    end
    local hx = 17 + L + (a.hit and -1 or 0)
    local hy = -1 + b
    rr(
        _G,
        G1,
        hx,
        hy,
        15,
        13
    )
    q(
        _G,
        G2,
        hx + 1,
        hy + 1,
        12,
        2
    )
    q(
        _G,
        G0,
        hx + 12,
        hy + 2,
        3,
        10
    )
    q(
        _G,
        "#140c0a",
        hx + 2,
        hy + 4,
        4,
        3
    )
    q(
        _G,
        "#ff3a3a",
        hx + 3,
        hy + 4,
        2,
        2
    )
    q(
        _G,
        "#140c0a",
        hx + 8,
        hy + 4,
        4,
        3
    )
    q(
        _G,
        "#ff3a3a",
        hx + 9,
        hy + 4,
        2,
        2
    )
    q(
        _G,
        "#2a0606",
        hx + 2,
        hy + 9,
        11,
        a.hit and 4 or 3
    )
    do
        local k = 0
        while k < 5 do
            q(
                _G,
                "#e0d8b0",
                hx + 3 + k * 2,
                hy + 9,
                1,
                2
            )
            k = k + 1
        end
    end
    rr(
        _G,
        A0,
        33 + L,
        7 + b,
        21,
        17
    )
    q(
        _G,
        A1,
        34 + L,
        8 + b,
        19,
        15
    )
    do
        local k = 0
        while k < 5 do
            do
                local r = 0
                while r < 13 do
                    local x = 35 + k * 4 + math.floor(r / 3)
                    if x < 52 then
                        q(
                            _G,
                            __T(__MOD(k, 2)) and A0 or YL,
                            x + L,
                            9 + b + r,
                            2,
                            1
                        )
                    end
                    r = r + 1
                end
            end
            k = k + 1
        end
    end
    q(
        _G,
        A2,
        34 + L,
        8 + b,
        19,
        1
    )
    for ____, x in ipairs({36, 42, 48}) do
        g(_G, A0, {{x - 2 + L, 8 + b}, {x + 2 + L, 8 + b}, {x + L, 2 + b}})
        q(
            _G,
            RV,
            x + L,
            4 + b,
            1,
            3
        )
    end
    local ____a_A_60
    if a.A then
        ____a_A_60 = ({-14, 4, 8, 2})[__IX(i)]
    else
        ____a_A_60 = -a.sw * 2
    end
    local fa = ____a_A_60
    c(
        _G,
        G0,
        4 + L,
        20 + b,
        0 + L,
        32 + b + fa * 0.3,
        5,
        4
    )
    rr(
        _G,
        G1,
        -4 + L,
        32 + b + fa * 0.3,
        9,
        8
    )
    q(
        _G,
        G2,
        -3 + L,
        32 + b + fa * 0.3,
        6,
        1
    )
end
function drVult(self, p, f, m, i)
    local R = MR(_G, p, 24)
    local q = R.q
    local d = R.d
    local l = R.l
    local g = R.g
    local c = R.c
    local rr = R.rr
    local atk = m == "atk"
    local hv = atk and 0 or ({0, -1, 0, 1})[__IX(i)]
    local ____atk_61
    if atk then
        ____atk_61 = ({-6, 6, 6, -2})[__IX(i)]
    else
        ____atk_61 = ({-8, -2, 6, -2})[__IX(i)]
    end
    local wy = ____atk_61
    local ____atk_62
    if atk then
        ____atk_62 = ({0, -3, -3, -1})[__IX(i)]
    else
        ____atk_62 = 0
    end
    local tl = ____atk_62
    local F0 = "#1e1c20"
    local F1 = "#363238"
    local F2 = "#4e484c"
    local F3 = "#6a6264"
    local W0 = "#3a3430"
    local W1 = "#5a524a"
    local W2 = "#7a7068"
    local W3 = "#b8b0a4"
    local TU0 = "#8a2a26"
    local TU = "#cc544a"
    local TU2 = "#ec8a7a"
    local y0 = hv
    g(_G, F0, {{26, 12 + y0}, {38, 6 + y0 + wy * 0.4}, {50, 4 + y0 + wy}, {44, 14 + y0}})
    do
        local y = -6
        while y <= 7 do
            local hw = math.floor(13 * math.sqrt(math.max(0, 1 - (y / 7.5) ^ 2)) + 0.5)
            q(
                _G,
                W1,
                26 - hw,
                19 + y + y0,
                hw * 2,
                1
            )
            y = y + 1
        end
    end
    q(
        _G,
        W2,
        16,
        14 + y0,
        14,
        3
    )
    q(
        _G,
        W0,
        18,
        23 + y0,
        16,
        3
    )
    do
        local k = 0
        while k < 5 do
            q(
                _G,
                W0,
                20 + k * 3,
                16 + y0 + __MOD(k, 2) * 3,
                2,
                2
            )
            k = k + 1
        end
    end
    g(_G, W0, {{36, 20 + y0}, {50, 24 + y0}, {48, 28 + y0}, {36, 26 + y0}})
    do
        local k = 0
        while k < 3 do
            q(
                _G,
                F1,
                44 + k * 2,
                26 + y0,
                1,
                3
            )
            k = k + 1
        end
    end
    l(
        _G,
        "#c87a5a",
        22,
        25 + y0,
        20,
        32 + y0,
        1
    )
    l(
        _G,
        "#c87a5a",
        27,
        25 + y0,
        27,
        32 + y0,
        1
    )
    q(
        _G,
        "#e09a7a",
        18,
        32 + y0,
        4,
        1
    )
    q(
        _G,
        "#e09a7a",
        26,
        32 + y0,
        4,
        1
    )
    q(
        _G,
        "#e09a7a",
        19,
        33 + y0,
        1,
        1
    )
    local hx = 8 + tl
    local ____temp_64 = 13 + y0
    local ____atk_63
    if atk then
        ____atk_63 = ({0, 1, 1, 0})[__IX(i)]
    else
        ____atk_63 = 0
    end
    local hy = ____temp_64 + ____atk_63
    d(
        _G,
        F1,
        hx + 4,
        hy,
        7
    )
    q(
        _G,
        F2,
        hx,
        hy - 6,
        8,
        2
    )
    q(
        _G,
        F0,
        hx + 6,
        hy + 3,
        5,
        4
    )
    d(
        _G,
        "#3a1a06",
        hx + 1,
        hy - 1,
        2
    )
    q(
        _G,
        "#f0902a",
        hx,
        hy - 2,
        2,
        2
    )
    q(
        _G,
        "#ffd890",
        hx,
        hy - 2,
        1,
        1
    )
    g(_G, "#6a604e", {{hx - 2, hy - 2}, {hx - 11, hy + 1}, {hx - 10, hy + 4}, {hx - 2, hy + 3}})
    g(_G, "#c4b896", {{hx - 2, hy - 1}, {hx - 10, hy + 1}, {hx - 9, hy + 2}, {hx - 2, hy + 2}})
    q(
        _G,
        "#c4b896",
        hx - 11,
        hy + 2,
        1,
        3
    )
    if atk and __GE(i, 1) and __LE(i, 2) then
        q(
            _G,
            "#8a1a1a",
            hx - 8,
            hy + 3,
            4,
            1
        )
    end
    for ____, ____value in ipairs({
        {hx + 2, hy - 9, 4},
        {hx + 8, hy - 11, 5},
        {hx + 14, hy - 8, 4},
        {hx + 9, hy - 5, 4},
        {hx + 16, hy - 3, 3}
    }) do
        local x = ____value[1]
        local y = ____value[2]
        local r = ____value[3]
        d(
            _G,
            TU0,
            x,
            y,
            r
        )
        d(
            _G,
            TU,
            x - 1,
            y - 1,
            r - 1
        )
        q(
            _G,
            TU2,
            x - 2,
            y - r + 1,
            2,
            1
        )
    end
    g(_G, W0, {
        {24, 13 + y0},
        {34, 2 + y0 + wy * 0.5},
        {46, -6 + y0 + wy},
        {54, -2 + y0 + wy},
        {46, 10 + y0 + wy * 0.4},
        {34, 16 + y0}
    })
    g(_G, W2, {{34, 4 + y0 + wy * 0.5}, {46, -4 + y0 + wy}, {52, -1 + y0 + wy}, {44, 6 + y0 + wy * 0.5}})
    g(_G, W3, {{40, 2 + y0 + wy * 0.7}, {48, -1 + y0 + wy}, {50, 1 + y0 + wy}, {42, 4 + y0 + wy * 0.6}})
    do
        local k = 0
        while k < 4 do
            q(
                _G,
                F1,
                30 + k * 5,
                12 + y0 + wy * 0.2 - k * 2,
                1,
                3
            )
            k = k + 1
        end
    end
end
SWG3 = function(____, c)
    local ____temp_67
    if c.m == "cheer" then
        ____temp_67 = ({{-25, -65}, {-35, -72}, {-22, -60}, {-30, -68}})[__IX(c.i)]
    else
        local ____temp_66
        if c.m == "atk" then
            ____temp_66 = ({{-130, -165}, {-15, 10}, {40, 75}, {65, -5}})[__IX(c.i)]
        else
            local ____temp_65
            if c.m == "walk" then
                ____temp_65 = {50 + c.sw * 10, -6 + c.sw * 6}
            else
                ____temp_65 = {52 + c.b * 3, -4 + c.b * 2}
            end
            ____temp_66 = ____temp_65
        end
        ____temp_67 = ____temp_66
    end
    return ____temp_67
end
function drScav3(self, p, f, m, i)
    local M0 = "#3a3e44"
    local M1 = "#686e76"
    local M2 = "#8c9298"
    local M3 = "#b4bac0"
    local YL = "#e8b830"
    local YL0 = "#a87e1a"
    local YL2 = "#fff090"
    local RD = "#b8302a"
    local RD0 = "#7a1a16"
    local RD2 = "#e85a4a"
    local D0 = "#1c1f24"
    local D1 = "#2e333a"
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            ca = D1,
            cs = "#1c1a18",
            lb = {"#2a2e34", "#1c1f24", "#3a3e44", "#1c1f24"},
            lf = {"#3a3f46", "#2a2e34", "#4a4f56", "#2a2e34"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    "#3a1210",
                    cx - 14,
                    ty - 5,
                    8,
                    16
                )
                p(
                    _G,
                    RD,
                    cx - 13,
                    ty - 4,
                    6,
                    14
                )
                p(
                    _G,
                    RD2,
                    cx - 13,
                    ty - 4,
                    2,
                    12
                )
                p(
                    _G,
                    RD0,
                    cx - 8,
                    ty - 3,
                    1,
                    12
                )
                p(
                    _G,
                    M1,
                    cx - 13,
                    ty - 6,
                    6,
                    2
                )
                p(
                    _G,
                    M3,
                    cx - 12,
                    ty - 6,
                    3,
                    1
                )
                arm(
                    _G,
                    p,
                    cx - 2,
                    c.sh,
                    BKA(_G, c),
                    5,
                    D1,
                    D1,
                    "#1c1a18"
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    D1,
                    cx - 8,
                    ty,
                    17,
                    __ADD(c.th, 1)
                )
                p(
                    _G,
                    D0,
                    cx - 8,
                    ty,
                    2,
                    __ADD(c.th, 1)
                )
                p(
                    _G,
                    "#101215",
                    cx - 6,
                    ty,
                    13,
                    10
                )
                p(
                    _G,
                    YL,
                    cx - 5,
                    __ADD(ty, 1),
                    11,
                    8
                )
                p(
                    _G,
                    YL0,
                    cx - 5,
                    __ADD(ty, 7),
                    11,
                    2
                )
                p(
                    _G,
                    YL2,
                    cx - 4,
                    __ADD(ty, 1),
                    3,
                    1
                )
                p(
                    _G,
                    "#e8e4d8",
                    cx - 1,
                    __ADD(ty, 1),
                    3,
                    6
                )
                p(
                    _G,
                    "#b8b2a4",
                    __ADD(cx, 1),
                    __ADD(ty, 1),
                    1,
                    6
                )
                p(
                    _G,
                    D0,
                    cx,
                    __ADD(ty, 3),
                    1,
                    1
                )
                p(
                    _G,
                    D0,
                    cx,
                    __ADD(ty, 5),
                    1,
                    1
                )
                p(
                    _G,
                    M1,
                    cx - 9,
                    ty - 1,
                    6,
                    5
                )
                p(
                    _G,
                    M2,
                    cx - 9,
                    ty - 1,
                    6,
                    1
                )
                p(
                    _G,
                    YL,
                    cx - 8,
                    __ADD(ty, 2),
                    4,
                    1
                )
                p(
                    _G,
                    D0,
                    cx - 6,
                    __ADD(ty, 9),
                    13,
                    2
                )
                p(
                    _G,
                    YL,
                    cx,
                    __ADD(ty, 9),
                    2,
                    2
                )
                p(
                    _G,
                    "#14161a",
                    cx - 6,
                    35,
                    13,
                    1
                )
            end,
            head = function(____, c)
                local hy = c.hy
                local cx = c.cx
                p(
                    _G,
                    D0,
                    cx - 5,
                    __ADD(hy, 11),
                    13,
                    5
                )
                p(
                    _G,
                    D1,
                    cx - 4,
                    __ADD(hy, 11),
                    11,
                    1
                )
                p(
                    _G,
                    M1,
                    cx - 8,
                    hy - 2,
                    17,
                    10
                )
                p(
                    _G,
                    M1,
                    cx - 6,
                    hy - 4,
                    13,
                    2
                )
                p(
                    _G,
                    M1,
                    cx - 4,
                    hy - 5,
                    9,
                    1
                )
                p(
                    _G,
                    M2,
                    cx - 5,
                    hy - 4,
                    9,
                    2
                )
                p(
                    _G,
                    M3,
                    cx - 3,
                    hy - 5,
                    5,
                    1
                )
                p(
                    _G,
                    M0,
                    cx - 8,
                    __ADD(hy, 1),
                    2,
                    7
                )
                p(
                    _G,
                    M0,
                    cx - 8,
                    __ADD(hy, 7),
                    17,
                    1
                )
                p(
                    _G,
                    M0,
                    __ADD(cx, 6),
                    hy - 1,
                    3,
                    3
                )
                p(
                    _G,
                    M2,
                    __ADD(cx, 6),
                    hy - 1,
                    1,
                    3
                )
                p(
                    _G,
                    "#3a2a08",
                    __ADD(cx, 2),
                    hy - 2,
                    2,
                    2
                )
                p(
                    _G,
                    YL,
                    __ADD(cx, 2),
                    hy - 2,
                    1,
                    1
                )
                p(
                    _G,
                    "#3a2a08",
                    __ADD(cx, 5),
                    hy,
                    2,
                    2
                )
                p(
                    _G,
                    YL,
                    __ADD(cx, 5),
                    hy,
                    1,
                    1
                )
                p(
                    _G,
                    "#101215",
                    cx - 5,
                    hy,
                    15,
                    15
                )
                p(
                    _G,
                    "#7c838b",
                    cx - 4,
                    __ADD(hy, 1),
                    13,
                    13
                )
                p(
                    _G,
                    "#a4abb2",
                    cx - 4,
                    __ADD(hy, 1),
                    13,
                    1
                )
                p(
                    _G,
                    "#585e66",
                    cx - 4,
                    __ADD(hy, 13),
                    13,
                    1
                )
                p(
                    _G,
                    "#585e66",
                    cx - 4,
                    __ADD(hy, 1),
                    1,
                    13
                )
                p(
                    _G,
                    "#101215",
                    cx,
                    __ADD(hy, 5),
                    8,
                    2
                )
                p(
                    _G,
                    YL,
                    __ADD(cx, 1),
                    __ADD(hy, 5),
                    6,
                    1
                )
                p(
                    _G,
                    YL2,
                    __ADD(cx, 2),
                    __ADD(hy, 5),
                    2,
                    1
                )
                p(
                    _G,
                    "#585e66",
                    cx - 3,
                    __ADD(hy, 8),
                    12,
                    1
                )
                do
                    local k = 0
                    while k < 4 do
                        p(
                            _G,
                            "#2a2e34",
                            __ADD(cx, k * 2),
                            __ADD(hy, 10),
                            1,
                            2
                        )
                        k = k + 1
                    end
                end
                p(
                    _G,
                    "#c4cad0",
                    __ADD(cx, 7),
                    __ADD(hy, 3),
                    1,
                    1
                )
                p(
                    _G,
                    "#c4cad0",
                    cx - 3,
                    __ADD(hy, 3),
                    1,
                    1
                )
                p(
                    _G,
                    "#c4cad0",
                    __ADD(cx, 7),
                    __ADD(hy, 11),
                    1,
                    1
                )
                p(
                    _G,
                    "#c4cad0",
                    cx - 3,
                    __ADD(hy, 11),
                    1,
                    1
                )
                p(
                    _G,
                    "#101215",
                    cx - 9,
                    hy - 4,
                    3,
                    7
                )
                p(
                    _G,
                    M2,
                    cx - 8,
                    hy - 4,
                    1,
                    6
                )
                p(
                    _G,
                    "#101215",
                    cx - 12,
                    __ADD(hy, 3),
                    8,
                    8
                )
                p(
                    _G,
                    "#101215",
                    cx - 11,
                    __ADD(hy, 2),
                    6,
                    10
                )
                p(
                    _G,
                    "#3a3e44",
                    cx - 11,
                    __ADD(hy, 3),
                    6,
                    8
                )
                p(
                    _G,
                    M1,
                    cx - 10,
                    __ADD(hy, 4),
                    4,
                    6
                )
                p(
                    _G,
                    M2,
                    cx - 10,
                    __ADD(hy, 4),
                    4,
                    1
                )
                for ____, ____value in ipairs({
                    {
                        cx - 11,
                        __ADD(hy, 3)
                    },
                    {
                        cx - 6,
                        __ADD(hy, 3)
                    },
                    {
                        cx - 11,
                        __ADD(hy, 10)
                    },
                    {
                        cx - 6,
                        __ADD(hy, 10)
                    }
                }) do
                    local qx = ____value[1]
                    local qy = ____value[2]
                    p(
                        _G,
                        "#101215",
                        qx,
                        qy,
                        1,
                        1
                    )
                end
                p(
                    _G,
                    YL0,
                    cx - 10,
                    __ADD(hy, 6),
                    3,
                    3
                )
                p(
                    _G,
                    YL,
                    cx - 9,
                    __ADD(hy, 6),
                    1,
                    2
                )
                p(
                    _G,
                    YL2,
                    cx - 9,
                    __ADD(hy, 6),
                    1,
                    1
                )
            end,
            post = function(____, c)
                local aF, wA = table.unpack(
                    SWG3(_G, c),
                    1,
                    2
                )
                local h = arm(
                    _G,
                    p,
                    __ADD(c.cx, 2),
                    c.sh,
                    aF,
                    5,
                    D1,
                    M1,
                    "#1c1a18"
                )
                local w = weap(
                    _G,
                    p,
                    h,
                    wA,
                    11,
                    "#3a2a1a",
                    "#6a5038",
                    3
                )
                ln(
                    _G,
                    p,
                    "#121418",
                    w.x - w.nx * 6,
                    w.y - w.ny * 6,
                    __ADD(w.x, w.nx * 6),
                    __ADD(w.y, w.ny * 6),
                    11
                )
                ln(
                    _G,
                    p,
                    "#4e545c",
                    w.x - w.nx * 5,
                    w.y - w.ny * 5,
                    __ADD(w.x, w.nx * 5),
                    __ADD(w.y, w.ny * 5),
                    9
                )
                ln(
                    _G,
                    p,
                    "#727a84",
                    w.x - w.nx * 5 - w.ca * 2.5,
                    w.y - w.ny * 5 - w.sa * 2.5,
                    __ADD(w.x, w.nx * 5) - w.ca * 2.5,
                    __ADD(w.y, w.ny * 5) - w.sa * 2.5,
                    2
                )
                for ____, k in ipairs({-2.5, 2.5}) do
                    ln(
                        _G,
                        p,
                        YL,
                        __ADD(w.x, w.nx * k) - w.ca * 4,
                        __ADD(w.y, w.ny * k) - w.sa * 4,
                        __ADD(
                            __ADD(w.x, w.nx * k),
                            w.ca * 4
                        ),
                        __ADD(
                            __ADD(w.y, w.ny * k),
                            w.sa * 4
                        ),
                        2
                    )
                end
                local function SPK(____, bx, by, ux, uy)
                    p(
                        _G,
                        "#101215",
                        bx - 1.5,
                        by - 1.5,
                        3,
                        3
                    )
                    p(
                        _G,
                        "#d4dade",
                        bx - 1,
                        by - 1,
                        2,
                        2
                    )
                    p(
                        _G,
                        "#101215",
                        __ADD(bx, ux * 2) - 1,
                        __ADD(by, uy * 2) - 1,
                        2,
                        2
                    )
                    p(
                        _G,
                        "#f2f4f6",
                        __ADD(bx, ux * 2) - 0.5,
                        __ADD(by, uy * 2) - 0.5,
                        1,
                        1
                    )
                end
                for ____, k in ipairs({-4, 0, 4}) do
                    for ____, sd in ipairs({-1, 1}) do
                        SPK(
                            _G,
                            __ADD(
                                __ADD(w.x, w.nx * k),
                                w.ca * sd * 6.5
                            ),
                            __ADD(
                                __ADD(w.y, w.ny * k),
                                w.sa * sd * 6
                            ),
                            w.ca * sd,
                            w.sa * sd
                        )
                    end
                end
                for ____, sd in ipairs({-1, 1}) do
                    SPK(
                        _G,
                        __ADD(w.x, w.nx * sd * 7.5),
                        __ADD(w.y, w.ny * sd * 7.5),
                        w.nx * sd,
                        w.ny * sd
                    )
                end
                p(
                    _G,
                    D0,
                    h.x - 2,
                    h.y - 2,
                    5,
                    5
                )
                p(
                    _G,
                    "#4a3e30",
                    h.x - 1,
                    h.y - 1,
                    3,
                    3
                )
            end
        }
    )
end
function drShield3(self, p, f, m, i)
    local W0 = "#5a6470"
    local W1 = "#9aa4ae"
    local W2 = "#c8d0d8"
    local W3 = "#eef2f6"
    local D0 = "#1a1e24"
    local D1 = "#2c323a"
    local D2 = "#424a54"
    local C0 = "#1e8a94"
    local C1 = "#46e0e8"
    local C2 = "#d0fcff"
    local ____temp_68
    if m == "atk" then
        ____temp_68 = ({-1, 3, 2, 1})[__IX(i)]
    else
        ____temp_68 = 0
    end
    local sp = ____temp_68
    local ____ja_69 = m == "atk"
    if __T(____ja_69) then
        local ____jo_70 = i == 1
        if not __T(____jo_70) then
            ____jo_70 = i == 2
        end
        ____ja_69 = ____jo_70
    end
    local late = ____ja_69
    local ph = __MOD(
        __ADD(
            __ADD(i, m == "walk" and 1 or 0),
            m == "atk" and 2 or 0
        ),
        4
    )
    local function baton(____, c)
        local aB, wA = table.unpack(
            SHA(_G, c),
            1,
            2
        )
        local h = arm(
            _G,
            p,
            c.cx - 3,
            c.sh,
            aB,
            5,
            D2,
            D2,
            D0
        )
        local w = weap(
            _G,
            p,
            h,
            wA,
            12,
            D0,
            D1,
            2
        )
        ln(
            _G,
            p,
            C0,
            w.x - w.ca * 5,
            w.y - w.sa * 5,
            w.x - w.ca * 2,
            w.y - w.sa * 2,
            1
        )
        p(
            _G,
            C1,
            w.x - 2,
            w.y - 2,
            4,
            4
        )
        p(
            _G,
            C2,
            w.x - 1,
            w.y - 1,
            2,
            2
        )
        local z = m == "atk" and 3 or 1 + __BAND(ph, 1)
        do
            local k = 0
            while k < z do
                local a = ph * 1.7 + k * 2.1
                local r = 4 + __MOD(ph + k, 3)
                ln(
                    _G,
                    p,
                    __T(k) and C1 or C2,
                    w.x,
                    w.y,
                    __ADD(
                        w.x,
                        math.cos(a) * r
                    ),
                    __ADD(
                        w.y,
                        math.sin(a) * r
                    ),
                    1
                )
                k = k + 1
            end
        end
        p(
            _G,
            D0,
            h.x - 1.5,
            h.y - 1.5,
            4,
            4
        )
        p(
            _G,
            C0,
            h.x - 0.5,
            h.y - 0.5,
            1,
            1
        )
    end
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            ca = D2,
            cs = D0,
            lb = {D1, D0, D2, D0},
            lf = {D2, D1, W0, D1},
            pre = function(____, c)
                if not late then
                    baton(_G, c)
                end
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    D1,
                    cx - 10,
                    ty - 1,
                    21,
                    __ADD(c.th, 2)
                )
                p(
                    _G,
                    D0,
                    cx - 10,
                    ty - 1,
                    2,
                    __ADD(c.th, 2)
                )
                p(
                    _G,
                    "#0c0f13",
                    cx - 10,
                    __ADD(ty, 9),
                    21,
                    1
                )
                p(
                    _G,
                    "#0c0f13",
                    __ADD(cx, 7),
                    ty,
                    1,
                    9
                )
                p(
                    _G,
                    "#0c0f13",
                    cx - 5,
                    ty,
                    11,
                    10
                )
                p(
                    _G,
                    W0,
                    cx - 4,
                    __ADD(ty, 1),
                    9,
                    4
                )
                p(
                    _G,
                    W1,
                    cx - 3,
                    __ADD(ty, 1),
                    7,
                    1
                )
                p(
                    _G,
                    "#0c0f13",
                    cx - 4,
                    __ADD(ty, 5),
                    9,
                    1
                )
                p(
                    _G,
                    D2,
                    cx - 4,
                    __ADD(ty, 8),
                    4,
                    1
                )
                p(
                    _G,
                    D2,
                    __ADD(cx, 1),
                    __ADD(ty, 8),
                    4,
                    1
                )
                p(
                    _G,
                    C1,
                    cx - 4,
                    __ADD(ty, 6),
                    9,
                    1
                )
                p(
                    _G,
                    D0,
                    cx - 1,
                    __ADD(ty, 7),
                    3,
                    1
                )
                p(
                    _G,
                    C1,
                    cx,
                    __ADD(ty, 7),
                    1,
                    1
                )
                p(
                    _G,
                    "#0c0f13",
                    cx - 13,
                    ty - 2,
                    9,
                    8
                )
                p(
                    _G,
                    W1,
                    cx - 12,
                    ty - 1,
                    7,
                    6
                )
                p(
                    _G,
                    W2,
                    cx - 12,
                    ty - 1,
                    7,
                    1
                )
                p(
                    _G,
                    W0,
                    cx - 12,
                    __ADD(ty, 4),
                    7,
                    1
                )
                p(
                    _G,
                    C1,
                    cx - 11,
                    __ADD(ty, 3),
                    5,
                    1
                )
                p(
                    _G,
                    "#10141a",
                    cx - 7,
                    35,
                    14,
                    2
                )
                p(
                    _G,
                    C1,
                    cx - 1,
                    35,
                    2,
                    1
                )
            end,
            head = function(____, c)
                local hy = c.hy
                local cx = c.cx
                p(
                    _G,
                    W1,
                    cx - 8,
                    hy - 3,
                    17,
                    17
                )
                p(
                    _G,
                    W1,
                    cx - 6,
                    hy - 5,
                    13,
                    2
                )
                p(
                    _G,
                    W1,
                    cx - 4,
                    hy - 6,
                    9,
                    1
                )
                p(
                    _G,
                    W1,
                    cx - 9,
                    hy,
                    1,
                    10
                )
                p(
                    _G,
                    W2,
                    cx - 6,
                    hy - 5,
                    10,
                    3
                )
                p(
                    _G,
                    W3,
                    cx - 4,
                    hy - 6,
                    5,
                    2
                )
                p(
                    _G,
                    W0,
                    cx - 8,
                    __ADD(hy, 4),
                    2,
                    10
                )
                p(
                    _G,
                    "#0c0f13",
                    cx - 8,
                    __ADD(hy, 14),
                    17,
                    1
                )
                p(
                    _G,
                    W0,
                    cx - 6,
                    __ADD(hy, 1),
                    1,
                    8
                )
                p(
                    _G,
                    W0,
                    cx - 7,
                    hy - 1,
                    12,
                    1
                )
                do
                    local r = 0
                    while r < 12 do
                        local ____temp_72
                        if r < 2 then
                            ____temp_72 = 3 - r
                        else
                            local ____temp_71
                            if r > 9 then
                                ____temp_71 = r - 9
                            else
                                ____temp_71 = 0
                            end
                            ____temp_72 = ____temp_71
                        end
                        local o = ____temp_72
                        p(
                            _G,
                            "#0c0f13",
                            cx - 3 + o,
                            __ADD(
                                __ADD(hy, 2),
                                r
                            ),
                            13 - o,
                            1
                        )
                        r = r + 1
                    end
                end
                do
                    local r = 1
                    while r < 11 do
                        local ____temp_74
                        if r < 3 then
                            ____temp_74 = 3 - r
                        else
                            local ____temp_73
                            if r > 8 then
                                ____temp_73 = r - 8
                            else
                                ____temp_73 = 0
                            end
                            ____temp_74 = ____temp_73
                        end
                        local o = ____temp_74
                        p(
                            _G,
                            D0,
                            cx - 2 + o,
                            __ADD(
                                __ADD(hy, 2),
                                r
                            ),
                            11 - o,
                            1
                        )
                        r = r + 1
                    end
                end
                p(
                    _G,
                    C0,
                    cx - 1,
                    __ADD(hy, 5),
                    11,
                    2
                )
                p(
                    _G,
                    C1,
                    cx,
                    __ADD(hy, 5),
                    9,
                    2
                )
                p(
                    _G,
                    C2,
                    __ADD(cx, 1),
                    __ADD(hy, 5),
                    3,
                    1
                )
                do
                    local k = 0
                    while k < 3 do
                        p(
                            _G,
                            D2,
                            __ADD(
                                __ADD(cx, 2),
                                k * 2
                            ),
                            __ADD(hy, 10),
                            1,
                            2
                        )
                        k = k + 1
                    end
                end
                disc(
                    _G,
                    p,
                    D0,
                    cx - 9,
                    __ADD(hy, 6),
                    4
                )
                disc(
                    _G,
                    p,
                    D1,
                    cx - 9,
                    __ADD(hy, 6),
                    3
                )
                disc(
                    _G,
                    p,
                    C1,
                    cx - 9,
                    __ADD(hy, 6),
                    1
                )
                p(
                    _G,
                    C2,
                    cx - 10,
                    __ADD(hy, 5),
                    1,
                    1
                )
                p(
                    _G,
                    D0,
                    cx - 11,
                    hy - 10,
                    2,
                    14
                )
                p(
                    _G,
                    D2,
                    cx - 11,
                    hy - 10,
                    1,
                    14
                )
                p(
                    _G,
                    __T(__MOD(ph, 2)) and C2 or C1,
                    cx - 11,
                    hy - 12,
                    2,
                    2
                )
            end,
            post = function(____, c)
                local cx = c.cx
                local b = c.b
                ln(
                    _G,
                    p,
                    D2,
                    __ADD(cx, 2),
                    c.sh,
                    __ADD(
                        __ADD(cx, 5),
                        sp
                    ),
                    __ADD(c.sh, 3),
                    3
                )
                local sx = __ADD(
                    __ADD(cx, 5),
                    sp
                )
                local sy = __ADD(12, b)
                local E = {
                    {
                        __ADD(sx, 3),
                        __ADD(sy, 6)
                    },
                    {
                        __ADD(sx, 7),
                        __ADD(sy, 1)
                    },
                    {
                        __ADD(sx, 11),
                        __ADD(sy, 1)
                    },
                    {
                        __ADD(sx, 15),
                        __ADD(sy, 6)
                    },
                    {
                        __ADD(sx, 16),
                        __ADD(sy, 16)
                    },
                    {
                        __ADD(sx, 15),
                        __ADD(sy, 26)
                    },
                    {
                        __ADD(sx, 11),
                        __ADD(sy, 31)
                    },
                    {
                        __ADD(sx, 7),
                        __ADD(sy, 31)
                    },
                    {
                        __ADD(sx, 3),
                        __ADD(sy, 26)
                    },
                    {
                        __ADD(sx, 2),
                        __ADD(sy, 16)
                    }
                }
                poly(_G, p, "#0e3a40", E)
                poly(
                    _G,
                    p,
                    "rgba(40,170,182,.9)",
                    {
                        {
                            __ADD(sx, 4),
                            __ADD(sy, 7)
                        },
                        {
                            __ADD(sx, 8),
                            __ADD(sy, 3)
                        },
                        {
                            __ADD(sx, 10),
                            __ADD(sy, 3)
                        },
                        {
                            __ADD(sx, 14),
                            __ADD(sy, 7)
                        },
                        {
                            __ADD(sx, 15),
                            __ADD(sy, 16)
                        },
                        {
                            __ADD(sx, 14),
                            __ADD(sy, 25)
                        },
                        {
                            __ADD(sx, 10),
                            __ADD(sy, 29)
                        },
                        {
                            __ADD(sx, 8),
                            __ADD(sy, 29)
                        },
                        {
                            __ADD(sx, 4),
                            __ADD(sy, 25)
                        },
                        {
                            __ADD(sx, 3),
                            __ADD(sy, 16)
                        }
                    }
                )
                poly(
                    _G,
                    p,
                    "rgba(120,236,244,.7)",
                    {
                        {
                            __ADD(sx, 5),
                            __ADD(sy, 8)
                        },
                        {
                            __ADD(sx, 9),
                            __ADD(sy, 4)
                        },
                        {
                            __ADD(sx, 9),
                            __ADD(sy, 28)
                        },
                        {
                            __ADD(sx, 5),
                            __ADD(sy, 24)
                        }
                    }
                )
                ln(
                    _G,
                    p,
                    C2,
                    __ADD(sx, 9),
                    __ADD(sy, 4),
                    __ADD(sx, 9),
                    __ADD(sy, 28),
                    1
                )
                ln(
                    _G,
                    p,
                    "rgba(208,252,255,.8)",
                    __ADD(sx, 4),
                    __ADD(sy, 12),
                    __ADD(sx, 14),
                    __ADD(sy, 20),
                    1
                )
                ln(
                    _G,
                    p,
                    "rgba(208,252,255,.8)",
                    __ADD(sx, 14),
                    __ADD(sy, 11),
                    __ADD(sx, 4),
                    __ADD(sy, 21),
                    1
                )
                do
                    local k = 0
                    while k < 10 do
                        local a = E[k + 1]
                        local q = E[__MOD(k + 1, 10) + 1]
                        ln(
                            _G,
                            p,
                            C1,
                            a[1],
                            a[2],
                            q[1],
                            q[2],
                            1
                        )
                        k = k + 1
                    end
                end
                p(
                    _G,
                    C2,
                    __ADD(sx, 6),
                    __ADD(sy, 7),
                    2,
                    2
                )
                local pts = {
                    {
                        __ADD(sx, 16),
                        __ADD(
                            __ADD(sy, 6),
                            ph * 5
                        )
                    },
                    {
                        __ADD(sx, 18),
                        __ADD(
                            __ADD(sy, 9),
                            ph * 5
                        )
                    },
                    {
                        __ADD(sx, 16),
                        __ADD(
                            __ADD(sy, 12),
                            ph * 5
                        )
                    },
                    {
                        __ADD(sx, 19),
                        __ADD(
                            __ADD(sy, 15),
                            ph * 5
                        )
                    }
                }
                do
                    local k = 0
                    while k < 3 do
                        ln(
                            _G,
                            p,
                            __T(__MOD(k, 2)) and C1 or C2,
                            pts[k + 1][1],
                            pts[k + 1][2],
                            pts[k + 1 + 1][1],
                            pts[k + 1 + 1][2],
                            1
                        )
                        k = k + 1
                    end
                end
                if late then
                    baton(_G, c)
                end
            end
        }
    )
end
function drGun3(self, p, f, m, i)
    local D0 = "#1c1f22"
    local D1 = "#2e3236"
    local D2 = "#464b50"
    local D3 = "#62686e"
    local RD = "#d83a2a"
    local RD0 = "#7a1a14"
    local RD2 = "#ff8a6a"
    local OL0 = "#3a4224"
    local OL1 = "#5a6a34"
    local OL2 = "#7a8c48"
    local YL = "#d8b030"
    local ____temp_75
    if m == "atk" then
        ____temp_75 = ({-2, -1, -2, -1})[__IX(i)]
    else
        ____temp_75 = 0
    end
    local rc = ____temp_75
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            ca = D1,
            cs = "#1c1a18",
            lb = {"#2a2e32", "#1c1f22", "#1c1a18", "#0c0b0a"},
            lf = {"#3a3e44", "#2a2e32", "#2c2824", "#141211"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    "#2a0e0a",
                    cx - 13,
                    ty - 3,
                    8,
                    13
                )
                p(
                    _G,
                    RD0,
                    cx - 12,
                    ty - 2,
                    6,
                    11
                )
                p(
                    _G,
                    "#a8281e",
                    cx - 12,
                    ty - 2,
                    6,
                    1
                )
                disc(
                    _G,
                    p,
                    "#a8281e",
                    cx - 9,
                    __ADD(ty, 4),
                    2
                )
                p(
                    _G,
                    D0,
                    cx - 12,
                    __ADD(ty, 7),
                    6,
                    1
                )
                arm(
                    _G,
                    p,
                    cx - 2,
                    c.sh,
                    BKA(_G, c),
                    5,
                    D1,
                    D1,
                    "#1c1a18"
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    D1,
                    cx - 9,
                    ty,
                    19,
                    __ADD(c.th, 1)
                )
                p(
                    _G,
                    D0,
                    cx - 9,
                    ty,
                    2,
                    __ADD(c.th, 1)
                )
                p(
                    _G,
                    "#0c0e10",
                    cx - 5,
                    ty,
                    11,
                    7
                )
                p(
                    _G,
                    D2,
                    cx - 4,
                    __ADD(ty, 1),
                    9,
                    5
                )
                p(
                    _G,
                    D3,
                    cx - 3,
                    __ADD(ty, 1),
                    7,
                    1
                )
                p(
                    _G,
                    RD,
                    cx - 3,
                    __ADD(ty, 7),
                    3,
                    2
                )
                p(
                    _G,
                    RD,
                    __ADD(cx, 2),
                    __ADD(ty, 4),
                    2,
                    2
                )
                p(
                    _G,
                    RD0,
                    cx - 6,
                    __ADD(ty, 9),
                    13,
                    1
                )
                p(
                    _G,
                    D0,
                    cx - 6,
                    __ADD(ty, 10),
                    13,
                    1
                )
                p(
                    _G,
                    "#0c0e10",
                    cx - 12,
                    ty - 2,
                    8,
                    7
                )
                p(
                    _G,
                    D2,
                    cx - 11,
                    ty - 1,
                    6,
                    5
                )
                p(
                    _G,
                    D3,
                    cx - 11,
                    ty - 1,
                    6,
                    1
                )
                p(
                    _G,
                    RD,
                    cx - 10,
                    __ADD(ty, 2),
                    4,
                    1
                )
                p(
                    _G,
                    "#14161a",
                    cx - 5,
                    35,
                    11,
                    1
                )
            end,
            head = function(____, c)
                local hy = c.hy
                local cx = c.cx
                p(
                    _G,
                    D1,
                    cx - 5,
                    __ADD(hy, 8),
                    14,
                    7
                )
                p(
                    _G,
                    D2,
                    cx - 4,
                    __ADD(hy, 8),
                    12,
                    1
                )
                disc(
                    _G,
                    p,
                    "#101214",
                    __ADD(cx, 5),
                    __ADD(hy, 12),
                    3
                )
                disc(
                    _G,
                    p,
                    D2,
                    __ADD(cx, 5),
                    __ADD(hy, 12),
                    2
                )
                p(
                    _G,
                    D0,
                    __ADD(cx, 4),
                    __ADD(hy, 12),
                    3,
                    1
                )
                disc(
                    _G,
                    p,
                    "#101214",
                    cx - 1,
                    __ADD(hy, 13),
                    2
                )
                disc(
                    _G,
                    p,
                    D3,
                    cx - 1,
                    __ADD(hy, 13),
                    1
                )
                p(
                    _G,
                    D2,
                    cx - 8,
                    hy - 3,
                    17,
                    11
                )
                p(
                    _G,
                    D2,
                    cx - 6,
                    hy - 5,
                    13,
                    2
                )
                p(
                    _G,
                    D2,
                    cx - 4,
                    hy - 6,
                    9,
                    1
                )
                p(
                    _G,
                    D3,
                    cx - 5,
                    hy - 5,
                    9,
                    2
                )
                p(
                    _G,
                    D3,
                    cx - 3,
                    hy - 6,
                    4,
                    1
                )
                p(
                    _G,
                    D1,
                    cx - 8,
                    hy,
                    2,
                    8
                )
                p(
                    _G,
                    D1,
                    cx - 8,
                    __ADD(hy, 7),
                    17,
                    1
                )
                p(
                    _G,
                    "#8a9298",
                    cx - 3,
                    __ADD(hy, 2),
                    14,
                    6
                )
                p(
                    _G,
                    "#b4bcc2",
                    cx - 2,
                    __ADD(hy, 2),
                    12,
                    1
                )
                for ____, ____value in ipairs({
                    {
                        cx - 3,
                        __ADD(hy, 2)
                    },
                    {
                        __ADD(cx, 10),
                        __ADD(hy, 2)
                    },
                    {
                        cx - 3,
                        __ADD(hy, 7)
                    },
                    {
                        __ADD(cx, 10),
                        __ADD(hy, 7)
                    }
                }) do
                    local qx = ____value[1]
                    local qy = ____value[2]
                    p(
                        _G,
                        D2,
                        qx,
                        qy,
                        1,
                        1
                    )
                end
                p(
                    _G,
                    "#0c0a0a",
                    cx - 2,
                    __ADD(hy, 3),
                    12,
                    4
                )
                p(
                    _G,
                    RD0,
                    cx - 1,
                    __ADD(hy, 4),
                    11,
                    2
                )
                p(
                    _G,
                    RD,
                    cx,
                    __ADD(hy, 4),
                    9,
                    1
                )
                p(
                    _G,
                    RD2,
                    __ADD(cx, 1),
                    __ADD(hy, 4),
                    3,
                    1
                )
                p(
                    _G,
                    "#0c0e10",
                    cx - 9,
                    hy - 4,
                    3,
                    9
                )
                p(
                    _G,
                    D3,
                    cx - 8,
                    hy - 4,
                    1,
                    8
                )
                disc(
                    _G,
                    p,
                    "#0c0e10",
                    cx - 9,
                    __ADD(hy, 5),
                    5
                )
                disc(
                    _G,
                    p,
                    D1,
                    cx - 9,
                    __ADD(hy, 5),
                    4
                )
                disc(
                    _G,
                    p,
                    D2,
                    cx - 9,
                    __ADD(hy, 5),
                    2
                )
                p(
                    _G,
                    RD,
                    cx - 10,
                    __ADD(hy, 4),
                    3,
                    3
                )
                p(
                    _G,
                    RD2,
                    cx - 10,
                    __ADD(hy, 4),
                    1,
                    1
                )
            end,
            post = function(____, c)
                local cx = c.cx
                local ____temp_77 = c.sh - 3
                local ____temp_76
                if c.m == "atk" then
                    ____temp_76 = ({0, 1, 1, 0})[__IX(c.i)]
                else
                    ____temp_76 = 0
                end
                local sy = ____temp_77 + ____temp_76
                local gx = __ADD(cx, rc)
                p(
                    _G,
                    D0,
                    gx - 14,
                    sy - 3,
                    5,
                    8
                )
                p(
                    _G,
                    D2,
                    gx - 13,
                    sy - 2,
                    3,
                    6
                )
                p(
                    _G,
                    "#0a0a0a",
                    gx - 13,
                    sy,
                    2,
                    2
                )
                p(
                    _G,
                    "#1c2210",
                    gx - 10,
                    sy - 2,
                    30,
                    6
                )
                p(
                    _G,
                    OL1,
                    gx - 9,
                    sy - 1,
                    28,
                    4
                )
                p(
                    _G,
                    OL2,
                    gx - 9,
                    sy - 1,
                    28,
                    1
                )
                p(
                    _G,
                    OL0,
                    gx - 9,
                    sy + 2,
                    28,
                    1
                )
                p(
                    _G,
                    YL,
                    gx - 2,
                    sy - 2,
                    2,
                    6
                )
                p(
                    _G,
                    YL,
                    __ADD(gx, 13),
                    sy - 2,
                    2,
                    6
                )
                p(
                    _G,
                    D1,
                    __ADD(gx, 2),
                    sy + 4,
                    3,
                    4
                )
                p(
                    _G,
                    D1,
                    __ADD(gx, 7),
                    sy + 4,
                    2,
                    3
                )
                p(
                    _G,
                    "#1c2210",
                    __ADD(gx, 19),
                    sy - 3,
                    4,
                    8
                )
                p(
                    _G,
                    OL0,
                    __ADD(gx, 20),
                    sy - 2,
                    2,
                    6
                )
                p(
                    _G,
                    "#0a0a0a",
                    __ADD(gx, 21),
                    sy,
                    1,
                    2
                )
                ln(
                    _G,
                    p,
                    D1,
                    __ADD(cx, 2),
                    c.sh,
                    __ADD(gx, 4),
                    sy + 5,
                    3
                )
                p(
                    _G,
                    "#1c1a18",
                    __ADD(gx, 3),
                    sy + 4,
                    3,
                    3
                )
            end
        }
    )
end
function skull(self, p, x, y)
    p(
        _G,
        "#e8e4dc",
        x,
        __ADD(y, 1),
        7,
        4
    )
    p(
        _G,
        "#e8e4dc",
        __ADD(x, 1),
        y,
        5,
        1
    )
    p(
        _G,
        "#e8e4dc",
        __ADD(x, 2),
        __ADD(y, 5),
        3,
        2
    )
    p(
        _G,
        "#1a1a1a",
        __ADD(x, 1),
        __ADD(y, 2),
        2,
        2
    )
    p(
        _G,
        "#1a1a1a",
        __ADD(x, 4),
        __ADD(y, 2),
        2,
        2
    )
    p(
        _G,
        "#1a1a1a",
        __ADD(x, 3),
        __ADD(y, 4),
        1,
        1
    )
    p(
        _G,
        "#1a1a1a",
        __ADD(x, 3),
        __ADD(y, 6),
        1,
        1
    )
    p(
        _G,
        "#b8b2a8",
        x,
        __ADD(y, 4),
        1,
        1
    )
    p(
        _G,
        "#b8b2a8",
        __ADD(x, 6),
        __ADD(y, 4),
        1,
        1
    )
end
function wheel6(self, p, cx, cy, r, ph)
    disc(
        _G,
        p,
        "#101214",
        cx,
        cy,
        r
    )
    disc(
        _G,
        p,
        "#24282e",
        cx,
        cy,
        r - 1
    )
    do
        local k = 0
        while k < 10 do
            local a = (k * 36 + ph * 18) * D2R
            p(
                _G,
                "#3a3e44",
                __ADD(
                    cx,
                    math.cos(a) * (r - 1.5)
                ) - 0.5,
                __ADD(
                    cy,
                    math.sin(a) * (r - 1.5)
                ) - 0.5,
                1,
                1
            )
            k = k + 1
        end
    end
    disc(
        _G,
        p,
        "#3e444c",
        cx,
        cy,
        r - 3
    )
    disc(
        _G,
        p,
        "#8a929a",
        cx,
        cy,
        3
    )
    disc(
        _G,
        p,
        "#3e444c",
        cx,
        cy,
        1
    )
    local a = ph * 45 * D2R
    p(
        _G,
        "#c4ccd4",
        __ADD(
            cx,
            math.cos(a) * 2
        ) - 0.5,
        __ADD(
            cy,
            math.sin(a) * 2
        ) - 0.5,
        1,
        1
    )
end
function drCar3(self, p, f, m, i)
    local ____carMove_result_78 = carMove(_G, m, i)
    local dx = ____carMove_result_78.dx
    local dy = ____carMove_result_78.dy
    local ph = ____carMove_result_78.ph
    local ____temp_79
    if m == "atk" then
        ____temp_79 = ({0, 4, 2, 0})[__IX(i)]
    else
        ____temp_79 = 0
    end
    local rcl = ____temp_79
    local ____ja_80 = m == "atk"
    if __T(____ja_80) then
        ____ja_80 = i == 1
    end
    local fire = ____ja_80
    local y = dy
    local A0 = "#16181c"
    local A1 = "#2a2e34"
    local A2 = "#42484f"
    local A3 = "#5e656d"
    local A4 = "#8a929a"
    local RD = "#b02a22"
    local RD0 = "#6e1814"
    local RD2 = "#e0503a"
    local YL = "#e8b830"
    local CY = "#46e0e8"
    local CY2 = "#d0fcff"
    p(
        _G,
        A0,
        dx + 9,
        -8 + y,
        2,
        20
    )
    p(
        _G,
        A4,
        dx + 9,
        -8 + y,
        1,
        20
    )
    p(
        _G,
        A3,
        dx + 8,
        -10 + y,
        4,
        3
    )
    p(
        _G,
        A2,
        dx + 12,
        6 + y,
        32,
        13
    )
    p(
        _G,
        A2,
        dx + 14,
        4 + y,
        28,
        2
    )
    p(
        _G,
        A3,
        dx + 15,
        4 + y,
        26,
        1
    )
    p(
        _G,
        A1,
        dx + 12,
        17 + y,
        32,
        2
    )
    p(
        _G,
        A1,
        dx + 12,
        8 + y,
        2,
        10
    )
    p(
        _G,
        RD,
        dx + 15,
        6 + y,
        13,
        11
    )
    p(
        _G,
        RD2,
        dx + 15,
        6 + y,
        13,
        1
    )
    p(
        _G,
        RD0,
        dx + 15,
        16 + y,
        13,
        1
    )
    skull(_G, p, dx + 18, 8 + y)
    p(
        _G,
        A1,
        dx + 31,
        7 + y,
        10,
        10
    )
    p(
        _G,
        A3,
        dx + 31,
        7 + y,
        10,
        1
    )
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                A0,
                dx + 33,
                9 + y + k * 2,
                6,
                1
            )
            k = k + 1
        end
    end
    p(
        _G,
        CY,
        dx + 38,
        8 + y,
        2,
        1
    )
    p(
        _G,
        A0,
        dx + 24,
        2 + y,
        8,
        3
    )
    p(
        _G,
        A3,
        dx + 25,
        2 + y,
        6,
        1
    )
    local bx = dx + 44 - rcl
    p(
        _G,
        A1,
        bx - 2,
        8 + y,
        5,
        9
    )
    p(
        _G,
        A3,
        bx - 2,
        8 + y,
        5,
        1
    )
    p(
        _G,
        A0,
        bx + 3,
        9 + y,
        32,
        7
    )
    p(
        _G,
        A2,
        bx + 3,
        10 + y,
        32,
        4
    )
    p(
        _G,
        A4,
        bx + 3,
        10 + y,
        32,
        1
    )
    do
        local k = 7
        while k < 30 do
            p(
                _G,
                A0,
                bx + 3 + k,
                9 + y,
                1,
                7
            )
            k = k + 8
        end
    end
    p(
        _G,
        A0,
        bx + 33,
        8 + y,
        6,
        9
    )
    p(
        _G,
        A3,
        bx + 34,
        9 + y,
        4,
        7
    )
    p(
        _G,
        CY,
        bx + 37,
        9 + y,
        2,
        2
    )
    p(
        _G,
        CY,
        bx + 37,
        14 + y,
        2,
        2
    )
    p(
        _G,
        CY2,
        bx + 38,
        9 + y,
        1,
        1
    )
    if m == "atk" and __GE(i, 1) then
        p(
            _G,
            "#ff8a3a",
            bx + 30,
            11 + y,
            4,
            1
        )
    end
    p(
        _G,
        A2,
        dx + 2,
        19 + y,
        56,
        13
    )
    p(
        _G,
        A3,
        dx + 3,
        19 + y,
        54,
        2
    )
    p(
        _G,
        A4,
        dx + 6,
        19 + y,
        16,
        1
    )
    p(
        _G,
        A1,
        dx + 2,
        29 + y,
        56,
        3
    )
    p(
        _G,
        A1,
        dx + 2,
        20 + y,
        2,
        10
    )
    do
        local k = 0
        while k < 3 do
            p(
                _G,
                YL,
                dx + 5 + k * 4,
                22 + y,
                2,
                5
            )
            p(
                _G,
                A0,
                dx + 7 + k * 4,
                22 + y,
                2,
                5
            )
            k = k + 1
        end
    end
    p(
        _G,
        A0,
        dx + 18,
        21 + y,
        14,
        8
    )
    p(
        _G,
        A3,
        dx + 19,
        22 + y,
        12,
        6
    )
    p(
        _G,
        A4,
        dx + 19,
        22 + y,
        12,
        1
    )
    for ____, rx in ipairs({20, 29}) do
        for ____, ry in ipairs({23, 26}) do
            p(
                _G,
                A0,
                dx + rx,
                ry + y,
                1,
                1
            )
        end
    end
    p(
        _G,
        YL,
        dx + 22,
        24 + y,
        6,
        2
    )
    p(
        _G,
        A0,
        dx + 24,
        24 + y,
        1,
        2
    )
    p(
        _G,
        RD,
        dx + 34,
        25 + y,
        18,
        5
    )
    p(
        _G,
        RD2,
        dx + 34,
        25 + y,
        18,
        1
    )
    p(
        _G,
        RD0,
        dx + 34,
        29 + y,
        18,
        1
    )
    poly(_G, p, A2, {{dx + 56, 19 + y}, {dx + 62, 23 + y}, {dx + 64, 32 + y}, {dx + 56, 32 + y}})
    p(
        _G,
        A3,
        dx + 56,
        19 + y,
        2,
        13
    )
    p(
        _G,
        A0,
        dx + 58,
        25 + y,
        5,
        6
    )
    do
        local k = 0
        while k < 3 do
            p(
                _G,
                A3,
                dx + 59,
                26 + y + k * 2,
                3,
                1
            )
            k = k + 1
        end
    end
    p(
        _G,
        CY,
        dx + 61,
        22 + y,
        3,
        2
    )
    p(
        _G,
        CY2,
        dx + 62,
        22 + y,
        1,
        1
    )
    poly(_G, p, "#101214", {
        {dx + 59, 22 + y},
        {dx + 67, 20 + y},
        {dx + 73, 28 + y},
        {dx + 72, 45},
        {dx + 59, 45}
    })
    poly(_G, p, A3, {
        {dx + 60, 23 + y},
        {dx + 67, 21 + y},
        {dx + 72, 28 + y},
        {dx + 71, 44},
        {dx + 60, 44}
    })
    p(
        _G,
        A4,
        dx + 60,
        23 + y,
        2,
        21
    )
    p(
        _G,
        A2,
        dx + 64,
        25 + y,
        1,
        19
    )
    p(
        _G,
        A2,
        dx + 68,
        26 + y,
        1,
        18
    )
    p(
        _G,
        RD,
        dx + 60,
        30 + y,
        12,
        2
    )
    p(
        _G,
        RD2,
        dx + 60,
        30 + y,
        12,
        1
    )
    do
        local k = 0
        while k < 5 do
            local ____temp_82 = 24 + k * 4
            local ____temp_81
            if k < 3 then
                ____temp_81 = y
            else
                ____temp_81 = 0
            end
            local yy = ____temp_82 + ____temp_81
            poly(_G, p, "#101214", {{dx + 71, yy - 1}, {dx + 79, yy + 1.5}, {dx + 71, yy + 4}})
            poly(_G, p, "#c4ccd4", {{dx + 72, yy}, {dx + 77, yy + 1.5}, {dx + 72, yy + 3}})
            p(
                _G,
                "#ffffff",
                dx + 72,
                yy,
                3,
                1
            )
            k = k + 1
        end
    end
    wheel6(
        _G,
        p,
        dx + 13,
        38,
        8,
        ph
    )
    wheel6(
        _G,
        p,
        dx + 31,
        38,
        8,
        ph
    )
    wheel6(
        _G,
        p,
        dx + 50,
        38,
        8,
        ph
    )
    if fire then
        local mx = bx + 40
        disc(
            _G,
            p,
            "#ff8a3a",
            mx + 2,
            12 + y,
            5
        )
        disc(
            _G,
            p,
            "#ffd070",
            mx + 2,
            12 + y,
            3
        )
        disc(
            _G,
            p,
            "#fff6d0",
            mx + 1,
            12 + y,
            1
        )
        p(
            _G,
            "#ffd070",
            mx + 6,
            12 + y,
            4,
            1
        )
    end
end
function drRunner(self, p, f, m, i)
    local R = MR(_G, p, 24)
    local q = R.q
    local d = R.d
    local l = R.l
    local g = R.g
    local c = R.c
    local rr = R.rr
    local a = eAnim(_G, m, i)
    local b = a.b
    local L = a.ln
    local ____temp_83
    if m == "walk" then
        ____temp_83 = ({-4, 0, 4, 0})[__IX(i)]
    else
        ____temp_83 = 0
    end
    local st = ____temp_83
    local H0 = "#6e5e4a"
    local H1 = "#9c8a6e"
    local H2 = "#bcaa8c"
    local H3 = "#d8c8aa"
    local SK = "#7a8a70"
    local SK2 = "#9aaa8e"
    local RP = "#6a4a2a"
    q(
        _G,
        RP,
        38,
        6 + b,
        4,
        3
    )
    rr(
        _G,
        "#2a2420",
        35,
        9 + b,
        10,
        15
    )
    q(
        _G,
        "#5a8a5a",
        36,
        10 + b,
        8,
        13
    )
    q(
        _G,
        "#9ae09a",
        36,
        13 + b,
        8,
        9
    )
    q(
        _G,
        "#d8ffd0",
        37,
        13 + b,
        2,
        7
    )
    q(
        _G,
        "#3a2a1a",
        36,
        10 + b,
        8,
        1
    )
    l(
        _G,
        RP,
        40,
        6 + b,
        34,
        14 + b,
        1
    )
    q(
        _G,
        SK,
        18 + st,
        42,
        6,
        7 - a.ff
    )
    q(
        _G,
        "#3a3430",
        17 + st,
        48 - a.ff,
        8,
        3
    )
    q(
        _G,
        SK,
        27 - st,
        42,
        6,
        7 - a.bf
    )
    q(
        _G,
        "#2e2a26",
        26 - st,
        48 - a.bf,
        8,
        3
    )
    g(_G, H1, {{14 + L, 24 + b}, {36 + L, 24 + b}, {40 + L, 44 + b}, {12 + L, 44 + b}})
    q(
        _G,
        H0,
        34 + L,
        26 + b,
        4,
        17
    )
    q(
        _G,
        H2,
        16 + L,
        25 + b,
        4,
        14
    )
    for ____, x in ipairs({
        12,
        17,
        23,
        29,
        35
    }) do
        g(_G, H0, {{x + L, 43 + b}, {x + 4 + L, 43 + b}, {x + 2 + L, 47 + b}})
    end
    l(
        _G,
        RP,
        34 + L,
        23 + b,
        16 + L,
        38 + b,
        2
    )
    q(
        _G,
        "#8a6a3a",
        24 + L,
        30 + b,
        2,
        2
    )
    c(
        _G,
        H1,
        16 + L,
        30 + b,
        7 + L,
        33 + b,
        3,
        3
    )
    d(
        _G,
        SK,
        4 + L,
        34 + b,
        3
    )
    q(
        _G,
        SK2,
        1 + L,
        33 + b,
        2,
        1
    )
    q(
        _G,
        SK2,
        1 + L,
        35 + b,
        2,
        1
    )
    local hx = 4 + L
    local hy = b
    do
        local y = 0
        while y < 27 do
            local t = (y - 13) / 13.5
            local w = math.floor(16 * math.sqrt(math.max(0, 1 - t * t * 0.85)) + 0.5)
            q(
                _G,
                H1,
                hx + 16 - w,
                hy + y,
                w * 2 + 4,
                1
            )
            y = y + 1
        end
    end
    q(
        _G,
        H2,
        hx + 8,
        hy + 1,
        16,
        3
    )
    q(
        _G,
        H3,
        hx + 11,
        hy + 1,
        8,
        1
    )
    q(
        _G,
        H0,
        hx + 30,
        hy + 6,
        5,
        18
    )
    g(_G, H1, {{hx + 30, hy + 4}, {hx + 38, hy + 10}, {hx + 34, hy + 22}})
    do
        local y = 0
        while y < 16 do
            local t = (y - 8) / 8.5
            local w = math.floor(10 * math.sqrt(math.max(0, 1 - t * t)) + 0.5)
            q(
                _G,
                "#2e3236",
                hx + 12 - w,
                hy + 8 + y,
                w * 2,
                1
            )
            y = y + 1
        end
    end
    q(
        _G,
        "#3e4246",
        hx + 5,
        hy + 10,
        12,
        4
    )
    q(
        _G,
        "#ff3a3a",
        hx + 15,
        hy + 13,
        3,
        3
    )
    q(
        _G,
        "#ffd0c0",
        hx + 15,
        hy + 13,
        1,
        1
    )
    q(
        _G,
        "#9a968a",
        hx + 5,
        hy + 19,
        12,
        4
    )
    for ____, x in ipairs({6, 9, 12, 15}) do
        q(
            _G,
            "#2e3236",
            hx + x,
            hy + 20,
            1,
            2
        )
    end
    q(
        _G,
        "#2e3236",
        hx + 8,
        hy + 17,
        2,
        2
    )
end
function drCrawl(self, p, f, m, i)
    local R = MR(_G, p, 26)
    local q = R.q
    local d = R.d
    local l = R.l
    local g = R.g
    local c = R.c
    local rr = R.rr
    local ____temp_84
    if m == "walk" then
        ____temp_84 = i
    else
        ____temp_84 = 0
    end
    local ph = ____temp_84
    local ____temp_85
    if m == "atk" then
        ____temp_85 = ({0, -3, -4, -1})[__IX(i)]
    else
        ____temp_85 = 0
    end
    local L = ____temp_85
    local ____temp_87
    if m == "idle" then
        ____temp_87 = ({0, 0, 1, 1})[__IX(i)]
    else
        local ____temp_86
        if m == "walk" then
            ____temp_86 = ({0, 1, 0, 1})[__IX(i)]
        else
            ____temp_86 = 0
        end
        ____temp_87 = ____temp_86
    end
    local b = ____temp_87
    local G0 = "#3e5230"
    local G1 = "#5e7a48"
    local G2 = "#7e9a62"
    local G3 = "#a0b884"
    local SK0 = "#a89c88"
    local SK1 = "#cfc4b0"
    local SK2 = "#e6ddcc"
    local M0 = "#24282c"
    local M1 = "#4a5056"
    local M2 = "#6a7278"
    c(
        _G,
        G0,
        40,
        24 + b,
        46,
        30,
        4,
        3
    )
    q(
        _G,
        G0,
        44,
        30,
        6,
        4
    )
    rr(
        _G,
        "#1c2214",
        27,
        1 + b,
        16,
        13
    )
    q(
        _G,
        "#6a7a40",
        28,
        2 + b,
        14,
        11
    )
    q(
        _G,
        "#8a9a58",
        28,
        2 + b,
        14,
        2
    )
    q(
        _G,
        "#b8382a",
        34,
        2 + b,
        3,
        11
    )
    d(
        _G,
        M0,
        26,
        4 + b,
        4
    )
    d(
        _G,
        M1,
        26,
        4 + b,
        3
    )
    q(
        _G,
        M0,
        25,
        3 + b,
        2,
        2
    )
    do
        local x = 14
        while x <= 46 do
            local h = math.floor(8 + 6 * math.sin((x - 14) / 32 * math.pi) + 0.5)
            q(
                _G,
                G1,
                x + L * 0.3,
                30 - h + b,
                1,
                h
            )
            q(
                _G,
                G0,
                x + L * 0.3,
                29 + b,
                1,
                1
            )
            x = x + 1
        end
    end
    q(
        _G,
        G2,
        22,
        17 + b,
        16,
        3
    )
    q(
        _G,
        G3,
        26,
        17 + b,
        6,
        1
    )
    l(
        _G,
        G0,
        20,
        24 + b,
        40,
        20 + b,
        1
    )
    local function arm(____, sx, sy, k, c0)
        local o = ({{0, 0}, {-3, 1}, {-5, 0}, {-2, -1}})[__MOD(
            __ADD(ph, k),
            4
        ) + 1]
        local ex = sx - 6 + o[1] + L
        local ey = __ADD(
            __ADD(sy, 3),
            o[2]
        )
        local hx = sx - 12 + o[1] * 1.5 + L
        local hy = 31
        c(
            _G,
            c0,
            sx,
            sy,
            ex,
            ey,
            3,
            3
        )
        c(
            _G,
            c0,
            ex,
            ey,
            hx,
            hy,
            3,
            3
        )
        q(
            _G,
            G1,
            hx - 3,
            hy - 1,
            6,
            3
        )
        q(
            _G,
            G3,
            hx - 4,
            hy + 1,
            2,
            1
        )
        q(
            _G,
            G3,
            hx - 2,
            hy + 1,
            2,
            1
        )
    end
    arm(
        _G,
        22,
        22 + b,
        2,
        G0
    )
    local hx = 1 + L
    local ____temp_89 = 4 + b
    local ____temp_88
    if m == "atk" then
        ____temp_88 = ({0, -1, -2, 0})[__IX(i)]
    else
        ____temp_88 = 0
    end
    local hy = ____temp_89 + ____temp_88
    rr(
        _G,
        SK1,
        hx,
        hy,
        24,
        22
    )
    q(
        _G,
        SK2,
        hx + 3,
        hy + 1,
        14,
        3
    )
    q(
        _G,
        SK0,
        hx + 19,
        hy + 3,
        5,
        17
    )
    q(
        _G,
        SK0,
        hx + 1,
        hy + 19,
        20,
        2
    )
    l(
        _G,
        "#6a5a48",
        hx + 6,
        hy + 2,
        hx + 10,
        hy + 6,
        1
    )
    l(
        _G,
        "#6a5a48",
        hx + 10,
        hy + 6,
        hx + 9,
        hy + 9,
        1
    )
    l(
        _G,
        "#6a5a48",
        hx + 15,
        hy + 1,
        hx + 17,
        hy + 4,
        1
    )
    q(
        _G,
        "#3a3028",
        hx + 3,
        hy + 8,
        8,
        2
    )
    q(
        _G,
        "#3a3028",
        hx + 13,
        hy + 8,
        7,
        2
    )
    q(
        _G,
        "#140c0a",
        hx + 4,
        hy + 10,
        6,
        4
    )
    q(
        _G,
        "#f0b030",
        hx + 6,
        hy + 11,
        2,
        2
    )
    q(
        _G,
        "#140c0a",
        hx + 14,
        hy + 10,
        5,
        4
    )
    rr(
        _G,
        M0,
        hx + 1,
        hy + 14,
        22,
        10
    )
    q(
        _G,
        M1,
        hx + 3,
        hy + 15,
        18,
        7
    )
    q(
        _G,
        M2,
        hx + 3,
        hy + 15,
        18,
        1
    )
    for ____, fx in ipairs({hx + 5, hx + 18}) do
        d(
            _G,
            M0,
            fx,
            hy + 20,
            4
        )
        d(
            _G,
            M1,
            fx,
            hy + 20,
            3
        )
        d(
            _G,
            M0,
            fx,
            hy + 20,
            1
        )
        q(
            _G,
            M2,
            fx - 2,
            hy + 18,
            2,
            1
        )
    end
    rr(
        _G,
        M0,
        hx + 9,
        hy + 17,
        6,
        7
    )
    q(
        _G,
        M2,
        hx + 10,
        hy + 18,
        4,
        1
    )
    arm(
        _G,
        26,
        24 + b,
        0,
        G1
    )
end
function drSpit(self, p, f, m, i)
    local R = MR(_G, p, 22)
    local q = R.q
    local d = R.d
    local l = R.l
    local g = R.g
    local c = R.c
    local rr = R.rr
    local a = eAnim(_G, m, i)
    local b = a.b
    local L = a.ln
    local ____table___IX_result_91 = ({0, 1, 1, 0})[__IX(i)]
    local ____a_A_90
    if a.A then
        ____a_A_90 = ({1, -1, -1, 0})[__IX(i)]
    else
        ____a_A_90 = 0
    end
    local sac = ____table___IX_result_91 + ____a_A_90
    local S0 = "#6a6c66"
    local S1 = "#9a9c94"
    local S2 = "#bcbeb4"
    local S3 = "#dcdcd2"
    local AC = "#b8ff50"
    local AC2 = "#72d028"
    local AC0 = "#3a7a14"
    local CO = "#4e5256"
    local CO0 = "#33373b"
    local CO2 = "#686c70"
    d(
        _G,
        AC0,
        32,
        10 + b,
        11 + sac
    )
    d(
        _G,
        AC2,
        32,
        10 + b,
        10 + sac
    )
    d(
        _G,
        AC,
        30,
        7 + b,
        6
    )
    d(
        _G,
        "#e8ffc0",
        27,
        4 + b,
        2
    )
    for ____, ____value in ipairs({{38, 20}, {24, 22}, {42, 14}}) do
        local x = ____value[1]
        local y = ____value[2]
        q(
            _G,
            AC2,
            x,
            y + b,
            2,
            4
        )
        q(
            _G,
            AC,
            x,
            y + 4 + b,
            1,
            2
        )
    end
    q(
        _G,
        "#3a3e44",
        15 + a.fl,
        43,
        7,
        6 - a.ff
    )
    q(
        _G,
        "#24282c",
        14 + a.fl,
        48 - a.ff,
        9,
        3
    )
    q(
        _G,
        "#3a3e44",
        25 + a.bl,
        43,
        7,
        6 - a.bf
    )
    q(
        _G,
        "#1e2226",
        24 + a.bl,
        48 - a.bf,
        9,
        3
    )
    for ____, x in ipairs({15, 19, 26, 30}) do
        q(
            _G,
            "#2a2e32",
            x,
            44,
            1,
            2
        )
    end
    g(_G, CO, {{12 + L, 25 + b}, {34 + L, 25 + b}, {37 + L, 45 + b}, {10 + L, 45 + b}})
    q(
        _G,
        CO0,
        31 + L,
        26 + b,
        4,
        18
    )
    q(
        _G,
        CO2,
        14 + L,
        26 + b,
        4,
        15
    )
    for ____, x in ipairs({10, 16, 23, 30}) do
        g(_G, CO0, {{x + L, 44 + b}, {x + 5 + L, 44 + b}, {x + 2 + L, 48 + b}})
    end
    q(
        _G,
        AC2,
        18 + L,
        30 + b,
        2,
        8
    )
    q(
        _G,
        AC,
        18 + L,
        38 + b,
        1,
        2
    )
    q(
        _G,
        AC2,
        28 + L,
        34 + b,
        2,
        5
    )
    q(
        _G,
        "#2a2e32",
        22 + L,
        25 + b,
        2,
        18
    )
    c(
        _G,
        CO0,
        30 + L,
        29 + b,
        26 + L,
        38 + b,
        3,
        3
    )
    d(
        _G,
        S0,
        25 + L,
        39 + b,
        3
    )
    c(
        _G,
        CO,
        16 + L,
        29 + b,
        6 + L,
        33 + b,
        3,
        3
    )
    d(
        _G,
        "#8a7a60",
        4 + L,
        34 + b,
        3
    )
    q(
        _G,
        "#a89878",
        1 + L,
        33 + b,
        2,
        1
    )
    q(
        _G,
        "#a89878",
        1 + L,
        35 + b,
        2,
        1
    )
    local hx = 2 + L
    local ____temp_93 = 2 + b
    local ____a_A_92
    if a.A then
        ____a_A_92 = ({0, -1, 0, 0})[__IX(i)]
    else
        ____a_A_92 = 0
    end
    local hy = ____temp_93 + ____a_A_92
    do
        local y = 0
        while y < 25 do
            local t = (y - 12) / 12.5
            local w = math.floor(13 * math.sqrt(math.max(0, 1 - t * t * 0.7)) + 0.5)
            q(
                _G,
                S1,
                hx + 13 - w,
                hy + y,
                w * 2,
                1
            )
            y = y + 1
        end
    end
    q(
        _G,
        S2,
        hx + 5,
        hy + 1,
        14,
        3
    )
    q(
        _G,
        S3,
        hx + 8,
        hy + 1,
        5,
        1
    )
    q(
        _G,
        S0,
        hx + 21,
        hy + 5,
        4,
        16
    )
    q(
        _G,
        S0,
        hx + 3,
        hy + 21,
        18,
        2
    )
    d(
        _G,
        AC2,
        hx + 14,
        hy,
        4
    )
    d(
        _G,
        AC,
        hx + 13,
        hy - 1,
        2
    )
    q(
        _G,
        "#20221c",
        hx + 4,
        hy + 9,
        6,
        6
    )
    q(
        _G,
        AC,
        hx + 6,
        hy + 11,
        3,
        2
    )
    q(
        _G,
        "#ffffff",
        hx + 6,
        hy + 11,
        1,
        1
    )
    q(
        _G,
        "#20221c",
        hx + 13,
        hy + 9,
        6,
        6
    )
    q(
        _G,
        AC,
        hx + 14,
        hy + 11,
        3,
        2
    )
    q(
        _G,
        "#1a1206",
        hx + 5,
        hy + 16,
        13,
        a.hit and 7 or 5
    )
    for ____, x in ipairs({6, 9, 12, 15}) do
        q(
            _G,
            "#e0d8b0",
            hx + x,
            hy + 16,
            2,
            2
        )
    end
    for ____, x in ipairs({7, 11, 14}) do
        q(
            _G,
            "#e0d8b0",
            hx + x,
            hy + 19 + (a.hit and 2 or 0),
            2,
            2
        )
    end
    if a.hit then
        q(
            _G,
            AC,
            hx - 4,
            hy + 18,
            6,
            3
        )
        q(
            _G,
            AC2,
            hx - 7,
            hy + 19,
            3,
            2
        )
    else
        q(
            _G,
            AC,
            hx + 9,
            hy + 20,
            2,
            6
        )
        q(
            _G,
            AC2,
            hx + 9,
            hy + 26,
            2,
            2
        )
    end
end
function drBrute(self, p, f, m, i)
    local R = MR(_G, p, 24)
    local q = R.q
    local d = R.d
    local l = R.l
    local g = R.g
    local c = R.c
    local rr = R.rr
    local a = eAnim(_G, m, i)
    local b = a.b
    local L = a.ln
    local G0 = "#3a4e2c"
    local G1 = "#5a7244"
    local G2 = "#7a9460"
    local BE0 = "#a89c88"
    local BE = "#d0c4b0"
    local BE2 = "#e8dfd0"
    local A0 = "#1e2226"
    local A1 = "#4a5058"
    local A2 = "#7a8288"
    local A3 = "#aab2b8"
    local ST = "#5a3a1e"
    local ST2 = "#7e5632"
    local BL = "#8e2e24"
    q(
        _G,
        "#3a3e34",
        12 + a.fl,
        42,
        10,
        6 - a.ff
    )
    rr(
        _G,
        "#4a3e30",
        10 + a.fl,
        46 - a.ff,
        14,
        7
    )
    q(
        _G,
        "#6a5a46",
        11 + a.fl,
        46 - a.ff,
        12,
        1
    )
    q(
        _G,
        "#33372e",
        28 + a.bl,
        42,
        10,
        6 - a.bf
    )
    rr(
        _G,
        "#3e3428",
        27 + a.bl,
        46 - a.bf,
        14,
        7
    )
    c(
        _G,
        G0,
        42,
        24 + b,
        46,
        36 + b,
        5,
        4
    )
    rr(
        _G,
        A0,
        41,
        30 + b,
        10,
        9
    )
    q(
        _G,
        A1,
        42,
        31 + b,
        8,
        7
    )
    q(
        _G,
        A2,
        42,
        31 + b,
        8,
        1
    )
    d(
        _G,
        G1,
        46,
        41 + b,
        4
    )
    do
        local y = 18
        while y <= 46 do
            local t = (y - 32) / 14.5
            local w = math.floor(20 * math.sqrt(math.max(0, 1 - t * t * 0.6)) + 0.5)
            q(
                _G,
                G1,
                24 - w + L,
                y + b,
                w * 2,
                1
            )
            q(
                _G,
                G0,
                24 + w - 5 + L,
                y + b,
                5,
                1
            )
            y = y + 1
        end
    end
    d(
        _G,
        BE0,
        22 + L,
        34 + b,
        12
    )
    d(
        _G,
        BE,
        21 + L,
        33 + b,
        11
    )
    q(
        _G,
        BE2,
        15 + L,
        25 + b,
        8,
        3
    )
    for ____, ____value in ipairs({{17, 34, 2}, {25, 38, 3}, {20, 40, 2}, {27, 30, 1}}) do
        local x = ____value[1]
        local y = ____value[2]
        local r = ____value[3]
        d(
            _G,
            BL,
            x + L,
            y + b,
            r
        )
        q(
            _G,
            "#c05a4a",
            x - 1 + L,
            y - 1 + b,
            1,
            1
        )
    end
    l(
        _G,
        ST,
        36 + L,
        20 + b,
        12 + L,
        42 + b,
        2
    )
    l(
        _G,
        ST2,
        36 + L,
        19 + b,
        12 + L,
        41 + b,
        1
    )
    l(
        _G,
        ST,
        10 + L,
        22 + b,
        30 + L,
        40 + b,
        2
    )
    q(
        _G,
        "#2a1a0c",
        6 + L,
        42 + b,
        36,
        4
    )
    q(
        _G,
        ST,
        7 + L,
        43 + b,
        34,
        2
    )
    rr(
        _G,
        A0,
        19 + L,
        41 + b,
        10,
        6
    )
    q(
        _G,
        A2,
        20 + L,
        42 + b,
        8,
        4
    )
    q(
        _G,
        A0,
        22 + L,
        43 + b,
        4,
        2
    )
    local hx = 7 + L + (a.hit and -1 or 0)
    local hy = -1 + b
    q(
        _G,
        G1,
        hx + 2,
        hy + 16,
        18,
        7
    )
    q(
        _G,
        "#2a0606",
        hx + 3,
        hy + 17,
        14,
        a.hit and 6 or 4
    )
    for ____, x in ipairs({4, 8, 12, 15}) do
        q(
            _G,
            "#e0d8b0",
            hx + x,
            hy + 17,
            2,
            3
        )
    end
    for ____, x in ipairs({6, 10, 14}) do
        q(
            _G,
            "#e0d8b0",
            hx + x,
            hy + 20 + (a.hit and 2 or 0),
            2,
            2
        )
    end
    rr(
        _G,
        A0,
        hx,
        hy,
        24,
        17
    )
    q(
        _G,
        A1,
        hx + 1,
        hy + 1,
        22,
        15
    )
    q(
        _G,
        A2,
        hx + 2,
        hy + 1,
        18,
        3
    )
    q(
        _G,
        A3,
        hx + 5,
        hy + 1,
        7,
        1
    )
    q(
        _G,
        A0,
        hx + 17,
        hy + 4,
        6,
        12
    )
    rr(
        _G,
        A0,
        hx - 1,
        hy + 6,
        14,
        8
    )
    do
        local k = 0
        while k < 5 do
            q(
                _G,
                A3,
                hx + 1 + k * 2,
                hy + 7,
                1,
                6
            )
            k = k + 1
        end
    end
    q(
        _G,
        "#ff3a3a",
        hx + 5,
        hy + 9,
        2,
        2
    )
    d(
        _G,
        A0,
        hx + 19,
        hy + 9,
        3
    )
    d(
        _G,
        A2,
        hx + 19,
        hy + 9,
        2
    )
    for ____, ____value in ipairs({{5, -5, 6}, {11, -7, 8}, {17, -5, 6}}) do
        local x = ____value[1]
        local y = ____value[2]
        local h = ____value[3]
        g(_G, A0, {{hx + x - 2, hy + 1}, {hx + x + 2, hy + 1}, {hx + x, hy + y}})
        q(
            _G,
            A3,
            hx + x,
            hy + y + 2,
            1,
            h - 3
        )
    end
    g(_G, A0, {{hx - 1, hy + 3}, {hx - 1, hy + 7}, {hx - 5, hy + 5}})
    rr(
        _G,
        A0,
        27 + L,
        13 + b,
        22,
        14
    )
    q(
        _G,
        A2,
        28 + L,
        14 + b,
        20,
        11
    )
    q(
        _G,
        A3,
        28 + L,
        14 + b,
        20,
        2
    )
    q(
        _G,
        A1,
        28 + L,
        23 + b,
        20,
        2
    )
    for ____, ____value in ipairs({{31, 7}, {38, 5}, {45, 8}}) do
        local x = ____value[1]
        local y = ____value[2]
        g(_G, A0, {{x - 3 + L, 15 + b}, {x + 3 + L, 15 + b}, {x + L, y + b}})
        q(
            _G,
            A3,
            x + L,
            y + 2 + b,
            1,
            4
        )
    end
    g(_G, A0, {{48 + L, 17 + b}, {48 + L, 23 + b}, {53 + L, 20 + b}})
    local ____a_A_94
    if a.A then
        ____a_A_94 = ({{-10, -6}, {0, -2}, {-6, 4}, {-2, 2}})[__IX(i)]
    else
        ____a_A_94 = {0, a.sw}
    end
    local fa = ____a_A_94
    c(
        _G,
        G0,
        10 + L,
        24 + b,
        2 + L + fa[1],
        28 + b + fa[2],
        5,
        4
    )
    rr(
        _G,
        G1,
        -5 + L + fa[1],
        23 + b + fa[2],
        10,
        10
    )
    q(
        _G,
        G2,
        -4 + L + fa[1],
        24 + b + fa[2],
        7,
        2
    )
    do
        local k = 0
        while k < 3 do
            q(
                _G,
                G0,
                -5 + L + fa[1],
                26 + b + fa[2] + k * 2,
                2,
                1
            )
            k = k + 1
        end
    end
end
cap = function(____, p, col, x1, y1, x2, y2, r1, r2)
    local n = math.max(
        1,
        math.ceil(math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1)))
    )
    do
        local k = 0
        while k <= n do
            local t = k / n
            disc(
                _G,
                p,
                col,
                __ADD(x1, (x2 - x1) * t),
                __ADD(y1, (y2 - y1) * t),
                math.floor(__ADD(r1, (r2 - r1) * t) + 0.5)
            )
            k = k + 1
        end
    end
end
function drBoss(self, p, f, m, i)
    local R = MR(_G, p, 67)
    local q = R.q
    local d = R.d
    local l = R.l
    local g = R.g
    local c = R.c
    local rr = R.rr
    local W = m == "walk"
    local A = m == "atk"
    local ____W_96
    if W then
        ____W_96 = ({1, 0, 1, 0})[__IX(i)]
    else
        local ____temp_95
        if m == "idle" then
            ____temp_95 = ({0, 1, 2, 1})[__IX(i)]
        else
            ____temp_95 = ({-2, 3, 4, 1})[__IX(i)]
        end
        ____W_96 = ____temp_95
    end
    local b = ____W_96
    local ____W_97
    if W then
        ____W_97 = ({1, 0, -1, 0})[__IX(i)]
    else
        ____W_97 = 0
    end
    local sw = ____W_97
    local ____W_98
    if W then
        ____W_98 = ({-6, 0, 6, 0})[__IX(i)]
    else
        ____W_98 = 0
    end
    local fl = ____W_98
    local ____W_99
    if W then
        ____W_99 = ({6, 0, -6, 0})[__IX(i)]
    else
        ____W_99 = 0
    end
    local bl = ____W_99
    local ____W_100
    if W then
        ____W_100 = ({0, 4, 0, 0})[__IX(i)]
    else
        ____W_100 = 0
    end
    local lf = ____W_100
    local ____W_101
    if W then
        ____W_101 = ({0, 0, 0, 4})[__IX(i)]
    else
        ____W_101 = 0
    end
    local lb = ____W_101
    local G0 = "#34472a"
    local G1 = "#557040"
    local G2 = "#76925c"
    local G3 = "#9ab47e"
    local BN = "#e6dcc6"
    local BN0 = "#a89c84"
    local TU0 = "#7a2a22"
    local TU = "#b44a3c"
    local TU2 = "#dc8470"
    local PA0 = "#2e3238"
    local PA = "#4a5058"
    local PA2 = "#666c76"
    local SH = "#cfc4b2"
    local SH0 = "#8a3a30"
    local function leg(____, x, off, lift, c0, c1)
        local hip = 98 + b
        local knee = 118 - lift * 0.5
        local foot = 140 - lift
        c(
            _G,
            c0,
            x,
            hip,
            __ADD(x, off * 0.5),
            knee,
            14,
            11
        )
        c(
            _G,
            c1,
            __ADD(x, 4),
            hip,
            __ADD(
                __ADD(x, off * 0.5),
                4
            ),
            knee,
            4,
            3
        )
        c(
            _G,
            c0,
            __ADD(x, off * 0.5),
            knee,
            __ADD(x, off),
            foot - 12,
            11,
            12
        )
        do
            local k = 0
            while k < 5 do
                q(
                    _G,
                    c0,
                    __ADD(x, off) - 12 + k * 5,
                    foot - 13,
                    3,
                    3 + __MOD(k, 2) * 3
                )
                k = k + 1
            end
        end
        for ____, ____value in ipairs({{-6, 6}, {2, 10}, {-2, 16}}) do
            local dx = ____value[1]
            local dy = ____value[2]
            q(
                _G,
                PA0,
                __ADD(
                    __ADD(x, off * 0.5),
                    dx
                ),
                knee + dy - 14,
                4,
                3
            )
        end
        c(
            _G,
            G0,
            __ADD(
                __ADD(x, off),
                8
            ),
            foot - 6,
            __ADD(x, off) - 8,
            foot - 6,
            7,
            6
        )
        c(
            _G,
            G1,
            __ADD(
                __ADD(x, off),
                7
            ),
            foot - 8,
            __ADD(x, off) - 7,
            foot - 8,
            3,
            3
        )
        do
            local k = 0
            while k < 4 do
                q(
                    _G,
                    BN,
                    __ADD(x, off) - 12 + k * 4,
                    foot - 2,
                    2,
                    2
                )
                k = k + 1
            end
        end
    end
    local function arm(____, sx, sy, a1, a2, front)
        local ex = __ADD(
            sx,
            math.cos(a1 * D2R) * 28
        )
        local ey = __ADD(
            sy,
            math.sin(a1 * D2R) * 28
        )
        local hx = __ADD(
            ex,
            math.cos(a2 * D2R) * 26
        )
        local hy = __ADD(
            ey,
            math.sin(a2 * D2R) * 26
        )
        c(
            _G,
            G0,
            sx,
            sy,
            ex,
            ey,
            15,
            11
        )
        c(
            _G,
            __T(front) and G1 or G0,
            __ADD(sx, 1),
            sy - 1,
            __ADD(ex, 1),
            ey - 1,
            12,
            9
        )
        if __T(front) then
            c(
                _G,
                G2,
                sx - 3,
                sy - 3,
                ex - 3,
                ey - 2,
                4,
                3
            )
        end
        d(
            _G,
            __T(front) and G2 or G1,
            ex,
            ey,
            8
        )
        c(
            _G,
            G0,
            ex,
            ey,
            hx,
            hy,
            11,
            11
        )
        c(
            _G,
            __T(front) and G1 or G0,
            __ADD(ex, 1),
            ey - 1,
            __ADD(hx, 1),
            hy - 1,
            9,
            8
        )
        if __T(front) then
            c(
                _G,
                G2,
                ex - 2,
                ey - 2,
                hx - 2,
                hy - 3,
                3,
                2
            )
        end
        d(
            _G,
            G0,
            hx,
            hy,
            12
        )
        d(
            _G,
            __T(front) and G1 or G0,
            __ADD(hx, 1),
            hy - 1,
            10
        )
        if __T(front) then
            d(
                _G,
                G2,
                hx - 2,
                hy - 4,
                5
            )
        end
        local ux = math.cos(a2 * D2R)
        local uy = math.sin(a2 * D2R)
        do
            local k = -1
            while k <= 1 do
                local fx = __ADD(hx, ux * 10) - uy * k * 6
                local fy = __ADD(
                    __ADD(hy, uy * 10),
                    ux * k * 6
                )
                q(
                    _G,
                    BN0,
                    fx - 1,
                    fy - 1,
                    3,
                    4
                )
                q(
                    _G,
                    BN,
                    fx - 1,
                    fy - 1,
                    1,
                    3
                )
                k = k + 1
            end
        end
    end
    local ____A_103
    if A then
        ____A_103 = ({{-70, -50}, {100, 95}, {100, 100}, {95, 95}})[__IX(i)]
    else
        local ____W_102
        if W then
            ____W_102 = {86 + sw * 12, 92 + sw * 12}
        else
            ____W_102 = {88 + b, 94}
        end
        ____A_103 = ____W_102
    end
    local BA = ____A_103
    arm(
        _G,
        104,
        46 + b,
        BA[1],
        BA[2],
        false
    )
    leg(
        _G,
        88,
        bl,
        lb,
        PA0,
        PA
    )
    do
        local y = 24
        while y <= 100 do
            local t = (y - 24) / 76
            local ____temp_104
            if y < 38 then
                ____temp_104 = 20 + math.sqrt((y - 24) / 14) * 16
            else
                ____temp_104 = 36 - t * 12
            end
            local w = math.floor(____temp_104 + 0.5)
            local cx = math.floor(74 - (100 - y) * 0.06 + 0.5)
            q(
                _G,
                G1,
                cx - w,
                y + b,
                w * 2,
                1
            )
            q(
                _G,
                G0,
                cx + w - 10,
                y + b,
                10,
                1
            )
            if y < 84 then
                q(
                    _G,
                    G2,
                    cx - w + 4,
                    y + b,
                    math.floor(w * 0.6 + 0.5),
                    1
                )
            end
            y = y + 1
        end
    end
    l(
        _G,
        G0,
        62,
        44 + b,
        58,
        78 + b,
        1
    )
    l(
        _G,
        G0,
        52,
        54 + b,
        72,
        56 + b,
        1
    )
    l(
        _G,
        G3,
        48,
        34 + b,
        66,
        38 + b,
        1
    )
    l(
        _G,
        G0,
        74,
        66 + b,
        74,
        84 + b,
        1
    )
    for ____, y in ipairs({68, 76}) do
        l(
            _G,
            G0,
            60,
            y + b,
            72,
            y + b,
            1
        )
    end
    do
        local y = 80
        while y <= 97 do
            local w = math.floor(27 - (y - 80) * 0.2 + 0.5)
            q(
                _G,
                SH,
                73 - w,
                y + b,
                w * 2,
                1
            )
            y = y + 1
        end
    end
    do
        local x = 48
        while x <= 98 do
            q(
                _G,
                SH0,
                x,
                80 + b,
                2,
                17
            )
            x = x + 4
        end
    end
    do
        local x = 48
        while x <= 96 do
            q(
                _G,
                G1,
                x,
                79 + b,
                3,
                2 + __MOD(x / 6, 2) * 3
            )
            x = x + 6
        end
    end
    q(
        _G,
        BN0,
        64,
        82 + b,
        12,
        1
    )
    q(
        _G,
        BN0,
        64,
        85 + b,
        12,
        1
    )
    q(
        _G,
        BN0,
        64,
        88 + b,
        12,
        1
    )
    q(
        _G,
        "#2a1a0c",
        44,
        96 + b,
        60,
        6
    )
    q(
        _G,
        "#5e3e20",
        45,
        97 + b,
        58,
        3
    )
    rr(
        _G,
        "#2a1a0c",
        68,
        95 + b,
        12,
        8
    )
    q(
        _G,
        "#8a9098",
        69,
        96 + b,
        10,
        6
    )
    q(
        _G,
        "#2a1a0c",
        71,
        98 + b,
        6,
        2
    )
    do
        local k = 0
        while k < 6 do
            local bx = 62 + k * 8
            local by = math.floor(30 - math.sin((k + 1) / 8 * math.pi) * 8 + 0.5) + b
            local h = 16 + __MOD(k, 3) * 6 + (k > 1 and k < 5 and 6 or 0)
            g(_G, "#7a6e5a", {{bx - 5, by + 6}, {bx + 5, by + 6}, {bx + 1, by - h}})
            g(_G, BN, {{bx - 3, by + 5}, {bx + 2, by + 5}, {bx + 1, by - h + 3}})
            q(
                _G,
                "#fff8e8",
                bx,
                by - h + 5,
                1,
                4
            )
            k = k + 1
        end
    end
    d(
        _G,
        TU0,
        104,
        48 + b,
        22
    )
    d(
        _G,
        TU,
        103,
        47 + b,
        20
    )
    for ____, ____value in ipairs({
        {94, 36, 7},
        {110, 36, 6},
        {100, 52, 8},
        {114, 48, 6},
        {92, 48, 5},
        {106, 62, 6},
        {116, 60, 4}
    }) do
        local x = ____value[1]
        local y = ____value[2]
        local r = ____value[3]
        d(
            _G,
            TU0,
            x,
            y + b,
            r
        )
        d(
            _G,
            TU2,
            x - 1,
            y - 1 + b,
            r - 2
        )
        q(
            _G,
            "#f0a890",
            x - 2,
            y - r + 2 + b,
            2,
            1
        )
    end
    do
        local k = 0
        while k < 7 do
            local x = 94 + k * 4
            l(
                _G,
                TU0,
                x,
                66 + b,
                x + (__T(__MOD(k, 2)) and 2 or -2),
                92 + b + __MOD(k, 3) * 3,
                1
            )
            k = k + 1
        end
    end
    leg(
        _G,
        58,
        fl,
        lf,
        PA,
        PA2
    )
    local ____A_105
    if A then
        ____A_105 = ({0, -4, -4, -2})[__IX(i)]
    else
        ____A_105 = 0
    end
    local hx = 18 + ____A_105
    local ____temp_107 = 10 + b
    local ____A_106
    if A then
        ____A_106 = ({-2, 2, 3, 1})[__IX(i)]
    else
        ____A_106 = 0
    end
    local hy = ____temp_107 + ____A_106
    do
        local y = 0
        while y < 36 do
            local ____temp_109
            if y < 7 then
                ____temp_109 = 7 - y
            else
                local ____temp_108
                if y > 29 then
                    ____temp_108 = y - 29
                else
                    ____temp_108 = 0
                end
                ____temp_109 = ____temp_108
            end
            local k = ____temp_109
            local o = math.floor(k * k / 7 + 0.5)
            q(
                _G,
                G0,
                hx + o,
                hy + y,
                40 - o * 2,
                1
            )
            if y > 0 and y < 35 then
                q(
                    _G,
                    G1,
                    hx + o + 1,
                    hy + y,
                    38 - o * 2,
                    1
                )
            end
            y = y + 1
        end
    end
    q(
        _G,
        G2,
        hx + 4,
        hy + 2,
        28,
        6
    )
    q(
        _G,
        G3,
        hx + 10,
        hy + 2,
        12,
        2
    )
    q(
        _G,
        G0,
        hx + 30,
        hy + 6,
        9,
        26
    )
    q(
        _G,
        G0,
        hx + 2,
        hy + 10,
        30,
        4
    )
    do
        local k = 0
        while k < 6 do
            q(
                _G,
                G0,
                hx + 4 + k * 5,
                hy + 4 + __MOD(k, 2),
                2,
                2
            )
            k = k + 1
        end
    end
    q(
        _G,
        "#140a06",
        hx + 4,
        hy + 13,
        11,
        9
    )
    q(
        _G,
        "#ff3a3a",
        hx + 6,
        hy + 14,
        7,
        6
    )
    q(
        _G,
        A and "#ffffff" or "#ffd0c0",
        hx + 7,
        hy + 15,
        3,
        2
    )
    q(
        _G,
        "#ff8a7a",
        hx + 3,
        hy + 12,
        13,
        1
    )
    q(
        _G,
        "#140a06",
        hx + 20,
        hy + 14,
        7,
        6
    )
    q(
        _G,
        "#c02a2a",
        hx + 21,
        hy + 15,
        4,
        3
    )
    local op = A and (i == 1 or i == 2) and 4 or 0
    q(
        _G,
        G0,
        hx + 3,
        hy + 24,
        28,
        10 + op
    )
    q(
        _G,
        "#2a0606",
        hx + 4,
        hy + 26,
        25,
        6 + op
    )
    do
        local k = 0
        while k < 7 do
            q(
                _G,
                BN,
                hx + 5 + k * 3.5,
                hy + 26,
                2,
                3 + __MOD(k, 2)
            )
            q(
                _G,
                BN,
                hx + 6 + k * 3.5,
                hy + 29 + op,
                2,
                3
            )
            k = k + 1
        end
    end
    local ____A_111
    if A then
        ____A_111 = ({{-120, -100}, {-170, 170}, {150, 120}, {110, 100}})[__IX(i)]
    else
        local ____W_110
        if W then
            ____W_110 = {92 - sw * 12, 88 - sw * 12}
        else
            ____W_110 = {92 + b, 88}
        end
        ____A_111 = ____W_110
    end
    local FA = ____A_111
    arm(
        _G,
        58,
        46 + b,
        FA[1],
        FA[2],
        true
    )
end
IDLE_P = __TS__ArrayMap(
    {0, 0, 1, 1},
    function(____, b) return {
        fb = -1,
        ff = 1,
        lb = 0,
        lf = 0,
        bob = b,
        sw = 0
    } end
)
WALK_P = {{
    fb = -3,
    ff = 3,
    lb = 0,
    lf = 0,
    bob = 0,
    sw = 1
}, {
    fb = 0,
    ff = 0,
    lb = 2,
    lf = 0,
    bob = -1,
    sw = 0
}, {
    fb = 3,
    ff = -3,
    lb = 0,
    lf = 0,
    bob = 0,
    sw = -1
}, {
    fb = 0,
    ff = 0,
    lb = 0,
    lf = 2,
    bob = -1,
    sw = 0
}}
CHEER_P = __TS__ArrayMap(
    {0, -1, -2, -1},
    function(____, b) return {
        fb = -1,
        ff = 1,
        lb = 0,
        lf = 0,
        bob = b,
        sw = 0
    } end
)
ATK_P = {
    fb = -2,
    ff = 2,
    lb = 0,
    lf = 0,
    bob = 0,
    sw = 0
}
function frames(self, w, h, ox, oy, ax, ay, draw, walk, walkMode, opt)
    if walk == nil then
        walk = WALK_P
    end
    if walkMode == nil then
        walkMode = "walk"
    end
    local function F(____, f, m, i)
        local c = mk(
            _G,
            w,
            h,
            ox,
            oy,
            function(____, p) return draw(
                _G,
                p,
                f,
                m,
                i
            ) end
        )
        if __T(opt) and __T(opt.hi) then
            local R = opt.hi
            local c0 = c
            c = hiOf(_G, c, R)
            PF_free(c0)
            if __T(opt.hd) then
                local x = c:getContext("2d")
                opt:hd(
                    function(____, col, X, Y, Wd, Ht)
                        if Wd == nil then
                            Wd = 1
                        end
                        if Ht == nil then
                            Ht = 1
                        end
                        x.fillStyle = col
                        x:fillRect(
                            math.floor(__ADD(X, ox) * R + 0.5),
                            math.floor(__ADD(Y, oy) * R + 0.5),
                            math.max(
                                1,
                                math.floor(Wd * R + 0.5)
                            ),
                            math.max(
                                1,
                                math.floor(Ht * R + 0.5)
                            )
                        )
                    end,
                    f,
                    m,
                    i
                )
            end
        end
        local o = {
            c = c,
            w = whiteOf(_G, c)
        }
        if __T(opt) and __T(opt.mg) then
            o.g = tint(_G, c, "#8dff52")
        end
        return o
    end
    local ____ax_113 = ax
    local ____ay_114 = ay
    local ____TS__ArrayMap_result_115 = __TS__ArrayMap(
        IDLE_P,
        function(____, f, i) return F(_G, f, "idle", i) end
    )
    local ____TS__ArrayMap_result_116 = __TS__ArrayMap(
        walk,
        function(____, f, i) return F(_G, f, walkMode, i) end
    )
    local ____TS__ArrayMap_result_117 = __TS__ArrayMap(
        {0, 1, 2, 3},
        function(____, i) return F(_G, ATK_P, "atk", i) end
    )
    local ____temp_112
    if __T(opt) and __T(opt.ch) then
        ____temp_112 = __TS__ArrayMap(
            CHEER_P,
            function(____, f, i) return F(_G, f, "cheer", i) end
        )
    else
        ____temp_112 = NULL
    end
    return {
        ax = ____ax_113,
        ay = ____ay_114,
        idle = ____TS__ArrayMap_result_115,
        walk = ____TS__ArrayMap_result_116,
        atk = ____TS__ArrayMap_result_117,
        cheer = ____temp_112
    }
end
SPR = NULL
KEEP_SPR = {
    rat = 1,
    runner = 1,
    crawler = 1,
    beetle = 1,
    spitter = 1,
    brute = 1,
    king = 1,
    crow = 1,
    chick3 = 1,
    goose3 = 1,
    rabbit3 = 1,
    cow3 = 1,
    chick2 = 1,
    rabbit2 = 1,
    chick1 = 1,
    goose1 = 1,
    rabbit1 = 1,
    cow1 = 1
}
function sealSet(self, SP)
    for ____, fr in ipairs({"idle", "walk", "atk", "cheer"}) do
        if __T(SP[fr]) then
            for ____, f in __TS__Iterator(SP[fr]) do
                PF_seal(f.c)
                PF_seal(f.w)
                if __T(f.g) then
                    PF_seal(f.g)
                end
            end
        end
    end
end
function sprDone(self, k)
    if not __T(KEEP_SPR[__IX(k)]) then
        sealSet(
            _G,
            SPR[__IX(k)]
        )
    end
end
function initSPR(self)
    SPR = {}
    SPR.chick1 = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drScav1,
        WALK_P,
        "walk",
        {ch = 1}
    )
    sprDone(_G, "chick1")
    SPR.chick2 = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drScav2,
        WALK_P,
        "walk",
        {ch = 1}
    )
    SPR.chick2.sc = 1.055
    sprDone(_G, "chick2")
    SPR.chick3 = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drScav3,
        WALK_P,
        "walk",
        {ch = 1}
    )
    sprDone(_G, "chick3")
    SPR.goose1 = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drShield1,
        WALK_P,
        "walk",
        {ch = 1}
    )
    sprDone(_G, "goose1")
    SPR.goose2 = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drShield2,
        WALK_P,
        "walk",
        {ch = 1}
    )
    sprDone(_G, "goose2")
    SPR.goose3 = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drShield3,
        WALK_P,
        "walk",
        {ch = 1}
    )
    sprDone(_G, "goose3")
    SPR.rabbit1 = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drGun1,
        WALK_P,
        "walk",
        {ch = 1}
    )
    sprDone(_G, "rabbit1")
    SPR.rabbit2 = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drGun2,
        WALK_P,
        "walk",
        {ch = 1}
    )
    sprDone(_G, "rabbit2")
    SPR.rabbit3 = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drGun3,
        WALK_P,
        "walk",
        {ch = 1}
    )
    sprDone(_G, "rabbit3")
    SPR.cow1 = frames(
        _G,
        72,
        52,
        6,
        6,
        31,
        49,
        drCar1,
        WALK_P,
        "walk",
        {hi = 2}
    )
    sprDone(_G, "cow1")
    SPR.cow2 = frames(
        _G,
        72,
        52,
        6,
        6,
        33,
        49,
        drCar2,
        WALK_P,
        "walk",
        {hi = 2}
    )
    sprDone(_G, "cow2")
    SPR.cow3 = frames(
        _G,
        98,
        62,
        6,
        12,
        36,
        57,
        drCar3,
        WALK_P,
        "walk",
        {hi = 2}
    )
    sprDone(_G, "cow3")
    SPR.rat = frames(
        _G,
        58,
        62,
        6,
        8,
        30,
        58,
        drZomb,
        WALK_P,
        "walk",
        {mg = 1}
    )
    sprDone(_G, "rat")
    SPR.beetle = frames(
        _G,
        74,
        68,
        10,
        10,
        38,
        62,
        drBloat,
        WALK_P,
        "walk",
        {hi = 2, mg = 1}
    )
    sprDone(_G, "beetle")
    SPR.crow = frames(
        _G,
        70,
        56,
        10,
        12,
        34,
        46,
        drVult,
        IDLE_P,
        "idle",
        {mg = 1}
    )
    sprDone(_G, "crow")
    SPR.king = frames(
        _G,
        170,
        176,
        12,
        22,
        79,
        162,
        drBoss,
        WALK_P,
        "walk",
        {hi = 2}
    )
    sprDone(_G, "king")
    SPR.runner = frames(
        _G,
        58,
        62,
        6,
        8,
        30,
        58,
        drRunner,
        WALK_P,
        "walk",
        {mg = 1}
    )
    sprDone(_G, "runner")
    SPR.crawler = frames(
        _G,
        64,
        48,
        8,
        8,
        34,
        42,
        drCrawl,
        WALK_P,
        "walk",
        {mg = 1}
    )
    sprDone(_G, "crawler")
    SPR.spitter = frames(
        _G,
        58,
        64,
        8,
        8,
        30,
        60,
        drSpit,
        WALK_P,
        "walk",
        {mg = 1}
    )
    sprDone(_G, "spitter")
    SPR.brute = frames(
        _G,
        74,
        72,
        10,
        14,
        34,
        66,
        drBrute,
        WALK_P,
        "walk",
        {hi = 2, mg = 1}
    )
    sprDone(_G, "brute")
end
TM = {0.85, 1.15, 1.9}
TS = {0.95, 1, 1.05}
MZ = __TS__ArrayMap(
    {{15.5, 12}, {13.5, 11.5}, {17.5, 20}},
    function(____, a) return {a[1] * SC, a[2] * SC} end
)
ANIM = {
    chick = {
        dur = 0.34,
        hit = 0.14,
        stride = 7.5,
        br = 3,
        sh = 10
    },
    goose = {
        dur = 0.42,
        hit = 0.18,
        stride = 7.5,
        br = 2.5,
        sh = 12
    },
    rabbit = {
        dur = 0.3,
        hit = 0.02,
        stride = 7.5,
        br = 3,
        sh = 10
    },
    cow = {
        dur = 0.45,
        hit = 0.18,
        stride = 9,
        br = 12,
        sh = 26
    },
    rat = {
        dur = 0.42,
        hit = 0.2,
        stride = 6,
        br = 2.5,
        sh = 10
    },
    beetle = {
        dur = 0.46,
        hit = 0.22,
        stride = 4.5,
        br = 3,
        sh = 22
    },
    crow = {
        dur = 0.36,
        hit = 0.14,
        stride = 1,
        br = 8,
        sh = 12,
        hover = true
    },
    king = {
        dur = 0.9,
        hit = 0.5,
        stride = 3.75,
        br = 2,
        sh = 46
    },
    runner = {
        dur = 0.3,
        hit = 0.12,
        stride = 9,
        br = 4,
        sh = 10
    },
    crawler = {
        dur = 0.4,
        hit = 0.2,
        stride = 5,
        br = 2,
        sh = 18
    },
    spitter = {
        dur = 0.6,
        hit = 0.32,
        stride = 6,
        br = 2.5,
        sh = 12
    },
    brute = {
        dur = 0.55,
        hit = 0.28,
        stride = 6,
        br = 2,
        sh = 24
    }
}
H_RUST = {"#4a2210", "#6a3218", "#8a4620", "#a85e2e"}
H_STEEL = {"#3a342e", "#5a524a", "#7a7066", "#9a9086"}
H_WOOD = {"#3a2414", "#5a3a20", "#7a5230", "#9a6c42"}
function hCorr(self, p, x, y, w, h, P)
    p(
        _G,
        P[2],
        x,
        y,
        w,
        h
    )
    do
        local k = 0
        while __LT(k, w) do
            p(
                _G,
                P[1],
                __ADD(x, k),
                y,
                1,
                h
            )
            p(
                _G,
                P[3],
                __ADD(
                    __ADD(x, k),
                    1
                ),
                y,
                1,
                h
            )
            k = k + 3
        end
    end
    p(
        _G,
        P[4],
        x,
        y,
        w,
        1
    )
end
function hPlank(self, p, x, y, w, h, P)
    do
        local k = 0
        while __LT(k, w) do
            p(
                _G,
                P[1 + __MOD(
                    __TRUNC(k / 4),
                    2
                ) + 1],
                __ADD(x, k),
                y,
                math.min(4, w - k),
                h
            )
            p(
                _G,
                P[1],
                __ADD(x, k),
                y,
                1,
                h
            )
            p(
                _G,
                "#b0a080",
                __ADD(
                    __ADD(x, k),
                    2
                ),
                __ADD(y, 1),
                1,
                1
            )
            p(
                _G,
                "#b0a080",
                __ADD(
                    __ADD(x, k),
                    2
                ),
                __ADD(y, h) - 2,
                1,
                1
            )
            k = k + 4
        end
    end
end
function hTire(self, p, cx, cy, r)
    disc(
        _G,
        p,
        "#14110e",
        cx,
        cy,
        r
    )
    disc(
        _G,
        p,
        "#2a2420",
        cx,
        cy,
        r - 1
    )
    disc(
        _G,
        p,
        "#3a342e",
        cx - 1,
        cy - 1,
        math.max(1, r - 3)
    )
    disc(
        _G,
        p,
        "#14110e",
        cx,
        cy,
        math.max(1, r - 3)
    )
end
function hDrum(self, p, x, y, h, c0, c1)
    p(
        _G,
        c0,
        x,
        y,
        8,
        h
    )
    p(
        _G,
        c1,
        __ADD(x, 1),
        y,
        2,
        h
    )
    p(
        _G,
        "#14110e",
        x,
        __ADD(y, 3),
        8,
        1
    )
    p(
        _G,
        "#14110e",
        x,
        __ADD(y, h) - 4,
        8,
        1
    )
    p(
        _G,
        c1,
        x,
        y,
        8,
        1
    )
end
function hSkull(self, p, x, y)
    p(
        _G,
        "#14161a",
        x,
        y,
        5,
        5
    )
    p(
        _G,
        "#e8c040",
        __ADD(x, 1),
        __ADD(y, 1),
        3,
        3
    )
    p(
        _G,
        "#14161a",
        __ADD(x, 2),
        __ADD(y, 1),
        1,
        2
    )
    p(
        _G,
        "#14161a",
        __ADD(x, 2),
        __ADD(y, 3),
        1,
        1
    )
end
function hFire(self, p, x, y, bl)
    p(
        _G,
        "#ff6a1a",
        x,
        __ADD(y, 2),
        5,
        3
    )
    local ____bl_118
    if __T(bl) then
        ____bl_118 = {{1, 0, 3, 3}, {0, 1, 1, 2}, {3, -1, 1, 2}}
    else
        ____bl_118 = {{0, -1, 4, 3}, {3, 0, 1, 2}, {1, -2, 1, 2}}
    end
    for ____, ____value in ipairs(____bl_118) do
        local a = ____value[1]
        local b2 = ____value[2]
        local c = ____value[3]
        local d = ____value[4]
        p(
            _G,
            "#ffb040",
            __ADD(x, a),
            __ADD(y, b2),
            c,
            d
        )
    end
    p(
        _G,
        "#fff0a0",
        __ADD(x, 2),
        __ADD(y, 2),
        1,
        1
    )
end
function hBrazier(self, p, x, y, bl)
    p(
        _G,
        "#454a52",
        __ADD(x, 3),
        __ADD(y, 3),
        1,
        10
    )
    p(
        _G,
        "#2a2e34",
        __ADD(x, 1),
        __ADD(y, 1),
        5,
        3
    )
    p(
        _G,
        "#6e747c",
        __ADD(x, 1),
        __ADD(y, 1),
        5,
        1
    )
    p(
        _G,
        __T(bl) and "#fff0a0" or "#e8a040",
        __ADD(x, 2),
        __ADD(y, 3),
        3,
        2
    )
    p(
        _G,
        "#2a2e34",
        __ADD(x, 1),
        __ADD(y, 12),
        5,
        1
    )
end
function hSpikes(self, p, x, y, n, dx, col)
    if col == nil then
        col = "#c8c8c0"
    end
    do
        local k = 0
        while __LT(k, n) do
            ln(
                _G,
                p,
                col,
                __ADD(x, k * dx),
                y,
                __ADD(
                    __ADD(x, k * dx),
                    1
                ),
                y - 4,
                1
            )
            k = k + 1
        end
    end
end
function hFlag(self, p, x, y, bl, c)
    p(
        _G,
        "#5a524a",
        x,
        y,
        1,
        16
    )
    local ____bl_119
    if __T(bl) then
        ____bl_119 = {{1, 0, 9, 3}, {1, 3, 7, 3}}
    else
        ____bl_119 = {{1, 0, 8, 3}, {1, 3, 9, 3}}
    end
    for ____, ____value in ipairs(____bl_119) do
        local a = ____value[1]
        local b2 = ____value[2]
        local cw = ____value[3]
        local d = ____value[4]
        p(
            _G,
            c,
            __ADD(x, a),
            __ADD(y, b2),
            cw,
            d
        )
    end
end
function hBags(self, p, x, y, w)
    do
        local i = 0
        while __LT(i, w) do
            p(
                _G,
                "#2e2618",
                __ADD(x, i),
                y,
                9,
                7
            )
            p(
                _G,
                "#8a7a5a",
                __ADD(
                    __ADD(x, i),
                    1
                ),
                __ADD(y, 1),
                7,
                5
            )
            p(
                _G,
                "#a8987a",
                __ADD(
                    __ADD(x, i),
                    2
                ),
                __ADD(y, 1),
                4,
                1
            )
            i = i + 9
        end
    end
end
function hutScrap(self, p, lv, bl, op)
    if __GE(lv, 3) then
        for ____, xx in ipairs({22, 34}) do
            p(
                _G,
                H_WOOD[1],
                xx,
                13,
                2,
                8
            )
        end
        hPlank(
            _G,
            p,
            17,
            7,
            24,
            6,
            H_WOOD
        )
        hSpikes(
            _G,
            p,
            17,
            7,
            8,
            3
        )
        hFlag(
            _G,
            p,
            41,
            -4,
            bl,
            "#c0602e"
        )
        hSkull(_G, p, 44, 2)
        ln(
            _G,
            p,
            "#6a5a3a",
            6,
            24,
            41,
            2,
            1
        )
        do
            local k = 0
            while k < 4 do
                p(
                    _G,
                    ({"#c0602e", "#e8c040", "#3e5468", "#9aa2aa"})[k + 1],
                    10 + k * 7,
                    20 - k * 4,
                    3,
                    3
                )
                k = k + 1
            end
        end
    end
    if __GE(lv, 2) then
        hCorr(
            _G,
            p,
            14,
            20,
            26,
            14,
            H_STEEL
        )
        p(
            _G,
            "#14110e",
            14,
            33,
            26,
            1
        )
        p(
            _G,
            "#3e5468",
            16,
            22,
            8,
            6
        )
        p(
            _G,
            "#56708a",
            16,
            22,
            8,
            1
        )
        do
            local x = 12
            while x < 44 do
                local y = 19 - math.floor((x - 12) * 4 / 32 + 0.5)
                p(
                    _G,
                    "#6a6058",
                    x,
                    y,
                    1,
                    3
                )
                p(
                    _G,
                    "#9a9086",
                    x,
                    y,
                    1,
                    1
                )
                x = x + 1
            end
        end
        p(
            _G,
            "#1a140e",
            28,
            24,
            8,
            5
        )
        p(
            _G,
            __T(bl) and "#ffb040" or "#d88030",
            29,
            25,
            6,
            3
        )
        p(
            _G,
            "#1a140e",
            32,
            25,
            1,
            3
        )
        for ____, x in ipairs({16, 37}) do
            p(
                _G,
                H_WOOD[2],
                x,
                33,
                2,
                4
            )
        end
        hDrum(
            _G,
            p,
            54,
            36,
            12,
            "#6a3218",
            "#a85e2e"
        )
        p(
            _G,
            H_WOOD[3],
            44,
            24,
            1,
            24
        )
        p(
            _G,
            H_WOOD[3],
            48,
            24,
            1,
            24
        )
        do
            local y = 26
            while y < 48 do
                p(
                    _G,
                    H_WOOD[3],
                    44,
                    y,
                    5,
                    1
                )
                y = y + 3
            end
        end
    end
    hCorr(
        _G,
        p,
        10,
        36,
        34,
        38,
        H_STEEL
    )
    p(
        _G,
        "#6a3218",
        12,
        62,
        8,
        8
    )
    p(
        _G,
        "#8a4620",
        30,
        40,
        6,
        5
    )
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                ({"#5a524a", "#3e5468", "#7a6e40", "#6a3218"})[k + 1],
                12 + k * 8,
                44 + __MOD(k, 2) * 10,
                7,
                8
            )
            k = k + 1
        end
    end
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                "#c8c8c0",
                13 + k * 8,
                45 + __MOD(k, 2) * 10,
                1,
                1
            )
            p(
                _G,
                "#c8c8c0",
                17 + k * 8,
                50 + __MOD(k, 2) * 10,
                1,
                1
            )
            k = k + 1
        end
    end
    do
        local x = 7
        while x < 47 do
            local y = 37 - math.floor((x - 7) * 5 / 40 + 0.5)
            p(
                _G,
                "#5a524a",
                x,
                y,
                1,
                4
            )
            p(
                _G,
                "#9a9086",
                x,
                y,
                1,
                1
            )
            p(
                _G,
                "#2a2420",
                x,
                y + 3,
                1,
                1
            )
            x = x + 1
        end
    end
    hTire(
        _G,
        p,
        16,
        33,
        3
    )
    hTire(
        _G,
        p,
        32,
        31,
        3
    )
    p(
        _G,
        "#3a342e",
        38,
        20,
        3,
        14
    )
    p(
        _G,
        "#5a524a",
        38,
        20,
        1,
        14
    )
    p(
        _G,
        "#1a140e",
        37,
        19,
        5,
        2
    )
    p(
        _G,
        __T(bl) and "#8a8076" or "#6a6058",
        36 + (__T(bl) and 1 or 0),
        13 - (__T(bl) and 2 or 0),
        5,
        4
    )
    p(
        _G,
        "#6a6058",
        38,
        9 - (__T(bl) and 1 or 0),
        3,
        3
    )
    local dx = 20
    if __T(op) then
        p(
            _G,
            "#1a0e08",
            dx,
            52,
            12,
            22
        )
        p(
            _G,
            "#d88030",
            dx + 1,
            64,
            10,
            10
        )
        p(
            _G,
            "#ffb040",
            dx + 3,
            68,
            6,
            6
        )
        p(
            _G,
            "#fff0a0",
            dx + 5,
            70,
            2,
            3
        )
    else
        p(
            _G,
            "#7a2a18",
            dx,
            52,
            12,
            22
        )
        p(
            _G,
            "#a84a2a",
            dx,
            52,
            1,
            22
        )
        p(
            _G,
            "#1e2a2e",
            dx + 2,
            54,
            8,
            7
        )
        ln(
            _G,
            p,
            "#6a8a8a",
            dx + 3,
            55,
            dx + 8,
            60,
            1
        )
        p(
            _G,
            "#c8c8c0",
            dx + 9,
            64,
            2,
            1
        )
        p(
            _G,
            "#4a1a0e",
            dx + 5,
            68,
            4,
            3
        )
    end
    p(
        _G,
        "#14110e",
        dx - 1,
        51,
        14,
        1
    )
    p(
        _G,
        "#1a140e",
        33,
        43,
        9,
        8
    )
    p(
        _G,
        __T(bl) and "#ffb040" or "#d88030",
        34,
        44,
        7,
        6
    )
    ln(
        _G,
        p,
        H_WOOD[3],
        33,
        43,
        42,
        51,
        2
    )
    ln(
        _G,
        p,
        H_WOOD[3],
        42,
        43,
        33,
        51,
        2
    )
    hPlank(
        _G,
        p,
        44,
        50,
        22,
        24,
        H_WOOD
    )
    poly(_G, p, "#6a5a3a", {{42, 47}, {68, 51}, {68, 54}, {42, 50}})
    p(
        _G,
        "#8a7a52",
        42,
        47,
        26,
        1
    )
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                "#4a3e28",
                46 + k * 6,
                49 + k,
                2,
                2
            )
            k = k + 1
        end
    end
    p(
        _G,
        "#5a524a",
        66,
        51,
        1,
        23
    )
    p(
        _G,
        "#3a342e",
        58,
        54,
        1,
        4
    )
    p(
        _G,
        __T(bl) and "#ffd070" or "#c88a2a",
        57,
        58,
        3,
        3
    )
    hTire(
        _G,
        p,
        4,
        70,
        4
    )
    hTire(
        _G,
        p,
        5,
        63,
        4
    )
    ln(
        _G,
        p,
        "#7a7066",
        0,
        74,
        10,
        58,
        2
    )
    p(
        _G,
        "#a85e2e",
        2,
        55,
        4,
        3
    )
    p(
        _G,
        "#e8c040",
        12,
        40,
        6,
        2
    )
    p(
        _G,
        "#14161a",
        14,
        40,
        2,
        2
    )
    if __GE(lv, 3) then
        hBrazier(
            _G,
            p,
            0,
            38,
            bl
        )
        hBrazier(
            _G,
            p,
            66,
            36,
            bl
        )
        p(
            _G,
            "#9a9086",
            10,
            59,
            34,
            3
        )
        p(
            _G,
            "#c8c8c0",
            10,
            59,
            34,
            1
        )
        do
            local x = 12
            while x < 44 do
                p(
                    _G,
                    "#3a342e",
                    x,
                    60,
                    1,
                    1
                )
                x = x + 6
            end
        end
    end
end
function hutBunker(self, p, lv, bl, op)
    local CT = {"#4a3a2a", "#6a5a44", "#857258", "#a08c6e"}
    local CB = {"#1e2a36", "#2e3e4e", "#3e5468", "#56708a"}
    if __GE(lv, 3) then
        do
            local k = 0
            while k < 4 do
                p(
                    _G,
                    "#14110e",
                    54,
                    6 + k * 5,
                    16,
                    5
                )
                p(
                    _G,
                    "#2a2420",
                    55,
                    7 + k * 5,
                    14,
                    3
                )
                p(
                    _G,
                    "#3e3832",
                    56,
                    7 + k * 5,
                    12,
                    1
                )
                k = k + 1
            end
        end
        hBrazier(
            _G,
            p,
            59,
            -8,
            bl
        )
        p(
            _G,
            "#9aa2aa",
            8,
            0,
            1,
            24
        )
        p(
            _G,
            __T(bl) and "#ff3a3a" or "#5a1a1a",
            7,
            -1,
            3,
            2
        )
        ln(
            _G,
            p,
            "#6e747c",
            5,
            6,
            12,
            6,
            1
        )
        ln(
            _G,
            p,
            "#6e747c",
            6,
            10,
            11,
            10,
            1
        )
        hSpikes(
            _G,
            p,
            14,
            24,
            10,
            4
        )
    end
    if __GE(lv, 2) then
        hCorr(
            _G,
            p,
            12,
            24,
            44,
            22,
            CB
        )
        p(
            _G,
            CB[1],
            12,
            44,
            44,
            2
        )
        for ____, x in ipairs({18, 30, 42}) do
            p(
                _G,
                "#0e1014",
                x,
                30,
                7,
                2
            )
        end
        p(
            _G,
            "#e8c040",
            36,
            35,
            12,
            5
        )
        p(
            _G,
            "#14161a",
            38,
            36,
            2,
            3
        )
        p(
            _G,
            "#14161a",
            42,
            36,
            3,
            1
        )
        p(
            _G,
            "#14161a",
            43,
            37,
            1,
            2
        )
        p(
            _G,
            H_WOOD[3],
            58,
            26,
            1,
            22
        )
        p(
            _G,
            H_WOOD[3],
            62,
            26,
            1,
            22
        )
        do
            local y = 28
            while y < 48 do
                p(
                    _G,
                    H_WOOD[3],
                    58,
                    y,
                    5,
                    1
                )
                y = y + 3
            end
        end
        hTire(
            _G,
            p,
            18,
            21,
            3
        )
        hTire(
            _G,
            p,
            26,
            21,
            3
        )
        hTire(
            _G,
            p,
            22,
            17,
            3
        )
    end
    hCorr(
        _G,
        p,
        2,
        46,
        62,
        28,
        CT
    )
    p(
        _G,
        CT[1],
        2,
        72,
        62,
        2
    )
    p(
        _G,
        CT[4],
        2,
        46,
        62,
        1
    )
    do
        local k = 0
        while k < 5 do
            p(
                _G,
                "#5a2a14",
                6 + k * 12,
                52 + __MOD(k, 2) * 8,
                4,
                3
            )
            k = k + 1
        end
    end
    local dx = 44
    if __T(op) then
        p(
            _G,
            "#0e0a08",
            dx,
            50,
            18,
            24
        )
        p(
            _G,
            "#d88030",
            dx + 2,
            66,
            14,
            8
        )
        p(
            _G,
            "#0a0c0e",
            dx + 7,
            56,
            4,
            14
        )
    else
        p(
            _G,
            CT[2],
            dx,
            50,
            18,
            24
        )
        p(
            _G,
            "#14110e",
            dx + 9,
            50,
            1,
            24
        )
        for ____, x in ipairs({dx + 3, dx + 6, dx + 12, dx + 15}) do
            p(
                _G,
                CT[1],
                x,
                50,
                1,
                24
            )
        end
        p(
            _G,
            "#c8c8c0",
            dx + 7,
            58,
            1,
            8
        )
        p(
            _G,
            "#c8c8c0",
            dx + 11,
            58,
            1,
            8
        )
        p(
            _G,
            "#8a8076",
            dx + 5,
            61,
            10,
            1
        )
    end
    p(
        _G,
        "#14110e",
        dx - 1,
        49,
        20,
        1
    )
    for ____, sx in ipairs({5, 18, 31}) do
        p(
            _G,
            "#14110e",
            sx - 1,
            51,
            11,
            15
        )
        p(
            _G,
            "#56616e",
            sx,
            52,
            9,
            13
        )
        p(
            _G,
            "#7a8794",
            sx,
            52,
            1,
            13
        )
        p(
            _G,
            "#8fb8c8",
            sx + 2,
            53,
            5,
            4
        )
        p(
            _G,
            "#d0fcff",
            sx + 3,
            53,
            1,
            2
        )
        do
            local k = 0
            while k < 4 do
                p(
                    _G,
                    "#e8c040",
                    sx + 1,
                    60 + k,
                    7,
                    1
                )
                p(
                    _G,
                    "#14161a",
                    sx + 1,
                    61 + k,
                    7,
                    1
                )
                k = k + 2
            end
        end
    end
    p(
        _G,
        "#14161a",
        2,
        47,
        62,
        3
    )
    do
        local x = 4
        while x < 62 do
            p(
                _G,
                __T(bl) and "#46e0e8" or "#2a9aa4",
                x,
                48,
                5,
                2
            )
            x = x + 8
        end
    end
    p(
        _G,
        "#14161a",
        dx - 3,
        52,
        2,
        20
    )
    p(
        _G,
        __T(op) and "#8ef04a" or "#46e0e8",
        dx - 3,
        54,
        2,
        4
    )
    p(
        _G,
        __T(op) and "#8ef04a" or "#46e0e8",
        dx - 3,
        62,
        2,
        4
    )
    if lv == 1 then
        p(
            _G,
            "#2a2e34",
            26,
            38,
            3,
            9
        )
        p(
            _G,
            "#14161a",
            24,
            36,
            7,
            3
        )
        p(
            _G,
            __T(bl) and "#b8fbff" or "#46e0e8",
            26,
            33,
            3,
            3
        )
    else
        local gy = __GE(lv, 3) and 8 or 16
        local gx = __GE(lv, 3) and 26 or 30
        p(
            _G,
            "#14161a",
            gx - 6,
            gy + 10,
            16,
            4
        )
        p(
            _G,
            "#3a4048",
            gx - 5,
            gy + 10,
            14,
            2
        )
        disc(
            _G,
            p,
            "#14161a",
            gx + 2,
            gy + 6,
            6
        )
        disc(
            _G,
            p,
            "#1e6a74",
            gx + 2,
            gy + 6,
            5
        )
        disc(
            _G,
            p,
            __T(bl) and "#46e0e8" or "#2a9aa4",
            gx + 2,
            gy + 5,
            3
        )
        p(
            _G,
            "#d8ffff",
            gx,
            gy + 3,
            2,
            2
        )
        if __GE(lv, 3) then
            p(
                _G,
                "#14161a",
                gx + 1,
                gy + 14,
                2,
                10
            )
            p(
                _G,
                "#14161a",
                gx - 9,
                gy + 4,
                4,
                4
            )
            p(
                _G,
                "#14161a",
                gx + 9,
                gy + 4,
                4,
                4
            )
            p(
                _G,
                __T(bl) and "#b8fbff" or "#46e0e8",
                gx - 8,
                gy + 5,
                2,
                2
            )
            p(
                _G,
                __T(bl) and "#46e0e8" or "#b8fbff",
                gx + 10,
                gy + 5,
                2,
                2
            )
        end
    end
    hBags(
        _G,
        p,
        -1,
        68,
        44
    )
end
function hutTent(self, p, lv, bl, op)
    if __GE(lv, 2) then
        local ty = __GE(lv, 3) and 14 or 26
        ln(
            _G,
            p,
            H_WOOD[1],
            48,
            75,
            50,
            ty + 4,
            2
        )
        ln(
            _G,
            p,
            H_WOOD[1],
            70,
            75,
            68,
            ty + 4,
            2
        )
        do
            local y = ty + 10
            while y < 72 do
                ln(
                    _G,
                    p,
                    H_WOOD[2],
                    49,
                    y,
                    69,
                    y + 8,
                    1
                )
                ln(
                    _G,
                    p,
                    H_WOOD[2],
                    69,
                    y,
                    49,
                    y + 8,
                    1
                )
                p(
                    _G,
                    H_WOOD[2],
                    49,
                    y,
                    20,
                    1
                )
                y = y + 10
            end
        end
        p(
            _G,
            H_WOOD[3],
            56,
            ty + 4,
            1,
            70 - ty
        )
        p(
            _G,
            H_WOOD[3],
            60,
            ty + 4,
            1,
            70 - ty
        )
        do
            local y = ty + 6
            while y < 74 do
                p(
                    _G,
                    H_WOOD[3],
                    56,
                    y,
                    5,
                    1
                )
                y = y + 3
            end
        end
        hPlank(
            _G,
            p,
            45,
            ty,
            28,
            5,
            H_WOOD
        )
        hCorr(
            _G,
            p,
            46,
            ty - 8,
            26,
            8,
            H_STEEL
        )
        p(
            _G,
            "#0e1014",
            50,
            ty - 5,
            7,
            2
        )
        p(
            _G,
            "#0e1014",
            62,
            ty - 5,
            6,
            2
        )
        ln(
            _G,
            p,
            "#2a2622",
            56,
            ty - 4,
            68,
            ty - 7,
            1
        )
        hBags(
            _G,
            p,
            45,
            ty - 3,
            28
        )
        if __GE(lv, 3) then
            poly(_G, p, "#7a7066", {{43, ty - 8}, {59, ty - 19}, {75, ty - 8}})
            p(
                _G,
                "#9a9086",
                43,
                ty - 9,
                32,
                1
            )
            do
                local k = 0
                while k < 5 do
                    p(
                        _G,
                        "#5a524a",
                        47 + k * 6,
                        ty - 12 + math.abs(2 - k),
                        1,
                        3
                    )
                    k = k + 1
                end
            end
            p(
                _G,
                "#3a342e",
                58,
                ty - 23,
                1,
                5
            )
            p(
                _G,
                __T(bl) and "#ffd070" or "#c88a2a",
                57,
                ty - 25,
                3,
                3
            )
            hFlag(
                _G,
                p,
                73,
                ty - 27,
                bl,
                "#4f8f34"
            )
        end
    end
    hPlank(
        _G,
        p,
        4,
        46,
        40,
        28,
        H_WOOD
    )
    poly(_G, p, "#4a423a", {{0, 49}, {24, 32}, {48, 49}})
    poly(_G, p, "#7a7066", {{2, 48}, {24, 34}, {24, 37}, {5, 49}})
    p(
        _G,
        "#9a9086",
        0,
        49,
        48,
        1
    )
    do
        local x = 6
        while x < 44 do
            local y = 49 - math.floor((24 - math.abs(24 - x)) * 17 / 24 + 0.5)
            p(
                _G,
                "#3a342e",
                x,
                y,
                1,
                49 - y
            )
            x = x + 6
        end
    end
    if __GE(lv, 3) then
        do
            local k = 0
            while k < 34 do
                local xx = 4 + __MOD(k * 37, 40)
                local top = 34 + math.abs(24 - xx) * 15 / 24
                local yy = top + __MOD(
                    k * 7,
                    math.max(
                        1,
                        __TRUNC(47 - top)
                    )
                )
                p(
                    _G,
                    __T(__MOD(k, 2)) and "#4a5a2a" or "#6a7a3a",
                    xx,
                    yy,
                    2,
                    1
                )
                k = k + 1
            end
        end
        ln(
            _G,
            p,
            "#6a5a3a",
            34,
            40,
            50,
            20,
            1
        )
        ln(
            _G,
            p,
            "#6a5a3a",
            34,
            43,
            50,
            23,
            1
        )
        do
            local k = 0
            while k < 5 do
                ln(
                    _G,
                    p,
                    "#5a3a20",
                    36 + k * 3,
                    41 - k * 4,
                    36 + k * 3,
                    44 - k * 4,
                    1
                )
                k = k + 1
            end
        end
    end
    p(
        _G,
        "#14161a",
        19,
        38,
        11,
        6
    )
    p(
        _G,
        "#4f6a34",
        20,
        39,
        9,
        4
    )
    p(
        _G,
        "#e8c040",
        23,
        40,
        3,
        2
    )
    if __T(op) then
        p(
            _G,
            "#0e0a06",
            18,
            54,
            12,
            20
        )
        p(
            _G,
            "#c88a2a",
            20,
            66,
            8,
            6
        )
        p(
            _G,
            "#ffd070",
            22,
            68,
            3,
            3
        )
    else
        hPlank(
            _G,
            p,
            18,
            54,
            12,
            20,
            {"#2a1a0e", "#4a2e1a", "#5a3a22", "#7a5230"}
        )
        p(
            _G,
            "#c8c8c0",
            27,
            64,
            1,
            2
        )
    end
    p(
        _G,
        "#14110e",
        17,
        53,
        14,
        1
    )
    for ____, x in ipairs({6, 34}) do
        p(
            _G,
            "#14161a",
            x,
            52,
            8,
            6
        )
        p(
            _G,
            __T(bl) and "#ffb040" or "#e89040",
            x + 1,
            53,
            6,
            4
        )
        p(
            _G,
            "#14161a",
            x + 4,
            53,
            1,
            4
        )
    end
    p(
        _G,
        "#4a3a1c",
        2,
        66,
        14,
        8
    )
    p(
        _G,
        "#6a5a2a",
        3,
        67,
        12,
        1
    )
    p(
        _G,
        "#c8a040",
        5,
        70,
        6,
        1
    )
    p(
        _G,
        "#4a3a1c",
        32,
        66,
        12,
        8
    )
    p(
        _G,
        "#6a5a2a",
        33,
        67,
        10,
        1
    )
    p(
        _G,
        "#e8c040",
        35,
        70,
        6,
        1
    )
    if __GE(lv, 2) then
        ln(
            _G,
            p,
            "#3a2a1a",
            8,
            60,
            8,
            52,
            1
        )
        ln(
            _G,
            p,
            "#2a2622",
            10,
            60,
            10,
            51,
            1
        )
    end
end
function hutHangar(self, p, lv, bl, op)
    if __GE(lv, 2) then
        ln(
            _G,
            p,
            "#5a524a",
            52,
            74,
            62,
            14,
            2
        )
        ln(
            _G,
            p,
            "#5a524a",
            72,
            74,
            62,
            14,
            2
        )
        ln(
            _G,
            p,
            "#7a7066",
            55,
            50,
            69,
            50,
            1
        )
        p(
            _G,
            "#5a524a",
            46,
            12,
            26,
            3
        )
        p(
            _G,
            "#9a9086",
            46,
            12,
            26,
            1
        )
        do
            local y = 15
            while y < 30 do
                p(
                    _G,
                    "#8a8076",
                    50,
                    y,
                    1,
                    1
                )
                y = y + 2
            end
        end
        p(
            _G,
            "#3a3632",
            45,
            30,
            11,
            8
        )
        p(
            _G,
            "#c8c8c0",
            46,
            28,
            9,
            2
        )
        p(
            _G,
            "#8a8076",
            47,
            26,
            7,
            2
        )
        p(
            _G,
            "#1a140e",
            47,
            32,
            7,
            1
        )
        p(
            _G,
            "#6a6058",
            44,
            32,
            1,
            4
        )
        p(
            _G,
            "#6a6058",
            56,
            32,
            1,
            4
        )
        hDrum(
            _G,
            p,
            64,
            58,
            16,
            "#6a3218",
            "#a85e2e"
        )
    end
    if __GE(lv, 3) then
        for ____, ex in ipairs({10, 18}) do
            p(
                _G,
                "#454a52",
                ex,
                8,
                4,
                22
            )
            p(
                _G,
                "#6e747c",
                ex,
                8,
                1,
                22
            )
            p(
                _G,
                "#2a2e34",
                ex - 1,
                7,
                6,
                2
            )
            local ____p_123 = p
            local ____array_122 = __TS__SparseArrayNew(_G)
            local ____temp_120
            if ex == 18 then
                ____temp_120 = 1 - bl
            else
                ____temp_120 = bl
            end
            __TS__SparseArrayPush(
                ____array_122,
                __T(____temp_120) and "#8a929a" or "#6e747c",
                ex - 1
            )
            local ____temp_121
            if ex == 18 then
                ____temp_121 = 1 - bl
            else
                ____temp_121 = bl
            end
            __TS__SparseArrayPush(
                ____array_122,
                1 - (__T(____temp_121) and 2 or 0),
                6,
                5
            )
            ____p_123(__TS__SparseArraySpread(____array_122))
        end
        hBrazier(
            _G,
            p,
            0,
            44,
            bl
        )
    end
    hCorr(
        _G,
        p,
        2,
        36,
        52,
        38,
        H_STEEL
    )
    for ____, ____value in ipairs({{6, 54, "#6a3218"}, {40, 58, "#3e5468"}, {46, 44, "#7a6e40"}}) do
        local x = ____value[1]
        local y = ____value[2]
        local c = ____value[3]
        p(
            _G,
            c,
            x,
            y,
            6,
            8
        )
    end
    poly(_G, p, "#b08420", {{-1, 38}, {28, 22}, {57, 38}})
    poly(_G, p, "#e8c040", {{1, 37}, {28, 24}, {28, 26}, {4, 38}})
    p(
        _G,
        "#6a4c10",
        -1,
        38,
        58,
        2
    )
    p(
        _G,
        "#7a3a1c",
        12,
        32,
        5,
        2
    )
    do
        local x = 4
        while x < 54 do
            local y = 38 - math.floor((28 - math.abs(x - 28)) * 16 / 29 + 0.5)
            p(
                _G,
                "#6a4c10",
                x,
                y,
                1,
                38 - y
            )
            x = x + 6
        end
    end
    if __GE(lv, 3) then
        disc(
            _G,
            p,
            "#14161a",
            28,
            29,
            4
        )
        disc(
            _G,
            p,
            "#c8c8c0",
            28,
            29,
            3
        )
        disc(
            _G,
            p,
            "#14161a",
            28,
            29,
            1
        )
        ln(
            _G,
            p,
            "#c8c8c0",
            22,
            33,
            34,
            25,
            1
        )
    else
        p(
            _G,
            "#c8a040",
            24,
            29,
            8,
            4
        )
        p(
            _G,
            "#14110e",
            26,
            30,
            4,
            2
        )
    end
    local dx = 8
    local dw = 36
    local dy = 46
    p(
        _G,
        "#14110e",
        dx - 2,
        dy - 2,
        dw + 4,
        30
    )
    if __T(op) then
        p(
            _G,
            "#100c0a",
            dx,
            dy,
            dw,
            28
        )
        p(
            _G,
            "#d88030",
            dx,
            dy,
            dw,
            1
        )
        p(
            _G,
            "#6a3a1e",
            dx + 8,
            dy + 12,
            20,
            12
        )
        p(
            _G,
            "#b06a38",
            dx + 8,
            dy + 12,
            20,
            2
        )
        p(
            _G,
            "#ffd070",
            dx + 24,
            dy + 15,
            3,
            3
        )
        p(
            _G,
            "#c8c8c0",
            dx + 27,
            dy + 18,
            4,
            4
        )
        p(
            _G,
            "#d8cbb0",
            dx + 22,
            dy + 16,
            2,
            2
        )
    else
        p(
            _G,
            "#3a4048",
            dx,
            dy,
            dw,
            28
        )
        p(
            _G,
            "#4e565e",
            dx,
            dy,
            dw,
            2
        )
        p(
            _G,
            "#2a2e34",
            dx + dw / 2 - 1,
            dy,
            2,
            24
        )
        for ____, yy in ipairs({dy + 8, dy + 16}) do
            p(
                _G,
                "#2a2e34",
                dx,
                yy,
                dw,
                2
            )
        end
        p(
            _G,
            "#14161a",
            dx + 4,
            dy + 4,
            dw - 8,
            3
        )
        p(
            _G,
            __T(bl) and "#46e0e8" or "#2a9aa4",
            dx + 5,
            dy + 5,
            dw - 10,
            1
        )
        p(
            _G,
            "#7a3a1c",
            dx + 4,
            dy + 18,
            4,
            4
        )
        do
            local k = 0
            while k < dw do
                p(
                    _G,
                    "#c8a040",
                    dx + k,
                    70,
                    3,
                    3
                )
                p(
                    _G,
                    "#14110e",
                    dx + k + 3,
                    70,
                    3,
                    3
                )
                k = k + 6
            end
        end
    end
    p(
        _G,
        "#14161a",
        dx + dw + 2,
        dy + 2,
        4,
        10
    )
    p(
        _G,
        __T(op) and "#8ef04a" or "#ff5a4a",
        dx + dw + 3,
        dy + 3,
        2,
        3
    )
    p(
        _G,
        "#46e0e8",
        dx + dw + 3,
        dy + 8,
        2,
        3
    )
    if __GE(lv, 3) then
        p(
            _G,
            "#14161a",
            dx + 2,
            dy - 6,
            32,
            4
        )
        do
            local kk = 0
            while kk < 32 do
                p(
                    _G,
                    __T(__MOD(kk / 4, 2)) and "#14161a" or "#e8c040",
                    dx + 2 + kk,
                    dy - 6,
                    4,
                    4
                )
                kk = kk + 4
            end
        end
        for ____, lx in ipairs({dx - 6, dx + dw + 1}) do
            p(
                _G,
                "#2a2e34",
                lx,
                dy - 9,
                5,
                4
            )
            p(
                _G,
                __T(bl) and "#fff0a0" or "#c4ccd4",
                lx + 1,
                dy - 8,
                3,
                2
            )
        end
    end
    hTire(
        _G,
        p,
        58,
        70,
        5
    )
    hTire(
        _G,
        p,
        58,
        61,
        5
    )
    if __LT(lv, 2) then
        hDrum(
            _G,
            p,
            64,
            58,
            16,
            "#6a3218",
            "#a85e2e"
        )
    end
    p(
        _G,
        "#14161a",
        -1,
        56,
        9,
        18
    )
    p(
        _G,
        "#3a4048",
        0,
        57,
        7,
        16
    )
    p(
        _G,
        "#1e6a74",
        1,
        59,
        5,
        12
    )
    do
        local k = 0
        while k < 3 do
            p(
                _G,
                __T(bl) and k == 1 and "#b8fbff" or "#46e0e8",
                2,
                61 + k * 4,
                3,
                2
            )
            k = k + 1
        end
    end
    ln(
        _G,
        p,
        "#14161a",
        7,
        70,
        dx - 2,
        72,
        2
    )
    p(
        _G,
        "#3a342e",
        48,
        66,
        8,
        8
    )
    p(
        _G,
        "#5a524a",
        48,
        66,
        8,
        1
    )
    p(
        _G,
        "#46e0e8",
        50,
        68,
        4,
        2
    )
    if __GE(lv, 2) then
        p(
            _G,
            "#14161a",
            30,
            6,
            2,
            16
        )
        disc(
            _G,
            p,
            "#14161a",
            31,
            6,
            4
        )
        disc(
            _G,
            p,
            "#6e747c",
            31,
            6,
            3
        )
        p(
            _G,
            __T(bl) and "#b8fbff" or "#46e0e8",
            30,
            5,
            2,
            2
        )
    end
end
HUTFN = {chick = hutScrap, goose = hutBunker, rabbit = hutTent, cow = hutHangar}
HUT = {}
DS_A = 3
DS_B = 2
function dsz(self, c)
    local o = PF_downs(c, DS_A, DS_B)
    PF_free(c)
    return o
end
function initHUT(self)
    for t in pairs(HUTFN) do
        HUT[t] = __TS__ArrayMap(
            {1, 2, 3},
            function(____, lv) return __TS__ArrayMap(
                {0, 1, 2, 3},
                function(____, k) return dsz(
                    _G,
                    mk(
                        _G,
                        80,
                        90,
                        4,
                        8,
                        function(____, p) return HUTFN[t](
                            HUTFN,
                            p,
                            lv,
                            __SHR(k, 1),
                            __BAND(k, 1)
                        ) end
                    )
                ) end
            ) end
        )
    end
    for t in pairs(HUT) do
        for ____, lv in __TS__Iterator(HUT[t]) do
            for ____, c in __TS__Iterator(lv) do
                PF_seal(c)
            end
        end
    end
end
TPAL = {gun = {"#2a2e34", "#454a52", "#6e747c", "#e8c040"}, flame = {"#3a1e14", "#5a2e1c", "#8a4a2a", "#ff6a1a"}, tesla = {"#1c2a30", "#2a3e48", "#46606a", "#46e0e8"}, missile = {"#2e3a26", "#4a5a3a", "#6a7a52", "#e8c040"}}
function drTBase(self, p, k, l)
    local c = TPAL[__IX(k)]
    if k == "gun" then
        do
            local r = 0
            while r < 3 do
                do
                    local x = __MOD(r, 2) * 4 - 2
                    while x < 40 do
                        p(
                            _G,
                            "#2e2618",
                            x,
                            13 + r * 6,
                            9,
                            7
                        )
                        p(
                            _G,
                            "#8a7a5a",
                            x + 1,
                            14 + r * 6,
                            7,
                            5
                        )
                        p(
                            _G,
                            "#a8987a",
                            x + 2,
                            14 + r * 6,
                            4,
                            1
                        )
                        x = x + 8
                    end
                end
                r = r + 1
            end
        end
        if __GE(l, 2) then
            hTire(
                _G,
                p,
                -3,
                25,
                5
            )
            hTire(
                _G,
                p,
                43,
                25,
                5
            )
        end
        if __GE(l, 3) then
            p(
                _G,
                "#454a52",
                3,
                7,
                34,
                6
            )
            p(
                _G,
                "#9aa2aa",
                3,
                7,
                34,
                1
            )
            do
                local x = 4
                while x < 36 do
                    p(
                        _G,
                        "#e8c040",
                        x,
                        9,
                        4,
                        2
                    )
                    x = x + 8
                end
            end
        end
        disc(
            _G,
            p,
            "#1a140e",
            20,
            12,
            8
        )
        disc(
            _G,
            p,
            "#3a342e",
            20,
            12,
            7
        )
    elseif k == "missile" then
        p(
            _G,
            "#3a4430",
            2,
            16,
            36,
            14
        )
        p(
            _G,
            "#566248",
            2,
            16,
            36,
            2
        )
        p(
            _G,
            "#24301e",
            2,
            27,
            36,
            3
        )
        do
            local j = 0
            while j < 9 do
                p(
                    _G,
                    __T(__MOD(j, 2)) and "#14110e" or "#e8c040",
                    2 + j * 4,
                    22,
                    4,
                    2
                )
                j = j + 1
            end
        end
        for ____, x in ipairs({4, 30}) do
            disc(
                _G,
                p,
                "#14110e",
                x + 3,
                29,
                4
            )
            disc(
                _G,
                p,
                "#3a342e",
                x + 3,
                29,
                2
            )
        end
        p(
            _G,
            "#4a5a3a",
            -5,
            19,
            8,
            11
        )
        p(
            _G,
            "#6a7a52",
            -5,
            19,
            8,
            1
        )
        p(
            _G,
            "#c0302a",
            -4,
            21,
            2,
            2
        )
        p(
            _G,
            "#c0302a",
            -1,
            21,
            2,
            2
        )
        p(
            _G,
            "#c0302a",
            -4,
            25,
            2,
            2
        )
        if __GE(l, 2) then
            p(
                _G,
                "#4a5a3a",
                37,
                18,
                8,
                12
            )
            p(
                _G,
                "#6a7a52",
                37,
                18,
                8,
                1
            )
            p(
                _G,
                "#c0302a",
                38,
                20,
                2,
                2
            )
            p(
                _G,
                "#c0302a",
                41,
                20,
                2,
                2
            )
        end
        if __GE(l, 3) then
            hSkull(_G, p, 17, 22)
        end
        disc(
            _G,
            p,
            "#1a140e",
            20,
            12,
            9
        )
        disc(
            _G,
            p,
            "#5a524a",
            20,
            12,
            8
        )
        disc(
            _G,
            p,
            "#8a8076",
            20,
            11,
            5
        )
        p(
            _G,
            "#c8c8c0",
            17,
            8,
            6,
            1
        )
    elseif k == "flame" then
        p(
            _G,
            "#16181c",
            -1,
            13,
            42,
            18
        )
        p(
            _G,
            "#262a30",
            0,
            14,
            40,
            15
        )
        p(
            _G,
            "#6a727c",
            0,
            14,
            40,
            1
        )
        p(
            _G,
            "#3e444c",
            0,
            15,
            40,
            2
        )
        p(
            _G,
            "#0e1014",
            0,
            27,
            40,
            3
        )
        do
            local j = 0
            while j < 10 do
                p(
                    _G,
                    __T(__MOD(j, 2)) and "#16181c" or "#ff6a1a",
                    j * 4,
                    22,
                    4,
                    3
                )
                j = j + 1
            end
        end
        for ____, x in ipairs({3, 11, 26, 34}) do
            p(
                _G,
                "#8a2a10",
                x,
                18,
                3,
                2
            )
        end
        if __GE(l, 2) then
            p(
                _G,
                "#16181c",
                -5,
                16,
                6,
                13
            )
            p(
                _G,
                "#3e444c",
                -4,
                17,
                4,
                11
            )
            p(
                _G,
                "#ff6a1a",
                -3,
                19,
                2,
                2
            )
            p(
                _G,
                "#16181c",
                39,
                16,
                6,
                13
            )
            p(
                _G,
                "#3e444c",
                40,
                17,
                4,
                11
            )
            p(
                _G,
                "#ff6a1a",
                41,
                19,
                2,
                2
            )
        end
        if __GE(l, 3) then
            p(
                _G,
                "#c0302a",
                6,
                15,
                3,
                1
            )
            p(
                _G,
                "#c0302a",
                31,
                15,
                3,
                1
            )
            do
                local x = 2
                while x < 38 do
                    p(
                        _G,
                        "#9aa2aa",
                        x,
                        28,
                        2,
                        1
                    )
                    x = x + 6
                end
            end
        end
    else
        p(
            _G,
            "#141a20",
            -1,
            13,
            42,
            18
        )
        p(
            _G,
            "#c4d0da",
            0,
            14,
            40,
            4
        )
        p(
            _G,
            "#eef4f8",
            1,
            14,
            38,
            1
        )
        p(
            _G,
            "#232c34",
            0,
            18,
            40,
            10
        )
        p(
            _G,
            "#0e1418",
            0,
            27,
            40,
            3
        )
        p(
            _G,
            "#1e8a94",
            2,
            22,
            36,
            1
        )
        do
            local x = 4
            while x < 38 do
                p(
                    _G,
                    "#141a20",
                    x - 1,
                    20,
                    4,
                    5
                )
                p(
                    _G,
                    "#46e0e8",
                    x,
                    21,
                    2,
                    3
                )
                x = x + 8
            end
        end
        if __GE(l, 2) then
            for ____, x in ipairs({-5, 39}) do
                p(
                    _G,
                    "#141a20",
                    x,
                    15,
                    6,
                    14
                )
                p(
                    _G,
                    "#8a98a4",
                    x + 1,
                    16,
                    4,
                    12
                )
                p(
                    _G,
                    "#46e0e8",
                    x + 2,
                    18,
                    2,
                    1
                )
                p(
                    _G,
                    "#46e0e8",
                    x + 2,
                    22,
                    2,
                    1
                )
            end
        end
        if __GE(l, 3) then
            p(
                _G,
                "#d0fcff",
                0,
                14,
                40,
                1
            )
            for ____, x in ipairs({8, 30}) do
                p(
                    _G,
                    "#46e0e8",
                    x,
                    15,
                    2,
                    2
                )
            end
        end
    end
end
function drGunHead(self, p, l, a, rc)
    local r = a * D2R
    local ca = math.cos(r)
    local sa = math.sin(r)
    local nx = -sa
    local ny = ca
    local L = (__GE(l, 3) and 26 or 24) - rc * 4
    local x0 = 28 - ca * rc * 3
    local y0 = 28 - sa * rc * 3
    local ____temp_125
    if l == 1 then
        ____temp_125 = {0}
    else
        local ____temp_124
        if l == 2 then
            ____temp_124 = {-2.5, 2.5}
        else
            ____temp_124 = {-5, -1.7, 1.7, 5}
        end
        ____temp_125 = ____temp_124
    end
    local offs = ____temp_125
    ln(
        _G,
        p,
        "#2a241e",
        x0 - ca * 7,
        y0 - sa * 7,
        x0 + ca * 8,
        y0 + sa * 8,
        10
    )
    ln(
        _G,
        p,
        "#5a524a",
        x0 - ca * 7 - nx * 3,
        y0 - sa * 7 - ny * 3,
        x0 + ca * 8 - nx * 3,
        y0 + sa * 8 - ny * 3,
        2
    )
    for ____, o in ipairs(offs) do
        local bx = x0 + nx * o
        local by = y0 + ny * o
        ln(
            _G,
            p,
            "#1a140e",
            bx,
            by,
            bx + ca * L,
            by + sa * L,
            3
        )
        ln(
            _G,
            p,
            "#6a6058",
            bx,
            by,
            bx + ca * L,
            by + sa * L,
            1
        )
        p(
            _G,
            "#14110e",
            bx + ca * L - 1.5,
            by + sa * L - 1.5,
            3,
            3
        )
    end
    do
        local k = 0
        while k < 6 do
            p(
                _G,
                "#c8a040",
                x0 - ca * 3 + nx * (5 + k) - 0.5,
                y0 - sa * 3 + ny * (5 + k) - 0.5,
                1,
                1
            )
            k = k + 1
        end
    end
    local sw = 7 + l * 2
    ln(
        _G,
        p,
        "#1c2026",
        28 + ca * 9 - nx * sw,
        28 + sa * 9 - ny * sw,
        28 + ca * 9 + nx * sw,
        28 + sa * 9 + ny * sw,
        4
    )
    ln(
        _G,
        p,
        "#6e747c",
        28 + ca * 8 - nx * sw,
        28 + sa * 8 - ny * sw,
        28 + ca * 8 + nx * sw,
        28 + sa * 8 + ny * sw,
        2
    )
    for ____, s in ipairs({-1, 1}) do
        p(
            _G,
            "#c8c8c0",
            28 + ca * 9 + nx * s * (sw - 2) - 0.5,
            28 + sa * 9 + ny * s * (sw - 2) - 0.5,
            1,
            1
        )
    end
    if __GE(l, 2) then
        p(
            _G,
            "#e8c040",
            28 + ca * 8 - nx * 2 - 1,
            28 + sa * 8 - ny * 2 - 1,
            3,
            2
        )
    end
    if __GE(l, 3) then
        for ____, s in ipairs({-1, 1}) do
            ln(
                _G,
                p,
                "#c8c8c0",
                28 + ca * 9 + nx * s * sw,
                28 + sa * 9 + ny * s * sw,
                28 + ca * 14 + nx * s * (sw + 2),
                28 + sa * 14 + ny * s * (sw + 2),
                1
            )
        end
    end
end
function drFlameTower(self, p, l, bl)
    local bot = 86
    local top = 86 - __ADD(l, 1) * 12
    local D0 = "#16181c"
    local D1 = "#262a30"
    local D2 = "#3e444c"
    local D3 = "#6a727c"
    local O0 = "#8a2a10"
    local O1 = "#e0601a"
    local O2 = "#ffb040"
    local O3 = "#fff0a0"
    local RD = "#c0302a"
    local function tank(____, x, h)
        local y = bot - 4 - h
        p(
            _G,
            D0,
            x - 1,
            y - 3,
            8,
            __ADD(h, 6)
        )
        p(
            _G,
            D2,
            x,
            y - 3,
            6,
            2
        )
        p(
            _G,
            D3,
            x,
            y - 3,
            6,
            1
        )
        p(
            _G,
            D2,
            x,
            __ADD(y, h),
            6,
            2
        )
        p(
            _G,
            "#2a1610",
            x,
            y,
            6,
            h
        )
        local f = math.floor(h * 0.72 + 0.5)
        p(
            _G,
            O0,
            x,
            __ADD(y, h) - f,
            6,
            f
        )
        p(
            _G,
            O1,
            __ADD(x, 1),
            __ADD(y, h) - f,
            4,
            f
        )
        p(
            _G,
            O2,
            __ADD(x, 2),
            __ADD(y, h) - f,
            1,
            f
        )
        p(
            _G,
            O3,
            __ADD(x, 3),
            __ADD(y, h) - f + 2 + (__T(bl) and 3 or 0),
            1,
            1
        )
        p(
            _G,
            O3,
            __ADD(x, 1),
            __ADD(y, h) - f + 5 + (__T(bl) and 0 or 3),
            1,
            1
        )
        p(
            _G,
            "rgba(255,255,255,.45)",
            __ADD(x, 1),
            y,
            1,
            h - f
        )
    end
    local th = math.min(22, bot - top - 6)
    tank(_G, 1, th)
    if __GE(l, 2) then
        tank(_G, 33, th - 4)
    end
    ln(
        _G,
        p,
        D2,
        7,
        bot - th + 2,
        13,
        bot - th - 2,
        2
    )
    if __GE(l, 2) then
        ln(
            _G,
            p,
            D2,
            33,
            bot - th + 6,
            27,
            bot - th + 2,
            2
        )
    end
    p(
        _G,
        D0,
        12,
        top,
        16,
        bot - top
    )
    p(
        _G,
        D1,
        13,
        top,
        14,
        bot - top
    )
    p(
        _G,
        D2,
        13,
        top,
        3,
        bot - top
    )
    p(
        _G,
        D3,
        14,
        top,
        1,
        bot - top
    )
    p(
        _G,
        D0,
        25,
        top,
        2,
        bot - top
    )
    do
        local y = top + 5
        while y < bot - 8 do
            p(
                _G,
                D0,
                11,
                y,
                18,
                3
            )
            p(
                _G,
                D3,
                11,
                y,
                18,
                1
            )
            do
                local k = 0
                while k < 3 do
                    p(
                        _G,
                        __T(bl) and O1 or O0,
                        17 + k * 2,
                        y + 5,
                        1,
                        4
                    )
                    k = k + 1
                end
            end
            y = y + 12
        end
    end
    do
        local k = 0
        while k < 9 do
            p(
                _G,
                __T(__MOD(k, 2)) and D0 or "#e8c040",
                11 + k * 2,
                bot - 5,
                2,
                4
            )
            k = k + 1
        end
    end
    p(
        _G,
        D0,
        15,
        bot - 20,
        10,
        8
    )
    p(
        _G,
        __T(bl) and O2 or O1,
        16,
        bot - 19,
        8,
        6
    )
    p(
        _G,
        O3,
        17,
        bot - 18,
        3,
        2
    )
    p(
        _G,
        __T(bl) and O3 or O2,
        21,
        bot - 17,
        2,
        2
    )
    if __GE(l, 3) then
        do
            local k = 0
            while k < 4 do
                p(
                    _G,
                    D3,
                    8,
                    top + 4 + k * 3,
                    4,
                    1
                )
                p(
                    _G,
                    D3,
                    28,
                    top + 4 + k * 3,
                    4,
                    1
                )
                k = k + 1
            end
        end
        p(
            _G,
            RD,
            9,
            top + 1,
            2,
            2
        )
        p(
            _G,
            RD,
            29,
            top + 1,
            2,
            2
        )
        p(
            _G,
            __T(bl) and "#ff8a7a" or RD,
            9,
            top + 1,
            1,
            1
        )
    end
    p(
        _G,
        D0,
        13,
        top - 3,
        14,
        4
    )
    p(
        _G,
        D3,
        14,
        top - 3,
        12,
        1
    )
    p(
        _G,
        O1,
        14,
        top,
        12,
        1
    )
end
FLTOP = function(____, l) return 86 - __ADD(l, 1) * 12 - 2 end
function drFlameHead(self, p, l, a)
    local r = a * D2R
    local ca = math.cos(r)
    local sa = math.sin(r)
    local nx = -sa
    local ny = ca
    local ____temp_126
    if __GE(l, 3) then
        ____temp_126 = {-3, 3}
    else
        ____temp_126 = {0}
    end
    local offs = ____temp_126
    local L = __ADD(19, l)
    local D0 = "#16181c"
    local D2 = "#3e444c"
    local D3 = "#6a727c"
    local D4 = "#9aa2aa"
    ln(
        _G,
        p,
        D0,
        28 - ca * 9,
        28 - sa * 9,
        28 + ca * 6,
        28 + sa * 6,
        10
    )
    ln(
        _G,
        p,
        D2,
        28 - ca * 8,
        28 - sa * 8,
        28 + ca * 5,
        28 + sa * 5,
        8
    )
    ln(
        _G,
        p,
        D3,
        28 - ca * 8 - nx * 3,
        28 - sa * 8 - ny * 3,
        28 + ca * 5 - nx * 3,
        28 + sa * 5 - ny * 3,
        1
    )
    ln(
        _G,
        p,
        "#e0601a",
        28 - ca * 4 - nx * 3.5,
        28 - sa * 4 - ny * 3.5,
        28 - ca * 4 + nx * 3.5,
        28 - sa * 4 + ny * 3.5,
        1
    )
    if __GE(l, 2) then
        ln(
            _G,
            p,
            "#e0601a",
            28 - ca * 6 + nx * 4,
            28 - sa * 6 + ny * 4,
            28 + ca * 12 + nx * 4,
            28 + sa * 12 + ny * 4,
            1
        )
    end
    for ____, o in ipairs(offs) do
        local bx = 28 + nx * o
        local by = 28 + ny * o
        local ex = bx + ca * L
        local ey = by + sa * L
        ln(
            _G,
            p,
            D0,
            bx,
            by,
            ex,
            ey,
            4
        )
        ln(
            _G,
            p,
            "#4a525c",
            bx,
            by,
            ex,
            ey,
            2
        )
        ln(
            _G,
            p,
            D4,
            bx - nx * 0.8,
            by - ny * 0.8,
            ex - nx * 0.8,
            ey - ny * 0.8,
            1
        )
        for ____, u in ipairs({8, 12, 16}) do
            ln(
                _G,
                p,
                "#ff8a3a",
                bx + ca * u - nx * 2,
                by + sa * u - ny * 2,
                bx + ca * u + nx * 2,
                by + sa * u + ny * 2,
                1
            )
        end
        ln(
            _G,
            p,
            D0,
            ex - nx * 3.5,
            ey - ny * 3.5,
            ex + nx * 3.5,
            ey + ny * 3.5,
            3
        )
        ln(
            _G,
            p,
            D3,
            ex - ca - nx * 2.5,
            ey - sa - ny * 2.5,
            ex - ca + nx * 2.5,
            ey - sa + ny * 2.5,
            1
        )
        p(
            _G,
            "#46e0e8",
            ex + ca * 1.5 - 1,
            ey + sa * 1.5 - 1,
            2,
            2
        )
        p(
            _G,
            "#d0fcff",
            ex + ca * 1.5 - 0.5,
            ey + sa * 1.5 - 0.5,
            1,
            1
        )
    end
    disc(
        _G,
        p,
        D0,
        28,
        28,
        5
    )
    disc(
        _G,
        p,
        D3,
        28,
        28,
        3
    )
    p(
        _G,
        "#ff6a1a",
        27,
        27,
        2,
        2
    )
end
function drTesla(self, p, l, g)
    local top = ({46, 36, 26})[l]
    local bot = 86
    local cx = 20
    local R0 = __ADD(5, l)
    local oy = top - 4
    local D0 = "#141a20"
    local D1 = "#232c34"
    local D2 = "#3a4650"
    local W1 = "#8a98a4"
    local W2 = "#c4d0da"
    local W3 = "#eef4f8"
    local C0 = "#1e8a94"
    local C1 = "#46e0e8"
    local C2 = "#d0fcff"
    p(
        _G,
        D0,
        cx - 12,
        bot - 10,
        24,
        10
    )
    p(
        _G,
        D1,
        cx - 11,
        bot - 9,
        22,
        8
    )
    p(
        _G,
        D2,
        cx - 11,
        bot - 9,
        22,
        1
    )
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                D0,
                cx - 9 + k * 5,
                bot - 7,
                4,
                4
            )
            p(
                _G,
                (__T(g) or __T(__MOD(k, 2))) and C1 or C0,
                cx - 8 + k * 5,
                bot - 6,
                2,
                2
            )
            k = k + 1
        end
    end
    for ____, s in ipairs({-1, 1}) do
        poly(_G, p, D0, {{cx + s * 6, bot - 10}, {cx + s * 13, bot - 26}, {cx + s * 13, bot - 22}, {cx + s * 9, bot - 10}})
        poly(_G, p, W1, {{cx + s * 7, bot - 11}, {cx + s * 12, bot - 23}, {cx + s * 12, bot - 22}, {cx + s * 8, bot - 11}})
        p(
            _G,
            C1,
            cx + s * 12 - (s > 0 and 0 or 0),
            bot - 25,
            1,
            2
        )
    end
    do
        local y = __ADD(oy, R0)
        while __LT(y, bot - 10) do
            local t = (y - oy) / (bot - 10 - oy)
            local w = math.floor(2 + t * 5 + 0.5)
            p(
                _G,
                D0,
                cx - w - 1,
                y,
                w * 2 + 2,
                1
            )
            p(
                _G,
                W2,
                cx - w,
                y,
                w * 2,
                1
            )
            p(
                _G,
                W3,
                cx - w + 1,
                y,
                math.max(1, w - 2),
                1
            )
            p(
                _G,
                W1,
                cx + w - 2,
                y,
                2,
                1
            )
            y = y + 1
        end
    end
    p(
        _G,
        D0,
        cx - 1,
        __ADD(
            __ADD(oy, R0),
            2
        ),
        3,
        bot - 12 - oy - R0
    )
    p(
        _G,
        __T(g) and C2 or C1,
        cx,
        __ADD(
            __ADD(oy, R0),
            2
        ),
        1,
        bot - 12 - oy - R0
    )
    local n = __ADD(l, 1)
    local y0 = __ADD(
        __ADD(oy, R0),
        5
    )
    local y1 = bot - 14
    do
        local k = 0
        while __LT(k, n) do
            local y = math.floor(__ADD(y0, (y1 - y0) * (n == 1 and 1 or k / (n - 1))) + 0.5)
            local t = (y - oy) / (bot - 10 - oy)
            local rw = math.floor(5 + t * 5 + 0.5)
            p(
                _G,
                D0,
                cx - rw - 1,
                y - 1,
                rw * 2 + 2,
                4
            )
            p(
                _G,
                C0,
                cx - rw,
                y,
                rw * 2,
                2
            )
            p(
                _G,
                __T(g) and C2 or C1,
                cx - rw,
                y,
                rw * 2,
                1
            )
            p(
                _G,
                W3,
                cx - rw + 1,
                y,
                2,
                1
            )
            k = k + 1
        end
    end
    if __GE(l, 2) then
        for ____, s in ipairs({-1, 1}) do
            ln(
                _G,
                p,
                D0,
                cx + s * 3,
                __ADD(
                    __ADD(oy, R0),
                    6
                ),
                cx + s * 12,
                __ADD(oy, R0) - 2,
                3
            )
            ln(
                _G,
                p,
                W1,
                cx + s * 3,
                __ADD(
                    __ADD(oy, R0),
                    6
                ),
                cx + s * 12,
                __ADD(oy, R0) - 2,
                1
            )
            disc(
                _G,
                p,
                D0,
                cx + s * 12,
                __ADD(oy, R0) - 3,
                2
            )
            p(
                _G,
                __T(g) and C2 or C1,
                cx + s * 12 - 1,
                __ADD(oy, R0) - 4,
                2,
                2
            )
        end
    end
    if __GE(l, 2) then
        do
            local a = 180
            while a < 360 do
                local x = cx + math.cos(a * D2R) * __ADD(R0, 5)
                local y = oy + math.sin(a * D2R) * 2.5
                p(
                    _G,
                    C0,
                    x - 0.5,
                    y - 0.5,
                    1,
                    1
                )
                a = a + 12
            end
        end
    end
    disc(
        _G,
        p,
        D0,
        cx,
        oy,
        __ADD(R0, 1)
    )
    disc(
        _G,
        p,
        C0,
        cx,
        oy,
        R0
    )
    disc(
        _G,
        p,
        C1,
        cx - 1,
        oy - 1,
        R0 - 2
    )
    disc(
        _G,
        p,
        __T(g) and W3 or C2,
        cx - 1,
        oy - 1,
        math.max(
            1,
            R0 - (__T(g) and 3 or 4)
        )
    )
    p(
        _G,
        "#ffffff",
        cx - 2,
        oy - 3,
        1,
        1
    )
    if __GE(l, 3) then
        for ____, s in ipairs({-1, 0, 1}) do
            local bx = cx + s * (R0 - 1)
            local by = oy - R0 + 1 + math.abs(s) * 2
            ln(
                _G,
                p,
                D0,
                bx,
                by,
                bx + s * 3,
                by - 7 + math.abs(s) * 2,
                2
            )
            ln(
                _G,
                p,
                W2,
                bx,
                by,
                bx + s * 3,
                by - 7 + math.abs(s) * 2,
                1
            )
            p(
                _G,
                __T(g) and C2 or C1,
                bx + s * 3 - 0.5,
                by - 8 + math.abs(s) * 2,
                1,
                1
            )
        end
    end
    if __GE(l, 2) then
        do
            local a = 0
            while a < 180 do
                local x = cx + math.cos(a * D2R) * __ADD(R0, 5)
                local y = oy + math.sin(a * D2R) * 2.5
                p(
                    _G,
                    __T(g) and C2 or C1,
                    x - 0.5,
                    y - 0.5,
                    1,
                    1
                )
                a = a + 10
            end
        end
    end
end
function drMissileHead(self, p, l, a, rc)
    local r = a * D2R
    local ca = math.cos(r)
    local sa = math.sin(r)
    local nx = -sa
    local ny = ca
    local x0 = 28 - ca * rc * 2
    local y0 = 28 - sa * rc * 2
    local W2 = 3 + l * 3.4
    local L = 20
    local function q(____, u, v)
        return {x0 + ca * u + nx * v, y0 + sa * u + ny * v}
    end
    poly(
        _G,
        p,
        "#141a10",
        {
            q(_G, -7, -W2 - 1),
            q(_G, L + 1, -W2 - 1),
            q(_G, L + 1, W2 + 1),
            q(_G, -7, W2 + 1)
        }
    )
    poly(
        _G,
        p,
        "#4a5a3a",
        {
            q(_G, -6, -W2),
            q(_G, L, -W2),
            q(_G, L, W2),
            q(_G, -6, W2)
        }
    )
    local ____array_127 = __TS__SparseArrayNew(
        _G,
        p,
        "#6a7a52",
        table.unpack(q(_G, -6, -W2))
    )
    __TS__SparseArrayPush(
        ____array_127,
        table.unpack(q(_G, L, -W2))
    )
    __TS__SparseArrayPush(____array_127, 1)
    ln(__TS__SparseArraySpread(____array_127))
    local ____array_128 = __TS__SparseArrayNew(
        _G,
        p,
        "#2e3a26",
        table.unpack(q(_G, -6, W2))
    )
    __TS__SparseArrayPush(
        ____array_128,
        table.unpack(q(_G, L, W2))
    )
    __TS__SparseArrayPush(____array_128, 1)
    ln(__TS__SparseArraySpread(____array_128))
    for ____, u in ipairs({2, 10}) do
        local ____array_129 = __TS__SparseArrayNew(
            _G,
            p,
            "#2e3a26",
            table.unpack(q(_G, u, -W2))
        )
        __TS__SparseArrayPush(
            ____array_129,
            table.unpack(q(_G, u, W2))
        )
        __TS__SparseArrayPush(____array_129, 1)
        ln(__TS__SparseArraySpread(____array_129))
    end
    local n = l * 2
    do
        local j = 0
        while j < n do
            local o = (j - (n - 1) / 2) * 3.3
            local bx, by = table.unpack(
                q(_G, L, o),
                1,
                2
            )
            p(
                _G,
                "#14110e",
                bx - 1.5,
                by - 1.5,
                3,
                3
            )
            p(
                _G,
                "#c0302a",
                bx + ca * 1.5 - 1,
                by + sa * 1.5 - 1,
                2,
                2
            )
            p(
                _G,
                "#e8e0d0",
                bx - ca * 0.5 - 0.5,
                by - sa * 0.5 - 0.5,
                1,
                1
            )
            j = j + 1
        end
    end
    local sx, sy = table.unpack(
        q(_G, 6, -W2 + 1.5),
        1,
        2
    )
    p(
        _G,
        "#e8c040",
        sx - 1,
        sy - 1,
        2,
        2
    )
    if __GE(l, 3) then
        local kx, ky = table.unpack(
            q(_G, 12, 0),
            1,
            2
        )
        hSkull(_G, p, kx - 2, ky - 2)
    end
    disc(
        _G,
        p,
        "#3a342e",
        28,
        28,
        4
    )
    disc(
        _G,
        p,
        "#8a8076",
        27,
        27,
        2
    )
end
TBASE = {}
THEAD = {gun = {}, flame = {}, missile = {}}
TES = {}
FLT = {}
function initTUR(self)
    for ____, k in ipairs({"gun", "flame", "tesla", "missile"}) do
        TBASE[k] = __TS__ArrayMap(
            {1, 2, 3},
            function(____, l) return mk(
                _G,
                64,
                48,
                12,
                10,
                function(____, p) return drTBase(_G, p, k, l) end
            ) end
        )
    end
    do
        local l = 1
        while l <= 3 do
            local g = {}
            local fl = {}
            local ms = {}
            do
                local a = -60
                while a <= 60 do
                    g[#g + 1] = __TS__ArrayMap(
                        {0, 1},
                        function(____, rc) return mk(
                            _G,
                            80,
                            80,
                            12,
                            12,
                            function(____, p) return drGunHead(
                                _G,
                                p,
                                l,
                                a,
                                rc
                            ) end
                        ) end
                    )
                    fl[#fl + 1] = mk(
                        _G,
                        80,
                        80,
                        12,
                        12,
                        function(____, p) return drFlameHead(_G, p, l, a) end
                    )
                    ms[#ms + 1] = __TS__ArrayMap(
                        {0, 1},
                        function(____, rc) return mk(
                            _G,
                            80,
                            80,
                            12,
                            12,
                            function(____, p) return drMissileHead(
                                _G,
                                p,
                                l,
                                a,
                                rc
                            ) end
                        ) end
                    )
                    a = a + 15
                end
            end
            local ____THEAD_gun_130 = THEAD.gun
            ____THEAD_gun_130[#____THEAD_gun_130 + 1] = g
            local ____THEAD_flame_131 = THEAD.flame
            ____THEAD_flame_131[#____THEAD_flame_131 + 1] = fl
            local ____THEAD_missile_132 = THEAD.missile
            ____THEAD_missile_132[#____THEAD_missile_132 + 1] = ms
            TES[#TES + 1] = __TS__ArrayMap(
                {0, 1},
                function(____, gg) return mk(
                    _G,
                    60,
                    100,
                    10,
                    10,
                    function(____, p) return drTesla(_G, p, l, gg) end
                ) end
            )
            FLT[#FLT + 1] = __TS__ArrayMap(
                {0, 1},
                function(____, gg) return mk(
                    _G,
                    60,
                    100,
                    10,
                    10,
                    function(____, p) return drFlameTower(_G, p, l, gg) end
                ) end
            )
            l = l + 1
        end
    end
end
TESTOP = function(____, l) return ({46, 36, 26})[l] - 4 end
function turComp(self, k, l)
    local c = newC(_G, 90, 150)
    local x = c:getContext("2d")
    x.imageSmoothingEnabled = false
    x:drawImage(
        TBASE[__IX(k)][l - 1 + 1],
        45 - 32,
        140 - 40
    )
    if k == "tesla" then
        x:drawImage(TES[l][2], 45 - 30, 140 - 16 - 96)
    elseif k == "flame" then
        x:drawImage(FLT[l][2], 45 - 30, 140 - 16 - 96)
        x:drawImage(
            THEAD.flame[l][5],
            45 - 40,
            140 - 16 - (86 - FLTOP(_G, l)) - 40
        )
    else
        x:drawImage(
            THEAD[__IX(k)][l - 1 + 1][5][1],
            45 - 40,
            140 - 18 - 40
        )
    end
    return c
end
function trim(self, c)
    return PF_trim(c)
end
TCOMP = {}
function initTCOMP(self)
    for ____, k in ipairs({"gun", "flame", "tesla", "missile"}) do
        TCOMP[k] = __TS__ArrayMap(
            {1, 2, 3},
            function(____, l) return trim(
                _G,
                dsz(
                    _G,
                    turComp(_G, k, l)
                )
            ) end
        )
    end
    for k in pairs(TBASE) do
        TBASE[k] = __CM(TBASE[k], "map", dsz)
    end
    for k in pairs(THEAD) do
        THEAD[k] = __CM(
            THEAD[k],
            "map",
            function(____, lv) return __CM(
                lv,
                "map",
                function(____, a)
                    local ____Array_isArray_result_133
                    if __TS__ArrayIsArray(a) then
                        ____Array_isArray_result_133 = __TS__ArrayMap(a, dsz)
                    else
                        ____Array_isArray_result_133 = dsz(_G, a)
                    end
                    return ____Array_isArray_result_133
                end
            ) end
        )
    end
    do
        local i = 0
        while i < #TES do
            TES[i + 1] = __CM(TES[i + 1], "map", dsz)
            i = i + 1
        end
    end
    do
        local i = 0
        while i < #FLT do
            FLT[i + 1] = __CM(FLT[i + 1], "map", dsz)
            i = i + 1
        end
    end
    for k in pairs(TBASE) do
        for ____, c in __TS__Iterator(TBASE[k]) do
            PF_seal(c)
        end
    end
    for k in pairs(THEAD) do
        for ____, lv in __TS__Iterator(THEAD[k]) do
            for ____, a in __TS__Iterator(lv) do
                if __TS__ArrayIsArray(a) then
                    for ____, c in ipairs(a) do
                        PF_seal(c)
                    end
                else
                    PF_seal(a)
                end
            end
        end
    end
    for ____, l in ipairs(TES) do
        for ____, c in __TS__Iterator(l) do
            PF_seal(c)
        end
    end
    for ____, l in ipairs(FLT) do
        for ____, c in __TS__Iterator(l) do
            PF_seal(c)
        end
    end
    for k in pairs(TCOMP) do
        for ____, c in __TS__Iterator(TCOMP[k]) do
            PF_seal(c)
        end
    end
end
DECAL = NULL
function splatC(self, C)
    local w = 72
    local h = 36
    local cx = w / 2
    local cy = h / 2
    return mk(
        _G,
        w,
        h,
        0,
        0,
        function(____, p, x)
            local a0 = R0(_G) * 6.283
            local ca = math.cos(a0)
            local sa = math.sin(a0)
            local cs = {}
            do
                local i = 0
                while i < 3 + __TRUNC(R0(_G) * 3) do
                    cs[#cs + 1] = {
                        x = (R0(_G) - 0.5) * 8,
                        y = (R0(_G) - 0.5) * 3,
                        r = 4 + R0(_G) * 4
                    }
                    i = i + 1
                end
            end
            do
                local i = 0
                while i < 2 + __TRUNC(R0(_G) * 3) do
                    local d = 5 + R0(_G) * 9
                    local o = (R0(_G) - 0.5) * 5
                    cs[#cs + 1] = {
                        x = ca * d - sa * o,
                        y = (sa * d + ca * o) * 0.5,
                        r = 2 + R0(_G) * 2.5
                    }
                    i = i + 1
                end
            end
            local function v(____, X, Y)
                local m = -9
                for ____, c in ipairs(cs) do
                    local dx = (X - c.x) / c.r
                    local dy = (Y - c.y) * 2 / c.r
                    m = math.max(
                        m,
                        1 - math.sqrt(dx * dx + dy * dy)
                    )
                end
                return m
            end
            do
                local Y = -14
                while Y <= 14 do
                    do
                        local X = -32
                        while X <= 32 do
                            do
                                local f = v(_G, X, Y) + (R0(_G) - 0.5) * 0.12
                                if f <= 0 then
                                    goto __continue664
                                end
                                local ____p_137 = p
                                local ____G_136 = _G
                                local ____temp_135
                                if f < 0.16 then
                                    ____temp_135 = C[1]
                                else
                                    local ____temp_134
                                    if f > 0.55 and R0(_G) < 0.3 then
                                        ____temp_134 = C[3]
                                    else
                                        ____temp_134 = C[2]
                                    end
                                    ____temp_135 = ____temp_134
                                end
                                ____p_137(____G_136, ____temp_135, cx + X, cy + Y)
                            end
                            ::__continue664::
                            X = X + 1
                        end
                    end
                    Y = Y + 1
                end
            end
            local ns = 5 + __TRUNC(R0(_G) * 5)
            do
                local k = 0
                while k < ns do
                    local a = a0 + (R0(_G) - 0.5) * 1.9
                    local L = 10 + R0(_G) * 16
                    local th = 1.4 + R0(_G) * 1.6
                    local ux = math.cos(a)
                    local uy = math.sin(a) * 0.5
                    do
                        local t = 4
                        while t < L do
                            local q = (1 - (t - 4) / (L - 4)) ^ 0.6
                            local ww = math.max(
                                1,
                                math.floor(th * q * 1.5 + 0.5)
                            )
                            local ____p_140 = p
                            local ____G_139 = _G
                            local ____temp_138
                            if q < 0.35 then
                                ____temp_138 = C[1]
                            else
                                ____temp_138 = C[2]
                            end
                            ____p_140(
                                ____G_139,
                                ____temp_138,
                                cx + ux * t - ww / 2,
                                cy + uy * t - ww / 4,
                                ww,
                                math.max(
                                    1,
                                    math.floor(ww * 0.6 + 0.5)
                                )
                            )
                            t = t + 0.5
                        end
                    end
                    local d = L + 1.5 + R0(_G) * 4
                    p(
                        _G,
                        C[2],
                        cx + ux * d,
                        cy + uy * d,
                        2,
                        R0(_G) < 0.4 and 2 or 1
                    )
                    if R0(_G) < 0.5 then
                        local d2 = d + 3 + R0(_G) * 4
                        p(
                            _G,
                            C[1],
                            cx + ux * d2,
                            cy + uy * d2,
                            1,
                            1
                        )
                    end
                    k = k + 1
                end
            end
            do
                local k = 0
                while k < 8 + __TRUNC(R0(_G) * 6) do
                    local a = a0 + (R0(_G) - 0.5) * 2.6
                    local d = 10 + R0(_G) * 20
                    local ____p_143 = p
                    local ____G_142 = _G
                    local ____temp_141
                    if R0(_G) < 0.5 then
                        ____temp_141 = C[1]
                    else
                        ____temp_141 = C[2]
                    end
                    ____p_143(
                        ____G_142,
                        ____temp_141,
                        cx + math.cos(a) * d,
                        cy + math.sin(a) * d * 0.5,
                        R0(_G) < 0.3 and 2 or 1,
                        1
                    )
                    k = k + 1
                end
            end
        end,
        false
    )
end
function scorchC(self)
    local w = 96
    local h = 48
    local cx = w / 2
    local cy = h / 2
    return mk(
        _G,
        w,
        h,
        0,
        0,
        function(____, p, x)
            local ns = {}
            do
                local i = 0
                while i < 9 do
                    ns[#ns + 1] = R0(_G) * 6.283
                    i = i + 1
                end
            end
            local function rad(____, a)
                local s = 0
                do
                    local i = 0
                    while i < 3 do
                        s = s + math.sin(__ADD(a * (i + 2), ns[i + 1])) * (0.16 / (i + 1))
                        i = i + 1
                    end
                end
                return 1 + s
            end
            do
                local Y = -22
                while Y <= 22 do
                    do
                        local X = -46
                        while X <= 46 do
                            local a = math.atan(Y * 2, X)
                            local d = math.sqrt(X * X + Y * Y * 4) / (19 * rad(_G, a)) + (R0(_G) - 0.5) * 0.08
                            if d < 0.45 then
                                p(
                                    _G,
                                    R0(_G) < 0.1 and "#17130f" or "#0a0908",
                                    cx + X,
                                    cy + Y
                                )
                            elseif d < 0.75 then
                                p(
                                    _G,
                                    R0(_G) < 0.15 and "#0a0908" or "#13110e",
                                    cx + X,
                                    cy + Y
                                )
                            elseif d < 1.05 then
                                p(
                                    _G,
                                    ("rgba(16,14,11," .. __TS__NumberToFixed(0.95 - (d - 0.75) * 1.6, 2)) .. ")",
                                    cx + X,
                                    cy + Y
                                )
                            elseif d < 1.45 and R0(_G) < (1.45 - d) * 0.9 then
                                p(_G, "rgba(18,16,13,.45)", cx + X, cy + Y)
                            end
                            X = X + 1
                        end
                    end
                    Y = Y + 1
                end
            end
            do
                local k = 0
                while k < 9 + __TRUNC(R0(_G) * 4) do
                    local a = R0(_G) * 6.283
                    local L = (25 + R0(_G) * 10) * rad(_G, a)
                    local th = 3 + R0(_G) * 1.5
                    do
                        local t = 12
                        while t < L do
                            local q = 1 - (t - 12) / (L - 12)
                            local ww = math.max(
                                1,
                                math.floor(th * q + 0.5)
                            )
                            p(
                                _G,
                                q > 0.5 and "#100e0b" or "rgba(18,16,13,.6)",
                                cx + math.cos(a) * t,
                                cy + math.sin(a) * t * 0.5,
                                ww,
                                math.max(1, ww - 1)
                            )
                            t = t + 0.6
                        end
                    end
                    k = k + 1
                end
            end
            do
                local k = 0
                while k < 12 do
                    local a = R0(_G) * 6.283
                    local d = 8 + R0(_G) * 30
                    p(
                        _G,
                        ({"#3a3e44", "#4e5258", "#2a2e34", "#4a3626"})[__TRUNC(R0(_G) * 4) + 1],
                        cx + math.cos(a) * d,
                        cy + math.sin(a) * d * 0.5,
                        R0(_G) < 0.4 and 2 or 1,
                        1
                    )
                    k = k + 1
                end
            end
            do
                local k = 0
                while k < 4 do
                    p(
                        _G,
                        "#3e1e0e",
                        cx + (R0(_G) - 0.5) * 14,
                        cy + (R0(_G) - 0.5) * 5,
                        1,
                        1
                    )
                    k = k + 1
                end
            end
        end,
        false
    )
end
R0 = function() return math.random() end
function initDECAL(self)
    local HC = {"#341110", "#4a1816", "#5a201b"}
    local ZC = {"#141d0e", "#1f2e16", "#2a3d1e"}
    DECAL = {
        h = __TS__ArrayMap(
            {
                0,
                1,
                2,
                3,
                4,
                5
            },
            function() return splatC(_G, HC) end
        ),
        z = __TS__ArrayMap(
            {
                0,
                1,
                2,
                3,
                4,
                5
            },
            function() return splatC(_G, ZC) end
        ),
        s = __TS__ArrayMap(
            {0, 1, 2, 3},
            function() return scorchC(_G) end
        )
    }
    for k in pairs(DECAL) do
        for ____, c in ipairs(DECAL[k]) do
            PF_seal(c)
        end
    end
end
function addDecal(self, kind, x, y, sc)
    if not __T(DECAL) then
        return
    end
    if __GT(
        __LEN(G.decals),
        180
    ) then
        __CM(G.decals, "shift")
    end
    local L = DECAL[__IX(kind)]
    local ____L_index_145 = L[__TRUNC(math.random() * __LEN(L)) + 1]
    local ____x_146 = x
    local ____y_147 = y
    local ____jo_144 = sc
    if not __T(____jo_144) then
        ____jo_144 = 1
    end
    __CM(
        G.decals,
        "push",
        {
            c = ____L_index_145,
            x = ____x_146,
            y = ____y_147,
            sc = ____jo_144,
            flip = math.random() < 0.5,
            t = 0
        }
    )
end
function carBoom(self, u)
    local x = u.x
    local y = u.y - 12
    G.shake = math.max(G.shake, 0.7)
    do
        local i = 0
        while i < 26 and __LT(
            __LEN(G.parts),
            900
        ) do
            local a = math.random() * 6.283
            local v = rand(_G, 20, 90)
            __CM(
                G.parts,
                "push",
                {
                    x = __ADD(
                        x,
                        rand(_G, -6, 6)
                    ),
                    y = y + rand(_G, -5, 5),
                    vx = math.cos(a) * v,
                    vy = math.sin(a) * v * 0.6 - 25,
                    life = rand(_G, 0.35, 0.7),
                    col = "#ffb040",
                    g = -40,
                    fire = true
                }
            )
            i = i + 1
        end
    end
    do
        local i = 0
        while i < 10 and __LT(
            __LEN(G.parts),
            900
        ) do
            __CM(
                G.parts,
                "push",
                {
                    x = __ADD(
                        x,
                        rand(_G, -10, 10)
                    ),
                    y = y + rand(_G, -6, 4),
                    vx = rand(_G, -12, 12),
                    vy = rand(_G, -30, -14),
                    life = rand(_G, 0.45, 0.6),
                    col = "#3a3c40",
                    g = 0
                }
            )
            i = i + 1
        end
    end
    do
        local i = 0
        while i < 8 and __LT(
            __LEN(G.parts),
            900
        ) do
            local a = math.random() * 6.283
            __CM(
                G.parts,
                "push",
                {
                    x = x,
                    y = y,
                    vx = math.cos(a) * rand(_G, 60, 120),
                    vy = -rand(_G, 60, 130),
                    life = rand(_G, 0.5, 0.8),
                    col = ({"#4e5258", "#2a2e34", "#8a5a2a"})[__MOD(i, 3) + 1]
                }
            )
            i = i + 1
        end
    end
    __CM(G.rings, "push", {
        x = u.x,
        y = u.y - 4,
        life = 0.35,
        max = 0.35,
        col = "#ffb040",
        rr = 30
    })
    G.flash = math.max(G.flash, 0.12)
    addDecal(
        _G,
        "s",
        u.x,
        __ADD(u.y, 1),
        u.tier == 3 and 1.25 or 1
    )
end
ICON = NULL
function initICON(self)
    ICON = {
        coin = mk(
            _G,
            22,
            22,
            1,
            1,
            function(____, p)
                disc(
                    _G,
                    p,
                    "#5a4a3a",
                    10,
                    10,
                    9
                )
                do
                    local k = 0
                    while k < 8 do
                        local a = k * 45 * D2R
                        p(
                            _G,
                            "#7a6a5a",
                            10 + math.cos(a) * 8 - 2,
                            10 + math.sin(a) * 8 - 2,
                            4,
                            4
                        )
                        k = k + 1
                    end
                end
                disc(
                    _G,
                    p,
                    "#8a7a66",
                    10,
                    10,
                    7
                )
                disc(
                    _G,
                    p,
                    "#b8a890",
                    9,
                    9,
                    4
                )
                disc(
                    _G,
                    p,
                    "#c8a040",
                    10,
                    10,
                    3
                )
                disc(
                    _G,
                    p,
                    "#1c1610",
                    10,
                    10,
                    1
                )
                p(
                    _G,
                    "#fff0a0",
                    8,
                    8,
                    2,
                    1
                )
            end
        ),
        strike = mk(
            _G,
            52,
            52,
            2,
            2,
            function(____, p, x)
                disc(
                    _G,
                    p,
                    "#5a2a14",
                    24,
                    24,
                    22
                )
                disc(
                    _G,
                    p,
                    "#a85e2e",
                    24,
                    24,
                    20
                )
                x.globalCompositeOperation = "destination-out"
                disc(
                    _G,
                    p,
                    "#000",
                    24,
                    24,
                    16
                )
                x.globalCompositeOperation = "source-over"
                ln(
                    _G,
                    p,
                    "#2a3020",
                    12,
                    38,
                    30,
                    14,
                    11
                )
                ln(
                    _G,
                    p,
                    "#5a6a3a",
                    12,
                    37,
                    30,
                    13,
                    7
                )
                ln(
                    _G,
                    p,
                    "#7a8a52",
                    11,
                    35,
                    28,
                    12,
                    2
                )
                ln(
                    _G,
                    p,
                    "#c8c8c0",
                    30,
                    14,
                    36,
                    7,
                    7
                )
                ln(
                    _G,
                    p,
                    "#f0f0e8",
                    31,
                    12,
                    35,
                    8,
                    2
                )
                p(
                    _G,
                    "#3a342e",
                    6,
                    36,
                    9,
                    9
                )
                p(
                    _G,
                    "#5a524a",
                    7,
                    37,
                    7,
                    2
                )
                p(
                    _G,
                    "#c0302a",
                    17,
                    28,
                    6,
                    3
                )
                do
                    local k = 0
                    while k < 5 do
                        local a = (200 + k * 30) * D2R
                        ln(
                            _G,
                            p,
                            "#ffb040",
                            10 + math.cos(a) * 10,
                            42 + math.sin(a) * 4,
                            10 + math.cos(a) * 16,
                            42 + math.sin(a) * 7,
                            2
                        )
                        k = k + 1
                    end
                end
            end
        ),
        emp = mk(
            _G,
            52,
            52,
            2,
            2,
            function(____, p, x)
                do
                    local k = 0
                    while k < 12 do
                        local a = k * 30 * D2R
                        local r1 = __T(__MOD(k, 2)) and 16 or 20
                        ln(
                            _G,
                            p,
                            __T(__MOD(k, 2)) and "#ffb040" or "#fff0a0",
                            24 + math.cos(a) * 12,
                            26 + math.sin(a) * 12,
                            24 + math.cos(a) * r1,
                            26 + math.sin(a) * r1,
                            3
                        )
                        k = k + 1
                    end
                end
                disc(
                    _G,
                    p,
                    "#2a3020",
                    24,
                    28,
                    11
                )
                disc(
                    _G,
                    p,
                    "#5a6a3a",
                    23,
                    27,
                    9
                )
                disc(
                    _G,
                    p,
                    "#7a8a52",
                    21,
                    24,
                    4
                )
                do
                    local y = 20
                    while y < 36 do
                        p(
                            _G,
                            "#2a3020",
                            14,
                            y,
                            20,
                            1
                        )
                        y = y + 4
                    end
                end
                p(
                    _G,
                    "#8a8076",
                    20,
                    12,
                    8,
                    6
                )
                p(
                    _G,
                    "#c8c8c0",
                    21,
                    12,
                    6,
                    2
                )
                ln(
                    _G,
                    p,
                    "#c8c8c0",
                    27,
                    14,
                    34,
                    22,
                    2
                )
                disc(
                    _G,
                    p,
                    "#c8a040",
                    32,
                    10,
                    3
                )
                x.globalCompositeOperation = "destination-out"
                disc(
                    _G,
                    p,
                    "#000",
                    32,
                    10,
                    1
                )
                x.globalCompositeOperation = "source-over"
            end
        )
    }
end
UNIT = {chick = {
    name = "拾荒营",
    cn = "拾荒者",
    cost = 25,
    every = 4.2,
    hp = 6,
    dmg = 1,
    range = 18,
    spd = 30,
    atk = 0.9,
    air = false,
    desc = "1 级背着大包、扛扳手的银发拾荒者；2 级焊接铁盔、背钢板、挥狼牙棒的拾荒者；3 级「重锤老大」：重型圆盔、黄黑工装、红色背罐，抡黄纹大锤，落地震伤周围一圈敌人。"
}, goose = {
    name = "盾兵营",
    cn = "防暴盾兵",
    cost = 55,
    every = 8.5,
    hp = 30,
    dmg = 2.5,
    range = 21,
    spd = 11,
    atk = 1.1,
    air = false,
    lock = "goose",
    desc = "1 级灰盔青色护目镜、举大号防暴盾；2 级深蓝全覆盔、举黄纹重盾的防暴队员；3 级「电击盾兵」：银白圆盔青色面罩、举晶体能量盾，受到伤害减半；电击警棍连锁电击 3 个敌人，并使其短暂减速。"
}, rabbit = {
    name = "枪手营",
    cn = "步枪手",
    cost = 50,
    every = 6,
    hp = 5,
    dmg = 1.6,
    range = 140,
    spd = 20,
    atk = 1.4,
    air = true,
    ranged = true,
    lock = "rabbit",
    desc = "1 级背着信号背包、端能量步枪的乱发青年；2 级戴绿光护目镜和防毒面具的迷彩步枪手；3 级「火力手」：红色面罩、肩扛火箭筒，每次三连发，射程更远。唯一能打下腐鸦的兵种。"
}, cow = {
    name = "战车库",
    cn = "改装战车",
    cost = 110,
    every = 13,
    hp = 60,
    dmg = 6,
    range = 27,
    spd = 48,
    atk = 1.5,
    air = false,
    knock = true,
    lock = "cow",
    desc = "1 级装防滚架和车顶射灯的锈橙越野吉普；2 级橄榄绿轻型坦克；3 级「破城战车」：骷髅涂装的六轮重装甲车，长主炮连射两发范围爆炸弹，冲撞把敌人撞得更远。"
}}
TYPES = {"chick", "goose", "rabbit", "cow"}
ENEMY = {
    rat = {
        name = "感染者",
        hp = 8,
        dmg = 1.5,
        spd = 16,
        atk = 0.9,
        range = 18,
        gold = 1,
        desc = "穿着带血白大褂的感染者，头顶露出脑子，一只眼睛空洞发黄，见活人就扑，数量无穷无尽。"
    },
    beetle = {
        name = "臃肿者",
        hp = 36,
        dmg = 3,
        spd = 7,
        atk = 1.1,
        range = 18,
        gold = 3,
        desc = "胸前嵌着装满黄绿浊液的玻璃罐、套着铆钉铁甲的肉山，皮糙肉厚。第 3 夜开始出现。"
    },
    crow = {
        name = "腐鸦",
        hp = 10,
        dmg = 3,
        spd = 42,
        atk = 0.9,
        range = 8,
        gold = 2,
        fly = true,
        desc = "头背长满红色肉瘤的变异乌鸦，成群扑向壁垒啄咬，近战部队够不着。第 4 夜开始出现。"
    },
    runner = {
        name = "疾跑者",
        hp = 6,
        dmg = 1.5,
        spd = 62,
        atk = 0.7,
        range = 16,
        gold = 1,
        desc = "裹着破兜帽斗篷、背着绿光灯罐的感染者，黑洞洞的脸上一只红眼，跑得飞快，专挑落单的人。第 2 夜开始出现。"
    },
    crawler = {
        name = "爬行者",
        hp = 9,
        dmg = 1.2,
        spd = 7,
        atk = 1,
        range = 14,
        gold = 1,
        desc = "戴着防毒面具、背着罐子贴地爬行的光头感染者，个子矮，常被忽略。第 2 夜开始出现。"
    },
    spitter = {
        name = "喷吐者",
        hp = 38,
        dmg = 4,
        spd = 12,
        atk = 2.2,
        range = 110,
        gold = 6,
        elite = true,
        ranged = true,
        desc = "【精英】肩背鼓起发光的酸液大囊，远远吐出腐蚀酸液，溅射一片，也会隔着距离腐蚀壁垒。第 5 夜开始出现。"
    },
    brute = {
        name = "铁甲暴尸",
        hp = 90,
        dmg = 8,
        spd = 10,
        atk = 1.6,
        range = 22,
        gold = 10,
        elite = true,
        armor = 0.3,
        desc = "【精英】戴尖刺骑士头盔、披钢护肩的大肚巨尸，受到的伤害降低 30%，一拳能砸倒好几个人。第 7 夜开始出现。"
    },
    king = {
        name = "尸山巨人",
        hp = 4200,
        dmg = 14,
        spd = 5,
        atk = 1.4,
        range = 40,
        gold = 200,
        boss = true,
        desc = "背生骨刺、肩扛巨大肉瘤的绿皮巨怪，一巴掌能拍翻一片。第 10 夜现身。"
    }
}
TT = {gun = {name = "机枪塔", cost = 80, range = 300, desc = "沙袋掩体里的机枪，远程单体连射，地面空中都能打。升级：双管 → 四管。"}, flame = {name = "火焰塔", cost = 100, range = 150, desc = "油桶垒成的喷火塔，近距离扇形喷火，灼烧一片地面敌人。升级：油桶加高 → 双喷管。"}, tesla = {name = "电弧塔", cost = 120, range = 230, desc = "汽车电瓶加铜线圈拼出来的电弧塔，闪电在敌人之间跳跃，可打空中。"}, missile = {name = "火箭塔", cost = 140, range = 340, desc = "自制火箭齐射，射程最远，落点范围爆炸，地面空中都能打。升级：2 → 4 → 6 枚。"}}
TKS = {"gun", "flame", "tesla", "missile"}
TLM = {1, 1.7, 2.6}
TAL = {
    {
        cat = "build",
        id = "goose",
        name = "解锁盾兵营",
        desc = "举防暴盾的重甲兵，顶住前排",
        max = 1,
        cost = 5
    },
    {
        cat = "build",
        id = "rabbit",
        name = "解锁枪手营",
        desc = "远程步枪手，唯一能打腐鸦的兵",
        max = 1,
        cost = 6
    },
    {
        cat = "build",
        id = "cow",
        name = "解锁战车库",
        desc = "改装战车冲进尸群，把敌人撞飞",
        max = 1,
        cost = 25,
        req = "goose"
    },
    {
        cat = "build",
        id = "brood",
        name = "招募广播",
        desc = "拾荒营基础出兵 +1（随等级翻倍）",
        max = 3,
        cost = 6
    },
    {
        cat = "troop",
        id = "hp",
        name = "防护服",
        desc = "全军生命 +15%",
        max = 5,
        cost = 5
    },
    {
        cat = "troop",
        id = "dmg",
        name = "改装武器",
        desc = "全军攻击 +15%",
        max = 5,
        cost = 5
    },
    {
        cat = "def",
        id = "fence",
        name = "加固壁垒",
        desc = "壁垒耐久 +50",
        max = 5,
        cost = 4
    },
    {
        cat = "def",
        id = "tur",
        name = "炮塔改装",
        desc = "所有炮塔伤害 +25%",
        max = 3,
        cost = 6
    },
    {
        cat = "logi",
        id = "purse",
        name = "战备库存",
        desc = "开局废料 +30",
        max = 5,
        cost = 4
    },
    {
        cat = "logi",
        id = "bounty",
        name = "回收协议",
        desc = "击杀获得废料 +40%",
        max = 3,
        cost = 8
    },
    {
        cat = "skill",
        id = "pumpkin",
        name = "迫击炮",
        desc = "点战场呼叫炮击，范围爆炸",
        max = 1,
        cost = 12
    },
    {
        cat = "skill",
        id = "storm",
        name = "震爆弹",
        desc = "全场敌人减速 5 秒并受伤",
        max = 1,
        cost = 16
    }
}
BANTER = {
    "瞭望哨：东边起沙暴了，尸群跟着沙一起来。",
    "老鬼：枪擦亮，油加满，今晚别睡。",
    "瞭望哨：臃肿者！别让它们挤到墙根。",
    "瞭望哨：天上有腐鸦，枪手上墙！",
    "老鬼：盾牌都顶住，一步也别退。",
    "瞭望哨：今晚的尸群比昨天多一倍。",
    "老鬼：汽油不多了，战车省着跑。",
    "瞭望哨：沙暴里有东西在动……",
    "老鬼：撑过今晚，就有水喝。",
    "瞭望哨：那是……尸山巨人！所有人上墙！"
}
ACH = {
    {
        id = "n1",
        name = "第一夜",
        desc = "守住第 1 夜",
        goal = 1,
        stat = "maxWin",
        rew = 3
    },
    {
        id = "n5",
        name = "坚守者",
        desc = "守住第 5 夜",
        goal = 5,
        stat = "maxWin",
        rew = 8
    },
    {
        id = "n10",
        name = "荒原之王",
        desc = "击败尸山巨人，守住第 10 夜",
        goal = 10,
        stat = "maxWin",
        rew = 30
    },
    {
        id = "k100",
        name = "清道夫",
        desc = "累计消灭 100 个敌人",
        goal = 100,
        stat = "kills",
        rew = 3
    },
    {
        id = "k1000",
        name = "尸潮粉碎者",
        desc = "累计消灭 1000 个敌人",
        goal = 1000,
        stat = "kills",
        rew = 10
    },
    {
        id = "k5000",
        name = "亡潮终结者",
        desc = "累计消灭 5000 个敌人",
        goal = 5000,
        stat = "kills",
        rew = 25
    },
    {
        id = "crow",
        name = "打鸟专家",
        desc = "累计击落 100 只腐鸦",
        goal = 100,
        stat = "k_crow",
        rew = 6
    },
    {
        id = "beetle",
        name = "放气",
        desc = "累计消灭 200 个臃肿者",
        goal = 200,
        stat = "k_beetle",
        rew = 6
    },
    {
        id = "lv3",
        name = "精英营房",
        desc = "把一座营房升到 3 级",
        goal = 1,
        stat = "hut3",
        rew = 4
    },
    {
        id = "full",
        name = "满员避难所",
        desc = "12 个地基全部建满营房",
        goal = 12,
        stat = "hutMax",
        rew = 5
    },
    {
        id = "tur5",
        name = "钢铁防线",
        desc = "同时拥有 5 座炮塔",
        goal = 5,
        stat = "turMax",
        rew = 6
    },
    {
        id = "tri",
        name = "火力全开",
        desc = "同时拥有三种不同的炮塔",
        goal = 3,
        stat = "turKinds",
        rew = 6
    },
    {
        id = "quad",
        name = "军火商",
        desc = "同时拥有四种炮塔",
        goal = 4,
        stat = "turKinds",
        rew = 10
    },
    {
        id = "tur3",
        name = "满级火力",
        desc = "把一座炮塔升到 3 级",
        goal = 1,
        stat = "tur3",
        rew = 4
    },
    {
        id = "army",
        name = "人海战术",
        desc = "战场上同时有 150 名我军",
        goal = 150,
        stat = "armyMax",
        rew = 5
    },
    {
        id = "perfect",
        name = "毫发无伤",
        desc = "第 3 夜及以后，壁垒满耐久守住一夜",
        goal = 1,
        stat = "perfect",
        rew = 8
    },
    {
        id = "strike",
        name = "精准炮击",
        desc = "一发迫击炮消灭 10 个敌人",
        goal = 10,
        stat = "strikeMax",
        rew = 5
    },
    {
        id = "elite",
        name = "精英猎手",
        desc = "累计消灭 50 个精英怪",
        goal = 50,
        stat = "k_elite",
        rew = 8
    },
    {
        id = "tal",
        name = "全面武装",
        desc = "累计购买 20 级避难所升级",
        goal = 20,
        stat = "talSum",
        rew = 8
    }
}
DIFF = {easy = {
    mut = 0.03,
    name = "简单",
    col = "#8ef04a",
    hp = 0.7,
    dmg = 0.7,
    cnt = 0.75,
    spd = 0.9,
    elite = 0.5,
    gold = 1.25,
    kg = 1.2,
    fence = 1.4,
    rew = 0.7,
    desc = "尸潮更少更弱、走得慢，开局金币和城墙都更多。适合熟悉玩法。"
}, normal = {
    mut = 0.045,
    name = "普通",
    col = "#46e0e8",
    hp = 1,
    dmg = 1,
    cnt = 1,
    spd = 1,
    elite = 1,
    gold = 1,
    kg = 1,
    fence = 1,
    rew = 1,
    desc = "标准体验。"
}, hard = {
    mut = 0.065,
    name = "困难",
    col = "#ffb040",
    hp = 1.25,
    dmg = 1.2,
    cnt = 1.25,
    spd = 1.06,
    elite = 1.6,
    gold = 1,
    kg = 0.85,
    fence = 0.85,
    rew = 1.3,
    desc = "敌人血更厚、打得更疼、数量更多，精英更常见；击杀金币更少。芯片奖励 ×1.3。"
}, hell = {
    mut = 0.09,
    name = "噩梦",
    col = "#ff5a4a",
    hp = 1.6,
    dmg = 1.4,
    cnt = 1.5,
    spd = 1.12,
    elite = 2.4,
    gold = 0.9,
    kg = 0.75,
    fence = 0.75,
    rew = 1.8,
    desc = "尸潮铺天盖地、更快更狠，精英成群，城墙更薄、金币更少。芯片奖励 ×1.8。"
}}
DK = {"easy", "normal", "hard", "hell"}
DF = function()
    local ____ja_148 = G
    if __T(____ja_148) then
        ____ja_148 = G.diff
    end
    local ____jo_149 = ____ja_148
    if not __T(____jo_149) then
        ____jo_149 = SAVE.diff
    end
    local ____jo_150 = DIFF[__IX(____jo_149)]
    if not __T(____jo_150) then
        ____jo_150 = DIFF.normal
    end
    return ____jo_150
end
DR = function(____, v, L) return 1 + (v - 1) * math.min(
    1,
    __ADD(L, 1) / 4
) end
MIX = function(____, L)
    local a = {}
    if __GE(L, 4) then
        a[#a + 1] = {"crow", 0.12 + L * 0.012}
    end
    if __GE(L, 3) then
        a[#a + 1] = {"beetle", 0.2 + L * 0.01}
    end
    if __GE(L, 2) then
        a[#a + 1] = {"runner", 0.06 + L * 0.008}
        a[#a + 1] = {"crawler", 0.06}
    end
    local el = DF(_G).elite
    if __GE(L, 5) then
        a[#a + 1] = {"spitter", (0.01 + (L - 5) * 0.008) * el}
    end
    if __GE(L, 7) then
        a[#a + 1] = {"brute", (0.012 + (L - 7) * 0.01) * el}
    end
    return a
end
CELL = 48
BW = 22
BH = 12
EB = __TS__ArrayFrom(
    {length = BW * BH},
    function() return {} end
)
UB = __TS__ArrayFrom(
    {length = BW * BH},
    function() return {} end
)
---
-- @param B
-- @param list
function fill(self, B, list)
    do
        local i = 0
        while i < #B do
            B[i + 1] = {}
            i = i + 1
        end
    end
    for ____, e in ipairs(list) do
        do
            if __T(e.dead) then
                goto __continue750
            end
            local ____B_index_151 = B[clamp(
                _G,
                __TRUNC(e.x / CELL),
                0,
                BW - 1
            ) + clamp(
                _G,
                __TRUNC(e.y / CELL),
                0,
                BH - 1
            ) * BW + 1]
            ____B_index_151[#____B_index_151 + 1] = e
        end
        ::__continue750::
    end
end
---
-- @param B
-- @param x
-- @param y
-- @param R
-- @param filter
function nearest(self, B, x, y, R, filter)
    local c0 = clamp(
        _G,
        __TRUNC((x - R) / CELL),
        0,
        BW - 1
    )
    local c1 = clamp(
        _G,
        __TRUNC((x + R) / CELL),
        0,
        BW - 1
    )
    local r0 = clamp(
        _G,
        __TRUNC((y - R) / CELL),
        0,
        BH - 1
    )
    local r1 = clamp(
        _G,
        __TRUNC((y + R) / CELL),
        0,
        BH - 1
    )
    local best = NULL
    local bd = R * R
    do
        local cy = r0
        while cy <= r1 do
            do
                local cx = c0
                while cx <= c1 do
                    for ____, e in ipairs(B[cx + cy * BW + 1]) do
                        do
                            if __T(e.dead) or __T(filter) and not __T(filter(_G, e)) then
                                goto __continue758
                            end
                            local dx = e.x - x
                            local dy = e.y - y
                            local d = dx * dx + dy * dy
                            if d < bd then
                                bd = d
                                best = e
                            end
                        end
                        ::__continue758::
                    end
                    cx = cx + 1
                end
            end
            cy = cy + 1
        end
    end
    return best
end
st = function(____, k)
    local ____jo_152 = SAVE.st[__IX(k)]
    if not __T(____jo_152) then
        ____jo_152 = 0
    end
    return ____jo_152
end
stAdd = function(____, k, v)
    if v == nil then
        v = 1
    end
    SAVE.st[__IX(k)] = __ADD(
        st(_G, k),
        v
    )
end
stMax = function(____, k, v)
    if __GT(
        v,
        st(_G, k)
    ) then
        SAVE.st[__IX(k)] = v
    end
end
achVal = function(____, a)
    local ____temp_153
    if a.stat == "talSum" then
        ____temp_153 = __TS__ArrayReduce(
            __TS__ObjectValues(SAVE.tal),
            function(____, s, v) return __ADD(s, v) end,
            0
        )
    else
        ____temp_153 = st(_G, a.stat)
    end
    return ____temp_153
end
state = "menu"
G = NULL
drag = NULL
ASH = __TS__ArrayFrom(
    {length = 90},
    function() return {
        x = math.random() * W,
        y = math.random() * H,
        v = rand(_G, 6, 18),
        s = math.random() < 0.3 and 1 or 0.5
    } end
)
unlocked = function(____, t)
    local ____jo_154 = not __T(UNIT[__IX(t)].lock)
    if not __T(____jo_154) then
        ____jo_154 = __GT(
            T(
                _G,
                UNIT[__IX(t)].lock
            ),
            0
        )
    end
    return ____jo_154
end
campCount = function()
    local ____temp_155
    if __T(SAVE.camp) and __T(SAVE.camp.grid) then
        ____temp_155 = __LEN(__CM(
            __CM(SAVE.camp.grid, "flat"),
            "filter",
            function(____, x) return not not __T(x) end
        ))
    else
        ____temp_155 = 0
    end
    return ____temp_155
end
campTur = function()
    local ____temp_156
    if __T(SAVE.camp) and __T(SAVE.camp.tur) then
        ____temp_156 = __LEN(__CM(
            SAVE.camp.tur,
            "filter",
            function(____, x) return not not __T(x) end
        ))
    else
        ____temp_156 = 0
    end
    return ____temp_156
end
TUR_MAX = 5
TURX = FENCE_X + WALL_W / 2
turCount = function() return __LEN(__CM(
    G.tur,
    "filter",
    function(____, x) return not not __T(x) end
)) end
turCost = function(____, k) return math.floor(TT[__IX(k)].cost * 1.4 ^ turCount(_G) + 0.5) end
upCost = function(____, k, l) return math.floor(TT[__IX(k)].cost * 0.9 * l + 0.5) end
turMult = function(____, l) return TLM[l] * (1 + 0.25 * T(_G, "tur")) end
function turSlotAt(self, p)
    if __LT(p.x, FENCE_X - 12) or __GT(p.x, FENCE_X + WALL_W + 12) then
        return -1
    end
    do
        local i = 0
        while i < 5 do
            if math.abs(p.y - laneY(_G, i)) < 24 then
                return i
            end
            i = i + 1
        end
    end
    return -1
end
newTur = function(____, k, l) return {
    k = k,
    lvl = l,
    ang = 0,
    cd = 0.4,
    rt = 0,
    rec = 0,
    mz = 0,
    glow = 0,
    fire = 0,
    tgt = NULL,
    salvo = 0,
    st = 0
} end
---
-- @param o
-- @param dx
-- @param dy
-- @param sp
-- @param dt
function steer(self, o, dx, dy, sp, dt)
    local ____jo_157 = hyp(_G, dx, dy)
    if not __T(____jo_157) then
        ____jo_157 = 1
    end
    local d = ____jo_157
    local k = math.min(1, dt * 3.5)
    o.vx = o.vx + (dx / d * sp - o.vx) * k
    o.vy = o.vy + (dy / d * sp - o.vy) * k
    o.x = o.x + o.vx * dt
    o.y = o.y + o.vy * dt
    local v = hyp(_G, o.vx, o.vy)
    o.wp = o.wp + v * dt / ANIM[__IX(o.kind)].stride
    o.mv = v > 1.5
    if __GT(o.vx, 1) then
        o.face = 1
    elseif __LT(o.vx, -1) then
        o.face = -1
    end
end
halt = function(____, o)
    o.vx = 0
    o.vy = 0
end
costOf = function(____, t) return math.floor(UNIT[__IX(t)].cost * 1.35 ^ G.bought[__IX(t)] + 0.5) end
outCount = function(____, b)
    local ____temp_169
    if b.type == "chick" then
        ____temp_169 = T(_G, "brood")
    else
        ____temp_169 = 0
    end
    return __ADD(1, ____temp_169) * __SHL(1, b.lvl - 1)
end
function mkEnt(self, kind, x, y, face, spd)
    return {
        kind = kind,
        x = x,
        y = y,
        ly = y,
        seed = math.random() * 10,
        dead = false,
        at = math.random() * 2,
        wp = math.random() * 4,
        atkT = -1,
        hf = 0,
        mv = false,
        face = face,
        muzzle = 0,
        vx = spd * face * 0.5,
        vy = 0
    }
end
function spawnUnit(self, ____type, r, tier)
    if tier == nil then
        tier = 1
    end
    if __GE(
        __LEN(G.units),
        400
    ) then
        return
    end
    local d = UNIT[__IX(____type)]
    local tm = TM[tier]
    local hm = (1 + 0.15 * T(_G, "hp")) * tm
    local dm = (1 + 0.15 * T(_G, "dmg")) * tm
    local y = rowY(_G, r) + rand(_G, -26, 26)
    __CM(
        G.units,
        "push",
        __TS__ObjectAssign(
            mkEnt(
                _G,
                ____type,
                SPAWN_X + rand(_G, 0, 12),
                y,
                1,
                d.spd
            ),
            {
                sk = __ADD(____type, tier),
                tier = tier,
                hp = d.hp * hm,
                dmg = d.dmg * dm,
                range = d.range * (tier == 3 and __T(d.ranged) and 1.25 or 1),
                spd = d.spd * TS[tier] * rand(_G, 0.9, 1.1),
                atk = d.atk,
                air = d.air,
                ranged = d.ranged,
                knock = d.knock,
                cd = rand(_G, 0, 0.5),
                rt = 0,
                tgt = NULL
            }
        )
    )
end
function spawnEnemy(self, ev)
    local d = ENEMY[__IX(ev.type)]
    local df = DF(_G)
    local sc = 1 + 0.15 * (G.L - 1)
    local hs = sc * DR(_G, df.hp, G.L)
    if not __T(SAVE.seen[__IX(ev.type)]) then
        SAVE.seen[__IX(ev.type)] = 1
        if ev.type ~= "rat" then
            toast(
                _G,
                ("新敌人：<b>" .. tostring(d.name)) .. "</b>（已收录图鉴）"
            )
        end
    end
    local ____mkEnt_result_181 = mkEnt(
        _G,
        ev.type,
        W + 18,
        laneY(_G, ev.lane) + (__T(d.boss) and 0 or rand(_G, -38, 38)),
        -1,
        d.spd
    )
    local ____temp_171 = d.hp * hs
    local ____temp_172 = d.hp * hs
    local ____temp_173 = d.dmg * (__T(d.boss) and 1 or sc) * DR(_G, df.dmg, G.L)
    local ____temp_174 = d.spd * df.spd * rand(_G, 0.9, 1.1)
    local ____d_atk_175 = d.atk
    local ____d_range_176 = d.range
    local ____d_gold_177 = d.gold
    local ____temp_178 = not not __T(d.fly)
    local ____temp_179 = not not __T(d.boss)
    local ____temp_180 = not not __T(d.elite)
    local ____jo_170 = d.armor
    if not __T(____jo_170) then
        ____jo_170 = 0
    end
    local e = __TS__ObjectAssign(
        ____mkEnt_result_181,
        {
            hp = ____temp_171,
            maxhp = ____temp_172,
            dmg = ____temp_173,
            spd = ____temp_174,
            atk = ____d_atk_175,
            range = ____d_range_176,
            gold = ____d_gold_177,
            fly = ____temp_178,
            boss = ____temp_179,
            elite = ____temp_180,
            armor = ____jo_170,
            ranged = not not __T(d.ranged),
            cd = 0,
            rt = 0,
            tgt = NULL
        }
    )
    if not __T(d.boss) and __GE(G.L, 2) and math.random() < df.mut * (1 + 0.04 * (G.L - 2)) then
        e.mut = true
        e.hp = e.hp * 3
        e.maxhp = e.maxhp * 3
        e.dmg = e.dmg * 1.8
        e.spd = e.spd * 1.35
        e.atk = e.atk * 0.7
        e.armor = 1 - (1 - e.armor) * 0.85
        e.gold = e.gold * 4
        if not __T(G.mutSeen) then
            G.mutSeen = true
            toast(_G, "<b>变异丧尸</b>出现！浑身泛绿光，血量、攻击、速度大幅强化")
        end
    end
    e.vx = -e.spd
    __CM(G.enemies, "push", e)
end
function burst(self, x, y, col, n, sp)
    if sp == nil then
        sp = 80
    end
    do
        local i = 0
        while __LT(i, n) and __LT(
            __LEN(G.parts),
            900
        ) do
            local a = math.random() * 6.28
            local v = rand(_G, sp * 0.3, sp)
            __CM(
                G.parts,
                "push",
                {
                    x = x,
                    y = y,
                    vx = math.cos(a) * v,
                    vy = math.sin(a) * v - 20,
                    life = rand(_G, 0.3, 0.7),
                    col = col
                }
            )
            i = i + 1
        end
    end
end
function frameOf(self, o)
    local ____jo_182 = o.sk
    if not __T(____jo_182) then
        ____jo_182 = o.kind
    end
    local SP = SPR[__IX(____jo_182)]
    local A = ANIM[__IX(o.kind)]
    if not (o.chT == nil) and __GT(o.chT, 0) and __T(SP.cheer) then
        return SP.cheer[__MOD(
            __TRUNC(o.chT * 8),
            4
        ) + 1]
    end
    if __GE(o.atkT, 0) then
        return SP.atk[math.min(
            3,
            __TRUNC(o.atkT / A.dur * 4)
        ) + 1]
    end
    if __T(o.mv) and not __T(A.hover) then
        return SP.walk[__MOD(
            __MOD(
                __TRUNC(o.wp),
                4
            ) + 4,
            4
        ) + 1]
    end
    return SP.idle[__MOD(
        __MOD(
            __TRUNC(__ADD(o.at * A.br, o.seed)),
            4
        ) + 4,
        4
    ) + 1]
end
function addDying(self, o)
    if __GT(
        __LEN(G.dying),
        260
    ) then
        __CM(G.dying, "shift")
    end
    local ____jo_183 = o.sk
    if not __T(____jo_183) then
        ____jo_183 = o.kind
    end
    local SP = SPR[__IX(____jo_183)]
    local ____frameOf_result_c_186 = frameOf(_G, o).c
    local ____o_x_187 = o.x
    local ____o_fly_184
    if __T(o.fly) then
        ____o_fly_184 = o.y - 27 * SC
    else
        ____o_fly_184 = o.y
    end
    local ____LT_result_188 = __LT(o.face, 0)
    local ____SP_ax_189 = SP.ax
    local ____SP_ay_190 = SP.ay
    local ____jo_185 = SP.sc
    if not __T(____jo_185) then
        ____jo_185 = 1
    end
    __CM(
        G.dying,
        "push",
        {
            c = ____frameOf_result_c_186,
            x = ____o_x_187,
            y = ____o_fly_184,
            flip = ____LT_result_188,
            ax = ____SP_ax_189,
            ay = ____SP_ay_190,
            sc = ____jo_185,
            t = 0,
            dur = __T(o.boss) and 1.4 or 0.45,
            fly = o.fly
        }
    )
end
function hitEnemy(self, e, dmg)
    if __T(e.dead) then
        return
    end
    if __T(e.armor) then
        dmg = dmg * (1 - e.armor)
    end
    e.hp = e.hp - dmg
    e.hf = 0.08
    if __LE(e.hp, 0) then
        e.dead = true
        G.kills = G.kills + 1
        stAdd(_G, "kills")
        stAdd(
            _G,
            __ADD("k_", e.kind)
        )
        if __T(e.elite) then
            stAdd(_G, "k_elite")
        end
        G.gold = G.gold + math.floor(e.gold * (1 + 0.4 * T(_G, "bounty")) * DF(_G).kg + math.random())
        addDecal(
            _G,
            "z",
            e.x,
            __ADD(e.y, 1),
            __T(e.boss) and 2.4 or ((e.kind == "brute" or e.kind == "beetle") and 1.3 or (__T(e.mut) and 1.2 or 1))
        )
        addDying(_G, e)
        burst(
            _G,
            e.x,
            e.y - 9,
            e.kind == "crow" and "#3a2e24" or (e.kind == "beetle" and "#b0bc8a" or "#8ef04a"),
            __T(e.boss) and 80 or 6
        )
        if e.kind == "crow" then
            burst(
                _G,
                e.x,
                e.y - 36,
                "#8a3a2e",
                4,
                60
            )
        end
        if e.kind == "rat" then
            burst(
                _G,
                e.x,
                e.y - 9,
                "#5e7a52",
                3,
                50
            )
        end
        if __T(e.boss) then
            G.shake = 1
            G.flash = 0.4
        end
    end
end
function hitUnit(self, u, dmg)
    if __T(u.dead) then
        return
    end
    if u.tier == 3 and u.kind == "goose" then
        dmg = dmg * 0.5
    end
    u.hp = u.hp - dmg
    u.hf = 0.08
    if __LE(u.hp, 0) then
        u.dead = true
        if u.kind == "cow" then
            carBoom(_G, u)
            return
        end
        addDecal(
            _G,
            "h",
            u.x,
            __ADD(u.y, 1),
            1
        )
        addDying(_G, u)
        burst(
            _G,
            u.x,
            u.y - 9,
            u.kind == "chick" and "#c0602e" or (u.kind == "rabbit" and "#3f7a2a" or (u.kind == "cow" and "#e8c040" or "#9aa2aa")),
            4,
            50
        )
    end
end
function startAtk(self, o, t)
    o.atkT = 0
    o.hit = false
    o.pend = t
end
function unitStrike(self, u)
    local t = u.pend
    if not __T(t) or __T(t.dead) then
        return
    end
    if __T(u.ranged) then
        local ____jo_191 = u.tier
        if not __T(____jo_191) then
            ____jo_191 = 2
        end
        local mz = MZ[____jo_191]
        u.mzx = mz[1]
        u.mzy = mz[2]
        if u.tier == 3 then
            do
                local k = 0
                while k < 3 do
                    __CM(
                        G.proj,
                        "push",
                        {
                            x = __ADD(u.x, mz[1] * u.face),
                            y = u.y - mz[2] + (k - 1) * 1.5,
                            t = t,
                            dmg = u.dmg * 0.65,
                            delay = k * 0.07
                        }
                    )
                    k = k + 1
                end
            end
        else
            __CM(
                G.proj,
                "push",
                {
                    x = __ADD(u.x, mz[1] * u.face),
                    y = u.y - mz[2],
                    t = t,
                    dmg = u.dmg
                }
            )
        end
        u.muzzle = 0.09
    else
        hitEnemy(_G, t, u.dmg)
        local ____ADD_result_193 = __ADD(u.x, 10.5 * u.face)
        local ____temp_194 = u.y - 13.5
        local ____u_face_195 = u.face
        local ____jo_192 = u.kind == "cow"
        if not __T(____jo_192) then
            ____jo_192 = u.tier == 3
        end
        __CM(G.fx, "push", {
            k = "slash",
            x = ____ADD_result_193,
            y = ____temp_194,
            dir = ____u_face_195,
            life = 0.16,
            max = 0.16,
            big = ____jo_192
        })
        if u.tier == 3 and (u.kind == "chick" or u.kind == "goose") then
            local R2 = u.kind == "chick" and 26 or 22
            local mul = u.kind == "chick" and 0.6 or 0.7
            local n = 0
            for ____, e in __TS__Iterator(G.enemies) do
                do
                    if e == t or __T(e.dead) or __T(e.fly) then
                        goto __continue857
                    end
                    if hyp(_G, e.x - t.x, e.y - t.y) < R2 then
                        hitEnemy(_G, e, u.dmg * mul)
                        if u.kind == "goose" then
                            if not __T(e.boss) then
                                e.slowT = 0.8
                            end
                            __CM(
                                G.fx,
                                "push",
                                {
                                    k = "bolt",
                                    pts = boltPath(
                                        _G,
                                        {
                                            {
                                                t.x,
                                                aimY(_G, t)
                                            },
                                            {
                                                e.x,
                                                aimY(_G, e)
                                            }
                                        }
                                    ),
                                    life = 0.16,
                                    max = 0.16
                                }
                            )
                            burst(
                                _G,
                                e.x,
                                aimY(_G, e),
                                "#d0fcff",
                                2,
                                40
                            )
                            n = n + 1
                            if n >= 2 then
                                break
                            end
                        end
                    end
                end
                ::__continue857::
            end
            if u.kind == "goose" then
                if not __T(t.boss) then
                    t.slowT = 0.8
                end
                burst(
                    _G,
                    t.x,
                    aimY(_G, t),
                    "#46e0e8",
                    4,
                    50
                )
            end
            if u.kind == "chick" then
                __CM(G.rings, "push", {
                    x = t.x,
                    y = t.y - 4,
                    life = 0.25,
                    max = 0.25,
                    col = "#e8c040",
                    rr = 16
                })
                burst(
                    _G,
                    t.x,
                    t.y - 2,
                    "#9a8a6a",
                    6,
                    60
                )
            end
        end
        if __T(u.knock) and not __T(t.boss) then
            t.x = t.x + (u.tier == 3 and 32 or 24)
            burst(
                _G,
                t.x,
                t.y - 6,
                "#ffb040",
                3,
                40
            )
        end
    end
end
function enemyStrike(self, e)
    local t = e.pend
    if __T(e.ranged) then
        local fence = t == "fence"
        if not fence and (not __T(t) or __T(t.dead)) then
            return
        end
        local ____fence_196
        if fence then
            ____fence_196 = FENCE_X + WALL_W + 4
        else
            ____fence_196 = t.x
        end
        local tx = ____fence_196
        local ____fence_197
        if fence then
            ____fence_197 = e.y - 14
        else
            ____fence_197 = t.y - 8
        end
        local ty = ____fence_197
        local sx = __ADD(e.x, 8 * e.face)
        local sy = e.y - 18
        __CM(
            G.ep,
            "push",
            {
                x = sx,
                y = sy,
                sx = sx,
                sy = sy,
                tx = tx,
                ty = ty,
                k = 0,
                dur = math.max(
                    0.25,
                    hyp(_G, tx - sx, ty - sy) / 170
                ),
                dmg = e.dmg,
                fence = fence
            }
        )
        return
    end
    if t == "fence" then
        damageFence(_G, e.dmg)
        if __T(e.fly) then
            __CM(G.fx, "push", {
                k = "slash",
                x = FENCE_X + WALL_W + 8,
                y = e.y - 22,
                dir = -1,
                life = 0.16,
                max = 0.16,
                red = true
            })
            burst(
                _G,
                FENCE_X + WALL_W + 4,
                e.y - 20,
                "#5a3a20",
                3,
                40
            )
        else
            __CM(G.fx, "push", {
                k = "slash",
                x = e.x - 10.5,
                y = e.y - 13.5,
                dir = -1,
                life = 0.16,
                max = 0.16,
                red = true
            })
            if __T(e.boss) then
                G.shake = 0.5
                __CM(G.rings, "push", {
                    x = e.x - 30,
                    y = e.y,
                    life = 0.4,
                    max = 0.4,
                    col = "#8ef04a"
                })
            end
        end
        return
    end
    if __T(e.boss) then
        for ____, u in __TS__Iterator(G.units) do
            if not __T(u.dead) and math.abs(u.x - e.x) < 62 and math.abs(u.y - e.y) < 56 then
                hitUnit(_G, u, e.dmg)
            end
        end
        G.shake = 0.5
        burst(
            _G,
            e.x - 10,
            e.y,
            "#8ef04a",
            14,
            100
        )
        __CM(G.rings, "push", {
            x = e.x,
            y = e.y,
            life = 0.4,
            max = 0.4,
            col = "#8ef04a"
        })
        return
    end
    if __T(t) and not __T(t.dead) then
        hitUnit(_G, t, e.dmg)
        __CM(
            G.fx,
            "push",
            {
                k = "slash",
                x = __ADD(e.x, 9 * e.face),
                y = e.y - 13.5,
                dir = e.face,
                life = 0.14,
                max = 0.14,
                red = true
            }
        )
    end
end
---
-- @type {(e:any)=>number}
aimY = function(____, e) return e.y - (__T(e.fly) and 39 or 12) * SC end
turSY = function(____, tu, y)
    local ____temp_200
    if tu.k == "tesla" then
        ____temp_200 = __ADD(y, 4) - (86 - TESTOP(_G, tu.lvl)) * KT
    else
        local ____temp_199
        if tu.k == "flame" then
            ____temp_199 = __ADD(y, 4) - (86 - FLTOP(_G, tu.lvl)) * KT
        else
            ____temp_199 = __ADD(y, 2)
        end
        ____temp_200 = ____temp_199
    end
    return ____temp_200
end
function updTurrets(self, dt)
    do
        local i = 0
        while i < 5 do
            do
                local tu = G.tur[i + 1]
                if not __T(tu) then
                    goto __continue889
                end
                tu.cd = tu.cd - dt
                tu.rec = math.max(0, tu.rec - dt)
                tu.mz = math.max(0, tu.mz - dt)
                tu.glow = math.max(0, tu.glow - dt)
                tu.rt = tu.rt - dt
                tu.fire = math.max(0, tu.fire - dt)
                local k = tu.k
                local R = TT[__IX(k)].range
                local y = laneY(_G, i)
                local ox = TURX
                local sy = turSY(_G, tu, y)
                if __LE(tu.rt, 0) or not __T(tu.tgt) or __T(tu.tgt.dead) then
                    tu.rt = 0.25
                    local best = NULL
                    local bx = 1000000000
                    for ____, e in __TS__Iterator(G.enemies) do
                        do
                            if __T(e.dead) or k == "flame" and __T(e.fly) then
                                goto __continue892
                            end
                            local dx = e.x - ox
                            local dy = aimY(_G, e) - sy
                            if dx < 0 or dx * dx + dy * dy > R * R then
                                goto __continue892
                            end
                            if __LT(e.x, bx) then
                                bx = e.x
                                best = e
                            end
                        end
                        ::__continue892::
                    end
                    tu.tgt = best
                end
                local t = tu.tgt
                if k == "tesla" then
                    if __T(t) and not __T(t.dead) and __LE(tu.cd, 0) then
                        tu.cd = 1.3
                        tu.glow = 0.25
                        local hits = {t}
                        local dm = 7 * turMult(_G, tu.lvl)
                        local last = t
                        do
                            local n = 0
                            while __LT(
                                n,
                                __ADD(1, tu.lvl)
                            ) do
                                local nb = NULL
                                local bd = 80 * 80
                                for ____, e in __TS__Iterator(G.enemies) do
                                    do
                                        if __T(e.dead) or __TS__ArrayIncludes(hits, e) then
                                            goto __continue901
                                        end
                                        local dx = e.x - last.x
                                        local dy = e.y - last.y
                                        local d = dx * dx + dy * dy
                                        if d < bd then
                                            bd = d
                                            nb = e
                                        end
                                    end
                                    ::__continue901::
                                end
                                if not __T(nb) then
                                    break
                                end
                                hits[#hits + 1] = nb
                                last = nb
                                n = n + 1
                            end
                        end
                        local pts = __TS__ArrayConcat(
                            {{ox, sy}},
                            __TS__ArrayMap(
                                hits,
                                function(____, e) return {
                                    e.x,
                                    aimY(_G, e)
                                } end
                            )
                        )
                        __TS__ArrayForEach(
                            hits,
                            function(____, e, j)
                                hitEnemy(_G, e, dm * 0.85 ^ j)
                                burst(
                                    _G,
                                    e.x,
                                    aimY(_G, e),
                                    "#d0fcff",
                                    3,
                                    50
                                )
                            end
                        )
                        __CM(
                            G.fx,
                            "push",
                            {
                                k = "bolt",
                                pts = boltPath(_G, pts),
                                life = 0.2,
                                max = 0.2
                            }
                        )
                    end
                    goto __continue889
                end
                if __T(t) and not __T(t.dead) then
                    local want = clamp(
                        _G,
                        math.atan(
                            aimY(_G, t) - sy,
                            t.x - ox
                        ),
                        -1.05,
                        1.05
                    )
                    local df = want - tu.ang
                    tu.ang = tu.ang + clamp(
                        _G,
                        df,
                        __TS__Number(-dt) * 5,
                        dt * 5
                    )
                    if k == "gun" and __LE(tu.cd, 0) and math.abs(df) < 0.25 then
                        tu.cd = 0.6
                        tu.rec = 0.1
                        tu.mz = 0.07
                        __CM(
                            G.proj,
                            "push",
                            {
                                x = ox + math.cos(tu.ang) * 20,
                                y = __ADD(
                                    sy,
                                    math.sin(tu.ang) * 20
                                ),
                                t = t,
                                dmg = 3 * turMult(_G, tu.lvl),
                                tur = true
                            }
                        )
                    end
                    if k == "missile" and __LE(tu.cd, 0) and math.abs(df) < 0.3 and not __T(tu.salvo) then
                        tu.cd = 3.2
                        tu.salvo = tu.lvl * 2
                        tu.st = 0
                    end
                    if k == "flame" and math.abs(df) < 0.35 then
                        tu.fire = 0.2
                        if __LE(tu.cd, 0) then
                            tu.cd = 0.15
                            local dm = 0.7 * turMult(_G, tu.lvl)
                            for ____, e in __TS__Iterator(G.enemies) do
                                do
                                    if __T(e.dead) or __T(e.fly) then
                                        goto __continue913
                                    end
                                    local dx = e.x - ox
                                    local dy = aimY(_G, e) - sy
                                    local d = hyp(_G, dx, dy)
                                    if __LT(d, R) and math.abs(math.atan(dy, dx) - tu.ang) < 0.42 then
                                        hitEnemy(_G, e, dm)
                                    end
                                end
                                ::__continue913::
                            end
                        end
                        local ____temp_201
                        if __GE(tu.lvl, 3) then
                            ____temp_201 = {-2.25, 2.25}
                        else
                            ____temp_201 = {0}
                        end
                        local nz = ____temp_201
                        for ____, o in ipairs(nz) do
                            do
                                local n = 0
                                while n < 2 and __LT(
                                    __LEN(G.parts),
                                    900
                                ) do
                                    local a = __ADD(
                                        tu.ang,
                                        rand(_G, -0.3, 0.3)
                                    )
                                    local v = rand(_G, 130, 190)
                                    local nx = -math.sin(tu.ang) * o
                                    local ny = math.cos(tu.ang) * o
                                    __CM(
                                        G.parts,
                                        "push",
                                        {
                                            x = ox + math.cos(tu.ang) * 17 + nx,
                                            y = __ADD(
                                                __ADD(
                                                    sy,
                                                    math.sin(tu.ang) * 17
                                                ),
                                                ny
                                            ),
                                            vx = math.cos(a) * v,
                                            vy = math.sin(a) * v,
                                            life = rand(_G, 0.45, 0.75) * (R / 170),
                                            col = "#ffb040",
                                            g = -30,
                                            fire = true
                                        }
                                    )
                                    n = n + 1
                                end
                            end
                        end
                    end
                else
                    tu.ang = tu.ang + (0 - tu.ang) * math.min(1, dt * 2)
                end
                if __GT(tu.salvo, 0) then
                    tu.st = tu.st - dt
                    if __LE(tu.st, 0) then
                        tu.st = 0.12
                        tu.salvo = tu.salvo - 1
                        tu.rec = 0.1
                        if __T(t) and not __T(t.dead) then
                            local a = __ADD(
                                tu.ang,
                                rand(_G, -0.2, 0.2)
                            )
                            __CM(
                                G.rk,
                                "push",
                                {
                                    x = ox + math.cos(tu.ang) * 16,
                                    y = __ADD(
                                        sy,
                                        math.sin(tu.ang) * 16
                                    ),
                                    vx = math.cos(a) * 90,
                                    vy = math.sin(a) * 90 - 40,
                                    t = t,
                                    tx = t.x,
                                    ty = aimY(_G, t),
                                    dmg = 7 * turMult(_G, tu.lvl),
                                    life = 3
                                }
                            )
                        else
                            tu.salvo = 0
                        end
                    end
                end
            end
            ::__continue889::
            i = i + 1
        end
    end
end
function updRockets(self, dt)
    for ____, a in __TS__Iterator(G.ep) do
        P(
            _G,
            "#2a5a12",
            a.x - 2.5,
            a.y - 2.5,
            5,
            5
        )
        P(
            _G,
            "#b8ff50",
            a.x - 1.5,
            a.y - 2,
            3,
            3
        )
        P(
            _G,
            "#f0ffc0",
            a.x - 1,
            a.y - 1.5,
            1,
            1
        )
    end
    for ____, r in __TS__Iterator(G.rk) do
        do
            if __GT(r.delay, 0) then
                r.delay = r.delay - dt
                r.a = math.atan(r.vy, r.vx)
                goto __continue929
            end
            r.life = r.life - dt
            if __T(r.t) and not __T(r.t.dead) then
                r.tx = r.t.x
                r.ty = aimY(_G, r.t)
            end
            local dx = r.tx - r.x
            local dy = r.ty - r.y
            local ____jo_202 = hyp(_G, dx, dy)
            if not __T(____jo_202) then
                ____jo_202 = 1
            end
            local d = ____jo_202
            local kk = math.min(1, dt * 3.2)
            r.vx = r.vx + (dx / d * 300 - r.vx) * kk
            r.vy = r.vy + (dy / d * 300 - r.vy) * kk
            r.x = r.x + r.vx * dt
            r.y = r.y + r.vy * dt
            r.a = math.atan(r.vy, r.vx)
            if __LT(
                __LEN(G.parts),
                900
            ) then
                __CM(
                    G.parts,
                    "push",
                    {
                        x = r.x - math.cos(r.a) * 4,
                        y = r.y - math.sin(r.a) * 4,
                        vx = rand(_G, -6, 6),
                        vy = rand(_G, -6, 6),
                        life = 0.5,
                        col = "#7a6a5a",
                        g = 0
                    }
                )
            end
            if d < 8 or __LE(r.life, 0) then
                r.dead = true
                for ____, e in __TS__Iterator(G.enemies) do
                    do
                        if __T(e.dead) then
                            goto __continue934
                        end
                        local dd = hyp(
                            _G,
                            e.x - r.x,
                            aimY(_G, e) - r.y
                        )
                        if dd < 38 then
                            hitEnemy(_G, e, r.dmg * (1 - dd / 76))
                        end
                    end
                    ::__continue934::
                end
                burst(
                    _G,
                    r.x,
                    r.y,
                    "#ffb040",
                    10,
                    90
                )
                burst(
                    _G,
                    r.x,
                    r.y,
                    "#5a4a3a",
                    6,
                    60
                )
                __CM(G.rings, "push", {
                    x = r.x,
                    y = r.y,
                    life = 0.3,
                    max = 0.3,
                    col = "#ff8a3a",
                    rr = 26
                })
            end
        end
        ::__continue929::
    end
    G.rk = __CM(
        G.rk,
        "filter",
        function(____, r) return not __T(r.dead) end
    )
    for ____, a in __TS__Iterator(G.ep) do
        a.k = a.k + dt / a.dur
        local kk = math.min(1, a.k)
        a.x = __ADD(a.sx, (a.tx - a.sx) * kk)
        a.y = __ADD(a.sy, (a.ty - a.sy) * kk) - math.sin(kk * math.pi) * 22
        if __LT(
            __LEN(G.parts),
            900
        ) and math.random() < 0.5 then
            __CM(
                G.parts,
                "push",
                {
                    x = a.x,
                    y = a.y,
                    vx = rand(_G, -8, 8),
                    vy = rand(_G, -5, 10),
                    life = 0.3,
                    col = "#8ad040"
                }
            )
        end
        if __GE(a.k, 1) then
            a.dead = true
            if __T(a.fence) then
                damageFence(_G, a.dmg)
            else
                for ____, u in __TS__Iterator(G.units) do
                    if not __T(u.dead) and hyp(_G, u.x - a.tx, u.y - 8 - a.ty) < 18 then
                        hitUnit(_G, u, a.dmg)
                    end
                end
            end
            burst(
                _G,
                a.tx,
                a.ty,
                "#b8ff50",
                10,
                70
            )
            __CM(
                G.rings,
                "push",
                {
                    x = a.tx,
                    y = __ADD(a.ty, 4),
                    life = 0.25,
                    max = 0.25,
                    col = "#8ad040",
                    rr = 14
                }
            )
        end
    end
    G.ep = __CM(
        G.ep,
        "filter",
        function(____, a) return not __T(a.dead) end
    )
end
function update(self, dt)
    G.t = G.t + dt
    G.banter = G.banter - dt
    G.shake = math.max(0, G.shake - dt * 3)
    G.flash = math.max(0, G.flash - dt)
    G.hitFlash = math.max(0, G.hitFlash - dt)
    G.slow = math.max(0, G.slow - dt)
    do
        local bw = bossWarnT(_G)
        if bw > 0 and bw < WARN_LEAD and math.random() < dt * 1.2 then
            G.shake = math.max(G.shake, 0.35)
        end
    end
    G.cdP = math.max(0, G.cdP - dt)
    G.cdS = math.max(0, G.cdS - dt)
    while __LT(
        G.evI,
        __LEN(G.events)
    ) and __LE(
        G.events[__IX(G.evI)].t,
        G.t
    ) do
        local ____spawnEnemy_207 = spawnEnemy
        local ____G_206 = _G
        local ____G_203, ____evI_204 = G, "evI"
        local ____G_evI_205 = ____G_203[____evI_204]
        ____G_203[____evI_204] = ____G_evI_205 + 1
        ____spawnEnemy_207(____G_206, G.events[____G_evI_205 + 1])
    end
    do
        local r = 0
        while r < ROWS do
            do
                local c = 0
                while c < COLS do
                    do
                        local b = G.grid[r + 1][c + 1]
                        if not __T(b) then
                            goto __continue957
                        end
                        local d = UNIT[__IX(b.type)]
                        if __T(G.cheer) then
                            local ____jo_208 = b.pulse
                            if not __T(____jo_208) then
                                ____jo_208 = 0
                            end
                            b.pulse = math.max(0, ____jo_208 - dt)
                            goto __continue957
                        end
                        b.timer = b.timer + dt
                        if __GE(b.timer, d.every) then
                            b.timer = b.timer - d.every
                            b.pulse = 0.3
                            local n = outCount(_G, b)
                            do
                                local i = 0
                                while i < n do
                                    spawnUnit(_G, b.type, r, b.lvl)
                                    i = i + 1
                                end
                            end
                        end
                        local ____jo_209 = b.pulse
                        if not __T(____jo_209) then
                            ____jo_209 = 0
                        end
                        b.pulse = math.max(0, ____jo_209 - dt)
                    end
                    ::__continue957::
                    c = c + 1
                end
            end
            r = r + 1
        end
    end
    fill(_G, EB, G.enemies)
    fill(_G, UB, G.units)
    local function groundOnly(____, e)
        return not __T(e.fly)
    end
    for ____, u in __TS__Iterator(G.units) do
        do
            if __T(u.dead) then
                goto __continue964
            end
            local A = ANIM[__IX(u.kind)]
            u.cd = u.cd - dt
            u.rt = u.rt - dt
            u.at = u.at + dt
            u.hf = math.max(0, u.hf - dt)
            u.mv = false
            if __T(u.muzzle) then
                u.muzzle = math.max(0, u.muzzle - dt)
            end
            if u.kind == "cow" and math.random() < dt * 5 and __LT(
                __LEN(G.parts),
                900
            ) then
                __CM(
                    G.parts,
                    "push",
                    {
                        x = u.x - 20 * u.face,
                        y = u.y - 29,
                        vx = -12 * u.face + rand(_G, -4, 4),
                        vy = -18,
                        life = 0.6,
                        col = "#5a6068",
                        g = 0
                    }
                )
            end
            if u.kind == "cow" and u.tier == 3 then
                u.cn = (u.cn == nil and 1 or u.cn) - dt
                if __LE(u.cn, 0) then
                    local tg = nearest(
                        _G,
                        EB,
                        u.x,
                        u.y,
                        190,
                        groundOnly
                    )
                    if __T(tg) then
                        u.cn = 2.4
                        local ox = __ADD(u.x, 48 * u.face)
                        local oy = u.y - 30
                        for ____, ____value in ipairs({{0, 0}, {3.75, 0.12}}) do
                            local yo = ____value[1]
                            local dl = ____value[2]
                            __CM(
                                G.rk,
                                "push",
                                {
                                    x = ox,
                                    y = oy + yo,
                                    vx = u.face * 150,
                                    vy = -50 + yo * 4,
                                    t = tg,
                                    tx = tg.x,
                                    ty = aimY(_G, tg),
                                    dmg = u.dmg * 0.75,
                                    life = 3,
                                    delay = dl
                                }
                            )
                        end
                        burst(
                            _G,
                            ox,
                            oy,
                            "#fff0a0",
                            7,
                            70
                        )
                        burst(
                            _G,
                            ox,
                            oy + 4,
                            "#ff8a3a",
                            5,
                            50
                        )
                        if not __GE(u.atkT, 0) then
                            u.atkT = 0
                            u.hit = true
                        end
                    else
                        u.cn = 0.5
                    end
                end
            end
            if __T(G.cheer) then
                halt(_G, u)
                u.atkT = -1
                if u.chT == nil then
                    u.chT = -math.random() * 0.35
                end
                u.chT = u.chT + dt
                if __GT(u.chT, 0) and u.kind ~= "cow" and math.random() < dt * 1.6 and __LT(
                    __LEN(G.parts),
                    900
                ) then
                    __CM(
                        G.parts,
                        "push",
                        {
                            x = __ADD(
                                u.x,
                                rand(_G, -6, 6)
                            ),
                            y = u.y - 44 * SC,
                            vx = rand(_G, -10, 10),
                            vy = -34,
                            life = 0.7,
                            col = ({"#ffd84a", "#ff8a3a", "#8ae0ff", "#ffffff"})[__TRUNC(math.random() * 4) + 1],
                            g = 40
                        }
                    )
                end
                goto __continue964
            end
            if __GE(u.atkT, 0) then
                halt(_G, u)
                u.atkT = u.atkT + dt
                if not __T(u.hit) and __GE(u.atkT, A.hit) then
                    u.hit = true
                    unitStrike(_G, u)
                end
                if __GE(u.atkT, A.dur) then
                    u.atkT = -1
                end
                goto __continue964
            end
            if __LE(u.rt, 0) or not __T(u.tgt) or __T(u.tgt.dead) then
                u.rt = 0.3
                local ____nearest_212 = nearest
                local ____array_211 = __TS__SparseArrayNew(
                    _G,
                    EB,
                    u.x,
                    u.y,
                    __T(u.ranged) and 180 or 110
                )
                local ____u_air_210
                if __T(u.air) then
                    ____u_air_210 = NULL
                else
                    ____u_air_210 = groundOnly
                end
                __TS__SparseArrayPush(____array_211, ____u_air_210)
                u.tgt = ____nearest_212(__TS__SparseArraySpread(____array_211))
                if not __T(u.tgt) then
                    u.rt = 0.8 + math.random() * 0.4
                    local ____nearest_215 = nearest
                    local ____array_214 = __TS__SparseArrayNew(
                        _G,
                        EB,
                        u.x,
                        u.y,
                        340
                    )
                    local ____u_air_213
                    if __T(u.air) then
                        ____u_air_213 = NULL
                    else
                        ____u_air_213 = groundOnly
                    end
                    __TS__SparseArrayPush(____array_214, ____u_air_213)
                    u.tgt = ____nearest_215(__TS__SparseArraySpread(____array_214))
                end
            end
            local t = u.tgt
            if __T(t) and not __T(t.dead) then
                local dx = t.x - u.x
                local dy = t.y - u.y
                local ____jo_216 = hyp(_G, dx, dy)
                if not __T(____jo_216) then
                    ____jo_216 = 1
                end
                local d = ____jo_216
                local reach = __ADD(
                    u.range,
                    __T(t.boss) and 36 or 9
                )
                if __GT(d, reach) then
                    steer(
                        _G,
                        u,
                        dx,
                        dy,
                        u.spd,
                        dt
                    )
                else
                    halt(_G, u)
                    if __LE(u.cd, 0) then
                        u.cd = u.atk
                        u.face = dx >= 0 and 1 or -1
                        startAtk(_G, u, t)
                    end
                end
            else
                steer(
                    _G,
                    u,
                    1,
                    clamp(_G, (u.ly - u.y) / 60, -0.4, 0.4),
                    u.spd,
                    dt
                )
            end
            if __GT(u.x, W + 30) then
                u.dead = true
                goto __continue964
            end
            u.y = clamp(_G, u.y, FIELD_T + 24, FIELD_B - 6)
        end
        ::__continue964::
    end
    local sf = __GT(G.slow, 0) and 0.4 or 1
    for ____, e in __TS__Iterator(G.enemies) do
        do
            if __T(e.dead) then
                goto __continue990
            end
            local A = ANIM[__IX(e.kind)]
            e.cd = e.cd - dt
            e.at = e.at + dt * (__GT(G.slow, 0) and 0.5 or 1)
            e.hf = math.max(0, e.hf - dt)
            e.mv = false
            if __GE(e.atkT, 0) then
                halt(_G, e)
                e.atkT = e.atkT + dt * sf
                if not __T(e.hit) and __GE(e.atkT, A.hit) then
                    e.hit = true
                    enemyStrike(_G, e)
                end
                if __GE(e.atkT, A.dur) then
                    e.atkT = -1
                end
                goto __continue990
            end
            if __GT(e.slowT, 0) then
                e.slowT = e.slowT - dt
            end
            local sp = e.spd * sf * (__GT(e.slowT, 0) and 0.4 or 1)
            local stopX = FENCE_X + WALL_W + 14 + (__T(e.boss) and 45 or 0) + (__T(e.ranged) and 70 or 0)
            if __T(e.fly) then
                if __GT(e.x, stopX) then
                    steer(
                        _G,
                        e,
                        -1,
                        0,
                        sp,
                        dt
                    )
                else
                    halt(_G, e)
                    if __LE(e.cd, 0) then
                        e.cd = e.atk
                        e.face = -1
                        startAtk(_G, e, "fence")
                    end
                end
                goto __continue990
            end
            e.rt = e.rt - dt
            if __LE(e.rt, 0) or not __T(e.tgt) or __T(e.tgt.dead) then
                e.rt = 0.3
                e.tgt = nearest(
                    _G,
                    UB,
                    e.x,
                    e.y,
                    math.max(
                        __T(e.boss) and 84 or 64,
                        __ADD(e.range, 30)
                    )
                )
            end
            local t = e.tgt
            if __T(t) and not __T(t.dead) then
                local dx = t.x - e.x
                local dy = t.y - e.y
                local ____jo_217 = hyp(_G, dx, dy)
                if not __T(____jo_217) then
                    ____jo_217 = 1
                end
                local d = ____jo_217
                local reach = __ADD(
                    e.range,
                    __T(e.boss) and 30 or 6
                )
                if __GT(d, reach) then
                    steer(
                        _G,
                        e,
                        dx,
                        dy,
                        sp,
                        dt
                    )
                else
                    halt(_G, e)
                    if __LE(e.cd, 0) then
                        e.cd = e.atk
                        e.face = dx >= 0 and 1 or -1
                        startAtk(_G, e, t)
                    end
                end
            elseif __GT(e.x, stopX) then
                steer(
                    _G,
                    e,
                    -1,
                    0,
                    sp,
                    dt
                )
            else
                halt(_G, e)
                if __LE(e.cd, 0) then
                    e.cd = e.atk
                    e.face = -1
                    startAtk(_G, e, "fence")
                end
            end
            e.y = clamp(_G, e.y, FIELD_T + 24, FIELD_B - 6)
        end
        ::__continue990::
    end
    updTurrets(_G, dt)
    updRockets(_G, dt)
    for ____, p in __TS__Iterator(G.proj) do
        do
            if __GT(p.delay, 0) then
                p.delay = p.delay - dt
                goto __continue1009
            end
            local t = p.t
            if __T(t.dead) then
                p.dead = true
                goto __continue1009
            end
            local dx = t.x - p.x
            local dy = aimY(_G, t) - p.y
            local d = hyp(_G, dx, dy)
            if d < 10 then
                hitEnemy(_G, t, p.dmg)
                p.dead = true
                burst(
                    _G,
                    p.x,
                    p.y,
                    __T(p.tur) and "#ffb040" or "#ffd070",
                    __T(p.tur) and 4 or 2,
                    40
                )
            else
                local v = __T(p.tur) and 480 or 340
                p.x = p.x + dx / d * v * dt
                p.y = p.y + dy / d * v * dt
                p.a = math.atan(dy, dx)
            end
        end
        ::__continue1009::
    end
    for ____, q in __TS__Iterator(G.parts) do
        q.x = q.x + q.vx * dt
        q.y = q.y + q.vy * dt
        q.vy = q.vy + (q.g == nil and 160 or q.g) * dt
        if __T(q.fire) then
            q.vx = q.vx * (1 - dt * 2)
            q.vy = q.vy * (1 - dt * 2)
        end
        q.life = q.life - dt
    end
    for ____, g in __TS__Iterator(G.rings) do
        g.life = g.life - dt
    end
    for ____, g in __TS__Iterator(G.fx) do
        g.life = g.life - dt
    end
    for ____, g in __TS__Iterator(G.dying) do
        g.t = g.t + dt
    end
    for ____, d in __TS__Iterator(G.decals) do
        if __LT(d.t, 1) then
            d.t = d.t + dt
        end
    end
    G.units = __CM(
        G.units,
        "filter",
        function(____, u) return not __T(u.dead) end
    )
    G.enemies = __CM(
        G.enemies,
        "filter",
        function(____, e) return not __T(e.dead) end
    )
    G.proj = __CM(
        G.proj,
        "filter",
        function(____, p) return not __T(p.dead) end
    )
    G.parts = __CM(
        G.parts,
        "filter",
        function(____, q) return __GT(q.life, 0) end
    )
    G.rings = __CM(
        G.rings,
        "filter",
        function(____, g) return __GT(g.life, 0) end
    )
    G.fx = __CM(
        G.fx,
        "filter",
        function(____, g) return __GT(g.life, 0) end
    )
    G.dying = __CM(
        G.dying,
        "filter",
        function(____, g) return __LT(g.t, g.dur) end
    )
    G.statT = G.statT - dt
    if __LE(G.statT, 0) then
        G.statT = 0.5
        local huts = __CM(
            __CM(G.grid, "flat"),
            "filter",
            function(____, x) return not not __T(x) end
        )
        local tus = __CM(
            G.tur,
            "filter",
            function(____, x) return not not __T(x) end
        )
        stMax(
            _G,
            "armyMax",
            __LEN(G.units)
        )
        stMax(
            _G,
            "hutMax",
            __LEN(huts)
        )
        if __T(__CM(
            huts,
            "some",
            function(____, b) return __GE(b.lvl, 3) end
        )) then
            stMax(_G, "hut3", 1)
        end
        stMax(
            _G,
            "turMax",
            __LEN(tus)
        )
        stMax(
            _G,
            "turKinds",
            (function()
                local o = {}
                for ____, t in __TS__Iterator(tus) do
                    o[__IX(t.k)] = 1
                end
                return #__TS__ObjectKeys(o)
            end)(_G)
        )
        if __T(__CM(
            tus,
            "some",
            function(____, t) return __GE(t.lvl, 3) end
        )) then
            stMax(_G, "tur3", 1)
        end
        checkAch(_G)
    end
    if not __T(G.over) then
        if __LE(G.fence, 0) then
            G.over = true
            G.won = false
            G.endT = 1.2
        elseif __GE(
            G.evI,
            __LEN(G.events)
        ) and __LEN(G.enemies) == 0 then
            G.over = true
            G.won = true
            G.endT = 3.2
            G.cheer = true
        end
    else
        G.endT = G.endT - dt
        if __LE(G.endT, 0) and state == "play" then
            finish(_G)
        end
    end
end
function throwPumpkin(self, x, y)
    local dmg = 40 * (1 + 0.2 * T(_G, "dmg"))
    local k0 = G.kills
    for ____, e in __TS__Iterator(G.enemies) do
        local dx = e.x - x
        local dy = e.y - y
        if dx * dx + dy * dy < 68 * 68 then
            hitEnemy(_G, e, dmg)
        end
    end
    stMax(_G, "strikeMax", G.kills - k0)
    __CM(G.rings, "push", {
        x = x,
        y = y,
        life = 0.45,
        max = 0.45,
        col = "#ffb040",
        beam = true
    })
    burst(
        _G,
        x,
        y,
        "#ffb040",
        30,
        140
    )
    burst(
        _G,
        x,
        y,
        "#5a4a3a",
        16,
        100
    )
    burst(
        _G,
        x,
        y,
        "#fff0a0",
        10,
        60
    )
    G.cdP = 15
    G.armed = false
    G.shake = 0.6
end
function storm(self)
    for ____, e in __TS__Iterator(G.enemies) do
        hitEnemy(
            _G,
            e,
            5 * (1 + 0.2 * T(_G, "dmg"))
        )
    end
    G.slow = 5
    G.cdS = 28
    G.flash = 0.5
end
UC = {
    bg = "#0b0e12",
    ink = "#e6eef0",
    panel = "#1a2026",
    edge = "#05080a",
    inner = "#2a323a",
    gold = "#e8c040",
    rust = "#c0602e",
    leaf = "#8ef04a",
    muted = "#8a96a0",
    dim = "#46505a",
    cyan = "#46e0e8",
    dark = "#11161b"
}
BTNC = {[""] = UC.gold, alt = UC.leaf, cy = UC.cyan, ghost = UC.dim}
GUI = {
    screen = NULL,
    hits = {},
    press = NULL,
    scrollY = 0,
    scrollMax = 0,
    view = NULL,
    toastQ = {},
    toastT = 0,
    toastCur = NULL,
    ask = NULL,
    codexFi = 0,
    codexAcc = 0
}
OVS = {
    "menu",
    "select",
    "shop",
    "result",
    "codex",
    "ach",
    "help",
    "settings",
    "pause",
    "slots"
}
pickL = 1
backTo = "menu"
resultInfo = NULL
hasProg = function() return not not (__T(SAVE.battle) or __T(SAVE.camp) or SAVE.maxL > 1 or SAVE.seeds > 0 or __TS__ArraySome(
    __TS__ObjectKeys(SAVE.tal),
    function(____, k) return __GT(SAVE.tal[k], 0) end
)) end
function tickToast(self, dt)
    if GUI.toastT > 0 then
        GUI.toastT = GUI.toastT - dt
        if GUI.toastT <= 0 then
            GUI.toastCur = NULL
        end
    end
    if __T(#GUI.toastQ) and GUI.toastT <= 0 then
        GUI.toastCur = table.remove(GUI.toastQ, 1)
        GUI.toastT = 2.6
    end
end
CATS = {
    {"build", "建筑"},
    {"troop", "兵员"},
    {"def", "防御"},
    {"logi", "后勤"},
    {"skill", "技能"}
}
shopCat = "build"
canBuy = function(____, t)
    local r = T(_G, t.id)
    local ____ja_269 = __LT(r, t.max)
    if __T(____ja_269) then
        local ____jo_270 = not __T(t.req)
        if not __T(____jo_270) then
            ____jo_270 = __GT(
                T(_G, t.req),
                0
            )
        end
        ____ja_269 = ____jo_270
    end
    local ____ja_271 = ____ja_269
    if __T(____ja_271) then
        ____ja_271 = SAVE.seeds >= t.cost * __ADD(r, 1)
    end
    return ____ja_271
end
ELIST = {
    "rat",
    "runner",
    "crawler",
    "beetle",
    "crow",
    "spitter",
    "brute",
    "king"
}
CTABS = {{"unit", "我方"}, {"enemy", "敌方"}, {"tur", "炮塔"}, {"hut", "营房"}}
codexTab = "unit"
darkCache = __TS__New(Map)
trimCache = __TS__New(Map)
trimC = function(____, c)
    if not trimCache:has(c) then
        trimCache:set(
            c,
            trim(_G, c)
        )
    end
    return trimCache:get(c)
end
darkOf = function(____, c)
    if not darkCache:has(c) then
        darkCache:set(
            c,
            tint(_G, c, "#05080a")
        )
    end
    return darkCache:get(c)
end
spdTag = function(____, v) return __GE(v, 45) and "极快" or (__GE(v, 28) and "快" or (__GE(v, 17) and "中等" or (__GE(v, 10) and "慢" or "极慢"))) end
DEV_CODEX_ALL = true
HELP = {
    {"建营房：", "在底栏选营房类型，点左侧空地基建造。营房会定时派兵出门迎战。"},
    {"合并升级：", "把营房拖到同类同级的营房上合并，最高 3 级，出兵数 1 → 2 → 4，外观也会变化。"},
    {"拆除：", "把营房拖到底栏松手，返还一半造价。"},
    {"炮塔：", "点围墙上的黄黑条纹空位，从机枪塔、火焰塔、电弧塔、火箭塔里选一座，最多 5 座。点已有炮塔升级，最高 3 级。"},
    {"技能：", "迫击炮点战场呼叫炮击，范围爆炸；震爆弹让全场敌人减速受伤。需先在避难所升级里解锁。"},
    {"跨夜保留：", "守住一夜，营房和炮塔都保留到下一夜；失守则恢复到这一夜开始时的样子。"},
    {"芯片：", "消灭敌人、过关和达成成就都能拿芯片，用于避难所升级。"}
}
SLOTN = 3
slotKey = function(____, n) return __ADD(KEY .. "-slot", n) end
slotsFrom = "menu"
readSlot = function(____, n)
    local s = PF_storeGet(slotKey(_G, n))
    if not __T(s) then
        return NULL
    end
    do
        local function ____catch(e)
            return true, NULL
        end
        local ____try, ____hasReturned, ____returnValue = pcall(function()
            return true, JSON:parse(s)
        end)
        if not ____try then
            ____hasReturned, ____returnValue = ____catch(____hasReturned)
        end
        if ____hasReturned then
            return ____returnValue
        end
    end
end
function drawUI(self, dt)
    GUI.hits = {}
    GUI.view = NULL
    local ____jo_338 = GUI.ncw
    if not __T(____jo_338) then
        ____jo_338 = 0
    end
    local cw = ____jo_338
    local ____jo_339 = GUI.nch
    if not __T(____jo_339) then
        ____jo_339 = 0
    end
    local chh = ____jo_339
    local ____temp_340
    if __GT(cw, 0) and GUI.screen ~= "menu" then
        ____temp_340 = clamp(
            _G,
            math.min((W - 24) / cw, (H - 14) / chh),
            1,
            1.22
        )
    else
        ____temp_340 = 1
    end
    GUI.uz = ____temp_340
    GUI.ncw = 0
    GUI.nch = 0
    local uz = GUI.uz
    ctx:save()
    ctx:translate(W / 2, H / 2)
    ctx:scale(uz, uz)
    ctx:translate(-W / 2, -H / 2)
    drawUIInner(_G, dt)
    ctx:restore()
end
function uiActive(self)
    return not not (__T(GUI.screen) or __T(GUI.ask))
end
function uiDown(self, p)
    local hit = NULL
    do
        local i = #GUI.hits - 1
        while i >= 0 do
            local h = GUI.hits[i + 1]
            if __GE(p.x, h.x) and __LT(
                p.x,
                __ADD(h.x, h.w)
            ) and __GE(p.y, h.y) and __LT(
                p.y,
                __ADD(h.y, h.h)
            ) then
                hit = h
                break
            end
            i = i - 1
        end
    end
    local ____ja_341 = GUI.view
    if __T(____ja_341) then
        ____ja_341 = __GE(p.x, GUI.view.x)
    end
    local ____ja_342 = ____ja_341
    if __T(____ja_342) then
        ____ja_342 = __LT(
            p.x,
            __ADD(GUI.view.x, GUI.view.w)
        )
    end
    local ____ja_343 = ____ja_342
    if __T(____ja_343) then
        ____ja_343 = __GE(p.y, GUI.view.y)
    end
    local ____ja_344 = ____ja_343
    if __T(____ja_344) then
        ____ja_344 = __LT(
            p.y,
            __ADD(GUI.view.y, GUI.view.h)
        )
    end
    local inView = ____ja_344
    local ____hit_345
    if __T(hit) then
        ____hit_345 = hit.key
    else
        ____hit_345 = NULL
    end
    local ____hit_346
    if __T(hit) then
        ____hit_346 = hit.fn
    else
        ____hit_346 = NULL
    end
    GUI.press = {
        key = ____hit_345,
        fn = ____hit_346,
        x = p.x,
        y = p.y,
        sy = GUI.scrollY,
        scroll = inView,
        moved = false
    }
end
function uiMove(self, p)
    local pr = GUI.press
    if not __T(pr) then
        return
    end
    if math.abs(p.y - pr.y) > 8 or math.abs(p.x - pr.x) > 8 then
        pr.moved = true
    end
    if __T(pr.scroll) and __T(pr.moved) then
        GUI.scrollY = clamp(_G, pr.sy - (p.y - pr.y), 0, GUI.scrollMax)
    end
end
function uiUp(self, p)
    local pr = GUI.press
    GUI.press = NULL
    if not __T(pr) or __T(pr.moved) or not __T(pr.fn) then
        return
    end
    local still = false
    for ____, h in ipairs(GUI.hits) do
        if h.key == pr.key and __GE(p.x, h.x) and __LT(
            p.x,
            __ADD(h.x, h.w)
        ) and __GE(p.y, h.y) and __LT(
            p.y,
            __ADD(h.y, h.h)
        ) then
            still = true
        end
    end
    if still then
        pr:fn()
    end
end
function uiWheel(self, d)
    if __T(GUI.view) then
        GUI.scrollY = clamp(
            _G,
            __ADD(GUI.scrollY, d),
            0,
            GUI.scrollMax
        )
    end
end
function openPause(self)
    if state ~= "play" or not __T(G) or __T(G.over) then
        return
    end
    state = "paused"
    drag = NULL
    show(_G, "pause")
end
dockBtn = function(____, i) return {x = 6 + i * 146, y = BAR_T + 4, w = 140, h = 46} end
BTN = {
    build = __TS__ArrayMap(
        TYPES,
        function(____, t, i) return __TS__ObjectAssign(
            {t = t},
            dockBtn(_G, i)
        ) end
    ),
    pumpkin = dockBtn(_G, 4),
    storm = dockBtn(_G, 5),
    menu = {x = 1034, y = 4, w = 38, h = 22},
    pause = {x = 1078, y = 4, w = 38, h = 22},
    speed = {x = 1122, y = 4, w = 42, h = 22}
}
inR = function(____, p, b)
    local ____ja_354 = __GE(p.x, b.x)
    if __T(____ja_354) then
        ____ja_354 = __LT(
            p.x,
            __ADD(b.x, b.w)
        )
    end
    local ____ja_355 = ____ja_354
    if __T(____ja_355) then
        ____ja_355 = __GE(p.y, b.y)
    end
    local ____ja_356 = ____ja_355
    if __T(____ja_356) then
        ____ja_356 = __LT(
            p.y,
            __ADD(b.y, b.h)
        )
    end
    return ____ja_356
end
function cellAt(self, p)
    do
        local r = 0
        while r < ROWS do
            do
                local c = 0
                while c < COLS do
                    local x = GX[c + 1]
                    local y = CY(_G, r)
                    if __GE(p.x, x - 3) and __LE(p.x, x + CS + 3) and __GE(p.y, y - 6) and __LE(p.y, y + CS + 6) then
                        return {r = r, c = c}
                    end
                    c = c + 1
                end
            end
            r = r + 1
        end
    end
    return NULL
end
refundOf = function(____, b) return math.floor(UNIT[__IX(b.type)].cost * __SHL(1, b.lvl - 1) * 0.5 + 0.5) end
function menuRect(self, i)
    local x = FENCE_X + WALL_W + 12
    local y = clamp(
        _G,
        laneY(_G, i) - 40,
        FIELD_T + 4,
        FIELD_B - 86
    )
    return {x = x, y = y, w = 278, h = 82}
end
menuBtn = function(____, m, k) return {
    x = __ADD(
        __ADD(m.x, 5),
        k * 68
    ),
    y = __ADD(m.y, 5),
    w = 64,
    h = 72
} end
function gameDown(self, p)
    if state ~= "play" or not __T(G) or __T(G.over) then
        return
    end
    if inR(_G, p, BTN.menu) then
        openPause(_G)
        return
    end
    if inR(_G, p, BTN.pause) then
        G.paused = not __T(G.paused)
        return
    end
    if inR(_G, p, BTN.speed) then
        G.speed = G.speed == 1 and 2 or 1
        return
    end
    if __GE(G.turMenu, 0) then
        local m = menuRect(_G, G.turMenu)
        local i = G.turMenu
        G.turMenu = -1
        if inR(_G, p, m) then
            __TS__ArrayForEach(
                TKS,
                function(____, k, j)
                    if inR(
                        _G,
                        p,
                        menuBtn(_G, m, j)
                    ) then
                        local c = turCost(_G, k)
                        if not __T(G.tur[__IX(i)]) and __LT(
                            turCount(_G),
                            TUR_MAX
                        ) and __GE(G.gold, c) then
                            G.gold = G.gold - c
                            G.tur[__IX(i)] = newTur(_G, k, 1)
                            burst(
                                _G,
                                TURX,
                                laneY(_G, i),
                                "#9aa2aa",
                                14,
                                70
                            )
                            burst(
                                _G,
                                TURX,
                                laneY(_G, i),
                                TPAL[k][4],
                                8,
                                50
                            )
                        end
                    end
                end
            )
        end
        return
    end
    for ____, b in ipairs(BTN.build) do
        if inR(_G, p, b) then
            if unlocked(_G, b.t) then
                G.sel = b.t
                G.armed = false
            end
            return
        end
    end
    if inR(_G, p, BTN.pumpkin) then
        if __T(T(_G, "pumpkin")) and __LE(G.cdP, 0) then
            G.armed = not __T(G.armed)
        end
        return
    end
    if inR(_G, p, BTN.storm) then
        if __T(T(_G, "storm")) and __LE(G.cdS, 0) then
            storm(_G)
        end
        return
    end
    if __T(G.armed) and __GT(p.x, FENCE_X + WALL_W) and __GT(p.y, FIELD_T) and __LT(p.y, FIELD_B) then
        throwPumpkin(_G, p.x, p.y)
        return
    end
    local ts = turSlotAt(_G, p)
    if ts >= 0 then
        local tu = G.tur[ts + 1]
        local y = laneY(_G, ts)
        if not __T(tu) then
            if __LT(
                turCount(_G),
                TUR_MAX
            ) then
                G.turMenu = ts
            end
        elseif __LT(tu.lvl, 3) then
            local c = upCost(_G, tu.k, tu.lvl)
            if __GE(G.gold, c) then
                G.gold = G.gold - c
                tu.lvl = tu.lvl + 1
                burst(
                    _G,
                    TURX,
                    y - 4,
                    "#e8c040",
                    16,
                    70
                )
            end
        end
        return
    end
    local cell = cellAt(_G, p)
    if not __T(cell) then
        return
    end
    local b = G.grid[cell.r + 1][cell.c + 1]
    if __T(b) then
        drag = {
            from = cell,
            x = p.x,
            y = p.y,
            sx = p.x,
            sy = p.y,
            moved = false
        }
    elseif __T(G.sel) then
        local cost = costOf(_G, G.sel)
        if __GE(G.gold, cost) then
            G.gold = G.gold - cost
            local ____G_bought_357, ____IX_result_358 = G.bought, __IX(G.sel)
            ____G_bought_357[____IX_result_358] = ____G_bought_357[____IX_result_358] + 1
            G.grid[cell.r + 1][cell.c + 1] = {
                type = G.sel,
                lvl = 1,
                timer = UNIT[__IX(G.sel)].every * 0.7,
                pulse = 0.3
            }
            burst(
                _G,
                GX[cell.c + 1] + 27,
                rowY(_G, cell.r) + 15,
                "#9aa2aa",
                10,
                60
            )
        end
    end
end
function gameMove(self, p)
    if __T(drag) then
        drag.x = p.x
        drag.y = p.y
        if hyp(_G, p.x - drag.sx, p.y - drag.sy) > 8 then
            drag.moved = true
        end
    end
end
function gameUp(self, p)
    if not __T(drag) then
        return
    end
    local f = drag.from
    local moved = drag.moved
    drag = NULL
    if not __T(G) or __T(G.over) or state ~= "play" then
        return
    end
    local a = G.grid[__IX(f.r)][__IX(f.c)]
    if not __T(a) then
        return
    end
    if __T(moved) and __GE(p.y, BAR_T - 2) then
        local n = __SHL(1, a.lvl - 1)
        G.gold = G.gold + refundOf(_G, a)
        G.bought[__IX(a.type)] = math.max(
            0,
            G.bought[__IX(a.type)] - n
        )
        G.grid[__IX(f.r)][__IX(f.c)] = NULL
        burst(
            _G,
            GX[__IX(f.c)] + 27,
            rowY(_G, f.r) + 9,
            "#ff5a4a",
            14,
            70
        )
        return
    end
    local to = cellAt(_G, p)
    if not __T(to) or to.r == f.r and to.c == f.c then
        return
    end
    local b = G.grid[to.r + 1][to.c + 1]
    if __T(b) and b.type == a.type and b.lvl == a.lvl and __LT(a.lvl, 3) then
        b.lvl = b.lvl + 1
        b.pulse = 0.4
        G.grid[__IX(f.r)][__IX(f.c)] = NULL
        burst(
            _G,
            GX[to.c + 1] + 27,
            rowY(_G, to.r),
            "#46e0e8",
            18,
            80
        )
    else
        G.grid[to.r + 1][to.c + 1] = a
        G.grid[__IX(f.r)][__IX(f.c)] = b
    end
end
function uiP(self, x, y)
    local ____jo_359 = GUI.uz
    if not __T(____jo_359) then
        ____jo_359 = 1
    end
    local z = ____jo_359
    return {x = (x - W / 2) / z + W / 2, y = (y - H / 2) / z + H / 2}
end
function GAME_down(self, x, y)
    local p = {x = x, y = y}
    if uiActive(_G) then
        uiDown(
            _G,
            uiP(_G, x, y)
        )
        return
    end
    gameDown(_G, p)
end
function GAME_move(self, x, y)
    local p = {x = x, y = y}
    if uiActive(_G) then
        uiMove(
            _G,
            uiP(_G, x, y)
        )
        return
    end
    gameMove(_G, p)
end
function GAME_up(self, x, y)
    local p = {x = x, y = y}
    if uiActive(_G) then
        uiUp(
            _G,
            uiP(_G, x, y)
        )
        return
    end
    gameUp(_G, p)
end
function GAME_wheel(self, d)
    if uiActive(_G) then
        uiWheel(_G, d)
    end
end
function GAME_key(self, k)
    if k == "escape" or k == "back" then
        if __T(GUI.ask) then
            GUI.ask = NULL
            return
        end
        if state == "play" then
            openPause(_G)
        elseif state == "paused" then
            hideAll(_G)
            state = "play"
        end
    end
end
BG = NULL
FG = NULL
function kit(self, g, R)
    local tireFlat
    local function px(____, c, x, y, w, h)
        if w == nil then
            w = 1
        end
        if h == nil then
            h = 1
        end
        g.fillStyle = c
        g:fillRect(
            math.floor(x + 0.5),
            math.floor(y + 0.5),
            math.max(
                1,
                math.floor(w + 0.5)
            ),
            math.max(
                1,
                math.floor(h + 0.5)
            )
        )
    end
    local function ell(____, c, cx, cy, rx, ry)
        do
            local j = __TS__Number(-ry)
            while __LE(j, ry) do
                local w = math.floor(rx * math.sqrt(math.max(0, 1 - j * j / (ry * ry))) + 0.5)
                px(
                    _G,
                    c,
                    cx - w,
                    __ADD(cy, j),
                    w * 2 + 1,
                    1
                )
                j = j + 1
            end
        end
    end
    local function ln2(____, c, x0, y0, x1, y1, t)
        local ____jo_360 = math.ceil(math.max(
            math.abs(x1 - x0),
            math.abs(y1 - y0)
        ))
        if not __T(____jo_360) then
            ____jo_360 = 1
        end
        local n = ____jo_360
        do
            local i = 0
            while i <= n do
                px(
                    _G,
                    c,
                    __ADD(x0, (x1 - x0) * i / n) - t / 2,
                    __ADD(y0, (y1 - y0) * i / n) - t / 2,
                    t,
                    t
                )
                i = i + 1
            end
        end
    end
    local function shadow(____, x, y, w)
        return px(
            _G,
            "rgba(0,0,0,.35)",
            x,
            y,
            w,
            3
        )
    end
    local function M(____, x, w, fn)
        if __LT(
            R(_G),
            0.5
        ) then
            g:save()
            g:translate(
                math.floor(x + 0.5) * 2 + math.floor(w + 0.5),
                0
            )
            g:scale(-1, 1)
            fn(_G)
            g:restore()
        else
            fn(_G)
        end
    end
    local PALC = {
        {
            "#5a2a14",
            "#7a3a1c",
            "#9a5028",
            "#b86a3a",
            "#3e1c0c"
        },
        {
            "#1e2a3a",
            "#2e4058",
            "#46607e",
            "#6a86a4",
            "#141e2a"
        },
        {
            "#3a3e44",
            "#5a6068",
            "#7a8088",
            "#9aa0a8",
            "#26292e"
        },
        {
            "#4a4a20",
            "#6a6a2e",
            "#8a8a40",
            "#a8a858",
            "#2e2e14"
        },
        {
            "#5a1a14",
            "#8a2a20",
            "#b04030",
            "#d06048",
            "#3a0e0a"
        },
        {
            "#2a2420",
            "#3a302a",
            "#4a3e34",
            "#5a4a3e",
            "#1c1814"
        }
    }
    local function car(____, x, y, fl, burnt)
        return M(
            _G,
            x,
            60,
            function()
                local ____burnt_361
                if __T(burnt) then
                    ____burnt_361 = PALC[6]
                else
                    ____burnt_361 = PALC[__TRUNC(R(_G) * 5) + 1]
                end
                local C = ____burnt_361
                if __LT(
                    R(_G),
                    0.18
                ) then
                    shadow(
                        _G,
                        __ADD(x, 2),
                        __ADD(y, 25),
                        58
                    )
                    px(
                        _G,
                        "#0e1014",
                        x,
                        __ADD(y, 10),
                        60,
                        15
                    )
                    px(
                        _G,
                        C[2],
                        __ADD(x, 1),
                        __ADD(y, 11),
                        58,
                        9
                    )
                    px(
                        _G,
                        C[3],
                        __ADD(x, 2),
                        __ADD(y, 11),
                        56,
                        2
                    )
                    px(
                        _G,
                        C[1],
                        __ADD(x, 12),
                        __ADD(y, 20),
                        32,
                        7
                    )
                    px(
                        _G,
                        "#1c2026",
                        __ADD(x, 14),
                        __ADD(y, 21),
                        12,
                        5
                    )
                    px(
                        _G,
                        "#1c2026",
                        __ADD(x, 28),
                        __ADD(y, 21),
                        12,
                        5
                    )
                    for ____, wx in ipairs({8, 42}) do
                        px(
                            _G,
                            "#0e1014",
                            __ADD(x, wx),
                            __ADD(y, 3),
                            12,
                            8
                        )
                        px(
                            _G,
                            "#1c2026",
                            __ADD(
                                __ADD(x, wx),
                                1
                            ),
                            __ADD(y, 4),
                            10,
                            6
                        )
                        px(
                            _G,
                            "#454a52",
                            __ADD(
                                __ADD(x, wx),
                                4
                            ),
                            __ADD(y, 6),
                            4,
                            2
                        )
                    end
                    do
                        local k = 0
                        while k < 6 do
                            px(
                                _G,
                                C[5],
                                __ADD(
                                    __ADD(x, 4),
                                    R(_G) * 50
                                ),
                                __ADD(
                                    __ADD(y, 13),
                                    R(_G) * 5
                                ),
                                3,
                                2
                            )
                            k = k + 1
                        end
                    end
                    return
                end
                local short = __LT(
                    R(_G),
                    0.3
                )
                local L = short and 44 or 60
                shadow(
                    _G,
                    __ADD(x, 2),
                    __ADD(y, 25),
                    L - 2
                )
                px(
                    _G,
                    "#0e1014",
                    x,
                    __ADD(y, 8),
                    L,
                    17
                )
                px(
                    _G,
                    "#0e1014",
                    __ADD(x, 12),
                    y,
                    short and 22 or 32,
                    10
                )
                px(
                    _G,
                    C[1],
                    __ADD(x, 13),
                    __ADD(y, 1),
                    short and 20 or 30,
                    9
                )
                px(
                    _G,
                    C[2],
                    __ADD(x, 14),
                    __ADD(y, 1),
                    short and 18 or 28,
                    2
                )
                px(
                    _G,
                    "#1c2026",
                    __ADD(x, 16),
                    __ADD(y, 3),
                    short and 16 or 11,
                    6
                )
                if not short then
                    px(
                        _G,
                        "#1c2026",
                        __ADD(x, 29),
                        __ADD(y, 3),
                        12,
                        6
                    )
                end
                if not __T(burnt) then
                    px(
                        _G,
                        "#46606a",
                        __ADD(x, 17),
                        __ADD(y, 3),
                        3,
                        1
                    )
                    px(
                        _G,
                        "#6a8a9a",
                        __ADD(x, 30),
                        __ADD(y, 4),
                        2,
                        1
                    )
                end
                px(
                    _G,
                    C[2],
                    __ADD(x, 1),
                    __ADD(y, 9),
                    L - 2,
                    13
                )
                px(
                    _G,
                    C[3],
                    __ADD(x, 2),
                    __ADD(y, 9),
                    L - 4,
                    3
                )
                px(
                    _G,
                    C[4],
                    __ADD(x, 4),
                    __ADD(y, 9),
                    L * 0.35,
                    1
                )
                px(
                    _G,
                    C[1],
                    __ADD(x, 1),
                    __ADD(y, 19),
                    L - 2,
                    3
                )
                do
                    local k = 0
                    while k < 7 do
                        local hx = 4 + R(_G) * (L - 10)
                        local hy = 11 + R(_G) * 6
                        px(
                            _G,
                            C[5],
                            __ADD(x, hx),
                            __ADD(y, hy),
                            2 + R(_G) * 3,
                            1 + R(_G) * 2
                        )
                        px(
                            _G,
                            C[4],
                            __ADD(x, hx),
                            __ADD(y, hy) - 1,
                            2,
                            1
                        )
                        k = k + 1
                    end
                end
                px(
                    _G,
                    "#2a1208",
                    __ADD(x, 22),
                    __ADD(y, 10),
                    1,
                    10
                )
                if not short then
                    px(
                        _G,
                        "#2a1208",
                        __ADD(x, 40),
                        __ADD(y, 10),
                        1,
                        10
                    )
                end
                px(
                    _G,
                    "#c4ccd4",
                    __ADD(x, L) - 4,
                    __ADD(y, 11),
                    3,
                    2
                )
                px(
                    _G,
                    "#8a1a1a",
                    __ADD(x, 1),
                    __ADD(y, 11),
                    2,
                    2
                )
                px(
                    _G,
                    "#454a52",
                    x,
                    __ADD(y, 20),
                    6,
                    2
                )
                px(
                    _G,
                    "#454a52",
                    __ADD(x, L) - 6,
                    __ADD(y, 20),
                    6,
                    2
                )
                local wl = __LT(
                    R(_G),
                    0.25
                )
                for ____, wx in ipairs({8, L - 18}) do
                    do
                        if wl and wx > 10 then
                            px(
                                _G,
                                "#454a52",
                                __ADD(
                                    __ADD(x, wx),
                                    2
                                ),
                                __ADD(y, 22),
                                8,
                                3
                            )
                            goto __continue1413
                        end
                        px(
                            _G,
                            "#0e1014",
                            __ADD(x, wx),
                            __ADD(y, 20),
                            12,
                            6
                        )
                        px(
                            _G,
                            "#1c2026",
                            __ADD(
                                __ADD(x, wx),
                                1
                            ),
                            __ADD(y, 21),
                            10,
                            4
                        )
                        px(
                            _G,
                            "#454a52",
                            __ADD(
                                __ADD(x, wx),
                                4
                            ),
                            __ADD(y, 22),
                            4,
                            2
                        )
                    end
                    ::__continue1413::
                end
                if __T(burnt) then
                    px(
                        _G,
                        "#ff8a3a",
                        __ADD(x, 20),
                        __ADD(y, 6),
                        2,
                        1
                    )
                    px(
                        _G,
                        "#5a5e64",
                        __ADD(x, 30),
                        y - 4,
                        3,
                        3
                    )
                elseif __LT(
                    R(_G),
                    0.5
                ) then
                    px(
                        _G,
                        "#3f7a2a",
                        __ADD(x, 30),
                        __ADD(y, 22),
                        1,
                        3
                    )
                    px(
                        _G,
                        "#5aa83a",
                        __ADD(x, 31),
                        __ADD(y, 21),
                        1,
                        3
                    )
                end
            end
        )
    end
    local function cone(____, x, y)
        return M(
            _G,
            x,
            14,
            function()
                local v = R(_G)
                if __LT(v, 0.35) then
                    shadow(
                        _G,
                        x - 2,
                        __ADD(y, 11),
                        16
                    )
                    px(
                        _G,
                        "#0e1014",
                        x - 1,
                        __ADD(y, 3),
                        14,
                        8
                    )
                    px(
                        _G,
                        "#c0602e",
                        x,
                        __ADD(y, 4),
                        12,
                        6
                    )
                    px(
                        _G,
                        "#e8ece8",
                        __ADD(x, 4),
                        __ADD(y, 4),
                        2,
                        6
                    )
                    px(
                        _G,
                        "#e8ece8",
                        __ADD(x, 8),
                        __ADD(y, 4),
                        2,
                        6
                    )
                    px(
                        _G,
                        "#7a3a1c",
                        x,
                        __ADD(y, 9),
                        12,
                        1
                    )
                    px(
                        _G,
                        "#1c2026",
                        __ADD(x, 12),
                        __ADD(y, 3),
                        3,
                        8
                    )
                    return
                end
                local s = __LT(v, 0.7) and 1 or 0.75
                local o = (1 - s) * 7
                shadow(
                    _G,
                    x - 1,
                    __ADD(y, 13),
                    16
                )
                px(
                    _G,
                    "#0e1014",
                    __ADD(
                        __ADD(x, 4),
                        o
                    ),
                    y - 1 + o * 2,
                    6 * s,
                    2
                )
                px(
                    _G,
                    "#0e1014",
                    __ADD(
                        __ADD(x, 1),
                        o
                    ),
                    __ADD(
                        __ADD(y, 1),
                        o * 2
                    ),
                    12 * s,
                    13 * s
                )
                px(
                    _G,
                    "#c0602e",
                    __ADD(
                        __ADD(x, 5),
                        o
                    ),
                    __ADD(y, o * 2),
                    4 * s,
                    3 * s
                )
                px(
                    _G,
                    "#c0602e",
                    __ADD(
                        __ADD(x, 3),
                        o
                    ),
                    __ADD(
                        __ADD(y, 3),
                        o * 1.6
                    ),
                    8 * s,
                    4 * s
                )
                px(
                    _G,
                    "#e8ece8",
                    __ADD(
                        __ADD(x, 3),
                        o
                    ),
                    __ADD(
                        __ADD(y, 5),
                        o * 1.4
                    ),
                    8 * s,
                    2 * s
                )
                px(
                    _G,
                    "#c0602e",
                    __ADD(
                        __ADD(x, 2),
                        o
                    ),
                    __ADD(
                        __ADD(y, 7),
                        o * 1.2
                    ),
                    10 * s,
                    4 * s
                )
                px(
                    _G,
                    "#e8ece8",
                    __ADD(
                        __ADD(x, 2),
                        o
                    ),
                    __ADD(
                        __ADD(y, 8),
                        o
                    ),
                    10 * s,
                    1
                )
                px(
                    _G,
                    "#7a3a1c",
                    __ADD(
                        __ADD(x, 2),
                        o
                    ),
                    __ADD(
                        __ADD(y, 3),
                        o * 1.5
                    ),
                    1,
                    8 * s
                )
                px(
                    _G,
                    "#1c2026",
                    __ADD(x, o),
                    __ADD(y, 11),
                    14 * s,
                    3
                )
                px(
                    _G,
                    "#3a3f46",
                    __ADD(x, o),
                    __ADD(y, 11),
                    14 * s,
                    1
                )
            end
        )
    end
    local function tire(____, x, y)
        return M(
            _G,
            x,
            18,
            function()
                local v = R(_G)
                if __LT(v, 0.45) then
                    shadow(
                        _G,
                        __ADD(x, 1),
                        __ADD(y, 14),
                        16
                    )
                    ell(
                        _G,
                        "#0e1014",
                        __ADD(x, 8),
                        __ADD(y, 8),
                        8,
                        7
                    )
                    ell(
                        _G,
                        "#1c2026",
                        __ADD(x, 8),
                        __ADD(y, 8),
                        7,
                        6
                    )
                    ell(
                        _G,
                        "#2a2e34",
                        __ADD(x, 8),
                        __ADD(y, 7),
                        6,
                        4
                    )
                    ell(
                        _G,
                        "#0e1014",
                        __ADD(x, 8),
                        __ADD(y, 8),
                        3,
                        2
                    )
                    do
                        local k = 0
                        while k < 6 do
                            px(
                                _G,
                                "#3a3f46",
                                __ADD(
                                    __ADD(x, 3),
                                    k * 2
                                ),
                                __ADD(y, 2),
                                1,
                                1
                            )
                            k = k + 1
                        end
                    end
                elseif __LT(v, 0.85) then
                    shadow(
                        _G,
                        x,
                        __ADD(y, 13),
                        20
                    )
                    ell(
                        _G,
                        "#0e1014",
                        __ADD(x, 9),
                        __ADD(y, 10),
                        10,
                        5
                    )
                    ell(
                        _G,
                        "#1c2026",
                        __ADD(x, 9),
                        __ADD(y, 9),
                        9,
                        4
                    )
                    ell(
                        _G,
                        "#2a2e34",
                        __ADD(x, 9),
                        __ADD(y, 9),
                        7,
                        3
                    )
                    ell(
                        _G,
                        "#0e1014",
                        __ADD(x, 9),
                        __ADD(y, 10),
                        4,
                        2
                    )
                    do
                        local k = 0
                        while k < 5 do
                            px(
                                _G,
                                "#3a3f46",
                                __ADD(
                                    __ADD(x, 3),
                                    k * 3
                                ),
                                __ADD(y, 6),
                                1,
                                1
                            )
                            k = k + 1
                        end
                    end
                else
                    shadow(
                        _G,
                        __ADD(x, 1),
                        __ADD(y, 14),
                        18
                    )
                    ell(
                        _G,
                        "#0e1014",
                        __ADD(x, 6),
                        __ADD(y, 9),
                        6,
                        7
                    )
                    ell(
                        _G,
                        "#1c2026",
                        __ADD(x, 6),
                        __ADD(y, 9),
                        5,
                        6
                    )
                    ell(
                        _G,
                        "#0e1014",
                        __ADD(x, 6),
                        __ADD(y, 9),
                        2,
                        3
                    )
                    ell(
                        _G,
                        "#0e1014",
                        __ADD(x, 13),
                        __ADD(y, 10),
                        6,
                        6
                    )
                    ell(
                        _G,
                        "#2a2e34",
                        __ADD(x, 13),
                        __ADD(y, 10),
                        5,
                        5
                    )
                    ell(
                        _G,
                        "#0e1014",
                        __ADD(x, 13),
                        __ADD(y, 10),
                        2,
                        2
                    )
                end
            end
        )
    end
    local function barrel(____, x, y)
        return M(
            _G,
            x,
            22,
            function()
                local T = ({{"#a07a20", "#e8c040", "#6a4c10"}, {"#7a2a18", "#b04a2a", "#4a1a0e"}, {"#2e4058", "#46607e", "#1e2a3a"}})[__TRUNC(R(_G) * 3) + 1]
                local v = R(_G)
                if __LT(v, 0.6) then
                    shadow(
                        _G,
                        x,
                        __ADD(y, 18),
                        16
                    )
                    px(
                        _G,
                        "#0e1014",
                        x,
                        y,
                        14,
                        19
                    )
                    px(
                        _G,
                        T[1],
                        __ADD(x, 1),
                        __ADD(y, 1),
                        12,
                        17
                    )
                    px(
                        _G,
                        T[2],
                        __ADD(x, 3),
                        __ADD(y, 1),
                        4,
                        17
                    )
                    px(
                        _G,
                        T[3],
                        __ADD(x, 11),
                        __ADD(y, 1),
                        2,
                        17
                    )
                    px(
                        _G,
                        T[3],
                        __ADD(x, 1),
                        __ADD(y, 5),
                        12,
                        1
                    )
                    px(
                        _G,
                        T[3],
                        __ADD(x, 1),
                        __ADD(y, 13),
                        12,
                        1
                    )
                    if T[1] == "#a07a20" then
                        px(
                            _G,
                            "#14161a",
                            __ADD(x, 4),
                            __ADD(y, 7),
                            6,
                            5
                        )
                        px(
                            _G,
                            "#8ef04a",
                            __ADD(x, 6),
                            __ADD(y, 8),
                            2,
                            3
                        )
                        px(
                            _G,
                            "#8ef04a",
                            __ADD(x, 5),
                            __ADD(y, 9),
                            4,
                            1
                        )
                    end
                    px(
                        _G,
                        "#7a3a1c",
                        __ADD(x, 2),
                        __ADD(y, 15),
                        3,
                        2
                    )
                    return
                end
                shadow(
                    _G,
                    x,
                    __ADD(y, 18),
                    24
                )
                px(
                    _G,
                    "#0e1014",
                    x,
                    __ADD(y, 6),
                    20,
                    13
                )
                px(
                    _G,
                    T[1],
                    __ADD(x, 1),
                    __ADD(y, 7),
                    18,
                    11
                )
                px(
                    _G,
                    T[2],
                    __ADD(x, 1),
                    __ADD(y, 8),
                    18,
                    3
                )
                px(
                    _G,
                    T[3],
                    __ADD(x, 1),
                    __ADD(y, 15),
                    18,
                    2
                )
                px(
                    _G,
                    T[3],
                    __ADD(x, 6),
                    __ADD(y, 7),
                    1,
                    11
                )
                px(
                    _G,
                    T[3],
                    __ADD(x, 13),
                    __ADD(y, 7),
                    1,
                    11
                )
                ell(
                    _G,
                    "#0e1014",
                    __ADD(x, 20),
                    __ADD(y, 12),
                    3,
                    6
                )
                ell(
                    _G,
                    T[3],
                    __ADD(x, 20),
                    __ADD(y, 12),
                    2,
                    5
                )
                if T[1] == "#a07a20" then
                    ell(
                        _G,
                        "#3f7a2a",
                        __ADD(x, 26),
                        __ADD(y, 17),
                        6,
                        2
                    )
                    px(
                        _G,
                        "#8ef04a",
                        __ADD(x, 23),
                        __ADD(y, 16),
                        3,
                        1
                    )
                else
                    ell(
                        _G,
                        "rgba(14,10,8,.7)",
                        __ADD(x, 26),
                        __ADD(y, 17),
                        6,
                        2
                    )
                end
            end
        )
    end
    local function skull(____, x, y)
        return M(
            _G,
            x,
            22,
            function()
                px(
                    _G,
                    "#0e1014",
                    x,
                    y,
                    10,
                    9
                )
                px(
                    _G,
                    "#0e1014",
                    __ADD(x, 2),
                    __ADD(y, 9),
                    6,
                    2
                )
                px(
                    _G,
                    "#d8d0b8",
                    __ADD(x, 1),
                    __ADD(y, 1),
                    8,
                    7
                )
                px(
                    _G,
                    "#f0ead8",
                    __ADD(x, 2),
                    __ADD(y, 1),
                    4,
                    1
                )
                px(
                    _G,
                    "#a8a088",
                    __ADD(x, 1),
                    __ADD(y, 6),
                    8,
                    2
                )
                px(
                    _G,
                    "#1c1814",
                    __ADD(x, 2),
                    __ADD(y, 3),
                    2,
                    2
                )
                px(
                    _G,
                    "#1c1814",
                    __ADD(x, 6),
                    __ADD(y, 3),
                    2,
                    2
                )
                px(
                    _G,
                    "#1c1814",
                    __ADD(x, 4),
                    __ADD(y, 6),
                    2,
                    1
                )
                px(
                    _G,
                    "#d8d0b8",
                    __ADD(x, 3),
                    __ADD(y, 9),
                    4,
                    1
                )
                px(
                    _G,
                    "#1c1814",
                    __ADD(x, 4),
                    __ADD(y, 9),
                    1,
                    1
                )
                if __LT(
                    R(_G),
                    0.7
                ) then
                    px(
                        _G,
                        "#0e1014",
                        __ADD(x, 11),
                        __ADD(y, 6),
                        10,
                        3
                    )
                    px(
                        _G,
                        "#d8d0b8",
                        __ADD(x, 12),
                        __ADD(y, 7),
                        8,
                        1
                    )
                    px(
                        _G,
                        "#f0ead8",
                        __ADD(x, 12),
                        __ADD(y, 6),
                        2,
                        1
                    )
                    px(
                        _G,
                        "#f0ead8",
                        __ADD(x, 18),
                        __ADD(y, 6),
                        2,
                        1
                    )
                end
                if __LT(
                    R(_G),
                    0.4
                ) then
                    ln2(
                        _G,
                        "#d8d0b8",
                        x - 6,
                        __ADD(y, 10),
                        x - 1,
                        __ADD(y, 6),
                        1
                    )
                    px(
                        _G,
                        "#f0ead8",
                        x - 7,
                        __ADD(y, 10),
                        2,
                        1
                    )
                end
            end
        )
    end
    local function hedge(____, x, y)
        local a = R(_G) * math.pi
        local cx = __ADD(x, 11)
        local cy = __ADD(y, 10)
        shadow(
            _G,
            x - 2,
            __ADD(y, 20),
            26
        )
        local arms = {a, a + math.pi / 3, a + math.pi * 2 / 3}
        for ____, t in ipairs(arms) do
            ln2(
                _G,
                "#0e1014",
                cx - math.cos(t) * 12,
                cy - math.sin(t) * 10,
                __ADD(
                    cx,
                    math.cos(t) * 12
                ),
                __ADD(
                    cy,
                    math.sin(t) * 10
                ),
                5
            )
        end
        __TS__ArrayForEach(
            arms,
            function(____, t, k)
                ln2(
                    _G,
                    ({"#5a6068", "#6e747c", "#8a929a"})[k + 1],
                    cx - math.cos(t) * 12,
                    cy - math.sin(t) * 10,
                    __ADD(
                        cx,
                        math.cos(t) * 12
                    ),
                    __ADD(
                        cy,
                        math.sin(t) * 10
                    ),
                    3
                )
            end
        )
        ln2(
            _G,
            "#a8b0b8",
            cx - math.cos(a) * 11,
            cy - math.sin(a) * 9 - 1,
            __ADD(
                cx,
                math.cos(a) * 11
            ),
            __ADD(
                cy,
                math.sin(a) * 9
            ) - 1,
            1
        )
        if __LT(
            R(_G),
            0.6
        ) then
            px(
                _G,
                "#7a3a1c",
                __ADD(
                    cx,
                    R(_G) * 8
                ) - 4,
                __ADD(
                    cy,
                    R(_G) * 6
                ) - 3,
                3,
                2
            )
        end
    end
    local function block(____, x, y)
        return M(
            _G,
            x,
            42,
            function()
                local v = R(_G)
                if __LT(v, 0.3) then
                    shadow(
                        _G,
                        __ADD(x, 2),
                        __ADD(y, 16),
                        20
                    )
                    px(
                        _G,
                        "#0e1014",
                        x,
                        y,
                        18,
                        17
                    )
                    px(
                        _G,
                        "#7e8288",
                        __ADD(x, 1),
                        __ADD(y, 1),
                        16,
                        15
                    )
                    px(
                        _G,
                        "#a0a4aa",
                        __ADD(x, 1),
                        __ADD(y, 1),
                        16,
                        3
                    )
                    px(
                        _G,
                        "#5a5e64",
                        __ADD(x, 1),
                        __ADD(y, 13),
                        16,
                        3
                    )
                    px(
                        _G,
                        "#c0602e",
                        __ADD(x, 4),
                        __ADD(y, 6),
                        4,
                        4
                    )
                    px(
                        _G,
                        "#e8ece8",
                        __ADD(x, 9),
                        __ADD(y, 6),
                        3,
                        4
                    )
                    return
                end
                local L = __LT(v, 0.65) and 40 or 26
                shadow(
                    _G,
                    __ADD(x, 2),
                    __ADD(y, 16),
                    L
                )
                px(
                    _G,
                    "#0e1014",
                    x,
                    y,
                    L,
                    17
                )
                px(
                    _G,
                    "#7e8288",
                    __ADD(x, 1),
                    __ADD(y, 1),
                    L - 2,
                    15
                )
                px(
                    _G,
                    "#a0a4aa",
                    __ADD(x, 1),
                    __ADD(y, 1),
                    L - 2,
                    3
                )
                px(
                    _G,
                    "#5a5e64",
                    __ADD(x, 1),
                    __ADD(y, 13),
                    L - 2,
                    3
                )
                do
                    local k = 0
                    while k * 7 < L - 8 do
                        px(
                            _G,
                            "#c0602e",
                            __ADD(
                                __ADD(x, 4),
                                k * 7
                            ),
                            __ADD(y, 6),
                            4,
                            4
                        )
                        px(
                            _G,
                            "#e8ece8",
                            __ADD(
                                __ADD(x, 8),
                                k * 7
                            ),
                            __ADD(y, 6),
                            3,
                            4
                        )
                        k = k + 1
                    end
                end
                if L < 40 then
                    do
                        local j = 0
                        while j < 17 do
                            px(
                                _G,
                                "#0e1014",
                                __ADD(x, L) - 1 + (__T(__MOD(j, 4)) and 1 or -1),
                                __ADD(y, j),
                                2,
                                2
                            )
                            j = j + 2
                        end
                    end
                    ln2(
                        _G,
                        "#7a3a1c",
                        __ADD(x, L),
                        __ADD(y, 5),
                        __ADD(
                            __ADD(x, L),
                            5
                        ),
                        __ADD(y, 2),
                        1
                    )
                    ln2(
                        _G,
                        "#7a3a1c",
                        __ADD(x, L),
                        __ADD(y, 10),
                        __ADD(
                            __ADD(x, L),
                            6
                        ),
                        __ADD(y, 11),
                        1
                    )
                end
                px(
                    _G,
                    "#4a4e54",
                    __ADD(x, L) - 10,
                    __ADD(y, 2),
                    6,
                    2
                )
            end
        )
    end
    local function rubble(____, x, y, w, h)
        shadow(
            _G,
            x - 2,
            __ADD(y, h),
            __ADD(w, 4)
        )
        do
            local i = 0
            while __LT(i, w) do
                local hh = math.max(
                    1,
                    math.floor(h * math.sin(math.pi * (i + 0.5) / w) * (0.65 + 0.35 * R(_G)) + 0.5)
                )
                px(
                    _G,
                    "#0e1014",
                    __ADD(x, i),
                    __ADD(y, h) - hh - 1,
                    1,
                    1
                )
                px(
                    _G,
                    "#3a3e44",
                    __ADD(x, i),
                    __ADD(y, h) - hh,
                    1,
                    hh
                )
                px(
                    _G,
                    "#5a5e64",
                    __ADD(x, i),
                    __ADD(y, h) - hh,
                    1,
                    1
                )
                i = i + 1
            end
        end
        do
            local k = 0
            while k < w * 0.9 do
                local i = R(_G) * w
                local tp = h * math.sin(math.pi * i / w)
                px(
                    _G,
                    ({
                        "#6a6e74",
                        "#7a6a5a",
                        "#4a4e54",
                        "#8a8e94",
                        "#5a4a3a"
                    })[__TRUNC(R(_G) * 5) + 1],
                    __ADD(x, i),
                    __ADD(y, h) - R(_G) * tp * 0.85 - 2,
                    2 + R(_G) * 3,
                    2 + R(_G) * 2
                )
                k = k + 1
            end
        end
        if __LT(
            R(_G),
            0.6
        ) then
            ln2(
                _G,
                "#7a3a1c",
                __ADD(
                    x,
                    w * R(_G)
                ),
                __ADD(y, h * 0.35),
                __ADD(
                    x,
                    w * R(_G)
                ),
                __ADD(y, h * 0.35) - 6 - R(_G) * 6,
                1
            )
        end
    end
    local function wall(____, x, y, w, h)
        return M(
            _G,
            x,
            w,
            function()
                local tp = __ADD(
                    y,
                    R(_G) * h * 0.3
                )
                local tops = {}
                do
                    local i = 0
                    while __LT(i, w) do
                        tp = tp + (R(_G) - 0.5) * 3
                        if __LT(
                            R(_G),
                            0.08
                        ) then
                            tp = tp + (R(_G) * 8 - 4)
                        end
                        tp = clamp(
                            _G,
                            tp,
                            y,
                            __ADD(y, h * 0.6)
                        )
                        tops[#tops + 1] = tp
                        i = i + 1
                    end
                end
                shadow(
                    _G,
                    x,
                    __ADD(y, h),
                    __ADD(w, 3)
                )
                do
                    local i = 0
                    while __LT(i, w) do
                        local t = tops[i + 1]
                        px(
                            _G,
                            "#0e1014",
                            __ADD(x, i),
                            t - 1,
                            1,
                            1
                        )
                        px(
                            _G,
                            "#6e7278",
                            __ADD(x, i),
                            t,
                            1,
                            __ADD(y, h) - t
                        )
                        px(
                            _G,
                            "#8a8e94",
                            __ADD(x, i),
                            t,
                            1,
                            1
                        )
                        i = i + 1
                    end
                end
                px(
                    _G,
                    "#0e1014",
                    x - 1,
                    tops[1],
                    1,
                    __ADD(y, h) - tops[1]
                )
                px(
                    _G,
                    "#0e1014",
                    __ADD(x, w),
                    tops[w],
                    1,
                    __ADD(y, h) - tops[w]
                )
                do
                    local r = __ADD(y, 5)
                    while __LT(
                        r,
                        __ADD(y, h)
                    ) do
                        do
                            local i = __MOD(
                                __TRUNC(r / 6),
                                2
                            ) * 5
                            while __LT(i, w) do
                                if __GT(
                                    r,
                                    __ADD(tops[i + 1], 1)
                                ) then
                                    px(
                                        _G,
                                        "#4a4e54",
                                        __ADD(x, i),
                                        r - 5,
                                        1,
                                        5
                                    )
                                end
                                i = i + 10
                            end
                        end
                        r = r + 6
                    end
                end
                do
                    local i = 0
                    while __LT(i, w) do
                        px(
                            _G,
                            "#5a5e64",
                            __ADD(x, i),
                            __ADD(y, h) - 3,
                            1,
                            3
                        )
                        i = i + 1
                    end
                end
                if __LT(
                    R(_G),
                    0.6
                ) then
                    local gc = __LT(
                        R(_G),
                        0.5
                    ) and "#c0602e" or "#46e0e8"
                    ln2(
                        _G,
                        gc,
                        __ADD(x, w * 0.2),
                        __ADD(y, h * 0.62),
                        __ADD(x, w * 0.45),
                        __ADD(y, h * 0.5),
                        2
                    )
                    ln2(
                        _G,
                        gc,
                        __ADD(x, w * 0.45),
                        __ADD(y, h * 0.5),
                        __ADD(x, w * 0.6),
                        __ADD(y, h * 0.66),
                        2
                    )
                end
                do
                    local k = 0
                    while k < 3 do
                        local i = __TRUNC(R(_G) * w)
                        ln2(
                            _G,
                            "#7a3a1c",
                            __ADD(x, i),
                            tops[i + 1],
                            __ADD(
                                __ADD(x, i),
                                R(_G) * 4
                            ) - 2,
                            tops[i + 1] - 4 - R(_G) * 6,
                            1
                        )
                        k = k + 1
                    end
                end
            end
        )
    end
    local function fence(____, x, y, w)
        return M(
            _G,
            x,
            w,
            function()
                local lean = (R(_G) - 0.5) * 6
                local hx = __ADD(
                    x,
                    w * (0.3 + R(_G) * 0.4)
                )
                local hy = __ADD(
                    __ADD(y, 14),
                    R(_G) * 8
                )
                local torn = __LT(
                    R(_G),
                    0.4
                )
                shadow(
                    _G,
                    x,
                    __ADD(y, 31),
                    w
                )
                do
                    local yy = 4
                    while yy < 30 do
                        local sh = lean * (30 - yy) / 30
                        do
                            local xx = 3
                            while xx < w - 3 do
                                do
                                    if __T(__MOD(xx + yy, 6)) and __T(__MOD(xx - yy + 300, 6)) then
                                        goto __continue1481
                                    end
                                    if hyp(
                                        _G,
                                        __ADD(x, xx) - hx,
                                        (__ADD(y, yy) - hy) * 1.3
                                    ) < 7 then
                                        goto __continue1481
                                    end
                                    if torn and xx > w * 0.75 and yy < 18 then
                                        goto __continue1481
                                    end
                                    px(
                                        _G,
                                        "#6e747c",
                                        __ADD(
                                            __ADD(x, xx),
                                            sh
                                        ),
                                        __ADD(y, yy),
                                        1,
                                        1
                                    )
                                end
                                ::__continue1481::
                                xx = xx + 1
                            end
                        end
                        yy = yy + 1
                    end
                end
                ln2(
                    _G,
                    "#2a2e34",
                    __ADD(x, 1),
                    __ADD(y, 32),
                    __ADD(
                        __ADD(x, 1),
                        lean
                    ),
                    y,
                    3
                )
                if not torn then
                    ln2(
                        _G,
                        "#2a2e34",
                        __ADD(x, w) - 2,
                        __ADD(y, 32),
                        __ADD(x, w) - 2 + lean,
                        y,
                        3
                    )
                else
                    ln2(
                        _G,
                        "#2a2e34",
                        __ADD(x, w) - 2,
                        __ADD(y, 32),
                        __ADD(x, w) - 2 + lean * 0.4,
                        __ADD(y, 14),
                        3
                    )
                end
                local ____array_363 = __TS__SparseArrayNew(
                    _G,
                    "#8a929a",
                    __ADD(x, lean),
                    __ADD(y, 2)
                )
                local ____torn_362
                if torn then
                    ____torn_362 = w * 0.75
                else
                    ____torn_362 = w
                end
                __TS__SparseArrayPush(
                    ____array_363,
                    __ADD(
                        __ADD(x, ____torn_362),
                        lean
                    ),
                    __ADD(y, 2),
                    1
                )
                ln2(__TS__SparseArraySpread(____array_363))
            end
        )
    end
    local function shrub(____, x, y)
        return M(
            _G,
            x,
            22,
            function()
                shadow(
                    _G,
                    __ADD(x, 3),
                    __ADD(y, 23),
                    16
                )
                ln2(
                    _G,
                    "#2e1e12",
                    __ADD(x, 11),
                    __ADD(y, 24),
                    __ADD(
                        __ADD(x, 11),
                        R(_G) * 4
                    ) - 2,
                    __ADD(y, 12),
                    2
                )
                do
                    local k = 0
                    while k < 6 + R(_G) * 4 do
                        local a = -math.pi * (0.1 + 0.8 * R(_G))
                        local L = 6 + R(_G) * 11
                        local sx = __ADD(x, 11)
                        local sy = __ADD(y, 21) - R(_G) * 8
                        ln2(
                            _G,
                            "#4a3222",
                            sx,
                            sy,
                            __ADD(
                                sx,
                                math.cos(a) * L
                            ),
                            sy + math.sin(a) * L,
                            1
                        )
                        k = k + 1
                    end
                end
                do
                    local k = 0
                    while k < 8 + R(_G) * 10 do
                        px(
                            _G,
                            __LT(
                                R(_G),
                                0.5
                            ) and "#3f7a2a" or "#5aa83a",
                            __ADD(
                                __ADD(x, 2),
                                R(_G) * 18
                            ),
                            __ADD(
                                __ADD(y, 2),
                                R(_G) * 15
                            ),
                            2,
                            2
                        )
                        k = k + 1
                    end
                end
            end
        )
    end
    local function tires(____, x, y)
        local n = 2 + (__LT(
            R(_G),
            0.4
        ) and 1 or 0)
        do
            local k = 0
            while k < n do
                local ox = R(_G) * 4 - 2
                g:save()
                tireFlat(
                    _G,
                    __ADD(x, ox),
                    __ADD(y, 16) - k * 7
                )
                g:restore()
                k = k + 1
            end
        end
    end
    tireFlat = function(____, x, y)
        shadow(
            _G,
            x,
            __ADD(y, 9),
            20
        )
        ell(
            _G,
            "#0e1014",
            __ADD(x, 9),
            __ADD(y, 5),
            10,
            5
        )
        ell(
            _G,
            "#1c2026",
            __ADD(x, 9),
            __ADD(y, 4),
            9,
            4
        )
        ell(
            _G,
            "#2a2e34",
            __ADD(x, 9),
            __ADD(y, 4),
            7,
            3
        )
        ell(
            _G,
            "#0e1014",
            __ADD(x, 9),
            __ADD(y, 5),
            4,
            2
        )
    end
    local function sign(____, x, y)
        return M(
            _G,
            x,
            18,
            function()
                local v = R(_G)
                if __LT(v, 0.25) then
                    shadow(
                        _G,
                        x - 4,
                        __ADD(y, 38),
                        28
                    )
                    ln2(
                        _G,
                        "#3a3f46",
                        x - 4,
                        __ADD(y, 36),
                        __ADD(x, 22),
                        __ADD(y, 34),
                        2
                    )
                    px(
                        _G,
                        "#0e1014",
                        __ADD(x, 16),
                        __ADD(y, 28),
                        14,
                        10
                    )
                    px(
                        _G,
                        "#e8c040",
                        __ADD(x, 17),
                        __ADD(y, 29),
                        12,
                        8
                    )
                    px(
                        _G,
                        "#14161a",
                        __ADD(x, 21),
                        __ADD(y, 31),
                        4,
                        3
                    )
                    return
                end
                local lean = (R(_G) - 0.5) * 12
                shadow(
                    _G,
                    __ADD(x, 4),
                    __ADD(y, 39),
                    8
                )
                ln2(
                    _G,
                    "#0e1014",
                    __ADD(x, 8),
                    __ADD(y, 40),
                    __ADD(
                        __ADD(x, 8),
                        lean
                    ),
                    __ADD(y, 9),
                    4
                )
                ln2(
                    _G,
                    "#6e747c",
                    __ADD(x, 8),
                    __ADD(y, 40),
                    __ADD(
                        __ADD(x, 8),
                        lean
                    ),
                    __ADD(y, 9),
                    2
                )
                local sx = __ADD(x, lean)
                px(
                    _G,
                    "#0e1014",
                    sx - 1,
                    y - 1,
                    18,
                    12
                )
                px(
                    _G,
                    "#e8c040",
                    sx,
                    y,
                    16,
                    10
                )
                px(
                    _G,
                    "#14161a",
                    __ADD(sx, 1),
                    __ADD(y, 1),
                    14,
                    1
                )
                px(
                    _G,
                    "#14161a",
                    __ADD(sx, 6),
                    __ADD(y, 3),
                    4,
                    3
                )
                px(
                    _G,
                    "#14161a",
                    __ADD(sx, 7),
                    __ADD(y, 6),
                    2,
                    2
                )
                px(
                    _G,
                    "#14161a",
                    __ADD(sx, 1),
                    __ADD(y, 8),
                    14,
                    1
                )
                if __LT(
                    R(_G),
                    0.6
                ) then
                    px(
                        _G,
                        "#7a3a1c",
                        __ADD(
                            __ADD(sx, 11),
                            R(_G) * 3
                        ),
                        __ADD(
                            __ADD(y, 2),
                            R(_G) * 4
                        ),
                        2,
                        2
                    )
                end
            end
        )
    end
    local function bags(____, x, y, w)
        local rows = 1 + __TRUNC(R(_G) * 3)
        shadow(
            _G,
            x,
            __ADD(y, 15),
            w
        )
        do
            local r = 0
            while r < rows do
                local yy = __ADD(y, 8) - r * 7
                local off = __MOD(r, 2) * 4
                local ww = w - r * 9
                do
                    local i = 0
                    while i < ww - 6 do
                        px(
                            _G,
                            "#2e2618",
                            __ADD(
                                __ADD(x, off),
                                i
                            ),
                            yy,
                            9,
                            8
                        )
                        px(
                            _G,
                            "#8a7a5a",
                            __ADD(
                                __ADD(
                                    __ADD(x, off),
                                    i
                                ),
                                1
                            ),
                            yy + 1,
                            7,
                            6
                        )
                        px(
                            _G,
                            "#a8987a",
                            __ADD(
                                __ADD(
                                    __ADD(x, off),
                                    i
                                ),
                                2
                            ),
                            yy + 1,
                            4,
                            1
                        )
                        px(
                            _G,
                            "#6a5c44",
                            __ADD(
                                __ADD(
                                    __ADD(x, off),
                                    i
                                ),
                                1
                            ),
                            yy + 6,
                            7,
                            1
                        )
                        i = i + 9
                    end
                end
                r = r + 1
            end
        end
    end
    local function stakes(____, x, y, w)
        return M(
            _G,
            x,
            w,
            function()
                local lean = 3 + R(_G) * 4
                shadow(
                    _G,
                    x,
                    __ADD(y, 19),
                    w
                )
                ln2(
                    _G,
                    "#3a2414",
                    x,
                    __ADD(y, 16),
                    __ADD(x, w),
                    __ADD(y, 16),
                    2
                )
                do
                    local i = 0
                    while __LT(i, w) do
                        local t = 7 + R(_G) * 9
                        ln2(
                            _G,
                            "#2a1a0e",
                            __ADD(x, i),
                            __ADD(y, 18),
                            __ADD(
                                __ADD(x, i),
                                lean
                            ),
                            __ADD(y, 18) - t,
                            3
                        )
                        ln2(
                            _G,
                            "#8a6444",
                            __ADD(
                                __ADD(x, i),
                                1
                            ),
                            __ADD(y, 17),
                            __ADD(
                                __ADD(x, i),
                                lean
                            ),
                            __ADD(y, 18) - t,
                            1
                        )
                        i = i + (4 + R(_G) * 4)
                    end
                end
            end
        )
    end
    local function wire(____, x, y)
        local L = 18 + R(_G) * 22
        local ph = R(_G) * 6
        local lx = x
        local ly = y
        do
            local i = 0
            while i <= L do
                local yy = __ADD(
                    y,
                    math.sin(i * 0.35 + ph) * 1.6
                )
                px(
                    _G,
                    __MOD(i, 3) == 0 and "#7a7e84" or "#4e5258",
                    __ADD(x, i),
                    yy,
                    1,
                    1
                )
                if __MOD(i, 6) == 3 then
                    px(
                        _G,
                        "#6a6e74",
                        __ADD(x, i) - 1,
                        yy - 1,
                        1,
                        1
                    )
                    px(
                        _G,
                        "#6a6e74",
                        __ADD(
                            __ADD(x, i),
                            1
                        ),
                        __ADD(yy, 1),
                        1,
                        1
                    )
                    px(
                        _G,
                        "#6a6e74",
                        __ADD(
                            __ADD(x, i),
                            1
                        ),
                        yy - 1,
                        1,
                        1
                    )
                    px(
                        _G,
                        "#6a6e74",
                        __ADD(x, i) - 1,
                        __ADD(yy, 1),
                        1,
                        1
                    )
                end
                i = i + 1
            end
        end
        px(
            _G,
            "rgba(0,0,0,.25)",
            __ADD(x, 1),
            __ADD(y, 3),
            L,
            1
        )
    end
    local function coil(____, x, y)
        local n = 3 + __TRUNC(R(_G) * 3)
        do
            local k = 0
            while k < n do
                local cx = __ADD(x, k * 4)
                local cy = __ADD(
                    y,
                    R(_G) - 0.5
                )
                do
                    local a = 0
                    while a < 12 do
                        local t = a / 12 * 6.283
                        local xx = __ADD(
                            cx,
                            math.cos(t) * 4
                        )
                        local yy = __ADD(
                            cy,
                            math.sin(t) * 2.6
                        )
                        if __LT(
                            R(_G),
                            0.85
                        ) then
                            px(
                                _G,
                                math.sin(t) < 0 and "#5a5e64" or "#7e838a",
                                xx,
                                yy,
                                1,
                                1
                            )
                        end
                        if __MOD(a, 4) == 1 and __LT(
                            R(_G),
                            0.6
                        ) then
                            px(
                                _G,
                                "#8a9096",
                                __ADD(
                                    xx,
                                    __LT(
                                        R(_G),
                                        0.5
                                    ) and 1 or -1
                                ),
                                yy - 1,
                                1,
                                1
                            )
                        end
                        a = a + 1
                    end
                end
                k = k + 1
            end
        end
        px(
            _G,
            "rgba(0,0,0,.22)",
            x - 3,
            __ADD(y, 4),
            n * 4 + 4,
            1
        )
    end
    local function paper(____, x, y)
        local w = 7 + __TRUNC(R(_G) * 5)
        local h = 4 + __TRUNC(R(_G) * 2)
        local sk = __LT(
            R(_G),
            0.5
        ) and 1 or -1
        local P0 = __LT(
            R(_G),
            0.5
        ) and "#8a8676" or "#7a7668"
        local P1 = "#5e5a4e"
        do
            local j = 0
            while j < h do
                local ____G_365 = _G
                local ____temp_364
                if sk > 0 then
                    ____temp_364 = j * 0.5
                else
                    ____temp_364 = (h - j) * 0.5
                end
                px(
                    ____G_365,
                    P0,
                    __ADD(x, ____temp_364),
                    __ADD(y, j),
                    w,
                    1
                )
                j = j + 1
            end
        end
        do
            local j = 1
            while j < h - 1 do
                if __LT(
                    R(_G),
                    0.8
                ) then
                    local ____G_367 = _G
                    local ____temp_366
                    if sk > 0 then
                        ____temp_366 = j * 0.5
                    else
                        ____temp_366 = (h - j) * 0.5
                    end
                    px(
                        ____G_367,
                        P1,
                        __ADD(
                            __ADD(x, 2),
                            ____temp_366
                        ),
                        __ADD(y, j),
                        w - 4 - __TRUNC(R(_G) * 3),
                        1
                    )
                end
                j = j + 1
            end
        end
        px(
            _G,
            "#9a9686",
            __ADD(x, sk > 0 and 0 or h * 0.5),
            y,
            w * 0.6,
            1
        )
        if __LT(
            R(_G),
            0.5
        ) then
            px(
                _G,
                "#4a463c",
                __ADD(x, w * 0.5),
                y,
                1,
                h
            )
        end
        px(
            _G,
            "rgba(0,0,0,.2)",
            __ADD(x, 1),
            __ADD(y, h),
            w,
            1
        )
    end
    local function can(____, x, y)
        local c = ({"#6a2a22", "#3a4a5a", "#5a5a2a", "#4a4e54"})[__TRUNC(R(_G) * 4) + 1]
        px(
            _G,
            "#16181c",
            x,
            y,
            5,
            3
        )
        px(
            _G,
            c,
            __ADD(x, 1),
            y,
            3,
            2
        )
        px(
            _G,
            "#8a8e94",
            x,
            y,
            1,
            2
        )
        px(
            _G,
            "rgba(0,0,0,.25)",
            x,
            __ADD(y, 3),
            5,
            1
        )
    end
    local function brick(____, x, y)
        px(
            _G,
            "#2a1a14",
            x,
            y,
            6,
            4
        )
        px(
            _G,
            "#5a3226",
            x,
            y,
            5,
            3
        )
        px(
            _G,
            "#6e4030",
            x,
            y,
            5,
            1
        )
        if __LT(
            R(_G),
            0.5
        ) then
            px(
                _G,
                "#2a1a14",
                __ADD(x, 7),
                __ADD(y, 2),
                4,
                3
            )
            px(
                _G,
                "#4e2c22",
                __ADD(x, 7),
                __ADD(y, 2),
                3,
                2
            )
        end
    end
    local function bone(____, x, y)
        local L = 5 + __TRUNC(R(_G) * 4)
        px(
            _G,
            "#7a7466",
            __ADD(x, 1),
            __ADD(y, 1),
            L,
            1
        )
        px(
            _G,
            "#8e887a",
            x,
            y,
            2,
            1
        )
        px(
            _G,
            "#8e887a",
            x,
            __ADD(y, 2),
            2,
            1
        )
        px(
            _G,
            "#8e887a",
            __ADD(x, L),
            y,
            2,
            1
        )
        px(
            _G,
            "#8e887a",
            __ADD(x, L),
            __ADD(y, 2),
            2,
            1
        )
    end
    local function shell(____, x, y)
        do
            local k = 0
            while k < 2 + __TRUNC(R(_G) * 4) do
                px(
                    _G,
                    __LT(
                        R(_G),
                        0.5
                    ) and "#7a6a34" or "#5e522a",
                    __ADD(
                        x,
                        R(_G) * 8
                    ),
                    __ADD(
                        y,
                        R(_G) * 4
                    ),
                    __LT(
                        R(_G),
                        0.5
                    ) and 2 or 1,
                    1
                )
                k = k + 1
            end
        end
    end
    local function glass(____, x, y)
        local c = __LT(
            R(_G),
            0.5
        ) and "#3e5a46" or "#5a4a2a"
        do
            local k = 0
            while k < 3 + __TRUNC(R(_G) * 3) do
                px(
                    _G,
                    c,
                    __ADD(
                        x,
                        R(_G) * 7
                    ),
                    __ADD(
                        y,
                        R(_G) * 3
                    ),
                    1,
                    1
                )
                k = k + 1
            end
        end
        px(
            _G,
            "#8a9a90",
            __ADD(
                x,
                R(_G) * 6
            ),
            __ADD(
                y,
                R(_G) * 2
            ),
            1,
            1
        )
    end
    local function rag(____, x, y)
        local c = ({"#3a3028", "#2e3238", "#3e3424"})[__TRUNC(R(_G) * 3) + 1]
        do
            local j = 0
            while j < 4 do
                px(
                    _G,
                    c,
                    __ADD(
                        x,
                        __TRUNC(R(_G) * 2)
                    ),
                    __ADD(y, j),
                    5 + __TRUNC(R(_G) * 4),
                    1
                )
                j = j + 1
            end
        end
        px(
            _G,
            "#1c1a16",
            __ADD(x, 2),
            __ADD(y, 1),
            2,
            1
        )
    end
    return {
        px = px,
        ell = ell,
        ln2 = ln2,
        car = car,
        cone = cone,
        tire = tire,
        barrel = barrel,
        skull = skull,
        hedge = hedge,
        block = block,
        rubble = rubble,
        wall = wall,
        fence = fence,
        shrub = shrub,
        tires = tires,
        sign = sign,
        bags = bags,
        stakes = stakes,
        wire = wire,
        coil = coil,
        paper = paper,
        can = can,
        brick = brick,
        bone = bone,
        shell = shell,
        glass = glass,
        rag = rag
    }
end
function paintBG(self)
    BG = newC(
        _G,
        math.floor(W * Z + 0.5),
        math.floor(H * Z + 0.5)
    )
    FG = newC(_G, BG.width, BG.height)
    local b = BG:getContext("2d")
    local function R()
        return math.random()
    end
    local kb = kit(_G, b, R)
    local px = kb.px
    local ell = kb.ell
    local PL = newC(_G, BG.width, BG.height)
    local pl = PL:getContext("2d")
    local k = kit(_G, pl, R)
    local function q(____, v)
        return math.floor(v * Z + 0.5)
    end
    local FX = q(_G, FENCE_X)
    local WW = q(_G, WALL_W)
    local FT = q(_G, FIELD_T)
    local FB = q(_G, FIELD_B)
    local BT = q(_G, BAR_T)
    local WF = q(_G, W)
    local HF = q(_G, H)
    local LN = LANE * Z
    local HH = q(_G, HUD_H)
    local sky = {
        "#1a0a06",
        "#240f08",
        "#2e140a",
        "#3a1a0c",
        "#46200f",
        "#522812",
        "#5e3016"
    }
    do
        local i = 0
        while i < 7 do
            px(
                _G,
                sky[i + 1],
                0,
                i * 6,
                WF,
                6
            )
            i = i + 1
        end
    end
    __TS__ArrayForEach(
        {
            {18, "#7a3418"},
            {14, "#c0602e"},
            {10, "#e07a3a"},
            {6, "#f0a050"},
            {3, "#fff0a0"}
        },
        function(____, ____bindingPattern0)
            local c
            local r
            r = ____bindingPattern0[1]
            c = ____bindingPattern0[2]
            return ell(
                _G,
                c,
                math.floor(WF * 0.82 + 0.5),
                20,
                r,
                r
            )
        end
    )
    do
        local x = 0
        while x < WF do
            local w = 16 + __TRUNC(R(_G) * 40)
            local h = 12 + __TRUNC(R(_G) * 24)
            px(
                _G,
                "#2e160c",
                x,
                HH - h,
                w,
                h
            )
            x = x + (w + __TRUNC(R(_G) * 6))
        end
    end
    do
        local x = 0
        while x < WF do
            local w = 20 + __TRUNC(R(_G) * 50)
            local h = 8 + __TRUNC(R(_G) * 26)
            local top = HH - h
            px(
                _G,
                "#120a08",
                x,
                top,
                w,
                h
            )
            px(
                _G,
                "#1c100c",
                x,
                top,
                3,
                h
            )
            do
                local i = 0
                while i < 6 do
                    px(
                        _G,
                        "#120a08",
                        x + __TRUNC(R(_G) * w),
                        top - 1 - __TRUNC(R(_G) * 8),
                        3,
                        8
                    )
                    i = i + 1
                end
            end
            do
                local i = 0
                while i < 5 do
                    if R(_G) < 0.5 then
                        px(
                            _G,
                            R(_G) < 0.75 and "#e89040" or "#46e0e8",
                            x + 3 + __TRUNC(R(_G) * (w - 6)),
                            top + 4 + __TRUNC(R(_G) * math.max(1, h - 8)),
                            2,
                            3
                        )
                    end
                    i = i + 1
                end
            end
            x = x + (w + __TRUNC(R(_G) * 6))
        end
    end
    local rx = FX + WW
    local rw = WF - rx
    local rh = FB - FT
    PF_roadNoise(
        b,
        rx,
        FT,
        rw,
        rh
    )
    do
        local i = 0
        while i < math.floor(70 * AR + 0.5) do
            local x = rx + R(_G) * rw
            local ____temp_368
            if R(_G) < 0.5 then
                ____temp_368 = FT + R(_G) * rh * 0.12
            else
                ____temp_368 = FB - R(_G) * rh * 0.12
            end
            local y = ____temp_368
            local r = 8 + R(_G) * 20
            local ry = r * 0.4
            do
                local j = -ry
                while j <= ry do
                    local w = r * math.sqrt(1 - j * j / (ry * ry))
                    do
                        local xx = -w
                        while xx <= w do
                            local t = hyp(_G, xx / r, j / ry)
                            if R(_G) < (1 - t) * 0.9 then
                                px(_G, "rgba(150,120,86,.28)", x + xx, y + j)
                            end
                            xx = xx + 1
                        end
                    end
                    j = j + 1
                end
            end
            i = i + 1
        end
    end
    do
        local i = 1
        while i < 5 do
            local y = FT + i * LN
            do
                local x = rx + 20
                while x < WF do
                    do
                        if R(_G) < 0.15 then
                            goto __continue1566
                        end
                        do
                            local kk = 0
                            while kk < 28 do
                                do
                                    local j = 0
                                    while j < 4 do
                                        do
                                            if R(_G) < 0.18 then
                                                goto __continue1571
                                            end
                                            px(
                                                _G,
                                                j == 0 and "#b0a040" or (j == 3 and "#6a5c24" or "#8a7a30"),
                                                x + kk,
                                                y - 2 + j,
                                                1,
                                                1
                                            )
                                        end
                                        ::__continue1571::
                                        j = j + 1
                                    end
                                end
                                kk = kk + 1
                            end
                        end
                    end
                    ::__continue1566::
                    x = x + 56
                end
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(170 * AR + 0.5) do
            local x = rx + 8 + R(_G) * (rw - 8)
            local y = FT + R(_G) * rh
            local dir = R(_G) * 6.28
            local n = 20 + R(_G) * 60
            do
                local kk = 0
                while kk < n do
                    px(
                        _G,
                        "#1e2125",
                        x,
                        y,
                        1,
                        1
                    )
                    if R(_G) < 0.25 then
                        px(
                            _G,
                            "#3a3e44",
                            x + 1,
                            y + 1,
                            1,
                            1
                        )
                    end
                    if R(_G) < 0.06 then
                        dir = dir + (R(_G) - 0.5)
                    end
                    x = x + (math.cos(dir) + (R(_G) - 0.5) * 1.2)
                    y = y + (math.sin(dir) + (R(_G) - 0.5) * 1.2)
                    if R(_G) < 0.02 then
                        px(
                            _G,
                            "#3f7a2a",
                            x,
                            y - 3,
                            1,
                            3
                        )
                        px(
                            _G,
                            "#5aa83a",
                            x + 1,
                            y - 4,
                            1,
                            3
                        )
                        px(
                            _G,
                            "#8ef04a",
                            x + 1,
                            y - 4,
                            1,
                            1
                        )
                    end
                    kk = kk + 1
                end
            end
            i = i + 1
        end
    end
    local function pickY(____, m, pw)
        if pw == nil then
            pw = 0.45
        end
        local s = R(_G) ^ pw
        local ____temp_369
        if R(_G) < 0.5 then
            ____temp_369 = 0.5 - 0.5 * s
        else
            ____temp_369 = 0.5 + 0.5 * s
        end
        local f = ____temp_369
        return __ADD(
            __ADD(FT, m),
            f * (rh - 2 * m)
        )
    end
    local function pickX()
        return rx + 40 + R(_G) * (rw - 100)
    end
    local function keepY(____, y)
        local c = 1 - math.abs((y - FT) / rh - 0.5) * 2
        return R(_G) < 1 - 0.8 * clamp(_G, c, 0, 1) ^ 0.9
    end
    do
        local i = 0
        while i < math.floor(5 * AR + 0.5) do
            local x = pickX(_G)
            local y = pickY(_G, 30, 0.8)
            ell(
                _G,
                "#1a1c20",
                x,
                y,
                13,
                7
            )
            ell(
                _G,
                "#3a3e44",
                x,
                y,
                11,
                6
            )
            do
                local kk = -8
                while kk <= 8 do
                    px(
                        _G,
                        "#26292e",
                        x + kk,
                        y - 4,
                        2,
                        9
                    )
                    kk = kk + 4
                end
            end
            px(
                _G,
                "#5a5e64",
                x - 10,
                y - 6,
                20,
                1
            )
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(16 * AR + 0.5) do
            local x = pickX(_G)
            local y = pickY(_G, 26, 0.6)
            local ex = 10 + __TRUNC(R(_G) * 12)
            local ey = 4 + __TRUNC(R(_G) * 4)
            ell(
                _G,
                "#16181c",
                x,
                y,
                ex,
                ey
            )
            ell(
                _G,
                "#22252a",
                x,
                __ADD(y, 1),
                ex - 2,
                ey - 1
            )
            ell(
                _G,
                "#2a3a44",
                x,
                __ADD(y, 1),
                ex - 4,
                math.max(1, ey - 2)
            )
            px(
                _G,
                "#6a8a9a",
                x - 3,
                y,
                4,
                1
            )
            px(
                _G,
                "#6a6e74",
                x - ex + 2,
                __ADD(
                    __ADD(y, ey),
                    1
                ),
                ex * 2 - 4,
                1
            )
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(12 * AR + 0.5) do
            local x = pickX(_G)
            local y = pickY(_G, 40, 0.7)
            do
                local kk = 0
                while kk < 90 do
                    px(
                        _G,
                        "rgba(8,6,4,.25)",
                        x + (R(_G) * 60 - 30),
                        __ADD(
                            y,
                            R(_G) * 24 - 12
                        ),
                        2 + R(_G) * 3,
                        2
                    )
                    kk = kk + 1
                end
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(5 * AR + 0.5) do
            local yy = pickY(_G, 30)
            if keepY(_G, yy) then
                k:block(
                    pickX(_G),
                    yy - 10
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(7 * AR + 0.5) do
            local yy = pickY(_G, 30)
            if keepY(_G, yy) then
                k:hedge(
                    pickX(_G),
                    yy - 12
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(16 * AR + 0.5) do
            local yy = pickY(_G, 24)
            if keepY(_G, yy) then
                k:cone(
                    pickX(_G),
                    yy - 8,
                    R(_G) < 0.3
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(12 * AR + 0.5) do
            local yy = pickY(_G, 24)
            if keepY(_G, yy) then
                k:tire(
                    pickX(_G),
                    yy - 8
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(9 * AR + 0.5) do
            local yy = pickY(_G, 26)
            if keepY(_G, yy) then
                k:barrel(
                    pickX(_G),
                    yy - 10
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(14 * AR + 0.5) do
            local yy = pickY(_G, 20)
            if keepY(_G, yy) then
                k:skull(
                    pickX(_G),
                    yy - 5
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(8 * AR + 0.5) do
            local yy = pickY(_G, 24)
            if keepY(_G, yy) then
                k:rubble(
                    pickX(_G),
                    yy - 8,
                    18 + R(_G) * 16,
                    6 + R(_G) * 6
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(3 * AR + 0.5) do
            local yy = pickY(_G, 30)
            if keepY(_G, yy) then
                k:stakes(
                    pickX(_G),
                    yy - 12,
                    24 + R(_G) * 14
                )
            end
            i = i + 1
        end
    end
    do
        local SM = {
            {"wire", 10},
            {"coil", 6},
            {"paper", 16},
            {"can", 10},
            {"brick", 8},
            {"bone", 7},
            {"shell", 14},
            {"glass", 10},
            {"rag", 7}
        }
        for ____, ____value in ipairs(SM) do
            local nm = ____value[1]
            local n = ____value[2]
            do
                local i = 0
                while i < math.floor(n * AR + 0.5) do
                    local yy = pickY(_G, 10, 0.75)
                    k[__IX(nm)](
                        k,
                        pickX(_G) - 20 + R(_G) * 40,
                        yy
                    )
                    i = i + 1
                end
            end
        end
    end
    do
        local i = 0
        while i < math.floor(700 * AR + 0.5) do
            local y = pickY(_G, 2, 0.35)
            px(
                _G,
                R(_G) < 0.5 and "#7a6a5a" or "#5a5e64",
                rx + R(_G) * rw,
                y,
                R(_G) < 0.3 and 2 or 1,
                R(_G) < 0.3 and 2 or 1
            )
            i = i + 1
        end
    end
    local EDGE = {
        {"rubble", 44, 16},
        {"wall", 52, 30},
        {"fence", 56, 32},
        {"shrub", 22, 24},
        {"tires", 18, 24},
        {"barrel", 16, 21},
        {"bags", 40, 16},
        {"block", 42, 19},
        {"car", 60, 29},
        {"sign", 16, 40},
        {"hedge", 24, 26},
        {"stakes", 36, 20}
    }
    local function put(____, K2, it, x, base)
        local nm, w, h = table.unpack(it, 1, 3)
        local y = base - h
        if nm == "rubble" then
            K2:rubble(
                x,
                base - 14 - R(_G) * 6,
                w * (0.7 + R(_G) * 0.5),
                14 + R(_G) * 6
            )
        elseif nm == "wall" then
            K2:wall(
                x,
                base - 22 - R(_G) * 12,
                __TRUNC(w * (0.7 + R(_G) * 0.6)),
                __TRUNC(22 + R(_G) * 12)
            )
        elseif nm == "fence" then
            K2:fence(
                x,
                y,
                __TRUNC(w * (0.7 + R(_G) * 0.5))
            )
        elseif nm == "bags" or nm == "stakes" then
            K2[__IX(nm)](K2, x, y, w)
        elseif nm == "car" then
            K2:car(
                x,
                y,
                R(_G) < 0.5,
                R(_G) < 0.6
            )
        else
            K2[__IX(nm)](K2, x, y)
        end
        return w
    end
    pl:save()
    pl:beginPath()
    pl:rect(rx, FT, rw, rh)
    pl:clip()
    do
        local pass = 0
        while pass < 2 do
            do
                local x = rx + 4 + pass * 20
                while x < WF do
                    local it = EDGE[__TRUNC(R(_G) * #EDGE) + 1]
                    x = x + (put(
                        _G,
                        k,
                        it,
                        x,
                        FT + 12 + pass * 10 + R(_G) * 8
                    ) * (0.7 + R(_G) * 0.5) + R(_G) * 16)
                end
            end
            pass = pass + 1
        end
    end
    pl:restore()
    outline(_G, PL, 2, 110)
    b:drawImage(PL, 0, 0)
    px(
        _G,
        "#1a2026",
        0,
        FT,
        FX,
        FB - FT
    )
    do
        local y = FT
        while y < FB do
            do
                local x = 0
                while x < FX do
                    px(
                        _G,
                        "#232a31",
                        x + 2,
                        y + 2,
                        84,
                        64
                    )
                    px(
                        _G,
                        "#2e363e",
                        x + 2,
                        y + 2,
                        84,
                        2
                    )
                    px(
                        _G,
                        "#161a1f",
                        x + 2,
                        y + 64,
                        84,
                        2
                    )
                    px(
                        _G,
                        "#1c2228",
                        x + 84,
                        y + 2,
                        2,
                        64
                    )
                    do
                        local j = 0
                        while j < 4 do
                            do
                                local kk = 0
                                while kk < 7 do
                                    local tx = x + 8 + kk * 11
                                    local ty = y + 12 + j * 14
                                    px(
                                        _G,
                                        "#2c343c",
                                        tx + (__T(__MOD(j, 2)) and 3 or 0),
                                        ty,
                                        6,
                                        2
                                    )
                                    px(
                                        _G,
                                        "#353e47",
                                        tx + (__T(__MOD(j, 2)) and 3 or 0),
                                        ty,
                                        6,
                                        1
                                    )
                                    kk = kk + 1
                                end
                            end
                            j = j + 1
                        end
                    end
                    for ____, ____value in ipairs({{6, 6}, {80, 6}, {6, 60}, {80, 60}}) do
                        local cx2 = ____value[1]
                        local cy2 = ____value[2]
                        px(
                            _G,
                            "#0e1014",
                            x + cx2 - 1,
                            y + cy2 - 1,
                            4,
                            4
                        )
                        px(
                            _G,
                            "#5a626c",
                            x + cx2,
                            y + cy2,
                            2,
                            2
                        )
                        px(
                            _G,
                            "#8a929a",
                            x + cx2,
                            y + cy2,
                            1,
                            1
                        )
                    end
                    if R(_G) < 0.45 then
                        px(
                            _G,
                            "#4a2a18",
                            x + 10 + R(_G) * 50,
                            y + 10 + R(_G) * 40,
                            8 + R(_G) * 14,
                            4 + R(_G) * 8
                        )
                        px(
                            _G,
                            "#6a3a20",
                            x + 14 + R(_G) * 44,
                            y + 14 + R(_G) * 36,
                            4,
                            2
                        )
                    end
                    x = x + 88
                end
            end
            y = y + 68
        end
    end
    do
        local x = 0
        while x < FX do
            do
                local kk = 0
                while kk < 8 do
                    px(
                        _G,
                        __T(__MOD(
                            __TRUNC(x / 16),
                            2
                        )) and "#14161a" or "#e8c040",
                        x + kk,
                        FT + 4,
                        1,
                        6
                    )
                    kk = kk + 1
                end
            end
            do
                local kk = 8
                while kk < 16 do
                    px(
                        _G,
                        __T(__MOD(
                            __TRUNC(x / 16),
                            2
                        )) and "#e8c040" or "#14161a",
                        x + kk,
                        FT + 4,
                        1,
                        6
                    )
                    kk = kk + 1
                end
            end
            x = x + 16
        end
    end
    do
        local r = 0
        while r < ROWS do
            do
                local c = 0
                while c < COLS do
                    local x = math.floor(GX[c + 1] * Z + 0.5)
                    local y = math.floor(CY(_G, r) * Z + 0.5)
                    local s = math.floor(CS * Z + 0.5)
                    px(
                        _G,
                        "#0e1216",
                        x - 4,
                        y - 4,
                        s + 8,
                        s + 8
                    )
                    px(
                        _G,
                        "#161b20",
                        x,
                        y,
                        s,
                        s
                    )
                    px(
                        _G,
                        "#1c2228",
                        x + 2,
                        y + 2,
                        s - 4,
                        s - 4
                    )
                    do
                        local kk = 6
                        while kk < s do
                            px(
                                _G,
                                "#20272e",
                                x + 2,
                                y + kk,
                                s - 4,
                                1
                            )
                            px(
                                _G,
                                "#20272e",
                                x + kk,
                                y + 2,
                                1,
                                s - 4
                            )
                            kk = kk + 12
                        end
                    end
                    px(
                        _G,
                        "#24303a",
                        x + s / 2 - 6,
                        y + s / 2 - 1,
                        12,
                        2
                    )
                    px(
                        _G,
                        "#24303a",
                        x + s / 2 - 1,
                        y + s / 2 - 6,
                        2,
                        12
                    )
                    local Y = "#a07a20"
                    local Yh = "#e8c040"
                    for ____, ____value in ipairs({{x - 4, y - 4, 1, 1}, {x + s + 3, y - 4, -1, 1}, {x - 4, y + s + 3, 1, -1}, {x + s + 3, y + s + 3, -1, -1}}) do
                        local qx = ____value[1]
                        local qy = ____value[2]
                        local sx = ____value[3]
                        local sy = ____value[4]
                        local ____px_373 = px
                        local ____G_372 = _G
                        local ____temp_370
                        if sx > 0 then
                            ____temp_370 = qx
                        else
                            ____temp_370 = qx - 11
                        end
                        local ____temp_371
                        if qy < y then
                            ____temp_371 = qy
                        else
                            ____temp_371 = qy - 3
                        end
                        ____px_373(
                            ____G_372,
                            Y,
                            ____temp_370,
                            ____temp_371,
                            12,
                            4
                        )
                        local ____px_377 = px
                        local ____G_376 = _G
                        local ____temp_374
                        if qx < x then
                            ____temp_374 = qx
                        else
                            ____temp_374 = qx - 3
                        end
                        local ____temp_375
                        if sy > 0 then
                            ____temp_375 = qy
                        else
                            ____temp_375 = qy - 11
                        end
                        ____px_377(
                            ____G_376,
                            Y,
                            ____temp_374,
                            ____temp_375,
                            4,
                            12
                        )
                        local ____px_381 = px
                        local ____G_380 = _G
                        local ____temp_378
                        if sx > 0 then
                            ____temp_378 = qx
                        else
                            ____temp_378 = qx - 11
                        end
                        local ____temp_379
                        if qy < y then
                            ____temp_379 = qy
                        else
                            ____temp_379 = qy - 3
                        end
                        ____px_381(
                            ____G_380,
                            Yh,
                            ____temp_378,
                            ____temp_379,
                            12,
                            1
                        )
                    end
                    c = c + 1
                end
            end
            r = r + 1
        end
    end
    px(
        _G,
        "#05080a",
        FX - 4,
        FT,
        WW + 8,
        FB - FT
    )
    do
        local y = FT
        while y < FB do
            local rust = R(_G) < 0.12
            px(
                _G,
                rust and "#6a3a20" or "#454a52",
                FX,
                y,
                WW,
                10
            )
            px(
                _G,
                rust and "#8a4e28" or "#5a6068",
                FX,
                y,
                WW,
                2
            )
            px(
                _G,
                "#2a2e34",
                FX,
                y + 10,
                WW,
                2
            )
            px(
                _G,
                "#8a929a",
                FX + 3,
                y + 4,
                2,
                2
            )
            px(
                _G,
                "#8a929a",
                FX + WW - 5,
                y + 4,
                2,
                2
            )
            px(
                _G,
                "#33383e",
                FX + WW / 2,
                y + 2,
                1,
                8
            )
            if not rust and R(_G) < 0.15 then
                px(
                    _G,
                    "#6a3a20",
                    FX + 4 + R(_G) * (WW - 10),
                    y + 3,
                    4,
                    3
                )
            end
            y = y + 12
        end
    end
    do
        local i = 0
        while i < 5 do
            local y0 = q(_G, FIELD_T + i * LANE + 22.5)
            do
                local kk = 0
                while kk < 60 do
                    do
                        local j = 0
                        while j < WW - 8 do
                            px(
                                _G,
                                __T(__MOD(
                                    __SHR(j + kk, 2),
                                    2
                                )) and "#e8c040" or "#14161a",
                                FX + 4 + j,
                                y0 + kk,
                                1,
                                1
                            )
                            j = j + 1
                        end
                    end
                    kk = kk + 1
                end
            end
            px(
                _G,
                "#8a929a",
                FX + 2,
                y0 - 4,
                WW - 4,
                2
            )
            px(
                _G,
                "#8a929a",
                FX + 2,
                y0 + 60,
                WW - 4,
                2
            )
            i = i + 1
        end
    end
    do
        local i = 0
        while i <= 5 do
            local y = q(_G, FIELD_T + i * LANE - 8)
            px(
                _G,
                "#05080a",
                FX - 8,
                y,
                WW + 16,
                32
            )
            px(
                _G,
                "#6e747c",
                FX - 6,
                y + 2,
                WW + 12,
                28
            )
            px(
                _G,
                "#9aa2aa",
                FX - 6,
                y + 2,
                WW + 12,
                3
            )
            px(
                _G,
                "#454a52",
                FX - 6,
                y + 26,
                WW + 12,
                4
            )
            px(
                _G,
                "#5a6068",
                FX - 6,
                y + 8,
                2,
                16
            )
            px(
                _G,
                "#5a6068",
                FX + WW + 4,
                y + 8,
                2,
                16
            )
            px(
                _G,
                "#0e1014",
                FX + 6,
                y + 10,
                16,
                10
            )
            px(
                _G,
                "#8a5a1a",
                FX + 8,
                y + 12,
                12,
                6
            )
            px(
                _G,
                "#e8a040",
                FX + 8,
                y + 12,
                12,
                3
            )
            px(
                _G,
                "#fff0c0",
                FX + 10,
                y + 12,
                4,
                1
            )
            i = i + 1
        end
    end
    do
        local y = FT + 8
        while y < FB do
            do
                local ly = __MOD(y - FT, LN)
                if ly < LN * 0.14 or ly > LN * 0.88 then
                    goto __continue1672
                end
                px(
                    _G,
                    "#05080a",
                    FX + WW,
                    y,
                    16,
                    8
                )
                px(
                    _G,
                    "#8a929a",
                    FX + WW,
                    y + 2,
                    12,
                    4
                )
                px(
                    _G,
                    "#c4ccd4",
                    FX + WW,
                    y + 2,
                    12,
                    1
                )
                px(
                    _G,
                    "#e8ece8",
                    FX + WW + 12,
                    y + 3,
                    4,
                    2
                )
            end
            ::__continue1672::
            y = y + 24
        end
    end
    do
        local y = FT + 4
        while y < FB - 4 do
            local x = FX + WW + 24 + math.floor(5 * math.sin(y * 0.45) + 0.5)
            px(
                _G,
                "#4a5058",
                x,
                y,
                1,
                1
            )
            if __MOD(y, 9) == 0 then
                px(
                    _G,
                    "#8a929a",
                    x - 1,
                    y,
                    3,
                    1
                )
            end
            y = y + 1
        end
    end
    px(
        _G,
        "#05080a",
        0,
        FB,
        WF,
        HF - FB
    )
    px(
        _G,
        "#141920",
        0,
        BT,
        WF,
        HF - BT
    )
    px(
        _G,
        "#2e3640",
        0,
        BT,
        WF,
        2
    )
    do
        local x = 0
        while x < WF do
            px(
                _G,
                __T(__MOD(
                    __TRUNC(x / 24),
                    2
                )) and "#14161a" or "#a07a20",
                x,
                FB,
                24,
                4
            )
            x = x + 24
        end
    end
    do
        local x = 8
        while x < WF do
            px(
                _G,
                "#2e3640",
                x,
                HF - 10,
                4,
                4
            )
            px(
                _G,
                "#46505a",
                x,
                HF - 10,
                2,
                2
            )
            x = x + 80
        end
    end
    local f = FG:getContext("2d")
    local FP = newC(_G, FG.width, FG.height)
    local fp = FP:getContext("2d")
    local k2 = kit(_G, fp, R)
    fp:save()
    fp:beginPath()
    fp:rect(rx, FT, rw, FB - FT + 4)
    fp:clip()
    do
        local pass = 0
        while pass < 2 do
            do
                local x = rx + 4 + pass * 24
                while x < WF do
                    local it = EDGE[__TRUNC(R(_G) * #EDGE) + 1]
                    x = x + (put(
                        _G,
                        k2,
                        it,
                        x,
                        FB + 2 - pass * 6 - R(_G) * 4
                    ) * (0.75 + R(_G) * 0.5) + R(_G) * 22)
                end
            end
            pass = pass + 1
        end
    end
    fp:restore()
    outline(_G, FP, 2, 110)
    f:drawImage(FP, 0, 0)
end
MB = NULL
MW = NULL
MF = NULL
MN = {
    t = 0,
    last = 0,
    stars = {},
    smoke = {},
    crows = {},
    horde = {},
    heroes = {},
    shots = {},
    puffs = {},
    ash = {},
    fire = 1.2
}
MTINT = __TS__New(Map)
mtint = function(____, c)
    if not MTINT:has(c) then
        MTINT:set(
            c,
            tint(_G, c, "#140a12")
        )
    end
    return MTINT:get(c)
end
function paintMenu(self)
    MB = newC(_G, BG.width, BG.height)
    MW = newC(_G, BG.width, BG.height)
    MF = newC(_G, BG.width, BG.height)
    local function R()
        return math.random()
    end
    local WF = MB.width
    local HF = MB.height
    local hz = math.floor(HF * 0.6 + 0.5)
    local gy = hz + 12
    do
        local g = MB:getContext("2d")
        local k = kit(_G, g, R)
        local px = k.px
        local ell = k.ell
        g.imageSmoothingEnabled = false
        PF_menuSky(g, WF, HF, hz)
        do
            local i = 0
            while i < 240 do
                px(
                    _G,
                    R(_G) < 0.5 and "#8a84a8" or "#5a5478",
                    R(_G) * WF,
                    R(_G) * hz * 0.55,
                    1,
                    1
                )
                i = i + 1
            end
        end
        do
            local i = 0
            while i < 60 do
                local ____MN_stars_382 = MN.stars
                ____MN_stars_382[#____MN_stars_382 + 1] = {
                    x = R(_G) * WF,
                    y = R(_G) * hz * 0.5,
                    p = R(_G) * 6.28,
                    s = R(_G) < 0.2 and 2 or 1
                }
                i = i + 1
            end
        end
        local mx = math.floor(WF * 0.5 + 0.5)
        local my = math.floor(HF * 0.2 + 0.5)
        do
            local r = 120
            while r > 62 do
                g.fillStyle = "rgba(255,196,140,.025)"
                g:beginPath()
                g:arc(
                    mx,
                    my,
                    r,
                    0,
                    6.29
                )
                __CM(g, "fill")
                r = r - 5
            end
        end
        ell(
            _G,
            "#d8c8a8",
            mx,
            my,
            60,
            60
        )
        ell(
            _G,
            "#ecdcbc",
            mx - 5,
            my - 5,
            50,
            50
        )
        ell(
            _G,
            "#f8ecd2",
            mx - 10,
            my - 10,
            34,
            34
        )
        for ____, ____value in ipairs({
            {-22, -8, 10},
            {16, 14, 14},
            {-6, 26, 7},
            {26, -22, 8},
            {-32, 18, 6},
            {6, -30, 5}
        }) do
            local a = ____value[1]
            local b2 = ____value[2]
            local r = ____value[3]
            ell(
                _G,
                "#cdbd98",
                mx + a,
                my + b2,
                r,
                r
            )
            ell(
                _G,
                "#c2b28c",
                mx + a + 2,
                my + b2 + 2,
                math.max(1, r - 3),
                math.max(1, r - 3)
            )
        end
        local function city(____, base, col, hMin, hMax, win)
            do
                local x = -10
                while __LT(x, WF) do
                    local w = 18 + __TRUNC(R(_G) * 48)
                    local h = __ADD(
                        hMin,
                        R(_G) * (hMax - hMin)
                    )
                    local top = base - h
                    px(
                        _G,
                        col,
                        x,
                        top,
                        w,
                        __ADD(h, 4)
                    )
                    if R(_G) < 0.4 then
                        do
                            local j = 0
                            while j < 7 do
                                px(
                                    _G,
                                    col,
                                    x + R(_G) * w,
                                    top - R(_G) * 16,
                                    3,
                                    16
                                )
                                j = j + 1
                            end
                        end
                    end
                    if R(_G) < 0.12 then
                        px(
                            _G,
                            col,
                            x + w / 2,
                            top - 34,
                            3,
                            34
                        )
                        px(
                            _G,
                            col,
                            x + w / 2 - 16,
                            top - 34,
                            34,
                            3
                        )
                        k:ln2(
                            col,
                            x + w / 2 + 16,
                            top - 32,
                            x + w / 2 + 16,
                            top - 14,
                            1
                        )
                    end
                    if __T(win) then
                        do
                            local j = 0
                            while j < w * h / 160 do
                                if R(_G) < 0.3 then
                                    px(
                                        _G,
                                        R(_G) < 0.8 and "#e89040" or "#ffd070",
                                        x + 3 + R(_G) * (w - 6),
                                        top + 4 + R(_G) * (h - 8),
                                        2,
                                        2
                                    )
                                end
                                j = j + 1
                            end
                        end
                    end
                    x = x + (w + __TRUNC(R(_G) * 6))
                end
            end
        end
        city(
            _G,
            hz + 4,
            "#3e2030",
            50,
            160,
            false
        )
        do
            local x = 0
            while x < WF * 0.42 do
                local y = hz - 46 + math.sin(x / 70) * 3
                px(
                    _G,
                    "#28141e",
                    x,
                    y,
                    1,
                    9
                )
                x = x + 1
            end
        end
        do
            local x = 40
            while x < WF * 0.4 do
                px(
                    _G,
                    "#28141e",
                    x,
                    hz - 40,
                    8,
                    44
                )
                x = x + 90
            end
        end
        do
            local j = 0
            while j < 5 do
                k:ln2(
                    "#28141e",
                    WF * 0.42,
                    hz - 44 + j * 2,
                    WF * 0.42 + 6 + j * 3,
                    hz - 50 - j * 4,
                    1
                )
                j = j + 1
            end
        end
        city(
            _G,
            hz + 8,
            "#26141e",
            34,
            120,
            false
        )
        city(
            _G,
            hz + 12,
            "#140a10",
            22,
            84,
            true
        )
        do
            local i = 0
            while i < 2600 do
                px(
                    _G,
                    R(_G) < 0.5 and "#2e1e16" or "#140c08",
                    R(_G) * WF,
                    gy + R(_G) * (HF - gy),
                    R(_G) < 0.3 and 2 or 1,
                    1
                )
                i = i + 1
            end
        end
        do
            local y = gy
            while __LT(y, HF) do
                local t = (y - gy) / (HF - gy)
                local w = 20 + t * WF * 0.5
                local cx = WF * 0.56 - t * WF * 0.08
                px(
                    _G,
                    "rgba(60,56,58,.55)",
                    cx - w / 2,
                    y,
                    w,
                    1
                )
                if __MOD(
                    __SHR(y, 3),
                    3
                ) == 0 and t > 0.1 then
                    px(
                        _G,
                        "rgba(200,180,110,.35)",
                        cx - 2,
                        y,
                        4 + t * 4,
                        1
                    )
                end
                y = y + 1
            end
        end
    end
    for ____, sx in ipairs({WF * 0.16, WF * 0.8, WF * 0.64}) do
        local ____MN_smoke_383 = MN.smoke
        ____MN_smoke_383[#____MN_smoke_383 + 1] = {
            x = sx,
            base = hz,
            ps = __TS__ArrayFrom(
                {length = 60},
                function(____, _, i) return {
                    t = i / 60,
                    o = R(_G) * 6
                } end
            )
        }
    end
    local mx = WF * 0.5
    local my = HF * 0.2
    do
        local i = 0
        while i < 7 do
            local ____MN_crows_384 = MN.crows
            ____MN_crows_384[#____MN_crows_384 + 1] = {
                x = mx - 160 + R(_G) * 360,
                y = my - 40 + R(_G) * 140,
                s = 1 + R(_G) * 0.6,
                v = 14 + R(_G) * 16,
                p = R(_G) * 4
            }
            i = i + 1
        end
    end
    MN.boss = {x = WF * 0.84, y = gy + 70, s = 1.6}
    local horde = {
        "rat",
        "rat",
        "rat",
        "runner",
        "crawler",
        "beetle",
        "rat",
        "spitter",
        "brute",
        "runner"
    }
    do
        local row = 0
        while row < 9 do
            local y = gy + 20 + row * row * 4.2
            local s = 0.9 + row * 0.28
            local dk = math.max(0.15, 0.78 - row * 0.07)
            do
                local n = 0
                while n < math.floor((7 + row) * WF / 1280 + 0.5) do
                    local ____MN_horde_385 = MN.horde
                    ____MN_horde_385[#____MN_horde_385 + 1] = {
                        key = horde[__TRUNC(R(_G) * #horde) + 1],
                        x = WF * 0.58 + R(_G) * WF * 0.44,
                        y = y + R(_G) * 6,
                        s = s,
                        dk = dk,
                        p = R(_G) * 10,
                        hf = 0
                    }
                    n = n + 1
                end
            end
            row = row + 1
        end
    end
    __TS__ArraySort(
        MN.horde,
        function(____, a, b) return a.y - b.y end
    )
    local wx = WF * 0.26
    local wy = gy + 40
    local tx = wx - 70
    MN.wx = wx
    MN.wy = wy
    MN.tx = tx
    do
        local g = MW:getContext("2d")
        local k = kit(_G, g, R)
        local px = k.px
        px(
            _G,
            "#0a0c0e",
            0,
            wy - 6,
            wx + 6,
            HF - wy + 6
        )
        do
            local y = wy
            while __LT(y, HF) do
                px(
                    _G,
                    "#3a3f46",
                    0,
                    y,
                    wx,
                    12
                )
                px(
                    _G,
                    "#4e545c",
                    0,
                    y,
                    wx,
                    2
                )
                px(
                    _G,
                    "#22262c",
                    0,
                    y + 12,
                    wx,
                    2
                )
                do
                    local x = 8
                    while x < wx do
                        px(
                            _G,
                            "#8a929a",
                            x,
                            y + 5,
                            2,
                            2
                        )
                        x = x + 26
                    end
                end
                if R(_G) < 0.3 then
                    px(
                        _G,
                        "#6a3a20",
                        R(_G) * wx,
                        y + 3,
                        10,
                        5
                    )
                end
                y = y + 14
            end
        end
        do
            local x = 0
            while x < wx do
                px(
                    _G,
                    __T(__MOD(
                        __TRUNC(x / 16),
                        2
                    )) and "#14161a" or "#e8c040",
                    x,
                    wy,
                    16,
                    5
                )
                x = x + 16
            end
        end
        do
            local x = 4
            while x < wx do
                px(
                    _G,
                    "#2e2618",
                    x,
                    wy - 10,
                    11,
                    9
                )
                px(
                    _G,
                    "#8a7a5a",
                    x + 1,
                    wy - 9,
                    9,
                    6
                )
                px(
                    _G,
                    "#a8987a",
                    x + 2,
                    wy - 9,
                    5,
                    1
                )
                x = x + 12
            end
        end
        px(
            _G,
            "#14161a",
            tx,
            wy - 150,
            46,
            150
        )
        px(
            _G,
            "#3a3f46",
            tx + 3,
            wy - 146,
            40,
            146
        )
        do
            local y = wy - 140
            while y < wy do
                k:ln2(
                    "#22262c",
                    tx + 4,
                    y,
                    tx + 42,
                    y + 16,
                    2
                )
                y = y + 18
            end
        end
        px(
            _G,
            "#14161a",
            tx - 8,
            wy - 166,
            62,
            18
        )
        px(
            _G,
            "#5a6068",
            tx - 6,
            wy - 164,
            58,
            14
        )
        px(
            _G,
            "#8a929a",
            tx - 6,
            wy - 164,
            58,
            2
        )
        px(
            _G,
            "#14161a",
            tx + 12,
            wy - 160,
            22,
            8
        )
        px(
            _G,
            "#9aa2aa",
            tx + 20,
            wy - 200,
            2,
            36
        )
    end
    MN.heroes = {
        {
            key = "chick3",
            x = wx - 200,
            y = wy - 8,
            s = 3,
            p = 0
        },
        {
            key = "goose3",
            x = wx - 120,
            y = wy - 8,
            s = 3,
            p = 1.3
        },
        {
            key = "rabbit3",
            x = wx - 40,
            y = wy - 8,
            s = 3,
            p = 2.1,
            gun = true
        },
        {
            key = "cow3",
            x = wx + 90,
            y = HF - 40,
            s = 3,
            p = 0.4,
            car = true
        },
        {
            key = "chick2",
            x = wx + 30,
            y = HF - 30,
            s = 2.6,
            p = 2.7
        },
        {
            key = "rabbit2",
            x = wx + 170,
            y = HF - 22,
            s = 2.6,
            p = 3.3
        }
    }
    do
        local g = MF:getContext("2d")
        local k = kit(_G, g, R)
        do
            local x = 0
            while __LT(x, WF) do
                g:save()
                g.globalAlpha = 0.85
                k:rubble(
                    x,
                    HF - 22,
                    50 + R(_G) * 40,
                    14 + R(_G) * 10
                )
                g:restore()
                x = x + (60 + R(_G) * 80)
            end
        end
        local vg = g:createRadialGradient(
            WF / 2,
            HF * 0.45,
            HF * 0.25,
            WF / 2,
            HF * 0.5,
            WF * 0.75
        )
        vg:addColorStop(0, "rgba(0,0,0,0)")
        vg:addColorStop(1, "rgba(0,0,0,.55)")
        g.fillStyle = vg
        g:fillRect(0, 0, WF, HF)
    end
    do
        local i = 0
        while i < 70 do
            local ____MN_ash_386 = MN.ash
            ____MN_ash_386[#____MN_ash_386 + 1] = {
                x = R(_G) * WF,
                y = R(_G) * HF,
                v = 8 + R(_G) * 20,
                s = R(_G) < 0.3 and 2 or 1
            }
            i = i + 1
        end
    end
end
MWH = __TS__New(Map)
mwhite = function(____, c)
    if not MWH:has(c) then
        MWH:set(
            c,
            whiteOf(_G, c)
        )
    end
    return MWH:get(c)
end
function menuSpr(self, g, key, x, y, s, flip, dark, fr, fi, white)
    local SP = SPR[__IX(key)]
    local arr = SP[__IX(fr)]
    local f = arr[__MOD(
        __ADD(
            __MOD(
                fi,
                __LEN(arr)
            ),
            __LEN(arr)
        ),
        __LEN(arr)
    ) + 1]
    local b = f.c
    local ____jo_387 = b.r
    if not __T(____jo_387) then
        ____jo_387 = 1
    end
    local rr = ____jo_387
    local c = hiOf(
        _G,
        b,
        math.max(1, 2 / rr)
    )
    g:save()
    g:translate(
        math.floor(x + 0.5),
        math.floor(y + 0.5)
    )
    if __T(flip) then
        g:scale(-1, 1)
    end
    local X = __TS__Number(-SP.ax) * s
    local Y = __TS__Number(-SP.ay) * s
    local w = b.width / rr * s
    local h = b.height / rr * s
    local ____g_389 = g
    local ____g_drawImage_390 = g.drawImage
    local ____white_388
    if __T(white) then
        ____white_388 = mwhite(_G, c)
    else
        ____white_388 = c
    end
    ____g_drawImage_390(
        ____g_389,
        ____white_388,
        X,
        Y,
        w,
        h
    )
    if __GT(dark, 0) then
        g.globalAlpha = dark
        g:drawImage(
            mtint(_G, c),
            X,
            Y,
            w,
            h
        )
    end
    g:restore()
end
function drawMenu(self)
    local now = PF_now() / 1000
    local ____MN_last_391
    if __T(MN.last) then
        ____MN_last_391 = clamp(_G, now - MN.last, 0, 0.05)
    else
        ____MN_last_391 = 0
    end
    local dt = ____MN_last_391
    MN.last = now
    MN.t = MN.t + dt
    local t = MN.t
    local g = ctx
    local WF = MB.width
    local HF = MB.height
    g:save()
    g:scale(W / WF, H / HF)
    g:drawImage(
        MB,
        0,
        0,
        WF,
        HF
    )
    for ____, s in ipairs(MN.stars) do
        local a = 0.35 + 0.65 * math.max(
            0,
            math.sin(__ADD(t * 1.8, s.p))
        )
        g.fillStyle = ("rgba(255,248,224," .. __TS__NumberToFixed(a, 2)) .. ")"
        g:fillRect(
            math.floor(s.x + 0.5),
            math.floor(s.y + 0.5),
            s.s,
            s.s
        )
    end
    for ____, sm in ipairs(MN.smoke) do
        for ____, q in __TS__Iterator(sm.ps) do
            q.t = q.t + dt * 0.04
            if __GT(q.t, 1) then
                q.t = q.t - 1
            end
            local tt = q.t
            local x = __ADD(
                sm.x,
                math.sin(__ADD(tt * 7, q.o)) * 18 * tt
            ) - 14 * tt
            local y = sm.base - tt * sm.base * 0.9
            g.fillStyle = ("rgba(24,18,24," .. __TS__NumberToFixed(0.42 * (1 - tt), 3)) .. ")"
            g:fillRect(
                math.floor(x + 0.5),
                math.floor(y + 0.5),
                math.floor(8 + tt * 36 + 0.5),
                math.floor(6 + tt * 8 + 0.5)
            )
        end
    end
    local tx = MN.tx
    local wy = MN.wy
    local lx = __ADD(tx, 23)
    local ly = wy - 156
    local sw = math.sin(t * 0.45) * 0.5
    g.fillStyle = "rgba(255,214,140,.07)"
    g:beginPath()
    g:moveTo(lx, ly)
    g:lineTo(
        __ADD(
            lx,
            math.cos(-0.35 + sw) * 900
        ),
        ly + math.sin(-0.35 + sw) * 900
    )
    g:lineTo(
        __ADD(
            lx,
            math.cos(-0.12 + sw) * 900
        ),
        ly + math.sin(-0.12 + sw) * 900
    )
    g:closePath()
    __CM(g, "fill")
    for ____, c in ipairs(MN.crows) do
        c.x = c.x - c.v * dt
        if __LT(c.x, -60) then
            c.x = __ADD(WF, 60)
            c.y = HF * 0.06 + math.random() * HF * 0.32
        end
        menuSpr(
            _G,
            g,
            "crow",
            c.x,
            __ADD(
                c.y,
                math.sin(__ADD(t * 2, c.p)) * 4
            ),
            c.s,
            true,
            0.82,
            "idle",
            __TRUNC(__ADD(t * 9, c.p))
        )
    end
    local B = MN.boss
    menuSpr(
        _G,
        g,
        "king",
        B.x,
        B.y,
        B.s,
        true,
        0.62,
        "walk",
        __TRUNC(t * 2.2)
    )
    for ____, h in ipairs(MN.horde) do
        h.hf = math.max(0, h.hf - dt)
        local A = ANIM[__IX(h.key)]
        menuSpr(
            _G,
            g,
            h.key,
            __ADD(
                h.x,
                math.sin(__ADD(t * 0.7, h.p)) * 3 * h.s
            ),
            h.y,
            h.s,
            true,
            h.dk,
            __T(A.hover) and "idle" or "walk",
            __TRUNC(__ADD(
                t * (__T(A.hover) and 8 or 5),
                h.p
            )),
            __GT(h.hf, 0)
        )
    end
    g:drawImage(
        MW,
        0,
        0,
        WF,
        HF
    )
    local fl = math.sin(t * 9) * 0.5 + 0.5
    g.fillStyle = "#ffd070"
    g:fillRect(
        __ADD(tx, 14),
        wy - 158,
        18,
        4
    )
    g.fillStyle = ("rgba(255,220,140," .. __TS__NumberToFixed(0.15 + 0.1 * fl, 2)) .. ")"
    g:fillRect(tx - 4, wy - 166, 54, 20)
    do
        local k = 0
        while k < 4 do
            local wv = math.floor(math.sin(t * 6 - k * 0.9) * 2 + 0.5)
            g.fillStyle = __T(__MOD(k, 2)) and "#a84a1e" or "#c0602e"
            g:fillRect(
                __ADD(
                    __ADD(tx, 22),
                    k * 5
                ),
                wy - 200 + wv,
                5,
                12
            )
            k = k + 1
        end
    end
    MN.fire = MN.fire - dt
    for ____, h in ipairs(MN.heroes) do
        local fr = "idle"
        local fi = __TRUNC(__ADD(t * 3, h.p))
        if __T(h.gun) then
            if MN.fire <= 0 then
                MN.fire = 0.9 + math.random() * 0.9
                h.ft = 0.3
                local tg = MN.horde[__TRUNC(#MN.horde * 0.4 + math.random() * #MN.horde * 0.6) + 1]
                local ____MN_shots_392 = MN.shots
                ____MN_shots_392[#____MN_shots_392 + 1] = {
                    x = __ADD(h.x, 62),
                    y = h.y - 48,
                    tx = tg.x,
                    ty = tg.y - 18 * tg.s,
                    tg = tg,
                    k = 0
                }
            end
            if __GT(h.ft, 0) then
                h.ft = h.ft - dt
                fr = "atk"
                fi = __TRUNC((0.3 - h.ft) / 0.3 * 4)
                g.fillStyle = "rgba(255,200,90,.5)"
                g:fillRect(
                    __ADD(h.x, 56),
                    h.y - 54,
                    14,
                    12
                )
                g.fillStyle = "#fff0a0"
                g:fillRect(
                    __ADD(h.x, 60),
                    h.y - 51,
                    7,
                    6
                )
            end
        end
        if __T(h.car) and math.random() < dt * 6 then
            local ____MN_puffs_393 = MN.puffs
            ____MN_puffs_393[#____MN_puffs_393 + 1] = {
                x = h.x - (math.random() < 0.5 and 78 or 66),
                y = h.y - (math.random() < 0.5 and 120 or 111),
                l = 1
            }
        end
        menuSpr(
            _G,
            g,
            h.key,
            h.x,
            h.y,
            h.s,
            false,
            __GT(h.y, MN.wy) and 0.12 or 0,
            fr,
            fi
        )
    end
    for ____, s in ipairs(MN.shots) do
        s.k = s.k + dt * 2.6
        local k = math.min(1, s.k)
        local x = __ADD(s.x, (s.tx - s.x) * k)
        local y = __ADD(s.y, (s.ty - s.y) * k)
        g.fillStyle = "rgba(255,210,110,.5)"
        g:fillRect(
            math.floor(x - 6 + 0.5),
            math.floor(y - 1 + 0.5),
            8,
            3
        )
        g.fillStyle = "#fff6d0"
        g:fillRect(
            math.floor(x + 0.5),
            math.floor(y - 1 + 0.5),
            3,
            2
        )
        if __GE(s.k, 1) then
            s.dead = true
            s.tg.hf = 0.12
            do
                local i = 0
                while i < 6 do
                    local ____MN_puffs_394 = MN.puffs
                    ____MN_puffs_394[#____MN_puffs_394 + 1] = {
                        x = __ADD(
                            s.tx,
                            math.random() * 10
                        ) - 5,
                        y = __ADD(
                            s.ty,
                            math.random() * 10
                        ) - 5,
                        l = 0.4,
                        spark = true
                    }
                    i = i + 1
                end
            end
        end
    end
    MN.shots = __TS__ArrayFilter(
        MN.shots,
        function(____, s) return not __T(s.dead) end
    )
    for ____, q in ipairs(MN.puffs) do
        q.l = q.l - dt * (__T(q.spark) and 2.5 or 0.9)
        if __T(q.spark) then
            g.fillStyle = "#ffd070"
            g:fillRect(
                math.floor(q.x + 0.5),
                math.floor(q.y + 0.5),
                2,
                2
            )
            q.y = q.y - dt * 20
        else
            q.y = q.y - dt * 26
            q.x = q.x - dt * 8
            local s = math.floor(6 + (1 - q.l) * 16 + 0.5)
            g.fillStyle = ("rgba(80,84,90," .. __TS__NumberToFixed(q.l * 0.5, 2)) .. ")"
            g:fillRect(
                math.floor(q.x - s / 2 + 0.5),
                math.floor(q.y - s / 2 + 0.5),
                s,
                s
            )
        end
    end
    MN.puffs = __TS__ArrayFilter(
        MN.puffs,
        function(____, q) return __GT(q.l, 0) end
    )
    g:drawImage(
        MF,
        0,
        0,
        WF,
        HF
    )
    for ____, a in ipairs(MN.ash) do
        a.x = a.x - a.v * dt * 0.6
        a.y = a.y + a.v * dt * 0.35
        if __LT(a.x, 0) then
            a.x = WF
        end
        if __GT(a.y, HF) then
            a.y = 0
        end
        g.fillStyle = "rgba(220,200,180,.45)"
        g:fillRect(
            math.floor(a.x + 0.5),
            math.floor(a.y + 0.5),
            a.s,
            a.s
        )
    end
    g:restore()
end
WARN_LEAD = 5
function drawBossWarn(self)
    local w = bossWarnT(_G)
    if w < 0 then
        return
    end
    local fin = math.min(1, w / 0.35)
    local ____temp_395
    if w > WARN_LEAD then
        ____temp_395 = math.max(0, 1 - (w - WARN_LEAD) / 0.6)
    else
        ____temp_395 = 1
    end
    local fout = ____temp_395
    local a = fin * fout
    local bl = 0.5 + 0.5 * math.sin(w * math.pi * 3)
    do
        local k = 0
        while k < 6 do
            do
                local al = (0.32 - k * 0.05) * a * (0.45 + 0.55 * bl)
                if al <= 0 then
                    goto __continue1796
                end
                ctx.fillStyle = ("rgba(255,30,20," .. __TS__NumberToFixed(al, 3)) .. ")"
                local d = k * 7
                ctx:fillRect(0, d, W, 7)
                ctx:fillRect(0, H - d - 7, W, 7)
                ctx:fillRect(d, 0, 7, H)
                ctx:fillRect(W - d - 7, 0, 7, H)
            end
            ::__continue1796::
            k = k + 1
        end
    end
    local cy = H * 0.45
    local bh = 78 * fin * fout
    local top = cy - bh / 2
    if bh < 2 then
        return
    end
    ctx:save()
    ctx:beginPath()
    ctx:rect(0, top, W, bh)
    ctx:clip()
    P(
        _G,
        ("rgba(10,2,2," .. __TS__NumberToFixed(0.82 * a, 2)) .. ")",
        0,
        top,
        W,
        bh
    )
    local off = __MOD(w * 60, 40)
    ctx.fillStyle = ("rgba(255,200,40," .. __TS__NumberToFixed(0.9 * a, 2)) .. ")"
    do
        local x = -60 + off
        while x < W + 40 do
            for ____, yy in ipairs({top, top + bh - 9}) do
                ctx:beginPath()
                ctx:moveTo(x, yy + 9)
                ctx:lineTo(x + 9, yy)
                ctx:lineTo(x + 29, yy)
                ctx:lineTo(x + 20, yy + 9)
                ctx:closePath()
                __CM(ctx, "fill")
            end
            x = x + 40
        end
    end
    P(
        _G,
        ("rgba(255,40,30," .. __TS__NumberToFixed(0.9 * a, 2)) .. ")",
        0,
        top + 9,
        W,
        2
    )
    P(
        _G,
        ("rgba(255,40,30," .. __TS__NumberToFixed(0.9 * a, 2)) .. ")",
        0,
        top + bh - 11,
        W,
        2
    )
    ctx.globalAlpha = a * (0.35 + 0.65 * bl)
    PF_letterSpacing(ctx, 10)
    txt(
        _G,
        "WARNING",
        W / 2 + 5,
        cy - 8,
        "#ff3a2a",
        46,
        "center"
    )
    PF_letterSpacing(ctx, 0)
    ctx.globalAlpha = a
    txt(
        _G,
        ENEMY.king.name .. " 正在逼近",
        W / 2,
        cy + 24,
        "#ffd0a0",
        16,
        "center"
    )
    ctx.globalAlpha = 1
    ctx:restore()
end
function box(self, b, fill, on)
    ctx.fillStyle = "#05080a"
    ctx:fillRect(b.x, b.y, b.w, b.h)
    ctx.fillStyle = fill
    ctx:fillRect(
        __ADD(b.x, 2),
        __ADD(b.y, 2),
        b.w - 4,
        b.h - 4
    )
    ctx.fillStyle = "rgba(255,255,255,.10)"
    ctx:fillRect(
        __ADD(b.x, 2),
        __ADD(b.y, 2),
        b.w - 4,
        2
    )
    ctx.fillStyle = "rgba(0,0,0,.3)"
    ctx:fillRect(
        __ADD(b.x, 2),
        __ADD(b.y, b.h) - 4,
        b.w - 4,
        2
    )
    if __T(on) then
        ctx.fillStyle = "#46e0e8"
        ctx:fillRect(b.x, b.y, 3, b.h)
        ctx:fillRect(
            __ADD(b.x, b.w) - 3,
            b.y,
            3,
            b.h
        )
    end
end
P = function(____, c, x, y, w, h)
    if w == nil then
        w = 1
    end
    if h == nil then
        h = 1
    end
    ctx.fillStyle = c
    ctx:fillRect(x, y, w, h)
end
MUTO = {{-1.5, 0}, {1.5, 0}, {0, -1.5}, {0, 1.5}}
function drawSpr(self, img, x, y, flip, ax, ay, k)
    if k == nil then
        k = K
    end
    local ____jo_396 = img.r
    if not __T(____jo_396) then
        ____jo_396 = 1
    end
    local rr = ____jo_396
    local w = img.width * k / rr
    local h = img.height * k / rr
    x = math.floor(x * 2 + 0.5) / 2
    y = math.floor(y * 2 + 0.5) / 2
    if __T(flip) then
        ctx:save()
        ctx:translate(x, 0)
        ctx:scale(-1, 1)
        ctx:drawImage(
            img,
            __TS__Number(-ax) * k,
            y - ay * k,
            w,
            h
        )
        ctx:restore()
    else
        ctx:drawImage(
            img,
            x - ax * k,
            y - ay * k,
            w,
            h
        )
    end
end
function drawHut(self, x, y, ____type, lvl, pulse, n)
    local blink = __MOD(
        __TRUNC(PF_now() / 400),
        2
    )
    local py = __GT(pulse, 0) and -1.5 or 0
    P(
        _G,
        "rgba(0,0,0,.4)",
        __ADD(x, 1.5),
        __ADD(y, 52.5),
        54,
        3.75
    )
    ctx:drawImage(
        HUT[__IX(____type)][lvl - 1 + 1][blink * 2 + (__GT(pulse, 0) and 1 or 0) + 1],
        x - 3,
        y - 9 + py,
        60,
        67.5
    )
    do
        local i = 0
        while __LT(i, lvl) do
            local cy = __ADD(
                __ADD(
                    __ADD(y, 4.5),
                    i * 5.25
                ),
                py
            )
            P(
                _G,
                "#0e1014",
                __ADD(x, 42.75),
                cy - 0.75,
                10.5,
                4.5
            )
            P(
                _G,
                "#e8c040",
                __ADD(x, 43.5),
                cy,
                9,
                2.25
            )
            P(
                _G,
                "#fff090",
                __ADD(x, 43.5),
                cy,
                9,
                0.75
            )
            i = i + 1
        end
    end
    if not (n == nil) then
        P(
            _G,
            "#0e1014",
            __ADD(x, 37.5),
            __ADD(y, 45.75),
            16.5,
            10.5
        )
        txt(
            _G,
            __ADD("×", n),
            __ADD(x, 45.75),
            __ADD(y, 51.3),
            __GT(lvl, 1) and "#46e0e8" or "#c4ccd4",
            12,
            "center"
        )
    end
end
function drawEnt(self, o, yo)
    if yo == nil then
        yo = 0
    end
    local ____jo_397 = o.sk
    if not __T(____jo_397) then
        ____jo_397 = o.kind
    end
    local SP = SPR[__IX(____jo_397)]
    local f = frameOf(_G, o)
    if __T(o.mut) and __T(f.g) then
        local ____temp_399 = K * 1.12
        local ____jo_398 = SP.sc
        if not __T(____jo_398) then
            ____jo_398 = 1
        end
        local k = ____temp_399 * ____jo_398
        local fl = __LT(o.face, 0)
        local pl = 0.5 + 0.5 * math.sin(__ADD(G.t * 5, o.seed))
        local y = __ADD(o.y, yo)
        ctx.globalAlpha = 0.4 + 0.3 * pl
        for ____, ____value in ipairs(MUTO) do
            local dx = ____value[1]
            local dy = ____value[2]
            drawSpr(
                _G,
                f.g,
                __ADD(o.x, dx),
                __ADD(y, dy),
                fl,
                SP.ax,
                SP.ay,
                k
            )
        end
        ctx.globalAlpha = 1
        local ____drawSpr_402 = drawSpr
        local ____G_401 = _G
        local ____temp_400
        if __GT(o.hf, 0) then
            ____temp_400 = f.w
        else
            ____temp_400 = f.c
        end
        ____drawSpr_402(
            ____G_401,
            ____temp_400,
            o.x,
            y,
            fl,
            SP.ax,
            SP.ay,
            k
        )
        ctx.globalAlpha = 0.06 + 0.14 * pl
        drawSpr(
            _G,
            f.g,
            o.x,
            y,
            fl,
            SP.ax,
            SP.ay,
            k
        )
        ctx.globalAlpha = 1
        return
    end
    if not (o.chT == nil) and __GT(o.chT, 0) and __T(SP.cheer) then
        yo = yo - math.abs(math.sin(o.chT * 6.5)) * 6
    end
    local ____drawSpr_406 = drawSpr
    local ____array_405 = __TS__SparseArrayNew(_G)
    local ____temp_403
    if __GT(o.hf, 0) then
        ____temp_403 = f.w
    else
        ____temp_403 = f.c
    end
    __TS__SparseArrayPush(
        ____array_405,
        ____temp_403,
        o.x,
        __ADD(o.y, yo),
        __LT(o.face, 0),
        SP.ax,
        SP.ay
    )
    local ____jo_404 = SP.sc
    if not __T(____jo_404) then
        ____jo_404 = 1
    end
    __TS__SparseArrayPush(____array_405, K * ____jo_404)
    ____drawSpr_406(__TS__SparseArraySpread(____array_405))
end
function drawTurret(self, i, tu, tt)
    local y = laneY(_G, i)
    local k = tu.k
    local l = tu.lvl
    local idx = clamp(
        _G,
        math.floor((tu.ang / D2R + 60) / 15 + 0.5),
        0,
        8
    )
    drawSpr(
        _G,
        TBASE[__IX(k)][l - 1 + 1],
        TURX,
        y + 16,
        false,
        32,
        40,
        KT
    )
    if k == "tesla" then
        local ____jo_407 = __GT(tu.glow, 0)
        if not __T(____jo_407) then
            ____jo_407 = __MOD(
                __ADD(tt * 3, i),
                1
            ) < 0.5
        end
        local g = ____jo_407
        drawSpr(
            _G,
            TES[l][(g and 1 or 0) + 1],
            TURX,
            y + 4,
            false,
            30,
            96,
            KT
        )
        do
            local oy = turSY(_G, tu, y)
            local rr = __ADD(
                __ADD(5, l),
                6
            ) * KT
            do
                local j = 0
                while __LT(
                    j,
                    __ADD(l, 1)
                ) do
                    local a = tt * 3 + j * 6.283 / __ADD(l, 1)
                    local px = TURX + math.cos(a) * rr
                    local py = __ADD(
                        oy,
                        math.sin(a) * rr * 0.35
                    )
                    P(
                        _G,
                        math.sin(a) > 0 and "#d0fcff" or "rgba(70,224,232,.6)",
                        px - 0.75,
                        py - 0.75,
                        1.5,
                        1.5
                    )
                    j = j + 1
                end
            end
        end
        local sy = turSY(_G, tu, y)
        if __GT(tu.glow, 0) or math.random() < 0.04 then
            ctx.strokeStyle = "rgba(208,252,255,.8)"
            ctx.lineWidth = 0.75
            ctx:beginPath()
            ctx:moveTo(TURX, sy)
            do
                local j = 1
                while j < 4 do
                    ctx:lineTo(
                        TURX + rand(_G, -8, 8),
                        __ADD(
                            sy,
                            rand(_G, -8, 8)
                        )
                    )
                    j = j + 1
                end
            end
            ctx:stroke()
        end
    elseif k == "flame" then
        drawSpr(
            _G,
            FLT[l][__MOD(
                __TRUNC(__ADD(tt * 6, i)),
                2
            ) + 1],
            TURX,
            y + 4,
            false,
            30,
            96,
            KT
        )
        local py = turSY(_G, tu, y)
        drawSpr(
            _G,
            THEAD.flame[l][idx + 1],
            TURX,
            py,
            false,
            40,
            40,
            KT
        )
        local ML = __ADD(21, l) * KT
        local mx = TURX + math.cos(tu.ang) * ML
        local my = __ADD(
            py,
            math.sin(tu.ang) * ML
        )
        P(
            _G,
            __T(__MOD(
                __TRUNC(tt * 10),
                2
            )) and "#46e0e8" or "#d0fcff",
            mx - 0.75,
            my - 0.75,
            1.5,
            1.5
        )
    else
        drawSpr(
            _G,
            THEAD[__IX(k)][l - 1 + 1][idx + 1][(__GT(tu.rec, 0) and 1 or 0) + 1],
            TURX,
            y + 2,
            false,
            40,
            40,
            KT
        )
        if k == "gun" and __GT(tu.mz, 0) then
            local mx = TURX + math.cos(tu.ang) * 21
            local my = y + 2 + math.sin(tu.ang) * 21
            P(
                _G,
                "rgba(255,176,64,.5)",
                mx - 4.5,
                my - 4.5,
                9,
                9
            )
            P(
                _G,
                "#fff0a0",
                mx - 1.5,
                my - 1.5,
                3,
                3
            )
        end
    end
    do
        local j = 0
        while __LT(j, l) do
            P(
                _G,
                "#0e1014",
                FENCE_X - 12,
                y - 9 + j * 5.25,
                7,
                4.5
            )
            P(
                _G,
                TPAL[__IX(k)][4],
                FENCE_X - 11.25,
                y - 8.25 + j * 5.25,
                5.5,
                2.25
            )
            j = j + 1
        end
    end
    if __LT(l, 3) then
        local c = upCost(_G, k, l)
        P(
            _G,
            "rgba(5,8,10,.85)",
            TURX - 19,
            y + 21,
            38,
            11
        )
        txt(
            _G,
            "升级 " .. tostring(c),
            TURX,
            y + 26.5,
            __GE(G.gold, c) and "#8ef04a" or "#8a96a0",
            10,
            "center"
        )
    end
end
function drawTurMenu(self, i)
    local m = menuRect(_G, i)
    local tt = PF_now() / 1000
    P(
        _G,
        "#05080a",
        m.x - 2,
        m.y - 2,
        m.w + 4,
        m.h + 4
    )
    P(
        _G,
        "#1e252c",
        m.x,
        m.y,
        m.w,
        m.h
    )
    P(
        _G,
        "#e8c040",
        m.x,
        m.y,
        m.w,
        2
    )
    P(
        _G,
        "#05080a",
        m.x - 8,
        laneY(_G, i) - 4,
        8,
        8
    )
    P(
        _G,
        "#1e252c",
        m.x - 6,
        laneY(_G, i) - 2,
        6,
        4
    )
    __TS__ArrayForEach(
        TKS,
        function(____, k, j)
            local b = menuBtn(_G, m, j)
            local c = turCost(_G, k)
            local aff = __GE(G.gold, c)
            P(
                _G,
                aff and "#2a323a" or "#1a1f24",
                b.x,
                b.y,
                b.w,
                b.h
            )
            P(
                _G,
                "rgba(255,255,255,.08)",
                b.x,
                b.y,
                b.w,
                1.5
            )
            ctx.globalAlpha = aff and 1 or 0.45
            fitDraw(
                _G,
                ctx,
                TCOMP[k][1],
                __ADD(b.x, 6),
                __ADD(b.y, 3),
                b.w - 12,
                40,
                1.2
            )
            ctx.globalAlpha = 1
            txt(
                _G,
                TT[k].name,
                __ADD(b.x, b.w / 2),
                __ADD(b.y, 52),
                aff and "#e6eef0" or "#6a747e",
                12,
                "center"
            )
            ctx:drawImage(
                ICON.coin,
                __ADD(b.x, b.w / 2) - 15,
                __ADD(b.y, 58),
                9,
                9
            )
            txt(
                _G,
                tostring(c),
                __ADD(b.x, b.w / 2) - 4,
                __ADD(b.y, 63),
                aff and "#e8c040" or "#ff5a4a",
                11
            )
        end
    )
end
function draw(self)
    ctx:setTransform(
        1,
        0,
        0,
        1,
        0,
        0
    )
    ctx.fillStyle = "#030405"
    ctx:fillRect(0, 0, SW, SH)
    local ____temp_408
    if __T(G) and __GT(G.shake, 0) and SAVE.opt.shake then
        ____temp_408 = (math.random() - 0.5) * G.shake * 5 * S
    else
        ____temp_408 = 0
    end
    local sh = ____temp_408
    ctx:setTransform(
        S,
        0,
        0,
        S,
        OX + sh,
        OY
    )
    ctx.imageSmoothingEnabled = false
    ctx:save()
    ctx:beginPath()
    ctx:rect(0, 0, W, H)
    ctx:clip()
    if not __T(G) then
        drawMenu(_G)
        ctx:restore()
        return
    end
    ctx:drawImage(
        BG,
        0,
        0,
        W,
        H
    )
    local tt = PF_now() / 1000
    for ____, d in __TS__Iterator(G.decals) do
        local c = d.c
        local q = math.min(1, d.t / 0.18)
        local k = K * d.sc * (0.6 + 0.4 * q)
        local w = c.width * k
        local h = c.height * k
        ctx.globalAlpha = 0.82 * math.min(1, d.t / 0.08 + 0.3)
        if __T(d.flip) then
            ctx:save()
            ctx:translate(d.x, 0)
            ctx:scale(-1, 1)
            ctx:drawImage(
                c,
                -w / 2,
                d.y - h / 2,
                w,
                h
            )
            ctx:restore()
        else
            ctx:drawImage(
                c,
                d.x - w / 2,
                d.y - h / 2,
                w,
                h
            )
        end
    end
    ctx.globalAlpha = 1
    do
        local i = 0
        while i <= 5 do
            local y = FIELD_T + i * LANE - 8
            local fx = FENCE_X + WALL_W / 2
            local fy = y + 9
            local fl = math.sin(tt * 14 + i * 2) * 0.5 + 0.5
            local fl2 = math.sin(tt * 21 + i) * 0.5 + 0.5
            if __MOD(tt * 1.5 + i * 0.37, 2) < 0.25 then
                P(
                    _G,
                    "#ffd84a",
                    FENCE_X + 6,
                    y + 9,
                    9,
                    4.5
                )
                P(
                    _G,
                    "#fff0a0",
                    FENCE_X + 7.5,
                    y + 9,
                    3,
                    0.75
                )
            end
            i = i + 1
        end
    end
    do
        local r = 0
        while r < ROWS do
            do
                local c = 0
                while c < COLS do
                    local x = GX[c + 1]
                    local y = CY(_G, r)
                    local b = G.grid[r + 1][c + 1]
                    if not __T(b) then
                        if __T(G.sel) and __GE(
                            G.gold,
                            costOf(_G, G.sel)
                        ) then
                            local a = 0.05 + 0.04 * math.sin(tt * 3)
                            P(
                                _G,
                                ("rgba(90,190,196," .. __TS__NumberToFixed(a, 3)) .. ")",
                                x + 3,
                                y + 3,
                                CS - 6,
                                CS - 6
                            )
                            ctx.globalAlpha = 0.45 + 0.15 * math.sin(tt * 3)
                            P(
                                _G,
                                "#5aa8ae",
                                x + CS / 2 - 4.5,
                                y + CS / 2 - 0.75,
                                9,
                                1.5
                            )
                            P(
                                _G,
                                "#5aa8ae",
                                x + CS / 2 - 0.75,
                                y + CS / 2 - 4.5,
                                1.5,
                                9
                            )
                            ctx.globalAlpha = 1
                        end
                    elseif not (__T(drag) and drag.from.r == r and drag.from.c == c) then
                        drawHut(
                            _G,
                            x,
                            y,
                            b.type,
                            b.lvl,
                            b.pulse,
                            outCount(_G, b)
                        )
                    end
                    c = c + 1
                end
            end
            r = r + 1
        end
    end
    do
        local i = 0
        while i < 5 do
            do
                local tu = G.tur[i + 1]
                local y = laneY(_G, i)
                if __T(tu) then
                    drawTurret(_G, i, tu, tt)
                    goto __continue1852
                end
                if __LT(
                    turCount(_G),
                    TUR_MAX
                ) then
                    local c = math.min(table.unpack(__TS__ArrayMap(TKS, turCost)))
                    local aff = __GE(G.gold, c)
                    local on = G.turMenu == i
                    if aff or on then
                        local a = on and 0.3 or 0.05 + 0.04 * math.sin(tt * 3)
                        P(
                            _G,
                            ("rgba(90,190,196," .. __TS__NumberToFixed(a, 3)) .. ")",
                            FENCE_X - 2,
                            y - 20,
                            WALL_W + 4,
                            40
                        )
                        ctx.globalAlpha = on and 1 or 0.5 + 0.15 * math.sin(tt * 3)
                        P(
                            _G,
                            "#5aa8ae",
                            TURX - 3.75,
                            y - 0.75,
                            7.5,
                            1.5
                        )
                        P(
                            _G,
                            "#5aa8ae",
                            TURX - 0.75,
                            y - 3.75,
                            1.5,
                            7.5
                        )
                        ctx.globalAlpha = 1
                    end
                    ctx:drawImage(
                        ICON.coin,
                        FENCE_X + WALL_W + 5,
                        y + 14,
                        9,
                        9
                    )
                    txt(
                        _G,
                        tostring(c) .. "+",
                        FENCE_X + WALL_W + 16,
                        y + 18.5,
                        aff and "#e8c040" or "#ff5a4a",
                        10
                    )
                end
            end
            ::__continue1852::
            i = i + 1
        end
    end
    for ____, g in __TS__Iterator(G.dying) do
        local q = g.t / g.dur
        local k = K * g.sc
        local ____jo_409 = g.c.r
        if not __T(____jo_409) then
            ____jo_409 = 1
        end
        local rr = ____jo_409
        local w = g.c.width * k / rr
        local h = g.c.height * k * (1 - q * 0.55) / rr
        local x = math.floor(g.x * 2 + 0.5) / 2
        local y = g.y
        ctx.globalAlpha = 1 - q
        if __T(g.flip) then
            ctx:save()
            ctx:translate(x, 0)
            ctx:scale(-1, 1)
            ctx:drawImage(
                g.c,
                __TS__Number(-g.ax) * k,
                y - g.ay * k * (1 - q * 0.55),
                w,
                h
            )
            ctx:restore()
        else
            ctx:drawImage(
                g.c,
                x - g.ax * k,
                y - g.ay * k * (1 - q * 0.55),
                w,
                h
            )
        end
        ctx.globalAlpha = 1
    end
    local ground = __CM(
        G.units,
        "concat",
        __CM(
            G.enemies,
            "filter",
            function(____, e) return not __T(e.fly) end
        )
    )
    ctx.fillStyle = "rgba(0,0,0,.35)"
    for ____, o in __TS__Iterator(ground) do
        local s = ANIM[__IX(o.kind)].sh * SC
        ctx:fillRect(
            math.floor(o.x - s * 0.75 + 0.5),
            math.floor(o.y - 1.5 + 0.5),
            s * 1.5,
            3
        )
    end
    for ____, o in __TS__Iterator(ground) do
        if __T(o.elite) then
            local a = 0.35 + 0.25 * math.sin(__ADD(tt * 6, o.seed))
            ctx.strokeStyle = ("rgba(255,60,40," .. __TS__NumberToFixed(a, 2)) .. ")"
            ctx.lineWidth = 1.5
            ctx:beginPath()
            ctx:ellipse(
                o.x,
                o.y,
                (o.kind == "brute" and 16 or 12) * SC,
                4.5 * SC,
                0,
                0,
                6.29
            )
            ctx:stroke()
        end
    end
    for ____, o in __TS__Iterator(ground) do
        if __T(o.mut) then
            local a = 0.22 + 0.12 * math.sin(__ADD(tt * 5, o.seed))
            ctx.fillStyle = ("rgba(120,255,70," .. __TS__NumberToFixed(a, 2)) .. ")"
            ctx:beginPath()
            ctx:ellipse(
                o.x,
                o.y,
                15,
                5,
                0,
                0,
                6.29
            )
            __CM(ctx, "fill")
        end
    end
    __CM(
        ground,
        "sort",
        function(____, a, b) return a.y - b.y end
    )
    for ____, o in __TS__Iterator(ground) do
        drawEnt(_G, o)
        if __GT(o.muzzle, 0) then
            local ____jo_410 = o.mzx
            if not __T(____jo_410) then
                ____jo_410 = 13.5 * SC
            end
            local mx = __ADD(o.x, ____jo_410 * o.face)
            local ____o_y_412 = o.y
            local ____jo_411 = o.mzy
            if not __T(____jo_411) then
                ____jo_411 = 15 * SC
            end
            local my = ____o_y_412 - ____jo_411
            P(
                _G,
                "rgba(255,176,64,.45)",
                mx - 4.5,
                my - 4.5,
                9,
                9
            )
            P(
                _G,
                "#fff0a0",
                mx - 2.25,
                my - 1.5,
                4.5,
                3
            )
            P(
                _G,
                "#ffffff",
                mx - 0.75,
                my - 0.75,
                1.5,
                1.5
            )
        end
        if __T(o.boss) and math.random() < 0.3 then
            P(
                _G,
                "#8ef04a",
                o.x - 22 + math.random() * 44,
                o.y - 60 * SC + math.random() * 15,
                1.5,
                2.25
            )
        end
    end
    for ____, e in __TS__Iterator(G.enemies) do
        if __T(e.mut) then
            local hh = ((e.kind == "brute" and 50 or 40) + (__T(e.fly) and 27 or 0)) * SC
            P(
                _G,
                "#05080a",
                e.x - 11,
                e.y - hh,
                22,
                3.5
            )
            P(
                _G,
                "#0e2a08",
                e.x - 10,
                e.y - hh + 0.75,
                20,
                2
            )
            P(
                _G,
                "#8dff52",
                e.x - 10,
                e.y - hh + 0.75,
                20 * math.max(0, e.hp) / e.maxhp,
                2
            )
            if math.random() < 0.25 then
                P(
                    _G,
                    "#b4ff8a",
                    e.x - 8 + math.random() * 16,
                    e.y - ((__T(e.fly) and 27 or 0) + 8 + math.random() * 26) * SC,
                    1.5,
                    1.5
                )
            end
        end
    end
    for ____, o in __TS__Iterator(ground) do
        if __T(o.elite) and not __T(o.mut) then
            local hh = (o.kind == "brute" and 46 or 36) * SC
            P(
                _G,
                "#05080a",
                o.x - 11,
                o.y - hh,
                22,
                3.5
            )
            P(
                _G,
                "#3a0a0a",
                o.x - 10,
                o.y - hh + 0.75,
                20,
                2
            )
            P(
                _G,
                "#ff3a3a",
                o.x - 10,
                o.y - hh + 0.75,
                20 * math.max(0, o.hp) / o.maxhp,
                2
            )
        end
    end
    ctx:drawImage(
        FG,
        0,
        0,
        W,
        H
    )
    for ____, q in __TS__Iterator(G.parts) do
        if __T(q.fire) then
            local life = q.life
            local s = 2 + (0.7 - life) * 7
            ctx.globalAlpha = math.min(1, life * 2.2) * 0.85
            P(
                _G,
                __GT(life, 0.5) and "#fff0a0" or (__GT(life, 0.32) and "#ffb040" or (__GT(life, 0.18) and "#ff5a2e" or "#8a2a14")),
                q.x - s / 2,
                q.y - s / 2,
                s,
                s
            )
            ctx.globalAlpha = 1
        end
    end
    for ____, e in __TS__Iterator(G.enemies) do
        do
            if not __T(e.fly) then
                goto __continue1884
            end
            P(
                _G,
                "rgba(0,0,0,.3)",
                math.floor(e.x - 9 + 0.5),
                math.floor(e.y + 0.5),
                18,
                3
            )
            drawEnt(_G, e, -27 * SC)
        end
        ::__continue1884::
    end
    for ____, p in __TS__Iterator(G.proj) do
        do
            if __GT(p.delay, 0) then
                goto __continue1887
            end
            local ____jo_413 = p.a
            if not __T(____jo_413) then
                ____jo_413 = 0
            end
            local ca = math.cos(____jo_413)
            local ____jo_414 = p.a
            if not __T(____jo_414) then
                ____jo_414 = 0
            end
            local sa = math.sin(____jo_414)
            if __T(p.tur) then
                P(
                    _G,
                    "rgba(255,176,64,.4)",
                    p.x - ca * 9,
                    p.y - sa * 9,
                    2.25,
                    2.25
                )
                P(
                    _G,
                    "#ffb040",
                    p.x - ca * 4.5,
                    p.y - sa * 4.5,
                    2.25,
                    2.25
                )
                P(
                    _G,
                    "#fff0a0",
                    p.x - 0.75,
                    p.y - 0.75,
                    2.25,
                    2.25
                )
            else
                P(
                    _G,
                    "rgba(255,200,90,.35)",
                    p.x - ca * 7,
                    p.y - sa * 7,
                    2,
                    1.5
                )
                P(
                    _G,
                    "rgba(255,200,90,.6)",
                    p.x - ca * 4.5,
                    p.y - sa * 4.5,
                    2,
                    1.5
                )
                P(
                    _G,
                    "#ffd070",
                    p.x - ca * 2,
                    p.y - sa * 2,
                    2,
                    1.5
                )
                P(
                    _G,
                    "#fff8e0",
                    p.x - 0.5,
                    p.y - 0.5,
                    1.5,
                    1.5
                )
            end
        end
        ::__continue1887::
    end
    for ____, a in __TS__Iterator(G.ep) do
        P(
            _G,
            "#2a5a12",
            a.x - 2.5,
            a.y - 2.5,
            5,
            5
        )
        P(
            _G,
            "#b8ff50",
            a.x - 1.5,
            a.y - 2,
            3,
            3
        )
        P(
            _G,
            "#f0ffc0",
            a.x - 1,
            a.y - 1.5,
            1,
            1
        )
    end
    for ____, r in __TS__Iterator(G.rk) do
        local ____jo_415 = r.a
        if not __T(____jo_415) then
            ____jo_415 = 0
        end
        local ca = math.cos(____jo_415)
        local ____jo_416 = r.a
        if not __T(____jo_416) then
            ____jo_416 = 0
        end
        local sa = math.sin(____jo_416)
        P(
            _G,
            "#ffb040",
            r.x - ca * 5 - 1.25,
            r.y - sa * 5 - 1.25,
            2.5,
            2.5
        )
        P(
            _G,
            "#fff0a0",
            r.x - ca * 4 - 0.5,
            r.y - sa * 4 - 0.5,
            1,
            1
        )
        P(
            _G,
            "#c8c8c0",
            r.x - ca * 2 - 1,
            r.y - sa * 2 - 1,
            2.25,
            2.25
        )
        P(
            _G,
            "#c8c8c0",
            r.x - 1,
            r.y - 1,
            2.25,
            2.25
        )
        P(
            _G,
            "#c0302a",
            __ADD(r.x, ca * 2) - 1,
            __ADD(r.y, sa * 2) - 1,
            2,
            2
        )
    end
    for ____, g in __TS__Iterator(G.fx) do
        local k = 1 - g.life / g.max
        ctx.globalAlpha = 1 - k
        if g.k == "slash" then
            local r = (__T(g.big) and 16 or 9) + k * 4.5
            local a0 = __GT(g.dir, 0) and -1.3 or math.pi + 1.3
            local a1 = __GT(g.dir, 0) and 0.7 or math.pi - 0.7
            ctx.strokeStyle = __T(g.red) and "#ff8a7a" or "#e8ece8"
            ctx.lineWidth = __T(g.big) and 3 or 1.8
            ctx:beginPath()
            ctx:arc(
                g.x - g.dir * 6,
                g.y,
                r,
                math.min(a0, a1),
                math.max(a0, a1)
            )
            ctx:stroke()
            ctx.strokeStyle = __T(g.red) and "#ff3a3a" or "#ffb040"
            ctx.lineWidth = 0.6
            ctx:beginPath()
            ctx:arc(
                g.x - g.dir * 6,
                g.y,
                r - 2.25,
                math.min(a0, a1),
                math.max(a0, a1)
            )
            ctx:stroke()
        elseif g.k == "laser" then
            ctx.strokeStyle = "#ff3a3a"
            ctx.lineWidth = 2.25
            ctx:beginPath()
            ctx:moveTo(g.x1, g.y1)
            ctx:lineTo(g.x2, g.y2)
            ctx:stroke()
            ctx.strokeStyle = "#ffd0c0"
            ctx.lineWidth = 0.5
            ctx:stroke()
            P(
                _G,
                "#ffb040",
                g.x2 - 1,
                g.y2 - 1,
                3,
                3
            )
        elseif g.k == "bolt" then
            ctx.lineJoin = "round"
            ctx:beginPath()
            __CM(
                g.pts,
                "forEach",
                function(____, ____bindingPattern0, j)
                    local y
                    local x
                    x = ____bindingPattern0[1]
                    y = ____bindingPattern0[2]
                    local ____j_417
                    if __T(j) then
                        ____j_417 = ctx:lineTo(x, y)
                    else
                        ____j_417 = ctx:moveTo(x, y)
                    end
                    return ____j_417
                end
            )
            ctx.strokeStyle = "rgba(70,224,232,.5)"
            ctx.lineWidth = 4
            ctx:stroke()
            ctx.strokeStyle = "#46e0e8"
            ctx.lineWidth = 2
            ctx:stroke()
            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 0.75
            ctx:stroke()
        end
        ctx.globalAlpha = 1
    end
    for ____, q in __TS__Iterator(G.parts) do
        do
            if __T(q.fire) then
                goto __continue1902
            end
            local ____temp_418
            if q.g == 0 then
                ____temp_418 = 1.5 + (0.6 - q.life) * 9
            else
                ____temp_418 = __GT(q.life, 0.45) and 2.25 or 1.5
            end
            local s = ____temp_418
            if q.g == 0 then
                ctx.globalAlpha = math.max(0, q.life / 0.6) * 0.5
                P(
                    _G,
                    q.col,
                    q.x - s / 2,
                    q.y - s / 2,
                    s,
                    s
                )
                ctx.globalAlpha = 1
            else
                P(
                    _G,
                    q.col,
                    q.x,
                    q.y,
                    s,
                    s
                )
            end
        end
        ::__continue1902::
    end
    for ____, g in __TS__Iterator(G.rings) do
        local k = 1 - g.life / g.max
        local ____jo_419 = g.rr
        if not __T(____jo_419) then
            ____jo_419 = 60
        end
        local R = 12 + k * ____jo_419
        if __T(g.beam) and k < 0.5 then
            local a = 0.85 - k * 1.7
            P(
                _G,
                ("rgba(255,200,120," .. tostring(a)) .. ")",
                g.x - 6,
                FIELD_T,
                12,
                g.y - FIELD_T
            )
            P(
                _G,
                ("rgba(255,245,220," .. tostring(a)) .. ")",
                g.x - 2,
                FIELD_T,
                4,
                g.y - FIELD_T
            )
        end
        ctx.strokeStyle = g.col
        ctx.lineWidth = 3
        ctx.globalAlpha = 1 - k
        ctx:beginPath()
        ctx:arc(
            g.x,
            g.y,
            R,
            0,
            6.29
        )
        ctx:stroke()
        ctx.strokeStyle = "#fff0a0"
        ctx.lineWidth = 1.5
        ctx:beginPath()
        ctx:arc(
            g.x,
            g.y,
            R * 0.6,
            0,
            6.29
        )
        ctx:stroke()
        ctx.globalAlpha = 1
    end
    if __GT(G.slow, 0) then
        P(
            _G,
            "rgba(255,220,160,.08)",
            FENCE_X + WALL_W,
            FIELD_T,
            W - FENCE_X,
            FIELD_B - FIELD_T
        )
        do
            local i = 0
            while i < 8 do
                local y = FIELD_T + __MOD(tt * 143 + i * 67, FIELD_B - FIELD_T)
                P(
                    _G,
                    "rgba(255,230,190,.3)",
                    FENCE_X + WALL_W,
                    y,
                    W - FENCE_X,
                    0.5
                )
                i = i + 1
            end
        end
        for ____, e in __TS__Iterator(G.enemies) do
            if math.random() < 0.15 then
                P(
                    _G,
                    "#fff0c0",
                    e.x - 4.5 + math.random() * 9,
                    e.y - (__T(e.fly) and 45 or 21) * SC + math.random() * 9,
                    0.75,
                    6
                )
            end
        end
    end
    local hpR = G.fence / G.fenceMax
    if hpR < 0.6 then
        do
            local i = 0
            while i < 5 do
                local y = FIELD_T + i * LANE + 18
                P(
                    _G,
                    "#14161a",
                    FENCE_X + 4,
                    y,
                    2.25,
                    12
                )
                P(
                    _G,
                    "#14161a",
                    FENCE_X + 6.25,
                    y + 10.5,
                    4.5,
                    2.25
                )
                P(
                    _G,
                    "#14161a",
                    FENCE_X + 11,
                    y + 44,
                    2.25,
                    15
                )
                P(
                    _G,
                    "#14161a",
                    FENCE_X + 13.25,
                    y + 50,
                    3,
                    1.5
                )
                i = i + 1
            end
        end
    end
    if hpR < 0.3 and math.random() < 0.4 then
        P(
            _G,
            "#ffb040",
            FENCE_X + math.random() * WALL_W,
            FIELD_T + math.random() * (FIELD_B - FIELD_T),
            1.5,
            1.5
        )
    end
    if __GT(G.hitFlash, 0) then
        P(
            _G,
            "rgba(255,58,58,.35)",
            FENCE_X - 2,
            FIELD_T,
            WALL_W + 4,
            FIELD_B - FIELD_T
        )
    end
    if __GE(G.turMenu, 0) then
        drawTurMenu(_G, G.turMenu)
    end
    if __T(drag) and __T(drag.moved) then
        local b = G.grid[__IX(drag.from.r)][__IX(drag.from.c)]
        if __T(b) then
            local del = __GE(drag.y, BAR_T - 2)
            ctx.globalAlpha = 0.8
            drawHut(
                _G,
                drag.x - 27,
                drag.y - 27,
                b.type,
                b.lvl,
                0
            )
            ctx.globalAlpha = 1
            if del then
                P(
                    _G,
                    "rgba(255,58,58,.25)",
                    0,
                    BAR_T,
                    W,
                    H - BAR_T
                )
                txt(
                    _G,
                    ("松手拆除，返还 " .. tostring(refundOf(_G, b))) .. " 废料",
                    drag.x,
                    drag.y - 28,
                    "#ff5a4a",
                    14,
                    "center"
                )
            else
                local to = cellAt(_G, drag)
                if __T(to) then
                    local o = G.grid[to.r + 1][to.c + 1]
                    local ____ja_420 = o
                    if __T(____ja_420) then
                        ____ja_420 = o.type == b.type
                    end
                    local ____ja_421 = ____ja_420
                    if __T(____ja_421) then
                        ____ja_421 = o.lvl == b.lvl
                    end
                    local ____ja_422 = ____ja_421
                    if __T(____ja_422) then
                        ____ja_422 = __LT(b.lvl, 3)
                    end
                    local ok = ____ja_422
                    P(
                        _G,
                        ok and "rgba(142,240,74,.45)" or "rgba(255,255,255,.18)",
                        GX[to.c + 1],
                        CY(_G, to.r),
                        CS,
                        CS
                    )
                    if ok then
                        txt(
                            _G,
                            "合并",
                            GX[to.c + 1] + 27,
                            CY(_G, to.r) - 10,
                            "#8ef04a",
                            13,
                            "center"
                        )
                    end
                end
            end
        end
    end
    local king = __CM(
        G.enemies,
        "find",
        function(____, e) return e.boss end
    )
    if __T(king) then
        P(
            _G,
            "#05080a",
            384,
            72,
            400,
            12
        )
        P(
            _G,
            "#3a0a0a",
            386,
            74,
            396,
            8
        )
        P(
            _G,
            "#ff3a3a",
            386,
            74,
            396 * king.hp / king.maxhp,
            8
        )
        P(
            _G,
            "rgba(255,255,255,.3)",
            386,
            74,
            396 * king.hp / king.maxhp,
            2
        )
        txt(
            _G,
            "尸山巨人",
            584,
            94,
            "#ffb040",
            14,
            "center"
        )
    end
    if __GT(G.banter, 0) then
        ctx.globalAlpha = math.min(1, G.banter)
        P(
            _G,
            "rgba(5,8,10,.9)",
            354,
            FIELD_T + 10,
            460,
            28
        )
        P(
            _G,
            "#ff3a3a",
            354,
            FIELD_T + 10,
            4,
            28
        )
        txt(
            _G,
            BANTER[G.L],
            584,
            FIELD_T + 24,
            "#e6eef0",
            15,
            "center"
        )
        ctx.globalAlpha = 1
    end
    if __T(G.armed) then
        txt(
            _G,
            "点击战场，标定炮击点",
            584,
            FIELD_T + 56,
            "#ff5a4a",
            16,
            "center"
        )
    end
    drawBossWarn(_G)
    if __GT(G.flash, 0) then
        P(
            _G,
            ("rgba(200,250,255," .. tostring(G.flash * 0.6)) .. ")",
            0,
            0,
            W,
            H
        )
    end
    for ____, a in ipairs(ASH) do
        a.y = a.y + a.v * 0.016
        a.x = a.x - a.v * 0.01
        if a.y > H then
            a.y = -2
            a.x = math.random() * W
        end
        if a.x < 0 then
            a.x = W
        end
        P(
            _G,
            "rgba(200,190,180,.4)",
            a.x,
            a.y,
            a.s,
            a.s
        )
    end
    P(
        _G,
        "rgba(5,8,10,.72)",
        0,
        0,
        W,
        HUD_H
    )
    P(
        _G,
        "#05080a",
        0,
        HUD_H - 2,
        W,
        2
    )
    txt(
        _G,
        ("第 " .. tostring(G.L)) .. " 夜",
        10,
        15,
        "#e8c040",
        19
    )
    do
        local d = DF(_G)
        local bx = __GE(G.L, 10) and 80 or 70
        P(
            _G,
            "#05080a",
            bx,
            6,
            30,
            17
        )
        P(
            _G,
            d.col,
            bx + 1,
            7,
            28,
            15
        )
        txt(
            _G,
            d.name,
            bx + 15,
            15,
            "#0b0e12",
            12,
            "center"
        )
    end
    P(
        _G,
        "#05080a",
        114,
        10,
        186,
        10
    )
    P(
        _G,
        "#1a2026",
        116,
        12,
        182,
        6
    )
    P(
        _G,
        hpR > 0.3 and "#46e0e8" or "#ff3a3a",
        116,
        12,
        182 * hpR,
        6
    )
    P(
        _G,
        "rgba(255,255,255,.3)",
        116,
        12,
        182 * hpR,
        1
    )
    txt(
        _G,
        "壁垒",
        306,
        15,
        "#e8c040",
        14
    )
    ctx:drawImage(
        ICON.coin,
        352,
        8,
        14,
        14
    )
    txt(
        _G,
        tostring(G.gold),
        371,
        15,
        "#e8c040",
        19
    )
    txt(
        _G,
        "我军 " .. tostring(__LEN(G.units)),
        450,
        15,
        "#46e0e8",
        16
    )
    txt(
        _G,
        "敌人 " .. tostring(__LEN(G.enemies)),
        545,
        15,
        "#8ef04a",
        16
    )
    txt(
        _G,
        ("炮塔 " .. tostring(turCount(_G))) .. "/5",
        635,
        15,
        "#ffb040",
        16
    )
    txt(
        _G,
        "亡潮",
        720,
        15,
        "#ff8a7a",
        16
    )
    P(
        _G,
        "#05080a",
        752,
        10,
        270,
        10
    )
    P(
        _G,
        "#3a1410",
        754,
        12,
        266,
        6
    )
    P(
        _G,
        "#ff5a4a",
        754,
        12,
        266 * G.evI / G.total,
        6
    )
    box(_G, BTN.menu, "#2a323a", false)
    do
        local j = 0
        while j < 3 do
            P(
                _G,
                "#e6eef0",
                1044,
                9 + j * 4.5,
                18,
                2.5
            )
            j = j + 1
        end
    end
    box(_G, BTN.pause, "#2a323a", G.paused)
    if __T(G.paused) then
        ctx.fillStyle = "#e6eef0"
        ctx:beginPath()
        ctx:moveTo(1092, 9)
        ctx:lineTo(1092, 21)
        ctx:lineTo(1103, 15)
        ctx:closePath()
        __CM(ctx, "fill")
    else
        P(
            _G,
            "#e6eef0",
            1091,
            9,
            4,
            12
        )
        P(
            _G,
            "#e6eef0",
            1099,
            9,
            4,
            12
        )
    end
    box(_G, BTN.speed, "#2a323a", G.speed == 2)
    txt(
        _G,
        "x" .. tostring(G.speed),
        1143,
        15,
        "#e6eef0",
        16,
        "center"
    )
    for ____, b in ipairs(BTN.build) do
        local ok = unlocked(_G, b.t)
        local ____ok_423
        if ok then
            ____ok_423 = costOf(_G, b.t)
        else
            ____ok_423 = 0
        end
        local cost = ____ok_423
        local ____ja_424 = ok
        if __T(____ja_424) then
            ____ja_424 = __GE(G.gold, cost)
        end
        local aff = ____ja_424
        local SP = SPR[b.t .. "1"]
        local fr = SP.idle[__MOD(
            __TRUNC(tt * 3),
            4
        ) + 1].c
        box(_G, b, G.sel == b.t and "#34404a" or "#232a31", G.sel == b.t)
        ctx:save()
        ctx:beginPath()
        ctx:rect(b.x + 2, b.y + 2, 48, b.h - 4)
        ctx:clip()
        ctx.globalAlpha = ok and 1 or 0.3
        if b.t == "cow" then
            drawSpr(
                _G,
                fr,
                b.x + 26,
                b.y + 40,
                false,
                SP.ax,
                SP.ay,
                0.6
            )
        else
            drawSpr(
                _G,
                fr,
                b.x + 24,
                b.y + 46,
                false,
                SP.ax,
                SP.ay,
                1
            )
        end
        ctx:restore()
        txt(
            _G,
            UNIT[b.t].name,
            b.x + 52,
            b.y + 15,
            ok and "#e6eef0" or "#5a646e",
            16
        )
        if ok then
            ctx:drawImage(
                ICON.coin,
                b.x + 52,
                b.y + 26.5,
                11,
                11
            )
            txt(
                _G,
                tostring(cost),
                b.x + 66,
                b.y + 32,
                aff and "#e8c040" or "#ff5a4a",
                16
            )
        else
            txt(
                _G,
                "未解锁",
                b.x + 52,
                b.y + 32,
                "#5a646e",
                15
            )
        end
    end
    local function ab(____, b, img, has, cd, max, label, on)
        box(
            _G,
            b,
            __T(on) and "#3a2a2a" or "#232a31",
            on
        )
        ctx.globalAlpha = __T(has) and 1 or 0.3
        ctx:drawImage(
            img,
            __ADD(b.x, 14),
            __ADD(b.y, 10),
            26,
            26
        )
        ctx.globalAlpha = 1
        local ____txt_427 = txt
        local ____G_426 = _G
        local ____has_425
        if __T(has) then
            ____has_425 = label
        else
            ____has_425 = "未解锁"
        end
        ____txt_427(
            ____G_426,
            ____has_425,
            __ADD(b.x, 52),
            __ADD(b.y, 15),
            __T(has) and "#e6eef0" or "#5a646e",
            16
        )
        local ____txt_431 = txt
        local ____G_430 = _G
        local ____temp_429
        if not __T(has) then
            ____temp_429 = ""
        else
            local ____temp_428
            if __GT(cd, 0) then
                ____temp_428 = ("冷却 " .. tostring(math.ceil(cd))) .. " 秒"
            else
                ____temp_428 = __T(on) and "进行中" or "就绪"
            end
            ____temp_429 = ____temp_428
        end
        ____txt_431(
            ____G_430,
            ____temp_429,
            __ADD(b.x, 52),
            __ADD(b.y, 32),
            __GT(cd, 0) and "#8a96a0" or "#8ef04a",
            14
        )
        if __T(has) and __GT(cd, 0) then
            P(
                _G,
                "rgba(3,4,5,.6)",
                __ADD(b.x, 2),
                __ADD(b.y, 2),
                (b.w - 4) * cd / max,
                b.h - 4
            )
        end
    end
    ab(
        _G,
        BTN.pumpkin,
        ICON.strike,
        __GT(
            T(_G, "pumpkin"),
            0
        ),
        G.cdP,
        15,
        "迫击炮",
        G.armed
    )
    ab(
        _G,
        BTN.storm,
        ICON.emp,
        __GT(
            T(_G, "storm"),
            0
        ),
        G.cdS,
        28,
        "震爆弹",
        __GT(G.slow, 0)
    )
    txt(
        _G,
        "点地基建营房 · 点围墙选炮塔",
        888,
        BAR_T + 10,
        "#a4b0ba",
        15
    )
    txt(
        _G,
        "拖动同级营房合并，出兵翻倍",
        888,
        BAR_T + 26,
        "#a4b0ba",
        15
    )
    txt(
        _G,
        "拖到底栏拆除 · 点炮塔升级",
        888,
        BAR_T + 42,
        "#a4b0ba",
        15
    )
    if __T(G.paused) then
        P(
            _G,
            "rgba(0,0,0,.4)",
            FENCE_X + WALL_W,
            FIELD_T,
            W - FENCE_X,
            FIELD_B - FIELD_T
        )
        txt(
            _G,
            "已暂停，仍可建造",
            (W + FENCE_X) / 2,
            258,
            "#e6eef0",
            24,
            "center"
        )
    end
    if __T(G.over) then
        txt(
            _G,
            __T(G.won) and "守住了！" or "壁垒失守……",
            (W + FENCE_X) / 2,
            250,
            __T(G.won) and "#8ef04a" or "#ff3a3a",
            36,
            "center"
        )
    end
    ctx:restore()
end
last = PF_now()
function loop(self, now)
    local dt = clamp(_G, (now - last) / 1000, 0, 0.05)
    last = now
    if state == "play" and __T(G) and not __T(G.paused) then
        do
            local i = 0
            while __LT(i, G.speed) do
                update(_G, dt)
                i = i + 1
            end
        end
    end
    if __T(codexAnim) then
        codexAnim(_G, dt)
    end
    tickToast(_G, dt)
    draw(_G)
    requestAnimationFrame(_G, loop)
end
SW = 1
SH = 1
function GAME_frame(self, dt)
    dt = clamp(_G, dt, 0, 0.05)
    if state == "play" and __T(G) and not __T(G.paused) then
        do
            local i = 0
            while __LT(i, G.speed) do
                update(_G, dt)
                i = i + 1
            end
        end
    end
    tickToast(_G, dt)
    draw(_G)
    ctx:setTransform(
        S,
        0,
        0,
        S,
        OX,
        OY
    )
    drawUI(_G, dt)
end
function premenu(self)
    local keys = {
        "rat",
        "runner",
        "crawler",
        "beetle",
        "spitter",
        "brute",
        "king",
        "crow",
        "chick3",
        "goose3",
        "rabbit3",
        "cow3",
        "chick2",
        "rabbit2"
    }
    for ____, key in ipairs(keys) do
        local SP = SPR[key]
        for ____, fr in ipairs({"idle", "walk", "atk"}) do
            for ____, f in __TS__Iterator(SP[fr]) do
                local b = f.c
                local ____jo_432 = b.r
                if not __T(____jo_432) then
                    ____jo_432 = 1
                end
                local rr = ____jo_432
                local c = hiOf(
                    _G,
                    b,
                    math.max(1, 2 / rr)
                )
                mtint(_G, c)
                mwhite(_G, c)
                PF_tick()
            end
        end
    end
    for ____, t in ipairs(ELIST) do
        darkOf(
            _G,
            trimC(_G, SPR[t].idle[1].c)
        )
        darkOf(_G, SPR[t].idle[1].c)
    end
    for ____, t in ipairs(TYPES) do
        darkOf(_G, SPR[t .. "1"].idle[1].c)
    end
end
function GAME_INIT(self)
    PF_progress(0.02, "生成角色")
    initSPR(_G)
    PF_progress(0.4, "细化画面")
    premenu(_G)
    for k in pairs(SPR) do
        sealSet(_G, SPR[k])
    end
    MTINT:forEach(function(____, v) return PF_seal(v) end)
    MWH:forEach(function(____, v) return PF_seal(v) end)
    HIC:forEach(function(____, m)
        for ____, r in ipairs({1, 2, 4, 8}) do
            if __T(m[r + 1]) then
                PF_seal(m[r + 1])
            end
        end
    end)
    darkCache:forEach(function(____, v) return PF_seal(v) end)
    trimCache:forEach(function(____, v) return PF_seal(v) end)
    PF_progress(0.5, "生成营房")
    initHUT(_G)
    PF_progress(0.58, "生成炮塔")
    initTUR(_G)
    initTCOMP(_G)
    initICON(_G)
    for k in pairs(ICON) do
        PF_seal(ICON[k])
    end
    initDECAL(_G)
    PF_progress(0.66, "绘制战场")
    paintBG(_G)
    PF_seal(BG)
    PF_seal(FG)
    PF_progress(0.8, "绘制主菜单")
    paintMenu(_G)
    PF_seal(MB)
    PF_seal(MW)
    PF_seal(MF)
    PF_progress(1, "完成")
    show(_G, "menu")
end
function GAME_PACKLIST(self)
    local L = {}
    local function add(____, c)
        if __T(c) then
            L[#L + 1] = c
        end
    end
    for k in pairs(SPR) do
        local SP = SPR[k]
        for ____, fr in ipairs({"idle", "walk", "atk", "cheer"}) do
            if __T(SP[fr]) then
                for ____, f in __TS__Iterator(SP[fr]) do
                    add(_G, f.c)
                    add(_G, f.w)
                    if __T(f.g) then
                        add(_G, f.g)
                    end
                end
            end
        end
    end
    for t in pairs(HUT) do
        for ____, lv in __TS__Iterator(HUT[t]) do
            for ____, c in __TS__Iterator(lv) do
                add(_G, c)
            end
        end
    end
    for k in pairs(TBASE) do
        for ____, c in __TS__Iterator(TBASE[k]) do
            add(_G, c)
        end
    end
    for k in pairs(THEAD) do
        for ____, lv in __TS__Iterator(THEAD[k]) do
            for ____, a in __TS__Iterator(lv) do
                if __TS__ArrayIsArray(a) then
                    for ____, c in ipairs(a) do
                        add(_G, c)
                    end
                else
                    add(_G, a)
                end
            end
        end
    end
    for ____, l in ipairs(TES) do
        for ____, c in __TS__Iterator(l) do
            add(_G, c)
        end
    end
    for ____, l in ipairs(FLT) do
        for ____, c in __TS__Iterator(l) do
            add(_G, c)
        end
    end
    for k in pairs(TCOMP) do
        for ____, c in __TS__Iterator(TCOMP[k]) do
            add(_G, c)
        end
    end
    for k in pairs(ICON) do
        add(_G, ICON[k])
    end
    if __T(DECAL) then
        for k in pairs(DECAL) do
            for ____, c in __TS__Iterator(DECAL[k]) do
                add(_G, c)
            end
        end
    end
    MTINT:forEach(function(____, v) return add(_G, v) end)
    MWH:forEach(function(____, v) return add(_G, v) end)
    HIC:forEach(function(____, m)
        for ____, r in ipairs({1, 2, 4, 8}) do
            if __T(m[r + 1]) then
                add(_G, m[r + 1])
            end
        end
    end)
    darkCache:forEach(function(____, v) return add(_G, v) end)
    trimCache:forEach(function(____, v) return add(_G, v) end)
    add(_G, BG)
    add(_G, FG)
    add(_G, MB)
    add(_G, MW)
    add(_G, MF)
    return L
end
