-- LibCheers-1.0: toasts, the short messages that come up, wait while the mouse is on them and fade.
-- An addon makes a toaster and shows toasts through it; all addons share one queue, so two toasts
-- never cover each other. A skin draws them, which the player can choose: the library brings a few
-- (Skins\), and anybody can add one.
--
--   local toasts = LibStub("LibCheers-1.0"):NewToaster("MyAddon", function() return db.profile.toast end)
--   toasts:Show({ key = "full", title = "Your bags are full", icon = 133633 })

-- MINOR goes up by one with every new feature, and a release's tag is the MINOR it ships (README).
local MAJOR, MINOR = "LibCheers-1.0", 1

---@type LibCheers?
local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then return end

-- The files in Core\ and Skins\ add to the library only while this copy is loading: each returns
-- early unless `pending` is set, and the last one (Skins\LSToasts.lua) clears it. A copy LibStub
-- turned away leaves it unset, so its other files change nothing.
lib.pending = true

-- What a toast gets when neither it, its addon nor its skin says.
lib.ACCENT = { 1, 0.62, 0.18 }
lib.ICON = 134400 -- INV_Misc_QuestionMark
lib.DURATION = 6

-- The skin that takes over from one that fails.
lib.CARD = "card"

-- Kept when a newer copy loads over an older one: the skins by id, and the methods every toaster
-- already made looks up.
---@type table<string, LibCheersSkin>
lib.skins = lib.skins or {}
lib.toasterMeta = lib.toasterMeta or { __index = {} }
---@type LibCheersToaster
local Toaster = lib.toasterMeta.__index

-- What a skin must have. An instant one hands the toast on and is done, so it needs only Show.
local SKIN_METHODS = { "Show", "Update", "Hide", "IsMouseOver" }
local INSTANT_METHODS = { "Show" }

---Makes a skin available to every addon, or replaces the one with its id. Raises an error naming
---what is missing when it does not keep the contract (LibCheersSkin).
---@param id string kept in saved settings; a short lowercase word
---@param skin LibCheersSkin
function lib:RegisterSkin(id, skin)
    local call = MAJOR .. ":RegisterSkin"
    if type(id) ~= "string" or id == "" then error(call .. ": id must be a non-empty string", 2) end
    call = call .. "(" .. id .. ")"
    if type(skin) ~= "table" then error(call .. ": skin must be a table", 2) end
    ---@type string[]
    local missing = {}
    if type(skin.name) ~= "string" then missing[#missing + 1] = "name (a string)" end
    for _, method in ipairs(skin.instant and INSTANT_METHODS or SKIN_METHODS) do
        if type(skin[method]) ~= "function" then missing[#missing + 1] = method end
    end
    if #missing > 0 then error(call .. ": the skin has no " .. table.concat(missing, ", "), 2) end
    self.skins[id] = skin
end

---Whether there is a skin with this id that can draw now: the addon it needs is loaded.
---@param id string?
---@return boolean
function lib:IsUsable(id)
    local skin = id and self.skins[id]
    return skin ~= nil and (not skin.Usable or skin:Usable())
end

---The skins that can draw now, by id.
---@return table<string, LibCheersSkin>
function lib:Skins()
    ---@type table<string, LibCheersSkin>
    local usable = {}
    for id, skin in pairs(self.skins) do
        if self:IsUsable(id) then usable[id] = skin end
    end
    return usable
end

---The names of the skins that can draw now, by id: the values of an AceConfig select.
---@return table<string, string>
function lib:SkinNames()
    ---@type table<string, string>
    local names = {}
    for id, skin in pairs(self:Skins()) do
        names[id] = skin.name
    end
    return names
end

---The skin for who chose none: the usable one with the highest priority, such as the look of the
---interface addon there is. The card has priority 0; a skin without one is never picked.
---@return string
function lib:DefaultSkin()
    local best, highest = self.CARD, 0
    for id, skin in pairs(self.skins) do
        local priority = skin.priority
        if priority and priority > highest and self:IsUsable(id) then
            best, highest = id, priority
        end
    end
    return best
end

---A toaster: an addon's own door to the shared queue.
---@param name string the addon's name
---@param Settings fun(): LibCheersSettings the addon's saved settings, asked for each time, so a change of profile is followed
---@param options LibCheersOptions?
---@return LibCheersToaster
function lib:NewToaster(name, Settings, options)
    local toaster = {
        name = name,
        Settings = Settings,
        accent = options and options.accent or self.ACCENT,
        icon = options and options.icon or self.ICON,
    }
    return setmetatable(toaster, self.toasterMeta) --[[@as LibCheersToaster]]
end

---The id of the skin that draws toasts of `kind`: that kind's own choice, else the one for all,
---else the default, whichever of those is there first.
---@param kind string?
---@return string
function Toaster:SkinFor(kind)
    local settings = self.Settings()
    local chosen = kind and settings.skins and settings.skins[kind]
    if lib:IsUsable(chosen) then
        return chosen --[[@as string]]
    end
    if lib:IsUsable(settings.skin) then
        return settings.skin --[[@as string]]
    end
    return lib:DefaultSkin()
end

---A toast's colour: its own, else its skin's, else its addon's.
---@param info LibCheersToast
---@param style LibCheersStyle?
---@return number[]
function Toaster:AccentFor(info, style)
    return info.accent or style and style.accent and style.accent() or self.accent
end

---A toast as one line, for skins that have no more room.
---@param info LibCheersToast
---@return string
function lib.OneLine(info)
    return info.text and info.title .. ": " .. info.text or info.title
end
