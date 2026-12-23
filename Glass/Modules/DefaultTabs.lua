local Core = unpack(select(2, ...))
local DefaultTabs = Core:GetModule("DefaultTabs")

-- luacheck: push ignore 113
local C_Timer = C_Timer
local CreateFrame = CreateFrame
local FCF_OpenNewWindow = FCF_OpenNewWindow
local InCombatLockdown = InCombatLockdown
local NUM_CHAT_WINDOWS = NUM_CHAT_WINDOWS
local PlaySound = PlaySound
local SOUNDKIT = SOUNDKIT
local UIParent = UIParent
-- luacheck: pop

-- The tabs offered, with the chat types each one shows
local TABS = {
  { name = "Guild", groups = { "GUILD", "OFFICER", "GUILD_ACHIEVEMENT" } },
  { name = "Party", groups = {
    "PARTY", "PARTY_LEADER", "RAID", "RAID_LEADER", "RAID_WARNING",
    "INSTANCE_CHAT", "INSTANCE_CHAT_LEADER",
  } },
}

-- The tab for all whispers (Options > Whispers > Single chat tab). They stay
-- on in General too, where Glass leaves them out while the tab is there
-- (Whispers.lua): closed, they're back in General by themselves
local WHISPER_TAB = { name = "Whispers", groups = { "WHISPER", "BN_WHISPER" }, keepInGeneral = true }

----
-- DefaultTabs Module
--
-- The first time you log in with a character, offers to create a Guild and a
-- Party tab, so the chat is organized out of the box. Asked once per
-- character (chat tabs are saved per character), and not at all if the
-- character already has both.

-- True if a chat window other than General and Combat Log already shows this
-- tab's chat (or has its name)
local function HasTab(tab)
  for i = 3, NUM_CHAT_WINDOWS do
    local chatFrame = _G["ChatFrame"..i]
    if chatFrame and (chatFrame.isDocked or chatFrame:IsShown()) then
      if chatFrame.name == tab.name then
        return true
      end
      for _, group in ipairs(chatFrame.messageTypeList or {}) do
        if group == tab.groups[1] then
          return true
        end
      end
    end
  end
  return false
end

local function MissingTabs()
  local missing = {}
  for _, tab in ipairs(TABS) do
    if not HasTab(tab) then
      table.insert(missing, tab)
    end
  end
  return missing
end

local function CreateTabs(tabs)
  for _, tab in ipairs(tabs) do
    -- No default chat types: only the ones listed for this tab
    local chatFrame = FCF_OpenNewWindow(tab.name, true)
    if chatFrame then
      Core:GetModule("History"):Forget(chatFrame)
      local general = _G.DEFAULT_CHAT_FRAME
      for _, group in ipairs(tab.groups) do
        if chatFrame.AddMessageGroup then
          chatFrame:AddMessageGroup(group)
        elseif _G.ChatFrame_AddMessageGroup then
          _G.ChatFrame_AddMessageGroup(chatFrame, group)
        end
        -- Moved out of General, so the messages don't show twice
        if not tab.keepInGeneral then
          if general.RemoveMessageGroup then
            general:RemoveMessageGroup(group)
          elseif _G.ChatFrame_RemoveMessageGroup then
            _G.ChatFrame_RemoveMessageGroup(general, group)
          end
        end
      end
    end
  end
end

-- text, onCreate and onCancel: only for the whisper tab
local function CreateDialog(tabs, name, text, onCreate, onCancel)
  local dialog = CreateFrame("Frame", name or "GlassDefaultTabsDialog", UIParent, "DefaultPanelFlatTemplate")
  dialog:SetFrameStrata("DIALOG")
  dialog:SetToplevel(true)
  dialog:SetClampedToScreen(true)
  dialog:SetSize(380, 150)
  dialog:SetPoint("TOP", 0, -120)
  if dialog.SetTitle then
    dialog:SetTitle("Glass Forever")
  end

  local bg = dialog:CreateTexture(nil, "BACKGROUND")
  bg:SetPoint("TOPLEFT", 7, -3)
  bg:SetPoint("BOTTOMRIGHT", -3, 3)
  bg:SetColorTexture(0.08, 0.08, 0.08, 1)

  local names = {}
  for _, tab in ipairs(tabs) do
    table.insert(names, tab.name)
  end

  local desc = dialog:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  desc:SetJustifyV("TOP")
  desc:SetJustifyH("LEFT")
  desc:SetPoint("TOPLEFT", 18, -34)
  desc:SetPoint("BOTTOMRIGHT", -18, 48)
  desc:SetText(
    text or "Create "..table.concat(names, " and ").." "..(#tabs > 1 and "tabs" or "tab")..
    " for your chat? Those messages move out of General into their own "..
    (#tabs > 1 and "tabs" or "tab")..".\n\nThe interface reloads to finish."
  )

  -- Windows made by an addon only become regular game windows after a
  -- reload; until then the game's chat code could run into errors. Addons
  -- can't reload the interface, so this is a secure button that runs /reload
  -- for the player, like a macro. The tabs are created just before, in the
  -- same click.
  local yes = Core.Components.CreateButton(dialog, "SecureActionButtonTemplate")
  yes:SetText(#tabs > 1 and "Create tabs" or "Create tab")
  yes:SetPoint("BOTTOMRIGHT", -14, 14)
  yes:SetAttribute("type", "macro")
  yes:SetAttribute("macrotext", "/reload")
  yes:RegisterForClicks("AnyUp", "AnyDown")

  local created = false
  yes:SetScript("PreClick", function ()
    -- A click comes as a press and a release: create the tabs only once
    if created or InCombatLockdown() then return end
    created = true
    if onCreate then onCreate() end
    CreateTabs(tabs)
  end)

  local no = Core.Components.CreateButton(dialog)
  no:SetText(onCancel and "Cancel" or "No thanks")
  no:SetPoint("RIGHT", yes, "LEFT", -8, 0)
  no:SetScript("OnClick", function ()
    -- (its secure button keeps the dialog from closing in a fight)
    if InCombatLockdown() then return end
    if onCancel then onCancel() else dialog:Hide() end
  end)

  dialog:SetScript("OnShow", function () PlaySound(SOUNDKIT.IG_MAINMENU_OPTION) end)
  dialog:SetScript("OnHide", function () PlaySound(SOUNDKIT.GS_TITLE_OPTION_EXIT) end)
  return dialog
end

----
-- The tab for all whispers

-- A tab for whispers only, or one named "Whispers" that shows them
function DefaultTabs:HasWhisperTab()
  for i = 3, NUM_CHAT_WINDOWS do
    local chatFrame = _G["ChatFrame"..i]
    if chatFrame and not chatFrame.isTemporary and (chatFrame.isDocked or chatFrame:IsShown()) then
      local whispers, others = false, false
      for _, group in ipairs(chatFrame.messageTypeList or {}) do
        if group == "WHISPER" then
          whispers = true
        elseif group ~= "BN_WHISPER" then
          others = true
        end
      end
      if whispers and (not others or chatFrame.name == WHISPER_TAB.name) then return true end
    end
  end
  return false
end

local function FreeWindow()
  for i = 3, NUM_CHAT_WINDOWS do
    local chatFrame = _G["ChatFrame"..i]
    if chatFrame and not chatFrame.isDocked and not chatFrame:IsShown() then return true end
  end
  return false
end

-- Asks to create it. onCreate: just before it's created. onCancel: with the
-- dialog closed. False if there's no room for one more window.
-- In a fight the dialog waits (its button is a secure one): put away when it
-- starts, back when it ends.
local whisperDialog, whisperCreate, whisperCancel
local whisperWanted = false
local combat = CreateFrame("Frame")

local function UpdateWhisperDialog(fightStarts)
  if InCombatLockdown() then return end
  if whisperWanted and not fightStarts then
    if not whisperDialog then
      whisperDialog = CreateDialog({ WHISPER_TAB }, "GlassWhisperTabDialog",
        "Create a Whispers tab for all your conversations? Whispers move out of General into this tab."
          .."\n\nThe interface reloads to finish.",
        function () if whisperCreate then whisperCreate() end end,
        function ()
          local cancel = whisperCancel
          DefaultTabs:CloseWhisperDialog()
          if cancel then cancel() end
        end)
      -- (lower than the other dialog, not over the option that opened it)
      whisperDialog:ClearAllPoints()
      whisperDialog:SetPoint("CENTER")
    end
    whisperDialog:Show()
    whisperDialog:Raise()
  elseif whisperDialog then
    whisperDialog:Hide()
  end
end

combat:SetScript("OnEvent", function (_, event)
  UpdateWhisperDialog(event == "PLAYER_REGEN_DISABLED")
  if event == "PLAYER_REGEN_ENABLED" and not whisperWanted then combat:UnregisterAllEvents() end
end)

function DefaultTabs:OfferWhisperTab(onCreate, onCancel)
  if not FreeWindow() then return false end
  whisperCreate, whisperCancel, whisperWanted = onCreate, onCancel, true
  combat:RegisterEvent("PLAYER_REGEN_DISABLED")
  combat:RegisterEvent("PLAYER_REGEN_ENABLED")
  UpdateWhisperDialog()
  return true
end

function DefaultTabs:CloseWhisperDialog()
  if not whisperWanted then return end
  whisperCreate, whisperCancel, whisperWanted = nil, nil, false
  UpdateWhisperDialog()
  -- (in a fight: hidden when it ends)
  if not InCombatLockdown() then combat:UnregisterAllEvents() end
end

----
-- Whispers in their own tabs: a new account shows them in General. The first
-- time Glass runs on an account, that game option (Options > Social > New
-- Whispers) is set to "New Tab", and a line in the chat says so. Only once:
-- whoever sets it back keeps it.
local function WhispersInTabs()
  if Core.db.global.whispersInTabs then return end
  Core.db.global.whispersInTabs = true
  -- Whisper windows on (Whispers.lua): they set that option themselves
  if Core.db.profile.whisperWindows ~= false then return end
  local GetCVar = C_CVar and C_CVar.GetCVar or _G.GetCVar
  local SetCVar = C_CVar and C_CVar.SetCVar or _G.SetCVar
  if not (GetCVar and SetCVar) then return end
  local changed = false
  for _, cvar in ipairs({ "whisperMode", "bnWhisperMode" }) do
    if GetCVar(cvar) == "inline" then
      changed = pcall(SetCVar, cvar, "popout") or changed
    end
  end
  if changed then
    print("|cffdfba69Glass Forever|r: whispers now open in their own tab. To change it: Options > Social > New Whispers.")
  end
end

function DefaultTabs:OnEnable()
  C_Timer.After(3, WhispersInTabs)

  -- Chat tabs are saved per character: with "Single chat tab" chosen, the tab
  -- is offered once to each of the others
  C_Timer.After(4, function ()
    if Core.db.char.whisperTabOffered or Core:GetModule("Whispers"):GetMode() ~= "tab" then return end
    if _G.GlassDefaultTabsDialog and _G.GlassDefaultTabsDialog:IsShown() then return end -- (next login)
    Core.db.char.whisperTabOffered = true
    if not DefaultTabs:HasWhisperTab() then DefaultTabs:OfferWhisperTab() end
  end)

  if Core.db.char.defaultTabsOffered then return end

  -- Wait for the game to finish setting up the chat windows
  C_Timer.After(3, function ()
    if InCombatLockdown() or not FCF_OpenNewWindow then return end

    -- Asked once per character, whatever the answer
    Core.db.char.defaultTabsOffered = true

    local tabs = MissingTabs()
    if #tabs > 0 then
      CreateDialog(tabs):Show()
    end
  end)
end
