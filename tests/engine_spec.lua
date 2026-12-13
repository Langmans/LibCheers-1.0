-- The queue and the clock (Core/Engine.lua), and the frame every skin shares (Core/Frame.lua).

---@param key string
---@param fields table?
local function info(key, fields)
    local toast = { key = key, title = key .. " title", text = key .. " text", hint = key .. " hint" }
    for k, v in pairs(fields or {}) do
        toast[k] = v
    end
    return toast
end

describe("a toast", function()
    local client, toasts

    before_each(function()
        client = NewClient()
        toasts = client:toaster()
    end)

    it("makes no frame before the first one, and taking away what is not there is fine", function()
        toasts:Hide()
        toasts:Drop("x")
        toasts:DropAll()
        assert.are.equal(0, #client.frames)
        assert.is_false(toasts:Has("x"))
    end)

    it("stays for the set time, its timer running down, then fades and goes", function()
        client.settings.duration = 2
        toasts:Show(info("a"))
        local toast = client:toast()
        assert.are.equal(0, toast.alpha)
        client:animate(1)
        assert.are.equal(1, toast.alpha)
        assert.is_true(toast.Timer.width < 336 and toast.Timer.width > 100, "about half left")
        client:animate(1.2)
        assert.is_true(toast.alpha < 1, "fading")
        client:animate(0.5)
        assert.is_false(toast.shown)
        assert.is_false(client.lib.engine.driver.shown, "the clock rests")
    end)

    it("stays six seconds at first", function()
        toasts:Show(info("a"))
        client:animate(5.9)
        assert.are.equal(1, client:toast().alpha)
        client:animate(0.6)
        assert.is_nil(client:toast())
    end)

    it("waits while the mouse is on it", function()
        client.settings.duration = 1
        toasts:Show(info("a"))
        client.mouseOver = true
        client:animate(5)
        assert.are.equal(1, client:toast().alpha)
        client.mouseOver = false
        client:animate(0.9)
        assert.is_not_nil(client:toast())
        client:animate(0.5)
        assert.is_nil(client:toast())
    end)

    it("follows the one before it, each key once", function()
        for _, key in ipairs({ "a", "b", "a", "b" }) do
            toasts:Show(info(key))
        end
        assert.is_true(toasts:Has("a"))
        assert.is_true(toasts:Has("b"))
        client:animate(7)
        assert.are.equal("b title", client:title())
        client:animate(7)
        assert.is_nil(client:title())
    end)

    it("shares the queue with other addons, whose keys are their own", function()
        local others = client:toaster("Other")
        toasts:Show(info("a"))
        others:Show(info("a", { title = "theirs" }))
        toasts:Show(info("b"))
        assert.are.equal("a title", client:title(), "one at a time")
        others:Hide() -- not theirs to close
        assert.are.equal("a title", client:title())
        toasts:DropAll()
        client:animate(0.5)
        assert.are.equal("theirs", client:title())
        client:animate(8)
        assert.is_nil(client:title(), "b was dropped")
    end)

    it("is taken away by key: the one up fades, a waiting one never comes", function()
        for _, key in ipairs({ "a", "b", "c" }) do
            toasts:Show(info(key))
        end
        toasts:Drop("b")
        toasts:Drop("a")
        toasts:Drop("a")
        client:animate(0.5)
        assert.are.equal("c title", client:title())
    end)

    it("is taken away by the start of its key", function()
        for _, key in ipairs({ "M:a", "Other:b", "M:c" }) do
            toasts:Show(info(key))
        end
        toasts:DropAll("M:")
        client:animate(0.5)
        assert.are.equal("Other:b title", client:title())
        toasts:DropAll("M:")
        client:animate(1)
        assert.are.equal("Other:b title", client:title())
    end)

    it("plays its sound: a file, a sound kit, or none", function()
        for _, sound in ipairs({ { file = 562387 }, { kit = 8959 }, false }) do
            toasts:Show(info("a", { sound = sound or nil }))
            toasts:Hide()
        end
        assert.are.same({ { file = 562387, channel = "Master" }, { kit = 8959, channel = "Master" } }, client.sounds)
    end)

    it("takes one screenshot once it is fully there, when asked to", function()
        toasts:Show(info("a", { screenshot = true }))
        assert.are.equal(0, client.screenshots)
        client:animate(3)
        assert.are.equal(1, client.screenshots)
        toasts:Hide()
        toasts:Show(info("b"))
        client:animate(1)
        assert.are.equal(1, client.screenshots)
    end)

    it("closes on a right-click only, and the next one follows", function()
        toasts:Show(info("a"))
        toasts:Show(info("b"))
        local toast = client:toast()
        toast.scripts.OnMouseUp(toast, "LeftButton")
        assert.are.equal("a title", client:title())
        toast.scripts.OnMouseUp(toast, "RightButton")
        assert.are.equal("b title", client:title())
    end)

    it("runs its OnClick on a left-click and closes, but not on a right-click or a drag", function()
        local clicks = 0
        local function clickable(key)
            local toast = info(key)
            toast.OnClick = function()
                clicks = clicks + 1
                assert.is_nil(client:title(), "closed first")
            end
            return toast
        end
        toasts:Show(clickable("a"))
        local toast = client:toast()
        toast.scripts.OnMouseDown(toast, "LeftButton")
        toast.scripts.OnMouseUp(toast, "LeftButton")
        assert.are.equal(1, clicks)
        toasts:Show(clickable("b"))
        toast.scripts.OnMouseDown(toast, "LeftButton")
        toast.scripts.OnDragStart(toast)
        toast.scripts.OnDragStop(toast)
        toast.scripts.OnMouseUp(toast, "LeftButton")
        assert.are.equal("b title", client:title())
        toast.scripts.OnMouseUp(toast, "RightButton")
        assert.are.equal(1, clicks)
    end)

    it("stays where it was dragged, for its own addon, until that is reset", function()
        toasts:Show(info("a"))
        local toast, settings = client:toast(), client.settings
        toast.scripts.OnDragStart(toast)
        toast.points = { { "DRAGGED" } }
        client:animate(0.5)
        assert.are.same({ { "DRAGGED" } }, toast.points, "the mouse has it")
        toast.scripts.OnDragStop(toast)
        assert.are.same({ "TOPLEFT", "BOTTOMLEFT", 300, 700 }, settings.pos)
        toasts:Hide()
        toasts:Show(info("b"))
        client:animate(0.3)
        assert.are.same({ "TOPLEFT", UIParent, "BOTTOMLEFT", 300, 700 }, toast.points[1])
        toasts:Hide()
        client:toaster("Other"):Show(info("c"))
        client:animate(0.3)
        assert.are.same({ "TOP", UIParent, "TOP", 0, -120 }, toast.points[1])
        toasts:ResetPosition()
        assert.is_nil(settings.pos)
    end)

    it("keeps no spot from a drop the client can't place, or after it has gone", function()
        toasts:Show(info("a"))
        local toast = client:toast()
        client.dropPoint = nil
        toast.scripts.OnDragStop(toast)
        assert.is_nil(client.settings.pos)
        client.dropPoint = { "TOP", nil, "TOP", 0, 0 }
        toasts:Hide()
        toast.scripts.OnDragStop(toast)
        assert.is_nil(client.settings.pos)
    end)
end)

describe("a second copy of the library", function()
    it("changes nothing when it is no newer", function()
        local client = NewClient()
        local card = client.lib:Skins().card
        assert.are.equal(client.lib, client:loadAgain())
        assert.are.equal(card, client.lib:Skins().card)
    end)

    it("takes over from an older one, with its toasters, its skins and the toast that is up", function()
        local client = NewClient()
        local toasts = client:toaster()
        client.lib:RegisterSkin("mine", { name = "Mine", instant = true, Show = function() end })
        toasts:Show(info("a"))
        toasts:Show(info("b"))
        local card = client.lib:Skins().card
        client:loadAgain(true)
        assert.are_not.equal(card, client.lib:Skins().card)
        assert.is_not_nil(client.lib:Skins().mine)
        client:animate(7)
        assert.are.equal("b title", client:title())
        toasts:Hide()
        assert.is_nil(client:title())
        assert.are.same({}, client.errors)
    end)
end)
