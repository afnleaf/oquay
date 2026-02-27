#!/bin/bash

# clone dotfiles
git clone https://github.com/afnleaf/dotfiles /dotfiles

# set up nvim config
mkdir -p ~/.config
ln -sf /dotfiles/nvim ~/.config/nvim

# install plugins via lazy's Lua API (wait=true blocks until done without needing UI)
nvim --headless -c "lua require('lazy').sync({wait=true})" -c "qa!"

# let treesitter install ensure_installed parsers on startup (auto_install + sync_install)
nvim --headless +qa

# install emsdk
git clone https://github.com/emscripten-core/emsdk.git /emsdk
cd /emsdk
./emsdk install latest
./emsdk activate latest
source ./emsdk_env.sh
# Write emscripten paths to bashrc so they load on docker exec
echo "source /emsdk/emsdk_env.sh > /dev/null 2>&1" >> ~/.bashrc

# install garry code
# lol this shit just crashes
#curl -fsSL https://garry.sh/install.sh | bash

export PATH="$HOME/.bun/bin:$PATH"
# install claude code
# this shit won't figure out the api key
bun install -g @anthropic-ai/claude-code

# install rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y

# Load Rust (cargo) into the current shell session (CRITICAL)
. "$HOME/.cargo/env"

# rust build tools
rustup component add rust-analyzer
cargo install wasm-bindgen-cli
cargo install wasm-pack
cargo install histos
cargo install bacon
cargo install cargo-watch
