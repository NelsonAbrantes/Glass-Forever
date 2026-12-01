local Core, Constants = unpack(select(2, ...))

local AceHook = Core.Libs.AceHook

local Colors = Constants.COLORS

local UPDATE_CONFIG = Constants.EVENTS.UPDATE_CONFIG

-- luacheck: push ignore 113
local CreateColor = CreateColor
local Mixin = Mixin
local C_Timer = C_Timer
-- luacheck: pop

local ASSETS = "Interface\\Addons\\Glass\\Glass\\Assets\\Tabs\\" -- the edit box styles use the tab shapes
local SLICE_MARGIN = 8 -- size of the rounded corners in the shape files

-- Sets a rounded shape that keeps its corners however wide the box is
local function SetShape(texture, file)
  texture:SetTexture(ASSETS..file)
  if texture.SetTextureSliceMargins then
    texture:SetTextureSliceMargins(SLICE_MARGIN, SLICE_MARGIN, SLICE_MARGIN, SLICE_MARGIN)
    if texture.SetTextureSliceMode and _G.Enum and _G.Enum.UITextureSliceMode then
      texture:SetTextureSliceMode(_G.Enum.UITextureSliceMode.Stretched)
    end
  end
end

-- A number that can be used (not a secret one)
local function Readable(value)
  return type(value) == "number" and not (issecretvalue and issecretvalue(value))
end

local EditBoxMixin = {}

local LINE_ALPHA = 0.8 -- the Minimal style's line under the box
local LINE_HEIGHT = 2 -- its thickness (1 was easy to miss)

---
-- The look of the box, from the Edit box options:
-- - minimal: like the messages, a dark background that fades out at the ends,
--   with a thin line under it in the color of the chat you're typing in
-- - solid: a plain dark box
-- - framed: rounded corners and a border in the chat's color
-- The box's margins: after the header, and room on the right for the emote button
function EditBoxMixin:GlassApplyInsets()
  local headerWidth = self.header:GetStringWidth()
  -- (a Battle.net friend's name in the header can make its width secret: the
  -- game's own margins stay then)
  if issecretvalue and issecretvalue(headerWidth) then return end
  local Ypadding = self.header:GetLineHeight() * 0.66
  local emoteRoom = self.emoteButton and self.emoteButton:IsShown() and 20 or 0
  self.glassSettingInsets = true
  self:SetTextInsets(headerWidth + 8, 8 + emoteRoom, Ypadding, Ypadding)
  self.glassSettingInsets = false
end

function EditBoxMixin:UpdateStyle()
  local style = Core.db.profile.editBoxStyle
  local opacity = Core.db.profile.editBoxBackgroundOpacity
  local minimal = style ~= "solid" and style ~= "framed"

  self.glassBg:SetShown(style == "solid")
  self.frameBg:SetShown(style == "framed")
  self.frameBorder:SetShown(style == "framed")

  -- Same fade as the message lines
  self:SetGradientBackground(50, 250, Colors.codGray, opacity)
  for _, texture in ipairs({ self.leftBg, self.centerBg, self.rightBg, self.lineLeft, self.lineRight }) do
    texture:SetShown(minimal)
  end

  self.frameBg:SetVertexColor(Colors.codGray.r, Colors.codGray.g, Colors.codGray.b, opacity)
  self:UpdateBorderColor()
end

function EditBoxMixin:UpdateBorderColor()
  local r, g, b = self.header:GetTextColor()
  if not r or (issecretvalue and issecretvalue(r)) then
    r, g, b = Colors.apache.r, Colors.apache.g, Colors.apache.b
  end
  self.frameBorder:SetVertexColor(r, g, b, 0.9)

  -- The line fades in from the left and out to the right
  self.lineLeft:SetGradient("HORIZONTAL", CreateColor(r, g, b, 0), CreateColor(r, g, b, LINE_ALPHA))
  self.lineRight:SetGradient("HORIZONTAL", CreateColor(r, g, b, LINE_ALPHA), CreateColor(r, g, b, 0))
end


---
-- The emote button (with Messages > Emotes on): a small face at the right of
-- the box. A click shows all the faces; a click on one writes its code where
-- you're typing, so you don't have to remember them.
local PICKER_COLUMNS, PICKER_CELL, PICKER_ICON, PICKER_PAD = 6, 26, 20, 6

function EditBoxMixin:CreateEmotePicker()
  local TP = Core:GetModule("TextProcessing")
  local picks = TP.EMOTE_PICKS
  if not picks then return end

  -- The button lets the click through to the box: a click anywhere else takes
  -- the focus away from the box, and the game then closes it. The box tells
  -- when it's clicked over the face (below).
  local button = _G.CreateFrame("Frame", nil, self)
  button:SetSize(16, 16)
  button:SetPoint("RIGHT", -6, 0)
  button:EnableMouse(false)
  button.icon = button:CreateTexture(nil, "ARTWORK")
  button.icon:SetAllPoints()
  button.icon:SetAlpha(0.8)
  self.emoteButton = button

  -- The panel lets the clicks through too: while it's open, the box's own
  -- clickable area reaches over it, so a face is clicked in the box, which
  -- keeps the focus, and its code is only written in. (The box closed by a
  -- click elsewhere and opened again by Glass's code, the game's chat counted
  -- as Glass's for the rest of the session, and in a dungeon opening the
  -- chat then failed: "ChatFrameEditBox.lua ... secret number value, tainted
  -- by Glass". Opening or focusing the box is left to the game.)
  local panel = _G.CreateFrame("Frame", nil, self)
  panel:SetFrameStrata("DIALOG")
  panel:EnableMouse(false)
  local rows = math.ceil(#picks / PICKER_COLUMNS)
  panel:SetSize(PICKER_COLUMNS * PICKER_CELL + PICKER_PAD * 2, rows * PICKER_CELL + PICKER_PAD * 2)
  panel:SetPoint("BOTTOMRIGHT", button, "TOPRIGHT", PICKER_PAD, 8)
  panel:Hide()
  local panelBg = panel:CreateTexture(nil, "BACKGROUND")
  panelBg:SetAllPoints()
  SetShape(panelBg, "tabBackground")
  panelBg:SetVertexColor(Colors.codGray.r, Colors.codGray.g, Colors.codGray.b, 0.92)
  local panelBorder = panel:CreateTexture(nil, "BORDER")
  panelBorder:SetAllPoints()
  SetShape(panelBorder, "tabBorder")
  panelBorder:SetVertexColor(Colors.apache.r, Colors.apache.g, Colors.apache.b, 0.6)

  local icons, cells = {}, {}
  for i, pick in ipairs(picks) do
    local cell = _G.CreateFrame("Frame", nil, panel)
    cell:SetSize(PICKER_CELL, PICKER_CELL)
    cell:SetPoint("TOPLEFT", PICKER_PAD + ((i - 1) % PICKER_COLUMNS) * PICKER_CELL,
      -PICKER_PAD - math.floor((i - 1) / PICKER_COLUMNS) * PICKER_CELL)
    cell:EnableMouse(false)
    local highlight = cell:CreateTexture(nil, "OVERLAY")
    highlight:SetAllPoints()
    highlight:SetColorTexture(1, 1, 1, 0.12)
    highlight:Hide()
    cell.highlight, cell.code = highlight, pick[2]
    local icon = cell:CreateTexture(nil, "ARTWORK")
    icon:SetSize(PICKER_ICON, PICKER_ICON)
    icon:SetPoint("CENTER")
    icons[i] = icon
    cells[i] = cell
  end

  -- The face under the mouse, lit, with its code in a tooltip (the cells
  -- take no mouse: looked for while the panel is open only)
  local hovered
  local function Hover(cell)
    if cell == hovered then return end
    if hovered then hovered.highlight:Hide() end
    hovered = cell
    if cell then
      cell.highlight:Show()
      _G.GameTooltip:SetOwner(cell, "ANCHOR_TOP")
      _G.GameTooltip:SetText(cell.code)
      _G.GameTooltip:Show()
    else
      _G.GameTooltip:Hide()
    end
  end
  local function CellUnderMouse()
    for _, cell in ipairs(cells) do
      if cell:IsMouseOver() then return cell end
    end
  end
  panel:SetScript("OnUpdate", function () Hover(CellUnderMouse()) end)

  -- The box's clickable area over the panel while it's open, and where the
  -- text cursor was (a click there moves it)
  local insets
  panel:SetScript("OnShow", function ()
    panel.cursor = self:GetCursorPosition()
    insets = { self:GetHitRectInsets() }
    local reach = panel:GetHeight() + 16
    local ok, top, boxTop = pcall(function () return panel:GetTop(), self:GetTop() end)
    if ok and Readable(top) and Readable(boxTop) and top > boxTop then reach = top - boxTop end
    self:SetHitRectInsets(insets[1] or 0, insets[2] or 0, -reach, insets[4] or 0)
  end)
  panel:SetScript("OnHide", function ()
    Hover(nil)
    if insets then
      self:SetHitRectInsets(insets[1] or 0, insets[2] or 0, insets[3] or 0, insets[4] or 0)
      insets = nil
    end
  end)

  -- The faces in the chosen style; no button with emotes off
  local function Refresh()
    local on = (Core.db.profile.emoteStyle == "glass" or Core.db.profile.emoteStyle == "classic")
      and Core.db.profile.emoteButton
    button:SetShown(on)
    if not on then panel:Hide() end
    local path, r, g, b = TP:EmoteTexture("smile")
    button.icon:SetTexture(path)
    button.icon:SetVertexColor(r or 1, g or 1, b or 1)
    for i, pick in ipairs(picks) do
      local file, ir, ig, ib = TP:EmoteTexture(pick[1])
      icons[i]:SetTexture(file)
      icons[i]:SetVertexColor(ir or 1, ig or 1, ib or 1)
    end
    self:GlassApplyInsets()
  end

  -- A click on the box over the face opens or closes the panel (the frame's
  -- own HookScript: AceHook's has the same name)
  local hookScript = getmetatable(self).__index.HookScript
  hookScript(self, "OnMouseUp", function ()
    if button:IsShown() and button:IsMouseOver() then
      panel:SetShown(not panel:IsShown())
      return
    end
    -- (a face: its code written where the cursor was)
    local cell = panel:IsShown() and CellUnderMouse()
    if cell then
      local cursor = panel.cursor
      panel:Hide()
      if cursor then self:SetCursorPosition(cursor) end
      self:Insert(cell.code.." ")
    end
  end)
  -- Sending the message closes it too, and the box going away
  hookScript(self, "OnEnterPressed", function () panel:Hide() end)
  hookScript(self, "OnEscapePressed", function () panel:Hide() end)
  hookScript(self, "OnHide", function () panel:Hide() end)

  Core:Subscribe(UPDATE_CONFIG, function (key)
    if key == "emoteStyle" or key == "emoteButton" then Refresh() end
  end)
  Refresh()
end

function EditBoxMixin:Init(parent)
  -- Hide default styling. The game shows these again in several ways (Show,
  -- SetShown, SetAlpha), so they're kept fully transparent as well.
  for _, part in ipairs({ "Left", "Mid", "Right", "FocusLeft", "FocusMid", "FocusRight" }) do
    local texture = _G[self:GetName()..part]
    if texture then
      texture:Hide()
      texture:SetAlpha(0)
      self:SecureHook(texture, "Show", function () texture:Hide() end)
      self:SecureHook(texture, "SetShown", function (_, shown)
        if shown then texture:Hide() end
      end)
      self:SecureHook(texture, "SetAlpha", function (_, alpha)
        if alpha ~= 0 then texture:SetAlpha(0) end
      end)
    end
  end

  -- New styling
  self:ClearAllPoints()

  self:SetPoint("TOPLEFT", parent, "BOTTOMLEFT", 8, Core.db.profile.editBoxAnchor.yOfs)

  if Core.db.profile.editBoxAnchor.position == "ABOVE" then
    self:ClearAllPoints()
    self:SetPoint("BOTTOMLEFT", parent, "TOPLEFT", 8, Core.db.profile.editBoxAnchor.yOfs)
  end

  self:SetFontObject("GlassEditBoxFont")
  self:SetWidth(Core.db.profile.frameWidth - 8 * 2)
  self.header:SetFontObject("GlassEditBoxFont")
  self.header:SetPoint("LEFT", 8, 0)

  local bg = self:CreateTexture(nil, "BACKGROUND")
  bg:SetColorTexture(
    Colors.codGray.r, Colors.codGray.g, Colors.codGray.b, Core.db.profile.editBoxBackgroundOpacity
  )
  bg:SetAllPoints()
  self.glassBg = bg

  -- "Framed" style: rounded background and a border in the color of the
  -- chat type you're typing in (say, party, whisper...)
  self.frameBg = self:CreateTexture(nil, "BACKGROUND")
  self.frameBg:SetAllPoints()
  SetShape(self.frameBg, "tabBackground")
  self.frameBorder = self:CreateTexture(nil, "BORDER")
  self.frameBorder:SetAllPoints()
  SetShape(self.frameBorder, "tabBorder")

  -- "Minimal" style line under the box, in two halves so it fades at both ends
  self.lineLeft = self:CreateTexture(nil, "BORDER")
  self.lineLeft:SetColorTexture(1, 1, 1, 1)
  self.lineLeft:SetHeight(LINE_HEIGHT)
  self.lineLeft:SetPoint("BOTTOMLEFT")
  self.lineLeft:SetPoint("BOTTOMRIGHT", self, "BOTTOM")
  self.lineRight = self:CreateTexture(nil, "BORDER")
  self.lineRight:SetColorTexture(1, 1, 1, 1)
  self.lineRight:SetHeight(LINE_HEIGHT)
  self.lineRight:SetPoint("BOTTOMLEFT", self, "BOTTOM")
  self.lineRight:SetPoint("BOTTOMRIGHT")

  -- The game colors the header ("Say:", "To Name:"...) by chat type
  self:SecureHook(self.header, "SetTextColor", function ()
    self:UpdateBorderColor()
  end)
  self:UpdateStyle()

  local Ypadding = self.header:GetLineHeight() * 0.66
  self:SetHeight(self.header:GetLineHeight() + Ypadding * 2)

  -- The game sets its own margins each time the header changes: ours go on
  -- after. A secure hook, not a replacement: the game's code calling an addon's
  -- function directly gets tainted, and then fails on protected functions
  -- (shift clicking a map pin, which copies it to the clipboard)
  self:SecureHook(self, "SetTextInsets", function ()
    if not self.glassSettingInsets then self:GlassApplyInsets() end
  end)

  self:CreateEmotePicker()
  self:GlassApplyInsets()

  -- Animations
  -- Intro animations
  local introAg = self:CreateAnimationGroup()
  local fadeIn = introAg:CreateAnimation("Alpha")
  fadeIn:SetFromAlpha(0)
  fadeIn:SetToAlpha(1)
  fadeIn:SetDuration(0.2)
  fadeIn:SetSmoothing("OUT")
  -- (for /glass report: a fade stuck halfway would leave the box unseen)
  self.glassIntro = introAg

  -- Workaround for editbox being open on login
  self.glassInitialized = false

  -- Added to the box's OnShow, not in place of it: the game's own and other
  -- addons' (hooked earlier) stopped running when it was replaced
  getmetatable(self).__index.HookScript(self, "OnShow", function ()
    if self.glassInitialized then
      -- (not started over while it plays, and never left halfway: with the
      -- game's controller mode the box could stay invisible, its fade-in
      -- stuck at the start. Stopped, the box shows as it is)
      -- (made invisible by another addon while it was closed: seen again
      -- first, or the fade-in ends back on that)
      if self:GetAlpha() < 1 then self:SetAlpha(1) end
      if not introAg:IsPlaying() then introAg:Play() end
      C_Timer.After(0.5, function ()
        if introAg:IsPlaying() then introAg:Stop() end
        if self:HasFocus() and self:GetAlpha() < 1 then self:SetAlpha(1) end
      end)
    else
      self.glassInitialized = true
    end
  end)

  -- Typing in it: never invisible. Addons that fade the interface away (as
  -- ForeverImmersion does while mounted) took the box along, and you typed
  -- without seeing it: while it has the focus, it's seen again
  if not self:IsHooked(self, "SetAlpha") then
    local restoring = false
    self:SecureHook(self, "SetAlpha", function (_, alpha)
      if restoring or not alpha or alpha >= 1 or not self:HasFocus() then return end
      restoring = true
      self:SetAlpha(1)
      restoring = false
    end)
    getmetatable(self).__index.HookScript(self, "OnEditFocusGained", function ()
      if self:GetAlpha() < 1 then self:SetAlpha(1) end
    end)
  end

  Core:Subscribe(UPDATE_CONFIG, function (key)
    if key == "font" or key == "editBoxFontSize" then
      Ypadding = self.header:GetLineHeight() * 0.66
      self:SetHeight(self.header:GetLineHeight() + Ypadding * 2)
      self:GlassApplyInsets()
    end

    if key == "frameWidth" then
      self:SetWidth(Core.db.profile.frameWidth - 8 * 2)
    end

    if key == "editBoxBackgroundOpacity" then
      bg:SetColorTexture(
        Colors.codGray.r, Colors.codGray.g, Colors.codGray.b, Core.db.profile.editBoxBackgroundOpacity
      )
      self:UpdateStyle()
    end

    if key == "editBoxStyle" then
      self:UpdateStyle()
    end

    if key == "editBoxAnchor" then
      if Core.db.profile.editBoxAnchor.position == "ABOVE" then
        self:ClearAllPoints()
        self:SetPoint("BOTTOMLEFT", parent, "TOPLEFT", 8, Core.db.profile.editBoxAnchor.yOfs)
      else
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", parent, "BOTTOMLEFT", 8, Core.db.profile.editBoxAnchor.yOfs)
      end
    end
  end)
end

local TYPED_LINES = 32 -- lines you typed kept for the next session

-- What you typed, oldest first, kept per character between sessions
local function TypedLines()
  Core.db.char.typedHistory = Core.db.char.typedHistory or {}
  return Core.db.char.typedHistory
end

local restoring = false

local function RememberLine(text)
  -- Secret first: comparing a secret line (typed in a dungeon) is an error
  if restoring or type(text) ~= "string" or (issecretvalue and issecretvalue(text)) then return end
  if text == "" then return end
  local lines = TypedLines()
  -- The same line again moves to the end instead of repeating
  for i = #lines, 1, -1 do
    if lines[i] == text then table.remove(lines, i) end
  end
  table.insert(lines, text)
  while #lines > TYPED_LINES do
    table.remove(lines, 1)
  end
end

-- Up: the line typed before; Down: the one after, and past the newest, what
-- you were writing before going up
-- Lines with a protected command (/target, /cast, /focus...) are skipped: a
-- line put in the box by an addon can't do what the game protects
-- (ADDON_ACTION_FORBIDDEN on Enter). Every other line comes back (/reload,
-- /dance...). The game's own Alt + arrows still bring them all back.
-- Commands with something after them ("/w Name hi", "/p ...", "/run ...")
-- are skipped too: the game reads them as soon as they're in the box (a
-- whisper turns the box to "Tell Name"), and put there by Glass, that change
-- counted as Glass's for the rest of the session; in a dungeon, where the
-- name is secret, opening the chat then failed ("ChatFrameEditBox.lua ...
-- secret number value, tainted by Glass"). Alt + arrows bring them back.
local PROTECTED = {
  target = true, tar = true, focus = true, cast = true, use = true, castsequence = true,
  castrandom = true, userandom = true, assist = true, startattack = true, stopattack = true,
  cleartarget = true, clearfocus = true, targetenemy = true, targetfriend = true,
  targetparty = true, targetraid = true, targetlasttarget = true, targetexact = true,
  petattack = true, click = true, stopcasting = true, cancelaura = true, cancelform = true,
  equip = true, equipslot = true, swapactionbar = true, changeactionbar = true,
}
local function Recallable(text)
  if type(text) ~= "string" or text:sub(1, 1) ~= "/" then return true end
  if text:find("%s") then return false end
  local command = text:match("^/(%S+)")
  if not command then return true end
  command = command:lower()
  -- (the game knows its protected commands; the list above if it can't say)
  local IsSecure = _G.IsSecureCmd
  if IsSecure then
    local ok, secure = pcall(IsSecure, "/"..command)
    if ok then return not secure end
  end
  return not PROTECTED[command]
end

local function Browse(box, step)
  local lines = TypedLines()
  if #lines == 0 then return end
  if not box.glassHistoryIndex then
    box.glassHistoryIndex = #lines + 1
    box.glassHistoryDraft = box:GetText()
  end
  local index = box.glassHistoryIndex
  repeat
    index = math.max(1, math.min(#lines + 1, index + step))
  until index > #lines or Recallable(lines[index]) or index == 1
  if index <= #lines and not Recallable(lines[index]) then return end
  if index == box.glassHistoryIndex then return end
  box.glassHistoryIndex = index
  box.glassBrowsing = true
  box:SetText(lines[index] or box.glassHistoryDraft or "")
  box.glassBrowsing = false
  box:SetCursorPosition(#box:GetText())
end

-- The chat box keeps the arrows (otherwise they reach the game and move your
-- character). The game can switch it back when a box opens, so it's set again.
local function KeepArrows(box)
  if box.SetAltArrowKeyMode then
    box:SetAltArrowKeyMode(Core.db.profile.arrowKeyHistory == false)
  end
end

-- Up and Down arrows go through what you typed, without holding Alt. The
-- game only does it with Alt held, and even keeping the arrows in the chat
-- box it doesn't go through the list, so Glass does it itself. The list
-- survives logging out and /reload; the game's own Alt + arrows get last
-- session's lines too. Every chat window has its own box, so all of them
-- get it.
local function ArrowKeyHistory()
  for i = 1, (_G.NUM_CHAT_WINDOWS or 10) do
    local editBox = _G["ChatFrame"..i.."EditBox"]
    if editBox then KeepArrows(editBox) end
    if editBox and editBox.AddHistoryLine and not editBox.glassArrowHooked then
      editBox.glassArrowHooked = true

      -- Last session's lines first, then remember the new ones
      restoring = true
      for _, text in ipairs(TypedLines()) do
        editBox:AddHistoryLine(text)
      end
      restoring = false
      hooksecurefunc(editBox, "AddHistoryLine", function (_, text)
        RememberLine(text)
      end)

      editBox:HookScript("OnKeyDown", function (box, key)
        if Core.db.profile.arrowKeyHistory == false or IsAltKeyDown() then return end
        if key == "UP" then
          Browse(box, -1)
        elseif key == "DOWN" then
          Browse(box, 1)
        end
      end)
      -- Typing, opening the box again or sending starts from the newest again
      editBox:HookScript("OnTextChanged", function (box, userInput)
        if userInput and not box.glassBrowsing then
          box.glassHistoryIndex = nil
        end
      end)
      editBox:HookScript("OnEditFocusGained", function (box)
        box.glassHistoryIndex = nil
        KeepArrows(box)
      end)
    end
  end
end

Core.Components.CreateEditBox = function (parent)
  ArrowKeyHistory()
  Core:Subscribe(UPDATE_CONFIG, function (key)
    if key == "arrowKeyHistory" then
      ArrowKeyHistory()
    end
  end)
  local GradientBackgroundMixin = Core.Components.GradientBackgroundMixin
  local object = Mixin(_G.ChatFrame1EditBox, GradientBackgroundMixin, EditBoxMixin)
  AceHook:Embed(object)
  -- The game's own HookScript stays: AceHook's has the same name and other
  -- arguments, and other addons hooking the edit box got errors
  object.HookScript = nil
  GradientBackgroundMixin.Init(object)
  object:Init(parent)
  return object
end
