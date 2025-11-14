# Shell Configuration Prompts

## Purpose
The shell configuration provides the foundation for the entire dotfiles system. It should be fast, modular, and extensible.

## Design Principles

1. **Fast Startup** - Target under 200ms for interactive shell startup
2. **Modular Loading** - Separate concerns into different files
3. **Conditional Features** - Only load what's installed
4. **Clear Organization** - Easy to find and modify settings

## Key Components

### .zshenv
- First file loaded by ZSH
- Sets critical environment variables only
- Must be minimal for performance
- No external commands or complex logic

### .zprofile
- Loaded for login shells
- Sets up PATH and environment
- Initializes tools that need one-time setup
- Platform-specific configurations

### .zshrc
- Main configuration for interactive shells
- Sources modular configs from config/
- Loads Oh-My-ZSH and plugins
- Sets up tool integrations

## Adding New Features

When adding shell features, ask:

1. **Where does it belong?**
   - Environment variable? → exports.zsh
   - Command shortcut? → aliases.zsh
   - Complex logic? → functions/
   - Key binding? → keybindings.zsh

2. **When should it load?**
   - Always? → Direct inclusion
   - If tool exists? → Conditional with `command -v`
   - On demand? → Lazy function

3. **What's the performance impact?**
   - Measure with `time zsh -i -c exit`
   - Consider lazy loading for slow operations
   - Cache results when possible

## Common Patterns

### Conditional Tool Loading
```bash
if command -v toolname &>/dev/null; then
    # Tool-specific configuration
    source "$(toolname init zsh)"
fi
```

### Lazy Function Loading
```bash
toolname() {
    unfunction toolname
    source /path/to/real/toolname
    toolname "$@"
}
```

### Platform-Specific Code
```bash
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS specific
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux specific
fi
```

### Safe PATH Modification
```bash
# Remove duplicates
typeset -U path

# Prepend to PATH (higher priority)
path=(/new/path $path)

# Append to PATH (lower priority)
path=($path /new/path)

# Export final PATH
export PATH
```

## Performance Tips

1. **Avoid External Commands in .zshenv**
   - No `brew --prefix` or similar
   - Hardcode paths when possible
   - Use shell built-ins

2. **Defer Heavy Operations**
   ```bash
   # Instead of loading immediately
   eval "$(heavy-tool init zsh)"
   
   # Load on first use
   heavy-tool() {
       unfunction heavy-tool
       eval "$(command heavy-tool init zsh)"
       heavy-tool "$@"
   }
   ```

3. **Cache Command Checks**
   ```bash
   # At the top of .zshrc
   _has_docker=$(command -v docker &>/dev/null && echo 1 || echo 0)
   
   # Later in config
   if [[ $_has_docker -eq 1 ]]; then
       # Docker-specific config
   fi
   ```

## Testing Changes

1. **Syntax Validation**
   ```bash
   zsh -n path/to/file.zsh
   ```

2. **Performance Testing**
   ```bash
   hyperfine "zsh -i -c exit"
   ```

3. **Trace Loading**
   ```bash
   zsh -o SOURCE_TRACE
   ```

4. **Debug Specific Issue**
   ```bash
   zsh -xv 2>&1 | grep "problematic"
   ```

## Troubleshooting

### Slow Startup
1. Profile with `zprof`
2. Check for synchronous network calls
3. Look for repeated command executions
4. Consider lazy loading

### Command Not Found
1. Check PATH is exported
2. Verify tool is installed
3. Check conditional loading logic
4. Ensure functions are autoloaded

### Conflicts
1. Check plugin load order
2. Look for duplicate aliases
3. Verify PATH precedence
4. Check for conflicting exports

## Best Practices

1. **Comment Your Reasoning**
   ```bash
   # REASONING: We check for Docker first because...
   ```

2. **Group Related Items**
   ```bash
   # ===== Navigation Aliases =====
   alias ..='cd ..'
   alias ...='cd ../..'
   ```

3. **Provide Fallbacks**
   ```bash
   alias ll='ls -la'
   if command -v eza &>/dev/null; then
       alias ll='eza -la'
   fi
   ```

4. **Make It Discoverable**
   ```bash
   # Add help for complex functions
   function_name() {
       if [[ "$1" == "--help" ]]; then
           echo "Usage: function_name [options]"
           return
       fi
       # Function logic
   }
   ```
