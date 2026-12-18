local ADDON, TG = ...
local UI = TG.UI
local floor = math.floor

local GOLD = { 1, 0.82, 0.45 }
local DARKTXT = { 0.12, 0.07, 0.03 }

---------------------------------------------------------------------------
-- Widgets de base
---------------------------------------------------------------------------
local function FS(parent, text, font, color)
  local f = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
  f:SetText(text or "")
  f:SetJustifyH("LEFT")
  if color then f:SetTextColor(color[1], color[2], color[3]) end
  return f
end

local function Border(f, r, g, b, a)
  local function line(p1, p2, w, h)
    local t = f:CreateTexture(nil, "BORDER")
    t:SetColorTexture(r, g, b, a or 1)
    t:SetPoint(p1); t:SetPoint(p2)
    if w then t:SetWidth(w) end
    if h then t:SetHeight(h) end
  end
  line("TOPLEFT", "TOPRIGHT", nil, 1)
  line("BOTTOMLEFT", "BOTTOMRIGHT", nil, 1)
  line("TOPLEFT", "BOTTOMLEFT", 1, nil)
  line("TOPRIGHT", "BOTTOMRIGHT", 1, nil)
end

local function Panel(parent, w, h, light)
  local p = CreateFrame("Frame", nil, parent)
  p:SetSize(w, h)
  local bg = p:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  if light then
    TG.SetTex(bg, "fond_parchemin_clair")
    Border(p, 0.45, 0.32, 0.16, 0.9)
  else
    bg:SetColorTexture(0.07, 0.045, 0.025, 0.75)
    Border(p, 0.55, 0.42, 0.2, 0.8)
  end
  return p
end

local THREE = {
  red = { tex = "bouton_rouge", l = 32, r = 28, h = 50 },
  draw = { tex = "bouton_tirage", l = 20, r = 24, h = 49 },
}
local SINGLE = { etape_creer_ok = true, etape_actif = true, etape_fermer = true, etape_verrouille = true,
  bouton_valider = true, onglet_actif = true, onglet_inactif = true }

function UI.Button(parent, w, h, kind, text)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w, h)
  b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  b.text:SetPoint("CENTER", 0, 0)
  b.text:SetText(text or "")
  b.pieces = {}
  b.hl = b:CreateTexture(nil, "HIGHLIGHT")
  b.hl:SetAllPoints()
  b.hl:SetColorTexture(1, 1, 1, 0.12)

  local function piece(i)
    if not b.pieces[i] then b.pieces[i] = b:CreateTexture(nil, "BACKGROUND") end
    local t = b.pieces[i]
    t:ClearAllPoints(); t:Show()
    return t
  end

  function b:SetKind(k)
    self.kind = k
    for _, t in ipairs(self.pieces) do t:Hide() end
    local th = THREE[k]
    if th then
      local s = h / th.h
      local L, M, R = piece(1), piece(2), piece(3)
      TG.SetTex(L, th.tex .. "_gauche"); TG.SetTex(M, th.tex .. "_milieu"); TG.SetTex(R, th.tex .. "_droite")
      L:SetPoint("TOPLEFT"); L:SetPoint("BOTTOMLEFT"); L:SetWidth(th.l * s)
      R:SetPoint("TOPRIGHT"); R:SetPoint("BOTTOMRIGHT"); R:SetWidth(th.r * s)
      M:SetPoint("TOPLEFT", L, "TOPRIGHT"); M:SetPoint("BOTTOMRIGHT", R, "BOTTOMLEFT")
    elseif SINGLE[k] then
      local t = piece(1)
      TG.SetTex(t, k)
      t:SetAllPoints()
    end
    self:SetActive(self.active ~= false)
  end

  function b:SetLabel(txt) self.text:SetText(txt) end

  function b:SetActive(on)
    self.active = on and true or false
    if on then self:Enable() else self:Disable() end
    for _, t in ipairs(self.pieces) do
      if t.SetDesaturated then t:SetDesaturated(not on) end
      t:SetVertexColor(on and 1 or 0.6, on and 1 or 0.6, on and 1 or 0.6)
    end
    if on then self.text:SetTextColor(1, 0.82, 0.45) else self.text:SetTextColor(0.6, 0.6, 0.6) end
  end

  function b:SetTip(tip)
    self.tip = tip
    self:SetScript("OnEnter", function(s)
      if s.tip and s.tip ~= "" then
        GameTooltip:SetOwner(s, "ANCHOR_TOP")
        GameTooltip:SetText(s.tip, 1, 1, 1, 1, true)
        GameTooltip:Show()
      end
    end)
    self:SetScript("OnLeave", function() GameTooltip:Hide() end)
  end

  b:SetKind(kind)
  return b
end

local function Edit(parent, w, h, multi)
  local e = CreateFrame("EditBox", nil, parent)
  e:SetSize(w, h)
  e:SetAutoFocus(false)
  e:SetFontObject(ChatFontNormal)
  e:SetTextInsets(6, 6, 4, 4)
  local bg = e:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0, 0, 0, 0.55)
  Border(e, 0.55, 0.42, 0.2, 0.8)
  e:SetScript("OnEscapePressed", e.ClearFocus)
  if multi then
    e:SetMultiLine(true)
    e:SetMaxLetters(250)
    e:SetTextInsets(6, 6, 6, 6)
  else
    e:SetScript("OnEnterPressed", e.ClearFocus)
  end
  return e
end

local function Scroll(parent, w, h)
  local sf = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
  sf:SetSize(w, h)
  local c = CreateFrame("Frame", nil, sf)
  c:SetSize(w, 10)
  sf:SetScrollChild(c)
  return sf, c
end

local function CheckBox(parent, text)
  local c = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  c:SetSize(24, 24)
  c.label = FS(c, text, "GameFontHighlight", DARKTXT)
  c.label:SetPoint("LEFT", c, "RIGHT", 2, 0)
  return c
end

StaticPopupDialogs["TOMBOLA_CONFIRM"] = {
  text = "%s", button1 = YES, button2 = NO,
  OnAccept = function(self, data) if type(data) == "function" then data() end end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}
function UI.Confirm(text, fn)
  StaticPopup_Show("TOMBOLA_CONFIRM", text, nil, fn)
end

local STATE_LABEL = { created = "Créée", open = "Ouvert", closed = "Fermé", drawn = "Tirage effectué", cancelled = "Annulée" }

---------------------------------------------------------------------------
-- Fenêtre principale
---------------------------------------------------------------------------
local frame, content
local views = {}
local tabs = {}
local active = "participant"

local function BuildFrame()
  frame = CreateFrame("Frame", "TombolaGuildeFrame", UIParent)
  frame:SetSize(630, 650)
  frame:SetPoint("CENTER")
  frame:SetFrameStrata("DIALOG")
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:SetClampedToScreen(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:Hide()
  tinsert(UISpecialFrames, "TombolaGuildeFrame")

  -- fond de parchemin teinté
  local bg = frame:CreateTexture(nil, "BACKGROUND")
  bg:SetPoint("TOPLEFT", 8, -26); bg:SetPoint("BOTTOMRIGHT", -8, 10)
  TG.SetTex(bg, "fond_parchemin_clair")
  bg:SetVertexColor(0.42, 0.3, 0.18)

  -- cadre
  local top = frame:CreateTexture(nil, "ARTWORK")
  top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetHeight(30)
  TG.SetTex(top, "cadre_barre_titre")
  local bot = frame:CreateTexture(nil, "ARTWORK")
  bot:SetPoint("BOTTOMLEFT", 40, 0); bot:SetPoint("BOTTOMRIGHT", -40, 0); bot:SetHeight(15)
  TG.SetTex(bot, "cadre_bord_bas")
  local left = frame:CreateTexture(nil, "ARTWORK")
  left:SetPoint("TOPLEFT", 0, -30); left:SetPoint("BOTTOMLEFT", 0, 40); left:SetWidth(14)
  TG.SetTex(left, "cadre_bord_gauche")
  local right = frame:CreateTexture(nil, "ARTWORK")
  right:SetPoint("TOPRIGHT", 0, -30); right:SetPoint("BOTTOMRIGHT", 0, 40); right:SetWidth(14)
  TG.SetTex(right, "cadre_bord_droit")
  local cl = frame:CreateTexture(nil, "ARTWORK")
  cl:SetPoint("BOTTOMLEFT"); cl:SetSize(64, 37)
  TG.SetTex(cl, "cadre_coin_bas_gauche")
  local cr = frame:CreateTexture(nil, "ARTWORK")
  cr:SetPoint("BOTTOMRIGHT"); cr:SetSize(52, 40)
  TG.SetTex(cr, "cadre_coin_bas_droit")

  -- titre et fermeture
  frame.title = FS(frame, "Tombola de Guilde v" .. TG.VERSION, "GameFontNormal", GOLD)
  frame.title:SetPoint("TOP", 0, -8)
  frame.title:SetJustifyH("CENTER")
  local close = CreateFrame("Button", nil, frame)
  close:SetSize(30, 30)
  close:SetPoint("TOPRIGHT", 2, 2)
  local ct = close:CreateTexture(nil, "ARTWORK"); ct:SetAllPoints(); TG.SetTex(ct, "bouton_fermer")
  local ch = close:CreateTexture(nil, "HIGHLIGHT"); ch:SetAllPoints(); ch:SetColorTexture(1, 1, 1, 0.15)
  close:SetScript("OnClick", function() frame:Hide() end)

  local med = CreateFrame("Frame", nil, frame)
  med:SetSize(84, 84)
  med:SetPoint("TOPLEFT", -26, 26)
  med:SetFrameLevel(frame:GetFrameLevel() + 5)
  local mt = med:CreateTexture(nil, "ARTWORK"); mt:SetAllPoints(); TG.SetTex(mt, "medaillon_minimap")

  -- bannière de titre
  local ban = CreateFrame("Frame", nil, frame)
  ban:SetSize(560, 54)
  ban:SetPoint("TOP", 0, -42)
  local bl = ban:CreateTexture(nil, "ARTWORK"); TG.SetTex(bl, "banniere_gauche")
  bl:SetPoint("TOPLEFT"); bl:SetPoint("BOTTOMLEFT"); bl:SetWidth(88 * 54 / 65)
  local br = ban:CreateTexture(nil, "ARTWORK"); TG.SetTex(br, "banniere_droite")
  br:SetPoint("TOPRIGHT"); br:SetPoint("BOTTOMRIGHT"); br:SetWidth(92 * 54 / 65)
  local bm = ban:CreateTexture(nil, "ARTWORK"); TG.SetTex(bm, "banniere_milieu")
  bm:SetPoint("TOPLEFT", bl, "TOPRIGHT"); bm:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT")
  frame.banner = FS(ban, "", "GameFontNormalHuge", DARKTXT)
  frame.banner:SetPoint("CENTER", 0, 0)
  frame.banner:SetJustifyH("CENTER")

  frame.testBanner = FS(frame, "|cffff4040— MODE TEST : simulation, aucun courrier réel —|r", "GameFontNormal")
  frame.testBanner:SetPoint("TOP", 0, -100)
  frame.testBanner:Hide()

  content = CreateFrame("Frame", nil, frame)
  content:SetPoint("TOPLEFT", 28, -104)
  content:SetPoint("BOTTOMRIGHT", -28, 22)

  -- onglets
  local defs = { { "participant", "Tombola" }, { "admin", "Administrer" }, { "history", "Historique" } }
  local x = 22
  for _, d in ipairs(defs) do
    local tb = UI.Button(frame, 112, 34, "onglet_inactif", d[2])
    tb:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", x, 4)
    tb.key = d[1]
    tb:SetScript("OnClick", function() UI.SetView(d[1]) end)
    tabs[d[1]] = tb
    x = x + 116
  end

  -- panneau du mode test
  local tp = Panel(frame, 190, 214, false)
  tp:SetPoint("TOPLEFT", frame, "TOPRIGHT", 6, -40)
  frame.testPanel = tp
  FS(tp, "Outils du mode test", "GameFontNormal", GOLD):SetPoint("TOPLEFT", 10, -10)
  local acts = {
    { "Membre fictif : achat", function() TG:TestBuy() end },
    { "Remplir (8 joueurs)", function() TG:TestFill() end },
    { "Courriers reçus : valider", function() TG:TestArrive() end },
    { "Courrier tardif", function() TG:TestLate() end },
    { "Quitter le mode test", function() TG:SetTestMode(false) end },
  }
  for i, a in ipairs(acts) do
    local bt = UI.Button(tp, 170, 28, "bouton_valider", a[1])
    bt:SetPoint("TOPLEFT", 10, -10 - i * 34)
    bt:SetScript("OnClick", a[2])
  end
  tp:Hide()
end

---------------------------------------------------------------------------
-- Vue « Tombola » (participant)
---------------------------------------------------------------------------
local function BuildParticipant(parent)
  local v = CreateFrame("Frame", nil, parent)
  v:SetAllPoints()
  v.empty = FS(v, "Aucune tombola en cours.\nRevenez plus tard !", "GameFontHighlightLarge")
  v.empty:SetPoint("CENTER", 0, 20)
  v.empty:SetJustifyH("CENTER")

  local c = CreateFrame("Frame", nil, v)
  c:SetAllPoints()
  v.c = c

  local function row(label, y)
    local l = FS(c, label, "GameFontNormalLarge", GOLD)
    l:SetPoint("TOPLEFT", 10, y)
    local val = FS(c, "", "GameFontHighlightLarge")
    val:SetPoint("TOPLEFT", 240, y)
    return val
  end
  v.name = row("Nom de la tombola :", -4)
  v.price = row("Prix du ticket :", -38)
  v.max = row("Tickets achetables :", -72)
  v.mine = row("Mes tickets achetés :", -106)
  v.mine:SetPoint("TOPLEFT", 240, -106)
  v.icons = {}
  for i = 1, 10 do
    local t = c:CreateTexture(nil, "ARTWORK")
    t:SetSize(30, 30)
    t:SetPoint("TOPLEFT", 240 + (i - 1) * 34, -128)
    v.icons[i] = t
  end
  v.legend = FS(c, "", "GameFontHighlight")
  v.legend:SetPoint("TOPLEFT", 10, -166)
  local pot = FS(c, "Cagnotte actuelle :", "GameFontNormalLarge", GOLD)
  pot:SetPoint("TOPLEFT", 10, -204)
  local pf = CreateFrame("Frame", nil, c)
  pf:SetSize(150, 60)
  pf:SetPoint("TOPLEFT", 232, -188)
  local pt = pf:CreateTexture(nil, "BACKGROUND"); pt:SetAllPoints(); TG.SetTex(pt, "cagnotte_cadre")
  v.pot = FS(pf, "", "GameFontHighlightLarge")
  v.pot:SetPoint("CENTER", 0, 0)
  v.pot:SetJustifyH("CENTER")

  local dp = Panel(c, 560, 140, true)
  dp:SetPoint("TOPLEFT", 4, -258)
  FS(dp, "Description :", "GameFontNormalLarge", DARKTXT):SetPoint("TOPLEFT", 12, -8)
  v.desc = FS(dp, "", "GameFontHighlight", DARKTXT)
  v.desc:SetPoint("TOPLEFT", 12, -34)
  v.desc:SetWidth(530)
  v.desc:SetJustifyV("TOP")
  v.desc:SetWordWrap(true)

  v.buy = UI.Button(c, 270, 44, "red", "Acheter un ticket")
  v.buy:SetPoint("BOTTOM", 0, 34)
  v.buy:SetScript("OnClick", function() TG:BuyTicket() end)
  v.msg = FS(c, "", "GameFontNormal")
  v.msg:SetPoint("BOTTOM", 0, 8)
  v.msg:SetWidth(560)
  v.msg:SetJustifyH("CENTER")

  function v:Update()
    local t = TG:Current()
    self.empty:SetShown(t == nil)
    self.c:SetShown(t ~= nil)
    if not t then return end
    local me = TG:Me()
    local valid, pend = TG:MyTickets(t, me)
    self.name:SetText(t.name)
    self.price:SetText(TG:Money(t.price, 18))
    self.max:SetText(t.max .. " max")
    local txt = string.format("%d validé%s, %d en attente  (%d / %d)", valid, valid > 1 and "s" or "", pend, valid + pend, t.max)
    self.mine:SetText(txt)
    self.mine:SetFont(GameFontHighlight:GetFont(), 13)
    for i = 1, 10 do
      local ic = self.icons[i]
      if i <= t.max and t.max <= 5 then
        ic:Show()
        if i <= valid then TG.SetTex(ic, "ticket_valide"); ic:SetAlpha(1)
        elseif i <= valid + pend then TG.SetTex(ic, "ticket_demande"); ic:SetAlpha(1)
        else TG.SetTex(ic, "ticket_vide"); ic:SetAlpha(0.8) end
        ic:ClearAllPoints()
        ic:SetPoint("TOPLEFT", 240 + (i - 1) * 34, -128)
      else
        ic:Hide()
      end
    end
    self.legend:SetText("Légende :  " .. TG.Icon("ticket_demande", 18) .. " En attente    " .. TG.Icon("ticket_valide", 18) .. " Validé")
    self.pot:SetText(TG:Money(TG:Pot(t), 18))
    self.desc:SetText(t.desc ~= "" and t.desc or "Aucune description.")

    local ok, msg = true, ""
    if t.state == "created" then ok, msg = false, "La tombola n'est pas encore ouverte."
    elseif t.state ~= "open" then ok, msg = false, "Les achats sont fermés."
    elseif me == t.creator then ok, msg = false, "Le créateur ne peut pas participer."
    elseif valid + pend >= t.max then ok, msg = false, "Vous avez atteint la limite de tickets."
    elseif not TG:HasMailbox() then ok, msg = false, TG.NO_MAILBOX
    else msg = "Le courrier sera pré-rempli : vérifiez-le puis cliquez sur « Envoyer »." end
    self.buy:SetActive(ok)
    self.msg:SetText(ok and ("|cffd9c9a0" .. msg .. "|r") or ("|cffff8060" .. msg .. "|r"))
  end
  return v
end

---------------------------------------------------------------------------
-- Vue « Administrer »
---------------------------------------------------------------------------
local function StepModel(t)
  local locked = { "", "etape_verrouille" }
  local function L(label) return { label, "etape_verrouille" } end
  if not t then
    return { { "Créer", "etape_actif", "create" }, L("Ouvrir"), L("Fermer"), L("Tirage au sort"), L("Clôturer") }
  elseif t.state == "created" then
    return { { "Créer", "etape_creer_ok" }, { "Ouvrir", "etape_fermer", "open" }, L("Fermer"), L("Tirage au sort"), L("Clôturer") }
  elseif t.state == "open" then
    return { { "Créer", "etape_creer_ok" }, { "Ouvert", "etape_actif" }, { "Fermer", "etape_fermer", "close" }, L("Tirage au sort"), L("Clôturer") }
  elseif t.state == "closed" then
    return { { "Créer", "etape_creer_ok" }, { "Ouvert", "etape_creer_ok" }, { "Fermé", "etape_creer_ok" }, { "Tirage au sort", "etape_actif" }, L("Clôturer") }
  elseif t.state == "drawn" then
    return { { "Créer", "etape_creer_ok" }, { "Ouvert", "etape_creer_ok" }, { "Fermé", "etape_creer_ok" }, { "Tirage au sort", "etape_creer_ok" }, { "Clôturer", "etape_fermer", "finish" } }
  end
  return { L("Créer"), L("Ouvrir"), L("Fermer"), L("Tirage au sort"), L("Clôturer") }
end

local function BuildAdmin(parent)
  local v = CreateFrame("Frame", nil, parent)
  v:SetAllPoints()
  v.tab = "tickets"

  -- barre d'étapes
  v.steps, v.locks, v.checks = {}, {}, {}
  local x = 0
  for i = 1, 5 do
    local b = UI.Button(v, 100, 34, "etape_verrouille", "")
    b:SetPoint("TOPLEFT", x, 0)
    b.index = i
    b:SetScript("OnClick", function(s) if s.action then UI.StepAction(s.action) end end)
    v.steps[i] = b
    local lock = b:CreateTexture(nil, "OVERLAY"); lock:SetSize(16, 16); lock:SetPoint("BOTTOMRIGHT", -2, 2)
    TG.SetTex(lock, "cadenas"); v.locks[i] = lock
    local ck = b:CreateTexture(nil, "OVERLAY"); ck:SetSize(22, 22); ck:SetPoint("BOTTOMRIGHT", 4, -8)
    TG.SetTex(ck, "coche_verte"); v.checks[i] = ck
    if i < 5 then
      local ar = v:CreateTexture(nil, "ARTWORK"); ar:SetSize(14, 16); ar:SetPoint("LEFT", b, "RIGHT", 2, 0)
      TG.SetTex(ar, "fleche_etape")
    end
    x = x + 116
  end
  v.stateText = FS(v, "", "GameFontNormal", GOLD)
  v.stateText:SetPoint("TOPLEFT", 4, -40)

  -------------------------------------------------- formulaire (création)
  local form = CreateFrame("Frame", nil, v)
  form:SetPoint("TOPLEFT", 0, -62); form:SetPoint("BOTTOMRIGHT")
  v.form = form
  local fp = Panel(form, 570, 250, false)
  fp:SetPoint("TOPLEFT")
  local function lbl(txt, x, y) local l = FS(fp, txt, "GameFontNormal", GOLD); l:SetPoint("TOPLEFT", x, y) end
  lbl("Nom :", 12, -16)
  v.fName = Edit(fp, 450, 24); v.fName:SetPoint("TOPLEFT", 100, -12); v.fName:SetMaxLetters(40)
  lbl("Prix du ticket :", 12, -52)
  v.fPrice = Edit(fp, 70, 24); v.fPrice:SetPoint("TOPLEFT", 100, -48); v.fPrice:SetNumeric(true); v.fPrice:SetMaxLetters(6); v.fPrice:SetText("1")
  FS(fp, TG.Icon("piece_or", 16), "GameFontHighlight"):SetPoint("TOPLEFT", 176, -52)
  lbl("Tickets max :", 300, -52)
  v.fMax = Edit(fp, 60, 24); v.fMax:SetPoint("TOPLEFT", 400, -48); v.fMax:SetNumeric(true); v.fMax:SetMaxLetters(2); v.fMax:SetText("3")
  lbl("Description :", 12, -90)
  v.fDesc = Edit(fp, 450, 130, true); v.fDesc:SetPoint("TOPLEFT", 100, -86)
  v.fDesc:SetScript("OnTextChanged", function() end)
  local hint = FS(form, "Indiquez la date et l'heure du tirage ainsi que les règles dans la description (250 caractères max).", "GameFontNormalSmall")
  hint:SetPoint("TOPLEFT", 6, -258)
  local gp = Panel(form, 570, 90, true)
  gp:SetPoint("TOPLEFT", 0, -280)
  FS(gp, "Gestion des tickets", "GameFontNormalLarge", DARKTXT):SetPoint("TOPLEFT", 12, -8)
  local gt = FS(gp, "La gestion des tickets sera disponible après l'ouverture de la tombola.\nAucun ticket acheté pour le moment.", "GameFontHighlight", DARKTXT)
  gt:SetPoint("TOPLEFT", 12, -34); gt:SetWidth(540)

  -------------------------------------------------- gestion (créée / ouverte / annulée)
  local manage = CreateFrame("Frame", nil, v)
  manage:SetPoint("TOPLEFT", 0, -62); manage:SetPoint("BOTTOMRIGHT")
  v.manage = manage
  local cp = Panel(manage, 570, 112, false)
  cp:SetPoint("TOPLEFT")
  v.cfgTitle = FS(cp, "Configuration de la Tombola", "GameFontNormalLarge", GOLD); v.cfgTitle:SetPoint("TOPLEFT", 12, -8)
  v.cfgName = FS(cp, "", "GameFontHighlight"); v.cfgName:SetPoint("TOPLEFT", 12, -32)
  v.cfgPrice = FS(cp, "", "GameFontHighlight"); v.cfgPrice:SetPoint("TOPLEFT", 12, -50)
  v.cfgDesc = FS(cp, "", "GameFontHighlight"); v.cfgDesc:SetPoint("TOPLEFT", 12, -70); v.cfgDesc:SetWidth(545)
  v.cfgDesc:SetJustifyV("TOP"); v.cfgDesc:SetHeight(36)

  local tp = Panel(manage, 570, 244, true)
  tp:SetPoint("TOPLEFT", 0, -118)
  v.tp = tp
  FS(tp, "Gestion des tickets", "GameFontNormalLarge", DARKTXT):SetPoint("TOPLEFT", 12, -8)
  v.tabTickets = UI.Button(tp, 100, 24, "bouton_valider", "Tickets")
  v.tabTickets:SetPoint("TOPRIGHT", -140, -6)
  v.tabTickets:SetScript("OnClick", function() v.tab = "tickets"; UI.Refresh() end)
  v.tabRefunds = UI.Button(tp, 130, 24, "bouton_valider", "Remboursements")
  v.tabRefunds:SetPoint("TOPRIGHT", -6, -6)
  v.tabRefunds:SetScript("OnClick", function() v.tab = "refunds"; UI.Refresh() end)
  v.sf, v.list = Scroll(tp, 520, 172)
  v.sf:SetPoint("TOPLEFT", 10, -36)
  v.rows = {}
  v.empty = FS(tp, "Aucun ticket pour le moment.", "GameFontHighlight", DARKTXT)
  v.empty:SetPoint("TOP", 0, -100)
  local legend = FS(tp, "Légende :  " .. TG.Icon("ticket_demande", 16) .. " En attente   " .. TG.Icon("ticket_valide", 16) .. " Validé", "GameFontNormalSmall", DARKTXT)
  legend:SetPoint("BOTTOMLEFT", 12, 8)
  v.cancelBtn = UI.Button(tp, 150, 24, "etape_fermer", "Annuler la tombola")
  v.cancelBtn:SetPoint("BOTTOMRIGHT", -8, 6)
  v.cancelBtn:SetScript("OnClick", function()
    UI.Confirm("Annuler la tombola « " .. (TG:Current() and TG:Current().name or "") .. " » ?\nTous les tickets validés devront être remboursés.", function() TG:CancelTombola() end)
  end)
  v.archiveBtn = UI.Button(tp, 150, 24, "etape_creer_ok", "Archiver")
  v.archiveBtn:SetPoint("BOTTOMRIGHT", -8, 6)
  v.archiveBtn:SetScript("OnClick", function() local ok, e = TG:ArchiveCancelled(); if not ok and e then TG:Msg(e) end end)

  -------------------------------------------------- tirage (fermée / tirée)
  local draw = CreateFrame("Frame", nil, v)
  draw:SetPoint("TOPLEFT", 0, -62); draw:SetPoint("BOTTOMRIGHT")
  v.draw = draw
  local sp = Panel(draw, 290, 330, true)
  sp:SetPoint("TOPLEFT")
  FS(sp, "Tickets éligibles (Validés) :", "GameFontNormalLarge", DARKTXT):SetPoint("TOPLEFT", 12, -8)
  v.eSf, v.eList = Scroll(sp, 238, 215)
  v.eSf:SetPoint("TOPLEFT", 12, -34)
  v.eText = FS(v.eList, "", "GameFontHighlight", DARKTXT)
  v.eText:SetPoint("TOPLEFT", 0, 0); v.eText:SetWidth(236); v.eText:SetJustifyV("TOP")
  v.eTotal = FS(sp, "", "GameFontNormal", { 0.1, 0.4, 0.1 }); v.eTotal:SetPoint("BOTTOMLEFT", 12, 52)
  v.eNote = FS(sp, "", "GameFontNormalSmall", { 0.5, 0.1, 0.05 }); v.eNote:SetPoint("BOTTOMLEFT", 12, 12); v.eNote:SetWidth(260)
  v.eNote:SetJustifyV("TOP")

  FS(draw, "Action de tirage au sort :", "GameFontNormalLarge", GOLD):SetPoint("TOPLEFT", 304, -4)
  v.drawBtn = UI.Button(draw, 266, 40, "draw", "Lancer le tirage au sort")
  v.drawBtn:SetPoint("TOPLEFT", 302, -28)
  v.drawBtn:SetScript("OnClick", function()
    local t = TG:Current()
    if not t then return end
    local v1, p1 = TG:Counts(t)
    UI.Confirm(string.format("Lancer le tirage au sort ?\n%d ticket(s) validé(s) participent.%s\nCette action est irréversible.", v1,
      p1 > 0 and ("\n" .. p1 .. " ticket(s) en attente seront exclus.") or ""), function()
      local ok, e = TG:DrawWinner(); if not ok and e then TG:Msg(e) end
    end)
  end)
  v.drawHint = FS(draw, "", "GameFontNormalSmall"); v.drawHint:SetPoint("TOPLEFT", 304, -72); v.drawHint:SetWidth(262)

  local rp = Panel(draw, 266, 118, true)
  rp:SetPoint("TOPLEFT", 302, -100)
  FS(rp, "Résultat du tirage :", "GameFontNormalLarge", DARKTXT):SetPoint("TOPLEFT", 10, -8)
  v.resIcon = rp:CreateTexture(nil, "ARTWORK"); v.resIcon:SetSize(34, 34); v.resIcon:SetPoint("TOPLEFT", 10, -32)
  v.resWinner = FS(rp, "", "GameFontNormal", DARKTXT); v.resWinner:SetPoint("TOPLEFT", 52, -34); v.resWinner:SetWidth(205)
  v.resGain = FS(rp, "", "GameFontHighlight", DARKTXT); v.resGain:SetPoint("TOPLEFT", 10, -74); v.resGain:SetWidth(250)
  v.resBank = FS(rp, "", "GameFontHighlight", DARKTXT); v.resBank:SetPoint("TOPLEFT", 10, -94); v.resBank:SetWidth(250)

  local kp = Panel(draw, 266, 104, false)
  kp:SetPoint("TOPLEFT", 302, -226)
  v.kp = kp
  v.chkGain = CheckBox(kp, "")
  v.chkGain:SetPoint("TOPLEFT", 6, -6)
  v.chkGain.label:SetTextColor(1, 1, 1); v.chkGain.label:SetText("Gain envoyé au gagnant")
  v.chkGain:SetScript("OnClick", function(s)
    local t = TG:Current(); if t then t.gainSent = s:GetChecked() and true or false; TG:Touch(t) end
  end)
  v.btnGain = UI.Button(kp, 110, 22, "bouton_valider", "Préparer courrier")
  v.btnGain:SetPoint("TOPRIGHT", -6, -7)
  v.btnGain:SetScript("OnClick", function() TG:SendGainMail() end)
  v.chkBank = CheckBox(kp, "")
  v.chkBank:SetPoint("TOPLEFT", 6, -36)
  v.chkBank.label:SetTextColor(1, 1, 1); v.chkBank.label:SetText("Part de guilde déposée")
  v.chkBank:SetScript("OnClick", function(s)
    local t = TG:Current(); if t then t.depositDone = s:GetChecked() and true or false; TG:Touch(t) end
  end)
  v.btnBank = UI.Button(kp, 110, 22, "bouton_valider", "Déposer")
  v.btnBank:SetPoint("TOPRIGHT", -6, -37)
  v.btnBank:SetScript("OnClick", function() TG:DepositGuildShare() end)
  v.kpNote = FS(kp, "", "GameFontNormalSmall"); v.kpNote:SetPoint("BOTTOMLEFT", 8, 6); v.kpNote:SetWidth(250)

  v.refundNote = FS(draw, "", "GameFontNormal", { 1, 0.5, 0.35 })
  v.refundNote:SetPoint("TOPLEFT", 302, -336); v.refundNote:SetWidth(266)

  -------------------------------------------------- mise à jour
  local function GetRow(i)
    local r = v.rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, v.list)
    r:SetSize(500, 30)
    r:SetPoint("TOPLEFT", 0, -(i - 1) * 30)
    r.name = FS(r, "", "GameFontNormal", DARKTXT); r.name:SetPoint("LEFT", 4, 0); r.name:SetWidth(100)
    r.info = FS(r, "", "GameFontHighlight", DARKTXT); r.info:SetPoint("LEFT", 106, 0); r.info:SetWidth(180)
    r.b1 = UI.Button(r, 78, 22, "bouton_valider", "Valider"); r.b1:SetPoint("RIGHT", -168, 0)
    r.b2 = UI.Button(r, 76, 22, "bouton_valider", "Refuser"); r.b2:SetPoint("RIGHT", -88, 0)
    r.b3 = UI.Button(r, 82, 22, "bouton_valider", "Annuler"); r.b3:SetPoint("RIGHT", -2, 0)
    local line = r:CreateTexture(nil, "BORDER"); line:SetColorTexture(0.45, 0.32, 0.16, 0.5)
    line:SetPoint("BOTTOMLEFT"); line:SetPoint("BOTTOMRIGHT"); line:SetHeight(1)
    v.rows[i] = r
    return r
  end

  function v:UpdateTickets(t, canManage)
    local names = TG:SortedNames(t)
    local n = 0
    for _, name in ipairs(names) do
      n = n + 1
      local tk = t.tickets[name]
      local r = GetRow(n)
      r:Show()
      r.name:SetText(name)
      local s = ""
      for _ = 1, math.min(tk.v, 10) do s = s .. TG.Icon("ticket_valide", 20) end
      for _ = 1, math.min(tk.p, 10) do s = s .. TG.Icon("ticket_demande", 20) end
      r.info:SetText(s)
      local manage = canManage and (t.state == "open" or t.state == "closed")
      r.b1:SetShown(manage and tk.p > 0); r.b1:SetLabel("Valider " .. tk.p)
      r.b2:SetShown(manage and tk.p > 0)
      r.b3:SetShown(manage and tk.v > 0)
      r.b1:SetScript("OnClick", function() TG:ValidatePending(name) end)
      r.b2:SetScript("OnClick", function() TG:RejectPending(name) end)
      r.b3:SetScript("OnClick", function()
        UI.Confirm("Annuler un ticket validé de " .. name .. " ?\nIl faudra lui rembourser " .. (t.price / 10000) .. " po.", function() TG:CancelValid(name) end)
      end)
      r.b1:SetActive(true); r.b2:SetActive(true); r.b3:SetActive(true)
      r.b1:SetTip("")
    end
    for i = n + 1, #v.rows do v.rows[i]:Hide() end
    v.list:SetHeight(math.max(n * 30, 10))
    v.empty:SetText("Aucun ticket pour le moment."); v.empty:SetShown(n == 0)
  end

  function v:UpdateRefunds(t, canManage)
    local n = 0
    for _, rf in ipairs(t.refunds or {}) do
      n = n + 1
      local r = GetRow(n)
      r:Show()
      r.name:SetText(rf.name)
      r.info:SetText(TG:Money(rf.amount, 14) .. "  " .. (rf.done and "|cff2a7a2a(fait)|r" or ("|cff8a2a1a" .. (rf.reason or "") .. "|r")))
      r.b1:SetShown(canManage and not rf.done)
      r.b1:SetLabel(rf.kind == "return" and "Renvoyer" or "Rembourser")
      r.b1:SetScript("OnClick", function() TG:RefundByMail(rf) end)
      r.b2:Hide(); r.b3:Hide()
      r.b1:SetActive(TG:HasMailbox())
      r.b1:SetTip(TG:HasMailbox() and "" or TG.NO_MAILBOX)
    end
    for i = n + 1, #v.rows do v.rows[i]:Hide() end
    v.list:SetHeight(math.max(n * 30, 10))
    v.empty:SetText("Aucun remboursement à effectuer."); v.empty:SetShown(n == 0)
  end

  function v:Update()
    local t = TG:Current()
    local canManage = t and TG:CanManage(t)
    local model = StepModel(t)
    for i, m in ipairs(model) do
      local b = self.steps[i]
      b:SetKind(m[2]); b:SetLabel(m[1]); b.action = canManage and m[3] or (not t and m[3]) or nil
      b:SetActive(m[2] ~= "etape_verrouille")
      if m[2] == "etape_verrouille" then b.text:SetTextColor(0.55, 0.55, 0.55) end
      self.locks[i]:SetShown(m[2] == "etape_verrouille")
      self.checks[i]:SetShown(m[2] == "etape_creer_ok")
    end
    self.stateText:SetText(t and ("Étape actuelle : " .. (STATE_LABEL[t.state] or t.state) .. (t.creator ~= TG.me and not TG.testMode and ("   |cffd9c9a0(créée par " .. t.creator .. ")|r") or "")) or "Aucune tombola en cours.")

    self.form:SetShown(t == nil)
    self.manage:SetShown(t ~= nil and (t.state == "created" or t.state == "open" or t.state == "cancelled"))
    self.draw:SetShown(t ~= nil and (t.state == "closed" or t.state == "drawn"))
    if not t then return end

    if self.manage:IsShown() then
      self.cfgName:SetText("|cffffd27aNom :|r " .. t.name)
      self.cfgPrice:SetText("|cffffd27aPrix du ticket :|r " .. TG:Money(t.price, 14) .. "      |cffffd27aTickets max :|r " .. t.max)
      self.cfgDesc:SetText("|cffffd27aDescription :|r " .. (t.desc or ""))
      local nref = TG:OutstandingRefunds(t)
      self.tabRefunds:SetLabel("Remboursements (" .. nref .. ")")
      if t.state == "cancelled" then self.tab = "refunds" end
      if self.tab == "refunds" then self:UpdateRefunds(t, canManage) else self:UpdateTickets(t, canManage) end
      self.tabTickets:SetActive(self.tab ~= "tickets" and t.state ~= "cancelled")
      self.tabRefunds:SetActive(self.tab ~= "refunds")
      self.cancelBtn:SetShown(canManage and (t.state == "created" or t.state == "open"))
      self.archiveBtn:SetShown(canManage and t.state == "cancelled")
      self.archiveBtn:SetActive(nref == 0)
    end

    if self.draw:IsShown() then
      local names = TG:SortedNames(t, true)
      local lines = {}
      for _, name in ipairs(names) do
        local s = name .. " : "
        for _ = 1, math.min(t.tickets[name].v, 10) do s = s .. TG.Icon("ticket_valide", 16) end
        lines[#lines + 1] = s
      end
      self.eText:SetText(table.concat(lines, "\n"))
      self.eList:SetHeight(math.max(self.eText:GetStringHeight() + 4, 10))
      local valid, pend = TG:Counts(t)
      self.eTotal:SetText("Total : " .. valid .. " tickets validés")
      self.eNote:SetText(pend > 0 and ("Les tickets en attente (" .. pend .. ") sont exclus du tirage.") or "Aucun ticket en attente.")
      local pot = valid * t.price
      local gain = t.gain or floor(pot / 2)
      local share = t.guildShare or (pot - gain)
      if t.state == "closed" then
        self.drawBtn:SetLabel("Lancer le tirage au sort"); self.drawBtn:SetActive(canManage and valid > 0)
        self.drawHint:SetText("Cliquez pour tirer au sort un vainqueur au hasard parmi les " .. valid .. " tickets validés.")
        TG.SetTex(self.resIcon, "de_question")
        self.resWinner:SetText("Vainqueur :\n|cff6a5a40En attente du tirage...|r")
      else
        self.drawBtn:SetLabel("Tirage effectué"); self.drawBtn:SetActive(false)
        self.drawHint:SetText("Le tirage a été effectué avec succès.")
        TG.SetTex(self.resIcon, "trophee")
        self.resWinner:SetText("Vainqueur :\n|cff1a5a1a" .. (t.winner and (t.winner.name .. " (Ticket #" .. t.winner.no .. ")") or "?") .. "|r")
      end
      self.resGain:SetText("Gain vainqueur : " .. TG:Money(gain, 16))
      self.resBank:SetText("Banque de guilde : " .. TG:Money(share, 16))
      local drawn = t.state == "drawn"
      self.kp:SetShown(drawn)
      if drawn then
        self.chkGain:SetChecked(t.gainSent and true or false)
        self.chkBank:SetChecked(t.depositDone and true or false)
        self.chkGain:SetEnabled(canManage); self.chkBank:SetEnabled(canManage)
        self.btnGain:SetActive(canManage and TG:HasMailbox())
        self.btnBank:SetActive(canManage and (TG.testMode or TG.guildBankOpen))
        self.kpNote:SetText(TG:HasMailbox() and "" or "|cffff8060Ouvrez une boîte aux lettres pour envoyer le gain.|r")
      end
      local nref = TG:OutstandingRefunds(t)
      self.refundNote:SetText(drawn and nref > 0 and ("|cffff8060" .. nref .. " remboursement(s) à effectuer avant la clôture.|r") or "")
    end
  end
  return v
end

-- Actions des étapes
function UI.StepAction(action)
  local t = TG:Current()
  local v = views.admin
  if action == "create" then
    local ok, err = TG:CreateTombola(v.fName:GetText(), v.fPrice:GetText(), v.fMax:GetText(), v.fDesc:GetText())
    if not ok then TG:Msg("|cffff6040" .. err .. "|r") else v.fName:SetText(""); v.fDesc:SetText("") end
  elseif action == "open" then
    TG:OpenTombola()
  elseif action == "close" then
    local _, p = TG:Counts(t)
    UI.Confirm("Fermer la tombola ? Plus aucun achat ne sera possible." ..
      (p > 0 and ("\n|cffff8060" .. p .. " ticket(s) sont encore en attente.|r\nLes courriers arrivés après la fermeture seront refusés et à rembourser.") or ""),
      function() TG:CloseTombola() end)
  elseif action == "finish" then
    UI.Confirm("Clôturer la tombola ?\nGagnant : " .. (t.winner and t.winner.name or "?") .. "\nCette action est irréversible.", function()
      local ok, err = TG:FinishTombola()
      if not ok and err then TG:Msg("|cffff6040" .. err .. "|r") end
    end)
  end
end

---------------------------------------------------------------------------
-- Vue « Historique »
---------------------------------------------------------------------------
local function BuildHistory(parent)
  local v = CreateFrame("Frame", nil, parent)
  v:SetAllPoints()
  FS(v, "Tombola en cours", "GameFontNormalLarge", GOLD):SetPoint("TOPLEFT", 6, -2)
  local cp = Panel(v, 570, 62, true)
  cp:SetPoint("TOPLEFT", 0, -28)
  v.curName = FS(cp, "", "GameFontNormalLarge", DARKTXT); v.curName:SetPoint("TOPLEFT", 12, -8)
  v.curState = FS(cp, "", "GameFontHighlight", DARKTXT); v.curState:SetPoint("TOPLEFT", 12, -34)
  v.curPot = FS(cp, "", "GameFontHighlight", DARKTXT); v.curPot:SetPoint("TOPRIGHT", -12, -10); v.curPot:SetJustifyH("RIGHT")
  v.curTickets = FS(cp, "", "GameFontHighlight", DARKTXT); v.curTickets:SetPoint("TOPRIGHT", -12, -34); v.curTickets:SetJustifyH("RIGHT")

  FS(v, "Dernières tombolas clôturées", "GameFontNormalLarge", GOLD):SetPoint("TOPLEFT", 6, -108)
  local lp = Panel(v, 570, 250, true)
  lp:SetPoint("TOPLEFT", 0, -134)
  v.items = {}
  for i = 1, 3 do
    local it = CreateFrame("Frame", nil, lp)
    it:SetSize(550, 70); it:SetPoint("TOPLEFT", 10, -6 - (i - 1) * 76)
    it.medal = it:CreateTexture(nil, "ARTWORK"); it.medal:SetSize(26, 32); it.medal:SetPoint("LEFT", 0, -8)
    TG.SetTex(it.medal, "medaille")
    it.title = FS(it, "", "GameFontNormalLarge", DARKTXT); it.title:SetPoint("TOPLEFT", 36, 0)
    it.status = FS(it, "", "GameFontHighlight", { 0.4, 0.3, 0.18 }); it.status:SetPoint("TOPRIGHT", -4, -2); it.status:SetJustifyH("RIGHT")
    it.winner = FS(it, "", "GameFontHighlight", DARKTXT); it.winner:SetPoint("TOPLEFT", 36, -22)
    it.gain = FS(it, "", "GameFontHighlight", DARKTXT); it.gain:SetPoint("TOPLEFT", 36, -42)
    if i < 3 then
      local sep = it:CreateTexture(nil, "ARTWORK"); sep:SetPoint("BOTTOMLEFT", 0, -4); sep:SetPoint("BOTTOMRIGHT", 0, -4); sep:SetHeight(8)
      TG.SetTex(sep, "separateur")
    end
    v.items[i] = it
  end
  v.none = FS(lp, "Aucune tombola clôturée pour le moment.", "GameFontHighlight", DARKTXT)
  v.none:SetPoint("CENTER", 0, 20)
  local note = FS(lp, "La moitié de chaque cagnotte est reversée au vainqueur et l'autre moitié à la banque de guilde.", "GameFontNormalSmall", { 0.35, 0.25, 0.12 })
  note:SetPoint("BOTTOMLEFT", 12, 8); note:SetWidth(540)
  v.sync = FS(v, "", "GameFontNormalSmall", { 0.8, 0.75, 0.6 })
  v.sync:SetPoint("BOTTOMLEFT", 6, 0)

  function v:Update()
    local t = TG:Current()
    if t then
      self.curName:SetText(t.name)
      local dot = (t.state == "open") and (TG.Icon("point_vert", 14) .. " ") or ""
      self.curState:SetText("Statut : " .. dot .. (STATE_LABEL[t.state] or t.state))
      self.curPot:SetText("Cagnotte actuelle : " .. TG:Money(TG:Pot(t), 16))
      local valid = TG:Counts(t)
      self.curTickets:SetText("Tickets validés : " .. valid)
    else
      self.curName:SetText("Aucune tombola en cours")
      self.curState:SetText(""); self.curPot:SetText(""); self.curTickets:SetText("")
    end
    local h = TG:Data().history
    self.none:SetShown(#h == 0)
    for i = 1, 3 do
      local e, it = h[i], self.items[i]
      it:SetShown(e ~= nil)
      if e then
        it.title:SetText(i .. ")  " .. e.name)
        it.status:SetText(e.status)
        if e.winner ~= "" then
          it.winner:SetText("Gagnant : |cff6a5a10" .. e.winner .. "|r")
          it.gain:SetText("Gain : " .. TG:Money(floor((e.pot or 0) / 2), 14) .. "   (Cagnotte : " .. TG:Money(e.pot, 14) .. ")")
        else
          it.winner:SetText("Pas de gagnant"); it.gain:SetText("")
        end
      end
    end
    self.sync:SetText(TG.lastSync and ("Dernière mise à jour : " .. TG:Date(TG.lastSync)) or "")
  end
  return v
end

---------------------------------------------------------------------------
-- Navigation
---------------------------------------------------------------------------
local TITLES = { participant = "Tombola de Guilde", admin = "Tombola de Guilde - Administrer", history = "Historique des Tombolas" }

function UI.SetView(key)
  if key == "admin" and not TG:IsOfficer() then key = "participant" end
  active = key
  UI.Refresh()
end

function UI.Refresh()
  if not frame or not frame:IsShown() then return end
  if active == "admin" and not TG:IsOfficer() then active = "participant" end
  for k, v in pairs(views) do v:SetShown(k == active) end
  for k, tb in pairs(tabs) do
    tb:SetKind(k == active and "onglet_actif" or "onglet_inactif")
    tb:SetActive(true)
    tb:SetShown(k ~= "admin" or TG:IsOfficer())
  end
  frame.banner:SetText(TITLES[active])
  frame.testBanner:SetShown(TG.testMode)
  frame.testPanel:SetShown(TG.testMode)
  views[active]:Update()
end

function UI.Show()
  if not frame then
    BuildFrame()
    views.participant = BuildParticipant(content)
    views.admin = BuildAdmin(content)
    views.history = BuildHistory(content)
  end
  frame:Show()
  TG:RequestSync()
  UI.Refresh()
end

function UI.Toggle()
  if frame and frame:IsShown() then frame:Hide() else UI.Show() end
end

