local plugin = require("vfox.test").load({
    http = function()
        return { status_code = 403, body = "rate limit" }
    end,
})
local ok, message = pcall(plugin.Available, plugin, {})
assert(not ok and tostring(message):find("GitHub answered 403"))
