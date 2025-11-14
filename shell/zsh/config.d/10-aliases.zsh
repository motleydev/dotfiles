#!/usr/bin/env zsh
# Aliases configuration

# ============================================================================
# Core Aliases
# ============================================================================

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# List directory contents
alias l='ls -lah'
alias la='ls -lAh'
alias ll='ls -lh'
alias ls='ls -G'
alias lsa='ls -lah'

# Safety nets
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -iv'
alias mkdir='mkdir -pv'

# Shortcuts
alias h='history'
alias j='jobs -l'
alias which='type -a'
alias path='echo -e ${PATH//:/\\n}'

# Date & time
alias now='date +"%Y-%m-%d %H:%M:%S"'
alias nowdate='date +"%Y-%m-%d"'
alias nowtime='date +"%H:%M:%S"'

# ============================================================================
# Development Aliases
# ============================================================================

# Git (additional to oh-my-zsh git plugin)
alias gst='git status'
alias gco='git checkout'
alias gcm='git commit -m'
alias gp='git push'
alias gl='git pull'
alias glog='git log --oneline --graph --decorate'

# Docker
alias dps='docker ps'
alias dpsa='docker ps -a'
alias dimg='docker images'
alias dex='docker exec -it'
alias dlog='docker logs -f'
alias dclean='docker system prune -a'

# Python
alias py='python3'
alias pip='pip3'
alias venv='python3 -m venv'
alias activate='source venv/bin/activate'

# ============================================================================
# System Aliases
# ============================================================================

# IP addresses
alias ip="dig +short myip.opendns.com @resolver1.opendns.com"
alias localip="ipconfig getifaddr en0"
alias ips="ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"

# Flush DNS cache
alias flushdns="sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder"

# macOS specific
alias showfiles="defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder"
alias hidefiles="defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder"
alias spotlighton="sudo mdutil -a -i on"
alias spotlightoff="sudo mdutil -a -i off"

# ============================================================================
# Utility Aliases
# ============================================================================

# Quick edit config files
alias zshrc='${EDITOR:-vim} ~/.zshrc'
alias zshenv='${EDITOR:-vim} ~/.zshenv'
alias gitconfig='${EDITOR:-vim} ~/.gitconfig'

# Reload shell configuration
alias reload='source ~/.zshrc'

# Human-readable sizes
alias df='df -h'
alias du='du -h'

# Resume wget by default
alias wget='wget -c'

# ============================================================================
# Custom Aliases (from your original config)
# ============================================================================

# Hasura
alias haspose="curl https://raw.githubusercontent.com/hasura/graphql-engine/stable/install-manifests/docker-compose/docker-compose.yaml -o docker-compose.yml"
alias get_it_ddn="curl -L https://graphql-engine-cdn.hasura.io/ddn/cli/latest/cli-hasura3-darwin-arm64 --output h3 && chmod +x ./h3"

# ============================================================================
# Load local aliases (not in version control)
# ============================================================================

[[ -f "$DOTFILES_CONFIG/aliases.local" ]] && source "$DOTFILES_CONFIG/aliases.local"
