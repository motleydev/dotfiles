#!/usr/bin/env zsh
# ASDF version manager configuration

# ============================================================================
# ASDF Setup
# ============================================================================

# Set ASDF directory
export ASDF_DIR="${ASDF_DIR:-$HOME/.asdf}"
export ASDF_DATA_DIR="${ASDF_DATA_DIR:-$ASDF_DIR}"

# Load ASDF
if [[ -f "$ASDF_DIR/asdf.sh" ]]; then
    source "$ASDF_DIR/asdf.sh"
elif [[ -f "/opt/homebrew/opt/asdf/libexec/asdf.sh" ]]; then
    source "/opt/homebrew/opt/asdf/libexec/asdf.sh"
elif [[ -f "/usr/local/opt/asdf/libexec/asdf.sh" ]]; then
    source "/usr/local/opt/asdf/libexec/asdf.sh"
fi

# ============================================================================
# ASDF Configuration
# ============================================================================

# Configure ASDF plugins
export ASDF_PYTHON_DEFAULT_PACKAGES_FILE="$XDG_CONFIG_HOME/asdf/default-python-packages"
export ASDF_NPM_DEFAULT_PACKAGES_FILE="$XDG_CONFIG_HOME/asdf/default-npm-packages"
export ASDF_GEM_DEFAULT_PACKAGES_FILE="$XDG_CONFIG_HOME/asdf/default-gem-packages"

# Java configuration
export ASDF_JAVA_MACOS_INTEGRATION_ENABLE=yes

# ============================================================================
# Completions
# ============================================================================

# Append completions to fpath
if [[ -d "$ASDF_DIR/completions" ]]; then
    fpath=("$ASDF_DIR/completions" $fpath)
fi

# ============================================================================
# Helper Functions
# ============================================================================

# Install common ASDF plugins
asdf-install-plugins() {
    local plugins=(
        nodejs
        python
        ruby
        golang
        rust
        java
        terraform
        kubectl
        helm
    )
    
    for plugin in "${plugins[@]}"; do
        if ! asdf plugin list | grep -q "^$plugin$"; then
            echo "Installing ASDF plugin: $plugin"
            asdf plugin add "$plugin"
        fi
    done
}

# Update all ASDF plugins
asdf-update-plugins() {
    asdf plugin update --all
}

# ============================================================================
# Auto-install missing versions
# ============================================================================

# Automatically install missing tool versions when .tool-versions is present
export ASDF_INSTALL_ON_MISSING=yes

# ============================================================================
# Language-specific configurations
# ============================================================================

# Node.js - Use release team's keyring
export ASDF_NODEJS_FORCE_COMPILE=no

# Python - Use python-build
export ASDF_PYTHON_PATCH_URL="https://github.com/python/cpython/commit/"

# Ruby - Build with openssl
export RUBY_CONFIGURE_OPTS="--with-openssl-dir=$(brew --prefix openssl@1.1)"

# ============================================================================
# Path configuration
# ============================================================================

# Ensure shims are in PATH
if [[ -d "$ASDF_DATA_DIR/shims" ]]; then
    export PATH="$ASDF_DATA_DIR/shims:$PATH"
fi
