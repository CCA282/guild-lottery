local addonName, addon = ...

local TEXTURES = "Interface\\AddOns\\GuildLottery\\Textures\\"
local FRAME_TEXTURE = TEXTURES .. "dark-frame-background.jpg"
local PARCHMENT_TEXTURE = TEXTURES .. "parchment-background.jpg"
local TITLE_TEXTURE = TEXTURES .. "title-banner.png"
local MEDALLION_TEXTURE = TEXTURES .. "minimap-medallion.png"
local TAB_INACTIVE_TEXTURE = TEXTURES .. "dark-bar.jpg"
local TAB_ACTIVE_TEXTURE = TEXTURES .. "light-bar.jpg"

local TAB_DEFINITIONS = {
    { id = "lottery", label = "Lottery" },
    { id = "administration", label = "Administration" },
    { id = "history", label = "History" },
}

-- Build a nine-slice so the decorative corners and border thickness stay intact
-- when the artwork is fitted to the window's aspect ratio.
local function CreateNineSlice(parent, texturePath, layer, width, height, borderX, borderY, sourceBorderX, sourceBorderY)
    local slices = {}
    local function add(name, u1, v1, u2, v2, point1, rel1, relPoint1, x1, y1, point2, rel2, relPoint2, x2, y2, fixedWidth, fixedHeight)
        local texture = parent:CreateTexture(nil, layer)
        texture:SetTexture(texturePath)
        texture:SetTexCoord(u1, u2, v1, v2)
        texture:SetPoint(point1, rel1, relPoint1, x1, y1)
        if point2 then
            texture:SetPoint(point2, rel2, relPoint2, x2, y2)
        end
        if fixedWidth then texture:SetWidth(fixedWidth) end
        if fixedHeight then texture:SetHeight(fixedHeight) end
        slices[name] = texture
    end

    local u, v = sourceBorderX, sourceBorderY
    local bx, by = borderX, borderY

    add("topLeft", 0, 0, u, v, "TOPLEFT", parent, "TOPLEFT", 0, 0, nil, nil, nil, nil, nil, bx, by)
    add("top", u, 0, 1-u, v, "TOPLEFT", parent, "TOPLEFT", bx, 0, "TOPRIGHT", parent, "TOPRIGHT", -bx, 0, nil, by)
    add("topRight", 1-u, 0, 1, v, "TOPRIGHT", parent, "TOPRIGHT", 0, 0, nil, nil, nil, nil, nil, bx, by)

    add("left", 0, v, u, 1-v, "TOPLEFT", parent, "TOPLEFT", 0, -by, "BOTTOMLEFT", parent, "BOTTOMLEFT", 0, by, bx, nil)
    add("center", u, v, 1-u, 1-v, "TOPLEFT", parent, "TOPLEFT", bx, -by, "BOTTOMRIGHT", parent, "BOTTOMRIGHT", -bx, by)
    add("right", 1-u, v, 1, 1-v, "TOPRIGHT", parent, "TOPRIGHT", 0, -by, "BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, by, bx, nil)

    add("bottomLeft", 0, 1-v, u, 1, "BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0, nil, nil, nil, nil, nil, bx, by)
    add("bottom", u, 1-v, 1-u, 1, "BOTTOMLEFT", parent, "BOTTOMLEFT", bx, 0, "BOTTOMRIGHT", parent, "BOTTOMRIGHT", -bx, 0, nil, by)
    add("bottomRight", 1-u, 1-v, 1, 1, "BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0, nil, nil, nil, nil, nil, bx, by)

    return slices
end

function addon:CreateMainFrame()
    if self.MainFrame then return end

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

    frame.FrameArtwork = CreateNineSlice(frame, FRAME_TEXTURE, "BACKGROUND", 900, 610, 22, 22, 0.055, 0.14)

    local parchment = CreateFrame("Frame", nil, frame)
    parchment:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -58)
    parchment:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -120, 20)
    parchment.Artwork = CreateNineSlice(parchment, PARCHMENT_TEXTURE, "ARTWORK", 760, 532, 38, 38, 0.075, 0.075)

    local titleBanner = frame:CreateTexture(nil, "OVERLAY")
    titleBanner:SetSize(480, 120)
    titleBanner:SetPoint("TOP", frame, "TOP", 0, 3)
    titleBanner:SetTexture(TITLE_TEXTURE)

    local medallion = frame:CreateTexture(nil, "OVERLAY")
    medallion:SetSize(48, 48)
    medallion:SetPoint("TOPLEFT", frame, "TOPLEFT", 22, -13)
    medallion:SetTexture(MEDALLION_TEXTURE)

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("CENTER", titleBanner, "CENTER", 0, 1)
    title:SetText("Guild Lottery")

    local closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeButton:SetSize(32, 32)
    closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
    closeButton:SetScript("OnClick", function() frame:Hide() end)

    frame.Tabs = {}
    for index, definition in ipairs(TAB_DEFINITIONS) do
        local tab = CreateFrame("Button", nil, frame)
        tab:SetSize(116, 40)
        tab:SetPoint("TOPLEFT", frame, "TOPRIGHT", -2, -108 - ((index - 1) * 48))

        local background = tab:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints(tab)
        background:SetTexture(TAB_INACTIVE_TEXTURE)
        tab.Background = background

        local label = tab:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("CENTER", tab, "CENTER", 0, 0)
        label:SetText(definition.label)
        tab.Label = label

        tab:SetScript("OnClick", function() self:SelectTab(definition.id) end)
        frame.Tabs[definition.id] = tab
    end

    -- The page content is deliberately empty in this visual-only version.
    self.MainFrame = frame
    self:SelectTab("lottery")
end

function addon:SelectTab(tabId)
    if not self.MainFrame then return end
    self.SelectedTab = tabId

    for id, tab in pairs(self.MainFrame.Tabs) do
        if id == tabId then
            tab.Background:SetTexture(TAB_ACTIVE_TEXTURE)
            tab.Label:SetTextColor(1, 0.82, 0.15)
        else
            tab.Background:SetTexture(TAB_INACTIVE_TEXTURE)
            tab.Label:SetTextColor(0.82, 0.82, 0.82)
        end
    end
end
