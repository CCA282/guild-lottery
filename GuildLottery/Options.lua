local addonName, addon = ...

function addon:CreateOptionsPanel()
    if self.OptionsPanel then
        return
    end

    local panel = CreateFrame("Frame", "GuildLotteryOptionsPanel")
    panel.name = "Guild Lottery"

    local heading = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 16, -16)
    heading:SetText("Guild Lottery")

    local description = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    description:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -8)
    description:SetText("Configure the Guild Lottery minimap button.")

    local checkbox = CreateFrame("CheckButton", "GuildLotteryMinimapCheckbox", panel, "InterfaceOptionsCheckButtonTemplate")
    checkbox:SetPoint("TOPLEFT", description, "BOTTOMLEFT", -2, -16)
    checkbox.Text:SetText("Show minimap button")
    checkbox:SetScript("OnClick", function(self)
        addon.db.minimap.hide = not self:GetChecked()
        addon:UpdateMinimapButton()
    end)

    panel:SetScript("OnShow", function()
        checkbox:SetChecked(not addon.db.minimap.hide)
    end)

    self.OptionsPanel = panel

    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
        self.SettingsCategory = category
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end
