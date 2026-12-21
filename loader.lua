local base = getgenv().__TocRepoBase or "https://raw.githubusercontent.com/Top76/toc-auto-quest/main/"
local cacheBust = "?v=" .. tostring(os.time())

local function fetchUrl(url)
    local ok, res = pcall(function() return game:HttpGet(url, true) end)
    if ok and type(res) == "string" and #res > 100 then return true, res end
    local req = request or http_request or (http and http.request) or (syn and syn.request)
    if type(req) == "function" then
        local okR, r = pcall(req, { Url = url, Method = "GET" })
        if okR and type(r) == "table" and type(r.Body) == "string" and #r.Body > 100 then
            return true, r.Body
        end
        return false, tostring(r)
    end
    if type(HttpGet) == "function" then
        local okG, g = pcall(HttpGet, url)
        if okG and type(g) == "string" and #g > 100 then return true, g end
    end
    return false, tostring(res)
end

local parts = {
    "toc_auto_quest.lua",
    "toc_part2.lua",
    "toc_part3.lua",
    "toc_part4.lua",
    "toc_part5.lua",
    "toc_part6.lua",
    "toc_part7.lua",
    "toc_part8.lua",
    "toc_part9.lua",
    "toc_part10.lua",
    "toc_part11.lua",
    "toc_part12.lua",
    "toc_part13.lua",
    "toc_part14.lua",
    "toc_part15.lua",
    "toc_part16.lua",
}

local result
for _, file in ipairs(parts) do
    local url = base .. file .. cacheBust
    local okGet, src = fetchUrl(url)
    assert(okGet and type(src) == "string" and #src > 100 and not src:match("^%s*404"),
        "[TocLoader] Failed to fetch " .. file .. ": " .. tostring(src))

    local fn, compileErr = loadstring(src, "=" .. file)
    assert(fn, "[TocLoader] Compile error in " .. file .. ": " .. tostring(compileErr))
    result = fn()
end

return result
