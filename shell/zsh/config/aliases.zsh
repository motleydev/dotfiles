#!/usr/bin/env zsh
# Aliases - Command shortcuts and improvements

# ==============================================================================
# Navigation
# ==============================================================================
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ~='cd ~'
alias -- -='cd -'

# ==============================================================================
# Listing files
# ==============================================================================
# Detect which `ls` flavor is in use
if ls --color > /dev/null 2>&1; then # GNU `ls`
    colorflag="--color"
else # macOS `ls`
    colorflag="-G"
fi

alias ls="ls ${colorflag}"
alias l='ls -lF ${colorflag}'
alias la='ls -laF ${colorflag}'
alias ll='ls -alF ${colorflag}'
alias lt='ls -ltrF ${colorflag}'
alias ld='ls -lF ${colorflag} | grep --color=never "^d"'

# Use eza (modern ls) if available
if command -v eza &>/dev/null; then
    alias ls='eza'
    alias l='eza -l'
    alias la='eza -la'
    alias ll='eza -la'
    alias lt='eza -la --sort=modified'
    alias tree='eza --tree'
fi

# ==============================================================================
# File operations
# ==============================================================================
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -iv'
alias mkdir='mkdir -pv'

# ==============================================================================
# Git shortcuts
# ==============================================================================
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gpl='git pull'
alias gco='git checkout'
alias gcm='git checkout main'
alias gb='git branch'
alias glog='git log --oneline --graph --decorate'

# ==============================================================================
# Docker shortcuts
# ==============================================================================
alias d='docker'
alias dc='docker-compose'
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias dex='docker exec -it'
alias dlog='docker logs -f'
alias dprune='docker system prune -a'

# ==============================================================================
# Development tools
# ==============================================================================
# Python
alias py='python3'
alias pip='pip3'
alias venv='python3 -m venv'
alias activate='source venv/bin/activate'

# Node.js
alias ni='npm install'
alias nr='npm run'
alias nis='npm install --save'
alias nid='npm install --save-dev'

# Hasura shortcuts
alias haspose="curl https://raw.githubusercontent.com/hasura/graphql-engine/stable/install-manifests/docker-compose/docker-compose.yaml -o docker-compose.yml"
alias get_it_ddn="curl -L https://graphql-engine-cdn.hasura.io/ddn/cli/latest/cli-hasura3-darwin-arm64 --output h3 && chmod +x ./h3"

# ==============================================================================
# System utilities
# ==============================================================================
alias reload='source ~/.zshrc'
alias path='echo -e ${PATH//:/\\n}'
alias now='date +"%Y-%m-%d %H:%M:%S"'
alias week='date +%V'

# IP addresses
alias ip="dig +short myip.opendns.com @resolver1.opendns.com"
alias localip="ipconfig getifaddr en0"
alias ips="ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"

# macOS specific
if [[ "$OSTYPE" == "darwin"* ]]; then
    alias showfiles="defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder"
    alias hidefiles="defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder"
    alias spotlighton="sudo mdutil -a -i on"
    alias spotlightoff="sudo mdutil -a -i off"
    alias afk="/System/Library/CoreServices/Menu\ Extras/User.menu/Contents/Resources/CGSession -suspend"
fi

# ==============================================================================
# Safety nets
# ==============================================================================
alias ln='ln -i'
alias chown='chown --preserve-root'
alias chmod='chmod --preserve-root'
alias chgrp='chgrp --preserve-root'

# ==============================================================================
# Shortcuts
# ==============================================================================
alias h='history'
alias j='jobs -l'
alias which='type -a'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# ==============================================================================
# Load local aliases (not tracked in git)
# ==============================================================================
[[ -f "$ZDOTDIR/.aliases.local" ]] && source "$ZDOTDIR/.aliases.local"
