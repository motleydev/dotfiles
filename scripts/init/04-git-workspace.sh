#!/usr/bin/env bash
# Git Workspace State Management Script
#
# REASONING: When moving to a new machine, you don't just need your dotfiles -
# you need to recreate your entire working state. This includes:
# - Which repos you were working on
# - What branches they were on
# - Whether you had uncommitted changes
# - The exact commit state for reproducibility
# This script saves and restores that state, preventing lost work and context.
#
# Author: Jesse Martin Dotfiles
# Date: 2024

set -euo pipefail

# Import logging functions
source "$(dirname "$0")/../lib/logging.sh" 2>/dev/null || {
    info() { echo "[INFO] $1"; }
    success() { echo "[SUCCESS] $1"; }
    warning() { echo "[WARNING] $1"; }
    error() { echo "[ERROR] $1"; exit 1; }
}

info "Setting up git workspace state management..."

# ==============================================================================
# Git State Management Functions
# ==============================================================================
# REASONING: Git repos are scattered across your filesystem. When setting up
# a new machine, you need to know:
# 1. What repos you had (memory is unreliable)
# 2. What state they were in (branches, commits)
# 3. What work was in progress (uncommitted changes)
# This system captures all of that automatically.

create_git_state_functions() {
    info "Creating git state management functions..."
    
    mkdir -p "$HOME/.local/bin"
    
    # Save git workspace state
    cat > "$HOME/.local/bin/git-save-state" << 'EOF'
#!/usr/bin/env bash
# Save current state of all git repositories

set -euo pipefail

OUTPUT_FILE="${1:-$HOME/.config/git-workspace-state.json}"
TEMP_FILE=$(mktemp)

echo "🔍 Scanning for git repositories..."

# Create JSON header
cat > "$TEMP_FILE" << 'JSON'
{
  "version": "1.0",
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "machine": "$(hostname)",
  "repositories": [
JSON
sed -i '' "s/\$(date -u +%Y-%m-%dT%H:%M:%SZ)/$(date -u +%Y-%m-%dT%H:%M:%SZ)/" "$TEMP_FILE"
sed -i '' "s/\$(hostname)/$(hostname)/" "$TEMP_FILE"

# Find all git repositories
# REASONING: We search common locations but allow customization via
# GIT_SCAN_DIRS environment variable for non-standard setups
SCAN_DIRS="${GIT_SCAN_DIRS:-$HOME/Development $HOME/Projects $HOME/work $HOME/personal}"
FIRST_REPO=true

for scan_dir in $SCAN_DIRS; do
    [[ -d "$scan_dir" ]] || continue
    
    find "$scan_dir" -name .git -type d -prune 2>/dev/null | while read gitdir; do
        repo_path=$(dirname "$gitdir")
        cd "$repo_path" || continue
        
        # Skip if not a valid git repo
        git rev-parse --git-dir &>/dev/null || continue
        
        # Add comma if not first repo
        if [[ "$FIRST_REPO" == "false" ]]; then
            echo "," >> "$TEMP_FILE"
        fi
        FIRST_REPO=false
        
        # Get repository information
        # REASONING: We capture everything needed to recreate the exact state
        repo_name=$(basename "$repo_path")
        repo_relative=$(realpath --relative-to="$HOME" "$repo_path" 2>/dev/null || echo "$repo_path")
        current_branch=$(git symbolic-ref --short HEAD 2>/dev/null || echo "detached")
        current_commit=$(git rev-parse HEAD 2>/dev/null || echo "none")
        
        # Check for uncommitted changes
        # REASONING: Knowing about uncommitted work prevents data loss
        changes_status="clean"
        changes_count=0
        if [[ -n $(git status --porcelain) ]]; then
            changes_status="dirty"
            changes_count=$(git status --porcelain | wc -l | tr -d ' ')
        fi
        
        # Get remote information
        # REASONING: Need remotes to clone on new machine
        remote_url=$(git config --get remote.origin.url 2>/dev/null || echo "none")
        
        # Check if current branch exists on remote
        # REASONING: Local-only branches need special handling
        remote_branch_exists="false"
        if git ls-remote --heads origin "$current_branch" 2>/dev/null | grep -q "$current_branch"; then
            remote_branch_exists="true"
        fi
        
        # Get stash count
        # REASONING: Stashes are often forgotten but contain important work
        stash_count=$(git stash list 2>/dev/null | wc -l | tr -d ' ')
        
        # Get last commit info
        last_commit_date=$(git log -1 --format=%cd --date=iso 2>/dev/null || echo "none")
        last_commit_message=$(git log -1 --format=%s 2>/dev/null || echo "none")
        
        # Output JSON object for this repo
        cat >> "$TEMP_FILE" << REPO_JSON
    {
      "name": "$repo_name",
      "path": "$repo_relative",
      "absolute_path": "$repo_path",
      "remote_url": "$remote_url",
      "current_branch": "$current_branch",
      "current_commit": "$current_commit",
      "remote_branch_exists": $remote_branch_exists,
      "status": "$changes_status",
      "uncommitted_changes": $changes_count,
      "stash_count": $stash_count,
      "last_commit_date": "$last_commit_date",
      "last_commit_message": "$last_commit_message"
    }
REPO_JSON
    done
done

# Close JSON
echo "" >> "$TEMP_FILE"
echo "  ]" >> "$TEMP_FILE"
echo "}" >> "$TEMP_FILE"

# Validate and format JSON
if command -v jq &>/dev/null; then
    jq . "$TEMP_FILE" > "$OUTPUT_FILE"
else
    mv "$TEMP_FILE" "$OUTPUT_FILE"
fi

rm -f "$TEMP_FILE"

# Summary
repo_count=$(grep -c '"name":' "$OUTPUT_FILE" || echo "0")
dirty_count=$(grep -c '"status": "dirty"' "$OUTPUT_FILE" || echo "0")

echo "✅ Saved state of $repo_count repositories"
[[ $dirty_count -gt 0 ]] && echo "⚠️  $dirty_count repositories have uncommitted changes"
echo "📄 State saved to: $OUTPUT_FILE"
EOF
    chmod +x "$HOME/.local/bin/git-save-state"
    
    # Restore git workspace state
    cat > "$HOME/.local/bin/git-restore-state" << 'EOF'
#!/usr/bin/env bash
# Restore git repositories from saved state

set -euo pipefail

STATE_FILE="${1:-$HOME/.config/git-workspace-state.json}"
DRY_RUN="${2:-false}"

if [[ ! -f "$STATE_FILE" ]]; then
    echo "❌ State file not found: $STATE_FILE"
    exit 1
fi

echo "📄 Restoring from: $STATE_FILE"

# Parse JSON (works with or without jq)
# REASONING: jq might not be installed on new machine
if command -v jq &>/dev/null; then
    repos=$(jq -r '.repositories[] | @json' "$STATE_FILE")
else
    # Fallback to grep/sed parsing
    repos=$(grep -A10 '"name":' "$STATE_FILE" | grep -B10 '}' | tr '\n' ' ' | sed 's/},/}|/g' | tr '|' '\n')
fi

echo "$repos" | while IFS= read -r repo_json; do
    [[ -z "$repo_json" ]] && continue
    
    # Extract fields
    if command -v jq &>/dev/null; then
        repo_data=$(echo "$repo_json" | jq -r '.')
        name=$(echo "$repo_data" | jq -r '.name')
        path=$(echo "$repo_data" | jq -r '.path')
        remote_url=$(echo "$repo_data" | jq -r '.remote_url')
        branch=$(echo "$repo_data" | jq -r '.current_branch')
        commit=$(echo "$repo_data" | jq -r '.current_commit')
        status=$(echo "$repo_data" | jq -r '.status')
        changes=$(echo "$repo_data" | jq -r '.uncommitted_changes')
    else
        # Fallback parsing
        name=$(echo "$repo_json" | sed -n 's/.*"name": *"\([^"]*\)".*/\1/p')
        path=$(echo "$repo_json" | sed -n 's/.*"path": *"\([^"]*\)".*/\1/p')
        remote_url=$(echo "$repo_json" | sed -n 's/.*"remote_url": *"\([^"]*\)".*/\1/p')
        branch=$(echo "$repo_json" | sed -n 's/.*"current_branch": *"\([^"]*\)".*/\1/p')
        status=$(echo "$repo_json" | sed -n 's/.*"status": *"\([^"]*\)".*/\1/p')
    fi
    
    # Skip if no remote URL
    if [[ "$remote_url" == "none" ]]; then
        echo "⏭️  Skipping $name (no remote URL)"
        continue
    fi
    
    # Determine target directory
    target_dir="$HOME/$path"
    
    echo ""
    echo "📦 Repository: $name"
    echo "   Path: $target_dir"
    echo "   Remote: $remote_url"
    
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "   [DRY RUN] Would clone to $target_dir"
        continue
    fi
    
    # Clone if doesn't exist
    if [[ ! -d "$target_dir/.git" ]]; then
        echo "   Cloning..."
        mkdir -p "$(dirname "$target_dir")"
        if git clone "$remote_url" "$target_dir"; then
            echo "   ✅ Cloned successfully"
        else
            echo "   ❌ Clone failed"
            continue
        fi
    else
        echo "   ✅ Already exists"
    fi
    
    # Checkout correct branch
    cd "$target_dir"
    
    # Fetch latest
    echo "   Fetching latest..."
    git fetch --all --quiet
    
    # Checkout branch
    if [[ "$branch" != "detached" ]]; then
        if git show-ref --verify --quiet "refs/heads/$branch"; then
            git checkout "$branch" --quiet
            echo "   ✅ Checked out branch: $branch"
        else
            # Try to create branch from remote
            if git show-ref --verify --quiet "refs/remotes/origin/$branch"; then
                git checkout -b "$branch" "origin/$branch" --quiet
                echo "   ✅ Created and checked out branch: $branch"
            else
                echo "   ⚠️  Branch $branch not found"
            fi
        fi
    fi
    
    # Warn about uncommitted changes
    if [[ "$status" == "dirty" ]]; then
        echo "   ⚠️  Warning: Original had $changes uncommitted changes"
    fi
done

echo ""
echo "✅ Restoration complete!"
echo ""
echo "Note: Uncommitted changes from the original machine were not restored."
echo "Check the warnings above and recover any important work manually."
EOF
    chmod +x "$HOME/.local/bin/git-restore-state"
    
    success "Git state management scripts created"
}

# ==============================================================================
# Git Workspace Helper Functions
# ==============================================================================
# REASONING: Beyond just saving/restoring, we need quick ways to understand
# and navigate our git workspace. These functions provide that visibility.

create_git_workspace_helpers() {
    info "Adding git workspace helper functions..."
    
    cat >> ~/.zshrc << 'EOF'

# Git workspace helpers added by dotfiles
# REASONING: Quick visibility into your git repos saves time

# Show status of all git repos
git-status-all() {
    echo "📊 Git Repository Status Overview"
    echo "================================"
    echo ""
    
    local dirty_repos=0
    local total_repos=0
    
    # REASONING: Common locations, but customizable
    local scan_dirs="${GIT_SCAN_DIRS:-$HOME/Development $HOME/Projects}"
    
    for scan_dir in $scan_dirs; do
        [[ -d "$scan_dir" ]] || continue
        
        find "$scan_dir" -name .git -type d -prune 2>/dev/null | while read gitdir; do
            local repo=$(dirname "$gitdir")
            cd "$repo" || continue
            
            ((total_repos++))
            
            local repo_name=$(basename "$repo")
            local branch=$(git symbolic-ref --short HEAD 2>/dev/null || echo "detached")
            local status="clean"
            
            if [[ -n $(git status --porcelain) ]]; then
                status="dirty"
                ((dirty_repos++))
            fi
            
            # Check if ahead/behind remote
            local remote_status=""
            if git rev-parse --verify "origin/$branch" &>/dev/null; then
                local ahead=$(git rev-list --count "origin/$branch".."$branch" 2>/dev/null || echo "0")
                local behind=$(git rev-list --count "$branch".."origin/$branch" 2>/dev/null || echo "0")
                
                if [[ "$ahead" -gt 0 ]] || [[ "$behind" -gt 0 ]]; then
                    remote_status=" (↑$ahead ↓$behind)"
                fi
            fi
            
            # Format output with colors
            if [[ "$status" == "dirty" ]]; then
                echo "❌ $repo_name [$branch]$remote_status - uncommitted changes"
            elif [[ -n "$remote_status" ]]; then
                echo "⚠️  $repo_name [$branch]$remote_status"
            else
                echo "✅ $repo_name [$branch]"
            fi
        done
    done
    
    echo ""
    echo "Total: $total_repos repositories"
    [[ $dirty_repos -gt 0 ]] && echo "Warning: $dirty_repos with uncommitted changes"
}

# Find repos with uncommitted changes
git-find-dirty() {
    echo "🔍 Repositories with uncommitted changes:"
    echo "========================================"
    
    local scan_dirs="${GIT_SCAN_DIRS:-$HOME/Development $HOME/Projects}"
    
    for scan_dir in $scan_dirs; do
        [[ -d "$scan_dir" ]] || continue
        
        find "$scan_dir" -name .git -type d -prune 2>/dev/null | while read gitdir; do
            local repo=$(dirname "$gitdir")
            cd "$repo" || continue
            
            if [[ -n $(git status --porcelain) ]]; then
                echo ""
                echo "📁 $repo"
                git status --short
            fi
        done
    done
}

# Fetch all repos
git-fetch-all() {
    echo "🔄 Fetching all repositories..."
    echo "=============================="
    
    local scan_dirs="${GIT_SCAN_DIRS:-$HOME/Development $HOME/Projects}"
    local count=0
    
    for scan_dir in $scan_dirs; do
        [[ -d "$scan_dir" ]] || continue
        
        find "$scan_dir" -name .git -type d -prune 2>/dev/null | while read gitdir; do
            local repo=$(dirname "$gitdir")
            cd "$repo" || continue
            
            ((count++))
            echo -n "Fetching $(basename "$repo")... "
            
            if git fetch --all --quiet 2>/dev/null; then
                echo "✅"
            else
                echo "❌"
            fi
        done
    done
    
    echo ""
    echo "✅ Fetched $count repositories"
}

# Interactive repo switcher
# REASONING: Quick navigation between repos improves flow
git-switch() {
    local selected
    local scan_dirs="${GIT_SCAN_DIRS:-$HOME/Development $HOME/Projects}"
    
    # Build list of repos with their status
    local repos=()
    for scan_dir in $scan_dirs; do
        [[ -d "$scan_dir" ]] || continue
        
        while IFS= read -r gitdir; do
            local repo=$(dirname "$gitdir")
            local repo_name=$(basename "$repo")
            local branch=$(cd "$repo" && git symbolic-ref --short HEAD 2>/dev/null || echo "detached")
            local status="clean"
            
            if [[ -n $(cd "$repo" && git status --porcelain) ]]; then
                status="dirty"
            fi
            
            repos+=("$repo_name [$branch] $status|$repo")
        done < <(find "$scan_dir" -name .git -type d -prune 2>/dev/null)
    done
    
    # Use fzf for selection
    selected=$(printf '%s\n' "${repos[@]}" | \
               column -t -s '|' | \
               fzf --height=40% --layout=reverse --prompt="Select repository: " | \
               awk -F'|' '{print $2}' | \
               xargs)
    
    if [[ -n "$selected" ]]; then
        cd "$selected"
        echo "📁 Switched to: $selected"
        git status
    fi
}

# Quick commit all changes
# REASONING: Sometimes you just need to save everything quickly
git-checkpoint() {
    local message="${1:-Checkpoint: $(date +%Y-%m-%d\ %H:%M:%S)}"
    
    if [[ -z $(git status --porcelain) ]]; then
        echo "✅ Nothing to commit"
        return 0
    fi
    
    echo "📸 Creating checkpoint commit..."
    git add -A
    git commit -m "$message"
    echo "✅ Checkpoint created: $message"
}

# Archive old branches
# REASONING: Branches accumulate over time. Archiving keeps things clean
# while preserving history.
git-archive-branches() {
    echo "🗄️  Archiving old branches..."
    
    # Get branches that are fully merged
    local merged_branches=$(git branch --merged main 2>/dev/null | grep -v -E '^\*|main|master|develop')
    
    if [[ -z "$merged_branches" ]]; then
        echo "No branches to archive"
        return 0
    fi
    
    echo "Branches to archive:"
    echo "$merged_branches"
    echo ""
    read -p "Continue? (y/n) " -n 1 -r
    echo
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # Create archive tags
        echo "$merged_branches" | while read -r branch; do
            branch=$(echo "$branch" | xargs)  # Trim whitespace
            tag_name="archive/$(date +%Y%m%d)/$branch"
            
            echo "Archiving $branch as $tag_name"
            git tag "$tag_name" "$branch"
            git branch -d "$branch"
        done
        
        echo "✅ Branches archived as tags"
        echo "Push tags with: git push --tags"
    fi
}
EOF
    
    success "Git workspace helpers added to shell"
}

# ==============================================================================
# Git Configuration Optimization
# ==============================================================================
# REASONING: Git can be slow on large repos or with many submodules. These
# optimizations improve performance and usability.

create_git_optimizations() {
    info "Creating git performance optimizations..."
    
    cat > "$HOME/.local/bin/git-optimize" << 'EOF'
#!/usr/bin/env bash
# Optimize git configuration for better performance

echo "⚡ Optimizing git configuration..."

# Global performance settings
# REASONING: These settings significantly improve performance on large repos

# Enable parallel index preload for operations like git diff
git config --global core.preloadindex true

# Enable multi-threaded delta compression
git config --global pack.threads "0"  # 0 = use all CPU cores

# Increase HTTP buffer size for better clone performance
git config --global http.postBuffer 524288000  # 500 MB

# Enable protocol v2 for better network performance
git config --global protocol.version 2

# Cache file system operations
git config --global core.fscache true

# Untracked cache speeds up git status
git config --global core.untrackedCache true

# Split index can improve performance on large repos
git config --global core.splitIndex true

# Enable commit graph for faster log operations
git config --global core.commitGraph true
git config --global gc.writeCommitGraph true

# Optimize git gc settings
git config --global gc.auto 256
git config --global gc.autopacklimit 16

# Better diff algorithm
git config --global diff.algorithm histogram

# Rename detection limit
git config --global diff.renameLimit 3000

# Enable long path support (Windows)
git config --global core.longpaths true

# Per-repository optimizations
if [[ -d .git ]]; then
    echo ""
    echo "Optimizing current repository..."
    
    # Build commit graph
    git commit-graph write --reachable
    
    # Enable filesystem monitor if available
    if command -v fsmonitor-watchman &>/dev/null; then
        git config core.fsmonitor fsmonitor-watchman
        echo "✅ Enabled filesystem monitor"
    fi
    
    # Run maintenance
    git maintenance start
fi

echo "✅ Git optimization complete!"
echo ""
echo "Additional manual optimizations:"
echo "  - For large files: git lfs install"
echo "  - For many submodules: git config submodule.fetchJobs 8"
echo "  - For slow network: git config http.lowSpeedLimit 1000"
EOF
    chmod +x "$HOME/.local/bin/git-optimize"
    
    success "Git optimization script created"
}

# ==============================================================================
# Automated Backup of Work in Progress
# ==============================================================================
# REASONING: Uncommitted work is easily lost when switching machines or in
# case of hardware failure. This creates automatic WIP branches.

create_wip_backup() {
    info "Creating work-in-progress backup system..."
    
    cat > "$HOME/.local/bin/git-backup-wip" << 'EOF'
#!/usr/bin/env bash
# Backup all work in progress across repositories

echo "💾 Backing up work in progress..."

BACKUP_BRANCH_PREFIX="wip-backup"
BACKUP_DATE=$(date +%Y%m%d-%H%M%S)
BACKED_UP=0

# Scan all repos
scan_dirs="${GIT_SCAN_DIRS:-$HOME/Development $HOME/Projects}"

for scan_dir in $scan_dirs; do
    [[ -d "$scan_dir" ]] || continue
    
    find "$scan_dir" -name .git -type d -prune 2>/dev/null | while read gitdir; do
        repo=$(dirname "$gitdir")
        cd "$repo" || continue
        
        # Skip if no changes
        if [[ -z $(git status --porcelain) ]]; then
            continue
        fi
        
        repo_name=$(basename "$repo")
        echo ""
        echo "📦 Backing up $repo_name..."
        
        # Create WIP branch
        wip_branch="$BACKUP_BRANCH_PREFIX/$BACKUP_DATE"
        current_branch=$(git symbolic-ref --short HEAD 2>/dev/null || echo "detached")
        
        # Stash current changes
        git stash push -u -m "WIP backup: $BACKUP_DATE"
        
        # Create backup branch
        git checkout -b "$wip_branch" 2>/dev/null || git checkout "$wip_branch"
        
        # Apply and commit stash
        if git stash pop &>/dev/null; then
            git add -A
            git commit -m "WIP backup from $current_branch on $BACKUP_DATE" \
                      -m "Automated backup of work in progress" \
                      -m "Original branch: $current_branch"
            
            echo "✅ Created backup branch: $wip_branch"
            ((BACKED_UP++))
            
            # Try to push to remote
            if git remote get-url origin &>/dev/null; then
                echo "   Pushing to remote..."
                if git push -u origin "$wip_branch" 2>/dev/null; then
                    echo "   ✅ Pushed to remote"
                else
                    echo "   ⚠️  Could not push to remote (saved locally)"
                fi
            fi
        else
            echo "❌ Failed to create backup"
        fi
        
        # Return to original branch
        git checkout "$current_branch" 2>/dev/null || git checkout -
    done
done

echo ""
echo "✅ Backup complete! Backed up $BACKED_UP repositories"
echo ""
echo "To see WIP branches: git branch -a | grep wip-backup"
echo "To restore: git checkout <wip-branch>"
EOF
    chmod +x "$HOME/.local/bin/git-backup-wip"
    
    # Add periodic backup reminder
    cat >> ~/.zshrc << 'EOF'

# WIP backup reminder
# REASONING: Regular backups prevent data loss
if [[ -n "$TERM" ]]; then
    # Check if it's been more than a week since last backup
    last_backup_file="$HOME/.config/last-wip-backup"
    current_time=$(date +%s)
    
    if [[ -f "$last_backup_file" ]]; then
        last_backup=$(cat "$last_backup_file")
        time_diff=$((current_time - last_backup))
        days_diff=$((time_diff / 86400))
        
        if [[ $days_diff -gt 7 ]]; then
            echo "💡 Reminder: It's been $days_diff days since your last WIP backup"
            echo "   Run 'git-backup-wip' to backup uncommitted work"
        fi
    else
        echo "$current_time" > "$last_backup_file"
    fi
fi
EOF
    
    success "WIP backup system created"
}

# ==============================================================================
# Main Execution
# ==============================================================================

main() {
    info "Starting git workspace state management setup..."
    
    # Create config directory
    mkdir -p "$HOME/.config"
    
    # Run all setup functions
    create_git_state_functions
    create_git_workspace_helpers  
    create_git_optimizations
    create_wip_backup
    
    echo ""
    success "Git workspace state management setup complete!"
    info "Commands available:"
    echo "  - git-save-state: Save current state of all repos"
    echo "  - git-restore-state: Restore repos from saved state"
    echo "  - git-status-all: Show status of all repos"
    echo "  - git-find-dirty: Find repos with uncommitted changes"
    echo "  - git-fetch-all: Fetch all repos"
    echo "  - git-switch: Interactive repo switcher"
    echo "  - git-checkpoint: Quick commit everything"
    echo "  - git-backup-wip: Backup work in progress"
    echo "  - git-optimize: Optimize git performance"
    echo ""
    info "Run 'git-save-state' before switching machines!"
}

# Execute main function
main "$@"
