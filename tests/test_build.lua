------------------------------------------------------------
-- test_build.lua - nothing said about the client's build at login (#82), the
-- persistence canary, price integrations that never take Shatter down, and
-- the minimap drag in the minimap's own coordinate space.
------------------------------------------------------------

local H = dofile("tests/harness.lua")
dofile("tests/wow_stubs.lua")

-- A development copy on a build Shatter has never seen says nothing about it,
-- on each path that activates Shatter (login, a late spellbook, the end of
-- combat), on a character without Disenchant, and at the events that follow.
-- The chat is read once, whole, for the session: never cleared, so a line
-- printed once, or by another handler, is still there.
-- "dev": the TOC still carries the packager's token (assembled, since the
-- packager rewrites the token wherever it appears); "dev-<revision>" is what
-- Tools/deploy.ps1 stamps.
local TOKEN = "@" .. "project-version" .. "@"
local LOGINS = {
    { name = "login", enchanter = true, active = true },
    { name = "a late spellbook", enchanter = true, active = true,
        before = function() WoW.spellbookReady = false end,
        after = function() WoW.spellbookReady = true WoW.fire("SPELLS_CHANGED") end },
    { name = "a login in combat", enchanter = true, active = true,
        before = function() WoW.combat = true end,
        after = function() WoW.combat = false WoW.fire("PLAYER_REGEN_ENABLED") end },
    { name = "no Disenchant", active = false },
}
for _, version in ipairs({ TOKEN, "dev-7442134" }) do
    for _, login in ipairs(LOGINS) do
        WoW.reset()
        dofile("tests/wow_stubs.lua")
        if login.enchanter then WoW.enchanter() end
        WoW.build = "70400"
        WoW.version = version
        if login.before then login.before() end
        WoW.loadAddon()
        local label = Shatter.VERSION .. " on another build, " .. login.name
        eq(Shatter.VERSION, version == TOKEN and "dev" or version, label .. ": a development copy")
        if login.after then
            eq(Shatter.isActive, false, label .. ": not active yet")
            login.after()
        end
        eq(Shatter.isActive, login.active, label .. (login.active and ": active" or ": inactive"))
        WoW.fire("PLAYER_ENTERING_WORLD", true, false)
        WoW.fire("SPELLS_CHANGED")
        WoW.fire("SKILL_LINES_CHANGED")
        WoW.flushTimers()
        eq(WoW.chatText(), "", label .. ": nothing in chat")
    end
end

-- loadStamps: one entry per load, carried by the SavedVariables table, never
-- defaulted. Three "game starts" handing the table back give three stamps.
local saved
for run = 1, 3 do
    WoW.reset()
    dofile("tests/wow_stubs.lua")
    WoW.enchanter()
    WoW.loadAddon({ savedDB = saved })
    saved = ShatterDB
    eq(#saved.loadStamps, run, "load " .. run .. ": " .. run .. " stamp(s)")
end
eq(saved.loadStamps[3].build, "1.60.1." .. WoW.build, "each stamp records the build")

-- A fresh table (SavedVariables not read back) starts again at one.
WoW.reset()
dofile("tests/wow_stubs.lua")
WoW.enchanter()
WoW.loadAddon()
eq(#ShatterDB.loadStamps, 1, "nothing loaded back: a single stamp")

-- Capped so the file cannot grow without bound.
local many = { loadStamps = {} }
for i = 1, 40 do many.loadStamps[i] = { time = i, build = "x" } end
WoW.reset()
dofile("tests/wow_stubs.lua")
WoW.enchanter()
WoW.loadAddon({ savedDB = many })
eq(#ShatterDB.loadStamps, Shatter.Constants.MAX_LOAD_STAMPS, "stamps capped")

-- Price integrations: an erroring third-party API means "no price".
WoW.reset()
dofile("tests/wow_stubs.lua")
WoW.enchanter()
rawset(_G, "Auctionator", { API = { v1 = { GetAuctionPriceByItemLink = function() error("Auctionator broke") end } } })
WoW.loadAddon()
local ok, value = pcall(Shatter.AuctionData.GetItemValue, Shatter.AuctionData, 16204)
check(ok and value == nil, "a throwing price API reads as no price")
rawset(_G, "Auctionator", { API = { v1 = { GetAuctionPriceByItemLink = function() return 1234 end } } })
local v, source = Shatter.AuctionData:GetItemValue(16204)
eq(v, 1234, "Auctionator price used")
eq(source, "Auctionator", "source named")
rawset(_G, "Auctionator", nil)

-- Minimap drag: the angle is computed in the minimap's own space. With the
-- minimap at scale 2 (Edit Mode) and the cursor straight to its right in
-- screen pixels, the angle must be 0, not skewed by UIParent's scale.
WoW.reset()
dofile("tests/wow_stubs.lua")
WoW.enchanter()
WoW.loadAddon()
-- The minimap laid out at (400..600, 300..500) in its own space, so its
-- center is (500, 400) there = (1000, 800) on screen at effective scale 2.
Minimap._left, Minimap._right, Minimap._bottom, Minimap._top = 400, 600, 300, 500
Minimap._escale = 2
WoW.cursorX, WoW.cursorY = 1100, 800
local button = Shatter.MinimapButton.button
button._scripts.OnDragStart(button)
button._scripts.OnUpdate(button)
button._scripts.OnDragStop(button)
local angle = Shatter.Database:GetSettings().minimap.angle
check(math.abs(angle) < 0.01, "cursor right of the minimap: angle 0 at minimap scale 2 (got " .. tostring(angle) .. ")")

done("test_build")
