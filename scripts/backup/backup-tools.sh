#!/usr/bin/env bash
# Backup installed tools and configurations

set -euo pipefail

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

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
}

# Create backup directory
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

info "Creating tools backup in $BACKUP_DIR..."

# Backup Homebrew packages
if command -v brew &>/dev/null; then
    info "Backing up Homebrew packages..."
    brew bundle dump --file="$BACKUP_DIR/Brewfile" --force
    brew list --versions > "$BACKUP_DIR/brew-list-versions.txt"
    brew tap > "$BACKUP_DIR/brew-taps.txt"
else
    warning "Homebrew not found, skipping brew backup"
fi

# Backup ASDF plugins and versions
if command -v asdf &>/dev/null; then
    info "Backing up ASDF configuration..."
    asdf plugin list > "$BACKUP_DIR/asdf-plugins.txt"
    asdf plugin list --urls > "$BACKUP_DIR/asdf-plugins-urls.txt"
    cp "$HOME/.tool-versions" "$BACKUP_DIR/" 2>/dev/null || true
    
    # Backup each plugin's installed versions
    for plugin in $(asdf plugin list); do
        asdf list "$plugin" > "$BACKUP_DIR/asdf-${plugin}-versions.txt" 2>/dev/null || true
    done
else
    warning "ASDF not found, skipping asdf backup"
fi

# Backup Python packages
if command -v pip3 &>/dev/null; then
    info "Backing up Python packages..."
    pip3 freeze > "$BACKUP_DIR/pip-packages.txt"
    pip3 list --format=json > "$BACKUP_DIR/pip-packages.json"
else
    warning "pip3 not found, skipping Python package backup"
fi

# Backup npm global packages
if command -v npm &>/dev/null; then
    info "Backing up npm global packages..."
    npm list -g --depth=0 --json > "$BACKUP_DIR/npm-global-packages.json"
    npm list -g --depth=0 > "$BACKUP_DIR/npm-global-packages.txt"
else
    warning "npm not found, skipping npm backup"
fi

# Backup Cargo packages
if command -v cargo &>/dev/null; then
    info "Backing up Cargo packages..."
    cargo install --list > "$BACKUP_DIR/cargo-packages.txt"
else
    warning "Cargo not found, skipping Rust package backup"
fi

# Backup Go packages
if command -v go &>/dev/null; then
    info "Backing up Go packages..."
    go list -m all > "$BACKUP_DIR/go-packages.txt" 2>/dev/null || true
else
    warning "Go not found, skipping Go package backup"
fi

# Backup Ruby gems
if command -v gem &>/dev/null; then
    info "Backing up Ruby gems..."
    gem list > "$BACKUP_DIR/gem-list.txt"
else
    warning "gem not found, skipping Ruby gem backup"
fi

# Backup tool configurations
info "Backing up tool configurations..."

# Create a list of config directories to backup
config_dirs=(
    "$HOME/.config/fabric"
    "$HOME/.config/atuin"
    "$HOME/.config/gh"
    "$HOME/.config/karabiner"
    "$HOME/.config/raycast"
    "$HOME/.aws"
    "$HOME/.ssh"
    "$HOME/.kube"
    "$HOME/.docker"
)

# Backup each config directory
for dir in "${config_dirs[@]}"; do
    if [[ -d "$dir" ]]; then
        dir_name=$(basename "$dir")
        info "Backing up $dir_name configuration..."
        tar -czf "$BACKUP_DIR/config-${dir_name}.tar.gz" -C "$(dirname "$dir")" "$dir_name" 2>/dev/null || true
    fi
done

# Create a restore script
cat > "$BACKUP_DIR/restore.sh" << 'EOF'
#!/usr/bin/env bash
# Restore script for this backup

set -euo pipefail

BACKUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "This will restore tools and configurations from backup."
echo "Backup date: $(basename "$BACKUP_DIR")"
echo ""
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 1
fi

# Restore Homebrew packages
if [[ -f "$BACKUP_DIR/Brewfile" ]] && command -v brew &>/dev/null; then
    echo "Restoring Homebrew packages..."
    brew bundle --file="$BACKUP_DIR/Brewfile"
fi

# Restore ASDF plugins
if [[ -f "$BACKUP_DIR/asdf-plugins-urls.txt" ]] && command -v asdf &>/dev/null; then
    echo "Restoring ASDF plugins..."
    while IFS=$'\t' read -r plugin url; do
        asdf plugin add "$plugin" "$url" 2>/dev/null || true
    done < "$BACKUP_DIR/asdf-plugins-urls.txt"
fi

# Restore tool versions
if [[ -f "$BACKUP_DIR/.tool-versions" ]]; then
    cp "$BACKUP_DIR/.tool-versions" "$HOME/.tool-versions"
    echo "Restored .tool-versions"
fi

echo "Basic restoration complete!"
echo "Note: You may need to manually restore:"
echo "  - Configuration files from the .tar.gz archives"
echo "  - API keys and secrets"
echo "  - Language-specific packages (pip, npm, cargo, etc.)"
EOF

chmod +x "$BACKUP_DIR/restore.sh"

# Create a summary
cat > "$BACKUP_DIR/README.md" << EOF
# Dotfiles Tools Backup

**Date**: $(date)
**Hostname**: $(hostname)
**User**: $USER

## Contents

This backup contains:
- Homebrew packages and taps
- ASDF plugins and versions
- Python packages (pip)
- Node.js global packages (npm)
- Rust packages (cargo)
- Go modules
- Ruby gems
- Configuration files for various tools

## Restoration

To restore this backup:
1. Run \`./restore.sh\` for basic restoration
2. Extract configuration files as needed from the .tar.gz archives
3. Reinstall language-specific packages using the package lists

## Files

- \`Brewfile\` - Homebrew bundle file
- \`*-packages.txt\` - Various package lists
- \`config-*.tar.gz\` - Configuration file archives
- \`restore.sh\` - Automated restore script
EOF

success "Backup completed successfully!"
echo "Backup location: $BACKUP_DIR"
echo "Total size: $(du -sh "$BACKUP_DIR" | cut -f1)"
