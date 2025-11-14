# Template: Adding a New Tool

## Overview
This template guides you through adding support for a new development tool to the dotfiles system.

## Steps

### 1. Analyze the Tool

Before adding, understand:
- What configuration files does it use?
- Where does it store data?
- What environment variables does it need?
- Does it have shell integration?
- What are common workflows?

### 2. Create Configuration

#### Location: `tools/TOOLNAME/`

```bash
mkdir -p tools/TOOLNAME
```

#### Example config file:
```bash
# tools/TOOLNAME/config
# TOOLNAME Configuration
# REASONING: Explain why each setting is chosen

# Performance optimizations
cache_enabled = true
parallel_workers = 4

# Developer friendly defaults
auto_format = true
verbose_errors = true
```

### 3. Add Installation

#### In `scripts/install.sh`:
```bash
# Install TOOLNAME configuration
install_toolname() {
    info "Installing TOOLNAME configuration..."
    
    # Create config directory if needed
    mkdir -p "$HOME/.config/toolname"
    
    # Link configuration
    create_symlink "$DOTFILES_DIR/tools/toolname/config" "$HOME/.config/toolname/config"
    
    # Set permissions if needed
    chmod 600 "$HOME/.config/toolname/config"
    
    success "TOOLNAME configuration installed"
}

# Add to main installation
install_toolname
```

#### In `tools/Brewfile` (if applicable):
```ruby
# Development Tools
brew "toolname"    # Brief description of tool
```

### 4. Add Shell Integration

#### Location: `shell/zsh/config/toolname.zsh`

```bash
#!/usr/bin/env zsh
# TOOLNAME shell integration
# REASONING: Explain what this integration provides

# Only load if tool is installed
if command -v toolname &>/dev/null; then
    # Environment variables
    export TOOLNAME_HOME="${TOOLNAME_HOME:-$HOME/.toolname}"
    export TOOLNAME_CONFIG="${TOOLNAME_CONFIG:-$HOME/.config/toolname}"
    
    # Add to PATH if needed
    path=($TOOLNAME_HOME/bin $path)
    
    # Initialize if required (consider lazy loading)
    # eval "$(toolname init zsh)"
    
    # Or lazy load for performance
    toolname() {
        unfunction toolname
        eval "$(command toolname init zsh)"
        toolname "$@"
    }
    
    # Aliases
    alias tn='toolname'
    alias tns='toolname status'
    
    # Helper functions
    toolname-update() {
        echo "Updating TOOLNAME..."
        toolname self-update
        toolname plugin update --all
    }
fi
```

### 5. Add Helper Functions

#### Location: `shell/zsh/functions/toolname-helpers`

```bash
#!/usr/bin/env zsh
# TOOLNAME helper functions

# Quick project initialization
toolname-init() {
    local project_type="${1:-default}"
    local project_name="${2:-$(basename $(pwd))}"
    
    echo "Initializing TOOLNAME project: $project_name"
    
    # Create configuration
    cat > .toolname.yml << EOF
version: 1.0
name: $project_name
type: $project_type
EOF
    
    # Run initialization
    toolname init --type "$project_type"
    
    echo "✅ TOOLNAME project initialized"
}

# Status check across projects
toolname-status-all() {
    echo "TOOLNAME Project Status"
    echo "====================="
    
    local scan_dirs="${TOOLNAME_SCAN_DIRS:-$HOME/Development}"
    
    for dir in $scan_dirs; do
        find "$dir" -name ".toolname.yml" -type f 2>/dev/null | while read config; do
            local project_dir=$(dirname "$config")
            echo ""
            echo "📁 $project_dir"
            (cd "$project_dir" && toolname status)
        done
    done
}
```

### 6. Create Initialization Script (if complex)

#### Location: `scripts/tools/install-toolname.sh`

```bash
#!/usr/bin/env bash
# Install and configure TOOLNAME
#
# REASONING: Explain why TOOLNAME needs special installation

set -euo pipefail

# Import logging
source "$(dirname "$0")/../lib/logging.sh" 2>/dev/null || {
    info() { echo "[INFO] $1"; }
    success() { echo "[SUCCESS] $1"; }
    warning() { echo "[WARNING] $1"; }
    error() { echo "[ERROR] $1"; exit 1; }
}

install_toolname() {
    info "Installing TOOLNAME..."
    
    # Install via package manager
    if command -v brew &>/dev/null; then
        brew install toolname
    elif command -v apt &>/dev/null; then
        sudo apt install toolname
    else
        error "No supported package manager found"
    fi
    
    # Download additional components
    info "Downloading TOOLNAME plugins..."
    toolname plugin install recommended
    
    # Configure
    info "Configuring TOOLNAME..."
    toolname config set cache.enabled true
    toolname config set ui.color auto
    
    success "TOOLNAME installed and configured"
}

# Verify installation
verify_toolname() {
    if command -v toolname &>/dev/null; then
        local version=$(toolname --version)
        success "TOOLNAME installed: $version"
        return 0
    else
        error "TOOLNAME installation failed"
        return 1
    fi
}

main() {
    info "Starting TOOLNAME setup..."
    
    install_toolname
    verify_toolname
    
    echo ""
    success "TOOLNAME setup complete!"
    info "Next steps:"
    echo "  - Configure API keys in ~/.config/toolname/config"
    echo "  - Run 'toolname-init' to start a new project"
    echo "  - See 'toolname --help' for more commands"
}

# Execute main
main "$@"
```

### 7. Document the Integration

#### Add to `.prompts/component-prompts/toolname.md`:

```markdown
# TOOLNAME Integration

## Purpose
[Describe what TOOLNAME does and why it's included]

## Configuration
- Config file: `~/.config/toolname/config`
- Data directory: `~/.toolname/`
- Cache: `~/.cache/toolname/`

## Key Features
- [Feature 1]
- [Feature 2]

## Common Commands
```bash
# Initialize new project
toolname-init

# Check status
toolname status

# Update
toolname-update
```

## Troubleshooting
[Common issues and solutions]
```

### 8. Test the Integration

```bash
# Test installation
./scripts/tools/install-toolname.sh

# Test shell integration
source ~/.zshrc
which toolname
toolname --version

# Test helper functions
toolname-init test-project
```

### 9. Update Documentation

#### In main README:
```markdown
### TOOLNAME
- Configuration: Optimized for development
- Shell integration: Aliases and helpers
- Quick start: `toolname-init`
```

## Checklist

- [ ] Configuration files created
- [ ] Installation script updated
- [ ] Shell integration added
- [ ] Helper functions created
- [ ] Brewfile updated (if applicable)
- [ ] Documentation added
- [ ] Tested on fresh system
- [ ] Performance impact measured
- [ ] Cross-platform compatibility checked

## Example: Adding Terraform

```bash
# 1. Create config
mkdir -p tools/terraform
cat > tools/terraform/.terraformrc << 'EOF'
plugin_cache_dir = "$HOME/.terraform.d/plugin-cache"
disable_checkpoint = true
EOF

# 2. Shell integration
cat > shell/zsh/config/terraform.zsh << 'EOF'
if command -v terraform &>/dev/null; then
    alias tf='terraform'
    alias tfi='terraform init'
    alias tfp='terraform plan'
    alias tfa='terraform apply'
    
    # Auto-format on save
    alias tfmt='terraform fmt -recursive'
fi
EOF

# 3. Helper function
cat > shell/zsh/functions/tf-workspace << 'EOF'
# Switch Terraform workspace
tf-workspace() {
    local workspace="${1:-}"
    if [[ -z "$workspace" ]]; then
        terraform workspace list
    else
        terraform workspace select "$workspace" || \
        terraform workspace new "$workspace"
    fi
}
EOF
```

## Notes

- Always check if tool exists before loading
- Consider performance impact
- Provide sensible defaults
- Document unusual choices
- Make it easy to disable
