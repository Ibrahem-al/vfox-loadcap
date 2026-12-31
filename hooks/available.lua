local releases = require("releases")

function PLUGIN:Available(ctx)
    local result = {}
    for _, release in ipairs(releases.list()) do
        table.insert(result, { version = release.version })
    end
    return result
end
