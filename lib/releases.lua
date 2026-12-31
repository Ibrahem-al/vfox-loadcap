local http = require("http")
local json = require("json")

local M = {}

--- The stable releases of loadcap that carry a wheel, newest first.
function M.list()
    local github = "https://api.github.com"
    local api = RUNTIME.githubApiBaseUrl or github
    -- Without a token GitHub allows 60 requests an hour for one address, which is soon used up on a shared computer.
    -- The token goes to GitHub only, not to a mirror.
    local token, headers = os.getenv("GITHUB_TOKEN"), {}
    if api == github and token ~= nil and token ~= "" then
        headers.Authorization = "Bearer " .. token
    end
    local resp, err = http.get({ url = api .. "/repos/Ibrahem-al/loadcap/releases?per_page=100", headers = headers })
    if err ~= nil then
        error("cannot read loadcap's releases: " .. err, 0)
    end
    if resp.status_code == 403 or resp.status_code == 429 then
        local advice = "too many requests from this address. Try again in an hour, or set GITHUB_TOKEN"
        error("GitHub answered " .. resp.status_code .. ": " .. advice, 0)
    end
    if resp.status_code ~= 200 then
        error("cannot read loadcap's releases: GitHub answered " .. resp.status_code, 0)
    end
    local found = {}
    for _, release in ipairs(json.decode(resp.body)) do
        local version = release.tag_name:match("^v(%d+%.%d+%.%d+)$")
        if version ~= nil and not release.draft and not release.prerelease then
            local wheel = "loadcap-" .. version .. "-py3-none-any.whl"
            for _, asset in ipairs(release.assets) do
                local sha256 = (asset.digest or ""):match("^sha256:(%x+)$")
                if asset.name == wheel and sha256 ~= nil then
                    table.insert(found, { version = version, url = asset.browser_download_url, sha256 = sha256 })
                end
            end
        end
    end
    return found
end

--- "latest" or nothing gives the newest, "0.6" the newest 0.6.x, "0.6.2" that one.
function M.find(wanted)
    for _, release in ipairs(M.list()) do
        local v = release.version
        if wanted == nil or wanted == "" or wanted == "latest" or v == wanted then
            return release
        end
        if v:sub(1, #wanted + 1) == wanted .. "." then
            return release
        end
    end
    return nil
end

return M
