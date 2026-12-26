-- Just enough of Roblox to run library.lua in the plain Luau command line: no layout, no drawing, a fake clock.
-- tests/run.sh joins this file, library.lua, example.lua and tests/smoke.lua into one script.

local problems = {} -- everything that went wrong: script errors and warn() calls
local clock, queue = 0, {}

-- Values
local function valueType(name, methods)
    local mt = { typeName = name }
    mt.__index = methods or {}
    return mt
end
local V2 = valueType("Vector2")
local function v2(x, y) return setmetatable({ X = x or 0, Y = y or 0, Magnitude = math.sqrt((x or 0) ^ 2 + (y or 0) ^ 2) }, V2) end
function V2.__add(a, b) return v2(a.X + b.X, a.Y + b.Y) end
function V2.__sub(a, b) return v2(a.X - b.X, a.Y - b.Y) end
function V2.__mul(a, n) return v2(a.X * n, a.Y * n) end
function V2.__div(a, n) return v2(a.X / n, a.Y / n) end
function V2.__eq(a, b) return a.X == b.X and a.Y == b.Y end
Vector2 = { new = v2, zero = v2(0, 0) }

local UD = valueType("UDim")
UDim = { new = function(s, o) return setmetatable({ Scale = s or 0, Offset = o or 0 }, UD) end }
local UD2 = valueType("UDim2")
function UD2.__eq(a, b) return a.X.Scale == b.X.Scale and a.X.Offset == b.X.Offset and a.Y.Scale == b.Y.Scale and a.Y.Offset == b.Y.Offset end
UDim2 = { new = function(xs, xo, ys, yo) return setmetatable({ X = UDim.new(xs, xo), Y = UDim.new(ys, yo) }, UD2) end }
function UDim2.fromScale(x, y) return UDim2.new(x, 0, y, 0) end
function UDim2.fromOffset(x, y) return UDim2.new(0, x, 0, y) end

local C3 = valueType("Color3", {})
Color3 = { new = function(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, C3) end }
function Color3.fromRGB(r, g, b) return Color3.new(r / 255, g / 255, b / 255) end
function Color3.fromHSV(h, s, v)
    local function part(n) local k = (n + h * 6) % 6; return v - v * s * math.clamp(math.min(k, 4 - k), 0, 1) end
    return Color3.new(part(5), part(3), part(1))
end
function C3.__eq(a, b) return a.R == b.R and a.G == b.G and a.B == b.B end
function C3.__index:Lerp(o, t) return Color3.new(self.R + (o.R - self.R) * t, self.G + (o.G - self.G) * t, self.B + (o.B - self.B) * t) end
function C3.__index:ToHex() return string.format("%02x%02x%02x", math.round(self.R * 255), math.round(self.G * 255), math.round(self.B * 255)) end
function C3.__index:ToHSV()
    local hi, lo = math.max(self.R, self.G, self.B), math.min(self.R, self.G, self.B)
    local d, h = hi - lo, 0
    if d > 0 then h = (hi == self.R and ((self.G - self.B) / d) % 6 or hi == self.G and (self.B - self.R) / d + 2 or (self.R - self.G) / d + 4) / 6 end
    return h, hi > 0 and d / hi or 0, hi
end
local plain = function(...) return { ... } end
TweenInfo, NumberSequence, NumberSequenceKeypoint = { new = plain }, { new = plain }, { new = plain }
ColorSequence, ColorSequenceKeypoint = { new = plain }, { new = plain }
Enum = setmetatable({}, { __index = function(enums, group) -- Enum.Anything.Name, each one unique
    local items = setmetatable({}, { __index = function(t, name)
        if name == "MouseForwardButton" then error(name .. " is not a valid member of KeyCode") end -- Roblox has no such key
        local char = group == "KeyCode" and (name == "Slash" and "/" or #name == 1 and string.lower(name)) or nil
        local item = { Name = name, Value = char and string.byte(char) or 0 } -- the keys you type with have their character's code
        rawset(t, name, item)
        return item
    end })
    rawset(enums, group, items)
    return items
end })

-- Threads on a fake clock: advance(seconds) runs whatever is due
local function resume(co, ...)
    local ok, err = coroutine.resume(co, ...)
    if not ok then table.insert(problems, "error: " .. tostring(err) .. "\n" .. debug.traceback(co)) end
end
task = {}
function task.spawn(fn, ...) local co = type(fn) == "thread" and fn or coroutine.create(fn); resume(co, ...); return co end
function task.delay(sec, fn, ...) table.insert(queue, { at = clock + (sec or 0), fn = fn, args = { ... } }) end
function task.defer(fn, ...) task.delay(0, fn, ...) end
function task.wait(sec) task.delay(math.max(sec or 0, 1 / 60), coroutine.running()); return coroutine.yield() end
local realOs = os
os = setmetatable({ clock = function() return clock end }, { __index = realOs })
tick = os.clock
warn = function(...) table.insert(problems, "warn: " .. table.concat({ ... }, " ")) end

-- Events
local listeners = {} -- connections per event name, so the tests can see that nothing is left behind
local function newSignal(name)
    local conns, waiting, signal = {}, {}, {}
    function signal:Connect(fn)
        local conn = { fn = fn, Connected = true }
        function conn:Disconnect()
            if not conn.Connected then return end
            conn.Connected = false
            listeners[name] -= 1
            table.remove(conns, table.find(conns, conn))
        end
        listeners[name] = (listeners[name] or 0) + 1
        table.insert(conns, conn)
        return conn
    end
    function signal:Wait() table.insert(waiting, coroutine.running()); return coroutine.yield() end
    function signal:Fire(...)
        for _, conn in ipairs(table.clone(conns)) do if conn.Connected then task.spawn(conn.fn, ...) end end
        local threads = waiting
        waiting = {}
        for _, co in ipairs(threads) do resume(co, ...) end
    end
    function signal:clear() for _, conn in ipairs(table.clone(conns)) do conn:Disconnect() end end
    return signal
end

-- Instances. A misspelled property is an error here, just like in Roblox.
local EVENTS, PROPS = {}, {}
for name in string.gmatch([[Activated MouseEnter MouseLeave MouseButton1Down MouseButton1Up InputBegan InputEnded InputChanged
    Focused FocusLost Destroying RenderStepped WindowFocused WindowFocusReleased PlayerAdded PlayerRemoving Idled Loaded]], "%S+") do EVENTS[name] = true end
for name in string.gmatch([[Name Parent ClassName Size Position AnchorPoint AutomaticSize BackgroundColor3 BackgroundTransparency
    BorderSizePixel Visible Active ZIndex LayoutOrder Rotation ClipsDescendants AbsoluteSize AbsolutePosition Text TextColor3 TextSize Font
    TextWrapped TextTruncate TextXAlignment TextYAlignment TextTransparency TextFits TextBounds AutoButtonColor PlaceholderText PlaceholderColor3
    ClearTextOnFocus CanvasPosition CanvasSize AutomaticCanvasSize ScrollBarThickness ScrollBarImageColor3 ScrollBarImageTransparency
    CornerRadius Color Thickness Transparency ApplyStrokeMode PaddingTop PaddingRight PaddingBottom PaddingLeft Padding FillDirection
    HorizontalAlignment VerticalAlignment SortOrder MaxSize MinSize Scale ResetOnSpawn ZIndexBehavior DisplayOrder TouchEnabled MouseEnabled
    DisplayName LocalPlayer PlaceId JobId UserId DistributedGameTime Image ImageColor3 CurrentCamera ViewportSize]], "%S+") do PROPS[name] = true end
local GUI = { Frame = true, TextLabel = true, TextButton = true, TextBox = true, ScrollingFrame = true, ImageLabel = true }
local DEFAULTS = {
    Visible = true, Text = "", TextFits = true, TextBounds = v2(40, 14), TextColor3 = Color3.new(), PlaceholderColor3 = Color3.new(), BackgroundColor3 = Color3.new(),
    Color = Color3.new(), Transparency = 0, BackgroundTransparency = 0, Scale = 1, Rotation = 0, DisplayOrder = 0, CanvasPosition = v2(0, 0),
    Position = UDim2.new(), Size = UDim2.new(), AbsolutePosition = v2(0, 0), AbsoluteSize = v2(100, 20),
}

local Methods, focusedBox = {}, nil
local InstanceMeta = { typeName = "Instance" }
local function state(inst) return rawget(inst, "_state") end
function InstanceMeta.__index(inst, key)
    if Methods[key] then return Methods[key] end
    local s = state(inst)
    if EVENTS[key] then
        s.signals[key] = s.signals[key] or newSignal(s.props.ClassName .. "." .. key)
        return s.signals[key]
    end
    if not PROPS[key] then error(tostring(key) .. " is not a valid member of " .. s.props.ClassName, 2) end
    local v = s.props[key]
    if v == nil then return DEFAULTS[key] end
    return v
end
function InstanceMeta.__newindex(inst, key, v)
    local s = state(inst)
    if not PROPS[key] then error(tostring(key) .. " is not a valid member of " .. s.props.ClassName, 2) end
    if inst[key] == v then return end
    if key == "Parent" then
        if s.dead then error("The Parent property is locked", 2) end
        if s.props.Parent then local kids = state(s.props.Parent).children; table.remove(kids, table.find(kids, inst)) end
        if v then table.insert(state(v).children, inst) end
    end
    s.props[key] = v
    if s.signals["$" .. key] then s.signals["$" .. key]:Fire() end
end
Instance = { new = function(class)
    local props = { ClassName = class, Name = class, AbsoluteSize = class == "ScreenGui" and v2(1280, 720) or nil }
    return setmetatable({ _state = { props = props, children = {}, signals = {} } }, InstanceMeta)
end }
function Methods:IsA(class) return self.ClassName == class or (class == "GuiObject" and GUI[self.ClassName] == true) end
function Methods:GetChildren() return table.clone(state(self).children) end
function Methods:GetDescendants()
    local out = {}
    local function walk(inst) for _, c in ipairs(state(inst).children) do table.insert(out, c); walk(c) end end
    walk(self)
    return out
end
function Methods:FindFirstChild(name) for _, c in ipairs(state(self).children) do if c.Name == name then return c end end return nil end
function Methods:FindFirstChildOfClass(class) for _, c in ipairs(state(self).children) do if c.ClassName == class then return c end end return nil end
function Methods:IsDescendantOf(other) local p = self.Parent; while p do if p == other then return true end; p = p.Parent end return false end
function Methods:GetPropertyChangedSignal(key)
    local s = state(self)
    s.signals["$" .. key] = s.signals["$" .. key] or newSignal("Changed")
    return s.signals["$" .. key]
end
function Methods:Destroy()
    local s = state(self)
    if s.dead then return end
    if s.signals.Destroying then s.signals.Destroying:Fire() end
    for _, c in ipairs(self:GetChildren()) do c:Destroy() end
    self.Parent = nil
    s.dead = true
    for _, signal in pairs(s.signals) do signal:clear() end
end
function Methods:CaptureFocus() if focusedBox then focusedBox:ReleaseFocus() end; focusedBox = self; self.Focused:Fire() end
function Methods:ReleaseFocus(enter) if focusedBox == self then focusedBox = nil; self.FocusLost:Fire(enter == true) end end
function Methods:IsFocused() return focusedBox == self end

-- Services
local services, held, mouse = {}, {}, v2(0, 0)
function Methods:GetService(name) services[name] = services[name] or Instance.new(name); return services[name] end
function Methods:GetNetworkPing() return 0.05 end
function Methods:GetProductInfo() return { Name = "Test Game" } end
function Methods:IsLoaded() return true end
function Methods:HttpGet() return "" end
function Methods:GetPlayers() return self:GetChildren() end
function Methods:GetMouseLocation() return mouse end
function Methods:GetGuiInset() return v2(0, 0), v2(0, 0) end
function Methods:GetFocusedTextBox() return focusedBox end
function Methods:GetStringForKeyCode(key) return key.Name == "Slash" and "-" or #key.Name == 1 and key.Name or "" end -- a Danish keyboard
function Methods:IsKeyDown(key) return held[key] == true end
function Methods:IsMouseButtonPressed(button) return held[button] == true end
function Methods:Create(inst, _, props) -- tweens finish at once
    return { Play = function() for k, v in pairs(props) do inst[k] = v end end, Cancel = function() end }
end
local jsonStore = {}
local function copyPlain(v)
    if type(v) ~= "table" then
        assert(type(v) == "string" or type(v) == "number" or type(v) == "boolean", "can't save a " .. typeof(v))
        return v
    end
    assert(getmetatable(v) == nil, "can't save a " .. typeof(v))
    local out = {}
    for k, x in pairs(v) do out[k] = copyPlain(x) end
    return out
end
function Methods:JSONEncode(v) table.insert(jsonStore, copyPlain(v)); return "json#" .. #jsonStore end
function Methods:JSONDecode(s) return copyPlain(jsonStore[tonumber(string.match(s, "^json#(%d+)$"))]) end

game = Instance.new("DataModel")
game.PlaceId, game.JobId = 1, "test-server"
workspace = Instance.new("Workspace")
workspace.DistributedGameTime = 3905
local UserInput, Players = game:GetService("UserInputService"), game:GetService("Players")
UserInput.TouchEnabled, UserInput.MouseEnabled = false, true
local function addPlayer(name)
    local p = Instance.new("Player")
    p.Name, p.DisplayName, p.UserId, p.Parent = name, name, 1, Players
    return p
end
Players.LocalPlayer = addPlayer("Tester")
Instance.new("PlayerGui").Parent = Players.LocalPlayer

-- Executor functions
local files, copied, sharedEnv = {}, nil, {}
getgenv = function() return sharedEnv end
local sideHeld = {} -- the side mouse buttons, by their Windows key number
sharedEnv.iskeydown = function(code) return sideHeld[code] == true end
writefile = function(path, text) files[path] = text end
readfile = function(path) return files[path] end
isfile = function(path) return files[path] ~= nil end
delfile = function(path) files[path] = nil end
isfolder = function() return true end
makefolder = function() end
listfiles = function(dir)
    local out = {}
    for path in pairs(files) do if string.sub(path, 1, #dir + 1) == dir .. "/" then table.insert(out, path) end end
    return out
end
setclipboard = function(text) copied = text end

local luauTypeof = typeof
typeof = function(v)
    local mt = type(v) == "table" and getmetatable(v) or nil
    return type(mt) == "table" and mt.typeName or luauTypeof(v)
end

-- What the tests use to act like a user
local function advance(seconds)
    local stopAt = clock + seconds
    while clock < stopAt do
        clock += 1 / 60
        game:GetService("RunService").RenderStepped:Fire(1 / 60)
        local due, later = {}, {}
        for _, job in ipairs(queue) do table.insert(job.at <= clock and due or later, job) end
        queue = later
        for _, job in ipairs(due) do task.spawn(job.fn, table.unpack(job.args)) end
    end
end
local chat = Instance.new("TextBox") -- the game's chat: "/" is its key, and it takes the focus a frame later
local function press(name)
    local input = { UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode[name], Position = mouse }
    local typing = focusedBox ~= nil
    local toChat = name == "Slash" and not typing
    if focusedBox and (name == "Return" or name == "Escape") then focusedBox:ReleaseFocus(name == "Return") end
    UserInput.InputBegan:Fire(input, typing or toChat)
    if toChat then task.defer(function() chat:CaptureFocus() end) end
    UserInput.InputEnded:Fire(input, typing or toChat)
    advance(0.05)
end
local function dragFrom(obj, dx, dy)
    local button = Enum.UserInputType.MouseButton1
    held[button] = true
    obj.InputBegan:Fire({ UserInputType = button, KeyCode = Enum.KeyCode.Unknown, Position = mouse })
    advance(0.05)
    mouse += v2(dx, dy)
    advance(0.05)
    held[button] = nil
    advance(0.05)
end
