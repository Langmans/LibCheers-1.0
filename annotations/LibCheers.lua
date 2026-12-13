---@meta
-- Editor-only types: the library's own, and the parts of other addons its skins use, as their own
-- code defines them. Not listed in the .toc, not in releases.

---The library, from LibStub("LibCheers-1.0").
---What the library's own skins are called, in one language.
---@class LibCheersWords
---@field card string
---@field splash string
---@field raidWarning string
---@field libSink string

---@class LibCheers
---@field words LibCheersWords in the game's language
---@field pending boolean? a copy is loading: its files may add to the library
---@field ACCENT number[] { r, g, b }
---@field ICON number
---@field DURATION number seconds
---@field CARD string the card's id
---@field skins table<string, LibCheersSkin> every skin, usable or not
---@field toasterMeta {__index: LibCheersToaster}
---@field engine LibCheersEngine
---@field lsCount number toasts handed to LS: Toasts so far
---@field RegisterSkin fun(self: LibCheers, id: string, skin: LibCheersSkin)
---@field IsUsable fun(self: LibCheers, id: string?): boolean
---@field Skins fun(self: LibCheers): table<string, LibCheersSkin>
---@field SkinNames fun(self: LibCheers): table<string, string>
---@field DefaultSkin fun(self: LibCheers): string
---@field NewToaster fun(self: LibCheers, name: string, Settings: (fun(): LibCheersSettings), options: LibCheersOptions?): LibCheersToaster
---@field OneLine fun(info: LibCheersToast): string
---@field HideCurrent fun(self: LibCheers)
---@field NewToastFrame fun(self: LibCheers, name: string?): LibCheersFrame
---@field PlaceToast fun(self: LibCheers, frame: LibCheersFrame, point: string, x: number, y: number, lift: number?)
---@field AddPortrait fun(self: LibCheers, frame: LibCheersFrame, icon: Region, size: number)
---@field ShowPortrait fun(self: LibCheers, frame: LibCheersFrame, unit: string?, accent: number[])
---@field CropIcon fun(icon: Texture, style: LibCheersStyle)
---@field NewFrameSkin fun(self: LibCheers, name: string): LibCheersFrameSkin
---@field NewCardSkin fun(self: LibCheers, name: string, style: LibCheersStyle): LibCheersCardSkin
---@field NewSplashSkin fun(self: LibCheers, name: string, style: LibCheersStyle): LibCheersSplashSkin

---What an addon gives its toaster.
---@class LibCheersOptions
---@field accent number[]? { r, g, b } for its toasts without one
---@field icon (number|string)? for its toasts without one

---An addon's own door to the shared queue.
---@class LibCheersToaster
---@field name string
---@field accent number[]
---@field icon number|string
---@field Settings fun(): LibCheersSettings
---@field Show fun(self: LibCheersToaster, info: LibCheersToast)
---@field Has fun(self: LibCheersToaster, key: string): boolean
---@field Drop fun(self: LibCheersToaster, key: string)
---@field DropAll fun(self: LibCheersToaster, prefix: string?)
---@field Hide fun(self: LibCheersToaster)
---@field ResetPosition fun(self: LibCheersToaster)
---@field SkinFor fun(self: LibCheersToaster, kind: string?): string
---@field AccentFor fun(self: LibCheersToaster, info: LibCheersToast, style: LibCheersStyle?): number[]

---An addon's saved settings. Every field may be missing.
---@class LibCheersSettings
---@field duration number? seconds a toast stays before it fades
---@field scale number?
---@field skin string? the skin id for every toast
---@field skins table<string, string>? a skin id per kind of toast, where chosen
---@field pos [string, string, number, number]? point, relativePoint, x, y, once dragged
---@field sink table? LibSink's output choice, kept by LibSink itself

---A toast. Only key and title are needed.
---@class LibCheersToast
---@field key string what it is about: a key that is up or waiting gets no second one
---@field title string
---@field text string?
---@field hint string? a grey line below the text
---@field source string? where it comes from; the splash shows it on top
---@field icon (number|string)?
---@field accent number[]? { r, g, b }
---@field portrait string? a unit whose portrait sits on the icon, while it exists
---@field type string? its kind, for a skin per kind
---@field sound LibCheersSound?
---@field screenshot boolean? take a screenshot once it is fully there
---@field OnClick fun()? what a left-click does, besides closing it

---A sound: a file, or a sound kit.
---@class LibCheersSound
---@field file (number|string)?
---@field kit number?

---A toast with whose it is.
---@class LibCheersEntry
---@field toaster LibCheersToaster
---@field info LibCheersToast

---@class LibCheersEngine
---@field queue LibCheersEntry[] what waits
---@field current LibCheersEntry? what is up
---@field skin LibCheersSkin? what draws it
---@field driver Frame the clock; nil before the first toast
---@field clock number seconds since it was shown
---@field shownFor number how many of those the mouse was elsewhere
---@field stay number how many it stays before it fades
---@field fadeStart number? when the fade began, on the clock
---@field screenshotDue boolean?

---What draws a toast. For one toast the library calls Show once, Update every frame until the fade
---is done, then Hide.
---@class LibCheersSkin
---@field name string shown where the player chooses
---@field Show fun(self: LibCheersSkin, info: LibCheersToast, settings: LibCheersSettings, toaster: LibCheersToaster) fill it in and show it; Update follows at once
---@field Update (fun(self: LibCheersSkin, intro: number, fade: number, left: number))? each 0 to 1: how far the intro is, how far the fade is (1 is gone), how much of its stay is left; required unless instant
---@field Hide (fun(self: LibCheersSkin))? required unless instant
---@field IsMouseOver (fun(self: LibCheersSkin): boolean)? while true, its stay does not count down; required unless instant
---@field instant boolean? it hands the toast on in Show and is done
---@field Usable (fun(self: LibCheersSkin): boolean)? whether what it needs is there now; always without
---@field priority number? picked for who chose no skin, the highest first; never without
---@field GetOptions (fun(self: LibCheersSkin, toaster: LibCheersToaster): table)? an AceConfig group of its own

---A skin from NewFrameSkin, drawing in self.frame.
---@class LibCheersFrameSkin: LibCheersSkin
---@field frame LibCheersFrame?

---A frame from NewToastFrame.
---@class LibCheersFrame: Frame
---@field dragging boolean? the mouse has it: nothing places it meanwhile
---@field dragged boolean? it moved since the button went down: letting go is no click
---@field Portrait Texture
---@field PortraitRing Texture

---How a card or a splash looks.
---@class LibCheersStyle
---@field frameName string? the frame's global name
---@field accent (fun(): number[]?)? { r, g, b } for a toast that brings none, before its addon's
---@field panel number[]? { r, g, b, a } of the panel; the splash fades its own black one without
---@field edge number[]? { r, g, b, a } of a 1-pixel edge (card only)
---@field Border fun(frame: Frame)? draws an edge itself
---@field Font fun(text: FontString, size: number)? sets a font; the game's fonts without
---@field CropIcon fun(icon: Texture)? trims the icon its own way

---@class LibCheersCardFrame: LibCheersFrame
---@field placed boolean? it has slid in and is left where it is
---@field Accent Texture the coloured side bar
---@field Icon Texture
---@field Title FontString
---@field Text FontString
---@field Hint FontString
---@field Timer Texture the bar along the bottom that runs down

---@class LibCheersCardSkin: LibCheersFrameSkin
---@field style LibCheersStyle
---@field frame LibCheersCardFrame?

---@class LibCheersSplashFrame: LibCheersFrame
---@field Source FontString
---@field Divider Texture the line under it
---@field Diamond Texture the accent square turned 45 degrees
---@field Inner Texture the dark square inside it
---@field Icon Texture
---@field Title FontString
---@field Text FontString
---@field Hint FontString
---@field Timer Texture

---@class LibCheersSplashSkin: LibCheersFrameSkin
---@field style LibCheersStyle
---@field frame LibCheersSplashFrame?

---Forever's raid warning, with the AddMessage its mixin gives it.
---@class LibCheersRaidWarningFrame: Frame
---@field AddMessage fun(self: LibCheersRaidWarningFrame, text: string, color: table)

---@class ElvUIFrame: Frame
---@field SetTemplate fun(self: ElvUIFrame, template: "Default"|"Transparent"?)
---@field CreateShadow fun(self: ElvUIFrame, length: number?) a shadow frame in .shadow
---@field shadow Frame?

---@class ElvUITexture: Texture
---@field SetTexCoords fun(self: ElvUITexture) ElvUI's icon crop

---@class ElvUIFontString: FontString
---@field FontTemplate fun(self: ElvUIFontString, font: string?, size: number?, style: string?)

---ElvUI's profile: its Crop Icons setting (0 none, 1 or 2 more and more), and Eltruism's shadows.
---@class ElvUIProfile
---@field general {cropIcon: number?}?
---@field ElvUI_EltreumUI {skins: {shadow: {enable: boolean, length: number}?}?}?

---@class ElvUIEngine
---@field media {rgbvaluecolor: number[]?}?
---@field db ElvUIProfile

---ElvUI's global: its engine in [1]; nil when it is not loaded.
---@type ElvUIEngine[]?
ElvUI = nil

---@class EltruismAddon
---@field ShadowColor fun(self: EltruismAddon, shadow: Frame) colours a shadow as Eltruism's own

---@type EltruismAddon?
ElvUI_EltreumUI = nil

---@class EllesmereUIApi
---@field ELLESMERE_GREEN {r: number, g: number, b: number}? the theme colour the player chose
---@field GetFontPath fun(addonKey: string?): string the global font without a key
---@field GetFontOutlineFlag fun(addonKey: string?): string
---@field GetFontUseShadow fun(addonKey: string?): boolean
---@field PrimeFontShadow (fun(text: FontString, useShadow: boolean))?
---@field MakeBorder (fun(parent: Frame, r: number, g: number, b: number, a: number))?

---@type EllesmereUIApi?
EllesmereUI = nil

---@class LibSinkOutput
---@field Pour fun(self: LibSinkOutput, text: string, r: number?, g: number?, b: number?, font: string?, size: number?, outline: string?, sticky: boolean?, location: string?, icon: (number|string)?)
---@field GetSinkAce3OptionsDataTable fun(self: LibSinkOutput): table

---@class LibSinkLibrary
---@field Embed fun(self: LibSinkLibrary, target: table): LibSinkOutput
---@field SetSinkStorage fun(addon: table, storage: table)

---@class LSToastsEngine
---@field GetToast fun(self: LSToastsEngine, event: string?, dataType: string, dataValue: any): LSToast, boolean, boolean the toast, whether it is new, whether it is queued

---@class LSToastsConfig
---@field db {profile: {colors: {border: boolean, icon_border: boolean}}}

---@class LSToastsGlobal
---@field [1] LSToastsEngine
---@field [2] LSToastsConfig

---@class LSToast: Frame
---@field _data table its data, which GetToast matches on
---@field Title FontString
---@field Text FontString
---@field Icon Texture
---@field Border Texture
---@field IconBorder Texture
---@field Spawn fun(self: LSToast, anchor: number, dnd: boolean)

---LS: Toasts on the classic clients; nil when it is not loaded.
---@type LSToastsGlobal?
ls_Toasts_Classic = nil

---LS: Toasts on retail; nil when it is not loaded.
---@type LSToastsGlobal?
ls_Toasts = nil
