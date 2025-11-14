#!/usr/bin/env zsh
# Functions configuration

# ============================================================================
# Utility Functions
# ============================================================================

# Create directory and cd into it
mkd() {
    mkdir -p "$1" && cd "$1"
}

# Extract archives
extract() {
    if [[ -f "$1" ]]; then
        case "$1" in
            *.tar.bz2)   tar xjf "$1"     ;;
            *.tar.gz)    tar xzf "$1"     ;;
            *.bz2)       bunzip2 "$1"     ;;
            *.rar)       unrar e "$1"     ;;
            *.gz)        gunzip "$1"      ;;
            *.tar)       tar xf "$1"      ;;
            *.tbz2)      tar xjf "$1"     ;;
            *.tgz)       tar xzf "$1"     ;;
            *.zip)       unzip "$1"       ;;
            *.Z)         uncompress "$1"  ;;
            *.7z)        7z x "$1"        ;;
            *)           echo "'$1' cannot be extracted via extract()" ;;
        esac
    else
        echo "'$1' is not a valid file"
    fi
}

# Find files by name
ff() {
    find . -name "*$1*"
}

# Find directories by name
fd() {
    find . -type d -name "*$1*"
}

# ============================================================================
# Development Functions
# ============================================================================

# Git branch cleanup - remove merged branches
git-cleanup() {
    git branch --merged | grep -v "\*\|main\|master\|develop" | xargs -n 1 git branch -d
}

# Docker cleanup - remove dangling images and stopped containers
docker-cleanup() {
    docker container prune -f
    docker image prune -f
    docker volume prune -f
}

# Kill process by port
killport() {
    if [[ -z "$1" ]]; then
        echo "Usage: killport <port>"
        return 1
    fi
    lsof -ti:$1 | xargs kill -9
}

# ============================================================================
# System Functions
# ============================================================================

# Show listening ports
ports() {
    sudo lsof -iTCP -sTCP:LISTEN -n -P
}

# Get size of directory
sizeof() {
    du -sh "$1" | cut -f1
}

# Quick backup
backup() {
    cp -r "$1" "$1.backup-$(date +%Y%m%d-%H%M%S)"
}

# ============================================================================
# macOS Specific Functions
# ============================================================================

# Open Finder in current directory
finder() {
    open -a Finder "${1:-.}"
}

# Empty trash
emptytrash() {
    sudo rm -rf ~/.Trash/*
    sudo rm -rf /Volumes/*/.Trashes/*
}

# ============================================================================
# Productivity Functions
# ============================================================================

# Simple note taking
note() {
    local notes_dir="$HOME/Documents/notes"
    [[ ! -d "$notes_dir" ]] && mkdir -p "$notes_dir"
    
    if [[ -z "$1" ]]; then
        # List notes
        ls -la "$notes_dir"
    else
        # Create/edit note
        ${EDITOR:-vim} "$notes_dir/$1.md"
    fi
}

# Quick todo list
todo() {
    local todo_file="$HOME/Documents/todo.md"
    
    if [[ -z "$1" ]]; then
        # Show todos
        [[ -f "$todo_file" ]] && cat "$todo_file"
    else
        # Add todo
        echo "- [ ] $*" >> "$todo_file"
        echo "Added: $*"
    fi
}

# ============================================================================
# Load local functions (not in version control)
# ============================================================================

[[ -f "$DOTFILES_CONFIG/functions.local" ]] && source "$DOTFILES_CONFIG/functions.local"
