# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Docker-based Ubuntu 25.04 development environment, used as a sandboxed VM alternative to pure WSL on Windows.

## Commands

```powershell
# Build, start, and attach (starts Docker Desktop if needed)
.\run.ps1

# Clean rebuild (no cache)
docker compose up -d --build --no-cache

# Attach to running container
docker exec -it ubu /bin/bash
```

## Architecture

- **run.ps1**: PowerShell script — ensures Docker Desktop is running (starts it and waits if not), then builds, starts, and attaches to the container.
- **Dockerfile**: Defines the Ubuntu 25.04 image with dev tools (tmux, gcc, make, git, ripgrep, fd-find, curl, xz-utils, cmake). Neovim is installed from the GitHub latest release (not apt — Ubuntu ships 0.9.x which is too old for current nvim-treesitter).
- **docker-compose.yaml**: Single service `dev` (container name `ubu`), mounts `./vdisk` to `/vdisk` in the container
- **vdisk/**: Host-synced volume — all persistent work goes here; container working directory is `/vdisk`. DO NOT READ THIS FOLDER IT IS TOO BIG AND NOT RELATED TO THIS PROJECT DIRECTLY
- **bashrc**: Custom `.bashrc` copied into the image at `/entrypoint/bashrc`, symlinked to `~/.bashrc` by entrypoint. Sources `/emsdk/emsdk_env.sh` so interactive shells (via `docker exec`) get emsdk in PATH.
- **install.sh**: Runs at build time (via `RUN` in Dockerfile) — clones dotfiles, git-clones all nvim plugins into the lazy data dir, runs `nvim --headless +qa` to trigger treesitter parser installation, then installs emsdk. Everything baked into the image so first launch is instant.
- **entrypoint.sh**: Runs at container start — pulls latest dotfiles, then symlinks configs (`tmux.conf`, `nvim/` dir, `.bashrc`). Fast — no heavy installs. Dotfiles update on container restart without rebuilding the image.
- **Build vs entrypoint split**: Package installs → Dockerfile. Dotfiles clone + emsdk install → `install.sh` (build time, cached). Dotfiles pull + symlinks → `entrypoint.sh` (runtime).
- **Emscripten (emsdk)**: Installed at `/emsdk` via `install.sh` at build time. Requires `curl`, `xz-utils`, and `cmake` in the image. `bashrc` sources `/emsdk/emsdk_env.sh` so interactive shells get emsdk in PATH.
- **nvim config**: Symlink the entire `/dotfiles/nvim` directory to `~/.config/nvim` — not just `init.lua` — so the full config structure (lua plugins, etc.) is available.
- **nvim headless plugin install**: Plugins are git-cloned directly to `/root/.local/share/nvim/lazy/` at build time. `nvim --headless +qa` triggers lazy to load treesitter eagerly (no event set), which installs parsers via `ensure_installed`/`sync_install = true`. Known dead ends: `lazy.sync({wait=true})` and the `LazyDone` autocmd both stall in headless Docker; `TSUpdateSync` was removed in new nvim-treesitter; `require('nvim-treesitter.install').update(...)()` fails because `update` is a table not a function.
- **nvim-treesitter**: Uses `require("nvim-treesitter.config")` not `.configs` (removed). No `build = ":TSUpdate"` in lazy spec. LuaSnip needs `submodules = false` to skip the jsregexp C extension fetch.
- **Host environment**: Windows 11, PowerShell 5.1 (no `&&` chaining — use `$ErrorActionPreference` for fail-fast).
- **bashrc line endings**: Edit `bashrc` carefully — Windows editors may introduce CRLF line endings which silently break bash syntax inside the container. Keep LF only.
- **Terminal**: Alacritty on Windows. Requires explicit `[[keyboard.bindings]]` entry (`chars = "\u0000"`) in `alacritty.toml` to pass `Ctrl-Space` correctly to tmux. Note: `\x00` is not valid TOML — use `\u0000`.
