-- Cool GUI Library (v3.14)
-- Minimal, polished Dark Glass UI library for Roblox scripts.
-- API & guide: https://github.com/Qryptic0/cool-gui
--
-- Controls:
--   Drag header          Move window (smooth RenderStepped)
--   Drag bottom-right    Resize window
--   Double-click header  Maximize / restore
--   RightShift (default) Show / hide (rebindable via UI:setToggleKey)
--   / or Ctrl+K          Search every tab (Up / Down / Enter to jump); / is the chat's key unless the pointer is over the window
--   Right-click a toggle Give it a key, a combo like Ctrl+F, or a middle / side mouse button (Escape / Backspace clears it)
--   Star next to a title Pin the row to the Favorites tab
--   Floating pill        Appears when hidden (position saved)
--   Escape               Closes the top layer: dialog, color picker, dropdown, search (Roblox opens its menu too, unless you are typing)
--   Close button         Two-click confirm (prevents accidental unload)

local VERSION = "v3.14"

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
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local RADIUS = { xs = 4, sm = 6, md = 8, lg = 10, xl = 12, pill = 999 }
local FONT = { caption = 11, body = 12, sub = 13, title = 14, modal = 15, glyph = 20 }

-- Line icons on a 16x16 grid, drawn from frames so nothing has to download. Parts are separated by ";":
-- "x,y x,y ..." is a line through those points, "o x,y r" a ring, "d x,y r" a filled dot
local ICONS = {
    bag = "3,5.5 13,5.5 13.8,14 2.2,14 3,5.5; 5.5,7.5 5.5,4 6.7,2.3 9.3,2.3 10.5,4 10.5,7.5",
    bell = "3,11.5 4.2,9.6 4.2,6.4 5.4,3.9 8,2.8 10.6,3.9 11.8,6.4 11.8,9.6 13,11.5 3,11.5; 6.6,13.9 9.4,13.9",
    bolt = "9,1.8 3.2,9.2 7.6,9.2 7,14.2 12.8,6.8 8.4,6.8 9,1.8",
    box = "8,1.8 13.8,4.8 13.8,11.2 8,14.2 2.2,11.2 2.2,4.8 8,1.8; 2.2,4.8 8,7.8 13.8,4.8; 8,7.8 8,14.2",
    chart = "2.2,2.5 2.2,13.5 13.8,13.5; 5.6,10.8 5.6,8.5; 8.8,10.8 8.8,5.5; 12,10.8 12,3.5",
    clock = "o 8,8 6; 8,4.6 8,8 10.6,9.4",
    code = "5,4 1.5,8 5,12; 11,4 14.5,8 11,12; 9.2,3 6.8,13",
    coin = "o 8,8 6; o 8,8 2.8",
    dumbbell = "4.6,3.8 4.6,12.2; 11.4,3.8 11.4,12.2; 2,5.8 2,10.2; 14,5.8 14,10.2; 4.6,8 11.4,8",
    eye = "1.5,8 4.2,4.9 8,3.6 11.8,4.9 14.5,8 11.8,11.1 8,12.4 4.2,11.1 1.5,8; o 8,8 1.9",
    flag = "3.5,14.2 3.5,2.5 12.8,2.5 10.6,5.9 12.8,9.3 3.5,9.3",
    folder = "2,12.8 2,3.5 6.2,3.5 7.6,5.2 14,5.2 14,12.8 2,12.8",
    gear = "o 8,8 4.3; o 8,8 1.5; 8,3.7 8,1.5; 8,12.3 8,14.5; 3.7,8 1.5,8; 12.3,8 14.5,8; 5,5 3.4,3.4; 11,5 12.6,3.4; 5,11 3.4,12.6; 11,11 12.6,12.6",
    gift = "2.5,5.2 13.5,5.2 13.5,8 2.5,8 2.5,5.2; 3.5,8 3.5,14 12.5,14 12.5,8; 8,5.2 8,14; 8,5.2 5.2,4.4 5,2.4 6.8,2.2 8,5.2 9.2,2.2 11,2.4 10.8,4.4 8,5.2",
    globe = "o 8,8 6; 2,8 14,8; 8,2 5.6,5 5.6,11 8,14 10.4,11 10.4,5 8,2",
    grid = "2.5,2.5 6.5,2.5 6.5,6.5 2.5,6.5 2.5,2.5; 9.5,2.5 13.5,2.5 13.5,6.5 9.5,6.5 9.5,2.5; 2.5,9.5 6.5,9.5 6.5,13.5 2.5,13.5 2.5,9.5; 9.5,9.5 13.5,9.5 13.5,13.5 9.5,13.5 9.5,9.5",
    heart = "8,13.8 2.6,8.4 2,6 3,3.7 5.2,2.9 8,4.8 10.8,2.9 13,3.7 14,6 13.4,8.4 8,13.8",
    home = "1.8,7.6 8,2.3 14.2,7.6; 3.5,6.4 3.5,13.5 12.5,13.5 12.5,6.4; 6.4,13.5 6.4,9.6 9.6,9.6 9.6,13.5",
    info = "o 8,8 6; d 8,5.1 0.9; 8,7.7 8,11.1",
    key = "o 5,11 2.8; 7,9 13.5,2.5; 11,5 13,7",
    list = "d 2.8,4 1; d 2.8,8 1; d 2.8,12 1; 6,4 14,4; 6,8 14,8; 6,12 14,12",
    lock = "3.2,7.2 12.8,7.2 12.8,14 3.2,14 3.2,7.2; 5.2,7.2 5.2,4.4 6.4,2.6 8,2 9.6,2.6 10.8,4.4 10.8,7.2",
    map = "2,4.5 6,2.5 10,4.5 14,2.5 14,11.5 10,13.5 6,11.5 2,13.5 2,4.5; 6,2.5 6,11.5; 10,4.5 10,13.5",
    pin = "8,14.2 4.2,9 3.4,6.4 4.6,3.4 8,1.8 11.4,3.4 12.6,6.4 11.8,9 8,14.2; o 8,6.3 1.5",
    play = "4.5,2.8 12.8,8 4.5,13.2 4.5,2.8",
    search = "o 7,7 4.6; 10.4,10.4 14,14",
    server = "2.2,2.5 13.8,2.5 13.8,7 2.2,7 2.2,2.5; 2.2,9 13.8,9 13.8,13.5 2.2,13.5 2.2,9; d 5,4.8 0.9; d 5,11.2 0.9",
    shield = "8,1.8 13.2,3.8 13.2,8 11.6,11.6 8,14.2 4.4,11.6 2.8,8 2.8,3.8 8,1.8",
    sliders = "2,4.8 14,4.8; 2,11.2 14,11.2; d 10.4,4.8 2.1; d 5.6,11.2 2.1",
    star = "8,1.9 9.7,6 14.2,6.4 10.8,9.3 11.8,13.7 8,11.3 4.2,13.7 5.2,9.3 1.8,6.4 6.3,6 8,1.9",
    sword = "13.8,2.2 6.2,9.8; 3.8,8.2 7.8,12.2; 5.6,10.4 2.4,13.6",
    swords = "13.5,2.5 5,11; 2.5,2.5 11,11; 3.4,9.4 6.6,12.6; 12.6,9.4 9.4,12.6; 4.6,11.4 2.5,13.5; 11.4,11.4 13.5,13.5",
    target = "o 8,8 5; d 8,8 1.3; 8,1 8,4.4; 8,11.6 8,15; 1,8 4.4,8; 11.6,8 15,8",
    trophy = "4.5,2.5 11.5,2.5 11.5,7 10,9.4 6,9.4 4.5,7 4.5,2.5; 8,9.4 8,13.5; 5,13.6 11,13.6; 4.5,3.8 2,3.8 2.4,6.2 4.6,7.2; 11.5,3.8 14,3.8 13.6,6.2 11.4,7.2",
    user = "o 8,5 2.8; 2.8,14 3.6,11.4 5.6,10.2 10.4,10.2 12.4,11.4 13.2,14",
    users = "o 6,5.2 2.4; 1.6,13.5 2.3,11.2 4,10.2 8,10.2 9.7,11.2 10.4,13.5; 10.6,3 12.2,4 12.2,6.4 10.6,7.4; 12,10.4 13.7,11.4 14.4,13.5",
}

-- TextMuted is at least 4.5:1 on GroupBg in every theme, so small labels stay readable
local THEMES = {
    obsidian = {
        ShellBg = Color3.fromRGB(14, 15, 17), ShellAlpha = 0.14,
        PanelBg = Color3.fromRGB(19, 20, 23), GroupBg = Color3.fromRGB(27, 28, 32),
        RowHover = Color3.fromRGB(34, 36, 41), PillBg = Color3.fromRGB(38, 40, 46),
        InputBg = Color3.fromRGB(17, 18, 21), ScrollBar = Color3.fromRGB(74, 78, 88),
        ToggleOff = Color3.fromRGB(68, 70, 76),
        BorderAlpha = 0.87, BorderSoftAlpha = 0.92, DividerAlpha = 0.93,
        TextPrimary = Color3.fromRGB(242, 243, 245), TextSecondary = Color3.fromRGB(165, 170, 181), TextMuted = Color3.fromRGB(129, 133, 145),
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
        BorderAlpha = 0.87, BorderSoftAlpha = 0.91, DividerAlpha = 0.92,
        TextPrimary = Color3.fromRGB(244, 242, 239), TextSecondary = Color3.fromRGB(181, 178, 173), TextMuted = Color3.fromRGB(144, 140, 136),
        SuccessTintBg = Color3.fromRGB(28, 44, 34), WarningTintBg = Color3.fromRGB(52, 38, 24), DangerTintBg = Color3.fromRGB(48, 28, 31),
    },
    midnight = {
        ShellBg = Color3.fromRGB(8, 11, 18), ShellAlpha = 0.10,
        PanelBg = Color3.fromRGB(12, 17, 26), GroupBg = Color3.fromRGB(18, 25, 38),
        RowHover = Color3.fromRGB(25, 34, 50), PillBg = Color3.fromRGB(30, 40, 58),
        InputBg = Color3.fromRGB(10, 14, 22), ScrollBar = Color3.fromRGB(64, 80, 108),
        ToggleOff = Color3.fromRGB(56, 68, 90),
        BorderAlpha = 0.86, BorderSoftAlpha = 0.91, DividerAlpha = 0.91,
        TextPrimary = Color3.fromRGB(238, 242, 249), TextSecondary = Color3.fromRGB(154, 167, 188), TextMuted = Color3.fromRGB(118, 131, 155),
        SuccessTintBg = Color3.fromRGB(16, 40, 38), WarningTintBg = Color3.fromRGB(42, 34, 24), DangerTintBg = Color3.fromRGB(40, 24, 34),
    },
    slate = {
        ShellBg = Color3.fromRGB(26, 28, 32), ShellAlpha = 0.10,
        PanelBg = Color3.fromRGB(33, 36, 42), GroupBg = Color3.fromRGB(42, 46, 54),
        RowHover = Color3.fromRGB(50, 55, 64), PillBg = Color3.fromRGB(56, 61, 72),
        InputBg = Color3.fromRGB(27, 30, 35), ScrollBar = Color3.fromRGB(98, 106, 120),
        ToggleOff = Color3.fromRGB(82, 88, 100),
        BorderAlpha = 0.86, BorderSoftAlpha = 0.90, DividerAlpha = 0.91,
        TextPrimary = Color3.fromRGB(246, 247, 250), TextSecondary = Color3.fromRGB(182, 188, 200), TextMuted = Color3.fromRGB(144, 151, 165),
        SuccessTintBg = Color3.fromRGB(30, 52, 40), WarningTintBg = Color3.fromRGB(58, 44, 28), DangerTintBg = Color3.fromRGB(54, 32, 38),
    },
}

local THEME_NAMES = { "obsidian", "void", "carbon", "midnight", "slate" }

-- The same in every theme, but a preset may override any of these.
-- Border and BorderSoft differ by a hair on purpose: addStroke() tells them apart by value to pick the right alpha.
local SHARED_TOKENS = {
    Border = WHITE, BorderSoft = Color3.fromRGB(254, 254, 255), Divider = WHITE, KnobColor = WHITE,
    ToggleOn = Color3.fromRGB(48, 205, 102),
    Accent = Color3.fromRGB(58, 130, 246), AccentFill = Color3.fromRGB(37, 99, 235), AccentBorder = Color3.fromRGB(110, 162, 255),
    SuccessTintBorder = Color3.fromRGB(48, 110, 76), SuccessText = Color3.fromRGB(116, 226, 162),
    WarningTintBorder = Color3.fromRGB(164, 108, 42), WarningText = Color3.fromRGB(246, 190, 108),
    Danger = Color3.fromRGB(150, 40, 40), DangerTintBorder = Color3.fromRGB(108, 48, 56), DangerText = Color3.fromRGB(240, 128, 134),
}

local function themeKey(name)
    name = tostring(name or "")
    return (THEMES[name] and name) or (THEMES[string.lower(name)] and string.lower(name)) or nil
end

local function buildTheme(name)
    local out = table.clone(SHARED_TOKENS)
    for k, v in pairs(THEMES.obsidian) do out[k] = v end -- fills any gap in a custom preset
    for k, v in pairs(THEMES[name] or {}) do out[k] = v end
    return out
end

local KEY_LABELS = {
    RightShift = "RShift", LeftShift = "LShift",
    RightControl = "RCtrl", LeftControl = "LCtrl",
    RightAlt = "RAlt", LeftAlt = "LAlt",
    Slash = "/",
    MouseMiddleButton = "Mouse 3", MouseBackButton = "Mouse 4", MouseForwardButton = "Mouse 5",
}
local function keyFromName(name)
    local ok, kc = pcall(function() return Enum.KeyCode[name] end)
    return ok and kc or nil
end
-- Mouse buttons that work as keys. Roblox has no key code for "forward", so a table with the same fields stands in for what is missing.
local MOUSE_KEYS = {}
for short, name in pairs({ Middle = "MouseMiddleButton", Back = "MouseBackButton", Forward = "MouseForwardButton" }) do
    MOUSE_KEYS[short] = keyFromName(name) or table.freeze({ Name = name, Value = 0 })
end
-- Combos such as Ctrl+F: one table per combo with the fields of a key code, so they compare like keys do. Left and right are the same.
local MODIFIERS = { LeftControl = "Ctrl", RightControl = "Ctrl", LeftShift = "Shift", RightShift = "Shift", LeftAlt = "Alt", RightAlt = "Alt" }
local MODIFIER_KEYS = { { "Ctrl", "LeftControl", "RightControl" }, { "Shift", "LeftShift", "RightShift" }, { "Alt", "LeftAlt", "RightAlt" } }
local combos = {}
local function comboOf(modifier, key)
    local name = modifier .. "+" .. key.Name
    combos[name] = combos[name] or table.freeze({ Name = name, Value = 0, Modifier = modifier, Key = key })
    return combos[name]
end
local function isCombo(key) return type(key) == "table" and key.Modifier ~= nil end
local function heldModifiers()
    local out = {}
    for _, m in ipairs(MODIFIER_KEYS) do
        if UserInputService:IsKeyDown(Enum.KeyCode[m[2]]) or UserInputService:IsKeyDown(Enum.KeyCode[m[3]]) then table.insert(out, m[1]) end
    end
    return out
end
local function keyFromSave(name)
    if type(name) ~= "string" or name == "" then return nil end
    local modifier, rest = string.match(name, "^(%a+)%+(%w+)$")
    if modifier then
        local key = (modifier == "Ctrl" or modifier == "Shift" or modifier == "Alt") and keyFromSave(rest)
        return key and comboOf(modifier, key) or nil
    end
    for _, key in pairs(MOUSE_KEYS) do if key.Name == name then return key end end
    return keyFromName(name)
end
-- What is printed on the player's own keyboard: key codes are places on a US keyboard, and its "/" key is "-" on a Danish one
local function keyName(kc)
    if not kc then return "None" end
    if isCombo(kc) then return kc.Modifier .. "+" .. keyName(kc.Key) end
    if kc.Value > 32 and kc.Value < 127 then -- letters, digits and punctuation
        local ok, char = pcall(UserInputService.GetStringForKeyCode, UserInputService, kc)
        if ok and type(char) == "string" and char ~= "" then return char end
    end
    return KEY_LABELS[kc.Name] or kc.Name
end
local function optionLabel(opt) return type(opt) == "table" and tostring(opt.label or opt[1] or "") or tostring(opt) end
local function trimStr(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
local function buttonWidth(text, pad, lo, hi) text = tostring(text); return math.clamp((utf8.len(text) or #text) * 7 + pad, lo, hi) end
local function even(n) return math.floor(n / 2) * 2 end -- even sizes keep a centered window on whole pixels
local function noop() end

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
-- Draws a name from ICONS, an image id, or a character like an emoji. Returns the frame and its { object, color property } parts.
local function drawIcon(parent, icon, size, pos, color)
    local holder = make("Frame", { Name = "Icon", Size = UDim2.fromOffset(size, size), Position = pos, BackgroundTransparency = 1 }, parent)
    local parts, art = {}, ICONS[icon]
    if not art then
        local text = tostring(icon)
        if type(icon) == "number" or string.find(text, "^%a+://") then
            local image = make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = type(icon) == "number" and ("rbxassetid://" .. text) or text, ImageColor3 = color }, holder)
            return holder, { { image, "ImageColor3" } }
        end
        if string.find(text, "^[%w_%-]+$") and #text > 1 then warn("[CoolGUI] There is no icon named '" .. text .. "'. docs/API.md lists them."); text = "" end
        return holder, { { make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text, TextColor3 = color, Font = Enum.Font.BuilderSansMedium, TextSize = size - 1 }, holder), "TextColor3" } }
    end
    -- Sizes are scales, because offsets lose their decimals
    local function dot(x, y, w, h, angle)
        local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x / 16, y / 16), Size = UDim2.fromScale(w / 16, h / 16), Rotation = angle, BackgroundColor3 = color, BorderSizePixel = 0 }, holder)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
        return f
    end
    local WIDTH = 1.4
    for part in string.gmatch(art, "[^;]+") do
        local kind, cx, cy, r = string.match(part, "^%s*([od]) ([%d.]+),([%d.]+) ([%d.]+)")
        if kind then
            local d = (kind == "o") and (r * 2 - WIDTH) or r * 2
            local f = dot(tonumber(cx), tonumber(cy), d, d, 0)
            if kind == "o" then
                f.BackgroundTransparency = 1
                table.insert(parts, { make("UIStroke", { Color = color, Thickness = WIDTH * size / 16 }, f), "Color" })
            else
                table.insert(parts, { f, "BackgroundColor3" })
            end
        else
            local px, py = nil, nil
            for xs, ys in string.gmatch(part, "([%d.]+),([%d.]+)") do
                local x, y = tonumber(xs), tonumber(ys)
                if px then
                    local dx, dy = x - px, y - py
                    table.insert(parts, { dot((x + px) / 2, (y + py) / 2, math.sqrt(dx * dx + dy * dy) + WIDTH, WIDTH, math.deg(math.atan2(dy, dx))), "BackgroundColor3" })
                end
                px, py = x, y
            end
        end
    end
    return holder, parts
end

-- Decimals needed to write n exactly (10 -> 0, 2.5 -> 1, 0.05 -> 2), or nil if it never ends (1/3)
local function decimalsOf(n)
    for d = 0, 6 do
        local scaled = n * 10 ^ d
        if math.abs(scaled - math.round(scaled)) < 1e-6 then return d end
    end
    return nil
end

-- Number rules shared by sliders and number boxes: snap(v) puts v on the step grid inside [min, max]
-- without float noise (0.3, not 0.30000000000000004), format(v) writes it with just the decimals it needs.
local function numberGrid(minVal, maxVal, step)
    step = (type(step) == "number" and step > 0) and step or 1
    local lo, hi = tonumber(minVal) or -math.huge, tonumber(maxVal) or math.huge
    local base = (lo > -math.huge) and lo or 0
    local stepDec, baseDec = decimalsOf(step), decimalsOf(base)
    local decimals = (stepDec and baseDec) and math.max(stepDec, baseDec, hi < math.huge and decimalsOf(hi) or 0) or nil
    local pattern = "%." .. (decimals or 3) .. "f"
    local function snap(v)
        v = math.floor((v - base) / step + 0.5) * step + base
        if decimals then v = math.floor(v * 10 ^ decimals + 0.5) / 10 ^ decimals end
        return math.clamp(v, lo, hi)
    end
    local function format(v)
        local s = string.format(pattern, v)
        if string.find(s, ".", 1, true) then s = s:gsub("0+$", ""):gsub("%.$", "") end
        return s
    end
    return snap, format, step
end

-- Tweens. When each one ends is remembered so a direct write never loses to a tween that is still running.
local WEAK_KEYS = { __mode = "k" }
local tweenInfos, tweenEnds, textGoals = {}, setmetatable({}, WEAK_KEYS), setmetatable({}, WEAK_KEYS)
local function tween(obj, props, dur)
    dur = dur or 0.16
    local info = tweenInfos[dur]
    if not info then
        info = TweenInfo.new(dur, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        tweenInfos[dur] = info
    end
    local ends = os.clock() + dur + 0.1
    tweenEnds[obj] = math.max(ends, tweenEnds[obj] or 0)
    if props.TextColor3 then textGoals[obj] = { props = props, ends = ends } end
    local tw = TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end
local function setProps(obj, props)
    if (tweenEnds[obj] or 0) > os.clock() then tween(obj, props, 0.05); return end
    for k, v in pairs(props) do obj[k] = v end
end

-- Recolor text under `root` that uses one of the old theme's text tokens. Custom colors are left alone.
local TEXT_TOKENS = { "TextPrimary", "TextSecondary", "TextMuted" }
local TEXT_CLASSES = { TextLabel = true, TextButton = true, TextBox = true }
local function retintText(root, oldTheme, newTheme, paint)
    local swap, now = {}, os.clock()
    for _, token in ipairs(TEXT_TOKENS) do swap[oldTheme[token]:ToHex()] = newTheme[token] end
    for _, obj in ipairs(root:GetDescendants()) do
        local class = obj.ClassName
        if TEXT_CLASSES[class] then
            -- Mid-tween, match on where the color is heading and keep the tween's other goals
            local goal = textGoals[obj]
            local pending = (goal and goal.ends > now) and goal.props or nil
            local col = swap[(pending and pending.TextColor3 or obj.TextColor3):ToHex()]
            if col then
                local props = pending and table.clone(pending) or {}
                props.TextColor3 = col
                paint(obj, props, 0.2)
            end
            local ph = class == "TextBox" and swap[obj.PlaceholderColor3:ToHex()]
            if ph then obj.PlaceholderColor3 = ph end
        end
    end
end

-- === 2. LIBRARY ===
local CoolGUI = { Version = VERSION, Themes = THEMES, ThemeNames = THEME_NAMES }

function CoolGUI.new(opts)
    opts = opts or {}
    local cfg = {
        GuiName        = tostring(opts.guiName or opts.configFolder or "CoolGUI"), -- also what tells one hub from another
        ConfigFolder   = opts.configFolder or opts.guiName or "CoolGUI",
        Title          = opts.title or "Cool GUI",
        Subtitle       = opts.subtitle or "Template",
        Version        = opts.version or VERSION,
        ConfigVersion  = opts.configVersion or 1,
        PerPlace       = (opts.perPlace == true),
        AutoSave       = (opts.autoSave == true),
        OnMigrate      = (type(opts.onMigrate) == "function" and opts.onMigrate or nil),
        Glyph          = opts.glyph or "C",
        ToggleKey      = (opts.toggleKey == nil and Enum.KeyCode.RightShift) or opts.toggleKey or nil, -- false = no hotkey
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
        ToggleKeys     = (opts.toggleKeys ~= false),
        Favorites      = (opts.favorites ~= false),
        SaveLog        = (opts.saveLog ~= false),
        KeyList        = (opts.keyList == true), -- the user's own choice replaces it
        Tips           = (opts.tips ~= false),
        TipsShown      = 0,
        Pins           = {}, -- row ids in the order they were pinned
        KeyOf          = {}, -- row id -> key name the user gave a toggle ("" = cleared)
    }

    local globalEnv = (type(getgenv) == "function" and getgenv()) or _G
    -- Hubs that are open right now, by name. Starting one again replaces it; hubs with other names stay open beside it.
    -- A hub is { gui, root, slot, toasts, scale(), close() }, and scripts may load different versions, so keep these fields.
    if type(globalEnv._CoolGUI_Hubs) ~= "table" then globalEnv._CoolGUI_Hubs = {} end
    local hubs = globalEnv._CoolGUI_Hubs
    if hubs[cfg.GuiName] then
        pcall(hubs[cfg.GuiName].close)
        hubs[cfg.GuiName] = nil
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
    local function destroyOld(container, name)
        if not container or hubs[name] then return end
        pcall(function()
            local old = container:FindFirstChild(name)
            if not old then return end
            -- Before v3.8 there was one shared slot, holding the only hub that was open
            local close = globalEnv._CoolGUI_Teardown
            globalEnv._CoolGUI_Teardown = nil
            if type(close) == "function" then pcall(close) end
            old:Destroy()
        end)
    end
    local function tryDestroyOld(container)
        destroyOld(container, cfg.GuiName)
        if not opts.guiName then destroyOld(container, "CoolGUI") end -- the default name before v3.8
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
    local savedWindow, savedFloatPos = nil, nil
    local defaultTheme, defaultScale = themeKey(cfg.Theme) or "obsidian", math.clamp(tonumber(opts.scale) or 1, 0.75, 1.35)
    local uiScale = defaultScale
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
                for _, id in ipairs(type(data.favorites) == "table" and data.favorites or {}) do
                    if type(id) == "string" then table.insert(cfg.Pins, id) end
                end
                for id, key in pairs(type(data.toggleKeys) == "table" and data.toggleKeys or {}) do
                    if type(id) == "string" and type(key) == "string" then cfg.KeyOf[id] = key end
                end
                if type(data.keyList) == "boolean" then cfg.KeyList = data.keyList end
                if type(data.keyListPos) == "table" and type(data.keyListPos.x) == "number" and type(data.keyListPos.y) == "number" then cfg.KeyListPos = data.keyListPos end
                cfg.TipsShown = tonumber(data.tipsShown) or 0
                if type(data.uiScale) == "number" then uiScale = math.clamp(data.uiScale, 0.75, 1.35) end
            end
        end
    end

    -- Lifecycle & safe callback guards
    local connections, unloadHooks = { pruneAt = 256 }, {}
    local isTornDown, teardownAll = false, nil
    local lastErrToast, quietErrors = {}, { count = 0 }
    local notify -- forward-declared for safeCall

    local function track(conn)
        if not conn then return conn end
        if isTornDown then pcall(function() conn:Disconnect() end); return conn end -- the script was still starting when its hub was closed
        if #connections >= connections.pruneAt then -- scripts that track something per player or respawn: forget what is over
            local live = {}
            for _, c in ipairs(connections) do
                local ok, on = pcall(function() return c.Connected end)
                if not ok or on ~= false then table.insert(live, c) end
            end
            live.pruneAt = math.max(256, #live * 2)
            connections = live
        end
        table.insert(connections, conn)
        return conn
    end

    local function describeError(err)
        return cfg.Debug and debug.traceback(tostring(err), 2) or tostring(err)
    end
    local function safeCall(label, fn, ...)
        if type(fn) ~= "function" then return false end
        local ok, res = xpcall(fn, describeError, ...)
        if not ok then
            local tag = tostring(label or "callback")
            local now, id = os.clock(), tag .. "\0" .. tostring(res)
            if now < (quietErrors[id] or -math.huge) then return ok, res end -- a loop that breaks would report the same thing many times a second
            if quietErrors.count >= 100 then table.clear(quietErrors); quietErrors.count = 0 end
            if not quietErrors[id] then quietErrors.count += 1 end
            quietErrors[id] = now + (tag == "loop" and 30 or 2.5)
            warn("[CoolGUI] Error in '" .. tag .. "': " .. tostring(res))
            if cfg.NotifyErrors and notify and not isTornDown then
                if now - (lastErrToast[tag] or -math.huge) >= 2.5 then
                    lastErrToast[tag] = now
                    notify("Error: " .. tag, tostring(res):match("^[^\n]*"), "danger", 4)
                end
            end
        end
        return ok, res
    end

    -- Theme registry (bindSurface eliminates manual onThemeChange boilerplate)
    local activeThemeName = themeKey(cfg.Theme) or "obsidian"
    local THEME = buildTheme(activeThemeName)
    local surfaceBinds, themeCallbacks, pruneAt = {}, {}, 512
    local paint = tween -- during a theme switch: fades what is on screen, sets everything else instantly

    -- Scripts that rebuild rows would otherwise pile up bindings for controls that no longer exist, so these lists drop
    -- them when they get long. Only a destroyed instance has a locked Parent; one still waiting to be parented is kept.
    local limbo = Instance.new("Folder")
    local function isDestroyed(inst)
        if inst.Parent then return false end
        local alive = pcall(function() inst.Parent = limbo end)
        if alive then inst.Parent = nil end
        return not alive
    end
    local function withoutDestroyed(list, key)
        local kept = {}
        for _, e in ipairs(list) do
            if not (e[key] and isDestroyed(e[key])) then table.insert(kept, e) end
        end
        return kept
    end
    local function pruneBinds(now)
        if not now and #surfaceBinds + #themeCallbacks < pruneAt then return end
        surfaceBinds, themeCallbacks = withoutDestroyed(surfaceBinds, "obj"), withoutDestroyed(themeCallbacks, "owner")
        pruneAt = math.max(512, (#surfaceBinds + #themeCallbacks) * 2)
    end
    local function onThemeChange(fn, owner)
        pruneBinds()
        table.insert(themeCallbacks, { fn = fn, owner = owner })
    end
    local function bindSurface(obj, prop, token, alphaToken, dur)
        pruneBinds()
        table.insert(surfaceBinds, {
            obj = obj, prop = prop, token = token, alphaToken = alphaToken, dur = dur,
            alphaProp = obj:IsA("UIStroke") and "Transparency" or "BackgroundTransparency",
        })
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
            favorites = #cfg.Pins > 0 and cfg.Pins or nil,
            toggleKeys = next(cfg.KeyOf) and cfg.KeyOf or nil,
            keyList = cfg.KeyList, keyListPos = cfg.SaveWindow and cfg.KeyListPos or nil,
            tipsShown = cfg.TipsShown > 0 and cfg.TipsShown or nil,
        }
        local okE, json = pcall(function() return HttpService:JSONEncode(payload) end)
        if not okE then return false end
        return (pcall(fsWrite, metaPath, json))
    end

    -- Follows one mouse press or one finger until it lifts; nothing stays connected between drags.
    -- onMove(pos) runs only when the pointer moves (pos is in AbsolutePosition space), onEnd(released) runs once.
    -- Returns the starting position and a function that stops the drag early.
    local liveDrags = {}
    local function isPress(inp)
        return inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch
    end
    local function followDrag(inp, onMove, onEnd)
        local isTouch = inp.UserInputType == Enum.UserInputType.Touch
        local conns, done = {}, false
        local function pointer()
            if isTouch then return Vector2.new(inp.Position.X, inp.Position.Y) end
            return UserInputService:GetMouseLocation() - (GuiService:GetGuiInset())
        end
        local last = pointer()
        local function stop(released)
            if done then return end
            done = true
            for _, c in ipairs(conns) do c:Disconnect() end
            liveDrags[stop] = nil
            if onEnd then onEnd(released == true) end
        end
        local function move()
            local pos = pointer()
            if done or pos == last then return end
            last = pos
            onMove(pos)
        end
        liveDrags[stop] = true
        if isTouch then
            table.insert(conns, UserInputService.InputChanged:Connect(function(e) if e == inp then move() end end))
        else
            table.insert(conns, RunService.RenderStepped:Connect(function()
                if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then move() else stop(true) end
            end))
        end
        table.insert(conns, UserInputService.InputEnded:Connect(function(e)
            if e == inp or (not isTouch and e.UserInputType == Enum.UserInputType.MouseButton1) then stop(true) end
        end))
        return last, stop
    end

    -- UI style helpers
    local function addCorner(inst, r) return make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, inst) end
    -- color: "Border" or "BorderSoft" for a border that follows the theme, or any Color3 for a fixed one
    local function addStroke(inst, color, thickness, transparency)
        color = color or "Border"
        local token = type(color) == "string" and color or nil
        local col, alphaToken = token and THEME[token] or color, nil
        if transparency == nil then
            alphaToken = (token and token .. "Alpha") or (col == THEME.BorderSoft and "BorderSoftAlpha") or (col == THEME.Border and "BorderAlpha") or nil
        end
        local st = make("UIStroke", {
            Color = col, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Transparency = transparency or (alphaToken and THEME[alphaToken]) or 0,
        }, inst)
        if token then bindSurface(st, "Color", token, alphaToken) end
        return st
    end
    local function addPad(inst, t, r, b, l)
        return make("UIPadding", { PaddingTop = UDim.new(0, t or 8), PaddingRight = UDim.new(0, r or t or 8), PaddingBottom = UDim.new(0, b or t or 8), PaddingLeft = UDim.new(0, l or r or t or 8) }, inst)
    end
    local CHEVRON_UP, CHEVRON_DOWN = -90, 90 -- up = open, down = closed
    local function makeChevron(parent, pos, rot, color, textSize)
        return make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16), Position = pos, Rotation = rot, BackgroundTransparency = 1, Text = "›", TextColor3 = color, Font = Enum.Font.BuilderSansMedium, TextSize = textSize or 18 }, parent)
    end
    local function makeDivider(parent, order)
        local wrap = make("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 1, LayoutOrder = order }, parent)
        local line = make("Frame", { Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0), BackgroundColor3 = THEME.Divider, BackgroundTransparency = THEME.DividerAlpha, BorderSizePixel = 0 }, wrap)
        bindSurface(line, "BackgroundColor3", "Divider", "DividerAlpha")
        return wrap
    end
    local function makeInputBox(parent, props, stroke)
        local box = make("TextBox", {
            BackgroundColor3 = THEME.InputBg, TextColor3 = THEME.TextPrimary,
            PlaceholderColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansMedium,
            TextSize = FONT.body, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
        }, nil)
        if props then for k, v in pairs(props) do box[k] = v end end
        box.Parent = parent
        bindSurface(box, "BackgroundColor3", "InputBg")
        if stroke == false then return box end
        addCorner(box, RADIUS.md)
        local st = addStroke(box, "BorderSoft", 1)
        addPad(box, 0, 9, 0, 9)
        box.Focused:Connect(function() tween(st, { Color = THEME.Accent, Transparency = 0 }, 0.12) end)
        box.FocusLost:Connect(function() tween(st, { Color = THEME.BorderSoft, Transparency = THEME.BorderSoftAlpha }, 0.12) end)
        return box, st
    end
    local function makeArmable(btn, idleText, armedText, onConfirm, onState)
        local armed, armToken = false, 0
        local function setArmed(v)
            armed = v
            armToken += 1
            if btn.Parent then btn.Text = v and armedText or idleText end
            if onState then onState(v) end
        end
        btn.Activated:Connect(function()
            if armed then
                setArmed(false)
                safeCall("confirm:" .. idleText, onConfirm)
                return
            end
            setArmed(true)
            local mine = armToken
            task.delay(3, function() if armed and mine == armToken and not isTornDown then setArmed(false) end end)
        end)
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
    if mountLabel == "PlayerGui" then ScreenGui.DisplayOrder = 1000 end -- stay above the game's own GUIs
    track(ScreenGui.Destroying:Connect(function() if teardownAll then teardownAll(true) end end))

    -- This hub among the open ones. `slot` is the first free number; it keeps new windows, pills and toasts apart.
    local hub = { gui = ScreenGui, slot = 0, scale = function() return uiScale end, close = function() if teardownAll then teardownAll() end end }
    do
        local taken = {}
        for name, h in pairs(hubs) do
            if h.gui.Parent then taken[h.slot] = true else hubs[name] = nil end
        end
        while taken[hub.slot] do hub.slot += 1 end
        hubs[cfg.GuiName] = hub
    end
    local hubTools = {}
    function hubTools.isOver(obj, at)
        local rel, size = at - obj.AbsolutePosition, obj.AbsoluteSize
        return rel.X >= 0 and rel.Y >= 0 and rel.X <= size.X and rel.Y <= size.Y
    end
    function hubTools.top(at) -- the front window, or the front one at that point
        local top = nil
        for _, h in pairs(hubs) do
            if h.gui.Parent and h.root and h.root.Visible and (not at or hubTools.isOver(h.root, at)) and (not top or h.gui.DisplayOrder > top.gui.DisplayOrder) then top = h end
        end
        return top
    end
    function hubTools.bringToFront()
        for _, h in pairs(hubs) do
            if h ~= hub and h.gui.Parent and h.gui.DisplayOrder >= ScreenGui.DisplayOrder then ScreenGui.DisplayOrder = h.gui.DisplayOrder + 1 end
        end
    end
    hubTools.bringToFront()
    function hubTools.stackToasts() -- every hub's toasts share the corner, one stack above the other
        local list, lift = {}, 0
        for _, h in pairs(hubs) do if h.toasts and h.gui.Parent then table.insert(list, h) end end
        table.sort(list, function(a, b) return a.slot < b.slot end)
        for _, h in ipairs(list) do
            h.toasts.Position = UDim2.new(1, -18, 1, -18 - math.ceil(lift / h.scale()))
            local height = h.toasts.AbsoluteSize.Y
            if height > 0 then lift += height + 8 end
        end
    end

    -- Everything that floats above the window (dropdown, picker, dialogs, toasts, pill, HUD) sits on one screen-sized
    -- layer that shares the window's UI Scale. Its size cancels the scale out, so (1, 1) is still the screen corner.
    local PopupLayer = make("Frame", { Name = "PopupLayer", Size = UDim2.fromScale(1 / uiScale, 1 / uiScale), BackgroundTransparency = 1, ZIndex = 20 }, ScreenGui)
    local popupScale = make("UIScale", { Scale = uiScale }, PopupLayer)
    -- Where a control is on that layer: its top-left corner, its size, and the size of the whole screen
    local function onPopupLayer(obj)
        return (obj.AbsolutePosition - ScreenGui.AbsolutePosition) / uiScale, obj.AbsoluteSize / uiScale, ScreenGui.AbsoluteSize / uiScale
    end

    local function getViewport()
        local vp = ScreenGui.AbsoluteSize
        if vp.X > 0 and vp.Y > 0 then return vp end
        local c = workspace.CurrentCamera
        return (c and c.ViewportSize) or Vector2.new(1920, 1080)
    end
    local function clampCenter(cx, cy, w, h, scale)
        local vp = getViewport()
        local sc = math.max(0.1, scale or uiScale)
        local effW, effH = w * sc, h * sc
        local minX = 80 - effW / 2
        local maxX = math.max(minX, vp.X - 80 + effW / 2)
        local minY = effH / 2
        local maxY = math.max(minY, vp.Y - 52 * sc + effH / 2)
        return math.floor(math.clamp(cx, minX, maxX) + 0.5), math.floor(math.clamp(cy, minY, maxY) + 0.5)
    end

    -- The size closest to (w, h) that fits on the screen
    local function fitWindow(w, h)
        local vp, sc = getViewport(), math.max(0.1, uiScale)
        return even(math.clamp(w, cfg.MinWidth, math.max(cfg.MinWidth, (vp.X - 24) / sc))),
               even(math.clamp(h, cfg.MinHeight, math.max(cfg.MinHeight, (vp.Y - 24) / sc)))
    end

    -- normalSize is the size the user wants; the window shrinks to fit a small screen and grows back later
    local normalSize, startPos = Vector2.new(cfg.Width, cfg.Height), UDim2.new(0.5, hub.slot * 32, 0.5, hub.slot * 32)
    local saved = cfg.SaveWindow and savedWindow or nil
    if saved and type(saved.w) == "number" and type(saved.h) == "number" then
        normalSize = Vector2.new(math.max(cfg.MinWidth, saved.w), math.max(cfg.MinHeight, saved.h))
    end
    local startW, startH = fitWindow(normalSize.X, normalSize.Y)
    if saved and type(saved.x) == "number" and type(saved.y) == "number" then
        local toCenter = (saved.anchor == "center") and 0 or uiScale / 2 -- before v3.4 the top-left corner was saved
        startPos = UDim2.fromOffset(clampCenter(saved.x + startW * toCenter, saved.y + startH * toCenter, startW, startH, uiScale))
    end

    local Root = make("Frame", {
        Name = "MainRoot", AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(startW, startH),
        Position = startPos, BackgroundTransparency = 1,
    }, ScreenGui)
    hub.root = Root
    local rootScale = make("UIScale", { Scale = uiScale }, Root)
    local rootTween, rootGoal, scaleTween = nil, nil, nil
    local function endScaleTween()
        if scaleTween then scaleTween:Cancel(); scaleTween = nil end
        rootScale.Scale = uiScale
    end
    -- Call before changing the window by hand: a running animation jumps to its end instead of stopping halfway
    local function endWindowTweens()
        endScaleTween()
        if not rootTween then return end
        rootTween:Cancel(); rootTween = nil
        Root.Size, Root.Position = rootGoal.Size, rootGoal.Position
    end
    local function animateWindow(size, pos)
        endWindowTweens()
        rootGoal = { Size = size, Position = pos }
        rootTween = tween(Root, rootGoal, 0.22)
    end
    local function getRootCenterPx()
        local vp = getViewport()
        return Root.Position.X.Scale * vp.X + Root.Position.X.Offset,
               Root.Position.Y.Scale * vp.Y + Root.Position.Y.Offset
    end

    -- Soft drop shadow: rounded layers { spread, transparency } that add up toward the window, set slightly low
    for _, layer in ipairs({ { 2, 0.88 }, { 4, 0.90 }, { 6, 0.925 }, { 9, 0.94 }, { 12, 0.95 }, { 16, 0.96 }, { 20, 0.97 }, { 25, 0.98 } }) do
        local spread, alpha = layer[1], layer[2]
        local f = make("Frame", {
            Size = UDim2.new(1, spread * 2, 1, spread * 2), Position = UDim2.fromOffset(-spread, 3 - spread),
            BackgroundColor3 = BLACK, BackgroundTransparency = alpha, BorderSizePixel = 0, ZIndex = 1,
        }, Root)
        addCorner(f, RADIUS.xl + spread)
    end

    local Window = make("Frame", {
        Name = "MainWindow", Size = UDim2.fromScale(1, 1), Active = true, -- Active: clicks don't reach the game behind
        BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = THEME.ShellAlpha,
        BorderSizePixel = 0, ZIndex = 2,
    }, Root)
    addCorner(Window, RADIUS.xl); addStroke(Window, "Border", 1)
    bindSurface(Window, "BackgroundColor3", "ShellBg", "ShellAlpha")

    -- Subtle top-edge inner specular highlight & header hairline divider
    local topSpec = make("Frame", {
        Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0),
        BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 3,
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
        paint(headerLine, { BackgroundTransparency = math.min(1, THEME.DividerAlpha + 0.02) }, 0.2)
    end, headerLine)

    -- Delayed fade-in hover tooltip (for text that had to be cut short, and hints)
    local Tooltip = make("TextLabel", {
        Name = "RowTooltip", AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromOffset(260, 0),
        BackgroundColor3 = THEME.GroupBg, BackgroundTransparency = 1, BorderSizePixel = 0,
        TextColor3 = THEME.TextPrimary, TextTransparency = 1,
        Font = Enum.Font.BuilderSans, TextSize = FONT.body, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 50, Visible = false,
    }, PopupLayer)
    addCorner(Tooltip, RADIUS.sm); addPad(Tooltip, 6, 9, 6, 9)
    local tipStroke = addStroke(Tooltip, "Border", 1, 1)
    bindSurface(Tooltip, "BackgroundColor3", "GroupBg", nil, 0)

    local tooltipOwner = nil
    local function hideTooltip(lbl)
        if tooltipOwner == nil or (lbl ~= nil and tooltipOwner ~= lbl) then return end
        tooltipOwner = nil
        Tooltip.Visible = false
    end
    local function attachTooltip(lbl, tip) -- tip() returns other text to show, or nil for none
        lbl.MouseEnter:Connect(function()
            if tip then
                if not tip() then return end
            elseif lbl.Text == "" or lbl.TextFits then return end
            hideTooltip()
            tooltipOwner = lbl
            task.delay(0.32, function()
                if isTornDown or tooltipOwner ~= lbl or Tooltip.Visible or not lbl.Parent or (not tip and lbl.TextFits) then return end
                local text = tip and tip() or (not tip and lbl.Text)
                if not text then return end
                local at, size, screen = onPopupLayer(lbl)
                local w = math.clamp(size.X + 20, 200, 320)
                local x = math.clamp(at.X, 6, math.max(6, screen.X - w - 6))
                local y = at.Y + size.Y + 6
                if y + 60 > screen.Y then y = math.max(6, at.Y - 40) end
                Tooltip.Text, Tooltip.Size, Tooltip.Position = text, UDim2.fromOffset(w, 0), UDim2.fromOffset(math.floor(x), math.floor(y))
                Tooltip.BackgroundTransparency, Tooltip.TextTransparency, tipStroke.Transparency = 1, 1, 1
                Tooltip.Visible = true
                tween(Tooltip, { BackgroundTransparency = 0.04, TextTransparency = 0 }, 0.14)
                tween(tipStroke, { Transparency = THEME.BorderAlpha }, 0.14)
            end)
        end)
        lbl.MouseLeave:Connect(function() hideTooltip(lbl) end)
    end

    -- Scrolls until measure() (pixels still to go) reaches zero. It measures where things really are each frame
    -- instead of trusting one calculation, so it lands right at any UI Scale and while layout is still settling.
    local function settleScroll(scroll, measure)
        for _ = 1, 5 do
            RunService.RenderStepped:Wait()
            local delta = not isTornDown and scroll.Parent and measure()
            if not delta or math.abs(delta) < 1 then return end
            scroll.CanvasPosition = Vector2.new(0, math.max(0, scroll.CanvasPosition.Y + delta))
        end
    end
    -- Scrolls just far enough to show the span between two heights: span() returns top, bottom in screen pixels
    local function scrollIntoView(scroll, span)
        task.spawn(settleScroll, scroll, function()
            local top, bottom = span()
            if not top then return nil end
            local viewTop = scroll.AbsolutePosition.Y
            return math.min(0, top - viewTop) + math.max(0, bottom - viewTop - scroll.AbsoluteSize.Y)
        end)
    end

    -- Floating dropdown overlay (filter box at 8+ items, keyboard nav, options can change while it is open).
    -- Only the rows in view exist: a ring of 12 row widgets is re-used while scrolling, so a list with
    -- hundreds of options opens as fast as a short one.
    local DROP_ROW, DROP_STEP, DROP_GAP, DROP_RING = 28, 30, 5, 12 -- row height, row to row, gap around the rows, row widgets
    local DropdownBackdrop = make("TextButton", { Name = "DropdownBackdrop", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 20, Visible = false }, PopupLayer)
    local DropdownPanel = make("Frame", { Name = "DropdownPanel", BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, ZIndex = 21, Visible = false, Active = true, ClipsDescendants = true }, PopupLayer)
    addCorner(DropdownPanel, RADIUS.md); addStroke(DropdownPanel, "Border", 1)
    bindSurface(DropdownPanel, "BackgroundColor3", "GroupBg")

    local DropdownFilter = make("Frame", { Size = UDim2.new(1, -10, 0, 26), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = THEME.InputBg, BorderSizePixel = 0, Visible = false }, DropdownPanel)
    addCorner(DropdownFilter, RADIUS.sm); addStroke(DropdownFilter, "BorderSoft", 1)
    bindSurface(DropdownFilter, "BackgroundColor3", "InputBg")
    local DropdownFilterBox = make("TextBox", {
        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1,
        Text = "", PlaceholderText = "Filter...", TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = THEME.TextPrimary, PlaceholderColor3 = THEME.TextMuted,
        Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, ClearTextOnFocus = false,
    }, DropdownFilter)

    local DropdownScroll = make("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.ScrollBar, ScrollBarImageTransparency = 0.45,
    }, DropdownPanel)
    bindSurface(DropdownScroll, "ScrollBarImageColor3", "ScrollBar", nil, 0)
    -- As tall as the whole list: gives the canvas its size and shows how far it is scrolled. (The gap around the rows
    -- is part of their places: without a layout object, padding in a ScrollingFrame moves rows but doesn't narrow them.)
    local DropdownSpacer = make("Frame", { Size = UDim2.fromOffset(1, 0), BackgroundTransparency = 1 }, DropdownScroll)
    local DropdownEmpty = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, DROP_ROW), Position = UDim2.fromOffset(0, DROP_GAP), BackgroundTransparency = 1, Text = "",
        TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, Visible = false,
    }, DropdownScroll)

    local drop, dropRows = nil, {} -- drop: the open dropdown, or nil
    local closeColorPicker = noop -- defined with the color picker
    local function closeDropdown()
        hideTooltip()
        if not drop then return end
        drop = nil
        DropdownBackdrop.Visible, DropdownPanel.Visible = false, false
    end
    local function closePopups() closeDropdown(); closeColorPicker() end
    DropdownBackdrop.Activated:Connect(closeDropdown)

    local function paintDropRow(r, dur)
        local on = drop.isSelected and drop.isSelected(r.idx, drop.options[r.idx]) and true or false
        local hot = r.hover or drop.focus == r.slot
        local props = {
            BackgroundColor3 = hot and THEME.RowHover or THEME.PillBg,
            BackgroundTransparency = hot and 0.1 or (on and 0.15 or 1),
            TextColor3 = (hot or on) and THEME.TextPrimary or THEME.TextSecondary,
        }
        r.dot.Visible = on
        if dur then tween(r.btn, props, dur) else setProps(r.btn, props) end
    end
    local function paintDropRows()
        for _, r in ipairs(dropRows) do if r.idx then paintDropRow(r, 0.08) end end
    end
    local function pickDropdown(idx)
        local d = drop
        if not d.multi then closeDropdown() end
        safeCall("dropdown", d.onSelect, idx, d.options[idx])
        if drop == d then paintDropRows() end
    end
    local function addDropRow()
        local btn = make("TextButton", {
            Size = UDim2.new(1, -2 * DROP_GAP, 0, DROP_ROW), BackgroundTransparency = 1, BorderSizePixel = 0,
            Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, AutoButtonColor = false, Visible = false,
        }, DropdownScroll)
        addCorner(btn, RADIUS.sm); addPad(btn, 0, 20, 0, 9)
        local dot = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(6, 6), Position = UDim2.new(1, 6, 0.5, 0), BackgroundColor3 = THEME.ToggleOn, BorderSizePixel = 0, Visible = false }, btn)
        addCorner(dot, RADIUS.pill)
        local r = { btn = btn, dot = dot, hover = false }
        table.insert(dropRows, r)
        btn.MouseEnter:Connect(function()
            r.hover = true
            if drop and r.idx then drop.focus = 0; paintDropRows() end
        end)
        btn.MouseLeave:Connect(function()
            r.hover = false
            if drop and r.idx then paintDropRow(r, 0.08) end
        end)
        btn.Activated:Connect(function() if drop and r.idx then pickDropdown(r.idx) end end)
    end
    -- refill: the options changed, so every row needs new content; fromTop: the list was just scrolled to its start
    local function renderDropdown(refill, fromTop)
        if not drop then return end
        while refill and #dropRows < math.min(DROP_RING, #drop.options) do addDropRow() end
        local ring = #dropRows
        local scrolled = fromTop and 0 or (DropdownScroll.AbsolutePosition.Y - DropdownSpacer.AbsolutePosition.Y) / uiScale
        local first = math.max(1, math.floor(scrolled / DROP_STEP)) -- keeps one spare row above the view
        for slot = first, first + ring - 1 do
            local r, idx = dropRows[(slot - 1) % ring + 1], drop.view[slot]
            if refill or r.slot ~= slot or r.idx ~= idx then
                r.slot, r.idx, r.hover = slot, idx, false
                r.btn.Visible = (idx ~= nil)
                if idx then
                    r.btn.Position = UDim2.fromOffset(DROP_GAP, DROP_GAP + (slot - 1) * DROP_STEP)
                    r.btn.Text = optionLabel(drop.options[idx])
                    paintDropRow(r)
                end
            end
        end
    end
    DropdownScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function() renderDropdown() end)
    DropdownSpacer:GetPropertyChangedSignal("AbsolutePosition"):Connect(function() renderDropdown() end)

    -- Works out which options match the filter; returns the panel height that fits them
    local function filterDropdown()
        local options, view, q = drop.options, {}, string.lower(trimStr(drop.query))
        for i, opt in ipairs(options) do
            if q == "" or string.find(string.lower(optionLabel(opt)), q, 1, true) then table.insert(view, i) end
        end
        drop.view, drop.focus = view, (q ~= "" and #view > 0) and 1 or 0 -- Enter takes the best match while filtering
        -- 1 px less than the panel: rounding would otherwise show a scrollbar at some UI scales although every row fits
        DropdownSpacer.Size = UDim2.fromOffset(1, math.max(1, #view) * DROP_STEP - 3 + 2 * DROP_GAP)
        DropdownEmpty.Visible = (#view == 0)
        DropdownEmpty.Text = (#options == 0) and "Nothing to pick yet" or "No matching items"
        return math.min(math.max(1, #view) * DROP_STEP + 8 + drop.top, drop.maxH)
    end
    DropdownFilterBox:GetPropertyChangedSignal("Text"):Connect(function()
        if not drop or drop.query == DropdownFilterBox.Text then return end
        drop.query = DropdownFilterBox.Text
        local h = filterDropdown()
        DropdownScroll.CanvasPosition = Vector2.zero
        renderDropdown(true, true)
        tween(DropdownPanel, { Size = UDim2.fromOffset(drop.w, h) }, 0.1)
    end)
    -- Swaps the options under a dropdown that is open right now (e.g. a player just left)
    local function refreshDropdown(btn, options)
        if not drop or drop.btn ~= btn then return end
        drop.options = options
        DropdownPanel.Size = UDim2.fromOffset(drop.w, filterDropdown())
        renderDropdown(true)
    end

    local function moveDropFocus(dir)
        local n = #drop.view
        if n == 0 then return end
        local from = (drop.focus > 0 and drop.focus) or drop.start or (dir > 0 and 0 or n + 1)
        drop.focus = (from + dir - 1) % n + 1
        for _, r in ipairs(dropRows) do r.hover = false end
        local d = drop
        scrollIntoView(DropdownScroll, function()
            if drop ~= d or d.focus == 0 then return nil end
            local top = DropdownSpacer.AbsolutePosition.Y + (d.focus - 1) * DROP_STEP * uiScale
            return top, top + (DROP_ROW + 2 * DROP_GAP) * uiScale
        end)
        paintDropRows()
    end

    local function openDropdown(anchorBtn, options, isSelectedFn, onSelect, minWidth, multiMode)
        if drop and drop.btn == anchorBtn then closeDropdown(); return end
        hideTooltip()
        options = options or {}
        local filterable = #options >= 8
        local at, size, screen = onPopupLayer(anchorBtn)
        local winAt, winSize = onPopupLayer(Root)
        drop = {
            btn = anchorBtn, options = options, isSelected = isSelectedFn, onSelect = onSelect, multi = multiMode,
            view = {}, focus = 0, query = "", top = filterable and 34 or 0, maxH = filterable and 244 or 210,
            w = math.floor(math.max(size.X, minWidth or 154)),
        }
        local mine = drop
        DropdownFilter.Visible = filterable
        DropdownFilterBox.Text = ""
        DropdownScroll.Position = UDim2.fromOffset(0, drop.top)
        DropdownScroll.Size = UDim2.new(1, 0, 1, -drop.top)
        DropdownScroll.CanvasPosition = Vector2.zero

        -- Open downward inside the window if it fits, else upward, else wherever the screen has more room
        local h = filterDropdown()
        local above, below = at.Y - 8, screen.Y - 12 - (at.Y + size.Y)
        local inWindow = math.min(below, winAt.Y + winSize.Y - 12 - (at.Y + size.Y))
        local openUp = h > inWindow and (h <= above or above > below)
        drop.maxH = math.min(drop.maxH, math.max(64 + drop.top, math.floor(openUp and above or below)))
        h = math.min(h, drop.maxH)
        DropdownPanel.AnchorPoint = Vector2.new(0, openUp and 1 or 0)
        DropdownPanel.Position = UDim2.fromOffset(
            math.floor(math.clamp(at.X + size.X - drop.w, 4, math.max(4, screen.X - drop.w - 4)) + 0.5),
            math.floor((openUp and at.Y - 4 or at.Y + size.Y + 4) + 0.5)
        )
        DropdownPanel.Size = UDim2.fromOffset(drop.w, 0)
        DropdownBackdrop.Visible, DropdownPanel.Visible = true, true
        renderDropdown(true, true)
        tween(DropdownPanel, { Size = UDim2.fromOffset(drop.w, h) }, 0.12)

        if isSelectedFn and not multiMode then
            for slot, i in ipairs(drop.view) do
                if isSelectedFn(i, options[i]) then drop.start = slot; break end
            end
            if drop.start and drop.start > 4 then
                task.spawn(settleScroll, DropdownScroll, function()
                    if drop ~= mine or mine.query ~= "" or mine.focus > 0 then return nil end
                    return DropdownSpacer.AbsolutePosition.Y + (mine.start - 3) * DROP_STEP * uiScale - DropdownScroll.AbsolutePosition.Y
                end)
            end
        end
    end

    -- Activity log: every toast and UI:log() line, kept in _log.txt so it survives a server hop
    do
        local path, entries, views = cfgDir .. "/_log.txt", {}, {}
        local saving = false
        hub.logEntries, hub.logViews = entries, views
        if cfg.SaveLog and fsRead and fsIsFile and fsIsFile(path) then
            local ok, list = pcall(function() return HttpService:JSONDecode(fsRead(path)) end)
            for _, e in ipairs(ok and type(list) == "table" and list or {}) do
                if type(e) == "table" and type(e.text) == "string" and type(e.time) == "number" then
                    table.insert(entries, { time = e.time, text = e.text, kind = type(e.kind) == "string" and e.kind or "info", count = tonumber(e.count) or 1 })
                end
            end
        end
        function hub.saveLog()
            if not saving then return end
            saving = false
            ensureDir(cfgDir)
            pcall(function() fsWrite(path, HttpService:JSONEncode(entries)) end)
        end
        local function changed()
            for _, sync in ipairs(views) do sync() end
            if saving or not (cfg.SaveLog and fsWrite) then return end
            saving = true
            task.delay(1.5, hub.saveLog)
        end
        function hub.log(text, kind)
            text = tostring(text)
            if #text > 300 then text = text:sub(1, utf8.offset(text, 0, 298) - 1) .. "..." end
            kind = kind and tostring(kind) or "info"
            local last = entries[#entries]
            if last and last.text == text and last.kind == kind then
                last.count += 1; last.time = os.time()
            else
                table.insert(entries, { time = os.time(), text = text, kind = kind, count = 1 })
                if #entries > 100 then table.remove(entries, 1) end
            end
            changed()
        end
        function hub.clearLog() table.clear(entries); changed() end
        function hub.logTime(e)
            return os.date(os.date("%x", e.time) == os.date("%x") and "%H:%M" or "%d %b %H:%M", e.time)
        end
    end

    -- Toast notification stack (dedup + optional action button)
    local ToastStack = make("Frame", {
        Name = "ToastStack", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.fromOffset(290, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 40,
    }, PopupLayer)
    make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right }, ToastStack)
    hub.toasts = ToastStack
    ToastStack:GetPropertyChangedSignal("AbsoluteSize"):Connect(hubTools.stackToasts)
    hubTools.stackToasts()

    local toastSeq, activeToasts, recentToasts, stayingToasts = 0, {}, {}, {} -- stayingToasts: cards that wait for a click
    onThemeChange(function()
        for _, card in ipairs(activeToasts) do paint(card, { BackgroundColor3 = THEME.GroupBg }, 0.2) end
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
        local dedupKey, now = tStr .. "\0" .. mStr, os.clock()
        for k, ts in pairs(recentToasts) do if now - ts >= 1 then recentToasts[k] = nil end end
        if recentToasts[dedupKey] then return end
        recentToasts[dedupKey] = now
        if not (nOpts and nOpts.log == false) then hub.log(mStr ~= "" and (tStr .. ": " .. mStr) or tStr, kind) end

        toastSeq += 1
        local dur, accent = tonumber(duration) or 3.5, toastColor(kind)
        while #activeToasts >= 4 do -- the oldest makes room, but one that waits for a click only if they all do
            local out = 1
            for i, c in ipairs(activeToasts) do if not stayingToasts[c] then out = i; break end end
            local old = table.remove(activeToasts, out)
            stayingToasts[old] = nil
            old:Destroy()
        end

        local fades = {} -- { instance, transparency property, value once shown }
        local function fadeIn(inst, prop, shown) inst[prop] = 1; table.insert(fades, { inst, prop, shown }); return inst end

        local card = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.GroupBg,
            BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = toastSeq,
        }, ToastStack)
        addCorner(card, RADIUS.lg)
        fadeIn(card, "BackgroundTransparency", 0.06)
        fadeIn(addStroke(card, "Border", 1, 1), "Transparency", THEME.BorderAlpha)
        local dot = fadeIn(make("Frame", { Size = UDim2.fromOffset(7, 7), Position = UDim2.fromOffset(14, 15), BackgroundColor3 = accent, BorderSizePixel = 0 }, card), "BackgroundTransparency", 0)
        addCorner(dot, RADIUS.pill)
        local bar = fadeIn(make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -5), Size = UDim2.new(1, -28, 0, 2), BackgroundColor3 = accent, BorderSizePixel = 0 }, card), "BackgroundTransparency", 0.45)
        addCorner(bar, RADIUS.pill)

        local body = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, card)
        addPad(body, 10, 14, 14, 29)
        make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, body)
        fadeIn(make("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = tStr, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.sub, LayoutOrder = 1 }, body), "TextTransparency", 0)
        if mStr ~= "" then
            fadeIn(make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = mStr, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = FONT.body, LayoutOrder = 2 }, body), "TextTransparency", 0)
        end
        table.insert(activeToasts, card)

        local dismissed = false
        local function dismiss()
            if dismissed or isTornDown or not card.Parent then return end
            dismissed = true
            stayingToasts[card] = nil
            for _, f in ipairs(fades) do tween(f[1], { [f[2]] = 1 }, 0.18) end
            task.delay(0.2, function()
                local idx = table.find(activeToasts, card)
                if idx then table.remove(activeToasts, idx) end
                card:Destroy()
            end)
        end
        if nOpts and nOpts.actionText and type(nOpts.onAction) == "function" then
            local row = make("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = 3 }, body)
            local btn = make("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), Position = UDim2.fromOffset(0, 4),
                BackgroundColor3 = THEME.PillBg, BorderSizePixel = 0, Text = tostring(nOpts.actionText), TextColor3 = THEME.TextPrimary,
                Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, AutoButtonColor = false,
            }, row)
            addCorner(btn, RADIUS.sm); addPad(btn, 0, 10, 0, 10)
            fadeIn(btn, "BackgroundTransparency", 0); fadeIn(btn, "TextTransparency", 0)
            fadeIn(addStroke(btn, "BorderSoft", 1, 1), "Transparency", THEME.BorderSoftAlpha)
            btn.Activated:Connect(function()
                if dismissed then return end
                safeCall("toast:" .. btn.Text, nOpts.onAction)
                dismiss()
            end)
        end
        card.Activated:Connect(dismiss)
        for _, f in ipairs(fades) do tween(f[1], { [f[2]] = f[3] }, 0.18) end
        bar.Visible = dur < math.huge -- math.huge: stays until it is clicked
        if not bar.Visible then stayingToasts[card] = true; return end
        TweenService:Create(bar, TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(0, 2) }):Play()
        task.delay(dur, dismiss)
    end

    -- Free-floating widgets (reopen pill, mini HUD): drag them anywhere. The pixel they were dropped at is remembered,
    -- so a new UI Scale, a smaller screen or longer text never leaves them off screen.
    local floating = setmetatable({}, WEAK_KEYS)
    local function clampFloating(obj, pos)
        local room = ScreenGui.AbsoluteSize - obj.AbsoluteSize
        return Vector2.new(math.floor(math.clamp(pos.X, 6, math.max(6, room.X - 6)) + 0.5), math.floor(math.clamp(pos.Y, 6, math.max(6, room.Y - 6)) + 0.5))
    end
    local function placeFloating(obj)
        if not floating[obj] then return end
        local pos = clampFloating(obj, floating[obj]) / uiScale
        obj.Position = UDim2.fromOffset(math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5)) -- offsets lose their decimals
    end
    local function makeFloating(obj, onDone) -- onDone(moved) runs on release
        obj:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() placeFloating(obj) end)
        obj.InputBegan:Connect(function(inp)
            if not isPress(inp) then return end
            local origin, moved, start = obj.AbsolutePosition - ScreenGui.AbsolutePosition, false, nil
            start = followDrag(inp, function(pos)
                moved = moved or (pos - start).Magnitude >= 6
                if not moved then return end
                floating[obj] = clampFloating(obj, origin + pos - start)
                placeFloating(obj)
            end, function(released) if released and onDone then onDone(moved) end end)
        end)
    end

    -- Floating draggable reopen pill
    local FLOAT_HOME = UDim2.new(0, 18, 1, -54 - hub.slot * 42)
    local FloatBtn = make("TextButton", {
        Name = "FloatingToggle", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 34),
        Position = FLOAT_HOME, BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = 0.12,
        Text = "", AutoButtonColor = false, Visible = false, ZIndex = 35,
    }, PopupLayer)
    if cfg.SaveWindow and savedFloatPos and type(savedFloatPos.x) == "number" and type(savedFloatPos.y) == "number" then
        floating[FloatBtn] = Vector2.new(savedFloatPos.x, savedFloatPos.y)
        placeFloating(FloatBtn)
    end
    addCorner(FloatBtn, RADIUS.pill); addStroke(FloatBtn, "Border", 1); addPad(FloatBtn, 0, 14, 0, 12)
    make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, FloatBtn)
    do
        local dot = make("Frame", { Size = UDim2.fromOffset(7, 7), BackgroundColor3 = THEME.TextSecondary, BorderSizePixel = 0, LayoutOrder = 1 }, FloatBtn)
        addCorner(dot, RADIUS.pill); bindSurface(dot, "BackgroundColor3", "TextSecondary")
    end
    make("TextLabel", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), BackgroundTransparency = 1, Text = cfg.Title, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.body, LayoutOrder = 2 }, FloatBtn)
    bindSurface(FloatBtn, "BackgroundColor3", "ShellBg")
    FloatBtn.MouseEnter:Connect(function() tween(FloatBtn, { BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 0.05 }, 0.1) end)
    FloatBtn.MouseLeave:Connect(function() tween(FloatBtn, { BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = 0.12 }, 0.12) end)

    local stopMotion = noop    -- ends the window drag / resize in progress
    local closeModal = noop    -- defined with the dialogs
    local capture = nil        -- keybind button waiting for a key: { button, finish(keyCode | nil | false) }
    local function setVisible(show)
        show = (show == true)
        if show == Root.Visible then return end
        closePopups(); stopMotion()
        if capture then capture.finish(false) end
        endScaleTween()
        Root.Visible = show
        FloatBtn.Visible = not show and cfg.FloatingToggle and not isTornDown
        if show then
            rootScale.Scale = uiScale * 0.95
            scaleTween = tween(rootScale, { Scale = uiScale }, 0.16)
        else
            closeModal()
            local box = UserInputService:GetFocusedTextBox()
            if box and box:IsDescendantOf(ScreenGui) then box:ReleaseFocus() end -- don't type into a hidden window
        end
    end
    makeFloating(FloatBtn, function(moved)
        if not moved then setVisible(true); hubTools.bringToFront(); return end
        if not cfg.SaveWindow then return end
        savedFloatPos = { x = floating[FloatBtn].X, y = floating[FloatBtn].Y }
        writeMeta()
    end)

    -- Forward-declare maximize state so viewport resize can re-size maximized windows
    local winMaximized = false
    local function computeMaximizedSize(scale)
        local vp = getViewport()
        local sc = math.max(0.1, scale or uiScale)
        local maxW = math.max(100, math.floor((vp.X - 16) / sc))
        local maxH = math.max(100, math.floor((vp.Y - 16) / sc))
        local w = math.clamp((vp.X * 0.88) / sc, math.min(cfg.MinWidth, maxW), math.min(1400 / sc, maxW))
        local h = math.clamp((vp.Y * 0.88) / sc, math.min(cfg.MinHeight, maxH), math.min(900 / sc, maxH))
        return even(w), even(h)
    end

    -- When the screen changes size (window resized, phone rotated) keep everything on it
    local function clampToViewport()
        local vp = getViewport()
        if vp.X <= 0 or vp.Y <= 0 then return end
        closePopups(); endWindowTweens()
        if winMaximized then
            Root.Size = UDim2.fromOffset(computeMaximizedSize(uiScale))
        else
            local w, h = fitWindow(normalSize.X, normalSize.Y)
            Root.Size = UDim2.fromOffset(w, h)
            if Root.Position.X.Scale == 0 then -- moved by hand; otherwise it simply stays centered
                Root.Position = UDim2.fromOffset(clampCenter(Root.Position.X.Offset, Root.Position.Y.Offset, w, h, uiScale))
            end
        end
        for obj in pairs(floating) do placeFloating(obj) end
    end
    ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(clampToViewport)

    -- Header bar
    local Header = make("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true }, Window)
    make("TextLabel", { Size = UDim2.fromOffset(28, 32), Position = UDim2.new(0, 13, 0.5, -16), BackgroundTransparency = 1, Text = cfg.Glyph, TextColor3 = THEME.TextPrimary, Font = Enum.Font.Merriweather, TextSize = FONT.glyph }, Header)
    local TitleRow = make("Frame", { Size = UDim2.new(1, -170, 0, 18), Position = UDim2.fromOffset(48, 9), BackgroundTransparency = 1 }, Header)
    make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, TitleRow)
    local TitleLbl = make("TextLabel", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1, Text = cfg.Title, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.title, LayoutOrder = 1 }, TitleRow)
    local VersionBadge = make("TextLabel", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), BackgroundColor3 = THEME.PillBg, Text = cfg.Version, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption, LayoutOrder = 2 }, TitleRow)
    addCorner(VersionBadge, RADIUS.xs); addPad(VersionBadge, 0, 6, 0, 6)
    bindSurface(VersionBadge, "BackgroundColor3", "PillBg")
    local SubLbl = make("TextLabel", { Size = UDim2.new(1, -170, 0, 14), Position = UDim2.fromOffset(48, 28), BackgroundTransparency = 1, Text = formatSubtitle(), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSans, TextSize = FONT.caption }, Header)

    local closeArmed = false
    local function refreshSubtitle()
        SubLbl.Text = closeArmed and "Click again to close" or formatSubtitle()
    end

    -- Drag, resize & maximize
    local restorePos = nil
    -- Runs move(delta, centerX, centerY, size) while the pointer is held; saves only if the window really changed
    local function beginMotion(inp, move)
        closePopups(); stopMotion(); endWindowTweens()
        local cx, cy = getRootCenterPx()
        local pos0, size0, start = Root.Position, Root.Size, nil
        start, stopMotion = followDrag(inp, function(pos) move(pos - start, cx, cy, size0) end, function()
            stopMotion = noop
            local pos, size = Root.Position, Root.Size
            if size ~= size0 then normalSize = Vector2.new(size.X.Offset, size.Y.Offset) end
            if not cfg.SaveWindow or isTornDown or (pos == pos0 and size == size0) then return end
            writeMeta({ x = pos.X.Offset, y = pos.Y.Offset, w = normalSize.X, h = normalSize.Y, anchor = "center" })
        end)
    end

    -- Icon buttons on the right of the header; setHot(bool) recolors the icon on hover
    local function makeHeaderBtn(name, xOff, setHot)
        local b = make("TextButton", { Name = name, Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, xOff, 0.5, -15), BackgroundColor3 = THEME.PillBg, BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, Header)
        addCorner(b, RADIUS.md)
        bindSurface(b, "BackgroundColor3", "PillBg")
        b.MouseEnter:Connect(function() tween(b, { BackgroundTransparency = 0.25 }); setHot(true) end)
        b.MouseLeave:Connect(function() tween(b, { BackgroundTransparency = 1 }); setHot(false) end)
        return b
    end

    local minLine, maxStroke
    local MinBtn = makeHeaderBtn("MinBtn", -108, function(hot) tween(minLine, { BackgroundColor3 = hot and THEME.TextPrimary or THEME.TextSecondary }) end)
    minLine = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 1), BackgroundColor3 = THEME.TextSecondary, BorderSizePixel = 0 }, MinBtn)
    bindSurface(minLine, "BackgroundColor3", "TextSecondary")
    MinBtn.Activated:Connect(function() setVisible(false) end)

    local MaxBtn = makeHeaderBtn("MaxBtn", -74, function(hot) tween(maxStroke, { Color = hot and THEME.TextPrimary or THEME.TextSecondary }) end)
    local maxBox = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 }, MaxBtn)
    addCorner(maxBox, 2)
    maxStroke = addStroke(maxBox, "TextSecondary", 1)

    local function setMaximized(v)
        winMaximized = v
        maxBox.Size = v and UDim2.fromOffset(8, 8) or UDim2.fromOffset(10, 10)
    end
    local function toggleMaximize()
        closePopups(); stopMotion(); endWindowTweens()
        if not winMaximized then
            restorePos = Root.Position
            animateWindow(UDim2.fromOffset(computeMaximizedSize(uiScale)), UDim2.fromScale(0.5, 0.5))
        else
            local w, h = fitWindow(normalSize.X, normalSize.Y)
            local pos = restorePos
            if pos.X.Scale == 0 then pos = UDim2.fromOffset(clampCenter(pos.X.Offset, pos.Y.Offset, w, h, uiScale)) end
            animateWindow(UDim2.fromOffset(w, h), pos)
        end
        setMaximized(not winMaximized)
    end
    MaxBtn.Activated:Connect(toggleMaximize)

    local CloseBtn
    CloseBtn = makeHeaderBtn("CloseBtn", -40, function(hot)
        if closeArmed then
            tween(CloseBtn, { BackgroundTransparency = 0.1 }) -- stays lit until it is confirmed or times out
        else
            tween(CloseBtn, { TextColor3 = hot and THEME.DangerText or THEME.TextSecondary })
        end
    end)
    CloseBtn.Text, CloseBtn.TextColor3, CloseBtn.Font, CloseBtn.TextSize = "×", THEME.TextSecondary, Enum.Font.BuilderSans, 26
    makeArmable(CloseBtn, "×", "?", function() teardownAll() end, function(armed)
        closeArmed = armed
        refreshSubtitle()
        CloseBtn.TextSize = armed and 16 or 26
        tween(CloseBtn, {
            BackgroundTransparency = armed and 0.1 or 1, BackgroundColor3 = armed and THEME.Danger or THEME.PillBg,
            TextColor3 = armed and THEME.TextPrimary or THEME.TextSecondary,
        }, 0.12)
    end)

    do
        local lastClick = 0
        Header.InputBegan:Connect(function(inp)
            if not isPress(inp) then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                local now = os.clock()
                if now - lastClick < 0.3 then lastClick = 0; toggleMaximize(); return end
                lastClick = now
            end
            if winMaximized then return end
            beginMotion(inp, function(delta, cx, cy, size)
                Root.Position = UDim2.fromOffset(clampCenter(cx + delta.X, cy + delta.Y, size.X.Offset, size.Y.Offset, uiScale))
            end)
        end)
    end

    -- Bottom-right resize grip (the top-left corner stays put)
    do
        local grip = make("TextButton", { Name = "ResizeGrip", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 10 }, Window)
        local lines = {}
        for _, ln in ipairs({ { 10, 5 }, { 6, 3 } }) do
            local g = make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -ln[2], 1, -ln[2]), Size = UDim2.fromOffset(ln[1], 1), Rotation = -45, BackgroundColor3 = THEME.TextMuted, BackgroundTransparency = 0.55, BorderSizePixel = 0 }, grip)
            bindSurface(g, "BackgroundColor3", "TextMuted")
            table.insert(lines, g)
        end
        local function setHot(hot)
            for _, g in ipairs(lines) do tween(g, { BackgroundColor3 = hot and THEME.TextPrimary or THEME.TextMuted, BackgroundTransparency = hot and 0.1 or 0.55 }, 0.12) end
        end
        grip.MouseEnter:Connect(function() setHot(true) end)
        grip.MouseLeave:Connect(function() setHot(false) end)
        grip.InputBegan:Connect(function(inp)
            if not isPress(inp) then return end
            beginMotion(inp, function(delta, cx, cy, size)
                if winMaximized then setMaximized(false) end
                local vp, sc = getViewport(), math.max(0.1, uiScale)
                local left, top = cx - size.X.Offset * sc / 2, cy - size.Y.Offset * sc / 2
                local maxW = math.max(cfg.MinWidth, math.floor((vp.X - left - 8) / sc))
                local maxH = math.max(cfg.MinHeight, math.floor((vp.Y - top - 8) / sc))
                local w = even(math.clamp(size.X.Offset + delta.X / sc, cfg.MinWidth, maxW))
                local h = even(math.clamp(size.Y.Offset + delta.Y / sc, cfg.MinHeight, maxH))
                Root.Size = UDim2.fromOffset(w, h)
                Root.Position = UDim2.fromOffset(math.floor(left + w * sc / 2 + 0.5), math.floor(top + h * sc / 2 + 0.5))
            end)
        end)
    end

    -- Sidebar & ContentArea
    local Sidebar = make("Frame", { Size = UDim2.new(0, 154, 1, -52), Position = UDim2.fromOffset(0, 52), BackgroundTransparency = 1 }, Window)
    local SideList = make("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -48), BackgroundTransparency = 1, BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 2, ScrollBarImageColor3 = THEME.ScrollBar, ScrollBarImageTransparency = 0.45 }, Sidebar)
    addPad(SideList, 6, 10, 4, 12)
    make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, SideList)
    bindSurface(SideList, "ScrollBarImageColor3", "ScrollBar", nil, 0)

    local SideFooter = make("TextLabel", { Size = UDim2.new(1, -22, 0, 28), Position = UDim2.new(0, 12, 1, -36), BackgroundColor3 = THEME.GroupBg, BackgroundTransparency = 0.35, Text = cfg.Status, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption, TextTruncate = Enum.TextTruncate.AtEnd }, Sidebar)
    addCorner(SideFooter, RADIUS.md); addPad(SideFooter, 0, 8, 0, 8); addStroke(SideFooter, "BorderSoft", 1)
    bindSurface(SideFooter, "BackgroundColor3", "GroupBg")

    local ContentArea = make("Frame", { Size = UDim2.new(1, -164, 1, -60), Position = UDim2.fromOffset(156, 52), BackgroundColor3 = THEME.PanelBg, BackgroundTransparency = 0.03, BorderSizePixel = 0, ClipsDescendants = true }, Window)
    addCorner(ContentArea, RADIUS.lg); addStroke(ContentArea, "BorderSoft", 1)
    bindSurface(ContentArea, "BackgroundColor3", "PanelBg")

    -- Shared tints for buttons, tab badges and banners: fill, text, border, border transparency
    local function tintOf(kind)
        if kind == "accent" then return THEME.AccentFill, THEME.TextPrimary, THEME.AccentBorder, 0.55
        elseif kind == "success" then return THEME.SuccessTintBg, THEME.SuccessText, THEME.SuccessTintBorder, 0
        elseif kind == "warning" then return THEME.WarningTintBg, THEME.WarningText, THEME.WarningTintBorder, 0.25
        elseif kind == "danger" or kind == "error" then return THEME.DangerTintBg, THEME.DangerText, THEME.DangerTintBorder, 0 end
        return THEME.PillBg, THEME.TextPrimary, THEME.BorderSoft, THEME.BorderSoftAlpha
    end

    -- Shared button builders
    local function makePillButton(parent, size, pos, text, style, callback)
        local kind, hovered, pressed = style or "default", false, false
        local bg, tc, sc, stTr = tintOf(kind)
        local b = make("TextButton", { Size = size, Position = pos, BackgroundColor3 = bg, BorderSizePixel = 0, Text = text, TextColor3 = tc, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, AutoButtonColor = false, ZIndex = 2 }, parent)
        addCorner(b, RADIUS.md)
        local st = addStroke(b, sc, 1, stTr)
        local function fill()
            local c = tintOf(kind)
            return (pressed and c:Lerp(BLACK, 0.16)) or (hovered and c:Lerp(WHITE, 0.08)) or c
        end
        local function restyle(apply, dur)
            local _, ntc, nsc, nst = tintOf(kind)
            apply(b, { BackgroundColor3 = fill(), TextColor3 = ntc }, dur)
            apply(st, { Color = nsc, Transparency = nst }, dur)
        end
        local function setStyle(newKind) kind = newKind or "default"; restyle(tween, 0.12) end
        onThemeChange(function() restyle(paint, 0.2) end, b)
        local function setState(isHovered, isPressed, dur)
            hovered, pressed = isHovered, isPressed
            tween(b, { BackgroundColor3 = fill() }, dur)
        end
        b.MouseEnter:Connect(function() setState(true, false, 0.1) end)
        b.MouseLeave:Connect(function() setState(false, false, 0.1) end)
        b.MouseButton1Down:Connect(function() setState(hovered, true, 0.05) end)
        b.MouseButton1Up:Connect(function() setState(hovered, false, 0.14) end)
        if callback then b.Activated:Connect(function() safeCall(text, callback) end) end
        return b, st, setStyle
    end

    local function makeDropdownPill(parent, size, pos, text, callback)
        local b = makePillButton(parent, size, pos, text, "default", callback)
        b.TextXAlignment = Enum.TextXAlignment.Left
        addPad(b, 0, 24, 0, 11)
        makeChevron(b, UDim2.new(1, 10, 0.5, -3), CHEVRON_UP, THEME.TextSecondary, 15)
        makeChevron(b, UDim2.new(1, 10, 0.5, 4), CHEVRON_DOWN, THEME.TextSecondary, 15)
        return b
    end

    -- Header search: ranked matches from every tab, shown over the content area. Result rows are created once and
    -- re-used, so typing never builds new instances for rows it already has.
    local tabs, tabOf, activeTab = {}, {}, nil -- tabOf: what UI:addTab() returned -> its entry in `tabs`
    local allSearchItems, searchCount, searchPruneAt = {}, 0, 256
    -- Row frame, or the table a control returned -> its row { obj, div, group, hidden, disabled, isBlock, onDisable, isOn, under, folds }
    local rowOf, rowTools = setmetatable({}, WEAK_KEYS), { made = 0, pruneAt = 256 }
    function rowTools.add(row)
        rowOf[row.obj] = row
        rowTools.made += 1
        if rowTools.made < rowTools.pruneAt then return end
        rowTools.made = 0 -- a row points at its own key, so destroyed ones have to be taken out by hand
        for key, r in pairs(rowOf) do
            if r.obj.Parent == nil then rowOf[key] = nil elseif key == r.obj then rowTools.made += 1 end
        end
        rowTools.pruneAt = math.max(256, rowTools.made * 2)
    end
    local selectTab, paintTabs = nil, noop -- forward-declared for result jumps and tab dimming
    local search = { query = "", hits = {}, rows = {}, shown = 0, focus = 1, tabHits = nil }

    local function updateHeaderLayout()
        if not search.bar then return end
        local sc = math.max(0.1, uiScale)
        local hw = Header.AbsoluteSize.X / sc
        if hw <= 0 then return end
        local barW = math.clamp(math.floor(hw * 0.32), 150, 300)
        local leftAvail = math.max(96, math.floor(hw - 124 - barW - 64))
        TitleRow.Size = UDim2.fromOffset(leftAvail, 18)
        SubLbl.Size = UDim2.fromOffset(leftAvail, 14)
        search.titleMax.MaxSize = Vector2.new(math.max(50, leftAvail - VersionBadge.AbsoluteSize.X / sc - 8), 18)
    end

    -- Brief outline around the row a search result jumped to
    local activeFlash = nil
    local function highlightRow(obj, page)
        if activeFlash then activeFlash:Destroy() end
        local sc = math.max(0.1, uiScale)
        local flash = make("Frame", { BackgroundColor3 = THEME.Accent, BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 18 }, ContentArea)
        addCorner(flash, RADIUS.md)
        local st = addStroke(flash, THEME.AccentBorder, 1, 0.25)
        activeFlash = flash
        local function place() -- relative to the page, which may still be sliding in or be scrolled by the user
            local at, size = (obj.AbsolutePosition - page.AbsolutePosition) / sc, obj.AbsoluteSize / sc
            flash.Position = UDim2.fromOffset(math.floor(at.X + 5), math.floor(at.Y + 2))
            flash.Size = UDim2.fromOffset(math.max(10, math.floor(size.X - 10)), math.max(10, math.floor(size.Y - 4)))
        end
        place()
        local follow = obj:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
        flash.Destroying:Connect(function() follow:Disconnect() end)
        task.delay(0.45, function()
            if not flash.Parent then return end
            tween(flash, { BackgroundTransparency = 1 }, 0.6)
            tween(st, { Transparency = 1 }, 0.6)
            task.delay(0.65, function() if activeFlash == flash then activeFlash = nil end; flash:Destroy() end)
        end)
    end

    local function clearSearch()
        if not search.box then return end
        search.box.Text = ""
        search.box:ReleaseFocus()
    end
    local function jumpToSearchItem(item)
        if not item then return end
        closePopups(); clearSearch()
        if item.tab then selectTab(item.tab) end
        if item.expand then safeCall("search", item.expand) end
        if item.obj and rowOf[item.obj] then rowTools.reveal(rowOf[item.obj]) end
        local obj, page = item.obj, item.page
        if not (obj and page) then return end
        task.spawn(function()
            settleScroll(page, function()
                if not obj.Parent then return nil end
                local gap = math.max(12 * uiScale, (page.AbsoluteSize.Y - obj.AbsoluteSize.Y) / 2)
                return obj.AbsolutePosition.Y - page.AbsolutePosition.Y - gap
            end)
            if not isTornDown and obj.Parent and page.Visible then highlightRow(obj, page) end
        end)
    end

    -- One highlighted row: the one Enter opens. Hovering a row or pressing Up / Down moves it.
    local function focusResult(i, scrollTo)
        local old, r = search.rows[search.focus], search.rows[i]
        search.focus = i
        if old and old ~= r then tween(old.btn, { BackgroundTransparency = 1 }, 0.1) end
        if not r then return end
        tween(r.btn, { BackgroundTransparency = 0 }, 0.08)
        if scrollTo then
            scrollIntoView(search.page, function()
                if search.focus ~= i or not r.btn.Visible then return nil end
                local top = r.btn.AbsolutePosition.Y
                return top - 36 * uiScale, top + r.btn.AbsoluteSize.Y + 12 * uiScale
            end)
        end
    end
    local function resultRow(i)
        local r = search.rows[i]
        if r then return r end
        r = {}
        if i > 1 then r.div = makeDivider(search.card, i * 2 - 1) end
        local btn = make("TextButton", { BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = i * 2 }, search.card)
        addCorner(btn, RADIUS.md); bindSurface(btn, "BackgroundColor3", "RowHover", nil, 0)
        r.where = make("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
            BackgroundColor3 = THEME.PillBg, BackgroundTransparency = 0.2, TextColor3 = THEME.TextSecondary, TextTruncate = Enum.TextTruncate.AtEnd,
            Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption,
        }, btn)
        addCorner(r.where, RADIUS.pill); addPad(r.where, 0, 9, 0, 9)
        bindSurface(r.where, "BackgroundColor3", "PillBg")
        make("UISizeConstraint", { MaxSize = Vector2.new(180, 20) }, r.where)
        local left = make("Frame", { Size = UDim2.new(1, -208, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1 }, btn)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 1) }, left)
        r.title = make("TextLabel", { Size = UDim2.new(1, 0, 0, 17), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.sub, LayoutOrder = 1 }, left)
        r.desc = make("TextLabel", { Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = FONT.caption, LayoutOrder = 2 }, left)
        local function fitLeft() -- the text gets whatever room the location label leaves
            local w = r.where.AbsoluteSize.X / math.max(0.1, uiScale)
            if w > 0 then left.Size = UDim2.new(1, -(math.ceil(w) + 40), 1, 0) end
        end
        r.where:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitLeft)
        btn.MouseEnter:Connect(function() focusResult(i) end)
        btn.Activated:Connect(function() jumpToSearchItem(search.hits[i]) end)
        r.btn = btn
        search.rows[i] = r
        return r
    end
    local function applySearch()
        local q = string.lower(trimStr(search.query))
        if q == "" then
            search.tabHits, search.hits = nil, {}
            search.page.Visible = false
            if activeTab then activeTab.page.Visible = true end
            paintTabs()
            return
        end
        closePopups()
        local terms, ranked, tabHits, tabCount = {}, {}, {}, 0
        for tok in string.gmatch(q, "%S+") do table.insert(terms, tok) end
        for _, item in ipairs(allSearchItems) do
            local row = item.obj and rowOf[item.obj]
            local ok = not (item.obj and item.obj.Parent == nil) and not (row and (rowTools.isGone(row) or not row.group.Visible)) -- skip removed and hidden controls
            local inTitle = true
            for _, tok in ipairs(terms) do
                if not ok then break end
                ok = string.find(item.searchText, tok, 1, true) ~= nil
                inTitle = inTitle and string.find(item.titleKey, tok, 1, true) ~= nil
            end
            if ok then
                -- Best first: exact title, title start, start of a word, anywhere in the title, anything else. Plain text rows come last.
                local at = string.find(item.titleKey, q, 1, true)
                local score = (item.titleKey == q and 0) or (at == 1 and 1) or (at and string.find(item.titleKey, "^%W", at - 1) and 2) or (inTitle and 3) or 4
                table.insert(ranked, { item = item, score = score + (item.passive and 10 or 0) })
                if item.tab and not tabHits[item.tab] then tabHits[item.tab] = true; tabCount += 1 end
            end
        end
        table.sort(ranked, function(a, b)
            if a.score ~= b.score then return a.score < b.score end
            return a.item.order < b.item.order
        end)

        local total = #ranked
        local shown = math.min(total, 40)
        search.tabHits, search.hits, search.focus = tabHits, {}, 1
        if activeTab then activeTab.page.Visible = false end
        paintTabs()
        search.page.CanvasPosition = Vector2.zero
        search.page.Visible = true
        search.empty.Visible = (total == 0)
        search.summary.Visible, search.card.Visible = (total > 0), (total > 0)
        search.summary.Text = string.format("%d %s across %d %s%s", total, total == 1 and "match" or "matches", tabCount, tabCount == 1 and "tab" or "tabs", total > shown and string.format("  (top %d shown)", shown) or "")
        for i = 1, shown do
            local item, r = ranked[i].item, resultRow(i)
            search.hits[i] = item
            r.title.Text, r.desc.Text, r.desc.Visible = item.title, item.desc, item.desc ~= ""
            r.where.Text = item.groupName ~= "" and (item.tabName .. "  •  " .. item.groupName) or item.tabName
            r.btn.Size = UDim2.new(1, 0, 0, item.desc ~= "" and 50 or 38)
            r.btn.Visible = true
            if r.div then r.div.Visible = true end
            setProps(r.btn, { BackgroundTransparency = (i == 1) and 0 or 1 })
        end
        for i = shown + 1, search.shown do
            local r = search.rows[i]
            r.btn.Visible = false
            if r.div then r.div.Visible = false end
        end
        search.shown = shown
    end

    if cfg.Search then
        search.titleMax = make("UISizeConstraint", { MaxSize = Vector2.new(240, 18) }, TitleLbl)
        local bar = make("TextButton", {
            Name = "HeaderSearch", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -124, 0.5, 0), Size = UDim2.new(0.32, 0, 0, 28),
            BackgroundColor3 = THEME.InputBg, BackgroundTransparency = 0.08, BorderSizePixel = 0, ZIndex = 4,
        }, Header)
        search.bar = bar
        make("UISizeConstraint", { MinSize = Vector2.new(150, 28), MaxSize = Vector2.new(300, 28) }, bar)
        addCorner(bar, RADIUS.md)
        local barStroke = addStroke(bar, "BorderSoft", 1)
        bindSurface(bar, "BackgroundColor3", "InputBg")

        -- Crisp vector magnifying-glass icon (works identically across all fonts/platforms)
        local icon = make("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 9, 0.5, -7), BackgroundTransparency = 1 }, bar)
        local lens = make("Frame", { Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(1, 1), BackgroundTransparency = 1 }, icon)
        addCorner(lens, RADIUS.pill)
        local lensSt = addStroke(lens, "TextMuted", 1.4, 0)
        local handle = make("Frame", { Size = UDim2.fromOffset(5, 1.5), Position = UDim2.fromOffset(8, 10), Rotation = 45, BackgroundColor3 = THEME.TextMuted, BorderSizePixel = 0 }, icon)
        bindSurface(handle, "BackgroundColor3", "TextMuted")

        local box = make("TextBox", {
            Size = UDim2.new(1, -54, 1, 0), Position = UDim2.fromOffset(28, 0), BackgroundTransparency = 1,
            Text = "", PlaceholderText = "Search all...", TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = THEME.TextPrimary, PlaceholderColor3 = THEME.TextMuted,
            Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, ClearTextOnFocus = false,
        }, bar)
        search.box = box
        local hint = make("TextLabel", {
            Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -23, 0.5, -9), BackgroundColor3 = THEME.PillBg,
            Text = keyName(Enum.KeyCode.Slash), TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.caption, Visible = not isTouchOnly,
        }, bar)
        addCorner(hint, RADIUS.xs); bindSurface(hint, "BackgroundColor3", "PillBg")
        local clear = make("TextButton", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -25, 0.5, -11), BackgroundTransparency = 1, Text = "×", TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = 20, Visible = false, AutoButtonColor = false }, bar)

        local function paintBar(focused)
            tween(barStroke, { Color = focused and THEME.Accent or THEME.BorderSoft, Transparency = focused and 0 or THEME.BorderSoftAlpha }, 0.12)
            tween(lensSt, { Color = focused and THEME.Accent or THEME.TextMuted }, 0.12)
            tween(handle, { BackgroundColor3 = focused and THEME.Accent or THEME.TextMuted }, 0.12)
            hint.Visible = not focused and search.query == "" and not isTouchOnly
        end
        box.Focused:Connect(function() paintBar(true) end)
        box.FocusLost:Connect(function(enter)
            paintBar(false)
            if enter and search.query ~= "" then jumpToSearchItem(search.hits[search.focus]) end
        end)
        box:GetPropertyChangedSignal("Text"):Connect(function()
            if search.hotkey and (box.Text == hint.Text or box.Text == "/") then box.Text = ""; return end -- typed by the shortcut itself
            if search.query == box.Text then return end
            search.query = box.Text
            clear.Visible = (search.query ~= "")
            hint.Visible = search.query == "" and not box:IsFocused() and not isTouchOnly
            applySearch()
        end)
        bar.Activated:Connect(function() box:CaptureFocus() end)
        clear.MouseEnter:Connect(function() tween(clear, { TextColor3 = THEME.TextPrimary }, 0.1) end)
        clear.MouseLeave:Connect(function() tween(clear, { TextColor3 = THEME.TextSecondary }, 0.1) end)
        clear.Activated:Connect(clearSearch)

        search.page = make("ScrollingFrame", {
            Name = "SearchResults", Size = UDim2.new(1, -2, 1, 0), BackgroundTransparency = 1,
            BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
            ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.ScrollBar, ScrollBarImageTransparency = 0.45,
            Visible = false, ZIndex = 12,
        }, ContentArea)
        bindSurface(search.page, "ScrollBarImageColor3", "ScrollBar", nil, 0)
        addPad(search.page, 10, 10, 12, 12)
        make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, search.page)
        search.summary = make("TextLabel", {
            Size = UDim2.new(1, -4, 0, 18), BackgroundTransparency = 1, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansBold, TextSize = FONT.caption, LayoutOrder = 1, Visible = false,
        }, search.page)
        search.card = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, LayoutOrder = 2, Visible = false,
        }, search.page)
        addCorner(search.card, RADIUS.lg); addStroke(search.card, "BorderSoft", 1)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, search.card)
        bindSurface(search.card, "BackgroundColor3", "GroupBg")

        search.empty = make("Frame", { Size = UDim2.new(1, 0, 0, 84), BackgroundTransparency = 1, Visible = false, LayoutOrder = 3 }, search.page)
        make("UIListLayout", { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, search.empty)
        make("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = "No matching controls in any tab.", TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, LayoutOrder = 1 }, search.empty)
        makePillButton(search.empty, UDim2.fromOffset(96, 28), UDim2.new(), "Clear search", "default", clearSearch).LayoutOrder = 2

        Header:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateHeaderLayout)
        VersionBadge:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateHeaderLayout)
        task.defer(updateHeaderLayout)
    end

    local function colorToHex(c)
        return string.format("#%02X%02X%02X", math.floor(math.clamp(c.R, 0, 1) * 255 + 0.5), math.floor(math.clamp(c.G, 0, 1) * 255 + 0.5), math.floor(math.clamp(c.B, 0, 1) * 255 + 0.5))
    end
    local function hexToColor(str)
        local h = tostring(str or ""):gsub("[#%s]+", "")
        local n = #h == 6 and tonumber(h, 16)
        if not n then return nil end
        return Color3.fromRGB(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
    end

    -- Floating HSV color picker overlay
    local ColorBackdrop = make("TextButton", { Name = "ColorBackdrop", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 24, Visible = false }, PopupLayer)
    local ColorPanel = make("Frame", { Name = "ColorPanel", Size = UDim2.fromOffset(224, 186), BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 25 }, PopupLayer)
    local openColorPicker
    do
        addCorner(ColorPanel, RADIUS.lg); addStroke(ColorPanel, "Border", 1); addPad(ColorPanel, 10, 10, 10, 10)
        bindSurface(ColorPanel, "BackgroundColor3", "GroupBg")

        local svBox = make("TextButton", { Size = UDim2.new(1, -24, 0, 126), BackgroundColor3 = Color3.fromHSV(0, 1, 1), BorderSizePixel = 0, Text = "", AutoButtonColor = false }, ColorPanel)
        addCorner(svBox, RADIUS.sm)
        local svWhite = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 1 }, svBox)
        addCorner(svWhite, RADIUS.sm)
        make("UIGradient", { Transparency = NumberSequence.new(0, 1) }, svWhite)
        local svBlack = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 2 }, svBox)
        addCorner(svBlack, RADIUS.sm)
        make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, svBlack)
        local svCursor = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 3 }, svBox)
        addCorner(svCursor, RADIUS.pill); addStroke(svCursor, WHITE, 2, 0)

        local hueBar = make("TextButton", { Size = UDim2.fromOffset(16, 126), Position = UDim2.new(1, -16, 0, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, ColorPanel)
        addCorner(hueBar, RADIUS.sm)
        local hues = {}
        for i = 0, 6 do table.insert(hues, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 1, 1))) end
        make("UIGradient", { Rotation = 90, Color = ColorSequence.new(hues) }, hueBar)
        local hueCursor = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 4), Position = UDim2.fromScale(0.5, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, hueBar)
        addCorner(hueCursor, RADIUS.xs)

        local preview = make("Frame", { Size = UDim2.fromOffset(28, 28), Position = UDim2.new(0, 0, 1, -28), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, ColorPanel)
        addCorner(preview, RADIUS.sm); addStroke(preview, "BorderSoft", 1)
        local hexBox = makeInputBox(ColorPanel, { Size = UDim2.new(1, -36, 0, 28), Position = UDim2.new(0, 36, 1, -28), Text = "#FFFFFF", PlaceholderText = "#RRGGBB" })

        local owner, onChange, stopPick = nil, nil, noop
        local h, s, v = 0, 0, 1
        local function paintPicker(fire)
            local col = Color3.fromHSV(h, s, v)
            svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            svCursor.Position = UDim2.fromScale(s, 1 - v)
            hueCursor.Position = UDim2.fromScale(0.5, h)
            preview.BackgroundColor3 = col
            hexBox.Text = colorToHex(col)
            if fire and onChange then safeCall("colorPicker", onChange, col) end
        end
        local function dragArea(area, pick) -- pick(x, y) gets the pointer as 0-1 across the area
            area.InputBegan:Connect(function(inp)
                if not isPress(inp) then return end
                stopPick()
                local function at(pos)
                    local rel, size = pos - area.AbsolutePosition, area.AbsoluteSize
                    pick(math.clamp(rel.X / math.max(1, size.X), 0, 1), math.clamp(rel.Y / math.max(1, size.Y), 0, 1))
                    paintPicker(true)
                end
                local start
                start, stopPick = followDrag(inp, at, function() stopPick = noop end)
                at(start)
            end)
        end
        dragArea(svBox, function(x, y) s, v = x, 1 - y end)
        dragArea(hueBar, function(_, y) h = y end)
        hexBox.FocusLost:Connect(function(_, cause)
            local cancelled = cause ~= nil and cause.KeyCode == Enum.KeyCode.Escape
            local c = not cancelled and hexBox.Text ~= colorToHex(Color3.fromHSV(h, s, v)) and hexToColor(hexBox.Text)
            if c then h, s, v = c:ToHSV() end
            paintPicker(c and true or false)
        end)

        closeColorPicker = function(row) -- row: only if it was opened from that row
            if not owner or (row and not owner:IsDescendantOf(row)) then return end
            stopPick()
            owner, onChange = nil, nil
            ColorBackdrop.Visible, ColorPanel.Visible = false, false
        end
        ColorBackdrop.Activated:Connect(function() closeColorPicker() end)
        openColorPicker = function(anchorBtn, curColor, onPick)
            if owner == anchorBtn then closeColorPicker(); return end
            closePopups()
            owner, onChange = anchorBtn, nil
            h, s, v = curColor:ToHSV()
            paintPicker(false)
            onChange = onPick
            local at, size, screen = onPopupLayer(anchorBtn)
            local w, hgt = ColorPanel.Size.X.Offset, ColorPanel.Size.Y.Offset
            local y = at.Y + size.Y + 6
            if y + hgt > screen.Y - 6 then y = math.max(6, at.Y - hgt - 6) end
            ColorPanel.Position = UDim2.fromOffset(math.floor(math.clamp(at.X + size.X - w, 6, math.max(6, screen.X - w - 6)) + 0.5), math.floor(y + 0.5))
            ColorBackdrop.Visible, ColorPanel.Visible = true, true
        end
    end

    -- One dialog card serves UI:confirm() and UI:prompt(), so two can never stack on top of each other
    local ModalBackdrop = make("TextButton", { Name = "ModalBackdrop", Position = UDim2.fromOffset(-100, -100), Size = UDim2.new(1, 200, 1, 200), BackgroundColor3 = BLACK, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 60 }, PopupLayer)
    local ModalCard = make("Frame", { Name = "ModalCard", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, Active = true, Visible = false, ZIndex = 61 }, PopupLayer)
    local openModal
    do
        addCorner(ModalCard, RADIUS.xl); addStroke(ModalCard, "Border", 1); addPad(ModalCard, 16, 18, 18, 18)
        make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, ModalCard)
        bindSurface(ModalCard, "BackgroundColor3", "GroupBg")
        local pop = make("UIScale", {}, ModalCard)
        local titleLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.modal, LayoutOrder = 1 }, ModalCard)
        local msgLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = FONT.body, LayoutOrder = 2 }, ModalCard)
        local box = makeInputBox(ModalCard, { Size = UDim2.new(1, 0, 0, 32), Text = "", LayoutOrder = 3, Visible = false })
        local btnRow = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 4 }, ModalCard)
        make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, btnRow)
        local cancelBtn = makePillButton(btnRow, UDim2.fromOffset(78, 30), UDim2.new(), "Cancel", "default")
        local okBtn, _, setOkStyle = makePillButton(btnRow, UDim2.fromOffset(88, 30), UDim2.new(), "Confirm", "danger")
        cancelBtn.LayoutOrder, okBtn.LayoutOrder = 1, 2

        local current = nil -- { fn, isPrompt }
        closeModal = function()
            if not current then return end
            current = nil
            ModalBackdrop.Visible, ModalCard.Visible = false, false
        end
        local function submit()
            local m, text = current, box.Text
            if not m then return end
            closeModal()
            if m.isPrompt then safeCall("prompt", m.fn, text) else safeCall("confirm", m.fn) end
        end
        cancelBtn.Activated:Connect(function() closeModal() end)
        ModalBackdrop.Activated:Connect(function() closeModal() end)
        okBtn.Activated:Connect(submit)
        box.FocusLost:Connect(function(enter) if enter and current and current.isPrompt then submit() end end)

        openModal = function(isPrompt, title, message, fn, o)
            closePopups(); closeModal()
            local mine = { fn = fn, isPrompt = isPrompt }
            current = mine
            titleLbl.Text, msgLbl.Text, msgLbl.Visible = title, message, message ~= ""
            box.Visible, box.Text, box.PlaceholderText = isPrompt, tostring(o.defaultText or ""), tostring(o.placeholder or "Enter text...")
            cancelBtn.Text = tostring(o.cancelText or "Cancel")
            okBtn.Text = tostring(o.confirmText or (isPrompt and "Submit" or "Confirm"))
            cancelBtn.Size, okBtn.Size = UDim2.fromOffset(buttonWidth(cancelBtn.Text, 30, 78, 150), 30), UDim2.fromOffset(buttonWidth(okBtn.Text, 32, 88, 150), 30)
            setOkStyle(o.style or (isPrompt and "accent" or "danger"))
            ModalCard.Size = UDim2.fromOffset(isPrompt and 340 or 320, 0)
            ModalBackdrop.BackgroundTransparency, pop.Scale = 1, 0.94
            ModalBackdrop.Visible, ModalCard.Visible = true, true
            tween(ModalBackdrop, { BackgroundTransparency = 0.5 }, 0.14)
            tween(pop, { Scale = 1 }, 0.16)
            if isPrompt then task.defer(function() if current == mine then box:CaptureFocus() end end) end
        end
    end

    function hubTools.underPointer() return hubTools.top(UserInputService:GetMouseLocation() - (GuiService:GetGuiInset())) end
    local function focusSearch(chat) -- chat: the key is the chat's as well, which takes the focus a frame later
        closePopups()
        search.hotkey = true
        search.box:CaptureFocus()
        task.spawn(function()
            for _ = 1, 6 do
                RunService.RenderStepped:Wait()
                if isTornDown or not Root.Visible then break end
                if chat and not search.box:IsFocused() then search.box:CaptureFocus(); chat = false end -- take it back, once
            end
            task.wait(0.05)
            search.hotkey = false
        end)
    end

    -- Unified keyboard dispatcher (strict priority order eliminates listener conflicts)
    local keybindListeners = {}
    function hubTools.keyDown(key)
        for _, modifier in ipairs(heldModifiers()) do -- Ctrl+F goes before F, but F still works with Ctrl held if nothing uses the combo
            local combo = combos[modifier .. "+" .. key.Name]
            local used = combo and combo == cfg.ToggleKey
            for _, entry in ipairs(keybindListeners) do used = used or (combo ~= nil and entry.key == combo) end
            if used then key = combo; break end
        end
        if cfg.ToggleKey and key == cfg.ToggleKey then
            setVisible(not Root.Visible)
            return
        end
        for _, entry in ipairs(table.clone(keybindListeners)) do -- a callback may add or remove keybinds
            if entry.key == key and entry.callback and not (entry.row and entry.row.disabled) then
                entry.heldKey = key
                safeCall("keybind:" .. keyName(entry.key), entry.callback, entry.key)
            end
        end
    end
    function hubTools.mouseKeyDown(key, gp)
        if capture then hubTools.captured(key) elseif not gp then hubTools.keyDown(key) end
    end
    function hubTools.captured(key) -- a key was pressed for the control that asked for one
        local modifier = capture.combo and heldModifiers()[1]
        capture.finish(modifier and comboOf(modifier, key) or key)
    end
    track(UserInputService.InputBegan:Connect(function(inp, gp)
        if isTornDown then return end
        local key = inp.KeyCode
        if inp.UserInputType ~= Enum.UserInputType.Keyboard then
            if inp.UserInputType == Enum.UserInputType.MouseButton3 then hubTools.mouseKeyDown(MOUSE_KEYS.Middle, gp); return end
            if key == MOUSE_KEYS.Back and not hubTools.sideButtons then hubTools.mouseKeyDown(key, gp); return end
            -- Clicking anywhere else calls off a pending keybind
            if capture and isPress(inp) then
                if not hubTools.isOver(capture.button, Vector2.new(inp.Position.X, inp.Position.Y)) then capture.finish(false) end
            end
            if isPress(inp) and hubTools.top(Vector2.new(inp.Position.X, inp.Position.Y)) == hub then hubTools.bringToFront() end
            return
        end
        if capture then
            if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace then capture.finish(nil)
            elseif capture.combo and MODIFIERS[key.Name] then -- the start of a combo, or the key itself if it is let go alone
                capture.waiting = key
                capture.show(MODIFIERS[key.Name] .. "+...")
            elseif key ~= Enum.KeyCode.Unknown and not gp then hubTools.captured(key) end
            return
        end
        if key == Enum.KeyCode.Escape then
            if ModalCard.Visible then closeModal(); return end
            if ColorPanel.Visible then closeColorPicker(); return end
            if drop then closeDropdown(); return end
            if search.box and (search.box:IsFocused() or search.query ~= "") then clearSearch(); return end
        end
        if drop then
            if key == Enum.KeyCode.Down then moveDropFocus(1); return end
            if key == Enum.KeyCode.Up then moveDropFocus(-1); return end
            if key == Enum.KeyCode.Return or key == Enum.KeyCode.KeypadEnter then
                if drop.view[drop.focus] then pickDropdown(drop.view[drop.focus]) end
                return
            end
        elseif search.shown > 0 and search.query ~= "" and search.box:IsFocused() then
            if key == Enum.KeyCode.Down then focusResult(search.focus % search.shown + 1, true); return end
            if key == Enum.KeyCode.Up then focusResult((search.focus - 2) % search.shown + 1, true); return end
        end
        if search.box and Root.Visible and not ModalCard.Visible then
            -- Roblox gives the "/" key to its chat (gp). It means this search box while the pointer is over the window.
            local slash = key == Enum.KeyCode.Slash and (not gp or (hubTools.underPointer() == hub and not UserInputService:GetFocusedTextBox()))
            local ctrlK = key == Enum.KeyCode.K and not gp and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl))
            -- With several hubs open the key belongs to the one under the pointer, or else to the front one
            if (slash or ctrlK) and (hubTools.underPointer() or hubTools.top()) == hub then focusSearch(gp); return end
        end
        if not gp then hubTools.keyDown(key) end
    end))
    local function releaseKeys(key) -- nil releases every key that is held
        for _, entry in ipairs(table.clone(keybindListeners)) do
            local held = entry.heldKey
            local letGo = key == nil or key == held
            if held and not letGo and isCombo(held) then letGo = key == held.Key or MODIFIERS[key.Name] == held.Modifier end
            if held and letGo then
                entry.heldKey = nil
                if entry.onRelease then safeCall("keybindRelease:" .. keyName(held), entry.onRelease, held) end
            end
        end
    end
    track(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Keyboard then
            if capture and capture.waiting == inp.KeyCode then capture.finish(inp.KeyCode) end
            releaseKeys(inp.KeyCode)
        elseif inp.UserInputType == Enum.UserInputType.MouseButton3 then releaseKeys(MOUSE_KEYS.Middle)
        elseif inp.KeyCode == MOUSE_KEYS.Back and not hubTools.sideButtons then releaseKeys(MOUSE_KEYS.Back) end
    end))
    -- Roblox doesn't report the forward button, so the side buttons are read from the executor (5 and 6 are their Windows key numbers)
    do
        local isDown = resolveFn(globalEnv, iskeydown, "iskeydown")
        local ok, state = pcall(function() return isDown(5) end)
        hubTools.sideButtons = ok and type(state) == "boolean"
        if hubTools.sideButtons then
            local held, codes = {}, { [5] = MOUSE_KEYS.Back, [6] = MOUSE_KEYS.Forward }
            -- The executor sees these buttons in every program, so "back" in a browser must not count while Roblox is in the background
            local isActive = resolveFn(globalEnv, isrbxactive, "isrbxactive")
            local okActive, active = pcall(function() return isActive() end)
            local inFront = not (okActive and active == false)
            track(UserInputService.WindowFocused:Connect(function() inFront = true end))
            track(UserInputService.WindowFocusReleased:Connect(function() inFront = false; table.clear(held) end))
            track(RunService.RenderStepped:Connect(function()
                if isTornDown or not inFront then return end
                for code, key in pairs(codes) do
                    local worked, on = pcall(isDown, code)
                    on = worked and on == true
                    if on ~= (held[code] == true) then
                        held[code] = on
                        if on then hubTools.mouseKeyDown(key, false) else releaseKeys(key) end
                    end
                end
            end))
        end
    end
    track(UserInputService.WindowFocusReleased:Connect(function() -- alt-tabbing can't leave a hold stuck on, or count as picking Alt
        if capture and capture.waiting then capture.waiting = nil; capture.show("Press key...") end
        releaseKeys()
    end))

    -- Public Window API
    local UI = {
        Version = VERSION,
        ScreenGui = ScreenGui,
        Root = Root,
        Theme = THEME,
        Capabilities = Capabilities,
        MountTarget = mountLabel,
        MouseKeys = table.clone(MOUSE_KEYS),
    }

    -- Low-level bridge helpers (lets advanced hubs reuse Cool GUI primitives cleanly)
    function UI:openDropdown(anchorBtn, options, isSelectedFn, onSelect, minWidth, multiMode)
        openDropdown(anchorBtn, options, isSelectedFn, onSelect, minWidth, multiMode)
    end
    function UI:closeDropdown() closeDropdown() end
    function UI:registerSearchItem(spec)
        if type(spec) ~= "table" then return end
        local t, d, gName = tostring(spec.title or ""), tostring(spec.desc or ""), tostring(spec.group or "")
        local tabObj = tabOf[spec.tab]
        local tabName = tostring(spec.tabName or (tabObj and tabObj.name) or "")
        if #allSearchItems >= searchPruneAt then
            allSearchItems = withoutDestroyed(allSearchItems, "obj")
            searchPruneAt = math.max(256, #allSearchItems * 2)
        end
        searchCount += 1
        table.insert(allSearchItems, {
            order = searchCount, passive = (spec.passive == true),
            tab = tabObj, tabName = tabName, groupName = gName,
            title = t, desc = d,
            titleKey = string.lower(t),
            searchText = string.lower(table.concat({ tabName, gName, t, d }, " ")),
            obj = spec.obj, page = spec.page or (tabObj and tabObj.page) or nil,
            expand = spec.expand,
        })
    end
    -- control: whatever the add... function returned (a table, a button, a label), or any instance inside the row
    function rowTools.find(control)
        if type(control) == "table" and typeof(control) ~= "Instance" then
            if rowOf[control] then return rowOf[control] end
            control = control[1] -- addButtonRow returns a list of buttons
        end
        if typeof(control) ~= "Instance" then return nil end
        while control and not rowOf[control] do control = control.Parent end
        return control and rowOf[control] or nil
    end
    function rowTools.letGo(row) -- a row that goes away or turns off must not stay in use
        if drop and drop.btn:IsDescendantOf(row.obj) then closeDropdown() end
        closeColorPicker(row.obj)
        if capture and capture.button:IsDescendantOf(row.obj) then capture.finish(false) end
        local box = UserInputService:GetFocusedTextBox()
        if box and box:IsDescendantOf(row.obj) then box:ReleaseFocus() end
        if row.onDisable then row.onDisable() end
    end
    function rowTools.setEnabled(row, on)
        if not row or row.isBlock then return false end -- text and stat blocks have nothing to turn off
        if row.disabled == not on then return true end
        row.disabled = not on
        if not on then rowTools.letGo(row) end
        if not row.shield then -- dims the row and takes its clicks; made the first time it is needed
            row.shield = make("TextButton", { Name = "DisabledShield", Size = UDim2.new(1, -8, 1, -4), Position = UDim2.fromOffset(4, 2), BackgroundColor3 = THEME.GroupBg, BackgroundTransparency = 0.4, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Active = true, ZIndex = 10 }, row.obj)
            addCorner(row.shield, RADIUS.md); bindSurface(row.shield, "BackgroundColor3", "GroupBg")
        end
        row.shield.Visible = not on
        rowTools.keysChanged()
        return true
    end
    function rowTools.setVisible(row, on)
        if not row then return false end
        if row.hidden == not on then return true end
        row.hidden = not on
        if not on then rowTools.letGo(row) end
        row.refresh()
        rowTools.fold(row)
        return true
    end
    -- Rows under a toggle: they show while it is on. `peek` shows them while it is off, for a search result that is one of them.
    function rowTools.isGone(row) return row.hidden or (row.under ~= nil and rowTools.isGone(row.under)) end
    function rowTools.isFolded(row)
        local up = row.under
        return up ~= nil and (up.hidden or not (up.peek or up.isOn()) or rowTools.isFolded(up))
    end
    function rowTools.fold(row) -- shows or hides everything under this row
        if not row.folds then return end
        local groups = {}
        local function visit(up)
            for _, child in ipairs(up.folds or {}) do
                if child.obj.Parent == nil then continue end
                if not child.borrowed and rowTools.isFolded(child) then rowTools.letGo(child) end
                groups[child.refresh] = true
                visit(child)
            end
        end
        visit(row)
        for refresh in pairs(groups) do refresh() end
    end
    function rowTools.reveal(row)
        local up, top = row.under, nil
        while up do
            up.peek, top = true, up
            up = up.under
        end
        if top then rowTools.fold(top) end
    end
    function UI:foldUnder(toggle, ...)
        local row = rowTools.find(toggle)
        if not (row and row.isOn) then warn("[CoolGUI] foldUnder needs a toggle first."); return false end
        for _, control in ipairs({ ... }) do
            local child, up = rowTools.find(control), row
            while up and up ~= child do up = up.under end
            if not child or up then warn("[CoolGUI] foldUnder: that control can't go under this toggle."); continue end
            local old = child.under and table.find(child.under.folds, child)
            if old then table.remove(child.under.folds, old) end
            child.under, row.folds = row, row.folds or {}
            table.insert(row.folds, child)
            if not child.pad then
                child.pad = (child.textCol or child.obj):FindFirstChildOfClass("UIPadding")
                child.padLeft = child.pad and child.pad.PaddingLeft.Offset or 0
            end
        end
        rowTools.fold(row)
        return true
    end
    function UI:combo(modifier, key) return keyFromSave(tostring(modifier) .. "+" .. key.Name) end
    function UI:setRowEnabled(control, on) return rowTools.setEnabled(rowTools.find(control), on and true or false) end
    function UI:setRowVisible(control, on) return rowTools.setVisible(rowTools.find(control), on and true or false) end
    -- Gives the table a control returns the same functions
    local function withRow(inst, api)
        local row = rowTools.find(inst)
        rowOf[api] = row
        api.setVisible = function(on) rowTools.setVisible(row, on and true or false) end
        if not row.isBlock then
            api.setEnabled = function(on) rowTools.setEnabled(row, on and true or false) end
            api.isEnabled = function() return not row.disabled end
        end
        return api
    end
    function rowTools.warnConflict(entry, kc, isToggleKey)
        if not kc then return end
        local taken = (cfg.ToggleKey == kc and not isToggleKey) and "Toggle UI Key" or (cfg.Search and kc.Name == "Ctrl+K" and "Search") or nil
        for _, other in ipairs(keybindListeners) do
            if not taken and other ~= entry and other.key == kc then taken = tostring(other.label) end
        end
        if not taken then return end
        warn("[CoolGUI] Key '" .. kc.Name .. "' conflicts with '" .. taken .. "'.")
        notify("Key Conflict", keyName(kc) .. " is already bound to '" .. taken .. "'.", "warning", 3)
    end

    -- Right-click on a toggle: the next key pressed switches it from then on. The badge appears with the first key.
    function rowTools.addToggleKey(row, title, track, hit, defaultKey, flip, get)
        local entry = { label = title, row = row, get = get }
        rowTools.anyToggle = true
        local badge, stroke, mine = nil, nil, { combo = true }
        local textSize = row.textCol.Size
        function entry.callback()
            local on = flip()
            if not Root.Visible then notify(title, on and "On" or "Off", on and "success" or "info", 1.6) end
        end
        local function paintBadge(text)
            if not badge then
                if not text then return end
                badge, stroke = makePillButton(row.obj, UDim2.fromOffset(26, 22), UDim2.new(), "", "default", function() mine.begin() end)
                badge.Name, badge.TextSize, badge.ZIndex, mine.button = "KeyBadge", FONT.caption, 3, badge
            end
            badge.Visible = text ~= nil
            local w = text and buttonWidth(text, 14, 26, 110) or 0
            if text then badge.Text, badge.Size, badge.Position = text, UDim2.fromOffset(w, 22), UDim2.new(1, -(w + 64), 0.5, -11) end
            row.textCol.Size = UDim2.new(1, textSize.X.Offset - (text and w + 4 or 0), 0, textSize.Y.Offset)
        end
        local function forget()
            local i = table.find(keybindListeners, entry)
            if i then table.remove(keybindListeners, i) end
            rowTools.keysChanged()
        end
        local function setKey(kc)
            forget()
            entry.key = kc
            if kc then table.insert(keybindListeners, entry) end
            paintBadge(kc and keyName(kc) or nil)
        end
        local function changeKey(kc)
            setKey(kc)
            cfg.KeyOf[row.id] = (kc and kc.Name) or (defaultKey and "") or nil
            writeMeta()
        end
        function mine.finish(newKey) -- false keeps the current key, nil clears it
            capture = nil
            tween(stroke, { Color = THEME.BorderSoft, Transparency = THEME.BorderSoftAlpha }, 0.12)
            if newKey == false then paintBadge(entry.key and keyName(entry.key) or nil); return end
            changeKey(newKey)
            rowTools.warnConflict(entry, newKey)
        end
        mine.show = paintBadge
        function mine.begin()
            if capture == mine then mine.finish(false); return end
            closePopups()
            if capture then capture.finish(false) end
            paintBadge("Press key...")
            capture, mine.waiting = mine, nil
            tween(stroke, { Color = THEME.Accent, Transparency = 0 }, 0.12)
        end
        hit.InputBegan:Connect(function(inp)
            if cfg.ToggleKeys and inp.UserInputType == Enum.UserInputType.MouseButton2 then mine.begin() end
        end)
        if cfg.ToggleKeys then
            attachTooltip(track, function()
                if capture or row.disabled then return nil end
                return entry.key and "Right-click to change its key." or "Right-click to give this a key, or a combo like Ctrl+F."
            end)
        end
        row.obj.Destroying:Connect(function()
            if capture == mine then capture = nil end
            forget()
        end)
        local saved = cfg.ToggleKeys and cfg.KeyOf[row.id] or nil
        local key = defaultKey
        if saved then key = keyFromSave(saved) end
        if key then setKey(key) end
        return function() return entry.key end, setKey
    end

    -- Key list: a small box over the game with every key that does something, and what its toggle is set to
    do
        local box, lines, queued = nil, {}, false
        local HOME = UDim2.new(0, 18, 0.3, hub.slot * 40)
        local function render()
            queued = false
            if isTornDown or not (box and box.Visible) then return end
            local items = {}
            for _, e in ipairs(keybindListeners) do
                if e.key and not (e.row and e.row.hidden) then
                    local on = e.get and e.get()
                    table.insert(items, { key = keyName(e.key), label = tostring(e.label or ""), on = on, state = e.get and (on and "On" or "Off") or "", off = e.row ~= nil and e.row.disabled == true })
                end
            end
            table.sort(items, function(a, b) return a.label < b.label end)
            if cfg.ToggleKey then table.insert(items, { key = keyName(cfg.ToggleKey), label = "Show / hide window", state = "" }) end
            if #items == 0 then table.insert(items, { key = "--", label = "No keys set", state = "" }) end
            local keyW = 24
            for _, it in ipairs(items) do keyW = math.max(keyW, buttonWidth(it.key, 12, 24, 100)) end
            for i, it in ipairs(items) do
                local l = lines[i]
                if not l then
                    l = { frame = make("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = i }, box) }
                    l.key = make("TextLabel", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0, Font = Enum.Font.BuilderSansBold, TextSize = FONT.caption }, l.frame)
                    addCorner(l.key, RADIUS.sm)
                    l.name = make("TextLabel", { BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body }, l.frame)
                    l.state = make("TextLabel", { Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(1, -24, 0, 0), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.BuilderSansBold, TextSize = FONT.body }, l.frame)
                    lines[i] = l
                end
                l.key.Text, l.name.Text, l.state.Text = it.key, it.label, it.state
                l.key.Size = UDim2.new(0, keyW, 1, 0)
                l.name.Position, l.name.Size = UDim2.fromOffset(keyW + 8, 0), UDim2.new(1, -(keyW + 8 + (it.state ~= "" and 30 or 0)), 1, 0)
                l.key.BackgroundColor3, l.key.TextColor3 = THEME.PillBg, THEME.TextPrimary
                l.name.TextColor3 = it.off and THEME.TextMuted or THEME.TextPrimary
                l.state.TextColor3 = (it.on and not it.off) and THEME.ToggleOn or THEME.TextMuted
                l.frame.Visible = true
            end
            for i = #items + 1, #lines do lines[i].frame.Visible = false end
        end
        function rowTools.keysChanged() -- several changes in one frame are drawn once
            if queued or not (box and box.Visible) then return end
            queued = true
            task.defer(render)
        end
        function rowTools.showKeyList(on)
            cfg.KeyList = on
            if on and not box then
                box = make("Frame", { Name = "KeyList", Size = UDim2.fromOffset(212, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = HOME, BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = THEME.ShellAlpha, BorderSizePixel = 0, Active = true, ZIndex = 33 }, PopupLayer)
                addCorner(box, RADIUS.lg); addStroke(box, "Border", 1); addPad(box, 8, 10, 10, 10)
                bindSurface(box, "BackgroundColor3", "ShellBg", "ShellAlpha")
                make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, box)
                make("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = cfg.Title, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansBold, TextSize = FONT.caption, LayoutOrder = 0 }, box)
                onThemeChange(function() render() end, box)
                if cfg.SaveWindow and cfg.KeyListPos then floating[box] = Vector2.new(cfg.KeyListPos.x, cfg.KeyListPos.y) end
                makeFloating(box, function(moved)
                    if not moved or not cfg.SaveWindow then return end
                    cfg.KeyListPos = { x = floating[box].X, y = floating[box].Y }
                    writeMeta()
                end)
            end
            if not box then return end
            box.Visible = on
            render()
            placeFloating(box)
        end
        function rowTools.homeKeyList()
            cfg.KeyListPos = nil
            if box then floating[box], box.Position = nil, HOME end
        end
        if cfg.KeyList then rowTools.showKeyList(true) end
    end

    -- Favorites. A pinned row is not copied: the Favorites tab borrows the real one while it is open and gives it back
    -- when another tab opens, so it can never be out of step with the original.
    do
        local byId = setmetatable({}, { __mode = "v" })
        local favTab, favPage, emptyLbl = nil, nil, nil
        local borrowed, cards = {}, {}

        function rowTools.paintFavorites() -- shows what is not hidden at home, with a line above every row but the first
            for _, card in ipairs(cards) do
                local any = false
                for _, item in ipairs(card.items) do
                    local shown = not rowTools.isGone(item.row) and item.row.group.Visible
                    item.row.obj.Visible = shown
                    item.div.Visible = shown and any
                    any = any or shown
                end
                card.frame.Visible = any
            end
        end
        local function giveBack()
            local rows, old = borrowed, cards
            borrowed, cards = {}, {}
            for _, row in ipairs(rows) do
                row.borrowed, row.hovered = false, false
                if row.star and not row.pinned then row.star.Visible = isTouchOnly end
                if row.obj.Parent == nil then continue end -- destroyed meanwhile
                if row.group:IsDescendantOf(ScreenGui) then
                    row.obj.LayoutOrder, row.obj.Parent = row.order, row.group
                    row.refresh()
                else
                    row.obj:Destroy() -- its group was destroyed while the row was here
                end
            end
            for _, card in ipairs(old) do card.frame:Destroy() end
        end
        local function borrow()
            local cardOf = {}
            for _, id in ipairs(cfg.Pins) do
                local row = byId[id]
                if not row or row.obj.Parent == nil then continue end
                local where = row.groupName ~= "" and (row.tabName .. "  •  " .. row.groupName) or row.tabName
                local card = cardOf[where]
                if not card then
                    local frame = make("Frame", { Name = "FavoriteCard", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, LayoutOrder = #cards + 1 }, favPage)
                    addCorner(frame, RADIUS.lg); addStroke(frame, "BorderSoft", 1)
                    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, frame)
                    bindSurface(frame, "BackgroundColor3", "GroupBg")
                    addPad(make("TextLabel", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = where, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansBold, TextSize = FONT.caption }, frame), 4, 14, 0, 14)
                    card = { frame = frame, items = {} }
                    cardOf[where] = card
                    table.insert(cards, card)
                end
                local n = #card.items + 1
                table.insert(card.items, { row = row, div = makeDivider(card.frame, n * 2 - 1) })
                row.borrowed = true
                row.refresh()
                row.obj.LayoutOrder, row.obj.Parent = n * 2, card.frame
                table.insert(borrowed, row)
            end
            emptyLbl.Visible = #borrowed == 0
            rowTools.paintFavorites()
        end
        local function showTab()
            local any = false
            for _, id in ipairs(cfg.Pins) do any = any or byId[id] ~= nil end
            if any and not favTab then -- made with the first pin, above every category
                local api = UI:addTab("Favorites", nil, { quietIcon = "star" })
                favTab, favPage = tabOf[api], api.frame
                favTab.btn.LayoutOrder = -1
                emptyLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, Text = "Nothing pinned. Point at a row and click the star next to its title.", TextWrapped = true, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSans, TextSize = FONT.body, Visible = false }, favPage)
            end
            if not favTab then return end
            favTab.btn.Visible = any or activeTab == favTab
            rowTools.paintTopGap()
        end
        function rowTools.paintTopGap() -- same air below Home and Favorites as above a category
            if not rowTools.topGap then rowTools.topGap = make("Frame", { Size = UDim2.new(1, 0, 0, 3), BackgroundTransparency = 1, LayoutOrder = 0 }, SideList) end
            rowTools.topGap.Visible = rowTools.homeTab ~= nil or (favTab ~= nil and favTab.btn.Visible)
        end
        local function reload() -- after a change while the tab is open
            if not favTab or activeTab ~= favTab then return end
            closePopups(); giveBack(); borrow()
        end
        function rowTools.onTab(tabObj)
            if #borrowed > 0 then giveBack() end
            if favTab then
                showTab()
                if tabObj == favTab then borrow() end
            end
        end
        local function paintStar(row)
            local star = row.star
            if not star then return end
            local pinned = row.pinned == true
            star.Text = pinned and "★" or "☆"
            star.TextColor3 = pinned and THEME.WarningText or THEME.TextMuted
            star.Visible = pinned or row.hovered == true or isTouchOnly
        end
        local function addStar(row)
            if row.star then return end
            local lbl = row.titleLbl
            local star = make("TextButton", { Name = "Star", Size = UDim2.fromOffset(20, 18), BackgroundTransparency = 1, Text = "☆", TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSans, TextSize = 15, AutoButtonColor = false, ZIndex = 3 }, lbl)
            row.star = star
            local function place() -- right after the title, or over its end if it is cut short
                star.Position = UDim2.fromOffset(math.floor(math.clamp(lbl.TextBounds.X, 0, math.max(0, lbl.AbsoluteSize.X - 20 * uiScale)) / math.max(0.1, uiScale)) + 3, 0)
            end
            place()
            lbl:GetPropertyChangedSignal("TextBounds"):Connect(place)
            lbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
            star.Activated:Connect(function() rowTools.setPinned(row, not row.pinned) end)
            onThemeChange(function() paintStar(row) end, star)
        end
        function rowTools.setPinned(row, on)
            if not row or not row.id or not cfg.Favorites then return false end
            if (row.pinned == true) == on then return true end
            local i = table.find(cfg.Pins, row.id)
            if on and not i then table.insert(cfg.Pins, row.id) elseif i and not on then table.remove(cfg.Pins, i) end
            row.pinned = on
            addStar(row); paintStar(row)
            showTab(); reload()
            writeMeta()
            return true
        end
        function UI:setRowPinned(control, on) return rowTools.setPinned(rowTools.find(control), on and true or false) end
        -- The name a row is remembered by between sessions
        function rowTools.name(row, title, titleLbl)
            if title == "" then return end
            local id, base, n = nil, row.tabName .. "/" .. row.groupName .. "/" .. title, 1
            repeat
                id = n == 1 and base or (base .. "#" .. n)
                n += 1
            until not byId[id] or byId[id].obj.Parent == nil
            byId[id] = row
            row.id, row.titleLbl = id, titleLbl
            rowTools.anyRow = true
            if not cfg.Favorites then return end
            row.obj.MouseEnter:Connect(function() row.hovered = true; addStar(row); paintStar(row) end)
            row.obj.MouseLeave:Connect(function() row.hovered = false; paintStar(row) end)
            row.pinned = table.find(cfg.Pins, id) ~= nil
            if row.pinned or isTouchOnly then addStar(row); paintStar(row) end
            if row.pinned then showTab(); reload() end
        end
    end

    function UI:log(text, kind) hub.log(text, kind) end
    function UI:clearLog() hub.clearLog() end
    function UI:bindSurface(obj, prop, token, alphaToken, dur) bindSurface(obj, prop, token, alphaToken, dur) end
    function UI:onThemeChange(fn, owner) onThemeChange(fn, owner) end
    function UI:tween(obj, props, dur) return tween(obj, props, dur) end
    function UI:addCorner(inst, r) return addCorner(inst, r) end
    function UI:addStroke(inst, color, thickness, transparency) return addStroke(inst, color, thickness, transparency) end
    function UI:addPad(inst, t, r, b, l) return addPad(inst, t, r, b, l) end
    function UI:makePillButton(parent, size, pos, text, style, callback) return makePillButton(parent, size, pos, text, style, callback) end
    function UI:makeDropdownPill(parent, size, pos, text, callback) return makeDropdownPill(parent, size, pos, text, callback) end

    function UI:isAlive() return (not isTornDown) and (ScreenGui.Parent ~= nil) end
    function UI:track(conn) return track(conn) end
    function UI:safeCall(label, fn, ...) return safeCall(label, fn, ...) end
    function UI:onUnload(fn)
        if type(fn) ~= "function" then return end
        if isTornDown then task.spawn(safeCall, "onUnload", fn); return end -- closed while the script was still starting
        table.insert(unloadHooks, fn)
    end
    function UI:loop(interval, fn)
        local step = math.max(0.03, tonumber(interval) or 0.1)
        local active = true
        task.spawn(function()
            local last = os.clock()
            while active and UI:isAlive() do
                local now = os.clock()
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
    local flags, flagOrder, configListeners = {}, {}, {}
    local autoSaveEnabled, autoSaveAt = cfg.AutoSave, nil -- autoSaveAt: when the pending save is due, or nil
    local function notifyConfigListeners()
        for _, fn in ipairs(configListeners) do safeCall("configListener", fn) end
    end
    local function flushAutoSave()
        if not autoSaveAt then return end
        autoSaveAt = nil
        if autoSaveEnabled then UI:saveConfig(activeProfile) end
    end
    local function scheduleAutoSave()
        if not autoSaveEnabled or not fsWrite or isTornDown then return end
        local waiting = (autoSaveAt ~= nil)
        autoSaveAt = os.clock() + 1.5
        if waiting then return end -- the thread below picks up the later deadline
        task.spawn(function()
            while autoSaveAt and os.clock() < autoSaveAt do task.wait(math.max(0.05, autoSaveAt - os.clock())) end
            if not isTornDown then flushAutoSave() end
        end)
    end
    local function registerFlag(flag, entry)
        if type(flag) ~= "string" or flag == "" then return end
        if flags[flag] ~= nil then
            warn("[CoolGUI] Duplicate config flag '" .. flag .. "' — overwriting previous control.")
        else
            table.insert(flagOrder, flag)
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
        if ok then return v end
        return nil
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
        local payload = UI:getFlags()
        payload._version = cfg.ConfigVersion
        local okE, json = pcall(function() return HttpService:JSONEncode(payload) end)
        if not okE then return false, "Failed to encode config JSON." end
        return true, json
    end
    -- Remembers every flagged setting as it is now; the function it returns puts them back
    function UI:snapshotConfig()
        local ok, json = encodeConfig()
        if not ok then return nil end
        local profile = activeProfile
        return function()
            if isTornDown then return false end
            local done = UI:importConfig(json)
            activeProfile = profile
            writeMeta(); notifyConfigListeners(); scheduleAutoSave()
            return done
        end
    end
    function rowTools.undo(restore) -- options for a toast with an Undo button
        return restore and { actionText = "Undo", onAction = function()
            if restore() then notify("Undone", "Your settings are back as they were.", "success", 2.5) end
        end } or nil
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
        rowTools.loading = true -- one message about the whole config is enough
        for _, flag in ipairs(flagOrder) do -- in the order the controls were added
            local entry, val = flags[flag], data[flag]
            -- In a thread of its own: a callback that waits, or loops for as long as its switch is on, must not hold up the rest
            if val ~= nil and entry.apply then task.spawn(safeCall, "config:" .. flag, entry.apply, val) end
        end
        rowTools.loading = false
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
        local known = prof == activeProfile and profileExists(prof)
        local okW, err = pcall(fsWrite, profilePath(prof), json)
        if not okW then return false, "Write failed: " .. tostring(err) end
        -- Saving again changes nothing about the list, and an auto-save must not replace a name someone is typing
        if not known then activeProfile = prof; writeMeta(); notifyConfigListeners() end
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
        rowTools.loading = true
        for _, flag in ipairs(flagOrder) do
            local entry = flags[flag]
            if entry.apply then task.spawn(safeCall, "reset:" .. flag, entry.apply, entry.default) end
        end
        rowTools.loading = false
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
    local settingsSync = {} -- settings rows that mirror the theme, scale and toggle key
    local function syncSettings()
        for _, fn in ipairs(settingsSync) do safeCall("settings", fn) end
    end
    function UI:setVisible(show) setVisible(show) end
    function UI:toggle() setVisible(not Root.Visible) end
    function UI:notify(title, message, kind, duration, nOpts) notify(title, message, kind, duration, nOpts) end
    function UI:getScale() return uiScale end
    function UI:setScale(s)
        local newScale = math.clamp(tonumber(s) or 1, 0.75, 1.35)
        if newScale == uiScale then return uiScale end
        stopMotion(); endWindowTweens()
        uiScale = newScale
        rootScale.Scale, popupScale.Scale = newScale, newScale
        PopupLayer.Size = UDim2.fromScale(1 / newScale, 1 / newScale)
        clampToViewport()
        writeMeta(); syncSettings()
        return uiScale
    end
    function UI:getTheme() return activeThemeName end
    function UI:setTheme(presetName)
        local key = themeKey(presetName)
        if not key then return false end
        local nextTheme, changed = buildTheme(key), key ~= activeThemeName
        for k, v in pairs(nextTheme) do changed = changed or THEME[k] ~= v end
        if not changed then return true end
        activeThemeName = key
        pruneBinds(true)

        -- Fade what can be seen; hidden tabs and closed popups are set directly, which skips hundreds of tweens
        local shown = { [ScreenGui] = true }
        local function isShown(o)
            if shown[o] == nil then
                local parent = o.Parent
                shown[o] = parent ~= nil and (not o:IsA("GuiObject") or o.Visible) and isShown(parent)
            end
            return shown[o]
        end
        paint = function(obj, props, dur)
            if isShown(obj) then tween(obj, props, dur) else setProps(obj, props) end
        end
        retintText(ScreenGui, THEME, nextTheme, paint)
        for k, v in pairs(nextTheme) do THEME[k] = v end
        for _, b in ipairs(surfaceBinds) do
            local props = { [b.prop] = THEME[b.token] }
            if b.alphaToken then props[b.alphaProp] = THEME[b.alphaToken] end
            if b.dur == 0 then setProps(b.obj, props) else paint(b.obj, props, b.dur or 0.2) end
        end
        for _, c in ipairs(themeCallbacks) do safeCall("onThemeChange", c.fn) end
        paint = tween
        writeMeta(); syncSettings()
        return true
    end
    function UI:setStatus(text, tone)
        SideFooter.Text = tostring(text)
        SideFooter.TextColor3 = (tone == "success" and THEME.SuccessText)
            or (tone == "warning" and THEME.WarningText)
            or ((tone == "danger" or tone == "error") and THEME.DangerText)
            or THEME.TextSecondary
    end
    function UI:setToggleKey(kc) cfg.ToggleKey = kc or nil; refreshSubtitle(); syncSettings(); rowTools.keysChanged() end
    function UI:setKeyList(on)
        rowTools.showKeyList(on == true)
        syncSettings()
        writeMeta()
    end
    function UI:isKeyListShown() return cfg.KeyList end
    function UI:getToggleKey() return cfg.ToggleKey end
    function UI:confirm(title, message, onConfirm, cOpts)
        openModal(false, tostring(title or "Are you sure?"), tostring(message or ""), onConfirm, cOpts or {})
    end
    function UI:prompt(title, placeholder, onSubmit, pOpts)
        local o = table.clone(pOpts or {})
        o.placeholder = placeholder
        openModal(true, tostring(title or "Input"), tostring(o.message or ""), onSubmit, o)
    end

    function UI:createMiniHud(items, mOpts)
        mOpts = mOpts or {}
        local hud = make("Frame", {
            Name = "MiniHud", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30),
            Position = mOpts.position or UDim2.fromOffset(18, 18),
            BackgroundColor3 = THEME.ShellBg, BackgroundTransparency = THEME.ShellAlpha,
            BorderSizePixel = 0, Active = true, Visible = (mOpts.visible ~= false), ZIndex = 34,
        }, PopupLayer)
        addCorner(hud, RADIUS.pill); addStroke(hud, "Border", 1); addPad(hud, 0, 14, 0, 14)
        make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, hud)
        bindSurface(hud, "BackgroundColor3", "ShellBg", "ShellAlpha")
        makeFloating(hud)

        local lbls = {}
        for i, spec in ipairs(items or {}) do
            local name = tostring(spec.label or spec.id or "")
            local l = make("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), BackgroundTransparency = 1,
                Text = name .. ": " .. tostring(spec.value or "--"),
                TextColor3 = spec.color or THEME.TextPrimary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, LayoutOrder = i,
            }, hud)
            lbls[spec.id or spec.label] = { lbl = l, label = name }
        end
        local function set(id, val, color)
            local e = lbls[id]; if not e then return end
            e.lbl.Text = e.label .. ": " .. tostring(val)
            if color then e.lbl.TextColor3 = color end
        end
        return {
            frame = hud, set = set,
            setMany = function(map) for id, val in pairs(map) do set(id, val) end end,
            setVisible = function(v) hud.Visible = (v == true) end,
        }
    end

    function UI:resetWindow()
        closePopups(); stopMotion()
        setMaximized(false)
        normalSize = Vector2.new(cfg.Width, cfg.Height)
        animateWindow(UDim2.fromOffset(fitWindow(cfg.Width, cfg.Height)), UDim2.fromScale(0.5, 0.5))
        floating[FloatBtn], FloatBtn.Position = nil, FLOAT_HOME
        savedWindow, savedFloatPos = nil, nil
        rowTools.homeKeyList()
        writeMeta()
    end
    function UI:destroy() teardownAll() end

    -- Navigation builders
    local navOrder = 0
    local function nextNavOrder() navOrder += 1; return navOrder * 1000 end -- the numbers between are for the tabs of a category
    local function paintTab(t, apply, dur)
        local isSel = (t == activeTab)
        local dimmed = not isSel and search.tabHits ~= nil and not search.tabHits[t] -- no search hits in there
        apply(t.btn, { BackgroundColor3 = THEME.PillBg, BackgroundTransparency = isSel and 0 or 1 }, dur)
        apply(t.stroke, { Transparency = isSel and THEME.BorderSoftAlpha or 1 }, dur)
        local color = (isSel and THEME.TextPrimary) or (dimmed and THEME.TextMuted) or THEME.TextSecondary
        apply(t.label, { TextColor3 = color }, dur)
        for _, part in ipairs(t.iconParts or {}) do apply(part[1], { [part[2]] = color }, dur) end
    end
    paintTabs = function()
        for _, t in ipairs(tabs) do paintTab(t, tween, 0.14) end
    end
    onThemeChange(function()
        for _, t in ipairs(tabs) do paintTab(t, paint, 0.2) end
    end)
    selectTab = function(tabObj)
        closePopups()
        local previous = activeTab
        activeTab = tabObj
        if search.query ~= "" then clearSearch() end
        if search.page then search.page.Visible = false end
        if activeFlash then activeFlash:Destroy(); activeFlash = nil end
        if previous and previous ~= tabObj then
            previous.page.Visible = false
            paintTab(previous, tween, 0.14)
        end
        rowTools.onTab(tabObj)
        if tabObj.category then tabObj.category.setExpanded(true) end
        if not tabObj.page.Visible then
            tabObj.page.Position = UDim2.fromOffset(0, 8)
            tabObj.page.Visible = true
            tween(tabObj.page, { Position = UDim2.fromOffset(0, 0) }, 0.16)
        end
        paintTab(tabObj, tween, 0.14)
    end

    function UI:addCategory(title)
        local top = (navOrder > 0) and 6 or 0 -- extra air above every category but the first
        local btn = make("TextButton", { Size = UDim2.new(1, 0, 0, 22 + top), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = nextNavOrder() }, SideList)
        local lbl = make("TextLabel", { Size = UDim2.new(1, -28, 0, 22), Position = UDim2.fromOffset(10, top), BackgroundTransparency = 1, Text = title, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansBold, TextSize = FONT.caption }, btn)
        local chev = makeChevron(btn, UDim2.new(1, -12, 0, top + 11), CHEVRON_UP, THEME.TextMuted, 16)
        local catObj = { items = {}, expanded = true, order = btn.LayoutOrder }
        function catObj.setExpanded(v)
            if catObj.expanded == v then return end
            catObj.expanded = v
            tween(chev, { Rotation = v and CHEVRON_UP or CHEVRON_DOWN }, 0.15)
            for _, tb in ipairs(catObj.items) do tb.Visible = v end
        end
        local function setHot(hot)
            local col = hot and THEME.TextPrimary or THEME.TextMuted
            tween(lbl, { TextColor3 = col }, 0.12); tween(chev, { TextColor3 = col }, 0.12)
        end
        btn.MouseEnter:Connect(function() setHot(true) end)
        btn.MouseLeave:Connect(function() setHot(false) end)
        btn.Activated:Connect(function() catObj.setExpanded(not catObj.expanded) end)
        return catObj
    end

    function rowTools.setTabIcon(t, icon)
        if t.icon then t.icon:Destroy() end
        t.icon, t.iconParts = nil, nil
        if icon ~= nil and icon ~= "" then t.icon, t.iconParts = drawIcon(t.btn, icon, 16, UDim2.new(0, 10, 0.5, -8), THEME.TextSecondary) end
        local x = t.icon and 34 or 10
        t.label.Position, t.label.Size = UDim2.fromOffset(x, 0), UDim2.new(1, -(x + 8), 1, 0)
        paintTab(t, paint, 0)
    end
    function rowTools.chooseTabIcon(t, tOpts)
        t.quietIcon = tOpts.quietIcon -- Home and Favorites: only shown once the script gives one of its own tabs an icon
        if tOpts.icon then
            rowTools.setTabIcon(t, tOpts.icon)
            rowTools.iconsUsed = true
        end
        if not rowTools.iconsUsed then return end
        for _, other in ipairs(tabs) do
            if other.quietIcon and not other.icon then rowTools.setTabIcon(other, other.quietIcon) end
        end
    end

    function UI:addTab(name, catObj, tOpts)
        name = tostring(name)
        local btn = make("TextButton", { Size = UDim2.new(1, 0, 0, isTouchOnly and 36 or 32), BackgroundColor3 = THEME.PillBg, BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = nextNavOrder() }, SideList)
        addCorner(btn, RADIUS.md)
        local category = (type(catObj) == "table" and catObj.items) and catObj or nil
        if category then
            table.insert(category.items, btn)
            if category.order then btn.LayoutOrder = category.order + #category.items end -- under its own category, whatever was added in between
            btn.Visible = category.expanded ~= false
        end
        local lbl = make("TextLabel", { Size = UDim2.new(1, -18, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = name, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.title }, btn)
        local badge = make("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 17), AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -7, 0.5, 0), BackgroundColor3 = THEME.PillBg, BorderSizePixel = 0, Text = "", TextColor3 = THEME.TextPrimary,
            Font = Enum.Font.BuilderSansBold, TextSize = FONT.caption, Visible = false,
        }, btn)
        addCorner(badge, RADIUS.pill); addPad(badge, 0, 6, 0, 6)
        local badgeStroke = addStroke(badge, THEME.BorderSoft, 1)

        local page = make("ScrollingFrame", {
            Size = UDim2.new(1, -2, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(), ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.ScrollBar, ScrollBarImageTransparency = 0.45, Visible = false,
        }, ContentArea)
        bindSurface(page, "ScrollBarImageColor3", "ScrollBar", nil, 0)
        addPad(page, 10, 10, 12, 12)
        make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, page)
        page:GetPropertyChangedSignal("CanvasPosition"):Connect(closePopups)

        local tabObj = { name = name, btn = btn, label = lbl, page = page, category = category, stroke = addStroke(btn, THEME.BorderSoft, 1, 1) }
        table.insert(tabs, tabObj)
        rowTools.chooseTabIcon(tabObj, tOpts or {})

        btn.Activated:Connect(function() selectTab(tabObj) end)
        btn.MouseEnter:Connect(function() if activeTab ~= tabObj then tween(btn, { BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 0.3 }) end end)
        btn.MouseLeave:Connect(function() if activeTab ~= tabObj then tween(btn, { BackgroundTransparency = 1 }) end end)
        if #tabs == 1 then selectTab(tabObj) end

        local groupOrder = 0
        local pageApi = { frame = page }
        tabOf[pageApi] = tabObj
        function pageApi:select() selectTab(tabObj) end
        function pageApi:setIcon(icon) rowTools.chooseTabIcon(tabObj, { icon = icon or "" }) end
        function pageApi:registerSearchItem(spec)
            if type(spec) ~= "table" then return end
            UI:registerSearchItem({
                tab = pageApi, tabName = name, group = spec.group,
                title = spec.title, desc = spec.desc, passive = spec.passive,
                obj = spec.obj, page = page, expand = spec.expand,
            })
        end
        local badgeStyle = nil
        local function paintBadge()
            local bg, tc, sc, stTr = tintOf(badgeStyle)
            badge.BackgroundColor3, badge.TextColor3, badgeStroke.Color, badgeStroke.Transparency = bg, tc, sc, stTr
        end
        function pageApi:setBadge(text, style)
            local txt = tostring(text or "")
            badgeStyle = style
            badge.Text, badge.Visible = txt, txt ~= ""
            lbl.Size = UDim2.new(1, txt == "" and -18 or -56, 1, 0)
            paintBadge()
        end
        onThemeChange(paintBadge, badge)

        function pageApi:addGroup(headerTitle, defaultExpanded)
            groupOrder += 1
            headerTitle = headerTitle and tostring(headerTitle) or ""
            local group = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.GroupBg, BorderSizePixel = 0, LayoutOrder = groupOrder }, page)
            addCorner(group, RADIUS.lg); addStroke(group, "BorderSoft", 1)
            make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, group)
            bindSurface(group, "BackgroundColor3", "GroupBg")

            local itemCount, headerChev = 0, nil
            local expanded, rowEntries = (defaultExpanded ~= false), {}

            local function refreshRows() -- a line goes above every row shown except the first
                local anyAbove = false
                for _, e in ipairs(rowEntries) do
                    local shown = expanded and not e.hidden and not e.borrowed and not rowTools.isFolded(e)
                    if e.pad then -- a bit to the right of the toggle it belongs to
                        local steps, up = 0, not e.borrowed and e.under
                        while up do steps += 1; up = up.under end
                        e.pad.PaddingLeft = UDim.new(0, e.padLeft + steps * 12)
                    end
                    if not e.borrowed then e.obj.Visible = shown end
                    if e.div then e.div.Visible = shown and anyAbove end
                    anyAbove = anyAbove or (shown and e.obj.Parent ~= nil)
                end
                rowTools.paintFavorites()
            end
            local function setExpanded(v)
                if expanded == v then return end
                expanded = v
                if headerChev then tween(headerChev, { Rotation = v and CHEVRON_UP or CHEVRON_DOWN }, 0.15) end
                refreshRows()
            end
            local function expandGroup() setExpanded(true) end

            if headerTitle ~= "" then
                local headerBtn = make("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = 0 }, group)
                local hLbl = make("TextLabel", { Size = UDim2.new(1, -48, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1, Text = headerTitle, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.body }, headerBtn)
                headerChev = makeChevron(headerBtn, UDim2.new(1, -20, 0.5, 0), expanded and CHEVRON_UP or CHEVRON_DOWN, THEME.TextSecondary)
                local function setHot(hot)
                    local col = hot and THEME.TextPrimary or THEME.TextSecondary
                    tween(hLbl, { TextColor3 = col }, 0.12); tween(headerChev, { TextColor3 = col }, 0.12)
                end
                headerBtn.Activated:Connect(function() closePopups(); setExpanded(not expanded) end)
                headerBtn.MouseEnter:Connect(function() setHot(true) end)
                headerBtn.MouseLeave:Connect(function() setHot(false) end)
            end

            -- Every row goes straight into `group`, so scripts can add their own frames next to these
            local function placeRow(obj, title, desc, passive)
                local div = nil
                if itemCount > 0 then
                    itemCount += 1
                    div = makeDivider(group, itemCount)
                    div.Visible = false
                    for _, e in ipairs(rowEntries) do
                        if expanded and not e.hidden and not rowTools.isFolded(e) then div.Visible = true; break end
                    end
                end
                itemCount += 1
                obj.LayoutOrder, obj.Visible = itemCount, expanded
                obj.Parent = group
                local entry = { obj = obj, div = div, group = group, order = itemCount, tabName = name, groupName = headerTitle, hidden = false, disabled = false, refresh = refreshRows }
                table.insert(rowEntries, entry)
                rowTools.add(entry)
                if title and tostring(title) ~= "" then
                    pageApi:registerSearchItem({ group = headerTitle, title = title, desc = desc, obj = obj, expand = expandGroup, passive = passive })
                end
            end
            -- Full-width block for content that isn't a title + control row
            local function makeBlock(padY, title, desc)
                local wrap = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
                addPad(wrap, padY, 14, padY, 14)
                placeRow(wrap, title, desc, true)
                rowOf[wrap].isBlock = true
                return wrap
            end
            local function makeRow(title, desc, rightPad, minHeight)
                if desc == "" then desc = nil end
                local h = math.max(minHeight or 0, desc and (isTouchOnly and 58 or 54) or (isTouchOnly and 48 or 42))
                local row = make("Frame", { Size = UDim2.new(1, 0, 0, h), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
                local textCol = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -(rightPad + 22), 0, h), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 2 }, row)
                addPad(textCol, 9, 0, 10, 0)
                make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 2) }, textCol)
                local titleLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = tostring(title or ""), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.title, LayoutOrder = 1 }, textCol)
                attachTooltip(titleLbl)
                if desc then
                    make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = desc, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = FONT.body, LayoutOrder = 2 }, textCol)
                end
                placeRow(row, title, desc)
                rowOf[row].textCol = textCol
                rowTools.name(rowOf[row], tostring(title or ""), titleLbl)
                return row
            end

            local groupApi = { frame = group }
            function groupApi:setExpanded(v) setExpanded(v == true) end
            function groupApi:setVisible(v)
                if group.Visible and not v then for _, e in ipairs(rowEntries) do rowTools.letGo(e) end end
                group.Visible = v and true or false
                rowTools.paintFavorites()
            end

            -- A row with an empty space on the right for the script's own parts
            function groupApi:addRow(title, desc, width, height)
                local w, h = width or 144, height or 30
                local row = makeRow(title, desc, w + 20, h + 12)
                local content = make("Frame", { Name = "Content", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, ZIndex = 2 }, row)
                return withRow(row, { row = row, content = content })
            end

            function groupApi:addToggle(title, desc, defaultVal, onChanged, flag, tOpts)
                local row = makeRow(title, desc, 72)
                local initVal, state = (defaultVal == true), (defaultVal == true)
                local hit = make("TextButton", { Size = UDim2.new(1, -8, 1, -4), Position = UDim2.fromOffset(4, 2), BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "", ZIndex = 1 }, row)
                addCorner(hit, RADIUS.md); bindSurface(hit, "BackgroundColor3", "RowHover", nil, 0)
                hit.MouseEnter:Connect(function() tween(hit, { BackgroundTransparency = 0.45 }, 0.1) end)
                hit.MouseLeave:Connect(function() tween(hit, { BackgroundTransparency = 1 }, 0.12) end)

                local ON_POS, OFF_POS = UDim2.new(1, -20, 0.5, -9), UDim2.new(0, 2, 0.5, -9)
                local trackBg = make("Frame", { Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -56, 0.5, -11), BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff, BorderSizePixel = 0, ZIndex = 2 }, row)
                addCorner(trackBg, RADIUS.pill)
                local knob = make("Frame", { Size = UDim2.fromOffset(18, 18), Position = state and ON_POS or OFF_POS, BackgroundColor3 = THEME.KnobColor, BorderSizePixel = 0 }, trackBg)
                addCorner(knob, RADIUS.pill)

                local function setVisual(val)
                    state = (val == true)
                    rowTools.keysChanged()
                    rowOf[row].peek = nil
                    rowTools.fold(rowOf[row])
                    tween(trackBg, { BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff }, 0.15)
                    tween(knob, { Position = state and ON_POS or OFF_POS }, 0.15)
                end
                onThemeChange(function() paint(trackBg, { BackgroundColor3 = state and THEME.ToggleOn or THEME.ToggleOff }, 0.2) end, trackBg)
                local function setAndApply(val)
                    if (val == true) == state then return end
                    setVisual(val)
                    if onChanged then safeCall(title, onChanged, state) end
                end
                local function flip()
                    setAndApply(not state)
                    if flag then scheduleAutoSave() end
                    return state
                end
                rowOf[row].isOn = function() return state end
                hit.Activated:Connect(flip)
                local getKey, setKey = rowTools.addToggleKey(rowOf[row], title, trackBg, hit, tOpts and tOpts.key or nil, flip, function() return state end)

                registerFlag(flag, { kind = "toggle", default = initVal, get = function() return state end, apply = function(v) if type(v) == "boolean" then setAndApply(v) end end })
                return withRow(row, { row = row, get = function() return state end, set = setVisual, setAndApply = setAndApply, getKey = getKey, setKey = setKey })
            end

            function groupApi:addButton(title, desc, btnText, onClick, style)
                local w = buttonWidth(btnText, 26, 78, 150)
                return makePillButton(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), btnText, style or "default", onClick)
            end

            function groupApi:addButtonRow(title, desc, buttons)
                local gap, totalW, widths = 6, 0, {}
                for i, spec in ipairs(buttons) do
                    local bw = spec.width or buttonWidth(spec.text, 22, 54, 120)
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
                local function labelAt(i) return list[i] ~= nil and optionLabel(list[i]) or nil end
                local function indexOf(label) for i, o in ipairs(list) do if optionLabel(o) == label then return i end end; return nil end
                local initIdx = math.clamp(defaultIdx or 1, 1, math.max(1, #list))
                local selectedIdx, w = initIdx, 144
                local btn = makeDropdownPill(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), labelAt(selectedIdx) or "Select...")
                local function setIndex(idx, fire)
                    if list[idx] == nil then return end
                    selectedIdx = idx; btn.Text = labelAt(idx)
                    if fire and onChanged then safeCall(title, onChanged, list[idx], idx) end
                    if fire and flag then scheduleAutoSave() end
                end
                btn.Activated:Connect(function() openDropdown(btn, list, function(i) return i == selectedIdx end, function(i) setIndex(i, true) end, 154, false) end)

                registerFlag(flag, {
                    kind = "dropdown",
                    default = { idx = initIdx, label = labelAt(initIdx) or "" },
                    get = function() return { idx = selectedIdx, label = labelAt(selectedIdx) or "" } end,
                    apply = function(val)
                        local idx = nil
                        if type(val) == "table" then idx = (type(val.label) == "string" and indexOf(val.label)) or (type(val.idx) == "number" and val.idx) or nil
                        elseif type(val) == "number" then idx = val
                        elseif type(val) == "string" then idx = indexOf(val) end
                        if idx then setIndex(idx, true) end
                    end,
                })
                return withRow(btn, {
                    button = btn, get = function() return list[selectedIdx], selectedIdx end, set = function(idx) setIndex(idx, false) end,
                    setOptions = function(newOpts, newIdx)
                        list = newOpts or {}; selectedIdx = math.clamp(newIdx or 1, 1, math.max(1, #list))
                        btn.Text = labelAt(selectedIdx) or "Select..."
                        refreshDropdown(btn, list)
                    end,
                })
            end

            function groupApi:addMultiDropdown(title, desc, options, defaultSelected, onChanged, flag)
                options = options or {}
                local selected = {}
                if type(defaultSelected) == "table" then
                    for k, v in pairs(defaultSelected) do
                        if type(k) == "number" and v == true and options[k] then selected[optionLabel(options[k])] = true
                        elseif type(k) == "number" and type(v) == "string" then selected[v] = true
                        elseif type(k) == "string" and v == true then selected[k] = true end
                    end
                end
                local function getList()
                    local out = {}; for _, o in ipairs(options) do if selected[optionLabel(o)] then table.insert(out, o) end end; return out
                end
                local function getLabels()
                    local out = getList(); for i, o in ipairs(out) do out[i] = optionLabel(o) end; return out
                end
                local function summary()
                    local p = getLabels()
                    return #p == 0 and "None" or (#p == 1 and p[1] or (#p .. " selected"))
                end
                local w = 144
                local btn = makeDropdownPill(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), summary())
                local function changed()
                    btn.Text = summary()
                    if onChanged then safeCall(title, onChanged, getList()) end
                end
                btn.Activated:Connect(function()
                    openDropdown(btn, options, function(_, o) return selected[optionLabel(o)] == true end, function(_, o)
                        local l = optionLabel(o); selected[l] = (not selected[l]) or nil
                        changed()
                        if flag then scheduleAutoSave() end
                    end, 154, true)
                end)
                registerFlag(flag, {
                    kind = "multiDropdown", default = getLabels(), get = getLabels,
                    apply = function(val)
                        if type(val) ~= "table" then return end
                        table.clear(selected)
                        for _, l in ipairs(val) do if type(l) == "string" then selected[l] = true end end -- labels that no longer exist are ignored
                        changed()
                    end,
                })
                return withRow(btn, { button = btn, get = getList })
            end

            function groupApi:addSlider(title, desc, minVal, maxVal, defaultVal, onChanged, sOpts)
                sOpts = sOpts or {}
                local suffix, flag = sOpts.suffix or "", sOpts.flag or sOpts.id
                local onRelease = type(sOpts.onRelease) == "function" and sOpts.onRelease or nil
                local snap = numberGrid(minVal, maxVal, sOpts.step)
                -- Typing (and code, and configs) can reach further and finer than dragging, if the script allows it
                local lowest, highest = math.min(tonumber(sOpts.typeMin) or minVal, minVal), math.max(tonumber(sOpts.typeMax) or maxVal, maxVal)
                local snapTyped, format = numberGrid(lowest, highest, sOpts.typeStep or sOpts.step)
                local row = makeRow(title, desc, 196)
                local initVal = math.clamp(defaultVal or minVal, lowest, highest)
                local value = initVal
                local function fraction() return math.clamp((value - minVal) / math.max(1e-6, maxVal - minVal), 0, 1) end

                local valLbl = make("TextButton", { Size = UDim2.fromOffset(48, 24), Position = UDim2.new(1, -190, 0.5, -12), BackgroundTransparency = 1, Text = format(value) .. suffix, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, ZIndex = 2 }, row)
                local inputBox = makeInputBox(row, { Size = UDim2.fromOffset(56, 26), Position = UDim2.new(1, -198, 0.5, -13), Text = "", TextXAlignment = Enum.TextXAlignment.Center, Visible = false, ZIndex = 3 }, false)
                addCorner(inputBox, RADIUS.sm); addStroke(inputBox, THEME.Accent, 1, 0)

                local trackBar = make("Frame", { Size = UDim2.fromOffset(118, 5), Position = UDim2.new(1, -132, 0.5, -2), BackgroundColor3 = THEME.ToggleOff, BorderSizePixel = 0, ZIndex = 2 }, row)
                addCorner(trackBar, RADIUS.pill); bindSurface(trackBar, "BackgroundColor3", "ToggleOff")
                local fill = make("Frame", { Size = UDim2.fromScale(fraction(), 1), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0 }, trackBar)
                addCorner(fill, RADIUS.pill)
                local knob = make("Frame", { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(fraction(), 0.5), BackgroundColor3 = THEME.KnobColor, BorderSizePixel = 0, ZIndex = 2 }, trackBar)
                addCorner(knob, RADIUS.pill)
                local hitArea = make("TextButton", {
                    Size = UDim2.new(1, 14, 0, 24), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                    BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 3,
                }, trackBar)

                local function apply(v, fire, commit)
                    if v ~= v then return end -- NaN typed into the box
                    value = snapTyped(v)
                    fill.Size, knob.Position, valLbl.Text = UDim2.fromScale(fraction(), 1), UDim2.fromScale(fraction(), 0.5), format(value) .. suffix
                    if fire and onChanged then safeCall(title, onChanged, value) end
                    if commit and onRelease then safeCall(title, onRelease, value) end
                    if flag and (commit or (fire and not onRelease)) then scheduleAutoSave() end
                end

                local stopDrag, hovered = nil, false
                local function growKnob()
                    local d = (stopDrag or hovered) and 16 or 14
                    tween(knob, { Size = UDim2.fromOffset(d, d) }, 0.1)
                end
                local function dragTo(pos)
                    local x = math.clamp((pos.X - trackBar.AbsolutePosition.X) / math.max(1, trackBar.AbsoluteSize.X), 0, 1)
                    local v = snap(minVal + x * (maxVal - minVal))
                    if v ~= value then apply(v, true, false) end
                end
                local function resetValue(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton2 and value ~= initVal then apply(initVal, true, true) end
                end
                hitArea.MouseEnter:Connect(function() hovered = true; growKnob() end)
                hitArea.MouseLeave:Connect(function() hovered = false; growKnob() end)
                hitArea.InputBegan:Connect(function(inp)
                    if not isPress(inp) then resetValue(inp); return end
                    if stopDrag then stopDrag() end
                    local before, start = value, nil
                    start, stopDrag = followDrag(inp, dragTo, function(released)
                        stopDrag = nil
                        growKnob()
                        if onRelease then valLbl.TextColor3 = THEME.TextSecondary end
                        if released and onRelease and value ~= before then
                            safeCall(title, onRelease, value)
                            if flag then scheduleAutoSave() end
                        end
                    end)
                    if onRelease then valLbl.TextColor3 = THEME.TextPrimary end
                    growKnob()
                    dragTo(start)
                end)
                valLbl.InputBegan:Connect(resetValue)

                local lastClick = 0
                valLbl.Activated:Connect(function()
                    local now = os.clock()
                    if now - lastClick <= 0.45 then
                        inputBox.Text, inputBox.PlaceholderText = "", format(value)
                        inputBox.Visible, valLbl.Visible = true, false
                        inputBox:CaptureFocus()
                    end
                    lastClick = now
                end)
                inputBox.FocusLost:Connect(function(enter)
                    if enter then
                        local raw = inputBox.Text:gsub("%s+", "")
                        if suffix ~= "" and raw:sub(-#suffix) == suffix then raw = raw:sub(1, -#suffix - 1) end
                        local num = tonumber(raw)
                        if num then apply(num, true, true) end
                    end
                    inputBox.Visible, valLbl.Visible = false, true
                end)

                registerFlag(flag, { kind = "slider", default = initVal, get = function() return value end, apply = function(v) if type(v) == "number" then apply(v, true, true) end end })
                rowOf[row].onDisable = function() if stopDrag then stopDrag(true) end end
                return withRow(row, { get = function() return value end, set = function(v) apply(v, false, false) end })
            end

            function groupApi:addInput(title, desc, placeholder, defaultText, onSubmit, flag)
                local w, initText = 144, tostring(defaultText or "")
                local box = makeInputBox(makeRow(title, desc, w + 20), { Size = UDim2.fromOffset(w, 30), Position = UDim2.new(1, -(w + 14), 0.5, -15), Text = initText, PlaceholderText = placeholder or "Type here...", TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2 })
                box.FocusLost:Connect(function(enter) if onSubmit then safeCall(title, onSubmit, box.Text, enter) end; if flag then scheduleAutoSave() end end)
                registerFlag(flag, { kind = "input", default = initText, get = function() return box.Text end, apply = function(v) if type(v) == "string" then box.Text = v; if onSubmit then safeCall(title, onSubmit, v, false) end end end })
                return withRow(box, { box = box, get = function() return box.Text end, set = function(t) box.Text = tostring(t or "") end })
            end

            function groupApi:addKeybind(title, desc, defaultKey, onChanged, onPressed, flag, kOpts)
                kOpts = kOpts or {}
                local w = 96
                local isToggleKey = kOpts.isToggleKey == true or title == "Toggle UI Key"
                local entry = { key = defaultKey, callback = onPressed, onRelease = (kOpts.mode == "hold" and kOpts.onRelease or nil), label = title }
                if onPressed or entry.onRelease then table.insert(keybindListeners, entry); rowTools.keysChanged() end
                local btn, stroke = makePillButton(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), keyName(defaultKey), "default")
                local mine = nil
                btn.Destroying:Connect(function() -- a removed row must not keep reacting to its key, or wait for one
                    if mine and capture == mine then capture = nil end
                    local i = table.find(keybindListeners, entry)
                    if i then table.remove(keybindListeners, i) end
                    rowTools.keysChanged()
                end)
                local function setKey(kc)
                    entry.key = kc; btn.Text = keyName(kc)
                    rowTools.keysChanged()
                end
                local function changeKey(kc)
                    setKey(kc)
                    rowTools.warnConflict(entry, kc, isToggleKey)
                    if onChanged then safeCall(title, onChanged, kc) end
                    if flag then scheduleAutoSave() end
                end
                -- A row that only tells the script which key was picked gets plain keys, because scripts expect a real key code there
                mine = { button = btn, combo = onPressed ~= nil or entry.onRelease ~= nil or isToggleKey, show = function(text) btn.Text = text end }
                if kOpts.combo ~= nil then mine.combo = kOpts.combo == true end
                function mine.finish(newKey) -- false keeps the current key, nil clears it
                    capture = nil
                    btn.Text = keyName(entry.key)
                    tween(stroke, { Color = THEME.BorderSoft, Transparency = THEME.BorderSoftAlpha }, 0.12)
                    if newKey ~= false then changeKey(newKey) end
                end
                btn.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton2 and not capture and entry.key ~= defaultKey then changeKey(defaultKey) end
                end)
                btn.Activated:Connect(function()
                    if capture == mine then mine.finish(false); return end
                    if capture then capture.finish(false) end
                    capture, mine.waiting = mine, nil
                    btn.Text = "Press key..."
                    tween(stroke, { Color = THEME.Accent, Transparency = 0 }, 0.12)
                end)
                registerFlag(flag, {
                    kind = "keybind", default = defaultKey and defaultKey.Name or "",
                    get = function() return entry.key and entry.key.Name or "" end,
                    apply = function(val)
                        local kc = keyFromSave(val)
                        setKey(kc)
                        if onChanged then safeCall(title, onChanged, kc) end
                    end,
                })
                entry.row = rowTools.find(btn)
                entry.row.onDisable = function() -- lets go of a key that is being held, unless the row was only hidden
                    if not entry.row.disabled or not entry.heldKey then return end
                    local heldKey = entry.heldKey
                    entry.heldKey = nil
                    if entry.onRelease then safeCall("keybindRelease:" .. keyName(heldKey), entry.onRelease, heldKey) end
                end
                return withRow(btn, { button = btn, get = function() return entry.key end, set = setKey })
            end

            function groupApi:addColorPicker(title, desc, defaultColor, onChanged, flag)
                local curCol = typeof(defaultColor) == "Color3" and defaultColor or THEME.Accent
                local initHex = colorToHex(curCol)
                local btn = makePillButton(makeRow(title, desc, 122), UDim2.fromOffset(102, 30), UDim2.new(1, -116, 0.5, -15), initHex, "default")
                btn.TextXAlignment = Enum.TextXAlignment.Left
                addPad(btn, 0, 8, 0, 34)
                local swatch = make("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, -27, 0.5, -9), BackgroundColor3 = curCol, BorderSizePixel = 0 }, btn)
                addCorner(swatch, RADIUS.xs); addStroke(swatch, WHITE, 1, 0.7)
                local function applyColor(col, fire)
                    curCol = col; swatch.BackgroundColor3 = col; btn.Text = colorToHex(col)
                    if not fire then return end
                    if onChanged then safeCall(title, onChanged, col) end
                    if flag then scheduleAutoSave() end
                end
                btn.Activated:Connect(function() openColorPicker(btn, curCol, function(c) applyColor(c, true) end) end)
                registerFlag(flag, {
                    kind = "color", default = initHex,
                    get = function() return colorToHex(curCol) end,
                    apply = function(v) local c = hexToColor(v); if c then applyColor(c, true) end end,
                })
                return withRow(btn, { button = btn, get = function() return curCol end, set = function(c) if typeof(c) == "Color3" then applyColor(c, false) end end })
            end

            function groupApi:addNumberBox(title, desc, minVal, maxVal, defaultVal, onChanged, nOpts)
                nOpts = nOpts or {}
                local flag = nOpts.flag or nOpts.id
                local snap, format, step = numberGrid(minVal, maxVal, nOpts.step)
                local initVal = math.clamp(defaultVal or minVal or 0, minVal or -math.huge, maxVal or math.huge)
                local value = initVal
                local holder = make("Frame", { Size = UDim2.fromOffset(120, 30), Position = UDim2.new(1, -134, 0.5, -15), BackgroundTransparency = 1, ZIndex = 2 }, makeRow(title, desc, 140))
                local minusBtn = makePillButton(holder, UDim2.fromOffset(30, 30), UDim2.fromOffset(0, 0), "−", "default")
                local plusBtn = makePillButton(holder, UDim2.fromOffset(30, 30), UDim2.new(1, -30, 0, 0), "+", "default")
                minusBtn.TextSize, plusBtn.TextSize = 16, 16
                local box = makeInputBox(holder, { Size = UDim2.fromOffset(52, 30), Position = UDim2.fromOffset(34, 0), Text = format(value), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 })
                local function apply(v, fire)
                    if v ~= v then return end
                    value = snap(v)
                    box.Text = format(value)
                    if fire and onChanged then safeCall(title, onChanged, value) end
                    if fire and flag then scheduleAutoSave() end
                end
                local function change(v) if snap(v) ~= value then apply(v, true) else box.Text = format(value) end end
                minusBtn.Activated:Connect(function() change(value - step) end)
                plusBtn.Activated:Connect(function() change(value + step) end)
                box.FocusLost:Connect(function() change(tonumber(box.Text) or value) end)
                registerFlag(flag, { kind = "number", default = initVal, get = function() return value end, apply = function(v) if type(v) == "number" then apply(v, true) end end })
                return withRow(box, { get = function() return value end, set = function(v) apply(v, false) end, box = box })
            end

            function groupApi:addProgressBar(title, desc, defaultPct, pOpts)
                pOpts = pOpts or {}
                local pct = math.clamp(tonumber(defaultPct) or 0, 0, 100)
                local row = makeRow(title, desc, 176)
                local function percentText() return math.floor(pct + 0.5) .. "%" end
                local valLbl = make("TextLabel", { Size = UDim2.fromOffset(48, 20), Position = UDim2.new(1, -174, 0.5, -10), BackgroundTransparency = 1, Text = percentText(), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body, ZIndex = 2 }, row)
                local barBg = make("Frame", { Size = UDim2.fromOffset(102, 6), Position = UDim2.new(1, -116, 0.5, -3), BackgroundColor3 = THEME.ToggleOff, BorderSizePixel = 0, ZIndex = 2 }, row)
                addCorner(barBg, RADIUS.pill); bindSurface(barBg, "BackgroundColor3", "ToggleOff")
                local fill = make("Frame", { Size = UDim2.fromScale(pct / 100, 1), BackgroundColor3 = pOpts.color or THEME.Accent, BorderSizePixel = 0 }, barBg)
                addCorner(fill, RADIUS.pill)
                local function set(v, label)
                    local n = math.clamp((tonumber(v) or 0) * (pOpts.normalized and 100 or 1), 0, 100)
                    if n ~= pct then
                        pct = n
                        tween(fill, { Size = UDim2.fromScale(pct / 100, 1) }, 0.2)
                    end
                    valLbl.Text = label and tostring(label) or percentText()
                end
                return withRow(row, { set = set, get = function() return pct end, frame = row })
            end

            function groupApi:addCopyRow(title, desc, valueOrFn, btnText)
                local label = tostring(btnText or "Copy")
                local w = buttonWidth(label, 26, 76, 120)
                local token = 0
                local btn, _, setStyle
                btn, _, setStyle = makePillButton(makeRow(title, desc, w + 20), UDim2.fromOffset(w, 30), UDim2.new(1, -(w + 14), 0.5, -15), label, "default", function()
                    local text = valueOrFn
                    if type(valueOrFn) == "function" then text = valueOrFn() end
                    if not fsClipboard then
                        notify("Clipboard Unavailable", "This executor cannot copy text.", "warning")
                        return
                    end
                    if not pcall(fsClipboard, tostring(text ~= nil and text or "")) then
                        notify("Copy Failed", "The executor refused to write to the clipboard.", "danger")
                        return
                    end
                    token += 1
                    local mine = token
                    btn.Text = "Copied!"
                    setStyle("success")
                    task.delay(1.4, function()
                        if mine == token and not isTornDown and btn.Parent then btn.Text = label; setStyle("default") end
                    end)
                end)
                return btn
            end

            function groupApi:addBanner(text, kind)
                text = tostring(text or "")
                local function pal()
                    local bg, tc, sc, stTr = tintOf(kind)
                    if kind == "success" or kind == "warning" or kind == "danger" or kind == "error" then return bg, tc, sc, stTr end
                    return THEME.InputBg, THEME.TextSecondary, THEME.BorderSoft, THEME.BorderSoftAlpha
                end
                local bg, tc, sc, stTr = pal()
                local box = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = bg, BorderSizePixel = 0 }, makeBlock(10, text))
                addCorner(box, RADIUS.md); addPad(box, 8, 11, 8, 11)
                local st = addStroke(box, sc, 1, stTr)
                local lbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = tc, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body }, box)
                onThemeChange(function()
                    local nbg, _, nsc, nst = pal()
                    paint(box, { BackgroundColor3 = nbg }, 0.2); paint(st, { Color = nsc, Transparency = nst }, 0.2)
                end, box)
                return lbl
            end

            function groupApi:addPlayerDropdown(title, desc, pOpts, onChanged, flag)
                pOpts = pOpts or {}
                local fmtMode = pOpts.displayFormat or "both"
                local function buildList(leaving)
                    local items = {}
                    if pOpts.includeNone == true then table.insert(items, { label = "None", player = nil }) end
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= leaving and not (pOpts.excludeSelf == true and plr == LocalPlayer) then
                            local lbl = (fmtMode == "name" and plr.Name) or (fmtMode == "display" and plr.DisplayName) or (plr.DisplayName == plr.Name and plr.Name or (plr.DisplayName .. " (@" .. plr.Name .. ")"))
                            table.insert(items, { label = lbl, player = plr, name = plr.Name })
                        end
                    end
                    return items
                end
                local function report(opt, idx)
                    if onChanged then safeCall(title, onChanged, opt and opt.player or nil, opt, idx) end
                end
                local drop_ = groupApi:addDropdown(title, desc, buildList(), 1, report, flag)
                local saved = flag and flags[flag]
                if saved then -- a saved player who isn't here must not turn into whoever has that place in the list now
                    local applySaved = saved.apply
                    saved.apply = function(val) applySaved(type(val) == "table" and tostring(val.label) or val) end
                end
                local function refresh(leaving)
                    if isTornDown then return end
                    local cur = drop_.get()
                    local updated, keep = buildList(leaving), nil
                    for i, it in ipairs(updated) do if cur and it.name == cur.name then keep = i; break end end
                    drop_.setOptions(updated, keep or 1)
                    -- The chosen player left, so the row now shows someone else: tell the script
                    if cur and not keep then report(drop_.get()) end
                end
                local joined = track(Players.PlayerAdded:Connect(function() refresh() end))
                local left = track(Players.PlayerRemoving:Connect(refresh))
                drop_.button.Destroying:Connect(function() joined:Disconnect(); left:Disconnect() end)
                return drop_
            end

            function groupApi:addStatGrid(items, cols)
                local colCount, list, gap = math.clamp(cols or 2, 1, 3), items or {}, 8
                local names = {}
                for _, spec in ipairs(list) do table.insert(names, tostring(spec.label or spec.id or "")) end
                local wrap = makeBlock(10, table.concat(names, " / "), headerTitle ~= "" and headerTitle or "Stats")
                make("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }, wrap)
                local labels, rowFrame = {}, nil
                local tileW = UDim2.new(1 / colCount, -math.ceil((gap * (colCount - 1)) / colCount), 1, 0)
                for i, spec in ipairs(list) do
                    if (i - 1) % colCount == 0 then
                        rowFrame = make("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, LayoutOrder = math.ceil(i / colCount) }, wrap)
                        make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }, rowFrame)
                    end
                    local tile = make("Frame", { Size = tileW, BackgroundColor3 = THEME.InputBg, BorderSizePixel = 0, LayoutOrder = ((i - 1) % colCount) + 1 }, rowFrame)
                    addCorner(tile, RADIUS.md); addStroke(tile, "BorderSoft", 1); addPad(tile, 7, 11, 7, 11)
                    bindSurface(tile, "BackgroundColor3", "InputBg")
                    make("TextLabel", { Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Text = string.upper(names[i]), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSansBold, TextSize = FONT.caption }, tile)
                    local vLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 16), BackgroundTransparency = 1, Text = tostring(spec.value or "--"), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = spec.color or THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.title }, tile)
                    local id = spec.id or spec.label
                    if id then labels[id] = vLbl end
                end
                local function set(id, val, color)
                    local l = labels[id]; if not l then return end
                    l.Text = tostring(val)
                    if color then l.TextColor3 = color end
                end
                return withRow(wrap, { frame = wrap, set = set, setMany = function(map) for id, val in pairs(map) do set(id, val) end end })
            end

            function groupApi:addLog(lOpts)
                lOpts = lOpts or {}
                groupApi:addButtonRow(lOpts.title or "Activity Log", "Notifications and events, newest first.", {
                    { text = "Copy", callback = function()
                        local lines = {}
                        for i = #hub.logEntries, 1, -1 do
                            local e = hub.logEntries[i]
                            table.insert(lines, hub.logTime(e) .. "  " .. e.text .. (e.count > 1 and ("  (x" .. e.count .. ")") or ""))
                        end
                        local ok = fsClipboard ~= nil and pcall(fsClipboard, table.concat(lines, "\n"))
                        notify(ok and "Log Copied" or "Clipboard Unavailable", ok and (#lines .. " lines.") or "This executor cannot copy text.", ok and "success" or "warning", 2, { log = false })
                    end },
                    { text = "Clear", callback = hub.clearLog },
                })
                local wrap = makeBlock(10)
                local list = make("ScrollingFrame", {
                    Name = "LogList", Size = UDim2.new(1, 0, 0, lOpts.height or 200), BackgroundColor3 = THEME.InputBg, BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    CanvasSize = UDim2.new(), ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.ScrollBar, ScrollBarImageTransparency = 0.45,
                }, wrap)
                addCorner(list, RADIUS.md); addStroke(list, "BorderSoft", 1); addPad(list, 8, 12, 8, 11)
                bindSurface(list, "BackgroundColor3", "InputBg"); bindSurface(list, "ScrollBarImageColor3", "ScrollBar", nil, 0)
                make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, list)
                local emptyLbl = make("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "Nothing has happened yet.", TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSans, TextSize = FONT.body }, list)
                local lines, order = {}, 0 -- entry -> { frame, dot, text, time }
                local function sync() -- only while it can be seen
                    if isTornDown or not (wrap.Visible and page.Visible) then return end
                    local gone = table.clone(lines)
                    for _, e in ipairs(hub.logEntries) do
                        local l = lines[e]
                        gone[e] = nil
                        if not l then
                            order -= 1 -- newest on top
                            l = { frame = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order }, list) }
                            l.dot = make("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(0, 5), BackgroundColor3 = toastColor(e.kind), BorderSizePixel = 0 }, l.frame)
                            addCorner(l.dot, RADIUS.pill)
                            l.text = make("TextLabel", { Size = UDim2.new(1, -96, 0, 0), Position = UDim2.fromOffset(14, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body }, l.frame)
                            l.time = make("TextLabel", { Size = UDim2.fromOffset(78, 16), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = THEME.TextMuted, Font = Enum.Font.BuilderSans, TextSize = FONT.caption }, l.frame)
                            lines[e] = l
                        end
                        l.text.Text = e.text .. (e.count > 1 and ("  (x" .. e.count .. ")") or "")
                        l.time.Text = hub.logTime(e)
                    end
                    for e, l in pairs(gone) do l.frame:Destroy(); lines[e] = nil end
                    emptyLbl.Visible = #hub.logEntries == 0
                end
                table.insert(hub.logViews, sync)
                wrap.Destroying:Connect(function() table.remove(hub.logViews, table.find(hub.logViews, sync)) end)
                wrap:GetPropertyChangedSignal("Visible"):Connect(sync)
                page:GetPropertyChangedSignal("Visible"):Connect(sync)
                onThemeChange(function() for e, l in pairs(lines) do paint(l.dot, { BackgroundColor3 = toastColor(e.kind) }, 0.2) end end, wrap)
                sync()
                return withRow(wrap, { frame = wrap, add = hub.log, clear = hub.clearLog })
            end

            function groupApi:addLabel(text, color)
                text = tostring(text or "")
                return make("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = color or THEME.TextSecondary, Font = Enum.Font.BuilderSansMedium, TextSize = FONT.body }, makeBlock(10, text))
            end

            return groupApi
        end

        function pageApi:addConfigGroup(headerTitle, defaultExpanded)
            local cfgGroup = pageApi:addGroup(headerTitle or "Configs", defaultExpanded)
            local list = UI:listConfigs()
            local nameInput = nil
            local profileDrop = cfgGroup:addDropdown("Saved Profile", "Pick one, then press Load.", list, table.find(list, activeProfile) or 1, function(choice)
                if nameInput then nameInput.set(choice) end
            end)
            nameInput = cfgGroup:addInput("Profile Name", "The buttons below use this name.", "default", activeProfile, nil)
            cfgGroup:addButtonRow("Actions", "Reset puts every setting back to its default.", {
                { text = "Save", style = "success", width = 52, callback = function()
                    local ok, res = UI:saveConfig(nameInput.get())
                    notify(ok and "Config Saved" or "Save Failed", ok and ("Saved profile '" .. res .. "'.") or res, ok and "success" or "danger")
                    if ok then UI:setStatus("Saved: " .. res, "success") end
                end },
                { text = "Load", style = "accent", width = 52, callback = function()
                    local before = UI:snapshotConfig()
                    local ok, res = UI:loadConfig(nameInput.get())
                    notify(ok and "Config Loaded" or "Load Failed", ok and ("Loaded profile '" .. res .. "'.") or res, ok and "info" or "danger", ok and 8 or nil, ok and rowTools.undo(before) or nil)
                    if ok then UI:setStatus("Loaded: " .. res, "success") end
                end },
                { text = "Del", style = "danger", width = 52, onCreated = function(b)
                    makeArmable(b, "Del", "Sure?", function()
                        local ok, res = UI:deleteConfig(nameInput.get())
                        notify(ok and "Config Deleted" or "Delete Failed", ok and ("Deleted profile '" .. res .. "'.") or res, ok and "warning" or "danger")
                    end)
                end },
                { text = "Reset", style = "default", width = 52, callback = function()
                    UI:confirm("Reset Settings?", "This restores all flagged controls back to their default values.", function()
                        local before = UI:snapshotConfig()
                        UI:resetConfig()
                        notify("Config Reset", "Restored all flagged settings to defaults.", "info", 8, rowTools.undo(before))
                        UI:setStatus("Settings reset")
                    end, { confirmText = "Reset", style = "danger" })
                end },
            })
            cfgGroup:addButtonRow("Share", "Copies your settings as text, or loads settings from text.", {
                { text = "Export", style = "default", width = 62, callback = function()
                    local ok, res = UI:exportConfig()
                    if ok then notify("Config Exported", fsClipboard and "JSON copied to clipboard." or "Exported (clipboard unavailable).", fsClipboard and "success" or "info")
                    else notify("Export Failed", res, "danger") end
                end },
                { text = "Import", style = "default", width = 62, callback = function()
                    UI:prompt("Import Config", "Paste JSON config...", function(txt)
                        local before = UI:snapshotConfig()
                        local ok, res = UI:importConfig(txt)
                        notify(ok and "Config Imported" or "Import Failed", res, ok and "success" or "danger", ok and 8 or nil, ok and rowTools.undo(before) or nil)
                    end, { confirmText = "Import", style = "accent", message = "Applies saved settings from a JSON string." })
                end },
            })
            local autoToggle = cfgGroup:addToggle("Auto-Load on Run", "Loads this profile every time the script starts. Press Save after you change something.", autoLoadEnabled, function(on)
                local name = nameInput.get()
                if on and fsWrite and not profileExists(name) then -- nothing saved under this name yet, so start with what is set now
                    local saved, res = UI:saveConfig(name)
                    if saved then notify("Config Saved", "Saved profile '" .. res .. "'. It loads by itself from now on.", "success") end
                end
                local ok, err = UI:setAutoLoad(on, name)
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
            -- The rows are built with the script's own defaults (what Reset and right-click go back to), then set to what is in use now
            local themeDrop = uiGroup:addDropdown("Theme", "Switch dark shades across the entire GUI.", THEME_NAMES, table.find(THEME_NAMES, defaultTheme) or 1, function(name)
                UI:setTheme(name)
                if not rowTools.loading then UI:setStatus("Theme: " .. name) end
                if sOpts.onTheme then safeCall("onTheme", sOpts.onTheme, name) end
            end, "uiTheme")
            local scaleSlider = uiGroup:addSlider("UI Scale", "Applies on release (double-click to type, right-click to reset).", 75, 135, math.floor(defaultScale * 100 + 0.5), nil, {
                step = 5,
                suffix = "%",
                onRelease = function(pct) UI:setScale(pct / 100) end,
            })
            local toggleKeybind = uiGroup:addKeybind("Toggle UI Key", "Click to rebind (Esc / Backspace clears).", UI:getToggleKey(), function(kc)
                UI:setToggleKey(kc)
                if rowTools.loading then return end
                notify("Keybind Updated", kc and ("Toggle key set to " .. keyName(kc)) or "Toggle key cleared (use floating pill to restore).", "info")
            end, nil, "toggleKey", { isToggleKey = true })
            local keyListToggle = nil
            if not isTouchOnly then
                keyListToggle = uiGroup:addToggle("Key List", "Shows your keys over the game, and which toggles are on.", cfg.KeyList, function(on) UI:setKeyList(on) end)
            end
            local function sync()
                if keyListToggle then keyListToggle.set(cfg.KeyList) end
                themeDrop.set(table.find(THEME_NAMES, activeThemeName) or 1)
                scaleSlider.set(uiScale * 100)
                toggleKeybind.set(UI:getToggleKey())
            end
            sync()
            table.insert(settingsSync, sync)
            if sOpts.toastPreview then
                uiGroup:addButtonRow("Toast Preview", "Test glass toast notification styles.", {
                    { text = "Info",  style = "default", callback = function() notify("Info", "Neutral notification.", "info") end },
                    { text = "OK",    style = "success", callback = function() notify("Success", "Everything worked.", "success") end },
                    { text = "Warn",  style = "warning", callback = function() notify("Warning", "Heads up.", "warning") end },
                    { text = "Error", style = "danger",  callback = function() notify("Error", "Something failed.", "danger") end },
                })
            end
            uiGroup:addButtonRow("Window Actions", "Center also resets the size. Unload closes the script.", {
                { text = "Center", style = "default", callback = function() UI:resetWindow() end },
                { text = "Hide",   style = "default", callback = function() UI:setVisible(false) end },
                { text = "Unload", style = "danger",  callback = function() UI:destroy() end },
            })
            local cfgGroup = (sOpts.configs ~= false) and pageApi:addConfigGroup(sOpts.configTitle or "Configs", true) or nil
            local logGroup = nil
            if sOpts.log ~= false then
                logGroup = pageApi:addGroup("Activity", false)
                logGroup:addLog()
            end
            return { interfaceGroup = uiGroup, configGroup = cfgGroup, logGroup = logGroup, themeDropdown = themeDrop, scaleSlider = scaleSlider, toggleKeybind = toggleKeybind }
        end

        return pageApi
    end

    -- Home page: who is playing, live numbers, the Discord invite and what changed
    function UI:addHomeTab(hOpts)
        hOpts = hOpts or {}
        local before = navOrder
        local home = UI:addTab(hOpts.title or "Home", nil, { icon = hOpts.icon, quietIcon = "home" })
        navOrder = before -- it sits above the categories, so the first one needs no extra air
        rowTools.homeTab = tabOf[home]
        rowTools.homeTab.btn.LayoutOrder = -2
        rowTools.paintTopGap()

        local card = home:addGroup("")
        local hello = card:addRow("", nil, 0, 56).row
        local avatar = make("ImageLabel", { Name = "Avatar", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 14, 0.5, -22), BackgroundColor3 = THEME.InputBg, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150" }, hello)
        addCorner(avatar, RADIUS.pill); addStroke(avatar, "BorderSoft", 1); bindSurface(avatar, "BackgroundColor3", "InputBg")
        make("TextLabel", { Size = UDim2.new(1, -86, 0, 20), Position = UDim2.new(0, 72, 0.5, -20), BackgroundTransparency = 1, Text = "Welcome, " .. LocalPlayer.DisplayName, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextPrimary, Font = Enum.Font.BuilderSansBold, TextSize = FONT.modal }, hello)
        local under = make("TextLabel", { Size = UDim2.new(1, -86, 0, 16), Position = UDim2.new(0, 72, 0.5, 2), BackgroundTransparency = 1, Text = "@" .. LocalPlayer.Name, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = THEME.TextSecondary, Font = Enum.Font.BuilderSans, TextSize = FONT.body }, hello)
        attachTooltip(under)
        task.spawn(function() -- asks Roblox for the game's name, which takes a moment
            local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
            if ok and type(info) == "table" and type(info.Name) == "string" and not isTornDown then under.Text ..= "  •  " .. info.Name end
        end)

        local stats = card:addStatGrid({ { id = "fps", label = "FPS" }, { id = "ping", label = "Ping" }, { id = "time", label = "In this server" } }, 3)
        local conn, frames, since = nil, 0, 0
        local function update(fps)
            local okPing, ping = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end) -- the number Roblox shows
            if not okPing then okPing, ping = pcall(function() return LocalPlayer:GetNetworkPing() * 1000 end) end
            local t = math.floor(workspace.DistributedGameTime)
            stats.set("ping", okPing and (math.floor(ping + 0.5) .. " ms") or "--")
            stats.set("time", t >= 3600 and string.format("%dh %02dm", t // 3600, t % 3600 // 60) or string.format("%dm %02ds", t // 60, t % 60))
            if fps then stats.set("fps", fps) end
        end
        local function sync() -- counts frames only while the page can be seen
            local seen = home.frame.Visible and Root.Visible and not isTornDown
            if not seen and conn then conn:Disconnect(); conn = nil end
            if not seen or conn then return end
            frames, since = 0, os.clock()
            update()
            conn = RunService.RenderStepped:Connect(function()
                frames += 1
                local passed = os.clock() - since
                if passed < 1 then return end
                update(math.floor(frames / passed + 0.5))
                frames, since = 0, os.clock()
            end)
        end
        home.frame:GetPropertyChangedSignal("Visible"):Connect(sync)
        Root:GetPropertyChangedSignal("Visible"):Connect(sync)
        table.insert(unloadHooks, function() if conn then conn:Disconnect(); conn = nil end end)
        sync()

        if hOpts.discord then
            local link = tostring(hOpts.discord)
            card:addButton("Discord", string.gsub(link, "^https?://", ""), "Copy Invite", function()
                local ok = fsClipboard ~= nil and pcall(fsClipboard, link)
                notify(ok and "Invite Copied" or "Discord Invite", ok and "Paste it in your browser or in Discord." or link, ok and "success" or "info", ok and 3.5 or 10, { log = false })
            end, "accent")
        end
        local news = type(hOpts.news) == "string" and { hOpts.news } or hOpts.news
        if news and #news > 0 then
            local lines = {}
            for i, text in ipairs(news) do lines[i] = (#news > 1 and "•  " or "") .. tostring(text) end
            home:addGroup(hOpts.newsTitle or "What's New"):addLabel(table.concat(lines, "\n"))
        end
        return home
    end

    -- First start: how to get around, in one toast. It comes back on the next two starts unless "Got it" is clicked.
    if cfg.Tips and fsWrite and cfg.TipsShown < 3 then
        task.delay(1.5, function()
            if isTornDown or not Root.Visible or not rowTools.anyRow then return end
            local tips = {}
            if cfg.ToggleKey and not isTouchOnly then table.insert(tips, keyName(cfg.ToggleKey) .. " hides and shows this window.") end
            if search.box then table.insert(tips, "The box at the top searches every tab.") end
            if cfg.Favorites then table.insert(tips, "The star next to a title pins that row to Favorites.") end
            if cfg.ToggleKeys and rowTools.anyToggle and not isTouchOnly then table.insert(tips, "Right-click a toggle to give it a key.") end
            if #tips == 0 then return end
            cfg.TipsShown += 1
            writeMeta()
            notify("Good to Know", table.concat(tips, "\n"), "info", 20, { log = false, actionText = "Got it", onAction = function() cfg.TipsShown = 3; writeMeta() end })
        end)
    end

    -- Teardown (Close button, UI:destroy(), starting the same hub again, or the ScreenGui being removed)
    teardownAll = function(alreadyDestroying)
        if isTornDown then return end
        hub.saveLog()
        flushAutoSave() -- keeps a change made in the last moment before closing
        isTornDown = true
        for stop in pairs(table.clone(liveDrags)) do stop(false) end
        if capture then capture.finish(false) end
        closePopups(); closeModal()
        releaseKeys()
        for _, fn in ipairs(unloadHooks) do safeCall("onUnload", fn) end
        for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
        if hubs[cfg.GuiName] == hub then hubs[cfg.GuiName] = nil end
        if alreadyDestroying ~= true then ScreenGui:Destroy() end
        pcall(hubTools.stackToasts)
    end

    return UI
end

CoolGUI.Icons = {} -- the names UI:addTab() accepts
for name in pairs(ICONS) do table.insert(CoolGUI.Icons, name) end
table.sort(CoolGUI.Icons)

return CoolGUI
