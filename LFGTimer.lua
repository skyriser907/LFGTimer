local ADDON_NAME = ...

-- Default DB
local defaultDB = {
    font = "Fonts\\FRIZQT__.TTF",
    color = { r = 1, g = 1, b = 1, a = 1 },
}

local timerFrame = CreateFrame("Frame", "LFGTimerFrame", UIParent)
local timerText = timerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
local timerActive = false
local startTime = 0

local function ApplySettings()
    if LFGTimerDB then
        timerText:SetFont(LFGTimerDB.font, 18, "OUTLINE")
        timerText:SetTextColor(LFGTimerDB.color.r, LFGTimerDB.color.g, LFGTimerDB.color.b, LFGTimerDB.color.a)
    end
end

-- Hook the "Start a Group" button directly if it exists, otherwise rely on the Active Entry state.
local buttonHooked = false

local function CheckActiveEntry()
    if C_LFGList and C_LFGList.HasActiveEntryInfo then
        return C_LFGList.HasActiveEntryInfo()
    elseif C_LFGList and C_LFGList.GetActiveEntryInfo then
        return C_LFGList.GetActiveEntryInfo() ~= nil
    end
    return false
end

timerFrame:SetScript("OnUpdate", function(self, elapsed)
    -- Attempt to hook the "List Group" button once it's loaded
    if not buttonHooked and LFGListFrame and LFGListFrame.EntryCreation and LFGListFrame.EntryCreation.ListGroupButton then
        buttonHooked = true
        LFGListFrame.EntryCreation.ListGroupButton:HookScript("OnClick", function()
            timerActive = true
            startTime = GetTime()
            timerFrame:Show()
            print("|cFF00FF00[LFGTimer]|r Timer Started!")
        end)
    end

    -- Also start timer if an entry becomes active
    local hasEntry = CheckActiveEntry()
    if hasEntry and not timerActive then
        timerActive = true
        startTime = GetTime()
        timerFrame:Show()
    end

    -- If there's no active entry and we aren't in the process of creating one, hide the timer
    -- (We keep it active if they are on the EntryCreation screen)
    if not hasEntry and LFGListFrame and not (LFGListFrame.EntryCreation and LFGListFrame.EntryCreation:IsVisible()) then
        if timerActive then
            timerActive = false
            timerFrame:Hide()
            timerText:Hide()
        end
    end

    if not timerActive then return end
    
    if LFGListFrame and timerFrame:GetParent() ~= LFGListFrame then
        timerFrame:SetParent(LFGListFrame)
        timerFrame:SetAllPoints(LFGListFrame)
        timerText:ClearAllPoints()
        timerText:SetPoint("TOPRIGHT", LFGListFrame, "TOPRIGHT", -15, -30)
    end

    if LFGListFrame and LFGListFrame:IsVisible() then
        timerText:Show()
        local currentElapsed = GetTime() - startTime
        local mins = math.floor(currentElapsed / 60)
        local secs = math.floor(currentElapsed % 60)
        timerText:SetText(string.format("%02d:%02d", mins, secs))
    else
        timerText:Hide()
    end
end)
timerFrame:Show()

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        if not LFGTimerDB then LFGTimerDB = {} end
        for k, v in pairs(defaultDB) do
            if LFGTimerDB[k] == nil then LFGTimerDB[k] = v end
        end
        if not LFGTimerDB.color then LFGTimerDB.color = {r=1, g=1, b=1, a=1} end
        
        ApplySettings()
        self:InitOptions()
        
        print("|cFF00FF00[LFGTimer]|r Loaded. Type /lfgtimer for options.")
    end
end)

function eventFrame:InitOptions()
    local panel = CreateFrame("Frame", "LFGTimerOptionsPanel", UIParent)
    panel.name = "LFGTimer"
    
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("LFGTimer Options")
    
    local fontLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    fontLabel:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -20)
    fontLabel:SetText("Timer Font:")
    
    local fontDropdown = CreateFrame("DropdownButton", "LFGTimerFontDropdown", panel, "WowStyle1DropdownTemplate")
    if not fontDropdown then
        -- Fallback to a simple button if the template is missing
        fontDropdown = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        fontDropdown:SetSize(150, 22)
    end
    fontDropdown:SetPoint("LEFT", fontLabel, "RIGHT", 10, 0)
    fontDropdown:SetWidth(150)
    
    local fonts = {
        { name = "Friz Quadrata", path = "Fonts\\FRIZQT__.TTF" },
        { name = "Arial Narrow", path = "Fonts\\ARIALN.TTF" },
        { name = "Morpheus", path = "Fonts\\MORPHEUS.TTF" },
        { name = "Skurri", path = "Fonts\\skurri.ttf" },
    }
    
    local function UpdateFontDropdownText()
        for _, f in ipairs(fonts) do
            if f.path == LFGTimerDB.font then
                if fontDropdown.SetDefaultText then
                    fontDropdown:SetDefaultText(f.name)
                else
                    fontDropdown:SetText(f.name)
                end
                return
            end
        end
    end
    
    local function FontMenuGenerator(owner, rootDescription)
        for _, f in ipairs(fonts) do
            rootDescription:CreateButton(f.name, function()
                LFGTimerDB.font = f.path
                ApplySettings()
                UpdateFontDropdownText()
            end)
        end
    end
    
    if fontDropdown.SetupMenu then
        fontDropdown:SetupMenu(FontMenuGenerator)
    else
        -- Simple fallback if SetupMenu doesn't exist
        fontDropdown:SetScript("OnClick", function()
            local currentIdx = 1
            for i, f in ipairs(fonts) do if f.path == LFGTimerDB.font then currentIdx = i break end end
            local nextIdx = (currentIdx % #fonts) + 1
            LFGTimerDB.font = fonts[nextIdx].path
            ApplySettings()
            UpdateFontDropdownText()
        end)
    end
    UpdateFontDropdownText()
    
    local colorLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    colorLabel:SetPoint("TOPLEFT", fontLabel, "BOTTOMLEFT", 0, -20)
    colorLabel:SetText("Timer Color:")
    
    local colorBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    colorBtn:SetSize(150, 22)
    colorBtn:SetPoint("LEFT", colorLabel, "RIGHT", 10, 0)
    colorBtn:SetText("Change Color")
    
    local colorTexture = colorBtn:CreateTexture(nil, "OVERLAY")
    colorTexture:SetSize(20, 20)
    colorTexture:SetPoint("LEFT", colorBtn, "RIGHT", 10, 0)
    colorTexture:SetColorTexture(LFGTimerDB.color.r, LFGTimerDB.color.g, LFGTimerDB.color.b, LFGTimerDB.color.a)
    
    colorBtn:SetScript("OnClick", function()
        local origR, origG, origB, origA = LFGTimerDB.color.r, LFGTimerDB.color.g, LFGTimerDB.color.b, LFGTimerDB.color.a
        local info = {
            r = origR, g = origG, b = origB, opacity = origA, hasOpacity = true,
            swatchFunc = function()
                local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                local na = ColorPickerFrame.GetColorAlpha and ColorPickerFrame:GetColorAlpha() or OpacitySliderFrame and OpacitySliderFrame:GetValue() or 1
                LFGTimerDB.color = { r = nr, g = ng, b = nb, a = na }
                colorTexture:SetColorTexture(nr, ng, nb, na)
                ApplySettings()
            end,
            opacityFunc = function()
                local nr, ng, nb = ColorPickerFrame:GetColorRGB()
                local na = ColorPickerFrame.GetColorAlpha and ColorPickerFrame:GetColorAlpha() or OpacitySliderFrame and OpacitySliderFrame:GetValue() or 1
                LFGTimerDB.color = { r = nr, g = ng, b = nb, a = na }
                colorTexture:SetColorTexture(nr, ng, nb, na)
                ApplySettings()
            end,
            cancelFunc = function()
                LFGTimerDB.color = { r = origR, g = origG, b = origB, a = origA }
                colorTexture:SetColorTexture(origR, origG, origB, origA)
                ApplySettings()
            end,
        }
        if ColorPickerFrame.SetupColorPickerAndShow then
            ColorPickerFrame:SetupColorPickerAndShow(info)
        else
            ColorPickerFrame.func = info.swatchFunc
            ColorPickerFrame.opacityFunc = info.opacityFunc
            ColorPickerFrame.cancelFunc = info.cancelFunc
            ColorPickerFrame:SetColorRGB(origR, origG, origB)
            ColorPickerFrame.hasOpacity = true
            ColorPickerFrame.opacity = origA
            ColorPickerFrame:Show()
        end
    end)
    
    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
        LFGTimerOptionsPanel.category = category
    else
        InterfaceOptions_AddCategory(panel)
    end
end

SLASH_LFGTIMER1 = "/lfgtimer"
SlashCmdList["LFGTIMER"] = function(msg)
    if Settings and Settings.OpenToCategory and LFGTimerOptionsPanel and LFGTimerOptionsPanel.category then
        Settings.OpenToCategory(LFGTimerOptionsPanel.category.ID)
    elseif InterfaceOptionsFrame_OpenToCategory then
        InterfaceOptionsFrame_OpenToCategory("LFGTimer")
        InterfaceOptionsFrame_OpenToCategory("LFGTimer")
    else
        print("|cFFFF0000[LFGTimer]|r Unable to open options.")
    end
end
