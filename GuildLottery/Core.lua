local addonName, addon = ...

GuildLottery = addon

local defaults = {
    minimap = {
        hide = false,
        angle = 135,
    },
}

local function CopyDefaults(source, target)
    for key, value in pairs(source) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then
                target[key] = {}
            end
            CopyDefaults(value, target[key])
        elseif target[key] == nil then
            target[key] = value
        end
    end
end

function addon:ToggleMainWindow()
    if not self.MainFrame then
        return
    end

    if self.MainFrame:IsShown() then
        self.MainFrame:Hide()
    else
        self.MainFrame:Show()
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(_, event, loadedAddon)
    if event ~= "ADDON_LOADED" or loadedAddon ~= addonName then
        return
    end

    GuildLotteryDB = GuildLotteryDB or {}
    CopyDefaults(defaults, GuildLotteryDB)
    -- Move installations that still have the original default angle to the corrected upper-left position.
    if GuildLotteryDB.minimap.angle == 220 then
        GuildLotteryDB.minimap.angle = 135
    end
    addon.db = GuildLotteryDB

    addon:CreateMainFrame()
    addon:CreateMinimapButton()
    addon:CreateOptionsPanel()

    SLASH_GUILDLOTTERY1 = "/guildlottery"
    SlashCmdList.GUILDLOTTERY = function()
        addon:ToggleMainWindow()
    end
end)
