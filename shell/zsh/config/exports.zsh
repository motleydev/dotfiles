#!/usr/bin/env zsh
# Environment variables and exports

# ==============================================================================
# Development environments
# ==============================================================================

# Node.js
export NODE_ENV="${NODE_ENV:-development}"
export NPM_CONFIG_SILENT=true

# Python
export PYTHONDONTWRITEBYTECODE=1
export PYTHONIOENCODING='UTF-8'
export PIP_REQUIRE_VIRTUALENV=true

# Ruby
export RUBY_CONFIGURE_OPTS="--with-openssl-dir=$(brew --prefix openssl@1.1)"

# ==============================================================================
# Tool configurations
# ==============================================================================

# Homebrew
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_BUNDLE_FILE="$DOTFILES/tools/Brewfile"

# Docker
export DOCKER_SCAN_SUGGEST=false
export COMPOSE_DOCKER_CLI_BUILD=1
export DOCKER_BUILDKIT=1

# AWS
export AWS_PAGER=""  # Disable pager for AWS CLI

# ==============================================================================
# Application settings
# ==============================================================================

# FZF (Fuzzy Finder)
if command -v fzf &>/dev/null; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_DEFAULT_OPTS='
        --height 40%
        --layout=reverse
        --border
        --inline-info
        --preview "bat --style=numbers --color=always --line-range=:500 {}"
        --preview-window=right:60%:wrap
    '
fi

# Ripgrep
export RIPGREP_CONFIG_PATH="$DOTFILES/tools/ripgrep/config"

# Bat (better cat)
export BAT_CONFIG_PATH="$DOTFILES/tools/bat/config"
export BAT_THEME="OneHalfDark"

# ==============================================================================
# Security and secrets
# ==============================================================================

# GPG
export GPG_TTY=$(tty)

# SSH
export SSH_KEY_PATH="$HOME/.ssh/id_rsa"

# ==============================================================================
# Locale and timezone
# ==============================================================================

export TZ="${TZ:-America/New_York}"
export LC_CTYPE=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# ==============================================================================
# Miscellaneous
# ==============================================================================

# Colored GCC warnings and errors
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# Don't clear the screen after quitting a manual page
export MANPAGER='less -X'

# Make less more friendly for non-text input files
export LESSOPEN="| /usr/bin/env lesspipe %s 2>&-"

# ==============================================================================
# Machine-specific overrides
# ==============================================================================

# Load machine-specific environment variables
[[ -f "$HOME/.env.machine" ]] && source "$HOME/.env.machine"
