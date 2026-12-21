# Cool GUI

Minimal, polished **Obsidian Dark Glass** Roblox UI template extracted from [`spts-testing`](https://github.com/Qryptic0/spts-testing). Zero game-specific modules—just a clean shell, reusable components, a built-in JSON config system, and a `Main / World / Misc` starter example.

## Quick Run

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/cool_gui.lua"))()
```

## Features

- Translucent dark glass shell with soft dual drop shadow, integer pixel snapping, and small-screen viewport clamping
- **Smooth `RenderStepped` dragging** (mouse & touch) + **bottom-right resize grip**
- Header window controls: **Minimize**, **Maximize** (button + double-click header), and **two-click Close**
- **Rebindable hide/show key** (`RightShift` default; `Esc` / `Backspace` clears) with scale pop and dynamic subtitle
- **Toast notifications** (`UI:notify`) with shrinking progress bar, click-to-dismiss, and 4-toast cap
- **Built-in Config Manager** (`tab:addConfigGroup()`) — JSON profiles with Save / Load / Delete / Reset + Auto-Load on Run (gracefully warns if the executor lacks file APIs)
- **Active-tab accent bar**, collapsible sidebar categories (`Main / General`, `World / Map`, `Misc / Settings`), and collapsible groups
- **5 built-in accent presets**: `obsidian`, `emerald`, `violet`, `amber`, `crimson`
- Floating dropdown overlay (single-select & multi-select) that never clips inside scroll frames
- Clean teardown on re-execute (`_CoolGUI_Teardown`) so duplicate windows and listeners don't pile up

## API Cheat Sheet

Replace Section 3 (`-- === 3. EXAMPLE USAGE ===`) at the bottom of `cool_gui.lua`:

```lua
local UI = CoolGUI.new({
    title        = "My Script",
    subtitle     = "v1 Hub",
    version      = "v1.0",
    glyph        = "M",
    theme        = "obsidian", -- obsidian | emerald | violet | amber | crimson
    configFolder = "MyScript", -- keeps saved configs separate from other scripts
    toggleKey    = Enum.KeyCode.RightShift,
})

local cat   = UI:addCategory("Main")
local tab   = UI:addTab("General", cat)
local group = tab:addGroup("Section Title", true) -- false = start collapsed

-- Optional last arg (`flag`) opts the control into Save / Load / Reset automatically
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
group:addLabel("Wrapped helper or status text.")

-- Drop-in Config Manager card (put in Settings tab)
tab:addConfigGroup("Configs", true)

-- Config & window helpers
UI:registerFlag("custom", function() return val end, function(v) val = v end, defaultVal)
UI:saveConfig("default")
UI:loadConfig("default")
UI:deleteConfig("default")
UI:resetConfig()
UI:applyAutoLoad() -- call once at the end after creating all controls

UI:notify("Title", "Message", "success", 3.5) -- info | success | warning | danger
UI:setStatus("Running", "success")          -- default | success | warning | danger
UI:setToggleKey(Enum.KeyCode.Insert)
UI:toggle()
UI:setVisible(false)
UI:destroy()
```

## Prompting Tip

When starting a new Roblox script with an AI, paste something like:

> Use my template at `https://github.com/Qryptic0/cool-gui` (`cool_gui.lua`) for the UI. Keep Sections 1 & 2 intact, set a unique `configFolder`, flag settings you want saved, and only replace Section 3 with tabs for `[your features]`.
