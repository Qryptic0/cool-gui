-- Runs the example and one of every control the way a user would, and fails on any error or warning.
-- Start it with: bash tests/run.sh path/to/luau

local passed, failed = 0, 0
local function check(name, ok) -- ok is worked out first, so a check can take an expected warning off the list
    for _, p in ipairs(problems) do print("      " .. p); ok = false end
    table.clear(problems)
    if ok then passed += 1 else failed += 1; print("FAIL  " .. name) end
end
local function isShown(obj)
    while obj and obj.ClassName ~= "ScreenGui" do
        if not obj.Visible then return false end
        obj = obj.Parent
    end
    return obj ~= nil
end
local function find(UI, class, text) -- the first visible object of that class with that text (or name)
    for _, d in ipairs(UI.ScreenGui:GetDescendants()) do
        if d.ClassName == class and (d.Name == text or d.Text == text) and isShown(d) then return d end
    end
    return nil
end
local function click(UI, text)
    local button = find(UI, "TextButton", text)
    local label = not button and find(UI, "TextLabel", text) or nil -- tabs and headers are a label inside a button
    if label and label.Parent.ClassName == "TextButton" then button = label.Parent end
    if button then button.Activated:Fire(); advance(0.1) else table.insert(problems, "no button '" .. text .. "'") end
end
local function typeInto(box, text, key)
    box:CaptureFocus()
    box.Text = text
    advance(0.05)
    if key then press(key) end
end

-- 1. The example starts, and switching themes leaves no text behind in another theme's color
local demo = runExample()
advance(1)
check("example.lua starts", demo:isAlive() and demo.Version == CoolGUI.Version)
for _, theme in ipairs({ "void", "carbon", "midnight", "slate", "obsidian" }) do
    demo:setTheme(theme)
    advance(0.5)
    local stale = {}
    for name, preset in pairs(CoolGUI.Themes) do
        for _, token in ipairs({ "TextPrimary", "TextSecondary", "TextMuted" }) do
            if name ~= theme then stale[preset[token]:ToHex()] = true end
        end
    end
    for _, token in ipairs({ "TextPrimary", "TextSecondary", "TextMuted" }) do stale[demo.Theme[token]:ToHex()] = nil end
    local left = 0
    for _, d in ipairs(demo.ScreenGui:GetDescendants()) do
        if (d.ClassName == "TextLabel" or d.ClassName == "TextButton" or d.ClassName == "TextBox") and stale[d.TextColor3:ToHex()] then left += 1 end
    end
    check("theme '" .. theme .. "' recolors all text", demo:getTheme() == theme and left == 0)
end

-- 2. One of every control: starting a new hub unloads the old one first
local calls = {}
local function log(name) return function(...) calls[name] = { ... } end end
CoolGUI.Themes.ocean = { Accent = Color3.fromRGB(0, 160, 160) } -- a custom preset with only one color of its own
local UI = CoolGUI.new({ title = "Test", configFolder = "Smoke", autoSave = true, theme = "ocean" })
check("a new hub closes the old one", UI:isAlive() and not demo:isAlive())
check("a custom theme fills its gaps", UI:getTheme() == "ocean" and UI.Theme.GroupBg == CoolGUI.Themes.obsidian.GroupBg)

local tab = UI:addTab("Main tab", UI:addCategory("Main"))
local other = UI:addTab("Other tab", UI:addCategory("More"))
local g = tab:addGroup("Controls", true)
local toggle = g:addToggle("Toggle", "Desc", false, log("toggle"), "toggle")
g:addButton("Button", "Desc", "Press me", log("button"), "accent")
g:addButtonRow("Row", "Desc", { { text = "One", callback = log("one") }, { text = "Two", style = "danger" } })
local dropdown = g:addDropdown("Dropdown", "Desc", { "A", "B", { label = "C" } }, 1, log("dropdown"), "dropdown")
local multi = g:addMultiDropdown("Multi", "Desc", { "X", "Y" }, { X = true }, log("multi"), "multi")
local slider = g:addSlider("Slider", "Desc", 0, 1, 0.5, log("slider"), { step = 0.1, suffix = "x", flag = "slider" })
local number = g:addNumberBox("Number", "Desc", 0, 10, 5, log("number"), { step = 2.5, flag = "number" })
local color = g:addColorPicker("Color", "Desc", Color3.fromRGB(255, 0, 0), log("color"), "color")
local input = g:addInput("Input", "Desc", "Type...", "", log("input"), "input")
local keybind = g:addKeybind("Keybind", "Desc", Enum.KeyCode.F, log("rebound"), log("pressed"), "keybind", { mode = "hold", onRelease = log("released") })
local players = g:addPlayerDropdown("Player", "Desc", { includeNone = true }, log("player"))
local bar = g:addProgressBar("Progress", "Desc", 25)
local stats = g:addStatGrid({ { id = "fps", label = "FPS", value = 60 }, { id = "ping", label = "Ping" } }, 2)
g:addCopyRow("Copy", "Desc", function() return "copied text" end, "Copy it")
g:addBanner("Heads up", "warning")
g:addLabel("A label")
local hidden = other:addGroup("Collapsed", false)
hidden:addToggle("Secret toggle", "Only search finds it.", false)
local preset = other:addSettingsPreset({ toastPreview = true, onTheme = log("theme") })
local hud = UI:createMiniHud({ { id = "fps", label = "FPS", value = 60 } })
advance(1)
check("every control builds", true)

click(UI, "Press me"); click(UI, "One"); click(UI, "Copy it")
check("buttons run their callbacks", calls.button ~= nil and calls.one ~= nil and copied == "copied text")
click(UI, "A"); click(UI, "C")
check("dropdown picks an option", calls.dropdown[2] == 3 and dropdown.button.Text == "C")
click(UI, "X"); click(UI, "Y"); press("Escape")
check("multi-select keeps both", #multi.get() == 2 and #calls.multi[1] == 2 and find(UI, "TextButton", "Y") == nil)
click(UI, "+")
check("number box steps by 2.5", number.get() == 7.5 and number.box.Text == "7.5" and calls.number[1] == 7.5)
UI:setFlag("slider", 0.3)
check("slider values are exact", slider.get() == 0.3 and calls.slider[1] == 0.3)
typeInto(input.box, "hello", "Return")
check("text input submits", calls.input[1] == "hello" and calls.input[2] == true)
press("F")
check("hold keybind fires and releases", calls.pressed ~= nil and calls.released ~= nil)
click(UI, "F"); press("RightShift")
check("binding a key does nothing else, and warns if it is taken", #problems == 1 and string.find(table.remove(problems), "conflicts with", 1, true) ~= nil
    and keybind.get().Name == "RightShift" and UI.Root.Visible and calls.rebound ~= nil)
keybind.set(Enum.KeyCode.G)
click(UI, "#FF0000"); typeInto(find(UI, "TextBox", "#FF0000"), "#00FF00", "Return"); press("Escape")
check("color picker takes a hex color", color.get():ToHex() == "00ff00" and calls.color ~= nil)
local guest = addPlayer("Guest")
Players.PlayerAdded:Fire(guest); players.set(3); Players.PlayerRemoving:Fire(guest); guest:Destroy(); advance(0.1)
check("player list notices who leaves", calls.player ~= nil and calls.player[1] == nil and players.button.Text == "None")
bar.set(80, "Almost"); stats.setMany({ fps = 30, ping = "20 ms" }); hud.setMany({ fps = 30 }); tab:setBadge("ON", "success")
check("live values update", bar.get() == 80 and find(UI, "TextLabel", "20 ms") ~= nil and find(UI, "TextLabel", "FPS: 30") ~= nil)

-- 3. Configs
advance(2)
check("auto-save writes the profile", files["Smoke/default.json"] ~= nil)
toggle.setAndApply(true); UI:saveConfig("mine"); UI:resetConfig()
check("reset restores the defaults", toggle.get() == false and number.get() == 5 and dropdown.button.Text == "A")
check("load brings a profile back", UI:loadConfig("mine") and UI:getFlag("toggle") == true and number.get() == 7.5 and dropdown.button.Text == "C")
check("export and import", UI:importConfig(select(2, UI:exportConfig())) and UI:setAutoLoad(true, "mine") and UI:applyAutoLoad())
click(UI, "Other tab"); click(UI, "Reset"); click(UI, "Cancel"); click(UI, "Import"); press("Escape")
check("dialogs open and close", find(UI, "Frame", "ModalCard") == nil)

-- 4. Window: search, theme, scale, drag, resize, maximize, hide
tab:select(); advance(0.2)
mouse = v2(900, 600); press("Slash")
check("/ is the chat's key away from the window", focusedBox == chat and find(UI, "TextLabel", "-") ~= nil) -- the hint shows this keyboard's key
chat:ReleaseFocus(); mouse = v2(0, 0); press("Slash")
check("/ is the search key over the window", focusedBox ~= nil and focusedBox ~= chat)
typeInto(focusedBox, "secret", "Return"); advance(1)
check("search opens the right tab and group", find(UI, "TextLabel", "Secret toggle") ~= nil and find(UI, "TextLabel", "Heads up") == nil)
UI:setTheme("Slate"); UI:setScale(1.2); advance(0.3)
check("settings follow the window", preset.themeDropdown.button.Text == "slate" and preset.scaleSlider.get() == 120 and UI:setTheme("nope") == false)
local header, grip = find(UI, "TextButton", "MinBtn").Parent, find(UI, "TextButton", "ResizeGrip")
local size = UI.Root.Size
dragFrom(header, 40, 30); dragFrom(grip, 60, 60)
check("drag and resize", UI.Root.Position.X.Offset > 640 and UI.Root.Size.X.Offset > size.X.Offset and files["Smoke/_meta.json"] ~= nil)
size = UI.Root.Size
click(UI, "MaxBtn"); local big = UI.Root.Size; click(UI, "MaxBtn")
check("maximize and restore", big.X.Offset > size.X.Offset and UI.Root.Size == size)
press("RightShift"); local wasHidden = not UI.Root.Visible; dragFrom(find(UI, "TextButton", "FloatingToggle"), 0, 0)
check("hide and reopen", wasHidden and UI.Root.Visible)
UI:notify("Toast", "Click me", "info", math.huge, { actionText = "Do it", onAction = log("toast") }); click(UI, "Do it")
check("toast action", calls.toast ~= nil)

-- 5. A script error is reported, not thrown; closing leaves nothing behind
tab:select(); g:addButton("Broken", "Desc", "Break", function() error("on purpose") end); click(UI, "Break")
check("a broken callback is caught", #problems == 1 and string.find(problems[1], "on purpose", 1, true) ~= nil and table.remove(problems) ~= nil)
UI:onUnload(log("unload"))
click(UI, "CloseBtn"); click(UI, "CloseBtn"); advance(5)
check("two clicks close it", calls.unload ~= nil and not UI:isAlive() and #game:GetService("CoreGui"):GetChildren() == 0)
local left = 0
for name, n in pairs(listeners) do if n ~= 0 then left += n; print("      " .. n .. " x " .. name) end end
check("no listeners left behind", left == 0)

print(string.format("%s: %d checks passed, %d failed", CoolGUI.Version, passed, failed))
if failed > 0 then error("smoke test failed", 0) end
