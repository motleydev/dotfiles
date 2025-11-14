# Dotfiles System Design and Architecture

## Overview

This dotfiles system is designed with the following core principles:

1. **Anticipate Failures** - Network issues, missing dependencies, and configuration problems are expected and handled gracefully
2. **Optimize for Speed** - Pre-configure everything possible, use lazy loading, and minimize setup time
3. **Preserve Working Context** - Save and restore the entire development state, not just configurations
4. **Security First** - Separate secrets, use secure defaults, implement proper permissions
5. **Developer Experience** - Complex tasks should be one-liners, common workflows should be automated

## Architecture

### Directory Structure

```
~/.dotfiles/
├── shell/              # Shell configurations (modular)
├── git/                # Git configuration and helpers
├── config/             # Application configs (XDG_CONFIG_HOME)
├── tools/              # Development tool configurations
├── scripts/            # Automation and utility scripts
│   ├── init/          # Machine initialization scripts
│   ├── backup/        # Backup and restore scripts
│   └── tools/         # Tool-specific installers
├── templates/          # Project and configuration templates
└── .prompts/          # AI guidance and documentation
```

### Key Components

#### 1. Shell Configuration
- **Modular Design**: Separate files for aliases, exports, functions, keybindings
- **Conditional Loading**: Only load configurations for installed tools
- **Performance**: Minimal `.zshenv`, lazy loading for heavy tools

#### 2. Initialization Scripts
- **01-system-performance**: File limits, Docker optimization, monitoring
- **02-workspace-structure**: Project organization and templates
- **03-network-diagnostics**: Network troubleshooting and profiles
- **04-git-workspace**: Repository state management
- **05-ssh-setup**: Key generation and management
- **06-database-setup**: Docker-based database management

#### 3. Tool Integration
- **Version Management**: ASDF for multiple language versions
- **Package Management**: Homebrew with Brewfile for consistency
- **AI Tools**: Fabric integration with 150+ patterns
- **Container Tools**: Docker and OrbStack configurations

## Design Decisions

### Why This Structure?

1. **Modularity**: Each component can be updated independently
2. **Discoverability**: Clear organization makes finding configurations easy
3. **Extensibility**: New tools can be added without affecting existing ones
4. **Testability**: Components can be tested in isolation

### Why These Tools?

1. **ZSH + Oh-My-ZSH**: Best balance of features and compatibility
2. **ASDF**: Single tool for all language version management
3. **Docker for Databases**: Consistency and isolation without system pollution
4. **Fabric for AI**: Powerful pattern system with multiple LLM support

### Security Considerations

1. **No Secrets in Git**: All sensitive data in `.env.local` (gitignored)
2. **SSH Key Isolation**: Separate keys for different contexts
3. **Secure Defaults**: Generated passwords, strict SSH configs
4. **Network Awareness**: Different profiles for different networks

## Extension Guidelines

When adding new components:

1. **Follow the Pattern**: Use existing scripts as templates
2. **Document Reasoning**: Every decision should have a clear "why"
3. **Handle Failures**: Anticipate what can go wrong
4. **Provide Feedback**: Clear success/failure messages
5. **Make it Idempotent**: Running twice should be safe

## Performance Considerations

1. **Shell Startup**: Keep under 200ms by lazy loading
2. **Tool Detection**: Cache results where possible
3. **Network Operations**: Provide offline fallbacks
4. **File Operations**: Use bulk operations when available

## Cross-Platform Strategy

1. **OS Detection**: Use `$OSTYPE` for platform-specific code
2. **Tool Availability**: Check with `command -v` before use
3. **Path Differences**: Abstract platform-specific paths
4. **Package Managers**: Support multiple (brew, apt, dnf, pacman)

## Maintenance

1. **Regular Updates**: Keep tools and dependencies current
2. **Backup Before Changes**: Use git-save-state before major updates
3. **Test in Container**: Verify changes in clean environment
4. **Document Changes**: Update prompts when modifying behavior
