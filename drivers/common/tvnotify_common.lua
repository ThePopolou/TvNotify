--------------------------------------------------------------------------------
-- tvnotify_common.lua  -  shared Lua 5.1 code for both TvNotify drivers
-- Packed into each .c4z and loaded with require("tvnotify_common") (DriverWorks Fundamentals:
-- several .lua files per .c4z, named relative to the c4z root without ".lua").
--
-- Copyright (C) 2026 popolou  -  https://github.com/ThePopolou/TvNotify
-- This program is free software: you can redistribute it and/or modify it under the terms of the
-- GNU General Public License as published by the Free Software Foundation, version 3 of the License
-- or (at your option) any later version. It is distributed WITHOUT ANY WARRANTY; without even the
-- implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public
-- License for more details: https://www.gnu.org/licenses/gpl-3.0.html
-- Shared-module approach and badge reliability ideas contributed by ghctim (github.com/ghctim).
--------------------------------------------------------------------------------
local M = {}

M.UPDATE_URL    = "https://api.github.com/repos/ThePopolou/TvNotify/releases/latest"
M.UPDATE_DAY_MS = 24 * 60 * 60 * 1000
M.MAX_TIMER_SEC = 20 * 24 * 3600          -- long timers are waited out in steps of 20 days

function M.trim(s)
    if s == nil then return "" end
    return (tostring(s):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- trimmed string, or nil when empty
function M.nz(v)
    local s = M.trim(v)
    if s == "" then return nil end
    return s
end

-- "Send Preset" -> "SEND_PRESET"
function M.normalize(cmd)
    return (tostring(cmd or ""):upper():gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", ""))
end

function M.versionParts(v)
    v = tostring(v or ""):gsub("^%s*[vV]", ""):gsub("[-+].*$", "")
    local t = {}
    for n in v:gmatch("%d+") do t[#t + 1] = tonumber(n) end
    return t
end

-- true when release tag a is newer than version b, compared number by number (0.10.0 > 0.9.0)
function M.isNewer(a, b)
    local x, y = M.versionParts(a), M.versionParts(b)
    if #x == 0 then return false end
    for i = 1, math.max(#x, #y) do
        local p, q = x[i] or 0, y[i] or 0
        if p ~= q then return p > q end
    end
    return false
end

-- when a badge with this Expiration will go (epoch), or nil for no / unknown expiry.
-- TvOverlay takes an epoch, a duration such as 1y2w3d4h5m6s, or plain seconds.
function M.expiresAt(v)
    v = tostring(v or ""):lower():gsub("%s", "")
    if v == "" then return nil end
    local n = tonumber(v)
    if n then
        if n <= 0 then return nil end
        return (n > 1000000000) and math.floor(n) or (os.time() + math.floor(n))
    end
    local secs = 0
    local UNIT = { y = 31536000, w = 604800, d = 86400, h = 3600, m = 60, s = 1 }
    for num, u in v:gmatch("(%d+)([ywdhms])") do secs = secs + tonumber(num) * UNIT[u] end
    local rest = v:gsub("%d+[ywdhms]", "")
    if secs <= 0 or rest ~= "" then return nil end
    return os.time() + secs
end

-- conditional comparison: C4:EvaluateExpression when it answers, otherwise our own
function M.compare(logic, actual, value)
    local ok, r = pcall(function() return C4:EvaluateExpression(logic, actual, value) end)
    if ok and type(r) == "boolean" then return r end
    local a, v = tonumber(actual), tonumber(value)
    if a == nil or v == nil then a, v = tostring(actual), tostring(value) end
    logic = tostring(logic or "EQUAL"):upper()
    if logic == "EQUAL" then return a == v end
    if logic == "NOT_EQUAL" then return a ~= v end
    if logic == "LESS_THAN" then return a < v end
    if logic == "LESS_THAN_OR_EQUAL" then return a <= v end
    if logic == "GREATER_THAN" then return a > v end
    if logic == "GREATER_THAN_OR_EQUAL" then return a >= v end
    return false
end

-- LIST / STRING conditionals ask a yes/no question: EQUAL = yes, NOT_EQUAL = no
function M.listAnswer(logic, yes)
    if tostring(logic or "EQUAL"):upper() == "NOT_EQUAL" then return not yes end
    return yes
end

-- GitHub latest-release check. opts: version, dbg(msg), onChange(tag)
function M.createUpdateChecker(opts)
    local version  = opts.version
    local dbg      = opts.dbg or function() end
    local onChange = opts.onChange or function() end
    local state    = { latest = nil, xfer = nil, timer = nil, first = nil }
    local c        = { state = state }

    -- the newer release tag, or nil when up to date / nothing known yet
    function c.available()
        if state.latest and M.isNewer(state.latest, version) then return state.latest end
        return nil
    end

    -- record a release tag (from GitHub or from the Controller); true when it changed
    function c.setLatest(tag)
        tag = tostring(tag or ""):match("^%s*(.-)%s*$")
        if tag == "" or not tag:match("%d") or tag == state.latest then return false end
        state.latest = tag
        pcall(function() C4:PersistSetValue("LatestRelease", tag) end)
        onChange(tag)
        return true
    end

    function c.restore()
        local ok, v = pcall(function() return C4:PersistGetValue("LatestRelease") end)
        if ok and type(v) == "string" and v ~= "" then state.latest = v end
    end

    -- one GET to GitHub; done(tag or nil) when it finishes. Failures are only logged.
    function c.check(done)
        if state.xfer then return end
        local x = C4:url()
        state.xfer = x                               -- keep a reference until it finishes
        x:SetOption("fail_on_error", false)
        x:SetOption("timeout", 20)
        x:SetOption("connect_timeout", 10)
        x:OnDone(function(_, responses, errCode, errMsg)
            state.xfer = nil
            local r = (type(responses) == "table") and responses[#responses] or nil
            local code = r and tonumber(r.code) or 0
            local tag = nil
            if code == 200 then tag = tostring(r.body or ""):match('"tag_name"%s*:%s*"([^"]+)"') end
            if tag then
                dbg("Update check: latest release " .. tag .. (M.isNewer(tag, version) and " - update available" or " - up to date"))
                c.setLatest(tag)
            else
                dbg("Update check failed (HTTP " .. tostring(code) .. ", " .. tostring(errMsg or errCode) .. ") - will try again tomorrow")
            end
            if done then done(tag) end
        end)
        x:Get(M.UPDATE_URL, { ["User-Agent"] = "TvNotify/" .. version, ["Accept"] = "application/vnd.github+json" })
    end

    function c.cancel()
        if state.first then state.first:Cancel(); state.first = nil end
        if state.timer then state.timer:Cancel(); state.timer = nil end
    end

    return c
end

--------------------------------------------------------------------------------
-- {VAR:device:variable} - the current value of any Control4 variable (v0.1.3)
-- device = the name shown in Composer, or the device ID; variable = the name in Composer's Variables list
-- (any capitals). Not found -> the token is left as typed and the reason goes to dbg.
--------------------------------------------------------------------------------
local Devices = { at = nil, byName = {}, missAt = 0 }

local function xmlUnescape(s)
    return (tostring(s or ""):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&quot;", '"'):gsub("&apos;", "'"):gsub("&amp;", "&"))
end

-- name (lower case) -> list of item ids; read with GetProjectItems, kept 10 minutes
local function deviceIds(name, force)
    local now = os.time()
    if force or not Devices.at or now - Devices.at > 600 then
        local ok, xml = pcall(function() return C4:GetProjectItems("DEVICES", "PROXIES", "LIMIT_DEVICE_DATA", "NO_ROOT_TAGS") end)
        if ok and type(xml) == "string" then
            local map = {}
            for id, nm in xml:gmatch("<item>%s*<id>(%d+)</id>%s*<name>([^<]*)</name>") do
                local k = M.trim(xmlUnescape(nm)):lower()
                map[k] = map[k] or {}
                table.insert(map[k], tonumber(id))
            end
            Devices.byName, Devices.at = map, now
        end
    end
    return Devices.byName[M.trim(name):lower()]
end

local function variableOf(id, var)
    local ok, vars = pcall(function() return C4:GetDeviceVariables(id) end)
    if not ok or type(vars) ~= "table" then return nil end
    var = M.trim(var):lower()
    for _, v in pairs(vars) do
        if type(v) == "table" and tostring(v.name or ""):lower() == var then return tostring(v.value or "") end
    end
    return nil
end

-- the value, or nil and the reason
function M.varValue(device, var)
    local id = tonumber(M.trim(device))
    if id then
        local v = variableOf(id, var)
        if v == nil then return nil, "device " .. id .. " has no variable '" .. M.trim(var) .. "'" end
        return v
    end
    local ids = deviceIds(device)
    if not ids and os.time() - Devices.missAt > 60 then            -- a new device: re-read the list (at most once a minute)
        Devices.missAt = os.time()
        ids = deviceIds(device, true)
    end
    if not ids then return nil, "no device called '" .. M.trim(device) .. "'" end
    for _, i in ipairs(ids) do                                        -- driver and proxy often share a name: first with the variable
        local v = variableOf(i, var)
        if v ~= nil then return v end
    end
    return nil, "'" .. M.trim(device) .. "' has no variable '" .. M.trim(var) .. "'"
end

function M.fillVars(s, dbg)
    if s == nil or not tostring(s):find("{VAR:", 1, true) then return s end
    return (tostring(s):gsub("{VAR:(.-):([^:}]+)}", function(device, var)
        local v, why = M.varValue(device, var)
        if v == nil then
            if dbg then dbg("{VAR:" .. device .. ":" .. var .. "} left as typed: " .. tostring(why)) end
            return nil
        end
        return v
    end))
end

return M
