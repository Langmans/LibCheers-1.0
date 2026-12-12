-- The card and the splash in ElvUI's look, through the methods its Toolkit gives every frame: its
-- backdrop, font and icon crop, its value colour as the accent, and Eltruism's shadow when that is
-- on. ElvUI is looked for when a toast comes, so it may load after the library.

local lib = LibStub("LibCheers-1.0") --[[@as LibCheers]]
if not lib.pending then return end

---@return ElvUIEngine
local function Engine()
    return (ElvUI --[[@as ElvUIEngine[] ]])[1]
end

---@return boolean
local function Usable()
    return type(ElvUI) == "table"
end

---ElvUI's "value color".
---@return number[]?
local function Accent()
    local media = Engine().media
    return media and media.rgbvaluecolor
end

---ElvUI's crop, unless its Crop Icons setting leaves icons whole.
---@param icon Texture
local function CropIcon(icon)
    local general = Engine().db.general
    if general and general.cropIcon == 0 then
        icon:SetTexCoord(0, 1, 0, 1)
    else
        (icon --[[@as ElvUITexture]]):SetTexCoords()
    end
end

---Its transparent backdrop, with Eltruism's shadow around it as around ElvUI's own panels.
---@param frame Frame
local function Border(frame)
    local elv = frame --[[@as ElvUIFrame]]
    elv:SetTemplate("Transparent")
    local eltruism = Engine().db.ElvUI_EltreumUI
    ---@type {enable: boolean, length: number}?
    local shadow = eltruism and eltruism.skins and eltruism.skins.shadow
    if not ElvUI_EltreumUI or not shadow or not shadow.enable then return end
    elv:CreateShadow(shadow.length)
    ElvUI_EltreumUI:ShadowColor(elv.shadow --[[@as Frame]])
end

---@param text FontString
---@param size number
local function Font(text, size)
    (text --[[@as ElvUIFontString]]):FontTemplate(nil, size)
end

---The look, for a frame of this name. The backdrop is its panel; the toast's own stays clear.
---@param frameName string
---@return LibCheersStyle
local function Style(frameName)
    return {
        frameName = frameName,
        panel = { 0, 0, 0, 0 },
        Border = Border,
        accent = Accent,
        Font = Font,
        CropIcon = CropIcon,
    }
end

local card = lib:NewCardSkin("ElvUI", Style("LibCheersElvUI"))
card.Usable, card.priority = Usable, 20
lib:RegisterSkin("elvui", card)

local splash = lib:NewSplashSkin("ElvUI (splash)", Style("LibCheersElvUISplash"))
splash.Usable = Usable
lib:RegisterSkin("elvuisplash", splash)
