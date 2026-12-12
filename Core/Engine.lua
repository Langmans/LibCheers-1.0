-- The queue and the clock: one toast up at a time, of whichever addon, each key of an addon once;
-- the intro and the fade count from showing, the stay only while the mouse is elsewhere; the sound;
-- and the card taking over from a skin that errors.

local lib = LibStub("LibCheers-1.0") --[[@as LibCheers]]
if not lib.pending then return end

local Toaster = lib.toasterMeta.__index

-- Seconds. A toast that asks for a screenshot gets it a moment after its intro, fully drawn.
local INTRO, FADE_OUT = 0.2, 0.35
local SCREENSHOT_AT = INTRO + 0.2

-- All there is to know about what is up and what waits, kept when a newer copy takes over.
lib.engine = lib.engine or { queue = {}, clock = 0, shownFor = 0, stay = 0 }
local engine = lib.engine

-- Display starts the clock, which ends in ShowNext, which calls Display.
---@type fun(entry: LibCheersEntry)
local Display

---Calls a method of the skin drawing the toast. When it errors, the error goes to the error handler
---and a skin other than the card is replaced by it for the rest of this toast, unless the toast was
---going away: a broken skin stops no toast.
---@param method "Show"|"Update"|"Hide"|"IsMouseOver"
---@param ... any the method's arguments
---@return boolean? result what IsMouseOver answers; false after an error
local function Call(method, ...)
    local skin = engine.skin --[[@as LibCheersSkin]]
    local card = lib.skins[lib.CARD]
    local ok, result = pcall(skin[method], skin, ...)
    if ok then
        return result --[[@as boolean?]]
    end
    geterrorhandler()(result)
    if skin ~= card and method ~= "Hide" then
        if skin.Hide then pcall(skin.Hide, skin) end
        engine.skin = card
        local entry = engine.current --[[@as LibCheersEntry]]
        Call("Show", entry.info, entry.toaster.Settings(), entry.toaster)
    end
    return false
end

---Shows the next toast that waits, or lets the clock rest.
local function ShowNext()
    engine.current, engine.skin = nil, nil
    local entry = table.remove(engine.queue, 1)
    if entry then
        Display(entry)
    else
        engine.driver:Hide()
    end
end

---How far an animation that starts at `delay` and lasts `duration` is at time `t`, from 0 to 1.
---@param t number
---@param delay number
---@param duration number
---@return number
local function Progress(t, delay, duration)
    return math.max(0, math.min(1, (t - delay) / duration))
end

---The clock, every frame while a toast is up.
---@param _ Frame the driver
---@param elapsed number seconds since the previous frame
local function Tick(_, elapsed)
    engine.clock = engine.clock + elapsed
    if engine.screenshotDue and engine.clock >= SCREENSHOT_AT then
        engine.screenshotDue = false
        Screenshot()
    end
    if not Call("IsMouseOver") then engine.shownFor = engine.shownFor + elapsed end
    if not engine.fadeStart and engine.shownFor >= engine.stay then engine.fadeStart = engine.clock end
    local fade = engine.fadeStart and Progress(engine.clock, engine.fadeStart, FADE_OUT) or 0
    Call("Update", Progress(engine.clock, 0, INTRO), fade, 1 - Progress(engine.shownFor, 0, engine.stay))
    if fade >= 1 then lib:HideCurrent() end
end

---@param sound LibCheersSound?
local function Play(sound)
    if not sound then return end
    if sound.file then
        PlaySoundFile(sound.file, "Master")
    else
        PlaySound(sound.kit, "Master")
    end
end

---Hands a toast to its skin and starts the clock.
---@param entry LibCheersEntry
Display = function(entry)
    local info, toaster = entry.info, entry.toaster
    local settings = toaster.Settings()
    engine.current, engine.skin = entry, lib.skins[toaster:SkinFor(info.type)]
    engine.clock, engine.shownFor, engine.fadeStart = 0, 0, nil
    engine.stay = settings.duration or lib.DURATION
    engine.screenshotDue = info.screenshot == true
    Call("Show", info, settings, toaster)
    Play(info.sound)
    -- An instant skin is done once shown (it handed the toast on): the next one follows at once.
    if engine.skin.instant then
        ShowNext()
        return
    end
    Call("Update", 0, 0, 1)
    engine.driver:Show()
end

---Closes the toast that is up at once, whoever's it is; the next one that waits follows.
function lib:HideCurrent()
    if not engine.current then return end
    Call("Hide")
    ShowNext()
end

---@param entry LibCheersEntry?
---@param toaster LibCheersToaster
---@param key string
---@return boolean
local function Is(entry, toaster, key)
    return entry ~= nil and entry.toaster == toaster and entry.info.key == key
end

---Whether the toast for `key` is up or waiting.
---@param key string
---@return boolean
function Toaster:Has(key)
    if Is(engine.current, self, key) then return true end
    for _, entry in ipairs(engine.queue) do
        if Is(entry, self, key) then return true end
    end
    return false
end

---Shows a toast now, or after those that are up and waiting. Nothing for a key that is among them.
---@param info LibCheersToast
function Toaster:Show(info)
    if self:Has(info.key) then return end
    if not engine.driver then
        engine.driver = CreateFrame("Frame", nil, UIParent)
        engine.driver:SetScript("OnUpdate", Tick)
    end
    ---@type LibCheersEntry
    local entry = { toaster = self, info = info }
    if engine.current then
        engine.queue[#engine.queue + 1] = entry
    else
        Display(entry)
    end
end

---@param key string
---@param wanted string
---@return boolean
local function IsKey(key, wanted)
    return key == wanted
end

---@param key string
---@param prefix string
---@return boolean
local function StartsWith(key, prefix)
    return key:sub(1, #prefix) == prefix
end

---Takes away an addon's toasts whose key matches: the one up fades, those that wait never come.
---@param toaster LibCheersToaster
---@param matches fun(key: string, wanted: string): boolean
---@param wanted string
local function DropWhere(toaster, matches, wanted)
    for i = #engine.queue, 1, -1 do
        local entry = engine.queue[i]
        if entry.toaster == toaster and matches(entry.info.key, wanted) then table.remove(engine.queue, i) end
    end
    local current = engine.current
    if current and current.toaster == toaster and matches(current.info.key, wanted) and not engine.fadeStart then
        engine.fadeStart = engine.clock
    end
end

---Takes away the toast for `key`, up or waiting: what it says is solved.
---@param key string
function Toaster:Drop(key)
    DropWhere(self, IsKey, key)
end

---Takes away every toast of this addon, or those whose key starts with `prefix`.
---@param prefix string?
function Toaster:DropAll(prefix)
    DropWhere(self, StartsWith, prefix or "")
end

---Closes this addon's toast at once, without the fade, if it is the one up.
function Toaster:Hide()
    if engine.current and engine.current.toaster == self then lib:HideCurrent() end
end

-- A clock an older copy made goes on with this one's code.
if engine.driver then engine.driver:SetScript("OnUpdate", Tick) end
