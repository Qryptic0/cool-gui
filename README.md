# Cool GUI

Minimal **Obsidian / Tekkit Dark Glass** Roblox UI template stripped out of [`spts-testing`](https://github.com/Qryptic0/spts-testing). No game-specific modules—just the shell, components, and a clean `Main / World / Misc` starter example.

## Quick Run

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/cool_gui.lua"))()
```

## Features

- Translucent dark glass window with soft dual drop shadow and crisp integer positioning
- Smooth `RenderStepped` dragging (mouse & touch)
- Header window controls: **Minimize**, **Maximize** (also double-click header), and **two-click Close**
- **`RightShift`** hide/show with scale animation
- Collapsible sidebar categories (`Main`, `World`, `Misc`) and collapsible groups
- Floating dropdown overlay (single-select & multi-select) that never clips inside scroll frames
- Clean teardown on re-execute (`_CoolGUI_Teardown`) so duplicate windows and listeners don't pile up

## API Cheat Sheet

Edit the `-- === EXAMPLE USAGE ===` section at the bottom of `cool_gui.lua`:

```lua
local cat = UI:addCategory("Main")
local tab = UI:addTab("General", cat)

local group = tab:addGroup("Section Title", true) -- false = start collapsed

group:addToggle("Toggle", "Description", false, function(state) end)
group:addButton("Button", "Description", "Click", function() end, "default") -- default | accent | success | danger
group:addDropdown("Dropdown", "Description", { "A", "B", "C" }, 1, function(choice, idx) end)
group:addMultiDropdown("Multi", "Description", { "One", "Two" }, { One = true }, function(list) end)
group:addSlider("Slider", "Description", 0, 100, 50, function(val) end, { step = 1, suffix = "" })
group:addInput("Input", "Description", "Placeholder...", "", function(text, enterPressed) end)
group:addLabel("Wrapped helper or status text.")

UI:setStatus("Sidebar footer text")
UI:setVisible(false)
UI:destroy()
```

To rebrand the window, change the `CONFIG` table near the top of `cool_gui.lua`.
