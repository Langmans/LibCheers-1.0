-- The card and the splash in EllesmereUI's look: its global font, outline and shadow, its 1-pixel
-- border on a dark panel, and its theme colour as the accent. EllesmereUI is looked for when a toast
-- comes, so it may load after the library.

local lib = LibStub("LibCheers-1.0") --[[@as LibCheers]]
if not lib.pending then return end

---@return EllesmereUIApi
local function Api()
    return EllesmereUI --[[@as EllesmereUIApi]]
end

---@return boolean
local function Usable()
    return type(EllesmereUI) == "table"
end

---@return number[]?
local function Accent()
    local green = Api().ELLESMERE_GREEN
    return green and { green.r, green.g, green.b }
end

---Its border, drawn by EllesmereUI so it stays pixel-perfect at any UI scale.
---@param frame Frame
local function Border(frame)
    local MakeBorder = Api().MakeBorder
    if MakeBorder then MakeBorder(frame, 0, 0, 0, 1) end
end

---@param text FontString
---@param size number
local function Font(text, size)
    local api = Api()
    text:SetFont(api.GetFontPath(), size, api.GetFontOutlineFlag())
    if api.PrimeFontShadow then api.PrimeFontShadow(text, api.GetFontUseShadow()) end
end

---The look, for a frame of this name.
---@param frameName string
---@return LibCheersStyle
local function Style(frameName)
    return { frameName = frameName, panel = { 0.06, 0.06, 0.08, 0.85 }, Border = Border, accent = Accent, Font = Font }
end

local card = lib:NewCardSkin("EllesmereUI", Style("LibCheersEllesmere"))
card.Usable, card.priority = Usable, 10
lib:RegisterSkin("ellesmere", card)

local splash = lib:NewSplashSkin("EllesmereUI (splash)", Style("LibCheersEllesmereSplash"))
splash.Usable = Usable
lib:RegisterSkin("ellesmeresplash", splash)
