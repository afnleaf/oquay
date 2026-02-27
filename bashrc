# source emsdk env
if [ -f /emsdk/emsdk_env.sh ]; then
    . /emsdk/emsdk_env.sh 2>/dev/null
fi

# reapply tmux config
[ -n "$TMUX" ] && tmux source-file ~/.tmux.conf 2>/dev/null


export PATH="$HOME/.local/bin:$HOME/.bun/bin:$HOME/.cargo/bin:$PATH"
