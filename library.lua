-- Cool GUI Library
-- Minimal, polished Obsidian Dark Glass UI library for Roblox scripts.
-- Extracted from spts-testing and upgraded into a reusable starter.
--
-- Usage:
--   local CoolGUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/library.lua"))()
--   local UI = CoolGUI.new({ title = "My Script", configFolder = "MyScript" })
--
-- Controls:
--   Drag header          Move window (smooth RenderStepped)
--   Drag bottom-right    Resize window
--   Double-click header  Maximize / restore
--   RightShift (default) Show / hide (rebindable via UI:setToggleKey)
--   Floating pill        Appears when hidden so touch/cleared-keybind users can restore
--   Minimize / Maximize  Hide or expand to ~88% of screen
--   Close (X)            Two-click confirm (prevents accidental unload)

local Players = game:GetService("Players")
if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- === 1. THEME PRESETS & HELPERS ===
-- Full-GUI dark / black shade themes (every surface shifts live via UI:setTheme).
local THEMES = {
    obsidian = {
        ShellBg    = Color3.fromRGB(14, 15, 17),
        ShellAlpha = 0.14,
        PanelBg    = Color3.fromRGB(19, 20, 23),
        GroupBg    = Color3.fromRGB(27, 28, 32),
        RowHover   = Color3.fromRGB(34, 36, 41),
        PillBg     = Color3.fromRGB(38, 40, 46),
        InputBg    = Color3.fromRGB(17, 18, 21),
        ScrollBar  = Color3.fromRGB(64, 67, 76),
        ToggleOff  = Color3.fromRGB(68, 70, 76),
    },
    void = {
        ShellBg    = Color3.fromRGB(3, 3, 4),
        ShellAlpha = 0.05,
        PanelBg    = Color3.fromRGB(7, 7, 9),
        GroupBg    = Color3.fromRGB(13, 13, 16),
        RowHover   = Color3.fromRGB(20, 20, 24),
        PillBg     = Color3.fromRGB(24, 24, 29),
        InputBg    = Color3.fromRGB(5, 5, 7),
        ScrollBar  = Color3.fromRGB(48, 48, 56),
        ToggleOff  = Color3.fromRGB(52, 52, 58),
    },
    carbon = {
        ShellBg    = Color3.fromRGB(22, 22, 24),
        ShellAlpha = 0.10,
        PanelBg    = Color3.fromRGB(28, 28, 31),
        GroupBg    = Color3.fromRGB(36, 36, 40),
        RowHover   = Color3.fromRGB(45, 45, 50),
        PillBg     = Color3.fromRGB(50, 50, 56),
        InputBg    = Color3.fromRGB(23, 23, 26),
        ScrollBar  = Color3.fromRGB(78, 78, 86),
        ToggleOff  = Color3.fromRGB(76, 76, 84),
    },
    midnight = {
        ShellBg    = Color3.fromRGB(8, 11, 18),
        ShellAlpha = 0.10,
        PanelBg    = Color3.fromRGB(12, 17, 26),
        GroupBg    = Color3.fromRGB(18, 25, 38),
        RowHover   = Color3.fromRGB(25, 34, 50),
        PillBg     = Color3.fromRGB(30, 40, 58),
        InputBg    = Color3.fromRGB(10, 14, 22),
        ScrollBar  = Color3.fromRGB(56, 70, 96),
        ToggleOff  = Color3.fromRGB(54, 66, 88),
    },
    slate = {
        ShellBg    = Color3.fromRGB(26, 28, 32),
        ShellAlpha = 0.10,
        PanelBg    = Color3.fromRGB(33, 36, 42),
        GroupBg    = Color3.fromRGB(42, 46, 54),
        RowHover   = Color3.fromRGB(50, 55, 64),
        PillBg     = Color3.fromRGB(56, 61, 72),
        InputBg    = Color3.fromRGB(27, 30, 35),
        ScrollBar  = Color3.fromRGB(86, 92, 104),
        ToggleOff  = Color3.fromRGB(80, 86, 98),
    },
}

local THEME_NAMES = { "obsidian", "void", "carbon", "midnight", "slate" }

local function buildTheme(presetName)
    local p = THEMES[presetName] or THEMES.obsidian
    return {
        ShellBg           = p.ShellBg,
        ShellAlpha        = p.ShellAlpha,
        PanelBg           = p.PanelBg,
        GroupBg           = p.GroupBg,
        RowHover          = p.RowHover,
        PillBg            = p.PillBg,
        InputBg           = p.InputBg,
        Border            = Color3.new(1, 1, 1),
        BorderAlpha       = 0.89,
        BorderSoft        = Color3.new(1, 1, 1),
        BorderSoftAlpha   = 0.93,
        DividerAlpha      = 0.93,
        ScrollBar         = p.ScrollBar,
        ToggleOn          = Color3.fromRGB(48, 205, 102),
        ToggleOff         = p.ToggleOff,
        KnobColor         = Color3.new(1, 1, 1),
        Accent            = Color3.fromRGB(58, 130, 246),
        AccentBorder      = Color3.fromRGB(110, 162, 255),
        SuccessTintBg     = Color3.fromRGB(22, 42, 31),
        SuccessTintBorder = Color3.fromRGB(48, 110, 76),
        SuccessText       = Color3.fromRGB(116, 226, 162),
        WarningTintBg     = Color3.fromRGB(48, 34, 20),
        WarningTintBorder = Color3.fromRGB(164, 108, 42),
        WarningText       = Color3.fromRGB(246, 190, 108),
        Danger            = Color3.fromRGB(150, 40, 40),
        DangerTintBg      = Color3.fromRGB(44, 24, 28),
        DangerTintBorder  = Color3.fromRGB(108, 48, 56),
        DangerText        = Color3.fromRGB(240, 128, 134),
        TextPrimary       = Color3.fromRGB(242, 243, 245),
        TextSecondary     = Color3.fromRGB(154, 159, 169),
        TextMuted         = Color3.fromRGB(110, 114, 124),
    }
end

local KEY_LABELS = {
    RightShift   = "RShift",
    LeftShift    = "LShift",
    RightControl = "RCtrl",
    LeftControl  = "LCtrl",
    RightAlt     = "RAlt",
    LeftAlt      = "LAlt",
}

local function keyName(kc)
    if not kc then return "None" end
    return KEY_LABELS[kc.Name] or kc.Name
end

local function optionLabel(opt)
    if type(opt) == "table" then
        return tostring(opt.label or opt[1] or "")
    end
    return tostring(opt)
end

-- === 2. LIBRARY ===
local CoolGUI = {
    Themes = THEMES,
    ThemeNames = THEME_NAMES,
}

function CoolGUI.new(opts)
    opts = opts or {}
    local cfg = {
        GuiName        = opts.guiName or "CoolGUI",
        ConfigFolder   = opts.configFolder or opts.guiName or "CoolGUI",
        Title          = opts.title or "Cool GUI",
        Subtitle       = opts.subtitle or "Template",
        Version        = opts.version or "v2.2",
        Glyph          = opts.glyph or "C",
        ToggleKey      = opts.toggleKey or Enum.KeyCode.RightShift,
        Width          = opts.width or 684,
        Height         = opts.height or 512,
        MinWidth       = opts.minWidth or 540,
        MinHeight      = opts.minHeight or 360,
        Status         = opts.status or "Ready",
        Theme          = opts.theme or "obsidian",
        Search         = (opts.search ~= false),
        FloatingToggle = (opts.floatingToggle ~= false),
        SaveWindow     = (opts.saveWindow ~= false),
    }

    -- Clean up any previous instance on re-execute
    local globalEnv = (type(getgenv) == "function" and getgenv()) or _G
    if type(globalEnv._CoolGUI_Teardown) == "function" then
        pcall(globalEnv._CoolGUI_Teardown)
        globalEnv._CoolGUI_Teardown = nil
    end

    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
    local existing = PlayerGui:FindFirstChild(cfg.GuiName)
    if existing then existing:Destroy() end

    -- Executor filesystem helpers (safe nil fallback in Studio)
    local fsWrite  = (type(writefile) == "function" and writefile) or (type(globalEnv.writefile) == "function" and globalEnv.writefile) or nil
    local fsRead   = (type(readfile) == "function" and readfile) or (type(globalEnv.readfile) == "function" and globalEnv.readfile) or nil
    local fsIsFile = (type(isfile) == "function" and isfile) or (type(globalEnv.isfile) == "function" and globalEnv.isfile) or nil
    local fsDel    = (type(delfile) == "function" and delfile) or (type(globalEnv.delfile) == "function" and globalEnv.delfile) or nil
    local fsIsDir  = (type(isfolder) == "function" and isfolder) or (type(globalEnv.isfolder) == "function" and globalEnv.isfolder) or nil
    local fsMkDir  = (type(makefolder) == "function" and makefolder) or (type(globalEnv.makefolder) == "function" and globalEnv.makefolder) or nil
    local fsList   = (type(listfiles) == "function" and listfiles) or (type(globalEnv.listfiles) == "function" and globalEnv.listfiles) or nil

    local cfgDir = tostring(cfg.ConfigFolder):gsub("\\", "/"):gsub("/+$", ""):gsub("[^%w_%-/]", "_")
    if cfgDir == "" then cfgDir = "CoolGUI" end
    local metaPath = cfgDir .. "/_meta.json"
    local activeProfile = "default"
    local autoLoadEnabled = false
    local savedWindow = nil
    local savedFloatPos = nil

    local function ensureDir(path)
        if not fsMkDir then return false end
        local built = ""
        for seg in string.gmatch(path, "[^/]+") do
            built = (built == "") and seg or (built .. "/" .. seg)
            if not (fsIsDir and fsIsDir(built)) then
                pcall(fsMkDir, built)
            end
        end
        return true
    end

    local function cleanProfile(name)
        local s = tostring(name or "default"):gsub("^%s+", ""):gsub("%s+$", "")
        s = s:gsub("[^%w_%-]", "_"):gsub("_+", "_")
        if s == "" or s == "_meta" then return "default" end
        return s
    end

    local function profilePath(name)
        return cfgDir .. "/" .. cleanProfile(name) .. ".json"
    end

    local function profileExists(name)
        return fsIsFile ~= nil and fsIsFile(profilePath(name)) == true
    end

    local function readMeta()
        if not (fsRead and fsIsFile and fsIsFile(metaPath)) then return end
        local ok, raw = pcall(fsRead, metaPath)
        if not ok or type(raw) ~= "string" then return end
        local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if okDec and type(data) == "table" then
            autoLoadEnabled = (data.autoLoad == true)
            if type(data.lastProfile) == "string" and data.lastProfile ~= "" then
                activeProfile = cleanProfile(data.lastProfile)
            end
            if type(data.theme) == "string" and THEMES[data.theme] then
                cfg.Theme = data.theme
            end
            if type(data.window) == "table" then
                savedWindow = data.window
            end
            if type(data.floatPos) == "table" then
                savedFloatPos = data.floatPos
            end
        end
    end

    readMeta()

    local activeThemeName = THEMES[cfg.Theme] and cfg.Theme or "obsidian"
    local THEME = buildTheme(activeThemeName)
    local themeCallbacks = {}
    local function onThemeChange(fn)
        table.insert(themeCallbacks, fn)
    end

    local function writeMeta(extraWindow)
        if not fsWrite then return false end
        ensureDir(cfgDir)
        if extraWindow then savedWindow = extraWindow end
        local payload = {
            autoLoad = autoLoadEnabled,
            lastProfile = activeProfile,
            theme = activeThemeName,
            window = cfg.SaveWindow and savedWindow or nil,
            floatPos = cfg.SaveWindow and savedFloatPos or nil,
        }
        local okEnc, json = pcall(function() return HttpService:JSONEncode(payload) end)
        if not okEnc then return false end
        local ok = pcall(fsWrite, metaPath, json)
        return ok
    end

    local connections = {}
    local function track(conn)
        table.insert(connections, conn)
        return conn
    end

    local isTornDown = false
    local teardownAll = nil

    -- Compact instance & style helpers
    local function make(className, props, parent)
        local inst = Instance.new(className)
        if props then
            for k, v in pairs(props) do
                inst[k] = v
            end
        end
        if parent then inst.Parent = parent end
        return inst
    end

    local function tween(obj, props, dur)
        TweenService:Create(
            obj,
            TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
            props
        ):Play()
    end

    local function addCorner(inst, radius)
        return make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, inst)
    end

    local function addStroke(inst, color, thickness, transparency)
        local col = color or THEME.Border
        local tr = transparency
        if tr == nil then
            tr = (col == THEME.Border and THEME.BorderAlpha)
                or (col == THEME.BorderSoft and THEME.BorderSoftAlpha)
                or 0
        end
        return make("UIStroke", {
            Color = col,
            Thickness = thickness or 1,
            Transparency = tr,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, inst)
    end

    local function addPad(inst, t, r, b, l)
        return make("UIPadding", {
            PaddingTop    = UDim.new(0, t or 8),
            PaddingRight  = UDim.new(0, r or t or 8),
            PaddingBottom = UDim.new(0, b or t or 8),
            PaddingLeft   = UDim.new(0, l or r or t or 8),
        }, inst)
    end

    local function formatSubtitle(prefix)
        local base = prefix or cfg.Subtitle
        if cfg.ToggleKey then
            return base .. "  |  " .. keyName(cfg.ToggleKey) .. " to hide"
        end
        return base
    end

    -- ScreenGui & viewport-safe root sizing / restore
    local ScreenGui = make("ScreenGui", {
        Name = cfg.GuiName,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, PlayerGui)
    track(ScreenGui.Destroying:Connect(function()
        if teardownAll then teardownAll() end
    end))

    local cam = workspace.CurrentCamera
    local initVP = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    local defaultW = math.floor(math.min(cfg.Width, math.max(cfg.MinWidth, initVP.X - 24)))
    local defaultH = math.floor(math.min(cfg.Height, math.max(cfg.MinHeight, initVP.Y - 24)))

    local startW, startH = defaultW, defaultH
    local startX = math.floor(math.max(0, (initVP.X - startW) / 2))
    local startY = math.floor(math.max(0, (initVP.Y - startH) / 2))

    if cfg.SaveWindow and type(savedWindow) == "table" then
        if type(savedWindow.w) == "number" and type(savedWindow.h) == "number" then
            startW = math.floor(math.clamp(savedWindow.w, cfg.MinWidth, math.max(cfg.MinWidth, initVP.X - 24)))
            startH = math.floor(math.clamp(savedWindow.h, cfg.MinHeight, math.max(cfg.MinHeight, initVP.Y - 24)))
        end
        if type(savedWindow.x) == "number" and type(savedWindow.y) == "number" then
            startX = math.floor(math.clamp(savedWindow.x, 80 - startW, math.max(0, initVP.X - 80)))
            startY = math.floor(math.clamp(savedWindow.y, 0, math.max(0, initVP.Y - 52)))
        end
    end

    local Root = make("Frame", {
        Name = "MainRoot",
        AnchorPoint = Vector2.new(0, 0),
        Size = UDim2.fromOffset(startW, startH),
        Position = UDim2.fromOffset(startX, startY),
        BackgroundTransparency = 1,
    }, ScreenGui)

    local rootScale = make("UIScale", {}, Root)

    -- Soft dual drop shadow
    for _, sh in ipairs({ { 5, 16, 0.74 }, { 12, 22, 0.90 } }) do
        local f = make("Frame", {
            Size = UDim2.new(1, sh[1] * 2, 1, sh[1] * 2),
            Position = UDim2.fromOffset(-sh[1], -sh[1]),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = sh[3],
            BorderSizePixel = 0,
            ZIndex = 1,
        }, Root)
        addCorner(f, sh[2])
    end

    -- Outer translucent dark glass shell
    local Window = make("Frame", {
        Name = "MainWindow",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.ShellBg,
        BackgroundTransparency = THEME.ShellAlpha,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        ZIndex = 2,
    }, Root)
    addCorner(Window, 12)
    addStroke(Window, THEME.Border, 1, THEME.BorderAlpha)
    onThemeChange(function()
        tween(Window, { BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = THEME.ShellAlpha }, 0.2)
    end)

    -- Hover tooltip (appears only when a row title or description is truncated)
    local Tooltip = make("TextLabel", {
        Name = "RowTooltip",
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.fromOffset(260, 0),
        BackgroundColor3 = THEME.GroupBg,
        BorderSizePixel = 0,
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.BuilderSans,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 50,
        Visible = false,
    }, ScreenGui)
    addCorner(Tooltip, 7)
    addStroke(Tooltip, THEME.Border, 1, THEME.BorderAlpha)
    addPad(Tooltip, 6, 9, 6, 9)
    onThemeChange(function()
        Tooltip.BackgroundColor3 = THEME.GroupBg
    end)

    local tooltipOwner = nil
    local function hideTooltip(lbl)
        if lbl == nil or tooltipOwner == lbl then
            tooltipOwner = nil
            Tooltip.Visible = false
        end
    end

    local function attachTooltip(lbl)
        lbl.MouseEnter:Connect(function()
            if not lbl.Parent or lbl.Text == "" or lbl.TextFits then return end
            tooltipOwner = lbl
            Tooltip.Text = lbl.Text
            local gp, gs = ScreenGui.AbsolutePosition, ScreenGui.AbsoluteSize
            local w = math.clamp(lbl.AbsoluteSize.X + 20, 200, 320)
            Tooltip.Size = UDim2.fromOffset(w, 0)
            local x = math.clamp(lbl.AbsolutePosition.X - gp.X, 6, math.max(6, gs.X - w - 6))
            local y = lbl.AbsolutePosition.Y - gp.Y + lbl.AbsoluteSize.Y + 6
            if y + 60 > gs.Y then
                y = math.max(6, lbl.AbsolutePosition.Y - gp.Y - 40)
            end
            Tooltip.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
            Tooltip.Visible = true
        end)
        lbl.MouseLeave:Connect(function()
            hideTooltip(lbl)
        end)
    end

    -- Floating dropdown overlay (renders above ScrollingFrames so menus never clip)
    local DropdownBackdrop = make("TextButton", {
        Name = "DropdownBackdrop",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 20,
        Visible = false,
    }, ScreenGui)

    local DropdownPanel = make("Frame", {
        Name = "DropdownPanel",
        BackgroundColor3 = THEME.GroupBg,
        BorderSizePixel = 0,
        ZIndex = 21,
        Visible = false,
        ClipsDescendants = true,
    }, ScreenGui)
    addCorner(DropdownPanel, 8)
    addStroke(DropdownPanel, THEME.Border, 1, THEME.BorderAlpha)

    local DropdownSearchWrap = make("Frame", {
        Size = UDim2.new(1, -10, 0, 26),
        Position = UDim2.fromOffset(5, 5),
        BackgroundColor3 = THEME.InputBg,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 22,
    }, DropdownPanel)
    addCorner(DropdownSearchWrap, 6)
    addStroke(DropdownSearchWrap, THEME.BorderSoft, 1)

    local DropdownSearchBox = make("TextBox", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.fromOffset(8, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Filter...",
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = THEME.TextPrimary,
        PlaceholderColor3 = THEME.TextMuted,
        Font = Enum.Font.BuilderSansMedium,
        TextSize = 11,
        ClearTextOnFocus = false,
        ZIndex = 23,
    }, DropdownSearchWrap)

    local DropdownScroll = make("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = THEME.ScrollBar,
        ZIndex = 22,
    }, DropdownPanel)
    onThemeChange(function()
        tween(DropdownPanel, { BackgroundColor3 = THEME.GroupBg }, 0.2)
        tween(DropdownSearchWrap, { BackgroundColor3 = THEME.InputBg }, 0.2)
        DropdownScroll.ScrollBarImageColor3 = THEME.ScrollBar
    end)
    addPad(DropdownScroll, 5, 5, 5, 5)
    make("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, DropdownScroll)

    local activeDropdownBtn = nil
    local activeDropdownFilter = nil
    local function closeDropdown()
        hideTooltip()
        DropdownBackdrop.Visible = false
        DropdownPanel.Visible = false
        activeDropdownBtn = nil
        activeDropdownFilter = nil
    end
    DropdownBackdrop.Activated:Connect(closeDropdown)
    DropdownSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        if activeDropdownFilter then activeDropdownFilter(DropdownSearchBox.Text or "") end
    end)

    local function openDropdown(anchorBtn, options, isSelectedFn, onSelect, minWidth, multiMode)
        if activeDropdownBtn == anchorBtn and DropdownPanel.Visible then
            closeDropdown()
            return
        end
        hideTooltip()
        activeDropdownBtn = anchorBtn
        activeDropdownFilter = nil

        for _, ch in ipairs(DropdownScroll:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end

        local showSearch = (#options >= 8)
        local topOff = showSearch and 34 or 0
        DropdownSearchWrap.Visible = showSearch
        DropdownSearchBox.Text = ""
        DropdownScroll.Position = UDim2.fromOffset(0, topOff)
        DropdownScroll.Size = UDim2.new(1, 0, 1, -topOff)

        local itemEntries = {}
        for i, opt in ipairs(options) do
            local lblText = optionLabel(opt)
            local isSel = isSelectedFn and isSelectedFn(i, opt) or false
            local item = make("TextButton", {
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = isSel and THEME.PillBg or THEME.GroupBg,
                BackgroundTransparency = isSel and 0.15 or 1,
                Text = lblText,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextColor3 = isSel and THEME.TextPrimary or THEME.TextSecondary,
                Font = Enum.Font.BuilderSansMedium,
                TextSize = 12,
                AutoButtonColor = false,
                LayoutOrder = i,
                ZIndex = 23,
            }, DropdownScroll)
            addCorner(item, 6)
            addPad(item, 0, 20, 0, 10)
            table.insert(itemEntries, { btn = item, key = string.lower(lblText) })

            local dot = make("Frame", {
                Size = UDim2.fromOffset(6, 6),
                Position = UDim2.new(1, 6, 0.5, -3),
                BackgroundColor3 = THEME.ToggleOn,
                BorderSizePixel = 0,
                ZIndex = 24,
                Visible = isSel,
            }, item)
            addCorner(dot, 3)

            item.MouseEnter:Connect(function()
                tween(item, {
                    BackgroundColor3 = THEME.RowHover,
                    BackgroundTransparency = 0.1,
                    TextColor3 = THEME.TextPrimary,
                }, 0.08)
            end)
            item.MouseLeave:Connect(function()
                local cur = isSelectedFn and isSelectedFn(i, opt) or false
                tween(item, {
                    BackgroundColor3 = cur and THEME.PillBg or THEME.GroupBg,
                    BackgroundTransparency = cur and 0.15 or 1,
                    TextColor3 = cur and THEME.TextPrimary or THEME.TextSecondary,
                }, 0.08)
            end)
            item.Activated:Connect(function()
                if multiMode then
                    onSelect(i, opt)
                    local cur = isSelectedFn and isSelectedFn(i, opt) or false
                    dot.Visible = cur
                    item.BackgroundColor3 = cur and THEME.PillBg or THEME.GroupBg
                    item.BackgroundTransparency = cur and 0.15 or 1
                    item.TextColor3 = cur and THEME.TextPrimary or THEME.TextSecondary
                else
                    closeDropdown()
                    onSelect(i, opt)
                end
            end)
        end

        local listH = (#options * 28) + (math.max(0, #options - 1) * 2) + 10
        local menuH = math.min(listH + topOff, showSearch and 244 or 210)
        local menuW = math.max(anchorBtn.AbsoluteSize.X, minWidth or 154)

        local guiPos, guiSize = ScreenGui.AbsolutePosition, ScreenGui.AbsoluteSize
        local ax = anchorBtn.AbsolutePosition.X + anchorBtn.AbsoluteSize.X - menuW
        local ay = anchorBtn.AbsolutePosition.Y + anchorBtn.AbsoluteSize.Y + 4

        local maxBottom = math.min(Root.AbsolutePosition.Y + Root.AbsoluteSize.Y - 8, guiPos.Y + guiSize.Y - 8)
        if ay + menuH > maxBottom and (anchorBtn.AbsolutePosition.Y - menuH - 4) >= guiPos.Y + 4 then
            ay = anchorBtn.AbsolutePosition.Y - menuH - 4
        end
        ax = math.clamp(ax, guiPos.X + 4, guiPos.X + guiSize.X - menuW - 4)

        DropdownScroll.CanvasPosition = Vector2.zero
        local openUp = ay < anchorBtn.AbsolutePosition.Y
        local fx, fy = math.floor(ax - guiPos.X), math.floor(ay - guiPos.Y)
        DropdownPanel.Size = UDim2.fromOffset(math.floor(menuW), 0)
        DropdownPanel.Position = UDim2.fromOffset(fx, openUp and (fy + math.floor(menuH)) or fy)
        DropdownBackdrop.Visible = true
        DropdownPanel.Visible = true
        tween(DropdownPanel, {
            Size = UDim2.fromOffset(math.floor(menuW), math.floor(menuH)),
            Position = UDim2.fromOffset(fx, fy),
        }, 0.12)

        if showSearch then
            activeDropdownFilter = function(rawQuery)
                local q = string.lower((rawQuery or ""):gsub("^%s+", ""):gsub("%s+$", ""))
                local shown = 0
                for _, entry in ipairs(itemEntries) do
                    local match = (q == "" or entry.key:find(q, 1, true) ~= nil)
                    entry.btn.Visible = match
                    if match then shown += 1 end
                end
                DropdownScroll.CanvasPosition = Vector2.zero
                local nh = math.min(math.max(1, shown) * 28 + math.max(0, shown - 1) * 2 + 10 + topOff, 244)
                tween(DropdownPanel, { Size = UDim2.fromOffset(math.floor(menuW), math.floor(nh)) }, 0.1)
            end
        end
    end

    -- Toast notification stack (bottom-right, visible even when window is hidden)
    local ToastStack = make("Frame", {
        Name = "ToastStack",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.new(0, 286, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 40,
    }, ScreenGui)
    make("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    }, ToastStack)

    local toastSeq = 0
    local activeToasts = {}

    onThemeChange(function()
        for _, toastCard in ipairs(activeToasts) do
            if toastCard and toastCard.Parent then
                tween(toastCard, { BackgroundColor3 = THEME.GroupBg }, 0.2)
            end
        end
    end)

    local function toastColor(kind)
        if kind == "success" then return THEME.ToggleOn end
        if kind == "warning" then return THEME.WarningText end
        if kind == "danger" or kind == "error" then return THEME.DangerText end
        return THEME.AccentBorder
    end

    local function notify(title, message, kind, duration)
        if isTornDown or not ScreenGui.Parent then return end
        toastSeq += 1
        local dur = duration or 3.5
        local accent = toastColor(kind)

        while #activeToasts >= 4 do
            local oldest = table.remove(activeToasts, 1)
            if oldest and oldest.Parent then oldest:Destroy() end
        end

        local card = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = THEME.GroupBg,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            LayoutOrder = toastSeq,
            ZIndex = 41,
        }, ToastStack)
        addCorner(card, 10)
        local stroke = addStroke(card, THEME.Border, 1, 1)

        local strip = make("Frame", {
            Size = UDim2.new(0, 3, 1, -16),
            Position = UDim2.fromOffset(0, 8),
            BackgroundColor3 = accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 42,
        }, card)
        addCorner(strip, 2)

        local body = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 42,
        }, card)
        addPad(body, 9, 12, 11, 14)
        make("UIListLayout", {
            Padding = UDim.new(0, 2),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, body)

        local tLbl = make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Text = tostring(title or "Notice"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = THEME.TextPrimary,
            TextTransparency = 1,
            Font = Enum.Font.BuilderSansBold,
            TextSize = 13,
            LayoutOrder = 1,
            ZIndex = 43,
        }, body)

        local mLbl = nil
        if message and message ~= "" then
            mLbl = make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = tostring(message),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                TextColor3 = THEME.TextSecondary,
                TextTransparency = 1,
                Font = Enum.Font.BuilderSans,
                TextSize = 12,
                LayoutOrder = 2,
                ZIndex = 43,
            }, body)
        end

        local bar = make("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = accent,
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            ZIndex = 43,
        }, card)

        table.insert(activeToasts, card)

        tween(card, { BackgroundTransparency = 0.08 }, 0.18)
        tween(stroke, { Transparency = THEME.BorderAlpha }, 0.18)
        tween(strip, { BackgroundTransparency = 0 }, 0.18)
        tween(tLbl, { TextTransparency = 0 }, 0.18)
        if mLbl then tween(mLbl, { TextTransparency = 0 }, 0.18) end

        TweenService:Create(
            bar,
            TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
            { Size = UDim2.new(0, 0, 0, 2) }
        ):Play()

        local dismissed = false
        local function dismiss()
            if dismissed or not card.Parent then return end
            dismissed = true
            tween(card, { BackgroundTransparency = 1 }, 0.18)
            tween(stroke, { Transparency = 1 }, 0.18)
            tween(strip, { BackgroundTransparency = 1 }, 0.18)
            tween(tLbl, { TextTransparency = 1 }, 0.18)
            tween(bar, { BackgroundTransparency = 1 }, 0.18)
            if mLbl then tween(mLbl, { TextTransparency = 1 }, 0.18) end
            task.delay(0.2, function()
                local idx = table.find(activeToasts, card)
                if idx then table.remove(activeToasts, idx) end
                if card.Parent then card:Destroy() end
            end)
        end

        card.Activated:Connect(dismiss)
        task.delay(dur, dismiss)
    end

    -- Floating reopen pill (shown only while hidden so touch / cleared-keybind users can restore)
    local initFloatPos = UDim2.new(0, 18, 1, -54)
    if cfg.SaveWindow and type(savedFloatPos) == "table" and type(savedFloatPos.x) == "number" and type(savedFloatPos.y) == "number" then
        local fx = math.floor(math.clamp(savedFloatPos.x, 6, math.max(6, initVP.X - 100)))
        local fy = math.floor(math.clamp(savedFloatPos.y, 6, math.max(6, initVP.Y - 40)))
        initFloatPos = UDim2.fromOffset(fx, fy)
    end

    local FloatBtn = make("TextButton", {
        Name = "FloatingToggle",
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 34),
        Position = initFloatPos,
        BackgroundColor3 = THEME.ShellBg,
        BackgroundTransparency = 0.12,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 35,
    }, ScreenGui)
    addCorner(FloatBtn, 17)
    addStroke(FloatBtn, THEME.Border, 1, THEME.BorderAlpha)
    addPad(FloatBtn, 0, 12, 0, 10)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, FloatBtn)

    local floatDot = make("Frame", {
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = THEME.TextSecondary,
        BorderSizePixel = 0,
        LayoutOrder = 1,
        ZIndex = 36,
    }, FloatBtn)
    addCorner(floatDot, 4)
    onThemeChange(function()
        tween(FloatBtn, { BackgroundColor3 = THEME.ShellBg }, 0.2)
    end)

    make("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 18),
        BackgroundTransparency = 1,
        Text = cfg.Title,
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.BuilderSansBold,
        TextSize = 12,
        LayoutOrder = 2,
        ZIndex = 36,
    }, FloatBtn)

    FloatBtn.MouseEnter:Connect(function()
        tween(FloatBtn, { BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 0.05 }, 0.1)
    end)
    FloatBtn.MouseLeave:Connect(function()
        tween(FloatBtn, { BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = 0.12 }, 0.12)
    end)

    -- Visibility + active keybind listener registry
    local activeKeybindCancel = nil
    local keybindListeners = {}

    local function setVisible(show)
        closeDropdown()
        hideTooltip()
        if activeKeybindCancel then activeKeybindCancel() end
        if show then
            FloatBtn.Visible = false
            rootScale.Scale = 0.94
            Root.Visible = true
            tween(rootScale, { Scale = 1 }, 0.16)
        else
            Root.Visible = false
            rootScale.Scale = 1
            if cfg.FloatingToggle and not isTornDown then
                FloatBtn.Visible = true
            end
        end
    end

    -- Draggable click-vs-drag handling for the floating reopen pill
    do
        local fDragging, fTouch, fStart, fOrigin, fMoved = false, false, nil, nil, false
        FloatBtn.InputBegan:Connect(function(inp)
            local isMouse = inp.UserInputType == Enum.UserInputType.MouseButton1
            local isTouch = inp.UserInputType == Enum.UserInputType.Touch
            if not (isMouse or isTouch) then return end
            fDragging, fTouch, fMoved = true, isTouch, false
            fStart = isMouse and UserInputService:GetMouseLocation() or inp.Position
            fOrigin = FloatBtn.AbsolutePosition - ScreenGui.AbsolutePosition
        end)
        track(UserInputService.InputChanged:Connect(function(inp)
            if not fDragging then return end
            local isMouseMove = (not fTouch) and inp.UserInputType == Enum.UserInputType.MouseMovement
            local isTouchMove = fTouch and inp.UserInputType == Enum.UserInputType.Touch
            if not (isMouseMove or isTouchMove) then return end
            local cur = isMouseMove and UserInputService:GetMouseLocation() or inp.Position
            local delta = cur - fStart
            if delta.Magnitude >= 6 then fMoved = true end
            if fMoved then
                local vp = ScreenGui.AbsoluteSize
                local nx = math.clamp(fOrigin.X + math.floor(delta.X + 0.5), 6, math.max(6, vp.X - FloatBtn.AbsoluteSize.X - 6))
                local ny = math.clamp(fOrigin.Y + math.floor(delta.Y + 0.5), 6, math.max(6, vp.Y - FloatBtn.AbsoluteSize.Y - 6))
                FloatBtn.Position = UDim2.fromOffset(nx, ny)
            end
        end))
        track(UserInputService.InputEnded:Connect(function(inp)
            if not fDragging then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                fDragging = false
                if not fMoved then
                    setVisible(true)
                elseif cfg.SaveWindow then
                    local relPos = FloatBtn.AbsolutePosition - ScreenGui.AbsolutePosition
                    savedFloatPos = { x = math.floor(relPos.X + 0.5), y = math.floor(relPos.Y + 0.5) }
                    writeMeta()
                end
            end
        end))
    end

    -- Header bar
    local Header = make("Frame", {
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1,
        Active = true,
    }, Window)

    make("TextLabel", {
        Size = UDim2.fromOffset(28, 32),
        Position = UDim2.new(0, 14, 0.5, -16),
        BackgroundTransparency = 1,
        Text = cfg.Glyph,
        TextColor3 = THEME.TextSecondary,
        Font = Enum.Font.Merriweather,
        TextSize = 20,
    }, Header)

    local TitleRow = make("Frame", {
        Size = UDim2.new(1, -170, 0, 18),
        Position = UDim2.fromOffset(48, 10),
        BackgroundTransparency = 1,
    }, Header)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, TitleRow)

    make("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = cfg.Title,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.BuilderSansBold,
        TextSize = 14,
        LayoutOrder = 1,
    }, TitleRow)

    local VersionBadge = make("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 20),
        BackgroundColor3 = THEME.GroupBg,
        BackgroundTransparency = 0.15,
        Text = cfg.Version,
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.BuilderSansMedium,
        TextSize = 11,
        LayoutOrder = 2,
    }, TitleRow)
    addCorner(VersionBadge, 6)
    addStroke(VersionBadge, THEME.BorderSoft, 1)
    addPad(VersionBadge, 0, 8, 0, 8)
    onThemeChange(function()
        tween(VersionBadge, { BackgroundColor3 = THEME.GroupBg }, 0.2)
    end)

    local SubLbl = make("TextLabel", {
        Size = UDim2.new(1, -170, 0, 14),
        Position = UDim2.fromOffset(48, 29),
        BackgroundTransparency = 1,
        Text = formatSubtitle(),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = THEME.TextMuted,
        Font = Enum.Font.BuilderSans,
        TextSize = 11,
    }, Header)

    local armedUntil = 0
    local function refreshSubtitle()
        if tick() < armedUntil then
            SubLbl.Text = formatSubtitle("Click again to close")
        else
            SubLbl.Text = formatSubtitle()
        end
    end

    -- Drag, resize, maximize & window state persistence
    local winMaximized = false
    local restoreSize, restorePos = nil, nil
    local draggingWin, resizingWin = false, false
    local dragStart, dragOriginPos, dragOriginSize, dragConn, dragTouch = nil, nil, nil, nil, false

    local function persistWindowState()
        if not cfg.SaveWindow or winMaximized or isTornDown then return end
        local pos = Root.Position
        local size = Root.Size
        writeMeta({
            x = pos.X.Offset,
            y = pos.Y.Offset,
            w = size.X.Offset,
            h = size.Y.Offset,
        })
    end

    local function stopMotion(shouldSave)
        local wasMoving = draggingWin or resizingWin
        draggingWin, resizingWin = false, false
        if dragConn then
            dragConn:Disconnect()
            dragConn = nil
        end
        if shouldSave and wasMoving then
            persistWindowState()
        end
    end

    local function placeWindowAt(delta)
        local vp = ScreenGui.AbsoluteSize
        local w = Root.AbsoluteSize.X
        local nx = math.clamp(dragOriginPos.X.Offset + math.floor(delta.X + 0.5), 80 - w, math.max(0, vp.X - 80))
        local ny = math.clamp(dragOriginPos.Y.Offset + math.floor(delta.Y + 0.5), 0, math.max(0, vp.Y - 52))
        Root.Position = UDim2.fromOffset(nx, ny)
    end

    local function resizeWindowAt(delta)
        local vp = ScreenGui.AbsoluteSize
        local maxW = math.max(cfg.MinWidth, vp.X - Root.AbsolutePosition.X - 8)
        local maxH = math.max(cfg.MinHeight, vp.Y - Root.AbsolutePosition.Y - 8)
        local nw = math.clamp(dragOriginSize.X.Offset + math.floor(delta.X + 0.5), cfg.MinWidth, maxW)
        local nh = math.clamp(dragOriginSize.Y.Offset + math.floor(delta.Y + 0.5), cfg.MinHeight, maxH)
        Root.Size = UDim2.fromOffset(nw, nh)
    end

    local function makeHeaderBtn(name, xOff)
        local b = make("TextButton", {
            Name = name,
            Size = UDim2.fromOffset(30, 30),
            Position = UDim2.new(1, xOff, 0.5, -15),
            BackgroundColor3 = THEME.PillBg,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
        }, Header)
        addCorner(b, 7)
        return b
    end

    -- Minimize button
    local MinBtn = makeHeaderBtn("MinBtn", -108)
    local minLine = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(11, 1),
        BackgroundColor3 = THEME.TextSecondary,
        BorderSizePixel = 0,
    }, MinBtn)
    MinBtn.MouseEnter:Connect(function()
        tween(MinBtn, { BackgroundTransparency = 0.25 })
        tween(minLine, { BackgroundColor3 = THEME.TextPrimary })
    end)
    MinBtn.MouseLeave:Connect(function()
        tween(MinBtn, { BackgroundTransparency = 1 })
        tween(minLine, { BackgroundColor3 = THEME.TextSecondary })
    end)
    MinBtn.Activated:Connect(function() setVisible(false) end)

    -- Maximize button
    local MaxBtn = makeHeaderBtn("MaxBtn", -74)
    local maxBox = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(10, 10),
        BackgroundTransparency = 1,
    }, MaxBtn)
    local maxStroke = addStroke(maxBox, THEME.TextSecondary, 1, 0)
    MaxBtn.MouseEnter:Connect(function()
        tween(MaxBtn, { BackgroundTransparency = 0.25 })
        tween(maxStroke, { Color = THEME.TextPrimary })
    end)
    MaxBtn.MouseLeave:Connect(function()
        tween(MaxBtn, { BackgroundTransparency = 1 })
        tween(maxStroke, { Color = THEME.TextSecondary })
    end)

    local function toggleMaximize()
        closeDropdown()
        stopMotion(false)
        local vp = ScreenGui.AbsoluteSize
        if not winMaximized then
            restoreSize = Root.Size
            restorePos = Root.Position
            local w = math.floor(math.clamp(vp.X * 0.88, cfg.MinWidth, 1400))
            local h = math.floor(math.clamp(vp.Y * 0.88, cfg.MinHeight, 900))
            winMaximized = true
            tween(Root, {
                Size = UDim2.fromOffset(w, h),
                Position = UDim2.fromOffset(math.floor((vp.X - w) / 2), math.floor((vp.Y - h) / 2)),
            }, 0.22)
            maxBox.Size = UDim2.fromOffset(9, 9)
        else
            winMaximized = false
            local tw = restoreSize and restoreSize.X.Offset or defaultW
            local th = restoreSize and restoreSize.Y.Offset or defaultH
            local rx = restorePos and math.clamp(restorePos.X.Offset, 80 - tw, math.max(0, vp.X - 80)) or math.floor((vp.X - tw) / 2)
            local ry = restorePos and math.clamp(restorePos.Y.Offset, 0, math.max(0, vp.Y - 52)) or math.floor((vp.Y - th) / 2)
            tween(Root, { Size = UDim2.fromOffset(tw, th), Position = UDim2.fromOffset(rx, ry) }, 0.22)
            maxBox.Size = UDim2.fromOffset(10, 10)
        end
    end
    MaxBtn.Activated:Connect(toggleMaximize)

    -- Close button (two-click confirm)
    local CloseBtn = makeHeaderBtn("CloseBtn", -40)
    CloseBtn.Text = "X"
    CloseBtn.TextColor3 = THEME.TextSecondary
    CloseBtn.Font = Enum.Font.BuilderSansMedium
    CloseBtn.TextSize = 15

    CloseBtn.MouseEnter:Connect(function()
        tween(CloseBtn, { BackgroundTransparency = 0.25, TextColor3 = THEME.DangerText })
    end)
    CloseBtn.MouseLeave:Connect(function()
        if tick() < armedUntil then return end
        tween(CloseBtn, { BackgroundTransparency = 1, TextColor3 = THEME.TextSecondary })
    end)
    CloseBtn.Activated:Connect(function()
        if tick() < armedUntil then
            persistWindowState()
            if teardownAll then teardownAll() end
            ScreenGui:Destroy()
            return
        end
        armedUntil = tick() + 3
        CloseBtn.Text = "?"
        tween(CloseBtn, {
            BackgroundTransparency = 0.1,
            BackgroundColor3 = THEME.Danger,
            TextColor3 = THEME.TextPrimary,
        }, 0.12)
        refreshSubtitle()
        task.delay(3, function()
            if tick() >= armedUntil and CloseBtn.Parent then
                CloseBtn.Text = "X"
                tween(CloseBtn, {
                    BackgroundTransparency = 1,
                    BackgroundColor3 = THEME.PillBg,
                    TextColor3 = THEME.TextSecondary,
                }, 0.15)
                refreshSubtitle()
            end
        end)
    end)

    -- Header drag + double-click to maximize
    do
        local lastClick = 0
        Header.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                local now = tick()
                if now - lastClick < 0.3 then
                    lastClick = 0
                    toggleMaximize()
                    return
                end
                lastClick = now
                if winMaximized then return end
                closeDropdown()
                stopMotion(false)
                draggingWin, dragTouch = true, false
                dragStart = UserInputService:GetMouseLocation()
                dragOriginPos = Root.Position
                dragConn = RunService.RenderStepped:Connect(function()
                    if not draggingWin then return end
                    placeWindowAt(UserInputService:GetMouseLocation() - dragStart)
                end)
            elseif inp.UserInputType == Enum.UserInputType.Touch then
                if winMaximized then return end
                closeDropdown()
                stopMotion(false)
                draggingWin, dragTouch = true, true
                dragStart = inp.Position
                dragOriginPos = Root.Position
            end
        end)
    end

    -- Subtle bottom-right resize grip
    local ResizeGrip = make("TextButton", {
        Name = "ResizeGrip",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -2, 1, -2),
        Size = UDim2.fromOffset(18, 18),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 10,
    }, Window)

    local gripLines = {}
    for _, line in ipairs({ { 10, 5 }, { 6, 3 } }) do
        local g = make("Frame", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -line[2], 1, -line[2]),
            Size = UDim2.fromOffset(line[1], 1),
            Rotation = -45,
            BackgroundColor3 = THEME.TextMuted,
            BackgroundTransparency = 0.55,
            BorderSizePixel = 0,
            ZIndex = 11,
        }, ResizeGrip)
        table.insert(gripLines, g)
    end
    ResizeGrip.MouseEnter:Connect(function()
        for _, g in ipairs(gripLines) do tween(g, { BackgroundColor3 = THEME.TextPrimary, BackgroundTransparency = 0.1 }, 0.1) end
    end)
    ResizeGrip.MouseLeave:Connect(function()
        for _, g in ipairs(gripLines) do tween(g, { BackgroundColor3 = THEME.TextMuted, BackgroundTransparency = 0.55 }, 0.12) end
    end)
    ResizeGrip.InputBegan:Connect(function(inp)
        local isMouse = inp.UserInputType == Enum.UserInputType.MouseButton1
        local isTouch = inp.UserInputType == Enum.UserInputType.Touch
        if not (isMouse or isTouch) then return end
        closeDropdown()
        stopMotion(false)
        if winMaximized then
            winMaximized = false
            maxBox.Size = UDim2.fromOffset(10, 10)
        end
        resizingWin = true
        dragTouch = isTouch
        dragOriginSize = UDim2.fromOffset(Root.AbsoluteSize.X, Root.AbsoluteSize.Y)
        dragStart = isMouse and UserInputService:GetMouseLocation() or inp.Position
        if isMouse then
            dragConn = RunService.RenderStepped:Connect(function()
                if not resizingWin then return end
                resizeWindowAt(UserInputService:GetMouseLocation() - dragStart)
            end)
        end
    end)

    track(UserInputService.InputChanged:Connect(function(inp)
        if dragTouch and inp.UserInputType == Enum.UserInputType.Touch then
            if draggingWin then
                placeWindowAt(inp.Position - dragStart)
            elseif resizingWin then
                resizeWindowAt(inp.Position - dragStart)
            end
        end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        if (draggingWin or resizingWin) and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            stopMotion(true)
        end
    end))

    -- Global key listener (toggle hide + user keybinds)
    track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or activeKeybindCancel then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if cfg.ToggleKey and input.KeyCode == cfg.ToggleKey then
            setVisible(not Root.Visible)
            return
        end
        for _, entry in ipairs(keybindListeners) do
            if entry.key == input.KeyCode and entry.callback then
                entry.callback(entry.key)
            end
        end
    end))

    -- Sidebar & content sheet
    local Sidebar = make("Frame", {
        Size = UDim2.new(0, 154, 1, -52),
        Position = UDim2.fromOffset(0, 52),
        BackgroundTransparency = 1,
    }, Window)

    local SideList = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -48),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = THEME.ScrollBar,
    }, Sidebar)
    addPad(SideList, 6, 10, 8, 12)
    make("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, SideList)

    local SideFooter = make("TextLabel", {
        Size = UDim2.new(1, -22, 0, 28),
        Position = UDim2.new(0, 12, 1, -38),
        BackgroundColor3 = THEME.GroupBg,
        BackgroundTransparency = 0.35,
        Text = cfg.Status,
        TextColor3 = THEME.TextSecondary,
        Font = Enum.Font.BuilderSansMedium,
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, Sidebar)
    addCorner(SideFooter, 7)
    addStroke(SideFooter, THEME.BorderSoft, 1)

    local ContentArea = make("Frame", {
        Size = UDim2.new(1, -164, 1, -60),
        Position = UDim2.fromOffset(156, 52),
        BackgroundColor3 = THEME.PanelBg,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, Window)
    addCorner(ContentArea, 10)
    addStroke(ContentArea, THEME.BorderSoft, 1)
    onThemeChange(function()
        SideList.ScrollBarImageColor3 = THEME.ScrollBar
        tween(SideFooter, { BackgroundColor3 = THEME.GroupBg }, 0.2)
        tween(ContentArea, { BackgroundColor3 = THEME.PanelBg }, 0.2)
    end)

    -- Optional compact search strip at top of content sheet
    local searchTopPad = 0
    local searchQuery = ""
    local tabs, activeTab = {}, nil

    local function applySearchFilter()
        local q = string.lower((searchQuery or ""):gsub("^%s+", ""):gsub("%s+$", ""))
        for _, t in ipairs(tabs) do
            local tabHasMatch = false
            for _, g in ipairs(t.groups) do
                if g.applyFilter(q) then
                    tabHasMatch = true
                end
            end
            if t.emptyLbl then
                t.emptyLbl.Visible = (q ~= "" and not tabHasMatch)
            end
            if t ~= activeTab then
                t.label.TextColor3 = (q == "" or tabHasMatch) and THEME.TextSecondary or THEME.TextMuted
            end
        end
    end

    if cfg.Search then
        searchTopPad = 42
        local SearchBar = make("Frame", {
            Size = UDim2.new(1, -24, 0, 28),
            Position = UDim2.fromOffset(12, 10),
            BackgroundColor3 = THEME.InputBg,
            BorderSizePixel = 0,
        }, ContentArea)
        addCorner(SearchBar, 7)
        local searchStroke = addStroke(SearchBar, THEME.BorderSoft, 1)
        onThemeChange(function()
            tween(SearchBar, { BackgroundColor3 = THEME.InputBg }, 0.2)
        end)

        local SearchBox = make("TextBox", {
            Size = UDim2.new(1, -34, 1, 0),
            Position = UDim2.fromOffset(10, 0),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = "Search controls...",
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = THEME.TextPrimary,
            PlaceholderColor3 = THEME.TextMuted,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 12,
            ClearTextOnFocus = false,
        }, SearchBar)

        local ClearSearch = make("TextButton", {
            Size = UDim2.fromOffset(22, 22),
            Position = UDim2.new(1, -25, 0.5, -11),
            BackgroundTransparency = 1,
            Text = "X",
            TextColor3 = THEME.TextMuted,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 11,
            Visible = false,
            AutoButtonColor = false,
        }, SearchBar)

        SearchBox.Focused:Connect(function()
            tween(searchStroke, { Color = THEME.Accent, Transparency = 0 }, 0.12)
        end)
        SearchBox.FocusLost:Connect(function()
            tween(searchStroke, { Color = THEME.BorderSoft, Transparency = THEME.BorderSoftAlpha }, 0.12)
        end)
        SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            searchQuery = SearchBox.Text or ""
            ClearSearch.Visible = (searchQuery ~= "")
            applySearchFilter()
        end)
        ClearSearch.MouseEnter:Connect(function()
            tween(ClearSearch, { TextColor3 = THEME.TextPrimary }, 0.1)
        end)
        ClearSearch.MouseLeave:Connect(function()
            tween(ClearSearch, { TextColor3 = THEME.TextMuted }, 0.1)
        end)
        ClearSearch.Activated:Connect(function()
            SearchBox.Text = ""
        end)
        track(UserInputService.InputBegan:Connect(function(inp)
            if SearchBox:IsFocused() and inp.KeyCode == Enum.KeyCode.Escape then
                SearchBox.Text = ""
            end
        end))
    end

    -- Shared widget button builders
    local function makePillButton(parent, size, pos, text, style, callback)
        local kind = style or "default"
        local function paletteFor(stName)
            if stName == "accent" then
                return THEME.Accent, THEME.TextPrimary, THEME.AccentBorder, 0
            elseif stName == "success" then
                return THEME.SuccessTintBg, THEME.SuccessText, THEME.SuccessTintBorder, 0
            elseif stName == "warning" then
                return THEME.WarningTintBg, THEME.WarningText, THEME.WarningTintBorder, 0
            elseif stName == "danger" then
                return THEME.DangerTintBg, THEME.DangerText, THEME.DangerTintBorder, 0
            end
            return THEME.PillBg, THEME.TextPrimary, THEME.BorderSoft, THEME.BorderSoftAlpha
        end

        local bg, textCol, strokeCol, strokeTrans = paletteFor(kind)
        local b = make("TextButton", {
            Size = size,
            Position = pos,
            BackgroundColor3 = bg,
            Text = text,
            TextColor3 = textCol,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 12,
            AutoButtonColor = false,
            ZIndex = 2,
        }, parent)
        addCorner(b, 7)
        local st = addStroke(b, strokeCol, 1, strokeTrans)

        local function setStyle(newKind)
            kind = newKind or "default"
            local nbg, ntc, nsc, nst = paletteFor(kind)
            tween(b, { BackgroundColor3 = nbg, TextColor3 = ntc }, 0.12)
            tween(st, { Color = nsc, Transparency = nst }, 0.12)
        end

        onThemeChange(function()
            local nbg, ntc, nsc, nst = paletteFor(kind)
            tween(b, { BackgroundColor3 = nbg, TextColor3 = ntc }, 0.2)
            tween(st, { Color = nsc, Transparency = nst }, 0.2)
        end)

        b.MouseEnter:Connect(function()
            local curBg = select(1, paletteFor(kind))
            tween(b, { BackgroundColor3 = curBg:Lerp(Color3.new(1, 1, 1), 0.08) }, 0.1)
        end)
        b.MouseLeave:Connect(function()
            local curBg = select(1, paletteFor(kind))
            tween(b, { BackgroundColor3 = curBg }, 0.1)
        end)
        if callback then b.Activated:Connect(callback) end
        return b, st, setStyle
    end

    local function makeDropdownPill(parent, size, pos, text, callback)
        local b = makePillButton(parent, size, pos, text, "default", callback)
        b.TextXAlignment = Enum.TextXAlignment.Left
        addPad(b, 0, 22, 0, 10)
        make("TextLabel", {
            Size = UDim2.fromOffset(12, 10),
            Position = UDim2.new(1, 4, 0, 5),
            BackgroundTransparency = 1,
            Text = "^",
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 10,
            ZIndex = 3,
        }, b)
        make("TextLabel", {
            Size = UDim2.fromOffset(12, 10),
            Position = UDim2.new(1, 4, 0, 13),
            Rotation = 180,
            BackgroundTransparency = 1,
            Text = "^",
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 10,
            ZIndex = 3,
        }, b)
        return b
    end

    -- Public Window API
    local UI = {
        ScreenGui = ScreenGui,
        Theme = THEME,
    }

    local navOrder = 0
    local function nextNavOrder()
        navOrder += 1
        return navOrder
    end

    -- === CONFIG PERSISTENCE ===
    local flags = {}
    local configListeners = {}

    local function notifyConfigListeners()
        for _, fn in ipairs(configListeners) do
            pcall(fn)
        end
    end

    local function registerFlag(flag, entry)
        if type(flag) ~= "string" or flag == "" then return end
        if flags[flag] ~= nil then
            warn("[CoolGUI] Duplicate config flag '" .. flag .. "' — overwriting previous control.")
        end
        flags[flag] = entry
    end

    function UI:registerFlag(flag, getter, setter, defaultVal)
        registerFlag(flag, {
            kind = "custom",
            get = getter,
            apply = setter,
            default = defaultVal,
        })
    end

    function UI:getConfigFolder()
        return cfgDir
    end

    function UI:listConfigs()
        local out, seen = {}, {}
        if fsList and fsIsDir and fsIsDir(cfgDir) then
            local ok, files = pcall(fsList, cfgDir)
            if ok and type(files) == "table" then
                for _, fp in ipairs(files) do
                    local base = tostring(fp):gsub("\\", "/"):match("([^/]+)%.json$")
                    if base and base ~= "_meta" and not seen[base] then
                        seen[base] = true
                        table.insert(out, base)
                    end
                end
            end
        end
        table.sort(out)
        if #out == 0 then
            table.insert(out, activeProfile or "default")
        end
        return out
    end

    function UI:saveConfig(name)
        if not fsWrite then
            return false, "Executor does not support saving files."
        end
        local prof = cleanProfile(name or activeProfile)
        ensureDir(cfgDir)
        local payload = {}
        for flag, entry in pairs(flags) do
            local ok, val = pcall(entry.get)
            if ok then payload[flag] = val end
        end
        local okEnc, json = pcall(function() return HttpService:JSONEncode(payload) end)
        if not okEnc then
            return false, "Failed to encode config JSON."
        end
        local okWrite, err = pcall(fsWrite, profilePath(prof), json)
        if not okWrite then
            return false, "Write failed: " .. tostring(err)
        end
        activeProfile = prof
        writeMeta()
        notifyConfigListeners()
        return true, prof
    end

    function UI:loadConfig(name)
        if not (fsRead and fsIsFile) then
            return false, "Executor does not support loading files."
        end
        local prof = cleanProfile(name or activeProfile)
        local path = profilePath(prof)
        if not fsIsFile(path) then
            return false, "Profile '" .. prof .. "' not found."
        end
        local okRead, raw = pcall(fsRead, path)
        if not okRead or type(raw) ~= "string" then
            return false, "Failed to read '" .. prof .. "'."
        end
        local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if not okDec or type(data) ~= "table" then
            return false, "Invalid JSON in '" .. prof .. "'."
        end
        for flag, val in pairs(data) do
            local entry = flags[flag]
            if entry and entry.apply then
                pcall(entry.apply, val)
            end
        end
        activeProfile = prof
        writeMeta()
        notifyConfigListeners()
        return true, prof
    end

    function UI:deleteConfig(name)
        if not (fsDel and fsIsFile) then
            return false, "Executor does not support deleting files."
        end
        local prof = cleanProfile(name or activeProfile)
        local path = profilePath(prof)
        if not fsIsFile(path) then
            return false, "Profile '" .. prof .. "' does not exist."
        end
        local ok, err = pcall(fsDel, path)
        if not ok then
            return false, "Delete failed: " .. tostring(err)
        end
        if activeProfile == prof then
            activeProfile = "default"
            writeMeta()
        end
        notifyConfigListeners()
        return true, prof
    end

    function UI:resetConfig()
        for _, entry in pairs(flags) do
            if entry.apply then
                pcall(entry.apply, entry.default)
            end
        end
    end

    function UI:setAutoLoad(enabled, profileName)
        autoLoadEnabled = (enabled == true)
        if autoLoadEnabled and profileName and profileName ~= "" then
            local prof = cleanProfile(profileName)
            if not profileExists(prof) then
                writeMeta()
                notifyConfigListeners()
                return false, "Save '" .. prof .. "' first before setting it for Auto-Load."
            end
            activeProfile = prof
        end
        local ok = writeMeta()
        notifyConfigListeners()
        return ok
    end

    function UI:applyAutoLoad()
        if not autoLoadEnabled then return false end
        if not profileExists(activeProfile) then return false end
        local ok, res = UI:loadConfig(activeProfile)
        if ok then
            notify("Config Loaded", "Auto-loaded '" .. res .. "'.", "info", 2.8)
        end
        return ok, res
    end

    -- Window & theme methods
    function UI:setVisible(show) setVisible(show) end
    function UI:toggle() setVisible(not Root.Visible) end
    function UI:notify(title, message, kind, duration) notify(title, message, kind, duration) end

    function UI:getTheme()
        return activeThemeName
    end

    function UI:setTheme(presetName)
        local key = string.lower(tostring(presetName or ""))
        if not THEMES[key] then return false end
        activeThemeName = key
        local nextTheme = buildTheme(key)
        for k, v in pairs(nextTheme) do
            THEME[k] = v
        end
        for _, fn in ipairs(themeCallbacks) do
            pcall(fn)
        end
        writeMeta()
        return true
    end

    function UI:setStatus(text, tone)
        SideFooter.Text = tostring(text)
        if tone == "success" then
            SideFooter.TextColor3 = THEME.SuccessText
        elseif tone == "warning" then
            SideFooter.TextColor3 = THEME.WarningText
        elseif tone == "danger" or tone == "error" then
            SideFooter.TextColor3 = THEME.DangerText
        else
            SideFooter.TextColor3 = THEME.TextSecondary
        end
    end

    function UI:setToggleKey(kc)
        cfg.ToggleKey = kc
        refreshSubtitle()
    end

    function UI:getToggleKey()
        return cfg.ToggleKey
    end

    -- Reusable confirmation modal dialog
    local ConfirmBackdrop = make("TextButton", {
        Name = "ConfirmBackdrop",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 60,
    }, ScreenGui)

    local ConfirmCard = make("Frame", {
        Name = "ConfirmCard",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(320, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = THEME.GroupBg,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 61,
    }, ScreenGui)
    addCorner(ConfirmCard, 12)
    addStroke(ConfirmCard, THEME.Border, 1, THEME.BorderAlpha)
    addPad(ConfirmCard, 16, 18, 16, 18)
    make("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, ConfirmCard)
    local confirmScale = make("UIScale", {}, ConfirmCard)
    onThemeChange(function()
        tween(ConfirmCard, { BackgroundColor3 = THEME.GroupBg }, 0.2)
    end)

    local confirmTitleLbl = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = "",
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.BuilderSansBold,
        TextSize = 15,
        LayoutOrder = 1,
        ZIndex = 62,
    }, ConfirmCard)

    local confirmMsgLbl = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = "",
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        TextColor3 = THEME.TextSecondary,
        Font = Enum.Font.BuilderSans,
        TextSize = 12,
        LayoutOrder = 2,
        ZIndex = 62,
    }, ConfirmCard)

    local confirmBtnRow = make("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
        LayoutOrder = 3,
        ZIndex = 62,
    }, ConfirmCard)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, confirmBtnRow)

    local confirmCancelBtn = makePillButton(confirmBtnRow, UDim2.fromOffset(78, 30), UDim2.new(), "Cancel", "default")
    confirmCancelBtn.LayoutOrder = 1
    confirmCancelBtn.ZIndex = 63
    local confirmOkBtn, _, setConfirmOkStyle = makePillButton(confirmBtnRow, UDim2.fromOffset(88, 30), UDim2.new(), "Confirm", "danger")
    confirmOkBtn.LayoutOrder = 2
    confirmOkBtn.ZIndex = 63

    local activeConfirmCb = nil
    local function closeConfirm()
        activeConfirmCb = nil
        ConfirmBackdrop.Visible = false
        ConfirmCard.Visible = false
        ConfirmBackdrop.BackgroundTransparency = 1
    end

    confirmCancelBtn.Activated:Connect(closeConfirm)
    ConfirmBackdrop.Activated:Connect(closeConfirm)
    confirmOkBtn.Activated:Connect(function()
        local cb = activeConfirmCb
        closeConfirm()
        if cb then cb() end
    end)
    track(UserInputService.InputBegan:Connect(function(inp, gp)
        if not gp and ConfirmCard.Visible and inp.KeyCode == Enum.KeyCode.Escape then
            closeConfirm()
        end
    end))

    function UI:confirm(title, message, onConfirm, cOpts)
        closeDropdown()
        hideTooltip()
        cOpts = cOpts or {}
        confirmTitleLbl.Text = tostring(title or "Are you sure?")
        confirmMsgLbl.Text = tostring(message or "")
        confirmCancelBtn.Text = tostring(cOpts.cancelText or "Cancel")
        confirmOkBtn.Text = tostring(cOpts.confirmText or "Confirm")
        setConfirmOkStyle(cOpts.style or "danger")
        activeConfirmCb = onConfirm
        ConfirmBackdrop.BackgroundTransparency = 1
        confirmScale.Scale = 0.94
        ConfirmBackdrop.Visible = true
        ConfirmCard.Visible = true
        tween(ConfirmBackdrop, { BackgroundTransparency = 0.52 }, 0.14)
        tween(confirmScale, { Scale = 1 }, 0.16)
    end

    function UI:resetWindow()
        winMaximized = false
        maxBox.Size = UDim2.fromOffset(10, 10)
        local vp = ScreenGui.AbsoluteSize
        local tw = math.floor(math.min(cfg.Width, math.max(cfg.MinWidth, vp.X - 24)))
        local th = math.floor(math.min(cfg.Height, math.max(cfg.MinHeight, vp.Y - 24)))
        local tx = math.floor(math.max(0, (vp.X - tw) / 2))
        local ty = math.floor(math.max(0, (vp.Y - th) / 2))
        tween(Root, { Size = UDim2.fromOffset(tw, th), Position = UDim2.fromOffset(tx, ty) }, 0.22)
        FloatBtn.Position = UDim2.new(0, 18, 1, -54)
        savedWindow = { x = tx, y = ty, w = tw, h = th }
        savedFloatPos = nil
        writeMeta()
    end

    function UI:destroy()
        persistWindowState()
        if teardownAll then teardownAll() end
        if ScreenGui.Parent then ScreenGui:Destroy() end
    end

    local function selectTab(tabObj)
        closeDropdown()
        activeTab = tabObj
        for _, t in ipairs(tabs) do
            local isSel = (t == tabObj)
            if isSel and not t.page.Visible then
                t.page.Position = UDim2.fromOffset(0, searchTopPad + 8)
                t.page.Visible = true
                tween(t.page, { Position = UDim2.fromOffset(0, searchTopPad) }, 0.16)
            else
                t.page.Visible = isSel
            end
            tween(t.btn, {
                BackgroundColor3 = isSel and THEME.PillBg or THEME.ShellBg,
                BackgroundTransparency = isSel and 0.12 or 1,
            }, 0.14)
            tween(t.label, { TextColor3 = isSel and THEME.TextPrimary or THEME.TextSecondary }, 0.14)
        end
        if searchQuery ~= "" then applySearchFilter() end
    end

    onThemeChange(function()
        for _, t in ipairs(tabs) do
            local isSel = (t == activeTab)
            tween(t.btn, {
                BackgroundColor3 = isSel and THEME.PillBg or THEME.ShellBg,
                BackgroundTransparency = isSel and 0.12 or 1,
            }, 0.2)
            t.page.ScrollBarImageColor3 = THEME.ScrollBar
        end
    end)

    function UI:addCategory(title)
        local btn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = nextNavOrder(),
        }, SideList)

        make("TextLabel", {
            Size = UDim2.new(1, -18, 1, 0),
            Position = UDim2.fromOffset(6, 0),
            BackgroundTransparency = 1,
            Text = title,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = THEME.TextMuted,
            Font = Enum.Font.BuilderSansBold,
            TextSize = 11,
        }, btn)

        local chev = make("TextLabel", {
            Size = UDim2.new(0, 14, 1, 0),
            Position = UDim2.new(1, -16, 0, 0),
            BackgroundTransparency = 1,
            Text = "^",
            TextColor3 = THEME.TextMuted,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 10,
        }, btn)

        local catObj = { items = {}, expanded = true }
        btn.Activated:Connect(function()
            catObj.expanded = not catObj.expanded
            tween(chev, { Rotation = catObj.expanded and 0 or 180 }, 0.15)
            for _, tabBtn in ipairs(catObj.items) do
                tabBtn.Visible = catObj.expanded
            end
        end)
        return catObj
    end

    function UI:addTab(name, catObj)
        local btn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = THEME.PillBg,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = nextNavOrder(),
        }, SideList)
        addCorner(btn, 7)
        if catObj and catObj.items then table.insert(catObj.items, btn) end

        local lbl = make("TextLabel", {
            Size = UDim2.new(1, -16, 1, 0),
            Position = UDim2.fromOffset(10, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = THEME.TextSecondary,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 14,
        }, btn)

        local page = make("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, -searchTopPad),
            Position = UDim2.fromOffset(0, searchTopPad),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = THEME.ScrollBar,
            Visible = false,
        }, ContentArea)
        addPad(page, cfg.Search and 4 or 10, 12, 12, 12)
        make("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, page)
        page:GetPropertyChangedSignal("CanvasPosition"):Connect(closeDropdown)

        local emptyLbl = make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 48),
            BackgroundTransparency = 1,
            Text = "No matching controls on this tab.",
            TextColor3 = THEME.TextMuted,
            Font = Enum.Font.BuilderSansMedium,
            TextSize = 12,
            Visible = false,
            LayoutOrder = 9999,
        }, page)

        local tabObj = { btn = btn, label = lbl, page = page, groups = {}, emptyLbl = emptyLbl }
        table.insert(tabs, tabObj)

        btn.Activated:Connect(function() selectTab(tabObj) end)
        btn.MouseEnter:Connect(function()
            if activeTab ~= tabObj then
                tween(btn, { BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 0.45 })
            end
        end)
        btn.MouseLeave:Connect(function()
            if activeTab ~= tabObj then
                tween(btn, { BackgroundTransparency = 1 })
            end
        end)

        if #tabs == 1 then selectTab(tabObj) end

        local groupOrder = 0
        local pageApi = { frame = page }
        function pageApi:select() selectTab(tabObj) end

        function pageApi:addGroup(headerTitle, defaultExpanded)
            groupOrder += 1
            local group = make("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = THEME.GroupBg,
                BorderSizePixel = 0,
                LayoutOrder = groupOrder,
            }, page)
            addCorner(group, 11)
            addStroke(group, THEME.BorderSoft, 1)
            make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, group)
            onThemeChange(function()
                tween(group, { BackgroundColor3 = THEME.GroupBg }, 0.2)
            end)

            local itemCount = 0
            local headerBtn, headerChev = nil, nil
            local expanded = (defaultExpanded ~= false)
            local rowEntries = {}
            local headerKey = string.lower(tostring(headerTitle or ""))

            local function syncExpanded()
                if headerChev then
                    tween(headerChev, { Rotation = expanded and 0 or 180 }, 0.15)
                end
                for _, e in ipairs(rowEntries) do
                    e.obj.Visible = expanded
                    if e.div then e.div.Visible = expanded end
                end
            end

            local function applyFilter(q)
                if q == "" then
                    group.Visible = true
                    syncExpanded()
                    return true
                end
                local headerMatches = (headerKey ~= "" and headerKey:find(q, 1, true) ~= nil)
                local firstVisible = true
                local anyMatch = false
                for _, e in ipairs(rowEntries) do
                    local match = headerMatches or (e.searchText:find(q, 1, true) ~= nil)
                    e.obj.Visible = match
                    if e.div then
                        e.div.Visible = match and (not firstVisible)
                    end
                    if match then
                        anyMatch = true
                        firstVisible = false
                    end
                end
                group.Visible = anyMatch
                return anyMatch
            end

            table.insert(tabObj.groups, { applyFilter = applyFilter })

            if headerTitle and headerTitle ~= "" then
                headerBtn = make("TextButton", {
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = 0,
                }, group)
                addCorner(headerBtn, 11)

                local hLbl = make("TextLabel", {
                    Size = UDim2.new(1, -40, 1, 0),
                    Position = UDim2.fromOffset(14, 0),
                    BackgroundTransparency = 1,
                    Text = headerTitle,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = THEME.TextMuted,
                    Font = Enum.Font.BuilderSansBold,
                    TextSize = 12,
                }, headerBtn)

                headerChev = make("TextLabel", {
                    Size = UDim2.new(0, 16, 1, 0),
                    Position = UDim2.new(1, -24, 0, 0),
                    BackgroundTransparency = 1,
                    Text = "^",
                    Rotation = expanded and 0 or 180,
                    TextColor3 = THEME.TextMuted,
                    Font = Enum.Font.BuilderSansMedium,
                    TextSize = 11,
                }, headerBtn)

                headerBtn.Activated:Connect(function()
                    closeDropdown()
                    expanded = not expanded
                    syncExpanded()
                end)
                headerBtn.MouseEnter:Connect(function()
                    tween(hLbl, { TextColor3 = THEME.TextPrimary }, 0.12)
                    tween(headerChev, { TextColor3 = THEME.TextPrimary }, 0.12)
                end)
                headerBtn.MouseLeave:Connect(function()
                    tween(hLbl, { TextColor3 = THEME.TextMuted }, 0.12)
                    tween(headerChev, { TextColor3 = THEME.TextMuted }, 0.12)
                end)
            end

            local function nextRowSlot()
                local divWrap = nil
                if itemCount > 0 then
                    itemCount += 1
                    divWrap = make("Frame", {
                        Size = UDim2.new(1, 0, 0, 1),
                        BackgroundTransparency = 1,
                        LayoutOrder = itemCount,
                        Visible = expanded,
                    }, group)
                    make("Frame", {
                        Size = UDim2.new(1, -24, 0, 1),
                        Position = UDim2.fromOffset(12, 0),
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        BackgroundTransparency = THEME.DividerAlpha,
                        BorderSizePixel = 0,
                    }, divWrap)
                end
                itemCount += 1
                return itemCount, divWrap
            end

            local function makeRow(title, desc, rightPad, height)
                local h = height or (desc and 54 or 42)
                local order, divWrap = nextRowSlot()
                local row = make("Frame", {
                    Size = UDim2.new(1, 0, 0, h),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = order,
                    Visible = expanded,
                }, group)
                table.insert(rowEntries, {
                    obj = row,
                    div = divWrap,
                    searchText = string.lower(tostring(title or "") .. " " .. tostring(desc or "")),
                })

                local textCol = make("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(14, 0),
                    Size = UDim2.new(1, -(rightPad + 22), 0, h),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    ZIndex = 2,
                }, row)
                addPad(textCol, 9, 0, 10, 0)
                make("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 2),
                }, textCol)

                local tLbl = make("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 18),
                    BackgroundTransparency = 1,
                    Text = title,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextColor3 = THEME.TextPrimary,
                    Font = Enum.Font.BuilderSansBold,
                    TextSize = 14,
                    LayoutOrder = 1,
                }, textCol)
                attachTooltip(tLbl)

                if desc then
                    local dLbl = make("TextLabel", {
                        Size = UDim2.new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        Text = desc,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextYAlignment = Enum.TextYAlignment.Top,
                        TextWrapped = true,
                        TextColor3 = THEME.TextSecondary,
                        Font = Enum.Font.BuilderSans,
                        TextSize = 12,
                        LayoutOrder = 2,
                    }, textCol)
                    attachTooltip(dLbl)
                end

                return row
            end

            local groupApi = { frame = group }

            function groupApi:setExpanded(v)
                expanded = (v == true)
                syncExpanded()
            end

            function groupApi:addToggle(title, desc, defaultVal, onChanged, flag)
                local row = makeRow(title, desc, 72)
                local initVal = (defaultVal == true)
                local state = initVal

                local hit = make("TextButton", {
                    Size = UDim2.new(1, -8, 1, -4),
                    Position = UDim2.fromOffset(4, 2),
                    BackgroundColor3 = THEME.RowHover,
                    BackgroundTransparency = 1,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 1,
                }, row)
                addCorner(hit, 7)
                hit.MouseEnter:Connect(function() tween(hit, { BackgroundTransparency = 0.45 }, 0.1) end)
                hit.MouseLeave:Connect(function() tween(hit, { BackgroundTransparency = 1 }, 0.12) end)

                local trackBg = make("Frame", {
                    Size = UDim2.fromOffset(42, 22),
                    Position = UDim2.new(1, -56, 0.5, -11),
                    BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff,
                    BorderSizePixel = 0,
                    ZIndex = 2,
                }, row)
                addCorner(trackBg, 11)

                local knob = make("Frame", {
                    Size = UDim2.fromOffset(18, 18),
                    Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
                    BackgroundColor3 = THEME.KnobColor,
                    BorderSizePixel = 0,
                    ZIndex = 3,
                }, trackBg)
                addCorner(knob, 9)

                local function setVisual(val)
                    state = (val == true)
                    tween(trackBg, { BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff }, 0.15)
                    tween(knob, { Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9) }, 0.15)
                end

                onThemeChange(function()
                    hit.BackgroundColor3 = THEME.RowHover
                    tween(trackBg, { BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff }, 0.2)
                end)

                hit.Activated:Connect(function()
                    setVisual(not state)
                    if onChanged then onChanged(state) end
                end)

                local function setAndApply(val)
                    local prev = state
                    setVisual(val)
                    if prev ~= state and onChanged then onChanged(state) end
                end

                registerFlag(flag, {
                    kind = "toggle",
                    default = initVal,
                    get = function() return state end,
                    apply = function(val)
                        if type(val) == "boolean" then setAndApply(val) end
                    end,
                })

                return {
                    row = row,
                    get = function() return state end,
                    set = setVisual,
                    setAndApply = setAndApply,
                }
            end

            function groupApi:addButton(title, desc, btnText, onClick, style)
                local w = math.clamp(#tostring(btnText) * 7 + 26, 78, 150)
                local row = makeRow(title, desc, w + 20)
                return (makePillButton(row, UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), btnText, style or "default", onClick))
            end

            function groupApi:addButtonRow(title, desc, buttons)
                local gap = 6
                local totalW = 0
                local widths = {}
                for i, spec in ipairs(buttons) do
                    local bw = spec.width or math.clamp(#tostring(spec.text) * 7 + 22, 54, 120)
                    widths[i] = bw
                    totalW += bw + (i > 1 and gap or 0)
                end
                local row = makeRow(title, desc, totalW + 20)
                local holder = make("Frame", {
                    Size = UDim2.fromOffset(totalW, 30),
                    Position = UDim2.new(1, -(totalW + 14), 0.5, -15),
                    BackgroundTransparency = 1,
                    ZIndex = 2,
                }, row)
                make("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    Padding = UDim.new(0, gap),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, holder)
                local refs = {}
                for i, spec in ipairs(buttons) do
                    local b, st, setStyle = makePillButton(holder, UDim2.fromOffset(widths[i], 30), UDim2.new(), spec.text, spec.style or "default", spec.callback)
                    b.LayoutOrder = i
                    refs[i] = b
                    if spec.onCreated then spec.onCreated(b, st, setStyle) end
                end
                return refs
            end

            function groupApi:addDropdown(title, desc, options, defaultIdx, onChanged, flag)
                local list = options or {}
                local initIdx = math.clamp(defaultIdx or 1, 1, math.max(1, #list))
                local selectedIdx = initIdx
                local w = 144
                local row = makeRow(title, desc, w + 20)
                local btn = makeDropdownPill(
                    row,
                    UDim2.fromOffset(w, 30),
                    UDim2.new(1, -(w + 14), 0.5, -15),
                    list[selectedIdx] and optionLabel(list[selectedIdx]) or "Select..."
                )

                local function setIndex(idx, fire)
                    if not list[idx] then return end
                    selectedIdx = idx
                    btn.Text = optionLabel(list[idx])
                    if fire and onChanged then onChanged(list[idx], idx) end
                end

                btn.Activated:Connect(function()
                    openDropdown(btn, list, function(i) return i == selectedIdx end, function(i) setIndex(i, true) end, 154, false)
                end)

                registerFlag(flag, {
                    kind = "dropdown",
                    default = { idx = initIdx, label = list[initIdx] and optionLabel(list[initIdx]) or "" },
                    get = function()
                        return { idx = selectedIdx, label = list[selectedIdx] and optionLabel(list[selectedIdx]) or "" }
                    end,
                    apply = function(val)
                        local targetIdx = nil
                        if type(val) == "table" then
                            if type(val.label) == "string" then
                                for i, opt in ipairs(list) do
                                    if optionLabel(opt) == val.label then targetIdx = i; break end
                                end
                            end
                            if not targetIdx and type(val.idx) == "number" then targetIdx = val.idx end
                        elseif type(val) == "number" then
                            targetIdx = val
                        elseif type(val) == "string" then
                            for i, opt in ipairs(list) do
                                if optionLabel(opt) == val then targetIdx = i; break end
                            end
                        end
                        if targetIdx and list[targetIdx] then setIndex(targetIdx, true) end
                    end,
                })

                return {
                    button = btn,
                    get = function() return list[selectedIdx], selectedIdx end,
                    set = function(idx) setIndex(idx, false) end,
                    setOptions = function(newOptions, newIdx)
                        list = newOptions or {}
                        selectedIdx = math.clamp(newIdx or 1, 1, math.max(1, #list))
                        btn.Text = list[selectedIdx] and optionLabel(list[selectedIdx]) or "Select..."
                    end,
                }
            end

            function groupApi:addMultiDropdown(title, desc, options, defaultSelected, onChanged, flag)
                local selected = {}
                if type(defaultSelected) == "table" then
                    for k, v in pairs(defaultSelected) do
                        if type(k) == "number" and v == true and options[k] then
                            selected[optionLabel(options[k])] = true
                        elseif type(k) == "number" and type(v) == "string" then
                            selected[v] = true
                        elseif type(k) == "string" and v == true then
                            selected[k] = true
                        end
                    end
                end

                local function getLabels()
                    local out = {}
                    for _, opt in ipairs(options) do
                        local lbl = optionLabel(opt)
                        if selected[lbl] then table.insert(out, lbl) end
                    end
                    return out
                end

                local defaultLabels = getLabels()

                local function getList()
                    local out = {}
                    for _, opt in ipairs(options) do
                        if selected[optionLabel(opt)] then table.insert(out, opt) end
                    end
                    return out
                end

                local function summary()
                    local picked = getList()
                    if #picked == 0 then return "None" end
                    if #picked == 1 then return optionLabel(picked[1]) end
                    return tostring(#picked) .. " selected"
                end

                local w = 144
                local row = makeRow(title, desc, w + 20)
                local btn = makeDropdownPill(row, UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), summary())

                btn.Activated:Connect(function()
                    openDropdown(
                        btn,
                        options,
                        function(_, opt) return selected[optionLabel(opt)] == true end,
                        function(_, opt)
                            local lbl = optionLabel(opt)
                            selected[lbl] = (not selected[lbl]) or nil
                            btn.Text = summary()
                            if onChanged then onChanged(getList()) end
                        end,
                        154,
                        true
                    )
                end)

                registerFlag(flag, {
                    kind = "multiDropdown",
                    default = defaultLabels,
                    get = getLabels,
                    apply = function(val)
                        if type(val) ~= "table" then return end
                        table.clear(selected)
                        local valid = {}
                        for _, opt in ipairs(options) do valid[optionLabel(opt)] = true end
                        for _, lbl in ipairs(val) do
                            if type(lbl) == "string" and valid[lbl] then selected[lbl] = true end
                        end
                        btn.Text = summary()
                        if onChanged then onChanged(getList()) end
                    end,
                })

                return { button = btn, get = getList }
            end

            function groupApi:addSlider(title, desc, minVal, maxVal, defaultVal, onChanged, sOpts)
                local step = (sOpts and sOpts.step) or 1
                local suffix = (sOpts and sOpts.suffix) or ""
                local flag = sOpts and (sOpts.flag or sOpts.id)
                local row = makeRow(title, desc, 196)
                local initVal = math.clamp(defaultVal or minVal, minVal, maxVal)
                local value = initVal

                local function fmt(v)
                    if step >= 1 then return tostring(math.floor(v + 0.5)) .. suffix end
                    return string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "") .. suffix
                end

                local valLbl = make("TextButton", {
                    Size = UDim2.fromOffset(48, 24),
                    Position = UDim2.new(1, -190, 0.5, -12),
                    BackgroundTransparency = 1,
                    Text = fmt(value),
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextColor3 = THEME.TextSecondary,
                    Font = Enum.Font.BuilderSansMedium,
                    TextSize = 12,
                    ZIndex = 2,
                }, row)

                local inputBox = make("TextBox", {
                    Size = UDim2.fromOffset(56, 26),
                    Position = UDim2.new(1, -198, 0.5, -13),
                    BackgroundColor3 = THEME.InputBg,
                    Text = tostring(value),
                    TextColor3 = THEME.TextPrimary,
                    Font = Enum.Font.BuilderSansMedium,
                    TextSize = 12,
                    Visible = false,
                    ClearTextOnFocus = true,
                    ZIndex = 3,
                }, row)
                addCorner(inputBox, 6)
                local inputStroke = addStroke(inputBox, THEME.Accent, 1, 0)

                local trackBar = make("Frame", {
                    Size = UDim2.fromOffset(118, 5),
                    Position = UDim2.new(1, -132, 0.5, -2),
                    BackgroundColor3 = THEME.ToggleOff,
                    BorderSizePixel = 0,
                    ZIndex = 2,
                }, row)
                addCorner(trackBar, 3)

                local rel0 = math.clamp((value - minVal) / math.max(1e-6, maxVal - minVal), 0, 1)
                local fill = make("Frame", {
                    Size = UDim2.new(rel0, 0, 1, 0),
                    BackgroundColor3 = THEME.Accent,
                    BorderSizePixel = 0,
                    ZIndex = 3,
                }, trackBar)
                addCorner(fill, 3)

                onThemeChange(function()
                    tween(inputBox, { BackgroundColor3 = THEME.InputBg }, 0.2)
                    tween(trackBar, { BackgroundColor3 = THEME.ToggleOff }, 0.2)
                end)

                local knob = make("TextButton", {
                    Size = UDim2.fromOffset(14, 14),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(rel0, 0, 0.5, 0),
                    BackgroundColor3 = THEME.KnobColor,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 4,
                }, trackBar)
                addCorner(knob, 7)

                local function apply(v, fire)
                    local snapped = math.floor(((v - minVal) / step) + 0.5) * step + minVal
                    value = math.clamp(snapped, minVal, maxVal)
                    local rel = math.clamp((value - minVal) / math.max(1e-6, maxVal - minVal), 0, 1)
                    fill.Size = UDim2.new(rel, 0, 1, 0)
                    knob.Position = UDim2.new(rel, 0, 0.5, 0)
                    valLbl.Text = fmt(value)
                    if fire and onChanged then onChanged(value) end
                end

                local function updateFromX(x)
                    local rel = math.clamp((x - trackBar.AbsolutePosition.X) / math.max(1, trackBar.AbsoluteSize.X), 0, 1)
                    apply(minVal + rel * (maxVal - minVal), true)
                end

                local dragging = false
                knob.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                    end
                end)
                trackBar.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        updateFromX(inp.Position.X)
                    end
                end)
                track(UserInputService.InputChanged:Connect(function(inp)
                    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                        updateFromX(inp.Position.X)
                    end
                end))
                track(UserInputService.InputEnded:Connect(function(inp)
                    if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                        dragging = false
                    end
                end))

                local lastClick = 0
                valLbl.Activated:Connect(function()
                    local now = tick()
                    if now - lastClick <= 0.45 then
                        inputBox.Text = tostring(value)
                        inputBox.Visible = true
                        valLbl.Visible = false
                        inputBox:CaptureFocus()
                    end
                    lastClick = now
                end)
                inputBox.FocusLost:Connect(function(enterPressed)
                    if enterPressed then
                        local num = tonumber((inputBox.Text or ""):gsub("%s+", ""))
                        if num then apply(num, true) end
                    end
                    inputBox.Visible = false
                    valLbl.Visible = true
                end)

                registerFlag(flag, {
                    kind = "slider",
                    default = initVal,
                    get = function() return value end,
                    apply = function(val)
                        if type(val) == "number" then apply(val, true) end
                    end,
                })

                return {
                    get = function() return value end,
                    set = function(v) apply(v, false) end,
                }
            end

            function groupApi:addInput(title, desc, placeholder, defaultText, onSubmit, flag)
                local w = 144
                local initText = defaultText or ""
                local row = makeRow(title, desc, w + 20)
                local box = make("TextBox", {
                    Size = UDim2.fromOffset(w, 28),
                    Position = UDim2.new(1, -(w + 14), 0.5, -14),
                    BackgroundColor3 = THEME.InputBg,
                    Text = initText,
                    PlaceholderText = placeholder or "Type here...",
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = THEME.TextPrimary,
                    PlaceholderColor3 = THEME.TextMuted,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Font = Enum.Font.BuilderSansMedium,
                    TextSize = 12,
                    ClearTextOnFocus = false,
                    ZIndex = 2,
                }, row)
                addCorner(box, 7)
                local st = addStroke(box, THEME.BorderSoft, 1)
                addPad(box, 0, 8, 0, 8)
                box.Focused:Connect(function() tween(st, { Color = THEME.Accent, Transparency = 0 }, 0.12) end)
                box.FocusLost:Connect(function(enterPressed)
                    tween(st, { Color = THEME.BorderSoft, Transparency = THEME.BorderSoftAlpha }, 0.12)
                    if onSubmit then onSubmit(box.Text, enterPressed) end
                end)
                onThemeChange(function()
                    tween(box, { BackgroundColor3 = THEME.InputBg }, 0.2)
                end)

                registerFlag(flag, {
                    kind = "input",
                    default = initText,
                    get = function() return box.Text end,
                    apply = function(val)
                        if type(val) == "string" then
                            box.Text = val
                            if onSubmit then onSubmit(val, false) end
                        end
                    end,
                })

                return {
                    box = box,
                    get = function() return box.Text end,
                    set = function(txt) box.Text = tostring(txt or "") end,
                }
            end

            function groupApi:addKeybind(title, desc, defaultKey, onChanged, onPressed, flag)
                local w = 96
                local row = makeRow(title, desc, w + 20)
                local entry = { key = defaultKey, callback = onPressed }
                if onPressed then table.insert(keybindListeners, entry) end

                local btn, stroke = makePillButton(
                    row,
                    UDim2.fromOffset(w, 30),
                    UDim2.new(1, -(w + 14), 0.5, -15),
                    keyName(defaultKey),
                    "default"
                )

                local bindConn = nil
                local function finish(newKey)
                    if bindConn then bindConn:Disconnect(); bindConn = nil end
                    if activeKeybindCancel then activeKeybindCancel = nil end
                    btn.Text = keyName(entry.key)
                    tween(stroke, { Color = THEME.BorderSoft, Transparency = THEME.BorderSoftAlpha }, 0.12)
                    if newKey ~= false then
                        entry.key = newKey
                        btn.Text = keyName(newKey)
                        if onChanged then onChanged(newKey) end
                    end
                end

                btn.Activated:Connect(function()
                    if activeKeybindCancel then activeKeybindCancel() end
                    btn.Text = "Press key..."
                    tween(stroke, { Color = THEME.Accent, Transparency = 0 }, 0.12)
                    activeKeybindCancel = function() finish(false) end
                    bindConn = UserInputService.InputBegan:Connect(function(inp, gp)
                        if gp or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
                        if inp.KeyCode == Enum.KeyCode.Unknown then return end
                        if inp.KeyCode == Enum.KeyCode.Escape or inp.KeyCode == Enum.KeyCode.Backspace then
                            finish(nil)
                        else
                            finish(inp.KeyCode)
                        end
                    end)
                end)

                registerFlag(flag, {
                    kind = "keybind",
                    default = defaultKey and defaultKey.Name or "",
                    get = function() return entry.key and entry.key.Name or "" end,
                    apply = function(val)
                        local kc = nil
                        if type(val) == "string" and val ~= "" then
                            local ok, resolved = pcall(function() return Enum.KeyCode[val] end)
                            if ok then kc = resolved end
                        end
                        entry.key = kc
                        btn.Text = keyName(kc)
                        if onChanged then onChanged(kc) end
                    end,
                })

                return {
                    button = btn,
                    get = function() return entry.key end,
                    set = function(kc)
                        entry.key = kc
                        btn.Text = keyName(kc)
                    end,
                }
            end

            function groupApi:addStatGrid(items, cols)
                local colCount = math.clamp(cols or 2, 1, 3)
                local list = items or {}
                local order, divWrap = nextRowSlot()
                local wrap = make("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = order,
                    Visible = expanded,
                }, group)
                addPad(wrap, 10, 12, 10, 12)
                make("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, wrap)

                local valueLabels = {}
                local searchParts = {}
                local rowGap = 8
                local rowFrame = nil
                local tileW = UDim2.new(1 / colCount, -math.ceil((rowGap * (colCount - 1)) / colCount), 1, 0)

                for i, spec in ipairs(list) do
                    if (i - 1) % colCount == 0 then
                        rowFrame = make("Frame", {
                            Size = UDim2.new(1, 0, 0, 46),
                            BackgroundTransparency = 1,
                            LayoutOrder = math.ceil(i / colCount),
                        }, wrap)
                        make("UIListLayout", {
                            FillDirection = Enum.FillDirection.Horizontal,
                            Padding = UDim.new(0, rowGap),
                            SortOrder = Enum.SortOrder.LayoutOrder,
                        }, rowFrame)
                    end

                    local tile = make("Frame", {
                        Size = tileW,
                        BackgroundColor3 = THEME.InputBg,
                        BorderSizePixel = 0,
                        LayoutOrder = ((i - 1) % colCount) + 1,
                    }, rowFrame)
                    addCorner(tile, 8)
                    addStroke(tile, THEME.BorderSoft, 1)
                    addPad(tile, 7, 10, 7, 10)
                    onThemeChange(function()
                        tween(tile, { BackgroundColor3 = THEME.InputBg }, 0.2)
                    end)

                    make("TextLabel", {
                        Size = UDim2.new(1, 0, 0, 13),
                        BackgroundTransparency = 1,
                        Text = string.upper(tostring(spec.label or spec.id or "")),
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        TextColor3 = THEME.TextMuted,
                        Font = Enum.Font.BuilderSansBold,
                        TextSize = 10,
                    }, tile)

                    local vLbl = make("TextLabel", {
                        Size = UDim2.new(1, 0, 0, 18),
                        Position = UDim2.fromOffset(0, 14),
                        BackgroundTransparency = 1,
                        Text = tostring(spec.value or "--"),
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        TextColor3 = spec.color or THEME.TextPrimary,
                        Font = Enum.Font.BuilderSansBold,
                        TextSize = 13,
                    }, tile)

                    local id = spec.id or spec.label
                    if id then valueLabels[id] = vLbl end
                    table.insert(searchParts, tostring(spec.label or id or ""))
                end

                table.insert(rowEntries, {
                    obj = wrap,
                    div = divWrap,
                    searchText = string.lower(table.concat(searchParts, " ")),
                })

                return {
                    frame = wrap,
                    set = function(id, val, color)
                        local lbl = valueLabels[id]
                        if not lbl then return end
                        lbl.Text = tostring(val)
                        if color then lbl.TextColor3 = color end
                    end,
                    setMany = function(map)
                        for id, val in pairs(map) do
                            local lbl = valueLabels[id]
                            if lbl then lbl.Text = tostring(val) end
                        end
                    end,
                }
            end

            function groupApi:addLabel(text, color)
                local order, divWrap = nextRowSlot()
                local wrap = make("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = order,
                    Visible = expanded,
                }, group)
                addPad(wrap, 9, 14, 10, 14)
                local lbl = make("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Text = text or "",
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    TextWrapped = true,
                    TextColor3 = color or THEME.TextSecondary,
                    Font = Enum.Font.BuilderSansMedium,
                    TextSize = 12,
                }, wrap)
                table.insert(rowEntries, {
                    obj = wrap,
                    div = divWrap,
                    searchText = string.lower(tostring(text or "")),
                })
                return lbl
            end

            return groupApi
        end

        function pageApi:addConfigGroup(headerTitle, defaultExpanded)
            local cfgGroup = pageApi:addGroup(headerTitle or "Configs", defaultExpanded)
            local list = UI:listConfigs()
            local curIdx = table.find(list, activeProfile) or 1
            local nameInput = nil

            local profileDrop = cfgGroup:addDropdown("Saved Profile", "Pick a saved profile from disk.", list, curIdx, function(choice)
                if nameInput then nameInput.set(choice) end
            end)

            nameInput = cfgGroup:addInput("Profile Name", "Name used when saving or loading.", "default", activeProfile, nil)

            local delArmedUntil = 0
            local delBtnRef = nil

            cfgGroup:addButtonRow("Actions", "Save, load, delete, or reset profile.", {
                {
                    text = "Save",
                    style = "success",
                    width = 50,
                    callback = function()
                        local ok, res = UI:saveConfig(nameInput.get())
                        notify(ok and "Config Saved" or "Save Failed", ok and ("Saved profile '" .. res .. "'.") or res, ok and "success" or "danger")
                        if ok then UI:setStatus("Saved: " .. res, "success") end
                    end,
                },
                {
                    text = "Load",
                    style = "accent",
                    width = 50,
                    callback = function()
                        local ok, res = UI:loadConfig(nameInput.get())
                        notify(ok and "Config Loaded" or "Load Failed", ok and ("Loaded profile '" .. res .. "'.") or res, ok and "info" or "danger")
                        if ok then UI:setStatus("Loaded: " .. res, "success") end
                    end,
                },
                {
                    text = "Del",
                    style = "danger",
                    width = 48,
                    onCreated = function(b) delBtnRef = b end,
                    callback = function()
                        if tick() >= delArmedUntil then
                            delArmedUntil = tick() + 3
                            if delBtnRef then delBtnRef.Text = "Sure?" end
                            task.delay(3, function()
                                if tick() >= delArmedUntil and delBtnRef and delBtnRef.Parent then
                                    delBtnRef.Text = "Del"
                                end
                            end)
                            return
                        end
                        delArmedUntil = 0
                        if delBtnRef then delBtnRef.Text = "Del" end
                        local ok, res = UI:deleteConfig(nameInput.get())
                        notify(ok and "Config Deleted" or "Delete Failed", ok and ("Deleted profile '" .. res .. "'.") or res, ok and "warning" or "danger")
                    end,
                },
                {
                    text = "Reset",
                    style = "default",
                    width = 52,
                    callback = function()
                        UI:confirm("Reset Settings?", "This restores all flagged controls back to their default values.", function()
                            UI:resetConfig()
                            notify("Config Reset", "Restored all flagged settings to defaults.", "info")
                            UI:setStatus("Settings reset")
                        end, { confirmText = "Reset", style = "danger" })
                    end,
                },
            })

            local autoToggle = cfgGroup:addToggle("Auto-Load on Run", "Loads the last active profile automatically on startup.", autoLoadEnabled, function(on)
                local ok, err = UI:setAutoLoad(on, nameInput.get())
                if not ok then
                    if err then
                        notify("Auto-Load", err, "warning")
                    else
                        notify("Auto-Load Unavailable", "Executor cannot write files.", "warning")
                    end
                end
            end)

            local hint = fsWrite and ("Folder: " .. cfgDir .. "/  •  Del requires two clicks.") or "File saving unavailable in this environment."
            cfgGroup:addLabel(hint, THEME.TextMuted)

            table.insert(configListeners, function()
                local refreshed = UI:listConfigs()
                local idx = table.find(refreshed, activeProfile) or 1
                profileDrop.setOptions(refreshed, idx)
                nameInput.set(activeProfile)
                autoToggle.set(autoLoadEnabled)
            end)

            return cfgGroup
        end

        return pageApi
    end

    -- Teardown hook
    teardownAll = function()
        if isTornDown then return end
        isTornDown = true
        stopMotion(false)
        closeDropdown()
        hideTooltip()
        closeConfirm()
        if activeKeybindCancel then activeKeybindCancel() end
        for _, conn in ipairs(connections) do
            pcall(function() conn:Disconnect() end)
        end
        if globalEnv._CoolGUI_Teardown == teardownAll then
            globalEnv._CoolGUI_Teardown = nil
        end
    end
    globalEnv._CoolGUI_Teardown = teardownAll

    return UI
end

return CoolGUI
