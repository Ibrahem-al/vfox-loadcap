# vfox-loadcap

A [vfox](https://vfox.dev) plugin for [loadcap](https://github.com/Ibrahem-al/loadcap), a queue for heavy commands on one
computer: when several coding agents or builds run at the same time, a command waits until there is enough CPU and memory.

```shell
vfox add --source https://github.com/Ibrahem-al/vfox-loadcap/releases/download/v0.1.0/vfox-loadcap-0.1.0.zip
vfox install loadcap@latest
vfox use -g loadcap@latest
loadcap init
```

It needs [uv](https://docs.astral.sh/uv/), or Python 3.9 or newer with `venv`. macOS and Linux only.

- The wheel comes from loadcap's GitHub release and is checked against the SHA-256 that GitHub gives for it. FastAPI, Uvicorn
  and psutil come from PyPI, into an environment that only loadcap uses. Your own `python3` stays first.
- The list of versions comes from GitHub's API. If it answers "too many requests", set `GITHUB_TOKEN`.
- After you change the version, run `loadcap init` again, so that the background service and the hooks use the new one.
- Before `vfox uninstall`, run `loadcap agents uninstall --all` if you set up agents: it removes the rules and hooks. Then `loadcap uninstall`, which
  removes the service.

I maintain loadcap. This plugin was written with Claude Opus 5.6 in Claude Code.

Licence: [Apache-2.0](LICENSE).
