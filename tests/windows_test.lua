local plugin = require("vfox.test").load({ os = "windows" })
local ok, message = pcall(plugin.PreInstall, plugin, { version = "latest" })
assert(not ok and tostring(message):find("does not support Windows"))
