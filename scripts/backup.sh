#!/usr/bin/env bash
# Backup script for dotfiles

set -euo pipefail

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(dirname "$SCRIPT_DIR")"

# Backup directory
BACKUP_DIR="$HOME/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# ============================================================================
# Create backup
# ============================================================================

info "Creating backup in $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR"

# Files to backup
files=(
    ".zshrc"
    ".zshenv"
    ".zprofile"
    ".bashrc"
    ".bash_profile"
    ".gitconfig"
    ".gitignore_global"
    ".tool-versions"
)

# Backup existing files
for file in "${files[@]}"; do
    if [[ -e "$HOME/$file" ]]; then
        cp -R "$HOME/$file" "$BACKUP_DIR/"
        info "Backed up $file"
    fi
done

# Backup directories
dirs=(
    ".config"
    ".ssh"
    ".aws"
    ".asdf"
)

for dir in "${dirs[@]}"; do
    if [[ -d "$HOME/$dir" ]]; then
        cp -R "$HOME/$dir" "$BACKUP_DIR/"
        info "Backed up $dir/"
    fi
done

# Create restore script
cat > "$BACKUP_DIR/restore.sh" << 'EOF'
#!/usr/bin/env bash
# Restore script for dotfiles backup

BACKUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "This will restore files from $BACKUP_DIR to $HOME"
echo "Press Ctrl+C to cancel, or Enter to continue..."
read -r

for item in "$BACKUP_DIR"/*; do
    if [[ -f "$item" && "$(basename "$item")" != "restore.sh" ]]; then
        cp -v "$item" "$HOME/"
    elif [[ -d "$item" ]]; then
        cp -Rv "$item" "$HOME/"
    fi
done

echo "Restore complete!"
EOF

chmod +x "$BACKUP_DIR/restore.sh"

success "Backup complete! Files saved to: $BACKUP_DIR"
echo "To restore, run: $BACKUP_DIR/restore.sh"
