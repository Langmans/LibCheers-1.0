-- The skins: which one draws a toast, the contract they keep, and what each one draws.

---A skin that draws nothing and records what the engine asks of it.
local function recordingSkin()
    local skin = { name = "Recorder", calls = {}, hovered = false }
    function skin:Show(info, settings, toaster)
        self.calls[#self.calls + 1] = ("show %s %s %s"):format(info.key, settings.duration, toaster.name)
    end
    function skin:Update(intro, fade, left)
        self.last = { intro, fade, left }
    end
    function skin:Hide()
        self.calls[#self.calls + 1] = "hide"
    end
    function skin:IsMouseOver()
        return self.hovered
    end
    return skin
end

local FULL = {
    key = "a",
    source = "Autocast Check",
    title = "Growl is on autocast",
    text = "reason",
    hint = "hint",
    icon = 132270,
    accent = { 0.2, 0.8, 0.4 },
}

describe("the choice of skin", function()
    it("is the card, unless the settings say another for all or for a kind", function()
        local client = NewClient()
        local toasts, settings = client:toaster(), client.settings
        assert.are.equal("card", toasts:SkinFor())
        settings.skin = "splash"
        assert.are.equal("splash", toasts:SkinFor("M:problem"))
        settings.skins = { ["M:problem"] = "card" }
        assert.are.equal("card", toasts:SkinFor("M:problem"))
        assert.are.equal("splash", toasts:SkinFor("M:other"))
        settings.skin, settings.skins["M:problem"] = "gone", "also gone"
        assert.are.equal("card", toasts:SkinFor("M:problem"))
    end)

    it("follows the interface addon there is, when the settings don't say", function()
        assert.are.equal("elvui", NewClient({ elvui = true, ellesmere = true }):toaster():SkinFor())
        assert.are.equal("ellesmere", NewClient({ ellesmere = true }):toaster():SkinFor())
    end)

    it("lists by name only those that can draw now", function()
        local client = NewClient()
        local names = {
            card = "Card: small, near the top",
            splash = "Splash: large, in the middle",
            raidwarning = "Raid warning: big text in the middle",
        }
        assert.are.same(names, client.lib:SkinNames())
        client:loadLibSink()
        names.libsink = "Floating text and more (LibSink)"
        assert.are.same(names, client.lib:SkinNames())
        client = NewClient({ elvui = true, ellesmere = true, lsToasts = "ls_Toasts" })
        local all = client.lib:SkinNames()
        assert.are.equal("ElvUI", all.elvui)
        assert.are.equal("ElvUI (splash)", all.elvuisplash)
        assert.are.equal("EllesmereUI", all.ellesmere)
        assert.are.equal("EllesmereUI (splash)", all.ellesmeresplash)
        assert.are.equal("LS: Toasts", all.lstoasts)
    end)
end)

describe("the names of the library's own skins", function()
    local ENGLISH = "Card: small, near the top"

    it("are in the game's language", function()
        assert.are.equal("Karte: klein, oben im Bild", NewClient({ locale = "deDE" }).lib:SkinNames().card)
        assert.are.equal(ENGLISH, NewClient().lib:SkinNames().card)
        assert.are.equal(ENGLISH, NewClient({ locale = "xxXX" }).lib:SkinNames().card, "one we don't have")
    end)

    it("are all there in every language of the game", function()
        for _, locale in ipairs({ "deDE", "esES", "esMX", "frFR", "itIT", "koKR", "ptBR", "ruRU", "zhCN", "zhTW" }) do
            local client = NewClient({ locale = locale })
            client:loadLibSink()
            local names = client.lib:SkinNames()
            for _, id in ipairs({ "card", "splash", "raidwarning", "libsink" }) do
                assert.is_string(names[id], locale .. " " .. id)
            end
            assert.are_not.equal(ENGLISH, names.card, locale)
            assert.is_truthy(names.libsink:find("(LibSink)", 1, true), locale)
        end
    end)
end)

describe("the skin contract", function()
    local client, toasts

    before_each(function()
        client = NewClient()
        toasts = client:toaster()
    end)

    it("gives a skin the toast, the settings, the addon, the clock and the hover", function()
        local skin = recordingSkin()
        client.lib:RegisterSkin("recorder", skin)
        client.settings.skin, client.settings.duration = "recorder", 1
        toasts:Show({ key = "x", title = "X" })
        assert.are.same({ "show x 1 Tester" }, skin.calls)
        assert.are.same({ 0, 0, 1 }, skin.last)
        skin.hovered = true
        client:animate(3)
        assert.are.same({ 1, 0, 1 }, skin.last, "hovered: its stay does not count down")
        skin.hovered = false
        client:animate(2)
        assert.are.same({ "show x 1 Tester", "hide" }, skin.calls)
    end)

    it("refuses a skin without an id, a table, a name or a method, saying what is missing", function()
        local function refuses(id, skin, message)
            assert.has_error(function()
                client.lib:RegisterSkin(id, skin)
            end, message)
        end
        refuses("", recordingSkin(), "LibCheers-1.0:RegisterSkin: id must be a non-empty string")
        refuses("x", "skin", "LibCheers-1.0:RegisterSkin(x): skin must be a table")
        refuses(
            "x",
            { Show = function() end },
            "LibCheers-1.0:RegisterSkin(x): the skin has no name (a string), Update, Hide, IsMouseOver"
        )
        refuses("x", { name = "X", instant = true }, "LibCheers-1.0:RegisterSkin(x): the skin has no Show")
        refuses("x", client.lib:NewFrameSkin("X"), "LibCheers-1.0:RegisterSkin(x): the skin has no Show, Update")
        assert.is_nil(client.lib:Skins().x)
    end)

    it("lets an instant skin hand toasts on one after the other", function()
        local poured = {}
        client.lib:RegisterSkin("handon", {
            name = "Hand on",
            instant = true,
            Show = function(_, info)
                poured[#poured + 1] = info.key
            end,
        })
        client.settings.skin = "handon"
        toasts:Show({ key = "a", title = "t" })
        toasts:Show({ key = "b", title = "t" })
        assert.are.same({ "a", "b" }, poured)
        assert.is_false(client.lib.engine.driver.shown)
    end)

    for _, method in ipairs({ "Show", "Update", "IsMouseOver" }) do
        it("gives the toast to the card when a skin's " .. method .. " errors, and reports it", function()
            local skin = recordingSkin()
            skin[method] = function()
                error("broken " .. method)
            end
            client.lib:RegisterSkin("broken", skin)
            client.settings.skin, client.settings.duration = "broken", 6
            toasts:Show({ key = "x", title = "Still shown" })
            client:animate(0.1)
            assert.are.equal("Still shown", client:title())
            assert.truthy(client.errors[1]:find("broken " .. method, 1, true))
        end)
    end

    it("gives it to the card too when an instant skin errors, and that one stays", function()
        client.lib:RegisterSkin("broken", {
            name = "Broken",
            instant = true,
            Show = function()
                error("broken Show")
            end,
        })
        client.settings.skin = "broken"
        toasts:Show({ key = "x", title = "Still shown" })
        client:animate(1)
        assert.are.equal("Still shown", client:title())
    end)

    it("lets a toast go when its skin's Hide errors", function()
        local skin = recordingSkin()
        skin.Hide = function()
            error("broken Hide")
        end
        client.lib:RegisterSkin("broken", skin)
        client.settings.skin, client.settings.duration = "broken", 1
        toasts:Show({ key = "x", title = "Goes" })
        client:animate(2)
        assert.is_false(client.lib.engine.driver.shown)
        assert.is_nil(client:title())
        assert.truthy(client.errors[1]:find("broken Hide", 1, true))
    end)

    it("reports an error of the card itself", function()
        local card = client.lib:Skins().card
        local update = card.Update
        card.Update = function()
            error("card broke")
        end
        toasts:Show({ key = "x", title = "t" })
        card.Update = update
        assert.truthy(client.errors[1]:find("card broke", 1, true))
        assert.are.equal("t", client:title())
    end)
end)

describe("the card", function()
    it("shows the title, text, hint and icon, in the toast's accent", function()
        local client = NewClient()
        client:toaster():Show(FULL)
        local toast = client:toast()
        assert.are.equal("Growl is on autocast", toast.Title.text)
        assert.are.equal("reason", toast.Text.text)
        assert.are.equal("hint", toast.Hint.text)
        assert.are.equal(132270, toast.Icon.texture)
        assert.are.same({ 0.08, 0.92, 0.08, 0.92 }, toast.Icon.crop)
        assert.are.same({ 0.2, 0.8, 0.4, 1 }, toast.Accent.color)
        assert.are.same({ 0.2, 0.8, 0.4 }, toast.Title.textColor)
        assert.are.equal(1, toast.scale)
        assert.are.equal(40 + 24, toast.height, "as high as the icon")
    end)

    it("falls back to the addon's accent and icon, and to amber and a question mark", function()
        local client = NewClient()
        client.lib
            :NewToaster("Gold", function()
                return { scale = 1.5 }
            end, { accent = { 1, 0.8, 0 }, icon = 135920 })
            :Show({ key = "a", title = "only a title" })
        local toast = client:toast()
        assert.are.equal(135920, toast.Icon.texture)
        assert.are.same({ 1, 0.8, 0, 1 }, toast.Accent.color)
        assert.are.equal("", toast.Text.text)
        assert.are.equal(1.5, toast.scale)
        client:animate(8)
        client:toaster():Show({ key = "b", title = "t" })
        assert.are.equal(134400, toast.Icon.texture)
        assert.are.same({ 1, 0.62, 0.18, 1 }, toast.Accent.color)
    end)

    it("slides in near the top of the screen", function()
        local client = NewClient()
        client:toaster():Show(FULL)
        local toast = client:toast()
        assert.are.same({ "TOP", UIParent, "TOP", 0, -108 }, toast.points[1])
        client:animate(0.3)
        assert.are.same({ "TOP", UIParent, "TOP", 0, -120 }, toast.points[1])
    end)
end)

describe("the splash", function()
    local client, toasts, frame

    before_each(function()
        client = NewClient()
        toasts = client:toaster()
        client.settings.skin = "splash"
    end)

    it("shows where it comes from, the icon in a diamond, the title, text and hint", function()
        toasts:Show(FULL)
        frame = client:toast()
        assert.are.equal("Autocast Check", frame.Source.text)
        assert.are.same({ 0.2, 0.8, 0.4 }, frame.Source.textColor)
        assert.are.same({ 0.2, 0.8, 0.4, 1 }, frame.Diamond.color)
        assert.are.equal(132270, frame.Icon.texture)
        assert.are.equal("Growl is on autocast", frame.Title.text)
        assert.are.equal("reason", frame.Text.text)
        assert.are.equal("hint", frame.Hint.text)
        assert.are.same({ "CENTER", UIParent, "CENTER", 0, 160 }, frame.points[1])
        toasts:Hide()
        toasts:Show({ key = "b", title = "only a title" })
        assert.are.equal("", frame.Source.text)
        assert.are.equal("", frame.Text.text)
        assert.are.equal("", frame.Hint.text)
    end)

    it("fades in while the diamond pops, its timer running down", function()
        client.settings.duration = 2
        toasts:Show(FULL)
        frame = client:toast()
        assert.is_true(frame.Diamond.width < 46)
        client:animate(0.3)
        assert.are.equal(1, frame.alpha)
        assert.are.equal(46, frame.Diamond.width)
        client:animate(1)
        assert.is_true(frame.Timer.width < 160 and frame.Timer.width > 40)
    end)
end)

for _, skin in ipairs({ "card", "splash" }) do
    it("the " .. skin .. " puts a unit's portrait on the icon while that unit exists", function()
        local client = NewClient()
        local toasts = client:toaster()
        client.settings.skin = skin
        client.units.pet = true
        toasts:Show({ key = "a", title = "t", portrait = "pet" })
        local toast = client:toast()
        assert.are.equal("pet", toast.Portrait.portrait)
        assert.is_true(toast.Portrait.shown)
        client.units.pet = nil
        for _, portrait in ipairs({ "pet", false }) do
            toasts:Hide()
            toasts:Show({ key = "b", title = "t", portrait = portrait or nil })
            assert.is_false(toast.Portrait.shown)
        end
    end)
end

describe("the raid warning", function()
    it("is one line in the accent colour, one after another at once", function()
        for _, old in ipairs({ false, true }) do
            local client = NewClient({ oldRaidWarning = old })
            local toasts = client:toaster()
            client.settings.skin = "raidwarning"
            toasts:Show({ key = "a", title = "Pet died", text = "Revive it.", icon = 132163, accent = { 1, 0, 0 } })
            toasts:Show({ key = "b", title = "One" })
            assert.are.same({
                { text = "|T132163:0|t Pet died: Revive it.", color = { 1, 0, 0 } },
                { text = "One", color = { 1, 0.62, 0.18 } },
            }, client.raidWarnings)
        end
    end)
end)

describe("ElvUI's look", function()
    it("has ElvUI's backdrop, font, icon crop and value colour", function()
        for _, id in ipairs({ "elvui", "elvuisplash" }) do
            local client = NewClient({ elvui = true })
            local toasts = client:toaster()
            client.settings.skin = id
            toasts:Show({ key = "a", title = "t" })
            local toast = client:toast()
            assert.are.equal("Transparent", toast.template)
            assert.is_number(toast.Title.elvFont)
            assert.is_true(toast.Icon.elvCrop)
            assert.are.same({ 0.1, 0.5, 0.9, 1 }, (toast.Accent or toast.Diamond).color)
            assert.is_nil(rawget(toast, "shadow"))
            assert.are.same({}, client.errors)
        end
    end)

    it("leaves icons whole when ElvUI does, and is amber without its value colour", function()
        local client = NewClient({ elvui = true })
        ElvUI[1].db.general.cropIcon = 0
        ElvUI[1].media = nil
        client:toaster():Show({ key = "a", title = "t" })
        assert.are.same({ 0, 1, 0, 1 }, client:toast().Icon.crop)
        assert.are.same({ 1, 0.62, 0.18, 1 }, client:toast().Accent.color)
    end)

    it("has Eltruism's shadow when that is on", function()
        local client = NewClient({ elvui = true, eltruism = { enable = true, length = 4 } })
        client:toaster():Show({ key = "a", title = "t" })
        assert.are.equal(4, client:toast().shadow.length)
        assert.is_true(client:toast().shadow.coloured)
        for _, off in ipairs({ { enable = false, length = 4 }, false }) do
            client = NewClient({ elvui = true, eltruism = off })
            client:toaster():Show({ key = "a", title = "t" })
            assert.is_nil(rawget(client:toast(), "shadow"))
        end
    end)

    it("has WindTools' shadow when that is on", function()
        local client = NewClient({ elvui = true, windtools = true })
        client:toaster():Show({ key = "a", title = "t" })
        assert.is_true(client:toast().shadow.wind)
        client = NewClient({ elvui = true, windtools = false })
        client:toaster():Show({ key = "a", title = "t" })
        assert.is_nil(rawget(client:toast(), "shadow"))
    end)

    it("does without a shadow when LibElvLook is not there", function()
        local client = NewClient({ elvui = true, eltruism = { enable = true, length = 4 } })
        LibStub.libs["LibElvLook-1.0"] = nil
        client:toaster():Show({ key = "a", title = "t" })
        assert.are.equal("Transparent", client:toast().template)
        assert.is_nil(rawget(client:toast(), "shadow"))
        assert.are.same({}, client.errors)
    end)
end)

describe("EllesmereUI's look", function()
    it("has its font, border, panel and theme colour", function()
        for _, id in ipairs({ "ellesmere", "ellesmeresplash" }) do
            local client = NewClient({ ellesmere = true })
            local toasts = client:toaster()
            client.settings.skin = id
            toasts:Show({ key = "a", title = "t" })
            local toast = client:toast()
            assert.are.same({ "Fonts\\Expressway.ttf", toast.Title.font[2], "OUTLINE" }, toast.Title.font)
            assert.are.same({ { toast, 0, 0, 0, 1 } }, client.borders)
            assert.is_true(client.shadows[1][2])
            assert.are.same({ 0.05, 0.82, 0.62, 1 }, (toast.Accent or toast.Diamond).color)
        end
    end)

    it("does without what an older EllesmereUI has not", function()
        local client = NewClient({ ellesmere = { ELLESMERE_GREEN = true, PrimeFontShadow = true, MakeBorder = true } })
        client:toaster():Show({ key = "a", title = "t" })
        assert.are.same({ 1, 0.62, 0.18, 1 }, client:toast().Accent.color)
        assert.are.same({}, client.errors)
    end)
end)

describe("LibSink", function()
    it("gets the toast as one line, each addon's output kept in its own settings", function()
        local client = NewClient()
        client:loadLibSink()
        local mine, settings = client:toaster("Mine"), client.settings
        settings.skin, settings.sink = "libsink", { sink20OutputSink = "ChatFrame" }
        local others = client:toaster("Other")
        client.settings.skin = "libsink"
        mine:Show({ key = "a", title = "Growl", text = "Solo", icon = 132270, accent = { 1, 0, 0 } })
        others:Show({ key = "a", title = "Only this" })
        mine:Show({ key = "b", title = "Again" })
        assert.are.same({ settings.sink, "Growl: Solo", 1, 0, 0, 132270 }, client.poured[1])
        assert.are.same({ client.settings.sink, "Only this", 1, 0.62, 0.18 }, client.poured[2])
        assert.are.equal(settings.sink, client.poured[3][1])
        assert.are.equal(settings.sink, client.lib:Skins().libsink:GetOptions(mine).storage)
    end)
end)

describe("LS: Toasts", function()
    it("gets the title, text and icon, its borders in the accent, at its first anchor", function()
        for _, global in ipairs({ "ls_Toasts", "ls_Toasts_Classic" }) do
            local client = NewClient({ lsToasts = global })
            local toasts = client:toaster()
            client.settings.skin = "lstoasts"
            toasts:Show({ key = "a", title = "Bite", text = "Learned", icon = 132278, accent = { 1, 0, 0 } })
            toasts:Show({ key = "b", title = "Only this" })
            local toast, second = unpack(client.lsToasts)
            assert.are.equal("Bite", toast.Title.text)
            assert.are.equal("Learned", toast.Text.text)
            assert.are.equal(132278, toast.Icon.texture)
            assert.are.same({ 1, 0, 0 }, toast.Border.vertexColor)
            assert.are.same({ 1, 0, 0 }, toast.IconBorder.vertexColor)
            assert.are.equal(1, toast.anchor)
            assert.is_false(toast.dnd)
            assert.are.equal("", second.Text.text)
            assert.are.equal(134400, second.Icon.texture)
            assert.are.equal(toast.asked[1], second.asked[1])
            assert.are_not.equal(toast.asked[2], second.asked[2], "never merged into one")
        end
    end)

    it("keeps its own border colours when it is set so", function()
        local client = NewClient({ lsToasts = "ls_Toasts" })
        local toasts = client:toaster()
        client.settings.skin = "lstoasts"
        client.lsColors.border, client.lsColors.icon_border = false, false
        toasts:Show({ key = "a", title = "t" })
        assert.is_nil(rawget(client.lsToasts[1].Border, "vertexColor"))
        assert.is_nil(rawget(client.lsToasts[1].IconBorder, "vertexColor"))
    end)
end)
