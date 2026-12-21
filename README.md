# Cool GUI

Minimal, polished **Dark Glass** Roblox UI library & starter template extracted from [`spts-testing`](https://github.com/Qryptic0/spts-testing). Zero game-specific modules—just the shell, components, search, dark themes, toasts, confirm dialogs, stat grids, and a built-in JSON config system.

## Quick Run (Demo)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/cool_gui.lua"))()
```

Or run `example.lua` directly (same thing—`cool_gui.lua` cache-busts and forwards to it):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/example.lua"))()
```

## Files

- **`library.lua`** — Pure reusable UI library (`return CoolGUI`). Load this via `loadstring` in future scripts.
- **`example.lua`** — Clean `Main / World / Misc` starter script showing every widget.
- **`cool_gui.lua`** — Thin cache-busted wrapper pointing to `example.lua` so the original URL stays valid.

## Features

- Translucent dark glass shell with soft dual drop shadow, integer pixel snapping, and small-screen viewport clamping
- **Smooth `RenderStepped` dragging** (mouse & touch) + **bottom-right resize grip**
- **Saves window position, size, scale, floating pill position & theme** across runs (`_meta.json`) + `UI:resetWindow()` to re-center
- **Visual craft** — Per-theme border, divider, muted-text & semantic tint calibration, top-edge specular glass highlight, concentric corner/type tokens, subtle scrollbars, delayed fade-in tooltips, keyboard dropdown navigation (`↑`/`↓`/`Enter`/`Esc`), selected-item auto-scroll, toast dedup + optional action buttons, and viewport-resize re-clamping
- **Floating draggable reopen pill** when hidden (great for touch/mobile or if you clear the toggle key)
- Header window controls: **Minimize**, **Maximize** (button + double-click header), and **two-click Close**
- **Rebindable hide/show key** (`RightShift` default; `Esc` / `Backspace` clears)
- **Built-in Search Bar** — filters across groups (`Esc` clears), opens collapsed matches, dims tabs with no hits
- **Auto-search inside long dropdowns** — dropdowns with **8+ items** automatically get an inline filter box
- **Live Theme Switcher** (`UI:setTheme`) — shifts the **entire GUI** (including live toasts) between 5 dark/black shades: `obsidian`, `void`, `carbon`, `midnight`, `slate`
- **Toast Notifications** (`UI:notify`) with progress bar, click-to-dismiss, and 4-toast cap
- **Confirm Modal** (`UI:confirm`) — dark-glass confirmation popup (`Esc` or backdrop click cancels)
- **Power Controls** — `addColorPicker` (HSV + hex overlay), `addNumberBox` (`- / +` stepper), `addProgressBar`, `addCopyRow`, `addBanner`, `addPlayerDropdown` (live-synced), `addStatGrid`, tab badges (`tab:setBadge`), `UI:prompt` modal, `UI:createMiniHud` readout pill, and keybind conflict detection + Hold mode
- **Config Manager v2** (`tab:addConfigGroup()`) — JSON profiles with schema versioning + migration hook, optional debounced `autoSave`, `perPlace` scoping, **Export / Import** JSON, `UI:getFlag` / `UI:getFlags` / `UI:setFlag`, **two-click Delete**, **confirmed Reset**, and safe Auto-Load validation
- **Safe Mounting & Lifecycle** — Auto-mounts `gethui() → CoreGui → PlayerGui` (with `protect_gui`), wraps user callbacks with error guard + rate-limited toasts, exposes `UI.Capabilities`, and provides `UI:track()`, `UI:loop()`, `UI:onUnload()`, and `UI:isAlive()`
- **Unified `Escape` Priority** — `Keybind capture → Confirm modal → Dropdown → Search bar`
- Clean teardown on re-execute (`_CoolGUI_Teardown`) so duplicate windows and listeners don't pile up

## Using `library.lua` in a New Script

```lua
local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/library.lua?t=" .. os.time()))()

local UI = CoolGUI.new({
    title          = "My Script",
    subtitle       = "Hub",
    version        = "v1.0",
    glyph          = "M",
    theme          = "obsidian", -- obsidian | void | carbon | midnight | slate
    configFolder   = "MyScript", -- keeps configs separate per script
    configVersion  = 1,
    perPlace       = false,      -- true = scope configs by game.PlaceId
    autoSave       = false,      -- true = debounced auto-save on change
    toggleKey      = Enum.KeyCode.RightShift,
    mount          = "auto",     -- auto | gethui | coregui | playergui
    search         = true,
    floatingToggle = true,
    saveWindow     = true,
    notifyErrors   = true,
})

local cat   = UI:addCategory("Main")
local tab   = UI:addTab("General", cat)
local group = tab:addGroup("Section Title", true) -- false = start collapsed

-- Live 2-column stat tiles
local stats = group:addStatGrid({
    { id = "fps",  label = "FPS",  value = "--" },
    { id = "mode", label = "Mode", value = "Idle" },
}, 2)
stats.set("mode", "Active", UI.Theme.SuccessText)

-- Optional last arg (`flag`) opts the control into Save / Load / Reset
group:addToggle("Toggle", "Description", false, function(on) end, "myToggle")
group:addButton("Button", "Description", "Run", function() end, "accent") -- default | accent | success | warning | danger
group:addButtonRow("Actions", "Multiple buttons on one row", {
    { text = "Save", style = "success", callback = function() end },
    { text = "Del",  style = "danger",  callback = function() end },
})
group:addDropdown("Dropdown", "Description", { "A", "B", "C" }, 1, function(choice, idx) end, "myDrop")
group:addMultiDropdown("Multi", "Description", { "One", "Two" }, { One = true }, function(list) end, "myMulti")
group:addSlider("Slider", "Drag or double-click value", 0, 100, 50, function(val) end, { step = 1, suffix = "", flag = "mySlider" })
group:addInput("Input", "Description", "Placeholder...", "", function(text, enterPressed) end, "myInput")
group:addKeybind("Keybind", "Click to rebind (Esc / Backspace clears)", Enum.KeyCode.F, function(newKey) end, function(pressedKey) end, "myKey")
group:addColorPicker("Color", "HSV + hex", Color3.fromRGB(58, 130, 246), function(col) end, "myColor")
group:addNumberBox("Count", "Stepper", 0, 100, 10, function(val) end, { step = 1, flag = "myCount" })
local prog = group:addProgressBar("Progress", "Status bar", 50)
group:addCopyRow("Copy JobId", "One-click copy", function() return game.JobId end, "Copy")
group:addBanner("Important note inside a group.", "info") -- info | success | warning | danger
group:addPlayerDropdown("Target", "Live-synced players", { excludeSelf = true, includeNone = true }, function(plr) end)
group:addLabel("Wrapped helper or status text.")

tab:setBadge("ON", "success") -- "" clears badge
UI:prompt("Rename", "New name...", function(text) end, { confirmText = "Save" })
local hud = UI:createMiniHud({ { id = "fps", label = "FPS", value = "60" } })

-- Drop-in Config Manager card (put in Settings tab)
tab:addConfigGroup("Configs", true)

-- Window, modal & config helpers
UI:setTheme("void")
UI:setScale(1.0) -- 0.75 to 1.35 (saved in _meta.json)
UI:resetWindow()
UI:confirm("Are you sure?", "This cannot be undone.", function() end, { confirmText = "Yes", style = "danger" })
UI:notify("Title", "Message", "success", 3.5, { actionText = "Open", onAction = function() end }) -- info | success | warning | danger
UI:setStatus("Running", "success")          -- default | success | warning | danger
UI:setToggleKey(Enum.KeyCode.Insert)
UI:toggle()
UI:setVisible(false)
UI:applyAutoLoad() -- call once at the end after creating all controls

-- Safe lifecycle & executor helpers
local loop = UI:loop(0.5, function(dt) end) -- auto-stops when GUI unloads
UI:onUnload(function() end)                -- runs cleanup on close/re-execute
UI:track(connection)                       -- auto-disconnects on unload
print(UI.MountTarget, UI.Capabilities.files, UI.Capabilities.clipboard)
UI:destroy()
```

## Prompting Tip

When starting a new Roblox script with an AI, paste something like:

> Use `https://github.com/Qryptic0/cool-gui` (`library.lua` via `loadstring` with `?t=` cache-bust) for the UI—reference `example.lua` for the API. Use a unique `configFolder`, flag settings to save, put `tab:addConfigGroup("Configs", true)` under `Misc -> Settings`, and end with `UI:applyAutoLoad()`.
