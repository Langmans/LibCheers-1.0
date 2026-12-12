-- An instant skin: hands a toast to LibSink, which sends it where the player picks (the game's
-- floating text by default, chat, raid warning, MikSBT, ...). The pick is per addon, LibSink's own
-- options group (GetOptions), kept in the addon's settings under `sink`. There once any addon has
-- loaded LibSink.

local lib = LibStub("LibCheers-1.0") --[[@as LibCheers]]
if not lib.pending then return end

-- LibSink's methods on a table per toaster: LibSink keeps the choice by that table.
---@type table<LibCheersToaster, LibSinkOutput>
local outputs = {}

---@return LibSinkLibrary?
local function Find()
    return LibStub("LibSink-2.0", true) --[[@as LibSinkLibrary?]]
end

---A toaster's output, pointed at the settings in use.
---@param toaster LibCheersToaster
---@return LibSinkOutput
local function Output(toaster)
    local LibSink = Find() --[[@as LibSinkLibrary]]
    local settings = toaster.Settings()
    local output = outputs[toaster] or LibSink:Embed({})
    outputs[toaster] = output
    settings.sink = settings.sink or {}
    LibSink.SetSinkStorage(output, settings.sink)
    return output
end

local skin = { name = "Floating text and more (LibSink)", instant = true } --[[@as LibCheersSkin]]

---@return boolean
function skin:Usable()
    return Find() ~= nil
end

---@param info LibCheersToast
---@param _ LibCheersSettings
---@param toaster LibCheersToaster
function skin:Show(info, _, toaster)
    local accent = toaster:AccentFor(info)
    Output(toaster):Pour(lib.OneLine(info), accent[1], accent[2], accent[3], nil, nil, nil, nil, nil, info.icon)
end

---@param toaster LibCheersToaster
---@return table
function skin:GetOptions(toaster)
    return Output(toaster):GetSinkAce3OptionsDataTable()
end

lib:RegisterSkin("libsink", skin)
