#!/usr/bin/env bash
# Main installation script

set -euo pipefail

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_ROOT="$(dirname "$SCRIPT_DIR")"

# Source the symlink to home directory
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/.dotfiles}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

# Backup existing file if it exists
backup_file() {
    local file="$1"
    if [[ -e "$file" && ! -L "$file" ]]; then
        local backup="${file}.backup.$(date +%Y%m%d_%H%M%S)"
        mv "$file" "$backup"
        warning "Backed up existing file: $file → $backup"
    fi
}

# Create symlink
create_symlink() {
    local source="$1"
    local target="$2"
    
    # Create parent directory if it doesn't exist
    mkdir -p "$(dirname "$target")"
    
    # Backup existing file
    backup_file "$target"
    
    # Remove existing symlink
    [[ -L "$target" ]] && rm "$target"
    
    # Create new symlink
    ln -sf "$source" "$target"
    success "Linked: $target → $source"
}

# Install shell configurations
install_shell() {
    info "Installing shell configurations..."
    
    # ZSH
    create_symlink "$DOTFILES_DIR/shell/zsh/.zshenv" "$HOME/.zshenv"
    create_symlink "$DOTFILES_DIR/shell/zsh/.zprofile" "$HOME/.zprofile"
    create_symlink "$DOTFILES_DIR/shell/zsh/.zshrc" "$HOME/.zshrc"
    
    # Bash (minimal, for compatibility)
    create_symlink "$DOTFILES_DIR/shell/bash/.bashrc" "$HOME/.bashrc"
    create_symlink "$DOTFILES_DIR/shell/bash/.bash_profile" "$HOME/.bash_profile"
}

# Install Git configuration
install_git() {
    info "Installing Git configuration..."
    
    create_symlink "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"
    
    # Create git config directory
    mkdir -p "$HOME/.config/git"
    create_symlink "$DOTFILES_DIR/git/.gitignore_global" "$HOME/.config/git/ignore"
}

# Install tool configurations
install_tools() {
    info "Installing tool configurations..."
    
    # ASDF
    if [[ -d "$DOTFILES_DIR/tools/asdf" ]]; then
        create_symlink "$DOTFILES_DIR/tools/asdf/tool-versions" "$HOME/.tool-versions"
        create_symlink "$DOTFILES_DIR/tools/asdf/asdfrc" "$HOME/.asdfrc"
    fi
    
    # SSH config
    if [[ -f "$DOTFILES_DIR/tools/ssh/config" ]]; then
        mkdir -p "$HOME/.ssh"
        chmod 700 "$HOME/.ssh"
        create_symlink "$DOTFILES_DIR/tools/ssh/config" "$HOME/.ssh/config"
        chmod 600 "$HOME/.ssh/config"
    fi
}

# Install config directory items
install_config() {
    info "Installing config directory items..."
    
    # Link entire config subdirectories
    for config_dir in "$DOTFILES_DIR/config"/*; do
        if [[ -d "$config_dir" ]]; then
            local basename="$(basename "$config_dir")"
            create_symlink "$config_dir" "$HOME/.config/$basename"
        fi
    done
}

# Install Homebrew packages
install_brew_packages() {
    info "Installing Homebrew packages..."
    
    if command -v brew &>/dev/null && [[ -f "$DOTFILES_DIR/tools/Brewfile" ]]; then
        brew bundle --file="$DOTFILES_DIR/tools/Brewfile"
    else
        warning "Skipping Homebrew packages (brew not found or Brewfile missing)"
    fi
}

# Install ASDF plugins
install_asdf_plugins() {
    info "Installing ASDF plugins..."
    
    if command -v asdf &>/dev/null && [[ -f "$HOME/.tool-versions" ]]; then
        # Install plugins based on .tool-versions
        while IFS= read -r line; do
            if [[ -n "$line" && ! "$line" =~ ^# ]]; then
                local plugin=$(echo "$line" | awk '{print $1}')
                if ! asdf plugin list | grep -q "^$plugin$"; then
                    info "Installing ASDF plugin: $plugin"
                    asdf plugin add "$plugin"
                fi
            fi
        done < "$HOME/.tool-versions"
        
        # Install all versions specified in .tool-versions
        asdf install
    else
        warning "Skipping ASDF plugins (asdf not found or .tool-versions missing)"
    fi
}

# Create required directories
create_directories() {
    info "Creating required directories..."
    
    # Local directories
    mkdir -p "$HOME/.local/bin"
    mkdir -p "$HOME/.local/share"
    mkdir -p "$HOME/.local/state"
    mkdir -p "$HOME/.config"
    mkdir -p "$HOME/.cache"
    
    # Development directories
    mkdir -p "$HOME/Development"
    mkdir -p "$HOME/bin"
}

# Main installation
main() {
    info "Starting dotfiles installation..."
    
    # Parse arguments
    local install_all=true
    if [[ $# -gt 0 ]]; then
        install_all=false
    fi
    
    # Ensure we're working with the actual dotfiles directory
    if [[ "$DOTFILES_ROOT" != "$DOTFILES_DIR" ]]; then
        info "Setting up dotfiles directory..."
        if [[ ! -e "$DOTFILES_DIR" ]]; then
            create_symlink "$DOTFILES_ROOT" "$DOTFILES_DIR"
        elif [[ ! -L "$DOTFILES_DIR" ]]; then
            error "$DOTFILES_DIR exists but is not a symlink. Please resolve manually."
        fi
    fi
    
    # Create directories
    create_directories
    
    # Install components
    if [[ "$install_all" == true ]]; then
        install_shell
        install_git
        install_tools
        install_config
        install_brew_packages
        install_asdf_plugins
    else
        # Install specific components
        for component in "$@"; do
            case "$component" in
                shell) install_shell ;;
                git) install_git ;;
                tools) install_tools ;;
                config) install_config ;;
                brew) install_brew_packages ;;
                asdf) install_asdf_plugins ;;
                *) warning "Unknown component: $component" ;;
            esac
        done
    fi
    
    # Create local env file if it doesn't exist
    if [[ ! -f "$DOTFILES_DIR/.env.local" ]]; then
        info "Creating .env.local file..."
        cp "$DOTFILES_DIR/templates/env.local.template" "$DOTFILES_DIR/.env.local"
        warning "Please edit $DOTFILES_DIR/.env.local with your personal settings"
    fi
    
    success "Installation complete!"
    info "Please restart your terminal or run: source ~/.zshrc"
}

# Run main function
main "$@"
