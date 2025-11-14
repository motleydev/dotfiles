#!/usr/bin/env zsh
# Development environment configuration

# ============================================================================
# Programming Languages
# ============================================================================

# Go
export GOPATH="$HOME/go"
export GOROOT="/usr/local/go"
path=("$GOPATH/bin" "$GOROOT/bin" $path)

# Rust
if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi

# Python
export PYTHONDONTWRITEBYTECODE=1
export PYTHONUNBUFFERED=1

# Node.js
export NODE_OPTIONS="--max-old-space-size=4096"

# ============================================================================
# Development Tools
# ============================================================================

# Docker
export DOCKER_DEFAULT_PLATFORM=linux/amd64

# Kubernetes
export KUBECONFIG="$HOME/.kube/config"

# AWS CLI
export AWS_CONFIG_FILE="$XDG_CONFIG_HOME/aws/config"
export AWS_SHARED_CREDENTIALS_FILE="$XDG_CONFIG_HOME/aws/credentials"

# ============================================================================
# Package Managers
# ============================================================================

# Homebrew
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_BUNDLE_FILE="$DOTFILES/Brewfile"

# npm
export NPM_CONFIG_CACHE="$XDG_CACHE_HOME/npm"
export NPM_CONFIG_PREFIX="$XDG_DATA_HOME/npm"
path=("$NPM_CONFIG_PREFIX/bin" $path)

# pip
export PIP_CONFIG_FILE="$XDG_CONFIG_HOME/pip/pip.conf"
export PIP_LOG_FILE="$XDG_STATE_HOME/pip/log"
export PIP_CACHE_DIR="$XDG_CACHE_HOME/pip"
export PIP_REQUIRE_VIRTUALENV=true

# ============================================================================
# Database Clients
# ============================================================================

# PostgreSQL
if [[ -d "/opt/homebrew/opt/libpq/bin" ]]; then
    path=("/opt/homebrew/opt/libpq/bin" $path)
elif [[ -d "/usr/local/opt/libpq/bin" ]]; then
    path=("/usr/local/opt/libpq/bin" $path)
fi

# ============================================================================
# Version Control
# ============================================================================

# Git
export GIT_CONFIG_GLOBAL="$XDG_CONFIG_HOME/git/config"

# ============================================================================
# Terminal Tools
# ============================================================================

# Atuin - Better shell history
if command -v atuin &>/dev/null; then
    export ATUIN_CONFIG_DIR="$XDG_CONFIG_HOME/atuin"
    eval "$(atuin init zsh)"
fi

# Zoxide - Better cd
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init zsh)"
fi

# ============================================================================
# SDKMAN (Java Version Management)
# ============================================================================

export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"

# ============================================================================
# Conda (Python Environment Management)
# ============================================================================

# Only initialize if conda is installed and user wants it
# Uncomment to enable:
# __conda_setup="$("$HOME/miniconda3/bin/conda" 'shell.zsh' 'hook' 2> /dev/null)"
# if [ $? -eq 0 ]; then
#     eval "$__conda_setup"
# else
#     if [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
#         . "$HOME/miniconda3/etc/profile.d/conda.sh"
#     else
#         export PATH="$HOME/miniconda3/bin:$PATH"
#     fi
# fi
# unset __conda_setup

# ============================================================================
# Custom Tool Paths
# ============================================================================

# Add custom binary directories
path=(
    "$HOME/bin"
    "$HOME/.local/bin"
    "$XDG_DATA_HOME/bin"
    $path
)

# Remove duplicates from PATH
typeset -U path

# Export PATH
export PATH
