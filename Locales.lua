local addonName, ns = ...

local L = {}
ns.L = L

-- Базовый английский (enUS / Default)
L["ADDON_NAME"] = "TankAddon Re:IncarnateD"
L["LOADED_MSG"] = "loaded, version |cffffd700%s|r. Type |cff00ccff/ta|r for commands."
L["COMBAT_LOCKED"] = "Cannot change frames while in combat. Update queued."
L["TEST_ON"] = "Test mode enabled (10 preview units)."
L["TEST_OFF"] = "Test mode disabled."
L["SHOWN_MSG"] = "Frame shown."
L["HIDDEN_MSG"] = "Frame hidden."
L["MINIMAP_SHOWN"] = "Minimap button shown."
L["MINIMAP_HIDDEN"] = "Minimap button hidden."
L["RESET_MSG"] = "All settings and frame position reset to default."

-- Слэш-команды
L["HELP_HEADER"] = "Slash commands:"
L["HELP_CONFIG"] = "/ta config — Open settings window"
L["HELP_TOGGLE"] = "/ta toggle — Show or hide the group frame"
L["HELP_TEST"] = "/ta test — Toggle test mode (10 preview frames)"
L["HELP_MINIMAP"] = "/ta minimap — Show or hide the minimap button"
L["HELP_RESET"] = "/ta reset — Reset all settings and position"

-- Настройки (Options.lua)
L["OPT_ENABLED"] = "Enable Addon"
L["OPT_LOCKED"] = "Lock Frame Position"
L["OPT_ALWAYS_SHOW"] = "Show Outside Combat (in Group)"
L["OPT_CLASS_COLORS"] = "Class Colors for Names"
L["OPT_MINIMAP"] = "Show Minimap Button"
L["OPT_FRAME_PADDING"] = "Group Frame Border"
L["OPT_UNIT_WIDTH"] = "Unit Frame Width"
L["OPT_UNIT_HEIGHT"] = "Unit Frame Height"
L["OPT_UNIT_PADDING"] = "Unit Frame Padding"
L["OPT_FONT_SIZE"] = "Font Size"
L["OPT_UNIT_COLUMNS"] = "Unit Columns"
L["BTN_TEST_MODE"] = "Toggle Test Mode"
L["BTN_RESET_DEFAULTS"] = "Reset to Default"

-- Тултип кнопки у миникарты и Addon Compartment
L["MINIMAP_LMB"] = "Left-Click: Open settings"
L["MINIMAP_RMB"] = "Right-Click: Show or hide group frame"

-- Эталонный подвал (Приложение №3 к Брендбуку v6.9)
L["FOOTER_FEEDBACK"] = "Found a bug, have a feature request, or want to leave feedback? Visit our CurseForge page – we read every comment and keep our addons updated!"
L["BTN_CF_PROJECT"] = "Addon Page"
L["BTN_CF_STUDIO"] = "All Studio Projects"
L["COPY_URL_PROMPT"] = "Press Ctrl+C to copy the link:"

-- Русская локализация (ruRU)
if GetLocale() == "ruRU" then
    L["LOADED_MSG"] = "загружен, версия |cffffd700%s|r. Введите |cff00ccff/ta|r для списка команд."
    L["COMBAT_LOCKED"] = "Нельзя менять фреймы в бою. Обновление выполнится после боя."
    L["TEST_ON"] = "Тестовый режим включён (10 манекенов)."
    L["TEST_OFF"] = "Тестовый режим выключен."
    L["SHOWN_MSG"] = "Окно аддона показано."
    L["HIDDEN_MSG"] = "Окно аддона скрыто."
    L["MINIMAP_SHOWN"] = "Кнопка у миникарты показана."
    L["MINIMAP_HIDDEN"] = "Кнопка у миникарты скрыта."
    L["RESET_MSG"] = "Все настройки и позиция окна сброшены по умолчанию."

    L["HELP_HEADER"] = "Слэш-команды:"
    L["HELP_CONFIG"] = "/ta config — Открыть окно настроек"
    L["HELP_TOGGLE"] = "/ta toggle — Показать или скрыть окно группы"
    L["HELP_TEST"] = "/ta test — Вкл/выкл тестовый режим (10 манекенов)"
    L["HELP_MINIMAP"] = "/ta minimap — Показать или скрыть кнопку у миникарты"
    L["HELP_RESET"] = "/ta reset — Сбросить все настройки и позицию"

    L["OPT_ENABLED"] = "Включить аддон"
    L["OPT_LOCKED"] = "Закрепить позицию окна"
    L["OPT_ALWAYS_SHOW"] = "Показывать вне боя (в группе)"
    L["OPT_CLASS_COLORS"] = "Цвета классов для ников"
    L["OPT_MINIMAP"] = "Кнопка у миникарты"
    L["OPT_FRAME_PADDING"] = "Отступ рамки группы"
    L["OPT_UNIT_WIDTH"] = "Ширина ячейки"
    L["OPT_UNIT_HEIGHT"] = "Высота ячейки"
    L["OPT_UNIT_PADDING"] = "Отступ между ячейками"
    L["OPT_FONT_SIZE"] = "Размер шрифта"
    L["OPT_UNIT_COLUMNS"] = "Колонок в ряду"
    L["BTN_TEST_MODE"] = "Тестовый режим"
	L["BTN_RESET_DEFAULTS"] = "Сбросить настройки"

    L["MINIMAP_LMB"] = "ЛКМ: Открыть настройки"
	L["MINIMAP_RMB"] = "ПКМ: Показать или скрыть окно группы"

    L["FOOTER_FEEDBACK"] = "Нашли баг, есть идея или хотите оставить отзыв? Заходите на нашу страницу CurseForge — мы читаем каждый комментарий и регулярно обновляем аддоны!"
    L["BTN_CF_PROJECT"] = "Страница аддона"
    L["BTN_CF_STUDIO"] = "Все проекты студии"
    L["COPY_URL_PROMPT"] = "Нажмите Ctrl+C, чтобы скопировать ссылку:"
end
