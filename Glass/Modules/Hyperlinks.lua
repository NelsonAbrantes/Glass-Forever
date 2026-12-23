local Core, Constants = unpack(select(2, ...))
local Hyperlinks = Core:GetModule("Hyperlinks")

local OpenCopy = Constants.ACTIONS.OpenCopy
local OpenNews = Constants.ACTIONS.OpenNews

local HYPERLINK_CLICK = Constants.EVENTS.HYPERLINK_CLICK
local HYPERLINK_ENTER = Constants.EVENTS.HYPERLINK_ENTER
local HYPERLINK_LEAVE = Constants.EVENTS.HYPERLINK_LEAVE

-- luacheck: push ignore 113
local BattlePetToolTip_ShowLink = BattlePetToolTip_ShowLink
local BattlePetTooltip = BattlePetTooltip
local GameTooltip = GameTooltip
local ShowUIPanel = ShowUIPanel
local UIParent = UIParent
local strmatch = strmatch
local strsplit = strsplit
-- luacheck: pop

local linkTypes = {
  item = true,
  enchant = true,
  spell = true,
  quest = true,
  achievement = true,
  currency = true,
  battlepet = true,
}

---
-- The game's controller UI keeps track of every menu of the game that opens.
-- One opened by an addon left its mark there, and the game then blocked its
-- own controller code, again and again until a /reload ("Glass has been
-- blocked from an action..."). With the controller UI on, Glass' menus are a
-- plain frame of its own, which the controller UI doesn't follow.
function Hyperlinks.ControllerUI()
  local InputUtil = _G.InputUtil
  return InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() and true or false
end

local MENU_ROW, MENU_PAD, MENU_MIN_WIDTH = 20, 8, 120
local plainMenu

local function CreatePlainMenu()
  local menu = _G.CreateFrame("Frame", "GlassPlainMenu", UIParent)
  menu:SetFrameStrata("FULLSCREEN_DIALOG")
  menu:SetClampedToScreen(true)
  menu:EnableMouse(true)
  menu:Hide()
  local border = menu:CreateTexture(nil, "BACKGROUND", nil, 0)
  border:SetAllPoints()
  border:SetColorTexture(0.35, 0.35, 0.35, 1)
  local bg = menu:CreateTexture(nil, "BACKGROUND", nil, 1)
  bg:SetPoint("TOPLEFT", 1, -1)
  bg:SetPoint("BOTTOMRIGHT", -1, 1)
  bg:SetColorTexture(0.06, 0.06, 0.06, 1)
  menu.rows = {}
  -- A click anywhere else closes it (listening only while it's open)
  menu:SetScript("OnShow", function (self) self:RegisterEvent("GLOBAL_MOUSE_DOWN") end)
  menu:SetScript("OnHide", function (self) self:UnregisterEvent("GLOBAL_MOUSE_DOWN") end)
  menu:SetScript("OnEvent", function (self)
    if not self:IsMouseOver() then self:Hide() end
  end)
  table.insert(_G.UISpecialFrames, "GlassPlainMenu") -- (Escape closes it)
  return menu
end

local function PlainMenuRow(menu, i)
  local row = menu.rows[i]
  if row then return row end
  row = _G.CreateFrame("Button", nil, menu)
  row:SetHeight(MENU_ROW)
  row:SetPoint("TOPLEFT", MENU_PAD, -MENU_PAD - (i - 1) * MENU_ROW)
  row:SetPoint("TOPRIGHT", -MENU_PAD, -MENU_PAD - (i - 1) * MENU_ROW)
  row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
  row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  row.text:SetPoint("LEFT", 4, 0)
  row.line = row:CreateTexture(nil, "ARTWORK")
  row.line:SetHeight(1)
  row.line:SetPoint("LEFT")
  row.line:SetPoint("RIGHT")
  row.line:SetColorTexture(0.35, 0.35, 0.35, 1)
  row:SetScript("OnClick", function (self)
    local func = self.func
    menu:Hide()
    if func then func() end
  end)
  menu.rows[i] = row
  return row
end

local function OpenPlainMenu(generator)
  local entries = {}
  local root = {}
  function root.CreateTitle(_, text) entries[#entries + 1] = { text = text, title = true } end
  function root.CreateDivider() entries[#entries + 1] = { divider = true } end
  function root.CreateButton(_, text, func) entries[#entries + 1] = { text = text, func = func } end
  function root.CreateRadio(_, text, isSelected, setSelected, data)
    local color = isSelected(data) and "|cffdfba69" or "|cffffffff"
    entries[#entries + 1] = { text = color..text.."|r", func = function () setSelected(data) end }
  end
  generator(nil, root)
  if #entries == 0 then return end

  plainMenu = plainMenu or CreatePlainMenu()
  local menu, width = plainMenu, MENU_MIN_WIDTH
  for i, entry in ipairs(entries) do
    local row = PlainMenuRow(menu, i)
    row.func = entry.func
    row.text:SetFontObject(entry.title and "GameFontNormal" or "GameFontHighlight")
    row.text:SetText(entry.text or "")
    row.line:SetShown(entry.divider == true)
    row:SetEnabled(entry.func ~= nil)
    row:Show()
    width = math.max(width, row.text:GetStringWidth() + 8)
  end
  for i = #entries + 1, #menu.rows do menu.rows[i]:Hide() end
  menu:SetSize(width + MENU_PAD * 2, #entries * MENU_ROW + MENU_PAD * 2)
  local x, y = _G.GetCursorPosition()
  local scale = menu:GetEffectiveScale()
  menu:ClearAllPoints()
  menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
  menu:Show()
  menu:Raise()
end

---
-- A menu at the cursor: the game's, or with the controller UI Glass' own.
-- The generator gets a root with CreateTitle, CreateButton, CreateRadio,
-- CreateDivider.
function Hyperlinks.ContextMenu(owner, generator)
  if Hyperlinks.ControllerUI() then
    OpenPlainMenu(generator)
  elseif _G.MenuUtil and _G.MenuUtil.CreateContextMenu then
    _G.MenuUtil.CreateContextMenu(owner, generator)
  end
end

---
-- The menu of a person with the controller UI on, in place of the game's.
-- person: name (as shown), target (the character, nil if not in the game),
-- gameAccountID (a Battle.net friend's game), whisper and extra (functions;
-- extra adds its own entries to the menu)
function Hyperlinks.PersonMenu(person)
  OpenPlainMenu(function (_, root)
    root:CreateTitle(person.name or person.target or "?")
    if person.whisper then root:CreateButton(_G.WHISPER or "Whisper", person.whisper) end
    local party, friends = _G.C_PartyInfo, _G.C_FriendList
    local InviteFriend = _G.C_BattleNet and _G.C_BattleNet.InviteFriend
    if person.gameAccountID and InviteFriend then
      root:CreateButton(_G.PARTY_INVITE or "Invite", function () InviteFriend(person.gameAccountID) end)
    elseif person.target and party and party.InviteUnit then
      root:CreateButton(_G.PARTY_INVITE or "Invite", function () party.InviteUnit(person.target) end)
    end
    if person.target then
      if not person.bn and friends and friends.AddOrDelIgnore then
        local ignored = friends.IsOnIgnoredList and friends.IsOnIgnoredList(person.target)
        root:CreateButton(ignored and (_G.IGNORE_REMOVE or "Stop ignoring") or (_G.IGNORE or "Ignore"), function ()
          friends.AddOrDelIgnore(person.target)
        end)
      end
      root:CreateButton(_G.COPY_CHARACTER_NAME or "Copy Character Name", function ()
        Core:Dispatch(OpenCopy({ title = "Glass Forever: Copy name", text = person.target, height = 140 }))
      end)
    end
    if person.extra then person.extra(root) end
  end)
end

-- A right click on a name in the chat, with the controller UI on: true if
-- the link was a person's
local function ControllerNameMenu(link, text, chatFrame)
  if not Hyperlinks.ControllerUI() or _G.IsModifiedClick("CHATLINK") then return false end
  local kind, name, bnID = strsplit(":", link)
  if (kind ~= "player" and kind ~= "BNplayer") or not name or name == "" then return false end
  local person = {
    name = name,
    whisper = function () pcall(_G.SetItemRef, link, text, "LeftButton", chatFrame) end,
  }
  if kind == "player" then
    person.target = name
  else
    person.bn = true
    local BattleNet = _G.C_BattleNet
    local info = BattleNet and BattleNet.GetAccountInfoByID and BattleNet.GetAccountInfoByID(tonumber(bnID) or 0)
    local game = info and info.gameAccountInfo
    if game and game.isOnline and game.clientProgram == _G.BNET_CLIENT_WOW then
      person.gameAccountID = game.gameAccountID
    end
  end
  Hyperlinks.PersonMenu(person)
  return true
end

-- A click on an item, spell... with the controller UI on: its tooltip opened
-- here, as the game's way of opening it is followed by the controller UI too.
-- True if the link was one.
local function ControllerTooltip(link, text)
  if not Hyperlinks.ControllerUI() then return false end
  local kind = strmatch(link, "^(%a+):")
  if not linkTypes[kind] or kind == "battlepet" then return false end
  if _G.IsModifiedClick() then
    if _G.HandleModifiedItemClick then pcall(_G.HandleModifiedItemClick, text) end
    return true
  end
  local tooltip = _G.ItemRefTooltip
  if tooltip:IsShown() and tooltip.glassLink == link then
    tooltip:Hide() -- (a second click closes it)
    return true
  end
  tooltip.glassLink = link
  tooltip:SetOwner(UIParent, "ANCHOR_PRESERVE")
  if pcall(tooltip.SetHyperlink, tooltip, link) then tooltip:Show() else tooltip:Hide() end
  return true
end

---
-- Right click on a recipe someone linked from their profession window (e.g.
-- "[Alchemy: Greater Healing Potion]"): a menu to track it in the objective
-- tracker (its reagents show there), or stop tracking it. Returns false when
-- the game has no recipe tracking, so the click goes on as usual.
local function RecipeMenu(recipeID, text)
  local TradeSkill, MenuUtil = _G.C_TradeSkillUI, _G.MenuUtil
  if not (TradeSkill and TradeSkill.SetRecipeTracked and TradeSkill.IsRecipeTracked
    and MenuUtil and MenuUtil.CreateContextMenu) then
    return false
  end
  local name = type(text) == "string" and strmatch(text, "%[(.-)%]") or nil
  Hyperlinks.ContextMenu(nil, function (_, rootDescription)
    if name then rootDescription:CreateTitle(name) end
    local tracked = TradeSkill.IsRecipeTracked(recipeID, false)
    rootDescription:CreateButton(tracked and "Untrack Recipe" or "Track Recipe", function ()
      TradeSkill.SetRecipeTracked(recipeID, not tracked, false)
    end)
  end)
  return true
end

---
-- A community invite: the Communities window opens (to accept it there).
-- The game's own handling of the link, run by an addon, ends in a function
-- only the game may call, was blocked, and kept failing until a /reload.
-- True if the link was one.
function Hyperlinks.OpenClubTicket(link)
  if type(link) ~= "string" or (issecretvalue and issecretvalue(link)) then return false end
  if not strmatch(link, "^clubTicket:") then return false end
  local frame = _G.CommunitiesFrame
  if not (frame and frame:IsShown()) and _G.ToggleCommunitiesFrame then
    pcall(_G.ToggleCommunitiesFrame)
  end
  return true
end

function Hyperlinks:OnInitialize()
  self.state = {
    showingTooltip = nil
  }
end

function Hyperlinks:OnEnable()
  -- Custom hyperlink for [See what's new]
  _G.hooksecurefunc("SetItemRef", function(link)
    if type(link) ~= "string" or (issecretvalue and issecretvalue(link)) then return end
    local linkType, addon, param1 = strsplit(":", link)
    if linkType == "garrmission" and addon == "Glass" then
      if param1 == "opennews" then
        Core:Dispatch(OpenNews())
      end
    end
  end)

  Core:Subscribe(HYPERLINK_CLICK, function (payload)
    local link, text, button, chatFrame = unpack(payload)

    -- Web links made by Glass: open the copy window, the game can't open them
    local url = strmatch(link, "^glassurl:(.+)$")
    if url then
      Core:Dispatch(OpenCopy({ title = "Glass Forever: Copy link", text = url, height = 140 }))
      return
    end

    -- A timestamp (Messages > Timestamps): Shift+click writes its message in
    -- the chat box, a click opens it in the copy window
    local stamp = strmatch(link, "^glasstime:(%d+)$")
    if stamp then
      local text = Core:GetModule("TextProcessing"):StampText(stamp)
      if not text then return end
      if _G.IsShiftKeyDown() then
        local escaped = text:gsub("|", "||") -- (a "|" starts the game's text codes)
        local ChatUtil = _G.ChatFrameUtil
        local GetActive = (ChatUtil and ChatUtil.GetActiveWindow) or _G.ChatEdit_GetActiveWindow
        local active = GetActive and GetActive()
        if active then
          active:Insert(escaped)
        else
          local OpenChat = (ChatUtil and ChatUtil.OpenChat) or _G.ChatFrame_OpenChat
          if OpenChat then OpenChat(escaped) end
        end
      else
        Core:Dispatch(OpenCopy({ title = "Glass Forever: Copy message", text = text, height = 140 }))
      end
      return
    end

    if Hyperlinks.OpenClubTicket(link) then return end

    -- A linked recipe, right clicked: track it (see RecipeMenu)
    if button == "RightButton" then
      local recipeID = tonumber(strmatch(link, "^enchant:(%d+)"))
      if recipeID and RecipeMenu(recipeID, text) then return end
      if ControllerNameMenu(link, text, chatFrame) then return end
    end

    if ControllerTooltip(link, text) then return end

    -- Use global reference in case some addon has hooked into it for custom
    -- hyperlinks (e.g. Mythic Dungeon Tools, Prat)
    -- The game's chat window the link is in goes along (e.g. a whisper opens
    -- in its box), except for right clicks: the game would attach the menu to
    -- that window, which is hidden under Glass, and the menu didn't show.
    -- (marked while it runs: some menus opened from here are changed, below)
    self.fromGlass, self.clickLink, self.clickChatFrame = true, link, chatFrame
    local frameForGame = button ~= "RightButton" and chatFrame or nil
    local ok, problem = pcall(_G.SetItemRef, link, text, button, frameForGame)
    self.fromGlass = false
    if not ok then geterrorhandler()(problem) end
  end)

  -- "Copy Character Name" in a player's menu opened from the Glass chat: the
  -- game only lets its own menus put text on the clipboard, and blocked it
  -- with an error. Here it opens the Glass copy window instead, with the name
  -- selected (Ctrl+C). The game's own menus (e.g. on your target) are left
  -- as they are.
  local Menu, MenuUtil = _G.Menu, _G.MenuUtil
  local copyText = _G.COPY_CHARACTER_NAME
  if Menu and Menu.ModifyMenu and MenuUtil and MenuUtil.GetElementText and copyText then
    local function ChangeCopy(_, rootDescription, contextData)
      if not self.fromGlass or not rootDescription.EnumerateElementDescriptions then return end
      local name = contextData and contextData.name
      if type(name) ~= "string" then return end
      for _, description in rootDescription:EnumerateElementDescriptions() do
        if MenuUtil.GetElementText(description) == copyText and description.SetResponder then
          description:SetResponder(function ()
            Core:Dispatch(OpenCopy({ title = "Glass Forever: Copy name", text = name, height = 140 }))
          end)
        end
      end
    end
    for _, which in ipairs({ "FRIEND", "FRIEND_OFFLINE", "BN_FRIEND", "BN_FRIEND_OFFLINE", "CHAT_ROSTER",
      "PLAYER", "PARTY", "RAID_PLAYER", "GUILD", "GUILD_OFFLINE",
      "COMMUNITIES_WOW_MEMBER", "COMMUNITIES_GUILD_MEMBER" }) do
      Menu.ModifyMenu("MENU_UNIT_"..which, ChangeCopy)
    end
  end

  -- "Open in Separate Window": moves the channel to a new window, like "Move
  -- to New Window", and takes that window out of the dock, beside the chat
  -- (above it if there's no room on the right). Glass gives it its look.
  local OPEN_SEPARATE = "Open in Separate Window"
  local MOVE_TO_TAB = "Move to New Tab"
  local SEPARATE_WIDTH, SEPARATE_HEIGHT, SEPARATE_GAP = 380, 170, 30
  local function OpenSeparate(chatFrame, chatType, chatTarget)
    local dock = _G.GENERAL_CHAT_DOCK
    local before = {}
    for _, frame in ipairs(dock and dock.DOCKED_CHAT_FRAMES or {}) do before[frame] = true end
    _G.ChatFrameUtil.PopOutChat(chatFrame, chatType, chatTarget)

    local window
    for _, frame in ipairs(dock and dock.DOCKED_CHAT_FRAMES or {}) do
      if not before[frame] then window = frame end
    end
    if not window or not _G.FCF_UnDockFrame then return end

    _G.FCF_UnDockFrame(window)
    window:SetSize(SEPARATE_WIDTH, SEPARATE_HEIGHT)
    -- The size of the chat messages (a new window has the game's own); saved
    -- by the game, so it can still be changed from the tab menu
    if _G.FCF_SetChatWindowFontSize then
      _G.FCF_SetChatWindowFontSize(nil, window, Core.db.profile.messageFontSize)
    end

    -- Where the options say (Options > General > Separate windows), on the
    -- screen: a side without room falls back to above the chat
    local screenWidth, screenHeight = _G.UIParent:GetWidth(), _G.UIParent:GetHeight()
    local x, y = (screenWidth - SEPARATE_WIDTH) / 2, (screenHeight - SEPARATE_HEIGHT) / 2
    local glass = _G.GlassFrame
    local where = Core.db.profile.windowOpenPosition or "above"
    if where ~= "center" and glass and glass:GetRight() then
      local aboveX, aboveY = glass:GetLeft(), glass:GetTop() + SEPARATE_GAP
      if where == "right" then
        x, y = glass:GetRight() + SEPARATE_GAP, glass:GetBottom()
        if x + SEPARATE_WIDTH > screenWidth then x, y = aboveX, aboveY end
      elseif where == "left" then
        x, y = glass:GetLeft() - SEPARATE_GAP - SEPARATE_WIDTH, glass:GetBottom()
        if x < 0 then x, y = aboveX, aboveY end
      else
        x, y = aboveX, aboveY
      end
      -- Kept on the screen, with room on the left for the column of buttons
      -- beside the window (minimize...)
      local buttons = _G[window:GetName().."ButtonFrame"]
      local leftRoom = (buttons and buttons:GetWidth() or 30) + 4
      x = math.max(leftRoom, math.min(x, screenWidth - SEPARATE_WIDTH))
      y = math.max(0, math.min(y, screenHeight - SEPARATE_HEIGHT - 30))
    end
    window:ClearAllPoints()
    window:SetPoint("BOTTOMLEFT", _G.UIParent, "BOTTOMLEFT", x, y)
    -- Unlocked, so it can be moved straight away
    if _G.FCF_SetLocked then _G.FCF_SetLocked(window, false) end
    -- Its tab above it, as when a tab is dragged out of the dock
    if _G.FCF_SetTabPosition then _G.FCF_SetTabPosition(window, 0) end
    if _G.FCF_UpdateButtonSide then _G.FCF_UpdateButtonSide(window) end
    if _G.FCF_SavePositionAndDimensions then _G.FCF_SavePositionAndDimensions(window) end
  end

  -- "Move to New Window" in a channel's menu opened from the Glass chat: the
  -- game needs the chat window the channel was in (it copies its settings
  -- and moves the channel out of it), which the menu doesn't have here (see
  -- above). It's given that window.
  local moveText = _G.MOVE_TO_NEW_WINDOW
  local ChatFrameUtil = _G.ChatFrameUtil
  if Menu and Menu.ModifyMenu and MenuUtil and MenuUtil.GetElementText and moveText
    and ChatFrameUtil and ChatFrameUtil.PopOutChat then
    -- In a separate window that holds only this one channel (or kind of
    -- message), "Move to New Window" would move it back into the chat as a
    -- new tab and leave the window empty, and it could be done again and
    -- again: there it's greyed out, the channel already has its own window.
    local function HoldsOne(chatFrame)
      local count = 0
      for _, name in pairs(chatFrame.channelList or {}) do
        if name then count = count + 1 end
      end
      for _, kind in pairs(chatFrame.messageTypeList or {}) do
        -- ("CHANNEL": the game's own mark on windows that show channels)
        if kind and kind ~= "CHANNEL" then count = count + 1 end
      end
      return count <= 1
    end
    local function LoneChannel(owner, rootDescription, contextData)
      local chatFrame = contextData and contextData.chatFrame or owner
      local ui = Core:GetModule("UIManager", true)
      if not (chatFrame and ui and ui.IsSeparateWindow and ui:IsSeparateWindow(chatFrame)
        and HoldsOne(chatFrame) and rootDescription.EnumerateElementDescriptions) then
        return
      end
      for _, description in rootDescription:EnumerateElementDescriptions() do
        if MenuUtil.GetElementText(description) == moveText and description.SetEnabled then
          description:SetEnabled(false)
          if description.SetTooltip then
            description:SetTooltip(function (tooltip, element)
              _G.GameTooltip_SetTitle(tooltip, MenuUtil.GetElementText(element))
              _G.GameTooltip_AddNormalLine(tooltip, "This channel already has its own window.")
            end)
          end
        end
      end
    end

    Menu.ModifyMenu("MENU_CHAT_FRAME_CHANNEL", function (owner, rootDescription, contextData)
      if not self.fromGlass then
        local ok, problem = pcall(LoneChannel, owner, rootDescription, contextData)
        if not ok then geterrorhandler()(problem) end
        return
      end
      local chatFrame, link = self.clickChatFrame, self.clickLink
      if not chatFrame or type(link) ~= "string"
        or not rootDescription.EnumerateElementDescriptions then
        return
      end
      -- "channel:CHANNEL:2", "channel:GUILD"...
      local _, chatType, chatTarget = strsplit(":", link)
      if not chatType then return end
      chatType = strupper(chatType) -- the link has "channel", the game wants "CHANNEL"
      for _, description in rootDescription:EnumerateElementDescriptions() do
        if MenuUtil.GetElementText(description) == moveText and description.SetResponder then
          description:SetResponder(function ()
            ChatFrameUtil.PopOutChat(chatFrame, chatType, chatTarget)
          end)
          -- It opens a new tab in the chat (the separate window is the next
          -- option): named so
          if description.AddInitializer then
            description:AddInitializer(function (button)
              if button.fontString and button.fontString.SetTextToFit then
                button.fontString:SetTextToFit(MOVE_TO_TAB)
              end
            end)
          end
        end
      end

      -- The same, straight into a separate window beside the chat
      if rootDescription.CreateButton then
        local button = rootDescription:CreateButton(OPEN_SEPARATE, function ()
          OpenSeparate(chatFrame, chatType, chatTarget)
        end)
        if _G.FCF_CanOpenNewWindow and not _G.FCF_CanOpenNewWindow() and button.SetEnabled then
          button:SetEnabled(false)
        end
      end
    end)
  end

  Core:Subscribe(HYPERLINK_ENTER, function (payload)
    local link, text = unpack(payload)
    local t = string.match(link, "^(.-):")

    if linkTypes[t] then
      if t == "battlepet" then
        self.state.showingTooltip = BattlePetTooltip
        GameTooltip:SetOwner(UIParent, "ANCHOR_CURSOR")
        BattlePetToolTip_ShowLink(text)
      else
        self.state.showingTooltip = GameTooltip
        -- (the controller UI follows what this opens, like the menus above)
        if not Hyperlinks.ControllerUI() then ShowUIPanel(GameTooltip) end
        GameTooltip:SetOwner(UIParent, "ANCHOR_CURSOR")
        GameTooltip:SetHyperlink(link)
        GameTooltip:Show()
      end
    end
  end)

  Core:Subscribe(HYPERLINK_LEAVE, function (link)
    if self.state.showingTooltip then
      self.state.showingTooltip:Hide()
      self.state.showingTooltip = false
    end
  end)
end
