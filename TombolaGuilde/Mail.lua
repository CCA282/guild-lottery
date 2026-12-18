local ADDON, TG = ...
local floor = math.floor

TG.mailOpen = false
TG.NO_MAILBOX = "Aucune boîte aux lettres ouverte. Approchez-vous d'une boîte et ouvrez-la."

local function API(name)
  return _G[name] or (C_Mail and C_Mail[name])
end

function TG:HasMailbox()
  return self.testMode or self.mailOpen
end

local function SubjectBuy(id) return "TOMBOLA " .. id end
local function SubjectRefund(id) return "TOMBOLA REMBOURSEMENT " .. id end
local function SubjectGain(id) return "TOMBOLA GAIN " .. id end

local function ParseSubject(subject)
  if not subject then return end
  local id = subject:match("^TOMBOLA REMBOURSEMENT (%S+)$")
  if id then return "REFUND", id end
  id = subject:match("^TOMBOLA GAIN (%S+)$")
  if id then return "GAIN", id end
  id = subject:match("^TOMBOLA (%S+)$")
  if id then return "BUY", id end
end

---------------------------------------------------------------------------
-- Pré-remplissage du courrier (le joueur clique lui-même sur « Envoyer »)
---------------------------------------------------------------------------
function TG:PrefillMail(to, subject, copper)
  if not self:HasMailbox() then
    self:Msg(self.NO_MAILBOX)
    return false
  end
  self.expectedSend = { to = to, subject = subject, money = copper }
  if self.testMode then
    self:TestMailSent(to, subject, copper)
    return true
  end
  if MailFrameTab2 then pcall(function() MailFrameTab2:Click() end) end
  C_Timer.After(0.1, function()
    if SendMailNameEditBox then SendMailNameEditBox:SetText(to) end
    if SendMailSubjectEditBox then SendMailSubjectEditBox:SetText(subject) end
    if SendMailSendMoneyButton then SendMailSendMoneyButton:SetChecked(true) end
    if SendMailCODButton then SendMailCODButton:SetChecked(false) end
    if SendMailMoney and MoneyInputFrame_SetCopper then MoneyInputFrame_SetCopper(SendMailMoney, copper) end
    if SendMailBodyEditBox and SendMailBodyEditBox:GetText() == "" then
      SendMailBodyEditBox:SetText("Tombola de guilde")
    end
  end)
  self:Msg("Courrier pré-rempli : vérifiez-le puis cliquez sur « Envoyer ».")
  return true
end

function TG:BuyTicket()
  local t = self:Current()
  if not t or t.state ~= "open" then return false end
  return self:PrefillMail(t.creator, SubjectBuy(t.id), t.price)
end

function TG:RefundByMail(refund)
  local t = self:Current()
  if not t or refund.done then return end
  if refund.kind == "return" then
    self:ReturnFlagged(refund)
  else
    self:PrefillMail(refund.name, SubjectRefund(t.id), refund.amount)
  end
end

function TG:SendGainMail()
  local t = self:Current()
  if not t or not t.winner then return false end
  return self:PrefillMail(t.winner.name, SubjectGain(t.id), t.gain)
end

---------------------------------------------------------------------------
-- Suivi des envois
---------------------------------------------------------------------------
local function CaptureSend(recipient, subject)
  local money = API("GetSendMailMoney")
  local m = money and money() or 0
  local exp = TG.expectedSend
  if (not m or m == 0) and exp and exp.subject == subject then m = exp.money end
  TG.lastSend = { to = Ambiguate(recipient or "", "short"), subject = subject, money = m or 0, at = GetServerTime() }
end

if hooksecurefunc then
  if _G.SendMail then hooksecurefunc("SendMail", CaptureSend) end
  if C_Mail and C_Mail.SendMail then hooksecurefunc(C_Mail, "SendMail", CaptureSend) end
end

-- Appelé quand un courrier a bien été envoyé (utilisable aussi par le mode test)
function TG:TestMailSent() end -- remplacé par le mode test

function TG:HandleSent(s)
  if not s or not s.subject then return end
  local kind, id = ParseSubject(s.subject)
  local t = self:Current()
  if not kind or not t or t.id ~= id then return end
  if kind == "BUY" then
    local qty = floor((s.money or 0) / t.price)
    if qty >= 1 and s.to == t.creator then
      -- ticket en attente côté joueur, en attendant la mise à jour de l'organisateur
      local me = self:Me()
      local tk = t.tickets[me]
      if not tk then tk = { v = 0, p = 0 }; t.tickets[me] = tk end
      tk.p = tk.p + qty
      self:SendRequest(t.id, qty)
      self:RefreshUI()
    end
  elseif kind == "REFUND" then
    for _, r in ipairs(t.refunds) do
      if not r.done and r.kind == "send" and r.name == s.to and r.amount == s.money then
        r.done = true
        self:Touch(t)
        break
      end
    end
  elseif kind == "GAIN" then
    if t.winner and t.winner.name == s.to and t.gain == s.money then
      t.gainSent = true
      self:Touch(t)
    end
  end
end

---------------------------------------------------------------------------
-- Réception : l'organisateur ouvre sa boîte aux lettres
---------------------------------------------------------------------------
-- Retourne la raison d'un refus, ou nil si le courrier est valide
function TG:EvaluateMail(t, sender, money, arrival)
  if sender == t.creator then return "Le créateur ne peut pas participer." end
  if t.state == "created" then return "Tombola pas encore ouverte." end
  if t.state == "cancelled" then return "Tombola annulée." end
  if t.state == "drawn" then return "Tirage déjà effectué." end
  if t.openedAt and arrival < t.openedAt - 60 then return "Arrivé avant l'ouverture." end
  if t.closedAt and arrival > t.closedAt + 30 then return "Arrivé après la fermeture." end
  if t.price <= 0 or money % t.price ~= 0 then return "Montant incorrect." end
  local qty = money / t.price
  local tk = t.tickets[sender] or { v = 0, p = 0 }
  local used = math.min(tk.p, qty)
  local after = tk.v + qty + (tk.p - used)
  if after > t.max then return "Limite de tickets dépassée." end
  return nil
end

local function FlaggedHas(t, key)
  for _, r in ipairs(t.refunds) do if r.key == key and not r.done then return true end end
  return false
end

function TG:ScanInbox()
  if self.testMode or not self.mailOpen then return end
  local t = self:Current()
  if not t or not self:IsCreator(t) then return end
  local getNum, getHeader, take = API("GetInboxNumItems"), API("GetInboxHeaderInfo"), API("TakeInboxMoney")
  if not (getNum and getHeader and take) then return end
  local now = GetServerTime()
  local D = self:Data()
  for i = 1, getNum() do
    local _, _, sender, subject, money, cod, daysLeft, _, _, wasReturned = getHeader(i)
    local kind, id = ParseSubject(subject)
    if kind == "BUY" and id == t.id and money and money > 0 and not (cod and cod > 0) and not wasReturned then
      sender = Ambiguate(sender or "", "short")
      local arrival = now - floor((30 - (daysLeft or 30)) * 86400)
      local key = sender .. "|" .. money .. "|" .. floor(arrival / 60)
      if not FlaggedHas(t, key) then
        local reason = self:EvaluateMail(t, sender, money, arrival)
        if reason then
          self:AddRefund(t, sender, money, "return", reason)
          t.refunds[#t.refunds].key = key
          self:RefreshUI()
          self:Msg(string.format("Courrier de %s refusé (%s). À renvoyer depuis l'onglet Administrer.", sender, reason))
        else
          if not D.handled[key] then
            local qty = floor(money / t.price)
            local tk = t.tickets[sender]
            if not tk then tk = { v = 0, p = 0 }; t.tickets[sender] = tk end
            local used = math.min(tk.p, qty)
            tk.p = tk.p - used
            tk.v = tk.v + qty
            D.handled[key] = GetServerTime()
            self:Touch(t)
            self:Msg(string.format("%d ticket(s) validé(s) pour %s.", qty, sender))
          end
          take(i)
          -- la boîte change après la récupération : on relance l'analyse
          C_Timer.After(0.5, function() TG:ScanInbox() end)
          return
        end
      end
    end
  end
end

function TG:ReturnFlagged(refund)
  if not self.mailOpen then self:Msg(self.NO_MAILBOX) return end
  local t = self:Current()
  local getNum, getHeader, ret = API("GetInboxNumItems"), API("GetInboxHeaderInfo"), API("ReturnInboxItem")
  if not (getNum and getHeader and ret) then return end
  local now = GetServerTime()
  for i = 1, getNum() do
    local _, _, sender, subject, money, _, daysLeft = getHeader(i)
    local kind, id = ParseSubject(subject)
    if kind == "BUY" and id == t.id and money == refund.amount and Ambiguate(sender or "", "short") == refund.name then
      local arrival = now - floor((30 - (daysLeft or 30)) * 86400)
      local key = refund.name .. "|" .. money .. "|" .. floor(arrival / 60)
      if key == refund.key or math.abs(floor(arrival / 60) - tonumber(refund.key:match("(%d+)$"))) <= 1 then
        ret(i)
        refund.done = true
        self:Touch(t)
        self:Msg("Courrier de " .. refund.name .. " renvoyé à l'expéditeur.")
        return
      end
    end
  end
  self:Msg("Courrier introuvable dans la boîte aux lettres.")
end

---------------------------------------------------------------------------
-- Événements
---------------------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("MAIL_SHOW")
f:RegisterEvent("MAIL_CLOSED")
f:RegisterEvent("MAIL_INBOX_UPDATE")
f:RegisterEvent("MAIL_SEND_SUCCESS")
f:RegisterEvent("GUILDBANKFRAME_OPENED")
f:RegisterEvent("GUILDBANKFRAME_CLOSED")
f:SetScript("OnEvent", function(_, event)
  if event == "MAIL_SHOW" then
    TG.mailOpen = true
    TG:RefreshUI()
    C_Timer.After(0.5, function() TG:ScanInbox() end)
  elseif event == "MAIL_CLOSED" then
    TG.mailOpen = false
    TG:RefreshUI()
  elseif event == "MAIL_INBOX_UPDATE" then
    TG:ScanInbox()
  elseif event == "MAIL_SEND_SUCCESS" then
    local s = TG.lastSend
    TG.lastSend = nil
    TG:HandleSent(s)
  elseif event == "GUILDBANKFRAME_OPENED" then
    TG.guildBankOpen = true
    TG:RefreshUI()
  elseif event == "GUILDBANKFRAME_CLOSED" then
    TG.guildBankOpen = false
    TG:RefreshUI()
  end
end)

-- Dépôt de la part de la guilde (banque de guilde ouverte)
function TG:DepositGuildShare()
  local t = self:Current()
  if not t or t.state ~= "drawn" or not t.guildShare then return false end
  if self.testMode then
    t.depositDone = true
    self:Touch(t)
    self:Msg("[TEST] Dépôt simulé.")
    return true
  end
  if not self.guildBankOpen then
    self:Msg("Ouvrez la banque de guilde pour déposer la part de la guilde.")
    return false
  end
  if DepositGuildBankMoney then
    DepositGuildBankMoney(t.guildShare)
    t.depositDone = true
    self:Touch(t)
    return true
  end
  self:Msg("Dépôt automatique indisponible : déposez la somme à la main puis cochez la case.")
  return false
end
