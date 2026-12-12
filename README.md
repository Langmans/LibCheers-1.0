# LibCheers-1.0

[![CI](https://github.com/Langmans/LibCheers-1.0/actions/workflows/ci.yml/badge.svg)](https://github.com/Langmans/LibCheers-1.0/actions/workflows/ci.yml)
![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen)
![WoW: Forever](https://img.shields.io/badge/WoW-Forever%20%2816001%29-c79c6e)
![WoW: Classic Era](https://img.shields.io/badge/WoW-Classic%20Era%20%2811509%29-c79c6e)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow)](https://github.com/Langmans/LibCheers-1.0/blob/main/LICENSE)

Toasts for World of Warcraft addons: short messages that come up, wait while the
mouse is on them, and fade. All addons that use the library share one queue, so
two toasts never cover each other, and the player chooses how each addon's look:

![Two addons show toasts through one queue, one up at a time. Three looks: the card, small and near the top of the screen, with a coloured bar, an icon, a title, a line of text, a grey hint and a timer bar; the splash, large and in the middle, with the icon in a diamond; and the raid warning, one line of big text.](docs/images/skins.svg)

| Skin | Needs | What the player sees |
|---|---|---|
| `card` | nothing | a small card near the top of the screen |
| `splash` | nothing | a large panel in the middle |
| `raidwarning` | nothing | one line of the game's big text |
| `elvui`, `elvuisplash` | [ElvUI](https://tukui.org/elvui) | the card and the splash in ElvUI's look, with Eltruism's shadow when that is on |
| `ellesmere`, `ellesmeresplash` | EllesmereUI | the same in EllesmereUI's look |
| `libsink` | LibSink-2.0, from any addon | one line, sent where the player picks: floating text, chat, MikSBT, ... |
| `lstoasts` | LS: Toasts | a toast among LS: Toasts' own |

Who chose no skin gets ElvUI's or EllesmereUI's card when that addon is there,
else the card. The other addons are looked for when a toast comes, so the order
they load in does not matter.

## Use

```lua
local toasts = LibStub("LibCheers-1.0"):NewToaster("MyAddon", function()
    return db.profile.toast -- a table in your saved settings; an empty one will do
end, { accent = { 1, 0.82, 0 } })

toasts:Show({ key = "full", title = "Your bags are full", text = "Time to sell.", icon = 133633 })

toasts:Drop("full")    -- it is solved: fades if it is up, never comes if it waits
toasts:DropAll("bag:") -- every toast of yours whose key starts with that; all without it
toasts:Has("full")     -- is it up or waiting?
toasts:Hide()          -- close yours at once, if it is the one up
```

A key that is up or waiting gets no second toast, so an event that fires ten
times shows one. Keys are your own: another addon's `full` is another toast.

A toast needs `key` and `title`. It may have:

| Field | |
|---|---|
| `text`, `hint` | a line, and a grey line below it |
| `source` | where it comes from; on top of the splash |
| `icon`, `accent` | a texture, and a colour `{ r, g, b }` |
| `portrait` | a unit whose portrait sits on the icon, while it exists |
| `sound` | `{ kit = 8959 }` or `{ file = 562387 }` |
| `type` | its kind, for a look per kind |
| `screenshot` | `true` takes a screenshot once it is fully there |

The player drags a toast with the left button and closes it with the right one.

### Settings

The table your function returns is read each time, so a change of profile is
followed. Every field may be missing:

| Field | | Without |
|---|---|---|
| `duration` | seconds a toast stays | 6 |
| `scale` | | 1 |
| `skin` | a skin's id | the best there is |
| `skins` | `{ [type] = id }`, a look per kind | `skin` |
| `pos` | where the player dragged it; `toasts:ResetPosition()` clears it | the skin's own spot |
| `sink` | LibSink's choice, kept by LibSink | |

For an options page, `lib:SkinNames()` gives the skins there are now, by id: the
`values` of an AceConfig select. `lib:Skins().libsink:GetOptions(toasts)` is
LibSink's own choice of output.

### Your own skin

```lua
local Cheers = LibStub("LibCheers-1.0")
local skin = Cheers:NewFrameSkin("My look") -- draws in self.frame; brings Hide and IsMouseOver

function skin:Show(info, settings, toaster)
    self.frame = self.frame or Cheers:NewToastFrame("MyToast") -- drags and closes like the others
    local accent = toaster:AccentFor(info)
    -- fill in self.frame
    Cheers:PlaceToast(self.frame, "TOP", 0, -150) -- or where the player dragged it
    self.frame:Show()
end

function skin:Update(intro, fade, left) -- every frame, each 0 to 1
    self.frame:SetAlpha(intro * (1 - fade))
end

Cheers:RegisterSkin("mylook", skin)
```

- `Usable()` says whether what the skin needs is there; `priority` makes it the
  one for who chose none (ElvUI's card has 20, the card 0).
- `instant = true` is for a skin that hands the toast to something else: it
  needs only `name` and `Show`, and the next toast follows at once.
- To restyle the card or the splash, `Cheers:NewCardSkin(name, style)` and
  `Cheers:NewSplashSkin(name, style)` take a panel colour, a border, a font, an
  accent and an icon crop (`LibCheersStyle` in `annotations/LibCheers.lua`).

`RegisterSkin` raises an error naming what is missing. When a skin errors while
it draws, the error goes to the error handler and the card takes over that toast.

## Embedding

List it as an external in your `.pkgmeta`, pinned to a commit or a tag:

```yaml
externals:
  Libs/LibCheers-1.0:
    url: https://github.com/Langmans/LibCheers-1.0.git
    commit: <commit>
```

and include `Libs\LibCheers-1.0\lib.xml` after LibStub. LibStub keeps the newest
copy, and a newer copy takes over the toasts, toasters and skins of an older one.
The `.toc` also lets it load on its own, from the AddOns folder.

## Versions

The major version is in the name: a change that breaks the API becomes
`LibCheers-2.0`. Within it, `MINOR` (in `LibCheers-1.0.lua`) goes up by one with
every new feature, and a release's tag is the MINOR it ships; CI fails on
another.

## Development

busted and luacov on Lua 5.1, StyLua, WoW Lua LS, all through
`lua tests/check.lua` (`tests\setup-lua.ps1` builds the tools on Windows). Line
and type coverage are held at 100%. `tests/wow.lua` simulates the client and the
addons the skins use.

## License

MIT, see [LICENSE](https://github.com/Langmans/LibCheers-1.0/blob/main/LICENSE).
ElvUI, Eltruism, EllesmereUI, LibSink and LS: Toasts are only called, never
copied.
