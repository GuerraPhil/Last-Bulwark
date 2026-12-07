local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Number = ____lualib.__TS__Number
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__ArraySort = ____lualib.__TS__ArraySort
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayIsArray = ____lualib.__TS__ArrayIsArray
local __TS__NumberToFixed = ____lualib.__TS__NumberToFixed
local __TS__ArrayFrom = ____lualib.__TS__ArrayFrom
local __TS__ObjectValues = ____lualib.__TS__ObjectValues
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayConcat = ____lualib.__TS__ArrayConcat
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArraySplice = ____lualib.__TS__ArraySplice
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayPush = ____lualib.__TS__ArrayPush
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
function sfx(self, n, v, gap)
    if v == nil then
        v = 1
    end
    if gap == nil then
        gap = 0.06
    end
    if SAVE.opt.sfx == false then
        return
    end
    local t = PF_now() / 1000
    if t - SFXW > 0.1 then
        SFXW = t
        SFXC = 0
    end
    if SFXC >= 8 then
        return
    end
    local l = SFXT[__IX(n)]
    if not (l == nil) and t - l < gap then
        return
    end
    SFXT[__IX(n)] = t
    SFXC = SFXC + 1
    PF_sfx(n, v * 0.85)
end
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
    local ____L_index_191 = L[__TRUNC(math.random() * __LEN(L)) + 1]
    local ____x_192 = x
    local ____y_193 = y
    local ____jo_190 = sc
    if not __T(____jo_190) then
        ____jo_190 = 1
    end
    __CM(
        G.decals,
        "push",
        {
            c = ____L_index_191,
            x = ____x_192,
            y = ____y_193,
            sc = ____jo_190,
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
    boomFx(_G, x, y, 30)
    dust(
        _G,
        u.x,
        u.y,
        40,
        "#3a3430"
    )
    addDying(_G, u)
    after(
        _G,
        0.14,
        function() return boomFx(
            _G,
            __ADD(
                x,
                rand(_G, -14, 14)
            ),
            y - 6 + rand(_G, -4, 4),
            16
        ) end
    )
    after(
        _G,
        0.3,
        function() return boomFx(
            _G,
            __ADD(
                x,
                rand(_G, -14, 14)
            ),
            y - 4 + rand(_G, -4, 4),
            12
        ) end
    )
end
function mixFor(self, L)
    local a = __TS__ArrayMap(
        MIXW(_G, L),
        function(____, ____bindingPattern0)
            local w
            local t
            t = ____bindingPattern0[1]
            w = ____bindingPattern0[2]
            return {
                t,
                w * rand(_G, 0.5, 1.5)
            }
        end
    )
    local sm = 0
    for ____, x in ipairs(a) do
        sm = sm + x[2]
    end
    return __TS__ArrayMap(
        a,
        function(____, ____bindingPattern0)
            local w
            local t
            t = ____bindingPattern0[1]
            w = ____bindingPattern0[2]
            return {t, w / sm}
        end
    )
end
function pickType(self, mx)
    local r = math.random()
    local acc = 0
    for ____, ____value in __TS__Iterator(mx) do
        local tp = ____value[1]
        local pp = ____value[2]
        acc = acc + pp
        if r < acc then
            return tp
        end
    end
    return mx[__LEN(mx) - 1 + 1][1]
end
function genLevel(self, L)
    local ev = {}
    local total = waveTotal(
        _G,
        L,
        DF(_G)
    )
    local dur = 35 + math.min(L, 12) * 3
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
            local mx = mixFor(_G, L)
            do
                local i = 0
                while i < n do
                    local ____type = pickType(_G, mx)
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
    __CM(
        bossOf(_G, L),
        "forEach",
        function(____, t, k)
            local ____temp_212 = #ev + 1
            ev[____temp_212] = {
                t = 13 + k * 26,
                type = t,
                lane = ({2, 1, 3})[__MOD(k, 3) + 1]
            }
            return ____temp_212
        end
    )
    return __TS__ArraySort(
        ev,
        function(____, a, b) return a.t - b.t end
    )
end
function genWave(self, n, t0)
    local ev = {}
    local dd = DF(_G)
    local total = math.floor((14 + n * 5 + n ^ 1.3) * DR(_G, dd.cnt, n) + 0.5)
    local dur = 22 + math.min(n, 25) * 1.2
    local bursts = math.max(
        3,
        math.min(
            7,
            2 + math.floor(n / 3 + 0.5)
        )
    )
    do
        local w = 0
        while w < bursts do
            local t = __ADD(t0, w * (dur / bursts))
            local k = math.max(
                1,
                math.floor(total / bursts * (0.6 + 0.8 * w / math.max(1, bursts - 1)) + 0.5)
            )
            local mx = mixFor(_G, n)
            do
                local i = 0
                while i < k do
                    local ____type = pickType(_G, mx)
                    ev[#ev + 1] = {
                        t = __ADD(
                            t,
                            math.random() * 2.5
                        ),
                        type = ____type,
                        lane = __TRUNC(math.random() * 5)
                    }
                    i = i + 1
                end
            end
            w = w + 1
        end
    end
    if __MOD(n, 5) == 0 then
        local nb = 1 + math.floor(n / 15)
        do
            local k = 0
            while k < nb do
                ev[#ev + 1] = {
                    t = __ADD(
                        __ADD(t0, 6),
                        k * 20
                    ),
                    type = __T(__MOD(n / 5 + k, 2)) and "king" or "ogre",
                    lane = ({2, 1, 3})[__MOD(k, 3) + 1]
                }
                k = k + 1
            end
        end
    end
    return __TS__ArraySort(
        ev,
        function(____, a, b) return a.t - b.t end
    )
end
function startEndless(self)
    startLevel(_G, 1, false, true)
end
function hutRects(self)
    local o = {}
    do
        local r = 0
        while r < ROWS do
            do
                local c = 0
                while c < COLS do
                    if __T(G.grid[r + 1][c + 1]) then
                        o[#o + 1] = cellR(_G, r, c)
                    end
                    c = c + 1
                end
            end
            r = r + 1
        end
    end
    return o
end
function tutGold(self, n)
    if __LT(G.gold, n) then
        G.gold = n
    end
end
function tutSpawn(self, list, t0, x, gap)
    __CM(
        list,
        "forEach",
        function(____, ____bindingPattern0, k)
            local lane
            local ____type
            ____type = ____bindingPattern0[1]
            lane = ____bindingPattern0[2]
            local ____k_223 = k
            local ____jo_222 = gap
            if not __T(____jo_222) then
                ____jo_222 = 1.1
            end
            return __CM(
                G.events,
                "push",
                {
                    t = __ADD(
                        __ADD(G.t, t0),
                        ____k_223 * ____jo_222
                    ),
                    type = ____type,
                    lane = lane,
                    x = x
                }
            )
        end
    )
    G.total = __LEN(G.events)
end
function startTutorial(self)
    TUTP = false
    startLevel(_G, 1, false, "tut")
    G.tut = true
    G.step = -1
    G.banter = 0
    G.events = {}
    G.evI = 0
    G.total = 0
    local ____G_225 = G
    local ____math_max_result_224 = math.max(G.fenceMax, 200)
    G.fenceMax = ____math_max_result_224
    ____G_225.fence = ____math_max_result_224
    G.gold = 60
    tutNext(_G)
end
function tutNext(self)
    G.step = G.step + 1
    local s = TUT[__IX(G.step)]
    if not __T(s) then
        return
    end
    G.stepT = 0
    if __T(s.enter) then
        s:enter()
    end
    if __GT(G.step, 0) then
        sfx(_G, "coin", 0.5, 0.1)
    end
end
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
                goto __continue947
            end
            local ____B_index_233 = B[clamp(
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
            ____B_index_233[#____B_index_233 + 1] = e
        end
        ::__continue947::
    end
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
            sfx(_G, "ach", 0.8, 0.5)
            toast(
                _G,
                ((("成就解锁：<b>" .. a.name) .. "</b>　+") .. tostring(a.rew)) .. " 芯片"
            )
        end
    end
    if __T(any) then
        persist(_G)
    end
end
function startLevel(self, L, keep, endless)
    ENDLESS = not not __T(endless)
    if __T(ENDLESS) then
        EBUF = {}
    end
    if not __T(keep) then
        SAVE.battle = NULL
        persist(_G)
    end
    if not __T(DIFF[SAVE.diff]) then
        SAVE.diff = "normal"
    end
    local ____temp_244
    if endless == "tut" then
        ____temp_244 = "normal"
    else
        local ____endless_243
        if __T(endless) then
            ____endless_243 = endDiff(_G)
        else
            local ____ja_240 = keep
            if __T(____ja_240) then
                ____ja_240 = SAVE.battle
            end
            local ____ja_241 = ____ja_240
            if __T(____ja_241) then
                ____ja_241 = SAVE.battle.diff
            end
            local ____jo_242 = ____ja_241
            if not __T(____jo_242) then
                ____jo_242 = SAVE.diff
            end
            ____endless_243 = ____jo_242
        end
        ____temp_244 = ____endless_243
    end
    local RD = ____temp_244
    local dfc = DIFF[__IX(RD)]
    local fenceMax = math.floor((100 + 50 * T(_G, "fence")) * dfc.fence * (1 + 0.15 * B(_G, "fence")) * (1 + 0.015 * GT(_G, "g_fence")) + 0.5)
    local ____ENDLESS_245
    if __T(ENDLESS) then
        ____ENDLESS_245 = NULL
    else
        ____ENDLESS_245 = SAVE.camp
    end
    local camp = ____ENDLESS_245
    local function mkB(____, s)
        local ____temp_246
        if __T(s) and __T(UNIT[__IX(s.type)]) and __T(unlocked(_G, s.type)) then
            ____temp_246 = {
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
            ____temp_246 = NULL
        end
        return ____temp_246
    end
    local grid = __TS__ArrayFrom(
        {length = ROWS},
        function() return __TS__ArrayFrom(
            {length = COLS},
            function() return NULL end
        ) end
    )
    local ____ja_247 = camp
    if __T(____ja_247) then
        ____ja_247 = camp.grid
    end
    local cg = ____ja_247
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
            local ____temp_248
            if __T(camp) and __T(camp.tur) then
                ____temp_248 = camp.tur[i + 1]
            else
                ____temp_248 = 0
            end
            local s = ____temp_248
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
            local ____TT_s_k_249
            if __T(TT[__IX(s.k)]) then
                ____TT_s_k_249 = newTur(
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
                ____TT_s_k_249 = NULL
            end
            return ____TT_s_k_249
        end
    )
    local bought = {chick = 0, goose = 0, rabbit = 0, cow = 0}
    if __T(camp) and __T(camp.bought) then
        for k in pairs(bought) do
            bought[k] = __TRUNC(camp.bought[k])
        end
    end
    G = {
        L = L,
        diff = RD,
        t = 0,
        events = NULL,
        evI = 0,
        gold = math.floor((90 + 30 * T(_G, "purse")) * dfc.gold + 0.5) + 40 * B(_G, "gold") + 3 * GT(_G, "g_gold"),
        fence = fenceMax,
        fenceMax = fenceMax,
        grid = grid,
        tur = tur,
        units = {},
        enemies = {},
        proj = {},
        rk = {},
        ep = {},
        shells = {},
        parts = {},
        rings = {},
        fx = {},
        dying = {},
        timers = {},
        gfx = {},
        domes = {},
        pools = {},
        spikes = {},
        kills = 0,
        sel = "chick",
        bought = bought,
        paused = false,
        speed = __T(SAVE.opt.fast) and 2 or 1,
        slow = 0,
        turMenu = -1,
        cdP = 0,
        cdS = 0,
        armed = false,
        info = NULL,
        confirm = NULL,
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
    if endless == "tut" then
        G.events = {}
    elseif __T(ENDLESS) then
        G.endless = true
        G.wave = 1
        G.events = genWave(_G, 1, 3)
        G.banter = 4
    else
        G.events = genLevel(_G, L)
    end
    G.total = __LEN(G.events)
    state = "play"
    drag = NULL
    hideAll(_G)
    sfx(_G, "start", 0.8)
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
    local ____jo_267 = o.sk
    if not __T(____jo_267) then
        ____jo_267 = o.kind
    end
    local SP = SPR[__IX(____jo_267)]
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
        G.gold = G.gold + math.floor(e.gold * (1 + 0.4 * T(_G, "bounty")) * (1 + 0.15 * B(_G, "bounty")) * DF(_G).kg + math.random())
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
        if e.kind == "hazmat" then
            __CM(
                G.pools,
                "push",
                {
                    x = e.x,
                    y = __ADD(e.y, 2),
                    r = 18,
                    life = 2.6,
                    max = 2.6,
                    dmg = e.dmg * 0.3
                }
            )
            __CM(G.gfx, "push", {
                k = "gas",
                x = e.x,
                y = e.y - 8,
                life = 2.4,
                max = 2.4,
                r = 24
            })
            burst(
                _G,
                e.x,
                e.y - 12,
                "#b04a32",
                5,
                60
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
    dmg = dmg * 0.92 ^ B(_G, "armor")
    if u.tier == 3 and u.kind == "goose" then
        dmg = dmg * 0.5
    end
    if __T(__LEN(G.domes)) and __T(domeCover(_G, u)) then
        dmg = dmg * 0.4
        if math.random() < 0.5 then
            sparks(
                _G,
                u.x,
                u.y - 14,
                "#d0fcff",
                2,
                50
            )
        end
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
                    local ____temp_277
                    if k < 6 then
                        ____temp_277 = rand(_G, -6, 6)
                    else
                        ____temp_277 = 0
                    end
                    local j = ____temp_277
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
    sfx(_G, "wall_hit", 0.55, 0.15)
    G.fence = math.max(0, G.fence - d)
    G.shake = math.min(
        1,
        __ADD(G.shake, 0.15)
    )
    G.hitFlash = 0.15
end
function after(self, d, f)
    __CM(G.timers, "push", {d = d, f = f})
end
function callout(self, o, s, col)
    __CM(
        G.fx,
        "push",
        {
            k = "call",
            x = o.x,
            y = o.y - (__T(o.boss) and 150 or (o.kind == "cow" and 56 or 46)) * SC,
            s = s,
            col = col,
            life = 1.2,
            max = 1.2
        }
    )
end
function skillReady(self, o)
    if o.skT == nil then
        o.skT = rand(_G, 2, 5)
    end
    return __LE(o.skT, 0)
end
function skillUse(self, o)
    sfx(_G, "skill", 0.6, 0.2)
    local d = SKL[__IX(o.kind)]
    local ____o_316 = o
    local ____temp_315 = d.cd * rand(_G, 0.85, 1.15)
    local ____o_tier_314
    if __T(o.tier) then
        ____o_tier_314 = 0.85 ^ B(_G, "skill")
    else
        ____o_tier_314 = 1
    end
    ____o_316.skT = ____temp_315 * ____o_tier_314
    callout(_G, o, d.name, d.col)
end
function dust(self, x, y, r, col)
    local ____x_318 = x
    local ____y_319 = y
    local ____r_320 = r
    local ____jo_317 = col
    if not __T(____jo_317) then
        ____jo_317 = "#8a7a62"
    end
    __CM(G.gfx, "push", {
        k = "dust",
        x = ____x_318,
        y = ____y_319,
        r = ____r_320,
        col = ____jo_317,
        life = 0.55,
        max = 0.55
    })
end
function sparks(self, x, y, col, n, sp)
    do
        local i = 0
        while __LT(i, n) and __LT(
            __LEN(G.parts),
            900
        ) do
            local a = rand(_G, -3.1, 0)
            local v = rand(_G, sp * 0.4, sp)
            __CM(
                G.parts,
                "push",
                {
                    x = x,
                    y = y,
                    vx = math.cos(a) * v,
                    vy = math.sin(a) * v,
                    life = rand(_G, 0.25, 0.5),
                    col = col,
                    g = 260
                }
            )
            i = i + 1
        end
    end
end
function smoke(self, x, y, n, col)
    do
        local i = 0
        while __LT(i, n) and __LT(
            __LEN(G.parts),
            900
        ) do
            local ____ADD_result_322 = __ADD(
                x,
                rand(_G, -6, 6)
            )
            local ____ADD_result_323 = __ADD(
                y,
                rand(_G, -4, 4)
            )
            local ____rand_result_324 = rand(_G, -10, 10)
            local ____rand_result_325 = rand(_G, -26, -10)
            local ____rand_result_326 = rand(_G, 0.45, 0.65)
            local ____jo_321 = col
            if not __T(____jo_321) then
                ____jo_321 = "#4a4440"
            end
            __CM(G.parts, "push", {
                x = ____ADD_result_322,
                y = ____ADD_result_323,
                vx = ____rand_result_324,
                vy = ____rand_result_325,
                life = ____rand_result_326,
                col = ____jo_321,
                g = 0
            })
            i = i + 1
        end
    end
end
function fireParts(self, x, y, n, sp)
    do
        local i = 0
        while __LT(i, n) and __LT(
            __LEN(G.parts),
            900
        ) do
            local a = math.random() * 6.283
            local v = rand(_G, sp * 0.3, sp)
            __CM(
                G.parts,
                "push",
                {
                    x = __ADD(
                        x,
                        rand(_G, -4, 4)
                    ),
                    y = __ADD(
                        y,
                        rand(_G, -4, 4)
                    ),
                    vx = math.cos(a) * v,
                    vy = math.sin(a) * v * 0.6 - 20,
                    life = rand(_G, 0.35, 0.65),
                    col = "#ffb040",
                    g = -40,
                    fire = true
                }
            )
            i = i + 1
        end
    end
end
function boomFx(self, x, y, r, opt)
    sfx(
        _G,
        opt == "acid" and "splash" or (__GE(r, 28) and "explode_b" or "explode_s"),
        opt == "acid" and 0.7 or (__GE(r, 28) and 0.9 or 0.6),
        __GE(r, 28) and 0.15 or 0.07
    )
    __CM(G.fx, "push", {
        k = "boom",
        x = x,
        y = y,
        r = r,
        life = 0.6,
        max = 0.6,
        green = opt == "acid"
    })
    if opt == "acid" then
        do
            local i = 0
            while i < r * 0.6 and __LT(
                __LEN(G.parts),
                900
            ) do
                local a = math.random() * 6.283
                local v = rand(_G, 30, r * 3)
                __CM(
                    G.parts,
                    "push",
                    {
                        x = x,
                        y = y,
                        vx = math.cos(a) * v,
                        vy = math.sin(a) * v * 0.6 - 40,
                        life = rand(_G, 0.3, 0.6),
                        col = __T(__MOD(i, 2)) and "#8ef04a" or "#3a6a1a"
                    }
                )
                i = i + 1
            end
        end
        return
    end
    fireParts(
        _G,
        x,
        y,
        math.floor(r * 0.5 + 0.5),
        r * 2.6
    )
    sparks(
        _G,
        x,
        y,
        "#fff0a0",
        math.floor(r * 0.3 + 0.5),
        r * 5
    )
    smoke(
        _G,
        x,
        y - 4,
        math.floor(r * 0.25 + 0.5),
        "#3a3430"
    )
    do
        local i = 0
        while i < math.floor(r * 0.18 + 0.5) and __LT(
            __LEN(G.parts),
            900
        ) do
            local a = rand(_G, -2.8, -0.3)
            local v = rand(_G, 60, 140)
            __CM(
                G.parts,
                "push",
                {
                    x = x,
                    y = y,
                    vx = math.cos(a) * v,
                    vy = math.sin(a) * v,
                    life = rand(_G, 0.5, 0.8),
                    col = ({"#4e5258", "#2a2e34", "#6a5a48"})[__MOD(i, 3) + 1]
                }
            )
            i = i + 1
        end
    end
    __CM(
        G.gfx,
        "push",
        {
            k = "shock",
            x = x,
            y = __ADD(y, 4),
            r = r * 1.6,
            life = 0.35,
            max = 0.35
        }
    )
end
function crackFx(self, x, y, dir, len, col, life)
    local segs = {}
    local cx = x
    local cy = y
    local n = math.max(
        2,
        math.floor(len / 10 + 0.5)
    )
    do
        local i = 0
        while i < n do
            local nx = __ADD(
                cx,
                dir * rand(_G, 8, 12)
            )
            local ny = __ADD(
                cy,
                rand(_G, -4, 4)
            )
            segs[#segs + 1] = {
                cx,
                cy,
                nx,
                ny,
                i / n
            }
            if math.random() < 0.45 then
                local bx = __ADD(
                    nx,
                    dir * rand(_G, 4, 9)
                )
                local by = __ADD(
                    ny,
                    (math.random() < 0.5 and -1 or 1) * rand(_G, 4, 9)
                )
                segs[#segs + 1] = {
                    nx,
                    ny,
                    bx,
                    by,
                    i / n
                }
            end
            cx = nx
            cy = ny
            i = i + 1
        end
    end
    local ____segs_330 = segs
    local ____jo_327 = col
    if not __T(____jo_327) then
        ____jo_327 = "#ffb040"
    end
    local ____jo_327_331 = ____jo_327
    local ____jo_328 = life
    if not __T(____jo_328) then
        ____jo_328 = 1.1
    end
    local ____jo_328_332 = ____jo_328
    local ____jo_329 = life
    if not __T(____jo_329) then
        ____jo_329 = 1.1
    end
    __CM(G.gfx, "push", {
        k = "crack",
        segs = ____segs_330,
        col = ____jo_327_331,
        life = ____jo_328_332,
        max = ____jo_329
    })
end
function radialCrack(self, x, y, n, len, col)
    do
        local i = 0
        while __LT(i, n) do
            local a = i / n * 6.283 + rand(_G, -0.3, 0.3)
            local segs = {}
            local cx = x
            local cy = y
            do
                local k = 0
                while k < 3 do
                    local l = len / 3 * rand(_G, 0.7, 1.2)
                    local nx = __ADD(
                        cx,
                        math.cos(a + rand(_G, -0.4, 0.4)) * l
                    )
                    local ny = __ADD(
                        cy,
                        math.sin(a + rand(_G, -0.4, 0.4)) * l * 0.45
                    )
                    segs[#segs + 1] = {
                        cx,
                        cy,
                        nx,
                        ny,
                        k / 3
                    }
                    cx = nx
                    cy = ny
                    k = k + 1
                end
            end
            local ____segs_334 = segs
            local ____jo_333 = col
            if not __T(____jo_333) then
                ____jo_333 = "#ffb040"
            end
            __CM(G.gfx, "push", {
                k = "crack",
                segs = ____segs_334,
                col = ____jo_333,
                life = 0.9,
                max = 0.9
            })
            i = i + 1
        end
    end
end
function castUnitSkill(self, u, t)
    skillUse(_G, u)
    if u.kind == "chick" then
        sfx(_G, "quake", 0.9, 0.2)
        G.shake = math.max(G.shake, 0.45)
        radialCrack(
            _G,
            __ADD(u.x, 12 * u.face),
            u.y,
            5,
            22,
            "#ffb040"
        )
        dust(
            _G,
            __ADD(u.x, 12 * u.face),
            u.y,
            30
        )
        do
            local i = 0
            while i < 6 do
                after(
                    _G,
                    i * 0.06,
                    function()
                        local x = __ADD(u.x, (18 + i * 15) * u.face)
                        local y = __ADD(
                            u.y,
                            rand(_G, -3, 3)
                        )
                        crackFx(
                            _G,
                            x - 8 * u.face,
                            y,
                            u.face,
                            16,
                            "#ffb040",
                            1
                        )
                        dust(
                            _G,
                            x,
                            y,
                            16,
                            "#7a6a52"
                        )
                        do
                            local k = 0
                            while k < 5 and __LT(
                                __LEN(G.parts),
                                900
                            ) do
                                __CM(
                                    G.parts,
                                    "push",
                                    {
                                        x = __ADD(
                                            x,
                                            rand(_G, -4, 4)
                                        ),
                                        y = y,
                                        vx = rand(_G, -30, 30),
                                        vy = -rand(_G, 70, 150),
                                        life = rand(_G, 0.4, 0.7),
                                        col = ({"#6a5a48", "#8a7a62", "#4a4038", "#a89880"})[__MOD(k, 4) + 1]
                                    }
                                )
                                k = k + 1
                            end
                        end
                        __CM(
                            G.gfx,
                            "push",
                            {
                                k = "rock",
                                x = x,
                                y = y,
                                life = 0.5,
                                max = 0.5,
                                h = rand(_G, 9, 14),
                                seed = math.random()
                            }
                        )
                    end
                )
                i = i + 1
            end
        end
        for ____, e in __TS__Iterator(G.enemies) do
            do
                if __T(e.dead) or __T(e.fly) or not __T(inFront(
                    _G,
                    u,
                    e,
                    110,
                    24
                )) then
                    goto __continue1353
                end
                local dl = math.max(0, (e.x - u.x) * u.face) / 250
                after(
                    _G,
                    dl,
                    function()
                        if __T(e.dead) then
                            return
                        end
                        hitEnemy(
                            _G,
                            e,
                            u.dmg * 2.2 * SKP(_G)
                        )
                        if not __T(e.dead) then
                            local ____jo_337 = e.stun
                            if not __T(____jo_337) then
                                ____jo_337 = 0
                            end
                            e.stun = math.max(
                                ____jo_337,
                                __T(e.boss) and 0.3 or 1.1
                            )
                            if not __T(e.boss) then
                                e.x = e.x + 8 * u.face
                            end
                        end
                    end
                )
            end
            ::__continue1353::
        end
        return
    end
    if u.kind == "goose" then
        sfx(_G, "shield_up", 0.8, 0.2)
        __CM(G.domes, "push", {
            u = u,
            x = u.x,
            y = u.y,
            t = 0,
            max = 3.2
        })
        __CM(G.rings, "push", {
            x = u.x,
            y = u.y - 12,
            life = 0.35,
            max = 0.35,
            col = "#46e0e8",
            rr = 34
        })
        sparks(
            _G,
            u.x,
            u.y - 20,
            "#d0fcff",
            8,
            90
        )
        return
    end
    if u.kind == "rabbit" then
        local tx = t.x
        local ty = t.y
        __CM(G.gfx, "push", {
            k = "reticle",
            x = tx,
            y = ty,
            life = 1.3,
            max = 1.3
        })
        local mz = MZ[3]
        do
            local k = 0
            while k < 3 do
                after(
                    _G,
                    0.15 + k * 0.18,
                    function() return sfx(_G, "rocket", 0.6, 0.05) end
                )
                k = k + 1
            end
        end
        do
            local k = 0
            while k < 6 do
                __CM(
                    G.rk,
                    "push",
                    {
                        x = __ADD(u.x, mz[1] * u.face),
                        y = u.y - mz[2],
                        vx = u.face * rand(_G, 40, 80),
                        vy = -rand(_G, 170, 230),
                        t = NULL,
                        tx = __ADD(
                            tx,
                            rand(_G, -26, 26)
                        ),
                        ty = ty - 6 + rand(_G, -14, 14),
                        dmg = u.dmg * 1.1 * SKP(_G),
                        life = 3,
                        delay = 0.15 + k * 0.09,
                        big = true
                    }
                )
                k = k + 1
            end
        end
        u.muzzle = 0.2
        smoke(
            _G,
            __ADD(u.x, mz[1] * u.face),
            u.y - mz[2],
            6,
            "#8a8076"
        )
        return
    end
    if u.kind == "cow" then
        sfx(_G, "engine", 0.8, 0.3)
        u.chg = 0.95
        u.chHit = {}
        u.atkT = -1
        G.shake = math.max(G.shake, 0.3)
        smoke(
            _G,
            u.x - 20 * u.face,
            u.y - 10,
            8,
            "#5a6068"
        )
        fireParts(
            _G,
            u.x - 22 * u.face,
            u.y - 14,
            6,
            40
        )
    end
end
function updCharge(self, u, dt)
    u.chg = u.chg - dt
    u.x = math.min(
        W - 30,
        __ADD(u.x, u.face * 240 * dt)
    )
    halt(_G, u)
    u.mv = true
    u.wp = u.wp + dt * 14
    if __LT(
        __LEN(G.parts),
        880
    ) then
        fireParts(
            _G,
            u.x - 24 * u.face,
            u.y - 6,
            2,
            30
        )
        __CM(
            G.parts,
            "push",
            {
                x = u.x - 20 * u.face,
                y = u.y - 2,
                vx = __TS__Number(-u.face) * rand(_G, 20, 50),
                vy = -rand(_G, 5, 15),
                life = 0.5,
                col = "#6a5a48",
                g = 0
            }
        )
    end
    if math.random() < dt * 20 then
        __CM(
            G.gfx,
            "push",
            {
                k = "scorch",
                x = u.x - 26 * u.face,
                y = __ADD(
                    u.y,
                    rand(_G, -3, 3)
                ),
                life = 1.4,
                max = 1.4
            }
        )
    end
    for ____, e in __TS__Iterator(G.enemies) do
        do
            if __T(e.dead) or __T(e.fly) or __T(__CM(u.chHit, "includes", e)) then
                goto __continue1371
            end
            if math.abs(e.x - __ADD(u.x, 22 * u.face)) < 24 and math.abs(e.y - u.y) < 22 then
                __CM(u.chHit, "push", e)
                sfx(_G, "hit_crash", 0.7, 0.05)
                hitEnemy(
                    _G,
                    e,
                    u.dmg * 1.8 * SKP(_G)
                )
                boomFx(_G, e.x, e.y - 12, 10)
                G.shake = math.max(G.shake, 0.25)
                if not __T(e.dead) and not __T(e.boss) then
                    e.x = e.x + 46 * u.face
                    e.y = e.y + rand(_G, -10, 10)
                    local ____jo_338 = e.stun
                    if not __T(____jo_338) then
                        ____jo_338 = 0
                    end
                    e.stun = math.max(____jo_338, 0.7)
                end
            end
        end
        ::__continue1371::
    end
    if __LE(u.chg, 0) then
        u.chg = 0
        dust(
            _G,
            __ADD(u.x, 18 * u.face),
            u.y,
            26
        )
    end
end
function updDomes(self, dt)
    for ____, d in __TS__Iterator(G.domes) do
        d.t = d.t + dt
        local u = d.u
        if not __T(u.dead) then
            d.x = u.x
            d.y = u.y
        end
        if math.random() < dt * 6 then
            __CM(
                G.fx,
                "push",
                {
                    k = "bolt",
                    pts = boltPath(
                        _G,
                        {
                            {
                                __ADD(
                                    d.x,
                                    rand(_G, -34, 34)
                                ),
                                d.y - 12 + rand(_G, -20, 8)
                            },
                            {
                                __ADD(
                                    d.x,
                                    rand(_G, -34, 34)
                                ),
                                d.y - 12 + rand(_G, -20, 8)
                            }
                        }
                    ),
                    life = 0.12,
                    max = 0.12
                }
            )
        end
        if __GE(d.t, d.max) or __T(u.dead) then
            d.done = true
            sfx(_G, "emp_burst", 0.8, 0.15)
            __CM(G.rings, "push", {
                x = d.x,
                y = d.y - 12,
                life = 0.45,
                max = 0.45,
                col = "#46e0e8",
                rr = 70
            })
            __CM(G.gfx, "push", {
                k = "shock",
                x = d.x,
                y = d.y,
                r = 80,
                life = 0.4,
                max = 0.4,
                col = "#46e0e8"
            })
            local n = 0
            for ____, e in __TS__Iterator(G.enemies) do
                do
                    if __T(e.dead) or hyp(_G, e.x - d.x, e.y - d.y) > 80 then
                        goto __continue1382
                    end
                    local ____hitEnemy_341 = hitEnemy
                    local ____G_340 = _G
                    local ____jo_339 = u.dmg
                    if not __T(____jo_339) then
                        ____jo_339 = 3
                    end
                    ____hitEnemy_341(
                        ____G_340,
                        e,
                        ____jo_339 * 2.2 * SKP(_G)
                    )
                    if not __T(e.dead) and not __T(e.boss) then
                        e.slowT = 2.2
                    end
                    local ____n_342 = n
                    n = ____n_342 + 1
                    if ____n_342 < 8 then
                        __CM(
                            G.fx,
                            "push",
                            {
                                k = "bolt",
                                pts = boltPath(
                                    _G,
                                    {
                                        {d.x, d.y - 18},
                                        {
                                            e.x,
                                            aimY(_G, e)
                                        }
                                    }
                                ),
                                life = 0.22,
                                max = 0.22
                            }
                        )
                    end
                    sparks(
                        _G,
                        e.x,
                        aimY(_G, e),
                        "#d0fcff",
                        3,
                        60
                    )
                end
                ::__continue1382::
            end
            sparks(
                _G,
                d.x,
                d.y - 18,
                "#ffffff",
                12,
                120
            )
            G.flash = math.max(G.flash, 0.12)
        end
    end
    G.domes = __CM(
        G.domes,
        "filter",
        function(____, d) return not __T(d.done) end
    )
end
function castEnemySkill(self, e, t)
    if e.kind == "spitter" then
        skillUse(_G, e)
        local ____temp_343
        if t == "fence" then
            ____temp_343 = FENCE_X + WALL_W + 30
        else
            ____temp_343 = t.x
        end
        local tx = ____temp_343
        local ____temp_344
        if t == "fence" then
            ____temp_344 = e.y
        else
            ____temp_344 = t.y
        end
        local ty = ____temp_344
        local sx = __ADD(e.x, 8 * e.face)
        local sy = e.y - 22
        do
            local k = 0
            while k < 5 do
                local ax = __ADD(
                    tx,
                    rand(_G, -34, 34)
                )
                local ay = __ADD(
                    ty,
                    rand(_G, -22, 22)
                )
                __CM(
                    G.ep,
                    "push",
                    {
                        x = sx,
                        y = sy,
                        sx = sx,
                        sy = sy,
                        tx = ax,
                        ty = ay,
                        k = -k * 0.1,
                        dur = math.max(
                            0.35,
                            hyp(_G, ax - sx, ay - sy) / 150
                        ),
                        dmg = e.dmg * 0.6,
                        fence = false,
                        pool = true,
                        big = true
                    }
                )
                k = k + 1
            end
        end
        sfx(_G, "spit", 0.8, 0.05)
        do
            local k = 1
            while k < 4 do
                after(
                    _G,
                    k * 0.1,
                    function() return sfx(_G, "spit", 0.6, 0.05) end
                )
                k = k + 1
            end
        end
        sparks(
            _G,
            sx,
            sy,
            "#b8ff50",
            8,
            70
        )
        return true
    end
    if e.kind == "toxic" then
        skillUse(_G, e)
        sfx(_G, "gas", 0.9, 0.3)
        __CM(
            G.pools,
            "push",
            {
                x = e.x,
                y = __ADD(e.y, 2),
                r = 36,
                life = 4.2,
                max = 4.2,
                dmg = e.dmg * 0.4
            }
        )
        __CM(G.gfx, "push", {
            k = "gas",
            x = e.x,
            y = e.y - 8,
            life = 4.2,
            max = 4.2,
            r = 50
        })
        __CM(G.rings, "push", {
            x = e.x,
            y = e.y - 10,
            life = 0.4,
            max = 0.4,
            col = "#8ef04a",
            rr = 40
        })
        sparks(
            _G,
            e.x - 10 * e.face,
            e.y - 40 * SC,
            "#b8ff50",
            14,
            90
        )
        smoke(
            _G,
            e.x,
            e.y - 20,
            10,
            "#4a7a2a"
        )
        return true
    end
    if e.kind == "brute" then
        skillUse(_G, e)
        sfx(_G, "roar_small", 0.9, 0.3)
        e.rage = 5
        G.shake = math.max(G.shake, 0.5)
        __CM(
            G.fx,
            "push",
            {
                k = "roar",
                x = __ADD(e.x, 10 * e.face),
                y = e.y - 34 * SC,
                dir = e.face,
                life = 0.8,
                max = 0.8
            }
        )
        for ____, u in __TS__Iterator(G.units) do
            do
                if __T(u.dead) or not __T(inFront(
                    _G,
                    e,
                    u,
                    80,
                    32
                )) then
                    goto __continue1402
                end
                hitUnit(_G, u, e.dmg * 0.6)
                if not __T(u.dead) then
                    u.x = u.x + 26 * e.face
                    local ____jo_345 = u.stun
                    if not __T(____jo_345) then
                        ____jo_345 = 0
                    end
                    u.stun = math.max(____jo_345, 1.1)
                end
            end
            ::__continue1402::
        end
        dust(
            _G,
            e.x,
            e.y,
            34,
            "#6a4a3a"
        )
        return true
    end
    return false
end
function castOgre(self, e)
    skillUse(_G, e)
    sfx(_G, "whoosh", 0.8, 0.3)
    local lx = math.max(FENCE_X + WALL_W + 70, e.x - 60)
    local ly = e.y
    e.hop = 0.7
    e.atkT = -1
    __CM(G.gfx, "push", {
        k = "warn",
        x = lx,
        y = ly,
        r = 96,
        life = 0.7,
        max = 0.7
    })
    dust(
        _G,
        e.x,
        e.y,
        50,
        "#5a4a3a"
    )
    after(
        _G,
        0.7,
        function()
            sfx(_G, "stomp", 1, 0.2)
            if not __T(e.dead) then
                e.x = lx
            end
            G.shake = 1
            G.flash = math.max(G.flash, 0.12)
            radialCrack(
                _G,
                lx,
                ly,
                12,
                70,
                "#ff8a3a"
            )
            dust(
                _G,
                lx,
                ly,
                110,
                "#5a4a3a"
            )
            boomFx(_G, lx, ly - 6, 30)
            __CM(G.gfx, "push", {
                k = "shock",
                x = lx,
                y = ly,
                r = 120,
                life = 0.5,
                max = 0.5,
                col = "#ffb040"
            })
            do
                local k = 0
                while k < 10 do
                    local a = k / 10 * 6.283
                    local x = lx + math.cos(a) * rand(_G, 30, 80)
                    local y = __ADD(
                        ly,
                        math.sin(a) * rand(_G, 12, 30)
                    )
                    __CM(
                        G.gfx,
                        "push",
                        {
                            k = "rock",
                            x = x,
                            y = y,
                            life = 0.6,
                            max = 0.6,
                            h = rand(_G, 10, 16),
                            seed = math.random()
                        }
                    )
                    k = k + 1
                end
            end
            for ____, u in __TS__Iterator(G.units) do
                do
                    if __T(u.dead) then
                        goto __continue1411
                    end
                    local dx = u.x - lx
                    local dy = (u.y - ly) * 1.8
                    local d = hyp(_G, dx, dy)
                    if d > 100 then
                        goto __continue1411
                    end
                    hitUnit(_G, u, e.dmg * 1.3 * (1 - d / 200))
                    if not __T(u.dead) then
                        u.x = u.x + (dx >= 0 and 1 or -1) * (40 - d * 0.25)
                        local ____jo_346 = u.stun
                        if not __T(____jo_346) then
                            ____jo_346 = 0
                        end
                        u.stun = math.max(____jo_346, 0.9)
                    end
                end
                ::__continue1411::
            end
        end
    )
end
function castBoss(self, e)
    skillUse(_G, e)
    sfx(_G, "roar", 1, 0.5)
    G.shake = math.max(G.shake, 0.8)
    radialCrack(
        _G,
        e.x - 20,
        e.y,
        8,
        40,
        "#ff5a3a"
    )
    after(
        _G,
        0.55,
        function() return sfx(_G, "spikes", 0.9, 0.2) end
    )
    after(
        _G,
        0.85,
        function() return sfx(_G, "spikes", 0.8, 0.2) end
    )
    dust(
        _G,
        e.x - 20,
        e.y,
        60,
        "#5a4a3a"
    )
    for ____, dy in ipairs({-56, 0, 56}) do
        do
            local i = 0
            while i < 11 do
                local x = e.x - 40 - i * 24
                local y = __ADD(
                    __ADD(e.y, dy * (i + 2) / 12),
                    rand(_G, -4, 4)
                )
                if x < FENCE_X + WALL_W + 10 then
                    break
                end
                __CM(G.gfx, "push", {
                    k = "mark",
                    x = x,
                    y = y,
                    life = 0.55 + i * 0.07,
                    max = 0.55 + i * 0.07
                })
                after(
                    _G,
                    0.55 + i * 0.07,
                    function()
                        __CM(
                            G.spikes,
                            "push",
                            {
                                x = x,
                                y = y,
                                t = 0,
                                dur = 1,
                                h = rand(_G, 28, 40),
                                w = rand(_G, 9, 12),
                                lean = rand(_G, -0.25, 0.25)
                            }
                        )
                        dust(
                            _G,
                            x,
                            y,
                            18,
                            "#5a4a3a"
                        )
                        do
                            local k = 0
                            while k < 4 and __LT(
                                __LEN(G.parts),
                                900
                            ) do
                                __CM(
                                    G.parts,
                                    "push",
                                    {
                                        x = x,
                                        y = y,
                                        vx = rand(_G, -40, 40),
                                        vy = -rand(_G, 60, 120),
                                        life = rand(_G, 0.4, 0.6),
                                        col = __T(__MOD(k, 2)) and "#4a3a2a" or "#8a7a62"
                                    }
                                )
                                k = k + 1
                            end
                        end
                        for ____, u in __TS__Iterator(G.units) do
                            do
                                if __T(u.dead) or math.abs(u.x - x) > 13 or math.abs(u.y - y) > 12 then
                                    goto __continue1426
                                end
                                hitUnit(_G, u, e.dmg * 0.9)
                                if not __T(u.dead) then
                                    local ____jo_347 = u.stun
                                    if not __T(____jo_347) then
                                        ____jo_347 = 0
                                    end
                                    u.stun = math.max(____jo_347, 0.6)
                                    burst(
                                        _G,
                                        u.x,
                                        u.y - 10,
                                        "#8a1a14",
                                        5,
                                        60
                                    )
                                end
                            end
                            ::__continue1426::
                        end
                    end
                )
                i = i + 1
            end
        end
    end
end
function updPools(self, dt)
    for ____, p in __TS__Iterator(G.pools) do
        p.life = p.life - dt
        local ____jo_348 = p.tk
        if not __T(____jo_348) then
            ____jo_348 = 0
        end
        p.tk = ____jo_348 - dt
        if __LE(p.tk, 0) then
            p.tk = 0.5
            for ____, u in __TS__Iterator(G.units) do
                if not __T(u.dead) and __LT(
                    math.abs(u.x - p.x),
                    p.r
                ) and math.abs(u.y - p.y) < p.r * 0.5 then
                    hitUnit(_G, u, p.dmg)
                    if __LT(
                        __LEN(G.parts),
                        900
                    ) then
                        __CM(
                            G.parts,
                            "push",
                            {
                                x = __ADD(
                                    u.x,
                                    rand(_G, -4, 4)
                                ),
                                y = u.y - 6,
                                vx = 0,
                                vy = -20,
                                life = 0.5,
                                col = "#6ad030",
                                g = 0
                            }
                        )
                    end
                end
            end
        end
        if math.random() < dt * 4 and __LT(
            __LEN(G.parts),
            900
        ) then
            __CM(
                G.parts,
                "push",
                {
                    x = __ADD(
                        p.x,
                        rand(
                            _G,
                            __TS__Number(-p.r) * 0.7,
                            p.r * 0.7
                        )
                    ),
                    y = p.y - 2,
                    vx = rand(_G, -4, 4),
                    vy = -rand(_G, 10, 22),
                    life = 0.6,
                    col = "#4a8a2a",
                    g = 0
                }
            )
        end
    end
    G.pools = __CM(
        G.pools,
        "filter",
        function(____, p) return __GT(p.life, 0) end
    )
    for ____, s in __TS__Iterator(G.spikes) do
        s.t = s.t + dt
    end
    G.spikes = __CM(
        G.spikes,
        "filter",
        function(____, s) return __LT(s.t, s.dur) end
    )
    for ____, g in __TS__Iterator(G.gfx) do
        g.life = g.life - dt
    end
    G.gfx = __CM(
        G.gfx,
        "filter",
        function(____, g) return __GT(g.life, 0) end
    )
    local tm = G.timers
    G.timers = {}
    for ____, a in __TS__Iterator(tm) do
        a.d = a.d - dt
        if __LE(a.d, 0) then
            a:f()
        else
            __CM(G.timers, "push", a)
        end
    end
end
function addDying(self, o)
    do
        local k = o.kind
        if __T(o.boss) then
            sfx(_G, "boss_die", 1, 0.5)
        elseif k == "crow" then
            sfx(_G, "crow_die", 0.6, 0.08)
        elseif k == "beetle" then
            sfx(_G, "pop", 0.7, 0.1)
        elseif k == "cow" then
        elseif not (o.tier == nil) then
            sfx(_G, "hdie", 0.5, 0.12)
        else
            sfx(
                _G,
                math.random() < 0.5 and "zdie1" or "zdie2",
                0.5,
                0.1
            )
        end
    end
    if __GT(
        __LEN(G.dying),
        200
    ) then
        __CM(G.dying, "shift")
    end
    local ____jo_349 = o.sk
    if not __T(____jo_349) then
        ____jo_349 = o.kind
    end
    local SP = SPR[__IX(____jo_349)]
    local f = frameOf(_G, o)
    local ____jo_350 = DSTYLE[__IX(o.kind)]
    if not __T(____jo_350) then
        ____jo_350 = "fall"
    end
    local st = ____jo_350
    local ____f_c_352 = f.c
    local ____f_w_353 = f.w
    local ____f_g_354 = f.g
    local ____o_x_355 = o.x
    local ____o_y_356 = o.y
    local ____o_y_357 = o.y
    local ____LT_result_358 = __LT(o.face, 0)
    local ____o_face_359 = o.face
    local ____SP_ax_360 = SP.ax
    local ____SP_ay_361 = SP.ay
    local ____jo_351 = SP.sc
    if not __T(____jo_351) then
        ____jo_351 = 1
    end
    local g = {
        c = ____f_c_352,
        w = ____f_w_353,
        gr = ____f_g_354,
        x = ____o_x_355,
        y = ____o_y_356,
        gy = ____o_y_357,
        flip = ____LT_result_358,
        face = ____o_face_359,
        ax = ____SP_ax_360,
        ay = ____SP_ay_361,
        sc = ____jo_351 * (__T(o.mut) and 1 or 1),
        t = 0,
        dur = DDUR[__IX(st)],
        st = st,
        kind = o.kind,
        mut = not not __T(o.mut),
        fly = o.fly,
        ev = 0,
        seed = math.random()
    }
    if __T(o.fly) then
        g.y = o.y - 27 * SC
    end
    __CM(G.dying, "push", g)
    if st == "fall" then
        sparks(
            _G,
            o.x,
            o.y - 14,
            "#ffd0a0",
            3,
            60
        )
        do
            local k = 0
            while k < 3 and __LT(
                __LEN(G.parts),
                900
            ) do
                __CM(
                    G.parts,
                    "push",
                    {
                        x = o.x,
                        y = o.y - 16,
                        vx = __TS__Number(-o.face) * rand(_G, 20, 50),
                        vy = -rand(_G, 50, 90),
                        life = rand(_G, 0.4, 0.6),
                        col = o.kind == "goose" and "#6a7a8a" or (o.kind == "rabbit" and "#3a4a2a" or "#8a6a3a")
                    }
                )
                k = k + 1
            end
        end
    end
    if st == "crow" then
        do
            local k = 0
            while k < 8 and __LT(
                __LEN(G.parts),
                900
            ) do
                __CM(
                    G.parts,
                    "push",
                    {
                        x = __ADD(
                            o.x,
                            rand(_G, -6, 6)
                        ),
                        y = g.y - 8,
                        vx = rand(_G, -30, 30),
                        vy = rand(_G, -40, -5),
                        life = rand(_G, 0.7, 1.1),
                        col = __T(__MOD(k, 3)) and "#2a2420" or "#8a3a2e",
                        g = 50
                    }
                )
                k = k + 1
            end
        end
    end
    if st == "kneel" then
        do
            local k = 0
            while k < 3 and __LT(
                __LEN(G.parts),
                900
            ) do
                __CM(
                    G.parts,
                    "push",
                    {
                        x = o.x,
                        y = o.y - 44 * SC,
                        vx = rand(_G, 10, 50) * __TS__Number(-o.face),
                        vy = -rand(_G, 90, 130),
                        life = 0.7,
                        col = ({"#8a8e94", "#5a5e64", "#b0b4ba"})[k + 1]
                    }
                )
                k = k + 1
            end
        end
    end
    if __T(o.mut) then
        do
            local k = 0
            while k < 10 and __LT(
                __LEN(G.parts),
                900
            ) do
                __CM(
                    G.parts,
                    "push",
                    {
                        x = __ADD(
                            o.x,
                            rand(_G, -8, 8)
                        ),
                        y = o.y - rand(_G, 4, 30) * SC,
                        vx = rand(_G, -8, 8),
                        vy = -rand(_G, 30, 60),
                        life = rand(_G, 0.6, 1),
                        col = __T(__MOD(k, 2)) and "#b4ff8a" or "#8dff52",
                        g = -10
                    }
                )
                k = k + 1
            end
        end
        __CM(G.rings, "push", {
            x = o.x,
            y = o.y - 14,
            life = 0.4,
            max = 0.4,
            col = "#8dff52",
            rr = 24
        })
    end
end
function updDying(self, dt)
    for ____, g in __TS__Iterator(G.dying) do
        g.t = g.t + dt
        local t = g.t
        if g.st == "pop" and g.ev == 0 and __GE(t, 0.42) then
            g.ev = 1
            boomFx(
                _G,
                g.x,
                g.y - 16,
                28,
                "acid"
            )
            __CM(G.gfx, "push", {
                k = "gas",
                x = g.x,
                y = g.y - 10,
                life = 1.6,
                max = 1.6,
                r = 34
            })
            addDecal(
                _G,
                "z",
                __ADD(
                    g.x,
                    rand(_G, -10, 10)
                ),
                __ADD(g.y, 4),
                1
            )
            G.shake = math.max(G.shake, 0.25)
            do
                local k = 0
                while k < 6 and __LT(
                    __LEN(G.parts),
                    900
                ) do
                    __CM(
                        G.parts,
                        "push",
                        {
                            x = g.x,
                            y = g.y - 14,
                            vx = rand(_G, -80, 80),
                            vy = -rand(_G, 60, 140),
                            life = rand(_G, 0.5, 0.8),
                            col = ({"#5a4a3a", "#8a8e94", "#b0bc8a"})[__MOD(k, 3) + 1]
                        }
                    )
                    k = k + 1
                end
            end
        end
        if g.st == "zfall" and g.ev == 0 and __GE(t, 0.4) then
            g.ev = 1
            dust(
                _G,
                g.x - g.face * 8,
                g.y,
                14,
                "#5a5040"
            )
            if g.kind == "spitter" then
                boomFx(
                    _G,
                    g.x - g.face * 4,
                    g.y - 14,
                    14,
                    "acid"
                )
                __CM(
                    G.pools,
                    "push",
                    {
                        x = g.x,
                        y = __ADD(g.y, 2),
                        r = 16,
                        life = 1.6,
                        max = 1.6,
                        dmg = 0
                    }
                )
            end
        end
        if g.st == "zfall" and __GT(t, 0.75) and math.random() < dt * 14 and __LT(
            __LEN(G.parts),
            900
        ) then
            __CM(
                G.parts,
                "push",
                {
                    x = g.x - g.face * rand(_G, 0, 22) * SC,
                    y = g.y - rand(_G, 0, 6),
                    vx = rand(_G, -4, 4),
                    vy = -rand(_G, 14, 30),
                    life = 0.6,
                    col = "#3a5a2a",
                    g = 0
                }
            )
        end
        if g.st == "fall" and g.ev == 0 and __GE(t, 0.36) then
            g.ev = 1
            dust(_G, g.x - g.face * 10, g.y, 14)
        end
        if g.st == "kneel" and g.ev == 0 and __GE(t, 0.35) then
            g.ev = 1
            dust(_G, g.x, g.y, 18)
        end
        if g.st == "kneel" and g.ev == 1 and __GE(t, 0.85) then
            g.ev = 2
            dust(
                _G,
                __ADD(g.x, g.face * 20),
                g.y,
                36,
                "#5a5040"
            )
            G.shake = math.max(G.shake, 0.35)
            radialCrack(
                _G,
                __ADD(g.x, g.face * 16),
                g.y,
                4,
                20,
                "#8a7a62"
            )
        end
        if g.st == "crow" and g.ev == 0 and __GE(t, 0.5) then
            g.ev = 1
            dust(_G, g.x, g.gy, 12)
        end
        if g.st == "wreck" then
            if g.ev == 0 and __GE(t, 0.5) then
                g.ev = 1
                dust(
                    _G,
                    g.x,
                    g.y,
                    30,
                    "#3a3430"
                )
                G.shake = math.max(G.shake, 0.3)
            end
            if math.random() < dt * 10 then
                smoke(
                    _G,
                    __ADD(
                        g.x,
                        rand(_G, -14, 14)
                    ),
                    g.y - 16,
                    1,
                    "#2a2a2a"
                )
            end
            if __LT(t, 1.3) and math.random() < dt * 14 then
                fireParts(
                    _G,
                    __ADD(
                        g.x,
                        rand(_G, -14, 14)
                    ),
                    g.y - 14,
                    1,
                    20
                )
            end
        end
        if g.st == "boss" then
            if __LT(t, 1.3) and math.random() < dt * 9 then
                local bx = __ADD(
                    g.x,
                    rand(_G, -40, 40)
                )
                local by = g.y - rand(_G, 30, 130) * SC
                boomFx(
                    _G,
                    bx,
                    by,
                    rand(_G, 10, 18),
                    "acid"
                )
                burst(
                    _G,
                    bx,
                    by,
                    "#8ef04a",
                    6,
                    90
                )
                G.shake = math.max(G.shake, 0.5)
            end
            if __LT(t, 1.3) and math.random() < dt * 3 then
                G.flash = math.max(G.flash, 0.15)
            end
            if g.ev == 0 and __GE(t, 1.85) then
                g.ev = 1
                G.shake = 1
                dust(
                    _G,
                    g.x - g.face * 60,
                    g.y,
                    90,
                    "#4a4030"
                )
                radialCrack(
                    _G,
                    g.x - g.face * 60,
                    g.y,
                    10,
                    60,
                    "#8ef04a"
                )
                __CM(G.gfx, "push", {
                    k = "gas",
                    x = g.x - g.face * 40,
                    y = g.y - 20,
                    life = 2,
                    max = 2,
                    r = 70
                })
            end
        end
    end
    G.dying = __CM(
        G.dying,
        "filter",
        function(____, g) return __LT(g.t, g.dur) end
    )
end
function seg(self, col, w, x0, y0, x1, y1, a)
    ctx.globalAlpha = math.min(
        1,
        math.max(0, a)
    )
    ctx.strokeStyle = col
    ctx.lineWidth = w
    ctx:beginPath()
    ctx:moveTo(x0, y0)
    ctx:lineTo(x1, y1)
    ctx:stroke()
end
function finish(self)
    if __T(G.tut) then
        state = "result"
        TUTP = false
        ENDLESS = false
        local ____ja_381 = G.won
        if __T(____ja_381) then
            ____ja_381 = not __T(SAVE.tutDone)
        end
        local first = ____ja_381
        if __T(first) then
            SAVE.tutDone = 1
            SAVE.seeds = SAVE.seeds + 10
        end
        persist(_G)
        local ____G_won_382
        if __T(G.won) then
            ____G_won_382 = {
                title = "天亮了",
                tut = true,
                text = ("尸潮退回了沙暴里。老鬼拍了拍你的肩：“守备长，第七避难所交给你了。” 教学完成！" .. (__T(first) and "奖励 10 枚芯片。" or "")) .. "正式游戏里：营房最高合并到 3 级，3 阶兵会随机释放专属技能；每守住一夜可以挑选一项增益；芯片用来在避难所升级，通关获得的天赋点永久有效。还可以试试没有终点的无尽模式。"
            }
        else
            ____G_won_382 = {title = "壁垒被攻破了", tut = true, text = "老鬼把你从废墟里拽了出来：“没事，墙塌了还能再砌。再来一次！”"}
        end
        resultInfo = ____G_won_382
        show(_G, "result")
        return
    end
    if __T(G.endless) then
        state = "result"
        local w = G.wave - 1
        local dd = DF(_G)
        local earned = math.floor((math.floor(G.kills / 5) + w * 2) * dd.rew + 0.5)
        local tpg = math.floor(w / 10)
        SAVE.seeds = SAVE.seeds + earned
        stAdd(_G, "chips", earned)
        if __T(tpg) then
            local ____SAVE_384 = SAVE
            local ____jo_383 = SAVE.tp
            if not __T(____jo_383) then
                ____jo_383 = 0
            end
            ____SAVE_384.tp = ____jo_383 + tpg
        end
        if not __T(SAVE.endBest) then
            SAVE.endBest = {}
        end
        local best = __GT(
            w,
            endBest(_G, G.diff)
        )
        if __T(best) then
            SAVE.endBest[__IX(G.diff)] = w
        end
        SAVE.battle = NULL
        checkAch(_G)
        persist(_G)
        local ____temp_387 = ("无尽模式 · 撑过 " .. tostring(w)) .. " 波"
        local ____temp_386 = ((((tostring(dd.name) .. "难度，消灭敌人 ") .. tostring(G.kills)) .. " 个，回收芯片 ") .. tostring(earned)) .. " 枚"
        local ____tpg_385
        if __T(tpg) then
            ____tpg_385 = ("，获得天赋点 " .. tostring(tpg)) .. " 点"
        else
            ____tpg_385 = ""
        end
        resultInfo = {
            title = ____temp_387,
            endless = true,
            text = (____temp_386 .. ____tpg_385) .. ("。" .. (__T(best) and "刷新了最高纪录！" or ("最高纪录：" .. tostring(endBest(_G, G.diff))) .. " 波。")) .. "每撑过 10 波可得 1 个天赋点。",
            next = 1,
            nextLabel = "再来一局"
        }
        ENDLESS = false
        show(_G, "result")
        return
    end
    state = "result"
    local L = G.L
    local ML = maxLv(_G)
    local ____G_won_388
    if __T(G.won) then
        ____G_won_388 = __ADD(3, L)
    else
        ____G_won_388 = 0
    end
    local earned = math.floor(__ADD(
        math.floor(G.kills / 5),
        ____G_won_388
    ) * DF(_G).rew + 0.5)
    local ____ja_389 = G.won
    if __T(____ja_389) then
        ____ja_389 = __GE(L, ML)
    end
    local final = ____ja_389
    SAVE.seeds = SAVE.seeds + earned
    stAdd(_G, "chips", earned)
    if __T(G.won) and __GE(L, SAVE.maxL) and __LT(L, ML) then
        SAVE.maxL = __ADD(L, 1)
    end
    local ____final_391
    if __T(final) then
        local ____jo_390 = TP_REW[__IX(G.diff)]
        if not __T(____jo_390) then
            ____jo_390 = 2
        end
        ____final_391 = ____jo_390
    else
        ____final_391 = 0
    end
    local tpGain = ____final_391
    if __T(tpGain) then
        local ____SAVE_393 = SAVE
        local ____jo_392 = SAVE.tp
        if not __T(____jo_392) then
            ____jo_392 = 0
        end
        ____SAVE_393.tp = __ADD(____jo_392, tpGain)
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
                        local ____b_394
                        if __T(b) then
                            ____b_394 = {type = b.type, lvl = b.lvl}
                        else
                            ____b_394 = NULL
                        end
                        return ____b_394
                    end
                ) end
            ),
            bought = __TS__ObjectAssign({}, G.bought),
            tur = __CM(
                G.tur,
                "map",
                function(____, t)
                    local ____t_395
                    if __T(t) then
                        ____t_395 = {k = t.k, l = t.lvl}
                    else
                        ____t_395 = 0
                    end
                    return ____t_395
                end
            )
        }
    end
    SAVE.battle = NULL
    checkAch(_G)
    persist(_G)
    local ____temp_396
    if __T(G.won) and not __T(final) then
        ____temp_396 = __ADD(L, 1)
    else
        ____temp_396 = L
    end
    local next = ____temp_396
    local ____G_won_398
    if __T(G.won) then
        local ____final_397
        if __T(final) then
            ____final_397 = ("全部 " .. tostring(ML)) .. " 夜守住了！"
        else
            ____final_397 = ("第 " .. tostring(L)) .. " 夜守住了"
        end
        ____G_won_398 = ____final_397
    else
        ____G_won_398 = "壁垒被攻破了"
    end
    local ____final_404 = final
    local ____temp_401 = ((((("消灭敌人 " .. tostring(G.kills)) .. " 个，回收芯片 ") .. tostring(earned)) .. " 枚（共 ") .. tostring(SAVE.seeds)) .. " 枚）。"
    local ____final_400
    if __T(final) then
        ____final_400 = ((((((("你带着幸存者撑过了" .. tostring(DF(_G).name)) .. "难度的全部 ") .. tostring(ML)) .. " 夜，获得天赋点 ") .. tostring(tpGain)) .. " 点（共 ") .. tostring(SAVE.tp)) .. " 点，可在主菜单「天赋」中使用）。重新开始会清空本轮进度，从第 1 夜开始，天赋永久保留。"
    else
        local ____G_won_399
        if __T(G.won) then
            ____G_won_399 = ((tostring(campCount(_G)) .. " 座营房、") .. tostring(campTur(_G))) .. " 座炮塔原样保留到下一夜。"
        else
            ____G_won_399 = "营房和炮塔恢复到这一夜开始时的样子。去避难所升级后再来，重打前几夜也能攒芯片。"
        end
        ____final_400 = ____G_won_399
    end
    local ____temp_405 = ____temp_401 .. ____final_400
    local ____next_406 = next
    local ____final_403
    if __T(final) then
        ____final_403 = "重新开始"
    else
        local ____G_won_402
        if __T(G.won) then
            ____G_won_402 = ("开始第 " .. tostring(next)) .. " 夜"
        else
            ____G_won_402 = "再战一次"
        end
        ____final_403 = ____G_won_402
    end
    resultInfo = {
        title = ____G_won_398,
        final = ____final_404,
        text = ____temp_405,
        next = ____next_406,
        nextLabel = ____final_403
    }
    if __T(G.won) and not __T(final) then
        buffOpts = rollBuffs(_G)
        if __T(#buffOpts) then
            show(_G, "buff")
            return
        end
    end
    show(_G, "result")
end
function restartRun(self)
    SAVE.maxL = 1
    SAVE.camp = NULL
    SAVE.battle = NULL
    SAVE.buffs = {}
    persist(_G)
    pickL = 1
    startLevel(_G, 1)
end
function rollBuffs(self)
    local pool = __TS__ArrayFilter(
        BUFFS,
        function(____, b)
            local ____ja_408 = __LT(
                B(_G, b.id),
                b.max
            )
            if __T(____ja_408) then
                local ____jo_409 = not __T(b.req)
                if not __T(____jo_409) then
                    ____jo_409 = b:req()
                end
                ____ja_408 = ____jo_409
            end
            return ____ja_408
        end
    )
    local out = {}
    while #out < 3 and __T(#pool) do
        local i = __TRUNC(math.random() * #pool)
        out[#out + 1] = pool[i + 1]
        __TS__ArraySplice(pool, i, 1)
    end
    return out
end
function takeBuff(self, b)
    sfx(_G, "buff")
    if __T(ENDLESS) and __T(G) and __T(G.endless) then
        local ____EBUF_411 = EBUF
        local ____b_id_412 = b.id
        local ____jo_410 = EBUF[__IX(b.id)]
        if not __T(____jo_410) then
            ____jo_410 = 0
        end
        ____EBUF_411[____b_id_412] = __ADD(____jo_410, 1)
        toast(
            _G,
            ("获得增益：<b>" .. tostring(b.name)) .. "</b>"
        )
        hideAll(_G)
        state = "play"
        return
    end
    if not __T(SAVE.buffs) then
        SAVE.buffs = {}
    end
    SAVE.buffs[__IX(b.id)] = __ADD(
        B(_G, b.id),
        1
    )
    persist(_G)
    toast(
        _G,
        ("获得增益：<b>" .. tostring(b.name)) .. "</b>"
    )
    show(_G, "result")
end
function drawBuffUI(self)
    uDim(_G)
    local c = uCard(_G, 800, 380)
    local y = c.y + 40
    local ____uTitle_416 = uTitle
    local ____G_415 = _G
    local ____temp_414
    if __T(G) and __T(G.endless) then
        ____temp_414 = ("撑过了第 " .. tostring(G.wave - 1)) .. " 波"
    else
        local ____resultInfo_413
        if __T(resultInfo) then
            ____resultInfo_413 = resultInfo.title
        else
            ____resultInfo_413 = "守住了"
        end
        ____temp_414 = ____resultInfo_413
    end
    ____uTitle_416(____G_415, ____temp_414, c, y)
    y = y + 32
    uText(
        _G,
        __T(G) and __T(G.endless) and "选择一项增益，本局无尽模式内一直生效" or "选择一项增益，本轮之后的每一夜都生效",
        c.x + c.w / 2,
        y,
        UC.muted,
        15,
        "center"
    )
    y = y + 26
    local cw = 230
    local ch = 230
    local gap = 20
    local x0 = c.x + c.w / 2 - (cw * 3 + gap * 2) / 2
    local tt = PF_now() / 1000
    __TS__ArrayForEach(
        buffOpts,
        function(____, b, i)
            local x = x0 + i * (cw + gap)
            local n = B(_G, b.id)
            uFrame(
                _G,
                x,
                y,
                cw,
                ch,
                UC.dark,
                b.col,
                2
            )
            uRect(
                _G,
                b.col,
                x + 2,
                y + 2,
                cw - 4,
                4
            )
            local cx = x + cw / 2
            local cy = y + 58
            local pl = 0.5 + 0.5 * math.sin(tt * 3 + i)
            do
                local r = 26
                while r > 16 do
                    ctx.globalAlpha = 0.06 + 0.04 * pl
                    ctx.fillStyle = b.col
                    ctx:beginPath()
                    ctx:moveTo(cx, cy - r)
                    ctx:lineTo(cx + r, cy)
                    ctx:lineTo(cx, cy + r)
                    ctx:lineTo(cx - r, cy)
                    ctx:closePath()
                    __CM(ctx, "fill")
                    r = r - 3
                end
            end
            ctx.globalAlpha = 1
            ctx.fillStyle = "#05080a"
            ctx:beginPath()
            ctx:moveTo(cx, cy - 17)
            ctx:lineTo(cx + 17, cy)
            ctx:lineTo(cx, cy + 17)
            ctx:lineTo(cx - 17, cy)
            ctx:closePath()
            __CM(ctx, "fill")
            ctx.fillStyle = b.col
            ctx:beginPath()
            ctx:moveTo(cx, cy - 14)
            ctx:lineTo(cx + 14, cy)
            ctx:lineTo(cx, cy + 14)
            ctx:lineTo(cx - 14, cy)
            ctx:closePath()
            __CM(ctx, "fill")
            ctx.fillStyle = "rgba(255,255,255,.35)"
            ctx:beginPath()
            ctx:moveTo(cx, cy - 14)
            ctx:lineTo(cx + 14, cy)
            ctx:lineTo(cx, cy)
            ctx:closePath()
            __CM(ctx, "fill")
            uText(
                _G,
                __CM(b.name, "charAt", 0),
                cx,
                cy + 1,
                "#05080a",
                16,
                "center"
            )
            uText(
                _G,
                b.name,
                cx,
                y + 102,
                b.col,
                20,
                "center"
            )
            uPara(
                _G,
                b.desc,
                x + 16,
                y + 122,
                cw - 32,
                UC.ink,
                14,
                20,
                "center"
            )
            do
                local k = 0
                while __LT(k, b.max) do
                    local px = cx - (b.max * 12 - 4) / 2 + k * 12
                    uRect(
                        _G,
                        UC.edge,
                        px,
                        y + 176,
                        8,
                        8
                    )
                    local ____uRect_419 = uRect
                    local ____G_418 = _G
                    local ____temp_417
                    if __LT(k, n) then
                        ____temp_417 = b.col
                    else
                        ____temp_417 = k == n and "#ffffff" or UC.inner
                    end
                    ____uRect_419(
                        ____G_418,
                        ____temp_417,
                        px + 1,
                        y + 177,
                        6,
                        6
                    )
                    k = k + 1
                end
            end
            local ____uText_422 = uText
            local ____G_421 = _G
            local ____n_420
            if __T(n) then
                ____n_420 = ((("已有 " .. tostring(n)) .. " 层 → ") .. tostring(__ADD(n, 1))) .. " 层"
            else
                ____n_420 = "新增益"
            end
            ____uText_422(
                ____G_421,
                ____n_420,
                cx,
                y + 198,
                UC.muted,
                12,
                "center"
            )
            uHit(
                _G,
                __ADD("buff", i),
                x,
                y,
                cw,
                ch,
                function() return takeBuff(_G, b) end
            )
        end
    )
    y = y + (ch + 18)
    uText(
        _G,
        "点击卡片选择",
        c.x + c.w / 2,
        y,
        UC.dim,
        13,
        "center"
    )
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
    GUI.pcw = 0
    GUI.pch = 0
end
function goMenu(self)
    state = "menu"
    ENDLESS = false
    TUTP = false
    G = NULL
    drag = NULL
    show(_G, "menu")
end
function newGame(self)
    local k = DEF(_G)
    for ____, f in ipairs({
        "ach",
        "seen",
        "st",
        "opt",
        "tp",
        "gtal",
        "endBest"
    }) do
        k[f] = SAVE[f]
    end
    SAVE = k
    persist(_G)
    pickL = 1
end
function toast(self, html)
    local ____GUI_toastQ_423 = GUI.toastQ
    ____GUI_toastQ_423[#____GUI_toastQ_423 + 1] = html
end
function ask(self, title, msg, yes, fn)
    local ____title_425 = title
    local ____msg_426 = msg
    local ____jo_424 = yes
    if not __T(____jo_424) then
        ____jo_424 = "确定"
    end
    GUI.ask = {title = ____title_425, msg = ____msg_426, yes = ____jo_424, fn = fn}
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
            local ____uText_430 = uText
            local ____G_428 = _G
            local ____l_429 = l
            local ____temp_427
            if align == "center" then
                ____temp_427 = __ADD(x, maxW / 2)
            else
                ____temp_427 = x
            end
            return ____uText_430(
                ____G_428,
                ____l_429,
                ____temp_427,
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
    local ____GUI_hits_433 = GUI.hits
    local ____temp_432 = {
        key = key,
        x = x,
        y = y,
        w = w,
        h = h,
        fn = fn
    }
    local ____jo_431 = o
    if not __T(____jo_431) then
        ____jo_431 = {}
    end
    ____GUI_hits_433[#____GUI_hits_433 + 1] = __TS__ObjectAssign(____temp_432, ____jo_431)
end
function uPressed(self, key)
    local ____ja_434 = GUI.press
    if __T(____ja_434) then
        ____ja_434 = GUI.press.key == key
    end
    local ____ja_435 = ____ja_434
    if __T(____ja_435) then
        ____ja_435 = not __T(GUI.press.moved)
    end
    return ____ja_435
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
    local ____ja_436 = uPressed(_G, key)
    if __T(____ja_436) then
        ____ja_436 = not __T(disabled)
    end
    local pr = ____ja_436
    local dy = __T(pr) and 3 or 0
    ctx.globalAlpha = __T(disabled) and 0.45 or 1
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
    local ____uRect_439 = uRect
    local ____G_438 = _G
    local ____jo_437 = BTNC[cls]
    if not __T(____jo_437) then
        ____jo_437 = UC.gold
    end
    ____uRect_439(
        ____G_438,
        ____jo_437,
        __ADD(x, 3),
        __ADD(
            __ADD(y, 3),
            dy
        ),
        w - 6,
        h - 6
    )
    local ____uText_442 = uText
    local ____array_441 = __TS__SparseArrayNew(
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
    local ____temp_440
    if cls == "ghost" then
        ____temp_440 = UC.ink
    else
        ____temp_440 = "#0b0e12"
    end
    __TS__SparseArrayPush(____array_441, ____temp_440, size, "center")
    ____uText_442(__TS__SparseArraySpread(____array_441))
    ctx.globalAlpha = 1
    if not __T(disabled) and __T(fn) then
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
    ctx.globalAlpha = __T(disabled) and 0.35 or 1
    local ____uFrame_445 = uFrame
    local ____array_444 = __TS__SparseArrayNew(
        _G,
        x,
        y,
        w,
        h
    )
    local ____on_443
    if __T(on) then
        ____on_443 = onCol
    else
        ____on_443 = UC.dark
    end
    __TS__SparseArrayPush(____array_444, ____on_443)
    ____uFrame_445(__TS__SparseArraySpread(____array_444))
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
    if not __T(disabled) and __T(fn) then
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
    local ____jo_446 = GUI.ncw
    if not __T(____jo_446) then
        ____jo_446 = 0
    end
    GUI.ncw = math.max(____jo_446, w)
    local ____jo_447 = GUI.nch
    if not __T(____jo_447) then
        ____jo_447 = 0
    end
    GUI.nch = math.max(
        ____jo_447,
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
    local ____fitDraw_450 = fitDraw
    local ____array_449 = __TS__SparseArrayNew(
        _G,
        ctx,
        img,
        __ADD(x, 4),
        __ADD(y, 3),
        w - 8,
        h - 6
    )
    local ____jo_448 = maxK
    if not __T(____jo_448) then
        ____jo_448 = 2
    end
    __TS__SparseArrayPush(____array_449, ____jo_448)
    ____fitDraw_450(__TS__SparseArraySpread(____array_449))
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
    local ch = __T(pr) and 470 or 420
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
    if __T(pr) then
        local bt = SAVE.battle
        local ____uBtn_453 = uBtn
        local ____G_452 = _G
        local ____bt_451
        if __T(bt) then
            ____bt_451 = ("继续战斗 · 第 " .. tostring(bt.L)) .. " 夜"
        else
            ____bt_451 = ("继续征程 · 最远第 " .. tostring(SAVE.maxL)) .. " 夜"
        end
        ____uBtn_453(
            ____G_452,
            "mResume",
            ____bt_451,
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
            if __T(hasProg(_G)) then
                ask(
                    _G,
                    "开始新游戏",
                    "开始新游戏会把一切重置：营房、炮塔、芯片、避难所升级、已解锁的夜晚和未完成的战斗都会清空（成就、图鉴、天赋和存档槽里的存档保留）。",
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
    uBtn(
        _G,
        "mEndless",
        "无尽模式",
        bx,
        y,
        215,
        44,
        function() return show(_G, "endsel") end,
        "cy",
        20
    )
    uBtn(
        _G,
        "mTut",
        __T(SAVE.tutDone) and "新手教学" or "新手教学（推荐）",
        bx + 225,
        y,
        215,
        44,
        startTutorial,
        "cy",
        20
    )
    y = y + 50
    local ____SAVE_tp_454
    if __T(SAVE.tp) then
        ____SAVE_tp_454 = __ADD("（", SAVE.tp) .. " 点）"
    else
        ____SAVE_tp_454 = ""
    end
    local grid = {
        {
            "mGtal",
            "天赋" .. ____SAVE_tp_454,
            "alt",
            function()
                backTo = "menu"
                show(_G, "gtal")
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
            function()
                setFrom = "menu"
                show(_G, "settings")
            end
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
                y + math.floor(i / 2) * 42,
                bw,
                36,
                fn,
                cl,
                17
            )
        end
    )
    y = y + 134
    local done = #__TS__ArrayFilter(
        ACH,
        function(____, a) return SAVE.ach[a.id] end
    )
    local ____uText_458 = uText
    local ____G_457 = _G
    local ____SAVE_seeds_456 = SAVE.seeds
    local ____jo_455 = SAVE.tp
    if not __T(____jo_455) then
        ____jo_455 = 0
    end
    ____uText_458(
        ____G_457,
        ((((((((("芯片 " .. tostring(____SAVE_seeds_456)) .. " 枚　·　天赋点 ") .. tostring(____jo_455)) .. "　·　成就 ") .. tostring(done)) .. "/") .. tostring(#ACH)) .. "　·　最远第 ") .. tostring(SAVE.maxL)) .. " 夜",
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
    local ML = maxLv(_G, SAVE.diff)
    pickL = clamp(
        _G,
        pickL,
        1,
        math.min(SAVE.maxL, ML)
    )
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
            local ____uRect_461 = uRect
            local ____G_460 = _G
            local ____on_459
            if __T(on) then
                ____on_459 = d.col
            else
                ____on_459 = UC.dark
            end
            ____uRect_461(
                ____G_460,
                ____on_459,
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
                __T(on) and "#0b0e12" or d.col,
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
    local lg = __GT(ML, 12) and 4 or 6
    local lw = math.min(
        40,
        math.floor((c.w - 60) / ML) - lg
    )
    local lx0 = c.x + c.w / 2 - (lw * ML + lg * (ML - 1)) / 2
    do
        local i0 = 1
        while __LE(i0, ML) do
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
    local total = waveTotal(_G, L, dd)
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
    if L >= 3 then
        kinds[#kinds + 1] = "miner"
    end
    if L >= 4 then
        kinds[#kinds + 1] = "hazmat"
    end
    if L >= 6 then
        kinds[#kinds + 1] = "toxic"
    end
    if L >= 7 then
        kinds[#kinds + 1] = "brute"
    end
    for ____, t in __TS__Iterator(bossOf(_G, L, SAVE.diff)) do
        if not __T(__TS__ArrayIncludes(kinds, t)) then
            kinds[#kinds + 1] = t
        end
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
    local cg = n > 9 and 5 or 8
    local cw = math.min(
        66,
        math.floor((640 - 20) / n) - cg
    )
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
                (t == "king" or t == "ogre") and 1 or 2
            )
            local ____uText_464 = uText
            local ____G_463 = _G
            local ____SAVE_seen_t_462
            if __T(SAVE.seen[t]) then
                ____SAVE_seen_t_462 = ENEMY[t].name
            else
                ____SAVE_seen_t_462 = "？？？"
            end
            ____uText_464(
                ____G_463,
                ____SAVE_seen_t_462,
                x + cw / 2,
                y + 118,
                UC.muted,
                12,
                "center"
            )
        end
    )
    local ____uPara_467 = uPara
    local ____G_466 = _G
    local ____isBossL_result_465
    if __T(isBossL(_G, L, SAVE.diff)) then
        ____isBossL_result_465 = bossLine(_G, L, SAVE.diff)
    else
        ____isBossL_result_465 = BANTER[clamp(_G, L, 1, #BANTER)]
    end
    ____uPara_467(
        ____G_466,
        ____isBossL_result_465,
        bxx + 16,
        y + 132,
        bw - 32,
        UC.muted,
        14,
        20,
        "center"
    )
    if __T(isBossL(_G, L, SAVE.diff)) then
        uText(
            _G,
            ("警告：" .. bossNames(_G, L, SAVE.diff)) .. "将在今夜出现！",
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
    local ____uText_471 = uText
    local ____G_470 = _G
    local ____temp_469 = ("芯片：" .. tostring(SAVE.seeds)) .. " 枚"
    local ____temp_468
    if __T(n2) or __T(nt) then
        ____temp_468 = ((("　·　已保留营房 " .. tostring(n2)) .. " 座、炮塔 ") .. tostring(nt)) .. " 座"
    else
        ____temp_468 = ""
    end
    ____uText_471(
        ____G_470,
        ____temp_469 .. ____temp_468,
        c.x + c.w / 2,
        y + 58,
        UC.muted,
        14,
        "center"
    )
end
function drawGtalUI(self)
    uDim(_G)
    local c = uCard(_G, 980, 520)
    local y = c.y + 34
    uTitle(_G, "天赋", c, y)
    y = y + 30
    local ____uText_477 = uText
    local ____G_476 = _G
    local ____jo_475 = SAVE.tp
    if not __T(____jo_475) then
        ____jo_475 = 0
    end
    ____uText_477(
        ____G_476,
        ((((((((("天赋点：" .. tostring(____jo_475)) .. "　·　每次通关获得（简单 ") .. tostring(TP_REW.easy)) .. " · 普通 ") .. tostring(TP_REW.normal)) .. " · 困难 ") .. tostring(TP_REW.hard)) .. " · 噩梦 ") .. tostring(TP_REW.hell)) .. "），永久有效，重新开始也会保留",
        c.x + c.w / 2,
        y,
        UC.muted,
        14,
        "center"
    )
    y = y + 24
    local cols = 4
    local gap = 8
    local vx = c.x + 22
    local vw = c.w - 44
    local gw = (vw - gap * (cols - 1)) / cols
    local gh = 84
    __TS__ArrayForEach(
        GTAL,
        function(____, t, i)
            local x = vx + __MOD(i, cols) * (gw + gap)
            local yy = y + math.floor(i / cols) * (gh + gap)
            local r = GT(_G, t.id)
            local max = __GE(r, t.max)
            local ____ja_478 = not __T(max)
            if __T(____ja_478) then
                local ____jo_479 = SAVE.tp
                if not __T(____jo_479) then
                    ____jo_479 = 0
                end
                ____ja_478 = ____jo_479 >= 1
            end
            local can = ____ja_478
            ctx.globalAlpha = (__T(can) or __T(max)) and 1 or 0.6
            local ____uFrame_483 = uFrame
            local ____G_481 = _G
            local ____UC_dark_482 = UC.dark
            local ____max_480
            if __T(max) then
                ____max_480 = UC.leaf
            else
                ____max_480 = UC.edge
            end
            ____uFrame_483(
                ____G_481,
                x,
                yy,
                gw,
                gh,
                ____UC_dark_482,
                ____max_480
            )
            uText(
                _G,
                t.name,
                x + 10,
                yy + 16,
                UC.cyan,
                16
            )
            uText(
                _G,
                t.desc,
                x + 10,
                yy + 38,
                UC.muted,
                12
            )
            uRect(
                _G,
                UC.edge,
                x + 10,
                yy + 52,
                gw - 20,
                6
            )
            uRect(
                _G,
                UC.leaf,
                x + 11,
                yy + 53,
                (gw - 22) * r / t.max,
                4
            )
            local ____uText_486 = uText
            local ____array_485 = __TS__SparseArrayNew(
                _G,
                __T(max) and "已满级" or ((tostring(r) .. "/") .. tostring(t.max)) .. "　升级需 1 点",
                x + 10,
                yy + 70
            )
            local ____max_484
            if __T(max) then
                ____max_484 = UC.leaf
            else
                ____max_484 = UC.ink
            end
            __TS__SparseArrayPush(____array_485, ____max_484, 13)
            ____uText_486(__TS__SparseArraySpread(____array_485))
            ctx.globalAlpha = 1
            uHit(
                _G,
                "gt" .. t.id,
                x,
                yy,
                gw,
                gh,
                function()
                    if not __T(can) then
                        return
                    end
                    local ____SAVE_488 = SAVE
                    local ____jo_487 = SAVE.tp
                    if not __T(____jo_487) then
                        ____jo_487 = 0
                    end
                    ____SAVE_488.tp = ____jo_487 - 1
                    if not __T(SAVE.gtal) then
                        SAVE.gtal = {}
                    end
                    SAVE.gtal[t.id] = __ADD(r, 1)
                    persist(_G)
                    sfx(_G, "upgrade")
                end
            )
        end
    )
    uBtn(
        _G,
        "bGtBack",
        "返回",
        c.x + c.w / 2 - 60,
        __ADD(c.y, c.h) - 54,
        120,
        40,
        function() return show(_G, backTo) end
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
            if __T(__TS__ArraySome(
                TAL,
                function(____, t)
                    local ____ja_489 = t.cat == id
                    if __T(____ja_489) then
                        ____ja_489 = canBuy(_G, t)
                    end
                    return ____ja_489
                end
            )) then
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
                    local ____jo_490 = not __T(t.req)
                    if not __T(____jo_490) then
                        ____jo_490 = __GT(
                            T(_G, t.req),
                            0
                        )
                    end
                    local reqOk = ____jo_490
                    local ____ja_491 = not __T(max)
                    if __T(____ja_491) then
                        ____ja_491 = reqOk
                    end
                    local ____ja_492 = ____ja_491
                    if __T(____ja_492) then
                        ____ja_492 = SAVE.seeds >= cost
                    end
                    local can = ____ja_492
                    ctx.globalAlpha = (__T(can) or __T(max)) and 1 or 0.55
                    local ____uFrame_495 = uFrame
                    local ____array_494 = __TS__SparseArrayNew(
                        _G,
                        x,
                        yy,
                        gw,
                        hh,
                        UC.dark
                    )
                    local ____max_493
                    if __T(max) then
                        ____max_493 = UC.leaf
                    else
                        ____max_493 = UC.edge
                    end
                    __TS__SparseArrayPush(____array_494, ____max_493)
                    ____uFrame_495(__TS__SparseArraySpread(____array_494))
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
                    local ____uText_498 = uText
                    local ____array_497 = __TS__SparseArrayNew(
                        _G,
                        __T(max) and "已满级" or (not __T(reqOk) and "需先解锁盾兵营" or (((tostring(cost) .. " 芯片　") .. tostring(r)) .. "/") .. tostring(t.max)),
                        x + 10,
                        __ADD(
                            __ADD(yy, 40),
                            lh
                        )
                    )
                    local ____max_496
                    if __T(max) then
                        ____max_496 = UC.leaf
                    else
                        ____max_496 = UC.ink
                    end
                    __TS__SparseArrayPush(____array_497, ____max_496, 13)
                    ____uText_498(__TS__SparseArraySpread(____array_497))
                    ctx.globalAlpha = 1
                    uHit(
                        _G,
                        "tal" .. t.id,
                        x,
                        yy,
                        gw,
                        hh,
                        function()
                            if not __T(can) then
                                return
                            end
                            SAVE.seeds = SAVE.seeds - cost
                            SAVE.tal[t.id] = __ADD(r, 1)
                            persist(_G)
                            checkAch(_G)
                            sfx(_G, "upgrade")
                        end,
                        {scroll = true}
                    )
                end
            )
            local ____list_length_499
            if __T(#list) then
                ____list_length_499 = yy - y0 + rowH[#rowH]
            else
                ____list_length_499 = 0
            end
            return ____list_length_499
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
function drawEndSelUI(self)
    uDim(_G)
    local c = uCard(_G, 660, 380)
    local y = c.y + 34
    uTitle(_G, "无尽模式", c, y)
    y = y + 30
    uText(
        _G,
        "从空营地开始，一波接一波守下去，没有终点。",
        c.x + c.w / 2,
        y,
        UC.muted,
        14,
        "center"
    )
    y = y + 24
    local ed = endDiff(_G)
    local dw = 110
    local dg = 10
    local dx0 = c.x + c.w / 2 - (dw * 4 + dg * 3) / 2
    __TS__ArrayForEach(
        DK,
        function(____, k, i)
            local d = DIFF[k]
            local on = k == ed
            local x = dx0 + i * (dw + dg)
            uRect(
                _G,
                d.col,
                x,
                y,
                dw,
                40
            )
            local ____uRect_502 = uRect
            local ____G_501 = _G
            local ____on_500
            if __T(on) then
                ____on_500 = d.col
            else
                ____on_500 = UC.dark
            end
            ____uRect_502(
                ____G_501,
                ____on_500,
                x + 2,
                y + 2,
                dw - 4,
                36
            )
            uText(
                _G,
                d.name,
                x + dw / 2,
                y + 15,
                __T(on) and "#0b0e12" or d.col,
                16,
                "center"
            )
            uText(
                _G,
                ("最高 " .. tostring(endBest(_G, k))) .. " 波",
                x + dw / 2,
                y + 31,
                __T(on) and "#0b0e12" or UC.muted,
                11,
                "center"
            )
            uHit(
                _G,
                "ed" .. k,
                x,
                y,
                dw,
                40,
                function()
                    SAVE.endDiff = k
                    persist(_G)
                end
            )
        end
    )
    y = y + 52
    local d = DIFF[__IX(ed)]
    uFrame(
        _G,
        c.x + 40,
        y,
        c.w - 80,
        150,
        UC.dark
    )
    uPara(
        _G,
        __CM(
            __CM(
                __CM(d.desc, "split", "。"),
                "slice",
                1
            ),
            "join",
            "。"
        ),
        c.x + 56,
        y + 12,
        c.w - 112,
        UC.ink,
        14,
        20,
        "center"
    )
    uPara(
        _G,
        "每 5 波出现 Boss，越往后越多；每撑过 3 波挑选一项本局增益。避难所升级和天赋生效，战役的营房、炮塔和增益不带入。失守后按撑过的波数结算芯片，每 10 波另得 1 个天赋点。",
        c.x + 56,
        y + 62,
        c.w - 112,
        UC.muted,
        13,
        19,
        "center"
    )
    y = y + 166
    local b1 = 200
    local b2 = 140
    local gap = 12
    local tx = c.x + c.w / 2 - (b1 + b2 + gap) / 2
    uBtn(
        _G,
        "esGo",
        "开始 · " .. tostring(d.name),
        tx,
        y,
        b1,
        40,
        startEndless
    )
    uBtn(
        _G,
        "esBack",
        "返回",
        tx + b1 + gap,
        y,
        b2,
        40,
        function() return show(_G, "menu") end,
        "ghost"
    )
end
function drawResultUI(self)
    uDim(_G)
    local ____jo_503 = resultInfo
    if not __T(____jo_503) then
        ____jo_503 = {title = "", text = "", next = 1, nextLabel = "再战一次"}
    end
    local R = ____jo_503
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
    if __T(R.tut) then
        local b1 = 170
        local b3 = 120
        local gap = 10
        local tx = c.x + c.w / 2 - (b1 + b3 + gap) / 2
        uBtn(
            _G,
            "rNext",
            __T(G) and __T(G.won) and "开始游戏" or "重新教学",
            tx,
            y,
            b1,
            40,
            function()
                if __T(G) and __T(G.won) then
                    G = NULL
                    state = "menu"
                    pickL = SAVE.maxL
                    show(_G, "select")
                else
                    startTutorial(_G)
                end
            end
        )
        uBtn(
            _G,
            "rHome",
            "主菜单",
            tx + b1 + gap,
            y,
            b3,
            40,
            goMenu,
            "ghost"
        )
        return
    end
    if __T(R.endless) then
        local b1 = 170
        local b3 = 120
        local gap = 10
        local tx = c.x + c.w / 2 - (b1 + b3 + gap) / 2
        uBtn(
            _G,
            "rNext",
            "再来一局",
            tx,
            y,
            b1,
            40,
            startEndless
        )
        uBtn(
            _G,
            "rHome",
            "主菜单",
            tx + b1 + gap,
            y,
            b3,
            40,
            goMenu,
            "ghost"
        )
        return
    end
    if __T(R.final) then
        local b1 = 170
        local b3 = 120
        local gap = 10
        local tx = c.x + c.w / 2 - (b1 + b3 + gap) / 2
        uBtn(
            _G,
            "rNext",
            "重新开始",
            tx,
            y,
            b1,
            40,
            restartRun
        )
        uBtn(
            _G,
            "rHome",
            "主菜单",
            tx + b1 + gap,
            y,
            b3,
            40,
            goMenu,
            "ghost"
        )
        return
    end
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
                local ____jo_504 = DEV_CODEX_ALL
                if not __T(____jo_504) then
                    ____jo_504 = unlocked(_G, t)
                end
                local ok = ____jo_504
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
                local ____ok_505
                if __T(ok) then
                    ____ok_505 = u.cn
                else
                    ____ok_505 = "？？？"
                end
                local ____ok_506
                if __T(ok) then
                    ____ok_506 = u.desc
                else
                    ____ok_506 = "在避难所升级「建筑」中解锁。"
                end
                local ____ok_507
                if __T(ok) then
                    ____ok_507 = ((((("1/2/3 级 生命 " .. st3(_G, u.hp)) .. " · 攻击 ") .. st3(_G, u.dmg)) .. " · 移速 ") .. spdTag(_G, u.spd)) .. (__T(u.ranged) and " · 远程" or "")
                else
                    ____ok_507 = ""
                end
                return {
                    name = ____ok_505,
                    desc = ____ok_506,
                    stats = ____ok_507,
                    lock = not __T(ok),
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
                local ____jo_508 = DEV_CODEX_ALL
                if not __T(____jo_508) then
                    ____jo_508 = not not __T(SAVE.seen[t])
                end
                local ok = ____jo_508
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
                local ____ok_509
                if __T(ok) then
                    ____ok_509 = e.name
                else
                    ____ok_509 = "？？？"
                end
                local ____ok_510
                if __T(ok) then
                    ____ok_510 = e.desc
                else
                    ____ok_510 = "尚未遭遇。"
                end
                local ____ok_511
                if __T(ok) then
                    ____ok_511 = ((((("生命 " .. tostring(e.hp)) .. " · 攻击 ") .. tostring(e.dmg)) .. " · 移速 ") .. spdTag(_G, e.spd)) .. (__T(e.fly) and " · 飞行" or "")
                else
                    ____ok_511 = ""
                end
                return {
                    name = ____ok_509,
                    desc = ____ok_510,
                    stats = ____ok_511,
                    lock = not __T(ok),
                    flip = true,
                    seq = seq,
                    ax = SP.ax,
                    ay = SP.ay,
                    k = (t == "king" or t == "ogre") and 0.45 or ((t == "beetle" or t == "brute" or t == "toxic") and 1.05 or 1.3),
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
    local ____jo_512 = e.k
    if not __T(____jo_512) then
        ____jo_512 = 1
    end
    local ek = ____jo_512
    local ____jo_513 = e.ax
    if not __T(____jo_513) then
        ____jo_513 = 0
    end
    local eax = ____jo_513
    local ____jo_514 = e.ay
    if not __T(____jo_514) then
        ____jo_514 = 0
    end
    local eay = ____jo_514
    local ____jo_515 = img.r
    if not __T(____jo_515) then
        ____jo_515 = 1
    end
    local rr = ____jo_515
    local iw = img.width * ek / rr
    local ih = img.height * ek / rr
    local X = __ADD(cx, 68) - eax * ek
    local ____jo_516 = e.fy
    if not __T(____jo_516) then
        ____jo_516 = 0
    end
    local Y = __ADD(
        __ADD(cy, 86),
        ____jo_516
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
        local ____MOD_result_518 = __MOD(
            fi,
            __LEN(e.seq)
        )
        local ____jo_517 = e.tl
        if not __T(____jo_517) then
            ____jo_517 = 6
        end
        local lv = math.floor(____MOD_result_518 / ____jo_517) + 1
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
    local ____uText_521 = uText
    local ____array_520 = __TS__SparseArrayNew(
        _G,
        e.name,
        __ADD(x, 10),
        yy
    )
    local ____e_lock_519
    if __T(e.lock) then
        ____e_lock_519 = UC.dim
    else
        ____e_lock_519 = UC.cyan
    end
    __TS__SparseArrayPush(____array_520, ____e_lock_519, 20)
    ____uText_521(__TS__SparseArraySpread(____array_520))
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
        local ____uPara_524 = uPara
        local ____array_523 = __TS__SparseArrayNew(
            _G,
            e.stats,
            __ADD(x, 10),
            __ADD(yy, 3),
            w - 28
        )
        local ____e_lock_522
        if __T(e.lock) then
            ____e_lock_522 = UC.dim
        else
            ____e_lock_522 = UC.gold
        end
        __TS__SparseArrayPush(____array_523, ____e_lock_522, 15, 21)
        ____uPara_524(__TS__SparseArraySpread(____array_523))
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
            local ____jo_525 = DEV_CODEX_ALL
            if not __T(____jo_525) then
                ____jo_525 = SAVE.seen[t]
            end
            return ____jo_525
        end
    )
    local un = #__TS__ArrayFilter(
        TYPES,
        function(____, t)
            local ____jo_526 = DEV_CODEX_ALL
            if not __T(____jo_526) then
                ____jo_526 = unlocked(_G, t)
            end
            return ____jo_526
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
                local ____e_stats_527
                if __T(e.stats) then
                    ____e_stats_527 = __LEN(uWrap(_G, e.stats, 15, gw - 28))
                else
                    ____e_stats_527 = 0
                end
                local s2 = ____e_stats_527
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
                    local ____uFrame_531 = uFrame
                    local ____G_529 = _G
                    local ____UC_dark_530 = UC.dark
                    local ____ok_528
                    if __T(ok) then
                        ____ok_528 = UC.leaf
                    else
                        ____ok_528 = UC.edge
                    end
                    ____uFrame_531(
                        ____G_529,
                        x,
                        yy,
                        gw,
                        rh,
                        ____UC_dark_530,
                        ____ok_528
                    )
                    local ____uFrame_534 = uFrame
                    local ____array_533 = __TS__SparseArrayNew(
                        _G,
                        x + 10,
                        __ADD(yy, 14),
                        30,
                        30
                    )
                    local ____ok_532
                    if __T(ok) then
                        ____ok_532 = UC.leaf
                    else
                        ____ok_532 = "#262d34"
                    end
                    __TS__SparseArrayPush(____array_533, ____ok_532)
                    ____uFrame_534(__TS__SparseArraySpread(____array_533))
                    uText(
                        _G,
                        __T(ok) and "✓" or "?",
                        x + 25,
                        __ADD(yy, 29),
                        __T(ok) and "#0b0e12" or UC.dim,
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
                    local ____uRect_537 = uRect
                    local ____G_536 = _G
                    local ____ok_535
                    if __T(ok) then
                        ____ok_535 = UC.leaf
                    else
                        ____ok_535 = UC.cyan
                    end
                    ____uRect_537(
                        ____G_536,
                        ____ok_535,
                        x + 51,
                        __ADD(yy, 45),
                        (bw - 2) * v / a.goal,
                        6
                    )
                    uText(
                        _G,
                        __T(ok) and "已领取" or (tostring(v) .. "/") .. tostring(a.goal),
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
    local c = uCard(_G, 460, setFrom == "pause" and 352 or 404)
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
        "背景音乐",
        "oBgm",
        SAVE.opt.bgm ~= false and "开" or "关",
        function()
            SAVE.opt.bgm = SAVE.opt.bgm == false
            persist(_G)
        end
    )
    row(
        _G,
        "音效",
        "oSfx",
        SAVE.opt.sfx ~= false and "开" or "关",
        function()
            SAVE.opt.sfx = SAVE.opt.sfx == false
            persist(_G)
        end
    )
    row(
        _G,
        "屏幕震动",
        "oShake",
        __T(SAVE.opt.shake) and "开" or "关",
        function()
            SAVE.opt.shake = not __T(SAVE.opt.shake)
            persist(_G)
        end
    )
    row(
        _G,
        "开局默认两倍速",
        "oFast",
        __T(SAVE.opt.fast) and "开" or "关",
        function()
            SAVE.opt.fast = not __T(SAVE.opt.fast)
            persist(_G)
        end
    )
    if setFrom ~= "pause" then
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
    end
    uBtn(
        _G,
        "bSetBack",
        "返回",
        c.x + c.w / 2 - 60,
        y + 6,
        120,
        40,
        function()
            show(_G, setFrom == "pause" and "pause" or "menu")
            setFrom = "menu"
        end
    )
end
function drawPauseUI(self)
    local ____jo_538 = G.endless
    if not __T(____jo_538) then
        ____jo_538 = G.tut
    end
    local spec = ____jo_538
    uDim(_G)
    local c = uCard(
        _G,
        360,
        __T(spec) and 306 or 398
    )
    local y = c.y + 34
    uTitle(_G, "暂停", c, y)
    y = y + 28
    local ____uText_542 = uText
    local ____G_541 = _G
    local ____G_tut_540
    if __T(G.tut) then
        ____G_tut_540 = "新手教学"
    else
        local ____G_endless_539
        if __T(G.endless) then
            ____G_endless_539 = ((("无尽模式 · 第 " .. tostring(G.wave)) .. " 波 · 已消灭 ") .. tostring(G.kills)) .. " 个"
        else
            ____G_endless_539 = ((("第 " .. tostring(G.L)) .. " 夜 · 已消灭 ") .. tostring(G.kills)) .. " 个敌人"
        end
        ____G_tut_540 = ____G_endless_539
    end
    ____uText_542(
        ____G_541,
        ____G_tut_540,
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
        "pSet",
        "设置",
        x,
        y,
        w,
        40,
        function()
            setFrom = "pause"
            show(_G, "settings")
        end,
        "cy"
    )
    y = y + 48
    if __T(spec) then
        uBtn(
            _G,
            "pRestart",
            __T(G.tut) and "重新开始教学" or "重新开始本局",
            x,
            y,
            w,
            40,
            function()
                if __T(G.tut) then
                    startTutorial(_G)
                else
                    startEndless(_G)
                end
            end,
            "ghost"
        )
        y = y + 48
        uBtn(
            _G,
            "pHome",
            __T(G.tut) and "退出教学" or "放弃本局并返回主菜单",
            x,
            y,
            w,
            40,
            function()
                if __T(G.endless) and not __T(G.over) then
                    G.fence = 0
                    G.over = true
                    G.won = false
                    finish(_G)
                else
                    goMenu(_G)
                end
            end,
            "ghost"
        )
        return
    end
    uBtn(
        _G,
        "pSave",
        "保存游戏",
        x,
        y,
        w,
        40,
        function()
            if __T(saveBattle(_G)) then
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
            local ____ja_543 = sl
            if __T(____ja_543) then
                ____ja_543 = sl.save
            end
            local sv = ____ja_543
            local rh = 86
            local ____uFrame_546 = uFrame
            local ____array_545 = __TS__SparseArrayNew(
                _G,
                x,
                y,
                w,
                rh,
                UC.dark
            )
            local ____sl_544
            if __T(sl) then
                ____sl_544 = UC.leaf
            else
                ____sl_544 = UC.edge
            end
            __TS__SparseArrayPush(____array_545, ____sl_544)
            ____uFrame_546(__TS__SparseArraySpread(____array_545))
            local ____uFrame_549 = uFrame
            local ____array_548 = __TS__SparseArrayNew(
                _G,
                x + 10,
                y + 28,
                30,
                30
            )
            local ____sl_547
            if __T(sl) then
                ____sl_547 = UC.leaf
            else
                ____sl_547 = "#262d34"
            end
            __TS__SparseArrayPush(____array_548, ____sl_547)
            ____uFrame_549(__TS__SparseArraySpread(____array_548))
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
                local ____uText_557 = uText
                local ____G_556 = _G
                local ____sv_maxL_552 = sv.maxL
                local ____sv_seeds_553 = sv.seeds
                local ____jo_550 = sv.ach
                if not __T(____jo_550) then
                    ____jo_550 = {}
                end
                local ____temp_554 = #__TS__ObjectKeys(____jo_550)
                local ____temp_555 = #ACH
                local ____sv_battle_551
                if __T(sv.battle) then
                    ____sv_battle_551 = (" · 含进行中的第 " .. tostring(sv.battle.L)) .. " 夜"
                else
                    ____sv_battle_551 = ""
                end
                ____uText_557(
                    ____G_556,
                    ((((((("最远第 " .. tostring(____sv_maxL_552)) .. " 夜 · 芯片 ") .. tostring(____sv_seeds_553)) .. " · 成就 ") .. tostring(____temp_554)) .. "/") .. tostring(____temp_555)) .. ____sv_battle_551,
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
                            local ____SAVE_560 = SAVE
                            local ____DEF_result_opt_559 = DEF(_G).opt
                            local ____jo_558 = o.opt
                            if not __T(____jo_558) then
                                ____jo_558 = {}
                            end
                            ____SAVE_560.opt = __TS__ObjectAssign(____DEF_result_opt_559, ____jo_558)
                            if __T(SAVE.tal) and __T(SAVE.tal.mix) then
                                local r = SAVE.tal.mix
                                local ____SAVE_562 = SAVE
                                local ____jo_561 = SAVE.seeds
                                if not __T(____jo_561) then
                                    ____jo_561 = 0
                                end
                                ____SAVE_562.seeds = ____jo_561 + 7 * r * __ADD(r, 1) / 2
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
    elseif s == "buff" then
        drawBuffUI(_G)
    elseif s == "gtal" then
        drawGtalUI(_G)
    elseif s == "endsel" then
        drawEndSelUI(_G)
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
                    goto __continue1908
                end
                c[k] = v
            end
            ::__continue1908::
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
                    local ____h_572
                    if __T(h) then
                        ____h_572 = {type = h.type, lvl = h.lvl, timer = h.timer, tm = h.tm}
                    else
                        ____h_572 = NULL
                    end
                    return ____h_572
                end
            ) end
        ),
        tur = __CM(
            G.tur,
            "map",
            function(____, t)
                local ____t_573
                if __T(t) then
                    ____t_573 = {k = t.k, lvl = t.lvl}
                else
                    ____t_573 = NULL
                end
                return ____t_573
            end
        ),
        units = __CM(G.units, "map", strip),
        enemies = __CM(G.enemies, "map", strip)
    }
end
function saveBattle(self)
    if not __T(G) or __T(G.over) or __T(G.endless) or __T(G.tut) then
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
                local ____h_577
                if __T(h) then
                    local ____h_type_575 = h.type
                    local ____h_lvl_576 = h.lvl
                    local ____jo_574 = h.timer
                    if not __T(____jo_574) then
                        ____jo_574 = 0
                    end
                    ____h_577 = {
                        type = ____h_type_575,
                        lvl = ____h_lvl_576,
                        timer = ____jo_574,
                        tm = h.tm,
                        pulse = 0
                    }
                else
                    ____h_577 = NULL
                end
                return ____h_577
            end
        ) end
    )
    G.tur = __CM(
        b.tur,
        "map",
        function(____, t)
            local ____t_578
            if __T(t) then
                ____t_578 = newTur(_G, t.k, t.lvl)
            else
                ____t_578 = NULL
            end
            return ____t_578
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
function confRect(self)
    local C = G.confirm
    return {
        x = GX[COLS] + CS + 10,
        y = clamp(
            _G,
            CY(_G, C.r) + CS / 2 - 50,
            FIELD_T + 4,
            FIELD_B - 104
        ),
        w = 250,
        h = 100
    }
end
function confBtns(self, m)
    return {
        {
            id = "ok",
            x = __ADD(m.x, 12),
            y = __ADD(m.y, m.h) - 36,
            w = 108,
            h = 28
        },
        {
            id = "no",
            x = __ADD(m.x, m.w) - 120,
            y = __ADD(m.y, m.h) - 36,
            w = 108,
            h = 28
        }
    }
end
function confClick(self, p)
    local C = G.confirm
    local m = confRect(_G)
    for ____, b in ipairs(confBtns(_G, m)) do
        do
            if not __T(inR(_G, p, b)) then
                goto __continue1970
            end
            if b.id == "ok" then
                local cost = costOf(_G, C.type)
                if __LT(G.gold, cost) then
                    sfx(_G, "deny")
                    toast(_G, "金币不足")
                    return true
                end
                if not __T(G.grid[__IX(C.r)][__IX(C.c)]) then
                    G.gold = G.gold - cost
                    local ____G_bought_582, ____IX_result_583 = G.bought, __IX(C.type)
                    ____G_bought_582[____IX_result_583] = ____G_bought_582[____IX_result_583] + 1
                    sfx(_G, "build")
                    G.grid[__IX(C.r)][__IX(C.c)] = {
                        type = C.type,
                        lvl = 1,
                        timer = UNIT[__IX(C.type)].every * 0.7,
                        pulse = 0.3
                    }
                    burst(
                        _G,
                        GX[__IX(C.c)] + 27,
                        rowY(_G, C.r) + 15,
                        "#9aa2aa",
                        10,
                        60
                    )
                end
            end
            G.confirm = NULL
            return true
        end
        ::__continue1970::
    end
    if __T(inR(_G, p, m)) then
        return true
    end
    G.confirm = NULL
    return false
end
function infoRect(self)
    local I = G.info
    if not __T(I) then
        return NULL
    end
    if I.k == "hut" then
        local L = #PROD[G.grid[__IX(I.r)][__IX(I.c)].lvl]
        local h = 96 + L * 36
        return {
            x = FENCE_X + WALL_W + 12,
            y = clamp(
                _G,
                CY(_G, I.r) + 27 - h / 2,
                FIELD_T + 4,
                FIELD_B - h - 4
            ),
            w = 330,
            h = h
        }
    end
    return {
        x = FENCE_X + WALL_W + 12,
        y = clamp(
            _G,
            laneY(_G, I.i) - 62,
            FIELD_T + 4,
            FIELD_B - 128
        ),
        w = 300,
        h = 124
    }
end
function infoBtns(self, m)
    local I = G.info
    local bs = {}
    if I.k == "hut" then
        bs[#bs + 1] = {
            id = "del",
            x = __ADD(m.x, m.w) - 118,
            y = __ADD(m.y, m.h) - 34,
            w = 108,
            h = 26
        }
    else
        local tu = G.tur[__IX(I.i)]
        if __LT(tu.lvl, 3) then
            bs[#bs + 1] = {
                id = "up",
                x = __ADD(m.x, m.w) - 232,
                y = __ADD(m.y, m.h) - 34,
                w = 112,
                h = 26
            }
        end
        bs[#bs + 1] = {
            id = "del",
            x = __ADD(m.x, m.w) - 112,
            y = __ADD(m.y, m.h) - 34,
            w = 102,
            h = 26
        }
    end
    bs[#bs + 1] = {
        id = "x",
        x = __ADD(m.x, m.w) - 24,
        y = __ADD(m.y, 4),
        w = 20,
        h = 20
    }
    return bs
end
function infoValid(self)
    local I = G.info
    if not __T(I) then
        return false
    end
    local ____temp_588
    if I.k == "hut" then
        ____temp_588 = not __T(G.grid[__IX(I.r)][__IX(I.c)])
    else
        ____temp_588 = not __T(G.tur[__IX(I.i)])
    end
    if __T(____temp_588) then
        G.info = NULL
        return false
    end
    return true
end
function infoClick(self, p)
    if not __T(infoValid(_G)) then
        return false
    end
    local m = infoRect(_G)
    if not __T(inR(_G, p, m)) then
        G.info = NULL
        return false
    end
    local I = G.info
    for ____, b in ipairs(infoBtns(_G, m)) do
        do
            if not __T(inR(_G, p, b)) then
                goto __continue2014
            end
            if b.id == "x" then
                G.info = NULL
            elseif b.id == "del" and I.k == "hut" then
                local a = G.grid[__IX(I.r)][__IX(I.c)]
                local n = __SHL(1, a.lvl - 1)
                G.gold = G.gold + refundOf(_G, a)
                G.bought[__IX(a.type)] = math.max(
                    0,
                    G.bought[__IX(a.type)] - n
                )
                G.grid[__IX(I.r)][__IX(I.c)] = NULL
                burst(
                    _G,
                    GX[__IX(I.c)] + 27,
                    rowY(_G, I.r) + 9,
                    "#ff5a4a",
                    14,
                    70
                )
                G.info = NULL
                sfx(_G, "demolish")
                sfx(_G, "coin", 0.6)
            elseif b.id == "del" then
                local tu = G.tur[__IX(I.i)]
                G.gold = G.gold + tuRefund(_G, tu)
                G.tur[__IX(I.i)] = NULL
                burst(
                    _G,
                    TURX,
                    laneY(_G, I.i),
                    "#ff5a4a",
                    14,
                    70
                )
                G.info = NULL
                sfx(_G, "demolish")
                sfx(_G, "coin", 0.6)
            elseif b.id == "up" then
                local tu = G.tur[__IX(I.i)]
                local c = upCost(_G, tu.k, tu.lvl)
                if __LT(G.gold, c) then
                    sfx(_G, "deny")
                end
                if __GE(G.gold, c) then
                    G.gold = G.gold - c
                    tu.spent = __ADD(
                        tuSpent(_G, tu),
                        c
                    )
                    tu.lvl = tu.lvl + 1
                    sfx(_G, "upgrade")
                    burst(
                        _G,
                        TURX,
                        laneY(_G, I.i) - 4,
                        "#e8c040",
                        16,
                        70
                    )
                end
            end
        end
        ::__continue2014::
    end
    return true
end
function separate(self, dt)
    local all = {}
    for ____, u in __TS__Iterator(G.units) do
        if not __T(u.dead) then
            all[#all + 1] = u
        end
    end
    for ____, e in __TS__Iterator(G.enemies) do
        if not __T(e.dead) and not __GT(e.hop, 0) then
            all[#all + 1] = e
        end
    end
    fill(_G, AB, all)
    local k = math.min(1, dt * 10)
    for ____, o in ipairs(all) do
        do
            if __GT(o.chg, 0) then
                goto __continue2043
            end
            local ro = sepR(_G, o)
            local cx = clamp(
                _G,
                __TRUNC(o.x / CELL),
                0,
                BW - 1
            )
            local cy = clamp(
                _G,
                __TRUNC(o.y / CELL),
                0,
                BH - 1
            )
            local px = 0
            local py = 0
            do
                local yy = math.max(0, cy - 1)
                while yy <= math.min(BH - 1, cy + 1) do
                    do
                        local xx = math.max(0, cx - 2)
                        while xx <= math.min(BW - 1, cx + 2) do
                            for ____, v in ipairs(AB[xx + yy * BW + 1]) do
                                do
                                    if v == o or __T(v.dead) or not not __T(v.fly) ~= not not __T(o.fly) then
                                        goto __continue2049
                                    end
                                    local same = not (v.tier == nil) == not (o.tier == nil)
                                    local mn = (ro + sepR(_G, v)) * (__T(same) and 1 or 0.6)
                                    local dx = o.x - v.x
                                    local dy = (o.y - v.y) * 1.4
                                    local d = hyp(_G, dx, dy)
                                    if d >= mn then
                                        goto __continue2049
                                    end
                                    if d < 0.01 then
                                        local a = __MOD(o.seed * 7.3, 6.283)
                                        px = px + math.cos(a) * mn * 0.5
                                        py = py + math.sin(a) * mn * 0.5
                                        goto __continue2049
                                    end
                                    local f = (mn - d) / d * 0.5 * (__T(v.boss) and not __T(o.boss) and 1.6 or (__T(o.boss) and not __T(v.boss) and 0.25 or 1))
                                    px = px + dx * f
                                    py = py + dy * f / 1.4 * 1.3
                                end
                                ::__continue2049::
                            end
                            xx = xx + 1
                        end
                    end
                    yy = yy + 1
                end
            end
            if __T(px) or __T(py) then
                o.x = o.x + clamp(_G, px, -6, 6) * k
                o.y = clamp(
                    _G,
                    __ADD(
                        o.y,
                        clamp(_G, py, -6, 6) * k
                    ),
                    FIELD_T + 24,
                    FIELD_B - 6
                )
            end
        end
        ::__continue2043::
    end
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
    buffs = {},
    tp = 0,
    gtal = {},
    endBest = {},
    maxL = 1,
    camp = NULL,
    st = {},
    ach = {},
    seen = {},
    opt = {shake = true, fast = false, sfx = true, bgm = true},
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
TUTP = false
T = function(____, id)
    local ____temp_14
    if id == "pumpkin" and __T(TUTP) then
        ____temp_14 = 1
    else
        local ____jo_13 = SAVE.tal[__IX(id)]
        if not __T(____jo_13) then
            ____jo_13 = 0
        end
        ____temp_14 = ____jo_13
    end
    return ____temp_14
end
ENDLESS = false
EBUF = {}
B = function(____, id)
    local ____ENDLESS_18
    if __T(ENDLESS) then
        local ____jo_15 = EBUF[__IX(id)]
        if not __T(____jo_15) then
            ____jo_15 = 0
        end
        ____ENDLESS_18 = ____jo_15
    else
        local ____ja_16 = SAVE.buffs
        if __T(____ja_16) then
            ____ja_16 = SAVE.buffs[__IX(id)]
        end
        local ____jo_17 = ____ja_16
        if not __T(____jo_17) then
            ____jo_17 = 0
        end
        ____ENDLESS_18 = ____jo_17
    end
    return ____ENDLESS_18
end
SFXT = {}
SFXW = 0
SFXC = 0
BGMCUR = ""
function bgmTick(self)
    local w = ""
    if SAVE.opt.bgm ~= false then
        if __T(G) and (state == "play" or state == "paused" or state == "buffing") and not __T(G.over) then
            w = __T(__CM(
                G.enemies,
                "some",
                function(____, e)
                    local ____ja_19 = e.boss
                    if __T(____ja_19) then
                        ____ja_19 = not __T(e.dead)
                    end
                    return ____ja_19
                end
            )) and "bgm_boss" or "bgm_battle"
        else
            w = "bgm_menu"
        end
    end
    if w ~= BGMCUR then
        BGMCUR = w
        PF_bgm(w, 0.5)
    end
end
TP_REW = {easy = 1, normal = 2, hard = 3, hell = 5}
GTAL = {
    {id = "g_chick", name = "拾荒者训练", desc = "拾荒者生命和攻击 +1%", max = 20},
    {id = "g_goose", name = "盾兵训练", desc = "防暴盾兵生命和攻击 +1%", max = 20},
    {id = "g_rabbit", name = "枪手训练", desc = "步枪手生命和攻击 +1%", max = 20},
    {id = "g_cow", name = "战车改装", desc = "改装战车生命和攻击 +1%", max = 20},
    {id = "g_gun", name = "机枪塔校准", desc = "机枪塔伤害 +1.5%", max = 20},
    {id = "g_flame", name = "火焰塔增压", desc = "火焰塔伤害 +1.5%", max = 20},
    {id = "g_tesla", name = "电塔扩容", desc = "电塔伤害 +1.5%", max = 20},
    {id = "g_missile", name = "导弹塔制导", desc = "导弹塔伤害 +1.5%", max = 20},
    {id = "g_prod", name = "征兵效率", desc = "所有营房出兵速度 +1%", max = 20},
    {id = "g_skill", name = "技能威力", desc = "三级兵技能、迫击炮、震爆弹伤害 +2%", max = 20},
    {id = "g_fence", name = "壁垒加固", desc = "壁垒耐久上限 +1.5%", max = 20},
    {id = "g_gold", name = "物资储备", desc = "每夜开局金币 +3", max = 20}
}
GT = function(____, id)
    local ____ja_20 = SAVE.gtal
    if __T(____ja_20) then
        ____ja_20 = SAVE.gtal[__IX(id)]
    end
    local ____jo_21 = ____ja_20
    if not __T(____jo_21) then
        ____jo_21 = 0
    end
    return ____jo_21
end
SKP = function() return 1 + 0.02 * GT(_G, "g_skill") end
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
OLM = 0
OLSKIP = 0
OLUSED = 0
OLC = "#0c0a08"
function olw(self, fn)
    OLUSED = 1
    if __T(OLSKIP) then
        return fn(_G)
    end
    OLM = 1
    fn(_G)
    OLM = 0
    return fn(_G)
end
OW = function(____, f) return function(____, a, b, c, d, e, g, h) return olw(
    _G,
    function() return f(
        _G,
        a,
        b,
        c,
        d,
        e,
        g,
        h
    ) end
) end end
function mk(self, w, h, ox, oy, fn, ol)
    if ol == nil then
        ol = true
    end
    local function draw(____, skip)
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
            if __T(OLM) then
                x.fillStyle = OLC
                x:fillRect(
                    math.floor(__ADD(X, ox) + 0.5) - 1,
                    math.floor(__ADD(Y, oy) + 0.5) - 1,
                    math.max(
                        1,
                        math.floor(Wd + 0.5)
                    ) + 2,
                    math.max(
                        1,
                        math.floor(Ht + 0.5)
                    ) + 2
                )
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
        OLSKIP = skip
        fn(_G, p, x)
        OLSKIP = 0
        return c
    end
    OLUSED = 0
    local c = draw(_G, 1)
    if __T(OLUSED) then
        local c2 = draw(_G, 0)
        PF_maskBy(c2, c)
        PF_free(c)
        c = c2
    end
    if __T(ol) then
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
    local ____o_23 = o
    local ____jo_22 = c.r
    if not __T(____jo_22) then
        ____jo_22 = 1
    end
    ____o_23.r = ____jo_22 * r
    m[__IX(r)] = o
    return o
end
ln = function(____, p, col, x0, y0, x1, y1, t)
    if t == nil then
        t = 2
    end
    local ____jo_24 = math.ceil(math.max(
        math.abs(x1 - x0),
        math.abs(y1 - y0)
    ))
    if not __T(____jo_24) then
        ____jo_24 = 1
    end
    local n = ____jo_24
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
    local ____temp_25
    if m == "atk" then
        ____temp_25 = ({-1, 2, 2, 1})[__IX(i)]
    else
        ____temp_25 = 0
    end
    local L = ____temp_25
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
        olw(
            _G,
            function() return o:pre(c) end
        )
    end
    olw(
        _G,
        function() return leg(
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
        ) end
    )
    olw(
        _G,
        function() return leg(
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
        ) end
    )
    o:body(c)
    o:head(c)
    if __T(o.post) then
        olw(
            _G,
            function() return o:post(c) end
        )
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
    local ____temp_28
    if c.m == "cheer" then
        ____temp_28 = ({{-60, -95}, {-72, -88}, {-58, -100}, {-50, -95}})[__IX(c.i)]
    else
        local ____temp_27
        if c.m == "atk" then
            ____temp_27 = ({{-130, -165}, {-15, 10}, {40, 75}, {65, -35}})[__IX(c.i)]
        else
            local ____temp_26
            if c.m == "walk" then
                ____temp_26 = {60 + c.sw * 18, -70 + c.sw * 12}
            else
                ____temp_26 = {68 + c.b * 4, -72 + c.b * 3}
            end
            ____temp_27 = ____temp_26
        end
        ____temp_28 = ____temp_27
    end
    return ____temp_28
end
BKA = function(____, c)
    local ____temp_31
    if c.m == "cheer" then
        ____temp_31 = ({-105, -118, -100, -112})[__IX(c.i)]
    else
        local ____temp_30
        if c.m == "walk" then
            ____temp_30 = 95 - c.sw * 28
        else
            local ____temp_29
            if c.m == "atk" then
                ____temp_29 = ({120, 60, 40, 70})[__IX(c.i)]
            else
                ____temp_29 = 85 + c.b * 3
            end
            ____temp_30 = ____temp_29
        end
        ____temp_31 = ____temp_30
    end
    return ____temp_31
end
SHA = function(____, c)
    local ____temp_34
    if c.m == "cheer" then
        ____temp_34 = ({{-60, -95}, {-72, -88}, {-58, -100}, {-50, -95}})[__IX(c.i)]
    else
        local ____temp_33
        if c.m == "atk" then
            ____temp_33 = ({{-120, -160}, {-20, 5}, {30, 60}, {60, 100}})[__IX(c.i)]
        else
            local ____temp_32
            if c.m == "walk" then
                ____temp_32 = {100 - c.sw * 20, 130 - c.sw * 15}
            else
                ____temp_32 = {95 + c.b * 3, 125}
            end
            ____temp_33 = ____temp_32
        end
        ____temp_34 = ____temp_33
    end
    return ____temp_34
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
                local ____temp_36
                if c.m == "idle" then
                    ____temp_36 = 50 + c.b * 4
                else
                    local ____temp_35
                    if c.m == "walk" then
                        ____temp_35 = 45 + c.sw * 14
                    else
                        ____temp_35 = sw[1]
                    end
                    ____temp_36 = ____temp_35
                end
                local aF = ____temp_36
                local ____temp_38
                if c.m == "idle" then
                    ____temp_38 = -38 + c.b * 3
                else
                    local ____temp_37
                    if c.m == "walk" then
                        ____temp_37 = -42 + c.sw * 8
                    else
                        ____temp_37 = sw[2]
                    end
                    ____temp_38 = ____temp_37
                end
                local wA = ____temp_38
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
                local ____temp_40
                if c.m == "idle" then
                    ____temp_40 = 40 + c.b * 4
                else
                    local ____temp_39
                    if c.m == "walk" then
                        ____temp_39 = 40 + c.sw * 12
                    else
                        ____temp_39 = sw[1]
                    end
                    ____temp_40 = ____temp_39
                end
                local aF = ____temp_40
                local ____temp_42
                if c.m == "idle" then
                    ____temp_42 = -24 + c.b * 3
                else
                    local ____temp_41
                    if c.m == "walk" then
                        ____temp_41 = -26 + c.sw * 8
                    else
                        ____temp_41 = sw[2]
                    end
                    ____temp_42 = ____temp_41
                end
                local wA = ____temp_42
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
    local ____temp_43
    if m == "atk" then
        ____temp_43 = ({-1, 3, 2, 1})[__IX(i)]
    else
        ____temp_43 = 0
    end
    local sp = ____temp_43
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
    local ____temp_44
    if m == "atk" then
        ____temp_44 = ({-1, 3, 2, 1})[__IX(i)]
    else
        ____temp_44 = 0
    end
    local sp = ____temp_44
    local ____ja_45 = m == "atk"
    if __T(____ja_45) then
        local ____jo_46 = i == 1
        if not __T(____jo_46) then
            ____jo_46 = i == 2
        end
        ____ja_45 = ____jo_46
    end
    local late = ____ja_45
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
                if not __T(late) then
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
                if __T(late) then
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
    local ____temp_47
    if m == "atk" then
        ____temp_47 = ({-2, -1, -1, 0})[__IX(i)]
    else
        ____temp_47 = 0
    end
    local rc = ____temp_47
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
    local ____temp_48
    if m == "atk" then
        ____temp_48 = ({-3, -2, -1, 0})[__IX(i)]
    else
        ____temp_48 = 0
    end
    local rc = ____temp_48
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
    local ____temp_49
    if m == "atk" then
        ____temp_49 = ({-2, 6, 5, 1})[__IX(i)]
    else
        ____temp_49 = 0
    end
    local ____temp_53
    if m == "cheer" then
        ____temp_53 = ({0, -1, -2, -1})[__IX(i)]
    else
        local ____temp_52
        if m == "idle" then
            ____temp_52 = ({0, 1, 0, 1})[__IX(i)]
        else
            local ____temp_51
            if m == "walk" then
                ____temp_51 = ({0, 0, 1, 0})[__IX(i)]
            else
                local ____temp_50
                if m == "atk" then
                    ____temp_50 = ({0, 1, 1, 0})[__IX(i)]
                else
                    ____temp_50 = 0
                end
                ____temp_51 = ____temp_50
            end
            ____temp_52 = ____temp_51
        end
        ____temp_53 = ____temp_52
    end
    return {dx = ____temp_49, dy = ____temp_53, ph = m == "idle" and 0 or i}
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
    local ____carMove_result_54 = carMove(_G, m, i)
    local dx = ____carMove_result_54.dx
    local dy = ____carMove_result_54.dy
    local ph = ____carMove_result_54.ph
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
    local ____carMove_result_55 = carMove(_G, m, i)
    local dx = ____carMove_result_55.dx
    local dy = ____carMove_result_55.dy
    local ph = ____carMove_result_55.ph
    local G0 = "#46482a"
    local G1 = "#6e7042"
    local G2 = "#8c8e58"
    local G3 = "#acae76"
    local T0 = "#16181c"
    local T1 = "#2a2e34"
    local T2 = "#4a5058"
    local T3 = "#6a727c"
    local YL = "#e2a62a"
    local ____temp_56
    if m == "atk" then
        ____temp_56 = ({0, 3, 2, 0})[__IX(i)]
    else
        ____temp_56 = 0
    end
    local rcl = ____temp_56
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
function drZomb(self, p, f, m, i)
    local S0 = "#34482c"
    local S1 = "#5a7a46"
    local S2 = "#7a9a5e"
    local S3 = "#a0bc84"
    local CT0 = "#8a7e74"
    local CT1 = "#c4b8aa"
    local CT2 = "#e2d8cc"
    local BL = "#8a2a22"
    local BL2 = "#b04a3a"
    local BR = "#c46a6a"
    local BR0 = "#8a3a3a"
    local function ang(____, c)
        local ____temp_58
        if c.m == "atk" then
            ____temp_58 = ({{-55, -70}, {15, 5}, {40, 35}, {20, 15}})[__IX(c.i)]
        else
            local ____temp_57
            if c.m == "walk" then
                ____temp_57 = {8 + c.sw * 10, 2 - c.sw * 10}
            else
                ____temp_57 = {12 + c.b * 4, 6 + c.b * 4}
            end
            ____temp_58 = ____temp_57
        end
        return ____temp_58
    end
    local function claw(____, sx, sy, a, c0, ch)
        local h = arm(
            _G,
            p,
            sx,
            sy,
            a,
            8,
            c0,
            c0,
            ch
        )
        p(
            _G,
            S1,
            h.x - 1,
            h.y - 1,
            4,
            3
        )
        p(
            _G,
            S3,
            __ADD(h.x, 2),
            h.y - 2,
            2,
            1
        )
        p(
            _G,
            S3,
            __ADD(h.x, 2.5),
            h.y,
            2,
            1
        )
        p(
            _G,
            S3,
            __ADD(h.x, 2),
            __ADD(h.y, 1.5),
            2,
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
            lb = {"#22262c", "#16191d", "#2a221c", "#16110d"},
            lf = {"#30353c", "#24282e", "#3a2e24", "#1e1610"},
            pre = function(____, c) return claw(
                _G,
                c.cx - 1,
                c.sh,
                ang(_G, c)[1],
                CT0,
                S1
            ) end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    CT1,
                    cx - 6,
                    ty,
                    13,
                    __ADD(c.th, 2)
                )
                p(
                    _G,
                    CT0,
                    cx - 6,
                    ty,
                    2,
                    __ADD(c.th, 2)
                )
                p(
                    _G,
                    CT2,
                    __ADD(cx, 3),
                    __ADD(ty, 1),
                    3,
                    c.th
                )
                p(
                    _G,
                    "#3a3e40",
                    cx - 1,
                    ty,
                    3,
                    c.th
                )
                p(
                    _G,
                    "#14100e",
                    cx - 2,
                    ty,
                    1,
                    c.th
                )
                p(
                    _G,
                    BL,
                    __ADD(cx, 3),
                    __ADD(ty, 2),
                    3,
                    3
                )
                p(
                    _G,
                    BL2,
                    __ADD(cx, 4),
                    __ADD(ty, 2),
                    1,
                    2
                )
                p(
                    _G,
                    BL,
                    cx - 5,
                    __ADD(ty, 7),
                    3,
                    2
                )
                p(
                    _G,
                    BL,
                    __ADD(cx, 4),
                    __ADD(ty, 8),
                    2,
                    3
                )
                p(
                    _G,
                    BL2,
                    cx - 4,
                    __ADD(ty, 3),
                    1,
                    1
                )
                p(
                    _G,
                    "#e8e4dc",
                    __ADD(cx, 2),
                    __ADD(ty, 5),
                    4,
                    3
                )
                p(
                    _G,
                    "#c03a2a",
                    __ADD(cx, 3),
                    __ADD(ty, 6),
                    2,
                    1
                )
                p(
                    _G,
                    CT0,
                    cx - 6,
                    __ADD(
                        __ADD(ty, c.th),
                        1
                    ),
                    13,
                    1
                )
            end,
            head = function(____, c)
                local ____temp_59
                if c.m == "atk" then
                    ____temp_59 = ({0, 2, 2, 1})[__IX(c.i)]
                else
                    ____temp_59 = 0
                end
                local hx = __ADD(
                    __ADD(c.cx, 3),
                    ____temp_59
                )
                local hy = __ADD(
                    __ADD(c.hy, 1),
                    c.m == "idle" and c.i == 2 and 1 or 0
                )
                p(
                    _G,
                    S1,
                    hx - 8,
                    __ADD(hy, 1),
                    16,
                    13
                )
                p(
                    _G,
                    S1,
                    hx - 7,
                    hy,
                    14,
                    1
                )
                p(
                    _G,
                    S0,
                    hx - 8,
                    __ADD(hy, 2),
                    2,
                    12
                )
                p(
                    _G,
                    S2,
                    hx - 4,
                    __ADD(hy, 2),
                    8,
                    1
                )
                p(
                    _G,
                    S0,
                    hx - 6,
                    __ADD(hy, 13),
                    13,
                    1
                )
                p(
                    _G,
                    BR0,
                    hx - 6,
                    hy - 2,
                    9,
                    4
                )
                p(
                    _G,
                    BR,
                    hx - 5,
                    hy - 2,
                    7,
                    3
                )
                p(
                    _G,
                    "#e09a9a",
                    hx - 4,
                    hy - 2,
                    2,
                    1
                )
                p(
                    _G,
                    BR0,
                    hx - 3,
                    hy,
                    1,
                    1
                )
                p(
                    _G,
                    BR0,
                    hx,
                    hy - 1,
                    1,
                    2
                )
                p(
                    _G,
                    "#1a1c14",
                    hx - 7,
                    hy,
                    1,
                    2
                )
                p(
                    _G,
                    "#1a1c14",
                    __ADD(hx, 3),
                    hy,
                    1,
                    1
                )
                p(
                    _G,
                    "#140c0a",
                    hx - 4,
                    __ADD(hy, 4),
                    5,
                    5
                )
                p(
                    _G,
                    "#e8dcb0",
                    hx - 3,
                    __ADD(hy, 5),
                    3,
                    3
                )
                p(
                    _G,
                    "#fff4d0",
                    hx - 3,
                    __ADD(hy, 5),
                    1,
                    1
                )
                p(
                    _G,
                    "#140c0a",
                    __ADD(hx, 3),
                    __ADD(hy, 5),
                    3,
                    3
                )
                p(
                    _G,
                    "#ff3a3a",
                    __ADD(hx, 4),
                    __ADD(hy, 6),
                    1,
                    1
                )
                local ____ja_60 = c.m == "atk"
                if __T(____ja_60) then
                    ____ja_60 = __GE(c.i, 1)
                end
                local ____ja_61 = ____ja_60
                if __T(____ja_61) then
                    ____ja_61 = __LE(c.i, 2)
                end
                local op = ____ja_61
                p(
                    _G,
                    "#2a0606",
                    hx - 2,
                    __ADD(hy, 10),
                    8,
                    __T(op) and 3 or 2
                )
                p(
                    _G,
                    "#d8d0a8",
                    hx - 1,
                    __ADD(hy, 10),
                    1,
                    2
                )
                p(
                    _G,
                    "#d8d0a8",
                    __ADD(hx, 2),
                    __ADD(hy, 10),
                    1,
                    1
                )
                p(
                    _G,
                    "#d8d0a8",
                    __ADD(hx, 4),
                    __ADD(hy, 10),
                    1,
                    2
                )
            end,
            post = function(____, c) return claw(
                _G,
                __ADD(c.cx, 2),
                c.sh,
                ang(_G, c)[2],
                CT1,
                S2
            ) end
        }
    )
end
function drBloat(self, p, f, m, i)
    local ____temp_62
    if m == "atk" then
        ____temp_62 = ({-1, 3, 3, 1})[__IX(i)]
    else
        ____temp_62 = 0
    end
    local L = ____temp_62
    local ____temp_63
    if m == "walk" then
        ____temp_63 = ({0, 1, 0, 1})[__IX(i)]
    else
        ____temp_63 = f.bob
    end
    local b = ____temp_63
    local cx = 22 + L
    local S0 = "#33442a"
    local S1 = "#5e7a3e"
    local S2 = "#86a05a"
    local S3 = "#aac47c"
    local B0 = "#26321e"
    local B1 = "#3e5230"
    local A0 = "#16191c"
    local A1 = "#2e3238"
    local A2 = "#4a5058"
    local A3 = "#727a82"
    local YL = "#d8b030"
    local GL = "#9ab84a"
    local GL2 = "#d0e070"
    local RV = "#a8aeb4"
    local aB
    local aF
    if m == "atk" then
        aB = ({-100, -10, 40, 20})[__IX(i)]
        aF = ({-110, 0, 30, 15})[__IX(i)]
    elseif m == "walk" then
        aB = 70 + f.sw * 15
        aF = 60 - f.sw * 15
    else
        aB = 75 + b * 4
        aF = 65 + b * 4
    end
    local fist = OW(
        _G,
        function(____, sx, sy, a, c, ch, hl)
            local h = arm(
                _G,
                p,
                sx,
                sy,
                a,
                9,
                c,
                c,
                c
            )
            ln(
                _G,
                p,
                c,
                sx,
                sy,
                h.x,
                h.y,
                6
            )
            disc(
                _G,
                p,
                ch,
                h.x,
                h.y,
                4
            )
            if __T(hl) then
                p(
                    _G,
                    hl,
                    h.x - 1,
                    h.y - 3,
                    3,
                    1
                )
            end
            return h
        end
    )
    fist(
        _G,
        cx - 9,
        __ADD(19, b),
        aB,
        B0,
        B1,
        NULL
    )
    p(
        _G,
        A0,
        cx - 14,
        __ADD(8, b),
        11,
        9
    )
    p(
        _G,
        A1,
        cx - 13,
        __ADD(9, b),
        9,
        7
    )
    p(
        _G,
        A2,
        cx - 13,
        __ADD(9, b),
        9,
        1
    )
    olw(
        _G,
        function() return leg(
            _G,
            p,
            cx - 6,
            37,
            f.fb - L,
            f.lb,
            "#24282c",
            "#1a1d20",
            "#2e261e",
            "#1a140e"
        ) end
    )
    olw(
        _G,
        function() return leg(
            _G,
            p,
            cx + 4,
            37,
            f.ff,
            f.lf,
            "#40454c",
            "#30343a",
            "#504030",
            "#2e2216"
        ) end
    )
    local by = b
    p(
        _G,
        A0,
        cx - 13,
        __ADD(10, by),
        27,
        28
    )
    p(
        _G,
        A1,
        cx - 12,
        __ADD(11, by),
        10,
        26
    )
    p(
        _G,
        "#22262a",
        cx - 12,
        __ADD(11, by),
        3,
        26
    )
    p(
        _G,
        A2,
        cx - 2,
        __ADD(11, by),
        15,
        26
    )
    p(
        _G,
        A3,
        cx - 2,
        __ADD(11, by),
        15,
        2
    )
    p(
        _G,
        A0,
        cx - 2,
        __ADD(11, by),
        1,
        26
    )
    p(
        _G,
        A0,
        cx + 13,
        __ADD(13, by),
        3,
        22
    )
    p(
        _G,
        A2,
        cx + 13,
        __ADD(14, by),
        2,
        20
    )
    p(
        _G,
        "#14181a",
        cx - 1,
        __ADD(13, by),
        17,
        17
    )
    p(
        _G,
        "#6a8a6a",
        cx,
        __ADD(14, by),
        15,
        15
    )
    p(
        _G,
        GL,
        cx,
        __ADD(19, by),
        15,
        10
    )
    for ____, ____value in ipairs({{4, 24, 3}, {10, 25, 3}, {7, 20, 2}, {12, 21, 2}}) do
        local x = ____value[1]
        local y = ____value[2]
        local r = ____value[3]
        disc(
            _G,
            p,
            GL2,
            cx + x,
            __ADD(y, by),
            r
        )
        p(
            _G,
            "#f0f8b0",
            cx + x - 1,
            __ADD(y - 1, by),
            1,
            1
        )
    end
    p(
        _G,
        "#d8f0dc",
        cx + 1,
        __ADD(15, by),
        2,
        11
    )
    p(
        _G,
        "#a8c8b0",
        cx + 13,
        __ADD(15, by),
        1,
        6
    )
    p(
        _G,
        A3,
        cx - 1,
        __ADD(13, by),
        17,
        1
    )
    for ____, ____value in ipairs({
        {-11, 14},
        {-11, 28},
        {-4, 14},
        {-4, 28},
        {15, 14},
        {15, 28}
    }) do
        local x = ____value[1]
        local y = ____value[2]
        p(
            _G,
            RV,
            cx + x,
            __ADD(y, by),
            1,
            1
        )
    end
    p(
        _G,
        "#1c120a",
        cx - 13,
        __ADD(31, by),
        29,
        4
    )
    p(
        _G,
        "#3e2a18",
        cx - 12,
        __ADD(32, by),
        11,
        2
    )
    p(
        _G,
        "#5e4026",
        cx - 1,
        __ADD(32, by),
        16,
        2
    )
    p(
        _G,
        A0,
        cx + 5,
        __ADD(31, by),
        7,
        4
    )
    p(
        _G,
        A3,
        cx + 6,
        __ADD(32, by),
        5,
        2
    )
    p(
        _G,
        A0,
        cx + 7,
        __ADD(33, by),
        3,
        1
    )
    p(
        _G,
        A0,
        cx + 6,
        __ADD(7, by),
        13,
        10
    )
    p(
        _G,
        A1,
        cx + 7,
        __ADD(8, by),
        11,
        8
    )
    do
        local k = 0
        while k < 3 do
            p(
                _G,
                YL,
                cx + 8 + k * 4,
                __ADD(9, by),
                2,
                6
            )
            k = k + 1
        end
    end
    p(
        _G,
        A3,
        cx + 7,
        __ADD(8, by),
        11,
        1
    )
    for ____, sx2 in ipairs({cx + 8, cx + 12, cx + 16}) do
        p(
            _G,
            A0,
            sx2,
            __ADD(4, by),
            2,
            4
        )
        p(
            _G,
            RV,
            sx2,
            __ADD(4, by),
            1,
            2
        )
    end
    local h = fist(
        _G,
        cx + 12,
        __ADD(20, b),
        aF,
        S1,
        S2,
        S3
    )
    p(
        _G,
        A1,
        h.x - 3,
        h.y - 7,
        6,
        4
    )
    p(
        _G,
        A3,
        h.x - 3,
        h.y - 7,
        6,
        1
    )
    local ____temp_65 = cx + 3
    local ____temp_64
    if m == "atk" then
        ____temp_64 = ({0, 2, 2, 1})[__IX(i)]
    else
        ____temp_64 = 0
    end
    local hx = ____temp_65 + ____temp_64
    local hy = by
    p(
        _G,
        S1,
        hx - 6,
        hy,
        12,
        10
    )
    p(
        _G,
        S0,
        hx - 6,
        __ADD(hy, 1),
        4,
        9
    )
    p(
        _G,
        S2,
        hx - 2,
        hy,
        7,
        1
    )
    p(
        _G,
        S2,
        hx + 5,
        __ADD(hy, 1),
        1,
        7
    )
    p(
        _G,
        "#140c0a",
        hx,
        __ADD(hy, 2),
        3,
        3
    )
    p(
        _G,
        "#ff3a3a",
        hx + 1,
        __ADD(hy, 3),
        1,
        1
    )
    p(
        _G,
        "#140c0a",
        hx + 4,
        __ADD(hy, 2),
        2,
        3
    )
    p(
        _G,
        "#ff3a3a",
        hx + 4,
        __ADD(hy, 3),
        1,
        1
    )
    local ____ja_66 = m == "atk"
    if __T(____ja_66) then
        ____ja_66 = __GE(i, 1)
    end
    local ____ja_67 = ____ja_66
    if __T(____ja_67) then
        ____ja_67 = __LE(i, 2)
    end
    local op = ____ja_67
    p(
        _G,
        "#2a0606",
        hx - 1,
        __ADD(hy, 6),
        8,
        __T(op) and 3 or 2
    )
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                "#d8d0a8",
                hx + k * 2,
                __ADD(hy, 6),
                1,
                1
            )
            k = k + 1
        end
    end
    p(
        _G,
        S0,
        hx - 6,
        __ADD(hy, 9),
        12,
        1
    )
end
function drVult(self, p, f, m, i)
    local atk = m == "atk"
    local hv = __T(atk) and 0 or ({0, -1, 0, 1})[__IX(i)]
    local ____atk_68
    if __T(atk) then
        ____atk_68 = ({-7, 5, 5, -2})[__IX(i)]
    else
        ____atk_68 = ({-10, -3, 6, -3})[__IX(i)]
    end
    local wy = ____atk_68
    local ____atk_69
    if __T(atk) then
        ____atk_69 = ({0, 3, 3, 1})[__IX(i)]
    else
        ____atk_69 = 0
    end
    local tl = ____atk_69
    local F0 = "#1c1a1c"
    local F1 = "#343034"
    local F2 = "#4e4848"
    local F3 = "#6e6662"
    local W1 = "#4a3e34"
    local W2 = "#6e5e4e"
    local W3 = "#a8a090"
    local TU = "#c44a44"
    local TU2 = "#e07a6e"
    local TU0 = "#8a2a28"
    local sx = 24
    local sy = 14 + hv
    poly(_G, p, F0, {{sx - 2, sy - 1}, {sx - 10, sy - 4 + wy * 0.6}, {sx - 22, sy + wy}, {sx - 14, sy + 4}})
    poly(_G, p, F1, {{sx - 8, sy + 1}, {sx - 17, sy + 3 + tl * 0.3}, {sx - 16, sy + 6}, {sx - 7, sy + 5}})
    do
        local k = 0
        while k < 3 do
            p(
                _G,
                F0,
                sx - 17 + k * 2,
                sy + 5,
                1,
                2
            )
            k = k + 1
        end
    end
    do
        local y = -5
        while y <= 5 do
            local hw = math.floor(9 * math.sqrt(1 - (y / 5.5) ^ 2) + 0.5)
            local ____p_74 = p
            local ____G_72 = _G
            local ____temp_73 = sx - hw
            local ____temp_71 = sy + y
            local ____temp_70
            if y > 0 then
                ____temp_70 = math.floor(tl * 0.2 + 0.5)
            else
                ____temp_70 = 0
            end
            ____p_74(
                ____G_72,
                F1,
                ____temp_73,
                ____temp_71 + ____temp_70,
                hw * 2,
                1
            )
            y = y + 1
        end
    end
    p(
        _G,
        F2,
        sx - 6,
        sy - 4,
        10,
        2
    )
    p(
        _G,
        W1,
        sx - 4,
        sy,
        8,
        3
    )
    p(
        _G,
        F0,
        sx - 8,
        sy + 3,
        14,
        2
    )
    local hx = sx + 8 + tl
    local hy = sy - 4 + tl
    disc(
        _G,
        p,
        F1,
        hx,
        hy,
        5
    )
    p(
        _G,
        F2,
        hx - 2,
        hy - 4,
        5,
        2
    )
    p(
        _G,
        F3,
        hx - 1,
        hy - 4,
        2,
        1
    )
    disc(
        _G,
        p,
        "#3a1a06",
        hx + 2,
        hy - 1,
        2
    )
    p(
        _G,
        "#e8902a",
        hx + 2,
        hy - 1,
        2,
        2
    )
    p(
        _G,
        "#ffd080",
        hx + 2,
        hy - 1,
        1,
        1
    )
    p(
        _G,
        "#5a5040",
        hx + 4,
        hy,
        6,
        3
    )
    p(
        _G,
        "#b8ac8c",
        hx + 4,
        hy,
        6,
        2
    )
    p(
        _G,
        "#d8ccb0",
        hx + 4,
        hy,
        4,
        1
    )
    p(
        _G,
        "#b8ac8c",
        hx + 9,
        hy + 2,
        1,
        2
    )
    if __T(atk) and __GE(i, 1) and __LE(i, 2) then
        p(
            _G,
            "#8a1a1a",
            hx + 5,
            hy + 2,
            3,
            1
        )
    end
    for ____, ____value in ipairs({
        {-3, -7, 4},
        {2, -8, 3},
        {-7, -4, 4},
        {-10, -1, 3},
        {-1, -4, 3}
    }) do
        local x = ____value[1]
        local y = ____value[2]
        local r = ____value[3]
        disc(
            _G,
            p,
            TU0,
            hx + x,
            hy + y,
            r
        )
        disc(
            _G,
            p,
            TU,
            hx + x,
            hy + y - 1,
            r - 1
        )
        p(
            _G,
            TU2,
            hx + x - 1,
            hy + y - 2,
            2,
            1
        )
    end
    olw(
        _G,
        function()
            ln(
                _G,
                p,
                "#c47a3a",
                sx + 1,
                sy + 5,
                sx + 2,
                sy + 9,
                1
            )
            ln(
                _G,
                p,
                "#c47a3a",
                sx + 4,
                sy + 5,
                sx + 5,
                sy + 9,
                1
            )
            p(
                _G,
                "#e09a5a",
                sx + 1,
                sy + 9,
                3,
                1
            )
            p(
                _G,
                "#e09a5a",
                sx + 4,
                sy + 9,
                3,
                1
            )
        end
    )
    poly(_G, p, W1, {{sx + 1, sy - 2}, {sx - 8, sy - 6 + wy * 0.6}, {sx - 20, sy - 1 + wy}, {sx - 12, sy + 3}})
    poly(_G, p, W2, {{sx - 8, sy - 6 + wy * 0.6}, {sx - 20, sy - 1 + wy}, {sx - 16, sy + 1 + wy * 0.8}, {sx - 9, sy - 3 + wy * 0.5}})
    p(
        _G,
        W3,
        sx - 15,
        sy - 1 + wy * 0.85,
        3,
        1
    )
    p(
        _G,
        F0,
        sx - 12,
        sy + wy * 0.6,
        2,
        1
    )
    p(
        _G,
        F0,
        sx - 17,
        sy + 1 + wy * 0.8,
        1,
        1
    )
    p(
        _G,
        F3,
        sx - 4,
        sy - 3 + wy * 0.2,
        4,
        1
    )
end
SWG3 = function(____, c)
    local ____temp_77
    if c.m == "cheer" then
        ____temp_77 = ({{-25, -65}, {-35, -72}, {-22, -60}, {-30, -68}})[__IX(c.i)]
    else
        local ____temp_76
        if c.m == "atk" then
            ____temp_76 = ({{-130, -165}, {-15, 10}, {40, 75}, {65, -5}})[__IX(c.i)]
        else
            local ____temp_75
            if c.m == "walk" then
                ____temp_75 = {50 + c.sw * 10, -6 + c.sw * 6}
            else
                ____temp_75 = {52 + c.b * 3, -4 + c.b * 2}
            end
            ____temp_76 = ____temp_75
        end
        ____temp_77 = ____temp_76
    end
    return ____temp_77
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
    local ____temp_78
    if m == "atk" then
        ____temp_78 = ({-1, 3, 2, 1})[__IX(i)]
    else
        ____temp_78 = 0
    end
    local sp = ____temp_78
    local ____ja_79 = m == "atk"
    if __T(____ja_79) then
        local ____jo_80 = i == 1
        if not __T(____jo_80) then
            ____jo_80 = i == 2
        end
        ____ja_79 = ____jo_80
    end
    local late = ____ja_79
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
                if not __T(late) then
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
                        local ____temp_82
                        if r < 2 then
                            ____temp_82 = 3 - r
                        else
                            local ____temp_81
                            if r > 9 then
                                ____temp_81 = r - 9
                            else
                                ____temp_81 = 0
                            end
                            ____temp_82 = ____temp_81
                        end
                        local o = ____temp_82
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
                        local ____temp_84
                        if r < 3 then
                            ____temp_84 = 3 - r
                        else
                            local ____temp_83
                            if r > 8 then
                                ____temp_83 = r - 8
                            else
                                ____temp_83 = 0
                            end
                            ____temp_84 = ____temp_83
                        end
                        local o = ____temp_84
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
                if __T(late) then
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
    local ____temp_85
    if m == "atk" then
        ____temp_85 = ({-2, -1, -2, -1})[__IX(i)]
    else
        ____temp_85 = 0
    end
    local rc = ____temp_85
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
                local ____temp_87 = c.sh - 3
                local ____temp_86
                if c.m == "atk" then
                    ____temp_86 = ({0, 1, 1, 0})[__IX(c.i)]
                else
                    ____temp_86 = 0
                end
                local sy = ____temp_87 + ____temp_86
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
    local ____carMove_result_88 = carMove(_G, m, i)
    local dx = ____carMove_result_88.dx
    local dy = ____carMove_result_88.dy
    local ph = ____carMove_result_88.ph
    local ____temp_89
    if m == "atk" then
        ____temp_89 = ({0, 4, 2, 0})[__IX(i)]
    else
        ____temp_89 = 0
    end
    local rcl = ____temp_89
    local ____ja_90 = m == "atk"
    if __T(____ja_90) then
        ____ja_90 = i == 1
    end
    local fire = ____ja_90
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
            local ____temp_92 = 24 + k * 4
            local ____temp_91
            if k < 3 then
                ____temp_91 = y
            else
                ____temp_91 = 0
            end
            local yy = ____temp_92 + ____temp_91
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
    if __T(fire) then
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
    local S0 = "#4a5444"
    local S1 = "#6e7a64"
    local S2 = "#90a084"
    local H0 = "#5e4e3e"
    local H1 = "#8e7a62"
    local H2 = "#b4a084"
    local H3 = "#cfc0a2"
    local RP = "#6a4a2a"
    local ____temp_93
    if m == "walk" then
        ____temp_93 = {
            fb = ({-6, 0, 6, 0})[__IX(i)],
            ff = ({6, 0, -6, 0})[__IX(i)],
            lb = ({0, 3, 0, 0})[__IX(i)],
            lf = ({0, 0, 0, 3})[__IX(i)],
            bob = ({0, -1, 0, -1})[__IX(i)],
            sw = ({1, 0, -1, 0})[__IX(i)]
        }
    else
        ____temp_93 = f
    end
    local g = ____temp_93
    local function arms(____, c)
        local ____temp_95
        if c.m == "atk" then
            ____temp_95 = ({{-60, -80}, {20, 10}, {45, 30}, {25, 15}})[__IX(c.i)]
        else
            local ____temp_94
            if c.m == "walk" then
                ____temp_94 = ({{150, 20}, {100, 80}, {30, 150}, {80, 100}})[__IX(c.i)]
            else
                ____temp_94 = {60 + c.b * 4, 50 + c.b * 4}
            end
            ____temp_95 = ____temp_94
        end
        return ____temp_95
    end
    hum(
        _G,
        p,
        g,
        m,
        i,
        {
            lb = {"#3a3630", "#2a2622", "#2a221c", "#16110d"},
            lf = {"#4a453e", "#3a3630", "#3a2e24", "#1e1610"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    "#2a2420",
                    cx - 14,
                    ty - 4,
                    8,
                    12
                )
                p(
                    _G,
                    "#4a6a44",
                    cx - 13,
                    ty - 3,
                    6,
                    10
                )
                p(
                    _G,
                    "#8ad08a",
                    cx - 13,
                    ty - 1,
                    6,
                    7
                )
                p(
                    _G,
                    "#c8f8c0",
                    cx - 12,
                    ty - 1,
                    2,
                    5
                )
                p(
                    _G,
                    RP,
                    cx - 12,
                    ty - 6,
                    4,
                    2
                )
                p(
                    _G,
                    "#3a2a1a",
                    cx - 13,
                    ty - 4,
                    6,
                    1
                )
                local h = arm(
                    _G,
                    p,
                    cx - 1,
                    c.sh,
                    arms(_G, c)[1],
                    8,
                    H0,
                    H0,
                    S0
                )
                p(
                    _G,
                    S2,
                    __ADD(h.x, 1),
                    h.y - 1,
                    2,
                    1
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                do
                    local r = 0
                    while __LT(
                        r,
                        __ADD(c.th, 3)
                    ) do
                        local o = r < 3 and 2 or (r < 7 and 1 or 0)
                        p(
                            _G,
                            H1,
                            cx - 6 + o,
                            __ADD(ty, r),
                            13 - o,
                            1
                        )
                        p(
                            _G,
                            H0,
                            cx - 6 + o,
                            __ADD(ty, r),
                            2,
                            1
                        )
                        r = r + 1
                    end
                end
                for ____, x in ipairs({-5, -1, 3, 6}) do
                    p(
                        _G,
                        H0,
                        __ADD(cx, x),
                        __ADD(
                            __ADD(ty, c.th),
                            2
                        ),
                        2,
                        2
                    )
                end
                p(
                    _G,
                    H2,
                    __ADD(cx, 2),
                    __ADD(ty, 1),
                    3,
                    6
                )
                ln(
                    _G,
                    p,
                    RP,
                    cx - 6,
                    __ADD(ty, 1),
                    __ADD(cx, 6),
                    __ADD(ty, 8),
                    1
                )
                p(
                    _G,
                    RP,
                    cx - 6,
                    __ADD(ty, 8),
                    13,
                    1
                )
                p(
                    _G,
                    "#8a6a3a",
                    __ADD(cx, 1),
                    __ADD(ty, 8),
                    2,
                    2
                )
            end,
            head = function(____, c)
                local hx = __ADD(c.cx, 4)
                local hy = __ADD(c.hy, 2)
                p(
                    _G,
                    H1,
                    hx - 8,
                    __ADD(hy, 1),
                    16,
                    12
                )
                do
                    local r = 0
                    while r < 3 do
                        p(
                            _G,
                            H1,
                            hx - 8 + (3 - r),
                            hy - 2 + r,
                            16 - (3 - r) * 2,
                            1
                        )
                        r = r + 1
                    end
                end
                p(
                    _G,
                    H1,
                    hx - 4,
                    hy - 3,
                    8,
                    1
                )
                p(
                    _G,
                    H2,
                    hx - 3,
                    hy - 2,
                    7,
                    2
                )
                p(
                    _G,
                    H3,
                    hx - 2,
                    hy - 2,
                    4,
                    1
                )
                p(
                    _G,
                    H0,
                    hx - 8,
                    __ADD(hy, 1),
                    2,
                    12
                )
                p(
                    _G,
                    H0,
                    __ADD(hx, 6),
                    __ADD(hy, 1),
                    2,
                    10
                )
                p(
                    _G,
                    "#14161a",
                    hx - 3,
                    __ADD(hy, 1),
                    10,
                    11
                )
                p(
                    _G,
                    "#24282c",
                    hx - 2,
                    __ADD(hy, 2),
                    8,
                    9
                )
                p(
                    _G,
                    "#ff3a3a",
                    __ADD(hx, 3),
                    __ADD(hy, 4),
                    2,
                    2
                )
                p(
                    _G,
                    "#ffd0c0",
                    __ADD(hx, 3),
                    __ADD(hy, 4),
                    1,
                    1
                )
                p(
                    _G,
                    "#8a8678",
                    hx - 1,
                    __ADD(hy, 8),
                    7,
                    3
                )
                p(
                    _G,
                    "#14161a",
                    hx,
                    __ADD(hy, 9),
                    1,
                    1
                )
                p(
                    _G,
                    "#14161a",
                    __ADD(hx, 2),
                    __ADD(hy, 9),
                    1,
                    1
                )
                p(
                    _G,
                    "#14161a",
                    __ADD(hx, 4),
                    __ADD(hy, 9),
                    1,
                    1
                )
            end,
            post = function(____, c)
                local h = arm(
                    _G,
                    p,
                    __ADD(c.cx, 2),
                    c.sh,
                    arms(_G, c)[2],
                    8,
                    H1,
                    H2,
                    S1
                )
                p(
                    _G,
                    S2,
                    __ADD(h.x, 1),
                    h.y - 1,
                    2,
                    1
                )
                p(
                    _G,
                    S2,
                    __ADD(h.x, 1),
                    __ADD(h.y, 1),
                    2,
                    1
                )
            end
        }
    )
end
function drCrawl(self, p, f, m, i)
    local S0 = "#3a4a2e"
    local S1 = "#5e7a4a"
    local S2 = "#82a06a"
    local S3 = "#a8c490"
    local SK0 = "#a89c88"
    local SK1 = "#cfc4b0"
    local SK2 = "#e8e0d0"
    local M0 = "#2a2e32"
    local M1 = "#4e545a"
    local M2 = "#6e757c"
    local ____temp_96
    if m == "walk" then
        ____temp_96 = i
    else
        ____temp_96 = 0
    end
    local ph = ____temp_96
    local ____temp_97
    if m == "atk" then
        ____temp_97 = ({-2, 4, 3, 1})[__IX(i)]
    else
        ____temp_97 = 0
    end
    local lun = ____temp_97
    local ____temp_98
    if m == "idle" then
        ____temp_98 = ({0, 0, 1, 1})[__IX(i)]
    else
        ____temp_98 = 0
    end
    local b = ____temp_98
    local armD = OW(
        _G,
        function(____, sx, sy, k, c0, c1)
            local ex = __ADD(
                __ADD(sx, 5),
                ({3, 0, -2, 0})[__MOD(
                    __ADD(ph, k),
                    4
                ) + 1]
            )
            local ey = sy - 4 + ({0, 1, 0, -1})[__MOD(
                __ADD(ph, k),
                4
            ) + 1]
            local hx = __ADD(
                __ADD(
                    __ADD(sx, 10),
                    ({4, 1, -1, 1})[__MOD(
                        __ADD(ph, k),
                        4
                    ) + 1]
                ),
                lun
            )
            local hy = 31
            ln(
                _G,
                p,
                c0,
                sx,
                sy,
                ex,
                ey,
                4
            )
            ln(
                _G,
                p,
                c0,
                ex,
                ey,
                hx,
                hy,
                4
            )
            p(
                _G,
                c1,
                hx - 1,
                hy - 1,
                4,
                2
            )
            p(
                _G,
                S3,
                __ADD(hx, 2),
                hy,
                2,
                1
            )
        end
    )
    armD(
        _G,
        26 + lun,
        24 - b,
        2,
        S0,
        S1
    )
    do
        local x = 4
        while x <= 30 do
            local h = math.floor(6 + 3 * math.sin((x - 4) / 26 * math.pi) + 0.5)
            p(
                _G,
                S1,
                x + math.floor(lun * 0.5 + 0.5),
                31 - h - b,
                1,
                h
            )
            p(
                _G,
                S0,
                x + math.floor(lun * 0.5 + 0.5),
                31 - b - 1,
                1,
                1
            )
            x = x + 1
        end
    end
    p(
        _G,
        S2,
        12,
        24 - b,
        10,
        2
    )
    p(
        _G,
        S0,
        4,
        27 - b,
        4,
        4
    )
    p(
        _G,
        "#3a3028",
        6,
        29 - b,
        8,
        2
    )
    p(
        _G,
        "#1a1e14",
        12,
        13 - b,
        12,
        10
    )
    p(
        _G,
        "#5e6e3a",
        13,
        14 - b,
        10,
        8
    )
    p(
        _G,
        "#7a8c4c",
        13,
        14 - b,
        10,
        1
    )
    p(
        _G,
        "#b03a2a",
        13,
        18 - b,
        10,
        2
    )
    disc(
        _G,
        p,
        M1,
        16,
        12 - b,
        2
    )
    p(
        _G,
        M0,
        16,
        12 - b,
        1,
        1
    )
    local hx = 36 + lun
    local ____temp_100 = 15 - b
    local ____temp_99
    if m == "atk" then
        ____temp_99 = ({1, -2, -1, 0})[__IX(i)]
    else
        ____temp_99 = 0
    end
    local hy = ____temp_100 + ____temp_99
    p(
        _G,
        SK1,
        hx - 7,
        hy,
        14,
        12
    )
    p(
        _G,
        SK1,
        hx - 6,
        hy - 1,
        12,
        1
    )
    p(
        _G,
        SK0,
        hx - 7,
        hy + 1,
        2,
        11
    )
    p(
        _G,
        SK2,
        hx - 4,
        hy - 1,
        7,
        1
    )
    ln(
        _G,
        p,
        "#5a4a3a",
        hx - 5,
        hy + 2,
        hx - 1,
        hy,
        1
    )
    do
        local k = 0
        while k < 3 do
            p(
                _G,
                "#5a4a3a",
                hx - 4 + k * 1.5,
                hy,
                1,
                2
            )
            k = k + 1
        end
    end
    p(
        _G,
        "#140c0a",
        hx,
        hy + 3,
        3,
        3
    )
    p(
        _G,
        "#e8b030",
        hx + 1,
        hy + 4,
        1,
        1
    )
    p(
        _G,
        "#140c0a",
        hx + 4,
        hy + 3,
        2,
        2
    )
    p(
        _G,
        M0,
        hx - 1,
        hy + 6,
        9,
        6
    )
    p(
        _G,
        M1,
        hx,
        hy + 7,
        7,
        4
    )
    disc(
        _G,
        p,
        M0,
        hx + 1,
        hy + 10,
        2
    )
    disc(
        _G,
        p,
        M2,
        hx + 1,
        hy + 10,
        1
    )
    disc(
        _G,
        p,
        M0,
        hx + 6,
        hy + 10,
        2
    )
    disc(
        _G,
        p,
        M2,
        hx + 6,
        hy + 10,
        1
    )
    if m == "atk" and __GE(i, 1) and __LE(i, 2) then
        p(
            _G,
            "#2a0606",
            hx + 2,
            hy + 12,
            4,
            1
        )
    end
    armD(
        _G,
        28 + lun,
        25 - b,
        0,
        S1,
        S2
    )
end
function drSpit(self, p, f, m, i)
    local S0 = "#5a5e58"
    local S1 = "#8a8e86"
    local S2 = "#aeb2a8"
    local S3 = "#cfd2c8"
    local AC = "#b8ff50"
    local AC2 = "#6ad028"
    local AC0 = "#3a7a14"
    local T1 = "#4a4e52"
    local T0 = "#2e3236"
    local ____table___IX_result_102 = ({0, 1, 1, 0})[__IX(i)]
    local ____temp_101
    if m == "atk" then
        ____temp_101 = ({2, -1, -1, 0})[__IX(i)]
    else
        ____temp_101 = 0
    end
    local sac = ____table___IX_result_102 + ____temp_101
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            lb = {"#2e3236", "#202428", "#2a221c", "#16110d"},
            lf = {"#3e4246", "#2e3236", "#3a2e24", "#1e1610"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                local ____arm_105 = arm
                local ____array_104 = __TS__SparseArrayNew(_G, p, cx - 1, c.sh)
                local ____temp_103
                if c.m == "walk" then
                    ____temp_103 = 40 + c.sw * 15
                else
                    ____temp_103 = 50
                end
                __TS__SparseArrayPush(
                    ____array_104,
                    ____temp_103,
                    7,
                    T1,
                    T1,
                    S1
                )
                local h = ____arm_105(__TS__SparseArraySpread(____array_104))
                p(
                    _G,
                    S3,
                    __ADD(h.x, 1),
                    h.y,
                    2,
                    1
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                do
                    local r = 0
                    while __LT(
                        r,
                        __ADD(c.th, 1)
                    ) do
                        local o = r < 4 and 1 or 0
                        p(
                            _G,
                            T1,
                            cx - 5 + o,
                            __ADD(ty, r),
                            11,
                            1
                        )
                        p(
                            _G,
                            T0,
                            cx - 5 + o,
                            __ADD(ty, r),
                            2,
                            1
                        )
                        r = r + 1
                    end
                end
                p(
                    _G,
                    "#5e6266",
                    __ADD(cx, 2),
                    __ADD(ty, 2),
                    3,
                    4
                )
                for ____, x in ipairs({-4, 0, 3}) do
                    p(
                        _G,
                        T0,
                        __ADD(cx, x),
                        __ADD(ty, c.th),
                        2,
                        2
                    )
                end
                p(
                    _G,
                    AC2,
                    cx - 1,
                    __ADD(ty, 3),
                    1,
                    3
                )
                p(
                    _G,
                    AC,
                    cx - 1,
                    __ADD(ty, 6),
                    1,
                    1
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
                local back = c.m == "atk" and c.i == 0 and -2 or 0
                local hx = __ADD(
                    __ADD(
                        __ADD(c.cx, 3),
                        back
                    ),
                    c.m == "atk" and __GT(c.i, 0) and __LT(c.i, 3) and 2 or 0
                )
                local hy = c.hy
                p(
                    _G,
                    S1,
                    hx - 7,
                    hy,
                    15,
                    13
                )
                p(
                    _G,
                    S1,
                    hx - 6,
                    hy - 1,
                    13,
                    1
                )
                p(
                    _G,
                    S0,
                    hx - 7,
                    __ADD(hy, 1),
                    2,
                    12
                )
                p(
                    _G,
                    S2,
                    hx - 4,
                    hy - 1,
                    8,
                    1
                )
                p(
                    _G,
                    S3,
                    hx - 2,
                    hy,
                    3,
                    1
                )
                p(
                    _G,
                    AC2,
                    hx - 6,
                    hy - 1,
                    4,
                    2
                )
                p(
                    _G,
                    AC,
                    hx - 5,
                    hy - 2,
                    2,
                    1
                )
                p(
                    _G,
                    "#14160c",
                    hx - 1,
                    __ADD(hy, 3),
                    4,
                    4
                )
                p(
                    _G,
                    AC,
                    hx,
                    __ADD(hy, 4),
                    2,
                    2
                )
                p(
                    _G,
                    "#ffffff",
                    hx,
                    __ADD(hy, 4),
                    1,
                    1
                )
                p(
                    _G,
                    "#14160c",
                    __ADD(hx, 4),
                    __ADD(hy, 3),
                    3,
                    3
                )
                p(
                    _G,
                    AC,
                    __ADD(hx, 5),
                    __ADD(hy, 4),
                    1,
                    1
                )
                local ____ja_106 = c.m == "atk"
                if __T(____ja_106) then
                    ____ja_106 = __GE(c.i, 1)
                end
                local ____ja_107 = ____ja_106
                if __T(____ja_107) then
                    ____ja_107 = __LE(c.i, 2)
                end
                local op = ____ja_107
                p(
                    _G,
                    "#1a1206",
                    hx,
                    __ADD(hy, 8),
                    7,
                    __T(op) and 4 or 3
                )
                do
                    local k = 0
                    while k < 3 do
                        p(
                            _G,
                            "#d8d0a8",
                            __ADD(
                                __ADD(hx, 1),
                                k * 2
                            ),
                            __ADD(hy, 8),
                            1,
                            1
                        )
                        k = k + 1
                    end
                end
                p(
                    _G,
                    AC,
                    __ADD(hx, 2),
                    __ADD(hy, 10),
                    3,
                    __T(op) and 2 or 1
                )
                if __T(op) then
                    p(
                        _G,
                        AC,
                        __ADD(hx, 7),
                        __ADD(hy, 9),
                        4,
                        2
                    )
                    p(
                        _G,
                        AC2,
                        __ADD(hx, 10),
                        __ADD(hy, 10),
                        2,
                        1
                    )
                else
                    p(
                        _G,
                        AC,
                        __ADD(hx, 3),
                        __ADD(hy, 11),
                        1,
                        3
                    )
                    p(
                        _G,
                        AC2,
                        __ADD(hx, 3),
                        __ADD(hy, 14),
                        1,
                        1
                    )
                end
            end,
            post = function(____, c)
                local ____arm_111 = arm
                local ____array_110 = __TS__SparseArrayNew(
                    _G,
                    p,
                    __ADD(c.cx, 2),
                    c.sh
                )
                local ____temp_109
                if c.m == "atk" then
                    ____temp_109 = ({-30, 10, 30, 40})[__IX(c.i)]
                else
                    local ____temp_108
                    if c.m == "walk" then
                        ____temp_108 = 40 - c.sw * 15
                    else
                        ____temp_108 = 55
                    end
                    ____temp_109 = ____temp_108
                end
                __TS__SparseArrayPush(
                    ____array_110,
                    ____temp_109,
                    7,
                    T1,
                    S2,
                    S2
                )
                local h = ____arm_111(__TS__SparseArraySpread(____array_110))
                p(
                    _G,
                    AC,
                    h.x,
                    __ADD(h.y, 2),
                    1,
                    2
                )
                local cx = c.cx
                local ty = c.ty
                disc(
                    _G,
                    p,
                    AC0,
                    cx - 6,
                    ty - 3,
                    7 + sac
                )
                disc(
                    _G,
                    p,
                    AC2,
                    cx - 6,
                    ty - 3,
                    6 + sac
                )
                disc(
                    _G,
                    p,
                    AC,
                    cx - 7,
                    ty - 5,
                    3 + math.max(0, sac - 1)
                )
                p(
                    _G,
                    "#eaffc0",
                    cx - 9,
                    ty - 7,
                    2,
                    1
                )
                disc(
                    _G,
                    p,
                    AC0,
                    cx - 13,
                    __ADD(ty, 3),
                    3
                )
                disc(
                    _G,
                    p,
                    AC2,
                    cx - 13,
                    __ADD(ty, 3),
                    2
                )
                p(
                    _G,
                    "#eaffc0",
                    cx - 14,
                    __ADD(ty, 2),
                    1,
                    1
                )
                disc(
                    _G,
                    p,
                    AC0,
                    cx - 1,
                    ty - 10,
                    2
                )
                disc(
                    _G,
                    p,
                    AC2,
                    cx - 1,
                    ty - 10,
                    1
                )
                p(
                    _G,
                    "#eaffc0",
                    cx - 2,
                    ty - 11,
                    1,
                    1
                )
                p(
                    _G,
                    AC2,
                    cx - 12,
                    __ADD(ty, 6),
                    1,
                    3
                )
                p(
                    _G,
                    AC,
                    cx - 12,
                    __ADD(ty, 9),
                    1,
                    1
                )
                p(
                    _G,
                    AC2,
                    cx - 2,
                    __ADD(ty, 3),
                    1,
                    2
                )
            end
        }
    )
end
function drBrute(self, p, f, m, i)
    local ____temp_112
    if m == "atk" then
        ____temp_112 = ({-2, 4, 4, 1})[__IX(i)]
    else
        ____temp_112 = 0
    end
    local L = ____temp_112
    local ____temp_113
    if m == "walk" then
        ____temp_113 = ({0, 1, 0, 1})[__IX(i)]
    else
        ____temp_113 = f.bob
    end
    local b = ____temp_113
    local cx = 24 + L
    local ____temp_114
    if m == "walk" then
        ____temp_114 = ({1, 0, -1, 0})[__IX(i)]
    else
        ____temp_114 = 0
    end
    local sw = ____temp_114
    local F0 = "#3a4a2e"
    local F1 = "#5e7046"
    local F2 = "#80925e"
    local BE = "#c8bca8"
    local BE2 = "#e0d6c4"
    local BE0 = "#9a8e7a"
    local A0 = "#2a2e34"
    local A1 = "#585e66"
    local A2 = "#8a9096"
    local A3 = "#b4bac0"
    local ST = "#5a3a20"
    local ST2 = "#7a5432"
    local BL = "#8a2a22"
    local legB = OW(
        _G,
        function(____, x, off, lift, c0, c1)
            local foot = 46 - lift
            p(
                _G,
                c0,
                __ADD(
                    x,
                    math.floor(off * 0.4 + 0.5)
                ),
                __ADD(36, b),
                8,
                foot - 36 - b - 4
            )
            p(
                _G,
                c1,
                __ADD(x, off) - 1,
                foot - 5,
                10,
                5
            )
            p(
                _G,
                "#6a5a48",
                __ADD(x, off) - 1,
                foot - 5,
                10,
                1
            )
            p(
                _G,
                A0,
                __ADD(x, off) - 1,
                foot - 1,
                10,
                1
            )
        end
    )
    legB(
        _G,
        cx - 8,
        f.fb * 1.2 - L,
        f.lb,
        "#3a4234",
        "#3a3028"
    )
    local ____temp_116
    if m == "atk" then
        ____temp_116 = ({{-130, -150}, {-20, 10}, {40, 70}, {70, 30}})[__IX(i)]
    else
        local ____temp_115
        if m == "walk" then
            ____temp_115 = {70 - sw * 20, 80 + sw * 10}
        else
            ____temp_115 = {75 + b * 3, 85}
        end
        ____temp_116 = ____temp_115
    end
    local BA = ____temp_116
    local sx = cx - 12
    local sy = __ADD(24, b)
    local ex = sx + math.cos(BA[1] * D2R) * 8
    local ey = __ADD(
        sy,
        math.sin(BA[1] * D2R) * 8
    )
    local fx0 = ex + math.cos(BA[2] * D2R) * 6
    local fy0 = __ADD(
        ey,
        math.sin(BA[2] * D2R) * 6
    )
    olw(
        _G,
        function()
            ln(
                _G,
                p,
                F0,
                sx,
                sy,
                ex,
                ey,
                7
            )
            ln(
                _G,
                p,
                F0,
                ex,
                ey,
                fx0,
                fy0,
                6
            )
            disc(
                _G,
                p,
                F1,
                fx0,
                fy0,
                4
            )
        end
    )
    local ty = __ADD(18, b)
    p(
        _G,
        F1,
        cx - 13,
        ty,
        26,
        20
    )
    p(
        _G,
        F0,
        cx - 13,
        ty,
        4,
        20
    )
    p(
        _G,
        F2,
        cx + 7,
        __ADD(ty, 2),
        3,
        14
    )
    disc(
        _G,
        p,
        BE0,
        cx + 1,
        __ADD(ty, 11),
        9
    )
    disc(
        _G,
        p,
        BE,
        cx + 1,
        __ADD(ty, 10),
        8
    )
    p(
        _G,
        BE2,
        cx - 1,
        __ADD(ty, 4),
        6,
        2
    )
    for ____, ____value in ipairs({{-2, 12, 2}, {3, 14, 2}, {5, 9, 1}}) do
        local x = ____value[1]
        local y = ____value[2]
        local r = ____value[3]
        disc(
            _G,
            p,
            BL,
            cx + x,
            __ADD(ty, y),
            r
        )
        p(
            _G,
            "#b04a3a",
            cx + x - 1,
            __ADD(ty, y) - 1,
            1,
            1
        )
    end
    ln(
        _G,
        p,
        ST,
        cx - 12,
        ty,
        cx + 6,
        __ADD(ty, 10),
        2
    )
    ln(
        _G,
        p,
        ST2,
        cx - 12,
        ty - 1,
        cx + 6,
        __ADD(ty, 9),
        1
    )
    p(
        _G,
        "#1e140c",
        cx - 13,
        __ADD(ty, 17),
        26,
        4
    )
    p(
        _G,
        ST,
        cx - 12,
        __ADD(ty, 18),
        24,
        2
    )
    p(
        _G,
        A1,
        cx - 2,
        __ADD(ty, 17),
        6,
        4
    )
    p(
        _G,
        A3,
        cx - 1,
        __ADD(ty, 18),
        4,
        2
    )
    p(
        _G,
        A0,
        cx - 15,
        ty - 3,
        10,
        7
    )
    p(
        _G,
        A1,
        cx - 14,
        ty - 2,
        8,
        5
    )
    p(
        _G,
        A2,
        cx - 14,
        ty - 2,
        8,
        1
    )
    legB(
        _G,
        cx + 2,
        f.ff * 1.2,
        f.lf,
        "#4a5440",
        "#4a3a2c"
    )
    local ____temp_118 = cx + 6
    local ____temp_117
    if m == "atk" then
        ____temp_117 = ({0, 2, 2, 1})[__IX(i)]
    else
        ____temp_117 = 0
    end
    local hx = ____temp_118 + ____temp_117
    local hy = __ADD(3, b)
    p(
        _G,
        F1,
        hx - 4,
        __ADD(hy, 13),
        11,
        4
    )
    p(
        _G,
        "#2a0606",
        hx - 2,
        __ADD(hy, 14),
        8,
        2
    )
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                "#d8d0a8",
                hx - 1 + k * 2,
                __ADD(hy, 14),
                1,
                1
            )
            k = k + 1
        end
    end
    p(
        _G,
        A0,
        hx - 8,
        hy,
        17,
        14
    )
    p(
        _G,
        A1,
        hx - 7,
        __ADD(hy, 1),
        15,
        12
    )
    p(
        _G,
        A2,
        hx - 7,
        __ADD(hy, 1),
        15,
        2
    )
    p(
        _G,
        A3,
        hx - 5,
        __ADD(hy, 1),
        6,
        1
    )
    p(
        _G,
        A0,
        hx - 1,
        __ADD(hy, 4),
        10,
        7
    )
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                A3,
                hx + k * 2,
                __ADD(hy, 5),
                1,
                5
            )
            k = k + 1
        end
    end
    p(
        _G,
        "#ff3a3a",
        hx + 3,
        __ADD(hy, 7),
        2,
        1
    )
    disc(
        _G,
        p,
        A0,
        hx - 5,
        __ADD(hy, 7),
        2
    )
    disc(
        _G,
        p,
        A2,
        hx - 5,
        __ADD(hy, 7),
        1
    )
    for ____, ____value in ipairs({{-6, -3}, {-1, -4}, {4, -3}}) do
        local x = ____value[1]
        local y = ____value[2]
        p(
            _G,
            A0,
            hx + x,
            __ADD(hy, y),
            3,
            4
        )
        p(
            _G,
            A3,
            hx + x + 1,
            __ADD(hy, y),
            1,
            3
        )
    end
    local ____temp_120
    if m == "atk" then
        ____temp_120 = ({{-110, -90}, {10, 30}, {40, 60}, {60, 70}})[__IX(i)]
    else
        local ____temp_119
        if m == "walk" then
            ____temp_119 = {60 + sw * 20, 80 + sw * 20}
        else
            ____temp_119 = {65 + b * 3, 85}
        end
        ____temp_120 = ____temp_119
    end
    local FA = ____temp_120
    sx = cx + 10
    sy = __ADD(24, b)
    local e2x = sx + math.cos(FA[1] * D2R) * 8
    local e2y = __ADD(
        sy,
        math.sin(FA[1] * D2R) * 8
    )
    local fx = e2x + math.cos(FA[2] * D2R) * 7
    local fy = __ADD(
        e2y,
        math.sin(FA[2] * D2R) * 7
    )
    olw(
        _G,
        function()
            ln(
                _G,
                p,
                F1,
                sx,
                sy,
                e2x,
                e2y,
                7
            )
            ln(
                _G,
                p,
                A1,
                e2x,
                e2y,
                fx,
                fy,
                7
            )
            ln(
                _G,
                p,
                A2,
                e2x,
                e2y - 1,
                fx,
                fy - 1,
                2
            )
            disc(
                _G,
                p,
                F2,
                fx,
                fy,
                4
            )
            do
                local k = -2
                while k <= 2 do
                    p(
                        _G,
                        "#4a5a3a",
                        fx + k,
                        fy - 1,
                        1,
                        3
                    )
                    k = k + 2
                end
            end
        end
    )
    p(
        _G,
        A0,
        cx + 4,
        ty - 4,
        13,
        8
    )
    p(
        _G,
        A1,
        cx + 5,
        ty - 3,
        11,
        6
    )
    p(
        _G,
        A2,
        cx + 5,
        ty - 3,
        11,
        1
    )
    p(
        _G,
        A0,
        cx + 5,
        __ADD(ty, 1),
        11,
        1
    )
    for ____, x in ipairs({cx + 6, cx + 10, cx + 14}) do
        p(
            _G,
            A0,
            x,
            ty - 8,
            2,
            4
        )
        p(
            _G,
            A3,
            x,
            ty - 8,
            1,
            3
        )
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
    local F0 = "#34452a"
    local F1 = "#5a7046"
    local F2 = "#7c9260"
    local F3 = "#a0b484"
    local ST = "#1e140c"
    local BN = "#e0d8c4"
    local BN0 = "#b0a690"
    local TU0 = "#7a2a22"
    local TU = "#b0483a"
    local TU2 = "#d8806a"
    local PA0 = "#33373e"
    local PA = "#4e535c"
    local PA2 = "#6a707a"
    local SH = "#c8bcaa"
    local SH0 = "#8a3a30"
    local b = 0
    local fb = 0
    local ff = 0
    local lb = 0
    local lf = 0
    local sw = 0
    if m == "walk" then
        b = ({1, 0, 1, 0})[__IX(i)]
        sw = ({1, 0, -1, 0})[__IX(i)]
        local Wk = ({{-6, 6, 0, 0}, {0, 0, 4, 0}, {6, -6, 0, 0}, {0, 0, 0, 4}})[__IX(i)]
        fb = Wk[1]
        ff = Wk[2]
        lb = Wk[3]
        lf = Wk[4]
    elseif m == "idle" then
        b = ({0, 1, 2, 1})[__IX(i)]
    else
        b = ({-2, 3, 4, 1})[__IX(i)]
    end
    local legS = OW(
        _G,
        function(____, x, off, lift, c0, c1)
            local hip = 100 + b
            local knee = 120 - lift * 0.5
            local foot = 140 - lift
            cap(
                _G,
                p,
                c0,
                x,
                hip,
                __ADD(x, off * 0.5),
                knee,
                13,
                8
            )
            cap(
                _G,
                p,
                c1,
                x - 4,
                hip - 1,
                __ADD(x, off * 0.5) - 3,
                knee - 1,
                4,
                2
            )
            cap(
                _G,
                p,
                c0,
                __ADD(x, off * 0.5),
                knee,
                __ADD(x, off),
                foot - 12,
                8,
                10
            )
            do
                local k = 0
                while k < 5 do
                    p(
                        _G,
                        c0,
                        __ADD(x, off) - 10 + k * 4,
                        foot - 12,
                        3,
                        3 + __MOD(k, 2) * 2
                    )
                    k = k + 1
                end
            end
            do
                local k = 0
                while k < 3 do
                    p(
                        _G,
                        PA0,
                        __ADD(x, off * 0.5) - 6 + k * 5,
                        knee + 3 + __MOD(k, 2) * 3,
                        3,
                        3
                    )
                    k = k + 1
                end
            end
            cap(
                _G,
                p,
                F0,
                __ADD(x, off) - 6,
                foot - 6,
                __ADD(
                    __ADD(x, off),
                    8
                ),
                foot - 5,
                6,
                5
            )
            cap(
                _G,
                p,
                F1,
                __ADD(x, off) - 6,
                foot - 8,
                __ADD(
                    __ADD(x, off),
                    7
                ),
                foot - 7,
                3,
                2
            )
            do
                local k = 0
                while k < 3 do
                    p(
                        _G,
                        BN,
                        __ADD(
                            __ADD(
                                __ADD(x, off),
                                7
                            ),
                            k * 3
                        ),
                        foot - 2,
                        2,
                        2
                    )
                    k = k + 1
                end
            end
        end
    )
    local armF = OW(
        _G,
        function(____, sx, sy, a1, a2, front)
            local ex = __ADD(
                sx,
                math.cos(a1 * D2R) * 26
            )
            local ey = __ADD(
                sy,
                math.sin(a1 * D2R) * 26
            )
            local hx = __ADD(
                ex,
                math.cos(a2 * D2R) * 24
            )
            local hy = __ADD(
                ey,
                math.sin(a2 * D2R) * 24
            )
            cap(
                _G,
                p,
                F0,
                sx,
                sy,
                ex,
                ey,
                12,
                9
            )
            cap(
                _G,
                p,
                __T(front) and F1 or F0,
                sx - 1,
                sy - 1,
                ex - 1,
                ey - 1,
                10,
                7
            )
            if __T(front) then
                cap(
                    _G,
                    p,
                    F2,
                    __ADD(sx, 1),
                    sy - 3,
                    __ADD(ex, 1),
                    ey - 3,
                    4,
                    2
                )
            end
            cap(
                _G,
                p,
                F0,
                ex,
                ey,
                hx,
                hy,
                9,
                9
            )
            cap(
                _G,
                p,
                __T(front) and F1 or F0,
                ex - 1,
                ey - 1,
                hx - 1,
                hy - 1,
                7,
                7
            )
            if __T(front) then
                cap(
                    _G,
                    p,
                    F2,
                    ex,
                    ey - 2,
                    hx,
                    hy - 3,
                    2,
                    2
                )
            end
            disc(
                _G,
                p,
                F0,
                hx,
                hy,
                10
            )
            disc(
                _G,
                p,
                __T(front) and F1 or F0,
                hx - 1,
                hy - 1,
                8
            )
            if __T(front) then
                disc(
                    _G,
                    p,
                    F2,
                    hx - 2,
                    hy - 3,
                    4
                )
            end
            local ux = math.cos(a2 * D2R)
            local uy = math.sin(a2 * D2R)
            do
                local k = -1
                while k <= 1 do
                    local cx2 = __ADD(hx, ux * 9) - uy * k * 5
                    local cy2 = __ADD(
                        __ADD(hy, uy * 9),
                        ux * k * 5
                    )
                    p(
                        _G,
                        BN0,
                        cx2 - 1,
                        cy2 - 1,
                        3,
                        3
                    )
                    p(
                        _G,
                        BN,
                        cx2 - 1,
                        cy2 - 1,
                        1,
                        2
                    )
                    k = k + 1
                end
            end
        end
    )
    local ____temp_122
    if m == "atk" then
        ____temp_122 = ({{-60, -40}, {70, 80}, {80, 95}, {85, 95}})[__IX(i)]
    else
        local ____temp_121
        if m == "walk" then
            ____temp_121 = {95 - sw * 14, 100 - sw * 14}
        else
            ____temp_121 = {96 + b, 102}
        end
        ____temp_122 = ____temp_121
    end
    local BA = ____temp_122
    armF(
        _G,
        40,
        56 + b,
        BA[1],
        BA[2],
        false
    )
    legS(
        _G,
        50,
        fb,
        lb,
        PA0,
        PA
    )
    do
        local y = 36
        while y <= 98 do
            local t = (y - 36) / 62
            local ____temp_123
            if y < 46 then
                ____temp_123 = 24 + math.sqrt(math.max(0, (y - 36) / 10)) * 14
            else
                ____temp_123 = 38 - t * 10
            end
            local w = math.floor(____temp_123 + 0.5)
            local c = math.floor(60 + (98 - y) * 0.12 + 0.5)
            p(
                _G,
                F1,
                c - w,
                y + b,
                w * 2,
                1
            )
            p(
                _G,
                F0,
                c - w,
                y + b,
                math.floor(w * 0.38 + 0.5),
                1
            )
            if y < 84 then
                p(
                    _G,
                    F2,
                    c + math.floor(w * 0.05 + 0.5),
                    y + b,
                    math.floor(w * 0.55 + 0.5),
                    1
                )
            end
            y = y + 1
        end
    end
    ln(
        _G,
        p,
        F0,
        70,
        56 + b,
        74,
        80 + b,
        1
    )
    ln(
        _G,
        p,
        F0,
        64,
        62 + b,
        80,
        62 + b,
        1
    )
    ln(
        _G,
        p,
        F3,
        70,
        46 + b,
        90,
        50 + b,
        1
    )
    ln(
        _G,
        p,
        F0,
        58,
        70 + b,
        58,
        84 + b,
        1
    )
    do
        local y = 80
        while y <= 95 do
            local w = math.floor(28 - (y - 80) * 0.2 + 0.5)
            p(
                _G,
                SH,
                61 - w,
                y + b,
                w * 2,
                1
            )
            y = y + 1
        end
    end
    do
        local x = 34
        while x <= 88 do
            p(
                _G,
                SH0,
                x,
                80 + b,
                2,
                16
            )
            x = x + 4
        end
    end
    do
        local x = 34
        while x <= 86 do
            p(
                _G,
                F1,
                x,
                79 + b,
                3,
                2 + __MOD(x / 6, 2) * 2
            )
            x = x + 6
        end
    end
    for ____, x in ipairs({38, 52, 66, 82}) do
        p(
            _G,
            F1,
            x,
            76 + b,
            4,
            4
        )
    end
    p(
        _G,
        BN0,
        62,
        80 + b,
        10,
        1
    )
    p(
        _G,
        BN0,
        62,
        83 + b,
        10,
        1
    )
    p(
        _G,
        "#2a1a0e",
        30,
        94 + b,
        62,
        6
    )
    p(
        _G,
        "#5a3a20",
        31,
        95 + b,
        60,
        3
    )
    p(
        _G,
        "#8a8e94",
        60,
        94 + b,
        9,
        6
    )
    p(
        _G,
        "#2a1a0e",
        62,
        96 + b,
        5,
        2
    )
    do
        local k = 0
        while k < 6 do
            local bx = 30 + k * 8
            local by = math.floor(44 - math.sin(k / 5 * math.pi) * 6 - k * 1.2 + 0.5) + b
            poly(
                _G,
                p,
                "#7a705e",
                {
                    {bx - 4, by + 5},
                    {bx + 4, by + 5},
                    {
                        bx - 1,
                        by - 13 - __MOD(k, 2) * 5
                    }
                }
            )
            poly(
                _G,
                p,
                BN,
                {
                    {bx - 2, by + 4},
                    {bx + 2, by + 4},
                    {
                        bx - 1,
                        by - 11 - __MOD(k, 2) * 5
                    }
                }
            )
            k = k + 1
        end
    end
    disc(
        _G,
        p,
        TU0,
        34,
        60 + b,
        16
    )
    disc(
        _G,
        p,
        TU,
        33,
        59 + b,
        14
    )
    for ____, ____value in ipairs({
        {26, 52, 5},
        {38, 54, 4},
        {30, 66, 5},
        {40, 64, 3},
        {22, 60, 3}
    }) do
        local x = ____value[1]
        local y = ____value[2]
        local r = ____value[3]
        disc(
            _G,
            p,
            TU0,
            x,
            y + b,
            r
        )
        disc(
            _G,
            p,
            TU2,
            x - 1,
            y - 1 + b,
            r - 2
        )
    end
    do
        local k = 0
        while k < 6 do
            ln(
                _G,
                p,
                TU0,
                26 + k * 3,
                74 + b,
                24 + k * 3,
                84 + b,
                1
            )
            k = k + 1
        end
    end
    for ____, v in ipairs({
        {{46, 56}, {54, 54}, {60, 50}, {64, 51}},
        {{54, 54}, {57, 58}},
        {{47, 63}, {54, 66}, {58, 72}, {57, 77}},
        {{54, 66}, {60, 65}},
        {{42, 46}, {46, 41}, {50, 40}},
        {{30, 74}, {33, 79}},
        {{20, 64}, {16, 70}}
    }) do
        do
            local k = 1
            while k < #v do
                ln(
                    _G,
                    p,
                    "#8a2a24",
                    v[k][1],
                    v[k][2] + b,
                    v[k + 1][1],
                    v[k + 1][2] + b,
                    1
                )
                k = k + 1
            end
        end
    end
    for ____, ____value in ipairs({{53, 46, 5}, {52, 70, 4}}) do
        local x = ____value[1]
        local y = ____value[2]
        local r = ____value[3]
        disc(
            _G,
            p,
            TU0,
            x,
            y + b,
            r
        )
        disc(
            _G,
            p,
            TU,
            x - 1,
            y - 1 + b,
            r - 1
        )
        disc(
            _G,
            p,
            TU2,
            x - 2,
            y - 2 + b,
            math.max(1, r - 3)
        )
    end
    legS(
        _G,
        78,
        ff,
        lf,
        PA,
        PA2
    )
    local ____temp_124
    if m == "atk" then
        ____temp_124 = ({0, 4, 4, 2})[__IX(i)]
    else
        ____temp_124 = 0
    end
    local hx = 92 + ____temp_124
    local ____temp_126 = 40 + b
    local ____temp_125
    if m == "atk" then
        ____temp_125 = ({-2, 2, 3, 1})[__IX(i)]
    else
        ____temp_125 = 0
    end
    local hy = ____temp_126 + ____temp_125
    do
        local y = -15
        while y <= 15 do
            local w = math.floor(16 * math.sqrt(1 - (y / 15.5) ^ 2) + 0.5)
            p(
                _G,
                F1,
                hx - w,
                hy + y,
                w * 2,
                1
            )
            p(
                _G,
                F0,
                hx - w,
                hy + y,
                math.floor(w * 0.35 + 0.5),
                1
            )
            if y < 3 then
                p(
                    _G,
                    F2,
                    hx - math.floor(w * 0.15 + 0.5),
                    hy + y,
                    math.floor(w * 0.7 + 0.5),
                    1
                )
            end
            y = y + 1
        end
    end
    do
        local k = 0
        while k < 5 do
            p(
                _G,
                F0,
                hx - 9 + k * 4,
                hy - 12 + __MOD(k, 2),
                2,
                2
            )
            k = k + 1
        end
    end
    p(
        _G,
        F0,
        hx + 2,
        hy - 8,
        13,
        3
    )
    p(
        _G,
        "#140a06",
        hx + 4,
        hy - 5,
        9,
        6
    )
    p(
        _G,
        "#ff3a3a",
        hx + 6,
        hy - 4,
        5,
        3
    )
    p(
        _G,
        m == "atk" and "#ffffff" or "#ffd0c0",
        hx + 7,
        hy - 4,
        2,
        1
    )
    local op = m == "atk" and (i == 1 or i == 2) and 3 or 0
    p(
        _G,
        F0,
        hx - 1,
        hy + 3,
        19,
        10 + op
    )
    p(
        _G,
        "#2a0606",
        hx + 1,
        hy + 5,
        16,
        5 + op
    )
    do
        local k = 0
        while k < 5 do
            p(
                _G,
                BN,
                hx + 2 + k * 3,
                hy + 5,
                2,
                2 + __MOD(k, 2)
            )
            p(
                _G,
                BN,
                hx + 2 + k * 3,
                hy + 8 + op,
                2,
                2
            )
            k = k + 1
        end
    end
    local ____temp_128
    if m == "atk" then
        ____temp_128 = ({{-130, -110}, {-10, 20}, {40, 70}, {70, 85}})[__IX(i)]
    else
        local ____temp_127
        if m == "walk" then
            ____temp_127 = {84 + sw * 12, 92 + sw * 12}
        else
            ____temp_127 = {84 + b, 92}
        end
        ____temp_128 = ____temp_127
    end
    local FA = ____temp_128
    armF(
        _G,
        84,
        56 + b,
        FA[1],
        FA[2],
        true
    )
end
function drHazmat(self, p, f, m, i)
    local Y0 = "#5e4c14"
    local Y1 = "#94802a"
    local Y2 = "#bea53e"
    local Y3 = "#dcc66a"
    local BL = "#7a2a1a"
    local BL2 = "#9a3a22"
    local M0 = "#141618"
    local M1 = "#2a2d30"
    local M2 = "#464a4e"
    local GL = "#3a3c3e"
    local GL2 = "#5a5c5e"
    local RE = "#ff3a2a"
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            lb = {"#7a6a22", "#5e4c14", "#2a2620", "#16130f"},
            lf = {"#94802a", "#6e5a1a", "#36302a", "#1e1a14"},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    "#1c1e16",
                    cx - 14,
                    ty - 6,
                    10,
                    15
                )
                p(
                    _G,
                    "#4e5a36",
                    cx - 13,
                    ty - 5,
                    8,
                    13
                )
                p(
                    _G,
                    "#6a5a36",
                    cx - 12,
                    ty - 3,
                    3,
                    3
                )
                p(
                    _G,
                    "#3a4426",
                    cx - 9,
                    __ADD(ty, 1),
                    3,
                    4
                )
                p(
                    _G,
                    "#6e7a4a",
                    cx - 13,
                    ty - 5,
                    8,
                    1
                )
                p(
                    _G,
                    "#7a3a2a",
                    cx - 11,
                    __ADD(ty, 4),
                    2,
                    2
                )
                p(
                    _G,
                    "#1c1210",
                    cx - 16,
                    ty - 11,
                    7,
                    8
                )
                p(
                    _G,
                    "#8a3424",
                    cx - 15,
                    ty - 10,
                    5,
                    6
                )
                p(
                    _G,
                    "#b04a32",
                    cx - 15,
                    ty - 10,
                    2,
                    6
                )
                p(
                    _G,
                    "#5a2014",
                    cx - 15,
                    ty - 5,
                    5,
                    1
                )
                p(
                    _G,
                    "#6a6e72",
                    cx - 14,
                    ty - 12,
                    3,
                    2
                )
                local ____arm_131 = arm
                local ____array_130 = __TS__SparseArrayNew(_G, p, cx - 1, c.sh)
                local ____temp_129
                if c.m == "walk" then
                    ____temp_129 = 50 + c.sw * 15
                else
                    ____temp_129 = 60
                end
                __TS__SparseArrayPush(
                    ____array_130,
                    ____temp_129,
                    7,
                    Y0,
                    Y0,
                    GL
                )
                local h = ____arm_131(__TS__SparseArraySpread(____array_130))
                p(
                    _G,
                    GL2,
                    h.x - 1,
                    h.y - 1,
                    2,
                    1
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                do
                    local r = 0
                    while __LT(
                        r,
                        __ADD(c.th, 1)
                    ) do
                        local o = r < 2 and 1 or 0
                        p(
                            _G,
                            Y1,
                            cx - 6 + o,
                            __ADD(ty, r),
                            13 - o,
                            1
                        )
                        p(
                            _G,
                            Y0,
                            cx - 6 + o,
                            __ADD(ty, r),
                            2,
                            1
                        )
                        r = r + 1
                    end
                end
                p(
                    _G,
                    Y2,
                    __ADD(cx, 2),
                    __ADD(ty, 2),
                    3,
                    c.th - 3
                )
                p(
                    _G,
                    Y3,
                    __ADD(cx, 2),
                    __ADD(ty, 2),
                    1,
                    3
                )
                p(
                    _G,
                    M1,
                    cx - 6,
                    __ADD(ty, 5),
                    13,
                    2
                )
                p(
                    _G,
                    M2,
                    __ADD(cx, 1),
                    __ADD(ty, 5),
                    2,
                    2
                )
                p(
                    _G,
                    BL,
                    cx - 3,
                    __ADD(ty, 2),
                    3,
                    2
                )
                p(
                    _G,
                    BL2,
                    cx - 3,
                    __ADD(ty, 2),
                    1,
                    1
                )
                p(
                    _G,
                    BL,
                    __ADD(cx, 3),
                    __ADD(ty, 8),
                    2,
                    3
                )
                p(
                    _G,
                    BL,
                    cx - 5,
                    __ADD(ty, 9),
                    2,
                    2
                )
                for ____, x in ipairs({-5, -1, 4}) do
                    p(
                        _G,
                        Y0,
                        __ADD(cx, x),
                        __ADD(ty, c.th),
                        2,
                        2
                    )
                end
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
                local hx = __ADD(
                    __ADD(c.cx, 3),
                    c.m == "atk" and __GT(c.i, 0) and __LT(c.i, 3) and 2 or 0
                )
                local hy = c.hy
                p(
                    _G,
                    Y1,
                    hx - 9,
                    __ADD(hy, 1),
                    18,
                    14
                )
                do
                    local r = 0
                    while r < 3 do
                        p(
                            _G,
                            Y1,
                            hx - 9 + (3 - r),
                            hy - 2 + r,
                            18 - (3 - r) * 2,
                            1
                        )
                        r = r + 1
                    end
                end
                p(
                    _G,
                    Y1,
                    hx - 5,
                    hy - 3,
                    10,
                    1
                )
                p(
                    _G,
                    Y0,
                    hx - 9,
                    __ADD(hy, 3),
                    2,
                    12
                )
                p(
                    _G,
                    Y2,
                    hx - 5,
                    hy - 2,
                    9,
                    2
                )
                p(
                    _G,
                    Y3,
                    hx - 3,
                    hy - 2,
                    4,
                    1
                )
                p(
                    _G,
                    Y0,
                    hx - 8,
                    __ADD(hy, 13),
                    16,
                    2
                )
                p(
                    _G,
                    "#3a3010",
                    hx - 3,
                    __ADD(hy, 1),
                    1,
                    1
                )
                p(
                    _G,
                    "#3a3010",
                    hx - 1,
                    hy,
                    2,
                    1
                )
                p(
                    _G,
                    "#3a3010",
                    __ADD(hx, 2),
                    __ADD(hy, 1),
                    1,
                    1
                )
                p(
                    _G,
                    "#3a3010",
                    hx - 1,
                    __ADD(hy, 2),
                    2,
                    1
                )
                p(
                    _G,
                    M0,
                    hx - 3,
                    __ADD(hy, 3),
                    11,
                    11
                )
                p(
                    _G,
                    M1,
                    hx - 2,
                    __ADD(hy, 4),
                    9,
                    9
                )
                p(
                    _G,
                    M2,
                    hx - 2,
                    __ADD(hy, 4),
                    9,
                    1
                )
                for ____, ex in ipairs({
                    hx - 1,
                    __ADD(hx, 4)
                }) do
                    p(
                        _G,
                        M0,
                        ex - 1,
                        __ADD(hy, 5),
                        4,
                        4
                    )
                    p(
                        _G,
                        RE,
                        ex,
                        __ADD(hy, 6),
                        2,
                        2
                    )
                    p(
                        _G,
                        "#ffb0a0",
                        ex,
                        __ADD(hy, 6),
                        1,
                        1
                    )
                end
                disc(
                    _G,
                    p,
                    M0,
                    __ADD(hx, 6),
                    __ADD(hy, 11),
                    3
                )
                disc(
                    _G,
                    p,
                    M2,
                    __ADD(hx, 6),
                    __ADD(hy, 11),
                    2
                )
                p(
                    _G,
                    M0,
                    __ADD(hx, 5),
                    __ADD(hy, 10),
                    1,
                    1
                )
                p(
                    _G,
                    M0,
                    __ADD(hx, 7),
                    __ADD(hy, 11),
                    1,
                    1
                )
                p(
                    _G,
                    M0,
                    __ADD(hx, 6),
                    __ADD(hy, 12),
                    1,
                    1
                )
                p(
                    _G,
                    GL2,
                    __ADD(hx, 5),
                    __ADD(hy, 9),
                    2,
                    1
                )
                p(
                    _G,
                    BL,
                    hx - 8,
                    __ADD(hy, 7),
                    2,
                    3
                )
            end,
            post = function(____, c)
                local ____arm_135 = arm
                local ____array_134 = __TS__SparseArrayNew(
                    _G,
                    p,
                    __ADD(c.cx, 2),
                    c.sh
                )
                local ____temp_133
                if c.m == "atk" then
                    ____temp_133 = ({-40, 0, 25, 40})[__IX(c.i)]
                else
                    local ____temp_132
                    if c.m == "walk" then
                        ____temp_132 = 35 - c.sw * 15
                    else
                        ____temp_132 = 45
                    end
                    ____temp_133 = ____temp_132
                end
                __TS__SparseArrayPush(
                    ____array_134,
                    ____temp_133,
                    7,
                    Y1,
                    Y2,
                    GL
                )
                local h = ____arm_135(__TS__SparseArraySpread(____array_134))
                p(
                    _G,
                    GL,
                    h.x - 2,
                    h.y - 2,
                    5,
                    5
                )
                p(
                    _G,
                    GL2,
                    h.x - 1,
                    h.y - 2,
                    3,
                    1
                )
                p(
                    _G,
                    M0,
                    __ADD(h.x, 1),
                    __ADD(h.y, 1),
                    2,
                    1
                )
            end
        }
    )
end
function drMiner(self, p, f, m, i)
    local S0 = "#34502a"
    local S1 = "#5a843e"
    local S2 = "#7ea85a"
    local S3 = "#a2c47e"
    local H0 = "#24282c"
    local H1 = "#464c52"
    local H2 = "#6a7076"
    local H3 = "#8e949a"
    local C0 = "#1a6a72"
    local C1 = "#46e0e8"
    local C2 = "#d0fcff"
    local U0 = "#4a4e4c"
    local U1 = "#8a8e8a"
    local U2 = "#b8bcb6"
    local ____temp_136
    if m == "walk" then
        ____temp_136 = i
    else
        ____temp_136 = 0
    end
    local ph = ____temp_136
    local ____temp_137
    if m == "atk" then
        ____temp_137 = ({-2, 4, 3, 1})[__IX(i)]
    else
        ____temp_137 = 0
    end
    local lun = ____temp_137
    local ____temp_138
    if m == "idle" then
        ____temp_138 = ({0, 0, 1, 1})[__IX(i)]
    else
        ____temp_138 = 0
    end
    local b = ____temp_138
    local armD = OW(
        _G,
        function(____, sx, sy, k, c0, c1)
            local ex = __ADD(
                __ADD(sx, 5),
                ({3, 0, -2, 0})[__MOD(
                    __ADD(ph, k),
                    4
                ) + 1]
            )
            local ey = sy - 3 + ({0, 1, 0, -1})[__MOD(
                __ADD(ph, k),
                4
            ) + 1]
            local hx = __ADD(
                __ADD(
                    __ADD(sx, 11),
                    ({4, 1, -1, 1})[__MOD(
                        __ADD(ph, k),
                        4
                    ) + 1]
                ),
                lun
            )
            local hy = 31
            ln(
                _G,
                p,
                c0,
                sx,
                sy,
                ex,
                ey,
                4
            )
            ln(
                _G,
                p,
                c1,
                ex,
                ey,
                hx,
                hy,
                4
            )
            p(
                _G,
                c1,
                hx - 1,
                hy - 1,
                5,
                2
            )
            p(
                _G,
                S3,
                __ADD(hx, 3),
                hy,
                2,
                1
            )
            p(
                _G,
                S3,
                __ADD(hx, 3),
                hy - 1,
                1,
                1
            )
        end
    )
    armD(
        _G,
        22 + lun,
        23 - b,
        2,
        U0,
        S0
    )
    p(
        _G,
        "#16181a",
        8,
        14 - b,
        13,
        8
    )
    p(
        _G,
        H1,
        9,
        15 - b,
        11,
        6
    )
    p(
        _G,
        H2,
        9,
        15 - b,
        11,
        1
    )
    p(
        _G,
        H0,
        9,
        20 - b,
        11,
        1
    )
    p(
        _G,
        C1,
        11,
        17 - b,
        2,
        2
    )
    p(
        _G,
        C2,
        11,
        17 - b,
        1,
        1
    )
    p(
        _G,
        H3,
        19,
        15 - b,
        1,
        5
    )
    ln(
        _G,
        p,
        "#2a2e30",
        20,
        16 - b,
        27,
        20 - b,
        2
    )
    do
        local x = 4
        while x <= 29 do
            local h = math.floor(6 + 3 * math.sin((x - 4) / 25 * math.pi) + 0.5)
            p(
                _G,
                U1,
                x + math.floor(lun * 0.5 + 0.5),
                31 - h - b,
                1,
                h
            )
            p(
                _G,
                U0,
                x + math.floor(lun * 0.5 + 0.5),
                31 - b - 1,
                1,
                1
            )
            x = x + 1
        end
    end
    p(
        _G,
        U2,
        9,
        23 - b,
        12,
        2
    )
    p(
        _G,
        C1,
        13,
        26 - b,
        9,
        1
    )
    p(
        _G,
        C0,
        13,
        27 - b,
        9,
        1
    )
    p(
        _G,
        S1,
        5,
        26 - b,
        4,
        3
    )
    p(
        _G,
        U0,
        19,
        27 - b,
        1,
        4
    )
    p(
        _G,
        "#3a3028",
        4,
        29 - b,
        8,
        2
    )
    p(
        _G,
        "#7a2a1a",
        16,
        24 - b,
        2,
        2
    )
    local hx = 34 + lun
    local ____temp_140 = 10 - b
    local ____temp_139
    if m == "atk" then
        ____temp_139 = ({1, -2, -1, 0})[__IX(i)]
    else
        ____temp_139 = 0
    end
    local hy = ____temp_140 + ____temp_139
    p(
        _G,
        S1,
        hx - 7,
        hy + 2,
        15,
        14
    )
    p(
        _G,
        S1,
        hx - 6,
        hy + 16,
        13,
        1
    )
    p(
        _G,
        S0,
        hx - 7,
        hy + 3,
        2,
        12
    )
    p(
        _G,
        S2,
        hx + 4,
        hy + 4,
        3,
        8
    )
    p(
        _G,
        S3,
        hx + 5,
        hy + 4,
        1,
        3
    )
    p(
        _G,
        H0,
        hx - 9,
        hy - 4,
        17,
        7
    )
    p(
        _G,
        H1,
        hx - 8,
        hy - 3,
        15,
        5
    )
    p(
        _G,
        H2,
        hx - 7,
        hy - 3,
        12,
        1
    )
    p(
        _G,
        H3,
        hx - 5,
        hy - 3,
        4,
        1
    )
    p(
        _G,
        H0,
        hx - 10,
        hy + 2,
        20,
        2
    )
    p(
        _G,
        H2,
        hx - 9,
        hy + 2,
        18,
        1
    )
    disc(
        _G,
        p,
        H0,
        hx + 5,
        hy - 1,
        3
    )
    disc(
        _G,
        p,
        C0,
        hx + 5,
        hy - 1,
        2
    )
    p(
        _G,
        C1,
        hx + 4,
        hy - 2,
        3,
        2
    )
    p(
        _G,
        C2,
        hx + 4,
        hy - 2,
        1,
        1
    )
    p(
        _G,
        "#14100c",
        hx - 3,
        hy + 6,
        4,
        4
    )
    p(
        _G,
        "#e8e0a0",
        hx - 2,
        hy + 7,
        2,
        2
    )
    p(
        _G,
        "#ffffff",
        hx - 2,
        hy + 7,
        1,
        1
    )
    p(
        _G,
        "#14100c",
        hx + 3,
        hy + 6,
        4,
        4
    )
    p(
        _G,
        "#e8e0a0",
        hx + 4,
        hy + 7,
        2,
        2
    )
    local ____ja_141 = m == "atk"
    if __T(____ja_141) then
        ____ja_141 = __GE(i, 1)
    end
    local ____ja_142 = ____ja_141
    if __T(____ja_142) then
        ____ja_142 = __LE(i, 2)
    end
    local op = ____ja_142
    p(
        _G,
        "#2a0a08",
        hx - 2,
        hy + 11,
        9,
        __T(op) and 5 or 4
    )
    p(
        _G,
        "#a83a2a",
        hx - 1,
        hy + 13 + (__T(op) and 1 or 0),
        6,
        1
    )
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                "#d8d0a8",
                hx - 1 + k * 2,
                hy + 11,
                1,
                1
            )
            k = k + 1
        end
    end
    p(
        _G,
        S0,
        hx - 4,
        hy + 3,
        2,
        1
    )
    armD(
        _G,
        25 + lun,
        25 - b,
        0,
        U1,
        S1
    )
end
function drToxic(self, p, f, m, i)
    local A0 = "#121416"
    local A1 = "#26292c"
    local A2 = "#3e4246"
    local A3 = "#5a5f64"
    local G0 = "#2a6a10"
    local G1 = "#58c020"
    local G2 = "#9cf04a"
    local G3 = "#e0ffb0"
    local SK = "#7a8a6a"
    local SK0 = "#56644a"
    local glo = ({0, 1, 1, 0})[__IX(i)]
    hum(
        _G,
        p,
        f,
        m,
        i,
        {
            lb = {A2, A1, "#22201c", A0},
            lf = {A3, A2, "#2e2a24", A1},
            pre = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    A0,
                    cx - 15,
                    ty - 14,
                    12,
                    20
                )
                p(
                    _G,
                    A0,
                    cx - 14,
                    ty - 15,
                    10,
                    1
                )
                p(
                    _G,
                    A0,
                    cx - 14,
                    __ADD(ty, 6),
                    10,
                    1
                )
                p(
                    _G,
                    A2,
                    cx - 14,
                    ty - 15,
                    10,
                    3
                )
                p(
                    _G,
                    A3,
                    cx - 13,
                    ty - 15,
                    8,
                    1
                )
                p(
                    _G,
                    A2,
                    cx - 14,
                    __ADD(ty, 4),
                    10,
                    3
                )
                p(
                    _G,
                    G0,
                    cx - 14,
                    ty - 12,
                    10,
                    16
                )
                p(
                    _G,
                    G1,
                    cx - 13,
                    ty - 11 + glo,
                    8,
                    14 - glo
                )
                p(
                    _G,
                    G2,
                    cx - 13,
                    ty - 11 + glo,
                    2,
                    13 - glo
                )
                p(
                    _G,
                    G3,
                    cx - 12,
                    ty - 10 + glo,
                    1,
                    4
                )
                p(
                    _G,
                    G0,
                    cx - 6,
                    ty - 11,
                    1,
                    14
                )
                p(
                    _G,
                    A3,
                    cx - 11,
                    ty - 18,
                    4,
                    3
                )
                p(
                    _G,
                    A1,
                    cx - 10,
                    ty - 19,
                    2,
                    1
                )
                ln(
                    _G,
                    p,
                    A1,
                    cx - 3,
                    ty - 8,
                    __ADD(cx, 2),
                    ty - 4,
                    2
                )
                p(
                    _G,
                    G1,
                    cx - 13,
                    __ADD(ty, 7),
                    1,
                    3
                )
                p(
                    _G,
                    G2,
                    cx - 13,
                    __ADD(ty, 10),
                    1,
                    1
                )
                local ____arm_145 = arm
                local ____array_144 = __TS__SparseArrayNew(_G, p, cx - 1, c.sh)
                local ____temp_143
                if c.m == "walk" then
                    ____temp_143 = 50 + c.sw * 15
                else
                    ____temp_143 = 60
                end
                __TS__SparseArrayPush(
                    ____array_144,
                    ____temp_143,
                    7,
                    A1,
                    A1,
                    SK0
                )
                local h = ____arm_145(__TS__SparseArraySpread(____array_144))
                p(
                    _G,
                    SK,
                    h.x - 1,
                    h.y,
                    2,
                    1
                )
            end,
            body = function(____, c)
                local cx = c.cx
                local ty = c.ty
                p(
                    _G,
                    A1,
                    cx - 7,
                    ty,
                    15,
                    __ADD(c.th, 1)
                )
                p(
                    _G,
                    A0,
                    cx - 7,
                    ty,
                    2,
                    __ADD(c.th, 1)
                )
                p(
                    _G,
                    A2,
                    cx - 4,
                    __ADD(ty, 1),
                    9,
                    4
                )
                p(
                    _G,
                    A3,
                    cx - 4,
                    __ADD(ty, 1),
                    9,
                    1
                )
                p(
                    _G,
                    A2,
                    cx - 4,
                    __ADD(ty, 6),
                    9,
                    3
                )
                p(
                    _G,
                    G1,
                    cx - 1,
                    __ADD(ty, 2),
                    3,
                    1
                )
                p(
                    _G,
                    G1,
                    __ADD(cx, 1),
                    __ADD(ty, 5),
                    1,
                    4
                )
                p(
                    _G,
                    G2,
                    __ADD(cx, 1),
                    __ADD(ty, 9),
                    1,
                    1
                )
                p(
                    _G,
                    G0,
                    __ADD(cx, 5),
                    __ADD(ty, 3),
                    1,
                    5
                )
                for ____, x in ipairs({-6, -2, 3}) do
                    p(
                        _G,
                        A0,
                        __ADD(cx, x),
                        __ADD(ty, c.th),
                        2,
                        2
                    )
                end
                p(
                    _G,
                    "#1a1a18",
                    cx - 6,
                    35,
                    13,
                    1
                )
            end,
            head = function(____, c)
                local hx = __ADD(
                    __ADD(c.cx, 3),
                    c.m == "atk" and __GT(c.i, 0) and __LT(c.i, 3) and 2 or 0
                )
                local hy = c.hy
                p(
                    _G,
                    A0,
                    hx - 8,
                    hy,
                    17,
                    14
                )
                p(
                    _G,
                    A0,
                    hx - 7,
                    hy - 1,
                    15,
                    1
                )
                p(
                    _G,
                    A0,
                    hx - 6,
                    hy - 2,
                    13,
                    1
                )
                p(
                    _G,
                    A0,
                    hx - 4,
                    hy - 3,
                    9,
                    1
                )
                p(
                    _G,
                    A1,
                    hx - 7,
                    hy,
                    15,
                    13
                )
                p(
                    _G,
                    A1,
                    hx - 6,
                    hy - 1,
                    13,
                    1
                )
                p(
                    _G,
                    A1,
                    hx - 4,
                    hy - 2,
                    9,
                    1
                )
                p(
                    _G,
                    A2,
                    hx - 5,
                    hy - 1,
                    11,
                    2
                )
                p(
                    _G,
                    A3,
                    hx - 3,
                    hy - 2,
                    5,
                    1
                )
                p(
                    _G,
                    A0,
                    hx - 6,
                    __ADD(hy, 3),
                    15,
                    4
                )
                p(
                    _G,
                    G1,
                    hx - 5,
                    __ADD(hy, 4),
                    13,
                    2
                )
                p(
                    _G,
                    G3,
                    hx - 4,
                    __ADD(hy, 4),
                    4,
                    1
                )
                p(
                    _G,
                    G2,
                    __ADD(hx, 5),
                    __ADD(hy, 4),
                    2,
                    1
                )
                p(
                    _G,
                    A0,
                    hx - 1,
                    __ADD(hy, 8),
                    10,
                    6
                )
                p(
                    _G,
                    A2,
                    hx,
                    __ADD(hy, 9),
                    8,
                    4
                )
                disc(
                    _G,
                    p,
                    A0,
                    __ADD(hx, 3),
                    __ADD(hy, 12),
                    2
                )
                disc(
                    _G,
                    p,
                    A3,
                    __ADD(hx, 3),
                    __ADD(hy, 12),
                    1
                )
                p(
                    _G,
                    G1,
                    __ADD(hx, 7),
                    __ADD(hy, 12),
                    2,
                    3
                )
                p(
                    _G,
                    G2,
                    __ADD(hx, 8),
                    __ADD(hy, 15),
                    1,
                    2
                )
                p(
                    _G,
                    A3,
                    hx - 8,
                    __ADD(hy, 5),
                    2,
                    4
                )
            end,
            post = function(____, c)
                local ____arm_149 = arm
                local ____array_148 = __TS__SparseArrayNew(
                    _G,
                    p,
                    __ADD(c.cx, 2),
                    c.sh
                )
                local ____temp_147
                if c.m == "atk" then
                    ____temp_147 = ({-40, 0, 25, 40})[__IX(c.i)]
                else
                    local ____temp_146
                    if c.m == "walk" then
                        ____temp_146 = 35 - c.sw * 15
                    else
                        ____temp_146 = 45
                    end
                    ____temp_147 = ____temp_146
                end
                __TS__SparseArrayPush(
                    ____array_148,
                    ____temp_147,
                    7,
                    A2,
                    A3,
                    SK
                )
                local h = ____arm_149(__TS__SparseArraySpread(____array_148))
                p(
                    _G,
                    SK,
                    h.x - 2,
                    h.y - 2,
                    5,
                    5
                )
                p(
                    _G,
                    SK0,
                    h.x - 2,
                    __ADD(h.y, 2),
                    5,
                    1
                )
                p(
                    _G,
                    "#d8d0a8",
                    __ADD(h.x, 2),
                    h.y - 2,
                    1,
                    1
                )
                p(
                    _G,
                    "#d8d0a8",
                    __ADD(h.x, 2),
                    __ADD(h.y, 1),
                    1,
                    1
                )
                p(
                    _G,
                    G1,
                    h.x - 1,
                    __ADD(h.y, 3),
                    1,
                    3
                )
                p(
                    _G,
                    G2,
                    h.x - 1,
                    __ADD(h.y, 6),
                    1,
                    1
                )
            end
        }
    )
end
function drOgre(self, p, f, m, i)
    local F0 = "#34452a"
    local F1 = "#5a7046"
    local F2 = "#7c9260"
    local ST0 = "#3a3e44"
    local ST1 = "#6a7078"
    local ST2 = "#9aa0a8"
    local ST3 = "#c4cad0"
    local RD = "#c03a2a"
    local BN = "#d8d0bc"
    local BN0 = "#a89e88"
    local PA0 = "#2a2e34"
    local PA = "#40454c"
    local PA2 = "#585e66"
    local BE = "#4a3220"
    local BE2 = "#6a4a30"
    local CH = "#7a7e84"
    local BD = "#b8ae98"
    local b = 0
    local fb = 0
    local ff = 0
    local lb = 0
    local lf = 0
    local sw = 0
    if m == "walk" then
        b = ({1, 0, 1, 0})[__IX(i)]
        sw = ({1, 0, -1, 0})[__IX(i)]
        local Wk = ({{-6, 6, 0, 0}, {0, 0, 4, 0}, {6, -6, 0, 0}, {0, 0, 0, 4}})[__IX(i)]
        fb = Wk[1]
        ff = Wk[2]
        lb = Wk[3]
        lf = Wk[4]
    elseif m == "idle" then
        b = ({0, 1, 2, 1})[__IX(i)]
    else
        b = ({-2, 3, 4, 1})[__IX(i)]
    end
    local legS = OW(
        _G,
        function(____, x, off, lift, c0, c1)
            local hip = 96 + b
            local knee = 116 - lift * 0.5
            local foot = 138 - lift
            cap(
                _G,
                p,
                c0,
                x,
                hip,
                __ADD(x, off * 0.5),
                knee,
                14,
                10
            )
            cap(
                _G,
                p,
                c1,
                x - 5,
                hip,
                __ADD(x, off * 0.5) - 4,
                knee,
                4,
                3
            )
            cap(
                _G,
                p,
                c0,
                __ADD(x, off * 0.5),
                knee,
                __ADD(x, off),
                foot - 12,
                10,
                10
            )
            p(
                _G,
                PA0,
                __ADD(x, off * 0.5) - 7,
                knee - 2,
                7,
                6
            )
            p(
                _G,
                c1,
                __ADD(x, off * 0.5) - 6,
                knee - 1,
                5,
                4
            )
            cap(
                _G,
                p,
                F0,
                __ADD(x, off) - 7,
                foot - 6,
                __ADD(
                    __ADD(x, off),
                    9
                ),
                foot - 5,
                7,
                6
            )
            cap(
                _G,
                p,
                F1,
                __ADD(x, off) - 6,
                foot - 8,
                __ADD(
                    __ADD(x, off),
                    8
                ),
                foot - 7,
                3,
                2
            )
            do
                local k = 0
                while k < 3 do
                    p(
                        _G,
                        BN,
                        __ADD(
                            __ADD(
                                __ADD(x, off),
                                8
                            ),
                            k * 3
                        ),
                        foot - 2,
                        2,
                        2
                    )
                    k = k + 1
                end
            end
        end
    )
    local armF = OW(
        _G,
        function(____, sx, sy, a1, a2, front)
            local ex = __ADD(
                sx,
                math.cos(a1 * D2R) * 24
            )
            local ey = __ADD(
                sy,
                math.sin(a1 * D2R) * 24
            )
            local hx = __ADD(
                ex,
                math.cos(a2 * D2R) * 22
            )
            local hy = __ADD(
                ey,
                math.sin(a2 * D2R) * 22
            )
            cap(
                _G,
                p,
                F0,
                sx,
                sy,
                ex,
                ey,
                13,
                10
            )
            cap(
                _G,
                p,
                __T(front) and F1 or F0,
                sx - 1,
                sy - 1,
                ex - 1,
                ey - 1,
                11,
                8
            )
            if __T(front) then
                cap(
                    _G,
                    p,
                    F2,
                    __ADD(sx, 1),
                    sy - 3,
                    __ADD(ex, 1),
                    ey - 3,
                    4,
                    2
                )
            end
            cap(
                _G,
                p,
                F0,
                ex,
                ey,
                hx,
                hy,
                10,
                10
            )
            cap(
                _G,
                p,
                __T(front) and F1 or F0,
                ex - 1,
                ey - 1,
                hx - 1,
                hy - 1,
                8,
                8
            )
            if __T(front) then
                do
                    local k = 1
                    while k < 4 do
                        local t = k / 4.5
                        local bx = __ADD(ex, (hx - ex) * t)
                        local by = __ADD(ey, (hy - ey) * t)
                        disc(
                            _G,
                            p,
                            BD,
                            bx,
                            by,
                            8
                        )
                        disc(
                            _G,
                            p,
                            BN,
                            bx - 1,
                            by - 2,
                            4
                        )
                        k = k + 1
                    end
                end
                local wx = __ADD(ex, (hx - ex) * 0.78)
                local wy = __ADD(ey, (hy - ey) * 0.78)
                disc(
                    _G,
                    p,
                    ST0,
                    wx,
                    wy,
                    10
                )
                disc(
                    _G,
                    p,
                    ST1,
                    wx,
                    wy,
                    9
                )
                disc(
                    _G,
                    p,
                    ST2,
                    wx - 2,
                    wy - 3,
                    4
                )
                do
                    local k = 0
                    while k < 4 do
                        p(
                            _G,
                            ST3,
                            wx - 6 + k * 4,
                            wy - 1,
                            1,
                            1
                        )
                        k = k + 1
                    end
                end
            end
            disc(
                _G,
                p,
                F0,
                hx,
                hy,
                11
            )
            disc(
                _G,
                p,
                __T(front) and F1 or F0,
                hx - 1,
                hy - 1,
                9
            )
            if __T(front) then
                disc(
                    _G,
                    p,
                    F2,
                    hx - 3,
                    hy - 4,
                    4
                )
            end
            local ux = math.cos(a2 * D2R)
            local uy = math.sin(a2 * D2R)
            do
                local k = -1
                while k <= 1 do
                    local cx2 = __ADD(hx, ux * 9) - uy * k * 5
                    local cy2 = __ADD(
                        __ADD(hy, uy * 9),
                        ux * k * 5
                    )
                    p(
                        _G,
                        F0,
                        cx2 - 2,
                        cy2 - 2,
                        4,
                        4
                    )
                    p(
                        _G,
                        BN0,
                        cx2 - 1,
                        cy2 - 1,
                        2,
                        2
                    )
                    k = k + 1
                end
            end
        end
    )
    local ____temp_151
    if m == "atk" then
        ____temp_151 = ({{-60, -40}, {70, 80}, {80, 95}, {85, 95}})[__IX(i)]
    else
        local ____temp_150
        if m == "walk" then
            ____temp_150 = {95 - sw * 14, 100 - sw * 14}
        else
            ____temp_150 = {96 + b, 102}
        end
        ____temp_151 = ____temp_150
    end
    local BA = ____temp_151
    armF(
        _G,
        42,
        54 + b,
        BA[1],
        BA[2],
        false
    )
    legS(
        _G,
        48,
        fb,
        lb,
        PA0,
        PA
    )
    do
        local k = 0
        while k < 5 do
            local bx = 26 + k * 9
            local by = 40 - math.sin(k / 4 * math.pi) * 6 + b
            local a = (-150 + k * 18) * D2R
            local L = 14 + __MOD(k, 2) * 6
            local tx = bx + math.cos(a) * L
            local ty = by + math.sin(a) * L
            ln(
                _G,
                p,
                "#5a5040",
                bx,
                by,
                tx,
                ty,
                6
            )
            ln(
                _G,
                p,
                BN0,
                bx,
                by,
                tx,
                ty,
                4
            )
            ln(
                _G,
                p,
                BN,
                bx,
                by - 1,
                tx,
                ty - 1,
                2
            )
            disc(
                _G,
                p,
                BN0,
                tx,
                ty,
                3
            )
            disc(
                _G,
                p,
                BN,
                tx - 1,
                ty - 1,
                2
            )
            k = k + 1
        end
    end
    do
        local y = 36
        while y <= 98 do
            local t = (y - 36) / 62
            local ____temp_152
            if y < 46 then
                ____temp_152 = 22 + math.sqrt(math.max(0, (y - 36) / 10)) * 14
            else
                ____temp_152 = 36 - t * 6 + math.sin(t * math.pi) * 6
            end
            local w = math.floor(____temp_152 + 0.5)
            local c = math.floor(62 + (98 - y) * 0.1 + 0.5)
            p(
                _G,
                F1,
                c - w,
                y + b,
                w * 2,
                1
            )
            p(
                _G,
                F0,
                c - w,
                y + b,
                math.floor(w * 0.35 + 0.5),
                1
            )
            if y < 86 then
                p(
                    _G,
                    F2,
                    c + math.floor(w * 0.1 + 0.5),
                    y + b,
                    math.floor(w * 0.5 + 0.5),
                    1
                )
            end
            y = y + 1
        end
    end
    for ____, ____value in ipairs({{52, 62}, {70, 74}, {46, 82}}) do
        local x = ____value[1]
        local y = ____value[2]
        p(
            _G,
            "#5a1a12",
            x,
            y + b,
            4,
            3
        )
        p(
            _G,
            "#8a2a1a",
            x,
            y + b,
            2,
            1
        )
    end
    do
        local k = 0
        while k < 9 do
            local x = 40 + k * 5
            local y = 50 + k * 4.5 + b
            p(
                _G,
                "#1a1c1e",
                x - 1,
                y - 1,
                5,
                4
            )
            p(
                _G,
                CH,
                x,
                y,
                3,
                2
            )
            p(
                _G,
                ST3,
                x,
                y,
                1,
                1
            )
            k = k + 1
        end
    end
    p(
        _G,
        BE,
        32,
        92 + b,
        62,
        7
    )
    p(
        _G,
        BE2,
        33,
        93 + b,
        60,
        2
    )
    p(
        _G,
        ST1,
        60,
        91 + b,
        10,
        8
    )
    p(
        _G,
        ST3,
        62,
        93 + b,
        6,
        4
    )
    p(
        _G,
        ST0,
        63,
        94 + b,
        4,
        2
    )
    local sx = 48
    local sy = 48 + b
    do
        local y = -16
        while y <= 14 do
            local w = math.floor(20 * math.sqrt(math.max(0, 1 - (y / 16) ^ 2)) + 0.5)
            p(
                _G,
                "#14161a",
                sx - w - 1,
                sy + y,
                w * 2 + 2,
                1
            )
            p(
                _G,
                ST1,
                sx - w,
                sy + y,
                w * 2,
                1
            )
            p(
                _G,
                ST0,
                sx - w,
                sy + y,
                math.floor(w * 0.3 + 0.5),
                1
            )
            if y < 0 then
                p(
                    _G,
                    ST2,
                    sx - math.floor(w * 0.2 + 0.5),
                    sy + y,
                    math.floor(w * 0.7 + 0.5),
                    1
                )
            end
            y = y + 1
        end
    end
    p(
        _G,
        ST3,
        sx - 4,
        sy - 15,
        10,
        1
    )
    p(
        _G,
        ST0,
        sx - 20,
        sy + 10,
        40,
        3
    )
    for ____, ____value in ipairs({
        {-14, -6},
        {14, -6},
        {-16, 4},
        {16, 4},
        {0, -12}
    }) do
        local x = ____value[1]
        local y = ____value[2]
        p(
            _G,
            "#1a1c1e",
            sx + x,
            sy + y,
            3,
            3
        )
        p(
            _G,
            ST3,
            sx + x,
            sy + y,
            2,
            2
        )
    end
    poly(_G, p, "#2a0a08", {{sx - 1, sy - 9}, {sx + 9, sy + 6}, {sx - 10, sy + 6}})
    poly(_G, p, RD, {{sx - 1, sy - 6}, {sx + 6, sy + 4}, {sx - 7, sy + 4}})
    poly(_G, p, ST1, {{sx - 1, sy - 1}, {sx + 2, sy + 3}, {sx - 4, sy + 3}})
    legS(
        _G,
        78,
        ff,
        lf,
        PA,
        PA2
    )
    local ____temp_153
    if m == "atk" then
        ____temp_153 = ({0, 4, 4, 2})[__IX(i)]
    else
        ____temp_153 = 0
    end
    local hx = 94 + ____temp_153
    local ____temp_155 = 42 + b
    local ____temp_154
    if m == "atk" then
        ____temp_154 = ({-2, 2, 3, 1})[__IX(i)]
    else
        ____temp_154 = 0
    end
    local hy = ____temp_155 + ____temp_154
    do
        local y = -12
        while y <= 16 do
            local w = math.floor(17 * math.sqrt(math.max(0, 1 - (y / 16.5) ^ 2)) + 0.5)
            p(
                _G,
                F1,
                hx - w,
                hy + y,
                w * 2,
                1
            )
            p(
                _G,
                F0,
                hx - w,
                hy + y,
                math.floor(w * 0.35 + 0.5),
                1
            )
            y = y + 1
        end
    end
    do
        local y = -21
        while y <= -2 do
            local w = math.floor(20 * math.sqrt(math.max(0, 1 - ((y + 2) / 19) ^ 2)) + 0.5)
            p(
                _G,
                ST1,
                hx - w,
                hy + y,
                w * 2,
                1
            )
            p(
                _G,
                ST0,
                hx - w,
                hy + y,
                math.floor(w * 0.3 + 0.5),
                1
            )
            if y < -8 then
                p(
                    _G,
                    ST2,
                    hx - math.floor(w * 0.1 + 0.5),
                    hy + y,
                    math.floor(w * 0.5 + 0.5),
                    1
                )
            end
            y = y + 1
        end
    end
    p(
        _G,
        ST3,
        hx + 2,
        hy - 18,
        7,
        1
    )
    p(
        _G,
        ST0,
        hx - 20,
        hy - 2,
        40,
        3
    )
    p(
        _G,
        ST2,
        hx - 19,
        hy - 2,
        38,
        1
    )
    do
        local k = 0
        while k < 6 do
            local rx = hx - 14 + k * 6
            p(
                _G,
                "#1a1c1e",
                rx,
                hy - 7,
                3,
                3
            )
            p(
                _G,
                ST3,
                rx,
                hy - 7,
                2,
                2
            )
            k = k + 1
        end
    end
    p(
        _G,
        "#140a06",
        hx + 2,
        hy + 1,
        13,
        5
    )
    p(
        _G,
        "#ff3a3a",
        hx + 4,
        hy + 2,
        3,
        2
    )
    p(
        _G,
        "#ff3a3a",
        hx + 10,
        hy + 2,
        3,
        2
    )
    p(
        _G,
        m == "atk" and "#ffffff" or "#ffd0c0",
        hx + 4,
        hy + 2,
        1,
        1
    )
    p(
        _G,
        m == "atk" and "#ffffff" or "#ffd0c0",
        hx + 10,
        hy + 2,
        1,
        1
    )
    local op = m == "atk" and (i == 1 or i == 2) and 3 or 0
    p(
        _G,
        F0,
        hx + 1,
        hy + 7,
        17,
        9 + op
    )
    p(
        _G,
        "#2a0606",
        hx + 3,
        hy + 9,
        13,
        4 + op
    )
    do
        local k = 0
        while k < 4 do
            p(
                _G,
                BN,
                hx + 4 + k * 3,
                hy + 9,
                2,
                2
            )
            p(
                _G,
                BN,
                hx + 4 + k * 3,
                hy + 11 + op,
                2,
                2
            )
            k = k + 1
        end
    end
    p(
        _G,
        BN,
        hx + 2,
        hy + 12 + op,
        2,
        4
    )
    p(
        _G,
        BN,
        hx + 15,
        hy + 12 + op,
        2,
        4
    )
    local ____temp_157
    if m == "atk" then
        ____temp_157 = ({{-130, -110}, {-10, 20}, {40, 70}, {70, 85}})[__IX(i)]
    else
        local ____temp_156
        if m == "walk" then
            ____temp_156 = {84 + sw * 12, 92 + sw * 12}
        else
            ____temp_156 = {84 + b, 92}
        end
        ____temp_157 = ____temp_156
    end
    local FA = ____temp_157
    armF(
        _G,
        80,
        60 + b,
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
        if __T(opt) and __T(opt.ic) then
            PF_inner(c, opt.ic)
        end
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
    local ____ax_159 = ax
    local ____ay_160 = ay
    local ____TS__ArrayMap_result_161 = __TS__ArrayMap(
        IDLE_P,
        function(____, f, i) return F(_G, f, "idle", i) end
    )
    local ____TS__ArrayMap_result_162 = __TS__ArrayMap(
        walk,
        function(____, f, i) return F(_G, f, walkMode, i) end
    )
    local ____TS__ArrayMap_result_163 = __TS__ArrayMap(
        {0, 1, 2, 3},
        function(____, i) return F(_G, ATK_P, "atk", i) end
    )
    local ____temp_158
    if __T(opt) and __T(opt.ch) then
        ____temp_158 = __TS__ArrayMap(
            CHEER_P,
            function(____, f, i) return F(_G, f, "cheer", i) end
        )
    else
        ____temp_158 = NULL
    end
    return {
        ax = ____ax_159,
        ay = ____ay_160,
        idle = ____TS__ArrayMap_result_161,
        walk = ____TS__ArrayMap_result_162,
        atk = ____TS__ArrayMap_result_163,
        cheer = ____temp_158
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
        NULL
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
        NULL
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
        NULL
    )
    sprDone(_G, "cow3")
    SPR.rat = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drZomb,
        WALK_P,
        "walk",
        {mg = 1, ic = 26}
    )
    sprDone(_G, "rat")
    SPR.beetle = frames(
        _G,
        68,
        56,
        6,
        6,
        28,
        50,
        drBloat,
        WALK_P,
        "walk",
        {mg = 1, ic = 26}
    )
    sprDone(_G, "beetle")
    SPR.crow = frames(
        _G,
        64,
        48,
        6,
        8,
        30,
        38,
        drVult,
        IDLE_P,
        "idle",
        {mg = 1, ic = 26}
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
        {ic = 26}
    )
    sprDone(_G, "king")
    SPR.runner = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drRunner,
        WALK_P,
        "walk",
        {mg = 1, ic = 26}
    )
    sprDone(_G, "runner")
    SPR.crawler = frames(
        _G,
        56,
        40,
        6,
        6,
        30,
        38,
        drCrawl,
        WALK_P,
        "walk",
        {mg = 1, ic = 26}
    )
    sprDone(_G, "crawler")
    SPR.spitter = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drSpit,
        WALK_P,
        "walk",
        {mg = 1, ic = 26}
    )
    sprDone(_G, "spitter")
    SPR.brute = frames(
        _G,
        70,
        58,
        6,
        6,
        30,
        52,
        drBrute,
        WALK_P,
        "walk",
        {mg = 1, ic = 26}
    )
    sprDone(_G, "brute")
    SPR.miner = frames(
        _G,
        60,
        42,
        8,
        8,
        32,
        40,
        drMiner,
        WALK_P,
        "walk",
        {mg = 1, ic = 26}
    )
    sprDone(_G, "miner")
    SPR.hazmat = frames(
        _G,
        52,
        52,
        6,
        6,
        23,
        50,
        drHazmat,
        WALK_P,
        "walk",
        {mg = 1, ic = 26}
    )
    sprDone(_G, "hazmat")
    SPR.toxic = frames(
        _G,
        58,
        60,
        8,
        12,
        25,
        56,
        drToxic,
        WALK_P,
        "walk",
        {mg = 1, ic = 26}
    )
    SPR.toxic.sc = 1.12
    sprDone(_G, "toxic")
    SPR.ogre = frames(
        _G,
        160,
        172,
        12,
        22,
        74,
        160,
        drOgre,
        WALK_P,
        "walk",
        {ic = 26}
    )
    sprDone(_G, "ogre")
end
TM = {0.85, 1.15, 2.5}
TS = {1, 0.86, 0.74}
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
    },
    miner = {
        dur = 0.4,
        hit = 0.2,
        stride = 5,
        br = 2,
        sh = 18
    },
    hazmat = {
        dur = 0.42,
        hit = 0.2,
        stride = 6,
        br = 2.5,
        sh = 10
    },
    toxic = {
        dur = 0.55,
        hit = 0.28,
        stride = 6,
        br = 2,
        sh = 16
    },
    ogre = {
        dur = 0.9,
        hit = 0.5,
        stride = 3.75,
        br = 2,
        sh = 46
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
    local ____bl_164
    if __T(bl) then
        ____bl_164 = {{1, 0, 3, 3}, {0, 1, 1, 2}, {3, -1, 1, 2}}
    else
        ____bl_164 = {{0, -1, 4, 3}, {3, 0, 1, 2}, {1, -2, 1, 2}}
    end
    for ____, ____value in ipairs(____bl_164) do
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
    local ____bl_165
    if __T(bl) then
        ____bl_165 = {{1, 0, 9, 3}, {1, 3, 7, 3}}
    else
        ____bl_165 = {{1, 0, 8, 3}, {1, 3, 9, 3}}
    end
    for ____, ____value in ipairs(____bl_165) do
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
            local ____p_169 = p
            local ____array_168 = __TS__SparseArrayNew(_G)
            local ____temp_166
            if ex == 18 then
                ____temp_166 = 1 - bl
            else
                ____temp_166 = bl
            end
            __TS__SparseArrayPush(
                ____array_168,
                __T(____temp_166) and "#8a929a" or "#6e747c",
                ex - 1
            )
            local ____temp_167
            if ex == 18 then
                ____temp_167 = 1 - bl
            else
                ____temp_167 = bl
            end
            __TS__SparseArrayPush(
                ____array_168,
                1 - (__T(____temp_167) and 2 or 0),
                6,
                5
            )
            ____p_169(__TS__SparseArraySpread(____array_168))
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
    local ____temp_171
    if l == 1 then
        ____temp_171 = {0}
    else
        local ____temp_170
        if l == 2 then
            ____temp_170 = {-2.5, 2.5}
        else
            ____temp_170 = {-5, -1.7, 1.7, 5}
        end
        ____temp_171 = ____temp_170
    end
    local offs = ____temp_171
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
    local ____temp_172
    if __GE(l, 3) then
        ____temp_172 = {-3, 3}
    else
        ____temp_172 = {0}
    end
    local offs = ____temp_172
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
    local ____array_173 = __TS__SparseArrayNew(
        _G,
        p,
        "#6a7a52",
        table.unpack(q(_G, -6, -W2))
    )
    __TS__SparseArrayPush(
        ____array_173,
        table.unpack(q(_G, L, -W2))
    )
    __TS__SparseArrayPush(____array_173, 1)
    ln(__TS__SparseArraySpread(____array_173))
    local ____array_174 = __TS__SparseArrayNew(
        _G,
        p,
        "#2e3a26",
        table.unpack(q(_G, -6, W2))
    )
    __TS__SparseArrayPush(
        ____array_174,
        table.unpack(q(_G, L, W2))
    )
    __TS__SparseArrayPush(____array_174, 1)
    ln(__TS__SparseArraySpread(____array_174))
    for ____, u in ipairs({2, 10}) do
        local ____array_175 = __TS__SparseArrayNew(
            _G,
            p,
            "#2e3a26",
            table.unpack(q(_G, u, -W2))
        )
        __TS__SparseArrayPush(
            ____array_175,
            table.unpack(q(_G, u, W2))
        )
        __TS__SparseArrayPush(____array_175, 1)
        ln(__TS__SparseArraySpread(____array_175))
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
            local ____THEAD_gun_176 = THEAD.gun
            ____THEAD_gun_176[#____THEAD_gun_176 + 1] = g
            local ____THEAD_flame_177 = THEAD.flame
            ____THEAD_flame_177[#____THEAD_flame_177 + 1] = fl
            local ____THEAD_missile_178 = THEAD.missile
            ____THEAD_missile_178[#____THEAD_missile_178 + 1] = ms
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
                    local ____Array_isArray_result_179
                    if __T(__TS__ArrayIsArray(a)) then
                        ____Array_isArray_result_179 = __TS__ArrayMap(a, dsz)
                    else
                        ____Array_isArray_result_179 = dsz(_G, a)
                    end
                    return ____Array_isArray_result_179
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
                if __T(__TS__ArrayIsArray(a)) then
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
                                    goto __continue757
                                end
                                local ____p_183 = p
                                local ____G_182 = _G
                                local ____temp_181
                                if f < 0.16 then
                                    ____temp_181 = C[1]
                                else
                                    local ____temp_180
                                    if f > 0.55 and R0(_G) < 0.3 then
                                        ____temp_180 = C[3]
                                    else
                                        ____temp_180 = C[2]
                                    end
                                    ____temp_181 = ____temp_180
                                end
                                ____p_183(____G_182, ____temp_181, cx + X, cy + Y)
                            end
                            ::__continue757::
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
                            local ____p_186 = p
                            local ____G_185 = _G
                            local ____temp_184
                            if q < 0.35 then
                                ____temp_184 = C[1]
                            else
                                ____temp_184 = C[2]
                            end
                            ____p_186(
                                ____G_185,
                                ____temp_184,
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
                    local ____p_189 = p
                    local ____G_188 = _G
                    local ____temp_187
                    if R0(_G) < 0.5 then
                        ____temp_187 = C[1]
                    else
                        ____temp_187 = C[2]
                    end
                    ____p_189(
                        ____G_188,
                        ____temp_187,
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
    GLOOM = newC(_G, GLW, 2)
    local g = GLOOM:getContext("2d")
    do
        local i = 0
        while i < GLW do
            local q = (i + 1) / GLW
            local a = 0.25 * q * q * (3 - 2 * q)
            g.fillStyle = ("rgba(4,7,12," .. __TS__NumberToFixed(a, 3)) .. ")"
            g:fillRect(i, 0, 1, 2)
            i = i + 1
        end
    end
    PF_seal(GLOOM)
    WSH = newC(_G, WSW, 2)
    local w2 = WSH:getContext("2d")
    do
        local i = 0
        while i < WSW do
            local q = i / (WSW - 1)
            local a = (i < 2 and 0.5 or 0.4) * (1 - q) ^ 1.7
            w2.fillStyle = ("rgba(6,8,10," .. __TS__NumberToFixed(a, 3)) .. ")"
            w2:fillRect(i, 0, 1, 2)
            i = i + 1
        end
    end
    PF_seal(WSH)
end
GLOOM = NULL
WSH = NULL
GLW = 660
WSW = 40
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
    desc = "1 级背着大包、扛扳手的银发拾荒者；2 级焊接铁盔、背钢板、挥狼牙棒的拾荒者；3 级「重锤老大」：重型圆盔、黄黑工装、红色背罐，抡黄纹大锤，落地震伤周围一圈敌人。 【技能·地裂冲击】随机抡锤砸地，一道裂地冲击波向前推进，掀起碎石，重创并击晕沿途敌人。"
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
    desc = "1 级灰盔青色护目镜、举大号防暴盾；2 级深蓝全覆盔、举黄纹重盾的防暴队员；3 级「电击盾兵」：银白圆盔青色面罩、举晶体能量盾，受到伤害减半；电击警棍连锁电击 3 个敌人，并使其短暂减速。 【技能·雷霆护盾】随机张开六边形能量护罩，罩内友军受到伤害大幅降低，护罩结束时电磁释放，电击并减速周围敌人。"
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
    desc = "1 级背着信号背包、端能量步枪的乱发青年；2 级戴绿光护目镜和防毒面具的迷彩步枪手；3 级「火力手」：红色面罩、肩扛火箭筒，每次三连发，射程更远。唯一能打下腐鸦的兵种。 【技能·集束火箭】随机锁定一片区域，连射 6 枚曲射火箭覆盖轰炸。"
}, cow = {
    name = "战车库",
    cn = "改装战车",
    cost = 110,
    every = 13,
    hp = 60,
    dmg = 6,
    range = 27,
    spd = 34,
    atk = 1.5,
    air = false,
    knock = true,
    lock = "cow",
    desc = "1 级装防滚架和车顶射灯的锈橙越野吉普，靠冲撞作战；2 级橄榄绿轻型坦克，停在远处用主炮平射，炮弹直线飞出，命中即范围爆炸；3 级「破城战车」：骷髅涂装的六轮重装甲车，射程更远，一次齐射两发炮弹，敌人贴脸时才会冲撞。 【技能·钢铁冲锋】随机引擎全开向前冲锋，撞飞并击晕沿途所有敌人，身后拖出火焰尾迹。"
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
        hp = 52,
        dmg = 5,
        spd = 12,
        atk = 2.2,
        range = 110,
        gold = 6,
        elite = true,
        ranged = true,
        desc = "【精英】肩背鼓起发光的酸液大囊，远远吐出腐蚀酸液，溅射一片，也会隔着距离腐蚀壁垒。 【技能·腐蚀酸雨】随机喷出一串酸液弹，落地形成冒泡的酸池，持续腐蚀站在里面的人。第 5 夜开始出现。"
    },
    brute = {
        name = "铁甲暴尸",
        hp = 125,
        dmg = 10,
        spd = 10,
        atk = 1.6,
        range = 22,
        gold = 10,
        elite = true,
        armor = 0.3,
        desc = "【精英】戴尖刺骑士头盔、披钢护肩的大肚巨尸，受到的伤害降低 30%，一拳能砸倒好几个人。 【技能·暴怒咆哮】随机震天咆哮，击退并震晕前方的人，自身狂暴，攻速和移速提升。第 7 夜开始出现。"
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
        desc = "背生骨刺、肩扛巨大肉瘤的绿皮巨怪，一巴掌能拍翻一片。 【技能·骨刺地狱】怒吼砸地，三道骨刺从地下依次破土而出向前蔓延，刺伤并定住沿途的人。第 10 夜现身，困难与噩梦难度后期会成群出现。"
    },
    miner = {
        name = "矿工爬尸",
        hp = 12,
        dmg = 1.6,
        spd = 11,
        atk = 0.9,
        range = 14,
        gold = 1,
        desc = "戴着头灯矿盔、背着氧气包的爬行感染者，贴地爬得比普通爬行者快，头灯在黑夜里一闪一闪。第 3 夜开始出现。"
    },
    hazmat = {
        name = "防化尸",
        hp = 16,
        dmg = 2,
        spd = 13,
        atk = 1,
        range = 18,
        gold = 2,
        desc = "穿着破烂防化服、戴防毒面具的感染者，背着毒罐。死亡时毒罐破裂，留下一小片毒雾，持续伤害靠近的人。第 4 夜开始出现。"
    },
    toxic = {
        name = "毒罐重甲尸",
        hp = 95,
        dmg = 6.5,
        spd = 11,
        atk = 1.4,
        range = 20,
        gold = 8,
        elite = true,
        armor = 0.15,
        desc = "【精英】全身黑色重甲、绿光目镜，背着巨型毒液罐，受到的伤害降低 15%。 【技能·剧毒爆发】随机打开毒罐阀门，在周围喷出一大片剧毒烟雾，持续伤害范围内的人。第 6 夜开始出现。"
    },
    ogre = {
        name = "钢颅巨魔",
        hp = 5200,
        dmg = 16,
        spd = 5.5,
        atk = 1.5,
        range = 40,
        gold = 250,
        boss = true,
        desc = "戴铆钉钢盔、扛巨型钢护肩的绿皮巨魔，背后插满骨刺，缠着绷带的拳头能把墙砸穿。 【技能·裂地重踏】高高跃起砸向地面，落点一大片人被震飞、震晕。普通难度第 12 夜、困难与噩梦难度的后期夜晚现身。"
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
        desc = "所有营房出兵速度 +10%",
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
        desc = "开局金币 +30",
        max = 5,
        cost = 4
    },
    {
        cat = "logi",
        id = "bounty",
        name = "回收协议",
        desc = "击杀获得金币 +40%",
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
    "瞭望哨：南边的烟柱越来越近了。",
    "老鬼：弹药省着用，今晚还长。",
    "瞭望哨：尸群的脚步声震得墙都在抖。",
    "老鬼：别看它们的眼睛，开枪就是。",
    "瞭望哨：远处有绿光在闪，是变异的东西。",
    "老鬼：墙后面就是孩子们，守住。",
    "瞭望哨：沙暴停了，可尸群没停。",
    "老鬼：还剩最后几夜，咬紧牙。",
    "瞭望哨：地平线全是黑压压的一片。",
    "老鬼：今晚之后，荒原就是我们的。",
    "瞭望哨：天快亮了，最后一波来了！"
}
BOSS_LINE = "瞭望哨：那是……尸山巨人！所有人上墙！"
OGRE_LINE = "瞭望哨：地面在震……是钢颅巨魔！所有人上墙！"
bossLine = function(____, L, d) return __T(__CM(
    bossOf(_G, L, d),
    "includes",
    "ogre"
)) and OGRE_LINE or BOSS_LINE end
banter = function(____, L)
    local ____temp_196
    if __T(G) and __T(G.endless) then
        local ____temp_194
        if __MOD(G.wave, 5) == 0 then
            ____temp_194 = ("第 " .. tostring(G.wave)) .. " 波：地面在震动……Boss 来了！"
        else
            ____temp_194 = (("第 " .. tostring(G.wave)) .. " 波尸潮来袭！") .. (__MOD(G.wave, 3) == 0 and "守住这一波可以挑选增益。" or "")
        end
        ____temp_196 = ____temp_194
    else
        local ____isBossL_result_195
        if __T(isBossL(_G, L)) then
            ____isBossL_result_195 = bossLine(_G, L)
        else
            ____isBossL_result_195 = BANTER[clamp(_G, L, 1, #BANTER)]
        end
        ____temp_196 = ____isBossL_result_195
    end
    return ____temp_196
end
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
    desc = "共 10 夜。尸潮更少更弱、走得慢，开局金币和城墙都更多。适合熟悉玩法。"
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
    desc = "共 12 夜。标准体验。"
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
    desc = "共 15 夜。敌人血更厚、打得更疼、数量更多，精英更常见；击杀金币更少。芯片奖励 ×1.3。"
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
    desc = "共 20 夜。尸潮铺天盖地、更快更狠，精英成群，城墙更薄、金币更少。芯片奖励 ×1.8。"
}}
LVN = {easy = 10, normal = 12, hard = 15, hell = 20}
maxLv = function(____, d)
    local ____jo_197 = d
    if not __T(____jo_197) then
        local ____ja_198 = G
        if __T(____ja_198) then
            ____ja_198 = G.diff
        end
        ____jo_197 = ____ja_198
    end
    local ____jo_199 = ____jo_197
    if not __T(____jo_199) then
        ____jo_199 = SAVE.diff
    end
    local ____jo_200 = LVN[__IX(____jo_199)]
    if not __T(____jo_200) then
        ____jo_200 = 12
    end
    return ____jo_200
end
BOSSES = {easy = {[10] = {"king"}}, normal = {[10] = {"king"}, [12] = {"ogre"}}, hard = {[10] = {"king", "king"}, [15] = {"ogre", "king"}}, hell = {[10] = {"king", "ogre"}, [15] = {"ogre", "king"}, [20] = {"ogre", "king", "ogre"}}}
bossOf = function(____, L, d)
    local ____jo_201 = d
    if not __T(____jo_201) then
        local ____ja_202 = G
        if __T(____ja_202) then
            ____ja_202 = G.diff
        end
        ____jo_201 = ____ja_202
    end
    local ____jo_203 = ____jo_201
    if not __T(____jo_203) then
        ____jo_203 = SAVE.diff
    end
    local ____jo_204 = BOSSES[__IX(____jo_203)]
    if not __T(____jo_204) then
        ____jo_204 = BOSSES.normal
    end
    local ____jo_205 = ____jo_204[__IX(L)]
    if not __T(____jo_205) then
        ____jo_205 = {}
    end
    return __CM(____jo_205, "slice")
end
isBossL = function(____, L, d) return __GT(
    __LEN(bossOf(_G, L, d)),
    0
) end
bossNames = function(____, L, d)
    local n = {}
    local o = {}
    for ____, t in __TS__Iterator(bossOf(_G, L, d)) do
        if not __T(n[__IX(t)]) then
            n[__IX(t)] = 0
            o[#o + 1] = t
        end
        local ____n_206, ____IX_result_207 = n, __IX(t)
        ____n_206[____IX_result_207] = ____n_206[____IX_result_207] + 1
    end
    return table.concat(
        __TS__ArrayMap(
            o,
            function(____, t)
                local ____temp_208
                if __GT(
                    n[__IX(t)],
                    1
                ) then
                    ____temp_208 = " ×" .. tostring(n[__IX(t)])
                else
                    ____temp_208 = ""
                end
                return __ADD(
                    ENEMY[__IX(t)].name,
                    ____temp_208
                )
            end
        ),
        "、"
    )
end
waveTotal = function(____, L, dd) return math.floor(20 * 1.5 ^ (math.min(L, 10) - 1) * (1 + 0.1 * math.max(0, L - 10)) * DR(_G, dd.cnt, L) + 0.5) end
DK = {"easy", "normal", "hard", "hell"}
DF = function()
    local ____ja_209 = G
    if __T(____ja_209) then
        ____ja_209 = G.diff
    end
    local ____jo_210 = ____ja_209
    if not __T(____jo_210) then
        ____jo_210 = SAVE.diff
    end
    local ____jo_211 = DIFF[__IX(____jo_210)]
    if not __T(____jo_211) then
        ____jo_211 = DIFF.normal
    end
    return ____jo_211
end
DR = function(____, v, L) return 1 + (v - 1) * math.min(
    1,
    __ADD(L, 1) / 4
) end
MIXW = function(____, L)
    local a = {{
        "rat",
        math.max(0.55, 1.3 - L * 0.06)
    }}
    local el = DF(_G).elite
    local lt = math.min(L, 14)
    if __GE(L, 2) then
        a[#a + 1] = {"runner", 0.42 + lt * 0.012}
        a[#a + 1] = {"crawler", 0.4}
    end
    if __GE(L, 3) then
        a[#a + 1] = {"miner", 0.4}
        a[#a + 1] = {"beetle", 0.3 + lt * 0.012}
    end
    if __GE(L, 4) then
        a[#a + 1] = {"hazmat", 0.38 + lt * 0.01}
        a[#a + 1] = {"crow", 0.22 + lt * 0.01}
    end
    if __GE(L, 5) then
        a[#a + 1] = {
            "spitter",
            math.min(0.2, 0.06 + (L - 5) * 0.02) * el
        }
    end
    if __GE(L, 6) then
        a[#a + 1] = {
            "toxic",
            math.min(0.17, 0.05 + (L - 6) * 0.018) * el
        }
    end
    if __GE(L, 7) then
        a[#a + 1] = {
            "brute",
            math.min(0.17, 0.05 + (L - 7) * 0.02) * el
        }
    end
    return a
end
MIX = function(____, L) return mixFor(_G, L) end
endDiff = function()
    local ____DIFF_SAVE_endDiff_213
    if __T(DIFF[__IX(SAVE.endDiff)]) then
        ____DIFF_SAVE_endDiff_213 = SAVE.endDiff
    else
        ____DIFF_SAVE_endDiff_213 = "normal"
    end
    return ____DIFF_SAVE_endDiff_213
end
endBest = function(____, d)
    local ____ja_214 = SAVE.endBest
    if __T(____ja_214) then
        local ____jo_215 = d
        if not __T(____jo_215) then
            ____jo_215 = endDiff(_G)
        end
        ____ja_214 = SAVE.endBest[__IX(____jo_215)]
    end
    local ____jo_216 = ____ja_214
    if not __T(____jo_216) then
        ____jo_216 = 0
    end
    return ____jo_216
end
function nextWave(self)
    G.wave = G.wave + 1
    G.L = G.wave
    G.events = genWave(
        _G,
        G.wave,
        __ADD(G.t, 6)
    )
    G.evI = 0
    G.total = __LEN(G.events)
    G.banter = 4
    sfx(_G, "start", 0.6)
    if __MOD(G.wave, 3) == 1 and __GT(G.wave, 1) then
        buffOpts = rollBuffs(_G)
        if __T(#buffOpts) then
            state = "buffing"
            show(_G, "buff")
        end
    end
end
TUT = {
    {tap = 1, who = "旁白", text = "核冬之后第七年。沙暴里传来连成一片的低吼——亡潮又来了。你是第七避难所新上任的守备长，身后是三百多名幸存者。"},
    {tap = 1, who = "老鬼", text = "新来的守备长？我叫老鬼，守这堵墙十年了。看见右边沙暴里那片黑影没？那就是亡潮，它们只认一件事：撞开我们的壁垒。", tip = "左上角的蓝条是壁垒耐久，归零就失守。"},
    {tap = 1, who = "老鬼", text = "左边这片方格是营房地基。有营房才有人手，有人手才守得住墙。金币在顶栏，省着点花。"},
    {
        who = "老鬼",
        text = "先盖一座拾荒营。别小看那帮拾荒的，一把扳手照样能敲碎丧尸的脑壳。",
        tip = "底栏选中「拾荒营」（已选中），点一块空地基，再点「确认建造」。",
        tg = function() return {
            BTN.build[1],
            cellR(_G, 0, 0)
        } end,
        enter = function()
            G.sel = "chick"
            tutGold(_G, 60)
        end,
        done = function() return __GE(
            hutN(_G),
            1
        ) end
    },
    {
        who = "瞭望哨",
        text = "东边有动静！四只感染者摸过来了！",
        tip = "营房会定时派人出门迎战，看拾荒者把它们收拾掉。",
        enter = function()
            for ____, b in __TS__Iterator(__CM(G.grid, "flat")) do
                if __T(b) then
                    b.tm = {UNIT[__IX(b.type)].every * 0.9}
                end
            end
            tutSpawn(
                _G,
                {{"rat", 1}, {"rat", 2}, {"rat", 3}, {"rat", 2}},
                1.5,
                600,
                0.8
            )
        end,
        done = function() return __GE(G.kills, 4) end
    },
    {
        who = "老鬼",
        text = "干得不赖。丧尸兜里总能翻出点金币——再盖一座拾荒营，人手越多墙越稳。",
        tip = "再建一座拾荒营（点空地基 → 确认建造）。",
        tg = function() return {
            cellR(_G, 0, 1),
            cellR(_G, 1, 0)
        } end,
        enter = function() return tutGold(_G, 70) end,
        done = function() return __GE(
            hutN(_G),
            2
        ) end
    },
    {
        who = "老鬼",
        text = "两座营房各干各的太浪费。并成一座，老手带新兵，原来的人照样出、出得更快，还能练出更硬的二阶兵。",
        tip = "按住一座营房，拖到另一座同类同级的营房上松手。",
        tg = function() return hutRects(_G) end,
        done = function() return __CM(
            __CM(G.grid, "flat"),
            "some",
            function(____, b)
                local ____ja_217 = b
                if __T(____ja_217) then
                    ____ja_217 = __GE(b.lvl, 2)
                end
                return ____ja_217
            end
        ) end
    },
    {
        who = "老鬼",
        text = "自己的兵自己得心里有数：多久出一个、能扛几下、能打多狠。",
        tip = "点一下营房查看属性，也能在面板里拆除。",
        tg = function() return hutRects(_G) end,
        done = function()
            local ____ja_218 = G.info
            if __T(____ja_218) then
                ____ja_218 = G.info.k == "hut"
            end
            return ____ja_218
        end
    },
    {
        who = "工程师小周",
        text = "守备长！围墙上的炮位我连夜修好了，就差一门炮。机枪塔最实在，天上地下都能打。",
        tip = "点围墙上的黄黑条纹空位，建一座机枪塔（最多 5 座）。",
        tg = function() return {slotR(_G, 2)} end,
        enter = function()
            tutGold(_G, 120)
            G.info = NULL
        end,
        done = function() return __GE(
            turCount(_G),
            1
        ) end
    },
    {
        who = "工程师小周",
        text = "再给我点金币，我把枪管换成双联的，保证它更凶！",
        tip = "点炮塔，在面板里把它升到 2 级。",
        tg = function() return __CM(
            __CM(
                G.tur,
                "map",
                function(____, t, i)
                    local ____t_219
                    if __T(t) then
                        ____t_219 = slotR(_G, i)
                    else
                        ____t_219 = NULL
                    end
                    return ____t_219
                end
            ),
            "filter",
            function(____, r) return not not __T(r) end
        ) end,
        enter = function()
            tutGold(_G, 200)
            G.turMenu = -1
        end,
        done = function() return __CM(
            G.tur,
            "some",
            function(____, t)
                local ____ja_220 = t
                if __T(____ja_220) then
                    ____ja_220 = __GE(t.lvl, 2)
                end
                return ____ja_220
            end
        ) end
    },
    {
        who = "瞭望哨",
        text = "一大群挤成一堆过来了！老鬼，上炮！",
        tip = "点底栏的「迫击炮」，再点丧尸群标定炮击点。（正式游戏里需要在避难所升级中解锁）",
        tg = function() return {BTN.pumpkin} end,
        enter = function()
            TUTP = true
            G.cdP = 0
            G.info = NULL
            tutSpawn(
                _G,
                {
                    {"rat", 1},
                    {"rat", 1},
                    {"rat", 2},
                    {"rat", 2},
                    {"rat", 3},
                    {"crawler", 2}
                },
                0.5,
                700,
                0.15
            )
        end,
        done = function() return __GT(G.cdP, 0) end
    },
    {
        who = "瞭望哨",
        text = "沙暴后面……是大部队！疾跑者、臃肿者全来了！",
        tip = "守住最后一波，撑到天亮！",
        enter = function()
            tutGold(_G, 150)
            tutSpawn(
                _G,
                {
                    {"rat", 0},
                    {"rat", 1},
                    {"rat", 2},
                    {"rat", 3},
                    {"rat", 4},
                    {"runner", 1},
                    {"runner", 3},
                    {"crawler", 2},
                    {"beetle", 2},
                    {"rat", 1},
                    {"rat", 3},
                    {"runner", 0},
                    {"beetle", 4}
                },
                3,
                860,
                0.9
            )
        end,
        done = function()
            local ____ja_221 = __GE(
                G.evI,
                __LEN(G.events)
            )
            if __T(____ja_221) then
                ____ja_221 = __LEN(G.enemies) == 0
            end
            return ____ja_221
        end,
        last = 1
    }
}
TUT_WHO = {["旁白"] = "#a8b4bc", ["老鬼"] = "#ff9a4a", ["瞭望哨"] = "#46e0e8", ["工程师小周"] = "#8ef04a"}
cellR = function(____, r, c) return {
    x = GX[__IX(c)] - 3,
    y = CY(_G, r) - 3,
    w = CS + 6,
    h = CS + 6
} end
slotR = function(____, i) return {
    x = FENCE_X - 6,
    y = laneY(_G, i) - 22,
    w = WALL_W + 12,
    h = 44
} end
hutN = function() return __LEN(__CM(
    __CM(G.grid, "flat"),
    "filter",
    function(____, b) return not not __T(b) end
)) end
function tutTick(self, dt)
    local s = TUT[__IX(G.step)]
    if not __T(s) then
        return
    end
    G.stepT = G.stepT + dt
    if not __T(s.tap) and __T(s.done) and __T(s:done()) then
        if __T(s.last) then
            G.over = true
            G.won = true
            G.endT = 2.5
            G.cheer = true
            sfx(_G, "win", 1, 1)
        else
            tutNext(_G)
        end
    end
end
function drawTutorial(self, tt)
    local s = TUT[__IX(G.step)]
    if not __T(s) then
        return
    end
    if __T(s.tg) then
        local pl = 0.5 + 0.5 * math.sin(tt * 6)
        for ____, r in __TS__Iterator(s:tg()) do
            do
                if not __T(r) then
                    goto __continue935
                end
                ctx.globalAlpha = 0.55 + 0.45 * pl
                ctx.strokeStyle = "#e8c040"
                ctx.lineWidth = 3
                ctx:strokeRect(
                    r.x - 2 - pl * 2,
                    r.y - 2 - pl * 2,
                    __ADD(
                        __ADD(r.w, 4),
                        pl * 4
                    ),
                    __ADD(
                        __ADD(r.h, 4),
                        pl * 4
                    )
                )
                ctx.fillStyle = "#e8c040"
                local ax = __ADD(r.x, r.w / 2)
                local ay = r.y - 10 - pl * 5
                ctx:beginPath()
                ctx:moveTo(ax - 7, ay - 8)
                ctx:lineTo(
                    __ADD(ax, 7),
                    ay - 8
                )
                ctx:lineTo(ax, ay)
                ctx:closePath()
                __CM(ctx, "fill")
            end
            ::__continue935::
        end
        ctx.globalAlpha = 1
    end
    local w = 620
    local x = (W + FENCE_X) / 2 - w / 2 + 10
    local ls = uWrap(_G, s.text, 15, w - 40)
    local ____s_tip_226
    if __T(s.tip) then
        ____s_tip_226 = uWrap(_G, "操作：" .. s.tip, 14, w - 40)
    else
        ____s_tip_226 = {}
    end
    local ts = ____s_tip_226
    local ____temp_228 = 44 + __LEN(ls) * 22
    local ____ts_length_227
    if __T(__LEN(ts)) then
        ____ts_length_227 = __LEN(ts) * 20 + 6
    else
        ____ts_length_227 = 0
    end
    local h = ____temp_228 + ____ts_length_227 + (__T(s.tap) and 16 or 0)
    local ____temp_231
    if __T(s.tg) and __T(__CM(
        s:tg(),
        "some",
        function(____, r)
            local ____ja_229 = r
            if __T(____ja_229) then
                ____ja_229 = __LT(r.y, FIELD_T + 14 + h + 20)
            end
            local ____ja_230 = ____ja_229
            if __T(____ja_230) then
                ____ja_230 = __GT(
                    __ADD(r.x, r.w),
                    x
                )
            end
            return ____ja_230
        end
    )) then
        ____temp_231 = FIELD_B - h - 10
    else
        ____temp_231 = FIELD_T + 14
    end
    local py = ____temp_231
    local ____jo_232 = TUT_WHO[s.who]
    if not __T(____jo_232) then
        ____jo_232 = "#e8c040"
    end
    local wc = ____jo_232
    P(
        _G,
        "#05080a",
        x - 2,
        py - 2,
        w + 4,
        h + 4
    )
    P(
        _G,
        "rgba(20,26,32,.95)",
        x,
        py,
        w,
        h
    )
    P(
        _G,
        wc,
        x,
        py,
        4,
        h
    )
    txt(
        _G,
        s.who,
        x + 16,
        py + 15,
        wc,
        16
    )
    txt(
        _G,
        (("新手教学 " .. tostring(__ADD(G.step, 1))) .. "/") .. tostring(#TUT),
        x + w - 12,
        py + 15,
        "#6a747e",
        12,
        "right"
    )
    __CM(
        ls,
        "forEach",
        function(____, l, i) return txt(
            _G,
            l,
            x + 16,
            py + 38 + i * 22,
            "#e6eef0",
            15
        ) end
    )
    __CM(
        ts,
        "forEach",
        function(____, l, i) return txt(
            _G,
            l,
            x + 16,
            py + 38 + __LEN(ls) * 22 + 6 + i * 20,
            "#e8c040",
            14
        ) end
    )
    if __T(s.tap) then
        txt(
            _G,
            "点击任意处继续",
            x + w - 12,
            py + h - 12,
            "#8ef04a",
            13,
            "right"
        )
    end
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
                                goto __continue955
                            end
                            local dx = e.x - x
                            local dy = e.y - y
                            local d = dx * dx + dy * dy
                            if d < bd then
                                bd = d
                                best = e
                            end
                        end
                        ::__continue955::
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
    local ____jo_234 = SAVE.st[__IX(k)]
    if not __T(____jo_234) then
        ____jo_234 = 0
    end
    return ____jo_234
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
    local ____temp_235
    if a.stat == "talSum" then
        ____temp_235 = __TS__ArrayReduce(
            __TS__ObjectValues(SAVE.tal),
            function(____, s, v) return __ADD(s, v) end,
            0
        )
    else
        ____temp_235 = st(_G, a.stat)
    end
    return ____temp_235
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
    local ____jo_236 = not __T(UNIT[__IX(t)].lock)
    if not __T(____jo_236) then
        ____jo_236 = __GT(
            T(
                _G,
                UNIT[__IX(t)].lock
            ),
            0
        )
    end
    return ____jo_236
end
campCount = function()
    local ____temp_237
    if __T(SAVE.camp) and __T(SAVE.camp.grid) then
        ____temp_237 = __LEN(__CM(
            __CM(SAVE.camp.grid, "flat"),
            "filter",
            function(____, x) return not not __T(x) end
        ))
    else
        ____temp_237 = 0
    end
    return ____temp_237
end
campTur = function()
    local ____temp_238
    if __T(SAVE.camp) and __T(SAVE.camp.tur) then
        ____temp_238 = __LEN(__CM(
            SAVE.camp.tur,
            "filter",
            function(____, x) return not not __T(x) end
        ))
    else
        ____temp_238 = 0
    end
    return ____temp_238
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
turMult = function(____, l, k) return TLM[l] * (1 + 0.25 * T(_G, "tur")) * (1 + 0.15 * B(_G, "tur")) * (1 + 0.015 * GT(
    _G,
    __ADD("g_", k)
)) end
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
    local ____jo_239 = hyp(_G, dx, dy)
    if not __T(____jo_239) then
        ____jo_239 = 1
    end
    local d = ____jo_239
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
costOf = function(____, t) return math.floor(UNIT[__IX(t)].cost * 1.35 ^ G.bought[__IX(t)] * 0.92 ^ B(_G, "cheap") + 0.5) end
PROD = {{{1, 1, 1}}, {{1, 1 / 1.6, 1}, {2, 1.4, 1}}, {{1, 0.5, 1}, {2, 1 / 1.2, 1}, {3, 1.2, 1}}}
TIERC = {"#c4ccd4", "#46e0e8", "#e8c040"}
outCount = function(____, b)
    local ____temp_250
    if b.type == "chick" then
        ____temp_250 = T(_G, "brood")
    else
        ____temp_250 = 0
    end
    return __ADD(1, ____temp_250) * __SHL(1, b.lvl - 1)
end
function mkEnt(self, kind, x, y, face, spd)
    return {
        kind = kind,
        x = x,
        y = y,
        ly = y,
        ofs = rand(_G, -14, 14),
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
    sfx(_G, "spawn", 0.5, 0.25)
    local d = UNIT[__IX(____type)]
    local tm = TM[tier]
    local gt = 1 + 0.01 * GT(
        _G,
        __ADD("g_", ____type)
    )
    local hm = (1 + 0.15 * T(_G, "hp")) * tm * (1 + 0.12 * B(_G, "hp")) * gt
    local dm = (1 + 0.15 * T(_G, "dmg")) * tm * (1 + 0.12 * B(_G, "dmg")) * gt
    local y = rowY(_G, r) + rand(_G, -26, 26)
    __CM(
        G.units,
        "push",
        __TS__ObjectAssign(
            mkEnt(
                _G,
                ____type,
                SPAWN_X + rand(_G, 0, 22),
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
                spd = d.spd * TS[tier] * (1 + 0.1 * B(_G, "move")) * rand(_G, 0.9, 1.1),
                atk = d.atk / (1 + 0.1 * B(_G, "atk")),
                air = d.air,
                ranged = d.ranged,
                knock = d.knock,
                cd = rand(_G, 0, 0.5),
                rt = 0,
                tgt = NULL
            }
        )
    )
    if ____type == "cow" and tier >= 2 then
        local u = G.units[__LEN(G.units) - 1 + 1]
        u.art = true
        u.ranged = true
        u.range = tier == 3 and 175 or 150
        u.atk = (tier == 3 and 2.6 or 2.4) / (1 + 0.1 * B(_G, "atk"))
    end
end
function spawnEnemy(self, ev)
    local d = ENEMY[__IX(ev.type)]
    local df = DF(_G)
    local sc = 1 + 0.15 * (G.L - 1) + 0.1 * math.max(0, G.L - 10)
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
    local ____mkEnt_254 = mkEnt
    local ____G_252 = _G
    local ____ev_type_253 = ev.type
    local ____jo_251 = ev.x
    if not __T(____jo_251) then
        ____jo_251 = W + 18
    end
    local ____mkEnt_254_result_266 = ____mkEnt_254(
        ____G_252,
        ____ev_type_253,
        ____jo_251,
        laneY(_G, ev.lane) + (__T(d.boss) and 0 or rand(_G, -38, 38)),
        -1,
        d.spd
    )
    local ____temp_256 = d.hp * hs
    local ____temp_257 = d.hp * hs
    local ____temp_258 = d.dmg * (__T(d.boss) and 1 or sc) * DR(_G, df.dmg, G.L)
    local ____temp_259 = d.spd * df.spd * rand(_G, 0.9, 1.1)
    local ____d_atk_260 = d.atk
    local ____d_range_261 = d.range
    local ____d_gold_262 = d.gold
    local ____temp_263 = not not __T(d.fly)
    local ____temp_264 = not not __T(d.boss)
    local ____temp_265 = not not __T(d.elite)
    local ____jo_255 = d.armor
    if not __T(____jo_255) then
        ____jo_255 = 0
    end
    local e = __TS__ObjectAssign(
        ____mkEnt_254_result_266,
        {
            hp = ____temp_256,
            maxhp = ____temp_257,
            dmg = ____temp_258,
            spd = ____temp_259,
            atk = ____d_atk_260,
            range = ____d_range_261,
            gold = ____d_gold_262,
            fly = ____temp_263,
            boss = ____temp_264,
            elite = ____temp_265,
            armor = ____jo_255,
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
            sfx(_G, "mutant")
            toast(_G, "<b>变异丧尸</b>出现！浑身泛绿光，血量、攻击、速度大幅强化")
        end
    end
    e.vx = -e.spd
    __CM(G.enemies, "push", e)
    if __T(e.boss) then
        sfx(_G, "roar", 1, 0.5)
    end
end
function startAtk(self, o, t)
    o.atkT = 0
    o.hit = false
    o.pend = t
end
function fireShell(self, u, t)
    local ox = __ADD(u.x, (u.tier == 3 and 48 or 34) * u.face)
    local oy = u.y - (u.tier == 3 and 30 or 24)
    local n = u.tier == 3 and 2 or 1
    sfx(_G, "cannon", 0.75, 0.08)
    do
        local k = 0
        while k < n do
            local ____jo_268 = t.vx
            if not __T(____jo_268) then
                ____jo_268 = 0
            end
            local tx = __ADD(t.x, ____jo_268 * 0.25)
            local ty = aimY(_G, t) + (__T(k) and 3 or 0)
            local d = hyp(_G, tx - ox, ty - oy)
            __CM(
                G.shells,
                "push",
                {
                    sx = ox,
                    sy = oy,
                    tx = tx,
                    ty = ty,
                    k = -k * 0.15,
                    dur = math.max(0.14, d / 380),
                    h = 0,
                    dmg = u.dmg * (n > 1 and 0.75 or 1.05),
                    r = u.tier == 3 and 32 or 28,
                    x = ox,
                    y = oy,
                    gy = t.y
                }
            )
            k = k + 1
        end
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
        oy + 3,
        "#ff8a3a",
        5,
        50
    )
    smoke(
        _G,
        ox,
        oy,
        3,
        "#6a6460"
    )
    u.muzzle = 0.12
    u.x = u.x - 3 * u.face
end
function updShells(self, dt)
    for ____, s in __TS__Iterator(G.shells) do
        do
            s.k = s.k + dt / s.dur
            if __LT(s.k, 0) then
                goto __continue1056
            end
            local k = math.min(1, s.k)
            s.px = s.x
            s.py = s.y
            s.x = __ADD(s.sx, (s.tx - s.sx) * k)
            s.y = __ADD(s.sy, (s.ty - s.sy) * k) - math.sin(k * math.pi) * s.h
            if math.random() < 0.5 and __LT(
                __LEN(G.parts),
                880
            ) then
                __CM(G.parts, "push", {
                    x = s.x,
                    y = s.y,
                    vx = 0,
                    vy = -4,
                    life = 0.25,
                    col = "#8a8076",
                    g = 0
                })
            end
            if __LT(s.k, 1) then
                for ____, e in __TS__Iterator(G.enemies) do
                    do
                        if __T(e.dead) or __T(e.fly) then
                            goto __continue1060
                        end
                        if math.abs(e.x - s.x) < 9 and math.abs(aimY(_G, e) - s.y) < 12 then
                            s.k = 1
                            s.tx = s.x
                            s.ty = s.y
                            s.gy = e.y
                            break
                        end
                    end
                    ::__continue1060::
                end
            end
            if __GE(s.k, 1) then
                s.done = true
                local ____temp_269
                if s.gy == nil then
                    ____temp_269 = s.ty
                else
                    ____temp_269 = s.gy
                end
                local gy = ____temp_269
                for ____, e in __TS__Iterator(G.enemies) do
                    do
                        if __T(e.dead) or __T(e.fly) then
                            goto __continue1065
                        end
                        local d = hyp(_G, e.x - s.tx, (e.y - gy) * 1.4)
                        if __LT(d, s.r) then
                            hitEnemy(_G, e, s.dmg * (d < s.r * 0.4 and 1 or 0.7))
                            if not __T(e.dead) and not __T(e.boss) then
                                e.x = e.x + 6
                            end
                        end
                    end
                    ::__continue1065::
                end
                boomFx(_G, s.tx, s.ty, 16)
                dust(
                    _G,
                    s.tx,
                    __ADD(gy, 2),
                    26,
                    "#5a4a3a"
                )
            end
        end
        ::__continue1056::
    end
    G.shells = __CM(
        G.shells,
        "filter",
        function(____, s) return not __T(s.done) end
    )
end
function unitStrike(self, u)
    local t = u.pend
    if not __T(t) or __T(t.dead) then
        return
    end
    if u.tier == 3 and __T(SKL[__IX(u.kind)]) and __T(skillReady(_G, u)) and math.random() < SKL[__IX(u.kind)].p * (1 + 0.3 * B(_G, "skill")) then
        castUnitSkill(_G, u, t)
        if u.kind ~= "goose" then
            return
        end
    end
    if __T(u.art) then
        local dd = hyp(_G, t.x - u.x, t.y - u.y)
        if dd > 42 then
            fireShell(_G, u, t)
            return
        end
    end
    if __T(u.ranged) and not __T(u.art) then
        local ____jo_270 = u.tier
        if not __T(____jo_270) then
            ____jo_270 = 2
        end
        local mz = MZ[____jo_270]
        u.mzx = mz[1]
        u.mzy = mz[2]
        sfx(_G, u.tier == 3 and "rocket" or "shot_rifle", u.tier == 3 and 0.6 or 0.55, 0.05)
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
        sfx(_G, u.kind == "cow" and "hit_crash" or (u.kind == "goose" and u.tier == 3 and "hit_shock" or (u.kind == "chick" and "hit_blunt" or "hit_slash")), 0.6, 0.05)
        hitEnemy(_G, t, u.dmg)
        sparks(
            _G,
            t.x,
            aimY(_G, t),
            "#fff0c0",
            2,
            60
        )
        local ____ADD_result_272 = __ADD(u.x, 10.5 * u.face)
        local ____temp_273 = u.y - 13.5
        local ____u_face_274 = u.face
        local ____jo_271 = u.kind == "cow"
        if not __T(____jo_271) then
            ____jo_271 = u.tier == 3
        end
        __CM(G.fx, "push", {
            k = "slash",
            x = ____ADD_result_272,
            y = ____temp_273,
            dir = ____u_face_274,
            life = 0.16,
            max = 0.16,
            big = ____jo_271
        })
        if u.tier == 3 and (u.kind == "chick" or u.kind == "goose") then
            local R2 = u.kind == "chick" and 26 or 22
            local mul = u.kind == "chick" and 0.6 or 0.7
            local n = 0
            for ____, e in __TS__Iterator(G.enemies) do
                do
                    if e == t or __T(e.dead) or __T(e.fly) then
                        goto __continue1085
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
                ::__continue1085::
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
    if __T(e.elite) and __T(SKL[__IX(e.kind)]) and __T(skillReady(_G, e)) and __LT(
        math.random(),
        SKL[__IX(e.kind)].p
    ) and (t == "fence" or __T(t) and not __T(t.dead)) and __T(castEnemySkill(_G, e, t)) then
        return
    end
    if __T(e.ranged) then
        local fence = t == "fence"
        if not __T(fence) and (not __T(t) or __T(t.dead)) then
            return
        end
        local ____fence_275
        if __T(fence) then
            ____fence_275 = FENCE_X + WALL_W + 4
        else
            ____fence_275 = t.x
        end
        local tx = ____fence_275
        local ____fence_276
        if __T(fence) then
            ____fence_276 = e.y - 14
        else
            ____fence_276 = t.y - 8
        end
        local ty = ____fence_276
        local sx = __ADD(e.x, 8 * e.face)
        local sy = e.y - 18
        sfx(_G, "spit", 0.6, 0.08)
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
        sfx(_G, "stomp", 0.6, 0.3)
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
        radialCrack(
            _G,
            e.x - 34,
            e.y,
            6,
            36,
            "#8ef04a"
        )
        dust(
            _G,
            e.x - 34,
            e.y,
            56,
            "#5a4a3a"
        )
        return
    end
    if __T(t) and not __T(t.dead) then
        sfx(_G, "hit_flesh", 0.55, 0.06)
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
    local ____temp_279
    if tu.k == "tesla" then
        ____temp_279 = __ADD(y, 4) - (86 - TESTOP(_G, tu.lvl)) * KT
    else
        local ____temp_278
        if tu.k == "flame" then
            ____temp_278 = __ADD(y, 4) - (86 - FLTOP(_G, tu.lvl)) * KT
        else
            ____temp_278 = __ADD(y, 2)
        end
        ____temp_279 = ____temp_278
    end
    return ____temp_279
end
function updTurrets(self, dt)
    do
        local i = 0
        while i < 5 do
            do
                local tu = G.tur[i + 1]
                if not __T(tu) then
                    goto __continue1118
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
                                goto __continue1121
                            end
                            local dx = e.x - ox
                            local dy = aimY(_G, e) - sy
                            if dx < 0 or dx * dx + dy * dy > R * R then
                                goto __continue1121
                            end
                            if __LT(e.x, bx) then
                                bx = e.x
                                best = e
                            end
                        end
                        ::__continue1121::
                    end
                    tu.tgt = best
                end
                local t = tu.tgt
                if k == "tesla" then
                    if __T(t) and not __T(t.dead) and __LE(tu.cd, 0) then
                        tu.cd = 1.3
                        tu.glow = 0.25
                        sfx(_G, "zap", 0.6, 0.08)
                        local hits = {t}
                        local dm = 7 * turMult(_G, tu.lvl, tu.k)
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
                                        if __T(e.dead) or __T(__TS__ArrayIncludes(hits, e)) then
                                            goto __continue1130
                                        end
                                        local dx = e.x - last.x
                                        local dy = e.y - last.y
                                        local d = dx * dx + dy * dy
                                        if d < bd then
                                            bd = d
                                            nb = e
                                        end
                                    end
                                    ::__continue1130::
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
                    goto __continue1118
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
                        sfx(_G, "shot_mg", 0.45, 0.07)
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
                                dmg = 3 * turMult(_G, tu.lvl, tu.k),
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
                        sfx(_G, "flame", 0.45, 0.3)
                        if __LE(tu.cd, 0) then
                            tu.cd = 0.15
                            local dm = 0.7 * turMult(_G, tu.lvl, tu.k)
                            for ____, e in __TS__Iterator(G.enemies) do
                                do
                                    if __T(e.dead) or __T(e.fly) then
                                        goto __continue1142
                                    end
                                    local dx = e.x - ox
                                    local dy = aimY(_G, e) - sy
                                    local d = hyp(_G, dx, dy)
                                    if __LT(d, R) and math.abs(math.atan(dy, dx) - tu.ang) < 0.42 then
                                        hitEnemy(_G, e, dm)
                                    end
                                end
                                ::__continue1142::
                            end
                        end
                        local ____temp_280
                        if __GE(tu.lvl, 3) then
                            ____temp_280 = {-2.25, 2.25}
                        else
                            ____temp_280 = {0}
                        end
                        local nz = ____temp_280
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
                        sfx(_G, "rocket", 0.5, 0.1)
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
                                    dmg = 7 * turMult(_G, tu.lvl, tu.k),
                                    life = 3
                                }
                            )
                        else
                            tu.salvo = 0
                        end
                    end
                end
            end
            ::__continue1118::
            i = i + 1
        end
    end
end
function updRockets(self, dt)
    for ____, s in __TS__Iterator(G.shells) do
        do
            if __LT(s.k, 0) or s.px == nil then
                goto __continue1156
            end
            local dx = s.x - s.sx
            local dy = s.y - s.sy
            local ____jo_281 = hyp(_G, dx, dy)
            if not __T(____jo_281) then
                ____jo_281 = 1
            end
            local L = ____jo_281
            local ux = dx / L
            local uy = dy / L
            seg(
                _G,
                "#ff8a3a",
                3,
                s.x - ux * 16,
                s.y - uy * 16,
                s.x,
                s.y,
                0.45
            )
            seg(
                _G,
                "#ffd84a",
                1.5,
                s.x - ux * 10,
                s.y - uy * 10,
                s.x,
                s.y,
                0.9
            )
            ctx.globalAlpha = 1
            P(
                _G,
                "#05080a",
                s.x - 2.5,
                s.y - 2,
                6,
                4
            )
            P(
                _G,
                "#c4ccd4",
                s.x - 1.5,
                s.y - 1,
                4,
                2
            )
            P(
                _G,
                "#ffffff",
                __ADD(s.x, 1),
                s.y - 1,
                1,
                1
            )
        end
        ::__continue1156::
    end
    for ____, r in __TS__Iterator(G.rk) do
        do
            if __GT(r.delay, 0) then
                r.delay = r.delay - dt
                r.a = math.atan(r.vy, r.vx)
                goto __continue1159
            end
            r.life = r.life - dt
            if __T(r.t) and not __T(r.t.dead) then
                r.tx = r.t.x
                r.ty = aimY(_G, r.t)
            end
            local dx = r.tx - r.x
            local dy = r.ty - r.y
            local ____jo_282 = hyp(_G, dx, dy)
            if not __T(____jo_282) then
                ____jo_282 = 1
            end
            local d = ____jo_282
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
                            goto __continue1164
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
                    ::__continue1164::
                end
                boomFx(
                    _G,
                    r.x,
                    r.y,
                    __T(r.big) and 20 or 16
                )
                dust(
                    _G,
                    r.x,
                    __ADD(r.y, 6),
                    22,
                    "#5a4a3a"
                )
            end
        end
        ::__continue1159::
    end
    G.rk = __CM(
        G.rk,
        "filter",
        function(____, r) return not __T(r.dead) end
    )
    for ____, a in __TS__Iterator(G.ep) do
        do
            a.k = a.k + dt / a.dur
            if __LT(a.k, 0) then
                goto __continue1170
            end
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
                sfx(_G, "splash", 0.55, 0.08)
                burst(
                    _G,
                    a.tx,
                    a.ty,
                    "#b8ff50",
                    10,
                    70
                )
                sparks(
                    _G,
                    a.tx,
                    a.ty,
                    "#d8ff90",
                    5,
                    80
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
                if __T(a.pool) then
                    __CM(
                        G.pools,
                        "push",
                        {
                            x = a.tx,
                            y = __ADD(a.ty, 4),
                            r = rand(_G, 13, 17),
                            life = 3.6,
                            max = 3.6,
                            dmg = a.dmg * 0.4
                        }
                    )
                end
            end
        end
        ::__continue1170::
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
        if bw > 0 and not __T(G.sirenT) then
            G.sirenT = 1
            sfx(_G, "siren", 0.8, 2)
        end
        if bw < 0 then
            G.sirenT = 0
        end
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
        local ____spawnEnemy_287 = spawnEnemy
        local ____G_286 = _G
        local ____G_283, ____evI_284 = G, "evI"
        local ____G_evI_285 = ____G_283[____evI_284]
        ____G_283[____evI_284] = ____G_evI_285 + 1
        ____spawnEnemy_287(____G_286, G.events[____G_evI_285 + 1])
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
                            goto __continue1191
                        end
                        local d = UNIT[__IX(b.type)]
                        local L = PROD[b.lvl]
                        if not __T(b.tm) or __LEN(b.tm) ~= #L then
                            local ____jo_288 = b.tm
                            if not __T(____jo_288) then
                                local ____jo_289 = b.timer
                                if not __T(____jo_289) then
                                    ____jo_289 = 0
                                end
                                ____jo_288 = {____jo_289}
                            end
                            local o = ____jo_288
                            b.tm = __TS__ArrayMap(
                                L,
                                function(____, l, i)
                                    local ____jo_290 = o[i + 1]
                                    if not __T(____jo_290) then
                                        ____jo_290 = 0
                                    end
                                    return ____jo_290
                                end
                            )
                        end
                        if __T(G.cheer) then
                            local ____jo_291 = b.pulse
                            if not __T(____jo_291) then
                                ____jo_291 = 0
                            end
                            b.pulse = math.max(0, ____jo_291 - dt)
                            goto __continue1191
                        end
                        local ps = 1 + 0.1 * T(_G, "brood") + 0.1 * B(_G, "prod") + 0.01 * GT(_G, "g_prod")
                        do
                            local i = 0
                            while i < #L do
                                local ev = d.every * L[i + 1][2] / ps
                                local ____b_tm_292, ____temp_293 = b.tm, i + 1
                                ____b_tm_292[____temp_293] = ____b_tm_292[____temp_293] + dt
                                if __GE(b.tm[i + 1], ev) then
                                    local ____b_tm_294, ____temp_295 = b.tm, i + 1
                                    ____b_tm_294[____temp_295] = ____b_tm_294[____temp_295] - ev
                                    b.pulse = 0.3
                                    local n = L[i + 1][3]
                                    do
                                        local j = 0
                                        while j < n do
                                            spawnUnit(_G, b.type, r, L[i + 1][1])
                                            j = j + 1
                                        end
                                    end
                                end
                                i = i + 1
                            end
                        end
                        b.timer = b.tm[1]
                        local ____jo_296 = b.pulse
                        if not __T(____jo_296) then
                            ____jo_296 = 0
                        end
                        b.pulse = math.max(0, ____jo_296 - dt)
                    end
                    ::__continue1191::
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
                goto __continue1202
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
            if not (u.skT == nil) then
                u.skT = u.skT - dt
            end
            if __GT(u.chg, 0) and not __T(G.cheer) then
                updCharge(_G, u, dt)
                goto __continue1202
            end
            if __GT(u.stun, 0) and not __T(G.cheer) then
                u.stun = u.stun - dt
                halt(_G, u)
                u.atkT = -1
                goto __continue1202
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
                goto __continue1202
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
                goto __continue1202
            end
            if __LE(u.rt, 0) or not __T(u.tgt) or __T(u.tgt.dead) then
                u.rt = 0.3
                local ____nearest_299 = nearest
                local ____array_298 = __TS__SparseArrayNew(
                    _G,
                    EB,
                    u.x,
                    u.y,
                    __T(u.ranged) and 180 or 110
                )
                local ____u_air_297
                if __T(u.air) then
                    ____u_air_297 = NULL
                else
                    ____u_air_297 = groundOnly
                end
                __TS__SparseArrayPush(____array_298, ____u_air_297)
                u.tgt = ____nearest_299(__TS__SparseArraySpread(____array_298))
                if not __T(u.tgt) then
                    u.rt = 0.8 + math.random() * 0.4
                    local ____nearest_302 = nearest
                    local ____array_301 = __TS__SparseArrayNew(
                        _G,
                        EB,
                        u.x,
                        u.y,
                        340
                    )
                    local ____u_air_300
                    if __T(u.air) then
                        ____u_air_300 = NULL
                    else
                        ____u_air_300 = groundOnly
                    end
                    __TS__SparseArrayPush(____array_301, ____u_air_300)
                    u.tgt = ____nearest_302(__TS__SparseArraySpread(____array_301))
                end
            end
            local t = u.tgt
            if __T(t) and not __T(t.dead) then
                local dx = t.x - u.x
                local dy = t.y - u.y
                local ____jo_303 = hyp(_G, dx, dy)
                if not __T(____jo_303) then
                    ____jo_303 = 1
                end
                local d = ____jo_303
                local reach = __ADD(
                    u.range,
                    __T(t.boss) and 36 or 9
                )
                if __GT(d, reach) then
                    local ____steer_306 = steer
                    local ____G_305 = _G
                    local ____temp_304
                    if d > reach * 2 then
                        ____temp_304 = u.ofs
                    else
                        ____temp_304 = u.ofs * 0.4
                    end
                    ____steer_306(
                        ____G_305,
                        u,
                        dx,
                        __ADD(dy, ____temp_304),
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
                goto __continue1202
            end
            u.y = clamp(_G, u.y, FIELD_T + 24, FIELD_B - 6)
        end
        ::__continue1202::
    end
    local sf = __GT(G.slow, 0) and 0.4 or 1
    for ____, e in __TS__Iterator(G.enemies) do
        do
            if __T(e.dead) then
                goto __continue1224
            end
            local A = ANIM[__IX(e.kind)]
            e.cd = e.cd - dt
            e.at = e.at + dt * (__GT(G.slow, 0) and 0.5 or 1)
            e.hf = math.max(0, e.hf - dt)
            e.mv = false
            if not (e.skT == nil) then
                e.skT = e.skT - dt
            end
            if __GT(e.rage, 0) then
                e.rage = e.rage - dt
                e.cd = e.cd - dt * 0.8
                if math.random() < dt * 14 and __LT(
                    __LEN(G.parts),
                    900
                ) then
                    __CM(
                        G.parts,
                        "push",
                        {
                            x = __ADD(
                                e.x,
                                rand(_G, -10, 10)
                            ),
                            y = e.y - rand(_G, 10, 44) * SC,
                            vx = rand(_G, -6, 6),
                            vy = -rand(_G, 20, 40),
                            life = 0.5,
                            col = math.random() < 0.5 and "#ff3a2a" or "#ff8a3a",
                            g = -20
                        }
                    )
                end
            end
            if __GT(e.hop, 0) then
                e.hop = e.hop - dt
                halt(_G, e)
                goto __continue1224
            end
            if __GT(e.stun, 0) then
                e.stun = e.stun - dt
                halt(_G, e)
                e.atkT = -1
                goto __continue1224
            end
            if __T(e.boss) then
                if e.skT == nil then
                    e.skT = 5
                end
                if __LE(e.skT, 0) and __LT(e.atkT, 0) and __T(__CM(
                    G.units,
                    "some",
                    function(____, u)
                        local ____ja_307 = not __T(u.dead)
                        if __T(____ja_307) then
                            ____ja_307 = __LT(u.x, e.x)
                        end
                        local ____ja_308 = ____ja_307
                        if __T(____ja_308) then
                            ____ja_308 = e.x - u.x < (e.kind == "ogre" and 170 or 300)
                        end
                        return ____ja_308
                    end
                )) then
                    if e.kind == "ogre" then
                        castOgre(_G, e)
                    else
                        castBoss(_G, e)
                        e.atkT = 0
                        e.hit = true
                    end
                end
            end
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
                goto __continue1224
            end
            if __GT(e.slowT, 0) then
                e.slowT = e.slowT - dt
            end
            local sp = e.spd * sf * (__GT(e.slowT, 0) and 0.4 or 1) * (__GT(e.rage, 0) and 1.4 or 1)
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
                goto __continue1224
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
                local ____jo_309 = hyp(_G, dx, dy)
                if not __T(____jo_309) then
                    ____jo_309 = 1
                end
                local d = ____jo_309
                local reach = __ADD(
                    e.range,
                    __T(e.boss) and 30 or 6
                )
                if __GT(d, reach) then
                    local ____steer_312 = steer
                    local ____G_311 = _G
                    local ____temp_310
                    if d > reach * 2 then
                        ____temp_310 = e.ofs
                    else
                        ____temp_310 = e.ofs * 0.4
                    end
                    ____steer_312(
                        ____G_311,
                        e,
                        dx,
                        __ADD(dy, ____temp_310),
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
        ::__continue1224::
    end
    separate(_G, dt)
    updTurrets(_G, dt)
    updRockets(_G, dt)
    updShells(_G, dt)
    for ____, p in __TS__Iterator(G.proj) do
        do
            if __GT(p.delay, 0) then
                p.delay = p.delay - dt
                goto __continue1254
            end
            local t = p.t
            if __T(t.dead) then
                p.dead = true
                goto __continue1254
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
        ::__continue1254::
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
    updDying(_G, dt)
    updDomes(_G, dt)
    updPools(_G, dt)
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
    if not __T(G.over) and __T(__LEN(G.enemies)) then
        if math.random() < dt * 0.35 then
            sfx(_G, "groan", 0.45, 2.5)
        end
        if math.random() < dt * 0.5 and __T(__CM(
            G.enemies,
            "some",
            function(____, e) return e.fly end
        )) then
            sfx(_G, "crow", 0.4, 2)
        end
    end
    if __T(B(_G, "regen")) and not __T(G.over) then
        G.fence = math.min(
            G.fenceMax,
            __ADD(
                G.fence,
                G.fenceMax * 0.004 * B(_G, "regen") * dt
            )
        )
    end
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
            sfx(_G, "lose", 1, 1)
        elseif __T(G.tut) then
            tutTick(_G, dt)
        elseif __GE(
            G.evI,
            __LEN(G.events)
        ) and __LEN(G.enemies) == 0 then
            if __T(G.endless) then
                nextWave(_G)
            else
                G.over = true
                G.won = true
                G.endT = 3.2
                G.cheer = true
                sfx(_G, "win", 1, 1)
            end
        end
    else
        G.endT = G.endT - dt
        if __LE(G.endT, 0) and state == "play" then
            finish(_G)
        end
    end
end
CDP = function() return 15 * 0.85 ^ B(_G, "cd") end
CDS = function() return 28 * 0.85 ^ B(_G, "cd") end
function throwPumpkin(self, x, y)
    local dmg = 40 * (1 + 0.2 * T(_G, "dmg")) * SKP(_G)
    G.cdP = CDP(_G)
    G.armed = false
    sfx(_G, "whistle", 0.8, 0.2)
    __CM(G.gfx, "push", {
        k = "reticle",
        x = x,
        y = y,
        life = 0.6,
        max = 0.6
    })
    __CM(G.fx, "push", {
        k = "shell",
        x = x,
        y = y,
        life = 0.45,
        max = 0.45
    })
    after(
        _G,
        0.45,
        function()
            local k0 = G.kills
            for ____, e in __TS__Iterator(G.enemies) do
                local dx = e.x - x
                local dy = e.y - y
                if dx * dx + dy * dy < 68 * 68 then
                    hitEnemy(_G, e, dmg)
                    if not __T(e.dead) and not __T(e.boss) and not __T(e.fly) then
                        local ____jo_313 = e.stun
                        if not __T(____jo_313) then
                            ____jo_313 = 0
                        end
                        e.stun = math.max(____jo_313, 0.6)
                    end
                end
            end
            stMax(_G, "strikeMax", G.kills - k0)
            boomFx(_G, x, y - 8, 44)
            radialCrack(
                _G,
                x,
                y,
                9,
                52,
                "#ffb040"
            )
            dust(
                _G,
                x,
                y,
                72,
                "#5a4a3a"
            )
            addDecal(
                _G,
                "s",
                x,
                __ADD(y, 2),
                1.6
            )
            __CM(G.rings, "push", {
                x = x,
                y = y,
                life = 0.45,
                max = 0.45,
                col = "#ffb040",
                beam = true
            })
            G.shake = 0.8
            G.flash = math.max(G.flash, 0.12)
            after(
                _G,
                0.12,
                function() return boomFx(
                    _G,
                    __ADD(
                        x,
                        rand(_G, -20, 20)
                    ),
                    y - 4 + rand(_G, -8, 8),
                    16
                ) end
            )
            after(
                _G,
                0.22,
                function() return boomFx(
                    _G,
                    __ADD(
                        x,
                        rand(_G, -20, 20)
                    ),
                    y - 4 + rand(_G, -8, 8),
                    12
                ) end
            )
        end
    )
end
function storm(self)
    G.slow = 5
    G.cdS = CDS(_G)
    G.flash = 0.35
    local cx = (FENCE_X + WALL_W + W) / 2
    local cy = (FIELD_T + FIELD_B) / 2
    local dm = 5 * (1 + 0.2 * T(_G, "dmg")) * SKP(_G)
    sfx(_G, "emp", 1, 0.3)
    __CM(G.fx, "push", {
        k = "emp",
        x = cx,
        y = cy,
        life = 0.9,
        max = 0.9
    })
    sparks(
        _G,
        cx,
        cy,
        "#ffffff",
        16,
        160
    )
    for ____, e in __TS__Iterator(G.enemies) do
        local d = hyp(_G, e.x - cx, (e.y - cy) * 1.6)
        after(
            _G,
            math.min(0.85, d / 620 * 0.8),
            function()
                if __T(e.dead) then
                    return
                end
                hitEnemy(_G, e, dm)
                sparks(
                    _G,
                    e.x,
                    aimY(_G, e),
                    "#d0fcff",
                    3,
                    60
                )
                __CM(
                    G.fx,
                    "push",
                    {
                        k = "bolt",
                        pts = boltPath(
                            _G,
                            {
                                {
                                    e.x - 9,
                                    aimY(_G, e) - 8
                                },
                                {
                                    __ADD(e.x, 9),
                                    aimY(_G, e) + 6
                                }
                            }
                        ),
                        life = 0.18,
                        max = 0.18
                    }
                )
            end
        )
    end
end
SKL = {
    chick = {name = "地裂冲击", col = "#ffb040", cd = 9, p = 0.35},
    goose = {name = "雷霆护盾", col = "#46e0e8", cd = 12, p = 0.35},
    rabbit = {name = "集束火箭", col = "#ff5a2e", cd = 10, p = 0.35},
    cow = {name = "钢铁冲锋", col = "#ffd84a", cd = 11, p = 0.4},
    spitter = {name = "腐蚀酸雨", col = "#8ef04a", cd = 10, p = 0.4},
    brute = {name = "暴怒咆哮", col = "#ff3a3a", cd = 11, p = 0.35},
    king = {name = "骨刺地狱", col = "#e0d8c4", cd = 9, p = 1},
    toxic = {name = "剧毒爆发", col = "#8ef04a", cd = 11, p = 0.35},
    ogre = {name = "裂地重踏", col = "#ff8a3a", cd = 10, p = 1}
}
inFront = function(____, o, e, len, half)
    local dx = (e.x - o.x) * o.face
    local ____ja_335 = dx > -6
    if __T(____ja_335) then
        ____ja_335 = __LT(dx, len)
    end
    local ____ja_336 = ____ja_335
    if __T(____ja_336) then
        ____ja_336 = __LT(
            math.abs(e.y - o.y),
            half
        )
    end
    return ____ja_336
end
domeCover = function(____, u)
    for ____, d in __TS__Iterator(G.domes) do
        if math.abs(u.x - d.x) < 42 and math.abs(u.y - d.y) < 28 then
            return true
        end
    end
    return false
end
DSTYLE = {
    miner = "flat",
    hazmat = "zfall",
    toxic = "kneel",
    ogre = "boss",
    chick = "fall",
    goose = "fall",
    rabbit = "fall",
    cow = "wreck",
    rat = "zfall",
    runner = "zfall",
    spitter = "zfall",
    crawler = "flat",
    beetle = "pop",
    crow = "crow",
    brute = "kneel",
    king = "boss"
}
DDUR = {
    fall = 1.15,
    wreck = 1.7,
    zfall = 1.35,
    flat = 1,
    pop = 1.1,
    crow = 1.3,
    kneel = 1.7,
    boss = 3
}
eo = function(____, q) return 1 - (1 - q) * (1 - q) end
ei = function(____, q) return q * q end
function drawDying(self, g)
    local t = g.t
    local k = K * g.sc
    local ____jo_362 = g.c.r
    if not __T(____jo_362) then
        ____jo_362 = 1
    end
    local rr = ____jo_362
    local w = g.c.width * k / rr
    local h = g.c.height * k / rr
    local f = g.face
    local ang = 0
    local dx = 0
    local dy = 0
    local sx = 1
    local sy = 1
    local a = 1
    local wh = 0
    local gl = 0
    local function fade(____, t0)
        local ____temp_363
        if __GT(t, t0) then
            ____temp_363 = math.max(0, 1 - (t - t0) / (g.dur - t0))
        else
            ____temp_363 = 1
        end
        return ____temp_363
    end
    if __LT(t, 0.07) then
        wh = 1
    end
    if g.st == "fall" then
        local q = math.min(1, t / 0.36)
        ang = __TS__Number(-f) * 1.571 * ei(_G, q)
        dx = __TS__Number(-f) * 10 * eo(_G, q)
        dy = -math.sin(q * 3.14) * 6
        if q >= 1 then
            local b = math.max(0, 1 - (t - 0.36) / 0.18)
            dy = dy - math.sin(b * 3.14) * 2 * b
        end
        a = fade(_G, 0.75)
    elseif g.st == "zfall" then
        local q = math.min(1, t / 0.4)
        ang = __TS__Number(-f) * 1.571 * ei(_G, q)
        dx = __TS__Number(-f) * 6 * eo(_G, q)
        dy = -math.sin(q * 3.14) * 3
        a = fade(_G, 0.8)
        local ____temp_364
        if __GT(t, 0.6) then
            ____temp_364 = math.min(1, (t - 0.6) / 0.4) * 0.5
        else
            ____temp_364 = 0
        end
        gl = ____temp_364
        local ____temp_365
        if __GT(t, 0.8) then
            ____temp_365 = (t - 0.8) * 8
        else
            ____temp_365 = 0
        end
        dy = dy + ____temp_365
    elseif g.st == "flat" then
        local q = math.min(1, t / 0.22)
        sy = 1 - 0.62 * eo(_G, q)
        sx = 1 + 0.3 * eo(_G, q)
        a = fade(_G, 0.55)
        gl = __GT(t, 0.4) and 0.5 or 0
    elseif g.st == "pop" then
        if __GE(t, 0.42) then
            return
        end
        local q = t / 0.42
        sx = 1 + 0.28 * q
        sy = 1 + 0.2 * q
        dx = (math.random() - 0.5) * 2.5 * q
        gl = 0.5 + 0.5 * math.sin(t * 40)
    elseif g.st == "crow" then
        local q = math.min(1, t / 0.5)
        dy = (g.gy - g.y) * ei(_G, q)
        ang = f * (q * 8.5)
        if q >= 1 then
            ang = f * 3.14
        end
        a = fade(_G, 0.8)
    elseif g.st == "kneel" then
        if __LT(t, 0.35) then
            dx = __TS__Number(-f) * 4 * eo(_G, t / 0.35)
        else
            local q = math.min(1, (t - 0.35) / 0.5)
            dx = __TS__Number(-f) * 4
            dy = 5 * eo(
                _G,
                math.min(1, (t - 0.35) / 0.2)
            )
            sy = 1 - 0.12 * math.min(1, (t - 0.35) / 0.2)
            ang = f * 1.45 * ei(_G, q)
        end
        a = fade(_G, 1.15)
    elseif g.st == "wreck" then
        local q = math.min(1, t / 0.5)
        dy = -math.sin(q * 3.14) * 18
        local ____temp_367 = __TS__Number(-f) * 0.6 * math.sin(q * 3.14)
        local ____temp_366
        if q >= 1 then
            ____temp_366 = __TS__Number(-f) * 0.08
        else
            ____temp_366 = 0
        end
        ang = ____temp_367 + ____temp_366
        a = fade(_G, 1.05)
    elseif g.st == "boss" then
        if __LT(t, 1.3) then
            dx = (math.random() - 0.5) * 4
            wh = math.sin(t * 22) > 0.7 and 0.6 or 0
            gl = 0.4 + 0.4 * math.sin(t * 16)
        else
            local q = math.min(1, (t - 1.3) / 0.55)
            ang = __TS__Number(-f) * 1.45 * ei(_G, q)
            dx = __TS__Number(-f) * 14 * eo(_G, q)
        end
        a = fade(_G, 2.1)
    end
    ctx:save()
    ctx:translate(
        math.floor(__ADD(g.x, dx) * 2 + 0.5) / 2,
        __ADD(g.y, dy)
    )
    if __T(ang) then
        ctx:rotate(ang)
    end
    local ____ctx_369 = ctx
    local ____ctx_scale_370 = ctx.scale
    local ____g_flip_368
    if __T(g.flip) then
        ____g_flip_368 = -sx
    else
        ____g_flip_368 = sx
    end
    ____ctx_scale_370(____ctx_369, ____g_flip_368, sy)
    ctx.globalAlpha = a * (g.st == "wreck" and 0.75 or 1)
    ctx:drawImage(
        g.c,
        __TS__Number(-g.ax) * k,
        __TS__Number(-g.ay) * k,
        w,
        h
    )
    if gl > 0 and __T(g.gr) then
        ctx.globalAlpha = a * gl
        ctx:drawImage(
            g.gr,
            __TS__Number(-g.ax) * k,
            __TS__Number(-g.ay) * k,
            w,
            h
        )
    end
    if wh > 0 and __T(g.w) then
        ctx.globalAlpha = a * wh
        ctx:drawImage(
            g.w,
            __TS__Number(-g.ax) * k,
            __TS__Number(-g.ay) * k,
            w,
            h
        )
    end
    ctx:restore()
    ctx.globalAlpha = 1
end
function oval(self, col, x, y, rx, ry, a)
    if __LE(rx, 0) or __LE(ry, 0) or __LE(a, 0) then
        return
    end
    local st = math.max(
        1.5,
        math.floor(math.max(rx, ry) / 14 / 1.5 + 0.5) * 1.5
    )
    ctx.globalAlpha = math.min(1, a)
    ctx.fillStyle = col
    local y0 = math.floor((y - ry) / st + 0.5) * st
    do
        local yy = y0
        while __LT(
            yy,
            __ADD(y, ry)
        ) do
            do
                local t = (yy + st / 2 - y) / ry
                if t <= -1 or t >= 1 then
                    goto __continue1521
                end
                local hw = rx * math.sqrt(1 - t * t)
                local xl = math.floor((x - hw) / st + 0.5) * st
                local xr = math.floor(__ADD(x, hw) / st + 0.5) * st
                if xr > xl then
                    ctx:fillRect(xl, yy, xr - xl, st)
                end
            end
            ::__continue1521::
            yy = yy + st
        end
    end
end
function disk(self, col, x, y, r, a)
    oval(
        _G,
        col,
        x,
        y,
        r,
        r,
        a
    )
end
function drawGloom(self, tt)
    local x0 = FENCE_X + WALL_W + (W - FENCE_X - WALL_W) * 0.36
    local x1 = W
    local top = FIELD_T
    local h = BAR_T - FIELD_T
    if __T(GLOOM) then
        ctx.globalAlpha = 1
        ctx:drawImage(
            GLOOM,
            x0,
            top,
            x1 - x0,
            h
        )
    end
    do
        local k = 0
        while k < 7 do
            local sp = 6 + k * 1.7
            local x = x1 - __MOD(tt * sp + k * 97, (x1 - x0) * 1.15) + 40
            local y = top + __MOD(k * 61, h)
            local r = 46 + __MOD(k, 3) * 18
            local f = math.max(
                0,
                math.min(1, (x - x0) / (x1 - x0))
            )
            oval(
                _G,
                "#060a10",
                x,
                y + math.sin(tt * 0.4 + k) * 8,
                r * 1.6,
                r * 0.55,
                0.05 * f
            )
            k = k + 1
        end
    end
    ctx.globalAlpha = 1
end
function drawGroundFx(self, tt)
    for ____, p in __TS__Iterator(G.pools) do
        local a = math.min(1, p.life / 0.5, (p.max - p.life) / 0.25 + 0.2)
        local r = p.r
        oval(
            _G,
            "#0e1a08",
            p.x,
            p.y,
            __ADD(r, 2),
            r * 0.5 + 1.5,
            0.8 * a
        )
        oval(
            _G,
            "#2a5a12",
            p.x,
            p.y,
            r,
            r * 0.5,
            0.85 * a
        )
        oval(
            _G,
            "#5aa828",
            p.x - 1,
            p.y - 0.5,
            r * 0.7,
            r * 0.32,
            0.75 * a
        )
        oval(
            _G,
            "#a8f060",
            p.x - r * 0.3,
            p.y - r * 0.12,
            r * 0.25,
            r * 0.1,
            0.6 * a
        )
        do
            local i = 0
            while i < 3 do
                local ph = __MOD(tt * 1.6 + i * 0.37 + p.x * 0.01, 1)
                local bx = __ADD(
                    p.x,
                    math.sin(__ADD(i * 2.4, p.x)) * r * 0.55
                )
                local by = __ADD(
                    p.y,
                    math.cos(i * 1.7) * r * 0.18
                )
                if ph < 0.8 then
                    ctx.strokeStyle = "#c8ff80"
                    ctx.lineWidth = 0.75
                    ctx.globalAlpha = a * (1 - ph)
                    ctx:beginPath()
                    ctx:arc(
                        bx,
                        by - ph * 2,
                        1 + ph * 2.5,
                        0,
                        6.29
                    )
                    ctx:stroke()
                end
                i = i + 1
            end
        end
    end
    for ____, g in __TS__Iterator(G.gfx) do
        local q = 1 - g.life / g.max
        if g.k == "crack" then
            for ____, s in __TS__Iterator(g.segs) do
                do
                    if q * 2 < s[5] * 0.6 then
                        goto __continue1538
                    end
                    seg(
                        _G,
                        "#0a0806",
                        2.2,
                        s[1],
                        s[2],
                        s[3],
                        s[4],
                        math.min(1, g.life / 0.3)
                    )
                    seg(
                        _G,
                        g.col,
                        0.9,
                        s[1],
                        s[2],
                        s[3],
                        s[4],
                        (1 - q) * 1.2
                    )
                end
                ::__continue1538::
            end
        elseif g.k == "dust" then
            local r = g.r * (0.4 + 0.6 * eo(_G, q))
            oval(
                _G,
                g.col,
                g.x,
                g.y,
                r,
                r * 0.32,
                (1 - q) * 0.55
            )
            oval(
                _G,
                "#c8b898",
                g.x,
                g.y - 1,
                r * 0.6,
                r * 0.18,
                (1 - q) * 0.3
            )
        elseif g.k == "shock" then
            local ____ctx_372 = ctx
            local ____jo_371 = g.col
            if not __T(____jo_371) then
                ____jo_371 = "#fff0c0"
            end
            ____ctx_372.strokeStyle = ____jo_371
            ctx.lineWidth = 2.5 * (1 - q) + 0.5
            ctx.globalAlpha = 1 - q
            ctx:beginPath()
            ctx:ellipse(
                g.x,
                g.y,
                g.r * eo(_G, q),
                g.r * eo(_G, q) * 0.35,
                0,
                0,
                6.29
            )
            ctx:stroke()
        elseif g.k == "warn" then
            local pl = 0.5 + 0.5 * math.sin(tt * 30)
            local r = g.r * (0.5 + 0.5 * eo(
                _G,
                math.min(1, q * 1.6)
            ))
            oval(
                _G,
                "#ff3a2a",
                g.x,
                g.y,
                r,
                r * 0.36,
                0.12 + 0.1 * pl
            )
            ctx.globalAlpha = 0.6 + 0.3 * pl
            ctx.strokeStyle = "#ff3a2a"
            ctx.lineWidth = 2
            ctx:beginPath()
            ctx:ellipse(
                g.x,
                g.y,
                g.r,
                g.r * 0.36,
                0,
                0,
                6.29
            )
            ctx:stroke()
            ctx.lineWidth = 1
            ctx:beginPath()
            ctx:ellipse(
                g.x,
                g.y,
                r,
                r * 0.36,
                0,
                0,
                6.29
            )
            ctx:stroke()
        elseif g.k == "scorch" then
            oval(
                _G,
                "#141210",
                g.x,
                g.y,
                7,
                2.5,
                0.5 * (1 - q)
            )
            if q < 0.3 then
                oval(
                    _G,
                    "#ff8a3a",
                    g.x,
                    g.y,
                    4,
                    1.5,
                    0.6 * (1 - q / 0.3)
                )
            end
        elseif g.k == "mark" then
            local pl = 0.5 + 0.5 * math.sin(tt * 24)
            ctx.globalAlpha = 0.4 + 0.4 * pl
            ctx.strokeStyle = "#ff3a2a"
            ctx.lineWidth = 1.2
            ctx:beginPath()
            ctx:moveTo(g.x - 5, g.y - 2)
            ctx:lineTo(g.x - 1, g.y)
            ctx:lineTo(
                __ADD(g.x, 5),
                g.y - 1.5
            )
            ctx:moveTo(g.x - 1, g.y)
            ctx:lineTo(
                __ADD(g.x, 1),
                __ADD(g.y, 2.5)
            )
            ctx:stroke()
            oval(
                _G,
                "#ff3a2a",
                g.x,
                g.y,
                6 * q + 2,
                (6 * q + 2) * 0.35,
                0.15 + 0.15 * pl
            )
        elseif g.k == "reticle" then
            local r = 22 - 12 * eo(
                _G,
                math.min(1, q * 2)
            )
            local a = math.min(1, g.life / 0.25)
            local rot = tt * 4
            ctx.globalAlpha = a
            ctx.strokeStyle = "#ff3a2a"
            ctx.lineWidth = 1.5
            ctx:beginPath()
            ctx:ellipse(
                g.x,
                g.y,
                r,
                r * 0.45,
                0,
                0,
                6.29
            )
            ctx:stroke()
            ctx.lineWidth = 1
            ctx:beginPath()
            ctx:ellipse(
                g.x,
                g.y,
                r + 6,
                (r + 6) * 0.45,
                0,
                rot,
                rot + 1.2
            )
            ctx:stroke()
            ctx:beginPath()
            ctx:ellipse(
                g.x,
                g.y,
                r + 6,
                (r + 6) * 0.45,
                0,
                rot + 3.14,
                rot + 4.34
            )
            ctx:stroke()
            for ____, ____value in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}}) do
                local ux = ____value[1]
                local uy = ____value[2]
                seg(
                    _G,
                    "#ff6a4a",
                    1.5,
                    __ADD(g.x, ux * (r - 4)),
                    __ADD(g.y, uy * (r - 4) * 0.45),
                    __ADD(g.x, ux * (r + 4)),
                    __ADD(g.y, uy * (r + 4) * 0.45),
                    a
                )
            end
            oval(
                _G,
                "#ff3a2a",
                g.x,
                g.y,
                2,
                1,
                a
            )
            oval(
                _G,
                "#ff3a2a",
                g.x,
                g.y,
                r,
                r * 0.45,
                a * 0.12
            )
        elseif g.k == "gas" then
            local r = g.r * (0.5 + 0.5 * eo(
                _G,
                math.min(1, q * 1.5)
            ))
            do
                local i = 0
                while i < 4 do
                    local ox = math.sin(i * 1.9 + q * 3) * r * 0.35
                    local oy = -q * 12 + math.cos(i * 2.3) * r * 0.12
                    oval(
                        _G,
                        __T(__MOD(i, 2)) and "#4a7a2a" or "#6a9a3a",
                        __ADD(g.x, ox),
                        __ADD(g.y, oy),
                        r * 0.6,
                        r * 0.32,
                        (1 - q) * 0.35
                    )
                    i = i + 1
                end
            end
        elseif g.k == "rock" then
            local ____temp_374
            if q < 0.25 then
                ____temp_374 = q / 0.25
            else
                local ____temp_373
                if q > 0.7 then
                    ____temp_373 = math.max(0, 1 - (q - 0.7) / 0.3)
                else
                    ____temp_373 = 1
                end
                ____temp_374 = ____temp_373
            end
            local up = ____temp_374
            local h = g.h * up
            if h > 0.5 then
                ctx.globalAlpha = 1
                ctx.fillStyle = "#2a2420"
                ctx:beginPath()
                ctx:moveTo(
                    g.x - 6,
                    __ADD(g.y, 1)
                )
                ctx:lineTo(g.x - 3 - g.seed * 2, g.y - h)
                ctx:lineTo(
                    __ADD(g.x, 2),
                    g.y - h * 0.8
                )
                ctx:lineTo(
                    __ADD(g.x, 6),
                    __ADD(g.y, 1)
                )
                ctx:closePath()
                __CM(ctx, "fill")
                ctx.fillStyle = "#6a5a48"
                ctx:beginPath()
                ctx:moveTo(g.x - 4.5, g.y)
                ctx:lineTo(g.x - 2.5 - g.seed * 2, g.y - h + 1.5)
                ctx:lineTo(
                    __ADD(g.x, 1.5),
                    g.y - h * 0.8 + 1
                )
                ctx:lineTo(
                    __ADD(g.x, 4.5),
                    g.y
                )
                ctx:closePath()
                __CM(ctx, "fill")
                P(
                    _G,
                    "#a89880",
                    g.x - 2.5 - g.seed * 2,
                    g.y - h + 1.5,
                    2,
                    1.5
                )
            end
        end
    end
    ctx.globalAlpha = 1
end
function drawSpikes(self)
    for ____, s in __TS__Iterator(G.spikes) do
        do
            local q = s.t / s.dur
            local ____temp_376
            if q < 0.1 then
                ____temp_376 = eo(_G, q / 0.1)
            else
                local ____temp_375
                if q > 0.75 then
                    ____temp_375 = math.max(0, 1 - (q - 0.75) / 0.25)
                else
                    ____temp_375 = 1
                end
                ____temp_376 = ____temp_375
            end
            local up = ____temp_376
            local h = s.h * up
            if h < 1 then
                goto __continue1557
            end
            local tx = __ADD(s.x, s.lean * h)
            local ty = s.y - h
            ctx.globalAlpha = 1
            ctx.fillStyle = "#0a0806"
            ctx:beginPath()
            ctx:moveTo(
                s.x - s.w / 2 - 1,
                __ADD(s.y, 1)
            )
            ctx:lineTo(tx, ty - 1.5)
            ctx:lineTo(
                __ADD(
                    __ADD(s.x, s.w / 2),
                    1
                ),
                __ADD(s.y, 1)
            )
            ctx:closePath()
            __CM(ctx, "fill")
            ctx.fillStyle = "#b0a690"
            ctx:beginPath()
            ctx:moveTo(s.x - s.w / 2, s.y)
            ctx:lineTo(tx, ty)
            ctx:lineTo(
                __ADD(s.x, s.w / 2),
                s.y
            )
            ctx:closePath()
            __CM(ctx, "fill")
            ctx.fillStyle = "#e8e0cc"
            ctx:beginPath()
            ctx:moveTo(s.x - s.w / 2 + 1, s.y)
            ctx:lineTo(tx, ty + 1)
            ctx:lineTo(s.x, s.y)
            ctx:closePath()
            __CM(ctx, "fill")
            P(
                _G,
                "#8a1a14",
                tx - 1,
                ty + 2,
                2,
                math.min(4, h * 0.2)
            )
            P(
                _G,
                "#3a2a1a",
                s.x - s.w / 2 - 2,
                s.y - 1,
                __ADD(s.w, 4),
                2.5
            )
            P(
                _G,
                "#5a4a3a",
                s.x - s.w / 2 - 1,
                s.y - 1.5,
                3,
                1.5
            )
        end
        ::__continue1557::
    end
end
function drawDomes(self, tt)
    for ____, d in __TS__Iterator(G.domes) do
        local q = d.t / d.max
        local ____math_min_result_378 = math.min(1, d.t / 0.2)
        local ____temp_377
        if q > 0.85 then
            ____temp_377 = 0.5 + 0.5 * math.sin(tt * 40)
        else
            ____temp_377 = 1
        end
        local ap = ____math_min_result_378 * ____temp_377
        local cx = d.x
        local cy = d.y - 14
        local rx = 36
        local ry = 30
        oval(
            _G,
            "#46e0e8",
            cx,
            cy,
            rx,
            ry,
            0.1 * ap
        )
        oval(
            _G,
            "#d0fcff",
            cx - 10,
            cy - 12,
            10,
            6,
            0.12 * ap
        )
        ctx.globalAlpha = 0.35 * ap
        ctx.strokeStyle = "#46e0e8"
        ctx.lineWidth = 0.75
        do
            local j = -2
            while j <= 2 do
                do
                    local i = -3
                    while i <= 3 do
                        do
                            local hx = __ADD(
                                __ADD(cx, i * 10),
                                __T(__MOD(j, 2)) and 5 or 0
                            )
                            local hy = cy + j * 9
                            if ((hx - cx) / rx) ^ 2 + ((hy - cy) / ry) ^ 2 > 0.8 then
                                goto __continue1565
                            end
                            ctx:beginPath()
                            do
                                local k = 0
                                while k <= 6 do
                                    local a = k * 1.047 + 0.52
                                    local px = __ADD(
                                        hx,
                                        math.cos(a) * 4.5
                                    )
                                    local py = hy + math.sin(a) * 4.5
                                    if __T(k) then
                                        ctx:lineTo(px, py)
                                    else
                                        ctx:moveTo(px, py)
                                    end
                                    k = k + 1
                                end
                            end
                            ctx:stroke()
                        end
                        ::__continue1565::
                        i = i + 1
                    end
                end
                j = j + 1
            end
        end
        ctx.globalAlpha = 0.9 * ap
        ctx.strokeStyle = "#46e0e8"
        ctx.lineWidth = 1.5
        ctx:beginPath()
        ctx:ellipse(
            cx,
            cy,
            rx,
            ry,
            0,
            0,
            6.29
        )
        ctx:stroke()
        ctx.strokeStyle = "#ffffff"
        ctx.lineWidth = 1.2
        ctx:beginPath()
        ctx:ellipse(
            cx,
            cy,
            rx,
            ry,
            0,
            tt * 3,
            tt * 3 + 0.9
        )
        ctx:stroke()
        ctx:beginPath()
        ctx:ellipse(
            cx,
            cy,
            rx,
            ry,
            0,
            tt * 3 + 3.14,
            tt * 3 + 4
        )
        ctx:stroke()
        oval(
            _G,
            "#46e0e8",
            cx,
            d.y,
            rx,
            6,
            0.25 * ap
        )
        ctx.globalAlpha = 1
    end
end
function drawTopFx(self, tt)
    for ____, g in __TS__Iterator(G.fx) do
        do
            local q = 1 - g.life / g.max
            if g.k == "boom" then
                local r = g.r
                if __T(g.green) then
                    disk(
                        _G,
                        "#2a5a12",
                        g.x,
                        g.y,
                        r * (0.5 + 0.6 * eo(_G, q)),
                        0.7 * (1 - q)
                    )
                    disk(
                        _G,
                        "#8ef04a",
                        g.x,
                        g.y,
                        r * (0.35 + 0.4 * eo(_G, q)),
                        0.8 * (1 - q * 1.3)
                    )
                    disk(
                        _G,
                        "#e8ffc0",
                        g.x,
                        g.y,
                        r * 0.3 * (1 - q),
                        1 - q * 2.5
                    )
                    goto __continue1573
                end
                if q > 0.25 then
                    disk(
                        _G,
                        "#2a2624",
                        g.x,
                        g.y - q * 14,
                        r * (0.5 + 0.6 * q),
                        0.55 * (1 - q)
                    )
                end
                disk(
                    _G,
                    "#c0301a",
                    g.x,
                    g.y,
                    r * (0.45 + 0.55 * eo(
                        _G,
                        math.min(1, q * 1.6)
                    )),
                    0.85 * (1 - q)
                )
                disk(
                    _G,
                    "#ff8a2e",
                    g.x,
                    g.y - 1,
                    r * (0.35 + 0.45 * eo(
                        _G,
                        math.min(1, q * 1.8)
                    )),
                    0.95 * (1 - q * 1.25)
                )
                disk(
                    _G,
                    "#ffd84a",
                    g.x,
                    g.y - 1.5,
                    r * (0.25 + 0.3 * eo(
                        _G,
                        math.min(1, q * 2)
                    )),
                    1 - q * 1.6
                )
                disk(
                    _G,
                    "#ffffff",
                    g.x,
                    g.y - 1.5,
                    r * 0.35 * (1 - q * 3),
                    1 - q * 3.5
                )
            elseif g.k == "call" then
                local up = eo(
                    _G,
                    math.min(1, q * 3)
                ) * 14
                local ____temp_379
                if q < 0.12 then
                    ____temp_379 = 1.3 - q * 2.5
                else
                    ____temp_379 = 1
                end
                local pop = ____temp_379
                local ____temp_380
                if q > 0.75 then
                    ____temp_380 = (1 - q) / 0.25
                else
                    ____temp_380 = 1
                end
                local a = ____temp_380
                ctx.globalAlpha = a
                local sz = math.floor(15 * pop + 0.5)
                txt(
                    _G,
                    g.s,
                    g.x,
                    g.y - up,
                    g.col,
                    sz,
                    "center"
                )
                ctx.globalAlpha = 1
            elseif g.k == "roar" then
                do
                    local i = 0
                    while i < 3 do
                        do
                            local qi = q * 1.3 - i * 0.15
                            if qi < 0 or qi > 1 then
                                goto __continue1580
                            end
                            local r = 10 + qi * 60
                            local a0 = __GT(g.dir, 0) and -0.7 or 3.14 - 0.7
                            ctx.globalAlpha = (1 - qi) * 0.9
                            ctx.strokeStyle = __T(__MOD(i, 2)) and "#ff8a3a" or "#ff3a2a"
                            ctx.lineWidth = 3 * (1 - qi) + 1
                            ctx:beginPath()
                            ctx:arc(
                                g.x,
                                g.y,
                                r,
                                a0,
                                a0 + 1.4
                            )
                            ctx:stroke()
                        end
                        ::__continue1580::
                        i = i + 1
                    end
                end
                ctx.globalAlpha = 1
            elseif g.k == "shell" then
                local y0 = FIELD_T - 30
                local y = y0 + (g.y - y0) * ei(_G, q)
                local x = __ADD(g.x, (1 - q) * 30)
                do
                    local i = 1
                    while i < 6 do
                        seg(
                            _G,
                            i < 3 and "#ffd84a" or "#c8c0b0",
                            2.5 - i * 0.35,
                            __ADD(x, i * 2.5),
                            y - i * 7,
                            __ADD(x, (i - 1) * 2.5),
                            y - (i - 1) * 7,
                            0.8 - i * 0.12
                        )
                        i = i + 1
                    end
                end
                ctx.globalAlpha = 1
                P(
                    _G,
                    "#1e2024",
                    x - 2,
                    y - 5,
                    4,
                    8
                )
                P(
                    _G,
                    "#5a5e64",
                    x - 1,
                    y - 5,
                    1.5,
                    6
                )
                P(
                    _G,
                    "#c0302a",
                    x - 2,
                    y - 6,
                    4,
                    1.5
                )
                P(
                    _G,
                    "#fff0a0",
                    x - 1,
                    y + 2,
                    2,
                    1.5
                )
            elseif g.k == "emp" then
                local R = 40 + eo(_G, q) * 640
                local ry = R * 0.5
                local a = 1 - q
                ctx:save()
                ctx:beginPath()
                ctx:rect(FENCE_X + WALL_W, FIELD_T, W - FENCE_X - WALL_W, FIELD_B - FIELD_T)
                ctx:clip()
                ctx.globalAlpha = a * 0.12
                ctx.fillStyle = "#46e0e8"
                ctx:beginPath()
                ctx:ellipse(
                    g.x,
                    g.y,
                    R,
                    ry,
                    0,
                    0,
                    6.29
                )
                __CM(ctx, "fill")
                for ____, ____value in ipairs({{"#46e0e8", 4}, {"#ffffff", 1.2}}) do
                    local col = ____value[1]
                    local lw = ____value[2]
                    ctx.globalAlpha = a
                    ctx.strokeStyle = col
                    ctx.lineWidth = lw
                    ctx:beginPath()
                    do
                        local i = 0
                        while i <= 40 do
                            local an = i / 40 * 6.283
                            local j = (__T(__MOD(i, 2)) and 1 or -1) * rand(_G, 2, 7)
                            local px = __ADD(
                                g.x,
                                math.cos(an) * (R + j)
                            )
                            local py = __ADD(
                                g.y,
                                math.sin(an) * (ry + j * 0.5)
                            )
                            if __T(i) then
                                ctx:lineTo(px, py)
                            else
                                ctx:moveTo(px, py)
                            end
                            i = i + 1
                        end
                    end
                    ctx:stroke()
                end
                disk(
                    _G,
                    "#ffffff",
                    g.x,
                    g.y,
                    16 * (1 - q * 2),
                    1 - q * 2
                )
                ctx:restore()
                ctx.globalAlpha = 1
            end
        end
        ::__continue1573::
    end
end
function drawProd(self, x, y, b)
    if not __T(b.tm) then
        return
    end
    local L = PROD[b.lvl]
    local d = UNIT[__IX(b.type)]
    local bx = __ADD(x, 35)
    local by = __ADD(y, 44)
    P(
        _G,
        "#0e1014",
        bx,
        by,
        19,
        #L * 3.5 + 1.5
    )
    do
        local i = 0
        while i < #L do
            local q = math.min(
                1,
                b.tm[i + 1] * (1 + 0.1 * T(_G, "brood") + 0.1 * B(_G, "prod") + 0.01 * GT(_G, "g_prod")) / (d.every * L[i + 1][2])
            )
            local yy = __ADD(
                __ADD(by, 1.5),
                i * 3.5
            )
            P(
                _G,
                "#2a3036",
                __ADD(bx, 1.5),
                yy,
                16,
                2
            )
            P(
                _G,
                TIERC[L[i + 1][1]],
                __ADD(bx, 1.5),
                yy,
                16 * q,
                2
            )
            i = i + 1
        end
    end
end
BUFFS = {
    {
        id = "hp",
        name = "钢铁意志",
        desc = "全军生命 +12%",
        max = 5,
        col = "#8ef04a"
    },
    {
        id = "dmg",
        name = "穿甲弹药",
        desc = "全军攻击 +12%",
        max = 5,
        col = "#ff8a3a"
    },
    {
        id = "prod",
        name = "紧急征召",
        desc = "所有营房出兵速度 +10%",
        max = 5,
        col = "#46e0e8"
    },
    {
        id = "atk",
        name = "战斗兴奋剂",
        desc = "全军攻击速度 +10%",
        max = 5,
        col = "#ff5a4a"
    },
    {
        id = "move",
        name = "轻装急行",
        desc = "全军移动速度 +10%",
        max = 3,
        col = "#c4ccd4"
    },
    {
        id = "armor",
        name = "复合护甲",
        desc = "全军受到的伤害 -8%",
        max = 5,
        col = "#8a96a0"
    },
    {
        id = "fence",
        name = "加固壁垒",
        desc = "壁垒耐久上限 +15%",
        max = 5,
        col = "#e8c040"
    },
    {
        id = "regen",
        name = "战地维修",
        desc = "壁垒每秒恢复 0.4% 耐久",
        max = 3,
        col = "#e8c040"
    },
    {
        id = "tur",
        name = "炮塔超频",
        desc = "所有炮塔伤害 +15%",
        max = 5,
        col = "#ffb040"
    },
    {
        id = "gold",
        name = "物资补给",
        desc = "每夜开局金币 +40",
        max = 5,
        col = "#e8c040"
    },
    {
        id = "bounty",
        name = "赏金猎人",
        desc = "击杀获得的金币 +15%",
        max = 5,
        col = "#e8c040"
    },
    {
        id = "cheap",
        name = "就地取材",
        desc = "营房造价 -8%",
        max = 4,
        col = "#c0602e"
    },
    {
        id = "skill",
        name = "老兵本能",
        desc = "三级兵技能触发率 +30%，技能冷却 -15%",
        max = 3,
        col = "#46e0e8"
    },
    {
        id = "cd",
        name = "快速装填",
        desc = "迫击炮和震爆弹冷却 -15%",
        max = 3,
        col = "#ff8a3a",
        req = function()
            local ____jo_407 = __GT(
                T(_G, "pumpkin"),
                0
            )
            if not __T(____jo_407) then
                ____jo_407 = __GT(
                    T(_G, "storm"),
                    0
                )
            end
            return ____jo_407
        end
    }
}
buffOpts = {}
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
    "buff",
    "gtal",
    "endsel",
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
hasProg = function() return not not (__T(SAVE.battle) or __T(SAVE.camp) or SAVE.maxL > 1 or SAVE.seeds > 0 or __T(__TS__ArraySome(
    __TS__ObjectKeys(SAVE.tal),
    function(____, k) return __GT(SAVE.tal[k], 0) end
))) end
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
    local ____ja_472 = __LT(r, t.max)
    if __T(____ja_472) then
        local ____jo_473 = not __T(t.req)
        if not __T(____jo_473) then
            ____jo_473 = __GT(
                T(_G, t.req),
                0
            )
        end
        ____ja_472 = ____jo_473
    end
    local ____ja_474 = ____ja_472
    if __T(____ja_474) then
        ____ja_474 = SAVE.seeds >= t.cost * __ADD(r, 1)
    end
    return ____ja_474
end
ELIST = {
    "rat",
    "runner",
    "crawler",
    "miner",
    "hazmat",
    "beetle",
    "crow",
    "spitter",
    "toxic",
    "brute",
    "king",
    "ogre"
}
CTABS = {{"unit", "我方"}, {"enemy", "敌方"}, {"tur", "炮塔"}, {"hut", "营房"}}
codexTab = "unit"
darkCache = __TS__New(Map)
trimCache = __TS__New(Map)
trimC = function(____, c)
    if not __T(trimCache:has(c)) then
        trimCache:set(
            c,
            trim(_G, c)
        )
    end
    return trimCache:get(c)
end
darkOf = function(____, c)
    if not __T(darkCache:has(c)) then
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
    {"无尽模式：", "主菜单进入，从零开始一波接一波守下去，没有终点。每 5 波出现 Boss，每撑过 3 波挑选一项本局增益；失守后按撑过的波数结算芯片，每 10 波另得 1 个天赋点。"},
    {"建营房：", "在底栏选营房类型，点左侧空地基建造。营房会定时派兵出门迎战。"},
    {"建造营房：", "在底栏选好营房种类，点一块空地基会弹出确认窗，显示造价和出兵速度，点「确认建造」才会建造。"},
    {"合并升级：", "把营房拖到同类同级的营房上合并，最高 3 级。升级后原来的低阶兵照常生产、速度更快，同时额外生产更强的高阶兵（较慢）；3 级兵会随机释放专属技能。"},
    {"拆除：", "点营房或炮塔查看属性，可在面板里拆除（返还一半造价）；也可以把营房拖到底栏松手拆除。"},
    {"炮塔：", "点围墙上的黄黑条纹空位，从机枪塔、火焰塔、电弧塔、火箭塔里选一座，最多 5 座。点已有炮塔查看属性、升级（最高 3 级）或拆除。"},
    {"技能：", "迫击炮点战场呼叫炮击，范围爆炸；震爆弹让全场敌人减速受伤。需先在避难所升级里解锁。"},
    {"跨夜保留：", "守住一夜，营房和炮塔都保留到下一夜；失守则恢复到这一夜开始时的样子。"},
    {"芯片：", "消灭敌人、过关和达成成就都能拿芯片，用于避难所升级。"}
}
setFrom = "menu"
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
    if __T(GUI.ncw) then
        GUI.pcw = GUI.ncw
        GUI.pch = GUI.nch
    end
    local ____jo_563 = GUI.pcw
    if not __T(____jo_563) then
        ____jo_563 = 0
    end
    local cw = ____jo_563
    local ____jo_564 = GUI.pch
    if not __T(____jo_564) then
        ____jo_564 = 0
    end
    local chh = ____jo_564
    local ____temp_565
    if __GT(cw, 0) and GUI.screen ~= "menu" then
        ____temp_565 = clamp(
            _G,
            math.min((W - 24) / cw, (H - 14) / chh),
            1,
            1.22
        )
    else
        ____temp_565 = 1
    end
    local tz = ____temp_565
    GUI.uz = tz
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
    local ____ja_566 = GUI.view
    if __T(____ja_566) then
        ____ja_566 = __GE(p.x, GUI.view.x)
    end
    local ____ja_567 = ____ja_566
    if __T(____ja_567) then
        ____ja_567 = __LT(
            p.x,
            __ADD(GUI.view.x, GUI.view.w)
        )
    end
    local ____ja_568 = ____ja_567
    if __T(____ja_568) then
        ____ja_568 = __GE(p.y, GUI.view.y)
    end
    local ____ja_569 = ____ja_568
    if __T(____ja_569) then
        ____ja_569 = __LT(
            p.y,
            __ADD(GUI.view.y, GUI.view.h)
        )
    end
    local inView = ____ja_569
    local ____hit_570
    if __T(hit) then
        ____hit_570 = hit.key
    else
        ____hit_570 = NULL
    end
    local ____hit_571
    if __T(hit) then
        ____hit_571 = hit.fn
    else
        ____hit_571 = NULL
    end
    GUI.press = {
        key = ____hit_570,
        fn = ____hit_571,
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
    if __T(still) then
        sfx(_G, "ui_click", 0.7, 0.03)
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
    local ____ja_579 = __GE(p.x, b.x)
    if __T(____ja_579) then
        ____ja_579 = __LT(
            p.x,
            __ADD(b.x, b.w)
        )
    end
    local ____ja_580 = ____ja_579
    if __T(____ja_580) then
        ____ja_580 = __GE(p.y, b.y)
    end
    local ____ja_581 = ____ja_580
    if __T(____ja_581) then
        ____ja_581 = __LT(
            p.y,
            __ADD(b.y, b.h)
        )
    end
    return ____ja_581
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
    if __T(inR(_G, p, BTN.menu)) then
        openPause(_G)
        return
    end
    if __T(inR(_G, p, BTN.pause)) then
        G.paused = not __T(G.paused)
        return
    end
    if __T(inR(_G, p, BTN.speed)) then
        G.speed = G.speed == 1 and 2 or 1
        return
    end
    if __T(G.tut) and __T(TUT[__IX(G.step)]) and __T(TUT[__IX(G.step)].tap) and not __T(inR(_G, p, BTN.menu)) and not __T(inR(_G, p, BTN.pause)) and not __T(inR(_G, p, BTN.speed)) then
        tutNext(_G)
        return
    end
    if __T(G.confirm) and __T(confClick(_G, p)) then
        return
    end
    if __T(G.info) and __T(infoClick(_G, p)) then
        return
    end
    if __GE(G.turMenu, 0) then
        local m = menuRect(_G, G.turMenu)
        local i = G.turMenu
        G.turMenu = -1
        if __T(inR(_G, p, m)) then
            __TS__ArrayForEach(
                TKS,
                function(____, k, j)
                    if __T(inR(
                        _G,
                        p,
                        menuBtn(_G, m, j)
                    )) then
                        local c = turCost(_G, k)
                        if __LT(G.gold, c) then
                            sfx(_G, "deny")
                        end
                        if not __T(G.tur[__IX(i)]) and __LT(
                            turCount(_G),
                            TUR_MAX
                        ) and __GE(G.gold, c) then
                            G.gold = G.gold - c
                            G.tur[__IX(i)] = newTur(_G, k, 1)
                            G.tur[__IX(i)].spent = c
                            sfx(_G, "build")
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
        if __T(inR(_G, p, b)) then
            if __T(unlocked(_G, b.t)) then
                G.sel = b.t
                G.armed = false
            end
            return
        end
    end
    if __T(inR(_G, p, BTN.pumpkin)) then
        if __T(T(_G, "pumpkin")) and __LE(G.cdP, 0) then
            G.armed = not __T(G.armed)
        end
        return
    end
    if __T(inR(_G, p, BTN.storm)) then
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
        else
            G.info = {k = "tur", i = ts}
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
        G.info = NULL
        G.confirm = {r = cell.r, c = cell.c, type = G.sel}
        sfx(_G, "ui_click", 0.6, 0.03)
    end
end
function drawConfirm(self, tt)
    local C = G.confirm
    if not __T(C) then
        return
    end
    local m = confRect(_G)
    local d = UNIT[__IX(C.type)]
    local cost = costOf(_G, C.type)
    local ok = __GE(G.gold, cost)
    local pl = 0.5 + 0.5 * math.sin(tt * 6)
    ctx.globalAlpha = 0.6 + 0.4 * pl
    ctx.strokeStyle = "#e8c040"
    ctx.lineWidth = 2
    ctx:strokeRect(
        GX[__IX(C.c)] - 2,
        CY(_G, C.r) - 2,
        CS + 4,
        CS + 4
    )
    ctx.globalAlpha = 1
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
        "#1a2026",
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
        CY(_G, C.r) + CS / 2 - 4,
        8,
        8
    )
    txt(
        _G,
        ("建造" .. tostring(d.name)) .. "？",
        m.x + 12,
        m.y + 17,
        "#e8c040",
        16
    )
    ctx:drawImage(
        ICON.coin,
        m.x + 12,
        m.y + 34,
        11,
        11
    )
    txt(
        _G,
        tostring(cost) .. " 金币",
        m.x + 27,
        m.y + 40,
        __T(ok) and "#e6eef0" or "#ff5a4a",
        14
    )
    txt(
        _G,
        (("每 " .. __TS__NumberToFixed(
            d.every / prodSpd(_G),
            1
        )) .. " 秒出 1 个") .. tostring(d.cn),
        m.x + 108,
        m.y + 40,
        "#8a96a0",
        12
    )
    for ____, b in ipairs(confBtns(_G, m)) do
        local isOk = b.id == "ok"
        local ____isOk_584
        if __T(isOk) then
            ____isOk_584 = __T(ok) and "#3a5a2a" or "#2a3036"
        else
            ____isOk_584 = "#2a323a"
        end
        local col = ____isOk_584
        P(
            _G,
            "#05080a",
            b.x - 1,
            b.y - 1,
            b.w + 2,
            b.h + 2
        )
        P(
            _G,
            col,
            b.x,
            b.y,
            b.w,
            b.h
        )
        P(
            _G,
            "rgba(255,255,255,.1)",
            b.x,
            b.y,
            b.w,
            2
        )
        txt(
            _G,
            __T(isOk) and "确认建造" or "取消",
            __ADD(b.x, b.w / 2),
            b.y + b.h / 2,
            __T(isOk) and not __T(ok) and "#6a747e" or "#e6eef0",
            14,
            "center"
        )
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
        sfx(_G, "demolish")
        sfx(_G, "coin", 0.6)
        return
    end
    local to = cellAt(_G, p)
    if not __T(moved) then
        G.info = {k = "hut", r = f.r, c = f.c}
        return
    end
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
        sfx(_G, "merge")
    else
        G.grid[to.r + 1][to.c + 1] = a
        G.grid[__IX(f.r)][__IX(f.c)] = b
    end
end
unitStat = function(____, t, tier)
    local d = UNIT[__IX(t)]
    local tm = TM[tier]
    local gt = 1 + 0.01 * GT(
        _G,
        __ADD("g_", t)
    )
    return {
        hp = d.hp * tm * (1 + 0.15 * T(_G, "hp")) * (1 + 0.12 * B(_G, "hp")) * gt,
        dmg = d.dmg * tm * (1 + 0.15 * T(_G, "dmg")) * (1 + 0.12 * B(_G, "dmg")) * gt
    }
end
prodSpd = function() return 1 + 0.1 * T(_G, "brood") + 0.1 * B(_G, "prod") + 0.01 * GT(_G, "g_prod") end
tuSpent = function(____, tu)
    local ____jo_585 = tu.spent
    if not __T(____jo_585) then
        local ____temp_586
        if __GE(tu.lvl, 2) then
            ____temp_586 = upCost(_G, tu.k, 1)
        else
            ____temp_586 = 0
        end
        local ____temp_587
        if __GE(tu.lvl, 3) then
            ____temp_587 = upCost(_G, tu.k, 2)
        else
            ____temp_587 = 0
        end
        ____jo_585 = __ADD(
            __ADD(
                TT[__IX(tu.k)].cost,
                ____temp_586
            ),
            ____temp_587
        )
    end
    return ____jo_585
end
tuRefund = function(____, tu) return math.floor(tuSpent(_G, tu) * 0.5 + 0.5) end
function tuStats(self, tu)
    local k = tu.k
    local m = turMult(_G, tu.lvl, k)
    if k == "gun" then
        return {
            "单发伤害 " .. __TS__NumberToFixed(3 * m, 1),
            "射速 每 0.6 秒 1 发",
            "射程 " .. tostring(TT[__IX(k)].range),
            "对地 / 对空"
        }
    end
    if k == "flame" then
        return {
            ("灼烧伤害 " .. __TS__NumberToFixed(0.7 * m / 0.15, 1)) .. " / 秒",
            "扇形持续喷火" .. (__GE(tu.lvl, 3) and "（双喷口）" or ""),
            "射程 " .. tostring(TT[__IX(k)].range),
            "只能打地面"
        }
    end
    if k == "tesla" then
        return {
            "电弧伤害 " .. __TS__NumberToFixed(7 * m, 1),
            ("每 1.3 秒 · 连锁 " .. tostring(__ADD(2, tu.lvl))) .. " 个",
            "射程 " .. tostring(TT[__IX(k)].range),
            "对地 / 对空"
        }
    end
    return {
        ("单枚伤害 " .. __TS__NumberToFixed(7 * m, 1)) .. "（范围）",
        ("每 3.2 秒齐射 " .. tostring(tu.lvl * 2)) .. " 枚",
        "射程 " .. tostring(TT[__IX(k)].range),
        "对地 / 对空"
    }
end
function drawInfo(self)
    if not __T(infoValid(_G)) then
        return
    end
    local m = infoRect(_G)
    local I = G.info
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
        "#1a2026",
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
    if I.k == "hut" then
        local b = G.grid[__IX(I.r)][__IX(I.c)]
        local d = UNIT[__IX(b.type)]
        local L = PROD[b.lvl]
        local ps = prodSpd(_G)
        P(
            _G,
            "#05080a",
            m.x - 8,
            CY(_G, I.r) + 23,
            8,
            8
        )
        txt(
            _G,
            ((tostring(d.name) .. " · ") .. tostring(b.lvl)) .. " 级",
            m.x + 10,
            m.y + 15,
            "#e8c040",
            16
        )
        txt(
            _G,
            __LT(b.lvl, 3) and "拖到同类同级营房上可合并升级" or "已满级",
            m.x + 10,
            m.y + 33,
            "#8a96a0",
            12
        )
        __TS__ArrayForEach(
            L,
            function(____, l, j)
                local y = m.y + 48 + j * 36
                local tier = l[1]
                local st = unitStat(_G, b.type, tier)
                local iv = d.every * l[2] / ps
                local ____b_tm_589
                if __T(b.tm) then
                    ____b_tm_589 = b.tm[j + 1] / iv
                else
                    ____b_tm_589 = 0
                end
                local q = math.min(1, ____b_tm_589)
                P(
                    _G,
                    "#11161b",
                    m.x + 8,
                    y,
                    m.w - 16,
                    32
                )
                P(
                    _G,
                    TIERC[tier],
                    m.x + 8,
                    y,
                    3,
                    32
                )
                txt(
                    _G,
                    (tostring(tier) .. " 阶") .. tostring(d.cn),
                    m.x + 18,
                    y + 9,
                    TIERC[tier],
                    14
                )
                txt(
                    _G,
                    ((("每 " .. __TS__NumberToFixed(iv, 1)) .. " 秒出 ") .. tostring(l[3])) .. " 个",
                    m.x + 120,
                    y + 9,
                    "#e6eef0",
                    13
                )
                txt(
                    _G,
                    (("生命 " .. __TS__NumberToFixed(st.hp, 1)) .. " · 攻击 ") .. __TS__NumberToFixed(st.dmg, 1),
                    m.x + 18,
                    y + 24,
                    "#8a96a0",
                    12
                )
                P(
                    _G,
                    "#2a3036",
                    m.x + 200,
                    y + 21,
                    m.w - 216,
                    4
                )
                P(
                    _G,
                    TIERC[tier],
                    m.x + 200,
                    y + 21,
                    (m.w - 216) * q,
                    4
                )
            end
        )
    else
        local tu = G.tur[__IX(I.i)]
        local st = tuStats(_G, tu)
        P(
            _G,
            "#05080a",
            m.x - 8,
            laneY(_G, I.i) - 4,
            8,
            8
        )
        txt(
            _G,
            ((tostring(TT[__IX(tu.k)].name) .. " · ") .. tostring(tu.lvl)) .. " 级",
            m.x + 10,
            m.y + 15,
            "#e8c040",
            16
        )
        __TS__ArrayForEach(
            st,
            function(____, s, j) return txt(
                _G,
                s,
                m.x + 10 + __MOD(j, 2) * 146,
                m.y + 38 + math.floor(j / 2) * 20,
                j < 2 and "#e6eef0" or "#8a96a0",
                13
            ) end
        )
    end
    for ____, b in ipairs(infoBtns(_G, m)) do
        do
            if b.id == "x" then
                P(
                    _G,
                    "#2a323a",
                    b.x,
                    b.y,
                    b.w,
                    b.h
                )
                txt(
                    _G,
                    "×",
                    b.x + b.w / 2,
                    __ADD(b.y, b.h / 2),
                    "#e6eef0",
                    16,
                    "center"
                )
                goto __continue2029
            end
            local label
            local col
            local ok = true
            if b.id == "up" then
                local tu = G.tur[__IX(I.i)]
                local c = upCost(_G, tu.k, tu.lvl)
                ok = __GE(G.gold, c)
                label = ("升级 " .. tostring(c)) .. " 金币"
                col = __T(ok) and "#3a5a2a" or "#2a3036"
            else
                local ____temp_590
                if I.k == "hut" then
                    ____temp_590 = refundOf(
                        _G,
                        G.grid[__IX(I.r)][__IX(I.c)]
                    )
                else
                    ____temp_590 = tuRefund(
                        _G,
                        G.tur[__IX(I.i)]
                    )
                end
                label = ("拆除 +" .. tostring(____temp_590)) .. " 金币"
                col = "#5a2a24"
            end
            P(
                _G,
                "#05080a",
                b.x - 1,
                b.y - 1,
                b.w + 2,
                b.h + 2
            )
            P(
                _G,
                col,
                b.x,
                b.y,
                b.w,
                b.h
            )
            P(
                _G,
                "rgba(255,255,255,.1)",
                b.x,
                b.y,
                b.w,
                2
            )
            txt(
                _G,
                label,
                b.x + b.w / 2,
                __ADD(b.y, b.h / 2),
                __T(ok) and "#e6eef0" or "#6a747e",
                13,
                "center"
            )
        end
        ::__continue2029::
    end
end
AB = __TS__ArrayFrom(
    {length = BW * BH},
    function() return {} end
)
sepR = function(____, o) return math.max(
    7,
    ANIM[__IX(o.kind)].sh * SC * 0.72
) end
function uiP(self, x, y)
    local ____jo_591 = GUI.uz
    if not __T(____jo_591) then
        ____jo_591 = 1
    end
    local z = ____jo_591
    return {x = (x - W / 2) / z + W / 2, y = (y - H / 2) / z + H / 2}
end
function GAME_down(self, x, y)
    local p = {x = x, y = y}
    if __T(uiActive(_G)) then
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
    if __T(uiActive(_G)) then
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
    if __T(uiActive(_G)) then
        uiUp(
            _G,
            uiP(_G, x, y)
        )
        return
    end
    gameUp(_G, p)
end
function GAME_wheel(self, d)
    if __T(uiActive(_G)) then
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
PROPS = {}
WALLOV = NULL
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
        local ____jo_592 = math.ceil(math.max(
            math.abs(x1 - x0),
            math.abs(y1 - y0)
        ))
        if not __T(____jo_592) then
            ____jo_592 = 1
        end
        local n = ____jo_592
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
                local ____burnt_593
                if __T(burnt) then
                    ____burnt_593 = PALC[6]
                else
                    ____burnt_593 = PALC[__TRUNC(R(_G) * 5) + 1]
                end
                local C = ____burnt_593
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
                local L = __T(short) and 44 or 60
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
                    __T(short) and 22 or 32,
                    10
                )
                px(
                    _G,
                    C[1],
                    __ADD(x, 13),
                    __ADD(y, 1),
                    __T(short) and 20 or 30,
                    9
                )
                px(
                    _G,
                    C[2],
                    __ADD(x, 14),
                    __ADD(y, 1),
                    __T(short) and 18 or 28,
                    2
                )
                px(
                    _G,
                    "#1c2026",
                    __ADD(x, 16),
                    __ADD(y, 3),
                    __T(short) and 16 or 11,
                    6
                )
                if not __T(short) then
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
                if not __T(short) then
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
                        if __T(wl) and wx > 10 then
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
                            goto __continue2094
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
                    ::__continue2094::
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
                                        goto __continue2162
                                    end
                                    if hyp(
                                        _G,
                                        __ADD(x, xx) - hx,
                                        (__ADD(y, yy) - hy) * 1.3
                                    ) < 7 then
                                        goto __continue2162
                                    end
                                    if __T(torn) and xx > w * 0.75 and yy < 18 then
                                        goto __continue2162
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
                                ::__continue2162::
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
                if not __T(torn) then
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
                local ____array_595 = __TS__SparseArrayNew(
                    _G,
                    "#8a929a",
                    __ADD(x, lean),
                    __ADD(y, 2)
                )
                local ____torn_594
                if __T(torn) then
                    ____torn_594 = w * 0.75
                else
                    ____torn_594 = w
                end
                __TS__SparseArrayPush(
                    ____array_595,
                    __ADD(
                        __ADD(x, ____torn_594),
                        lean
                    ),
                    __ADD(y, 2),
                    1
                )
                ln2(__TS__SparseArraySpread(____array_595))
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
                local ____G_597 = _G
                local ____temp_596
                if sk > 0 then
                    ____temp_596 = j * 0.5
                else
                    ____temp_596 = (h - j) * 0.5
                end
                px(
                    ____G_597,
                    P0,
                    __ADD(x, ____temp_596),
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
                    local ____G_599 = _G
                    local ____temp_598
                    if sk > 0 then
                        ____temp_598 = j * 0.5
                    else
                        ____temp_598 = (h - j) * 0.5
                    end
                    px(
                        ____G_599,
                        P1,
                        __ADD(
                            __ADD(x, 2),
                            ____temp_598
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
            local ____temp_600
            if R(_G) < 0.5 then
                ____temp_600 = FT + R(_G) * rh * 0.12
            else
                ____temp_600 = FB - R(_G) * rh * 0.12
            end
            local y = ____temp_600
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
                            goto __continue2247
                        end
                        do
                            local kk = 0
                            while kk < 28 do
                                do
                                    local j = 0
                                    while j < 4 do
                                        do
                                            if R(_G) < 0.18 then
                                                goto __continue2252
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
                                        ::__continue2252::
                                        j = j + 1
                                    end
                                end
                                kk = kk + 1
                            end
                        end
                    end
                    ::__continue2247::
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
        local ____temp_601
        if R(_G) < 0.5 then
            ____temp_601 = 0.5 - 0.5 * s
        else
            ____temp_601 = 0.5 + 0.5 * s
        end
        local f = ____temp_601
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
    PROPS = {}
    local function prop(____, fn, x, top, base)
        local x0 = math.floor(x) - 16
        local y0 = math.floor(top) - 14
        local c = newC(_G, 96, 72)
        local g = c:getContext("2d")
        g:translate(-x0, -y0)
        fn(
            _G,
            kit(_G, g, R)
        )
        outline(_G, c, 2, 110)
        PF_seal(c)
        PROPS[#PROPS + 1] = {
            c = c,
            x = x0 / Z,
            y = y0 / Z,
            by = base / Z,
            prop = true
        }
    end
    do
        local i = 0
        while i < math.floor(5 * AR + 0.5) do
            local yy = pickY(_G, 30)
            if __T(keepY(_G, yy)) then
                local x = pickX(_G)
                prop(
                    _G,
                    function(____, K) return K:block(x, yy - 10) end,
                    x,
                    yy - 10,
                    __ADD(yy, 5)
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(7 * AR + 0.5) do
            local yy = pickY(_G, 30)
            if __T(keepY(_G, yy)) then
                local x = pickX(_G)
                prop(
                    _G,
                    function(____, K) return K:hedge(x, yy - 12) end,
                    x,
                    yy - 12,
                    __ADD(yy, 6)
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(16 * AR + 0.5) do
            local yy = pickY(_G, 24)
            if __T(keepY(_G, yy)) then
                local x = pickX(_G)
                prop(
                    _G,
                    function(____, K) return K:cone(x, yy - 8) end,
                    x,
                    yy - 8,
                    __ADD(yy, 4)
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(12 * AR + 0.5) do
            local yy = pickY(_G, 24)
            if __T(keepY(_G, yy)) then
                local x = pickX(_G)
                prop(
                    _G,
                    function(____, K) return K:tire(x, yy - 8) end,
                    x,
                    yy - 8,
                    __ADD(yy, 5)
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(9 * AR + 0.5) do
            local yy = pickY(_G, 26)
            if __T(keepY(_G, yy)) then
                local x = pickX(_G)
                prop(
                    _G,
                    function(____, K) return K:barrel(x, yy - 10) end,
                    x,
                    yy - 10,
                    __ADD(yy, 7)
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(14 * AR + 0.5) do
            local yy = pickY(_G, 20)
            if __T(keepY(_G, yy)) then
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
            if __T(keepY(_G, yy)) then
                local x = pickX(_G)
                local w = 18 + R(_G) * 16
                local h = 6 + R(_G) * 6
                prop(
                    _G,
                    function(____, K) return K:rubble(x, yy - 8, w, h) end,
                    x,
                    yy - 8,
                    yy - 8 + h
                )
            end
            i = i + 1
        end
    end
    do
        local i = 0
        while i < math.floor(3 * AR + 0.5) do
            local yy = pickY(_G, 30)
            if __T(keepY(_G, yy)) then
                local x = pickX(_G)
                local w = 24 + R(_G) * 14
                prop(
                    _G,
                    function(____, K) return K:stakes(x, yy - 12, w) end,
                    x,
                    yy - 12,
                    __ADD(yy, 6)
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
                        FT + 4 + pass * 10 + R(_G) * 8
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
                        local ____px_605 = px
                        local ____G_604 = _G
                        local ____temp_602
                        if sx > 0 then
                            ____temp_602 = qx
                        else
                            ____temp_602 = qx - 11
                        end
                        local ____temp_603
                        if qy < y then
                            ____temp_603 = qy
                        else
                            ____temp_603 = qy - 3
                        end
                        ____px_605(
                            ____G_604,
                            Y,
                            ____temp_602,
                            ____temp_603,
                            12,
                            4
                        )
                        local ____px_609 = px
                        local ____G_608 = _G
                        local ____temp_606
                        if qx < x then
                            ____temp_606 = qx
                        else
                            ____temp_606 = qx - 3
                        end
                        local ____temp_607
                        if sy > 0 then
                            ____temp_607 = qy
                        else
                            ____temp_607 = qy - 11
                        end
                        ____px_609(
                            ____G_608,
                            Y,
                            ____temp_606,
                            ____temp_607,
                            4,
                            12
                        )
                        local ____px_613 = px
                        local ____G_612 = _G
                        local ____temp_610
                        if sx > 0 then
                            ____temp_610 = qx
                        else
                            ____temp_610 = qx - 11
                        end
                        local ____temp_611
                        if qy < y then
                            ____temp_611 = qy
                        else
                            ____temp_611 = qy - 3
                        end
                        ____px_613(
                            ____G_612,
                            Yh,
                            ____temp_610,
                            ____temp_611,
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
                __T(rust) and "#6a3a20" or "#454a52",
                FX,
                y,
                WW,
                10
            )
            px(
                _G,
                __T(rust) and "#8a4e28" or "#5a6068",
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
            if not __T(rust) and R(_G) < 0.15 then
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
    local function wallParts(____, px)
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
                        goto __continue2362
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
                ::__continue2362::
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
    end
    wallParts(_G, px)
    WALLOV = newC(_G, WW + 40, HF)
    do
        local wo = WALLOV:getContext("2d")
        wo:translate(-(FX - 8), 0)
        wallParts(
            _G,
            kit(_G, wo, R).px
        )
    end
    PF_seal(WALLOV)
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
    fp:rect(rx, FT, rw, FB - FT + 2)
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
                        FB + 10 - pass * 6 - R(_G) * 4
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
    if not __T(MTINT:has(c)) then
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
                local ____MN_stars_614 = MN.stars
                ____MN_stars_614[#____MN_stars_614 + 1] = {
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
        local ____MN_smoke_615 = MN.smoke
        ____MN_smoke_615[#____MN_smoke_615 + 1] = {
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
            local ____MN_crows_616 = MN.crows
            ____MN_crows_616[#____MN_crows_616 + 1] = {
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
                    local ____MN_horde_617 = MN.horde
                    ____MN_horde_617[#____MN_horde_617 + 1] = {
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
            local ____MN_ash_618 = MN.ash
            ____MN_ash_618[#____MN_ash_618 + 1] = {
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
    if not __T(MWH:has(c)) then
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
    local ____jo_619 = b.r
    if not __T(____jo_619) then
        ____jo_619 = 1
    end
    local rr = ____jo_619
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
    local ____g_621 = g
    local ____g_drawImage_622 = g.drawImage
    local ____white_620
    if __T(white) then
        ____white_620 = mwhite(_G, c)
    else
        ____white_620 = c
    end
    ____g_drawImage_622(
        ____g_621,
        ____white_620,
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
    local ____MN_last_623
    if __T(MN.last) then
        ____MN_last_623 = clamp(_G, now - MN.last, 0, 0.05)
    else
        ____MN_last_623 = 0
    end
    local dt = ____MN_last_623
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
                local ____MN_shots_624 = MN.shots
                ____MN_shots_624[#____MN_shots_624 + 1] = {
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
            local ____MN_puffs_625 = MN.puffs
            ____MN_puffs_625[#____MN_puffs_625 + 1] = {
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
                    local ____MN_puffs_626 = MN.puffs
                    ____MN_puffs_626[#____MN_puffs_626 + 1] = {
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
    local ____temp_627
    if w > WARN_LEAD then
        ____temp_627 = math.max(0, 1 - (w - WARN_LEAD) / 0.6)
    else
        ____temp_627 = 1
    end
    local fout = ____temp_627
    local a = fin * fout
    local bl = 0.5 + 0.5 * math.sin(w * math.pi * 3)
    do
        local k = 0
        while k < 6 do
            do
                local al = (0.32 - k * 0.05) * a * (0.45 + 0.55 * bl)
                if al <= 0 then
                    goto __continue2487
                end
                ctx.fillStyle = ("rgba(255,30,20," .. __TS__NumberToFixed(al, 3)) .. ")"
                local d = k * 7
                ctx:fillRect(0, d, W, 7)
                ctx:fillRect(0, H - d - 7, W, 7)
                ctx:fillRect(d, 0, 7, H)
                ctx:fillRect(W - d - 7, 0, 7, H)
            end
            ::__continue2487::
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
    local ____jo_628 = img.r
    if not __T(____jo_628) then
        ____jo_628 = 1
    end
    local rr = ____jo_628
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
    local ____jo_629 = o.sk
    if not __T(____jo_629) then
        ____jo_629 = o.kind
    end
    local SP = SPR[__IX(____jo_629)]
    local f = frameOf(_G, o)
    if __T(o.mut) and __T(f.g) then
        local ____temp_631 = K * 1.12
        local ____jo_630 = SP.sc
        if not __T(____jo_630) then
            ____jo_630 = 1
        end
        local k = ____temp_631 * ____jo_630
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
        local ____drawSpr_634 = drawSpr
        local ____G_633 = _G
        local ____temp_632
        if __GT(o.hf, 0) then
            ____temp_632 = f.w
        else
            ____temp_632 = f.c
        end
        ____drawSpr_634(
            ____G_633,
            ____temp_632,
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
    local ____drawSpr_638 = drawSpr
    local ____array_637 = __TS__SparseArrayNew(_G)
    local ____temp_635
    if __GT(o.hf, 0) then
        ____temp_635 = f.w
    else
        ____temp_635 = f.c
    end
    __TS__SparseArrayPush(
        ____array_637,
        ____temp_635,
        o.x,
        __ADD(o.y, yo),
        __LT(o.face, 0),
        SP.ax,
        SP.ay
    )
    local ____jo_636 = SP.sc
    if not __T(____jo_636) then
        ____jo_636 = 1
    end
    __TS__SparseArrayPush(____array_637, K * ____jo_636)
    ____drawSpr_638(__TS__SparseArraySpread(____array_637))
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
        local ____jo_639 = __GT(tu.glow, 0)
        if not __T(____jo_639) then
            ____jo_639 = __MOD(
                __ADD(tt * 3, i),
                1
            ) < 0.5
        end
        local g = ____jo_639
        drawSpr(
            _G,
            TES[l][(__T(g) and 1 or 0) + 1],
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
                __T(aff) and "#2a323a" or "#1a1f24",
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
            ctx.globalAlpha = __T(aff) and 1 or 0.45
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
                __T(aff) and "#e6eef0" or "#6a747e",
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
                __T(aff) and "#e8c040" or "#ff5a4a",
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
    local ____temp_640
    if __T(G) and __GT(G.shake, 0) and __T(SAVE.opt.shake) then
        ____temp_640 = (math.random() - 0.5) * G.shake * 5 * S
    else
        ____temp_640 = 0
    end
    local sh = ____temp_640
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
    if __T(WSH) then
        ctx:drawImage(
            WSH,
            FENCE_X + WALL_W,
            FIELD_T,
            26,
            FIELD_B - FIELD_T + 6
        )
    end
    if __T(WALLOV) then
        ctx:drawImage(
            WALLOV,
            FENCE_X - 8 / Z,
            0,
            WALLOV.width / Z,
            WALLOV.height / Z
        )
    end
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
                            b.pulse
                        )
                        drawProd(_G, x, y, b)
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
                    goto __continue2545
                end
                if __LT(
                    turCount(_G),
                    TUR_MAX
                ) then
                    local c = math.min(table.unpack(__TS__ArrayMap(TKS, turCost)))
                    local aff = __GE(G.gold, c)
                    local on = G.turMenu == i
                    if __T(aff) or __T(on) then
                        local a = __T(on) and 0.3 or 0.05 + 0.04 * math.sin(tt * 3)
                        P(
                            _G,
                            ("rgba(90,190,196," .. __TS__NumberToFixed(a, 3)) .. ")",
                            FENCE_X - 2,
                            y - 20,
                            WALL_W + 4,
                            40
                        )
                        ctx.globalAlpha = __T(on) and 1 or 0.5 + 0.15 * math.sin(tt * 3)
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
                        __T(aff) and "#e8c040" or "#ff5a4a",
                        10
                    )
                end
            end
            ::__continue2545::
            i = i + 1
        end
    end
    drawGroundFx(_G, tt)
    for ____, g in __TS__Iterator(G.dying) do
        drawDying(_G, g)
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
                ((o.kind == "brute" or o.kind == "toxic") and 16 or 12) * SC,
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
    local layer = __CM(ground, "concat", PROPS)
    __CM(
        layer,
        "sort",
        function(____, a, b)
            local ____a_prop_641
            if __T(a.prop) then
                ____a_prop_641 = a.by
            else
                ____a_prop_641 = a.y
            end
            local ____b_prop_642
            if __T(b.prop) then
                ____b_prop_642 = b.by
            else
                ____b_prop_642 = b.y
            end
            return ____a_prop_641 - ____b_prop_642
        end
    )
    for ____, o in __TS__Iterator(layer) do
        do
            if __T(o.prop) then
                ctx:drawImage(
                    o.c,
                    o.x,
                    o.y,
                    o.c.width / Z,
                    o.c.height / Z
                )
                goto __continue2561
            end
            local ____drawEnt_645 = drawEnt
            local ____G_644 = _G
            local ____temp_643
            if __GT(o.hop, 0) then
                ____temp_643 = -math.sin((1 - o.hop / 0.7) * math.pi) * 40
            else
                ____temp_643 = 0
            end
            ____drawEnt_645(____G_644, o, ____temp_643)
            if __GT(o.muzzle, 0) then
                local ____jo_646 = o.mzx
                if not __T(____jo_646) then
                    ____jo_646 = 13.5 * SC
                end
                local mx = __ADD(o.x, ____jo_646 * o.face)
                local ____o_y_648 = o.y
                local ____jo_647 = o.mzy
                if not __T(____jo_647) then
                    ____jo_647 = 15 * SC
                end
                local my = ____o_y_648 - ____jo_647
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
        ::__continue2561::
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
            local hh = (o.kind == "brute" and 46 or (o.kind == "toxic" and 50 or 36)) * SC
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
    for ____, o in __TS__Iterator(ground) do
        if __GT(o.stun, 0) then
            local hy = o.y - (__T(o.boss) and 150 or (o.kind == "brute" and 56 or 44)) * SC
            do
                local i = 0
                while i < 3 do
                    local a = tt * 7 + i * 2.094
                    P(
                        _G,
                        i == 1 and "#ffffff" or "#ffd84a",
                        __ADD(
                            o.x,
                            math.cos(a) * 7
                        ) - 1,
                        hy + math.sin(a) * 2.5 - 1,
                        2.25,
                        2.25
                    )
                    i = i + 1
                end
            end
        end
        if __GT(o.rage, 0) then
            oval(
                _G,
                "#ff3a2a",
                o.x,
                o.y,
                18 * SC,
                5 * SC,
                0.25 + 0.15 * math.sin(tt * 14)
            )
        end
        if __GT(o.chg, 0) then
            do
                local i = 0
                while i < 5 do
                    local yy = o.y - 4 - i * 7 * SC
                    local l = 14 + __MOD(tt * 60 + i * 13, 18)
                    seg(
                        _G,
                        __T(__MOD(i, 2)) and "#ffffff" or "#ffd84a",
                        1,
                        o.x - (28 + l) * o.face,
                        yy,
                        o.x - 28 * o.face,
                        yy,
                        0.7
                    )
                    i = i + 1
                end
            end
        end
    end
    ctx.globalAlpha = 1
    drawSpikes(_G)
    drawDomes(_G, tt)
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
                goto __continue2585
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
        ::__continue2585::
    end
    for ____, p in __TS__Iterator(G.proj) do
        do
            if __GT(p.delay, 0) then
                goto __continue2588
            end
            local ____jo_649 = p.a
            if not __T(____jo_649) then
                ____jo_649 = 0
            end
            local ca = math.cos(____jo_649)
            local ____jo_650 = p.a
            if not __T(____jo_650) then
                ____jo_650 = 0
            end
            local sa = math.sin(____jo_650)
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
        ::__continue2588::
    end
    for ____, a in __TS__Iterator(G.ep) do
        do
            if __LT(a.k, 0) then
                goto __continue2593
            end
            local z = __T(a.big) and 1.5 or 1
            P(
                _G,
                "rgba(140,240,74,.35)",
                a.x - 4 * z,
                a.y - 4 * z,
                8 * z,
                8 * z
            )
            P(
                _G,
                "#2a5a12",
                a.x - 2.5 * z,
                a.y - 2.5 * z,
                5 * z,
                5 * z
            )
            P(
                _G,
                "#b8ff50",
                a.x - 1.5 * z,
                a.y - 2 * z,
                3 * z,
                3 * z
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
        ::__continue2593::
    end
    for ____, r in __TS__Iterator(G.rk) do
        local ____jo_651 = r.a
        if not __T(____jo_651) then
            ____jo_651 = 0
        end
        local ca = math.cos(____jo_651)
        local ____jo_652 = r.a
        if not __T(____jo_652) then
            ____jo_652 = 0
        end
        local sa = math.sin(____jo_652)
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
            local lo = math.min(a0, a1)
            local hi = math.max(a0, a1)
            local cx = g.x - g.dir * 6
            local sw = (hi - lo) * math.min(1, k * 3 + 0.35)
            local ____temp_653
            if __GT(g.dir, 0) then
                ____temp_653 = lo
            else
                ____temp_653 = hi - sw
            end
            local s0 = ____temp_653
            ctx.globalAlpha = (1 - k) * 0.45
            ctx.strokeStyle = __T(g.red) and "#ff3a3a" or "#ffb040"
            ctx.lineWidth = __T(g.big) and 6 or 4
            ctx:beginPath()
            ctx:arc(
                cx,
                g.y,
                r - 1,
                s0,
                s0 + sw
            )
            ctx:stroke()
            ctx.globalAlpha = 1 - k
            ctx.strokeStyle = __T(g.red) and "#ff8a7a" or "#e8ece8"
            ctx.lineWidth = __T(g.big) and 3 or 1.8
            ctx:beginPath()
            ctx:arc(
                cx,
                g.y,
                r,
                s0,
                s0 + sw
            )
            ctx:stroke()
            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 0.75
            ctx:beginPath()
            ctx:arc(
                cx,
                g.y,
                r + 0.5,
                s0 + sw * 0.3,
                s0 + sw
            )
            ctx:stroke()
            ctx.globalAlpha = (1 - k) * 0.5
            ctx.strokeStyle = __T(g.red) and "#ff3a3a" or "#ffb040"
            ctx.lineWidth = 0.75
            ctx:beginPath()
            ctx:arc(
                cx,
                g.y,
                r - 4,
                s0 + sw * 0.2,
                s0 + sw * 0.8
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
                    local ____j_654
                    if __T(j) then
                        ____j_654 = ctx:lineTo(x, y)
                    else
                        ____j_654 = ctx:moveTo(x, y)
                    end
                    return ____j_654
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
    drawTopFx(_G, tt)
    for ____, q in __TS__Iterator(G.parts) do
        do
            if __T(q.fire) then
                goto __continue2604
            end
            local ____temp_655
            if q.g == 0 then
                ____temp_655 = 1.5 + (0.6 - q.life) * 9
            else
                ____temp_655 = __GT(q.life, 0.45) and 2.25 or 1.5
            end
            local s = ____temp_655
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
        ::__continue2604::
    end
    for ____, g in __TS__Iterator(G.rings) do
        local k = 1 - g.life / g.max
        local ____jo_656 = g.rr
        if not __T(____jo_656) then
            ____jo_656 = 60
        end
        local R = 12 + k * ____jo_656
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
            "rgba(90,200,255,.06)",
            FENCE_X + WALL_W,
            FIELD_T,
            W - FENCE_X,
            FIELD_B - FIELD_T
        )
        do
            local i = 0
            while i < 6 do
                local y = FIELD_T + __MOD(tt * 143 + i * 67, FIELD_B - FIELD_T)
                P(
                    _G,
                    "rgba(160,240,255,.22)",
                    FENCE_X + WALL_W,
                    y,
                    W - FENCE_X,
                    0.5
                )
                i = i + 1
            end
        end
        for ____, e in __TS__Iterator(G.enemies) do
            if math.random() < 0.22 then
                local ex = __ADD(
                    e.x,
                    rand(_G, -6, 6)
                )
                local ey = aimY(_G, e) + rand(_G, -8, 6)
                local x1 = __ADD(
                    ex,
                    rand(_G, -5, 5)
                )
                local y1 = ey + rand(_G, -6, -2)
                local x2 = __ADD(
                    x1,
                    rand(_G, -5, 5)
                )
                local y2 = y1 + rand(_G, -6, -2)
                seg(
                    _G,
                    "#46e0e8",
                    1.5,
                    ex,
                    ey,
                    x1,
                    y1,
                    0.8
                )
                seg(
                    _G,
                    "#ffffff",
                    0.75,
                    ex,
                    ey,
                    x1,
                    y1,
                    1
                )
                seg(
                    _G,
                    "#46e0e8",
                    1.2,
                    x1,
                    y1,
                    x2,
                    y2,
                    0.7
                )
                ctx.globalAlpha = 1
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
    drawGloom(_G, tt)
    drawConfirm(_G, tt)
    if __GE(G.turMenu, 0) then
        drawTurMenu(_G, G.turMenu)
    end
    drawInfo(_G)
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
            if __T(del) then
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
                    ("松手拆除，返还 " .. tostring(refundOf(_G, b))) .. " 金币",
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
                    local ____ja_657 = o
                    if __T(____ja_657) then
                        ____ja_657 = o.type == b.type
                    end
                    local ____ja_658 = ____ja_657
                    if __T(____ja_658) then
                        ____ja_658 = o.lvl == b.lvl
                    end
                    local ____ja_659 = ____ja_658
                    if __T(____ja_659) then
                        ____ja_659 = __LT(b.lvl, 3)
                    end
                    local ok = ____ja_659
                    P(
                        _G,
                        __T(ok) and "rgba(142,240,74,.45)" or "rgba(255,255,255,.18)",
                        GX[to.c + 1],
                        CY(_G, to.r),
                        CS,
                        CS
                    )
                    if __T(ok) then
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
    ctx:setTransform(
        S,
        0,
        0,
        S,
        OX,
        OY
    )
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
        do
            local nb = __LEN(__CM(
                G.enemies,
                "filter",
                function(____, e)
                    local ____ja_660 = e.boss
                    if __T(____ja_660) then
                        ____ja_660 = not __T(e.dead)
                    end
                    return ____ja_660
                end
            ))
            local ____txt_663 = txt
            local ____G_662 = _G
            local ____temp_661
            if __GT(nb, 1) then
                ____temp_661 = ("（还有 " .. tostring(nb - 1)) .. " 只 Boss）"
            else
                ____temp_661 = ""
            end
            ____txt_663(
                ____G_662,
                __ADD(
                    ENEMY[__IX(king.kind)].name,
                    ____temp_661
                ),
                584,
                94,
                "#ffb040",
                14,
                "center"
            )
        end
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
            banter(_G, G.L),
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
    if __T(G.tut) and not __T(G.over) then
        drawTutorial(_G, tt)
    end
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
    local ____txt_667 = txt
    local ____G_666 = _G
    local ____G_tut_665
    if __T(G.tut) then
        ____G_tut_665 = "新手教学"
    else
        local ____G_endless_664
        if __T(G.endless) then
            ____G_endless_664 = ("无尽 " .. tostring(G.wave)) .. " 波"
        else
            ____G_endless_664 = ((("第 " .. tostring(G.L)) .. "/") .. tostring(maxLv(_G))) .. " 夜"
        end
        ____G_tut_665 = ____G_endless_664
    end
    ____txt_667(
        ____G_666,
        ____G_tut_665,
        10,
        15,
        "#e8c040",
        19
    )
    do
        local d = DF(_G)
        local ____G_endless_668
        if __T(G.endless) then
            ____G_endless_668 = __GE(G.wave, 10) and 104 or 94
        else
            ____G_endless_668 = __GE(G.L, 10) and 104 or 94
        end
        local bx = ____G_endless_668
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
        134,
        10,
        166,
        10
    )
    P(
        _G,
        "#1a2026",
        136,
        12,
        162,
        6
    )
    P(
        _G,
        hpR > 0.3 and "#46e0e8" or "#ff3a3a",
        136,
        12,
        162 * hpR,
        6
    )
    P(
        _G,
        "rgba(255,255,255,.3)",
        136,
        12,
        162 * hpR,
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
        local ____ok_669
        if __T(ok) then
            ____ok_669 = costOf(_G, b.t)
        else
            ____ok_669 = 0
        end
        local cost = ____ok_669
        local ____ja_670 = ok
        if __T(____ja_670) then
            ____ja_670 = __GE(G.gold, cost)
        end
        local aff = ____ja_670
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
        ctx.globalAlpha = __T(ok) and 1 or 0.3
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
            __T(ok) and "#e6eef0" or "#5a646e",
            16
        )
        if __T(ok) then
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
                __T(aff) and "#e8c040" or "#ff5a4a",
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
        local ____txt_673 = txt
        local ____G_672 = _G
        local ____has_671
        if __T(has) then
            ____has_671 = label
        else
            ____has_671 = "未解锁"
        end
        ____txt_673(
            ____G_672,
            ____has_671,
            __ADD(b.x, 52),
            __ADD(b.y, 15),
            __T(has) and "#e6eef0" or "#5a646e",
            16
        )
        local ____txt_677 = txt
        local ____G_676 = _G
        local ____temp_675
        if not __T(has) then
            ____temp_675 = ""
        else
            local ____temp_674
            if __GT(cd, 0) then
                ____temp_674 = ("冷却 " .. tostring(math.ceil(cd))) .. " 秒"
            else
                ____temp_674 = __T(on) and "进行中" or "就绪"
            end
            ____temp_675 = ____temp_674
        end
        ____txt_677(
            ____G_676,
            ____temp_675,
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
        CDP(_G),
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
        CDS(_G),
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
        "拖动同级营房合并，解锁高阶兵",
        888,
        BAR_T + 26,
        "#a4b0ba",
        15
    )
    txt(
        _G,
        "点营房/炮塔查看属性、升级、拆除",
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
    bgmTick(_G)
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
    bgmTick(_G)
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
                local ____jo_678 = b.r
                if not __T(____jo_678) then
                    ____jo_678 = 1
                end
                local rr = ____jo_678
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
                if __T(__TS__ArrayIsArray(a)) then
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
    for ____, p in ipairs(PROPS) do
        add(_G, p.c)
    end
    if __T(GLOOM) then
        add(_G, GLOOM)
    end
    if __T(WSH) then
        add(_G, WSH)
    end
    if __T(WALLOV) then
        add(_G, WALLOV)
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
