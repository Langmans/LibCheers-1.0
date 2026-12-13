-- What every skin's frame does the same way, so a toast behaves alike whatever draws it: it sits on
-- top of the UI and on screen, moves where it is dragged (the spot goes into the settings of the
-- addon whose toast it is), closes on a right-click and does what the toast says on a left one.

local lib = LibStub("LibCheers-1.0") --[[@as LibCheers]]
if not lib.pending then return end

local CIRCLE_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

---The settings of the addon whose toast is up.
---@return LibCheersSettings?
local function CurrentSettings()
    local current = lib.engine.current
    return current and current.toaster.Settings()
end

---@param frame LibCheersFrame
local function OnDragStart(frame)
    frame.dragging, frame.dragged = true, true
    frame:StartMoving()
end

---@param frame LibCheersFrame
local function OnDragStop(frame)
    frame.dragging = false
    frame:StopMovingOrSizing()
    local settings = CurrentSettings()
    local point, _, relativePoint, x, y = frame:GetPoint(1)
    if settings and point then settings.pos = { point, relativePoint, x, y } end
end

---@param frame LibCheersFrame
local function OnMouseDown(frame)
    frame.dragged = false
end

---A right-click closes the toast; so does a left-click on one with an OnClick, which then runs. The end
---of a drag is no click.
---@param frame LibCheersFrame
---@param button string
local function OnMouseUp(frame, button)
    local current = lib.engine.current
    local OnClick = button == "LeftButton" and not frame.dragged and current and current.info.OnClick
    if OnClick or button == "RightButton" then lib:HideCurrent() end
    if OnClick then OnClick() end
end

---A frame for a skin, hidden until the skin shows it.
---@param name string? a global name, for /fstack and other addons
---@return LibCheersFrame
function lib:NewToastFrame(name)
    local frame = CreateFrame("Frame", name, UIParent)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", OnDragStart)
    frame:SetScript("OnDragStop", OnDragStop)
    frame:SetScript("OnMouseDown", OnMouseDown)
    frame:SetScript("OnMouseUp", OnMouseUp)
    frame:Hide()
    return frame --[[@as LibCheersFrame]]
end

---Places a skin's frame where the player dragged this addon's toasts to, or at the skin's own
---standard spot. Not while the mouse drags it.
---@param frame LibCheersFrame
---@param point string the standard spot: an anchor point on UIParent
---@param x number
---@param y number
---@param lift number? how many pixels higher, for a slide in
function lib:PlaceToast(frame, point, x, y, lift)
    if frame.dragging then return end
    lift = lift or 0
    local settings = CurrentSettings()
    local pos = settings and settings.pos
    frame:ClearAllPoints()
    if pos then
        frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4] + lift)
    else
        frame:SetPoint(point, UIParent, point, x, y + lift)
    end
end

---Puts this addon's toasts back in their skin's standard spot.
function lib.toasterMeta.__index:ResetPosition()
    self.Settings().pos = nil
end

---A round badge for a unit's portrait on the lower right of `icon`, in a ring; it becomes
---frame.Portrait and frame.PortraitRing, shown by ShowPortrait.
---@param frame LibCheersFrame
---@param icon Region what the badge sits on
---@param size number the portrait's size; the ring is 4 pixels wider
function lib:AddPortrait(frame, icon, size)
    local ring = frame:CreateTexture(nil, "OVERLAY", nil, 6)
    ring:SetSize(size + 4, size + 4)
    ring:SetPoint("CENTER", icon, "BOTTOMRIGHT", -2, 2)
    local portrait = frame:CreateTexture(nil, "OVERLAY", nil, 7)
    portrait:SetSize(size, size)
    portrait:SetPoint("CENTER", ring, "CENTER")
    for _, texture in ipairs({ ring, portrait }) do
        local mask = frame:CreateMaskTexture()
        mask:SetAllPoints(texture)
        mask:SetTexture(CIRCLE_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        texture:AddMaskTexture(mask)
    end
    frame.PortraitRing, frame.Portrait = ring, portrait
end

---Shows `unit`'s portrait on the badge, the ring in `accent`, while that unit exists.
---@param frame LibCheersFrame
---@param unit string?
---@param accent number[]
function lib:ShowPortrait(frame, unit, accent)
    local shown = unit ~= nil and UnitExists(unit)
    if shown then
        SetPortraitTexture(frame.Portrait, unit --[[@as string]])
        frame.PortraitRing:SetColorTexture(accent[1], accent[2], accent[3], 1)
    end
    frame.Portrait:SetShown(shown)
    frame.PortraitRing:SetShown(shown)
end

---Trims an icon's edges, the style's way when it has one.
---@param icon Texture
---@param style LibCheersStyle
function lib.CropIcon(icon, style)
    if style.CropIcon then
        style.CropIcon(icon)
    else
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
end

-- What a skin that draws in one frame, self.frame, does like every other.
local FrameSkin = {}
local FRAME_SKIN = { __index = FrameSkin }

---@param self LibCheersFrameSkin
function FrameSkin.Hide(self)
    (self.frame --[[@as LibCheersFrame]]):Hide()
end

---@param self LibCheersFrameSkin
---@return boolean
function FrameSkin.IsMouseOver(self)
    return (self.frame --[[@as LibCheersFrame]]):IsMouseOver()
end

---A skin drawing in self.frame, with Hide and IsMouseOver; it adds Show and Update.
---@param name string shown where the player chooses
---@return LibCheersFrameSkin
function lib:NewFrameSkin(name)
    return setmetatable({ name = name }, FRAME_SKIN) --[[@as LibCheersFrameSkin]]
end
