-- Cool GUI Example (v3.14) — ultra-compact starter using addSettingsPreset().
-- Copy this file as the base for any new Roblox script.

local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/library.lua?t=" .. os.time()))()

local UI = CoolGUI.new({
    title        = "Cool GUI",
    subtitle     = "Template",
    version      = CoolGUI.Version, -- your script's own version, e.g. "v1.0"
    glyph        = "C",
    theme        = "obsidian", -- obsidian | void | carbon | midnight | slate
    configFolder = "CoolGUI",
    toggleKey    = Enum.KeyCode.RightShift, -- false = no hotkey
})

UI:addHomeTab({ news = { "Settings that fold out under their toggle", "Key combos like Ctrl+F" } }) -- also takes discord = "https://discord.gg/..."
local tabMain = UI:addTab("General",  UI:addCategory("Main"), { icon = "sliders" })
local tabMap  = UI:addTab("Map",      UI:addCategory("World"), { icon = "map" })
local tabMisc = UI:addTab("Settings", UI:addCategory("Misc"), { icon = "gear" })

-- Main -> General
local overview = tabMain:addGroup("Overview", true)
local stats = overview:addStatGrid({
    { id = "state",  label = "Toggle", value = "OFF" },
    { id = "slider", label = "Value",  value = "50" },
    { id = "mode",   label = "Mode",   value = "Option A" },
    { id = "theme",  label = "Theme",  value = UI:getTheme() },
}, 2)
local progress = overview:addProgressBar("Sample Progress", "Updated by the slider below.", 50)

local controls = tabMain:addGroup("Controls Example", true)
local exampleToggle = controls:addToggle("Example Toggle", "Its setting shows below while it is on.", false, function(on)
    stats.set("state", on and "ON" or "OFF", on and UI.Theme.SuccessText or UI.Theme.TextPrimary)
    tabMain:setBadge(on and "ON" or "", "success")
    UI:setStatus("Toggle: " .. (on and "ON" or "OFF"), on and "success" or "default")
    UI:log("Example Toggle " .. (on and "on" or "off")) -- listed under Settings > Activity
end, "exampleToggle")
UI:foldUnder(exampleToggle, controls:addSlider("Its Setting", nil, 1, 10, 5, nil, { flag = "itsSetting" }))
controls:addButton("Example Button", "Runs a callback and fires a toast.", "Run", function()
    UI:notify("Action Complete", "Button callback fired cleanly.", "success")
    UI:setStatus("Last action: Run", "success")
end, "accent")
controls:addSlider("Example Slider", "Double-click to type, right-click to reset.", 0, 100, 50, function(val)
    stats.set("slider", val); progress.set(val)
    UI:setStatus("Slider: " .. tostring(val))
end, { flag = "exampleSlider" })
controls:addNumberBox("Step Counter", "Adjust with -/+ or typing.", 0, 50, 5, function(val)
    UI:setStatus("Counter: " .. tostring(val))
end, { step = 1, flag = "stepCounter" })
controls:addColorPicker("Highlight Color", "HSV & hex picker.", Color3.fromRGB(58, 130, 246), function(col)
    UI:setStatus(string.format("Color: #%02X%02X%02X", math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5)))
end, "highlightColor")

local inputs = tabMain:addGroup("Selections & Input", true)
local mode = inputs:addDropdown("Mode", "Single-select dropdown.", { "Option A", "Option B", "Option C" }, 1, function(choice)
    stats.set("mode", choice); UI:setStatus("Mode: " .. choice)
end, "mode")
inputs:addToggle("Lock Mode", "Greys out the row above.", false, function(on) mode.setEnabled(not on) end, "lockMode")
inputs:addMultiDropdown("Targets", "Multi-select dropdown.", { "One", "Two", "Three" }, { One = true }, function(list)
    UI:setStatus("Targets: " .. tostring(#list))
end, "targets")
inputs:addInput("Custom Text", "Triggers on focus lost.", "Enter text...", "", function(text)
    if text ~= "" then UI:setStatus("Input: " .. text) end
end, "customText")
inputs:addBanner("Dropdowns with 8+ items auto-show a filter box. All controls save to Configs.", "info")

-- World -> Map
local mapGroup = tabMap:addGroup("Map Example", true)
mapGroup:addPlayerDropdown("Target Player", "Live-synced player list.", { includeNone = true }, function(plr)
    UI:setStatus("Player: " .. (plr and plr.Name or "None"))
end)
mapGroup:addDropdown("Location", "Auto-search dropdown (8+ items).", {
    "Spawn", "City Center", "North Docks", "West Ridge",
    "East Plaza", "Sky Island", "Lava Zone", "Ice Cavern", "Secret Cave",
}, 1, function(choice) UI:setStatus("Location: " .. choice) end, "location")
mapGroup:addCopyRow("Copy Place ID", "Copies the current PlaceId.", function() return tostring(game.PlaceId) end, "Copy")

-- Misc -> Settings (one-line preset: Theme, UI Scale, Toggle Key, Toast Preview, Window Actions, Configs)
tabMisc:addSettingsPreset({
    toastPreview = true,
    onTheme = function(name) stats.set("theme", name) end,
})

local advanced = tabMisc:addGroup("Collapsed by Default", false)
advanced:addLabel("Pass false as the second argument to addGroup() to start collapsed.")

UI:applyAutoLoad()
return UI
