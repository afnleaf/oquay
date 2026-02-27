#!/bin/bash

DOTFILES_DIR="/dotfiles"

# pull latest dotfiles
git -C "$DOTFILES_DIR" pull --quiet

ln -sf /entrypoint/bashrc ~/.bashrc
ln -sf "$DOTFILES_DIR/tmux.conf" ~/.tmux.conf
mkdir -p ~/.config
rm -rf ~/.config/nvim
ln -sf "$DOTFILES_DIR/nvim" ~/.config/nvim

exec "$@"
