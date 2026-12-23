# Changelog

Versions are named `X.Y.Z-forever`. The fork uses its own numbering: `0.x` were the beta versions, `1.0.0-forever` is the first stable release.

## 1.3.3-forever (2026-12-23)

### Added
- "Single chat tab" in "Show whispers in": one Whispers tab for all conversations, created on request (`Whispers.lua`, `DefaultTabs.lua`).

### Changed
- Clearer names in "Show whispers in": Separate windows, Single window, Separate chat tabs, General chat, Single chat tab (`Whispers.lua`, `OptionsPanel.lua`).

### Fixed
- Tabs created by Glass no longer start with the messages of a closed tab (`History.lua`, `DefaultTabs.lua`).

## 1.3.2-forever (2026-12-23)

### Added
- "Show whispers in" (Options > Whispers): separate windows, one window, chat tabs or General chat, in one list instead of two checkboxes; also in the right-click menu of the whisper icon (`Whispers.lua`, `OptionsPanel.lua`, `Hyperlinks.lua`).

### Fixed
- The name on a separate window's tab is in the middle again after login or `/reload` (#6, thanks to Anemun) (`ChatTab.lua`).
- Short channel names also work in separate windows (#2) (`SlidingMessageFrame.lua`, `TextProcessing.lua`).
- A window taken out of the chat with "Undock Window" keeps its place after login or `/reload`, instead of coming back over the chat (`UIManager.lua`).
- The version check no longer causes "No player named ... is currently playing" messages (`VersionCheck.lua`).

## 1.3.1-forever (2026-12-18)

### Added
- Option to hide the Combat Log and its tab, in the chat or as a separate window (Options > Tabs, shown by default) (#8) (`UIManager.lua`, `ChatTab.lua`, `ChatDock.lua`).
- Whispers written in a whisper window while the game blocks addon chat (combat in instances) are kept and sent afterwards (`Whispers.lua`).
- Player menu on names inside whisper windows (`Whispers.lua`).

### Fixed
- With the controller interface, Glass menus and item links no longer cause blocked action errors: Glass uses a menu of its own there (#7) (`Hyperlinks.lua`, `Whispers.lua`).
- Whisper tab names no longer disappear after selecting a tab (`Whispers.lua`).
- The fade at the top of the chat is right with messages hidden by the game (`SlidingMessageFrame.lua`).

## 1.3.0-forever (2026-12-06)

### Added
- One whisper window (Options > Whisper windows, off by default): a single window with a tab for each person, the tabs' glow for unread whispers, a count of unread tabs out of sight, and an arrow with a list of every conversation when the tabs don't fit (`Whispers.lua`).
- Lock the window (shown with the one window): it can't be moved or resized (`Whispers.lua`, `OptionsPanel.lua`).
- Whispers also in chat tabs (Options, off by default): besides their windows, in the tabs set to show them, never General (`Whispers.lua`).
- The game's chat scroll key bindings (Page Up, Page Down, Scroll to bottom) move the Glass chat (`SlidingMessageFrame.lua`).

### Changed
- Option labels and tooltips rewritten in a clearer, consistent style (`OptionsPanel.lua`).
- Whisper names use the class color by default (`init.lua`).

### Fixed
- Scrolling up in long sessions no longer ends in empty room (`SlidingMessageFrame.lua`).
- The chat no longer scrolls up by itself while the game's own window is scrolled up, and a turn of the wheel at the bottom no longer stops new messages from bringing it down (`SlidingMessageFrame.lua`).
- Levels of players with a surname are read live (yours, the group's, target...) (`TextProcessing.lua`).
- The chat no longer depends on GlassFrame with Details! embedded (`UIManager.lua`).
- Hidden whispers show in their window after [Show Message] (`Whispers.lua`).

## 1.2.2-forever (2026-12-01)

### Changed
- The fade at the top of the chat is off while you scroll up to read older messages, and takes at most a quarter of the chat (`SlidingMessageFrame.lua`).
- The emote picker no longer closes the chat box: while it's open, the box's clickable area reaches over it, and a face only writes its code in (`EditBox.lua`).
- Up and Down arrows skip commands with text after them ("/w Name hi", "/p ...", "/run ..."); Alt + arrows still bring them back (`EditBox.lua`).

### Fixed
- Chat errors in dungeons ("ChatFrameEditBox.lua ... secret number value", "HistoryKeeper.lua ... secret keys", lines not showing): the emote picker reopened the chat box from Glass's code, an arrow-recalled "/w" line changed the box from Glass's code, and the hidden /who's filter stayed on; now that filter is only there while a /who answer is awaited, and never in dungeons or raids (`EditBox.lua`, `TextProcessing.lua`).
- Group members' levels update when they level up; your own too (`TextProcessing.lua`).

## 1.2.1-forever (2026-11-29)

### Added
- Levels of strangers (Trade, General...): found with a hidden /who, one every 6 seconds on your next key press or click, its answer hidden from the chat; kept for 8 hours, also after a reload (`TextProcessing.lua`).
- Whisper icon: stays shown while a whisper is unread (Options > Whisper icon, on by default) (`Whispers.lua`, `OptionsPanel.lua`).

### Changed
- Levels sit right before the name, after the class and race icons (`TextProcessing.lua`).
- The line under the chat box is 2 pixels thick (`EditBox.lua`).

### Fixed
- Separate windows: "Move to New Window" is greyed out in a window that only holds that channel, so no more empty duplicate windows (#3) (`Hyperlinks.lua`).
- A separate window closed with "Close Window" no longer counts as open (the message filters for separate windows stayed on) (`UIManager.lua`).
- The Who list (Friends or Looking For Group window) opened by the hidden /who is closed again; other system lines are no longer hidden meanwhile (`TextProcessing.lua`).

## 1.2.0-forever (2026-11-26)

### Added
- Chat bubbles (Options, on by default): Glass, Solid, Rounded and Underline looks, line color and position, pointer, background opacity, text size and color, bubble size, height and the speaker's name; in dungeons and raids, where bubbles are locked, the Glass font and size (`ChatBubbles.lua`, `Assets/bubbleTail.tga`, `Assets/bubbleFade.tga`).
- Levels (Options > Messages, off by default): a player's level before their name, "[60] [Aehya]", in difficulty color, from levels seen in the group, guild, friends, target, mouseover, nameplates and /who (`TextProcessing.lua`).
- Whisper windows: right click a message to copy it (`Whispers.lua`).
- "Lock Window" in a separate window's menu when the game's menu leaves it out (`Copy.lua`).

### Changed
- Less work per message: texture, link, Prat timestamp and channel notice checks are skipped when the message can't need them (`TextProcessing.lua`).
## 1.1.8-forever (2026-11-23)

### Added
- Fade at the top (Options > Messages, off by default): the messages fade out smoothly as they reach the top edge of the chat, instead of being cut off (`SlidingMessageFrame.lua`, `MessageLine.lua`, `Assets/topFadeMask.tga`).
- Details! "Chat Tab Embed": the meter shows in the Glass tab it's embedded in, and hides with it (`SlidingMessageFrame.lua`, `UIManager.lua`).

### Fixed
- No "string conversion on a secret value... tainted by Glass" error in dungeons: the message filters for separate windows run only while one is open (`TextProcessing.lua`, `Whispers.lua`).
- The chat box's fade-in can't leave it invisible in the game's controller mode (`EditBox.lua`).
- The chat box stays visible while typing when another addon fades it out (ForeverImmersion while mounted) (`EditBox.lua`).

## 1.1.7-forever (2026-11-21)

### Added
- `/glass report`: a window with the game and Glass versions, the chat's frames as they are, the last times one was hidden or made invisible (with the code that did it) and the addons loaded, ready to copy into a bug report (`Config.lua`, `EditBox.lua`).

### Fixed
- Separate windows follow the Fade out option: off, their messages stay (`SlidingMessageFrame.lua`).
- The whisper sound plays when the game skips its own (`Whispers.lua`).
- Whisper window titles take the class color from a clicked name (`Whispers.lua`).
- Up/Down history skips only protected commands: no blocked action on /target, /reload comes back (`EditBox.lua`).
- Class and race icons sit level with the name (`TextProcessing.lua`).

## 1.1.6-forever (2026-11-16)

### Fixed
- The Combat Log can be undocked: it becomes a normal window of the game's (shown, sized and placed at the mouse, so the game's drag code no longer fails every frame), its minimize and resize buttons in the chat buttons' style; docked again, it goes back in place. Left undocked, it stays where it was after a reload (`SlidingMessageFrame.lua`, `UIManager.lua`, `ChatTab.lua`).
- The other tabs (Guild, Party, whispers) follow the last docked fixed tab instead of always the Combat Log's: they went along with an undocked Combat Log (`ChatDock.lua`).

## 1.1.5-forever (2026-11-16)

### Added
- Whispering someone from the game (a name clicked in the chat, "Whisper" in a player's menu) opens their Glass whisper window, ready to type, in their class color (`Whispers.lua`).
- Whisper windows: links in their colors (items by quality, quests by difficulty); Shift-click links go into the reply box being typed in (`Whispers.lua`).

### Fixed
- The game's hidden chat window is anchored to the screen, not to GlassFrame: the Edit Mode layout saved the chat relative to GlassFrame, so the chat was gone with Glass turned off. Layouts saved that way are repaired a few seconds after logging in (`SlidingMessageFrame.lua`, `UIManager.lua`).
- The selected tab line (and box styles) follow Battle.net whisper tabs whose sizes the game hides (`ChatTab.lua`).
- Hovering a profession link in a whisper window no longer opens its window; clicks pass the chat window to the game (`Whispers.lua`).

## 1.1.4-forever (2026-11-15)

### Changed
- Whisper windows: the reply box only takes the keyboard when clicked; sending a message lets go of it, and opening a conversation from the list doesn't focus it (`Whispers.lua`).
- Options: choices that follow another setting are named "Default" (`OptionsPanel.lua`).

### Fixed
- Whispering in combat in an instance no longer causes ADDON_ACTION_BLOCKED: the whisper goes to the chat box, ready to send (`Whispers.lua`).

## 1.1.3-forever (2026-11-12)

### Added
- Whisper windows: right click the title for the game's menu for that player (invite, add friend...), with "Report Player" (their last message this session), "Who", and "Copy Character Name" through the Glass copy window (`Whispers.lua`).
- Whisper list: right click a name for the same menu, with "Close conversation" last; the list stays open while the menu is open (`Whispers.lua`).
- Whisper list: names in class color; it keeps 20 conversations, never dropping ones with unread messages (`Whispers.lua`).
- Separate windows' tabs fade like the main chat's (`ChatTab.lua`).
- Edit Mode movers for the voice chat buttons and the chat alerts (`EditMode.lua`, `UIManager.lua`).
- Community invite links open the Communities window (`Hyperlinks.lua`).

## 1.1.2-forever (2026-11-10)

### Added
- Whisper windows (phone look): new messages fade in while the older ones glide up (`Whispers.lua`).
- Chat buttons: "Move left / right" and "Move down / up" sliders, -50 to 50 pixels (`ChatButtons.lua`, `OptionsPanel.lua`).

### Fixed
- With "Show on mouse over" off, a message that arrived while the mouse was away could fade out once the mouse was over the chat, leaving a gap; mouse over now cancels its timer (`SlidingMessageFrame.lua`).
- The whisper icon's "Above the chat" positions sat over the tab bar; they now go above it (`Whispers.lua`).
- Whisper window corners had darker points (`whisperSoft.tga`).
- A message cut by a whisper window's edge showed as a thin line; slivers thinner than a line of text are hidden (`Whispers.lua`).

## 1.1.1-forever (2026-11-09)

### Fixed
- Other addons hooking the chat's edit box, tabs or dock got errors ("HookScript(object, method, [handler])"): AceHook's HookScript shadowed the game's own on those frames; the game's is kept (`EditBox.lua`, `ChatTab.lua`, `ChatDock.lua`).
- The edit box OnShow replaced the game's and other addons' handlers; it is now added to them (`EditBox.lua`).
- The filter keeping whispers out of separate windows ran inside instances, where it could taint the game's chat code on secret messages; it is now off there (`Whispers.lua`).

## 1.1.0-forever (2026-11-09)

### Added
- Whisper windows: whispers in their own windows instead of the chat, with an icon by the tab bar listing the conversations, and options for the icon, the windows and a sound; a "Phone chat" look with options for its boxes (colors, opacity, corners), the reply box in the chat's edit box style, clickable web and item links (`Whispers.lua`, `OptionsPanel.lua`, `TextProcessing.lua`).
- Whispers are left out of separate chat windows while whisper windows are on (`Whispers.lua`).
- Separate windows: "Background on each message", like the main chat, with the same room around the text (`SlidingMessageFrame.lua`, `OptionsPanel.lua`).
- The bar of a minimized separate window shows the new message glow; an open separate window's tab doesn't (`ChatTab.lua`, `UIManager.lua`).
- Battle.net alert: a smoother fade on its background, and no close button (a click closes it) (`UIManager.lua`).

### Fixed
- The "Previous session" lines of separate windows stayed after their text faded out (`MessageLine.lua`).
- The new message glow of a separate window's tab showed as bright blobs over the game world (`ChatTab.lua`).

## 1.0.11-forever (2026-11-07)

### Added
- With the chat buttons on the right and the tab bar on top, the buttons sit below the bar (`ChatButtons.lua`); the room left for them at the end of the bar in 1.0.10 is gone (`ChatDock.lua`).
- Game alerts: dark text is shown in gold (`UIManager.lua`), and the achievement alert gets a new shield image (`Assets/achievementShield.tga`).

### Fixed
- Messages the game hides from addons ("secret", in dungeons) could not be measured: longer ones were covered by the next message. Their text now grows up on its own and the message above sits on top of it (`MessageLine.lua`, `SlidingMessageFrame.lua`).
- One message failing to show stayed in the queue and made every later one fail: the tab (party chat in a dungeon) stopped showing messages. The queue is always emptied now, and the error is reported once (`SlidingMessageFrame.lua`).
- The emote filter for separate windows ran on whispers and tainted the game's code opening a new whisper tab (errors on Battle.net names): no longer on whispers (`TextProcessing.lua`).
- Errors on Battle.net whisper tabs with a secret name width (`ChatTab.lua`, `ChatDock.lua`), and on typed lines that were secret (`EditBox.lua`).
- The last tab went past the end of the bar: General and Combat Log are counted at their real width, and Battle.net tabs are never shrunk (`ChatDock.lua`).

## 1.0.10-forever (2026-11-06)

### Added
- "Background on the whole line" (Messages) and "Background on the whole bar" (Tabs): the background keeps its opacity to the end instead of fading out over the right half (`MessageLine.lua`, `ChatDock.lua`, `OptionsPanel.lua`).

### Fixed
- The new message line on tabs sat a few pixels left of the name (`ChatTab.lua`).
- With the chat buttons on the right, the first button covered the end of the last tab: the tabs now end before it (`ChatDock.lua`).

## 1.0.9-forever (2026-11-05)

First public release of the 1.0.8 fixes (1.0.8 was only tagged, never published).

### Changed
- The game alerts' background fades over a share of their width, longer on the right, instead of a short fixed fade (`UIManager.lua`).

## 1.0.8-forever (2026-11-05)

### Fixed
- Long messages could overlap the next one when the game hides a message's height: the estimate of its lines now counts the indent of the wrapped lines, with a small margin (`MessageLine.lua`).
- Whisper tabs with Battle.net friends showed no name: such a name can't be measured, so the tab has a fixed room for it (`ChatTab.lua`).
- Shift clicking a map pin gave a blocked action error blamed on Glass: the edit box's margins now use a secure hook instead of replacing the game's function, and the box closes with the game's own function, without its 0.05 second fade (`EditBox.lua`).
- White lines around the new recipe alert icon: the icon is now a smaller square with the Glass border, and goes back to how the game left it when the alert closes (`UIManager.lua`).

## 1.0.7-forever (2026-11-05)

### Fixed
- New recipe alerts showed an error, and their icon came out dark: its icon is round and can't be cut, so it keeps its own look, and the Glass background goes behind everything (`UIManager.lua`).

## 1.0.6-forever (2026-10-23)

### Fixed
- A closed whisper window could stay on screen behind the chat (closing first takes it out of the chat, which showed it as a separate window), and one the game reused could show through the chat with a separate window's background (`UIManager.lua`, `SlidingMessageFrame.lua`).
- Whisper tabs with someone from your Recent Allies list show the Glass icon again (the game now sets it as the tab's own icon); the icon is sharper (`ChatTab.lua`, `TextProcessing.lua`, `Assets/allyIcon.tga`).

### Changed
- The game's other alerts (achievements, loot, money, new recipes...) can have the Glass look too, on by default (Options > Alerts): their background art hidden, the Glass background with thin gold lines at the top and bottom, the Glass font, and the icon in a thin gold Glass border (`UIManager.lua`, `OptionsPanel.lua`).
- Battle.net alerts (a friend coming online...) have the Glass look: the Glass fading background instead of the game's box, a thin gold line at the top, the Glass font, a gold flash, and a Glass close button (`UIManager.lua`, `Assets/Buttons/close.tga`).

## 1.0.5-forever (2026-10-21)

### Added
- Whisper tabs stay open after a reload or logging out, with their messages, until you close them (Battle.net whispers excepted) (`History.lua`).
- Battle.net alerts (a friend coming online...) can be moved in Edit Mode ("Battle.net Alerts"); until then they stay above the chat (`UIManager.lua`, `EditMode.lua`).

### Changed
- New message alert: a softer glow around the line, blending into it, with smooth ends; centered on the tab name and just under it (`ChatTab.lua`, `Assets/Tabs/alertGlow.tga`, `alertLine.tga`).

### Fixed
- A tab dragged out of the chat kept the game's own font size for that window, often bigger than the chat's: it now gets the chat's size, and the tab menu can still change it (`UIManager.lua`, `SlidingMessageFrame.lua`).
- Separate windows now show the messages from earlier sessions too, with the "Previous session" line drawn like in the chat (`History.lua`, `SlidingMessageFrame.lua`, `MessageLine.lua`).

## 1.0.0-forever (2026-10-19)

### Added
- Guild and Party tabs: the first time you log in with a character, Glass offers to create them. Guild, officer and party, raid and instance messages then move out of General into their own tabs, and the interface reloads. Asked once per character, and not if the tabs already exist (`DefaultTabs.lua`, `Button.lua`).
- Track a recipe from the chat: right click a recipe someone linked from their profession window (e.g. "[Alchemy: Greater Healing Potion]") and choose "Track Recipe" (or "Untrack Recipe") (`Hyperlinks.lua`).
- Emotes: :) :( :D ;) :P :O :| :/ xD <3 </3 D: :S :* B) :'( >:( ^^ -_- o.O :3 T_T and :$ in a message show as small faces (a little taller than the text), in the chat and in separate windows. Options > Messages > Emotes: Glass (gold outlines, the default), Classic (yellow faces) or Off. Only players with Glass see them (`TextProcessing.lua`, `OptionsPanel.lua`, `UIManager.lua`, `Assets/Emotes`).
- Emote button (Messages > Emote button, off by default): a small face at the right of the chat box opens the list of emotes; a click writes one where you type (`EditBox.lua`).
- Unread count (Tabs > Unread count, off by default): a small number by the name of a tab you're not looking at, with how many messages came in since (`ChatTab.lua`, `SlidingMessageFrame.lua`).
- Search messages: in a tab's right-click menu, a window to search that tab's messages as you type (`Copy.lua`).
- Timestamps (Messages > Timestamps: off by default, 17:49 or 17:49:05): the time in front of each message, kept with the history. Shift+click the time to write the message in the chat box, click it to copy it (`TextProcessing.lua`, `SlidingMessageFrame.lua`, `History.lua`, `Hyperlinks.lua`).
- Class icons and race icons in front of players' names, and first names only ("Aehya" for "Aehya Bfc"), each one an option in Messages, off by default. Skyborne get an icon too (`TextProcessing.lua`).
- Export and import profiles as text (Profiles page), to keep or share your settings (`OptionsPanel.lua`).

### Changed
- Short channel names ([1], [G], [P]...) are on by default (`init.lua`).
- "Create profile" asks for the new profile's name (`OptionsPanel.lua`).
- The chat buttons beside the chat sit a little closer to it (`ChatButtons.lua`).
- Whispers open in their own tab: the first time Glass runs on an account, the game option New Whispers (Options > Social) goes from In-line to New Tab, once, with a line in the chat saying how to change it back (`DefaultTabs.lua`).
- Players from your Recent Allies list get a Glass icon after their name in the chat (one person, in the Glass gold) instead of the game's yellow one, also in front of their name on a whisper tab (`TextProcessing.lua`, `ChatTab.lua`, `Assets/allyIcon.tga`).
- Separate windows look like the main chat: the same font, shadow and line spacing, the full chat background opacity (they looked lighter), and a window opened with "Open in Separate Window" gets the chat's font size (`SlidingMessageFrame.lua`, `Fonts.lua`, `Hyperlinks.lua`).

### Fixed
- In a busy chat, everything vanished at once a while after the mouse left, even messages that had just arrived. Now only the messages shown when the mouse left go then; later ones fade out on their own time (`SlidingMessageFrame.lua`).
- Links in a separate window often needed several clicks to open: Glass redrew the window every second while the mouse was over it, which lost the click. It now redraws only just before the messages would fade, and never while a mouse button is held (`UIManager.lua`).
- The game's own orange tab glow could show under the Glass alert when many messages came in a row. Its art is removed; the Glass alert is the only one (`ChatTab.lua`).

## 0.15.1-forever (beta) (2026-10-14)

### Added
- "Open in Separate Window" in a channel's menu (right click "[2]" in the chat): the channel moves to a new window, already out of the chat, unlocked so it can be moved. Where it opens is in Options > General > Separate windows ("Opens at": above the chat by default, right or left of it, or the middle of the screen) (`Hyperlinks.lua`, `OptionsPanel.lua`).

### Changed
- The new message alert's gleam is part of the line's length, so it runs all along it even on short tabs; its light is no wider than the line, it fades out towards the ends like the line, and it shows as much on bright colors (Guild's green) as on darker ones (`ChatTab.lua`).
- Separate windows with the Glass look bring their faded messages back while the mouse is over them, like the Glass chat (`UIManager.lua`).
- Separate windows' scroll bar in the Glass look: a thin faint line with a slim marker in the Glass color, and arrows and a "scroll to bottom" button like the chat buttons. The marker no longer jumps for a moment when a message arrives (`SlidingMessageFrame.lua`, `Assets/Buttons`).
- Tabs only light up for guild, officer, party, raid and instance messages (and whispers): say, yell and emotes from anyone nearby lit them all the time (`UIManager.lua`, `OptionsPanel.lua`).

### Fixed
- "Move to New Window" in a channel's menu gave an error and left a broken window (named "Chat 6", not filtered, not updating): clicking a link in Glass didn't tell the game which chat window it was in. Links now pass their window, and that menu option gets it; it is now called "Move to New Tab", since it opens a tab in the chat (#1) (`MessageLine.lua`, `SlidingMessageFrame.lua`, `Hyperlinks.lua`).
- "Copy Character Name" in a player's menu opened from the chat gave an error: the game only lets its own menus copy to the clipboard. It now opens the Glass copy window with the name selected (`Hyperlinks.lua`).
- Text in a window opened with "Move to New Window" was centered (`Fonts.lua`, `SlidingMessageFrame.lua`).
- The new message line crossed the tab name: the game now and then puts the name back a little lower, and a separate window's tab has another height. The name goes back to its place each time, and the line is placed from the name itself (`ChatTab.lua`).

## 0.15.0-forever (beta) (2026-10-14)

### Added
- Tab animations for every style ("Selected tab animation", Options > Tabs). Framed, Solid, Pill and Glossy: with Slide the selected look travels from the old tab to the new one, stretching to its size; with Grow it opens from the middle of the new tab with a small pop while it shrinks away on the old one. Their hover look comes and goes softly too. Underline's bar slides or grows like Minimal's line (`ChatTab.lua`, `OptionsPanel.lua`).
- "Class color" accent for the selected tab: the color of your character's class, in every style (`ChatTab.lua`, `OptionsPanel.lua`).

- New message alert drawn by Glass: a line under the tab name in the chat type color, with a glow that breathes softly and a gleam of light running along it while the tab is unread. It goes away as soon as the tab is read (`ChatTab.lua`, `UIManager.lua`).

### Changed
- Underline's selected bar has softened ends and a glow rising from it that lights the tab name from below (`ChatTab.lua`).
- Images sorted into `Assets/Buttons` and `Assets/Tabs`.
- Less memory churn from the tab animations and alerts: functions, lists and colors are made once and reused (`ChatTab.lua`).

- Lighter when the mouse leaves the chat or a tab is shown: one timer fades all the messages instead of one per message (up to 128 each time); tab width and name color corrections reuse the same functions (`SlidingMessageFrame.lua`, `ChatTab.lua`).

### Fixed
- Tab names didn't get solid with the mouse over the chat (the game's own chat window, hidden under Glass, never feels the mouse). They're now fully solid while the mouse is over the chat or the tab bar, and fade with the messages afterwards (`ChatTab.lua`).
- The tab bar now comes back when the mouse is already over the chat while it fades out (`MainContainerFrame.lua`).
- Memory jumps of tens of MB: after the chat changed size, the game asks to lay out the tabs every frame (sometimes for good), and Glass measured all the tabs again each time. It now does that only when the tabs really changed (`ChatDock.lua`).
- Tab names flickered when the mouse came over the chat: while the tab bar fades back in, the game keeps the tabs' old opacity, and Glass kept making them solid. The tabs now wait solid while the bar is hidden, and the game's own fade no longer mixes with Glass's when the mouse leaves (`ChatTab.lua`).

## 0.14.1-forever (beta) (2026-10-13)

### Fixed
- A new whisper (or any second chat window) gave an error and its tab kept the game's look, with its name cut short. Since 0.13.0, each chat window hooked the edit box with AceHook's HookScript instead of the frame's own (`ScrollOverlayFrame.lua`).

## 0.14.0-forever (beta) (2026-10-12)

### Added
- "Selected line animation" option (Options > Tabs): Slide (the line slides from the old tab to the new one, the default), Grow (it opens from the middle of the new tab) or Off (`ChatTab.lua`, `OptionsPanel.lua`).
- A thin dark outline around the chat button icons and the separate window buttons, so they stand out on any background (`ChatButtons.lua`, new `*Outline.tga` images).

### Changed
- The selected tab line (Minimal style) fades out towards its ends and has a soft glow into the tab. It's now one line for the whole tab bar, so it's never cut off (`ChatTab.lua`, new `tabGlow.tga`).
- Less memory churn in busy chats: no new timer function per message, no copies of message text without codes, no copied message queues (`FadingFrame.lua`, `utils.lua`, `SlidingMessageFrame.lua`).
- Lighter every frame: the selected tab and its line are checked about 30 times a second instead of every frame (every frame only while the line slides), and tab styles are compared without building text (`UIManager.lua`, `ChatTab.lua`).
- The "Previous session" line between old and new messages is now centered, in a dim gold, with a thin line on each side that fades out ("Previous session · 12 Oct, 14:30"), instead of a row of dashes. Lines saved by earlier versions get the new look too (`MessageLine.lua`, `History.lua`, `SlidingMessageFrame.lua`).

### Fixed
- The selected tab line sat 1px lower on Guild, Party and whisper tabs than on General and Combat Log: it now sits on the edge of the tab bar itself (`ChatTab.lua`).
- Changing the chat's height could freeze the game for a moment: every saved message of every tab was measured again at each step of the slider. Height and tab bar changes no longer do that (`SlidingMessageFrame.lua`, `ChatTab.lua`).
- Tabs aligned right (or centered) shook left and right: a tab a pixel wider or narrower moved them by a pixel, which changed the width again. They now only move when off by more than 2px, and the 1px gap the game leaves between tabs is counted (`ChatDock.lua`).

## 0.13.0-forever (beta) (2026-10-12)

### Added
- Spam filter (Options > Messages > Spam filter): hides messages that contain blocked words or phrases. Comes on, with a few gold seller phrases; "Edit list" opens a window to change them. Only Glass stops showing them (`SpamFilter.lua`, `SlidingMessageFrame.lua`, `OptionsPanel.lua`).
- Separate windows with the Glass look (Options > General > Separate windows): tabs dragged out of the chat become windows without the default border, with the Glass fading background while the mouse is over them, messages that fade out like in Glass, and minimize, maximize and resize buttons like the chat buttons. The minimized bar gets the Glass look too. Separate windows now come back where you left them after a reload, minimized if they were (`SlidingMessageFrame.lua`, `UIManager.lua`, `ChatButtons.lua`).
- Update notice: Glass Forever quietly tells other players in your guild and group which version it has; if someone has a newer one, a message in chat says so (once per session). Addons can't look online, so this is how the news spreads (`VersionCheck.lua`).
- "Tab style" option with seven styles: Minimal (as before), Framed (rounded background and bronze border), Solid (filled tabs), Underline (a bar under the selected tab), Pill (capsule-shaped tabs), Glossy (raised, glossy buttons) and Classic (the game's own tabs) (`ChatTab.lua`, new images in `Assets/`).
- "Accent color" option for the selected tab: style default, bronze, gold, cyan, silver, green, purple or red. Works on every style, Classic included (`ChatTab.lua`).
- "Name color" option for the tab names: auto, gold, white, silver or dark. Auto now uses white on the selected Solid tab when the letters have an outline, so it stays readable (`ChatTab.lua`, `OptionsPanel.lua`).
- "Arrow keys history" option (Options > Messages > Misc, on by default): the Up and Down arrows in the chat box go through what you typed, without holding Alt. The last 32 lines are kept after logging out or /reload, per character (`EditBox.lua`).

### Fixed
- After a reload, a separate window could end up hidden inside the chat, or be closed (`UIManager.lua`).
- Docking a window again showed the messages of the tab that was open before (`UIManager.lua`).
- The new message glow of a party tab looked white: pale chat colors are now stronger in the glow, and blues lean to sky blue (`ChatTab.lua`).
- "Unread messages" sat on top of the last messages and was hard to read: it's now under the chat (under the edit box while it's open) (`ScrollOverlayFrame.lua`, `NewMessageAlertFrame.lua`).
- Chinese and Korean letters showed as squares (and Cyrillic ones with some fonts): the chat, edit box, tabs and separate windows now use the game's own fonts for those letters, and the chosen font for the rest (`Fonts.lua`, `SlidingMessageFrame.lua`).

## 0.12.0-forever (beta) (2026-10-11)

### Added
- Edit box styles (Options > Edit Box > Style, also in Edit Mode): Minimal, the new default, fades out at the ends like the messages, with a thin line in the color of the chat you're typing in (say, party, whisper...); Solid is the previous plain dark box; Framed has rounded corners and a border in the chat's color (`EditBox.lua`, `OptionsPanel.lua`, `EditMode.lua`).
- Glass Forever shows its logo in the game's AddOns list (`Glass.toc`, `logo.tga`).

### Fixed
- The game's own edit box border could show again behind the Glass edit box (`EditBox.lua`).
- Tabs with no new messages piled up a "Previous session" line every session. Those lines now only show between messages, and history saved by earlier versions is tidied up (`History.lua`).
- The chat buttons could end up in the wrong place (where the game puts them) after a while. They now always go back to the chosen position (`ChatButtons.lua`).

## 0.11.0-forever (beta) (2026-10-11)

### Added
- Tabs options (Options > AddOns > Glass Forever > Tabs): tab font and font size, tab bar height, spacing between tabs, tab bar background opacity, and an option to turn off the tab alerts (colored glow and tab bar reveal). Tab font size and tab bar height are also in Edit Mode (`OptionsPanel.lua`, `EditMode.lua`, `Fonts.lua`, `ChatDock.lua`, `ChatTab.lua`, `UIManager.lua`).
- Tab bar position: above or below the messages, with horizontal and vertical offsets for fine adjustment (`ChatDock.lua`, `SlidingMessageFrame.lua`, `ChatTab.lua`).
- Tab alignment: left, center or right along the tab bar (`ChatDock.lua`, `ChatTab.lua`).
- "Fade out" options for the tab bar (Tabs) and for the messages (Messages): turn them off to keep the tab bar or the messages always visible (`ChatDock.lua`, `SlidingMessageFrame.lua`, `UIManager.lua`).
- Tab bar position, alignment and both "Fade out" options are also in Edit Mode (`EditMode.lua`).
- Chat buttons (Options > General > Chat buttons): the game's chat buttons (friends, channels and voice chat, mute and deafen, emotes and languages) can be shown beside, above or below the chat (left, right, top left, top right, bottom left or bottom right), with plain icons in the Glass color. They appear and fade with the tab bar. Off by default (`ChatButtons.lua`, `MainContainerFrame.lua`, `UIManager.lua`, `OptionsPanel.lua`).

### Fixed
- The "jump to the newest messages" button didn't move when the chat height changed (`ScrollOverlayFrame.lua`).
- Long tab names were cut ("Combat L..."): the tab is now as wide as the full name (`ChatTab.lua`).
- The Combat Log covered the tabs when the tab bar was made taller. It now follows the tab bar height (`SlidingMessageFrame.lua`).
- Whisper tabs were cut off at the end of the tab bar, and with several whispers most of them couldn't be seen. When the tabs don't fit, they now get less space around their names first, then whisper names get "...", then the other chats' names. The game's arrow with the list of chats only appears when even that isn't enough (`ChatDock.lua`, `ChatTab.lua`).
- Chat history from earlier sessions was shown mixed with the current one, with nothing to tell them apart. A gray line now marks where each earlier session ended, with its date and time (`History.lua`).

## 0.10.1-forever (beta) (2026-10-10)

### Fixed
- Changing the font, font size, width or height (in the options or in Edit Mode) caused a "Usage: self:SetWidth(width)" error. The tabs now resize to their text again (`ChatTab.lua`).

## 0.10.0-forever (beta) (2026-10-10)

### Added
- Glass can be moved and configured in Blizzard's Edit Mode: width, height, font, font sizes, background opacity and fade out delay (`EditMode.lua`, using LibEditMode).
- Web links in chat (`https://...`, `www....`) are clickable and open a window to copy them (`TextProcessing.lua`, `Hyperlinks.lua`, `Copy.lua`).
- "Copy chat text" in the tab right-click menu shows the tab's messages as plain text, ready to copy (`Copy.lua`).
- "Short channel names" option: `[1]` instead of `[1. General]`, `[P]` instead of `[Party]`, `[G]` instead of `[Guild]`, and so on (`TextProcessing.lua`).
- Chat history: the last 50 messages of each tab are saved per character and shown again when you log back in. Can be turned off with "Keep chat history" (`History.lua`).
- More settings in Edit Mode: fade in, fade out and slide in durations, show on mouse over, short channel names, edit box position and edit box opacity (`EditMode.lua`).
- Glass options are in the game's Options window (Options > AddOns > Glass Forever), built with the game's own controls. `/glass` opens them (`OptionsPanel.lua`).
- Tabs (including whispers) can be dragged out of the dock to become separate chat windows, and dragged back to join Glass again, as in the default chat. Separate windows use the Glass font and keep their place after logging out (`UIManager.lua`, `SlidingMessageFrame.lua`, `ChatDock.lua`).

### Changed
- The Copy window, the "unlocked" dialog and the option buttons use the current game style (bronze border, red buttons) instead of the old Classic look (`Copy.lua`, `MoverDialog.lua`, `Button.lua`).
- The chat position (X/Y offset, anchor) is no longer in the options; move the chat in Edit Mode or with "Unlock frame".
- "Unlock frame" highlights the chat with the Edit Mode look (blue border) instead of a green box (`MoverFrame.lua`).
- The "What's new" window shows the Glass Forever versions, in the current game style (`News.lua`).
- Windows, messages and the Edit Mode entry say "Glass Forever" instead of "Glass".
- The "Glass has just been updated" message now appears whenever the version changes, not only when the number goes up (`UIManager.lua`).

### Fixed
- Messages appeared twice after creating a new chat tab, because the default chat frame became visible behind Glass (`UIManager.lua`).
- Long messages that wrap onto several lines no longer overlap the next message when the game hides their height. Glass now counts the lines itself (`MessageLine.lua`).
- "Attempt to perform string conversion on a secret string value (execution tainted by 'Glass')" errors. Glass replaced some of the game's chat functions, which tainted the game's code and broke it on protected ("secret") messages. It now uses secure hooks that run after the game's code (`SlidingMessageFrame.lua`, `ChatTab.lua`, `UIManager.lua`).
- The background of the "jump to the newest messages" button used a wrong image path (`ScrollOverlayFrame.lua`).
- With short channel names on, channel notices ("Changed Channel: ...") showed only the number. They now keep the full channel name (`TextProcessing.lua`).
- Frame rate spikes: moving the mouse over the chat animated the messages of every tab, including hidden ones; the update loop repeated itself after slow frames; the selected tab line was resized every frame; removing old messages created garbage; long messages measured the same words again and again. All fixed (`SlidingMessageFrame.lua`, `UIManager.lua`, `ChatTab.lua`, `MessageLine.lua`).
- Messages that arrived in a hidden tab now fade out normally when the tab is opened (`SlidingMessageFrame.lua`).
- Whispers didn't reveal the tab bar and their tab glow was invisible. Whisper tabs now glow steadily in the whisper color and the tab bar appears, like the other chat types (`UIManager.lua`, `ChatTab.lua`).

## 1.9.0-forever1 (beta)

First release of the WoW: Forever fork, based on Glass 1.9.0-alpha1. It was released with the original Glass version number; later releases use their own numbering, starting at 0.10.0-forever (see above).

### Fixed
- Arithmetic on "secret number" values when sizing message lines (`MessageLine.lua`).
- Arithmetic on "secret number" values when scrolling with the mouse wheel (`SlidingMessageFrame.lua`).
- Chat was blank after login until switching tabs (`UIManager.lua`).
- Tabs showing blank or overlapping after switching (`UIManager.lua`).
- Whisper windows: error when closing, and blank tab when re-opening (`UIManager.lua`, `SlidingMessageFrame.lua`).
- Combat Log text was cut off on the left edge (`SlidingMessageFrame.lua`).

### Added
- Tab glow in the color of the chat type, for any tab (`UIManager.lua`, `ChatTab.lua`).
- Tab bar is revealed when a message arrives for an unselected tab (`UIManager.lua`).
- Thin line above the selected tab (`ChatTab.lua`).

### Known issues
- Multi-line messages may overlap.
- Only tested on WoW: Forever.
