-- Cool GUI Add-on: Anti-AFK (optional, separate from library.lua)
-- Usage:
--   local AntiAFK = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/addons/anti_afk.lua"))()
--   AntiAFK.enable(UI) -- auto-disconnects when UI unloads

local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")

local AntiAFK = {}

function AntiAFK.enable(UI)
    local plr = Players.LocalPlayer
    if not plr then return nil end
    local conn = plr.Idled:Connect(function()
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end)
    if UI and type(UI.track) == "function" then
        UI:track(conn)
    end
    return conn
end

return AntiAFK
