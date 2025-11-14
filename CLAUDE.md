# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

A modular macOS dotfiles system designed for developer productivity with fail-safe mechanisms, performance optimization, and comprehensive initialization scripts. The system uses a "reasoning-first" approach where every component includes explicit documentation of design decisions.

## Key Commands

### Installation & Setup

```bash
# Initial setup on a new machine
./scripts/bootstrap.sh

# Full installation (symlinks all configs)
./scripts/install.sh

# Selective installation
./scripts/install.sh shell      # Install only shell configs
./scripts/install.sh git        # Install only git configs
./scripts/install.sh tools      # Install only tool configs

# Complete environment initialization
./scripts/init-all.sh

# Selective initialization
./scripts/init-all.sh network ssh    # Initialize only network and SSH
./scripts/init-all.sh --dry-run      # Preview what would be done
```

### Testing & Validation

```bash
# Test shell configuration syntax
zsh -n ~/.zshrc

# Profile shell startup performance
time zsh -i -c exit

# Test in isolated environment
zsh -f  # Start clean shell, then source specific configs

# Make scripts executable
./scripts/make-executable.sh
```

### Development Workflow

```bash
# Back up before modifications
git-save-state
git add -A && git commit -m "Backup before modifications"

# Install Homebrew packages
brew bundle --file=Brewfile

# Source changes without restart
source ~/.zshrc
```

## Architecture Overview

### Directory Structure Philosophy

The system follows a **modular, fail-safe architecture** where:
- Each component is independently loadable and testable
- Configurations are conditionally loaded only when tools are available
- All scripts use consistent error handling via `scripts/lib/logging.sh`
- Sensitive data lives in `.env.local` (gitignored)

### Core Components

**Shell Configuration** (`shell/zsh/`):
- `.zshenv`: Minimal environment setup, sources first
- `.zprofile`: Login shell configuration
- `.zshrc`: Interactive shell setup, loads Oh-My-ZSH + modules
- `config/*.zsh`: Modular configs (aliases, exports, keybindings, fabric)
- `functions/`: Auto-loaded shell functions (backup, extract, mkcd)

**Installation System** (`scripts/`):
- `bootstrap.sh`: First-run setup (Homebrew, Command Line Tools, Oh-My-ZSH)
- `install.sh`: Creates symlinks from dotfiles to home directory
- `init-all.sh`: Master orchestration script for environment initialization
- `lib/logging.sh`: Shared logging functions with colored output

**Initialization Scripts** (`scripts/init/`):
Execute in order, each handles a specific aspect of development environment:
1. `01-system-performance.sh`: File limits, Docker optimization, monitoring
2. `02-workspace-structure.sh`: Project directories and templates
3. `03-network-diagnostics.sh`: Network troubleshooting profiles
4. `04-git-workspace.sh`: Repository state management (save/restore working context)
5. `05-ssh-setup.sh`: Key generation and SSH configuration
6. (Note: `06-database-setup.sh` mentioned in init-all.sh but not yet implemented)

**Configuration Management**:
- `git/.gitconfig`: Git configuration with enhanced features
- `tools/`: Tool-specific configurations (ASDF, SSH, etc.)
- `templates/`: Templates for new projects and env.local
- `Brewfile`: Declarative package management for Homebrew

### Design Principles from `.prompts/`

These are documented in `.prompts/system-design.md` and should be followed:

1. **Anticipate Failures**: Network issues, missing dependencies expected
2. **Optimize for Speed**: Pre-configure, lazy load, minimize setup time
3. **Preserve Working Context**: Save/restore entire dev state, not just configs
4. **Security First**: Secrets in `.env.local`, secure defaults, proper permissions
5. **Developer Experience**: Complex tasks as one-liners, automated workflows

## Critical Patterns

### Script Structure Template

Every new init script MUST follow this pattern (see `.prompts/modification-guide.md`):

```bash
#!/usr/bin/env bash
# Script Purpose
#
# REASONING: Detailed explanation of why this exists
# and what problems it solves

set -euo pipefail

# Import logging functions
source "$(dirname "$0")/../lib/logging.sh" 2>/dev/null || {
    info() { echo "[INFO] $1"; }
    success() { echo "[SUCCESS] $1"; }
    warning() { echo "[WARNING] $1"; }
    error() { echo "[ERROR] $1"; exit 1; }
}

main() {
    info "Starting..."
    # Implementation with clear sections
    success "Complete!"
}

main "$@"
```

### Conditional Tool Loading

Shell configs MUST check tool availability before setup:

```bash
# In shell/zsh/config/*.zsh
if command -v toolname &>/dev/null; then
    export TOOLNAME_CONFIG="$HOME/.toolname"
    # Additional setup
fi
```

### Symlink Creation

The `install.sh` script uses a consistent pattern:
1. Backup existing files (non-symlinks) with timestamp
2. Remove existing symlinks
3. Create parent directories as needed
4. Create new symlink from dotfiles to home directory

### Logging Standards

Use logging functions from `lib/logging.sh`:
- `info "message"`: Informational (blue)
- `success "message"`: Success (green)
- `warning "message"`: Warning (yellow)
- `error "message"`: Error (red), exits
- `section "Header"`: Section divider (cyan)
- `confirm "prompt" "y/n"`: User confirmation

## Shell Configuration Loading Order

1. `.zshenv` (always, first)
2. `.zprofile` (login shells)
3. `.zshrc` (interactive):
   - Oh-My-ZSH initialization
   - History and directory navigation settings
   - Load all `config/*.zsh` modules
   - Auto-load all `functions/*`
   - Conditional tool integrations (Atuin, Zoxide)

Performance target: Under 200ms startup time via lazy loading.

## Adding New Components

### New Shell Function

Location: `shell/zsh/functions/function-name`
- Must include REASONING comment
- Must validate inputs
- Must check tool availability with `command -v`
- Auto-loaded via fpath

### New Alias

Location: `shell/zsh/config/aliases.zsh`
- Group by category with comment header
- Include REASONING for non-obvious aliases

### New Tool Configuration

1. Add config to `tools/toolname/`
2. Add symlink in `install.sh`
3. Add conditional loading in `shell/zsh/config/tools.zsh` or relevant config file
4. Add to `Brewfile` if installable via Homebrew

### New Init Script

1. Create `scripts/init/0X-name.sh` following script template
2. Add to `init_scripts` array in `init-all.sh`
3. Ensure idempotency (safe to run multiple times)
4. Include comprehensive REASONING comment

## Important Files

- `.prompts/system-design.md`: Architecture philosophy and design decisions
- `.prompts/modification-guide.md`: Detailed guide for safe modifications
- `scripts/lib/logging.sh`: Shared logging utilities for all scripts
- `templates/env.local.template`: Template for secrets (user copies to `.env.local`)
- `Brewfile`: Complete list of Homebrew packages

## Tool Integration

**Package Management**: Homebrew with `Brewfile` for declarative installs
**Version Management**: ASDF (single tool for Node, Ruby, Python, etc.)
**History**: Atuin for enhanced, searchable shell history
**Navigation**: Zoxide for smart directory jumping
**AI Integration**: Fabric with 150+ patterns (see `shell/zsh/config/fabric.zsh`)
**Git**: Custom functions for workspace state management
**Containers**: Docker and OrbStack configurations

## Troubleshooting

Check `.prompts/troubleshooting/common-issues.md` for common problems.

Key debugging commands:
- `zsh -xvf 2>&1 | ts -i "%.s" > startup.log`: Profile shell startup
- `echo $fpath`: Check function load paths
- `functions | grep name`: Check if function loaded
- Check `~/.dotfiles-backup/` for automatic backups
