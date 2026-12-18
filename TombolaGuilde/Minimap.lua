local ADDON, TG = ...

local btn
local atan2 = math.atan2 or math.atan

local function UpdatePosition()
  if not btn then return end
  local angle = math.rad(TombolaGuildeDB.options.minimap.angle or 215)
  local r = (Minimap:GetWidth() / 2) + 5
  btn:ClearAllPoints()
  btn:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * r, math.sin(angle) * r)
end

local function OnDragUpdate()
  local mx, my = Minimap:GetCenter()
  local scale = Minimap:GetEffectiveScale()
  local cx, cy = GetCursorPosition()
  cx, cy = cx / scale, cy / scale
  TombolaGuildeDB.options.minimap.angle = math.deg(atan2(cy - my, cx - mx))
  UpdatePosition()
end

function TG:ApplyMinimapVisibility()
  if not btn then return end
  if TombolaGuildeDB.options.minimap.hide then btn:Hide() else btn:Show() end
end

function TG:OnLoginMinimap()
  btn = CreateFrame("Button", "TombolaGuildeMinimapButton", Minimap)
  btn:SetSize(32, 32)
  btn:SetFrameStrata("MEDIUM")
  btn:SetFrameLevel(8)
  btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  btn:RegisterForDrag("LeftButton")
  local icon = btn:CreateTexture(nil, "ARTWORK")
  icon:SetAllPoints()
  TG.SetTex(icon, "medaillon_minimap")
  local hl = btn:CreateTexture(nil, "HIGHLIGHT")
  hl:SetAllPoints()
  hl:SetColorTexture(1, 1, 1, 0.18)
  btn:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", OnDragUpdate) end)
  btn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  btn:SetScript("OnClick", function(_, button)
    if button == "RightButton" then TG:OpenOptions() else TG.UI.Toggle() end
  end)
  btn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Tombola de Guilde", 1, 0.82, 0.45)
    GameTooltip:AddLine("Clic gauche : ouvrir / fermer", 1, 1, 1)
    GameTooltip:AddLine("Clic droit : options", 1, 1, 1)
    GameTooltip:AddLine("Glisser : déplacer le bouton", 0.7, 0.7, 0.7)
    local t = TG:Current()
    if t then GameTooltip:AddLine("En cours : " .. t.name, 0.5, 1, 0.5) end
    GameTooltip:Show()
  end)
  btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
  UpdatePosition()
  TG:ApplyMinimapVisibility()
  TG:BuildOptions()
end

---------------------------------------------------------------------------
-- Options (Échap > Options > AddOns > Tombola de Guilde)
---------------------------------------------------------------------------
function TG:BuildOptions()
  local panel = CreateFrame("Frame")
  panel.name = "Tombola de Guilde"

  local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Tombola de Guilde")

  local function check(text, y, get, set)
    local c = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    c:SetPoint("TOPLEFT", 16, y)
    local l = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    l:SetPoint("LEFT", c, "RIGHT", 4, 0)
    l:SetText(text)
    c:SetScript("OnShow", function(s) s:SetChecked(get()) end)
    c:SetScript("OnClick", function(s) set(s:GetChecked() and true or false) end)
    return c
  end

  check("Afficher le bouton autour de la minicarte", -56,
    function() return not TombolaGuildeDB.options.minimap.hide end,
    function(on) TombolaGuildeDB.options.minimap.hide = not on; TG:ApplyMinimapVisibility() end)

  check("Annoncer l'ouverture, la fermeture et le gagnant dans le canal de guilde", -88,
    function() return TombolaGuildeDB.options.announce end,
    function(on) TombolaGuildeDB.options.announce = on end)

  -- rang maximal autorisé à administrer
  local rl = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  rl:SetPoint("TOPLEFT", 20, -132)
  local function refreshRank()
    local r = TombolaGuildeDB.options.officerRank
    local name = (GuildControlGetRankName and GuildControlGetRankName(r + 1)) or ""
    rl:SetText("Rang de guilde maximal pouvant administrer : " .. r .. (name ~= "" and (" (" .. name .. ")") or "") .. "  — 0 = maître de guilde")
  end
  local minus = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  minus:SetSize(28, 24); minus:SetText("-"); minus:SetPoint("TOPLEFT", 20, -154)
  minus:SetScript("OnClick", function()
    local o = TombolaGuildeDB.options
    o.officerRank = math.max(0, (o.officerRank or 1) - 1); refreshRank(); TG:RefreshUI()
  end)
  local plus = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  plus:SetSize(28, 24); plus:SetText("+"); plus:SetPoint("LEFT", minus, "RIGHT", 6, 0)
  plus:SetScript("OnClick", function()
    local o = TombolaGuildeDB.options
    o.officerRank = math.min(9, (o.officerRank or 1) + 1); refreshRank(); TG:RefreshUI()
  end)
  panel:SetScript("OnShow", refreshRank)
  refreshRank()

  local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  hint:SetPoint("TOPLEFT", 20, -196)
  hint:SetWidth(520)
  hint:SetJustifyH("LEFT")
  hint:SetText("Commandes : /tombola (ouvrir), /tombola options, /tombola test (mode simulation), /tombola test reset.")

  if Settings and Settings.RegisterCanvasLayoutCategory then
    local cat = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(cat)
    TG.settingsCategory = cat
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
    TG.settingsPanel = panel
  end
end

function TG:OpenOptions()
  if Settings and Settings.OpenToCategory and TG.settingsCategory then
    local id = TG.settingsCategory.GetID and TG.settingsCategory:GetID() or TG.settingsCategory.ID
    Settings.OpenToCategory(id)
  elseif InterfaceOptionsFrame_OpenToCategory and TG.settingsPanel then
    InterfaceOptionsFrame_OpenToCategory(TG.settingsPanel)
    InterfaceOptionsFrame_OpenToCategory(TG.settingsPanel)
  else
    TG:Msg("Ouvrez les options du jeu, onglet AddOns > Tombola de Guilde.")
  end
end
