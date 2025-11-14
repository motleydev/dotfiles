#!/usr/bin/env bash
# Bootstrap script - Initial setup for a new machine

set -euo pipefail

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

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    error "This script is designed for macOS. Please modify for your OS."
fi

info "Starting dotfiles bootstrap process..."

# Check for Command Line Tools
if ! xcode-select -p &>/dev/null; then
    info "Installing Command Line Tools..."
    xcode-select --install
    echo "Press any key when Command Line Tools installation is complete..."
    read -n 1 -s
fi

# Install Homebrew if not installed
if ! command -v brew &>/dev/null; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add Homebrew to PATH for this session
    if [[ -f "/opt/homebrew/bin/brew" ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -f "/usr/local/bin/brew" ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
else
    success "Homebrew already installed"
fi

# Update Homebrew
info "Updating Homebrew..."
brew update

# Install essential tools
info "Installing essential tools..."
brew install git zsh coreutils findutils gnu-sed gawk wget curl

# Install Oh My ZSH
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    info "Installing Oh My ZSH..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    success "Oh My ZSH already installed"
fi

# Clone dotfiles if not already present
DOTFILES_DIR="$HOME/.dotfiles"
if [[ ! -d "$DOTFILES_DIR" ]]; then
    info "Cloning dotfiles repository..."
    git clone https://github.com/yourusername/dotfiles.git "$DOTFILES_DIR"
else
    success "Dotfiles directory already exists"
fi

# Run the main installation script
info "Running main installation..."
"$DOTFILES_DIR/scripts/install.sh"

success "Bootstrap complete! Please restart your terminal."
