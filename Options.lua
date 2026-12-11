local addonName, ns = ...
local L = ns.L
local Data = ns.Data

local Options = {}
ns.Options = Options

-- Эталонный диалог копирования ссылок (Retail 12.1.7 + Classic / Forever 1.60.1)
StaticPopupDialogs["TA_COPY_URL"] = {
    text = L["COPY_URL_PROMPT"],
    button1 = OKAY,
    hasEditBox = true,
    editBoxWidth = 320,
    OnShow = function(self, data)
        local editBox = self.EditBox or self.editBox
        if editBox then
            editBox:SetText(data or "")
            editBox:SetFocus()
            editBox:HighlightText()
        end
    end,
    EditBoxOnEscapePressed = function(self)
        self:GetParent():Hide()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
}

function Options:CreatePanel(addon)
    local panel = CreateFrame("Frame", "TankAddonOptionsPanel")
    panel.name = L["ADDON_NAME"]

    -- Заголовок панели настроек
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(string.format("|cffffd700[T.H.U.G.]|r |cff00ccff[TA] TankAddon|r |cffff9900Re:IncarnateD|r |cff888888v%s|r", addon.version))

    -- Регистрация в настройках игры (Retail 12.1.7 / Forever 1.60.1)
    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, L["ADDON_NAME"])
        Settings.RegisterAddOnCategory(category)
        addon.settingsCategory = category
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end

    -- Сортируем опции по порядку order
    local sortedKeys = {}
    for k in pairs(Data.Options) do
        table.insert(sortedKeys, k)
    end
    table.sort(sortedKeys, function(a, b)
        return (Data.Options[a].order or 99) < (Data.Options[b].order or 99)
    end)

    local controls = {}
    local leftY = -54
    local rightY = -62

    for _, key in ipairs(sortedKeys) do
        local opt = Data.Options[key]

        if opt.type == "boolean" then
            local cb = CreateFrame("CheckButton", "TankAddonOpt_" .. key, panel, "ChatConfigCheckButtonTemplate")
            cb:SetPoint("TOPLEFT", 16, leftY)
            local textObj = _G[cb:GetName() .. "Text"]
            if textObj then
                textObj:SetText(opt.label)
            end

            cb:SetScript("OnClick", function(self)
                local checked = self:GetChecked() and true or false
                if key == "minimap_show" then
                    addon.db.minimap.hide = not checked
                    addon:UpdateMinimapButton()
                else
                    addon.db[key] = checked
                    addon:OnOptionsUpdated()
                end
            end)

            function cb:RefreshValue()
                if key == "minimap_show" then
                    self:SetChecked(not addon.db.minimap.hide)
                else
                    self:SetChecked(addon.db[key])
                end
            end

            controls[key] = cb
            leftY = leftY - 32

        elseif opt.type == "number" then
            local slider = CreateFrame("Slider", "TankAddonOpt_" .. key, panel, "OptionsSliderTemplate")
            slider:SetPoint("TOPLEFT", 280, rightY)
            slider:SetWidth(220)
            slider:SetMinMaxValues(opt.min, opt.max)
            slider:SetValueStep(opt.step)
            if slider.SetObeyStepOnDrag then
                slider:SetObeyStepOnDrag(true)
            end

            local textObj = _G[slider:GetName() .. "Text"]
            local lowObj = _G[slider:GetName() .. "Low"]
            local highObj = _G[slider:GetName() .. "High"]

            if lowObj then lowObj:SetText(tostring(opt.min)) end
            if highObj then highObj:SetText(tostring(opt.max)) end

            local function UpdateSliderText(val)
                if textObj then
                    textObj:SetText(string.format("%s: |cffffd700%d|r", opt.label, val))
                end
            end

            slider:SetScript("OnValueChanged", function(self, value)
                local val = math.floor(value + 0.5)
                val = val - (val % opt.step)
                if val < opt.min then val = opt.min end
                if val > opt.max then val = opt.max end

                UpdateSliderText(val)
                if addon.db[key] ~= val then
                    addon.db[key] = val
                    addon:OnOptionsUpdated()
                end
            end)

            function slider:RefreshValue()
                local val = addon.db[key] or opt.default
                self:SetValue(val)
                UpdateSliderText(val)
            end

            controls[key] = slider
            rightY = rightY - 46
        end
    end

    -- Кнопка быстрого переключения тестового режима (/ta test) слева под галочками
    local testBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    testBtn:SetSize(180, 24)
    testBtn:SetPoint("TOPLEFT", 16, leftY - 10)
    testBtn:SetText(L["BTN_TEST_MODE"])
    testBtn:SetScript("OnClick", function()
        addon:ToggleTestMode()
    end)

    -- Кнопка сброса всех настроек и позиции по умолчанию (/ta reset) справа под ползунками
    local resetBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    resetBtn:SetSize(220, 24)
    resetBtn:SetPoint("TOPLEFT", 280, rightY - 10)
    resetBtn:SetText(L["BTN_RESET_DEFAULTS"])
    resetBtn:SetScript("OnClick", function()
        addon:ResetToDefaults()
        for _, ctrl in pairs(controls) do
            ctrl:RefreshValue()
        end
    end)

    -- =========================================================================
    -- Эталонный подвал (Footer) строго по Приложению №3 к Брендбуку v6.9
    -- =========================================================================
    local footerText = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    footerText:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 16, 46)
    footerText:SetWidth(520)
    footerText:SetJustifyH("LEFT")
    footerText:SetText(L["FOOTER_FEEDBACK"])

    local cfProjectBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    cfProjectBtn:SetSize(150, 22)
    cfProjectBtn:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 16, 16)
    cfProjectBtn:SetText(L["BTN_CF_PROJECT"])
    cfProjectBtn:SetScript("OnClick", function()
        StaticPopup_Show("TA_COPY_URL", nil, nil, "https://www.curseforge.com/wow/addons/tankaddon-reincarnated")
    end)

    local cfStudioBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    cfStudioBtn:SetSize(165, 22)
    cfStudioBtn:SetPoint("LEFT", cfProjectBtn, "RIGHT", 8, 0)
    cfStudioBtn:SetText(L["BTN_CF_STUDIO"])
    cfStudioBtn:SetScript("OnClick", function()
        StaticPopup_Show("TA_COPY_URL", nil, nil, "https://www.curseforge.com/members/the_notorious_thug/projects")
    end)

    local logo = CreateFrame("Frame", nil, panel)
    logo:SetSize(64, 64)
    logo:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -16, 14)

    local logoTex = logo:CreateTexture(nil, "ARTWORK")
    logoTex:SetAllPoints()
    logoTex:SetTexture("Interface\\AddOns\\TankAddon\\Media\\logo")

    logo:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
        GameTooltip:AddLine("|cffffd700The Notorious T.H.U.G. [R:ID]|r")
        GameTooltip:AddLine("|cff00ccffThe Notorious Tech Hustler of UI & Gear [R:ID]|r")
        GameTooltip:Show()
    end)
    logo:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- Обновление значений контролов при открытии окна настроек
    panel:SetScript("OnShow", function()
        for _, ctrl in pairs(controls) do
            ctrl:RefreshValue()
        end
    end)

    panel.OnRefresh = function()
        for _, ctrl in pairs(controls) do
            ctrl:RefreshValue()
        end
    end

    panel.OnDefault = function()
        addon:ResetToDefaults()
        for _, ctrl in pairs(controls) do
            ctrl:RefreshValue()
        end
    end

    self.panel = panel
    return panel
end
