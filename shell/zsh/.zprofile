#!/usr/bin/env zsh
# ~/.zprofile - Sourced on login shells
# Used for setting up the environment, PATH, etc.

# Homebrew setup (macOS)
if [[ -f "/opt/homebrew/bin/brew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f "/usr/local/bin/brew" ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# Core PATH setup
typeset -U path  # Remove duplicates
path=(
    $HOME/bin
    $HOME/.local/bin
    $DOTFILES/scripts/bin
    $path
)

# ASDF setup (version management)
if [[ -d "$HOME/.asdf" ]]; then
    export ASDF_DATA_DIR="$HOME/.asdf"
    export ASDF_CONFIG_FILE="$DOTFILES/tools/asdf/asdfrc"
    path=($ASDF_DATA_DIR/shims $path)
fi

# Language-specific paths (only if installed)
# Go
if command -v go &>/dev/null; then
    export GOPATH="${GOPATH:-$HOME/go}"
    export GOROOT="${GOROOT:-$(go env GOROOT)}"
    path=($GOPATH/bin $GOROOT/bin $path)
fi

# Rust
if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi

# Python (using asdf or system)
if command -v python3 &>/dev/null; then
    export PYTHONDONTWRITEBYTECODE=1
    export PYTHONIOENCODING=UTF-8
fi

# Editor setup
if command -v nvim &>/dev/null; then
    export EDITOR='nvim'
elif command -v vim &>/dev/null; then
    export EDITOR='vim'
else
    export EDITOR='nano'
fi
export VISUAL="$EDITOR"

# Pager setup
if command -v less &>/dev/null; then
    export PAGER='less'
    export LESS='-R -F -X'
fi

# Language and locale
export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

# OrbStack (if installed)
if [[ -f "$HOME/.orbstack/shell/init.zsh" ]]; then
    source "$HOME/.orbstack/shell/init.zsh" 2>/dev/null || true
fi

# Export final PATH
export PATH
