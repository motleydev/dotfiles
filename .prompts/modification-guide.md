# Dotfiles Modification Guide

## Before You Modify

1. **Backup Current State**
   ```bash
   git-save-state
   git add -A && git commit -m "Backup before modifications"
   ```

2. **Understand the Impact**
   - Which components will be affected?
   - Are there any dependencies?
   - Will this work on all platforms?

3. **Test Your Changes**
   - Use a test shell: `zsh -f` then source your changes
   - Test in a Docker container if possible
   - Verify on both macOS and Linux if cross-platform

## Modification Patterns

### Adding a New Shell Function

```bash
# Location: shell/zsh/functions/your-function
# REASONING: Explain why this function is needed and what it does

your-function() {
    # Validate inputs
    if [[ -z "$1" ]]; then
        echo "Usage: your-function <arg>"
        return 1
    fi
    
    # Main logic with error handling
    if command -v required-tool &>/dev/null; then
        # Do something
        echo "✅ Success"
    else
        echo "❌ required-tool not found"
        return 1
    fi
}
```

### Adding a New Alias

```bash
# Location: shell/zsh/config/aliases.zsh
# REASONING: Explain what this alias does and why it's useful

# Category comment
alias short='long-command --with --options'
```

### Adding a New Tool Configuration

1. Create tool config file:
   ```bash
   # Location: tools/toolname/config
   ```

2. Add to installation script:
   ```bash
   # Location: scripts/install.sh
   create_symlink "$DOTFILES_DIR/tools/toolname/config" "$HOME/.toolname"
   ```

3. Add conditional loading:
   ```bash
   # Location: shell/zsh/config/tools.zsh
   if command -v toolname &>/dev/null; then
       export TOOLNAME_CONFIG="$HOME/.toolname"
       # Any additional setup
   fi
   ```

### Adding a New Init Script

```bash
#!/usr/bin/env bash
# Script Purpose
#
# REASONING: Detailed explanation of why this initialization is needed
# and what problems it solves
#
# Author: Your Name
# Date: YYYY-MM-DD

set -euo pipefail

# Import logging functions
source "$(dirname "$0")/../lib/logging.sh" 2>/dev/null || {
    info() { echo "[INFO] $1"; }
    success() { echo "[SUCCESS] $1"; }
    warning() { echo "[WARNING] $1"; }
    error() { echo "[ERROR] $1"; exit 1; }
}

info "Starting your initialization..."

# Main function with clear sections
main() {
    # Section 1
    info "Doing first thing..."
    # Implementation
    
    # Section 2
    info "Doing second thing..."
    # Implementation
    
    success "Initialization complete!"
}

# Execute main function
main "$@"
```

## Common Modifications

### Adding to Brewfile

```ruby
# Location: tools/Brewfile
# Add in appropriate section with comment
brew "toolname"    # Brief description
```

### Adding Environment Variables

```bash
# Location: shell/zsh/config/exports.zsh
# Or for secrets: templates/env.local.template

# Tool configuration
export TOOL_VAR="${TOOL_VAR:-default_value}"
```

### Adding Git Configuration

```gitconfig
# Location: git/.gitconfig
[section]
    option = value
```

### Adding SSH Host

```bash
# Use the helper function
ssh-add-host myserver server.example.com user 22
```

## Testing Your Modifications

### 1. Syntax Check
```bash
zsh -n ~/.zshrc  # Check for syntax errors
```

### 2. Performance Check
```bash
# Before changes
time zsh -i -c exit

# After changes
time zsh -i -c exit
```

### 3. Functionality Test
```bash
# Source in test shell
zsh -f
source path/to/modified/file
# Test your changes
```

### 4. Cross-Platform Test
```bash
# Test on Linux using Docker
docker run -it -v $PWD:/dotfiles ubuntu:latest bash
cd /dotfiles
./scripts/install.sh
```

## Best Practices

1. **Always Add Reasoning**
   - Every function, alias, and configuration should explain why it exists
   - Future you will thank present you

2. **Handle Edge Cases**
   - What if the tool isn't installed?
   - What if there's no network connection?
   - What if the file already exists?

3. **Provide Feedback**
   - Use ✅ for success
   - Use ❌ for errors
   - Use ⚠️  for warnings
   - Use 🔄 for in-progress

4. **Keep It Idempotent**
   - Running your modification multiple times should be safe
   - Check before creating, backup before modifying

5. **Document Complex Logic**
   ```bash
   # REASONING: This seemingly complex regex is needed because...
   ```

## Debugging Issues

### Shell Startup Slow
```bash
# Profile startup time
zsh -xvf 2>&1 | ts -i "%.s" > startup.log
# Look for slow sections
```

### Function Not Found
```bash
# Check if file is sourced
echo $fpath
# Check if function is loaded
functions | grep your-function
```

### Configuration Not Applied
```bash
# Check load order
zsh -o SOURCE_TRACE
# Check for errors
zsh -v
```

## Submitting Changes

1. **Test Thoroughly**
   - On your machine
   - In a clean environment
   - On different platforms if applicable

2. **Update Documentation**
   - Update relevant .prompts files
   - Update README if needed
   - Add inline comments

3. **Commit with Clear Message**
   ```bash
   git add -A
   git commit -m "feat(component): Add feature
   
   REASONING: Explain why this change is needed
   
   - Detail 1
   - Detail 2"
   ```

## Rollback Procedures

If something goes wrong:

1. **Quick Revert**
   ```bash
   git stash  # Save current changes
   git reset --hard HEAD~1  # Revert last commit
   ```

2. **Restore from Backup**
   ```bash
   git-restore-state ~/.config/git-workspace-state.json
   ```

3. **Manual Recovery**
   - Check ~/.dotfiles-backup/ for automatic backups
   - Restore specific files from git history
