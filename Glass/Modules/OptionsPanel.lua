local Core, Constants = unpack(select(2, ...))
local OptionsPanel = Core:GetModule("OptionsPanel")

local LSM = Core.Libs.LSM

local OpenNews = Constants.ACTIONS.OpenNews
local OpenSpamWords = Constants.ACTIONS.OpenSpamWords
local UnlockMover = Constants.ACTIONS.UnlockMover
local UpdateConfig = Constants.ACTIONS.UpdateConfig

-- luacheck: push ignore 113
local CreateFrame = CreateFrame
local CreateFromMixins = CreateFromMixins
-- luacheck: pop

local TITLE = "Glass Forever"

----
-- OptionsPanel Module
--
-- Builds the Glass pages in the game's Options window (Options > AddOns) with
-- the game's own controls, so they look like the rest of the game's options.
-- If the game doesn't support this, the Config module falls back to the
-- AceConfig pages.

local profile = function () return Core.db.profile end
local defaults = Core.defaults.profile

local function RoundTo2(value)
  return math.floor(value * 100 + 0.5) / 100
end

-- Small helpers around the game's Settings API

local function Header(layout, text)
  if _G.CreateSettingsListSectionHeaderInitializer then
    local initializer = _G.CreateSettingsListSectionHeaderInitializer(text)
    layout:AddInitializer(initializer)
    return initializer
  end
end

-- A row with a label and a button in the current game style (red button with
-- a gold border), instead of the old Classic button the game uses by default
local function Button(layout, name, buttonText, onClick, tooltip)
  local Initializer = CreateFromMixins(
    _G.ScrollBoxFactoryInitializerMixin,
    _G.SettingsElementHierarchyMixin,
    _G.SettingsSearchableElementMixin
  )

  function Initializer:Init()
    _G.ScrollBoxFactoryInitializerMixin.Init(self, "SettingsListElementTemplate")
    self.data = { name = name, tooltip = tooltip }
    self:AddSearchTags(name, buttonText)
  end

  function Initializer:GetExtent()
    return 30
  end

  function Initializer:InitFrame(frame)
    frame:SetSize(280, 30)
    frame.data = self.data
    frame.Text:SetFontObject("GameFontNormal")
    frame.Text:SetText(name)
    frame.Text:SetPoint("LEFT", 37, 0)
    frame.Text:SetPoint("RIGHT", frame, "CENTER", -85, 0)

    if not frame.glassButton then
      frame.glassButton = Core.Components.CreateButton(frame)
      frame.glassButton:SetPoint("LEFT", frame, "CENTER", -80, 0)
    end

    local button = frame.glassButton
    button:SetText(buttonText)
    button:SetScript("OnClick", onClick)
    button:Show()
  end

  function Initializer:Resetter(frame)
    if frame.glassButton then
      frame.glassButton:Hide()
    end
  end

  local initializer = CreateFromMixins(Initializer)
  initializer:Init()
  layout:AddInitializer(initializer)
end

-- A setting stored in the Glass profile. configKey is the UpdateConfig event
-- to send after a change (nil if the setting is read when needed).
local function ProfileSetting(category, key, varType, name, configKey, round)
  return _G.Settings.RegisterProxySetting(
    category,
    "GLASS_"..key:upper(),
    varType,
    name,
    defaults[key],
    function () return profile()[key] end,
    function (value)
      if round then value = RoundTo2(value) end
      profile()[key] = value
      if configKey then
        Core:Dispatch(UpdateConfig(configKey))
      end
    end
  )
end

-- zeroLabel: shown instead of 0 (e.g. "Chat" for "same as the chat")
local function Slider(category, key, name, minValue, maxValue, step, tooltip, configKey, zeroLabel)
  local Settings = _G.Settings
  local decimals = step < 1
  local setting = ProfileSetting(category, key, Settings.VarType.Number, name, configKey, decimals)
  local options = Settings.CreateSliderOptions(minValue, maxValue, step)
  options:SetLabelFormatter(_G.MinimalSliderWithSteppersMixin.Label.Right, function (value)
    if zeroLabel and value == 0 then return zeroLabel end
    return decimals and RoundTo2(value) or value
  end)
  return Settings.CreateSlider(category, setting, options, tooltip)
end

local function Checkbox(category, key, name, tooltip, configKey)
  local Settings = _G.Settings
  local setting = ProfileSetting(category, key, Settings.VarType.Boolean, name, configKey)
  return Settings.CreateCheckbox(category, setting, tooltip)
end

local function Dropdown(category, setting, values, tooltip)
  local Settings = _G.Settings
  return Settings.CreateDropdown(category, setting, function ()
    local container = Settings.CreateControlTextContainer()
    for _, entry in ipairs(values()) do
      container:Add(entry[1], entry[2])
    end
    return container:GetData()
  end, tooltip)
end

-- Font list with scrolling: there can be many fonts, more than fit on screen.
-- key is the profile setting. With sameLabel, the list starts with an entry
-- that stores "" (e.g. "Same as messages").
local function FontDropdown(layout, key, label, tooltip, sameLabel)
  key = key or "font"
  label = label or "Font"

  local function Shown(value)
    if value == "" and sameLabel then return sameLabel end
    return value
  end

  local Initializer = CreateFromMixins(
    _G.ScrollBoxFactoryInitializerMixin,
    _G.SettingsElementHierarchyMixin,
    _G.SettingsSearchableElementMixin
  )

  function Initializer:Init()
    _G.ScrollBoxFactoryInitializerMixin.Init(self, "SettingsListElementTemplate")
    self.data = { name = label, tooltip = tooltip or "The font used throughout Glass Forever." }
    self:AddSearchTags(label)
  end

  function Initializer:GetExtent()
    return 26
  end

  function Initializer:InitFrame(frame)
    frame:SetSize(280, 26)
    frame.data = self.data
    frame.Text:SetFontObject("GameFontNormal")
    frame.Text:SetText(label)
    frame.Text:SetPoint("LEFT", 37, 0)
    frame.Text:SetPoint("RIGHT", frame, "CENTER", -85, 0)

    if not frame.glassFontDropdown then
      local dropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
      dropdown:SetPoint("LEFT", frame, "CENTER", -80, 0)
      dropdown:SetPoint("RIGHT", frame, "RIGHT", -20, 0)
      dropdown:SetHeight(26)
      frame.glassFontDropdown = dropdown
    end

    local dropdown = frame.glassFontDropdown
    dropdown:Show()
    dropdown:SetupMenu(function (_, rootDescription)
      rootDescription:SetScrollMode(300)
      -- A copy: LSM's list is shared with other addons
      local fonts = {}
      if sameLabel then
        table.insert(fonts, "")
      end
      for _, font in ipairs(LSM:List("font")) do
        table.insert(fonts, font)
      end
      for _, font in ipairs(fonts) do
        rootDescription:CreateRadio(
          Shown(font),
          function (value) return (profile()[key] or "") == value end,
          function (value)
            profile()[key] = value
            Core:Dispatch(UpdateConfig(key))
            dropdown:OverrideText(Shown(value))
          end,
          font
        )
      end
    end)
    dropdown:OverrideText(Shown(profile()[key] or ""))
  end

  function Initializer:Resetter(frame)
    if frame.glassFontDropdown then
      frame.glassFontDropdown:Hide()
    end
  end

  local initializer = CreateFromMixins(Initializer)
  initializer:Init()
  layout:AddInitializer(initializer)
end

----
-- Pages

local function BuildGeneral(category, layout)
  local Settings = _G.Settings

  Header(layout, "Info")
  Button(layout, "Version: "..Core.Version, "What's new", function ()
    Core:Dispatch(OpenNews())
  end, "Shows the version history.")
  Button(layout, "Move the chat", "Unlock frame", function ()
    Core:Dispatch(UnlockMover())
  end, "Unlocks the chat so it can be dragged to a new position. It can also be moved in Edit Mode.")

  Header(layout, "Appearance")
  FontDropdown(layout)

  local flagSetting = ProfileSetting(category, "fontFlags", Settings.VarType.String, "Font outline", "font")
  Dropdown(category, flagSetting, function ()
    return {
      { "", "None" },
      { "OUTLINE", "Outline" },
      { "OUTLINE, MONOCHROME", "Outline Monochrome" },
    }
  end, "The outline drawn around the text.")

  Header(layout, "Frame")
  Slider(category, "frameWidth", "Width", 100, 2000, 1, "The width of the chat.", "frameWidth")
  Slider(category, "frameHeight", "Height", 100, 1200, 1, "The height of the chat.", "frameHeight")

  Header(layout, "Alerts")
  Checkbox(category, "alertStyle", "Glass look for game alerts", "Gives achievement, loot, money, recipe and other game alerts the Glass background, gold accent line and font instead of their default art. The Battle.net alert always uses this style.")


  Header(layout, "Chat bubbles")
  Checkbox(category, "bubbleStyle", "Glass look", "Replaces the white speech bubbles above characters with the Glass style. The game does not allow addons to change bubbles in dungeons and raids.", "bubbleStyle")
  local lookSetting = ProfileSetting(category, "bubbleLook", Settings.VarType.String, "Style", "bubbleLook")
  Dropdown(category, lookSetting, function ()
    return {
      { "glass", "Glass" },
      { "solid", "Solid" },
      { "rounded", "Rounded" },
      { "underline", "Underline" },
    }
  end, "Glass: a dark background that fades out at the sides.\nSolid: a dark box.\nRounded: a dark box with rounded corners.\nUnderline: no background, only the text with a line beneath it.")
  local lineColorSetting = ProfileSetting(category, "bubbleLineColor", Settings.VarType.String, "Line color", "bubbleLineColor")
  Dropdown(category, lineColorSetting, function ()
    return {
      { "channel", "Channel color" },
      { "gold", "Gold" },
      { "white", "White" },
      { "none", "None" },
    }
  end, "The color of the accent line on the bubble. Channel color uses the color of the chat type: white for Say, red for Yell, blue for Party, and so on.")
  local linePositionSetting = ProfileSetting(category, "bubbleLinePosition", Settings.VarType.String, "Line position", "bubbleLinePosition")
  Dropdown(category, linePositionSetting, function ()
    return {
      { "top", "Top" },
      { "bottom", "Bottom" },
      { "left", "Left" },
    }
  end, "Where the accent line is placed. With the Underline style it is always below the text.")
  Checkbox(category, "bubbleTail", "Pointer", "Shows a small pointer below the bubble, toward the speaker. Not available with the Underline style.", "bubbleTail")
  Slider(category, "bubbleOpacity", "Background opacity", 0, 1, 0.05, "The opacity of the bubble background. Default is slightly darker than the chat background.", "bubbleOpacity", "Default")
  Slider(category, "bubbleFontSize", "Text size", 0, 30, 1, "The size of the bubble text. Default uses the game's size.", "bubbleFontSize", "Default")
  Slider(category, "bubblePadding", "Padding", 0, 20, 1, "The space around the text. Higher values make the bubble larger. Default uses the most compact size that still looks balanced.", "bubblePadding", "Default")
  Slider(category, "bubbleLift", "Height", 0, 80, 1, "Raises the bubble above its default position over the character.", "bubbleLift")
  local textColorSetting = ProfileSetting(category, "bubbleTextColor", Settings.VarType.String, "Text color", "bubbleTextColor")
  Dropdown(category, textColorSetting, function ()
    return {
      { "default", "Default" },
      { "white", "White" },
    }
  end, "The color of the bubble text. Default uses the game's color.")
  Checkbox(category, "bubbleShowName", "Speaker name", "Shows the speaker's name above the text, in their class color (gold for non-player characters).", "bubbleShowName")

  Header(layout, "Separate windows")
  Checkbox(category, "windowStyle", "Glass look", "Gives tabs dragged out of the chat the Glass style: no border, the Glass background on mouseover, and messages that fade out. When off, they use the default chat style.", "windowStyle")
  Checkbox(category, "windowMessageBackground", "Background on each message", "With the Glass style, each message gets its own background that fades out with it, as in the main chat, instead of one background behind the whole window.", "windowMessageBackground")
  local openSetting = ProfileSetting(category, "windowOpenPosition", Settings.VarType.String, "Open position")
  Dropdown(category, openSetting, function ()
    return {
      { "above", "Above the chat" },
      { "right", "Right of the chat" },
      { "left", "Left of the chat" },
      { "center", "Middle of the screen" },
    }
  end, "Where a window opened with \"Open in Separate Window\" (right-click a channel in the chat) appears. It opens unlocked so it can be moved right away.")

  Header(layout, "Chat buttons")
  Checkbox(category, "chatButtons", "Show chat buttons", "Shows the game's chat buttons (friends, channels and voice chat, emotes and languages) next to the chat. They appear and fade with the tab bar.", "chatButtons")
  local sideSetting = ProfileSetting(category, "chatButtonsSide", Settings.VarType.String, "Position", "chatButtonsSide")
  Dropdown(category, sideSetting, function ()
    return {
      { "left", "Left" },
      { "right", "Right" },
      { "topleft", "Top left" },
      { "topright", "Top right" },
      { "bottomleft", "Bottom left" },
      { "bottomright", "Bottom right" },
    }
  end, "Places the buttons in a column beside the chat, or in a row above or below it.")
  Slider(category, "chatButtonsOffsetX", "Horizontal offset", -50, 50, 1, "Fine-tunes the position of the buttons, in pixels. Positive values move them right.", "chatButtonsSide")
  Slider(category, "chatButtonsOffsetY", "Vertical offset", -50, 50, 1, "Fine-tunes the position of the buttons, in pixels. Positive values move them up.", "chatButtonsSide")
end

local function BuildEditBox(category, layout)
  local Settings = _G.Settings

  Header(layout, "Appearance")
  local styleSetting = ProfileSetting(category, "editBoxStyle", Settings.VarType.String, "Style", "editBoxStyle")
  Dropdown(category, styleSetting, function ()
    return { { "minimal", "Minimal" }, { "solid", "Solid" }, { "framed", "Framed" } }
  end, "Minimal: fades out at the ends like the messages, with a thin line in the color of the current chat type (Say, Party, Whisper...).\nSolid: a plain dark box.\nFramed: rounded corners with a border in the chat type's color.")
  Slider(category, "editBoxFontSize", "Font size", 6, 48, 1, "The text size in the edit box.", "editBoxFontSize")
  Slider(category, "editBoxBackgroundOpacity", "Background opacity", 0, 1, 0.05, "The opacity of the edit box background.", "editBoxBackgroundOpacity")

  Header(layout, "Position")
  local positionSetting = Settings.RegisterProxySetting(
    category, "GLASS_EDITBOX_POSITION", Settings.VarType.String, "Position",
    defaults.editBoxAnchor.position,
    function () return profile().editBoxAnchor.position end,
    function (value)
      local anchor = profile().editBoxAnchor
      anchor.position = value
      anchor.yOfs = value == "ABOVE" and 5 or -5
      Core:Dispatch(UpdateConfig("editBoxAnchor"))
    end
  )
  Dropdown(category, positionSetting, function ()
    return { { "ABOVE", "Above the chat" }, { "BELOW", "Below the chat" } }
  end, "Where the edit box appears.")

  local offsetSetting = Settings.RegisterProxySetting(
    category, "GLASS_EDITBOX_OFFSET", Settings.VarType.Number, "Vertical offset",
    defaults.editBoxAnchor.yOfs,
    function () return profile().editBoxAnchor.yOfs end,
    function (value)
      profile().editBoxAnchor.yOfs = value
      Core:Dispatch(UpdateConfig("editBoxAnchor"))
    end
  )
  local offsetOptions = Settings.CreateSliderOptions(-30, 30, 1)
  offsetOptions:SetLabelFormatter(_G.MinimalSliderWithSteppersMixin.Label.Right, function (value) return value end)
  Settings.CreateSlider(category, offsetSetting, offsetOptions, "The space between the chat and the edit box.")
end

local function BuildMessages(category, layout)
  Header(layout, "Appearance")
  Slider(category, "messageFontSize", "Font size", 6, 48, 1, "The text size of chat messages.", "messageFontSize")
  Slider(category, "chatBackgroundOpacity", "Background opacity", 0, 1, 0.05, "The opacity of the message background.", "chatBackgroundOpacity")
  Checkbox(category, "messageBackgroundFull", "Full-width background", "Keeps the background at full opacity to the end of each message instead of fading it out over the right half.", "messageBackgroundFull")
  Checkbox(category, "topFade", "Fade at the top", "Messages fade out as they reach the top edge of the chat instead of being cut off.", "topFade")
  Slider(category, "messageLeading", "Leading", 0, 10, 1, "The space between the lines of a message.", "messageLeading")
  Slider(category, "messageLinePadding", "Line padding", 0, 2, 0.05, "The space around each message.", "messageLinePadding")

  Header(layout, "Animations")
  Checkbox(category, "messageFade", "Fade out", "Messages fade out after a period of inactivity. Turn off to keep them visible at all times.", "messageFade")
  Slider(category, "chatHoldTime", "Fade out delay", 1, 180, 1, "The number of seconds before messages fade out.", "chatHoldTime")
  Checkbox(category, "chatShowOnMouseOver", "Show on mouse over", "Shows faded messages again while the mouse is over the chat.")
  Slider(category, "chatFadeInDuration", "Fade in duration", 0, 10, 0.05, "How long messages take to fade in, in seconds.", "chatFadeInDuration")
  Slider(category, "chatFadeOutDuration", "Fade out duration", 0, 10, 0.05, "How long messages take to fade out, in seconds.", "chatFadeOutDuration")
  Slider(category, "chatSlideInDuration", "Slide in duration", 0, 5, 0.05, "How long new messages take to slide in, in seconds. Set to 0 to turn the animation off.")

  Header(layout, "Spam filter")
  Checkbox(category, "spamFilter", "Hide spam", "Hides messages that contain any of the blocked words, such as gold seller advertisements. Applies to new messages.")
  Button(layout, "Blocked words", "Edit list", function ()
    Core:Dispatch(OpenSpamWords())
  end, "The words and phrases that hide a message. A few common gold seller phrases are included; add or remove entries as needed.")

  Header(layout, "Miscellaneous")
  Checkbox(category, "indentWordWrap", "Indent on line wrap", "Indents the following lines when a message wraps beyond a single line.", "indentWordWrap")
  Checkbox(category, "shortChannelNames", "Short channel names", "Shows [1] instead of [1. General], [P] instead of [Party], and so on. Applies to new messages.")
  local emoteSetting = ProfileSetting(category, "emoteStyle", _G.Settings.VarType.String, "Emotes", "emoteStyle")
  Dropdown(category, emoteSetting, function ()
    return {
      { "glass", "Glass (gold outlines)" },
      { "classic", "Classic (yellow faces)" },
      { "off", "Off (text)" },
    }
  end, "Shows emoticons such as :) :( :D ;) :P :O :| :/ xD <3 </3 D: :S :* B) :'( >:( ^^ -_- o.O :3 T_T :$ as small icons. Only players using Glass see the icons; others see the text. Applies to new messages.")
  Checkbox(category, "emoteButton", "Emote button", "Adds a button at the right of the edit box to pick an emote. Emotes are still shown in the chat without it.", "emoteButton")
  local timeSetting = ProfileSetting(category, "timestamps", _G.Settings.VarType.String, "Timestamps")
  Dropdown(category, timeSetting, function ()
    return {
      { "off", "Off" },
      { "hm", "17:49" },
      { "hms", "17:49:05" },
    }
  end, "Shows the time each message arrived. Click the time to copy the message, or Shift-click it to place the message in the edit box (nothing is sent). Applies to new messages.")
  Checkbox(category, "chatClassIcons", "Class icons", "Shows a class icon before player names. Applies to new messages.")
  Checkbox(category, "chatRaceIcons", "Race icons", "Shows a race icon before player names, where the game provides one. Applies to new messages.")
  Checkbox(category, "chatLevels", "Levels", "Shows a player's level before their name, for example \"[60] [Aehya]\", colored by difficulty relative to your level. Only known levels are shown: your group, guild and friends, your target, players under the mouse or with a visible nameplate, and /who results. Applies to new messages.", "chatLevels")
  Checkbox(category, "firstNamesOnly", "First names only", "Shows \"Aehya\" instead of \"Aehya Bfc\" for shorter names in the chat. Whispers are still sent to the full name. Applies to new messages.")
  Checkbox(category, "keepHistory", "Keep chat history", "Saves the last 50 messages of each tab and restores them when you log back in.")
  Checkbox(category, "arrowKeyHistory", "Arrow key history", "The Up and Down arrow keys in the edit box cycle through previously sent lines without holding Alt, including those from before a logout or /reload.")
  Checkbox(category, "mouseOverTooltips", "Link tooltips", "Shows a tooltip when the mouse is over a link in the chat.")
  Slider(category, "iconTextureYOffset", "Icon vertical offset", 0, 12, 1, "Adjust this if icons in the text are not vertically centered.")
end

-- A list that scrolls when it's long (like the font list), instead of the
-- game's list that spreads over the whole screen. values() gives
-- { value, shown name } pairs; configKey is sent after a change.
local function ScrollDropdown(layout, key, label, tooltip, values, configKey)
  local function Shown(value)
    for _, entry in ipairs(values()) do
      if entry[1] == value then return entry[2] end
    end
    return value
  end

  local Initializer = CreateFromMixins(
    _G.ScrollBoxFactoryInitializerMixin,
    _G.SettingsElementHierarchyMixin,
    _G.SettingsSearchableElementMixin
  )

  function Initializer:Init()
    _G.ScrollBoxFactoryInitializerMixin.Init(self, "SettingsListElementTemplate")
    self.data = { name = label, tooltip = tooltip }
    self:AddSearchTags(label)
  end

  function Initializer:GetExtent()
    return 26
  end

  function Initializer:InitFrame(frame)
    frame:SetSize(280, 26)
    frame.data = self.data
    frame.Text:SetFontObject("GameFontNormal")
    frame.Text:SetText(label)
    frame.Text:SetPoint("LEFT", 37, 0)
    frame.Text:SetPoint("RIGHT", frame, "CENTER", -85, 0)

    if not frame.glassScrollDropdown then
      local dropdown = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
      dropdown:SetPoint("LEFT", frame, "CENTER", -80, 0)
      dropdown:SetPoint("RIGHT", frame, "RIGHT", -20, 0)
      dropdown:SetHeight(26)
      frame.glassScrollDropdown = dropdown
    end

    local dropdown = frame.glassScrollDropdown
    dropdown:Show()
    dropdown:SetupMenu(function (_, rootDescription)
      rootDescription:SetScrollMode(300)
      for _, entry in ipairs(values()) do
        rootDescription:CreateRadio(
          entry[2],
          function (value) return profile()[key] == value end,
          function (value)
            profile()[key] = value
            Core:Dispatch(UpdateConfig(configKey or key))
            dropdown:OverrideText(Shown(value))
          end,
          entry[1]
        )
      end
    end)
    dropdown:OverrideText(Shown(profile()[key]))
  end

  function Initializer:Resetter(frame)
    if frame.glassScrollDropdown then
      frame.glassScrollDropdown:Hide()
    end
  end

  local initializer = CreateFromMixins(Initializer)
  initializer:Init()
  layout:AddInitializer(initializer)
end

local function BuildWhispers(category, layout)
  local Settings = _G.Settings

  local Whispers = Core:GetModule("Whispers")
  local modeSetting = Settings.RegisterProxySetting(
    category,
    "GLASS_WHISPERMODE",
    Settings.VarType.String,
    "Show whispers in",
    "separate",
    function () return Whispers:GetMode() end,
    function (value) Whispers:SetMode(value) end
  )
  Whispers.modeSetting = modeSetting
  Dropdown(category, modeSetting, function () return Whispers.MODES end,
    "Choose where whispers appear.\n\nSeparate windows: a window for each conversation.\nSingle window: one window with a tab for each conversation. Right-click a tab for the player menu, middle-click to close it, and use the mouse wheel to scroll through the tabs.\nSeparate chat tabs: a chat tab for each conversation, opened when a whisper arrives or is sent.\nGeneral chat: together with the other messages.\nSingle chat tab: one Whispers tab for all conversations.\n\nWhile the windows are in use, an icon next to the tab bar shows the unread conversations. Click it for the list, or right-click it to change this option.")

  -- Options that only do something with some of the choices
  local function OnlyWith(initializer, ...)
    if not (initializer and initializer.AddShownPredicate) then return end
    local modes = {}
    for _, mode in ipairs({ ... }) do modes[mode] = true end
    initializer:AddShownPredicate(function () return modes[Whispers:GetMode()] == true end)
  end
  OnlyWith(Checkbox(category, "whisperTabs", "Also show in chat tabs", "Whispers are also shown in chat tabs set to display whispers (right-click a tab > Settings), never in General. Applies to new messages.", "whisperTabs"), "separate", "one")
  OnlyWith(Checkbox(category, "whisperAutoOpen", "Open automatically", "Opens the whisper window as soon as a new whisper arrives, instead of waiting for you to click the whisper icon."), "separate", "one")
  OnlyWith(Checkbox(category, "whisperLocked", "Lock the window", "Locks the whisper window in place: it cannot be moved by dragging and the resize handle is hidden.", "whisperLocked"), "one")

  local nameColorSetting = ProfileSetting(category, "whisperNameColor", Settings.VarType.String, "Name color", "whisperText")
  Dropdown(category, nameColorSetting, function ()
    return {
      { "auto", "Auto" },
      { "gold", "Gold" },
      { "class", "Class color" },
      { "whisper", "Whisper color" },
    }
  end, "The color of names in the whisper list and the whisper windows. Auto uses gold, or the class color with the Glass look. In the list, conversations with unread messages always use the whisper color with a soft glow.")

  ScrollDropdown(layout, "whisperSound", "Sound", "Plays a sound when a whisper arrives, in addition to the game's own. Selecting a sound previews it. Sounds shared by other addons (SharedMedia) are included.", function ()
    return Core:GetModule("Whispers"):SoundChoices()
  end, "whisperSound")

  Header(layout, "Whisper icon")
  local iconSetting = ProfileSetting(category, "whisperIconStyle", Settings.VarType.String, "Icon", "whisperIcon")
  Dropdown(category, iconSetting, function ()
    return {
      { "envelope", "Envelope" },
      { "bubble", "Speech bubble" },
      { "bubbles", "Two speech bubbles" },
    }
  end, "The icon that shows the number of conversations with unread whispers.")
  local positionSetting = ProfileSetting(category, "whisperIconPosition", Settings.VarType.String, "Position", "whisperIcon")
  Dropdown(category, positionSetting, function ()
    return {
      { "barRight", "Right of the tab bar" },
      { "barInside", "End of the tab bar" },
      { "barLeft", "Left of the tab bar" },
      { "aboveRight", "Above the chat, right" },
      { "aboveLeft", "Above the chat, left" },
    }
  end, "Where the icon is placed. End of the tab bar places it inside the bar on the right, where it may cover the last tab when there are many.")
  Slider(category, "whisperIconSize", "Size", 12, 32, 1, "The size of the icon.", "whisperIcon")
  local animationSetting = ProfileSetting(category, "whisperIconAnimation", Settings.VarType.String, "Animation", "whisperIconAnimation")
  Dropdown(category, animationSetting, function ()
    return {
      { "shake", "Shake" },
      { "pulse", "Pulse" },
      { "bounce", "Bounce" },
      { "spin", "Spin" },
      { "none", "None" },
    }
  end, "The animation played by the icon when a whisper arrives. Selecting one previews it.")
  local colorSetting = ProfileSetting(category, "whisperIconColor", Settings.VarType.String, "Color", "whisperIcon")
  Dropdown(category, colorSetting, function ()
    return {
      { "gold", "Gold" },
      { "whisper", "Whisper color" },
      { "white", "White" },
      { "silver", "Silver" },
    }
  end, "The color of the icon when there are no unread whispers. With unread whispers it uses the whisper color and pulses.")
  Checkbox(category, "whisperIconKeep", "Keep visible while unread", "Keeps the icon on screen while a whisper is unread, even when the tab bar fades out.", "whisperIcon")
  Slider(category, "whisperListOpacity", "List background opacity", 0, 1, 0.05, "The opacity of the background of the whisper list.", "whisperIcon")
  Slider(category, "whisperIconOffsetX", "Horizontal offset", -1500, 1500, 1, "Moves the icon, in pixels. Positive values move it right. The icon can also be moved with Shift-drag.", "whisperIcon")
  Slider(category, "whisperIconOffsetY", "Vertical offset", -1000, 1000, 1, "Moves the icon, in pixels. Positive values move it up. The icon can also be moved with Shift-drag.", "whisperIcon")

  Header(layout, "Windows")
  local lookSetting = ProfileSetting(category, "whisperLook", Settings.VarType.String, "Look", "whisperLook")
  Dropdown(category, lookSetting, function ()
    return {
      { "boxes", "Phone chat" },
      { "chat", "Glass" },
    }
  end, "Phone chat: received messages on the left and your own on the right, each in a box with its time.\nGlass: lines in the style of the Glass chat (\"time Name: message\") with the chat's fading background.\nOptions set to Auto follow this choice.")
  local styleSetting = ProfileSetting(category, "whisperWindowStyle", Settings.VarType.String, "Background", "whisperWindowOpacity")
  Dropdown(category, styleSetting, function ()
    return {
      { "auto", "Auto" },
      { "rounded", "Rounded corners" },
      { "solid", "Square" },
      { "fade", "Fading edges" },
      { "none", "None" },
    }
  end, "The style of the whisper window background. Auto uses rounded corners, or no background with the Glass look. Fading edges fades out to the left and right, like the chat.")
  local bgColorSetting = ProfileSetting(category, "whisperWindowColor", Settings.VarType.String, "Background color", "whisperWindowOpacity")
  Dropdown(category, bgColorSetting, function ()
    return {
      { "dark", "Dark gray" },
      { "black", "Black" },
      { "brown", "Dark brown" },
      { "blue", "Dark blue" },
      { "purple", "Dark purple" },
    }
  end, "The color of the whisper window background.")
  Slider(category, "whisperWindowOpacity", "Background opacity", 0, 1, 0.05, "The opacity of the whisper window background.", "whisperWindowOpacity")

  -- Only shown with the Phone chat look (they do nothing with the Glass look)
  local function PhoneOnly(initializer)
    if initializer and initializer.AddShownPredicate then
      initializer:AddShownPredicate(function () return Core.db.profile.whisperLook ~= "chat" end)
    end
  end
  PhoneOnly(Header(layout, "Phone chat"))
  local function BubbleColors()
    return {
      { "whisper", "Whisper color" },
      { "dark", "Dark gray" },
      { "black", "Black" },
      { "gold", "Gold" },
      { "blue", "Blue" },
      { "green", "Green" },
      { "purple", "Purple" },
      { "red", "Red" },
    }
  end
  local theirsSetting = ProfileSetting(category, "whisperBubbleTheirs", Settings.VarType.String, "Their messages", "whisperText")
  PhoneOnly(Dropdown(category, theirsSetting, BubbleColors, "The box color of received messages."))
  local yoursSetting = ProfileSetting(category, "whisperBubbleYours", Settings.VarType.String, "Your messages", "whisperText")
  PhoneOnly(Dropdown(category, yoursSetting, BubbleColors, "The box color of your own messages."))
  PhoneOnly(Slider(category, "whisperBubbleOpacity", "Box opacity", 0, 1, 0.05, "The opacity of the message boxes.", "whisperText"))
  local shapeSetting = ProfileSetting(category, "whisperBubbleShape", Settings.VarType.String, "Box corners", "whisperText")
  PhoneOnly(Dropdown(category, shapeSetting, function ()
    return {
      { "round", "Rounded" },
      { "square", "Square" },
    }
  end, "The corner style of the message boxes."))
  -- A new look: the list shown again, with or without these
  if Settings.SetOnValueChangedCallback and lookSetting.GetVariable then
    Settings.SetOnValueChangedCallback(lookSetting:GetVariable(), function ()
      C_Timer.After(0, function ()
        if _G.SettingsInbound and _G.SettingsInbound.RepairDisplay then _G.SettingsInbound.RepairDisplay() end
      end)
    end)
  end

  Header(layout, "Text")
  FontDropdown(layout, "whisperFont", "Font", "The font used in the whisper windows.", "Default")
  Slider(category, "whisperFontSize", "Font size", 0, 24, 1, "The text size in the whisper windows. Default uses the size of the chat messages.", "whisperFontSize", "Default")
  local flagSetting = ProfileSetting(category, "whisperFontFlags", Settings.VarType.String, "Font outline", "whisperFont")
  Dropdown(category, flagSetting, function ()
    return {
      { "same", "Default" },
      { "", "None" },
      { "OUTLINE", "Outline" },
      { "THICKOUTLINE", "Thick outline" },
    }
  end, "The outline drawn around the text in the whisper windows.")
  local colorSetting = ProfileSetting(category, "whisperTextColor", Settings.VarType.String, "Text color", "whisperText")
  Dropdown(category, colorSetting, function ()
    return {
      { "auto", "Auto" },
      { "whisper", "Whisper color" },
      { "white", "White" },
      { "silver", "Silver" },
      { "gold", "Gold" },
    }
  end, "The color of messages in the whisper windows. Auto uses white, or the whisper color with the Glass look. Whisper color uses the game's whisper pink (blue for Battle.net friends).")
  Checkbox(category, "whisperShowNames", "Show names", "Shows \"Name:\" before each message.", "whisperText")
  local timeSetting = ProfileSetting(category, "whisperTimestamps", Settings.VarType.String, "Timestamps", "whisperText")
  Dropdown(category, timeSetting, function ()
    return {
      { "auto", "Auto" },
      { "chat", "Same as the chat" },
      { "off", "Off" },
      { "hm", "17:49" },
      { "hms", "17:49:05" },
    }
  end, "Shows the time each message arrived. Auto uses 17:49, or the chat's setting with the Glass look.")
end

local function BuildTabs(category, layout)
  local Settings = _G.Settings

  Header(layout, "Style")
  local styleSetting = ProfileSetting(category, "tabStyle", Settings.VarType.String, "Tab style", "tabStyle")
  Dropdown(category, styleSetting, function ()
    return {
      { "minimal", "Minimal" },
      { "framed", "Framed" },
      { "solid", "Solid" },
      { "underline", "Underline" },
      { "pill", "Pill" },
      { "glossy", "Glossy" },
      { "classic", "Classic" },
    }
  end, "Minimal: names only, with a line under the selected tab.\nFramed: a rounded background with a bronze border.\nSolid: filled tabs, with the selected tab in the accent color.\nUnderline: a bar under the selected tab.\nPill: capsule-shaped tabs.\nGlossy: raised, glossy buttons.\nClassic: the game's default tabs.")

  local accentSetting = ProfileSetting(category, "tabAccent", Settings.VarType.String, "Accent color", "tabAccent")
  Dropdown(category, accentSetting, function ()
    return {
      { "default", "Style default" },
      { "bronze", "Bronze" },
      { "gold", "Gold" },
      { "cyan", "Cyan" },
      { "silver", "Silver" },
      { "green", "Green" },
      { "purple", "Purple" },
      { "red", "Red" },
      { "class", "Class color" },
    }
  end, "The color of the selected tab's border, bar, line or background, depending on the style. Class color uses your character's class color.")

  local lineAnimSetting = ProfileSetting(category, "tabLineAnimation", Settings.VarType.String, "Selected tab animation", "tabLineAnimation")
  Dropdown(category, lineAnimSetting, function ()
    return {
      { "slide", "Slide" },
      { "grow", "Grow" },
      { "off", "Off" },
    }
  end, "The animation played when another tab is selected.\nSlide: the line (Minimal) or bar (Underline) slides from the previous tab to the new one.\nGrow: it expands from the center of the new tab.\nFramed, Solid, Pill and Glossy crossfade between tabs with either option.\nOff: no animation.")

  Header(layout, "Text")
  FontDropdown(layout, "tabFont", "Font", "The font used for tab names.", "Default")
  Slider(category, "tabFontSize", "Font size", 6, 32, 1, "The text size of tab names.", "tabFontSize")
  local textColorSetting = ProfileSetting(category, "tabTextColor", Settings.VarType.String, "Name color", "tabTextColor")
  Dropdown(category, textColorSetting, function ()
    return {
      { "auto", "Auto" },
      { "gold", "Gold" },
      { "white", "White" },
      { "silver", "Silver" },
      { "dark", "Dark" },
    }
  end, "The color of tab names. Auto uses gold; with the Solid style the selected tab uses a color that contrasts with its background. Whisper tabs keep the whisper color.")

  Header(layout, "Tab bar")
  local positionSetting = ProfileSetting(category, "tabBarPosition", _G.Settings.VarType.String, "Position", "tabBarPosition")
  Dropdown(category, positionSetting, function ()
    return { { "top", "Above the messages" }, { "bottom", "Below the messages" } }
  end, "Where the tab bar is placed.")
  local alignSetting = ProfileSetting(category, "tabAlign", _G.Settings.VarType.String, "Alignment", "tabAlign")
  Dropdown(category, alignSetting, function ()
    return { { "left", "Left" }, { "center", "Center" }, { "right", "Right" } }
  end, "The alignment of the tabs within the tab bar.")
  Checkbox(category, "showCombatLog", "Combat Log", "Shows the Combat Log and its tab. Turn off to hide them, also when the Combat Log is a separate window. If the Combat Log is open, its tab is hidden once another tab is selected.", "showCombatLog")
  Checkbox(category, "tabBarFade", "Fade out", "The tab bar fades out with the chat after a period of inactivity. Turn off to keep it visible at all times.", "tabBarFade")
  Slider(category, "tabBarOffsetX", "Horizontal offset", -100, 100, 1, "Moves the tab bar, in pixels. Positive values move it right.", "tabBarOffsetX")
  Slider(category, "tabBarOffsetY", "Vertical offset", -50, 50, 1, "Moves the tab bar, in pixels. Positive values move it up.", "tabBarOffsetY")
  Slider(category, "tabBarHeight", "Height", 14, 48, 1, "The height of the tab bar.", "tabBarHeight")
  Slider(category, "tabPadding", "Spacing", 2, 40, 1, "The space around each tab name. Higher values make the tabs wider.", "tabPadding")
  Slider(category, "tabBarOpacity", "Background opacity", 0, 1, 0.05, "The opacity of the tab bar background.", "tabBarOpacity")
  Checkbox(category, "tabBarBackgroundFull", "Full-width background", "Keeps the background at full opacity to the end of the tab bar instead of fading it out over the right half.", "tabBarBackgroundFull")

  Header(layout, "Alerts")
  Checkbox(category, "tabAlerts", "Highlight new messages", "When a guild, party, raid or whisper message arrives in a tab that is not selected, the tab glows in the color of the chat type and the tab bar is shown for a few seconds.")
  Checkbox(category, "tabUnreadCount", "Unread count", "Shows the number of messages received since a tab was last viewed, next to its name.", "tabUnreadCount")
end

----
-- Profile as text (Profiles page): Export shows the active profile as one
-- line of text to copy and share; Import reads such a line back into the
-- active profile. Only letters and digits, so it survives being pasted
-- anywhere; reading it never runs any code.
local EXPORT_PREFIX = "GlassForever1:"
local MAX_DEPTH = 10

local function Hex(text)
  return (text:gsub(".", function (c) return string.format("%02x", c:byte()) end))
end

local function Serialize(value, out, depth)
  local kind = type(value)
  if kind == "string" then
    out[#out + 1] = "s"..Hex(value)..";"
  elseif kind == "number" then
    out[#out + 1] = "n"..Hex(tostring(value))..";"
  elseif kind == "boolean" then
    out[#out + 1] = value and "T" or "F"
  elseif kind == "table" and depth < MAX_DEPTH then
    out[#out + 1] = "{"
    for key, inner in pairs(value) do
      local keyKind, innerKind = type(key), type(inner)
      if (keyKind == "string" or keyKind == "number")
        and (innerKind == "string" or innerKind == "number" or innerKind == "boolean" or innerKind == "table") then
        Serialize(key, out, depth + 1)
        Serialize(inner, out, depth + 1)
      end
    end
    out[#out + 1] = "}"
  end
end

local function ExportProfile()
  local out = {}
  Serialize(Core.db.profile, out, 0)
  return EXPORT_PREFIX..table.concat(out)
end

-- Reads one value from position i; returns it and the next position, or nil
local function Parse(text, i, depth)
  local c = text:sub(i, i)
  if c == "s" or c == "n" then
    local stop = text:find(";", i + 1, true)
    local hex = stop and text:sub(i + 1, stop - 1)
    if not hex or #hex % 2 == 1 or hex:find("[^%x]") then return nil end
    local raw = hex:gsub("%x%x", function (h) return string.char(tonumber(h, 16)) end)
    if c == "n" then
      local number = tonumber(raw)
      if not number then return nil end
      return number, stop + 1
    end
    return raw, stop + 1
  elseif c == "T" then
    return true, i + 1
  elseif c == "F" then
    return false, i + 1
  elseif c == "{" and depth < MAX_DEPTH then
    local result = {}
    i = i + 1
    while text:sub(i, i) ~= "}" do
      if i > #text then return nil end
      local key, nextI = Parse(text, i, depth + 1)
      if key == nil or (type(key) ~= "string" and type(key) ~= "number") then return nil end
      local inner
      inner, nextI = Parse(text, nextI, depth + 1)
      if inner == nil then return nil end
      result[key] = inner
      i = nextI
    end
    return result, i + 1
  end
  return nil
end

local function ImportProfile(text)
  text = (text or ""):gsub("%s", "")
  if text:sub(1, #EXPORT_PREFIX) ~= EXPORT_PREFIX then return false end
  local data, nextI = Parse(text, #EXPORT_PREFIX + 1, 0)
  if type(data) ~= "table" or nextI ~= #text + 1 then return false end
  local profile = Core.db.profile
  for key in pairs(profile) do profile[key] = nil end -- back to the defaults
  for key, value in pairs(data) do profile[key] = value end
  return true
end

local importWindow
local function OpenImport()
  if not importWindow then
    local frame = CreateFrame("Frame", "GlassImportFrame", _G.UIParent, "DefaultPanelFlatTemplate")
    frame:SetSize(520, 220)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetToplevel(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    table.insert(_G.UISpecialFrames, "GlassImportFrame")
    frame:SetTitle("Glass Forever: Import profile")
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("TOPLEFT", 7, -3)
    bg:SetPoint("BOTTOMRIGHT", -3, 3)
    bg:SetColorTexture(0.08, 0.08, 0.08, 1)
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetFrameLevel((frame.TitleContainer or frame):GetFrameLevel() + 10)
    close:SetPoint("TOPRIGHT")
    local hint = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 18, -34)
    hint:SetPoint("TOPRIGHT", -18, -34)
    hint:SetJustifyH("LEFT")
    hint:SetText("Paste a profile (Ctrl+V). It replaces the settings of the active profile.")
    local scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 18, -56)
    scroll:SetPoint("BOTTOMRIGHT", -36, 44)
    local input = CreateFrame("EditBox", nil, scroll)
    input:SetMultiLine(true)
    input:SetAutoFocus(false)
    input:SetFontObject("ChatFontNormal")
    input:SetWidth(scroll:GetWidth())
    input:SetScript("OnEscapePressed", function () frame:Hide() end)
    scroll:SetScrollChild(input)
    scroll:SetScript("OnSizeChanged", function (_, width) input:SetWidth(width) end)
    local status = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    status:SetPoint("BOTTOMLEFT", 18, 18)
    local apply = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    apply:SetSize(120, 22)
    apply:SetPoint("BOTTOMRIGHT", -14, 12)
    apply:SetText("Import")
    apply:SetScript("OnClick", function ()
      if ImportProfile(input:GetText()) then
        frame:Hide()
        _G.StaticPopup_Show("GLASS_PROFILE_IMPORTED")
      else
        status:SetText("|cffff6060That isn't a Glass Forever profile.|r")
      end
    end)
    frame.input, frame.status = input, status
    importWindow = frame
  end
  importWindow.input:SetText("")
  importWindow.status:SetText("")
  importWindow:Show()
  importWindow.input:SetFocus()
end

_G.StaticPopupDialogs["GLASS_PROFILE_IMPORTED"] = {
  text = "Glass Forever: profile imported. Reload the interface to use it?",
  button1 = _G.ACCEPT or "Reload",
  button2 = _G.CANCEL or "Later",
  OnAccept = function () _G.ReloadUI() end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

-- "Create profile": asks for the new profile's name (this character's name
-- is written in to start with)
local function PopupEditBox(dialog)
  return dialog.editBox or dialog.EditBox or (dialog.GetEditBox and dialog:GetEditBox())
end

local function CreateNamedProfile(dialog)
  local box = PopupEditBox(dialog)
  local name = box and strtrim(box:GetText() or "")
  if name and name ~= "" then
    Core.db:SetProfile(name)
  end
end

_G.StaticPopupDialogs["GLASS_NEW_PROFILE"] = {
  text = "Glass Forever: name of the new profile",
  button1 = _G.CREATE or "Create",
  button2 = _G.CANCEL or "Cancel",
  hasEditBox = true,
  maxLetters = 48,
  OnShow = function (self)
    local box = PopupEditBox(self)
    if box then
      box:SetText(Core.db.keys.char)
      box:HighlightText()
      box:SetFocus()
    end
  end,
  OnAccept = CreateNamedProfile,
  EditBoxOnEnterPressed = function (self)
    local dialog = self:GetParent()
    CreateNamedProfile(dialog)
    dialog:Hide()
  end,
  EditBoxOnEscapePressed = function (self) self:GetParent():Hide() end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
}

local function BuildProfiles(category, layout)
  local Settings = _G.Settings
  local db = Core.db

  local profileSetting = Settings.RegisterProxySetting(
    category, "GLASS_PROFILE", Settings.VarType.String, "Active profile",
    "Default",
    function () return db:GetCurrentProfile() end,
    function (value) db:SetProfile(value) end
  )
  Dropdown(category, profileSetting, function ()
    local list = {}
    for _, name in ipairs(db:GetProfiles()) do
      table.insert(list, { name, name })
    end
    return list
  end, "Settings are saved in profiles. Characters can share a profile or have their own.")

  Button(layout, "New profile", "Create profile", function ()
    _G.StaticPopup_Show("GLASS_NEW_PROFILE")
  end, "Creates a new profile with default settings under the name you enter, and switches to it.")

  Button(layout, "Reset the active profile", "Reset profile", function ()
    db:ResetProfile()
  end, "Restores all settings of the active profile to their defaults.")

  Button(layout, "Share your settings", "Export profile", function ()
    Core:Dispatch(Constants.ACTIONS.OpenCopy({
      title = "Glass Forever: Export profile", text = ExportProfile(), height = 220,
    }))
  end, "Shows the active profile as text that can be copied (Ctrl+C) to save or share it.")

  Button(layout, "Use shared settings", "Import profile", OpenImport,
    "Imports a profile created with Export profile. It replaces the settings of the active profile.")
end

----
-- Returns the category ID to open the Glass pages, or raises an error if the
-- game's Settings API is missing something (the caller falls back then)
function OptionsPanel:Build()
  local Settings = _G.Settings
  assert(Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterProxySetting,
    "Settings API not available")

  local category, layout = Settings.RegisterVerticalLayoutCategory(TITLE)
  BuildGeneral(category, layout)

  local editBox, editBoxLayout = Settings.RegisterVerticalLayoutSubcategory(category, "Edit box")
  BuildEditBox(editBox, editBoxLayout)

  local tabs, tabsLayout = Settings.RegisterVerticalLayoutSubcategory(category, "Tabs")
  BuildTabs(tabs, tabsLayout)

  local messages, messagesLayout = Settings.RegisterVerticalLayoutSubcategory(category, "Messages")
  BuildMessages(messages, messagesLayout)

  local whispers, whispersLayout = Settings.RegisterVerticalLayoutSubcategory(category, "Whispers")
  BuildWhispers(whispers, whispersLayout)

  local profiles, profilesLayout = Settings.RegisterVerticalLayoutSubcategory(category, "Profiles")
  BuildProfiles(profiles, profilesLayout)

  Settings.RegisterAddOnCategory(category)
  return category:GetID()
end
