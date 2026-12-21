-- Cool GUI
-- Minimal Obsidian / Tekkit Dark Glass UI template extracted from spts-testing.
-- Features: draggable window, minimize/maximize/two-click close, RightShift toggle,
-- collapsible sidebar categories, collapsible groups, floating dropdowns, and clean teardown.

local Players = game:GetService("Players")
if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- === CONFIG ===
local CONFIG = {
    GuiName   = "CoolGUI",
    Title     = "Cool GUI",
    Subtitle  = "Template  |  RShift to hide",
    Version   = "v1.0",
    Glyph     = "C",
    ToggleKey = Enum.KeyCode.RightShift,
    Width     = 684,
    Height    = 512,
    Status    = "Ready",
}

-- === THEME (Obsidian / Tekkit Dark Glass) ===
local THEME = {
    ShellBg           = Color3.fromRGB(14, 15, 17),
    PanelBg           = Color3.fromRGB(19, 20, 23),
    GroupBg           = Color3.fromRGB(27, 28, 32),
    RowHover          = Color3.fromRGB(34, 36, 41),
    PillBg            = Color3.fromRGB(38, 40, 46),
    InputBg           = Color3.fromRGB(17, 18, 21),
    Border            = Color3.new(1, 1, 1),
    BorderAlpha       = 0.89,
    BorderSoft        = Color3.new(1, 1, 1),
    BorderSoftAlpha   = 0.93,
    DividerAlpha      = 0.93,
    ScrollBar         = Color3.fromRGB(64, 67, 76),
    ToggleOn          = Color3.fromRGB(48, 205, 102),
    ToggleOff         = Color3.fromRGB(68, 70, 76),
    KnobColor         = Color3.new(1, 1, 1),
    SliderBlue        = Color3.fromRGB(58, 130, 246),
    AccentBg          = Color3.fromRGB(54, 114, 224),
    AccentBorder      = Color3.fromRGB(110, 162, 255),
    SuccessTintBg     = Color3.fromRGB(22, 42, 31),
    SuccessTintBorder = Color3.fromRGB(48, 110, 76),
    SuccessText       = Color3.fromRGB(116, 226, 162),
    Danger            = Color3.fromRGB(150, 40, 40),
    DangerTintBg      = Color3.fromRGB(44, 24, 28),
    DangerTintBorder  = Color3.fromRGB(108, 48, 56),
    DangerText        = Color3.fromRGB(240, 128, 134),
    TextPrimary       = Color3.fromRGB(242, 243, 245),
    TextSecondary     = Color3.fromRGB(154, 159, 169),
    TextMuted         = Color3.fromRGB(110, 114, 124),
}

-- === CLEANUP PREVIOUS INSTANCE ===
local globalEnv = (type(getgenv) == "function" and getgenv()) or _G
if type(globalEnv._CoolGUI_Teardown) == "function" then
    pcall(globalEnv._CoolGUI_Teardown)
    globalEnv._CoolGUI_Teardown = nil
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = PlayerGui:FindFirstChild(CONFIG.GuiName)
if oldGui then oldGui:Destroy() end

local connections = {}
local function track(conn)
    table.insert(connections, conn)
    return conn
end

local isTornDown = false
local teardownAll = nil

-- === HELPERS ===
local function tween(obj, props, dur)
    TweenService:Create(
        obj,
        TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        props
    ):Play()
end

local function addCorner(inst, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = inst
    return c
end

local function addStroke(inst, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    local col = color or THEME.Border
    s.Color = col
    s.Thickness = thickness or 1
    if transparency ~= nil then
        s.Transparency = transparency
    elseif col == THEME.Border then
        s.Transparency = THEME.BorderAlpha
    elseif col == THEME.BorderSoft then
        s.Transparency = THEME.BorderSoftAlpha
    else
        s.Transparency = 0
    end
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

local function addPad(inst, t, r, b, l)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, t or 8)
    p.PaddingRight = UDim.new(0, r or t or 8)
    p.PaddingBottom = UDim.new(0, b or t or 8)
    p.PaddingLeft = UDim.new(0, l or r or t or 8)
    p.Parent = inst
    return p
end

local function optionLabel(opt)
    if type(opt) == "table" then
        return tostring(opt.label or opt[1] or "")
    end
    return tostring(opt)
end

-- === SCREEN GUI & WINDOW SHELL ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = CONFIG.GuiName
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui
track(ScreenGui.Destroying:Connect(function()
    if teardownAll then teardownAll() end
end))

-- Integer-snapped wrapper prevents 0.5px Windows viewport blur
local WIN_W, WIN_H = CONFIG.Width, CONFIG.Height
local Root = Instance.new("Frame")
Root.Name = "MainRoot"
Root.AnchorPoint = Vector2.new(0, 0)
Root.Size = UDim2.fromOffset(WIN_W, WIN_H)
do
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    Root.Position = UDim2.fromOffset(
        math.floor((vp.X - WIN_W) / 2),
        math.floor((vp.Y - WIN_H) / 2)
    )
end
Root.BackgroundTransparency = 1
Root.Parent = ScreenGui

local function makeShadowLayer(pad, radius, trans)
    local sh = Instance.new("Frame")
    sh.Size = UDim2.new(1, pad * 2, 1, pad * 2)
    sh.Position = UDim2.fromOffset(-pad, -pad)
    sh.BackgroundColor3 = Color3.new(0, 0, 0)
    sh.BackgroundTransparency = trans
    sh.BorderSizePixel = 0
    sh.ZIndex = 1
    sh.Parent = Root
    addCorner(sh, radius)
end
makeShadowLayer(5, 16, 0.74)
makeShadowLayer(12, 22, 0.90)

local Window = Instance.new("Frame")
Window.Name = "MainWindow"
Window.Size = UDim2.new(1, 0, 1, 0)
Window.BackgroundColor3 = THEME.ShellBg
Window.BackgroundTransparency = 0.14
Window.BorderSizePixel = 0
Window.ClipsDescendants = false
Window.ZIndex = 2
Window.Parent = Root
addCorner(Window, 12)
addStroke(Window, THEME.Border, 1, THEME.BorderAlpha)

-- === FLOATING DROPDOWN OVERLAY ===
local DropdownBackdrop = Instance.new("TextButton")
DropdownBackdrop.Name = "DropdownBackdrop"
DropdownBackdrop.Size = UDim2.new(1, 0, 1, 0)
DropdownBackdrop.BackgroundTransparency = 1
DropdownBackdrop.Text = ""
DropdownBackdrop.ZIndex = 20
DropdownBackdrop.Visible = false
DropdownBackdrop.Parent = ScreenGui

local DropdownPanel = Instance.new("Frame")
DropdownPanel.Name = "DropdownPanel"
DropdownPanel.BackgroundColor3 = THEME.GroupBg
DropdownPanel.BorderSizePixel = 0
DropdownPanel.ZIndex = 21
DropdownPanel.Visible = false
DropdownPanel.ClipsDescendants = true
DropdownPanel.Parent = ScreenGui
addCorner(DropdownPanel, 8)
addStroke(DropdownPanel, THEME.Border, 1, THEME.BorderAlpha)

local DropdownScroll = Instance.new("ScrollingFrame")
DropdownScroll.Size = UDim2.new(1, 0, 1, 0)
DropdownScroll.BackgroundTransparency = 1
DropdownScroll.BorderSizePixel = 0
DropdownScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
DropdownScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
DropdownScroll.ScrollBarThickness = 3
DropdownScroll.ScrollBarImageColor3 = THEME.ScrollBar
DropdownScroll.ZIndex = 22
DropdownScroll.Parent = DropdownPanel
addPad(DropdownScroll, 5, 5, 5, 5)

local DropdownLayout = Instance.new("UIListLayout")
DropdownLayout.Padding = UDim.new(0, 2)
DropdownLayout.SortOrder = Enum.SortOrder.LayoutOrder
DropdownLayout.Parent = DropdownScroll

local activeDropdownBtn = nil
local function closeDropdown()
    DropdownBackdrop.Visible = false
    DropdownPanel.Visible = false
    activeDropdownBtn = nil
end
DropdownBackdrop.Activated:Connect(closeDropdown)

local function openDropdown(anchorBtn, options, isSelectedFn, onSelect, minWidth, multiMode)
    if activeDropdownBtn == anchorBtn and DropdownPanel.Visible then
        closeDropdown()
        return
    end
    activeDropdownBtn = anchorBtn

    for _, child in ipairs(DropdownScroll:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end

    for i, opt in ipairs(options) do
        local isSel = isSelectedFn and isSelectedFn(i, opt) or false

        local itemBtn = Instance.new("TextButton")
        itemBtn.Size = UDim2.new(1, 0, 0, 28)
        itemBtn.BackgroundColor3 = isSel and THEME.PillBg or THEME.GroupBg
        itemBtn.BackgroundTransparency = isSel and 0.15 or 1
        itemBtn.Text = optionLabel(opt)
        itemBtn.TextXAlignment = Enum.TextXAlignment.Left
        itemBtn.TextTruncate = Enum.TextTruncate.AtEnd
        itemBtn.TextColor3 = isSel and THEME.TextPrimary or THEME.TextSecondary
        itemBtn.Font = Enum.Font.BuilderSansMedium
        itemBtn.TextSize = 12
        itemBtn.AutoButtonColor = false
        itemBtn.LayoutOrder = i
        itemBtn.ZIndex = 23
        itemBtn.Parent = DropdownScroll
        addCorner(itemBtn, 6)
        addPad(itemBtn, 0, 20, 0, 10)

        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 6, 0, 6)
        dot.Position = UDim2.new(1, 6, 0.5, -3)
        dot.BackgroundColor3 = THEME.ToggleOn
        dot.BorderSizePixel = 0
        dot.ZIndex = 24
        dot.Visible = isSel
        dot.Parent = itemBtn
        addCorner(dot, 3)

        itemBtn.MouseEnter:Connect(function()
            tween(itemBtn, {
                BackgroundColor3 = THEME.RowHover,
                BackgroundTransparency = 0.1,
                TextColor3 = THEME.TextPrimary,
            }, 0.08)
        end)
        itemBtn.MouseLeave:Connect(function()
            local curSel = isSelectedFn and isSelectedFn(i, opt) or false
            tween(itemBtn, {
                BackgroundColor3 = curSel and THEME.PillBg or THEME.GroupBg,
                BackgroundTransparency = curSel and 0.15 or 1,
                TextColor3 = curSel and THEME.TextPrimary or THEME.TextSecondary,
            }, 0.08)
        end)
        itemBtn.Activated:Connect(function()
            if multiMode then
                onSelect(i, opt)
                local curSel = isSelectedFn and isSelectedFn(i, opt) or false
                dot.Visible = curSel
                itemBtn.BackgroundColor3 = curSel and THEME.PillBg or THEME.GroupBg
                itemBtn.BackgroundTransparency = curSel and 0.15 or 1
                itemBtn.TextColor3 = curSel and THEME.TextPrimary or THEME.TextSecondary
            else
                closeDropdown()
                onSelect(i, opt)
            end
        end)
    end

    local rowH, gap = 28, 2
    local contentH = (#options * rowH) + (math.max(0, #options - 1) * gap) + 10
    local menuH = math.min(contentH, 210)
    local menuW = math.max(anchorBtn.AbsoluteSize.X, minWidth or 154)

    local guiPos = ScreenGui.AbsolutePosition
    local guiSize = ScreenGui.AbsoluteSize
    local ax = anchorBtn.AbsolutePosition.X + anchorBtn.AbsoluteSize.X - menuW
    local ay = anchorBtn.AbsolutePosition.Y + anchorBtn.AbsoluteSize.Y + 4

    local winBottom = Root.AbsolutePosition.Y + Root.AbsoluteSize.Y - 8
    local maxBottom = math.min(winBottom, guiPos.Y + guiSize.Y - 8)
    if ay + menuH > maxBottom and (anchorBtn.AbsolutePosition.Y - menuH - 4) >= guiPos.Y + 4 then
        ay = anchorBtn.AbsolutePosition.Y - menuH - 4
    end
    ax = math.clamp(ax, guiPos.X + 4, guiPos.X + guiSize.X - menuW - 4)

    DropdownScroll.CanvasPosition = Vector2.zero
    local openUp = ay < anchorBtn.AbsolutePosition.Y
    local finalX, finalY = math.floor(ax - guiPos.X), math.floor(ay - guiPos.Y)
    DropdownPanel.Size = UDim2.fromOffset(math.floor(menuW), 0)
    DropdownPanel.Position = UDim2.fromOffset(finalX, openUp and (finalY + math.floor(menuH)) or finalY)
    DropdownBackdrop.Visible = true
    DropdownPanel.Visible = true
    tween(DropdownPanel, {
        Size = UDim2.fromOffset(math.floor(menuW), math.floor(menuH)),
        Position = UDim2.fromOffset(finalX, finalY),
    }, 0.12)
end

-- === VISIBILITY TOGGLE (RightShift) ===
local rootScale = Instance.new("UIScale")
rootScale.Parent = Root

local function setVisible(show)
    closeDropdown()
    if show then
        rootScale.Scale = 0.94
        Root.Visible = true
        tween(rootScale, { Scale = 1 }, 0.16)
    else
        Root.Visible = false
        rootScale.Scale = 1
    end
end

track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == CONFIG.ToggleKey then
        setVisible(not Root.Visible)
    end
end))

-- === HEADER (BRAND, DRAG, WINDOW CONTROLS) ===
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 52)
Header.BackgroundTransparency = 1
Header.Active = true
Header.Parent = Window

local BrandGlyph = Instance.new("TextLabel")
BrandGlyph.Size = UDim2.new(0, 28, 0, 32)
BrandGlyph.Position = UDim2.new(0, 14, 0.5, -16)
BrandGlyph.BackgroundTransparency = 1
BrandGlyph.Text = CONFIG.Glyph
BrandGlyph.TextColor3 = THEME.TextSecondary
BrandGlyph.Font = Enum.Font.Merriweather
BrandGlyph.TextSize = 20
BrandGlyph.Parent = Header

local TitleRow = Instance.new("Frame")
TitleRow.Size = UDim2.new(1, -170, 0, 18)
TitleRow.Position = UDim2.new(0, 48, 0, 10)
TitleRow.BackgroundTransparency = 1
TitleRow.Parent = Header

local TitleRowLayout = Instance.new("UIListLayout")
TitleRowLayout.FillDirection = Enum.FillDirection.Horizontal
TitleRowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TitleRowLayout.Padding = UDim.new(0, 8)
TitleRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
TitleRowLayout.Parent = TitleRow

local TitleLbl = Instance.new("TextLabel")
TitleLbl.AutomaticSize = Enum.AutomaticSize.X
TitleLbl.Size = UDim2.new(0, 0, 1, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = CONFIG.Title
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.TextColor3 = THEME.TextPrimary
TitleLbl.Font = Enum.Font.BuilderSansBold
TitleLbl.TextSize = 14
TitleLbl.LayoutOrder = 1
TitleLbl.Parent = TitleRow

local VersionBadge = Instance.new("TextLabel")
VersionBadge.AutomaticSize = Enum.AutomaticSize.X
VersionBadge.Size = UDim2.new(0, 0, 0, 20)
VersionBadge.BackgroundColor3 = THEME.GroupBg
VersionBadge.BackgroundTransparency = 0.15
VersionBadge.Text = CONFIG.Version
VersionBadge.TextColor3 = THEME.TextPrimary
VersionBadge.Font = Enum.Font.BuilderSansMedium
VersionBadge.TextSize = 11
VersionBadge.LayoutOrder = 2
VersionBadge.Parent = TitleRow
addCorner(VersionBadge, 6)
addStroke(VersionBadge, THEME.BorderSoft, 1)
addPad(VersionBadge, 0, 8, 0, 8)

local SubLbl = Instance.new("TextLabel")
SubLbl.Size = UDim2.new(1, -170, 0, 14)
SubLbl.Position = UDim2.new(0, 48, 0, 29)
SubLbl.BackgroundTransparency = 1
SubLbl.Text = CONFIG.Subtitle
SubLbl.TextXAlignment = Enum.TextXAlignment.Left
SubLbl.TextColor3 = THEME.TextMuted
SubLbl.Font = Enum.Font.BuilderSans
SubLbl.TextSize = 11
SubLbl.Parent = Header

-- Smooth drag + maximize state
local winMaximized = false
local draggingWin = false
local dragStart, startPos, dragConn, dragTouch = nil, nil, nil, false

local function placeWindowAt(delta)
    local vp = ScreenGui.AbsoluteSize
    local w = Root.AbsoluteSize.X
    local nx = math.clamp(startPos.X.Offset + math.floor(delta.X + 0.5), 80 - w, math.max(0, vp.X - 80))
    local ny = math.clamp(startPos.Y.Offset + math.floor(delta.Y + 0.5), 0, math.max(0, vp.Y - 52))
    Root.Position = UDim2.fromOffset(nx, ny)
end

local function stopWinDrag()
    draggingWin = false
    if dragConn then
        dragConn:Disconnect()
        dragConn = nil
    end
end

local function makeHeaderBtn(name, xOff)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.new(0, 30, 0, 30)
    b.Position = UDim2.new(1, xOff, 0.5, -15)
    b.BackgroundColor3 = THEME.PillBg
    b.BackgroundTransparency = 1
    b.Text = ""
    b.AutoButtonColor = false
    b.Parent = Header
    addCorner(b, 7)
    return b
end

-- Minimize button (horizontal line)
local MinBtn = makeHeaderBtn("MinBtn", -108)
local minLine = Instance.new("Frame")
minLine.AnchorPoint = Vector2.new(0.5, 0.5)
minLine.Position = UDim2.fromScale(0.5, 0.5)
minLine.Size = UDim2.fromOffset(11, 1)
minLine.BackgroundColor3 = THEME.TextSecondary
minLine.BorderSizePixel = 0
minLine.Parent = MinBtn

MinBtn.MouseEnter:Connect(function()
    tween(MinBtn, { BackgroundTransparency = 0.25 })
    tween(minLine, { BackgroundColor3 = THEME.TextPrimary })
end)
MinBtn.MouseLeave:Connect(function()
    tween(MinBtn, { BackgroundTransparency = 1 })
    tween(minLine, { BackgroundColor3 = THEME.TextSecondary })
end)
MinBtn.Activated:Connect(function()
    setVisible(false)
end)

-- Maximize button (outlined square)
local MaxBtn = makeHeaderBtn("MaxBtn", -74)
local maxBox = Instance.new("Frame")
maxBox.AnchorPoint = Vector2.new(0.5, 0.5)
maxBox.Position = UDim2.fromScale(0.5, 0.5)
maxBox.Size = UDim2.fromOffset(10, 10)
maxBox.BackgroundTransparency = 1
maxBox.Parent = MaxBtn
local maxStroke = addStroke(maxBox, THEME.TextSecondary, 1, 0)

MaxBtn.MouseEnter:Connect(function()
    tween(MaxBtn, { BackgroundTransparency = 0.25 })
    tween(maxStroke, { Color = THEME.TextPrimary })
end)
MaxBtn.MouseLeave:Connect(function()
    tween(MaxBtn, { BackgroundTransparency = 1 })
    tween(maxStroke, { Color = THEME.TextSecondary })
end)

local restorePos = nil
local function toggleMaximize()
    closeDropdown()
    stopWinDrag()
    local vp = ScreenGui.AbsoluteSize
    if not winMaximized then
        restorePos = Root.Position
        local w = math.floor(math.clamp(vp.X * 0.88, WIN_W, 1400))
        local h = math.floor(math.clamp(vp.Y * 0.88, WIN_H, 900))
        winMaximized = true
        tween(Root, {
            Size = UDim2.fromOffset(w, h),
            Position = UDim2.fromOffset(math.floor((vp.X - w) / 2), math.floor((vp.Y - h) / 2)),
        }, 0.22)
        maxBox.Size = UDim2.fromOffset(9, 9)
    else
        winMaximized = false
        local rx = restorePos and math.clamp(restorePos.X.Offset, 80 - WIN_W, math.max(0, vp.X - 80)) or math.floor((vp.X - WIN_W) / 2)
        local ry = restorePos and math.clamp(restorePos.Y.Offset, 0, math.max(0, vp.Y - 52)) or math.floor((vp.Y - WIN_H) / 2)
        tween(Root, {
            Size = UDim2.fromOffset(WIN_W, WIN_H),
            Position = UDim2.fromOffset(rx, ry),
        }, 0.22)
        maxBox.Size = UDim2.fromOffset(10, 10)
    end
end
MaxBtn.Activated:Connect(toggleMaximize)

-- Close button (two-click confirm prevents accidental unload)
local CloseBtn = makeHeaderBtn("CloseBtn", -40)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = THEME.TextSecondary
CloseBtn.Font = Enum.Font.BuilderSansMedium
CloseBtn.TextSize = 15

local armedUntil = 0
CloseBtn.MouseEnter:Connect(function()
    tween(CloseBtn, { BackgroundTransparency = 0.25, TextColor3 = THEME.DangerText })
end)
CloseBtn.MouseLeave:Connect(function()
    if tick() < armedUntil then return end
    tween(CloseBtn, { BackgroundTransparency = 1, TextColor3 = THEME.TextSecondary })
end)
CloseBtn.Activated:Connect(function()
    if tick() < armedUntil then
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
    SubLbl.Text = "Click again to close  |  RShift hides"
    task.delay(3, function()
        if tick() >= armedUntil and CloseBtn.Parent then
            CloseBtn.Text = "X"
            tween(CloseBtn, {
                BackgroundTransparency = 1,
                BackgroundColor3 = THEME.PillBg,
                TextColor3 = THEME.TextSecondary,
            }, 0.15)
            SubLbl.Text = CONFIG.Subtitle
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
            stopWinDrag()
            draggingWin, dragTouch = true, false
            dragStart = UserInputService:GetMouseLocation()
            startPos = Root.Position
            dragConn = RunService.RenderStepped:Connect(function()
                if not draggingWin then return end
                placeWindowAt(UserInputService:GetMouseLocation() - dragStart)
            end)
        elseif inp.UserInputType == Enum.UserInputType.Touch then
            if winMaximized then return end
            closeDropdown()
            stopWinDrag()
            draggingWin, dragTouch = true, true
            dragStart = inp.Position
            startPos = Root.Position
        end
    end)
    track(UserInputService.InputChanged:Connect(function(inp)
        if draggingWin and dragTouch and inp.UserInputType == Enum.UserInputType.Touch then
            placeWindowAt(inp.Position - dragStart)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(inp)
        if draggingWin and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            stopWinDrag()
        end
    end))
end

-- === SIDEBAR & CONTENT AREA ===
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 154, 1, -52)
Sidebar.Position = UDim2.new(0, 0, 0, 52)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = Window

local SideList = Instance.new("ScrollingFrame")
SideList.Size = UDim2.new(1, 0, 1, -48)
SideList.BackgroundTransparency = 1
SideList.BorderSizePixel = 0
SideList.AutomaticCanvasSize = Enum.AutomaticSize.Y
SideList.CanvasSize = UDim2.new(0, 0, 0, 0)
SideList.ScrollBarThickness = 2
SideList.ScrollBarImageColor3 = THEME.ScrollBar
SideList.Parent = Sidebar
addPad(SideList, 6, 10, 8, 12)

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 3)
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
SideLayout.Parent = SideList

local SideFooter = Instance.new("TextLabel")
SideFooter.Size = UDim2.new(1, -22, 0, 28)
SideFooter.Position = UDim2.new(0, 12, 1, -38)
SideFooter.BackgroundColor3 = THEME.GroupBg
SideFooter.BackgroundTransparency = 0.35
SideFooter.Text = CONFIG.Status
SideFooter.TextColor3 = THEME.TextSecondary
SideFooter.Font = Enum.Font.BuilderSansMedium
SideFooter.TextSize = 11
SideFooter.TextTruncate = Enum.TextTruncate.AtEnd
SideFooter.Parent = Sidebar
addCorner(SideFooter, 7)
addStroke(SideFooter, THEME.BorderSoft, 1)

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -164, 1, -60)
ContentArea.Position = UDim2.new(0, 156, 0, 52)
ContentArea.BackgroundColor3 = THEME.PanelBg
ContentArea.BackgroundTransparency = 0.03
ContentArea.BorderSizePixel = 0
ContentArea.Parent = Window
addCorner(ContentArea, 10)
addStroke(ContentArea, THEME.BorderSoft, 1)

-- === UI BUILDER API ===
local UI = {
    ScreenGui = ScreenGui,
    Theme = THEME,
}

local navOrder = 0
local function nextNavOrder()
    navOrder += 1
    return navOrder
end

local tabs = {}
local activeTab = nil

function UI:setVisible(show)
    setVisible(show)
end

function UI:setStatus(text)
    SideFooter.Text = tostring(text)
end

function UI:destroy()
    if teardownAll then teardownAll() end
    if ScreenGui.Parent then ScreenGui:Destroy() end
end

local function selectTab(tabObj)
    closeDropdown()
    activeTab = tabObj
    for _, t in ipairs(tabs) do
        local isSel = (t == tabObj)
        if isSel and not t.page.Visible then
            t.page.Position = UDim2.fromOffset(0, 8)
            t.page.Visible = true
            tween(t.page, { Position = UDim2.fromOffset(0, 0) }, 0.16)
        else
            t.page.Visible = isSel
        end
        tween(t.btn, {
            BackgroundColor3 = isSel and THEME.PillBg or THEME.ShellBg,
            BackgroundTransparency = isSel and 0.12 or 1,
        }, 0.14)
        tween(t.label, {
            TextColor3 = isSel and THEME.TextPrimary or THEME.TextSecondary,
        }, 0.14)
        t.stroke.Transparency = 1
    end
end

function UI:addCategory(title)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 22)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.LayoutOrder = nextNavOrder()
    btn.Parent = SideList

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -18, 1, 0)
    lbl.Position = UDim2.new(0, 6, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = title
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = THEME.TextMuted
    lbl.Font = Enum.Font.BuilderSansBold
    lbl.TextSize = 11
    lbl.Parent = btn

    local chev = Instance.new("TextLabel")
    chev.Size = UDim2.new(0, 14, 1, 0)
    chev.Position = UDim2.new(1, -16, 0, 0)
    chev.BackgroundTransparency = 1
    chev.Text = "^"
    chev.TextColor3 = THEME.TextMuted
    chev.Font = Enum.Font.BuilderSansMedium
    chev.TextSize = 10
    chev.Parent = btn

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

local function makePillButton(parent, size, pos, text, style, callback)
    local bg = THEME.PillBg
    local textCol = THEME.TextPrimary
    local strokeCol = THEME.BorderSoft
    local strokeTrans = THEME.BorderSoftAlpha

    if style == "accent" then
        bg = THEME.AccentBg
        strokeCol = THEME.AccentBorder
        strokeTrans = 0
    elseif style == "success" then
        bg = THEME.SuccessTintBg
        textCol = THEME.SuccessText
        strokeCol = THEME.SuccessTintBorder
        strokeTrans = 0
    elseif style == "danger" then
        bg = THEME.DangerTintBg
        textCol = THEME.DangerText
        strokeCol = THEME.DangerTintBorder
        strokeTrans = 0
    end

    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = bg
    b.Text = text
    b.TextColor3 = textCol
    b.TextTruncate = Enum.TextTruncate.AtEnd
    b.Font = Enum.Font.BuilderSansMedium
    b.TextSize = 12
    b.AutoButtonColor = false
    b.Parent = parent
    addCorner(b, 7)
    addStroke(b, strokeCol, 1, strokeTrans)

    b.MouseEnter:Connect(function()
        tween(b, { BackgroundColor3 = bg:Lerp(Color3.new(1, 1, 1), 0.08) }, 0.1)
    end)
    b.MouseLeave:Connect(function()
        tween(b, { BackgroundColor3 = bg }, 0.1)
    end)
    if callback then
        b.Activated:Connect(callback)
    end
    return b
end

local function makeDropdownPill(parent, size, pos, text, callback)
    local b = makePillButton(parent, size, pos, text, "default", callback)
    b.TextXAlignment = Enum.TextXAlignment.Left
    addPad(b, 0, 22, 0, 10)

    local chevUp = Instance.new("TextLabel")
    chevUp.Size = UDim2.new(0, 12, 0, 10)
    chevUp.Position = UDim2.new(1, 4, 0, 5)
    chevUp.BackgroundTransparency = 1
    chevUp.Text = "^"
    chevUp.TextColor3 = THEME.TextSecondary
    chevUp.Font = Enum.Font.BuilderSansMedium
    chevUp.TextSize = 10
    chevUp.Parent = b

    local chevDn = Instance.new("TextLabel")
    chevDn.Size = UDim2.new(0, 12, 0, 10)
    chevDn.Position = UDim2.new(1, 4, 0, 13)
    chevDn.Rotation = 180
    chevDn.BackgroundTransparency = 1
    chevDn.Text = "^"
    chevDn.TextColor3 = THEME.TextSecondary
    chevDn.Font = Enum.Font.BuilderSansMedium
    chevDn.TextSize = 10
    chevDn.Parent = b

    return b
end

function UI:addTab(name, catObj)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = THEME.PillBg
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.LayoutOrder = nextNavOrder()
    btn.Parent = SideList
    addCorner(btn, 7)
    local st = addStroke(btn, THEME.BorderSoft, 1, 1)
    if catObj and type(catObj.items) == "table" then
        table.insert(catObj.items, btn)
    end

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = THEME.TextSecondary
    lbl.Font = Enum.Font.BuilderSansMedium
    lbl.TextSize = 14
    lbl.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = THEME.ScrollBar
    page.Visible = false
    page.Parent = ContentArea
    addPad(page, 10, 12, 10, 12)
    page:GetPropertyChangedSignal("CanvasPosition"):Connect(closeDropdown)

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    local tabObj = { btn = btn, label = lbl, stroke = st, page = page }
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

    if #tabs == 1 then
        selectTab(tabObj)
    end

    local groupOrder = 0
    local pageApi = { frame = page }

    function pageApi:select()
        selectTab(tabObj)
    end

    function pageApi:addGroup(headerTitle, defaultExpanded)
        groupOrder += 1

        local group = Instance.new("Frame")
        group.Size = UDim2.new(1, 0, 0, 0)
        group.AutomaticSize = Enum.AutomaticSize.Y
        group.BackgroundColor3 = THEME.GroupBg
        group.BorderSizePixel = 0
        group.LayoutOrder = groupOrder
        group.Parent = page
        addCorner(group, 11)
        addStroke(group, THEME.BorderSoft, 1)

        local gLayout = Instance.new("UIListLayout")
        gLayout.Padding = UDim.new(0, 0)
        gLayout.SortOrder = Enum.SortOrder.LayoutOrder
        gLayout.Parent = group

        local itemCount = 0
        local headerBtn = nil
        local headerChev = nil
        local expanded = (defaultExpanded ~= false)

        local function syncExpandedState()
            if headerChev then
                tween(headerChev, { Rotation = expanded and 0 or 180 }, 0.15)
            end
            for _, ch in ipairs(group:GetChildren()) do
                if ch:IsA("GuiObject") and ch ~= headerBtn then
                    ch.Visible = expanded
                end
            end
        end

        if headerTitle and headerTitle ~= "" then
            headerBtn = Instance.new("TextButton")
            headerBtn.Size = UDim2.new(1, 0, 0, 34)
            headerBtn.BackgroundTransparency = 1
            headerBtn.Text = ""
            headerBtn.AutoButtonColor = false
            headerBtn.LayoutOrder = 0
            headerBtn.Parent = group
            addCorner(headerBtn, 11)

            local hLbl = Instance.new("TextLabel")
            hLbl.Size = UDim2.new(1, -40, 1, 0)
            hLbl.Position = UDim2.new(0, 14, 0, 0)
            hLbl.BackgroundTransparency = 1
            hLbl.Text = headerTitle
            hLbl.TextXAlignment = Enum.TextXAlignment.Left
            hLbl.TextColor3 = THEME.TextMuted
            hLbl.Font = Enum.Font.BuilderSansBold
            hLbl.TextSize = 12
            hLbl.Parent = headerBtn

            headerChev = Instance.new("TextLabel")
            headerChev.Size = UDim2.new(0, 16, 1, 0)
            headerChev.Position = UDim2.new(1, -24, 0, 0)
            headerChev.BackgroundTransparency = 1
            headerChev.Text = "^"
            headerChev.Rotation = expanded and 0 or 180
            headerChev.TextColor3 = THEME.TextMuted
            headerChev.Font = Enum.Font.BuilderSansMedium
            headerChev.TextSize = 11
            headerChev.Parent = headerBtn

            headerBtn.Activated:Connect(function()
                closeDropdown()
                expanded = not expanded
                syncExpandedState()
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

        local function nextRowOrder()
            if itemCount > 0 then
                itemCount += 1
                local divWrap = Instance.new("Frame")
                divWrap.Size = UDim2.new(1, 0, 0, 1)
                divWrap.BackgroundTransparency = 1
                divWrap.LayoutOrder = itemCount
                divWrap.Visible = expanded
                divWrap.Parent = group

                local div = Instance.new("Frame")
                div.Size = UDim2.new(1, -24, 0, 1)
                div.Position = UDim2.new(0, 12, 0, 0)
                div.BackgroundColor3 = Color3.new(1, 1, 1)
                div.BackgroundTransparency = THEME.DividerAlpha
                div.BorderSizePixel = 0
                div.Parent = divWrap
            end
            itemCount += 1
            return itemCount
        end

        local function makeRow(title, desc, rightPad, height)
            local h = height or (desc and 54 or 42)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, h)
            row.AutomaticSize = Enum.AutomaticSize.Y
            row.BackgroundTransparency = 1
            row.LayoutOrder = nextRowOrder()
            row.Visible = expanded
            row.Parent = group

            local textCol = Instance.new("Frame")
            textCol.BackgroundTransparency = 1
            textCol.Position = UDim2.fromOffset(14, 0)
            textCol.Size = UDim2.new(1, -(rightPad + 22), 0, h)
            textCol.AutomaticSize = Enum.AutomaticSize.Y
            textCol.ZIndex = 2
            textCol.Parent = row
            addPad(textCol, 9, 0, 10, 0)

            local tcl = Instance.new("UIListLayout")
            tcl.SortOrder = Enum.SortOrder.LayoutOrder
            tcl.VerticalAlignment = Enum.VerticalAlignment.Center
            tcl.Padding = UDim.new(0, 2)
            tcl.Parent = textCol

            local tLbl = Instance.new("TextLabel")
            tLbl.Size = UDim2.new(1, 0, 0, 18)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = title
            tLbl.TextXAlignment = Enum.TextXAlignment.Left
            tLbl.TextColor3 = THEME.TextPrimary
            tLbl.Font = Enum.Font.BuilderSansBold
            tLbl.TextSize = 14
            tLbl.TextTruncate = Enum.TextTruncate.AtEnd
            tLbl.LayoutOrder = 1
            tLbl.Parent = textCol

            if desc then
                local dLbl = Instance.new("TextLabel")
                dLbl.Size = UDim2.new(1, 0, 0, 0)
                dLbl.AutomaticSize = Enum.AutomaticSize.Y
                dLbl.BackgroundTransparency = 1
                dLbl.Text = desc
                dLbl.TextXAlignment = Enum.TextXAlignment.Left
                dLbl.TextYAlignment = Enum.TextYAlignment.Top
                dLbl.TextWrapped = true
                dLbl.TextColor3 = THEME.TextSecondary
                dLbl.Font = Enum.Font.BuilderSans
                dLbl.TextSize = 12
                dLbl.LayoutOrder = 2
                dLbl.Parent = textCol
            end

            return row
        end

        local groupApi = { frame = group }

        function groupApi:setExpanded(v)
            expanded = (v == true)
            syncExpandedState()
        end

        function groupApi:addToggle(title, desc, defaultVal, onChanged)
            local row = makeRow(title, desc, 72)

            local hit = Instance.new("TextButton")
            hit.Size = UDim2.new(1, -8, 1, -4)
            hit.Position = UDim2.fromOffset(4, 2)
            hit.BackgroundColor3 = THEME.RowHover
            hit.BackgroundTransparency = 1
            hit.AutoButtonColor = false
            hit.Text = ""
            hit.ZIndex = 1
            hit.Parent = row
            addCorner(hit, 7)
            hit.MouseEnter:Connect(function() tween(hit, { BackgroundTransparency = 0.45 }, 0.1) end)
            hit.MouseLeave:Connect(function() tween(hit, { BackgroundTransparency = 1 }, 0.12) end)

            local state = (defaultVal == true)
            local trackBg = Instance.new("Frame")
            trackBg.Size = UDim2.new(0, 42, 0, 22)
            trackBg.Position = UDim2.new(1, -56, 0.5, -11)
            trackBg.BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff
            trackBg.BorderSizePixel = 0
            trackBg.ZIndex = 2
            trackBg.Parent = row
            addCorner(trackBg, 11)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 18, 0, 18)
            knob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
            knob.BackgroundColor3 = THEME.KnobColor
            knob.BorderSizePixel = 0
            knob.Parent = trackBg
            addCorner(knob, 9)

            local function setVisual(val)
                state = (val == true)
                tween(trackBg, { BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff }, 0.15)
                tween(knob, {
                    Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
                }, 0.15)
            end

            hit.Activated:Connect(function()
                setVisual(not state)
                if onChanged then onChanged(state) end
            end)

            return {
                row = row,
                get = function() return state end,
                set = setVisual,
                setAndApply = function(val)
                    local prev = state
                    setVisual(val)
                    if prev ~= state and onChanged then onChanged(state) end
                end,
            }
        end

        function groupApi:addButton(title, desc, btnText, onClick, style)
            local btnW = math.clamp(#tostring(btnText) * 7 + 26, 78, 150)
            local row = makeRow(title, desc, btnW + 20)
            local b = makePillButton(
                row,
                UDim2.new(0, btnW, 0, 30),
                UDim2.new(1, -(btnW + 14), 0.5, -15),
                btnText,
                style or "default",
                onClick
            )
            return b
        end

        function groupApi:addDropdown(title, desc, options, defaultIdx, onChanged)
            local selectedIdx = math.clamp(defaultIdx or 1, 1, math.max(1, #options))
            local w = 144
            local row = makeRow(title, desc, w + 20)
            local initText = options[selectedIdx] and optionLabel(options[selectedIdx]) or "Select..."
            local btn = makeDropdownPill(row, UDim2.new(0, w, 0, 30), UDim2.new(1, -(w + 14), 0.5, -15), initText)

            local function setIndex(idx, fireCallback)
                if not options[idx] then return end
                selectedIdx = idx
                btn.Text = optionLabel(options[idx])
                if fireCallback and onChanged then
                    onChanged(options[idx], idx)
                end
            end

            btn.Activated:Connect(function()
                openDropdown(
                    btn,
                    options,
                    function(i) return i == selectedIdx end,
                    function(i) setIndex(i, true) end,
                    154,
                    false
                )
            end)

            return {
                button = btn,
                get = function() return options[selectedIdx], selectedIdx end,
                set = function(idx) setIndex(idx, false) end,
            }
        end

        function groupApi:addMultiDropdown(title, desc, options, defaultSelected, onChanged)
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

            local w = 144
            local row = makeRow(title, desc, w + 20)

            local function getSelectedList()
                local list = {}
                for _, opt in ipairs(options) do
                    if selected[optionLabel(opt)] then
                        table.insert(list, opt)
                    end
                end
                return list
            end

            local function formatSummary()
                local picked = getSelectedList()
                if #picked == 0 then return "None" end
                if #picked == 1 then return optionLabel(picked[1]) end
                return tostring(#picked) .. " selected"
            end

            local btn = makeDropdownPill(
                row,
                UDim2.new(0, w, 0, 30),
                UDim2.new(1, -(w + 14), 0.5, -15),
                formatSummary()
            )

            btn.Activated:Connect(function()
                openDropdown(
                    btn,
                    options,
                    function(_, opt)
                        return selected[optionLabel(opt)] == true
                    end,
                    function(_, opt)
                        local lbl = optionLabel(opt)
                        selected[lbl] = (not selected[lbl]) or nil
                        btn.Text = formatSummary()
                        if onChanged then
                            onChanged(getSelectedList())
                        end
                    end,
                    154,
                    true
                )
            end)

            return {
                button = btn,
                get = getSelectedList,
            }
        end

        function groupApi:addSlider(title, desc, minVal, maxVal, defaultVal, onChanged, opts)
            local step = (opts and opts.step) or 1
            local suffix = (opts and opts.suffix) or ""
            local row = makeRow(title, desc, 196)

            local value = math.clamp(defaultVal or minVal, minVal, maxVal)
            local function formatVal(v)
                if step >= 1 then
                    return tostring(math.floor(v + 0.5)) .. suffix
                end
                return string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "") .. suffix
            end

            local valLbl = Instance.new("TextButton")
            valLbl.Size = UDim2.new(0, 48, 0, 24)
            valLbl.Position = UDim2.new(1, -190, 0.5, -12)
            valLbl.BackgroundTransparency = 1
            valLbl.Text = formatVal(value)
            valLbl.TextXAlignment = Enum.TextXAlignment.Right
            valLbl.TextColor3 = THEME.TextSecondary
            valLbl.Font = Enum.Font.BuilderSansMedium
            valLbl.TextSize = 12
            valLbl.Parent = row

            local inputBox = Instance.new("TextBox")
            inputBox.Size = UDim2.new(0, 56, 0, 26)
            inputBox.Position = UDim2.new(1, -198, 0.5, -13)
            inputBox.BackgroundColor3 = THEME.InputBg
            inputBox.Text = tostring(value)
            inputBox.TextColor3 = THEME.TextPrimary
            inputBox.Font = Enum.Font.BuilderSansMedium
            inputBox.TextSize = 12
            inputBox.Visible = false
            inputBox.ClearTextOnFocus = true
            inputBox.Parent = row
            addCorner(inputBox, 6)
            addStroke(inputBox, THEME.SliderBlue, 1, 0)

            local trackBar = Instance.new("Frame")
            trackBar.Size = UDim2.new(0, 118, 0, 5)
            trackBar.Position = UDim2.new(1, -132, 0.5, -2)
            trackBar.BackgroundColor3 = THEME.ToggleOff
            trackBar.BorderSizePixel = 0
            trackBar.Parent = row
            addCorner(trackBar, 3)

            local rel0 = math.clamp((value - minVal) / math.max(1e-6, maxVal - minVal), 0, 1)
            local fill = Instance.new("Frame")
            fill.Size = UDim2.new(rel0, 0, 1, 0)
            fill.BackgroundColor3 = THEME.SliderBlue
            fill.BorderSizePixel = 0
            fill.Parent = trackBar
            addCorner(fill, 3)

            local knob = Instance.new("TextButton")
            knob.Size = UDim2.new(0, 14, 0, 14)
            knob.AnchorPoint = Vector2.new(0.5, 0.5)
            knob.Position = UDim2.new(rel0, 0, 0.5, 0)
            knob.BackgroundColor3 = THEME.KnobColor
            knob.Text = ""
            knob.AutoButtonColor = false
            knob.Parent = trackBar
            addCorner(knob, 7)

            local function applyValue(v, fireCallback)
                local snapped = math.floor(((v - minVal) / step) + 0.5) * step + minVal
                value = math.clamp(snapped, minVal, maxVal)
                local rel = math.clamp((value - minVal) / math.max(1e-6, maxVal - minVal), 0, 1)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                knob.Position = UDim2.new(rel, 0, 0.5, 0)
                valLbl.Text = formatVal(value)
                if fireCallback and onChanged then onChanged(value) end
            end

            local function updateFromX(x)
                local rel = math.clamp((x - trackBar.AbsolutePosition.X) / math.max(1, trackBar.AbsoluteSize.X), 0, 1)
                applyValue(minVal + rel * (maxVal - minVal), true)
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

            -- Double-click the value label to type an exact number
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
                    if num then applyValue(num, true) end
                end
                inputBox.Visible = false
                valLbl.Visible = true
            end)

            return {
                get = function() return value end,
                set = function(v) applyValue(v, false) end,
            }
        end

        function groupApi:addInput(title, desc, placeholder, defaultText, onSubmit)
            local w = 144
            local row = makeRow(title, desc, w + 20)

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(0, w, 0, 28)
            box.Position = UDim2.new(1, -(w + 14), 0.5, -14)
            box.BackgroundColor3 = THEME.InputBg
            box.Text = defaultText or ""
            box.PlaceholderText = placeholder or "Type here..."
            box.TextXAlignment = Enum.TextXAlignment.Left
            box.TextColor3 = THEME.TextPrimary
            box.PlaceholderColor3 = THEME.TextMuted
            box.TextTruncate = Enum.TextTruncate.AtEnd
            box.Font = Enum.Font.BuilderSansMedium
            box.TextSize = 12
            box.ClearTextOnFocus = false
            box.Parent = row
            addCorner(box, 7)
            addStroke(box, THEME.BorderSoft, 1)
            addPad(box, 0, 8, 0, 8)

            box.FocusLost:Connect(function(enterPressed)
                if onSubmit then onSubmit(box.Text, enterPressed) end
            end)

            return box
        end

        function groupApi:addLabel(text, color)
            local wrap = Instance.new("Frame")
            wrap.Size = UDim2.new(1, 0, 0, 0)
            wrap.AutomaticSize = Enum.AutomaticSize.Y
            wrap.BackgroundTransparency = 1
            wrap.LayoutOrder = nextRowOrder()
            wrap.Visible = expanded
            wrap.Parent = group
            addPad(wrap, 9, 14, 10, 14)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 0, 0)
            lbl.AutomaticSize = Enum.AutomaticSize.Y
            lbl.BackgroundTransparency = 1
            lbl.Text = text or ""
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextYAlignment = Enum.TextYAlignment.Top
            lbl.TextWrapped = true
            lbl.TextColor3 = color or THEME.TextSecondary
            lbl.Font = Enum.Font.BuilderSansMedium
            lbl.TextSize = 12
            lbl.Parent = wrap

            return lbl
        end

        return groupApi
    end

    return pageApi
end

-- === TEARDOWN ===
teardownAll = function()
    if isTornDown then return end
    isTornDown = true
    stopWinDrag()
    closeDropdown()
    for _, conn in ipairs(connections) do
        pcall(function() conn:Disconnect() end)
    end
    if globalEnv._CoolGUI_Teardown == teardownAll then
        globalEnv._CoolGUI_Teardown = nil
    end
end
globalEnv._CoolGUI_Teardown = teardownAll

-- === EXAMPLE USAGE (Main / World / Misc) ===
local catMain  = UI:addCategory("Main")
local tabMain  = UI:addTab("General", catMain)

local catWorld = UI:addCategory("World")
local tabWorld = UI:addTab("World", catWorld)

local catMisc  = UI:addCategory("Misc")
local tabMisc  = UI:addTab("Settings", catMisc)

-- Main -> General
local demoGroup = tabMain:addGroup("Controls Example", true)
demoGroup:addToggle("Example Toggle", "Simple on/off switch.", false, function(on)
    UI:setStatus("Toggle: " .. (on and "ON" or "OFF"))
end)
demoGroup:addButton("Example Button", "Triggers a callback when clicked.", "Run Action", function()
    UI:setStatus("Button clicked")
end, "accent")
demoGroup:addSlider("Example Slider", "Drag to adjust (double-click value to type).", 0, 100, 50, function(val)
    UI:setStatus("Slider: " .. tostring(val))
end)

local selectGroup = tabMain:addGroup("Selections & Input", true)
selectGroup:addDropdown("Mode", "Single-select floating dropdown.", { "Option A", "Option B", "Option C" }, 1, function(choice)
    UI:setStatus("Mode: " .. choice)
end)
selectGroup:addMultiDropdown("Targets", "Multi-select dropdown with indicator dots.", { "One", "Two", "Three" }, { One = true }, function(list)
    UI:setStatus("Targets: " .. tostring(#list))
end)
selectGroup:addInput("Custom Text", "Saves when focus leaves the box.", "Enter text...", "", function(text)
    if text ~= "" then
        UI:setStatus("Input: " .. text)
    end
end)
selectGroup:addLabel("Tip: Replace this example section at the bottom of cool_gui.lua with your own tabs and callbacks.")

-- World -> World
local worldGroup = tabWorld:addGroup("World Example", true)
worldGroup:addToggle("World Feature", "Placeholder toggle for world scripts.", false, function(on)
    UI:setStatus("World: " .. (on and "ON" or "OFF"))
end)
worldGroup:addDropdown("Location", "Placeholder selector.", { "Spawn", "Area 1", "Area 2" }, 1, function(choice)
    UI:setStatus("Location: " .. choice)
end)
worldGroup:addLabel("Add teleport, ESP, or map controls here.")

-- Misc -> Settings
local miscGroup = tabMisc:addGroup("Interface", true)
miscGroup:addButton("Reset Status", "Updates the sidebar footer text.", "Reset", function()
    UI:setStatus("Ready")
end, "success")
miscGroup:addButton("Hide Window", "Press RightShift to show it again.", "Hide", function()
    UI:setVisible(false)
end)
miscGroup:addButton("Unload GUI", "Closes immediately without arming.", "Unload", function()
    UI:destroy()
end, "danger")

local collapsedGroup = tabMisc:addGroup("Collapsed by Default", false)
collapsedGroup:addLabel("Pass `false` as the second argument to addGroup() to start a section collapsed.")
