local addonName, addon = ...

local BUTTON_SIZE = 34
local OUTER_GAP = 7
local MEDALLION_TEXTURE = "Interface\\AddOns\\GuildLottery\\Textures\\minimap-medallion.png"

local function GetButtonRadius()
    return (Minimap:GetWidth() / 2) + (BUTTON_SIZE / 2) + OUTER_GAP
end

local function UpdateButtonPosition(button)
    local angle = math.rad(addon.db.minimap.angle or 135)
    local radius = GetButtonRadius()
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

function addon:UpdateMinimapButton()
    if not self.MinimapButton then return end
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

    -- UIParent avoids the minimap's circular clipping mask.
    local button = CreateFrame("Button", "GuildLotteryMinimapButton", UIParent)
    button:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    button:SetFrameStrata("HIGH")
    button:SetFrameLevel((Minimap:GetFrameLevel() or 0) + 10)
    button:EnableMouse(true)
    button:RegisterForDrag("LeftButton")
    button:RegisterForClicks("LeftButtonUp")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(button)
    icon:SetTexture(MEDALLION_TEXTURE)

    button:SetScript("OnClick", function() addon:ToggleMainWindow() end)
    button:SetScript("OnDragStart", function(self) self:LockHighlight() end)
    button:SetScript("OnDragStop", function(self)
        self:UnlockHighlight()
        local centerX, centerY = Minimap:GetCenter()
        local cursorX, cursorY = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        cursorX, cursorY = cursorX / scale, cursorY / scale
        addon.db.minimap.angle = math.deg(math.atan2(cursorY - centerY, cursorX - centerX))
        UpdateButtonPosition(self)
    end)

    self.MinimapButton = button
    self:UpdateMinimapButton()
end
