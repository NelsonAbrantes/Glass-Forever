local Core, _, Utils = unpack(select(2, ...))
local VersionCheck = Core:GetModule("VersionCheck")

-- luacheck: push ignore 113
local C_ChatInfo = C_ChatInfo
local C_Timer = C_Timer
local CreateFrame = CreateFrame
local GetTime = GetTime
local InCombatLockdown = InCombatLockdown
local IsInGroup = IsInGroup
local IsInGuild = IsInGuild
local IsInRaid = IsInRaid
local LE_PARTY_CATEGORY_HOME = LE_PARTY_CATEGORY_HOME
local LE_PARTY_CATEGORY_INSTANCE = LE_PARTY_CATEGORY_INSTANCE
-- luacheck: pop

local PREFIX = "GlassForever"
local SEND_EVERY = 60  -- at most one announcement a minute
local REPLY_EVERY = 60 -- at most one reply a minute in each channel

----
-- VersionCheck Module
--
-- Addons can't look up new versions online, so players tell each other:
-- Glass Forever quietly says its version to the guild and the group (addon
-- messages, not shown in chat). If someone has a newer one, a message in chat
-- says so, once per session. When someone has an older one, ours is said in
-- the same channel, so the news spreads. (Never as a whisper: the game answers
-- "No player named ..." in the chat for names with your own realm, as it gives
-- them here, and for players who left meanwhile)

-- "0.13.0-forever" -> 0, 13, 0. Only versions named the current way count.
local function Parse(version)
  if type(version) ~= "string" then return nil end
  local major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)%-forever$")
  if not major then return nil end
  return tonumber(major), tonumber(minor), tonumber(patch)
end

local function Newer(a, b)
  local a1, a2, a3 = Parse(a)
  local b1, b2, b3 = Parse(b)
  if not a1 or not b1 then return false end
  if a1 ~= b1 then return a1 > b1 end
  if a2 ~= b2 then return a2 > b2 end
  return a3 > b3
end

local function Send(channel)
  if InCombatLockdown() then return end
  pcall(C_ChatInfo.SendAddonMessage, PREFIX, "V:" .. Core.Version, channel)
end

local lastSent = 0
local function Announce()
  if GetTime() - lastSent < SEND_EVERY or not Parse(Core.Version) then return end
  lastSent = GetTime()
  if IsInGuild() then Send("GUILD") end
  if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
    Send("INSTANCE_CHAT")
  elseif IsInRaid() then
    Send("RAID")
  elseif IsInGroup() then
    Send("PARTY")
  end
end

-- The channels a reply can go to, and whether you're still in them
local CHANNELS = {
  GUILD = function () return IsInGuild() end,
  PARTY = function () return IsInGroup(LE_PARTY_CATEGORY_HOME) end,
  RAID = function () return IsInRaid(LE_PARTY_CATEGORY_HOME) end,
  INSTANCE_CHAT = function () return IsInGroup(LE_PARTY_CATEGORY_INSTANCE) end,
}

local notified = false
local waiting = {}   -- replies about to be sent, by channel
local lastReply = {}

-- A few seconds later, not the same for everyone: the first to reply is
-- enough, the others hear it and stay quiet (OnMessage)
local function Reply(channel)
  if waiting[channel] or not CHANNELS[channel] then return end
  waiting[channel] = true
  local wait = math.max(0, (lastReply[channel] or -REPLY_EVERY) + REPLY_EVERY - GetTime())
  C_Timer.After(wait + 1 + math.random() * 6, function ()
    if not waiting[channel] then return end
    waiting[channel] = nil
    if not CHANNELS[channel]() then return end
    lastReply[channel] = GetTime()
    Send(channel)
  end)
end

local function OnMessage(prefix, message, channel)
  if prefix ~= PREFIX then return end
  if issecretvalue and (issecretvalue(message) or issecretvalue(channel)) then return end
  local version = type(message) == "string" and message:match("^V:(.+)$")
  if not version or not channel then return end

  if Newer(Core.Version, version) then
    Reply(channel)
    return
  end
  if Parse(version) then waiting[channel] = nil end -- (ours or newer: already said)
  if Newer(version, Core.Version) and not notified then
    notified = true
    Utils.notify("there's a new version (" .. version .. "). Update it on CurseForge.")
  end
end

function VersionCheck:OnEnable()
  if not (C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix) then return end
  C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)

  local events = CreateFrame("Frame")
  events:RegisterEvent("CHAT_MSG_ADDON")
  events:RegisterEvent("PLAYER_ENTERING_WORLD")
  events:RegisterEvent("GROUP_ROSTER_UPDATE")
  events:SetScript("OnEvent", function (_, event, ...)
    if event == "CHAT_MSG_ADDON" then
      OnMessage(...)
    else
      -- Give the game a moment (guild and group info arrive after login)
      C_Timer.After(10, Announce)
    end
  end)
end
