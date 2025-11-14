#!/usr/bin/env zsh
# ~/.zshrc - Main ZSH configuration file
# Sourced for interactive shells

# Performance profiling (uncomment to debug slow startup)
# zmodload zsh/zprof

# Early return for non-interactive shells
[[ $- != *i* ]] && return

# ==============================================================================
# Oh My ZSH Configuration
# ==============================================================================

# Path to oh-my-zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Theme
ZSH_THEME="robbyrussell"

# Oh My ZSH settings
DISABLE_AUTO_UPDATE="false"
DISABLE_UPDATE_PROMPT="true"
ENABLE_CORRECTION="false"
COMPLETION_WAITING_DOTS="true"
DISABLE_UNTRACKED_FILES_DIRTY="true"
HIST_STAMPS="yyyy-mm-dd"

# Plugins (loaded before oh-my-zsh.sh)
plugins=(
    git
    docker
    docker-compose
    asdf
    aws
    colored-man-pages
    command-not-found
    copypath
    macos
    zoxide
)

# Load Oh My ZSH
source "$ZSH/oh-my-zsh.sh"

# ==============================================================================
# Core Settings
# ==============================================================================

# History configuration
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY          # Write the history file in the ':start:elapsed;command' format
setopt INC_APPEND_HISTORY        # Write to the history file immediately
setopt SHARE_HISTORY             # Share history between all sessions
setopt HIST_EXPIRE_DUPS_FIRST    # Expire duplicate entries first when trimming history
setopt HIST_IGNORE_DUPS          # Don't record an entry that was just recorded again
setopt HIST_IGNORE_ALL_DUPS      # Delete old recorded entry if new entry is a duplicate
setopt HIST_FIND_NO_DUPS         # Do not display a line previously found
setopt HIST_IGNORE_SPACE         # Don't record an entry starting with a space
setopt HIST_SAVE_NO_DUPS         # Don't write duplicate entries in the history file
setopt HIST_REDUCE_BLANKS        # Remove superfluous blanks before recording entry

# Directory navigation
setopt AUTO_CD                   # If a command is a directory name, cd to it
setopt AUTO_PUSHD                # Make cd push the old directory onto the directory stack
setopt PUSHD_IGNORE_DUPS         # Don't push multiple copies of the same directory
setopt PUSHD_MINUS               # Exchanges meanings of + and - for pushd

# ==============================================================================
# Load Modular Configurations
# ==============================================================================

# Load all configuration modules
for config in "$ZDOTDIR"/config/*.zsh; do
    [[ -f "$config" ]] && source "$config"
done

# Load all functions
if [[ -d "$ZDOTDIR/functions" ]]; then
    fpath=("$ZDOTDIR/functions" $fpath)
    autoload -Uz $ZDOTDIR/functions/*(:t)
fi

# ==============================================================================
# Tool Integrations (conditional loading)
# ==============================================================================

# Atuin (enhanced shell history)
if command -v atuin &>/dev/null; then
    export ATUIN_NOBIND="true"
    eval "$(atuin init zsh)"
    bindkey '^r' _atuin_search_widget
fi

# Zoxide (smarter cd)
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init zsh)"
fi

# SDKMAN (Java version management)
if [[ -f "$HOME/.sdkman/bin/sdkman-init.sh" ]]; then
    export SDKMAN_DIR="$HOME/.sdkman"
    source "$HOME/.sdkman/bin/sdkman-init.sh"
fi

# Conda (Python environment management)
if [[ -f "$HOME/miniconda3/bin/conda" ]]; then
    # Lazy load conda to speed up shell startup
    conda() {
        unfunction conda
        __conda_setup="$("$HOME/miniconda3/bin/conda" 'shell.zsh' 'hook' 2>/dev/null)"
        if [ $? -eq 0 ]; then
            eval "$__conda_setup"
        else
            if [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
                source "$HOME/miniconda3/etc/profile.d/conda.sh"
            else
                export PATH="$HOME/miniconda3/bin:$PATH"
            fi
        fi
        conda "$@"
    }
fi

# ==============================================================================
# Local Configurations
# ==============================================================================

# Load local environment variables (not tracked in git)
[[ -f "$DOTFILES/.env.local" ]] && source "$DOTFILES/.env.local"

# Load local ZSH configuration (not tracked in git)
[[ -f "$ZDOTDIR/.zshrc.local" ]] && source "$ZDOTDIR/.zshrc.local"

# Load work-specific configuration
[[ -f "$HOME/.work/zshrc" ]] && source "$HOME/.work/zshrc"

# ==============================================================================
# Final Setup
# ==============================================================================

# Ensure compinit is called (for completions)
autoload -Uz compinit
if [[ -n "$ZSH_COMPDUMP" ]]; then
    compinit -C -d "$ZSH_COMPDUMP"
else
    compinit -C
fi

# Performance profiling (uncomment to debug slow startup)
# zprof
