-- Cool GUI Add-on: Discord Webhook (optional, separate from library.lua)
-- Usage:
--   local Webhook = loadstring(game:HttpGet("https://raw.githubusercontent.com/Qryptic0/cool-gui/main/addons/webhook.lua"))()
--   local wh = Webhook.new("https://discord.com/api/webhooks/...", { minInterval = 5 })
--   local ok, msgId = wh:send("Status", "Running cleanly.", { { name = "FPS", value = "60", inline = true } })

local HttpService = game:GetService("HttpService")

local Webhook = {
    Colors = {
        info    = 0x3A82F6,
        success = 0x30CD66,
        warning = 0xE0922E,
        danger  = 0xD84856,
    },
}

local function getRequestFn()
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if type(request) == "function" then return request end
    if type(http_request) == "function" then return http_request end
    if type(env.request) == "function" then return env.request end
    if type(env.http_request) == "function" then return env.http_request end
    if type(env.syn) == "table" and type(env.syn.request) == "function" then return env.syn.request end
    if type(env.http) == "table" and type(env.http.request) == "function" then return env.http.request end
    return nil
end

function Webhook.new(webhookUrl, opts)
    opts = opts or {}
    local url = tostring(webhookUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local minInterval = math.max(1, tonumber(opts.minInterval) or 5)
    local lastSent, blockedUntil = 0, 0
    local api = {}

    local function buildBody(title, description, fields, eOpts)
        eOpts = eOpts or {}
        local embed = {
            title = tostring(title or "Update"),
            description = description and tostring(description) or nil,
            color = eOpts.color or Webhook.Colors[eOpts.kind or "info"] or Webhook.Colors.info,
            fields = (type(fields) == "table" and #fields > 0) and fields or nil,
            footer = eOpts.footer and { text = tostring(eOpts.footer) } or nil,
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        }
        return HttpService:JSONEncode({
            username = opts.username or eOpts.username,
            content = eOpts.content,
            embeds = { embed },
        })
    end

    local function decode(raw)
        if type(raw) ~= "string" or raw == "" then return {} end
        local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
        return ok and type(data) == "table" and data or {}
    end

    local function sendRaw(method, targetUrl, body)
        local req = getRequestFn()
        if not req then return false, "Executor does not support HTTP requests." end
        if url == "" then return false, "Webhook URL is empty." end
        if tick() < blockedUntil then return false, "Rate limited." end
        local ok, res = pcall(req, {
            Url = targetUrl,
            Method = method,
            Headers = { ["Content-Type"] = "application/json" },
            Body = body,
        })
        if not ok or type(res) ~= "table" then return false, tostring(res) end
        local code = tonumber(res.StatusCode or res.Status) or 0
        local data = decode(res.Body)
        if code == 429 then -- Discord says how long to wait before trying again
            blockedUntil = tick() + math.clamp(tonumber(data.retry_after) or minInterval, 1, 60)
            return false, "Rate limited."
        end
        if code < 200 or code >= 300 then return false, "HTTP " .. tostring(code) end
        return true, data.id and tostring(data.id) or nil
    end

    function api:send(title, description, fields, eOpts)
        local now = tick()
        if (now - lastSent) < minInterval then return false, "Rate limited." end
        if not getRequestFn() then return false, "Executor does not support HTTP requests." end
        if url == "" then return false, "Webhook URL is empty." end
        local target = (eOpts and eOpts.waitForId) and (url .. (url:find("?", 1, true) and "&" or "?") .. "wait=true") or url
        local ok, res = sendRaw("POST", target, buildBody(title, description, fields, eOpts))
        if ok then lastSent = now end
        return ok, res
    end

    function api:edit(messageId, title, description, fields, eOpts)
        if not messageId or messageId == "" then return false, "Missing messageId." end
        local base, query = url:match("^([^?]*)(.*)$") -- keeps ?thread_id=..., which Discord needs to find the message
        return sendRaw("PATCH", base .. "/messages/" .. tostring(messageId) .. query, buildBody(title, description, fields, eOpts))
    end

    function api:setUrl(newUrl)
        url = tostring(newUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")
    end

    return api
end

return Webhook
