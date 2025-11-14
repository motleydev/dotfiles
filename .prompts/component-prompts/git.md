# Git Configuration and Workspace Management Prompts

## Purpose
Git is central to development workflow. This configuration provides:
- Optimized settings for performance and usability
- Workspace state management for machine transitions
- Helper functions for common workflows
- Security and best practices

## Design Principles

1. **Preserve Work** - Never lose uncommitted changes or work context
2. **Optimize Workflow** - Common tasks should be one command
3. **Cross-Repository** - Manage multiple repos efficiently
4. **Security First** - Sign commits, verify remotes, protect branches

## Key Components

### Git Configuration (.gitconfig)
- User settings and identity
- Performance optimizations
- Helpful aliases
- Tool integrations
- Conditional includes for work/personal

### Workspace State Management
- Save complete repository state
- Track uncommitted changes
- Record branch positions
- Enable quick restoration

### Helper Functions
- Status across all repos
- Batch operations
- Quick navigation
- Automated backups

## Critical Features

### State Preservation
```bash
# Before switching machines
git-save-state

# On new machine
git-restore-state

# Regular backups
git-backup-wip
```

### Repository Discovery
The system scans these directories by default:
- `$HOME/Development`
- `$HOME/Projects`
- Custom paths via `GIT_SCAN_DIRS`

### Performance Optimizations
- Parallel index preload
- Commit graph generation
- Untracked cache
- Protocol v2

## Adding New Features

### New Git Alias
```gitconfig
# Location: git/.gitconfig
[alias]
    # REASONING: Explain what this does and why
    new-alias = command --with --options
```

### New Workspace Function
```bash
# Location: shell/zsh/functions/git-*
# REASONING: Explain the use case

git-new-function() {
    # Validate environment
    if ! command -v git &>/dev/null; then
        echo "Git not installed"
        return 1
    fi
    
    # Scan repositories
    local scan_dirs="${GIT_SCAN_DIRS:-$HOME/Development}"
    
    # Process each repo
    find $scan_dirs -name .git -type d | while read gitdir; do
        local repo=$(dirname "$gitdir")
        (
            cd "$repo"
            # Do something
        )
    done
}
```

## Common Patterns

### Repository Iteration
```bash
# Safe iteration over all repos
for scan_dir in ${GIT_SCAN_DIRS:-$HOME/Development}; do
    [[ -d "$scan_dir" ]] || continue
    
    find "$scan_dir" -name .git -type d -prune | while read gitdir; do
        local repo=$(dirname "$gitdir")
        (
            cd "$repo" || continue
            # Operations in subshell for safety
        )
    done
done
```

### State Detection
```bash
# Check if repo is dirty
if [[ -n $(git status --porcelain) ]]; then
    echo "Uncommitted changes"
fi

# Check if ahead/behind
local ahead=$(git rev-list --count origin/main..HEAD)
local behind=$(git rev-list --count HEAD..origin/main)
```

### Safe Operations
```bash
# Always fetch before comparing
git fetch --all --quiet

# Create branch only if doesn't exist
git show-ref --verify --quiet refs/heads/branch-name || \
    git checkout -b branch-name

# Stash with description
git stash push -u -m "WIP: $(date +%Y-%m-%d) - Description"
```

## Security Considerations

### Commit Signing
```gitconfig
[user]
    signingkey = YOUR_KEY_ID
[commit]
    gpgsign = true
```

### Branch Protection
```bash
# Prevent force push to main
git config branch.main.pushRemote no_push
```

### Remote Verification
```bash
# Verify remote URL before operations
if ! git remote get-url origin | grep -q "github.com"; then
    echo "Unexpected remote"
    exit 1
fi
```

## Troubleshooting

### State File Issues
```bash
# Validate JSON
jq . ~/.config/git-workspace-state.json

# Repair corrupted state
git-save-state > ~/.config/git-workspace-state.json.new
mv ~/.config/git-workspace-state.json.new ~/.config/git-workspace-state.json
```

### Performance Problems
```bash
# Optimize repository
git gc --aggressive
git repack -Ad
git prune

# Enable performance features
git config core.preloadIndex true
git config core.fscache true
```

### Workspace Scanning
```bash
# Debug scanning
GIT_SCAN_DIRS="/custom/path" git-status-all

# Exclude directories
find $dir -name .git -type d -prune \
    -not -path "*/node_modules/*" \
    -not -path "*/.venv/*"
```

## Best Practices

1. **Always Save State Before Major Changes**
   ```bash
   git-save-state
   git-backup-wip
   ```

2. **Use Descriptive Branch Names**
   ```bash
   feature/add-user-auth
   bugfix/fix-memory-leak
   chore/update-dependencies
   ```

3. **Regular Maintenance**
   ```bash
   # Weekly cleanup
   git-archive-branches
   git gc
   ```

4. **Commit Message Format**
   ```
   type(scope): Subject line
   
   Longer explanation if needed.
   
   REASONING: Why this change was necessary
   
   Fixes: #123
   ```

## Integration Points

### With Shell
- Aliases loaded from `aliases.zsh`
- Functions in `shell/zsh/functions/`
- Git prompt in Oh-My-ZSH

### With SSH
- Uses SSH keys for authentication
- Respects SSH config for hosts
- Falls back to HTTPS if SSH fails

### With Editors
- Global `.gitignore`
- Editor-specific configs
- Commit message templates

## Advanced Usage

### Batch Operations
```bash
# Update all repos
git-fetch-all

# Backup all WIP
git-backup-wip

# Clean all repos
git-all "git clean -fd"
```

### Custom Workflows
```bash
# Start feature
git checkout -b feature/name
git push -u origin feature/name

# Finish feature
git checkout main
git merge --no-ff feature/name
git branch -d feature/name
git push origin --delete feature/name
```

### Repository Templates
```bash
# Create with template
git init --template=$HOME/.git-templates

# Apply to existing
git config init.templateDir $HOME/.git-templates
```
