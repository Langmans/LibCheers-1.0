# LibCheers-1.0

[![CI](https://github.com/Langmans/LibCheers-1.0/actions/workflows/ci.yml/badge.svg)](https://github.com/Langmans/LibCheers-1.0/actions/workflows/ci.yml)
![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen)
![WoW: Forever](https://img.shields.io/badge/WoW-Forever%20%2816001%29-c79c6e)
![WoW: Classic Era](https://img.shields.io/badge/WoW-Classic%20Era%20%2811509%29-c79c6e)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow)](https://github.com/Langmans/LibCheers-1.0/blob/main/LICENSE)

Toasts for World of Warcraft addons: short messages that come up, wait while the
mouse is on them, and fade. All addons that use the library share one queue, so
two toasts never cover each other, and the player chooses each addon's look.

> [!NOTE]
> **Inspiration:** the toast from my hunter addon Huntsworn. When Lightsworn needed toasts too, it
> became a library.


![Two addons show toasts through one queue, one up at a time. Three looks: the card, small and near the top of the screen, with a coloured bar, an icon, a title, a line of text, a grey hint and a timer bar; the splash, large and in the middle, with the icon in a diamond; and the raid warning, one line of big text.](docs/images/skins.svg)

| Skin | Needs | What the player sees |
|---|---|---|
| `card` | nothing | a small card near the top of the screen |
| `splash` | nothing | a large panel in the middle |
| `raidwarning` | nothing | one line of the game's big text |
| `elvui`, `elvuisplash` | [ElvUI](https://tukui.org/elvui) | the card and the splash in ElvUI's look, with Eltruism's or WindTools' shadow when that is on ([needs LibElvLook](#embedding)) |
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
| `OnClick` | a function for a left-click, which also closes the toast (since `MINOR` 2) |

The player drags a toast with the left button and closes it with the right one.
Looks that hand the toast on, such as a raid warning, LibSink or LS: Toasts, take
no clicks and show no `hint`: say there what a click does.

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
`values` of an AceConfig select. The library's own are in the language of the game
(since `MINOR` 3). `lib:Skins().libsink:GetOptions(toasts)` is
LibSink's own choice of output.

### More

1. [Toasts in your addon](docs/01-toasts.md): keys and kinds, modules, an options
   page, how it runs.
2. [Skins](docs/02-skins.md): a look of your own, an adapter to something else, the
   card or the splash restyled.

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

Optional: [LibElvLook-1.0](https://github.com/Langmans/LibElvLook-1.0), embedded in
your addon the same way, for the shadow around ElvUI's toasts (since `MINOR` 4).
`lib.xml` does not load it, and without it those toasts have no shadow.

## Versions

The major version is in the name: a change that breaks the API becomes
`LibCheers-2.0`. Within it, `MINOR` (in `LibCheers-1.0.lua`) goes up by one with
every new feature, and a release's tag is the MINOR it ships; CI fails on
another.

## Translations

The library's few texts are in `Core\Words.lua`, for every language of the game.
A better one is welcome as an issue or a pull request. They are not on
CurseForge: its packager fills in no translations in a library that an addon
embeds.

## Development

busted and luacov on Lua 5.1, StyLua, WoW Lua LS, all through
`lua tests/check.lua` (`tests\setup-lua.ps1` builds the tools on Windows). Line
and type coverage are held at 100%. `tests/wow.lua` simulates the client and the
addons the skins use.

## License

MIT, see [LICENSE](https://github.com/Langmans/LibCheers-1.0/blob/main/LICENSE).
ElvUI, Eltruism, WindTools, EllesmereUI, LibSink and LS: Toasts are only called, never
copied.
