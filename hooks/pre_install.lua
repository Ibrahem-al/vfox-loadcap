local releases = require("releases")

function PLUGIN:PreInstall(ctx)
    if RUNTIME.osType == "windows" then
        error("this plugin does not support Windows. See https://github.com/Ibrahem-al/loadcap#install", 0)
    end
    local release = releases.find(ctx.version)
    if release == nil then
        error("loadcap " .. ctx.version .. " has no release, `vfox search loadcap` lists them", 0)
    end
    return { version = release.version, url = release.url, sha256 = release.sha256 }
end
