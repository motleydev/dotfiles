# Jesse's Dotfiles

A clean, modular, and maintainable dotfiles configuration for macOS.

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/yourusername/dotfiles.git ~/.dotfiles

# Run the bootstrap script
cd ~/.dotfiles
./scripts/bootstrap.sh
```

## 📁 Structure

```
.
├── shell/              # Shell configurations
│   ├── zsh/           # ZSH specific configs
│   └── bash/          # Bash configs (minimal, for compatibility)
├── git/               # Git configuration
├── config/            # Application configs (XDG_CONFIG_HOME)
├── tools/             # Development tools configurations
├── scripts/           # Installation and utility scripts
└── templates/         # Template files for new setups
```

## 🔧 Features

- **Modular Design**: Each tool/application has its own configuration file
- **Smart Loading**: Conditional loading based on tool availability
- **Security First**: Sensitive data in `.env.local` (not tracked)
- **Performance**: Optimized shell startup with lazy loading
- **Cross-Platform**: Works on macOS (with Linux compatibility planned)

## 📦 Included Configurations

### Shell
- ZSH with Oh-My-ZSH
- Optimized prompt and completions
- Smart aliases and functions
- Atuin for enhanced history

### Development Tools
- ASDF for version management
- Docker & OrbStack
- Git with enhanced features
- AWS CLI
- Kubernetes tools

### Editors
- VSCode settings
- Cursor configurations
- Common editor configs

## 🛠️ Installation

### Prerequisites

- macOS 12+ (Monterey or later)
- Command Line Tools: `xcode-select --install`
- Internet connection for downloading tools

### Full Installation

```bash
./scripts/install.sh
```

### Selective Installation

```bash
# Install only shell configurations
./scripts/install.sh shell

# Install only development tools
./scripts/install.sh tools
```

## 🔑 Security

Sensitive information should be stored in `~/.dotfiles/.env.local`:

```bash
# Create local environment file
cp templates/env.local.template .env.local
# Edit .env.local with your secrets
```

## 🧪 Testing

Test the configuration in a Docker container:

```bash
./scripts/test-in-docker.sh
```

## 📝 Customization

1. Fork this repository
2. Edit configurations in their respective directories
3. Add your customizations to `*.local` files (git-ignored)
4. Submit improvements back via PR!

## 🔄 Updating

```bash
# Update dotfiles
git pull

# Re-run installation to apply changes
./scripts/install.sh
```

## 🐛 Troubleshooting

See [TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) for common issues.

## 📜 License

MIT - See [LICENSE](LICENSE) file
