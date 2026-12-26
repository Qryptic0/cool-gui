-- Cool GUI Add-on: Server Hop & Rejoin (optional, separate from library.lua)
-- Usage:
--   local ServerHop = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/addons/serverhop.lua"))()
--   local ok, err = ServerHop.hop({ maxPlayers = 4, sort = "smallest" })
--   ServerHop.rejoin()

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local ServerHop = {}

local env = (type(getgenv) == "function" and getgenv()) or _G
local tried = env._CoolGUI_HopTried -- servers this game session already tried, so pressing hop again after a full one picks another
if type(tried) ~= "table" then tried = {}; env._CoolGUI_HopTried = tried end

local function getQueueFn()
    if type(queue_on_teleport) == "function" then return queue_on_teleport end
    if type(env.queue_on_teleport) == "function" then return env.queue_on_teleport end
    if type(env.queueonteleport) == "function" then return env.queueonteleport end
    if type(env.syn) == "table" and type(env.syn.queue_on_teleport) == "function" then return env.syn.queue_on_teleport end
    return nil
end

local function queueAutoExec(url)
    if not url or url == "" then return end
    local q = getQueueFn()
    if q then
        -- true: without it, Roblox hands out the first copy it downloaded until it is closed
        pcall(q, 'loadstring(game:HttpGet("' .. tostring(url):gsub('"', '\\"') .. '", true))()')
    end
end

function ServerHop.rejoin(opts)
    opts = opts or {}
    queueAutoExec(opts.autoExecUrl)
    local ok, err = pcall(function()
        if game.JobId and game.JobId ~= "" then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        else
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end
    end)
    return ok, err
end

function ServerHop.hop(opts)
    opts = opts or {}
    local maxPlayers = tonumber(opts.maxPlayers) or math.huge
    local sortMode = opts.sort or "smallest" -- "smallest" | "random"
    local excludeCurrent = (opts.excludeCurrent ~= false)
    local placeId = tonumber(opts.placeId) or game.PlaceId
    local apiUrl = "https://games.roblox.com/v1/games/" .. tostring(placeId) .. "/servers/Public?sortOrder=Asc&limit=100"

    local okGet, raw = pcall(function() return game:HttpGet(apiUrl, true) end) -- true: the list as it is now, not the first one of this session
    if not okGet or type(raw) ~= "string" then return false, "Roblox did not send the server list. Wait a moment and try again." end
    local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okDec or type(data) ~= "table" or type(data.data) ~= "table" then return false, "Roblox sent an unreadable server list. Wait a moment and try again." end

    local candidates, again = {}, {}
    for _, srv in ipairs(data.data) do
        local playing = tonumber(srv.playing) or 0
        local maxP = tonumber(srv.maxPlayers) or 0
        local id = srv.id
        if id and playing < maxP and playing <= maxPlayers and not (excludeCurrent and id == game.JobId) then
            table.insert(tried[id] and again or candidates, { id = id, playing = playing })
        end
    end
    if #candidates == 0 then candidates = again end
    if #candidates == 0 then return false, "No matching servers found." end

    local chosen = nil
    if sortMode == "random" then
        chosen = candidates[math.random(1, #candidates)]
    else
        table.sort(candidates, function(a, b) return a.playing < b.playing end)
        chosen = candidates[1]
    end

    tried[chosen.id] = true
    queueAutoExec(opts.autoExecUrl)
    local okTp, errTp = pcall(function()
        TeleportService:TeleportToPlaceInstance(placeId, chosen.id, LocalPlayer)
    end)
    return okTp, okTp and chosen.id or tostring(errTp)
end

return ServerHop
