-- Cool GUI Library (v3.6.1)
-- Minimal, polished Dark Glass UI library for Roblox scripts.
-- API & guide: https://github.com/Qryptic0/cool-gui
--
-- Controls:
--   Drag header          Move window (smooth RenderStepped)
--   Drag bottom-right    Resize window
--   Double-click header  Maximize / restore
--   RightShift (default) Show / hide (rebindable via UI:setToggleKey)
--   Floating pill        Appears when hidden (position saved)
--   Escape               Keybind -> Confirm -> Dropdown -> Search
--   Close (X)            Two-click confirm (prevents accidental unload)

local Players = game:GetService("Players")
if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) end

local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- === 1. DESIGN TOKENS, THEME PRESETS & HELPERS ===
local RADIUS = { xs = 4, sm = 6, md = 8, lg = 10, xl = 12, pill = 999 }
local FONT = { micro = 11, caption = 11, body = 12, sub = 13, title = 14, modal = 15, glyph = 20 }

local THEMES = {
    obsidian = {
        ShellBg = Color3.fromRGB(14, 15, 17), ShellAlpha = 0.14,
        PanelBg = Color3.fromRGB(19, 20, 23), GroupBg = Color3.fromRGB(27, 28, 32),
        RowHover = Color3.fromRGB(34, 36, 41), PillBg = Color3.fromRGB(38, 40, 46),
        InputBg = Color3.fromRGB(17, 18, 21), ScrollBar = Color3.fromRGB(74, 78, 88),
        ToggleOff = Color3.fromRGB(68, 70, 76),
        BorderAlpha = 0.89, BorderSoftAlpha = 0.93, DividerAlpha = 0.93,
        TextPrimary = Color3.fromRGB(242, 243, 245), TextSecondary = Color3.fromRGB(154, 159, 169), TextMuted = Color3.fromRGB(114, 118, 128),
        SuccessTintBg = Color3.fromRGB(22, 42, 31), WarningTintBg = Color3.fromRGB(48, 34, 20), DangerTintBg = Color3.fromRGB(44, 24, 28),
    },
    void = {
        ShellBg = Color3.fromRGB(3, 3, 4), ShellAlpha = 0.05,
        PanelBg = Color3.fromRGB(7, 7, 9), GroupBg = Color3.fromRGB(13, 13, 16),
        RowHover = Color3.fromRGB(20, 20, 25), PillBg = Color3.fromRGB(24, 24, 30),
        InputBg = Color3.fromRGB(5, 5, 7), ScrollBar = Color3.fromRGB(60, 60, 70),
        ToggleOff = Color3.fromRGB(54, 54, 62),
        BorderAlpha = 0.84, BorderSoftAlpha = 0.89, DividerAlpha = 0.90,
        TextPrimary = Color3.fromRGB(244, 244, 246), TextSecondary = Color3.fromRGB(164, 168, 176), TextMuted = Color3.fromRGB(122, 126, 136),
        SuccessTintBg = Color3.fromRGB(14, 30, 22), WarningTintBg = Color3.fromRGB(36, 25, 14), DangerTintBg = Color3.fromRGB(34, 16, 20),
    },
    carbon = {
        ShellBg = Color3.fromRGB(22, 22, 24), ShellAlpha = 0.10,
        PanelBg = Color3.fromRGB(28, 28, 31), GroupBg = Color3.fromRGB(36, 36, 40),
        RowHover = Color3.fromRGB(45, 45, 50), PillBg = Color3.fromRGB(50, 50, 56),
        InputBg = Color3.fromRGB(23, 23, 26), ScrollBar = Color3.fromRGB(88, 88, 96),
        ToggleOff = Color3.fromRGB(78, 78, 86),
        BorderAlpha = 0.88, BorderSoftAlpha = 0.92, DividerAlpha = 0.92,
        TextPrimary = Color3.fromRGB(244, 242, 239), TextSecondary = Color3.fromRGB(168, 165, 160), TextMuted = Color3.fromRGB(126, 123, 119),
        SuccessTintBg = Color3.fromRGB(28, 44, 34), WarningTintBg = Color3.fromRGB(52, 38, 24), DangerTintBg = Color3.fromRGB(48, 28, 31),
    },
    midnight = {
        ShellBg = Color3.fromRGB(8, 11, 18), ShellAlpha = 0.10,
        PanelBg = Color3.fromRGB(12, 17, 26), GroupBg = Color3.fromRGB(18, 25, 38),
        RowHover = Color3.fromRGB(25, 34, 50), PillBg = Color3.fromRGB(30, 40, 58),
        InputBg = Color3.fromRGB(10, 14, 22), ScrollBar = Color3.fromRGB(64, 80, 108),
        ToggleOff = Color3.fromRGB(56, 68, 90),
        BorderAlpha = 0.87, BorderSoftAlpha = 0.91, DividerAlpha = 0.91,
        TextPrimary = Color3.fromRGB(238, 242, 249), TextSecondary = Color3.fromRGB(154, 167, 188), TextMuted = Color3.fromRGB(112, 125, 148),
        SuccessTintBg = Color3.fromRGB(16, 40, 38), WarningTintBg = Color3.fromRGB(42, 34, 24), DangerTintBg = Color3.fromRGB(40, 24, 34),
    },
    slate = {
        ShellBg = Color3.fromRGB(26, 28, 32), ShellAlpha = 0.10,
        PanelBg = Color3.fromRGB(33, 36, 42), GroupBg = Color3.fromRGB(42, 46, 54),
        RowHover = Color3.fromRGB(50, 55, 64), PillBg = Color3.fromRGB(56, 61, 72),
        InputBg = Color3.fromRGB(27, 30, 35), ScrollBar = Color3.fromRGB(98, 106, 120),
        ToggleOff = Color3.fromRGB(82, 88, 100),
        BorderAlpha = 0.87, BorderSoftAlpha = 0.91, DividerAlpha = 0.91,
        TextPrimary = Color3.fromRGB(246, 247, 250), TextSecondary = Color3.fromRGB(182, 188, 200), TextMuted = Color3.fromRGB(138, 145, 159),
        SuccessTintBg = Color3.fromRGB(30, 52, 40), WarningTintBg = Color3.fromRGB(58, 44, 28), DangerTintBg = Color3.fromRGB(54, 32, 38),
    },
}

local THEME_NAMES = { "obsidian", "void", "carbon", "midnight", "slate" }

local function buildTheme(name)
    local p = THEMES[name] or THEMES.obsidian
    return {
        ShellBg = p.ShellBg, ShellAlpha = p.ShellAlpha,
        PanelBg = p.PanelBg, GroupBg = p.GroupBg,
        RowHover = p.RowHover, PillBg = p.PillBg,
        InputBg = p.InputBg, ScrollBar = p.ScrollBar, ToggleOff = p.ToggleOff,
        Border = Color3.new(1, 1, 1), BorderAlpha = p.BorderAlpha,
        BorderSoft = Color3.new(1, 1, 1), BorderSoftAlpha = p.BorderSoftAlpha,
        Divider = Color3.new(1, 1, 1), DividerAlpha = p.DividerAlpha,
        ToggleOn = Color3.fromRGB(48, 205, 102), KnobColor = Color3.new(1, 1, 1),
        Accent = Color3.fromRGB(58, 130, 246), AccentBorder = Color3.fromRGB(110, 162, 255),
        SuccessTintBg = p.SuccessTintBg, SuccessTintBorder = Color3.fromRGB(48, 110, 76), SuccessText = Color3.fromRGB(116, 226, 162),
        WarningTintBg = p.WarningTintBg, WarningTintBorder = Color3.fromRGB(164, 108, 42), WarningText = Color3.fromRGB(246, 190, 108),
        Danger = Color3.fromRGB(150, 40, 40), DangerTintBg = p.DangerTintBg,
        DangerTintBorder = Color3.fromRGB(108, 48, 56), DangerText = Color3.fromRGB(240, 128, 134),
        TextPrimary = p.TextPrimary, TextSecondary = p.TextSecondary, TextMuted = p.TextMuted,
    }
end

local KEY_LABELS = {
    RightShift = "RShift", LeftShift = "LShift",
    RightControl = "RCtrl", LeftControl = "LCtrl",
    RightAlt = "RAlt", LeftAlt = "LAlt",
}
local function keyName(kc) return kc and (KEY_LABELS[kc.Name] or kc.Name) or "None" end
local function optionLabel(opt) return type(opt) == "table" and tostring(opt.label or opt[1] or "") or tostring(opt) end
local function trimStr(s) return tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "") end

local function resolveFn(env, direct, name)
    if type(direct) == "function" then return direct end
    if type(env[name]) == "function" then return env[name] end
    return nil
end

local function make(className, props, parent)
    local inst = Instance.new(className)
    if props then for k, v in pairs(props) do inst[k] = v end end
    if parent then inst.Parent = parent end
    return inst
end

local function tween(obj, props, dur)
    local tw = TweenService:Create(obj, TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

-- === 2. LIBRARY ===
local CoolGUI = { Themes = THEMES, ThemeNames = THEME_NAMES }

function CoolGUI.new(opts)
    opts = opts or {}
    local cfg = {
        GuiName        = opts.guiName or "CoolGUI",
        ConfigFolder   = opts.configFolder or opts.guiName or "CoolGUI",
        Title          = opts.title or "Cool GUI",
        Subtitle       = opts.subtitle or "Template",
        Version        = opts.version or "v3.6.1",
        ConfigVersion  = opts.configVersion or 1,
        PerPlace       = (opts.perPlace == true),
        AutoSave       = (opts.autoSave == true),
        OnMigrate      = (type(opts.onMigrate) == "function" and opts.onMigrate or nil),
        Glyph          = opts.glyph or "C",
        ToggleKey      = opts.toggleKey or Enum.KeyCode.RightShift,
        Width          = opts.width or 684,
        Height         = opts.height or 512,
        MinWidth       = opts.minWidth or 540,
        MinHeight      = opts.minHeight or 360,
        Status         = opts.status or "Ready",
        Theme          = opts.theme or "obsidian",
        Mount          = string.lower(tostring(opts.mount or "auto")),
        Search         = (opts.search ~= false),
        FloatingToggle = (opts.floatingToggle ~= false),
        SaveWindow     = (opts.saveWindow ~= false),
        Debug          = (opts.debug == true),
        NotifyErrors   = (opts.notifyErrors ~= false),
    }

    local globalEnv = (type(getgenv) == "function" and getgenv()) or _G
    if type(globalEnv._CoolGUI_Teardown) == "function" then
        pcall(globalEnv._CoolGUI_Teardown)
        globalEnv._CoolGUI_Teardown = nil
    end

    -- Executor capability detection
    local fsWrite     = resolveFn(globalEnv, writefile, "writefile")
    local fsRead      = resolveFn(globalEnv, readfile, "readfile")
    local fsIsFile    = resolveFn(globalEnv, isfile, "isfile")
    local fsDel       = resolveFn(globalEnv, delfile, "delfile")
    local fsIsDir     = resolveFn(globalEnv, isfolder, "isfolder")
    local fsMkDir     = resolveFn(globalEnv, makefolder, "makefolder")
    local fsList      = resolveFn(globalEnv, listfiles, "listfiles")
    local fsClipboard = resolveFn(globalEnv, setclipboard, "setclipboard") or resolveFn(globalEnv, toclipboard, "toclipboard")
    local gethuiFn    = resolveFn(globalEnv, gethui, "gethui")
    local protectFn   = resolveFn(globalEnv, nil, "protect_gui") or (type(globalEnv.syn) == "table" and type(globalEnv.syn.protect_gui) == "function" and globalEnv.syn.protect_gui) or nil
    local httpFn      = resolveFn(globalEnv, request, "request") or resolveFn(globalEnv, http_request, "http_request")

    local Capabilities = {
        files     = (fsWrite ~= nil and fsRead ~= nil and fsIsFile ~= nil),
        writefile = (fsWrite ~= nil),
        readfile  = (fsRead ~= nil),
        listfiles = (fsList ~= nil),
        delfile   = (fsDel ~= nil),
        clipboard = (fsClipboard ~= nil),
        http      = (httpFn ~= nil or pcall(function() return game.HttpGet end)),
        gethui    = (gethuiFn ~= nil),
        protect   = (protectFn ~= nil),
        touch     = UserInputService.TouchEnabled,
    }

    -- Clean any existing ScreenGui across mount targets & pick safe parent
    local function tryDestroyOld(container)
        if not container then return end
        pcall(function()
            local old = container:FindFirstChild(cfg.GuiName)
            if old then old:Destroy() end
        end)
    end
    local huiRoot = nil
    if gethuiFn then
        local ok, r = pcall(gethuiFn)
        if ok and typeof(r) == "Instance" then huiRoot = r end
    end
    local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui") or (LocalPlayer and LocalPlayer:WaitForChild("PlayerGui", 5))
    tryDestroyOld(huiRoot)
    tryDestroyOld(CoreGui)
    tryDestroyOld(playerGui)

    local mountParent, mountLabel = playerGui, "PlayerGui"
    local function tryCoreGui()
        local ok = pcall(function() return CoreGui.Name end)
        return ok and CoreGui or nil
    end
    if cfg.Mount == "gethui" and huiRoot then
        mountParent, mountLabel = huiRoot, "gethui"
    elseif cfg.Mount == "coregui" then
        local cg = tryCoreGui()
        if cg then mountParent, mountLabel = cg, "CoreGui" end
    elseif cfg.Mount == "playergui" and playerGui then
        mountParent, mountLabel = playerGui, "PlayerGui"
    else
        if huiRoot then
            mountParent, mountLabel = huiRoot, "gethui"
        else
            local cg = tryCoreGui()
            if cg then mountParent, mountLabel = cg, "CoreGui" end
        end
    end
    if not mountParent then mountParent, mountLabel = playerGui or CoreGui, "Fallback" end

    -- Config folder & _meta.json state
    local cfgDir = tostring(cfg.ConfigFolder):gsub("\\", "/"):gsub("/+$", ""):gsub("[^%w_%-/]", "_")
    if cfgDir == "" then cfgDir = "CoolGUI" end
    if cfg.PerPlace then cfgDir = cfgDir .. "/" .. tostring(game.PlaceId) end
    local metaPath = cfgDir .. "/_meta.json"
    local activeProfile, autoLoadEnabled = "default", false
    local savedWindow, savedFloatPos, uiScale = nil, nil, math.clamp(tonumber(opts.scale) or 1, 0.75, 1.35)
    local isTouchOnly = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

    local function ensureDir(path)
        if not fsMkDir then return false end
        local built = ""
        for seg in string.gmatch(path, "[^/]+") do
            built = (built == "") and seg or (built .. "/" .. seg)
            if not (fsIsDir and fsIsDir(built)) then pcall(fsMkDir, built) end
        end
        return true
    end

    local function cleanProfile(name)
        local s = trimStr(name):gsub("[^%w_%-]", "_"):gsub("_+", "_")
        return (s == "" or s == "_meta") and "default" or s
    end
    local function profilePath(name) return cfgDir .. "/" .. cleanProfile(name) .. ".json" end
    local function profileExists(name) return fsIsFile ~= nil and fsIsFile(profilePath(name)) == true end

    if fsRead and fsIsFile and fsIsFile(metaPath) then
        local ok, raw = pcall(fsRead, metaPath)
        if ok and type(raw) == "string" then
            local okD, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if okD and type(data) == "table" then
                autoLoadEnabled = (data.autoLoad == true)
                if type(data.lastProfile) == "string" and data.lastProfile ~= "" then activeProfile = cleanProfile(data.lastProfile) end
                if type(data.theme) == "string" and THEMES[data.theme] then cfg.Theme = data.theme end
                if type(data.window) == "table" then savedWindow = data.window end
                if type(data.floatPos) == "table" then savedFloatPos = data.floatPos end
                if type(data.uiScale) == "number" then uiScale = math.clamp(data.uiScale, 0.75, 1.35) end
            end
        end
    end

    -- Theme registry (bindSurface eliminates manual onThemeChange boilerplate)
    local activeThemeName = THEMES[cfg.Theme] and cfg.Theme or "obsidian"
    local THEME = buildTheme(activeThemeName)
    local surfaceBinds, themeCallbacks = {}, {}
    local function onThemeChange(fn) table.insert(themeCallbacks, fn) end
    local function bindSurface(obj, prop, token, alphaToken, dur)
        table.insert(surfaceBinds, { obj = obj, prop = prop, token = token, alphaToken = alphaToken, dur = dur })
    end
    local function applyThemeVisuals()
        for _, b in ipairs(surfaceBinds) do
            if b.obj and b.obj.Parent then
                local props = { [b.prop] = THEME[b.token] }
                if b.alphaToken then props.BackgroundTransparency = THEME[b.alphaToken] end
                if b.dur == 0 then
                    for k, v in pairs(props) do b.obj[k] = v end
                else
                    tween(b.obj, props, b.dur or 0.2)
                end
            end
        end
        for _, fn in ipairs(themeCallbacks) do pcall(fn) end
    end

    local function writeMeta(extraWindow)
        if not fsWrite then return false end
        ensureDir(cfgDir)
        if extraWindow then savedWindow = extraWindow end
        local payload = {
            autoLoad = autoLoadEnabled, lastProfile = activeProfile, theme = activeThemeName,
            uiScale = uiScale,
            window = cfg.SaveWindow and savedWindow or nil,
            floatPos = cfg.SaveWindow and savedFloatPos or nil,
        }
        local okE, json = pcall(function() return HttpService:JSONEncode(payload) end)
        if not okE then return false end
        return (pcall(fsWrite, metaPath, json))
    end

    -- Lifecycle & safe callback guards
    local connections, unloadHooks = {}, {}
    local isTornDown, teardownAll = false, nil
    local lastErrToast = {}
    local notify -- forward-declared for safeCall

    local function track(conn)
        if conn then table.insert(connections, conn) end
        return conn
    end

    local function safeCall(label, fn, ...)
        if type(fn) ~= "function" then return false end
        local ok, res = xpcall(fn, function(err)
            return tostring(err)
        end, ...)
        if not ok then
            local tag = tostring(label or "callback")
            warn("[CoolGUI] Error in '" .. tag .. "': " .. tostring(res))
            if cfg.NotifyErrors and notify and not isTornDown then
                local now = tick()
                if now - (lastErrToast[tag] or 0) >= 2.5 then
                    lastErrToast[tag] = now
                    notify("Error: " .. tag, tostring(res), "danger", 4)
                end
            end
        end
        return ok, res
    end

    -- UI style helpers
    local function addCorner(inst, r) return make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, inst) end
    local function addStroke(inst, color, thickness, transparency)
        local col = color or THEME.Border
        local tr = transparency ~= nil and transparency or ((col == THEME.Border and THEME.BorderAlpha) or (col == THEME.BorderSoft and THEME.BorderSoftAlpha) or 0)
        return make("UIStroke", { Color = col, Thickness = thickness or 1, Transparency = tr, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, inst)
    end
    local function addPad(inst, t, r, b, l)
        return make("UIPadding", { PaddingTop = UDim.new(0, t or 8), PaddingRight = UDim.new(0, r or t or 8), PaddingBottom = UDim.new(0, b or t or 8), PaddingLeft = UDim.new(0, l or r or t or 8) }, inst)
    end
    local function makeChevron(parent, size, pos, rot, color, textSize)
        return make("TextLabel", { Size = size, Position = pos, Rotation = rot or 0, BackgroundTransparency = 1, Text = "^", TextColor3 = color or THEME.TextMuted, Font = Enum.Font.BuilderSansMedium, TextSize = textSize or 11 }, parent)
    end
    local function makeInputBox(parent, props, stroke)
        local box = make("TextBox", {
            BackgroundColor3 = THEME.InputBg, TextColor3 = THEME.TextPrimary,
            PlaceholderColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansMedium,
            TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
        }, nil)
        if props then for k, v in pairs(props) do box[k] = v end end
        box.Parent = parent
        if stroke ~= false then
            addCorner(box, 7)
            local st = addStroke(box, THEME.BorderSoft, 1)
            addPad(box, 0, 8, 0, 8)
            box.Focused:Connect(function() tween(st, { Color = THEME.Accent, Transparency = 0 }, 0.12) end)
            box.FocusLost:Connect(function() tween(st, { Color = THEME.BorderSoft, Transparency = THEME.BorderSoftAlpha }, 0.12) end)
            bindSurface(box, "BackgroundColor3", "InputBg")
            return box, st
        end
        return box
    end
    local function makeArmable(btn, idleText, armedText, onConfirm, onState)
        local armedUntil = 0
        local function reset()
            if btn and btn.Parent then btn.Text = idleText end
            if onState then onState(false) end
        end
        btn.Activated:Connect(function()
            if tick() < armedUntil then
                armedUntil = 0
                reset()
                safeCall("confirm:" .. idleText, onConfirm)
                return
            end
            armedUntil = tick() + 3
            btn.Text = armedText
            if onState then onState(true) end
            task.delay(3, function()
                if not isTornDown and tick() >= armedUntil and btn.Parent then reset() end
            end)
        end)
        return function() return tick() < armedUntil end
    end

    local function formatSubtitle(prefix)
        local base = prefix or cfg.Subtitle
        return cfg.ToggleKey and (base .. "  |  " .. keyName(cfg.ToggleKey) .. " to hide") or base
    end

    -- ScreenGui (protected when supported) & Root
    local ScreenGui = make("ScreenGui", { Name = cfg.GuiName, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
    if protectFn and mountLabel == "CoreGui" then pcall(protectFn, ScreenGui) end
    local mounted = pcall(function() ScreenGui.Parent = mountParent end)
    if not mounted and playerGui then
        mountParent, mountLabel = playerGui, "PlayerGui"
        ScreenGui.Parent = playerGui
    end
    track(ScreenGui.Destroying:Connect(function() if teardownAll then teardownAll() end end))

    local function getViewport()
        local vp = ScreenGui.AbsoluteSize
        if vp.X > 0 and vp.Y > 0 then return vp end
        local c = workspace.CurrentCamera
        return (c and c.ViewportSize) or Vector2.new(1920, 1080)
    end
    local function clampCenter(cx, cy, w, h, scale, vpOverride)
        local vp = vpOverride or getViewport()
        local sc = math.max(0.1, scale or uiScale)
        local effW, effH = w * sc, h * sc
        local minX = 80 - effW / 2
        local maxX = math.max(minX, vp.X - 80 + effW / 2)
        local minY = effH / 2
        local maxY = math.max(minY, vp.Y - 52 + effH / 2)
        return math.floor(math.clamp(cx, minX, maxX) + 0.5), math.floor(math.clamp(cy, minY, maxY) + 0.5)
    end

    local initVP = getViewport()
    local initMaxW = math.max(cfg.MinWidth, math.floor((initVP.X - 24) / uiScale))
    local initMaxH = math.max(cfg.MinHeight, math.floor((initVP.Y - 24) / uiScale))
    local defaultW = math.floor(math.clamp(cfg.Width, math.min(cfg.MinWidth, initMaxW), initMaxW))
    local defaultH = math.floor(math.clamp(cfg.Height, math.min(cfg.MinHeight, initMaxH), initMaxH))
    local startW, startH = defaultW, defaultH
    local startPos = UDim2.fromScale(0.5, 0.5)

    if cfg.SaveWindow and type(savedWindow) == "table" then
        if type(savedWindow.w) == "number" and type(savedWindow.h) == "number" then
            startW = math.floor(math.clamp(savedWindow.w, math.min(cfg.MinWidth, initMaxW), initMaxW))
            startH = math.floor(math.clamp(savedWindow.h, math.min(cfg.MinHeight, initMaxH), initMaxH))
        end
        if type(savedWindow.x) == "number" and type(savedWindow.y) == "number" then
            local cx = (savedWindow.anchor == "center") and savedWindow.x or (savedWindow.x + (startW * uiScale) / 2)
            local cy = (savedWindow.anchor == "center") and savedWindow.y or (savedWindow.y + (startH * uiScale) / 2)
            cx, cy = clampCenter(cx, cy, startW, startH, uiScale, initVP)
            startPos = UDim2.fromOffset(cx, cy)
        end
    end

    local Root = make("Frame", {
        Name = "MainRoot", AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(startW, startH),
        Position = startPos, BackgroundTransparency = 1,
    }, ScreenGui)
    local rootScale = make("UIScale", {}, Root)
    local activeRootTween, activeScaleTween = nil, nil
    local function cancelRootTween()
        if activeRootTween then pcall(function() activeRootTween:Cancel() end); activeRootTween = nil end
    end
    local function cancelScaleTween()
        if activeScaleTween then pcall(function() activeScaleTween:Cancel() end); activeScaleTween = nil end
    end
    local function cancelWindowTweens()
        cancelRootTween(); cancelScaleTween()
    end
    local function getRootCenterPx()
        local vp = getViewport()
        return Root.Position.X.Scale * vp.X + Root.Position.X.Offset,
               Root.Position.Y.Scale * vp.Y + Root.Position.Y.Offset
    end

    for _, sh in ipairs({ { 5, 16, 0.74 }, { 12, 22, 0.90 } }) do
        local f = make("Frame", {
            Size = UDim2.new(1, sh[1] * 2, 1, sh[1] * 2), Position = UDim2.fromOffset(-sh[1], -sh[1]),
            BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = sh[3], BorderSizePixel = 0, ZIndex = 1,
        }, Root)
        addCorner(f, sh[2])
    end

    local Window = make("Frame", {
        Name = "MainWindow", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = THEME.ShellAlpha,
        BorderSizePixel = 0, ZIndex = 2,
    }, Root)
    addCorner(Window, RADIUS.xl)
    local winStroke = addStroke(Window, THEME.Border, 1, THEME.BorderAlpha)
    bindSurface(Window, "BackgroundColor3", "ShellBg", "ShellAlpha")
    onThemeChange(function() tween(winStroke, { Transparency = THEME.BorderAlpha }, 0.2) end)

    -- Subtle top-edge inner specular highlight & header hairline divider
    local topSpec = make("Frame", {
        Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3,
    }, Window)
    make("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.25, 0.72),
            NumberSequenceKeypoint.new(0.75, 0.72),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, topSpec)
    local headerLine = make("Frame", {
        Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 51),
        BackgroundColor3 = THEME.Divider, BackgroundTransparency = math.min(1, THEME.DividerAlpha + 0.02),
        BorderSizePixel = 0, ZIndex = 3,
    }, Window)
    onThemeChange(function()
        tween(headerLine, { BackgroundColor3 = THEME.Divider, BackgroundTransparency = math.min(1, THEME.DividerAlpha + 0.02) }, 0.2)
    end)

    -- Delayed fade-in hover tooltip (truncated titles/descriptions only)
    local Tooltip = make("TextLabel", {
        Name = "RowTooltip", AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromOffset(260, 0),
        BackgroundColor3 = THEME.GroupBg, BackgroundTransparency = 1, BorderSizePixel = 0,
        TextColor3 = THEME.TextPrimary, TextTransparency = 1,
        Font = Enum.Font.BuilderSans, TextSize = FONT.body, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 50, Visible = false,
    }, ScreenGui)
    addCorner(Tooltip, RADIUS.sm)
    local tipStroke = addStroke(Tooltip, THEME.Border, 1, 1)
    addPad(Tooltip, 6, 9, 6, 9)
    bindSurface(Tooltip, "BackgroundColor3", "GroupBg", nil, 0)

    local tooltipOwner, tooltipToken = nil, 0
    local function hideTooltip(lbl)
        if lbl == nil or tooltipOwner == lbl then
            tooltipToken += 1
            tooltipOwner = nil
            Tooltip.Visible = false
            Tooltip.BackgroundTransparency, Tooltip.TextTransparency, tipStroke.Transparency = 1, 1, 1
        end
    end
    local function attachTooltip(lbl)
        lbl.MouseEnter:Connect(function()
            if not lbl.Parent or lbl.Text == "" or lbl.TextFits then return end
            tooltipToken += 1
            local myTok = tooltipToken
            tooltipOwner = lbl
            task.delay(0.32, function()
                if isTornDown or myTok ~= tooltipToken or tooltipOwner ~= lbl or not lbl.Parent or lbl.TextFits then return end
                Tooltip.Text = lbl.Text
                local gp, gs = ScreenGui.AbsolutePosition, ScreenGui.AbsoluteSize
                local w = math.clamp(lbl.AbsoluteSize.X + 20, 200, 320)
                Tooltip.Size = UDim2.fromOffset(w, 0)
                local x = math.clamp(lbl.AbsolutePosition.X - gp.X, 6, math.max(6, gs.X - w - 6))
                local y = lbl.AbsolutePosition.Y - gp.Y + lbl.AbsoluteSize.Y + 6
                if y + 60 > gs.Y then y = math.max(6, lbl.AbsolutePosition.Y - gp.Y - 40) end
                Tooltip.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
                Tooltip.BackgroundTransparency, Tooltip.TextTransparency, tipStroke.Transparency = 1, 1, 1
                Tooltip.Visible = true
                tween(Tooltip, { BackgroundTransparency = 0.04, TextTransparency = 0 }, 0.14)
                tween(tipStroke, { Transparency = THEME.BorderAlpha }, 0.14)
            end)
        end)
        lbl.MouseLeave:Connect(function() hideTooltip(lbl) end)
    end

    -- Floating dropdown overlay (auto-search 8+, keyboard Nav, selected scroll-into-view, empty state)
    local DropdownBackdrop = make("TextButton", { Name = "DropdownBackdrop", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 20, Visible = false }, ScreenGui)
    local DropdownPanel = make("Frame", { Name = "DropdownPanel", BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, ZIndex = 21, Visible = false, ClipsDescendants = true }, ScreenGui)
    addCorner(DropdownPanel, RADIUS.md); addStroke(DropdownPanel, THEME.Border, 1, THEME.BorderAlpha)
    bindSurface(DropdownPanel, "BackgroundColor3", "GroupBg")

    local DropdownSearchWrap = make("Frame", { Size = UDim2.new(1, -10, 0, 26), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = THEME.InputBg, BorderSizePixel = 0, Visible = false, ZIndex = 22 }, DropdownPanel)
    addCorner(DropdownSearchWrap, RADIUS.sm); addStroke(DropdownSearchWrap, THEME.BorderSoft, 1)
    bindSurface(DropdownSearchWrap, "BackgroundColor3", "InputBg")
    local DropdownSearchBox = make("TextBox", {
        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1,
        Text = "", PlaceholderText = "Filter...", TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = THEME.TextPrimary, PlaceholderColor3 = THEME.TextMuted,
        Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption, ClearTextOnFocus = false, ZIndex = 23,
    }, DropdownSearchWrap)

    local DropdownScroll = make("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.ScrollBar, ScrollBarImageTransparency = 0.45, ZIndex = 22,
    }, DropdownPanel)
    bindSurface(DropdownScroll, "ScrollBarImageColor3", "ScrollBar", nil, 0)
    addPad(DropdownScroll, 5, 5, 5, 5)
    make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, DropdownScroll)

    local DropdownEmpty = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "No matching items",
        TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption,
        Visible = false, LayoutOrder = 9999, ZIndex = 23,
    }, DropdownScroll)

    local activeDropdownBtn, activeDropdownFilter, activeDropdownNav = nil, nil, nil
    local closeColorPicker = function() end
    local function closeDropdown()
        hideTooltip()
        DropdownBackdrop.Visible, DropdownPanel.Visible = false, false
        activeDropdownBtn, activeDropdownFilter, activeDropdownNav = nil, nil, nil
    end
    DropdownBackdrop.Activated:Connect(closeDropdown)
    DropdownSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        if activeDropdownFilter then activeDropdownFilter(DropdownSearchBox.Text or "") end
    end)

    local function openDropdown(anchorBtn, options, isSelectedFn, onSelect, minWidth, multiMode)
        if activeDropdownBtn == anchorBtn and DropdownPanel.Visible then closeDropdown(); return end
        hideTooltip()
        activeDropdownBtn, activeDropdownFilter, activeDropdownNav = anchorBtn, nil, nil
        for _, ch in ipairs(DropdownScroll:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end

        local showSearch = (#options >= 8)
        local topOff = showSearch and 34 or 0
        DropdownSearchWrap.Visible = showSearch
        DropdownSearchBox.Text = ""
        DropdownEmpty.Visible = false
        DropdownScroll.Position = UDim2.fromOffset(0, topOff)
        DropdownScroll.Size = UDim2.new(1, 0, 1, -topOff)

        local entries, firstSelIdx, focusIdx = {}, nil, 0
        local function paintItem(e, isHovered)
            local cur = isSelectedFn and isSelectedFn(e.idx, e.opt) or false
            if isHovered then
                tween(e.btn, { BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 0.1, TextColor3 = THEME.TextPrimary }, 0.08)
            else
                tween(e.btn, { BackgroundColor3 = cur and THEME.PillBg or THEME.GroupBg, BackgroundTransparency = cur and 0.15 or 1, TextColor3 = cur and THEME.TextPrimary or THEME.TextSecondary }, 0.08)
            end
        end

        local function triggerEntry(e)
            if multiMode then
                onSelect(e.idx, e.opt)
                local cur = isSelectedFn and isSelectedFn(e.idx, e.opt) or false
                e.dot.Visible = cur
                paintItem(e, false)
            else
                closeDropdown()
                onSelect(e.idx, e.opt)
            end
        end

        for i, opt in ipairs(options) do
            local txt = optionLabel(opt)
            local isSel = isSelectedFn and isSelectedFn(i, opt) or false
            if isSel and not firstSelIdx then firstSelIdx = i end
            local item = make("TextButton", {
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = isSel and THEME.PillBg or THEME.GroupBg,
                BackgroundTransparency = isSel and 0.15 or 1,
                Text = txt, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                TextColor3 = isSel and THEME.TextPrimary or THEME.TextSecondary,
                Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, AutoButtonColor = false,
                LayoutOrder = i, ZIndex = 23,
            }, DropdownScroll)
            addCorner(item, RADIUS.sm); addPad(item, 0, 20, 0, 10)
            local dot = make("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.new(1, 6, 0.5, -3), BackgroundColor3 = THEME.ToggleOn, BorderSizePixel = 0, ZIndex = 24, Visible = isSel }, item)
            addCorner(dot, RADIUS.pill)
            local entry = { idx = i, opt = opt, btn = item, dot = dot, key = string.lower(txt) }
            table.insert(entries, entry)

            item.MouseEnter:Connect(function() focusIdx = 0; paintItem(entry, true) end)
            item.MouseLeave:Connect(function() paintItem(entry, false) end)
            item.Activated:Connect(function() triggerEntry(entry) end)
        end

        local function moveFocus(dir)
            local vis = {}
            for _, e in ipairs(entries) do if e.btn.Visible then table.insert(vis, e) end end
            if #vis == 0 then return end
            if focusIdx >= 1 and focusIdx <= #vis then paintItem(vis[focusIdx], false) end
            focusIdx = ((focusIdx + dir - 1) % #vis) + 1
            local cur = vis[focusIdx]
            paintItem(cur, true)
            local itemY = (focusIdx - 1) * 30
            if itemY < DropdownScroll.CanvasPosition.Y then
                DropdownScroll.CanvasPosition = Vector2.new(0, itemY)
            elseif itemY + 30 > DropdownScroll.CanvasPosition.Y + DropdownScroll.AbsoluteSize.Y - 10 then
                DropdownScroll.CanvasPosition = Vector2.new(0, math.max(0, itemY + 40 - DropdownScroll.AbsoluteSize.Y))
            end
        end
        activeDropdownNav = {
            next = function() moveFocus(1) end,
            prev = function() moveFocus(-1) end,
            accept = function()
                local vis = {}
                for _, e in ipairs(entries) do if e.btn.Visible then table.insert(vis, e) end end
                if focusIdx >= 1 and focusIdx <= #vis then triggerEntry(vis[focusIdx]) end
            end,
        }

        local menuH = math.min((#options * 28) + (math.max(0, #options - 1) * 2) + 10 + topOff, showSearch and 244 or 210)
        local menuW = math.max(anchorBtn.AbsoluteSize.X, minWidth or 154)
        local gp, gs = ScreenGui.AbsolutePosition, ScreenGui.AbsoluteSize
        local ax = anchorBtn.AbsolutePosition.X + anchorBtn.AbsoluteSize.X - menuW
        local ay = anchorBtn.AbsolutePosition.Y + anchorBtn.AbsoluteSize.Y + 4
        local maxBottom = math.min(Root.AbsolutePosition.Y + Root.AbsoluteSize.Y - 8, gp.Y + gs.Y - 8)
        if ay + menuH > maxBottom and (anchorBtn.AbsolutePosition.Y - menuH - 4) >= gp.Y + 4 then
            ay = anchorBtn.AbsolutePosition.Y - menuH - 4
        end
        ax = math.clamp(ax, gp.X + 4, gp.X + gs.X - menuW - 4)

        local initScrollY = (firstSelIdx and firstSelIdx > 4) and ((firstSelIdx - 3) * 30) or 0
        DropdownScroll.CanvasPosition = Vector2.new(0, initScrollY)
        local openUp = ay < anchorBtn.AbsolutePosition.Y
        local fx, fy = math.floor(ax - gp.X), math.floor(ay - gp.Y)
        local anchorBottomY = fy + math.floor(menuH)
        DropdownPanel.Size = UDim2.fromOffset(math.floor(menuW), 0)
        DropdownPanel.Position = UDim2.fromOffset(fx, openUp and anchorBottomY or fy)
        DropdownBackdrop.Visible, DropdownPanel.Visible = true, true
        tween(DropdownPanel, { Size = UDim2.fromOffset(math.floor(menuW), math.floor(menuH)), Position = UDim2.fromOffset(fx, fy) }, 0.12)

        if showSearch then
            activeDropdownFilter = function(rawQ)
                local q = string.lower(trimStr(rawQ))
                local shown = 0
                focusIdx = 0
                for _, e in ipairs(entries) do
                    local m = (q == "" or e.key:find(q, 1, true) ~= nil)
                    e.btn.Visible = m
                    if m then shown += 1 end
                end
                DropdownEmpty.Visible = (shown == 0)
                DropdownScroll.CanvasPosition = Vector2.zero
                local nh = math.min(math.max(1, shown) * 28 + math.max(0, shown - 1) * 2 + 10 + topOff, 244)
                local targetProps = { Size = UDim2.fromOffset(math.floor(menuW), math.floor(nh)) }
                if openUp then targetProps.Position = UDim2.fromOffset(fx, anchorBottomY - math.floor(nh)) end
                tween(DropdownPanel, targetProps, 0.1)
            end
        end
    end

    -- Toast notification stack (dedup + optional action button)
    local ToastStack = make("Frame", {
        Name = "ToastStack", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.new(0, 290, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 40,
    }, ScreenGui)
    make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right }, ToastStack)

    local toastSeq, activeToasts, recentToasts = 0, {}, {}
    onThemeChange(function()
        for _, tc in ipairs(activeToasts) do
            if tc and tc.Parent then tween(tc, { BackgroundColor3 = THEME.GroupBg }, 0.2) end
        end
    end)

    local function toastColor(kind)
        if kind == "success" then return THEME.ToggleOn end
        if kind == "warning" then return THEME.WarningText end
        if kind == "danger" or kind == "error" then return THEME.DangerText end
        return THEME.AccentBorder
    end

    notify = function(title, message, kind, duration, nOpts)
        if isTornDown or not ScreenGui.Parent then return end
        local tStr, mStr = tostring(title or "Notice"), tostring(message or "")
        local dedupKey = tStr .. "\0" .. mStr
        local now = tick()
        if (now - (recentToasts[dedupKey] or 0)) < 1.0 then return end
        for k, ts in pairs(recentToasts) do if (now - ts) > 5.0 then recentToasts[k] = nil end end
        recentToasts[dedupKey] = now

        toastSeq += 1
        local dur = duration or 3.5
        local accent = toastColor(kind)
        while #activeToasts >= 4 do
            local oldest = table.remove(activeToasts, 1)
            if oldest and oldest.Parent then oldest:Destroy() end
        end

        local card = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = THEME.GroupBg, BackgroundTransparency = 1, BorderSizePixel = 0,
            Text = "", AutoButtonColor = false, ClipsDescendants = true, LayoutOrder = toastSeq, ZIndex = 41,
        }, ToastStack)
        addCorner(card, RADIUS.lg)
        local stroke = addStroke(card, THEME.Border, 1, 1)
        local strip = make("Frame", { Size = UDim2.new(0, 3, 1, -16), Position = UDim2.fromOffset(0, 8), BackgroundColor3 = accent, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 42 }, card)
        addCorner(strip, RADIUS.pill)
        local body = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 42 }, card)
        addPad(body, 9, 12, 11, 14)
        make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, body)

        local hdr = make("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 43 }, body)
        local tDot = make("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.new(0, 0, 0.5, -3), BackgroundColor3 = accent, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 43 }, hdr)
        addCorner(tDot, RADIUS.pill)
        local tLbl = make("TextLabel", { Size = UDim2.new(1, -14, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = tStr, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextPrimary, TextTransparency = 1, Font = Enum.Font.BuilderSansBold, TextSize = FONT.sub, ZIndex = 43 }, hdr)
        local mLbl = (mStr ~= "") and make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = mStr, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = THEME.TextSecondary, TextTransparency = 1, Font = Enum.Font.BuilderSans, TextSize = FONT.body, LayoutOrder = 2, ZIndex = 43 }, body) or nil

        local actionBtn = nil
        if nOpts and nOpts.actionText and type(nOpts.onAction) == "function" then
            local aRow = make("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = 3, ZIndex = 43 }, body)
            actionBtn = make("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), Position = UDim2.fromOffset(0, 2),
                BackgroundColor3 = THEME.PillBg, BackgroundTransparency = 1, Text = tostring(nOpts.actionText),
                TextColor3 = accent, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption, AutoButtonColor = false, ZIndex = 44,
            }, aRow)
            addCorner(actionBtn, RADIUS.sm); addPad(actionBtn, 0, 8, 0, 8)
            addStroke(actionBtn, THEME.BorderSoft, 1, 0.9)
        end

        local bar = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = accent, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 43 }, card)
        table.insert(activeToasts, card)

        tween(card, { BackgroundTransparency = 0.08 }, 0.18)
        tween(stroke, { Transparency = THEME.BorderAlpha }, 0.18)
        tween(strip, { BackgroundTransparency = 0 }, 0.18)
        tween(tDot, { BackgroundTransparency = 0 }, 0.18)
        tween(tLbl, { TextTransparency = 0 }, 0.18)
        if mLbl then tween(mLbl, { TextTransparency = 0 }, 0.18) end
        if actionBtn then tween(actionBtn, { BackgroundTransparency = 0.1 }, 0.18) end
        TweenService:Create(bar, TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { Size = UDim2.new(0, 0, 0, 2) }):Play()

        local dismissed = false
        local function dismiss()
            if dismissed or isTornDown or not card.Parent then return end
            dismissed = true
            tween(card, { BackgroundTransparency = 1 }, 0.18)
            tween(stroke, { Transparency = 1 }, 0.18)
            tween(strip, { BackgroundTransparency = 1 }, 0.18)
            tween(tDot, { BackgroundTransparency = 1 }, 0.18)
            tween(tLbl, { TextTransparency = 1 }, 0.18)
            tween(bar, { BackgroundTransparency = 1 }, 0.18)
            if mLbl then tween(mLbl, { TextTransparency = 1 }, 0.18) end
            if actionBtn then tween(actionBtn, { BackgroundTransparency = 1, TextTransparency = 1 }, 0.18) end
            task.delay(0.2, function()
                local idx = table.find(activeToasts, card)
                if idx then table.remove(activeToasts, idx) end
                if card.Parent then card:Destroy() end
            end)
        end
        if actionBtn then
            actionBtn.Activated:Connect(function()
                safeCall("toast:" .. tostring(nOpts.actionText), nOpts.onAction)
                dismiss()
            end)
        end
        card.Activated:Connect(dismiss)
        task.delay(dur, dismiss)
    end

    -- Floating draggable reopen pill
    local initFloatPos = UDim2.new(0, 18, 1, -54)
    if cfg.SaveWindow and type(savedFloatPos) == "table" and type(savedFloatPos.x) == "number" and type(savedFloatPos.y) == "number" then
        initFloatPos = UDim2.fromOffset(
            math.floor(math.clamp(savedFloatPos.x, 6, math.max(6, initVP.X - 100))),
            math.floor(math.clamp(savedFloatPos.y, 6, math.max(6, initVP.Y - 40)))
        )
    end
    local FloatBtn = make("TextButton", {
        Name = "FloatingToggle", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 34),
        Position = initFloatPos, BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = 0.12,
        Text = "", AutoButtonColor = false, Visible = false, ZIndex = 35,
    }, ScreenGui)
    addCorner(FloatBtn, RADIUS.pill); addStroke(FloatBtn, THEME.Border, 1, THEME.BorderAlpha); addPad(FloatBtn, 0, 12, 0, 10)
    make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, FloatBtn)
    addCorner(make("Frame", { Size = UDim2.fromOffset(7, 7), BackgroundColor3 = THEME.TextSecondary, BorderSizePixel = 0, LayoutOrder = 1, ZIndex = 36 }, FloatBtn), RADIUS.pill)
    make("TextLabel", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), BackgroundTransparency = 1, Text = cfg.Title, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.body, LayoutOrder = 2, ZIndex = 36 }, FloatBtn)
    bindSurface(FloatBtn, "BackgroundColor3", "ShellBg")
    FloatBtn.MouseEnter:Connect(function() tween(FloatBtn, { BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 0.05 }, 0.1) end)
    FloatBtn.MouseLeave:Connect(function() tween(FloatBtn, { BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = 0.12 }, 0.12) end)

    local activeKeybindCancel, keybindListeners = nil, {}
    rootScale.Scale = uiScale
    local function setVisible(show)
        closeDropdown(); closeColorPicker(); hideTooltip()
        if activeKeybindCancel then activeKeybindCancel() end
        cancelScaleTween()
        if show then
            FloatBtn.Visible = false
            rootScale.Scale = uiScale * 0.95
            Root.Visible = true
            activeScaleTween = tween(rootScale, { Scale = uiScale }, 0.16)
        else
            Root.Visible = false
            rootScale.Scale = uiScale
            if cfg.FloatingToggle and not isTornDown then FloatBtn.Visible = true end
        end
    end

    -- Forward-declare maximize state so viewport resize can re-size maximized windows
    local winMaximized = false
    local function computeMaximizedSize(scale)
        local vp = getViewport()
        local sc = math.max(0.1, scale or uiScale)
        local maxW = math.max(100, math.floor((vp.X - 16) / sc))
        local maxH = math.max(100, math.floor((vp.Y - 16) / sc))
        local w = math.floor(math.clamp((vp.X * 0.88) / sc, math.min(cfg.MinWidth, maxW), math.min(1400 / sc, maxW)))
        local h = math.floor(math.clamp((vp.Y * 0.88) / sc, math.min(cfg.MinHeight, maxH), math.min(900 / sc, maxH)))
        return w, h
    end

    -- Viewport-change listener (re-clamps or re-sizes maximized window & pill when resizing/rotating)
    local function clampToViewport()
        local vp = getViewport()
        if vp.X <= 0 or vp.Y <= 0 then return end
        if winMaximized then
            local w, h = computeMaximizedSize(uiScale)
            Root.Size = UDim2.fromOffset(w, h)
            Root.Position = UDim2.fromScale(0.5, 0.5)
        else
            local cx, cy = getRootCenterPx()
            local nx, ny = clampCenter(cx, cy, Root.Size.X.Offset, Root.Size.Y.Offset, uiScale, vp)
            Root.Position = UDim2.fromOffset(nx, ny)
        end
        local rel = FloatBtn.AbsolutePosition - ScreenGui.AbsolutePosition
        if savedFloatPos then
            FloatBtn.Position = UDim2.fromOffset(
                math.clamp(math.floor(rel.X + 0.5), 6, math.max(6, vp.X - FloatBtn.AbsoluteSize.X - 6)),
                math.clamp(math.floor(rel.Y + 0.5), 6, math.max(6, vp.Y - FloatBtn.AbsoluteSize.Y - 6))
            )
        end
    end
    local vpConn = nil
    local function hookViewport()
        if vpConn then vpConn:Disconnect(); vpConn = nil end
        local c = workspace.CurrentCamera
        if c then vpConn = track(c:GetPropertyChangedSignal("ViewportSize"):Connect(clampToViewport)) end
    end
    hookViewport()
    track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hookViewport))

    do
        local fDrag, fTouch, fStart, fOrig, fMoved = false, false, nil, nil, false
        FloatBtn.InputBegan:Connect(function(inp)
            local m, t = inp.UserInputType == Enum.UserInputType.MouseButton1, inp.UserInputType == Enum.UserInputType.Touch
            if not (m or t) then return end
            fDrag, fTouch, fMoved = true, t, false
            fStart = m and UserInputService:GetMouseLocation() or inp.Position
            fOrig = FloatBtn.AbsolutePosition - ScreenGui.AbsolutePosition
        end)
        track(UserInputService.InputChanged:Connect(function(inp)
            if not fDrag then return end
            local mm = (not fTouch) and inp.UserInputType == Enum.UserInputType.MouseMovement
            local tm = fTouch and inp.UserInputType == Enum.UserInputType.Touch
            if not (mm or tm) then return end
            local delta = (mm and UserInputService:GetMouseLocation() or inp.Position) - fStart
            if delta.Magnitude >= 6 then fMoved = true end
            if fMoved then
                local vp = ScreenGui.AbsoluteSize
                FloatBtn.Position = UDim2.fromOffset(
                    math.clamp(fOrig.X + math.floor(delta.X + 0.5), 6, math.max(6, vp.X - FloatBtn.AbsoluteSize.X - 6)),
                    math.clamp(fOrig.Y + math.floor(delta.Y + 0.5), 6, math.max(6, vp.Y - FloatBtn.AbsoluteSize.Y - 6))
                )
            end
        end))
        track(UserInputService.InputEnded:Connect(function(inp)
            if not fDrag then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                fDrag = false
                if not fMoved then
                    setVisible(true)
                elseif cfg.SaveWindow then
                    local rel = FloatBtn.AbsolutePosition - ScreenGui.AbsolutePosition
                    savedFloatPos = { x = math.floor(rel.X + 0.5), y = math.floor(rel.Y + 0.5) }
                    writeMeta()
                end
            end
        end))
    end

    -- Header bar
    local Header = make("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true }, Window)
    make("TextLabel", { Size = UDim2.fromOffset(28, 32), Position = UDim2.new(0, 14, 0.5, -16), BackgroundTransparency = 1, Text = cfg.Glyph, TextColor3 = THEME.TextSecondary, Font = Enum.Font.Merriweather, TextSize = 20 }, Header)
    local TitleRow = make("Frame", { Size = UDim2.new(1, -170, 0, 18), Position = UDim2.fromOffset(48, 10), BackgroundTransparency = 1 }, Header)
    make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, TitleRow)
    local TitleLbl = make("TextLabel", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1, Text = cfg.Title, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = 14, LayoutOrder = 1 }, TitleRow)
    local VersionBadge = make("TextLabel", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), BackgroundColor3 = THEME.GroupBg, BackgroundTransparency = 0.15, Text = cfg.Version, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansMedium, TextSize = 11, LayoutOrder = 2 }, TitleRow)
    addCorner(VersionBadge, 6); addStroke(VersionBadge, THEME.BorderSoft, 1); addPad(VersionBadge, 0, 8, 0, 8)
    bindSurface(VersionBadge, "BackgroundColor3", "GroupBg")
    local SubLbl = make("TextLabel", { Size = UDim2.new(1, -170, 0, 14), Position = UDim2.fromOffset(48, 29), BackgroundTransparency = 1, Text = formatSubtitle(), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSans, TextSize = 11 }, Header)

    local closeArmed = false
    local function refreshSubtitle()
        SubLbl.Text = closeArmed and formatSubtitle("Click again to close") or formatSubtitle()
    end

    -- Drag, resize & maximize
    local restoreSize, restorePos = nil, nil
    local draggingWin, resizingWin, dragStart, dragOrigPos, dragOrigSize, dragConn, dragTouch = false, false, nil, nil, nil, nil, false

    local function persistWindowState()
        if not cfg.SaveWindow or winMaximized or isTornDown then return end
        local cx, cy = getRootCenterPx()
        writeMeta({ x = math.floor(cx + 0.5), y = math.floor(cy + 0.5), w = Root.Size.X.Offset, h = Root.Size.Y.Offset, anchor = "center" })
    end
    local function stopMotion(shouldSave)
        local wasMoving = draggingWin or resizingWin
        draggingWin, resizingWin = false, false
        if dragConn then dragConn:Disconnect(); dragConn = nil end
        if shouldSave and wasMoving then persistWindowState() end
    end
    local function placeWindowAt(delta)
        local nx, ny = clampCenter(dragOrigPos.X + delta.X, dragOrigPos.Y + delta.Y, Root.Size.X.Offset, Root.Size.Y.Offset, uiScale)
        Root.Position = UDim2.fromOffset(nx, ny)
    end
    local function resizeWindowAt(delta)
        local vp = getViewport()
        local sc = math.max(0.1, uiScale)
        local origLeft = dragOrigPos.X - (dragOrigSize.X.Offset * sc) / 2
        local origTop = dragOrigPos.Y - (dragOrigSize.Y.Offset * sc) / 2
        local maxW = math.max(cfg.MinWidth, math.floor((vp.X - origLeft - 8) / sc))
        local maxH = math.max(cfg.MinHeight, math.floor((vp.Y - origTop - 8) / sc))
        local nw = math.clamp(math.floor(dragOrigSize.X.Offset + (delta.X / sc) + 0.5), cfg.MinWidth, maxW)
        local nh = math.clamp(math.floor(dragOrigSize.Y.Offset + (delta.Y / sc) + 0.5), cfg.MinHeight, maxH)
        local ncx = math.floor(origLeft + (nw * sc) / 2 + 0.5)
        local ncy = math.floor(origTop + (nh * sc) / 2 + 0.5)
        Root.Size = UDim2.fromOffset(nw, nh)
        Root.Position = UDim2.fromOffset(ncx, ncy)
    end

    local function makeHeaderBtn(name, xOff)
        local b = make("TextButton", { Name = name, Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, xOff, 0.5, -15), BackgroundColor3 = THEME.PillBg, BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, Header)
        addCorner(b, 7)
        bindSurface(b, "BackgroundColor3", "PillBg")
        return b
    end

    local MinBtn = makeHeaderBtn("MinBtn", -108)
    local minLine = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(11, 1), BackgroundColor3 = THEME.TextSecondary, BorderSizePixel = 0 }, MinBtn)
    MinBtn.MouseEnter:Connect(function() tween(MinBtn, { BackgroundTransparency = 0.25 }); tween(minLine, { BackgroundColor3 = THEME.TextPrimary }) end)
    MinBtn.MouseLeave:Connect(function() tween(MinBtn, { BackgroundTransparency = 1 }); tween(minLine, { BackgroundColor3 = THEME.TextSecondary }) end)
    MinBtn.Activated:Connect(function() setVisible(false) end)

    local MaxBtn = makeHeaderBtn("MaxBtn", -74)
    local maxBox = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 }, MaxBtn)
    local maxStroke = addStroke(maxBox, THEME.TextSecondary, 1, 0)
    MaxBtn.MouseEnter:Connect(function() tween(MaxBtn, { BackgroundTransparency = 0.25 }); tween(maxStroke, { Color = THEME.TextPrimary }) end)
    MaxBtn.MouseLeave:Connect(function() tween(MaxBtn, { BackgroundTransparency = 1 }); tween(maxStroke, { Color = THEME.TextSecondary }) end)

    local function toggleMaximize()
        closeDropdown(); closeColorPicker(); stopMotion(false); cancelWindowTweens()
        local vp = getViewport()
        if not winMaximized then
            local cx, cy = getRootCenterPx()
            restoreSize, restorePos, winMaximized = Root.Size, Vector2.new(cx, cy), true
            local w, h = computeMaximizedSize(uiScale)
            activeRootTween = tween(Root, { Size = UDim2.fromOffset(w, h), Position = UDim2.fromScale(0.5, 0.5) }, 0.22)
            maxBox.Size = UDim2.fromOffset(9, 9)
        else
            winMaximized = false
            local sc = math.max(0.1, uiScale)
            local maxW = math.max(cfg.MinWidth, math.floor((vp.X - 24) / sc))
            local maxH = math.max(cfg.MinHeight, math.floor((vp.Y - 24) / sc))
            local tw = math.floor(math.clamp(restoreSize and restoreSize.X.Offset or defaultW, math.min(cfg.MinWidth, maxW), maxW))
            local th = math.floor(math.clamp(restoreSize and restoreSize.Y.Offset or defaultH, math.min(cfg.MinHeight, maxH), maxH))
            local rx, ry
            if restorePos then
                rx, ry = clampCenter(restorePos.X, restorePos.Y, tw, th, sc, vp)
            else
                rx, ry = math.floor(vp.X / 2 + 0.5), math.floor(vp.Y / 2 + 0.5)
            end
            activeRootTween = tween(Root, { Size = UDim2.fromOffset(tw, th), Position = UDim2.fromOffset(rx, ry) }, 0.22)
            maxBox.Size = UDim2.fromOffset(10, 10)
        end
    end
    MaxBtn.Activated:Connect(toggleMaximize)

    local CloseBtn = makeHeaderBtn("CloseBtn", -40)
    CloseBtn.Text, CloseBtn.TextColor3, CloseBtn.Font, CloseBtn.TextSize = "X", THEME.TextSecondary, Enum.Font.BuilderSansMedium, 15
    CloseBtn.MouseEnter:Connect(function() tween(CloseBtn, { BackgroundTransparency = 0.25, TextColor3 = THEME.DangerText }) end)
    CloseBtn.MouseLeave:Connect(function()
        if closeArmed then return end
        tween(CloseBtn, { BackgroundTransparency = 1, TextColor3 = THEME.TextSecondary })
    end)
    makeArmable(CloseBtn, "X", "?", function()
        persistWindowState()
        if teardownAll then teardownAll() end
        if ScreenGui.Parent then ScreenGui:Destroy() end
    end, function(armed)
        closeArmed = armed
        refreshSubtitle()
        if armed then
            tween(CloseBtn, { BackgroundTransparency = 0.1, BackgroundColor3 = THEME.Danger, TextColor3 = THEME.TextPrimary }, 0.12)
        else
            tween(CloseBtn, { BackgroundTransparency = 1, BackgroundColor3 = THEME.PillBg, TextColor3 = THEME.TextSecondary }, 0.15)
        end
    end)

    do
        local lastClick = 0
        Header.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                local now = tick()
                if now - lastClick < 0.3 then lastClick = 0; toggleMaximize(); return end
                lastClick = now
                if winMaximized then return end
                closeDropdown(); closeColorPicker(); stopMotion(false); cancelWindowTweens()
                local cx, cy = getRootCenterPx()
                draggingWin, dragTouch, dragStart, dragOrigPos = true, false, UserInputService:GetMouseLocation(), Vector2.new(cx, cy)
                dragConn = RunService.RenderStepped:Connect(function()
                    if draggingWin then placeWindowAt(UserInputService:GetMouseLocation() - dragStart) end
                end)
            elseif inp.UserInputType == Enum.UserInputType.Touch then
                if winMaximized then return end
                closeDropdown(); closeColorPicker(); stopMotion(false); cancelWindowTweens()
                local cx, cy = getRootCenterPx()
                draggingWin, dragTouch, dragStart, dragOrigPos = true, true, inp.Position, Vector2.new(cx, cy)
            end
        end)
    end

    -- Bottom-right resize grip
    local ResizeGrip = make("TextButton", { Name = "ResizeGrip", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 10 }, Window)
    local gripLines = {}
    for _, ln in ipairs({ { 10, 5 }, { 6, 3 } }) do
        table.insert(gripLines, make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -ln[2], 1, -ln[2]), Size = UDim2.fromOffset(ln[1], 1), Rotation = -45, BackgroundColor3 = THEME.TextMuted, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 11 }, ResizeGrip))
    end
    ResizeGrip.MouseEnter:Connect(function() for _, g in ipairs(gripLines) do tween(g, { BackgroundColor3 = THEME.TextPrimary, BackgroundTransparency = 0.1 }, 0.1) end end)
    ResizeGrip.MouseLeave:Connect(function() for _, g in ipairs(gripLines) do tween(g, { BackgroundColor3 = THEME.TextMuted, BackgroundTransparency = 0.55 }, 0.12) end end)
    ResizeGrip.InputBegan:Connect(function(inp)
        local m, t = inp.UserInputType == Enum.UserInputType.MouseButton1, inp.UserInputType == Enum.UserInputType.Touch
        if not (m or t) then return end
        closeDropdown(); closeColorPicker(); stopMotion(false); cancelWindowTweens()
        if winMaximized then winMaximized = false; maxBox.Size = UDim2.fromOffset(10, 10) end
        local cx, cy = getRootCenterPx()
        resizingWin, dragTouch = true, t
        dragOrigPos, dragOrigSize = Vector2.new(cx, cy), Root.Size
        dragStart = m and UserInputService:GetMouseLocation() or inp.Position
        if m then
            dragConn = RunService.RenderStepped:Connect(function()
                if resizingWin then resizeWindowAt(UserInputService:GetMouseLocation() - dragStart) end
            end)
        end
    end)

    track(UserInputService.InputChanged:Connect(function(inp)
        if dragTouch and inp.UserInputType == Enum.UserInputType.Touch then
            if draggingWin then placeWindowAt(inp.Position - dragStart)
            elseif resizingWin then resizeWindowAt(inp.Position - dragStart) end
        end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        if (draggingWin or resizingWin) and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            stopMotion(true)
        end
    end))

    -- Sidebar & ContentArea
    local Sidebar = make("Frame", { Size = UDim2.new(0, 154, 1, -52), Position = UDim2.fromOffset(0, 52), BackgroundTransparency = 1 }, Window)
    local SideList = make("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -48), BackgroundTransparency = 1, BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 2, ScrollBarImageColor3 = THEME.ScrollBar, ScrollBarImageTransparency = 0.45 }, Sidebar)
    addPad(SideList, 6, 10, 8, 12)
    make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, SideList)
    bindSurface(SideList, "ScrollBarImageColor3", "ScrollBar", nil, 0)

    local SideFooter = make("TextLabel", { Size = UDim2.new(1, -22, 0, 28), Position = UDim2.new(0, 12, 1, -38), BackgroundColor3 = THEME.GroupBg, BackgroundTransparency = 0.35, Text = cfg.Status, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption, TextTruncate = Enum.TextTruncate.AtEnd }, Sidebar)
    addCorner(SideFooter, RADIUS.md); addStroke(SideFooter, THEME.BorderSoft, 1)
    bindSurface(SideFooter, "BackgroundColor3", "GroupBg")

    local ContentArea = make("Frame", { Size = UDim2.new(1, -164, 1, -60), Position = UDim2.fromOffset(156, 52), BackgroundColor3 = THEME.PanelBg, BackgroundTransparency = 0.03, BorderSizePixel = 0, ClipsDescendants = true }, Window)
    addCorner(ContentArea, RADIUS.lg); addStroke(ContentArea, THEME.BorderSoft, 1)
    bindSurface(ContentArea, "BackgroundColor3", "PanelBg")

    -- Shared button builders (defined before header search empty-state button)
    local function makePillButton(parent, size, pos, text, style, callback)
        local kind = style or "default"
        local function pal(k)
            if k == "accent" then return THEME.Accent, THEME.TextPrimary, THEME.AccentBorder, 0
            elseif k == "success" then return THEME.SuccessTintBg, THEME.SuccessText, THEME.SuccessTintBorder, 0
            elseif k == "warning" then return THEME.WarningTintBg, THEME.WarningText, THEME.WarningTintBorder, 0
            elseif k == "danger" then return THEME.DangerTintBg, THEME.DangerText, THEME.DangerTintBorder, 0 end
            return THEME.PillBg, THEME.TextPrimary, THEME.BorderSoft, THEME.BorderSoftAlpha
        end
        local bg, tc, sc, stTr = pal(kind)
        local b = make("TextButton", { Size = size, Position = pos, BackgroundColor3 = bg, Text = text, TextColor3 = tc, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.BuilderSansMedium, TextSize = 12, AutoButtonColor = false, ZIndex = 2 }, parent)
        addCorner(b, 7)
        local st = addStroke(b, sc, 1, stTr)
        local function setStyle(nk)
            kind = nk or "default"
            local nbg, ntc, nsc, nst = pal(kind)
            tween(b, { BackgroundColor3 = nbg, TextColor3 = ntc }, 0.12)
            tween(st, { Color = nsc, Transparency = nst }, 0.12)
        end
        onThemeChange(function()
            local nbg, ntc, nsc, nst = pal(kind)
            tween(b, { BackgroundColor3 = nbg, TextColor3 = ntc }, 0.2)
            tween(st, { Color = nsc, Transparency = nst }, 0.2)
        end)
        b.MouseEnter:Connect(function() tween(b, { BackgroundColor3 = (select(1, pal(kind))):Lerp(Color3.new(1, 1, 1), 0.08) }, 0.1) end)
        b.MouseLeave:Connect(function() tween(b, { BackgroundColor3 = (select(1, pal(kind))) }, 0.1) end)
        if callback then b.Activated:Connect(function() safeCall(text, callback) end) end
        return b, st, setStyle
    end

    local function makeDropdownPill(parent, size, pos, text, callback)
        local b = makePillButton(parent, size, pos, text, "default", callback)
        b.TextXAlignment = Enum.TextXAlignment.Left
        addPad(b, 0, 22, 0, 10)
        makeChevron(b, UDim2.fromOffset(12, 10), UDim2.new(1, 4, 0, 5), 0, THEME.TextSecondary, 10).ZIndex = 3
        makeChevron(b, UDim2.fromOffset(12, 10), UDim2.new(1, 4, 0, 13), 180, THEME.TextSecondary, 10).ZIndex = 3
        return b
    end

    -- Universal header search bar & cross-tab jump results overlay
    local searchTopPad, searchQuery, SearchBox, SearchBar = 0, "", nil, nil
    local SearchResultsPage, resultsSummaryLbl, resultsCard, resultsEmpty = nil, nil, nil, nil
    local tabs, activeTab, allSearchItems = {}, nil, {}
    local selectTab -- forward-declared for search result jumps

    local function updateHeaderLayout()
        if not SearchBar then return end
        local hw = Header.AbsoluteSize.X / math.max(0.1, uiScale)
        if hw <= 0 then return end
        local sw = math.clamp(math.floor(hw * 0.32), 150, 300)
        local leftAvail = math.max(96, math.floor(hw - 124 - sw - 64))
        TitleRow.Size = UDim2.fromOffset(leftAvail, 18)
        SubLbl.Size = UDim2.fromOffset(leftAvail, 14)
        local titleMax = math.max(50, leftAvail - VersionBadge.AbsoluteSize.X / math.max(0.1, uiScale) - 10)
        TitleLbl.Size = UDim2.new(0, 0, 1, 0)
        local tc = TitleLbl:FindFirstChildOfClass("UISizeConstraint")
        if tc then tc.MaxSize = Vector2.new(titleMax, 18) end
    end

    local function highlightRow(obj, page)
        if not obj or not obj.Parent or not ContentArea.Parent then return end
        local sc = math.max(0.1, uiScale)
        local rel = (obj.AbsolutePosition - ContentArea.AbsolutePosition) / sc
        local sz = obj.AbsoluteSize / sc
        local flash = make("Frame", {
            Size = UDim2.fromOffset(math.max(10, math.floor(sz.X - 8)), math.max(10, math.floor(sz.Y - 2))),
            Position = UDim2.fromOffset(math.floor(rel.X + 4), math.floor(rel.Y + 1)),
            BackgroundColor3 = THEME.Accent, BackgroundTransparency = 0.80,
            BorderSizePixel = 0, ZIndex = 18, Active = false,
        }, ContentArea)
        addCorner(flash, RADIUS.md)
        local fst = addStroke(flash, THEME.AccentBorder, 1, 0.25)
        task.delay(0.35, function()
            if flash.Parent then
                tween(flash, { BackgroundTransparency = 1 }, 0.6)
                tween(fst, { Transparency = 1 }, 0.6)
                task.delay(0.65, function() if flash.Parent then flash:Destroy() end end)
            end
        end)
    end

    local function jumpToSearchItem(item)
        if not item then return end
        closeDropdown(); closeColorPicker(); hideTooltip()
        if SearchBox then SearchBox.Text = ""; SearchBox:ReleaseFocus() end
        if item.tab then selectTab(item.tab) end
        if item.expand then pcall(item.expand) end
        if item.obj and item.page then
            task.spawn(function()
                RunService.RenderStepped:Wait()
                RunService.RenderStepped:Wait()
                if isTornDown or not item.obj.Parent or not item.page.Parent then return end
                local page = item.page
                local sc = math.max(0.1, uiScale)
                local relY = (item.obj.AbsolutePosition.Y - page.AbsolutePosition.Y) / sc
                local viewH = page.AbsoluteSize.Y / sc
                local rowH = item.obj.AbsoluteSize.Y / sc
                local canvasH = page.AbsoluteCanvasSize.Y / sc
                local targetY = math.floor(math.clamp(page.CanvasPosition.Y + relY - math.max(12, (viewH - rowH) / 2), 0, math.max(0, canvasH - viewH)) + 0.5)
                page.CanvasPosition = Vector2.new(0, targetY)
                RunService.RenderStepped:Wait()
                if isTornDown or not item.obj.Parent then return end
                highlightRow(item.obj, page)
            end)
        end
    end

    local function clearSearchResults()
        if not resultsCard then return end
        for _, ch in ipairs(resultsCard:GetChildren()) do
            if ch:IsA("TextButton") or ch:IsA("Frame") then ch:Destroy() end
        end
    end

    local function applySearchFilter()
        local raw = trimStr(searchQuery)
        local q = string.lower(raw)
        if not SearchResultsPage then return end
        if q == "" then
            SearchResultsPage.Visible = false
            for _, t in ipairs(tabs) do
                t.page.Visible = (t == activeTab)
                t.label.TextColor3 = (t == activeTab) and THEME.TextPrimary or THEME.TextSecondary
            end
            return
        end

        closeDropdown(); closeColorPicker(); hideTooltip()
        local terms = {}
        for tok in string.gmatch(q, "%S+") do table.insert(terms, tok) end

        local matches, tabHits = {}, {}
        for _, item in ipairs(allSearchItems) do
            local ok = true
            for _, tok in ipairs(terms) do
                if not item.searchText:find(tok, 1, true) then ok = false; break end
            end
            if ok then
                local score = 3
                if item.titleKey == q then score = 0
                elseif item.titleKey:sub(1, #q) == q then score = 1
                elseif item.titleKey:find(q, 1, true) then score = 2 end
                table.insert(matches, { item = item, score = score })
                if item.tab then tabHits[item.tab] = true end
            end
        end
        table.sort(matches, function(a, b)
            if a.score ~= b.score then return a.score < b.score end
            if a.item.tabName ~= b.item.tabName then return a.item.tabName < b.item.tabName end
            return a.item.titleKey < b.item.titleKey
        end)

        for _, t in ipairs(tabs) do
            t.page.Visible = false
            if t ~= activeTab then
                t.label.TextColor3 = tabHits[t] and THEME.TextSecondary or THEME.TextMuted
            end
        end

        clearSearchResults()
        local tabCount = 0
        for _ in pairs(tabHits) do tabCount += 1 end
        local total = #matches
        SearchResultsPage.CanvasPosition = Vector2.zero
        SearchResultsPage.Visible = true
        if total == 0 then
            resultsSummaryLbl.Visible = false
            resultsCard.Visible = false
            resultsEmpty.Visible = true
            return
        end

        resultsEmpty.Visible = false
        resultsSummaryLbl.Visible = true
        resultsCard.Visible = true
        resultsSummaryLbl.Text = string.format("%d %s across %d %s", total, total == 1 and "match" or "matches", tabCount, tabCount == 1 and "tab" or "tabs")

        local cap = math.min(total, 40)
        for i = 1, cap do
            local it = matches[i].item
            if i > 1 then
                local divWrap = make("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 1, LayoutOrder = i * 2 - 1, ZIndex = 13 }, resultsCard)
                local div = make("Frame", { Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 0), BackgroundColor3 = THEME.Divider, BackgroundTransparency = THEME.DividerAlpha, BorderSizePixel = 0, ZIndex = 13 }, divWrap)
                bindSurface(div, "BackgroundColor3", "Divider", "DividerAlpha")
            end
            local hasDesc = (it.desc and it.desc ~= "")
            local rowBtn = make("TextButton", {
                Size = UDim2.new(1, 0, 0, hasDesc and 50 or 38), BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 1,
                Text = "", AutoButtonColor = false, LayoutOrder = i * 2, ZIndex = 13,
            }, resultsCard)
            addCorner(rowBtn, RADIUS.md)
            rowBtn.MouseEnter:Connect(function() tween(rowBtn, { BackgroundTransparency = 0.45 }, 0.08) end)
            rowBtn.MouseLeave:Connect(function() tween(rowBtn, { BackgroundTransparency = 1 }, 0.1) end)
            rowBtn.Activated:Connect(function() jumpToSearchItem(it) end)

            local locText = (it.groupName and it.groupName ~= "") and (it.tabName .. "  •  " .. it.groupName) or it.tabName
            local locBadge = make("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22),
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
                BackgroundColor3 = THEME.PillBg, BackgroundTransparency = 0.2,
                Text = locText, TextColor3 = THEME.TextMuted, TextTruncate = Enum.TextTruncate.AtEnd,
                Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption, ZIndex = 14,
            }, rowBtn)
            addCorner(locBadge, RADIUS.pill); addStroke(locBadge, THEME.BorderSoft, 1); addPad(locBadge, 0, 9, 0, 9)
            make("UISizeConstraint", { MaxSize = Vector2.new(180, 22) }, locBadge)

            local leftCol = make("Frame", { Size = UDim2.new(1, -208, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1, ZIndex = 14 }, rowBtn)
            local function syncLeftW()
                if locBadge.Parent and leftCol.Parent then
                    local bw = locBadge.AbsoluteSize.X / math.max(0.1, uiScale)
                    if bw > 0 then leftCol.Size = UDim2.new(1, -(math.ceil(bw) + 32), 1, 0) end
                end
            end
            locBadge:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncLeftW)
            task.defer(syncLeftW)
            make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 1) }, leftCol)
            make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 17), BackgroundTransparency = 1,
                Text = it.title, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.sub, LayoutOrder = 1, ZIndex = 14,
            }, leftCol)
            if hasDesc then
                make("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1,
                    Text = it.desc, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = FONT.caption, LayoutOrder = 2, ZIndex = 14,
                }, leftCol)
            end
        end
        if total > cap then
            resultsSummaryLbl.Text = resultsSummaryLbl.Text .. string.format(" (showing top %d)", cap)
        end
    end

    if cfg.Search then
        make("UISizeConstraint", { MaxSize = Vector2.new(240, 18) }, TitleLbl)
        SearchBar = make("Frame", {
            Name = "HeaderSearch", AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -124, 0.5, 0), Size = UDim2.new(0.32, 0, 0, 28),
            BackgroundColor3 = THEME.InputBg, BackgroundTransparency = 0.08, BorderSizePixel = 0, ZIndex = 4,
        }, Header)
        make("UISizeConstraint", { MinSize = Vector2.new(150, 28), MaxSize = Vector2.new(300, 28) }, SearchBar)
        addCorner(SearchBar, 8)
        local sStroke = addStroke(SearchBar, THEME.BorderSoft, 1)
        bindSurface(SearchBar, "BackgroundColor3", "InputBg")

        -- Crisp vector magnifying-glass icon (works identically across all fonts/platforms)
        local icon = make("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 9, 0.5, -7), BackgroundTransparency = 1, ZIndex = 5 }, SearchBar)
        local lens = make("Frame", { Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, ZIndex = 5 }, icon)
        addCorner(lens, RADIUS.pill)
        local lensSt = addStroke(lens, THEME.TextMuted, 1.4, 0)
        local handle = make("Frame", { Size = UDim2.fromOffset(5, 1.5), Position = UDim2.fromOffset(8, 10), Rotation = 45, BackgroundColor3 = THEME.TextMuted, BorderSizePixel = 0, ZIndex = 5 }, icon)

        SearchBox = make("TextBox", {
            Size = UDim2.new(1, -54, 1, 0), Position = UDim2.fromOffset(28, 0), BackgroundTransparency = 1,
            Text = "", PlaceholderText = "Search all...", TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = THEME.TextPrimary, PlaceholderColor3 = THEME.TextMuted,
            Font = Enum.Font.BuilderSansMedium, TextSize = 12, ClearTextOnFocus = false, ZIndex = 5,
        }, SearchBar)
        local HintBadge = make("TextLabel", {
            Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -24, 0.5, -9),
            BackgroundColor3 = THEME.PillBg, BackgroundTransparency = 0.25,
            Text = "/", TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansMedium, TextSize = 11, ZIndex = 5,
        }, SearchBar)
        addCorner(HintBadge, 5); addStroke(HintBadge, THEME.BorderSoft, 1)
        bindSurface(HintBadge, "BackgroundColor3", "PillBg")
        local ClearSearch = make("TextButton", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -25, 0.5, -11), BackgroundTransparency = 1, Text = "X", TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansMedium, TextSize = 11, Visible = false, AutoButtonColor = false, ZIndex = 5 }, SearchBar)

        SearchBox.Focused:Connect(function()
            tween(sStroke, { Color = THEME.Accent, Transparency = 0 }, 0.12)
            tween(lensSt, { Color = THEME.Accent }, 0.12)
            tween(handle, { BackgroundColor3 = THEME.Accent }, 0.12)
            HintBadge.Visible = false
        end)
        SearchBox.FocusLost:Connect(function()
            tween(sStroke, { Color = THEME.BorderSoft, Transparency = THEME.BorderSoftAlpha }, 0.12)
            tween(lensSt, { Color = THEME.TextMuted }, 0.12)
            tween(handle, { BackgroundColor3 = THEME.TextMuted }, 0.12)
            HintBadge.Visible = (searchQuery == "")
        end)
        SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
            searchQuery = SearchBox.Text or ""
            ClearSearch.Visible = (searchQuery ~= "")
            HintBadge.Visible = (searchQuery == "" and not SearchBox:IsFocused())
            applySearchFilter()
        end)
        ClearSearch.MouseEnter:Connect(function() tween(ClearSearch, { TextColor3 = THEME.TextPrimary }, 0.1) end)
        ClearSearch.MouseLeave:Connect(function() tween(ClearSearch, { TextColor3 = THEME.TextMuted }, 0.1) end)
        ClearSearch.Activated:Connect(function() SearchBox.Text = ""; SearchBox:ReleaseFocus() end)

        -- Universal results overlay page inside ContentArea
        SearchResultsPage = make("ScrollingFrame", {
            Name = "SearchResults", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
            ScrollBarThickness = 4, ScrollBarImageColor3 = THEME.ScrollBar, ScrollBarImageTransparency = 0.45,
            Visible = false, ZIndex = 12,
        }, ContentArea)
        bindSurface(SearchResultsPage, "ScrollBarImageColor3", "ScrollBar", nil, 0)
        addPad(SearchResultsPage, 10, 12, 12, 12)
        make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, SearchResultsPage)

        resultsSummaryLbl = make("TextLabel", {
            Size = UDim2.new(1, -4, 0, 18), BackgroundTransparency = 1, Text = "",
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = THEME.TextMuted,
            Font = Enum.Font.BuilderSansBold, TextSize = FONT.caption, LayoutOrder = 1, Visible = false, ZIndex = 13,
        }, SearchResultsPage)
        resultsCard = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, LayoutOrder = 2, Visible = false, ZIndex = 13,
        }, SearchResultsPage)
        addCorner(resultsCard, 11); addStroke(resultsCard, THEME.BorderSoft, 1)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, resultsCard)
        bindSurface(resultsCard, "BackgroundColor3", "GroupBg")

        resultsEmpty = make("Frame", { Size = UDim2.new(1, 0, 0, 84), BackgroundTransparency = 1, Visible = false, LayoutOrder = 3, ZIndex = 13 }, SearchResultsPage)
        make("UIListLayout", { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, resultsEmpty)
        make("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = "No matching controls across any tab.", TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, LayoutOrder = 1, ZIndex = 13 }, resultsEmpty)
        local clrEmpty = makePillButton(resultsEmpty, UDim2.fromOffset(96, 26), UDim2.new(), "Clear search", "default", function()
            if SearchBox then SearchBox.Text = ""; SearchBox:ReleaseFocus() end
        end)
        clrEmpty.LayoutOrder, clrEmpty.ZIndex = 2, 13

        track(Header:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateHeaderLayout))
        track(VersionBadge:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateHeaderLayout))
        task.defer(updateHeaderLayout)
    end

    local function colorToHex(c)
        return string.format("#%02X%02X%02X", math.floor(math.clamp(c.R, 0, 1) * 255 + 0.5), math.floor(math.clamp(c.G, 0, 1) * 255 + 0.5), math.floor(math.clamp(c.B, 0, 1) * 255 + 0.5))
    end
    local function hexToColor(str)
        local h = tostring(str or ""):gsub("[#%s]+", "")
        if #h ~= 6 then return nil end
        local n = tonumber(h, 16)
        if not n then return nil end
        return Color3.fromRGB(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
    end

    -- Floating HSV color picker overlay
    local ColorBackdrop = make("TextButton", { Name = "ColorBackdrop", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 24, Visible = false }, ScreenGui)
    local ColorPanel = make("Frame", { Name = "ColorPanel", Size = UDim2.fromOffset(224, 186), BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, Visible = false, ZIndex = 25 }, ScreenGui)
    addCorner(ColorPanel, RADIUS.md); addStroke(ColorPanel, THEME.Border, 1, THEME.BorderAlpha); addPad(ColorPanel, 10, 10, 10, 10)
    bindSurface(ColorPanel, "BackgroundColor3", "GroupBg")

    local svBox = make("TextButton", { Size = UDim2.new(1, -24, 0, 126), BackgroundColor3 = Color3.fromHSV(0, 1, 1), Text = "", AutoButtonColor = false, ZIndex = 26 }, ColorPanel)
    addCorner(svBox, RADIUS.sm)
    local svWhite = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 27 }, svBox)
    addCorner(svWhite, RADIUS.sm)
    make("UIGradient", { Transparency = NumberSequence.new(0, 1) }, svWhite)
    local svBlack = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 28 }, svBox)
    addCorner(svBlack, RADIUS.sm)
    make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, svBlack)
    local svCursor = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 29 }, svBox)
    addCorner(svCursor, RADIUS.pill); addStroke(svCursor, Color3.new(1, 1, 1), 2, 0)

    local hueBar = make("TextButton", { Size = UDim2.fromOffset(16, 126), Position = UDim2.new(1, -16, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = false, ZIndex = 26 }, ColorPanel)
    addCorner(hueBar, RADIUS.sm)
    make("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
        }),
    }, hueBar)
    local hueCursor = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 4), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 29 }, hueBar)
    addCorner(hueCursor, RADIUS.xs)

    local cpPreview = make("Frame", { Size = UDim2.fromOffset(26, 26), Position = UDim2.new(0, 0, 1, -26), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 26 }, ColorPanel)
    addCorner(cpPreview, RADIUS.sm); addStroke(cpPreview, THEME.BorderSoft, 1)
    local cpHexBox = makeInputBox(ColorPanel, { Size = UDim2.new(1, -34, 0, 26), Position = UDim2.new(0, 34, 1, -26), Text = "#FFFFFF", PlaceholderText = "#RRGGBB", ZIndex = 26 })

    local activeColorBtn, cpDragMode, cpState = nil, nil, { h = 0, s = 0, v = 1, onChange = nil }
    closeColorPicker = function()
        cpDragMode = nil
        ColorBackdrop.Visible, ColorPanel.Visible, activeColorBtn = false, false, nil
    end
    local function paintColorPicker(fire)
        local col = Color3.fromHSV(cpState.h, cpState.s, cpState.v)
        svBox.BackgroundColor3 = Color3.fromHSV(cpState.h, 1, 1)
        svCursor.Position = UDim2.fromScale(cpState.s, 1 - cpState.v)
        hueCursor.Position = UDim2.fromScale(0.5, cpState.h)
        cpPreview.BackgroundColor3 = col
        cpHexBox.Text = colorToHex(col)
        if fire and cpState.onChange then safeCall("colorPicker", cpState.onChange, col) end
    end
    local function updateCP(pos)
        if cpDragMode == "sv" then
            cpState.s = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(1, svBox.AbsoluteSize.X), 0, 1)
            cpState.v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(1, svBox.AbsoluteSize.Y), 0, 1)
            paintColorPicker(true)
        elseif cpDragMode == "hue" then
            cpState.h = math.clamp((pos.Y - hueBar.AbsolutePosition.Y) / math.max(1, hueBar.AbsoluteSize.Y), 0, 1)
            paintColorPicker(true)
        end
    end
    svBox.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then cpDragMode = "sv"; updateCP(inp.Position) end
    end)
    hueBar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then cpDragMode = "hue"; updateCP(inp.Position) end
    end)
    track(UserInputService.InputChanged:Connect(function(inp)
        if cpDragMode and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then updateCP(inp.Position) end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        if cpDragMode and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then cpDragMode = nil end
    end))
    cpHexBox.FocusLost:Connect(function(enter)
        if enter then
            local c = hexToColor(cpHexBox.Text)
            if c then cpState.h, cpState.s, cpState.v = c:ToHSV(); paintColorPicker(true); return end
        end
        cpHexBox.Text = colorToHex(Color3.fromHSV(cpState.h, cpState.s, cpState.v))
    end)
    ColorBackdrop.Activated:Connect(closeColorPicker)

    local function openColorPicker(anchorBtn, curColor, onChange)
        if activeColorBtn == anchorBtn and ColorPanel.Visible then closeColorPicker(); return end
        closeDropdown(); hideTooltip()
        activeColorBtn, cpState.onChange = anchorBtn, onChange
        cpState.h, cpState.s, cpState.v = curColor:ToHSV()
        paintColorPicker(false)
        local gp, gs = ScreenGui.AbsolutePosition, ScreenGui.AbsoluteSize
        local pw, ph = 224, 186
        local ax = math.clamp(anchorBtn.AbsolutePosition.X + anchorBtn.AbsoluteSize.X - pw, gp.X + 6, gp.X + gs.X - pw - 6)
        local ay = anchorBtn.AbsolutePosition.Y + anchorBtn.AbsoluteSize.Y + 6
        if ay + ph > gp.Y + gs.Y - 6 then ay = math.max(gp.Y + 6, anchorBtn.AbsolutePosition.Y - ph - 6) end
        ColorPanel.Position = UDim2.fromOffset(math.floor(ax - gp.X), math.floor(ay - gp.Y))
        ColorBackdrop.Visible, ColorPanel.Visible = true, true
    end

    -- Confirm modal & Prompt input modal
    local ConfirmBackdrop = make("TextButton", { Name = "ConfirmBackdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 60 }, ScreenGui)
    local ConfirmCard = make("Frame", { Name = "ConfirmCard", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, Visible = false, ZIndex = 61 }, ScreenGui)
    addCorner(ConfirmCard, 12); addStroke(ConfirmCard, THEME.Border, 1, THEME.BorderAlpha); addPad(ConfirmCard, 16, 18, 16, 18)
    make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, ConfirmCard)
    local confirmScale = make("UIScale", {}, ConfirmCard)
    bindSurface(ConfirmCard, "BackgroundColor3", "GroupBg")
    local confirmTitleLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = 15, LayoutOrder = 1, ZIndex = 62 }, ConfirmCard)
    local confirmMsgLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = 12, LayoutOrder = 2, ZIndex = 62 }, ConfirmCard)
    local confirmBtnRow = make("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 3, ZIndex = 62 }, ConfirmCard)
    make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, confirmBtnRow)
    local confirmCancelBtn = makePillButton(confirmBtnRow, UDim2.fromOffset(78, 30), UDim2.new(), "Cancel", "default")
    confirmCancelBtn.LayoutOrder, confirmCancelBtn.ZIndex = 1, 63
    local confirmOkBtn, _, setConfirmOkStyle = makePillButton(confirmBtnRow, UDim2.fromOffset(88, 30), UDim2.new(), "Confirm", "danger")
    confirmOkBtn.LayoutOrder, confirmOkBtn.ZIndex = 2, 63

    local activeConfirmCb = nil
    local function closeConfirm()
        activeConfirmCb = nil
        ConfirmBackdrop.Visible, ConfirmCard.Visible, ConfirmBackdrop.BackgroundTransparency = false, false, 1
    end
    confirmCancelBtn.Activated:Connect(closeConfirm)
    ConfirmBackdrop.Activated:Connect(closeConfirm)
    confirmOkBtn.Activated:Connect(function()
        local cb = activeConfirmCb
        closeConfirm()
        if cb then safeCall("confirm", cb) end
    end)

    -- Text prompt modal dialog (matches ConfirmCard)
    local PromptBackdrop = make("TextButton", { Name = "PromptBackdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 60 }, ScreenGui)
    local PromptCard = make("Frame", { Name = "PromptCard", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(340, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, Visible = false, ZIndex = 61 }, ScreenGui)
    addCorner(PromptCard, RADIUS.xl); addStroke(PromptCard, THEME.Border, 1, THEME.BorderAlpha); addPad(PromptCard, 16, 18, 16, 18)
    make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, PromptCard)
    local promptScale = make("UIScale", {}, PromptCard)
    bindSurface(PromptCard, "BackgroundColor3", "GroupBg")
    local promptTitleLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.modal, LayoutOrder = 1, ZIndex = 62 }, PromptCard)
    local promptMsgLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = FONT.body, LayoutOrder = 2, Visible = false, ZIndex = 62 }, PromptCard)
    local promptBox = makeInputBox(PromptCard, { Size = UDim2.new(1, 0, 0, 32), Text = "", PlaceholderText = "Enter text...", LayoutOrder = 3, ZIndex = 62 })
    local promptBtnRow = make("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 4, ZIndex = 62 }, PromptCard)
    make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, promptBtnRow)
    local promptCancelBtn = makePillButton(promptBtnRow, UDim2.fromOffset(78, 30), UDim2.new(), "Cancel", "default")
    promptCancelBtn.LayoutOrder, promptCancelBtn.ZIndex = 1, 63
    local promptOkBtn, _, setPromptOkStyle = makePillButton(promptBtnRow, UDim2.fromOffset(88, 30), UDim2.new(), "Submit", "accent")
    promptOkBtn.LayoutOrder, promptOkBtn.ZIndex = 2, 63

    local activePromptCb = nil
    local function closePrompt()
        activePromptCb = nil
        PromptBackdrop.Visible, PromptCard.Visible, PromptBackdrop.BackgroundTransparency = false, false, 1
    end
    local function submitPrompt()
        local cb, val = activePromptCb, promptBox.Text
        closePrompt()
        if cb then safeCall("prompt", cb, val) end
    end
    promptCancelBtn.Activated:Connect(closePrompt)
    PromptBackdrop.Activated:Connect(closePrompt)
    promptOkBtn.Activated:Connect(submitPrompt)
    promptBox.FocusLost:Connect(function(enter) if enter and PromptCard.Visible then submitPrompt() end end)

    -- Unified keyboard dispatcher (strict priority order eliminates listener conflicts)
    track(UserInputService.InputBegan:Connect(function(inp, gp)
        if isTornDown or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if activeKeybindCancel then return end
        if inp.KeyCode == Enum.KeyCode.Escape then
            if PromptCard.Visible then closePrompt(); return end
            if ConfirmCard.Visible then closeConfirm(); return end
            if ColorPanel.Visible then closeColorPicker(); return end
            if DropdownPanel.Visible then closeDropdown(); return end
            if SearchBox and (SearchBox:IsFocused() or searchQuery ~= "") then SearchBox.Text = ""; SearchBox:ReleaseFocus(); return end
        end
        if DropdownPanel.Visible and activeDropdownNav then
            if inp.KeyCode == Enum.KeyCode.Down then activeDropdownNav.next(); return end
            if inp.KeyCode == Enum.KeyCode.Up then activeDropdownNav.prev(); return end
            if inp.KeyCode == Enum.KeyCode.Return then activeDropdownNav.accept(); return end
        end
        if gp then return end
        if SearchBox and Root.Visible and not PromptCard.Visible and not ConfirmCard.Visible then
            local isCtrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
            if inp.KeyCode == Enum.KeyCode.Slash or (inp.KeyCode == Enum.KeyCode.K and isCtrl) then
                task.defer(function() if SearchBox and SearchBox.Parent then SearchBox:CaptureFocus() end end)
                return
            end
        end
        if cfg.ToggleKey and inp.KeyCode == cfg.ToggleKey then
            setVisible(not Root.Visible)
            return
        end
        for _, entry in ipairs(keybindListeners) do
            if entry.key == inp.KeyCode and entry.callback then
                entry.held = true
                safeCall("keybind:" .. keyName(entry.key), entry.callback, entry.key)
            end
        end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        if isTornDown or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
        for _, entry in ipairs(keybindListeners) do
            if entry.held and entry.key == inp.KeyCode then
                entry.held = false
                if entry.onRelease then safeCall("keybindRelease:" .. keyName(entry.key), entry.onRelease, entry.key) end
            end
        end
    end))

    -- Public Window API
    local UI = {
        ScreenGui = ScreenGui,
        Root = Root,
        Theme = THEME,
        Capabilities = Capabilities,
        MountTarget = mountLabel,
    }

    -- Low-level bridge helpers (lets advanced hubs reuse Cool GUI primitives cleanly)
    function UI:openDropdown(anchorBtn, options, isSelectedFn, onSelect, minWidth, multiMode)
        openDropdown(anchorBtn, options, isSelectedFn, onSelect, minWidth, multiMode)
    end
    function UI:closeDropdown() closeDropdown() end
    function UI:registerSearchItem(spec)
        if type(spec) ~= "table" then return end
        local t = tostring(spec.title or "")
        local d = tostring(spec.desc or "")
        local gName = tostring(spec.group or "")
        local tabObj = spec.tab
        local tabName = tostring(spec.tabName or (tabObj and tabObj.name) or "")
        table.insert(allSearchItems, {
            tab = tabObj, tabName = tabName, groupName = gName,
            title = t, desc = d,
            titleKey = string.lower(t),
            searchText = string.lower(table.concat({ tabName, gName, t, d }, " ")),
            obj = spec.obj, page = spec.page or (tabObj and tabObj.page) or nil,
            expand = spec.expand,
        })
    end
    function UI:bindSurface(obj, prop, token, alphaToken, dur) bindSurface(obj, prop, token, alphaToken, dur) end
    function UI:onThemeChange(fn) onThemeChange(fn) end
    function UI:tween(obj, props, dur) tween(obj, props, dur) end
    function UI:addCorner(inst, r) return addCorner(inst, r) end
    function UI:addStroke(inst, color, thickness, transparency) return addStroke(inst, color, thickness, transparency) end
    function UI:addPad(inst, t, r, b, l) return addPad(inst, t, r, b, l) end
    function UI:makePillButton(parent, size, pos, text, style, callback) return makePillButton(parent, size, pos, text, style, callback) end
    function UI:makeDropdownPill(parent, size, pos, text, callback) return makeDropdownPill(parent, size, pos, text, callback) end

    local navOrder = 0
    local function nextNavOrder() navOrder += 1; return navOrder end

    function UI:isAlive() return (not isTornDown) and (ScreenGui.Parent ~= nil) end
    function UI:track(conn) return track(conn) end
    function UI:safeCall(label, fn, ...) return safeCall(label, fn, ...) end
    function UI:onUnload(fn)
        if type(fn) == "function" then table.insert(unloadHooks, fn) end
    end
    function UI:loop(interval, fn)
        local step = math.max(0.03, tonumber(interval) or 0.1)
        local active = true
        task.spawn(function()
            local last = tick()
            while active and UI:isAlive() do
                local now = tick()
                local ok, res = safeCall("loop", fn, now - last)
                last = now
                if ok and res == false then break end
                task.wait(step)
            end
            active = false
        end)
        return { stop = function() active = false end, running = function() return active and UI:isAlive() end }
    end

    -- Config Persistence v2 (schema versioning, debounced auto-save, export/import, getFlag/setFlag)
    local flags, configListeners, autoSaveToken = {}, {}, 0
    local autoSaveEnabled = cfg.AutoSave
    local function notifyConfigListeners()
        for _, fn in ipairs(configListeners) do pcall(fn) end
    end
    local function scheduleAutoSave()
        if not autoSaveEnabled or not fsWrite or isTornDown then return end
        autoSaveToken += 1
        local myTok = autoSaveToken
        task.delay(1.5, function()
            if not isTornDown and myTok == autoSaveToken and autoSaveEnabled then
                UI:saveConfig(activeProfile)
            end
        end)
    end
    local function registerFlag(flag, entry)
        if type(flag) ~= "string" or flag == "" then return end
        if flags[flag] ~= nil then
            warn("[CoolGUI] Duplicate config flag '" .. flag .. "' — overwriting previous control.")
        end
        flags[flag] = entry
    end

    function UI:registerFlag(flag, getter, setter, defaultVal)
        registerFlag(flag, { kind = "custom", get = getter, apply = setter, default = defaultVal })
    end
    function UI:getFlag(flag)
        local e = flags[flag]
        if not e then return nil end
        local ok, v = pcall(e.get)
        return ok and v or nil
    end
    function UI:getFlags()
        local out = {}
        for f, e in pairs(flags) do
            local ok, v = pcall(e.get)
            if ok then out[f] = v end
        end
        return out
    end
    function UI:setFlag(flag, val)
        local e = flags[flag]
        if not (e and e.apply) then return false end
        return (safeCall("setFlag:" .. flag, e.apply, val))
    end
    function UI:setAutoSave(enabled)
        autoSaveEnabled = (enabled == true)
        return autoSaveEnabled
    end
    function UI:getConfigFolder() return cfgDir end
    local function encodeConfig()
        local payload = { _version = cfg.ConfigVersion }
        for flag, entry in pairs(flags) do
            local ok, val = pcall(entry.get)
            if ok then payload[flag] = val end
        end
        local okE, json = pcall(function() return HttpService:JSONEncode(payload) end)
        if not okE then return false, "Failed to encode config JSON." end
        return true, json
    end
    function UI:exportConfig()
        local okE, json = encodeConfig()
        if not okE then return false, json end
        if fsClipboard then pcall(fsClipboard, json) end
        return true, json
    end
    function UI:importConfig(jsonStr)
        local okD, data = pcall(function() return HttpService:JSONDecode(tostring(jsonStr or "")) end)
        if not okD or type(data) ~= "table" then return false, "Invalid JSON config." end
        local ver = tonumber(data._version) or 0
        if ver ~= cfg.ConfigVersion and cfg.OnMigrate then
            local okM, migrated = safeCall("onMigrate", cfg.OnMigrate, data, ver)
            if okM and type(migrated) == "table" then data = migrated end
        end
        for flag, val in pairs(data) do
            if flag ~= "_version" then
                local entry = flags[flag]
                if entry and entry.apply then safeCall("config:" .. flag, entry.apply, val) end
            end
        end
        return true, "Imported config."
    end
    function UI:listConfigs()
        local out, seen = {}, {}
        if fsList and fsIsDir and fsIsDir(cfgDir) then
            local ok, files = pcall(fsList, cfgDir)
            if ok and type(files) == "table" then
                for _, fp in ipairs(files) do
                    local base = tostring(fp):gsub("\\", "/"):match("([^/]+)%.json$")
                    if base and base ~= "_meta" and not seen[base] then seen[base] = true; table.insert(out, base) end
                end
            end
        end
        table.sort(out)
        if #out == 0 then table.insert(out, activeProfile or "default") end
        return out
    end
    function UI:saveConfig(name)
        if not fsWrite then return false, "Executor does not support saving files." end
        local prof = cleanProfile(name or activeProfile)
        ensureDir(cfgDir)
        local okE, json = encodeConfig()
        if not okE then return false, json end
        local okW, err = pcall(fsWrite, profilePath(prof), json)
        if not okW then return false, "Write failed: " .. tostring(err) end
        activeProfile = prof; writeMeta(); notifyConfigListeners()
        return true, prof
    end
    function UI:loadConfig(name)
        if not (fsRead and fsIsFile) then return false, "Executor does not support loading files." end
        local prof = cleanProfile(name or activeProfile)
        local path = profilePath(prof)
        if not fsIsFile(path) then return false, "Profile '" .. prof .. "' not found." end
        local okR, raw = pcall(fsRead, path)
        if not okR or type(raw) ~= "string" then return false, "Failed to read '" .. prof .. "'." end
        local okI, err = UI:importConfig(raw)
        if not okI then return false, err end
        activeProfile = prof; writeMeta(); notifyConfigListeners()
        return true, prof
    end
    function UI:deleteConfig(name)
        if not (fsDel and fsIsFile) then return false, "Executor does not support deleting files." end
        local prof = cleanProfile(name or activeProfile)
        local path = profilePath(prof)
        if not fsIsFile(path) then return false, "Profile '" .. prof .. "' does not exist." end
        local ok, err = pcall(fsDel, path)
        if not ok then return false, "Delete failed: " .. tostring(err) end
        if activeProfile == prof then activeProfile = "default"; writeMeta() end
        notifyConfigListeners()
        return true, prof
    end
    function UI:resetConfig()
        for flag, entry in pairs(flags) do
            if entry.apply then safeCall("reset:" .. flag, entry.apply, entry.default) end
        end
    end
    function UI:setAutoLoad(enabled, profileName)
        local nextEnabled = (enabled == true)
        if nextEnabled and profileName and profileName ~= "" then
            local prof = cleanProfile(profileName)
            if not profileExists(prof) then
                notifyConfigListeners()
                return false, "Save '" .. prof .. "' first before setting it for Auto-Load."
            end
            activeProfile = prof
        end
        autoLoadEnabled = nextEnabled
        local ok = writeMeta(); notifyConfigListeners()
        return ok
    end
    function UI:applyAutoLoad()
        if not autoLoadEnabled or not profileExists(activeProfile) then return false end
        local ok, res = UI:loadConfig(activeProfile)
        if ok then notify("Config Loaded", "Auto-loaded '" .. res .. "'.", "info", 2.8) end
        return ok, res
    end

    -- Window & theme methods
    function UI:setVisible(show) setVisible(show) end
    function UI:toggle() setVisible(not Root.Visible) end
    function UI:notify(title, message, kind, duration, nOpts) notify(title, message, kind, duration, nOpts) end
    function UI:getScale() return uiScale end
    function UI:setScale(s)
        closeDropdown(); closeColorPicker(); hideTooltip(); cancelWindowTweens()
        local newScale = math.clamp(tonumber(s) or 1, 0.75, 1.35)
        uiScale = newScale
        rootScale.Scale = newScale
        if winMaximized then
            local w, h = computeMaximizedSize(newScale)
            Root.Size = UDim2.fromOffset(w, h)
            Root.Position = UDim2.fromScale(0.5, 0.5)
        else
            local curW, curH = Root.Size.X.Offset, Root.Size.Y.Offset
            local cx, cy = getRootCenterPx()
            local nx, ny = clampCenter(cx, cy, curW, curH, newScale)
            Root.Position = UDim2.fromOffset(nx, ny)
            savedWindow = { x = nx, y = ny, w = curW, h = curH, anchor = "center" }
        end
        writeMeta()
        return uiScale
    end
    function UI:getTheme() return activeThemeName end
    function UI:setTheme(presetName)
        local key = string.lower(tostring(presetName or ""))
        if not THEMES[key] then return false end
        activeThemeName = key
        for k, v in pairs(buildTheme(key)) do THEME[k] = v end
        applyThemeVisuals()
        writeMeta()
        return true
    end
    function UI:setStatus(text, tone)
        SideFooter.Text = tostring(text)
        SideFooter.TextColor3 = (tone == "success" and THEME.SuccessText)
            or (tone == "warning" and THEME.WarningText)
            or ((tone == "danger" or tone == "error") and THEME.DangerText)
            or THEME.TextSecondary
    end
    function UI:setToggleKey(kc) cfg.ToggleKey = kc; refreshSubtitle() end
    function UI:getToggleKey() return cfg.ToggleKey end
    function UI:prompt(title, placeholder, onSubmit, pOpts)
        closeDropdown(); closeColorPicker(); hideTooltip()
        pOpts = pOpts or {}
        promptTitleLbl.Text = tostring(title or "Input")
        local msg = tostring(pOpts.message or "")
        promptMsgLbl.Text, promptMsgLbl.Visible = msg, (msg ~= "")
        promptBox.PlaceholderText = tostring(placeholder or "Enter text...")
        promptBox.Text = tostring(pOpts.defaultText or "")
        promptCancelBtn.Text = tostring(pOpts.cancelText or "Cancel")
        promptOkBtn.Text = tostring(pOpts.confirmText or "Submit")
        setPromptOkStyle(pOpts.style or "accent")
        activePromptCb = onSubmit
        PromptBackdrop.BackgroundTransparency, promptScale.Scale = 1, 0.94
        PromptBackdrop.Visible, PromptCard.Visible = true, true
        tween(PromptBackdrop, { BackgroundTransparency = 0.52 }, 0.14)
        tween(promptScale, { Scale = 1 }, 0.16)
        task.defer(function() if PromptCard.Visible and promptBox.Parent then promptBox:CaptureFocus() end end)
    end

    function UI:createMiniHud(items, mOpts)
        mOpts = mOpts or {}
        local hud = make("Frame", {
            Name = "MiniHud", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30),
            Position = mOpts.position or UDim2.fromOffset(18, 18),
            BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = THEME.ShellAlpha,
            BorderSizePixel = 0, Active = true, Visible = (mOpts.visible ~= false), ZIndex = 34,
        }, ScreenGui)
        addCorner(hud, RADIUS.pill); addStroke(hud, THEME.Border, 1, THEME.BorderAlpha); addPad(hud, 0, 12, 0, 12)
        make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, hud)
        bindSurface(hud, "BackgroundColor3", "ShellBg", "ShellAlpha")

        local lbls = {}
        for i, spec in ipairs(items or {}) do
            local l = make("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), BackgroundTransparency = 1,
                Text = tostring(spec.label or spec.id or "") .. ": " .. tostring(spec.value or "--"),
                TextColor3 = spec.color or THEME.TextPrimary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption,
                LayoutOrder = i, ZIndex = 35,
            }, hud)
            lbls[spec.id or spec.label] = { lbl = l, label = tostring(spec.label or spec.id or "") }
        end

        local hDrag, hTouch, hStart, hOrig = false, false, nil, nil
        hud.InputBegan:Connect(function(inp)
            local m, t = inp.UserInputType == Enum.UserInputType.MouseButton1, inp.UserInputType == Enum.UserInputType.Touch
            if not (m or t) then return end
            hDrag, hTouch = true, t
            hStart = m and UserInputService:GetMouseLocation() or inp.Position
            hOrig = hud.AbsolutePosition - ScreenGui.AbsolutePosition
        end)
        track(UserInputService.InputChanged:Connect(function(inp)
            if not hDrag then return end
            local mm = (not hTouch) and inp.UserInputType == Enum.UserInputType.MouseMovement
            local tm = hTouch and inp.UserInputType == Enum.UserInputType.Touch
            if not (mm or tm) then return end
            local d = (mm and UserInputService:GetMouseLocation() or inp.Position) - hStart
            local vp = ScreenGui.AbsoluteSize
            hud.Position = UDim2.fromOffset(
                math.clamp(hOrig.X + math.floor(d.X + 0.5), 6, math.max(6, vp.X - hud.AbsoluteSize.X - 6)),
                math.clamp(hOrig.Y + math.floor(d.Y + 0.5), 6, math.max(6, vp.Y - hud.AbsoluteSize.Y - 6))
            )
        end))
        track(UserInputService.InputEnded:Connect(function(inp)
            if hDrag and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then hDrag = false end
        end))

        return {
            frame = hud,
            set = function(id, val, color)
                local e = lbls[id]; if not e then return end
                e.lbl.Text = e.label .. ": " .. tostring(val)
                if color then e.lbl.TextColor3 = color end
            end,
            setMany = function(map)
                for id, val in pairs(map) do
                    local e = lbls[id]
                    if e then e.lbl.Text = e.label .. ": " .. tostring(val) end
                end
            end,
            setVisible = function(v) hud.Visible = (v == true) end,
        }
    end

    function UI:confirm(title, message, onConfirm, cOpts)
        closeDropdown(); closeColorPicker(); hideTooltip()
        cOpts = cOpts or {}
        confirmTitleLbl.Text = tostring(title or "Are you sure?")
        confirmMsgLbl.Text = tostring(message or "")
        confirmCancelBtn.Text = tostring(cOpts.cancelText or "Cancel")
        confirmOkBtn.Text = tostring(cOpts.confirmText or "Confirm")
        setConfirmOkStyle(cOpts.style or "danger")
        activeConfirmCb = onConfirm
        ConfirmBackdrop.BackgroundTransparency, confirmScale.Scale = 1, 0.94
        ConfirmBackdrop.Visible, ConfirmCard.Visible = true, true
        tween(ConfirmBackdrop, { BackgroundTransparency = 0.52 }, 0.14)
        tween(confirmScale, { Scale = 1 }, 0.16)
    end
    function UI:resetWindow()
        closeDropdown(); closeColorPicker(); hideTooltip(); cancelWindowTweens()
        winMaximized = false; maxBox.Size = UDim2.fromOffset(10, 10)
        local vp = getViewport()
        local sc = math.max(0.1, uiScale)
        local maxW = math.max(cfg.MinWidth, math.floor((vp.X - 24) / sc))
        local maxH = math.max(cfg.MinHeight, math.floor((vp.Y - 24) / sc))
        local tw = math.floor(math.clamp(cfg.Width, math.min(cfg.MinWidth, maxW), maxW))
        local th = math.floor(math.clamp(cfg.Height, math.min(cfg.MinHeight, maxH), maxH))
        activeRootTween = tween(Root, { Size = UDim2.fromOffset(tw, th), Position = UDim2.fromScale(0.5, 0.5) }, 0.22)
        FloatBtn.Position = UDim2.new(0, 18, 1, -54)
        savedWindow = { x = math.floor(vp.X / 2 + 0.5), y = math.floor(vp.Y / 2 + 0.5), w = tw, h = th, anchor = "center" }
        savedFloatPos = nil
        writeMeta()
    end
    function UI:destroy()
        persistWindowState()
        if teardownAll then teardownAll() end
        if ScreenGui.Parent then ScreenGui:Destroy() end
    end

    -- Navigation builders
    selectTab = function(tabObj)
        closeDropdown(); closeColorPicker(); activeTab = tabObj
        if SearchBox and searchQuery ~= "" then SearchBox.Text = ""; SearchBox:ReleaseFocus() end
        if SearchResultsPage then SearchResultsPage.Visible = false end
        for _, t in ipairs(tabs) do
            local isSel = (t == tabObj)
            if isSel and not t.page.Visible then
                t.page.Position = UDim2.fromOffset(0, searchTopPad + 8)
                t.page.Visible = true
                tween(t.page, { Position = UDim2.fromOffset(0, searchTopPad) }, 0.16)
            else
                t.page.Visible = isSel
            end
            tween(t.btn, { BackgroundColor3 = isSel and THEME.PillBg or THEME.ShellBg, BackgroundTransparency = isSel and 0.12 or 1 }, 0.14)
            tween(t.label, { TextColor3 = isSel and THEME.TextPrimary or THEME.TextSecondary }, 0.14)
        end
    end
    onThemeChange(function()
        for _, t in ipairs(tabs) do
            local isSel = (t == activeTab)
            tween(t.btn, { BackgroundColor3 = isSel and THEME.PillBg or THEME.ShellBg, BackgroundTransparency = isSel and 0.12 or 1 }, 0.2)
        end
    end)

    function UI:addCategory(title)
        local btn = make("TextButton", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = nextNavOrder() }, SideList)
        make("TextLabel", { Size = UDim2.new(1, -18, 1, 0), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1, Text = title, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansBold, TextSize = 11 }, btn)
        local chev = makeChevron(btn, UDim2.new(0, 14, 1, 0), UDim2.new(1, -16, 0, 0), 0, THEME.TextMuted, 10)
        local catObj = { items = {}, expanded = true }
        btn.Activated:Connect(function()
            catObj.expanded = not catObj.expanded
            tween(chev, { Rotation = catObj.expanded and 0 or 180 }, 0.15)
            for _, tb in ipairs(catObj.items) do tb.Visible = catObj.expanded end
        end)
        return catObj
    end

    function UI:addTab(name, catObj)
        local btn = make("TextButton", { Size = UDim2.new(1, 0, 0, isTouchOnly and 36 or 32), BackgroundColor3 = THEME.PillBg, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = nextNavOrder() }, SideList)
        addCorner(btn, RADIUS.md)
        if catObj and catObj.items then table.insert(catObj.items, btn) end
        local lbl = make("TextLabel", { Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = name, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.title }, btn)
        local badge = make("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 17), AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0), BackgroundColor3 = THEME.PillBg, Text = "", TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.BuilderSansBold, TextSize = 10, Visible = false,
        }, btn)
        addCorner(badge, RADIUS.pill); addPad(badge, 0, 6, 0, 6)
        local badgeStroke = addStroke(badge, THEME.BorderSoft, 1)

        local page = make("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, -searchTopPad), Position = UDim2.fromOffset(0, searchTopPad),
            BackgroundTransparency = 1, BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(), ScrollBarThickness = 4, ScrollBarImageColor3 = THEME.ScrollBar, ScrollBarImageTransparency = 0.45, Visible = false,
        }, ContentArea)
        bindSurface(page, "ScrollBarImageColor3", "ScrollBar", nil, 0)
        addPad(page, 10, 12, 12, 12)
        make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, page)
        page:GetPropertyChangedSignal("CanvasPosition"):Connect(function() closeDropdown(); closeColorPicker() end)

        local tabObj = { name = name, btn = btn, label = lbl, page = page, groups = {} }
        table.insert(tabs, tabObj)

        btn.Activated:Connect(function() selectTab(tabObj) end)
        btn.MouseEnter:Connect(function() if activeTab ~= tabObj then tween(btn, { BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 0.45 }) end end)
        btn.MouseLeave:Connect(function() if activeTab ~= tabObj then tween(btn, { BackgroundTransparency = 1 }) end end)
        if #tabs == 1 then selectTab(tabObj) end

        local groupOrder = 0
        local pageApi = { frame = page }
        function pageApi:select() selectTab(tabObj) end
        function pageApi:registerSearchItem(spec)
            if type(spec) ~= "table" then return end
            UI:registerSearchItem({
                tab = tabObj, tabName = name, group = spec.group,
                title = spec.title, desc = spec.desc,
                obj = spec.obj, page = page, expand = spec.expand,
            })
        end
        function pageApi:setBadge(text, style)
            local txt = tostring(text or "")
            if txt == "" then
                badge.Visible = false
                lbl.Size = UDim2.new(1, -16, 1, 0)
                return
            end
            badge.Text = txt
            if style == "accent" then badge.BackgroundColor3, badge.TextColor3, badgeStroke.Color, badgeStroke.Transparency = THEME.Accent, THEME.TextPrimary, THEME.AccentBorder, 0
            elseif style == "success" then badge.BackgroundColor3, badge.TextColor3, badgeStroke.Color, badgeStroke.Transparency = THEME.SuccessTintBg, THEME.SuccessText, THEME.SuccessTintBorder, 0
            elseif style == "warning" then badge.BackgroundColor3, badge.TextColor3, badgeStroke.Color, badgeStroke.Transparency = THEME.WarningTintBg, THEME.WarningText, THEME.WarningTintBorder, 0
            elseif style == "danger" then badge.BackgroundColor3, badge.TextColor3, badgeStroke.Color, badgeStroke.Transparency = THEME.DangerTintBg, THEME.DangerText, THEME.DangerTintBorder, 0
            else badge.BackgroundColor3, badge.TextColor3, badgeStroke.Color, badgeStroke.Transparency = THEME.PillBg, THEME.TextSecondary, THEME.BorderSoft, THEME.BorderSoftAlpha end
            badge.Visible = true
            lbl.Size = UDim2.new(1, -54, 1, 0)
        end

        function pageApi:addGroup(headerTitle, defaultExpanded)
            groupOrder += 1
            local group = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, LayoutOrder = groupOrder }, page)
            addCorner(group, 11); addStroke(group, THEME.BorderSoft, 1)
            make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, group)
            bindSurface(group, "BackgroundColor3", "GroupBg")

            local itemCount, headerBtn, headerChev = 0, nil, nil
            local expanded, rowEntries = (defaultExpanded ~= false), {}
            local headerKey = string.lower(tostring(headerTitle or ""))

            local function syncExpanded()
                if headerChev then tween(headerChev, { Rotation = expanded and 0 or 180 }, 0.15) end
                for _, e in ipairs(rowEntries) do
                    e.obj.Visible = expanded
                    if e.div then e.div.Visible = expanded end
                end
            end
            local function expandGroup()
                if not expanded then expanded = true; syncExpanded() end
            end
            local function registerGroupSearch(title, desc, obj)
                if not obj or not title or tostring(title) == "" then return end
                UI:registerSearchItem({
                    tab = tabObj, tabName = name, group = headerTitle or "",
                    title = title, desc = desc or "", obj = obj, page = page, expand = expandGroup,
                })
            end

            if headerTitle and headerTitle ~= "" then
                headerBtn = make("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = 0 }, group)
                addCorner(headerBtn, 11)
                local hLbl = make("TextLabel", { Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1, Text = headerTitle, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansBold, TextSize = 12 }, headerBtn)
                headerChev = makeChevron(headerBtn, UDim2.new(0, 16, 1, 0), UDim2.new(1, -24, 0, 0), expanded and 0 or 180, THEME.TextMuted, 11)
                headerBtn.Activated:Connect(function() closeDropdown(); closeColorPicker(); expanded = not expanded; syncExpanded() end)
                headerBtn.MouseEnter:Connect(function() tween(hLbl, { TextColor3 = THEME.TextPrimary }, 0.12); tween(headerChev, { TextColor3 = THEME.TextPrimary }, 0.12) end)
                headerBtn.MouseLeave:Connect(function() tween(hLbl, { TextColor3 = THEME.TextMuted }, 0.12); tween(headerChev, { TextColor3 = THEME.TextMuted }, 0.12) end)
            end

            local function nextRowSlot()
                local divWrap = nil
                if itemCount > 0 then
                    itemCount += 1
                    divWrap = make("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 1, LayoutOrder = itemCount, Visible = expanded }, group)
                    local div = make("Frame", { Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 0), BackgroundColor3 = THEME.Divider, BackgroundTransparency = THEME.DividerAlpha, BorderSizePixel = 0 }, divWrap)
                    bindSurface(div, "BackgroundColor3", "Divider", "DividerAlpha")
                end
                itemCount += 1
                return itemCount, divWrap
            end

            local function makeRow(title, desc, rightPad, height)
                local h = height or (desc and (isTouchOnly and 58 or 54) or (isTouchOnly and 48 or 42))
                local order, divWrap = nextRowSlot()
                local row = make("Frame", { Size = UDim2.new(1, 0, 0, h), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order, Visible = expanded }, group)
                table.insert(rowEntries, { obj = row, div = divWrap })
                registerGroupSearch(title, desc, row)
                local textCol = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -(rightPad + 22), 0, h), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 2 }, row)
                addPad(textCol, 9, 0, 10, 0)
                make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 2) }, textCol)
                attachTooltip(make("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = title, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = 14, LayoutOrder = 1 }, textCol))
                if desc then
                    attachTooltip(make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = desc, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = 12, LayoutOrder = 2 }, textCol))
                end
                return row
            end

            local groupApi = { frame = group }
            function groupApi:setExpanded(v) expanded = (v == true); syncExpanded() end

            function groupApi:addToggle(title, desc, defaultVal, onChanged, flag)
                local row = makeRow(title, desc, 72)
                local initVal, state = (defaultVal == true), (defaultVal == true)
                local hit = make("TextButton", { Size = UDim2.new(1, -8, 1, -4), Position = UDim2.fromOffset(4, 2), BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 1 }, row)
                addCorner(hit, 7); bindSurface(hit, "BackgroundColor3", "RowHover", nil, 0)
                hit.MouseEnter:Connect(function() tween(hit, { BackgroundTransparency = 0.45 }, 0.1) end)
                hit.MouseLeave:Connect(function() tween(hit, { BackgroundTransparency = 1 }, 0.12) end)

                local trackBg = make("Frame", { Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -56, 0.5, -11), BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff, BorderSizePixel = 0, ZIndex = 2 }, row)
                addCorner(trackBg, 11)
                local knob = make("Frame", { Size = UDim2.fromOffset(18, 18), Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9), BackgroundColor3 = THEME.KnobColor, BorderSizePixel = 0, ZIndex = 3 }, trackBg)
                addCorner(knob, 9)

                local function setVisual(val)
                    state = (val == true)
                    tween(trackBg, { BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff }, 0.15)
                    tween(knob, { Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9) }, 0.15)
                end
                onThemeChange(function() tween(trackBg, { BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff }, 0.2) end)
                local function setAndApply(val)
                    local prev = state; setVisual(val)
                    if prev ~= state and onChanged then safeCall(title, onChanged, state) end
                end
                hit.Activated:Connect(function() setVisual(not state); if onChanged then safeCall(title, onChanged, state) end; if flag then scheduleAutoSave() end end)

                registerFlag(flag, { kind = "toggle", default = initVal, get = function() return state end, apply = function(v) if type(v) == "boolean" then setAndApply(v) end end })
                return { row = row, get = function() return state end, set = setVisual, setAndApply = setAndApply }
            end

            function groupApi:addButton(title, desc, btnText, onClick, style)
                local w = math.clamp(#tostring(btnText) * 7 + 26, 78, 150)
                return (makePillButton(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), btnText, style or "default", onClick))
            end

            function groupApi:addButtonRow(title, desc, buttons)
                local gap, totalW, widths = 6, 0, {}
                for i, spec in ipairs(buttons) do
                    local bw = spec.width or math.clamp(#tostring(spec.text) * 7 + 22, 54, 120)
                    widths[i] = bw; totalW += bw + (i > 1 and gap or 0)
                end
                local holder = make("Frame", { Size = UDim2.fromOffset(totalW, 30), Position = UDim2.new(1, -(totalW + 14), 0.5, -15), BackgroundTransparency = 1, ZIndex = 2 }, makeRow(title, desc, totalW + 20))
                make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
                local refs = {}
                for i, spec in ipairs(buttons) do
                    local b, st, setStyle = makePillButton(holder, UDim2.fromOffset(widths[i], 30), UDim2.new(), spec.text, spec.style or "default", spec.callback)
                    b.LayoutOrder = i; refs[i] = b
                    if spec.onCreated then spec.onCreated(b, st, setStyle) end
                end
                return refs
            end

            function groupApi:addDropdown(title, desc, options, defaultIdx, onChanged, flag)
                local list = options or {}
                local initIdx = math.clamp(defaultIdx or 1, 1, math.max(1, #list))
                local selectedIdx, w = initIdx, 144
                local btn = makeDropdownPill(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), list[selectedIdx] and optionLabel(list[selectedIdx]) or "Select...")
                local function setIndex(idx, fire)
                    if not list[idx] then return end
                    selectedIdx = idx; btn.Text = optionLabel(list[idx])
                    if fire and onChanged then safeCall(title, onChanged, list[idx], idx) end
                    if fire and flag then scheduleAutoSave() end
                end
                btn.Activated:Connect(function() openDropdown(btn, list, function(i) return i == selectedIdx end, function(i) setIndex(i, true) end, 154, false) end)

                registerFlag(flag, {
                    kind = "dropdown",
                    default = { idx = initIdx, label = list[initIdx] and optionLabel(list[initIdx]) or "" },
                    get = function() return { idx = selectedIdx, label = list[selectedIdx] and optionLabel(list[selectedIdx]) or "" } end,
                    apply = function(val)
                        local tIdx = nil
                        if type(val) == "table" then
                            if type(val.label) == "string" then for i, o in ipairs(list) do if optionLabel(o) == val.label then tIdx = i; break end end end
                            if not tIdx and type(val.idx) == "number" then tIdx = val.idx end
                        elseif type(val) == "number" then tIdx = val
                        elseif type(val) == "string" then for i, o in ipairs(list) do if optionLabel(o) == val then tIdx = i; break end end end
                        if tIdx and list[tIdx] then setIndex(tIdx, true) end
                    end,
                })
                return {
                    button = btn, get = function() return list[selectedIdx], selectedIdx end, set = function(idx) setIndex(idx, false) end,
                    setOptions = function(newOpts, newIdx)
                        list = newOpts or {}; selectedIdx = math.clamp(newIdx or 1, 1, math.max(1, #list))
                        btn.Text = list[selectedIdx] and optionLabel(list[selectedIdx]) or "Select..."
                    end,
                }
            end

            function groupApi:addMultiDropdown(title, desc, options, defaultSelected, onChanged, flag)
                local selected = {}
                if type(defaultSelected) == "table" then
                    for k, v in pairs(defaultSelected) do
                        if type(k) == "number" and v == true and options[k] then selected[optionLabel(options[k])] = true
                        elseif type(k) == "number" and type(v) == "string" then selected[v] = true
                        elseif type(k) == "string" and v == true then selected[k] = true end
                    end
                end
                local function getLabels()
                    local out = {}; for _, o in ipairs(options) do local l = optionLabel(o); if selected[l] then table.insert(out, l) end end; return out
                end
                local function getList()
                    local out = {}; for _, o in ipairs(options) do if selected[optionLabel(o)] then table.insert(out, o) end end; return out
                end
                local function summary()
                    local p = getList()
                    return #p == 0 and "None" or (#p == 1 and optionLabel(p[1]) or (tostring(#p) .. " selected"))
                end
                local defaultLabels, w = getLabels(), 144
                local btn = makeDropdownPill(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), summary())
                btn.Activated:Connect(function()
                    openDropdown(btn, options, function(_, o) return selected[optionLabel(o)] == true end, function(_, o)
                        local l = optionLabel(o); selected[l] = (not selected[l]) or nil
                        btn.Text = summary()
                        if onChanged then safeCall(title, onChanged, getList()) end
                        if flag then scheduleAutoSave() end
                    end, 154, true)
                end)
                registerFlag(flag, {
                    kind = "multiDropdown", default = defaultLabels, get = getLabels,
                    apply = function(val)
                        if type(val) ~= "table" then return end
                        table.clear(selected)
                        local valid = {}; for _, o in ipairs(options) do valid[optionLabel(o)] = true end
                        for _, l in ipairs(val) do if type(l) == "string" and valid[l] then selected[l] = true end end
                        btn.Text = summary()
                        if onChanged then safeCall(title, onChanged, getList()) end
                    end,
                })
                return { button = btn, get = getList }
            end

            function groupApi:addSlider(title, desc, minVal, maxVal, defaultVal, onChanged, sOpts)
                local step, suffix = (sOpts and sOpts.step) or 1, (sOpts and sOpts.suffix) or ""
                local onRelease = (sOpts and type(sOpts.onRelease) == "function") and sOpts.onRelease or nil
                local flag = sOpts and (sOpts.flag or sOpts.id)
                local row = makeRow(title, desc, 196)
                local initVal, value = math.clamp(defaultVal or minVal, minVal, maxVal), math.clamp(defaultVal or minVal, minVal, maxVal)
                local function fmt(v) return step >= 1 and (tostring(math.floor(v + 0.5)) .. suffix) or (string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "") .. suffix) end

                local valLbl = make("TextButton", { Size = UDim2.fromOffset(48, 24), Position = UDim2.new(1, -190, 0.5, -12), BackgroundTransparency = 1, Text = fmt(value), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = 12, ZIndex = 2 }, row)
                local inputBox = makeInputBox(row, { Size = UDim2.fromOffset(56, 26), Position = UDim2.new(1, -198, 0.5, -13), Text = tostring(value), TextXAlignment = Enum.TextXAlignment.Center, Visible = false, ClearTextOnFocus = true, ZIndex = 3 }, false)
                addCorner(inputBox, 6); addStroke(inputBox, THEME.Accent, 1, 0); bindSurface(inputBox, "BackgroundColor3", "InputBg")

                local trackBar = make("Frame", { Size = UDim2.fromOffset(118, 5), Position = UDim2.new(1, -132, 0.5, -2), BackgroundColor3 = THEME.ToggleOff, BorderSizePixel = 0, ZIndex = 2 }, row)
                addCorner(trackBar, 3); bindSurface(trackBar, "BackgroundColor3", "ToggleOff")
                local rel0 = math.clamp((value - minVal) / math.max(1e-6, maxVal - minVal), 0, 1)
                local fill = make("Frame", { Size = UDim2.new(rel0, 0, 1, 0), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0, ZIndex = 3 }, trackBar)
                addCorner(fill, 3)
                local knob = make("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(rel0, 0, 0.5, 0), BackgroundColor3 = THEME.KnobColor, BorderSizePixel = 0, ZIndex = 4 }, trackBar)
                addCorner(knob, 7)
                local hitArea = make("TextButton", {
                    Size = UDim2.new(1, 14, 0, 24), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                    BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true, ZIndex = 5,
                }, trackBar)

                local function apply(v, fire, commit)
                    value = math.clamp(math.floor(((v - minVal) / step) + 0.5) * step + minVal, minVal, maxVal)
                    local rel = math.clamp((value - minVal) / math.max(1e-6, maxVal - minVal), 0, 1)
                    fill.Size, knob.Position, valLbl.Text = UDim2.new(rel, 0, 1, 0), UDim2.new(rel, 0, 0.5, 0), fmt(value)
                    if fire and onChanged then safeCall(title, onChanged, value) end
                    if commit and onRelease then safeCall(title, onRelease, value) end
                    if flag and (commit or (fire and not onRelease)) then scheduleAutoSave() end
                end
                local function updateFromX(guiX)
                    apply(minVal + math.clamp((guiX - trackBar.AbsolutePosition.X) / math.max(1, trackBar.AbsoluteSize.X), 0, 1) * (maxVal - minVal), true, false)
                end

                local dragging, dragTouch, dragStartVal, sliderConn = false, false, value, nil
                local function finishDrag(commit)
                    if not dragging then return end
                    dragging = false
                    if sliderConn then sliderConn:Disconnect(); sliderConn = nil end
                    if onRelease then valLbl.TextColor3 = THEME.TextSecondary end
                    if commit and value ~= dragStartVal then
                        if onRelease then safeCall(title, onRelease, value) end
                        if flag and onRelease then scheduleAutoSave() end
                    end
                end
                hitArea.InputBegan:Connect(function(inp)
                    local isMouse = (inp.UserInputType == Enum.UserInputType.MouseButton1)
                    local isTouch = (inp.UserInputType == Enum.UserInputType.Touch)
                    if isMouse or isTouch then
                        if dragging then finishDrag(false) end
                        dragging, dragTouch, dragStartVal = true, isTouch, value
                        if onRelease then valLbl.TextColor3 = THEME.TextPrimary end
                        if isMouse then
                            local inset = GuiService:GetGuiInset()
                            updateFromX(UserInputService:GetMouseLocation().X - inset.X)
                            sliderConn = RunService.RenderStepped:Connect(function()
                                if isTornDown or not dragging then finishDrag(false); return end
                                if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                                    finishDrag(true)
                                    return
                                end
                                local curInset = GuiService:GetGuiInset()
                                updateFromX(UserInputService:GetMouseLocation().X - curInset.X)
                            end)
                        else
                            updateFromX(inp.Position.X)
                        end
                    elseif inp.UserInputType == Enum.UserInputType.MouseButton2 then
                        if value ~= initVal then apply(initVal, true, true) end
                    end
                end)
                valLbl.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton2 and value ~= initVal then apply(initVal, true, true) end
                end)
                track(UserInputService.InputChanged:Connect(function(inp)
                    if dragging and dragTouch and inp.UserInputType == Enum.UserInputType.Touch then updateFromX(inp.Position.X) end
                end))
                track(UserInputService.InputEnded:Connect(function(inp)
                    if dragging and ((not dragTouch and inp.UserInputType == Enum.UserInputType.MouseButton1) or (dragTouch and inp.UserInputType == Enum.UserInputType.Touch)) then
                        finishDrag(true)
                    end
                end))

                local lastClick = 0
                valLbl.Activated:Connect(function()
                    local now = tick()
                    if now - lastClick <= 0.45 then inputBox.Text = tostring(value); inputBox.Visible = true; valLbl.Visible = false; inputBox:CaptureFocus() end
                    lastClick = now
                end)
                inputBox.FocusLost:Connect(function(enter)
                    if enter then
                        local raw = (inputBox.Text or ""):gsub("%s+", "")
                        if suffix ~= "" and raw:sub(-#suffix) == suffix then raw = raw:sub(1, -#suffix - 1) end
                        local num = tonumber(raw)
                        if num then apply(num, true, true) end
                    end
                    inputBox.Visible, valLbl.Visible = false, true
                end)

                registerFlag(flag, { kind = "slider", default = initVal, get = function() return value end, apply = function(v) if type(v) == "number" then apply(v, true, true) end end })
                return { get = function() return value end, set = function(v) apply(v, false, false) end }
            end

            function groupApi:addInput(title, desc, placeholder, defaultText, onSubmit, flag)
                local w, initText = 144, defaultText or ""
                local box = makeInputBox(makeRow(title, desc, w + 20), { Size = UDim2.fromOffset(w, 28), Position = UDim2.new(1, -(w + 14), 0.5, -14), Text = initText, PlaceholderText = placeholder or "Type here...", TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2 })
                box.FocusLost:Connect(function(enter) if onSubmit then safeCall(title, onSubmit, box.Text, enter) end; if flag then scheduleAutoSave() end end)
                registerFlag(flag, { kind = "input", default = initText, get = function() return box.Text end, apply = function(v) if type(v) == "string" then box.Text = v; if onSubmit then safeCall(title, onSubmit, v, false) end end end })
                return { box = box, get = function() return box.Text end, set = function(t) box.Text = tostring(t or "") end }
            end

            function groupApi:addKeybind(title, desc, defaultKey, onChanged, onPressed, flag, kOpts)
                local w = 96
                local isHold = (kOpts and kOpts.mode == "hold")
                local entry = { key = defaultKey, callback = onPressed, onRelease = (isHold and kOpts.onRelease or nil), label = title }
                if onPressed or entry.onRelease then table.insert(keybindListeners, entry) end
                local btn, stroke = makePillButton(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), keyName(defaultKey), "default")
                local function checkConflict(kc)
                    if not kc then return end
                    if cfg.ToggleKey == kc and title ~= "Toggle UI Key" then
                        warn("[CoolGUI] Key '" .. kc.Name .. "' conflicts with Toggle UI Key.")
                        notify("Key Conflict", kc.Name .. " is already used by Toggle UI Key.", "warning", 3)
                        return
                    end
                    for _, other in ipairs(keybindListeners) do
                        if other ~= entry and other.key == kc then
                            warn("[CoolGUI] Key '" .. kc.Name .. "' conflicts with '" .. tostring(other.label) .. "'.")
                            notify("Key Conflict", kc.Name .. " is already bound to '" .. tostring(other.label) .. "'.", "warning", 3)
                            return
                        end
                    end
                end
                local bindConn = nil
                local function finish(newKey)
                    if bindConn then bindConn:Disconnect(); bindConn = nil end
                    if activeKeybindCancel then activeKeybindCancel = nil end
                    btn.Text = keyName(entry.key)
                    tween(stroke, { Color = THEME.BorderSoft, Transparency = THEME.BorderSoftAlpha }, 0.12)
                    if newKey ~= false then
                        entry.key = newKey; btn.Text = keyName(newKey)
                        checkConflict(newKey)
                        if onChanged then safeCall(title, onChanged, newKey) end
                        scheduleAutoSave()
                    end
                end
                btn.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton2 and not activeKeybindCancel then
                        local changed = (entry.key ~= defaultKey)
                        entry.key = defaultKey; btn.Text = keyName(defaultKey)
                        if changed then checkConflict(defaultKey) end
                        if onChanged then safeCall(title, onChanged, defaultKey) end
                        scheduleAutoSave()
                    end
                end)
                btn.Activated:Connect(function()
                    if activeKeybindCancel then activeKeybindCancel() end
                    btn.Text = "Press key..."
                    tween(stroke, { Color = THEME.Accent, Transparency = 0 }, 0.12)
                    activeKeybindCancel = function() finish(false) end
                    bindConn = UserInputService.InputBegan:Connect(function(inp, gp)
                        if gp or inp.UserInputType ~= Enum.UserInputType.Keyboard or inp.KeyCode == Enum.KeyCode.Unknown then return end
                        if inp.KeyCode == Enum.KeyCode.Escape or inp.KeyCode == Enum.KeyCode.Backspace then finish(nil) else finish(inp.KeyCode) end
                    end)
                end)
                registerFlag(flag, {
                    kind = "keybind", default = defaultKey and defaultKey.Name or "",
                    get = function() return entry.key and entry.key.Name or "" end,
                    apply = function(val)
                        local kc = nil
                        if type(val) == "string" and val ~= "" then
                            local ok, res = pcall(function() return Enum.KeyCode[val] end)
                            if ok then kc = res end
                        end
                        entry.key = kc; btn.Text = keyName(kc)
                        if onChanged then safeCall(title, onChanged, kc) end
                    end,
                })
                return { button = btn, get = function() return entry.key end, set = function(kc) entry.key = kc; btn.Text = keyName(kc) end }
            end

            function groupApi:addColorPicker(title, desc, defaultColor, onChanged, flag)
                local curCol = typeof(defaultColor) == "Color3" and defaultColor or Color3.fromRGB(58, 130, 246)
                local initHex = colorToHex(curCol)
                local row = makeRow(title, desc, 118)
                local btn = makePillButton(row, UDim2.fromOffset(96, 28), UDim2.new(1, -110, 0.5, -14), initHex, "default")
                btn.TextXAlignment = Enum.TextXAlignment.Left
                addPad(btn, 0, 8, 0, 32)
                local swatch = make("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, -25, 0.5, -9), BackgroundColor3 = curCol, BorderSizePixel = 0, ZIndex = 3 }, btn)
                addCorner(swatch, RADIUS.xs); addStroke(swatch, THEME.Border, 1, 0.7)
                local function applyColor(col, fire)
                    curCol = col; swatch.BackgroundColor3 = col; btn.Text = colorToHex(col)
                    if fire and onChanged then safeCall(title, onChanged, col) end
                    if fire then scheduleAutoSave() end
                end
                btn.Activated:Connect(function() openColorPicker(btn, curCol, function(c) applyColor(c, true) end) end)
                registerFlag(flag, {
                    kind = "color", default = initHex,
                    get = function() return colorToHex(curCol) end,
                    apply = function(v) local c = hexToColor(v); if c then applyColor(c, true) end end,
                })
                return { button = btn, get = function() return curCol end, set = function(c) if typeof(c) == "Color3" then applyColor(c, false) end end }
            end

            function groupApi:addNumberBox(title, desc, minVal, maxVal, defaultVal, onChanged, nOpts)
                local step = (nOpts and nOpts.step) or 1
                local flag = nOpts and (nOpts.flag or nOpts.id)
                local initVal = math.clamp(defaultVal or minVal or 0, minVal or -math.huge, maxVal or math.huge)
                local value = initVal
                local row = makeRow(title, desc, 134)
                local holder = make("Frame", { Size = UDim2.fromOffset(112, 28), Position = UDim2.new(1, -126, 0.5, -14), BackgroundTransparency = 1, ZIndex = 2 }, row)
                local minusBtn = makePillButton(holder, UDim2.fromOffset(26, 28), UDim2.fromOffset(0, 0), "-", "default")
                local plusBtn = makePillButton(holder, UDim2.fromOffset(26, 28), UDim2.new(1, -26, 0, 0), "+", "default")
                local box = makeInputBox(holder, { Size = UDim2.fromOffset(52, 28), Position = UDim2.fromOffset(30, 0), Text = tostring(value), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 })
                local function fmt(v) return step >= 1 and tostring(math.floor(v + 0.5)) or (string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "")) end
                local function apply(v, fire)
                    local snapped = math.floor((v / step) + 0.5) * step
                    value = math.clamp(snapped, minVal or -math.huge, maxVal or math.huge)
                    box.Text = fmt(value)
                    if fire and onChanged then safeCall(title, onChanged, value) end
                    if fire then scheduleAutoSave() end
                end
                minusBtn.Activated:Connect(function() apply(value - step, true) end)
                plusBtn.Activated:Connect(function() apply(value + step, true) end)
                box.FocusLost:Connect(function() local n = tonumber(box.Text); if n then apply(n, true) else box.Text = fmt(value) end end)
                registerFlag(flag, { kind = "number", default = initVal, get = function() return value end, apply = function(v) if type(v) == "number" then apply(v, true) end end })
                return { get = function() return value end, set = function(v) apply(v, false) end, box = box }
            end

            function groupApi:addProgressBar(title, desc, defaultPct, pOpts)
                local pct = math.clamp(tonumber(defaultPct) or 0, 0, 100)
                local row = makeRow(title, desc, 176)
                local valLbl = make("TextLabel", { Size = UDim2.fromOffset(48, 20), Position = UDim2.new(1, -166, 0.5, -10), BackgroundTransparency = 1, Text = tostring(math.floor(pct + 0.5)) .. "%", TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption, ZIndex = 2 }, row)
                local barBg = make("Frame", { Size = UDim2.fromOffset(102, 8), Position = UDim2.new(1, -114, 0.5, -4), BackgroundColor3 = THEME.ToggleOff, BorderSizePixel = 0, ZIndex = 2 }, row)
                addCorner(barBg, RADIUS.pill); bindSurface(barBg, "BackgroundColor3", "ToggleOff")
                local barCol = (pOpts and pOpts.color) or THEME.Accent
                local fill = make("Frame", { Size = UDim2.new(pct / 100, 0, 1, 0), BackgroundColor3 = barCol, BorderSizePixel = 0, ZIndex = 3 }, barBg)
                addCorner(fill, RADIUS.pill)
                local function set(v, label)
                    local n = tonumber(v) or 0
                    if pOpts and pOpts.normalized then n = n * 100 end
                    pct = math.clamp(n, 0, 100)
                    tween(fill, { Size = UDim2.new(pct / 100, 0, 1, 0) }, 0.2)
                    valLbl.Text = label and tostring(label) or (tostring(math.floor(pct + 0.5)) .. "%")
                end
                return { set = set, get = function() return pct end, frame = row }
            end

            function groupApi:addCopyRow(title, desc, valueOrFn, btnText)
                local label = btnText or "Copy"
                local w = math.clamp(#tostring(label) * 7 + 26, 72, 120)
                local btn, _, setStyle
                btn, _, setStyle = makePillButton(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), label, "default", function()
                    local text = (type(valueOrFn) == "function") and tostring(valueOrFn() or "") or tostring(valueOrFn or "")
                    if not fsClipboard then
                        notify("Clipboard Unavailable", "This executor cannot copy text.", "warning")
                        return
                    end
                    local ok = pcall(fsClipboard, text)
                    if ok then
                        btn.Text = "Copied!"
                        setStyle("success")
                        task.delay(1.4, function()
                            if not isTornDown and btn and btn.Parent then btn.Text = label; setStyle("default") end
                        end)
                    end
                end)
                return btn
            end

            function groupApi:addBanner(text, kind)
                local order, divWrap = nextRowSlot()
                local wrap = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order, Visible = expanded }, group)
                addPad(wrap, 8, 12, 8, 12)
                local function pal()
                    if kind == "success" then return THEME.SuccessTintBg, THEME.SuccessTintBorder, THEME.SuccessText
                    elseif kind == "warning" then return THEME.WarningTintBg, THEME.WarningTintBorder, THEME.WarningText
                    elseif kind == "danger" then return THEME.DangerTintBg, THEME.DangerTintBorder, THEME.DangerText end
                    return THEME.InputBg, THEME.BorderSoft, THEME.TextSecondary
                end
                local bg, sc, tc = pal()
                local box = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = bg, BorderSizePixel = 0 }, wrap)
                addCorner(box, RADIUS.md)
                local st = addStroke(box, sc, 1, kind and 0 or THEME.BorderSoftAlpha)
                addPad(box, 8, 11, 8, 11)
                local lbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = text or "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = tc, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body }, box)
                onThemeChange(function() local nbg, nsc, ntc = pal(); tween(box, { BackgroundColor3 = nbg }, 0.2); tween(st, { Color = nsc }, 0.2); lbl.TextColor3 = ntc end)
                table.insert(rowEntries, { obj = wrap, div = divWrap })
                registerGroupSearch(text, "", wrap)
                return lbl
            end

            function groupApi:addPlayerDropdown(title, desc, pOpts, onChanged, flag)
                pOpts = pOpts or {}
                local excludeSelf = (pOpts.excludeSelf == true)
                local includeNone = (pOpts.includeNone == true)
                local fmtMode = pOpts.displayFormat or "both"
                local function buildList()
                    local items = {}
                    if includeNone then table.insert(items, { label = "None", player = nil }) end
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if not (excludeSelf and plr == LocalPlayer) then
                            local lbl = (fmtMode == "name" and plr.Name) or (fmtMode == "display" and plr.DisplayName) or (plr.DisplayName == plr.Name and plr.Name or (plr.DisplayName .. " (@" .. plr.Name .. ")"))
                            table.insert(items, { label = lbl, player = plr, name = plr.Name })
                        end
                    end
                    return items
                end
                local drop = groupApi:addDropdown(title, desc, buildList(), 1, function(opt, idx)
                    if onChanged then safeCall(title, onChanged, opt and opt.player or nil, opt, idx) end
                end, flag)
                local function refresh()
                    if isTornDown then return end
                    local cur = drop.get()
                    local keepName = cur and cur.name
                    local updated = buildList()
                    local idx = 1
                    if keepName then
                        for i, it in ipairs(updated) do if it.name == keepName then idx = i; break end end
                    end
                    drop.setOptions(updated, idx)
                end
                track(Players.PlayerAdded:Connect(refresh))
                track(Players.PlayerRemoving:Connect(function() task.defer(refresh) end))
                return drop
            end

            function groupApi:addStatGrid(items, cols)
                local colCount, list, gap = math.clamp(cols or 2, 1, 3), items or {}, 8
                local order, divWrap = nextRowSlot()
                local wrap = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order, Visible = expanded }, group)
                addPad(wrap, 10, 12, 10, 12)
                make("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }, wrap)
                local labels, searchParts, rowFrame = {}, {}, nil
                local tileW = UDim2.new(1 / colCount, -math.ceil((gap * (colCount - 1)) / colCount), 1, 0)
                for i, spec in ipairs(list) do
                    if (i - 1) % colCount == 0 then
                        rowFrame = make("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, LayoutOrder = math.ceil(i / colCount) }, wrap)
                        make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }, rowFrame)
                    end
                    local tile = make("Frame", { Size = tileW, BackgroundColor3 = THEME.InputBg, BorderSizePixel = 0, LayoutOrder = ((i - 1) % colCount) + 1 }, rowFrame)
                    addCorner(tile, 8); addStroke(tile, THEME.BorderSoft, 1); addPad(tile, 7, 10, 7, 10)
                    bindSurface(tile, "BackgroundColor3", "InputBg")
                    make("TextLabel", { Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, Text = string.upper(tostring(spec.label or spec.id or "")), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansBold, TextSize = FONT.micro }, tile)
                    local vLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 14), BackgroundTransparency = 1, Text = tostring(spec.value or "--"), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = spec.color or THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = 13 }, tile)
                    local id = spec.id or spec.label
                    if id then labels[id] = vLbl end
                    table.insert(searchParts, tostring(spec.label or id or ""))
                end
                table.insert(rowEntries, { obj = wrap, div = divWrap })
                registerGroupSearch(table.concat(searchParts, " / "), headerTitle or "Stats", wrap)
                return {
                    frame = wrap,
                    set = function(id, val, color) local l = labels[id]; if l then l.Text = tostring(val); if color then l.TextColor3 = color end end end,
                    setMany = function(map) for id, val in pairs(map) do local l = labels[id]; if l then l.Text = tostring(val) end end end,
                }
            end

            function groupApi:addLabel(text, color)
                local order, divWrap = nextRowSlot()
                local wrap = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order, Visible = expanded }, group)
                addPad(wrap, 9, 14, 10, 14)
                local lbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = text or "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = color or THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = 12 }, wrap)
                table.insert(rowEntries, { obj = wrap, div = divWrap })
                registerGroupSearch(text, "", wrap)
                return lbl
            end

            return groupApi
        end

        function pageApi:addConfigGroup(headerTitle, defaultExpanded)
            local cfgGroup = pageApi:addGroup(headerTitle or "Configs", defaultExpanded)
            local list = UI:listConfigs()
            local nameInput = nil
            local profileDrop = cfgGroup:addDropdown("Saved Profile", "Pick a saved profile from disk.", list, table.find(list, activeProfile) or 1, function(choice)
                if nameInput then nameInput.set(choice) end
            end)
            nameInput = cfgGroup:addInput("Profile Name", "Name used when saving or loading.", "default", activeProfile, nil)
            cfgGroup:addButtonRow("Actions", "Save, load, delete, or reset profile.", {
                { text = "Save", style = "success", width = 50, callback = function()
                    local ok, res = UI:saveConfig(nameInput.get())
                    notify(ok and "Config Saved" or "Save Failed", ok and ("Saved profile '" .. res .. "'.") or res, ok and "success" or "danger")
                    if ok then UI:setStatus("Saved: " .. res, "success") end
                end },
                { text = "Load", style = "accent", width = 50, callback = function()
                    local ok, res = UI:loadConfig(nameInput.get())
                    notify(ok and "Config Loaded" or "Load Failed", ok and ("Loaded profile '" .. res .. "'.") or res, ok and "info" or "danger")
                    if ok then UI:setStatus("Loaded: " .. res, "success") end
                end },
                { text = "Del", style = "danger", width = 48, onCreated = function(b)
                    makeArmable(b, "Del", "Sure?", function()
                        local ok, res = UI:deleteConfig(nameInput.get())
                        notify(ok and "Config Deleted" or "Delete Failed", ok and ("Deleted profile '" .. res .. "'.") or res, ok and "warning" or "danger")
                    end)
                end },
                { text = "Reset", style = "default", width = 52, callback = function()
                    UI:confirm("Reset Settings?", "This restores all flagged controls back to their default values.", function()
                        UI:resetConfig()
                        notify("Config Reset", "Restored all flagged settings to defaults.", "info")
                        UI:setStatus("Settings reset")
                    end, { confirmText = "Reset", style = "danger" })
                end },
            })
            cfgGroup:addButtonRow("Share", "Export or import config JSON.", {
                { text = "Export", style = "default", width = 62, callback = function()
                    local ok, res = UI:exportConfig()
                    if ok then notify("Config Exported", fsClipboard and "JSON copied to clipboard." or "Exported (clipboard unavailable).", fsClipboard and "success" or "info")
                    else notify("Export Failed", res, "danger") end
                end },
                { text = "Import", style = "default", width = 62, callback = function()
                    UI:prompt("Import Config", "Paste JSON config...", function(txt)
                        local ok, res = UI:importConfig(txt)
                        notify(ok and "Config Imported" or "Import Failed", res, ok and "success" or "danger")
                    end, { confirmText = "Import", style = "accent", message = "Applies saved settings from a JSON string." })
                end },
            })
            local autoToggle = cfgGroup:addToggle("Auto-Load on Run", "Loads the last active profile automatically on startup.", autoLoadEnabled, function(on)
                local ok, err = UI:setAutoLoad(on, nameInput.get())
                if not ok then notify(err and "Auto-Load" or "Auto-Load Unavailable", err or "Executor cannot write files.", "warning") end
            end)
            cfgGroup:addLabel(fsWrite and ("Folder: " .. cfgDir .. "/  •  Del requires two clicks.") or "File saving unavailable in this environment.", THEME.TextMuted)
            table.insert(configListeners, function()
                local refreshed = UI:listConfigs()
                profileDrop.setOptions(refreshed, table.find(refreshed, activeProfile) or 1)
                nameInput.set(activeProfile)
                autoToggle.set(autoLoadEnabled)
            end)
            return cfgGroup
        end

        function pageApi:addSettingsPreset(sOpts)
            sOpts = sOpts or {}
            local uiGroup = pageApi:addGroup(sOpts.title or "Interface", true)
            local themeDrop = uiGroup:addDropdown("Theme", "Switch dark shades across the entire GUI.", THEME_NAMES, table.find(THEME_NAMES, activeThemeName) or 1, function(name)
                UI:setTheme(name)
                UI:setStatus("Theme: " .. name)
                if sOpts.onTheme then safeCall("onTheme", sOpts.onTheme, name) end
            end, "uiTheme")
            local scaleSlider = uiGroup:addSlider("UI Scale", "Applies on release (double-click to type, right-click to reset).", 75, 135, math.floor(uiScale * 100 + 0.5), nil, {
                step = 5,
                suffix = "%",
                onRelease = function(pct) UI:setScale(pct / 100) end,
            })
            local toggleKeybind = uiGroup:addKeybind("Toggle UI Key", "Click to rebind (Esc / Backspace clears).", UI:getToggleKey(), function(kc)
                UI:setToggleKey(kc)
                notify("Keybind Updated", kc and ("Toggle key set to " .. kc.Name) or "Toggle key cleared (use floating pill to restore).", "info")
            end, nil, "toggleKey")
            if sOpts.toastPreview then
                uiGroup:addButtonRow("Toast Preview", "Test glass toast notification styles.", {
                    { text = "Info",  style = "default", callback = function() notify("Info", "Neutral notification.", "info") end },
                    { text = "OK",    style = "success", callback = function() notify("Success", "Everything worked.", "success") end },
                    { text = "Warn",  style = "warning", callback = function() notify("Warning", "Heads up.", "warning") end },
                    { text = "Error", style = "danger",  callback = function() notify("Error", "Something failed.", "danger") end },
                })
            end
            uiGroup:addButtonRow("Window Actions", "Quick UI controls.", {
                { text = "Center", style = "default", callback = function() UI:resetWindow() end },
                { text = "Hide",   style = "default", callback = function() UI:setVisible(false) end },
                { text = "Unload", style = "danger",  callback = function() UI:destroy() end },
            })
            local cfgGroup = (sOpts.configs ~= false) and pageApi:addConfigGroup(sOpts.configTitle or "Configs", true) or nil
            return { interfaceGroup = uiGroup, configGroup = cfgGroup, themeDropdown = themeDrop, scaleSlider = scaleSlider, toggleKeybind = toggleKeybind }
        end

        return pageApi
    end

    -- Teardown hook
    teardownAll = function()
        if isTornDown then return end
        isTornDown = true
        stopMotion(false); cancelWindowTweens(); closeDropdown(); closeColorPicker(); hideTooltip(); closeConfirm(); closePrompt()
        autoSaveToken += 1
        if activeKeybindCancel then activeKeybindCancel() end
        for _, fn in ipairs(unloadHooks) do pcall(fn) end
        for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
        if globalEnv._CoolGUI_Teardown == teardownAll then globalEnv._CoolGUI_Teardown = nil end
    end
    globalEnv._CoolGUI_Teardown = teardownAll

    return UI
end

return CoolGUI
