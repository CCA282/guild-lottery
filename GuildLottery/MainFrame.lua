local addonName, addon = ...

local FRAME_TEXTURE = "Interface\\AddOns\\GuildLottery\\Textures\\dark-panel-frame.jpg"
local PARCHMENT_TEXTURE = "Interface\\AddOns\\GuildLottery\\Textures\\paper-background.jpg"
local TITLE_TEXTURE = "Interface\\AddOns\\GuildLottery\\Textures\\title-banner.png"
local MEDALLION_TEXTURE = "Interface\\AddOns\\GuildLottery\\Textures\\minimap-medallion.png"

local TAB_DEFINITIONS = {
    { id = "lottery", label = "Lottery" },
    { id = "administration", label = "Administration" },
    { id = "history", label = "History" },
}

function addon:CreateMainFrame()
    if self.MainFrame then
        return
    end

    -- The frame dimensions and element anchors follow the supplied UI reference.
    local frame = CreateFrame("Frame", "GuildLotteryMainFrame", UIParent)
    frame:SetSize(900, 610)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetFrameLevel(20)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:Hide()

    local frameBackground = frame:CreateTexture(nil, "BACKGROUND")
    frameBackground:SetAllPoints(frame)
    frameBackground:SetTexture(FRAME_TEXTURE)

    local parchment = frame:CreateTexture(nil, "ARTWORK")
    parchment:SetPoint("TOPLEFT", frame, "TOPLEFT", 25, -60)
    parchment:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -125, 22)
    parchment:SetTexture(PARCHMENT_TEXTURE)

    local titleBanner = frame:CreateTexture(nil, "OVERLAY")
    titleBanner:SetSize(480, 68)
    titleBanner:SetPoint("TOP", frame, "TOP", 0, -4)
    titleBanner:SetTexture(TITLE_TEXTURE)

    local diceIcon = frame:CreateTexture(nil, "OVERLAY")
    diceIcon:SetSize(42, 42)
    diceIcon:SetPoint("TOPLEFT", frame, "TOPLEFT", 28, -18)
    diceIcon:SetTexture(MEDALLION_TEXTURE)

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
        tab:SetSize(112, 34)
        tab:SetPoint("TOPLEFT", frame, "TOPRIGHT", -3, -108 - ((index - 1) * 48))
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
