local addonName, ns = ...
local L = ns.L

local Data = {}
ns.Data = Data

-- Кириллический шрифт для корректного отображения русских ников в Retail и Forever
Data.Font = "Fonts\\FRIZQT___CYR.TTF"

-- База классов-танков и ID заклинаний провокации (Retail 12.1.7 + Classic / Forever 1.60.1)
Data.ClassData = {
    DEATHKNIGHT = {
        tauntSpellIds = { 56222 }, -- Dark Command (Тёмная власть)
    },
    DEMONHUNTER = {
        tauntSpellIds = { 185245 }, -- Torment (Мучение)
    },
    DRUID = {
        tauntSpellIds = { 6795 }, -- Growl (Рык)
    },
    MONK = {
        tauntSpellIds = { 115546 }, -- Provoke (Вызов)
    },
    PALADIN = {
        -- 62124 = Hand of Reckoning (Retail), 31789 = Righteous Defense (Classic/TBC/WotLK)
        tauntSpellIds = { 62124, 31789 },
    },
    WARRIOR = {
        tauntSpellIds = { 355 }, -- Taunt (Провокация)
    },
}

-- Значения настроек по умолчанию (включая позицию окна и кнопку у миникарты)
Data.Defaults = {
    enabled = true,
    locked = false,
    always_show = true,
    class_colors = true,
    frame_padding = 5,
    unit_width = 84,
    unit_height = 30,
    unit_padding = 4,
    font_size = 12,
    unit_columns = 5,
    pos_point = "CENTER",
    pos_x = 0,
    pos_y = 0,
    minimap = {
        hide = false,
        minimapPos = 225,
    },
}

-- Описание элементов интерфейса настроек (Options.lua)
Data.Options = {
    enabled = {
        type = "boolean",
        default = true,
        label = L["OPT_ENABLED"],
        order = 1,
    },
    locked = {
        type = "boolean",
        default = false,
        label = L["OPT_LOCKED"],
        order = 2,
    },
    always_show = {
        type = "boolean",
        default = true,
        label = L["OPT_ALWAYS_SHOW"],
        order = 3,
    },
    class_colors = {
        type = "boolean",
        default = true,
        label = L["OPT_CLASS_COLORS"],
        order = 4,
    },
    minimap_show = {
        type = "boolean",
        default = true,
        label = L["OPT_MINIMAP"],
        order = 5,
    },
    frame_padding = {
        type = "number",
        min = 4,
        max = 16,
        step = 1,
        default = 5,
        label = L["OPT_FRAME_PADDING"],
        order = 6,
    },
    unit_width = {
        type = "number",
        min = 50,
        max = 130,
        step = 2,
        default = 84,
        label = L["OPT_UNIT_WIDTH"],
        order = 7,
    },
    unit_height = {
        type = "number",
        min = 16,
        max = 50,
        step = 2,
        default = 30,
        label = L["OPT_UNIT_HEIGHT"],
        order = 8,
    },
    unit_padding = {
        type = "number",
        min = 0,
        max = 15,
        step = 1,
        default = 4,
        label = L["OPT_UNIT_PADDING"],
        order = 9,
    },
    font_size = {
        type = "number",
        min = 8,
        max = 18,
        step = 1,
        default = 12,
        label = L["OPT_FONT_SIZE"],
        order = 10,
    },
    unit_columns = {
        type = "number",
        min = 1,
        max = 40,
        step = 1,
        default = 5,
        label = L["OPT_UNIT_COLUMNS"],
        order = 11,
    },
}

-- 10 тестовых манекенов для режима предпросмотра (/ta test)
Data.TestUnits = {
    { name = "Артас",    class = "PALADIN",     role = "DAMAGER", threat = 100 },
    { name = "Джайна",   class = "MAGE",        role = "DAMAGER", threat = 92 },
    { name = "Тралл",    class = "SHAMAN",      role = "HEALER",  threat = 45 },
    { name = "Сильвана", class = "HUNTER",      role = "DAMAGER", threat = 84 },
    { name = "Иллидан",  class = "DEMONHUNTER", role = "DAMAGER", threat = 98 },
    { name = "Андуин",   class = "PRIEST",      role = "HEALER",  threat = 30 },
    { name = "Вариан",   class = "WARRIOR",     role = "DAMAGER", threat = 76 },
    { name = "Малфурион",class = "DRUID",       role = "HEALER",  threat = 20 },
    { name = "Валира",   class = "ROGUE",       role = "DAMAGER", threat = 88 },
    { name = "Гул'дан",  class = "WARLOCK",     role = "DAMAGER", threat = 65 },
}

