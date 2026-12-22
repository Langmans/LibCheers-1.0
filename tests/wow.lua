-- A simulated WoW client for the library: frames that remember what was done to them, the clock,
-- sounds, and the addons a skin uses (ElvUI, Eltruism, WindTools, EllesmereUI, LibSink, LS: Toasts), each only
-- when a test asks for it. NewClient() resets the globals and loads the .toc's files (LibStub
-- included) into a fresh state, so tests never share it.

---@class TestClientOptions
---@field elvui boolean? ElvUI loaded
---@field eltruism table|false|nil Eltruism with ElvUI: its shadow settings, or false for none yet
---@field windtools boolean? WindTools with ElvUI, its shadows on or off
---@field ellesmere table|boolean? EllesmereUI loaded; a table's keys are taken away from its API
---@field lsToasts string? the global LS: Toasts lives in
---@field oldRaidWarning boolean? a client with RaidNotice_AddMessage

local function noop() end

---Loads every file of the .toc into the current globals.
local function LoadToc()
    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))("LibCheers-1.0", {})
    end
end

---The frame class: what a test reads back is kept on the frame, any other method does nothing.
local function NewRegionClass(client)
    local Region = {}
    Region.__index = function(_, key)
        if Region[key] then return Region[key] end
        local verb = type(key) == "string" and key:match("^(%u%l+)%u")
        if verb == "Set" or verb == "Enable" or verb == "Register" or verb == "Add" or verb == "Start" then
            return noop
        end
    end
    local function newRegion(fields)
        fields.shown, fields.scripts, fields.points = true, {}, {}
        return setmetatable(fields, Region)
    end
    function Region:Show()
        self.shown = true
    end
    function Region:Hide()
        self.shown = false
    end
    function Region:SetShown(shown)
        self.shown = shown
    end
    function Region:SetScript(script, handler)
        self.scripts[script] = handler
    end
    function Region:CreateTexture()
        return newRegion({ parent = self })
    end
    Region.CreateFontString = Region.CreateTexture
    Region.CreateMaskTexture = Region.CreateTexture
    function Region:SetWidth(width)
        self.width = width
    end
    function Region:SetHeight(height)
        self.height = height
    end
    function Region:SetSize(width, height)
        self.width, self.height = width, height
    end
    function Region:GetStringHeight()
        return (self.text or "") == "" and 0 or 10
    end
    for _, field in ipairs({ "Scale", "Alpha", "Text", "Texture" }) do
        Region["Set" .. field] = function(self, value)
            self[field:lower()] = value
        end
    end
    for method, field in pairs({
        SetColorTexture = "color",
        SetTextColor = "textColor",
        SetVertexColor = "vertexColor",
        SetFont = "font",
        SetTexCoord = "crop",
    }) do
        Region[method] = function(self, ...)
            self[field] = { ... }
        end
    end
    function Region:ClearAllPoints()
        self.points = {}
    end
    function Region:SetPoint(...)
        self.points[#self.points + 1] = { ... }
    end
    function Region:GetPoint(index)
        if self.points[index] then return unpack(self.points[index]) end
    end
    -- Dropped by the mouse, a frame ends up at client.dropPoint.
    function Region:StopMovingOrSizing()
        self.points = { client.dropPoint }
    end
    function Region:IsMouseOver()
        return client.mouseOver == true
    end
    return Region, newRegion
end

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local client = { sounds = {}, raidWarnings = {}, errors = {}, screenshots = 0, frames = {}, units = {} }
    client.dropPoint = { "TOPLEFT", nil, "BOTTOMLEFT", 300, 700 }
    local Region, newRegion = NewRegionClass(client)

    UIParent = newRegion({ name = "UIParent" })
    function CreateFrame(_, name, parent)
        local frame = newRegion({ name = name, parent = parent })
        client.frames[#client.frames + 1] = frame
        return frame
    end
    function GetLocale()
        return opts.locale or "enUS"
    end
    function geterrorhandler()
        return function(message)
            client.errors[#client.errors + 1] = message
        end
    end
    function PlaySound(kit, channel)
        client.sounds[#client.sounds + 1] = { kit = kit, channel = channel }
    end
    function PlaySoundFile(file, channel)
        client.sounds[#client.sounds + 1] = { file = file, channel = channel }
    end
    function Screenshot()
        client.screenshots = client.screenshots + 1
    end
    function UnitExists(unit)
        return client.units[unit] == true
    end
    function SetPortraitTexture(texture, unit)
        texture.portrait = unit
    end

    -- The raid warning: an older client's function, or the method of Forever's frame.
    local function warn(text, color)
        client.raidWarnings[#client.raidWarnings + 1] = { text = text, color = { color.r, color.g, color.b } }
    end
    RaidWarningFrame = newRegion({ name = "RaidWarningFrame" })
    RaidNotice_AddMessage = nil
    if opts.oldRaidWarning then
        RaidNotice_AddMessage = function(frame, text, color)
            assert(frame == RaidWarningFrame)
            warn(text, color)
        end
    else
        rawset(RaidWarningFrame, "AddMessage", function(_, text, color)
            warn(text, color)
        end)
    end

    -- ElvUI: its engine, and the methods its Toolkit gives every frame. Eltruism's shadow settings
    -- live in ElvUI's profile.
    ElvUI, ElvUI_EltreumUI, WindTools = nil, nil, nil
    if opts.elvui then
        function Region:SetTemplate(template)
            self.template = template
        end
        function Region:FontTemplate(_, size)
            self.elvFont = size
        end
        function Region:SetTexCoords()
            self.elvCrop = true
        end
        function Region:CreateShadow(length)
            self.shadow = newRegion({ length = length })
        end
        ElvUI = { { media = { rgbvaluecolor = { 0.1, 0.5, 0.9 } }, db = { general = { cropIcon = 2 } } } }
        if opts.eltruism ~= nil then
            ElvUI_EltreumUI = {
                ShadowColor = function(_, shadow)
                    shadow.coloured = true
                end,
            }
            ElvUI[1].db.ElvUI_EltreumUI = { skins = { shadow = opts.eltruism or nil } }
        end
        if opts.windtools ~= nil then
            local skins = {}
            function skins:CreateShadow(frame)
                frame.shadow = newRegion({ wind = true })
            end
            WindTools = { { Modules = { Skins = skins } } }
            ElvUI[1].private = { WT = { skins = { enable = true, shadow = opts.windtools } } }
        end
    end

    -- EllesmereUI; client.borders and client.shadows hold what it drew.
    client.borders, client.shadows = {}, {}
    EllesmereUI = nil
    if opts.ellesmere then
        EllesmereUI = {
            ELLESMERE_GREEN = { r = 0.05, g = 0.82, b = 0.62 },
            GetFontPath = function()
                return "Fonts\\Expressway.ttf"
            end,
            GetFontOutlineFlag = function()
                return "OUTLINE"
            end,
            GetFontUseShadow = function()
                return true
            end,
            PrimeFontShadow = function(text, useShadow)
                client.shadows[#client.shadows + 1] = { text, useShadow }
            end,
            MakeBorder = function(frame, ...)
                client.borders[#client.borders + 1] = { frame, ... }
            end,
        }
        for key in pairs(type(opts.ellesmere) == "table" and opts.ellesmere or {}) do
            EllesmereUI[key] = nil
        end
    end

    -- LS: Toasts; client.lsToasts holds the toasts it was asked for.
    client.lsToasts, client.lsColors = {}, { border = true, icon_border = true }
    ls_Toasts, ls_Toasts_Classic = nil, nil
    if opts.lsToasts then
        local engine = {}
        function engine:GetToast(_, dataType, dataValue)
            local toast = newRegion({ _data = {}, asked = { dataType, dataValue } })
            for _, part in ipairs({ "Title", "Text", "Icon", "Border", "IconBorder" }) do
                toast[part] = newRegion({ parent = toast })
            end
            rawset(toast, "Spawn", function(spawned, anchor, dnd)
                spawned.anchor, spawned.dnd = anchor, dnd
            end)
            client.lsToasts[#client.lsToasts + 1] = toast
            return toast, true, false
        end
        _G[opts.lsToasts] = { engine, { db = { profile = { colors = client.lsColors } } }, {} }
    end

    -- LibStub keeps its libraries in a global; a fresh client starts without one.
    LibStub = nil
    LoadToc()
    client.lib = LibStub("LibCheers-1.0")

    ---Loads LibSink after the library, as an addon further down the list would; client.poured holds
    ---what it was given: { storage, text, r, g, b, icon }.
    function client:loadLibSink()
        self.poured = {}
        local sink = LibStub:NewLibrary("LibSink-2.0", 1)
        local storage = {}
        function sink.SetSinkStorage(addon, where)
            storage[addon] = where
        end
        function sink:Embed(target)
            function target:Pour(text, r, g, b, _, _, _, _, _, icon)
                client.poured[#client.poured + 1] = { storage[self], text, r, g, b, icon }
            end
            function target:GetSinkAce3OptionsDataTable()
                return { type = "group", storage = storage[self] }
            end
            return target
        end
    end

    ---Loads the library's files again, as a second addon with a copy would; `older` first makes
    ---the copy already there an older one.
    function client:loadAgain(older)
        if older then LibStub.minors["LibCheers-1.0"] = 0 end
        LoadToc()
        return LibStub("LibCheers-1.0")
    end

    ---Lets time pass in frames of 0.05 seconds.
    function client:animate(seconds)
        for _ = 1, math.floor(seconds / 0.05 + 0.5) do
            for _, frame in ipairs(self.frames) do
                if frame.shown and frame.scripts.OnUpdate then frame.scripts.OnUpdate(frame, 0.05) end
            end
        end
        return self
    end

    ---The frame of the toast that is up, if any.
    function client:toast()
        for _, frame in ipairs(self.frames) do
            if frame.shown and rawget(frame, "Title") then return frame end
        end
    end

    function client:title()
        local toast = self:toast()
        return toast and toast.Title.text
    end

    ---A toaster with settings of its own, which the test may change: client.settings.
    function client:toaster(name, options)
        local settings = {}
        self.settings = settings
        return self.lib:NewToaster(name or "Tester", function()
            return settings
        end, options)
    end

    return client
end
