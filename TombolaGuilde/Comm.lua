local ADDON, TG = ...

local CHUNK = 200
local incoming = {}
local lastHello = 0
local bcPending = false
local stateSeen = {}      -- état déjà vu pendant l'attente d'une réponse

local function Send(msg)
  if TG.testMode then return false end
  if not (IsInGuild and IsInGuild()) then return false end
  if C_ChatInfo and C_ChatInfo.SendAddonMessage then
    local ok = pcall(C_ChatInfo.SendAddonMessage, TG.PREFIX, msg, "GUILD")
    return ok
  end
  return false
end
TG.SendRaw = Send

-- Envoie l'état complet par morceaux
function TG:SendState()
  if self.testMode then return end
  local str = self:Serialize()
  local key = (self.me or "?") .. (GetServerTime() % 100000)
  local parts = {}
  for i = 1, #str, CHUNK do parts[#parts + 1] = str:sub(i, i + CHUNK - 1) end
  local n = #parts
  for i, data in ipairs(parts) do
    C_Timer.After((i - 1) * 0.25, function()
      Send(string.format("S|%s|%d|%d|%s", key, i, n, data))
    end)
  end
end

-- Diffusion (avec regroupement des changements rapprochés)
function TG:Broadcast()
  if self.testMode or not self:IsOfficer() then return end
  if bcPending then return end
  bcPending = true
  C_Timer.After(1.0, function()
    bcPending = false
    TG:SendState()
  end)
end

-- Demande l'état à jour à la guilde (à chaque ouverture de l'addon)
function TG:RequestSync(force)
  if self.testMode then return end
  local now = GetTime()
  if not force and now - lastHello < 10 then return end
  lastHello = now
  Send("H|" .. (TombolaGuildeDB.dataMod or 0))
end

-- Demande d'achat d'un joueur vers l'organisateur
function TG:SendRequest(tombolaId, qty)
  Send(string.format("R|%s|%d", tombolaId, qty))
end

local function ApplyState(sender, str)
  local data = TG:Deserialize(str)
  if not data then return end
  local D = TombolaGuildeDB
  if data.mod <= (D.dataMod or 0) then return end
  -- l'organisateur conserve ses listes locales (courriers à renvoyer, remboursements)
  local old = D.current
  D.current = data.current
  if old and data.current and old.id == data.current.id and old.creator == TG.me then
    data.current.flagged = old.flagged or {}
    data.current.refunds = old.refunds or {}
    data.current.refSeq = old.refSeq or 0
  end
  D.history = data.history
  D.dataMod = data.mod
  TG.lastSync = GetServerTime()
  TG.lastSyncFrom = sender
  TG:RefreshUI()
end

local function OnAddonMessage(prefix, text, channel, sender)
  if prefix ~= TG.PREFIX or channel ~= "GUILD" or TG.testMode then return end
  sender = Ambiguate(sender or "", "short")
  if sender == TG.me then return end
  local kind, rest = text:match("^(%a)|(.*)$")
  if kind == "H" then
    local theirMod = tonumber(rest) or 0
    local mine = TombolaGuildeDB.dataMod or 0
    if mine > theirMod then
      stateSeen[mine] = false
      local delay = (TG:IsCreator() and 0.5 or 1.5) + math.random() * 1.5
      C_Timer.After(delay, function()
        if not stateSeen[mine] and (TombolaGuildeDB.dataMod or 0) == mine then TG:SendState() end
      end)
    end
  elseif kind == "S" then
    local key, i, n, data = rest:match("^([^|]+)|(%d+)|(%d+)|(.*)$")
    if not key then return end
    i, n = tonumber(i), tonumber(n)
    local id = sender .. key
    local buf = incoming[id]
    if not buf then buf = { n = n, parts = {}, count = 0 }; incoming[id] = buf end
    if not buf.parts[i] then buf.parts[i] = data; buf.count = buf.count + 1 end
    if buf.count == buf.n then
      incoming[id] = nil
      local str = table.concat(buf.parts)
      local d = TG:Deserialize(str)
      if d then stateSeen[d.mod] = true end
      ApplyState(sender, str)
    end
  elseif kind == "R" then
    local tid, qty = rest:match("^([^|]+)|(%d+)$")
    local t = TG:Current()
    if tid and t and TG:IsCreator(t) and t.id == tid and t.state == "open" then
      if TG:AddPending(sender, tonumber(qty)) then TG:Touch(t) end
    end
  end
end

local f = CreateFrame("Frame")
f:RegisterEvent("CHAT_MSG_ADDON")
f:SetScript("OnEvent", function(_, _, ...) OnAddonMessage(...) end)

function TG:OnLogin()
  if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
    C_ChatInfo.RegisterAddonMessagePrefix(TG.PREFIX)
  end
  C_Timer.After(5, function() TG:RequestSync(true) end)
  if TG.OnLoginMinimap then TG:OnLoginMinimap() end
end
