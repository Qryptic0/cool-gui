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

-- 2. One of every control, in a second hub
local calls = {}
local function log(name) return function(...) calls[name] = { ... } end end
CoolGUI.Themes.ocean = { Accent = Color3.fromRGB(0, 160, 160) } -- a custom preset with only one color of its own
local UI = CoolGUI.new({ title = "Test", configFolder = "Smoke", autoSave = true, theme = "ocean" })
check("two hubs run side by side", UI:isAlive() and demo:isAlive() and UI.ScreenGui.DisplayOrder > demo.ScreenGui.DisplayOrder and UI.Root.Position ~= demo.Root.Position)
local again = runExample()
check("starting a hub again replaces only that hub", again:isAlive() and not demo:isAlive() and UI:isAlive())
again:destroy()
check("closing one hub leaves the other open", not again:isAlive() and UI:isAlive())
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

-- 5. Rows that are turned off or hidden, and custom rows
tab:select()
local rows = tab:addGroup("Rows", true)
local function row(title) return find(UI, "TextLabel", title).Parent.Parent end
local function dividers() local n = 0; for _, d in ipairs(rows.frame:GetChildren()) do if d.ClassName == "Frame" and d.Visible and d.Size == UDim2.new(1, 0, 0, 1) then n += 1 end end return n end
local r1 = rows:addToggle("First", "", false, log("first"), "first")
local r2 = rows:addDropdown("Second", "", { "Aa", "Bb" }, 1, nil, "second")
local r3 = rows:addKeybind("Third", "", Enum.KeyCode.J, nil, log("held"), nil, { mode = "hold", onRelease = log("let go") })
local custom = rows:addRow("Fourth", "Custom", 200, 60)
local button = rows:addButton("Fifth", "", "Go")
local note = rows:addLabel("Just text")
r1.setEnabled(false)
local shield = r1.row:FindFirstChild("DisabledShield")
check("a disabled row is covered", shield.Visible and not r1.isEnabled() and shield.ZIndex > 3)
UI:setFlag("first", true)
check("a disabled row still takes values from code", r1.get() and calls.first[1] == true)
r1.setEnabled(true)
check("and comes back", not shield.Visible and r1.isEnabled())
click(UI, "Aa"); local wasOpen = find(UI, "Frame", "DropdownPanel") ~= nil; r2.setEnabled(false)
check("disabling closes the row's list", wasOpen and find(UI, "Frame", "DropdownPanel") == nil)
local input = { UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode.J, Position = mouse }
UserInput.InputBegan:Fire(input, false); r3.setEnabled(false)
check("disabling lets go of a held key", calls.held ~= nil and calls["let go"] ~= nil)
calls.held = nil; press("J"); r3.setEnabled(true)
check("a disabled keybind does nothing", calls.held == nil)
local before = dividers()
r1.setVisible(false); r3.setVisible(false); press("J")
check("hidden rows take their line along", before == 5 and dividers() == 3 and not r1.row.Visible)
check("a hidden keybind still works", calls.held ~= nil)
rows:setExpanded(false); rows:setExpanded(true)
check("a hidden row stays hidden when its group opens", not r1.row.Visible and custom.row.Visible and dividers() == 3)
local function results(text)
    press("Slash"); typeInto(focusedBox, text); advance(0.3)
    local none = find(UI, "TextLabel", "First") == nil
    press("Escape"); advance(0.3)
    return not none
end
local hiddenHit = results("first"); r1.setVisible(true)
check("search skips hidden rows", not hiddenHit and results("first"))
rows:setVisible(false)
check("search skips hidden groups", not results("first") and not rows.frame.Visible)
rows:setVisible(true)
check("a custom row fits its content", custom.content.Size.X.Offset == 200 and custom.row.Size.Y.Offset >= 60 and custom.content.Parent == custom.row)
custom.setEnabled(false)
check("a custom row can be disabled", custom.row:FindFirstChild("DisabledShield").Visible)
check("buttons and labels work too", UI:setRowEnabled(button, false) and UI:setRowVisible(note, false) and not UI:setRowEnabled(note, false)
    and not UI:setRowEnabled({}, false) and not UI:setRowEnabled(nil, false) and not note.Parent.Visible)

-- 6. Two hubs share the keys: the front window, or the one under the pointer, answers
local second = CoolGUI.new({ title = "Second", guiName = "Second", configFolder = "Second", saveWindow = false })
second:addTab("Tab"):addGroup("G"):addToggle("T")
local function place(ui, x, y, w, h) rawget(ui.Root, "_state").props.AbsolutePosition = v2(x, y); rawget(ui.Root, "_state").props.AbsoluteSize = v2(w, h) end
place(UI, 0, 0, 300, 300); place(second, 200, 200, 300, 300)
local function searched() local box = focusedBox; press("Escape"); return box and (box:IsDescendantOf(UI.ScreenGui) and UI or box:IsDescendantOf(second.ScreenGui) and second) or nil end
local function ctrlK() held[Enum.KeyCode.LeftControl] = true; press("K"); held[Enum.KeyCode.LeftControl] = nil end
mouse = v2(900, 600); ctrlK(); local far = searched()
mouse = v2(50, 50); ctrlK(); local onFirst = searched()
mouse = v2(250, 250); ctrlK(); local overlap = searched()
check("Ctrl+K opens one search, in the right window", far == second and onFirst == UI and overlap == second)
local function clickAt(x, y) UserInput.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1, KeyCode = Enum.KeyCode.Unknown, Position = v2(x, y) }, true) end
clickAt(250, 250); local stays = second.ScreenGui.DisplayOrder > UI.ScreenGui.DisplayOrder
clickAt(50, 50)
check("clicking a window brings it to the front", stays and UI.ScreenGui.DisplayOrder > second.ScreenGui.DisplayOrder)
second:destroy()

-- 7. Taking over from a hub made with v3.7 or older, which had one shared slot
local function oldHub(name)
    local gui = Instance.new("ScreenGui"); gui.Name = name; gui.Parent = game:GetService("CoreGui")
    local hub = { gui = gui, closed = false }
    sharedEnv._CoolGUI_Teardown = function() hub.closed = true; gui:Destroy() end
    return hub
end
local stranger = oldHub("SomeoneElse")
local mineNew = CoolGUI.new({ guiName = "Mine" })
check("an older hub with another name stays open", not stranger.closed and mineNew:isAlive())
mineNew:destroy(); stranger.gui:Destroy()
local sameName, newer = oldHub("Mine"), nil
newer = CoolGUI.new({ guiName = "Mine" })
check("an older hub with the same name is closed", sameName.closed and sharedEnv._CoolGUI_Teardown == nil); newer:destroy()
local unnamed = oldHub("CoolGUI")
newer = CoolGUI.new({ configFolder = "Folder" })
check("so is one that never had a name", unnamed.closed and newer.ScreenGui.Name == "Folder"); newer:destroy()
mouse = v2(0, 0)

-- 8. Keys on toggles, Favorites, activity log: used, then remembered by the next start
local function build(folder)
    local ui = CoolGUI.new({ guiName = "Nine", configFolder = folder or "Nine" })
    local page = ui:addTab("Farm", ui:addCategory("Main"))
    local farm = page:addGroup("Auto", true)
    local t1 = farm:addToggle("Farm mobs", "Desc", false, log("mobs"), "mobs")
    local t2 = farm:addToggle("Quests", "Desc", false, log("quests"), nil, { key = Enum.KeyCode.Q })
    local sl = farm:addSlider("Speed", "Desc", 0, 10, 5)
    local more = ui:addTab("More", ui:addCategory("Other"))
    local set = more:addSettingsPreset()
    return ui, page, farm, t1, t2, sl, more, set
end
local function rightClick(row) row:FindFirstChildOfClass("TextButton").InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton2, KeyCode = Enum.KeyCode.Unknown, Position = mouse }); advance(0.1) end
local nine, farmTab, farm, t1, t2, sl, more, set = build()
press("Q"); check("a toggle can start with a key", t2.get() and calls.quests[1] == true and t2.getKey().Name == "Q" and find(nine, "TextButton", "Q") ~= nil)
rightClick(t1.row); local asks = find(nine, "TextButton", "Press key...") ~= nil; press("H")
check("right-click gives a toggle a key", asks and t1.getKey().Name == "H" and not t1.get() and find(nine, "TextButton", "H") ~= nil)
press("H"); check("the key switches it", t1.get() and calls.mobs[1] == true)
t1.setEnabled(false); press("H"); t1.setEnabled(true); check("not while the row is disabled", t1.get())
rightClick(t1.row); rightClick(t1.row); check("a second right-click keeps the key", t1.getKey().Name == "H")
rightClick(t2.row); press("Escape"); press("Q"); check("Escape clears it", t2.getKey() == nil and t2.get() and find(nine, "TextButton", "Q") == nil)
rightClick(t2.row); press("H"); check("a taken key warns", #problems == 1 and string.find(table.remove(problems), "conflicts with 'Farm mobs'", 1, true) ~= nil)
rightClick(t2.row); press("Escape")

check("no Favorites tab before the first pin", find(nine, "TextLabel", "Favorites") == nil)
sl.set(7)
local slRow = nine.ScreenGui and find(nine, "TextLabel", "Speed").Parent.Parent
slRow.MouseEnter:Fire(); click(nine, "Star"); slRow.MouseLeave:Fire()
check("the star pins a row", find(nine, "TextLabel", "Favorites") ~= nil)
check("pinning from code", nine:setRowPinned(t1, true) and not nine:setRowPinned({}, true))
click(nine, "Favorites")
local home = farm.frame
check("Favorites shows the real rows", slRow.Parent ~= home and t1.row.Parent ~= home and t2.row.Parent == home and isShown(slRow) and isShown(t1.row) and find(nine, "TextLabel", "Farm  •  Auto") ~= nil)
farm:setExpanded(false); check("a collapsed group doesn't matter there", isShown(t1.row)); farm:setExpanded(true)
t1.setVisible(false); local gone = not isShown(t1.row); t1.setVisible(true); check("hiding a row does", gone and isShown(t1.row))
click(nine, "Farm")
check("leaving gives them back in order", slRow.Parent == home and t1.row.Parent == home and t1.row.LayoutOrder < t2.row.LayoutOrder and t2.row.LayoutOrder < slRow.LayoutOrder and isShown(slRow))
click(nine, "Favorites"); press("Slash"); mouse = v2(0, 0); typeInto(focusedBox or chat, "speed", "Return"); advance(1)
check("search jumps to a pinned row's own tab", slRow.Parent == home and isShown(slRow))
click(nine, "Favorites"); nine:setRowPinned(t1, false); nine:setRowPinned(sl, false)
check("unpinning the last one leaves a hint", slRow.Parent == home and find(nine, "TextLabel", "Nothing pinned. Point at a row and click the star next to its title.") ~= nil)
click(nine, "Farm"); check("and the tab goes away", find(nine, "TextLabel", "Favorites") == nil)
nine:setRowPinned(sl, true); nine:setRowPinned(t1, true)

nine:notify("Hopped", "New server", "success"); nine:log("Quest claimed"); nine:log("Quest claimed"); nine:log("Died", "danger"); nine:notify("Secret", "x", "info", 1, { log = false })
more:select(); set.logGroup:setExpanded(true); advance(0.2)
check("the log lists toasts and events once", find(nine, "TextLabel", "Hopped: New server") ~= nil and find(nine, "TextLabel", "Quest claimed  (x2)") ~= nil and find(nine, "TextLabel", "Died") ~= nil and find(nine, "TextLabel", "Secret: x") == nil)
click(nine, "Copy"); check("the log can be copied, newest first", string.find(copied, "Died\n", 1, true) ~= nil and string.find(copied, "Died", 1, true) < string.find(copied, "Hopped", 1, true))
advance(2); check("the log is saved, and is not a profile", files["Nine/_log.txt"] ~= nil and not table.find(nine:listConfigs(), "_log"))
for i = 1, 130 do nine:log("Line " .. i) end
check("it keeps the last 100", find(nine, "TextLabel", "Line 31") ~= nil and find(nine, "TextLabel", "Line 30") == nil)
nine:destroy()

nine, farmTab, farm, t1, t2, sl, more, set = build()
check("a restart remembers keys", t1.getKey().Name == "H" and t2.getKey() == nil)
check("and pins, in order", find(nine, "TextLabel", "Favorites") ~= nil and nine.ScreenGui ~= nil)
click(nine, "Favorites"); check("and shows them", find(nine, "TextLabel", "Speed") ~= nil and find(nine, "TextLabel", "Farm mobs") ~= nil)
more:select(); set.logGroup:setExpanded(true); check("and the log", find(nine, "TextLabel", "Line 130") ~= nil)
click(nine, "Clear"); check("the log clears", find(nine, "TextLabel", "Nothing has happened yet.") ~= nil)
nine:destroy()
local plain = CoolGUI.new({ guiName = "Plain", favorites = false, toggleKeys = false, saveLog = false })
local pt = plain:addTab("T"):addGroup("G"):addToggle("P"); rightClick(pt.row); pt.row.MouseEnter:Fire(); plain:log("x"); advance(2)
check("all three can be turned off", find(plain, "TextButton", "Press key...") == nil and find(plain, "TextButton", "Star") == nil and files["Plain/_log.txt"] == nil and not plain:setRowPinned(pt, true)); plain:destroy()

-- 9. Icons, key list, home page, undo, first-start tips
local function hub10(o) o = o or {}; o.guiName, o.configFolder = "Ten", "Ten"; return CoolGUI.new(o) end
local ten = hub10()
local homeTab = ten:addHomeTab({ discord = "https://discord.gg/test", news = { "One", "Two" } })
local hOrder = find(ten, "TextLabel", "Home").Parent
check("home greets and shows the game", find(ten, "TextLabel", "Welcome, Tester") ~= nil and find(ten, "TextLabel", "@Tester  •  Test Game") ~= nil and find(ten, "TextLabel", "•  One\n•  Two") ~= nil)
advance(2.2); check("home counts frames, ping and time", find(ten, "TextLabel", "50 ms") ~= nil and find(ten, "TextLabel", "1h 05m") ~= nil and (find(ten, "TextLabel", "60") or find(ten, "TextLabel", "61") or find(ten, "TextLabel", "59")) ~= nil)
click(ten, "Copy Invite"); check("the invite is copied", copied == "https://discord.gg/test")
check("no icons until the script uses one", hOrder:FindFirstChild("Icon") == nil)
local fight = ten:addTab("Fight", ten:addCategory("Main"), { icon = "sword" })
check("then Home gets its own", hOrder:FindFirstChild("Icon") ~= nil and find(ten, "TextLabel", "Fight").Parent:FindFirstChild("Icon") ~= nil)
fight:setIcon("☠"); check("a character can be an icon", find(ten, "TextLabel", "☠") ~= nil)
fight:setIcon("nonsense"); check("an unknown name warns", #problems == 1 and string.find(table.remove(problems), "no icon named 'nonsense'", 1, true) ~= nil)
for _, name in ipairs(CoolGUI.Icons) do fight:setIcon(name); assert(#find(ten, "TextLabel", "Fight").Parent:FindFirstChild("Icon"):GetChildren() > 0, name) end
local fightG = fight:addGroup("G", true)
local tg = fightG:addToggle("Aura", nil, false, nil, "aura", { key = Enum.KeyCode.F })
local tl = fightG:addSlider("Range", nil, 0, 10, 4, nil, { flag = "range" })
local kb = fightG:addKeybind("Dash", nil, nil, nil, function() end, "dash")
fight:select(); local before = listeners["RunService.RenderStepped"]; homeTab:select(); local open = listeners["RunService.RenderStepped"]; fight:select()
check("frames are counted only while Home is open", open == before + 1 and listeners["RunService.RenderStepped"] == before)
local tset = ten:addTab("Settings"):addSettingsPreset()
advance(2); check("tips on the first start", find(ten, "TextLabel", "Good to Know") ~= nil and string.find(files["Ten/_meta.json"], "json") ~= nil)
click(ten, "Got it")
check("the key list starts hidden", not ten:isKeyListShown() and find(ten, "TextLabel", "Show / hide window") == nil)
ten:setKeyList(true); advance(0.1)
local function inList(text) local b = find(ten, "TextLabel", "Show / hide window").Parent.Parent; for _, d in ipairs(b:GetDescendants()) do if d.ClassName == "TextLabel" and d.Text == text and isShown(d) then return true end end return false end
check("the key list shows keys and states", inList("Aura") and inList("Off") and inList("RShift") and not inList("Dash"))
press("F"); advance(0.1); check("it follows the toggle", inList("On") and not inList("Off"))
kb.set(Enum.KeyCode.G); advance(0.1); check("and new keys", inList("Dash") and inList("G"))
kb.set(nil); tg.setVisible(false); advance(0.1); check("and leaves out what is gone", not inList("Dash") and not inList("Aura")); tg.setVisible(true)

tl.set(9); local undoFn = ten:snapshotConfig(); ten:resetConfig(); check("reset", tl.get() == 4 and not tg.get())
undoFn(); check("a snapshot puts it back", tl.get() == 9 and tg.get())
click(ten, "Settings"); click(ten, "Reset"); click(ten, "Reset"); advance(0.2)
local undoBtn = find(ten, "TextButton", "Undo"); check("Reset offers Undo", undoBtn ~= nil and tl.get() == 4)
if undoBtn then undoBtn.Activated:Fire() end; advance(0.1); check("Undo restores every setting", tl.get() == 9 and tg.get())
ten:saveConfig("a"); tl.set(2); ten:loadConfig("a"); check("loading still works", tl.get() == 9)
ten:destroy(); check("nothing is left running", (listeners["RunService.RenderStepped"] or 0) <= before)
ten = hub10(); ten:addTab("T"):addGroup("G"):addToggle("P"); advance(2)
check("the key list is remembered, the tips are over", ten:isKeyListShown() and find(ten, "TextLabel", "Good to Know") == nil); ten:destroy()

local nav = CoolGUI.new({ guiName = "Nav", tips = false }); local ca, cb = nav:addCategory("A1"), nav:addCategory("B1"); nav:addTab("InB", cb); nav:addTab("InA", ca)
local function orderOf(text) return find(nav, "TextLabel", text).Parent.LayoutOrder end
check("tabs sit under their own category", orderOf("A1") < orderOf("InA") and orderOf("InA") < orderOf("B1") and orderOf("B1") < orderOf("InB")); nav:destroy()

-- A slider that can be typed past its ends
do
    tab:select()
    local tg, got = tab:addGroup("Typing", true), nil
    local wide = tg:addSlider("Wide", "", 50, 300, 125, function(v) got = v end, { step = 5, suffix = "%", flag = "wide", typeMin = 10, typeMax = 1000, typeStep = 0.5 })
    local plainOne = tg:addSlider("Plain", "", 50, 300, 125, nil, { step = 5, suffix = "x" })
    local function typed(label, text) advance(1); click(UI, label); click(UI, label); typeInto(focusedBox, text, "Return") end
    typed("125%", "733.5"); check("typing goes past the slider", wide.get() == 733.5 and got == 733.5 and find(UI, "TextButton", "733.5%") ~= nil)
    typed("733.5%", "99999"); check("but not past typeMax", wide.get() == 1000)
    typed("1000%", "1%"); check("or typeMin", wide.get() == 10)
    UI:setFlag("wide", 412); check("a saved value comes back", wide.get() == 412)
    typed("125x", "733"); check("other sliders keep their range and steps", plainOne.get() == 300); plainOne.set(52); check("also from code", plainOne.get() == 50)
end

-- Mouse buttons as keys
do
    local mk = UI.MouseKeys
    local function side(code) sideHeld[code] = true; advance(0.1); sideHeld[code] = nil; advance(0.1) end
    local function middle(gp)
        local input = { UserInputType = Enum.UserInputType.MouseButton3, KeyCode = Enum.KeyCode.Unknown, Position = mouse }
        UserInput.InputBegan:Fire(input, gp == true); UserInput.InputEnded:Fire(input, gp == true); advance(0.05)
    end
    tab:select()
    local mg = tab:addGroup("Mouse", true)
    local down, up, changed = 0, 0, nil
    local zoom = mg:addToggle("Zoom", "", false)
    local dash = mg:addKeybind("Dash", "", mk.Back, function(kc) changed = kc end, function() down += 1 end, "mouseDash", { mode = "hold", onRelease = function() up += 1 end })
    side(5); check("the back button works as a hold key", down == 1 and up == 1 and find(UI, "TextButton", "Mouse 4") ~= nil)
    sideHeld[5] = true; advance(1); check("holding it counts once", down == 2 and up == 1); sideHeld[5] = nil; advance(0.1)
    rightClick(zoom.row); side(6); check("a toggle takes the forward button", zoom.getKey() == mk.Forward and not zoom.get() and find(UI, "TextButton", "Mouse 5") ~= nil)
    side(6); check("which then switches it", zoom.get() and down == 2)
    rightClick(zoom.row); middle(true); middle(); check("so does the middle button", zoom.getKey() == mk.Middle and not zoom.get())
    middle(true); check("but not when a click lands on a button", not zoom.get())
    zoom.setKey(nil); click(UI, "Mouse 4"); side(6); check("a keybind row takes them too", dash.get() == mk.Forward and changed.Name == "MouseForwardButton")
    local saved = UI:getFlag("mouseDash"); dash.set(nil); UI:setFlag("mouseDash", saved); check("and saves them", saved == "MouseForwardButton" and dash.get() == mk.Forward)
    UI:setToggleKey(mk.Back); side(5); local hidden = not UI.Root.Visible; side(5); check("the window can hide with one", hidden and UI.Root.Visible)
    UI:setToggleKey(Enum.KeyCode.RightShift); dash.set(nil)
end

-- Settings under their toggle
do
    tab:select()
    local fg = tab:addGroup("Folding", true)
    local fly = fg:addToggle("Fly", "", false, nil, "foldFly")
    local flySpeed = fg:addSlider("Fly Speed", "", 1, 100, 50)
    local boost = fg:addToggle("Boost", "", false)
    local much = fg:addNumberBox("How Much", "", 0, 9, 1)
    local note = fg:addLabel("Careful up there")
    local last = fg:addToggle("Last Row", "")
    local function row(text) return find(UI, "TextLabel", text) end
    check("foldUnder takes toggles only", UI:foldUnder(note, fly) == false and string.find(table.remove(problems) or "", "needs a toggle", 1, true) ~= nil)
    check("rows fold away", UI:foldUnder(fly, flySpeed, boost, note) and UI:foldUnder(boost, much) and not row("Fly Speed") and not row("Boost") and not row("How Much") and not row("Careful up there") and row("Last Row") ~= nil)
    check("a toggle can't go under itself", UI:foldUnder(boost, fly) and string.find(table.remove(problems) or "", "can't go under", 1, true) ~= nil)
    fly.setAndApply(true); check("and show with their toggle", row("Fly Speed") and row("Boost") and row("Careful up there") and not row("How Much"))
    boost.set(true); check("also one step deeper", row("How Much") ~= nil)
    local textCol = row("How Much").Parent; check("a bit to the right", textCol:FindFirstChildOfClass("UIPadding").PaddingLeft.Offset == 24 and row("Last Row").Parent:FindFirstChildOfClass("UIPadding").PaddingLeft.Offset == 0)
    fly.set(false); check("everything goes with the first toggle", not row("Boost") and not row("How Much")); 
    flySpeed.setVisible(false); UI:setFlag("foldFly", true); check("a hidden row stays hidden", not row("Fly Speed") and row("Boost")); flySpeed.setVisible(true); check("until it is shown", row("Fly Speed") ~= nil)
    fly.setVisible(false); check("hiding the toggle hides them", not row("Boost")); fly.setVisible(true); UI:setFlag("foldFly", false)
    boost.set(false); press("Slash"); typeInto(focusedBox or chat, "how much", "Return"); advance(1)
    check("search opens a folded row", row("How Much") ~= nil and row("Boost") ~= nil and not fly.get())
    fly.setAndApply(true); fly.setAndApply(false); check("switching folds it again", not row("Boost"))
    UI:setRowPinned(flySpeed, true); click(UI, "Favorites"); check("a pinned row shows in Favorites", row("Fly Speed") ~= nil)
    fly.setAndApply(true); fly.setAndApply(false); check("whatever its toggle says", row("Fly Speed") ~= nil)
    UI:setRowPinned(flySpeed, false); tab:select(); check("and folds at home", not row("Fly Speed") and row("Fly") ~= nil)
    fg:setExpanded(false); fly.setAndApply(true); check("a closed group stays closed", not row("Boost")); fg:setExpanded(true); check("and opens with them", row("Boost") ~= nil)
    last.setAndApply(true)
end

-- Key combos
do
    tab:select()
    local cg = tab:addGroup("Combos", true)
    local function down(name) held[Enum.KeyCode[name]] = true; UserInput.InputBegan:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode[name], Position = mouse }, false); advance(0.05) end
    local function up(name) held[Enum.KeyCode[name]] = nil; UserInput.InputEnded:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode[name], Position = mouse }, false); advance(0.05) end
    local plain, combo = cg:addToggle("Plain", "", false, nil, nil, { key = Enum.KeyCode.G }), cg:addToggle("Combo", "", false)
    down("LeftControl"); press("G"); up("LeftControl"); check("a plain key works with Ctrl held", plain.get()); plain.set(false)
    rightClick(combo.row); down("RightControl"); check("Ctrl waits for a second key", combo.getKey() == nil and find(UI, "TextButton", "Ctrl+...") ~= nil)
    press("G"); up("RightControl"); check("a combo is picked", combo.getKey() == UI:combo("Ctrl", Enum.KeyCode.G) and not combo.get() and not plain.get() and find(UI, "TextButton", "Ctrl+G") ~= nil)
    down("LeftControl"); press("G"); up("LeftControl"); check("it goes before the plain key", combo.get() and not plain.get())
    press("G"); check("which still works alone", plain.get() and combo.get())
    rightClick(combo.row); down("LeftAlt"); up("LeftAlt"); check("one key alone is still a key", combo.getKey() == Enum.KeyCode.LeftAlt)
    rightClick(combo.row); down("LeftAlt"); UserInput.WindowFocusReleased:Fire(); up("LeftAlt"); check("alt-tab picks nothing", combo.getKey() == Enum.KeyCode.LeftAlt and find(UI, "TextButton", "Press key...") ~= nil); press("Escape"); check("Escape clears it", combo.getKey() == nil)
    local ons, offs = 0, 0
    local hold = cg:addKeybind("Hold It", "", nil, nil, function() ons += 1 end, "comboHold", { mode = "hold", onRelease = function() offs += 1 end })
    UI:setFlag("comboHold", "Shift+H"); check("a saved combo comes back", hold.get() == UI:combo("Shift", Enum.KeyCode.H) and UI:getFlag("comboHold") == "Shift+H")
    down("LeftShift"); down("H"); local during = ons == 1 and offs == 0; up("LeftShift"); check("a hold ends with either key", during and offs == 1); up("H"); check("and only once", offs == 1)
    UI:setFlag("comboHold", "Foo+F"); check("a broken save is no key", hold.get() == nil)
    local picked; local only = cg:addKeybind("Which Key", "", Enum.KeyCode.Z, function(kc) picked = kc end); check("a row that only reports takes single keys", find(UI, "TextButton", "Z") ~= nil); click(UI, "Z")
    down("LeftControl"); up("LeftControl"); check("as before", picked == Enum.KeyCode.LeftControl and only.get() == picked)
    UI:setToggleKey(UI:combo("Alt", Enum.KeyCode.M)); down("LeftAlt"); press("M"); local hid = not UI.Root.Visible; press("M"); up("LeftAlt"); check("the window can hide with one", hid and UI.Root.Visible)
    UI:setToggleKey(Enum.KeyCode.RightShift); plain.setKey(nil); hold.set(nil)
end

-- Fixed in v3.14
do
    tab:select()
    local fx = CoolGUI.new({ guiName = "Fixes", configFolder = "Fixes", autoSave = true })
    local page = fx:addTab("Page"); local fg = page:addGroup("Group", true)
    local settings = fx:addTab("Setup"):addSettingsPreset({ toastPreview = true })
    local function warns() local n = #problems; table.clear(problems); return n end
    mouse = v2(0, 0); page:select()

    -- Side buttons only count while Roblox is in front
    local side = fg:addToggle("Side", "", false, nil, nil, { key = fx.MouseKeys.Back })
    local function back() sideHeld[5] = true; advance(0.05); sideHeld[5] = nil; advance(0.05) end
    UserInput.WindowFocused:Fire(); back(); local works = side.get(); side.set(false)
    UserInput.WindowFocusReleased:Fire(); back(); local ignored = not side.get(); UserInput.WindowFocused:Fire()
    check("a side button in another program does nothing", works and ignored); back(); check("and works again after coming back", side.get())

    -- An error that keeps coming back is reported once
    local runs = 0
    fx:loop(0, function() runs += 1; error("again") end); advance(2); local many = warns()
    check("a loop that keeps failing warns once", runs > 30 and many == 1)
    advance(31); check("and again after a while", warns() >= 1); fx:loop(0, function() return false end)

    -- Toasts that wait for a click
    fx:notify("Update ready", "x", "info", math.huge, { actionText = "Reload" })
    for i = 1, 6 do fx:notify("Toast " .. i, "x") end
    check("newer toasts leave one that waits for a click", find(fx, "TextLabel", "Update ready") ~= nil and find(fx, "TextLabel", "Toast 6") ~= nil and find(fx, "TextLabel", "Toast 3") == nil)
    for i = 1, 5 do fx:notify("Stay " .. i, "x", "info", math.huge) end
    check("until only those are left", find(fx, "TextLabel", "Update ready") == nil and find(fx, "TextLabel", "Stay 1") == nil and find(fx, "TextLabel", "Stay 5") ~= nil)

    -- A row that goes away while it waits for a key
    local gone, stays = fg:addToggle("Gone", ""), fg:addToggle("Stays", "", false, nil, nil, { key = Enum.KeyCode.V })
    rightClick(gone.row); gone.row:Destroy(); press("V"); check("a removed toggle does not eat the next key", stays.get()); stays.set(false)
    local bind = fg:addKeybind("Bind", "", Enum.KeyCode.X); click(fx, "X"); bind.button.Parent:Destroy(); press("V")
    check("nor does a removed keybind row", stays.get()); stays.setKey(nil)

    -- Loading a config: quiet, not held up by a callback that waits, and the right player
    local after, loops = nil, 0
    fg:addToggle("Old Style", "", false, function(on) while on and fx:isAlive() and loops < 1000 do loops += 1; task.wait() end end, "oldStyle")
    fg:addToggle("After", "", false, function(on) after = on end, "after")
    local ann = addPlayer("Ann"); Players.PlayerAdded:Fire(ann)
    local who = fg:addPlayerDropdown("Who", "", { includeNone = true }, nil, "who"); who.set(3); local chosen = who.button.Text
    fx:setStatus("Busy"); fx:setFlag("after", true)
    local saved = select(2, fx:exportConfig()); local data = game:GetService("HttpService"):JSONDecode(saved); data.oldStyle = true; fx:setFlag("after", false)
    Players.PlayerRemoving:Fire(ann); ann:Destroy(); local ben = addPlayer("Ben"); Players.PlayerAdded:Fire(ben); advance(0.1)
    fx:importConfig(game:GetService("HttpService"):JSONEncode(data))
    check("a callback that loops does not stop the rest of a config", after == true and loops == 1); advance(0.2); check("and keeps running", loops > 5); loops = 1000
    check("a config loads without extra messages", find(fx, "TextLabel", "Keybind Updated") == nil and find(fx, "TextLabel", "Busy") ~= nil)
    check("a saved player who left is not someone else", string.find(chosen, "Ann", 1, true) ~= nil and string.find(who.button.Text, "Ben", 1, true) == nil); Players.PlayerRemoving:Fire(ben); ben:Destroy()

    -- Saving
    advance(2); click(fx, "Setup"); local nameBox; for _, d in ipairs(fx.ScreenGui:GetDescendants()) do if d.ClassName == "TextBox" and d.Text == "default" and isShown(d) then nameBox = d end end
    nameBox:CaptureFocus(); nameBox.Text = "my ne"; fx:setFlag("after", false); fx:setFlag("after", true); advance(3)
    check("auto-save leaves a name that is being typed", nameBox.Text == "my ne" and fx:setAutoLoad(true, "fresh") == false); nameBox.Text = "fresh"; nameBox:ReleaseFocus(true)
    check("auto-load saves a new profile first", files["Fixes/fresh.json"] == nil)
    for _, d in ipairs(fx.ScreenGui:GetDescendants()) do if d.ClassName == "TextLabel" and d.Text == "Auto-Load on Run" and isShown(d) then d.Parent.Parent:FindFirstChildOfClass("TextButton").Activated:Fire() end end
    advance(0.2); check("when its switch goes on", files["Fixes/fresh.json"] ~= nil and fx:applyAutoLoad() == true)

    -- Connections: forgets the ones that are over, and takes none after closing
    local signal, live = newSignal("Test"), nil
    live = fx:track(signal:Connect(function() end))
    for _ = 1, 2000 do fx:track(signal:Connect(function() end)):Disconnect() end
    fx:destroy(); check("closing still ends old connections", not live.Connected)
    local late, ran = fx:track(signal:Connect(function() end)), false
    fx:onUnload(function() ran = true end)
    check("a closed hub takes no new connections, and cleans up at once", not late.Connected and ran and listeners.Test == 0)
    warns(); tab:select()
end

-- The server hop add-on
do
    local asked, went, queued = {}, {}, {}
    local list = { { id = "test-server", playing = 1, maxPlayers = 9 }, { id = "full", playing = 9, maxPlayers = 9 }, { id = "quiet", playing = 2, maxPlayers = 9 }, { id = "busy", playing = 7, maxPlayers = 9 } }
    local oldGet = Methods.HttpGet
    Methods.HttpGet = function(_, url, fresh) table.insert(asked, fresh == true); return game:GetService("HttpService"):JSONEncode({ data = list }) end
    Methods.TeleportToPlaceInstance = function(_, _, id) table.insert(went, id) end
    sharedEnv.queueonteleport = function(code) table.insert(queued, code) end
    local function hop(opts) return loadServerHop().hop(opts) end
    local ok, id = hop({ autoExecUrl = "https://example.com/hub.lua" })
    check("a hop picks the emptiest other server from a new list", ok and id == "quiet" and went[1] == "quiet" and asked[1])
    check("and starts a new copy of the script there", queued[1] == 'loadstring(game:HttpGet("https://example.com/hub.lua", true))()')
    hop(); hop(); check("the next hop takes another one, until none are left", went[2] == "busy" and went[3] == "quiet")
    check("nothing fits: it says so", select(1, hop({ maxPlayers = 1 })) == false)
    Methods.HttpGet, Methods.TeleportToPlaceInstance, sharedEnv.queueonteleport = oldGet, nil, nil
end

-- 10. A script error is reported, not thrown; closing leaves nothing behind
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
