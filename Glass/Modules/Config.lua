local Core, Constants = unpack(select(2, ...))
local C = Core:GetModule("Config")
local OptionsPanel = Core:GetModule("OptionsPanel")

local AceConfig = Core.Libs.AceConfig
local AceConfigDialog = Core.Libs.AceConfigDialog
local AceDBOptions = Core.Libs.AceDBOptions
local LSM = Core.Libs.LSM

local OpenNews = Constants.ACTIONS.OpenNews
local RefreshConfig = Constants.ACTIONS.RefreshConfig
local UnlockMover = Constants.ACTIONS.UnlockMover
local UpdateConfig = Constants.ACTIONS.UpdateConfig

local SAVE_FRAME_POSITION = Constants.EVENTS.SAVE_FRAME_POSITION

local ANCHORS = {
  ["TOPLEFT"] = "Top left",
  ["TOPRIGHT"] = "Top right",
  ["BOTTOMLEFT"] = "Bottom left",
  ["BOTTOMRIGHT"] = "Bottom right",
  -- Edit Mode can also save these
  ["TOP"] = "Top",
  ["BOTTOM"] = "Bottom",
  ["LEFT"] = "Left",
  ["RIGHT"] = "Right",
  ["CENTER"] = "Center",
}
local FLAGS = { [""] = "None", ["OUTLINE"] = "Outline", ["OUTLINE, MONOCHROME"] = "Outline Monochrome" }

function C:OnEnable()
  local options = {
      name = "Glass Forever",
      handler = C,
      type = "group",
      args = {
        general = {
          name = "General",
          type = "group",
          order = 1,
          args = {
            section1 = {
              name = "Info",
              type = "group",
              inline = true,
              order = 2,
              args = {
                version = {
                  name = " |cffffd100Version:|r  "..Core.Version,
                  type = "description",
                  width = "double",
                  fontSize = "medium",
                  order = 2.1,
                },
                whatsNew = {
                  name = "What’s new",
                  type = "execute",
                  func = function()
                    Core:Dispatch(OpenNews())
                  end,
                  order = 2.2,
                },
                slashCmd = {
                  name = "|c00DFBA69/glass|r  |cff808080...............|r  Open config window\n"..
                         "|c00DFBA69/glass lock|r  |cff808080.......|r  Unlock Glass Forever frame\n",
                  type = "description",
                  width = "double",
                  order = 2.3,
                },
                unlockFrame = {
                  name = "Unlock frame",
                  type = "execute",
                  func = function()
                    Core:Dispatch(UnlockMover())
                  end,
                  order = 2.4,
                },
              }
            },
            section2 = {
              name = "Appearance",
              type = "group",
              inline = true,
              order = 3,
              args = {
                font = {
                  name = "Font",
                  desc = "Font to use throughout Glass Forever",
                  type = "select",
                  order = 3.1,
                  dialogControl = "LSM30_Font",
                  values = LSM:HashTable("font"),
                  get = function()
                    return Core.db.profile.font
                  end,
                  set = function(info, input)
                    Core.db.profile.font = input
                    Core:Dispatch(UpdateConfig("font"))
                  end,
                },
                fontFlags = {
                  name = "Font flag",
                  type = "select",
                  order = 3.2,
                  values = FLAGS,
                  get = function ()
                    return Core.db.profile.fontFlags
                  end,
                  set = function (_, input)
                    Core.db.profile.fontFlags = input
                    Core:Dispatch(UpdateConfig("font"))
                  end
                }
              },
            },
            section3 = {
              name = "Frame",
              type = "group",
              inline = true,
              order = 4,
              args = {
                frameWidth = {
                  name = "Width",
                  desc = "Default: "..Core.defaults.profile.frameWidth..
                    "\nMin: 100",
                  type = "range",
                  order = 4.1,
                  min = 100,
                  max = 9999,
                  softMin = 300,
                  softMax = 800,
                  step = 1,
                  get = function ()
                    return Core.db.profile.frameWidth
                  end,
                  set = function (info, input)
                    Core.db.profile.frameWidth = input
                    Core:Dispatch(UpdateConfig("frameWidth"))
                  end
                },
                frameHeight = {
                  name = "Height",
                  desc = "Default: "..Core.defaults.profile.frameHeight,
                  type = "range",
                  order = 4.2,
                  min = 1,
                  max = 9999,
                  softMin = 200,
                  softMax = 800,
                  step = 1,
                  get = function ()
                    return Core.db.profile.frameHeight
                  end,
                  set = function (info, input)
                    Core.db.profile.frameHeight = input
                    Core:Dispatch(UpdateConfig("frameHeight"))
                  end
                },
                frameXOfs = {
                  name = "X offset",
                  desc = "Default: "..Core.defaults.profile.positionAnchor.xOfs,
                  type = "range",
                  order = 4.3,
                  min = -9999,
                  max = 9999,
                  softMin = -2000,
                  softMax = 2000,
                  step = 1,
                  get = function ()
                    return Core.db.profile.positionAnchor.xOfs
                  end,
                  set = function (_, input)
                    Core.db.profile.positionAnchor.xOfs = input
                    Core:Dispatch(UpdateConfig("framePosition"))
                  end
                },
                frameYOfs = {
                  name = "Y offset",
                  desc = "Default: "..Core.defaults.profile.positionAnchor.yOfs,
                  type = "range",
                  order = 4.4,
                  min = -9999,
                  max = 9999,
                  softMin = -2000,
                  softMax = 2000,
                  step = 1,
                  get = function ()
                    return Core.db.profile.positionAnchor.yOfs
                  end,
                  set = function (_, input)
                    Core.db.profile.positionAnchor.yOfs = input
                    Core:Dispatch(UpdateConfig("framePosition"))
                  end
                },
                frameAnchor = {
                  name = "Anchor",
                  desc = "Default: "..Core.db.profile.positionAnchor.point,
                  type = "select",
                  order = 4.5,
                  values = ANCHORS,
                  get = function ()
                    return Core.db.profile.positionAnchor.point
                  end,
                  set = function (_, input)
                    Core.db.profile.positionAnchor.point = input
                    Core:Dispatch(UpdateConfig("framePosition"))
                  end
                },
              }
            }
          }
        },
        editBox = {
          name = "Edit box",
          type = "group",
          order = 2,
          args = {
            section1 = {
              name = "Appearance",
              type = "group",
              inline = true,
              order = 1,
              args = {
                editBoxFontSize = {
                  name = "Font size",
                  desc = "Default: "..Core.defaults.profile.editBoxFontSize.."\nMin: 1\nMax: 100",
                  type = "range",
                  min = 1,
                  max = 100,
                  softMin = 6,
                  softMax = 24,
                  step = 1,
                  get = function ()
                    return Core.db.profile.editBoxFontSize
                  end,
                  set = function (info, input)
                    Core.db.profile.editBoxFontSize = input
                    Core:Dispatch(UpdateConfig("editBoxFontSize"))
                  end,
                  order = 1.1,
                },
                editBoxBackgroundOpacity = {
                  name = "Background opacity",
                  desc = "Default: "..Core.defaults.profile.editBoxBackgroundOpacity,
                  type = "range",
                  order = 1.3,
                  min = 0,
                  max = 1,
                  softMin = 0,
                  softMax = 1,
                  step = 0.01,
                  get = function ()
                    return Core.db.profile.editBoxBackgroundOpacity
                  end,
                  set = function (info, input)
                    Core.db.profile.editBoxBackgroundOpacity = input
                    Core:Dispatch(UpdateConfig("editBoxBackgroundOpacity"))
                  end,
                },
              }
            },
            section2 = {
              name = "Position",
              type = "group",
              inline = true,
              order = 2,
              args = {
                editBoxAnchorPosition = {
                  name = "Position",
                  desc = "Default: "..Core.defaults.profile.editBoxAnchor.position,
                  type = "select",
                  order = 2.1,
                  values = {
                    ABOVE = "Above",
                    BELOW = "Below",
                  },
                  get = function ()
                    return Core.db.profile.editBoxAnchor.position
                  end,
                  set = function (_, input)
                    Core.db.profile.editBoxAnchor.position = input
                    if input == "ABOVE" then
                      Core.db.profile.editBoxAnchor.yOfs = 5
                    else
                      Core.db.profile.editBoxAnchor.yOfs = -5
                    end
                    Core:Dispatch(UpdateConfig("editBoxAnchor"))
                  end
                },
                editBoxAnchorYOfs = {
                  name = "Vertical offset",
                  desc = "Default: 5 or -5",
                  type = "range",
                  order = 2.2,
                  min = -9999,
                  max = 9999,
                  softMin = -10,
                  softMax = 10,
                  step = 1,
                  get = function ()
                    return Core.db.profile.editBoxAnchor.yOfs
                  end,
                  set = function (info, input)
                    Core.db.profile.editBoxAnchor.yOfs = input
                    Core:Dispatch(UpdateConfig("editBoxAnchor"))
                  end
                }
              },
            }
          },
        },
        messages = {
          name = "Messages",
          type = "group",
          order = 3,
          args = {
            section1 = {
              name = "Appearance",
              type = "group",
              inline = true,
              order = 1,
              args = {
                messageFontSize = {
                  name = "Font size",
                  desc = "Default: "..Core.defaults.profile.messageFontSize.."\nMin: 1\nMax: 100",
                  type = "range",
                  min = 1,
                  max = 100,
                  softMin = 6,
                  softMax = 24,
                  step = 1,
                  get = function ()
                    return Core.db.profile.messageFontSize
                  end,
                  set = function (info, input)
                    Core.db.profile.messageFontSize = input
                    Core:Dispatch(UpdateConfig("messageFontSize"))
                  end,
                  order = 1.2,
                },
                chatBackgroundOpacity = {
                  name = "Background opacity",
                  desc = "Default: "..Core.defaults.profile.chatBackgroundOpacity,
                  type = "range",
                  order = 1.3,
                  min = 0,
                  max = 1,
                  softMin = 0,
                  softMax = 1,
                  step = 0.01,
                  get = function ()
                    return Core.db.profile.chatBackgroundOpacity
                  end,
                  set = function (info, input)
                    Core.db.profile.chatBackgroundOpacity = input
                    Core:Dispatch(UpdateConfig("chatBackgroundOpacity"))
                  end,
                },
                messageLeading = {
                  name = "Leading",
                  desc = "Default: "..Core.defaults.profile.messageLeading.."\nMin: 0\nMax: 10",
                  type = "range",
                  min = 0,
                  max = 10,
                  softMin = 0,
                  softMax = 5,
                  step = 1,
                  get = function ()
                    return Core.db.profile.messageLeading
                  end,
                  set = function (info, input)
                    Core.db.profile.messageLeading = input
                    Core:Dispatch(UpdateConfig("messageLeading"))
                  end,
                  order = 1.4,
                },
                messageLinePadding = {
                  name = "Line padding",
                  desc = "Default: "..Core.defaults.profile.messageLinePadding.."\nMin: 0\nMax: 5",
                  type = "range",
                  min = 0,
                  max = 5,
                  softMin = 0,
                  softMax = 1,
                  step = 0.05,
                  get = function ()
                    return Core.db.profile.messageLinePadding
                  end,
                  set = function (info, input)
                    Core.db.profile.messageLinePadding = input
                    Core:Dispatch(UpdateConfig("messageLinePadding"))
                  end,
                  order = 1.5,
                },
              },
            },
            section2 = {
              name = "Animations",
              type = "group",
              inline = true,
              order = 2,
              args = {
                chatHoldTime = {
                  name = "Fade out delay",
                  desc = "Default: "..Core.defaults.profile.chatHoldTime..
                    "\nMin: 1\nMax: 180",
                  type = "range",
                  order = 2.1,
                  min = 1,
                  max = 180,
                  softMin = 1,
                  softMax = 20,
                  step = 1,
                  get = function ()
                    return Core.db.profile.chatHoldTime
                  end,
                  set = function (info, input)
                    Core.db.profile.chatHoldTime = input
                  end,
                },
                chatShowOnMouseOver = {
                  name = "Show on mouse over",
                  desc = "Default: "..tostring(Core.defaults.profile.chatShowOnMouseOver),
                  type = "toggle",
                  order = 2.2,
                  get = function ()
                    return Core.db.profile.chatShowOnMouseOver
                  end,
                  set = function (info, input)
                    Core.db.profile.chatShowOnMouseOver = input
                  end,
                },
                fadeInDuration = {
                  name = "Fade in duration",
                  desc = "Default: "..Core.defaults.profile.chatFadeInDuration..
                    "\nMin: 0\nMax:30",
                  type = "range",
                  order = 2.3,
                  min = 0,
                  max = 30,
                  softMin = 0,
                  softMax = 10,
                  step = 0.05,
                  get = function ()
                    return Core.db.profile.chatFadeInDuration
                  end,
                  set = function (_, input)
                    Core.db.profile.chatFadeInDuration = input
                    Core:Dispatch(UpdateConfig("chatFadeInDuration"))
                  end
                },
                fadeOutDuration = {
                  name = "Fade out duration",
                  desc = "Default: "..Core.defaults.profile.chatFadeOutDuration..
                    "\nMin: 0\nMax:30",
                  type = "range",
                  order = 2.3,
                  min = 0,
                  max = 30,
                  softMin = 0,
                  softMax = 10,
                  step = 0.05,
                  get = function ()
                    return Core.db.profile.chatFadeOutDuration
                  end,
                  set = function (_, input)
                    Core.db.profile.chatFadeOutDuration = input
                    Core:Dispatch(UpdateConfig("chatFadeOutDuration"))
                  end
                },
                slideInDuration = {
                  name = "Slide in duration",
                  desc = "Default: "..Core.defaults.profile.chatSlideInDuration,
                  type = "range",
                  order = 2.4,
                  min = 0,
                  max = 30,
                  softMin = 0,
                  softMax = 5,
                  step = 0.05,
                  get = function ()
                    return Core.db.profile.chatSlideInDuration
                  end,
                  set = function (_, input)
                    Core.db.profile.chatSlideInDuration = input
                  end
                }
              }
            },
            section3 = {
              name = "Misc",
              type = "group",
              inline = true,
              order = 3,
              args = {
                indentWordWrap = {
                  name = "Indent on line wrap",
                  desc = "Adds an indent when a message wraps beyond a single line.",
                  type = "toggle",
                  order = 3.1,
                  get = function ()
                    return Core.db.profile.indentWordWrap
                  end,
                  set = function (info, input)
                    Core.db.profile.indentWordWrap = input
                    Core:Dispatch(UpdateConfig("indentWordWrap"))
                  end,
                },
                shortChannelNames = {
                  name = "Short channel names",
                  desc = "Shows [1] instead of [1. General], [P] instead of [Party], [G] instead of [Guild], and so on. Applies to new messages.",
                  type = "toggle",
                  order = 3.15,
                  get = function ()
                    return Core.db.profile.shortChannelNames
                  end,
                  set = function (info, input)
                    Core.db.profile.shortChannelNames = input
                  end,
                },
                keepHistory = {
                  name = "Keep chat history",
                  desc = "Saves the last 50 messages of each tab and shows them again when you log back in.",
                  type = "toggle",
                  order = 3.17,
                  get = function ()
                    return Core.db.profile.keepHistory
                  end,
                  set = function (info, input)
                    Core.db.profile.keepHistory = input
                  end,
                },
                mouseOverTooltips = {
                  name = "Mouse over tooltips",
                  desc = "Should tooltips appear when hovering over chat links.",
                  type = "toggle",
                  order = 3.2,
                  get = function ()
                    return Core.db.profile.mouseOverTooltips
                  end,
                  set = function (info, input)
                    Core.db.profile.mouseOverTooltips = input
                  end,
                },
                iconTextureYOffset = {
                  type = "range",
                  name = "Text icons Y offset",
                  desc = "Default: "..Core.defaults.profile.iconTextureYOffset..
                    "\nAdjust this if text icons aren't centered.",
                  order = 3.3,
                  min = 0,
                  max = 12,
                  softMin = 0,
                  softMax = 12,
                  step = 3.1,
                  get = function ()
                    return Core.db.profile.iconTextureYOffset
                  end,
                  set = function (info, input)
                    -- TODO: Update messages dynamically
                    Core.db.profile.iconTextureYOffset = input
                  end,
                },
              }
            },
          },
        },
        profile = AceDBOptions:GetOptionsTable(Core.db)
      }
  }

  AceConfig:RegisterOptionsTable("Glass", options)
  AceConfigDialog:SetDefaultSize("Glass", 780, 500)

  -- Show the options in the game's Options window (Options > AddOns), with
  -- a page for each section, like other addons. Built with the game's own
  -- controls (OptionsPanel.lua); if that fails, use the AceConfig pages.
  local built, categoryID = pcall(OptionsPanel.Build, OptionsPanel)
  if built then
    self.categoryID = categoryID
  else
    local ok, _, aceCategoryID = pcall(AceConfigDialog.AddToBlizOptions, AceConfigDialog, "Glass", "Glass Forever", nil, "general")
    if ok then
      self.categoryID = aceCategoryID
      AceConfigDialog:AddToBlizOptions("Glass", "Edit box", "Glass Forever", "editBox")
      AceConfigDialog:AddToBlizOptions("Glass", "Messages", "Glass Forever", "messages")
      AceConfigDialog:AddToBlizOptions("Glass", "Profiles", "Glass Forever", "profile")
    end
  end

  self:RegisterChatCommand("glass", "OnSlashCommand")

  Core.db.RegisterCallback(self, "OnProfileChanged", "RefreshConfig")
  Core.db.RegisterCallback(self, "OnProfileCopied", "RefreshConfig")
  Core.db.RegisterCallback(self, "OnProfileReset", "RefreshConfig")

  Core:Subscribe(SAVE_FRAME_POSITION, function (position)
    Core.db.profile.positionAnchor = position
  end)

  -- (the chat's frames exist once the UI is built: watched a moment later)
  C_Timer.After(2, function () C:WatchChat() end)
end

----
-- /glass report: for a bug report. A window with the text to copy: the
-- game, Glass, the chat's frames as they are now, and the last times one of
-- them was hidden or made invisible (by what code), so a player only has to
-- type it when the chat goes wrong and paste what it shows.

local REPORT_KEEP = 12 -- the last hides and fades kept (in memory only)
local reportLog = {}

local function Log(what)
  local stack = debugstack(3, 4, 0) or ""
  stack = stack:gsub("Interface/AddOns/", ""):gsub("%[string \"[^\"]*\"%]", "?"):gsub("\n+$", "")
  table.insert(reportLog, ("%s %s\n    %s"):format(date("%H:%M:%S"), what, stack:gsub("\n", "\n    ")))
  if #reportLog > REPORT_KEEP then table.remove(reportLog, 1) end
end

function C:WatchChat()
  local frames = {
    { "UIParent", _G.UIParent }, { "GlassFrame", _G.GlassFrame },
    { "ChatFrame1", _G.ChatFrame1 }, { "ChatFrame1EditBox", _G.ChatFrame1EditBox },
  }
  for _, one in ipairs(frames) do
    local name, frame = one[1], one[2]
    if frame then
      frame:HookScript("OnHide", function () Log(name.." hidden") end)
      -- (only when it goes almost invisible: not every step of a fade)
      hooksecurefunc(frame, "SetAlpha", function (_, alpha)
        if type(alpha) == "number" and alpha < 0.05 then Log(name.." alpha "..alpha) end
      end)
    end
  end
end

local function Yes(value) return value and "yes" or "no" end

local function FrameLine(name, frame)
  if not frame then return name..": missing" end
  local parent = frame:GetParent()
  return ("%s: shown %s, visible %s, alpha %.2f (on screen %.2f), parent %s"):format(name,
    Yes(frame:IsShown()), Yes(frame:IsVisible()), frame:GetAlpha(), frame:GetEffectiveAlpha(),
    parent and (parent:GetName() or "(no name)") or "none")
end

function C:Report()
  local AddOns = _G.C_AddOns
  local lines = {}
  local function Add(line) table.insert(lines, line) end
  local version, build = GetBuildInfo()
  Add("Glass "..Core.Version..", game "..(version or "?").." ("..(build or "?")..")")
  local gamepad = _G.C_GamePad and _G.C_GamePad.IsEnabled and _G.C_GamePad.IsEnabled()
  Add(("Gamepad %s, flying %s, in combat %s, in instance %s"):format(Yes(gamepad),
    Yes(UnitOnTaxi("player")), Yes(InCombatLockdown()), Yes(IsInInstance())))
  Add("")
  Add(FrameLine("UIParent", _G.UIParent))
  Add(FrameLine("GlassFrame", _G.GlassFrame))
  Add(FrameLine("ChatFrame1", _G.ChatFrame1))
  local box = _G.ChatFrame1EditBox
  local intro = box and box.glassIntro
  Add(FrameLine("ChatFrame1EditBox", box)..(box and (", typing "..Yes(box:HasFocus())) or "")
    ..(intro and (", fade in playing "..Yes(intro:IsPlaying())..", paused "..Yes(intro:IsPaused())) or ""))
  Add(FrameLine("GeneralDockManager", _G.GeneralDockManager))
  Add("")
  Add("Last hidden or made invisible:")
  if #reportLog == 0 then Add("  (nothing)") end
  for _, entry in ipairs(reportLog) do Add(entry) end
  Add("")
  local loaded = {}
  if AddOns and AddOns.GetNumAddOns then
    for i = 1, AddOns.GetNumAddOns() do
      if AddOns.IsAddOnLoaded(i) then table.insert(loaded, (AddOns.GetAddOnInfo(i))) end
    end
  end
  Add("Addons ("..#loaded.."): "..table.concat(loaded, ", "))
  Core:Dispatch(Constants.ACTIONS.OpenCopy({
    title = "Glass Forever: Report",
    text = table.concat(lines, "\n"),
  }))
end

function C:OnSlashCommand(input)
  if input == "lock" then
    Core:Dispatch(UnlockMover())
    return
  end

  if input == "report" then
    self:Report()
    return
  end

  -- Open the Glass page in the game's Options window. The game doesn't allow
  -- that in combat, so use Glass' own window there (or if anything fails).
  local Settings = _G.Settings
  if self.categoryID and Settings and Settings.OpenToCategory and not _G.InCombatLockdown() then
    if pcall(Settings.OpenToCategory, self.categoryID) then
      return
    end
  end
  AceConfigDialog:Open("Glass")
end

function C:RefreshConfig()
  -- General
  Core:Dispatch(UpdateConfig("font"))
  Core:Dispatch(UpdateConfig("frameHeight"))
  Core:Dispatch(UpdateConfig("frameWidth"))
  Core:Dispatch(UpdateConfig("framePosition"))
  Core:Dispatch(UpdateConfig("bubbleStyle"))
  Core:Dispatch(UpdateConfig("showCombatLog"))

  -- Edit box
  Core:Dispatch(UpdateConfig("editBoxFontSize"))
  Core:Dispatch(UpdateConfig("editBoxBackgroundOpacity"))
  Core:Dispatch(UpdateConfig("editBoxAnchor"))

  -- Messages
  Core:Dispatch(UpdateConfig("messageFontSize"))
  Core:Dispatch(UpdateConfig("chatBackgroundOpacity"))
  Core:Dispatch(UpdateConfig("chatFadeInDuration"))
  Core:Dispatch(UpdateConfig("chatFadeOutDuration"))

  -- For things that don't update using the config frame e.g. frame position
  Core:Dispatch(RefreshConfig())
end
