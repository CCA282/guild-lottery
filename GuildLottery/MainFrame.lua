local addonName, addon = ...

local TAB_DEFINITIONS = {
    { id = "lottery", label = "Lottery" },
    { id = "administration", label = "Administration" },
    { id = "history", label = "History" },
}

function addon:CreateMainFrame()
    if self.MainFrame then
        return
    end

    local frame = CreateFrame("Frame", "GuildLotteryMainFrame", UIParent, "BackdropTemplate")
    frame:SetSize(760, 520)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:Hide()

    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true,
        tileSize = 32,
        edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })

    local parchment = frame:CreateTexture(nil, "ARTWORK")
    parchment:SetPoint("TOPLEFT", 22, -54)
    parchment:SetPoint("BOTTOMRIGHT", -112, 22)
    parchment:SetTexture("Interface\\AddOns\\GuildLottery\\Textures\\paper-background.jpg")
    parchment:SetTexCoord(0.02, 0.98, 0.02, 0.98)

    local titleBanner = frame:CreateTexture(nil, "OVERLAY")
    titleBanner:SetSize(430, 64)
    titleBanner:SetPoint("TOP", frame, "TOP", 0, -4)
    titleBanner:SetTexture("Interface\\AddOns\\GuildLottery\\Textures\\title-banner.png")

    local diceIcon = frame:CreateTexture(nil, "OVERLAY")
    diceIcon:SetSize(38, 38)
    diceIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", 27, -18)
    diceIcon:SetTexture("Interface\\Icons\\INV_Misc_Dice_02")

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("CENTER", titleBanner, "CENTER", 0, 1)
    title:SetText("Guild Lottery")

    local closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -5, -5)
    closeButton:SetScript("OnClick", function()
        frame:Hide()
    end)

    frame.Tabs = {}
    for index, definition in ipairs(TAB_DEFINITIONS) do
        local tab = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        tab:SetSize(100, 34)
        tab:SetPoint("TOPLEFT", frame, "TOPRIGHT", -7, -92 - ((index - 1) * 40))
        tab:SetText(definition.label)
        tab:SetScript("OnClick", function()
            self:SelectTab(definition.id)
        end)
        frame.Tabs[definition.id] = tab
    end

    -- The page area is intentionally empty in this UI-only iteration.
    self.MainFrame = frame
    self:SelectTab("lottery")
end

function addon:SelectTab(tabId)
    if not self.MainFrame then
        return
    end

    self.SelectedTab = tabId
    for id, tab in pairs(self.MainFrame.Tabs) do
        if id == tabId then
            tab:Disable()
        else
            tab:Enable()
        end
    end
end
