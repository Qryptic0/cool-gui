-- Cool GUI Example (Main / World / Misc)
-- Loads library.lua from GitHub (cache-busted) and builds a complete starter hub.
-- Copy this file as the base for any new Roblox script.

local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/library.lua?t=" .. os.time()))()

local UI = CoolGUI.new({
    title          = "Cool GUI",
    subtitle       = "Template",
    version        = "v3.0",
    glyph          = "C",
    theme          = "obsidian", -- obsidian | void | carbon | midnight | slate
    configFolder   = "CoolGUI",
    configVersion  = 1,
    perPlace       = false,      -- true = separate configs per PlaceId
    autoSave       = false,      -- true = debounced auto-save on change
    toggleKey      = Enum.KeyCode.RightShift,
    mount          = "auto",     -- auto (gethui -> CoreGui -> PlayerGui)
    search         = true,
    floatingToggle = true,
    saveWindow     = true,
    notifyErrors   = true,
})

local catMain  = UI:addCategory("Main")
local tabMain  = UI:addTab("General", catMain)

local catWorld = UI:addCategory("World")
local tabMap   = UI:addTab("Map", catWorld)

local catMisc  = UI:addCategory("Misc")
local tabMisc  = UI:addTab("Settings", catMisc)

-- Main -> General (last arg on each control is its optional config flag)
local overviewGroup = tabMain:addGroup("Overview", true)
local stats = overviewGroup:addStatGrid({
    { id = "state",  label = "Toggle", value = "OFF" },
    { id = "slider", label = "Value",  value = "50" },
    { id = "mode",   label = "Mode",   value = "Option A" },
    { id = "theme",  label = "Theme",  value = UI:getTheme() },
}, 2)
local progress = overviewGroup:addProgressBar("Sample Progress", "Updated by the slider below.", 50)

local controlsGroup = tabMain:addGroup("Controls Example", true)
controlsGroup:addToggle("Example Toggle", "Simple on/off switch.", false, function(on)
    stats.set("state", on and "ON" or "OFF", on and UI.Theme.SuccessText or UI.Theme.TextPrimary)
    tabMain:setBadge(on and "ON" or "", "success")
    UI:setStatus("Toggle: " .. (on and "ON" or "OFF"), on and "success" or "default")
end, "exampleToggle")
controlsGroup:addButton("Example Button", "Runs a callback and fires a toast.", "Run", function()
    UI:notify("Action Complete", "Button callback fired cleanly.", "success")
    UI:setStatus("Last action: Run", "success")
end, "accent")
controlsGroup:addSlider("Example Slider", "Drag to adjust (double-click to type, right-click to reset).", 0, 100, 50, function(val)
    stats.set("slider", val)
    progress.set(val)
    UI:setStatus("Slider: " .. tostring(val))
end, { flag = "exampleSlider" })
controlsGroup:addNumberBox("Step Counter", "Adjust exact numbers with -/+ or typing.", 0, 50, 5, function(val)
    UI:setStatus("Counter: " .. tostring(val))
end, { step = 1, flag = "stepCounter" })
controlsGroup:addColorPicker("Highlight Color", "Pick a color with HSV & hex.", Color3.fromRGB(58, 130, 246), function(col)
    UI:setStatus(string.format("Color: #%02X%02X%02X", math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5)))
end, "highlightColor")

local inputsGroup = tabMain:addGroup("Selections & Input", true)
inputsGroup:addDropdown("Mode", "Single-select floating dropdown.", { "Option A", "Option B", "Option C" }, 1, function(choice)
    stats.set("mode", choice)
    UI:setStatus("Mode: " .. choice)
end, "mode")
inputsGroup:addMultiDropdown("Targets", "Multi-select dropdown with indicator dots.", { "One", "Two", "Three" }, { One = true }, function(list)
    UI:setStatus("Targets: " .. tostring(#list))
end, "targets")
inputsGroup:addInput("Custom Text", "Triggers when focus leaves the box.", "Enter text...", "", function(text)
    if text ~= "" then UI:setStatus("Input: " .. text) end
end, "customText")
inputsGroup:addBanner("Tip: Dropdowns with 8+ items auto-show a filter box. All controls above save to Configs.", "info")

-- World -> Map
local mapGroup = tabMap:addGroup("Map Example", true)
mapGroup:addPlayerDropdown("Target Player", "Auto-updates when players join or leave.", { includeNone = true }, function(plr)
    UI:setStatus("Player: " .. (plr and plr.Name or "None"))
end)
mapGroup:addDropdown("Location", "Demo of auto-search dropdown (8+ items).", {
    "Spawn", "City Center", "North Docks", "West Ridge",
    "East Plaza", "Sky Island", "Lava Zone", "Ice Cavern", "Secret Cave",
}, 1, function(choice)
    UI:setStatus("Location: " .. choice)
end, "location")
mapGroup:addCopyRow("Copy Place ID", "Copies the current game PlaceId.", function() return tostring(game.PlaceId) end, "Copy")
mapGroup:addBanner("Add teleport, ESP, or map controls here.", "info")

-- Misc -> Settings
local interfaceGroup = tabMisc:addGroup("Interface", true)
local themeIdx = table.find(CoolGUI.ThemeNames, UI:getTheme()) or 1
interfaceGroup:addDropdown("Theme", "Switch dark shades across the entire GUI.", CoolGUI.ThemeNames, themeIdx, function(name)
    UI:setTheme(name)
    stats.set("theme", name)
    UI:setStatus("Theme: " .. name)
end, "uiTheme")
interfaceGroup:addSlider("UI Scale", "Resize the whole interface (right-click to reset).", 75, 130, math.floor(UI:getScale() * 100 + 0.5), function(pct)
    UI:setScale(pct / 100)
end, { step = 5, suffix = "%" })
interfaceGroup:addKeybind("Toggle UI Key", "Click to rebind (Esc / Backspace clears).", UI:getToggleKey(), function(kc)
    UI:setToggleKey(kc)
    UI:notify("Keybind Updated", kc and ("Toggle key set to " .. kc.Name) or "Toggle key cleared (use floating pill to restore).", "info")
end, nil, "toggleKey")
interfaceGroup:addButtonRow("Toast Preview", "Test glass toast notification styles.", {
    { text = "Info",  style = "default", callback = function() UI:notify("Info", "Neutral notification.", "info") end },
    { text = "OK",    style = "success", callback = function() UI:notify("Success", "Everything worked.", "success") end },
    { text = "Warn",  style = "warning", callback = function() UI:notify("Warning", "Heads up.", "warning") end },
    { text = "Error", style = "danger",  callback = function() UI:notify("Error", "Something failed.", "danger") end },
})
interfaceGroup:addButtonRow("Window Actions", "Quick UI controls.", {
    { text = "Center", style = "default", callback = function() UI:resetWindow() end },
    { text = "Hide",   style = "default", callback = function() UI:setVisible(false) end },
    { text = "Unload", style = "danger",  callback = function() UI:destroy() end },
})

tabMisc:addConfigGroup("Configs", true)

local advancedGroup = tabMisc:addGroup("Collapsed by Default", false)
advancedGroup:addLabel("Pass false as the second argument to addGroup() to start a section collapsed.")

-- Auto-load last saved profile if enabled in Configs
UI:applyAutoLoad()

return UI
