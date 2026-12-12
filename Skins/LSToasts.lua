-- An instant skin: hands a toast to LS: Toasts, which stacks, animates and skins it with the
-- player's other toasts, at its first anchor. Its global, ls_Toasts_Classic on the classic clients
-- and ls_Toasts on retail, holds { E, C, L }. E:GetToast reuses a toast already out with the same
-- data, so each gets a number of its own there. The last file of the library.

local lib = LibStub("LibCheers-1.0") --[[@as LibCheers]]
if not lib.pending then return end

-- LS: Toasts' first anchor, which every install has.
local ANCHOR = 1
-- The kind of data the number is, in LS: Toasts.
local DATA_TYPE = "libcheers"

lib.lsCount = lib.lsCount or 0

---@return LSToastsGlobal?
local function Find()
    return ls_Toasts_Classic or ls_Toasts
end

local skin = { name = "LS: Toasts", instant = true } --[[@as LibCheersSkin]]

---@return boolean
function skin:Usable()
    return Find() ~= nil
end

---@param info LibCheersToast
---@param _ LibCheersSettings
---@param toaster LibCheersToaster
function skin:Show(info, _, toaster)
    local LS = Find() --[[@as LSToastsGlobal]]
    lib.lsCount = lib.lsCount + 1
    local toast = LS[1]:GetToast(nil, DATA_TYPE, lib.lsCount)
    toast._data[DATA_TYPE] = lib.lsCount
    toast.Title:SetText(info.title)
    toast.Text:SetText(info.text or "")
    toast.Icon:SetTexture(info.icon or toaster.icon)
    toast.IconBorder:Show()
    local accent = toaster:AccentFor(info)
    local colors = LS[2].db.profile.colors
    if colors.border then toast.Border:SetVertexColor(accent[1], accent[2], accent[3]) end
    if colors.icon_border then toast.IconBorder:SetVertexColor(accent[1], accent[2], accent[3]) end
    toast:Spawn(ANCHOR, false)
end

lib:RegisterSkin("lstoasts", skin)

lib.pending = nil
