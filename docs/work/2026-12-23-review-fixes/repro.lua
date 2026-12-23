-- Run from the repo root with the kit's Lua: lua51\lua.exe docs\work\2026-12-23-review-fixes\repro.lua
-- Loads the real files on small stand-ins for the game; each check failed before its fix. Exits 1 on a failure.
local root = arg[1] or "."
local failed = 0
local function Check(name, got, want)
    local ok = got == want
    if not ok then failed = failed + 1 end
    print((ok and "PASS " or "FAIL ") .. name .. ": got " .. tostring(got) .. ", want " .. tostring(want))
end
local function Env()
    local e = { timers = {}, now = 0 }
    e.C_Timer = { After = function(s, f) table.insert(e.timers, { e.now + s, f }) end }
    function e.Run(untilTime, hook)
        while true do
            table.sort(e.timers, function(a, b) return a[1] < b[1] end)
            local t = e.timers[1]
            if not t or t[1] > untilTime then break end
            table.remove(e.timers, 1)
            e.now = t[1]
            if hook then hook(e.now) end
            t[2]()
        end
    end
    e._G = e
    return setmetatable(e, { __index = _G })
end
local function Load(path, env, addon)
    local f = assert(io.open(root .. "/" .. path, "rb"))
    local s = f:read("*a"):gsub("^\239\187\191", "")
    f:close()
    local chunk = assert(loadstring(s, "@" .. path))
    setfenv(chunk, env)
    chunk("x", addon)
end
local function Nothing() end
local L = setmetatable({}, { __index = function(_, k) return k end })
local function Tooltip(maxCharacters)
    local e, lines = Env(), {}
    local tip = setmetatable({}, { __index = function() return Nothing end })
    tip.AddLine = function(_, t) lines[#lines + 1] = tostring(t) end
    tip.AddDoubleLine = function(_, a, b) lines[#lines + 1] = tostring(a) .. "=" .. tostring(b) end
    e.GameTooltip, e.GameTooltip_AddBlankLineToTooltip = tip, Nothing
    e.UnitName, e.GetRealmName = function() return "A" end, function() return "R" end
    local function No() return false end
    e.IsShiftKeyDown, e.IsLeftControlKeyDown, e.IsRightControlKeyDown = No, No, No
    local chars = {}
    for i = 1, 5 do
        chars[i] = { key = "c" .. i, name = "c" .. i, money = 100, faction = i % 2 == 0 and "Horde" or "Alliance", visible = i ~= 5 }
    end
    e.KrowiBCU_SavedData, e.KrowiBCU_Options = { CharacterData = chars }, { MaxCharacters = maxCharacters, DefaultTooltip = "Money" }
    local function Zero() return 0 end
    local addon = { L = L, Metadata = { Title = "T", Version = "1" }, Util = { IsMainline = false }, Currency = {},
        GetWarbandMoney = Zero, GetSessionProfit = Zero, GetSessionSpent = Zero, FormatMoney = function(_, m) return m end,
        CharacterData = { SortCharactersByMoney = function(t) return t end, GetCharacterDisplayName = function(c) return c.name end,
            GetCharacterClassColor = function() return { r = 1, g = 1, b = 1 } end } }
    Load("Tooltip.lua", e, addon)
    if addon.Tooltip.Init then addon.Tooltip.Init() end
    addon.Tooltip.Show(tip)
    return " " .. table.concat(lines, " | ") .. " "
end
-- 4 visible characters with 100 each, a fifth hidden
local short, all = Tooltip(2), Tooltip(10)
Check("total with 2 of 4 characters shown", short:match("Total:=(%d+)"), "400")
Check("total with all shown", all:match("Total:=(%d+)"), "400")
Check("characters left out, the hidden one not counted", short:match("%+(%d+) more"), "2")
Check("no 'more characters' line when all fit", all:match("more character"), nil)

local e = Env()
local toggle
local addon = { L = L, Metadata = { Prefix = "P" }, ResetSessionTracking = Nothing, Currency = setmetatable({}, { __index = function() return Nothing end }),
    CharacterData = setmetatable({}, { __index = function() return Nothing end }),
    Util = { ReadNestedKeys = function() return true end, WriteNestedKeys = Nothing } }
local updatedSelf
addon.LDB = { Update = function(self) updatedSelf = self end }
addon.MenuBuilder = { New = function()
    return setmetatable({ CreateCustomCheckbox = function(_, _, text, _, set) if text == "Track Session Gold" then toggle = set end end },
        { __index = function() return function() return {} end end })
end }
e.KrowiBCU_Options, e.KrowiBCU_SavedData = {}, {}
Load("Menu.lua", e, addon)
addon.Menu.Init()
-- Reach the file's local builder of the session options through the functions that use it
local seen = {}
local function Find(fn)
    if seen[fn] then return end
    seen[fn] = true
    for i = 1, 60 do
        local name, value = debug.getupvalue(fn, i)
        if not name then break end
        if name == "CreateSessionTrackingOptions" then return value end
        if type(value) == "function" then local found = Find(value) if found then return found end end
    end
end
local create
for _, fn in pairs(addon.Menu) do create = create or type(fn) == "function" and Find(fn) end
assert(create, "CreateSessionTrackingOptions not found in Menu.lua")({})
toggle()
Check("Track Session Gold updates the broker with its object", updatedSelf == addon.LDB, true)
os.exit(failed == 0 and 0 or 1)