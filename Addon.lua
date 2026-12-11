local addonName, ns = ...
local L = ns.L
local Data = ns.Data
local Options = ns.Options

local GetAddOnMetadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
local version = GetAddOnMetadata(addonName, "Version") or "2026.12.11"

local addon = CreateFrame("Frame", "TankAddonCoreFrame", UIParent)
addon.version = version
addon.testMode = false
addon.pendingUpdate = false

local maxUnitFrames = 40
local groupGuidList = {}
local playerRole = "NONE"
local playerClass = nil
local tauntSpellId, tauntSpellName = nil, nil
local inParty, inRaid = false, false

-- Фирменный вывод в чат по Брендбуку v6.9
function addon:Print(msg)
    print("|cffffd700[T.H.U.G.]|r |cff00ccff[TA]:|r " .. tostring(msg))
end

local function CountPairs(tbl)
    local c = 0
    if tbl then
        for _ in pairs(tbl) do c = c + 1 end
    end
    return c
end

local function CopyDefaults(src, dst)
    if type(src) ~= "table" then return {} end
    if type(dst) ~= "table" then dst = {} end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

-- =========================================================================
-- Слэш-команды (/ta и /tankaddon)
-- =========================================================================
SLASH_TANKADDON1, SLASH_TANKADDON2 = "/ta", "/tankaddon"

function addon:OpenConfig()
    if Settings and Settings.OpenToCategory and self.settingsCategory then
        Settings.OpenToCategory(self.settingsCategory:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory and Options.panel then
        InterfaceOptionsFrame_OpenToCategory(Options.panel)
        InterfaceOptionsFrame_OpenToCategory(Options.panel)
    end
end

function addon:ToggleFrame()
    if InCombatLockdown() then
        self:Print(L["COMBAT_LOCKED"])
        return
    end
    if self.GroupFrame:IsShown() then
        self.GroupFrame:Hide()
        self:Print(L["HIDDEN_MSG"])
    else
        self.GroupFrame:Show()
        self:Print(L["SHOWN_MSG"])
    end
end

function addon:ToggleTestMode()
    if InCombatLockdown() then
        self:Print(L["COMBAT_LOCKED"])
        return
    end
    self.testMode = not self.testMode
    self:Print(self.testMode and L["TEST_ON"] or L["TEST_OFF"])
    self:UpdateGroupFrameUnits()
end

function addon:ResetToDefaults()
    if InCombatLockdown() then
        self:Print(L["COMBAT_LOCKED"])
        return
    end
    TankAddonVars = CopyDefaults(Data.Defaults, {})
    self.db = TankAddonVars
    self.testMode = false
    self:RestoreFramePosition()
    self:UpdateMinimapButton()
    self:OnOptionsUpdated()
    self:Print(L["RESET_MSG"])
end

function addon:HandleSlashCommand(msg)
    local cmd = strtrim(msg or ""):lower()

    if cmd == "" or cmd == "help" then
        self:Print("v" .. version .. " — " .. L["HELP_HEADER"])
        print("  |cff00ccff" .. L["HELP_CONFIG"] .. "|r")
        print("  |cff00ccff" .. L["HELP_TOGGLE"] .. "|r")
        print("  |cff00ccff" .. L["HELP_TEST"] .. "|r")
        print("  |cff00ccff" .. L["HELP_MINIMAP"] .. "|r")
        print("  |cff00ccff" .. L["HELP_RESET"] .. "|r")
    elseif cmd == "config" then
        self:OpenConfig()
    elseif cmd == "toggle" then
        self:ToggleFrame()
    elseif cmd == "test" then
        self:ToggleTestMode()
    elseif cmd == "minimap" then
        self.db.minimap.hide = not self.db.minimap.hide
        self:UpdateMinimapButton()
        self:Print(self.db.minimap.hide and L["MINIMAP_HIDDEN"] or L["MINIMAP_SHOWN"])
    elseif cmd == "reset" then
        self:ResetToDefaults()
    else
        self:Print(L["HELP_HEADER"] .. " /ta config, /ta toggle, /ta test, /ta minimap, /ta reset")
    end
end

SlashCmdList["TANKADDON"] = function(msg)
    addon:HandleSlashCommand(msg)
end

-- =========================================================================
-- Кнопка у миникарты (Приложение №5 к Брендбуку v6.9) + Addon Compartment
-- =========================================================================
function addon:UpdateMinimapButtonPosition()
    if not self.minimapBtn then return end
    local angle = math.rad(self.db.minimap.minimapPos or 225)
    local radius = (Minimap:GetWidth() / 2) + 8
    local x = math.cos(angle) * radius
    local y = math.sin(angle) * radius
    self.minimapBtn:ClearAllPoints()
    self.minimapBtn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

function addon:UpdateMinimapButton()
    if not self.minimapBtn then return end
    if self.db.minimap.hide then
        self.minimapBtn:Hide()
    else
        self.minimapBtn:Show()
        self:UpdateMinimapButtonPosition()
    end
end

function addon:CreateMinimapButton()
    local btn = CreateFrame("Button", "TankAddonMinimapButton", Minimap)
    btn:SetSize(32, 32)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(8)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")
    btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local overlay = btn:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetPoint("TOPLEFT")

    local maskTex = (C_Texture and C_Texture.GetAtlasInfo)
        and "Interface\\Masks\\CircleMaskScalable"
        or "Interface\\CharacterFrame\\TempPortraitAlphaMask"

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(21, 21)
    bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    bg:SetVertexColor(0, 0, 0, 1)
    bg:SetPoint("TOPLEFT", 6, -5)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(20, 20)
    icon:SetTexture("Interface\\AddOns\\TankAddon\\Media\\icon")
    icon:SetPoint("TOPLEFT", 6, -5)
    icon:SetTexCoord(0, 1, 0, 1)

    if btn.CreateMaskTexture then
        local maskTex = (C_Texture and C_Texture.GetAtlasInfo)
            and "Interface\\Masks\\CircleMaskScalable"
            or "Interface\\CharacterFrame\\TempPortraitAlphaMask"

        local mask = btn:CreateMaskTexture()
        mask:SetTexture(maskTex, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetSize(21, 21)
        mask:SetPoint("TOPLEFT", 6, -5)
        bg:AddMaskTexture(mask)
        icon:AddMaskTexture(mask)
    end

    btn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            cx, cy = cx / scale, cy / scale
            local angle = math.deg(math.atan2(cy - my, cx - mx))
            addon.db.minimap.minimapPos = angle
            addon:UpdateMinimapButtonPosition()
        end)
    end)

    btn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)

    btn:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            addon:ToggleFrame()
        else
            addon:OpenConfig()
        end
    end)


    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("|cffffd700[T.H.U.G.]|r |cff00ccff[TA] TankAddon|r |cffff9900Re:IncarnateD|r")
        GameTooltip:AddLine(L["MINIMAP_LMB"], 1, 1, 1)
        GameTooltip:AddLine(L["MINIMAP_RMB"], 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    self.minimapBtn = btn
    self:UpdateMinimapButton()
end

-- Глобальные коллбэки для Addon Compartment (Retail 12.1.7)
function TA_OnAddonCompartmentClick(_, buttonName)
    if buttonName == "RightButton" then
        addon:ToggleFrame()
    else
        addon:OpenConfig()
    end
end

function TA_OnAddonCompartmentEnter(_, menuButton)
    GameTooltip:SetOwner(menuButton, "ANCHOR_LEFT")
    GameTooltip:AddLine("|cffffd700[T.H.U.G.]|r |cff00ccff[TA] TankAddon|r |cffff9900Re:IncarnateD|r")
    GameTooltip:AddLine(L["MINIMAP_LMB"], 1, 1, 1)
    GameTooltip:AddLine(L["MINIMAP_RMB"], 0.8, 0.8, 0.8)
    GameTooltip:Show()
end

function TA_OnAddonCompartmentLeave()
    GameTooltip:Hide()
end

-- =========================================================================
-- Создание фреймов и ячеек (совместимо с Retail 12.1.7 и Forever 1.60.1)
-- =========================================================================
function addon:SaveFramePosition()
    if not self.GroupFrame then return end
    local point, _, _, x, y = self.GroupFrame:GetPoint(1)
    if point then
        self.db.pos_point = point
        self.db.pos_x = math.floor(x + 0.5)
        self.db.pos_y = math.floor(y + 0.5)
    end
end

function addon:RestoreFramePosition()
    if not self.GroupFrame then return end
    self.GroupFrame:ClearAllPoints()
    self.GroupFrame:SetPoint(
        self.db.pos_point or "CENTER",
        UIParent,
        self.db.pos_point or "CENTER",
        self.db.pos_x or 0,
        self.db.pos_y or 0
    )
end

local function ApplyBackdrop(frame, bgAlpha)
    if frame.SetBackdrop then
        frame:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 8, edgeSize = 8,
            insets = { left = 2, right = 2, top = 2, bottom = 2 }
        })
        frame:SetBackdropColor(0, 0, 0, bgAlpha or 0.85)
        frame:SetBackdropBorderColor(0.25, 0.25, 0.25, 0.9)
    else
        -- Фолбэк для клиентов без BackdropTemplateMixin (Forever 1.60.1)
        if not frame.bgTex then
            frame.bgTex = frame:CreateTexture(nil, "BACKGROUND")
            frame.bgTex:SetAllPoints()
            frame.bgTex:SetTexture("Interface\\Buttons\\WHITE8x8")
            frame.bgTex:SetVertexColor(0, 0, 0, bgAlpha or 0.85)
        end
    end
end


function addon:CreateFrames()
    if self.GroupFrame then return end

    local groupTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
    local gf = CreateFrame("Frame", "TankAddonGroupFrame", UIParent, groupTemplate)
    gf:SetFrameStrata("MEDIUM")
    gf:SetClampedToScreen(true)
    gf:SetMovable(true)
    gf:EnableMouse(true)
    ApplyBackdrop(gf, 0.80)
self.GroupFrame = gf
self:RestoreFramePosition()
gf:RegisterForDrag("LeftButton")
gf:SetScript("OnDragStart", function(self)
if not addon.db.locked and not InCombatLockdown() then
self:StartMoving()
end
end)
gf:SetScript("OnDragStop", function(self)
if not InCombatLockdown() then
self:StopMovingOrSizing()
addon:SaveFramePosition()
end
end)
gf.unitFrames = {}
local btnTemplate = BackdropTemplateMixin
and "BackdropTemplate, SecureActionButtonTemplate"
or "SecureActionButtonTemplate"
for i = 1, maxUnitFrames do
local button = CreateFrame("Button", format("TankAddonUnitFrame%d", i), gf, btnTemplate)
ApplyBackdrop(button, 0.95)
button:RegisterForClicks("AnyUp", "AnyDown")
button.unit = nil
-- Полоска угрозы (StatusBar)
local bar = CreateFrame("StatusBar", nil, button)
bar:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -2)
bar:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)
bar:SetFrameLevel(button:GetFrameLevel() + 1)
bar:SetOrientation("VERTICAL")
bar:SetMinMaxValues(0, 100)
bar:SetValue(0)
bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
bar:SetStatusBarColor(0.1, 0.6, 0.9, 0.55)
bar:EnableMouse(false)
button.threatBar = bar
-- Слой текста и иконки роли
local textLayer = CreateFrame("Frame", nil, button)
textLayer:SetAllPoints(button)
textLayer:SetFrameLevel(button:GetFrameLevel() + 2)
textLayer:EnableMouse(false)
button.textLayer = textLayer
local text = textLayer:CreateFontString(nil, "OVERLAY")
text:SetFont(Data.Font, self.db.font_size, "OUTLINE")
text:SetPoint("LEFT", button, "LEFT", 4, 0)
text:SetPoint("RIGHT", button, "RIGHT", -4, 0)
text:SetJustifyH("CENTER")
text:SetWordWrap(false)
button.text = text
local badge = textLayer:CreateTexture(nil, "OVERLAY")
badge:SetSize(16, 16)
badge:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES")
badge:SetPoint("TOPLEFT", -3, 3)
badge:Hide()
button.badge = badge
        function button:SetThreatPercent(pct, status)
            if pct == nil then
                self.threatBar:SetValue(0)
                self.threatBar:SetStatusBarColor(0.1, 0.65, 0.95, 0.45)
                return
            end

            -- StatusBar:SetValue в Retail 12.1.7 напрямую принимает secret number
            self.threatBar:SetValue(pct)

            local level = nil
            if status ~= nil and not (issecretvalue and issecretvalue(status)) then
                level = status
            elseif not (issecretvalue and issecretvalue(pct)) then
                local num = tonumber(pct) or 0
                if num >= 100 then level = 3
                elseif num >= 80 then level = 2
                else level = 0 end
            end

            if level == 3 then
                self.threatBar:SetStatusBarColor(0.95, 0.12, 0.12, 0.78) -- Красный: срыв агро!
            elseif level == 2 then
                self.threatBar:SetStatusBarColor(1.0, 0.65, 0.0, 0.68)  -- Оранжевый: опасно
            else
                self.threatBar:SetStatusBarColor(0.1, 0.65, 0.95, 0.45) -- Спокойный синий
            end
        end

function button:SetRole(role)
if role == "TANK" then
self.badge:SetTexCoord(0, 19/64, 22/64, 41/64)
self.badge:Show()
elseif role == "HEALER" then
self.badge:SetTexCoord(20/64, 39/64, 1/64, 20/64)
self.badge:Show()
elseif role == "DAMAGER" then
self.badge:SetTexCoord(20/64, 39/64, 22/64, 41/64)
self.badge:Show()
else
self.badge:Hide()
end
end
function button:SetUnitNameColor(classFile)
if addon.db.class_colors and classFile then
local colors = CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS
local c = colors and colors[classFile]
if c then
self.text:SetTextColor(c.r, c.g, c.b)
return
end
end
self.text:SetTextColor(1, 1, 1)
end
button:Hide()
gf.unitFrames[i] = button
end
self:OnOptionsUpdated()
end
-- =========================================================================
-- Обновление геометрии, ролей, списка группы и угрозы
-- =========================================================================
function addon:OnOptionsUpdated()
if not self.GroupFrame then return end
if InCombatLockdown() then
self.pendingUpdate = true
return
end
local db = self.db
local maxWidth = (db.unit_width * db.unit_columns) + (db.unit_padding * (db.unit_columns - 1))
local offsetX = db.frame_padding
local offsetY = db.frame_padding
for i = 1, maxUnitFrames do
local child = self.GroupFrame.unitFrames[i]
child:SetSize(db.unit_width, db.unit_height)
child.text:SetFont(Data.Font, db.font_size, "OUTLINE")
child:ClearAllPoints()
child:SetPoint("BOTTOMLEFT", self.GroupFrame, offsetX, offsetY)
offsetX = offsetX + db.unit_width + db.unit_padding
if offsetX > (maxWidth + db.frame_padding) then
offsetX = db.frame_padding
offsetY = offsetY + db.unit_height + db.unit_padding
end
end
self:UpdateGroupFrameUnits()
end
function addon:UpdatePlayerSpec()
_, playerClass = UnitClass("player")
tauntSpellId, tauntSpellName = nil, nil
if playerClass and Data.ClassData[playerClass] then
for _, spellId in ipairs(Data.ClassData[playerClass].tauntSpellIds) do
local known = (IsPlayerSpell and IsPlayerSpell(spellId)) or (IsSpellKnown and IsSpellKnown(spellId))
if known then
tauntSpellId = spellId
local spellInfo = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(spellId)
tauntSpellName = spellInfo and spellInfo.name or (GetSpellInfo and GetSpellInfo(spellId))
break
end
end
end
end
function addon:UpdatePlayerGroupState()
inParty = IsInGroup()
inRaid = IsInRaid()
playerRole = UnitGroupRolesAssigned and UnitGroupRolesAssigned("player") or "NONE"
end
function addon:UpdateGroupGuidList()
wipe(groupGuidList)
if inRaid then
for i = 1, GetNumGroupMembers() do
local unit = format("raid%d", i)
local role = UnitGroupRolesAssigned and UnitGroupRolesAssigned(unit) or "NONE"
if UnitExists(unit) and not UnitIsUnit(unit, "player") and role ~= "TANK" then
groupGuidList[unit] = {
name = UnitName(unit),
target = format("raid%dtarget", i),
class = select(2, UnitClass(unit)),
role = role,
}
end
end
elseif inParty then
for i = 1, GetNumSubgroupMembers() do
local unit = format("party%d", i)
local role = UnitGroupRolesAssigned and UnitGroupRolesAssigned(unit) or "NONE"
if UnitExists(unit) and role ~= "TANK" then
groupGuidList[unit] = {
name = UnitName(unit),
target = format("party%dtarget", i),
class = select(2, UnitClass(unit)),
role = role,
}
end
end
end
end
function addon:ResetAllUnitFrames()
for i = 1, maxUnitFrames do
local btn = self.GroupFrame.unitFrames[i]
btn.unit = nil
btn:SetThreatPercent(0)
btn:SetRole("NONE")
btn.text:SetText("")
btn:Hide()
end
end
function addon:UpdateGroupFrameUnits()
if not self.GroupFrame then return end
if InCombatLockdown() then
self.pendingUpdate = true
return
end
local db = self.db
self:ResetAllUnitFrames()
-- Режим предпросмотра (/ta test)
if self.testMode then
local count = #Data.TestUnits
local cols = math.min(count, db.unit_columns)
local rows = math.ceil(count / db.unit_columns)
self.GroupFrame:SetSize(
(db.unit_width * cols) + (db.unit_padding * (cols - 1)) + (db.frame_padding * 2),
(db.unit_height * rows) + (db.unit_padding * (rows - 1)) + (db.frame_padding * 2)
)
for i, mock in ipairs(Data.TestUnits) do
local btn = self.GroupFrame.unitFrames[i]
if btn then
btn.unit = "test" .. i
btn.text:SetText(mock.name)
btn:SetUnitNameColor(mock.class)
btn:SetRole(mock.role)
btn:SetThreatPercent(mock.threat)
btn:SetAttribute("type1", nil)
btn:SetAttribute("macrotext1", nil)
btn:Show()
end
end
self.GroupFrame:Show()
return
end
-- Боевой режим группы / рейда
local unitCount = CountPairs(groupGuidList)
if not db.enabled or unitCount == 0 then
self.GroupFrame:Hide()
return
end
local cols = math.min(unitCount, db.unit_columns)
local rows = math.ceil(unitCount / db.unit_columns)
self.GroupFrame:SetSize(
(db.unit_width * cols) + (db.unit_padding * (cols - 1)) + (db.frame_padding * 2),
(db.unit_height * rows) + (db.unit_padding * (rows - 1)) + (db.frame_padding * 2)
)
-- На Forever нет ролей (playerRole == "NONE"), поэтому проверяем наличие таунта
local isTankCapable = (playerRole == "TANK" or not GetSpecialization) and (tauntSpellName ~= nil)
local idx = 1
for unit, uData in pairs(groupGuidList) do
local btn = self.GroupFrame.unitFrames[idx]
if btn then
btn.unit = unit
btn.text:SetText(uData.name or unit)
btn:SetUnitNameColor(uData.class)
btn:SetRole(uData.role)
            -- ЛКМ (type1): провокация цели союзника (или /assist для не-танка)
            -- ПКМ (type2): взять в таргет противника союзника без траты провокации
            btn:SetAttribute("type1", "macro")
            btn:SetAttribute("type2", "macro")
            if isTankCapable then
                btn:SetAttribute("macrotext1", format("/cast [@%s,harm,nodead] %s", uData.target, tauntSpellName))
            else
                btn:SetAttribute("macrotext1", format("/assist %s", unit))
            end
            btn:SetAttribute("macrotext2", format("/target [@%s,harm,nodead]\n/assist [noexists] %s", uData.target, unit))
btn:Show()
idx = idx + 1
end
end
if db.always_show or InCombatLockdown() then
self.GroupFrame:Show()
else
self.GroupFrame:Hide()
end
self:UpdateUnitFramesThreat()
end
local function SafeGetUnitThreat(unit, target)
    if not UnitExists(unit) then return 0, 0 end

    local pct, status = nil, nil

    -- 1. Проверяем цель самого союзника (party1target / raid1target)
    if UnitExists(target) and UnitDetailedThreatSituation then
        local ok, _, st, tp = pcall(UnitDetailedThreatSituation, unit, target)
        if ok then
            status = st
            pct = tp
        end
    end

    -- 2. Если у союзника ещё нет target, ищем угрозу на текущем таргете игрока и неймплейтах вокруг
    if status == nil and UnitDetailedThreatSituation then
        if UnitExists("target") and UnitCanAttack("player", "target") then
            local ok, _, st, tp = pcall(UnitDetailedThreatSituation, unit, "target")
            if ok and (st ~= nil or tp ~= nil) then
                status = st
                pct = tp
            end
        end
    end

    if status == nil and UnitDetailedThreatSituation then
        for i = 1, 20 do
            local np = "nameplate" .. i
            if UnitExists(np) and UnitCanAttack("player", np) then
                local ok, _, st, tp = pcall(UnitDetailedThreatSituation, unit, np)
                if ok and (st ~= nil or tp ~= nil) then
                    status = st
                    pct = tp
                    break
                end
            end
        end
    end

    -- 3. Общий статус угрозы союзника (работает мгновенно при пуле NPC-соратником)
    if status == nil and UnitThreatSituation then
        local ok, st = pcall(UnitThreatSituation, unit)
        if ok then
            status = st
        end
    end

    if pct == nil and status ~= nil and not (issecretvalue and issecretvalue(status)) then
        if status == 3 then pct = 100
        elseif status == 2 then pct = 85
        elseif status == 1 then pct = 60
        else pct = 0 end
    end

    return pct or 0, status
end

function addon:UpdateUnitFramesThreat()
    if self.testMode or not self.GroupFrame then return end

    for i = 1, maxUnitFrames do
        local btn = self.GroupFrame.unitFrames[i]
        if btn and btn:IsShown() and btn.unit and groupGuidList[btn.unit] then
            local target = groupGuidList[btn.unit].target
            local pct, status = SafeGetUnitThreat(btn.unit, target)
            btn:SetThreatPercent(pct, status)
        end
    end
end

-- =========================================================================
-- События клиента
-- =========================================================================
addon:RegisterEvent("ADDON_LOADED")
addon:RegisterEvent("PLAYER_LOGOUT")
addon:RegisterEvent("PLAYER_ENTERING_WORLD")
addon:RegisterEvent("GROUP_ROSTER_UPDATE")
addon:RegisterEvent("UNIT_THREAT_LIST_UPDATE")
addon:RegisterEvent("UNIT_THREAT_SITUATION_UPDATE")
addon:RegisterEvent("PLAYER_REGEN_ENABLED")
addon:RegisterEvent("PLAYER_REGEN_DISABLED")
pcall(function() addon:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED") end)
pcall(function() addon:RegisterEvent("SPELLS_CHANGED") end)

addon:SetScript("OnEvent", function(self, event, ...)
    if self[event] then
        self[event](self, ...)
    end
end)

function addon:ADDON_LOADED(loadedName)
    if loadedName ~= addonName then return end
    TankAddonVars = CopyDefaults(Data.Defaults, TankAddonVars or {})
    self.db = TankAddonVars
    Options:CreatePanel(self)
    self:CreateMinimapButton()
    self:CreateFrames()
    self:Print(format(L["LOADED_MSG"], version))
end

function addon:PLAYER_LOGOUT()
    TankAddonVars = self.db
end

function addon:PLAYER_ENTERING_WORLD()
    self:UpdatePlayerSpec()
    self:UpdatePlayerGroupState()
    self:UpdateGroupGuidList()
    self:UpdateGroupFrameUnits()
end

function addon:PLAYER_SPECIALIZATION_CHANGED(unit)
    if unit == "player" then
        self:UpdatePlayerSpec()
        self:UpdateGroupFrameUnits()
    end
end

function addon:SPELLS_CHANGED()
    self:UpdatePlayerSpec()
    self:UpdateGroupFrameUnits()
end

function addon:GROUP_ROSTER_UPDATE()
    self:UpdatePlayerGroupState()
    self:UpdateGroupGuidList()
    self:UpdateGroupFrameUnits()
end

function addon:UNIT_THREAT_LIST_UPDATE()
    self:UpdateUnitFramesThreat()
end

function addon:UNIT_THREAT_SITUATION_UPDATE()
    self:UpdateUnitFramesThreat()
end

function addon:PLAYER_REGEN_DISABLED()
    if self.testMode then return end
    if self.db.enabled and CountPairs(groupGuidList) > 0 and self.GroupFrame then
        self.GroupFrame:Show()
    end
end

function addon:PLAYER_REGEN_ENABLED()
    if self.pendingUpdate then
        self.pendingUpdate = false
        self:UpdateGroupGuidList()
        self:UpdateGroupFrameUnits()
    else
        self:UpdateUnitFramesThreat()
        if not self.testMode and (not self.db.always_show or not self.db.enabled) and self.GroupFrame then
            self.GroupFrame:Hide()
        end
    end
end

local function IsAnyGroupMemberInCombat()
    if InCombatLockdown() then return true end
    for unit in pairs(groupGuidList) do
        if UnitExists(unit) and UnitAffectingCombat(unit) then
            return true
        end
    end
    return false
end

local threatElapsed = 0
addon:SetScript("OnUpdate", function(self, elapsed)
    if self.testMode or not self.GroupFrame or not self.GroupFrame:IsShown() then
        return
    end
    if not IsAnyGroupMemberInCombat() then
        return
    end
    threatElapsed = threatElapsed + elapsed
    if threatElapsed >= 0.20 then
        threatElapsed = 0
        self:UpdateUnitFramesThreat()
    end
end)

