# Toasts in your addon

The [README](../README.md) has the calls and the fields. This page is how to put
them together.

## One toaster, made once

```lua
MyAddon.toasts = LibStub("LibCheers-1.0"):NewToaster("MyAddon", function()
    return MyAddon.db.profile.toast
end, { accent = { 0.67, 0.83, 0.45 }, icon = "Interface\\Icons\\Ability_Hunter_BeastCall" })
```

The function is called each time a toast shows, not before, so the toaster can
be made while your files load. With AceDB, give `toast` a default of `{}`.

## Keys

A key says what the toast is about. One toast per key is up or waiting, so call
`Show` from any event without keeping track:

```lua
function MyAddon:BagsChanged()
    if self:FreeSlots() > 0 then
        self.toasts:Drop("bags:full") -- solved, also when the toast still waits
    else
        self.toasts:Show({ key = "bags:full", title = "Your bags are full" })
    end
end
```

Once the toast is gone, the next `Show` for its key brings it back. An addon that
looks often remembers itself when it last said something.

With several modules, start each key with the module's name: `toasts:DropAll("bags:")`
takes away all of one module's toasts when it is switched off.

To let others change a toast, send a message with it before you call `Show`. Ask
`toasts:Has(key)` first, or the message also goes out for toasts that never come.

## Kinds

`type` is a toast's kind, such as `"problem"` or `"bags:full"`. The player can give a
kind a look of its own, in `skins` of the settings:

```lua
db.profile.toast.skins = { problem = "splash" } -- the rest keeps `skin`
```

## The options page

A choice of look, LibSink's output when that is the look, an example, and its
place, for AceConfig:

```lua
local Cheers = LibStub("LibCheers-1.0")

local function ToastOptions()
    local toasts = MyAddon.toasts
    local skin = Cheers.skins[toasts:SkinFor()]
    local own = skin.GetOptions and skin:GetOptions(toasts) or nil
    if own then own.inline, own.order = true, 10 end
    return {
        type = "group", inline = true, name = "Toasts",
        args = {
            look = {
                type = "select", name = "Look", order = 1,
                values = function() return Cheers:SkinNames() end,
                get = function() return toasts:SkinFor() end,
                set = function(_, id) toasts.Settings().skin = id end,
            },
            example = {
                type = "execute", name = "Show an example", order = 2,
                func = function()
                    toasts:Hide()
                    toasts:Show({ key = "example", title = "An example", text = "Drag it to its place." })
                end,
            },
            place = { type = "execute", name = "Reset its place", order = 3, func = function() toasts:ResetPosition() end },
            own = own,
        },
    }
end
```

Build the group anew each time the options are asked for (AceConfig takes a
function), so a look's own options come and go with the choice.

## How it runs

The engine (`Core\Engine.lua`) keeps the queue, the clock and the sound. A toast
comes in over 0.2 seconds, stays `duration` seconds, and fades in 0.35. The stay
stands still while the mouse is over the toast. One frame drives it, hidden while
there is nothing to show. The toasts of all addons wait in one line, in the order
they were shown.
