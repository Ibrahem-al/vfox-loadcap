local function quote(text)
    return "'" .. text:gsub("'", "'\\''") .. "'"
end

local function run(command)
    return os.execute(command) == 0
end

--- loadcap gets a virtual environment of its own. Only its two commands go into bin/, which EnvKeys puts
--- on PATH: with the whole environment there, its Python would hide the user's.
function PLUGIN:PostInstall(ctx)
    local sdk = ctx.sdkInfo["loadcap"]
    local venv = quote(sdk.path .. "/venv")
    local python = quote(sdk.path .. "/venv/bin/python")
    local wheel = quote(sdk.path .. "/loadcap-" .. sdk.version .. "-py3-none-any.whl")

    local installed
    if run("command -v uv >/dev/null 2>&1") then
        installed = run("uv venv -q --no-project --python '>=3.9' " .. venv)
            and run("uv pip install -q --python " .. python .. " " .. wheel)
    elseif run("python3 -c 'import ensurepip, sys, venv; sys.exit(sys.version_info < (3, 9))' >/dev/null 2>&1") then
        installed = run("python3 -m venv " .. venv)
            and run(python .. " -m pip install -q --disable-pip-version-check " .. wheel)
    else
        error("loadcap needs uv, or Python 3.9 or newer with venv (on Debian and Ubuntu: python3-venv)", 0)
    end
    if not installed then
        error("loadcap could not be installed, see the message above", 0)
    end

    local bin = quote(sdk.path .. "/bin")
    local linked =
        run("mkdir " .. bin .. " && cd " .. bin .. " && ln -s ../venv/bin/loadcap ../venv/bin/loadcap-coordinator .")
    if not linked then
        error("cannot create the links in " .. sdk.path .. "/bin", 0)
    end
    os.remove(sdk.path .. "/loadcap-" .. sdk.version .. "-py3-none-any.whl")
end
