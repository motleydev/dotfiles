#!/usr/bin/env zsh
# Key bindings for ZSH

# Use emacs key bindings
bindkey -e

# ==============================================================================
# History search
# ==============================================================================

# Up/Down arrow keys search through history
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# Ctrl+R for reverse history search (if not using atuin)
if ! command -v atuin &>/dev/null; then
    bindkey '^R' history-incremental-search-backward
fi

# ==============================================================================
# Navigation
# ==============================================================================

# Alt+Left/Right to move by word
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word

# Ctrl+Left/Right to move by word (alternative)
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

# Home/End keys
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# ==============================================================================
# Editing
# ==============================================================================

# Delete key
bindkey '^[[3~' delete-char

# Ctrl+U to delete from cursor to beginning of line
bindkey '^U' backward-kill-line

# Ctrl+K to delete from cursor to end of line
bindkey '^K' kill-line

# Ctrl+W to delete word backward
bindkey '^W' backward-kill-word

# Alt+D to delete word forward
bindkey '^[d' kill-word

# ==============================================================================
# Completion
# ==============================================================================

# Tab completion
bindkey '^I' complete-word

# Shift+Tab to go backward in completion menu
bindkey '^[[Z' reverse-menu-complete

# ==============================================================================
# Miscellaneous
# ==============================================================================

# Ctrl+L to clear screen
bindkey '^L' clear-screen

# Ctrl+Z to toggle foreground/background
bindkey '^Z' push-line-or-edit

# Edit command line in editor with Ctrl+X Ctrl+E
autoload -U edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

# ==============================================================================
# FZF key bindings (if available)
# ==============================================================================

if [[ -f "/opt/homebrew/opt/fzf/shell/key-bindings.zsh" ]]; then
    source "/opt/homebrew/opt/fzf/shell/key-bindings.zsh"
elif [[ -f "/usr/share/fzf/key-bindings.zsh" ]]; then
    source "/usr/share/fzf/key-bindings.zsh"
fi
