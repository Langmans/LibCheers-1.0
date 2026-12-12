# Skins

The engine keeps the queue, the clock, the sound and the settings. A skin draws.
The library brings nine ([README](../README.md)), and any addon can register its
own, for every addon that uses the library: to draw in its own style, or as an
adapter that hands the toast to something else.

A skin is a table with a `name` and four methods (`LibCheersSkin` in
`annotations\LibCheers.lua`). The engine calls `Show` once, `Update` every frame
until the fade is done, then `Hide`; `IsMouseOver` holds the clock.

## A look of your own

```lua
local Cheers = LibStub("LibCheers-1.0")
-- A skin drawing in one frame (self.frame): Hide and IsMouseOver come with it.
local skin = Cheers:NewFrameSkin("My look")

function skin:Show(info, settings, toaster)
    -- info: key, type, source, title, text, hint, icon, accent, portrait; settings: scale, pos, ...
    if not self.frame then
        self.frame = Cheers:NewToastFrame("MyAddonToast") -- drags and closes like the others
        -- build it here
    end
    local accent = toaster:AccentFor(info) -- the toast's colour, else its addon's
    -- fill in self.frame; the icon is info.icon or toaster.icon
    Cheers:PlaceToast(self.frame, "TOP", 0, -150) -- or where the player dragged it
    self.frame:Show()
end

function skin:Update(intro, fade, left) -- each 0 to 1
    self.frame:SetAlpha(intro * (1 - fade))
end

Cheers:RegisterSkin("mylook", skin)
```

For `info.portrait`, call `Cheers:AddPortrait(frame, icon, size)` once when
building, then `Cheers:ShowPortrait(frame, info.portrait, accent)` in `Show`.

The player then finds "My look" on the options page of each addon that offers the
choice. The id, `mylook`, is what is saved. Registering an id again replaces the skin.

## An adapter

A skin that hands toasts to something else sets `instant = true` and needs only
`name` and `Show`: the engine plays the sound and moves on to the next toast at
once. `Skins\LibSink.lua` is one: it pours the toast as one line
(`Cheers.OneLine(info)`) through LibSink, where the player picks the output.

## The card or the splash, restyled

`Cheers:NewCardSkin(name, style)` and `Cheers:NewSplashSkin(name, style)` take a
`LibCheersStyle`, every field optional:

| Field | |
|---|---|
| `frameName` | the frame's global name |
| `panel` | the panel's colour, `{ r, g, b, a }` |
| `edge` | a 1-pixel edge's colour (card only) |
| `Border(frame)` | draws an edge itself |
| `accent()` | a colour for toasts that bring none |
| `Font(text, size)` | sets a font string's font |
| `CropIcon(icon)` | trims the icon |

`Skins\ElvUI.lua` and `Skins\EllesmereUI.lua` do exactly that with the fonts,
borders, panels and theme colours of those addons.

## For another addon's sake

- `Usable()` says whether what the skin needs is there. It is asked each time, so
  your skin may register before that addon loads. Until it is there, the skin is
  left out of the choices.
- `priority` makes a skin the one for players who chose none, the highest usable
  one first: the card has 0, EllesmereUI's card 10, ElvUI's 20. Without it a skin is
  never picked by itself.
- `GetOptions(toaster)` returns an AceConfig group with settings of its own.

## When it goes wrong

`RegisterSkin` raises an error naming what is missing (an id, a `name`, one of the
methods) and does not register the skin.

A saved choice whose skin is gone, its addon switched off, gives the default.

When a skin errors while it draws, the error goes to the error handler (BugSack
shows it) and the card takes over that toast, so a broken skin stops nobody's
toasts. An error in `Hide` only lets the toast go.
