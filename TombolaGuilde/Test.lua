local ADDON, TG = ...

local FAKE = { "Vaelen", "Kromgar", "Sylva", "Grommash", "Jaina", "Uther", "Anduin", "Thrall" }
TG.FAKE_PLAYERS = FAKE

function TG:SetTestMode(on)
  self.testMode = on and true or false
  if self.testMode then
    self:Msg("|cffff4040MODE TEST|r activé : aucun or n'est envoyé et rien n'est diffusé à la guilde. Vous jouez aussi le rôle du membre « Testeur ».")
  else
    self:Msg("Mode test désactivé.")
  end
  self:RefreshUI()
  if TG.UI.Show and self.testMode then TG.UI.Show() end
end

-- Un envoi de courrier est simulé : le ticket passe « en attente »
function TG:TestMailSent(to, subject, copper)
  local t = self:Current()
  local kind = subject:match("^TOMBOLA (%a+)")
  if kind == "REMBOURSEMENT" then
    for _, r in ipairs(t.refunds) do
      if not r.done and r.kind == "send" and r.name == to and r.amount == copper then r.done = true; break end
    end
    self:Msg("[TEST] Remboursement simulé pour " .. to .. ".")
    self:Touch(t)
  elseif kind == "GAIN" then
    t.gainSent = true
    self:Msg("[TEST] Envoi du gain simulé.")
    self:Touch(t)
  else
    local qty = math.floor(copper / t.price)
    local me = self:Me()
    local tk = t.tickets[me]
    if not tk then tk = { v = 0, p = 0 }; t.tickets[me] = tk end
    if tk.v + tk.p + qty > t.max then
      self:Msg("[TEST] Limite de tickets atteinte.")
      return
    end
    tk.p = tk.p + qty
    self:Msg("[TEST] Courrier d'achat simulé : ticket en attente.")
    self:Touch(t)
  end
end

-- Un membre fictif demande un ticket
function TG:TestBuy(name, qty)
  local t = self:Current()
  if not t or t.state ~= "open" then return false end
  name = name or FAKE[math.random(#FAKE)]
  if self:AddPending(name, qty or 1) then self:Touch(t) return true end
  return false
end

-- Les courriers en attente « arrivent » : tickets validés
function TG:TestArrive()
  local t = self:Current()
  if not t then return end
  local n = 0
  for _, tk in pairs(t.tickets) do
    n = n + tk.p
    tk.v = tk.v + tk.p
    tk.p = 0
  end
  self:Msg("[TEST] " .. n .. " ticket(s) validé(s).")
  self:Touch(t)
end

-- Un courrier arrive trop tard : il doit être renvoyé
function TG:TestLate()
  local t = self:Current()
  if not t then return end
  local name = FAKE[math.random(#FAKE)]
  self:AddRefund(t, name, t.price, "return", "Arrivé après la fermeture.")
  t.refunds[#t.refunds].key = "test"
  self:Msg("[TEST] Courrier tardif de " .. name .. " ajouté aux remboursements.")
  self:RefreshUI()
end

-- Remplit la tombola avec les huit joueurs fictifs
function TG:TestFill()
  local t = self:Current()
  if not t or t.state ~= "open" then return end
  for _, name in ipairs(FAKE) do
    local q = math.random(1, t.max)
    self:AddPending(name, q)
  end
  self:Touch(t)
end

-- En mode test, « renvoyer un courrier » est simulé
local origReturn = TG.ReturnFlagged
function TG:ReturnFlagged(refund)
  if self.testMode then
    refund.done = true
    self:Msg("[TEST] Courrier de " .. refund.name .. " renvoyé.")
    self:Touch(self:Current())
    return
  end
  return origReturn(self, refund)
end
