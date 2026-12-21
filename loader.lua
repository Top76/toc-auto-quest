local base = getgenv().__TocRepoBase or "https://raw.githubusercontent.com/Top76/toc-auto-quest/main/"
local cacheBust = "?v=" .. tostring(os.time())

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
    local okGet, src = pcall(function()
        return game:HttpGet(url, true)
    end)
    assert(okGet and type(src) == "string" and #src > 100 and not src:match("^%s*404"),
        "[TocLoader] Failed to fetch " .. file .. ": " .. tostring(src))

    local fn, compileErr = loadstring(src, "=" .. file)
    assert(fn, "[TocLoader] Compile error in " .. file .. ": " .. tostring(compileErr))
    result = fn()
end

return result
