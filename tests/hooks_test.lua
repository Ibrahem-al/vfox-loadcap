local test = require("vfox.test")

local function asset(version, digest)
    local name = "loadcap-" .. version .. "-py3-none-any.whl"
    return string.format(
        '{"name":"%s","browser_download_url":"https://example.com/%s","digest":%s}',
        name,
        name,
        digest
    )
end

local function release(version, flags, assets)
    return string.format('{"tag_name":"v%s","draft":false,"prerelease":%s,"assets":[%s]}', version, flags, assets)
end

local good = '"sha256:' .. string.rep("a", 64) .. '"'
local body = "["
    .. table.concat({
        release("0.7.0", "true", asset("0.7.0", good)),
        release("0.6.10", "false", asset("0.6.10", good)),
        release("0.6.2", "false", asset("0.6.2", good)),
        release("0.5.1", "false", asset("0.5.1", "null")),
    }, ",")
    .. "]"
local function answer(request)
    assert(request.url == "https://api.github.com/repos/Ibrahem-al/loadcap/releases?per_page=100")
    return { status_code = 200, body = body }
end

local plugin = test.load({ os = "linux", http = answer })

local versions = plugin:Available({})
assert(#versions == 2, "no prerelease, no release without a checksum")
assert(versions[1].version == "0.6.10")

local function resolved(wanted)
    return plugin:PreInstall({ version = wanted }).version
end
assert(resolved("latest") == "0.6.10")
assert(resolved("0.6") == "0.6.10")
assert(resolved("0.6.2") == "0.6.2")
assert(not pcall(resolved, "0.6.1"), "0.6.1 must not match 0.6.10")

local install = plugin:PreInstall({ version = "0.6.2" })
assert(install.url == "https://example.com/loadcap-0.6.2-py3-none-any.whl")
assert(install.sha256 == string.rep("a", 64))

assert(plugin:EnvKeys({ path = "/x" })[1].value == "/x/bin")
