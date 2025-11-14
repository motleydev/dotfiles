# Template: Creating Shell Functions

## Overview
Shell functions extend your command-line capabilities. This template helps create well-structured, reusable functions.

## Basic Function Template

```bash
#!/usr/bin/env zsh
# Function: function-name
# Purpose: Brief description of what this function does
# REASONING: Explain why this function exists and what problem it solves

function-name() {
    # Help/usage
    if [[ "$1" == "--help" ]] || [[ "$1" == "-h" ]]; then
        cat << 'USAGE'
Usage: function-name [options] <arguments>

Description of what this function does.

Options:
    -h, --help     Show this help message
    -v, --verbose  Enable verbose output
    -f, --force    Force operation without confirmation

Arguments:
    argument1      Description of first argument
    argument2      Description of second argument (optional)

Examples:
    function-name foo
    function-name --verbose foo bar
USAGE
        return 0
    fi
    
    # Parse arguments
    local verbose=false
    local force=false
    local args=()
    
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -v|--verbose)
                verbose=true
                shift
                ;;
            -f|--force)
                force=true
                shift
                ;;
            -*)
                echo "Unknown option: $1" >&2
                return 1
                ;;
            *)
                args+=("$1")
                shift
                ;;
        esac
    done
    
    # Validate required arguments
    if [[ ${#args[@]} -eq 0 ]]; then
        echo "Error: At least one argument required" >&2
        echo "Use --help for usage information" >&2
        return 1
    fi
    
    # Main logic
    local item="${args[0]}"
    
    [[ "$verbose" == true ]] && echo "Processing: $item"
    
    # Do the actual work
    if some_command "$item"; then
        echo "✅ Success: $item"
        return 0
    else
        echo "❌ Failed: $item" >&2
        return 1
    fi
}
```

## Common Patterns

### 1. Wrapper Function
```bash
# Enhance existing command with defaults
enhanced-grep() {
    # REASONING: grep with sensible defaults for code searching
    grep --color=auto --line-number --recursive --exclude-dir={.git,node_modules,.venv} "$@"
}
```

### 2. Conditional Logic
```bash
# Platform-specific behavior
open-file() {
    # REASONING: Consistent file opening across platforms
    local file="$1"
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        open "$file"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        xdg-open "$file"
    else
        echo "Unsupported platform" >&2
        return 1
    fi
}
```

### 3. Interactive Function
```bash
# Get user confirmation
confirm() {
    # REASONING: Consistent confirmation prompts across scripts
    local prompt="${1:-Are you sure?}"
    local default="${2:-n}"
    
    # Set prompt based on default
    if [[ "$default" == "y" ]]; then
        prompt="$prompt [Y/n] "
    else
        prompt="$prompt [y/N] "
    fi
    
    # Read response
    read -r -p "$prompt" response
    
    # Normalize response
    response=${response:-$default}
    response=${response,,}  # lowercase
    
    [[ "$response" == "y" ]] || [[ "$response" == "yes" ]]
}
```

### 4. Batch Processing
```bash
# Process multiple items
batch-process() {
    # REASONING: Apply operation to multiple files with progress
    local operation="$1"
    shift
    
    local count=0
    local total=$#
    
    for item in "$@"; do
        ((count++))
        echo -n "[$count/$total] Processing $item... "
        
        if $operation "$item"; then
            echo "✅"
        else
            echo "❌"
        fi
    done
}
```

### 5. Caching Results
```bash
# Cache expensive operations
cached-command() {
    # REASONING: Avoid repeated expensive operations
    local cache_file="$HOME/.cache/function-cache"
    local cache_ttl=3600  # 1 hour
    
    # Check cache age
    if [[ -f "$cache_file" ]]; then
        local cache_age=$(($(date +%s) - $(stat -f%m "$cache_file" 2>/dev/null || stat -c%Y "$cache_file")))
        if [[ $cache_age -lt $cache_ttl ]]; then
            cat "$cache_file"
            return
        fi
    fi
    
    # Generate and cache result
    mkdir -p "$(dirname "$cache_file")"
    expensive_command | tee "$cache_file"
}
```

## Advanced Examples

### Project Finder
```bash
# Find and navigate to projects
proj() {
    # REASONING: Quick project navigation improves workflow
    local project_dirs=(
        "$HOME/Development"
        "$HOME/Projects"
        "$HOME/work"
    )
    
    local selected=$(
        find "${project_dirs[@]}" -maxdepth 2 -type d -name ".git" 2>/dev/null | 
        sed 's|/.git$||' |
        sed "s|$HOME|~|" |
        fzf --height=40% --layout=reverse --prompt="Select project: "
    )
    
    if [[ -n "$selected" ]]; then
        cd "${selected/#\~/$HOME}"
        echo "📁 Switched to: $selected"
    fi
}
```

### Service Manager
```bash
# Manage development services
dev-service() {
    local action="$1"
    local service="$2"
    
    case "$action" in
        start)
            case "$service" in
                postgres)
                    db start postgres dev-postgres
                    ;;
                redis)
                    db start redis dev-redis
                    ;;
                all)
                    dev-service start postgres
                    dev-service start redis
                    ;;
                *)
                    echo "Unknown service: $service"
                    return 1
                    ;;
            esac
            ;;
        stop)
            if [[ "$service" == "all" ]]; then
                db-stop-all
            else
                db stop "dev-$service"
            fi
            ;;
        status)
            db list
            ;;
        *)
            echo "Usage: dev-service {start|stop|status} {postgres|redis|all}"
            return 1
            ;;
    esac
}
```

### Smart Git Function
```bash
# Intelligent git operations
g() {
    # REASONING: Reduce typing for common git operations
    if [[ $# -eq 0 ]]; then
        git status
    else
        case "$1" in
            cm)
                shift
                git commit -m "$*"
                ;;
            co)
                shift
                git checkout "$@"
                ;;
            p)
                git pull
                ;;
            ps)
                git push
                ;;
            save)
                git add -A
                git commit -m "WIP: $(date '+%Y-%m-%d %H:%M')"
                ;;
            undo)
                git reset HEAD~1 --soft
                ;;
            *)
                git "$@"
                ;;
        esac
    fi
}
```

## Best Practices

### 1. Naming Conventions
```bash
# Use descriptive names with hyphens
good-function-name()    # ✅
badfunctionname()       # ❌

# Prefix related functions
git-feature-start()
git-feature-finish()
git-feature-list()
```

### 2. Input Validation
```bash
validate-input() {
    local input="$1"
    
    # Check if empty
    if [[ -z "$input" ]]; then
        echo "Error: Input cannot be empty" >&2
        return 1
    fi
    
    # Check if file exists
    if [[ ! -f "$input" ]]; then
        echo "Error: File not found: $input" >&2
        return 1
    fi
    
    # Check format
    if [[ ! "$input" =~ \.txt$ ]]; then
        echo "Error: Only .txt files supported" >&2
        return 1
    fi
}
```

### 3. Error Handling
```bash
safe-function() {
    # Save original settings
    local original_e=${-//[^e]/}
    set -e  # Exit on error
    
    # Critical section
    command1 || { echo "command1 failed"; return 1; }
    command2 || { echo "command2 failed"; return 1; }
    
    # Restore settings
    [[ -n "$original_e" ]] || set +e
}
```

### 4. Logging
```bash
logged-function() {
    local log_file="$HOME/.local/log/function.log"
    mkdir -p "$(dirname "$log_file")"
    
    {
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Function called: $*"
        # Function logic here
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Function completed"
    } | tee -a "$log_file"
}
```

### 5. Performance
```bash
# Lazy evaluation
expensive-init() {
    # Only run once
    if [[ -z "$_EXPENSIVE_INIT_DONE" ]]; then
        # Do expensive initialization
        export _EXPENSIVE_INIT_DONE=1
    fi
}

# Command substitution caching
fast-function() {
    # Cache in variable instead of repeated substitution
    local git_root
    git_root=$(git rev-parse --show-toplevel 2>/dev/null)
    
    [[ -n "$git_root" ]] || return 1
    
    # Use cached value
    echo "Root: $git_root"
    cd "$git_root"
}
```

## Testing Functions

```bash
# Test function
test-my-function() {
    local test_cases=(
        "valid input:expected output"
        "edge case:expected result"
        "error case:should fail"
    )
    
    for test in "${test_cases[@]}"; do
        IFS=':' read -r input expected <<< "$test"
        
        echo -n "Testing '$input'... "
        result=$(my-function "$input" 2>&1)
        
        if [[ "$result" == "$expected" ]]; then
            echo "✅ PASS"
        else
            echo "❌ FAIL"
            echo "  Expected: $expected"
            echo "  Got: $result"
        fi
    done
}
```

## Location and Loading

### Where to put functions:
1. **Simple functions**: `shell/zsh/config/aliases.zsh`
2. **Complex functions**: `shell/zsh/functions/function-name`
3. **Related groups**: `shell/zsh/config/category.zsh`

### Autoloading:
```bash
# In .zshrc
fpath=($ZDOTDIR/functions $fpath)
autoload -Uz $ZDOTDIR/functions/*(:t)
```

### Lazy loading:
```bash
# Define stub that loads real function
heavy-function() {
    unfunction heavy-function
    source "$ZDOTDIR/functions/heavy-function.zsh"
    heavy-function "$@"
}
```
