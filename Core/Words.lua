-- The library's own few texts, in the language of the game: what its skins are called where the player
-- chooses one. They are here and not on CurseForge's translation page, as its packager fills in no
-- translations in a library that an addon embeds (README).

local lib = LibStub("LibCheers-1.0") --[[@as LibCheers]]
if not lib.pending then return end

-- card: a small panel near the top of the screen. splash: a large one in the middle. raidWarning: the
-- game's own big text. libSink: the library LibSink, which shows text in many ways; keep its name.
---@type table<string, LibCheersWords>
local WORDS = {
    enUS = {
        card = "Card: small, near the top",
        splash = "Splash: large, in the middle",
        raidWarning = "Raid warning: big text in the middle",
        libSink = "Floating text and more (LibSink)",
    },
    deDE = {
        card = "Karte: klein, oben im Bild",
        splash = "Banner: groß, in der Mitte",
        raidWarning = "Schlachtzugswarnung: großer Text in der Mitte",
        libSink = "Schwebender Text und mehr (LibSink)",
    },
    esES = {
        card = "Tarjeta: pequeña, arriba",
        splash = "Cartel: grande, en el centro",
        raidWarning = "Aviso de banda: texto grande en el centro",
        libSink = "Texto flotante y más (LibSink)",
    },
    frFR = {
        card = "Carte : petite, en haut",
        splash = "Bannière : grande, au centre",
        raidWarning = "Avertissement raid : grand texte au centre",
        libSink = "Texte flottant et plus (LibSink)",
    },
    itIT = {
        card = "Scheda: piccola, in alto",
        splash = "Cartello: grande, al centro",
        raidWarning = "Avviso incursione: testo grande al centro",
        libSink = "Testo fluttuante e altro (LibSink)",
    },
    koKR = {
        card = "카드: 작게, 화면 위쪽",
        splash = "배너: 크게, 화면 가운데",
        raidWarning = "공격대 경보: 가운데에 큰 글자",
        libSink = "떠오르는 글자 등 (LibSink)",
    },
    ptBR = {
        card = "Cartão: pequeno, no alto",
        splash = "Faixa: grande, no centro",
        raidWarning = "Aviso de raide: texto grande no centro",
        libSink = "Texto flutuante e mais (LibSink)",
    },
    ruRU = {
        card = "Карточка: маленькая, вверху",
        splash = "Баннер: большой, по центру",
        raidWarning = "Объявление рейду: крупный текст по центру",
        libSink = "Всплывающий текст и другое (LibSink)",
    },
    zhCN = {
        card = "卡片：小，屏幕上方",
        splash = "横幅：大，屏幕中央",
        raidWarning = "团队警告：中央大字",
        libSink = "浮动文字等 (LibSink)",
    },
    zhTW = {
        card = "卡片：小，畫面上方",
        splash = "橫幅：大，畫面中央",
        raidWarning = "團隊警告：中央大字",
        libSink = "浮動文字等 (LibSink)",
    },
}
WORDS.esMX = WORDS.esES

lib.words = WORDS[GetLocale()] or WORDS.enUS
