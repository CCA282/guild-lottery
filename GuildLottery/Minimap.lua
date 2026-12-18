local addonName, addon = ...

local BUTTON_SIZE = 32
local OUTER_GAP = 12
local MEDALLION_TEXTURE = "Interface\\AddOns\\GuildLottery\\Textures\\minimap-medallion.png"

local function GetButtonRadius()
    return (Minimap:GetWidth() / 2) + (BUTTON_SIZE / 2) + OUTER_GAP
end

local function UpdateButtonPosition(button)
    local angle = math.rad(addon.db.minimap.angle or 220)
    local radius = GetButtonRadius()
    local x = math.cos(angle) * radius
    local y = math.sin(angle) * radius

    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

function addon:UpdateMinimapButton()
    if not self.MinimapButton then
        return
    end

    if self.db.minimap.hide then
        self.MinimapButton:Hide()
    else
        self.MinimapButton:Show()
        UpdateButtonPosition(self.MinimapButton)
    end
end

function addon:CreateMinimapButton()
    if self.MinimapButton then
        self:UpdateMinimapButton()
        return
    end

    -- Parent to UIParent, not Minimap: the map's circular mask must not clip the button.
    local button = CreateFrame("Button", "GuildLotteryMinimapButton", UIParent)
    button:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    button:SetFrameStrata("HIGH")
    button:SetFrameLevel((Minimap:GetFrameLevel() or 0) + 10)
    button:SetMovable(true)
    button:EnableMouse(true)
    button:RegisterForDrag("LeftButton")
    button:RegisterForClicks("LeftButtonUp")
    button:SetNormalTexture(MEDALLION_TEXTURE)

    button:SetScript("OnClick", function()
        addon:ToggleMainWindow()
    end)

    button:SetScript("OnDragStart", function(self)
        self:LockHighlight()
    end)

    button:SetScript("OnDragStop", function(self)
        self:UnlockHighlight()

        local centerX, centerY = Minimap:GetCenter()
        local cursorX, cursorY = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        cursorX, cursorY = cursorX / scale, cursorY / scale

        local dx = cursorX - centerX
        local dy = cursorY - centerY
        addon.db.minimap.angle = math.deg(math.atan2(dy, dx))
        UpdateButtonPosition(self)
    end)

    self.MinimapButton = button
    self:UpdateMinimapButton()
end
