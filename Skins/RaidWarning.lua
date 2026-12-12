-- An instant skin: the toast as a raid warning, the game's own big text in the middle of the screen,
-- as one line in its accent colour. WoW: Forever and retail take it through
-- RaidWarningFrame:AddMessage, older clients through RaidNotice_AddMessage.

local lib = LibStub("LibCheers-1.0") --[[@as LibCheers]]
if not lib.pending then return end

-- The colour handed to the raid warning, refilled for each toast.
---@type {r: number, g: number, b: number}
local color = { r = 1, g = 1, b = 1 }

local skin = { name = "Raid warning: big text in the middle", instant = true } --[[@as LibCheersSkin]]

---@param info LibCheersToast
---@param _ LibCheersSettings
---@param toaster LibCheersToaster
function skin:Show(info, _, toaster)
    local accent = toaster:AccentFor(info)
    color.r, color.g, color.b = accent[1], accent[2], accent[3]
    local text = lib.OneLine(info)
    if info.icon then text = ("|T%s:0|t %s"):format(info.icon, text) end
    if RaidNotice_AddMessage then
        RaidNotice_AddMessage(RaidWarningFrame, text, color)
    else
        local frame = RaidWarningFrame --[[@as LibCheersRaidWarningFrame]]
        frame:AddMessage(text, color)
    end
end

lib:RegisterSkin("raidwarning", skin)
