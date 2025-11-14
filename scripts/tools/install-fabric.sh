#!/usr/bin/env bash
# Install Fabric AI tool and dependencies

set -euo pipefail

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

check_python() {
    if ! command -v python3 &>/dev/null; then
        error "Python 3 is required but not installed. Please install Python first."
    fi
    
    if ! command -v pip3 &>/dev/null; then
        error "pip3 is required but not installed. Please install pip3 first."
    fi
}

install_fabric() {
    info "Installing Fabric AI tool..."
    
    # Check Python installation
    check_python
    
    # Install fabric using pip
    info "Installing fabric-ai package..."
    pip3 install --user fabric-ai
    
    # Verify installation
    if command -v fabric &>/dev/null; then
        success "Fabric installed successfully"
        fabric --version
    else
        warning "Fabric installed but not found in PATH. You may need to add ~/.local/bin to your PATH"
    fi
}

setup_fabric_config() {
    info "Setting up Fabric configuration..."
    
    local fabric_config_dir="$HOME/.config/fabric"
    mkdir -p "$fabric_config_dir"
    
    # Copy environment template if no config exists
    if [[ ! -f "$fabric_config_dir/.env" ]]; then
        if [[ -f "$DOTFILES_DIR/templates/fabric.env.template" ]]; then
            cp "$DOTFILES_DIR/templates/fabric.env.template" "$fabric_config_dir/.env"
            warning "Created fabric config at $fabric_config_dir/.env"
            warning "Please edit this file and add your API keys!"
        fi
    else
        info "Fabric config already exists at $fabric_config_dir/.env"
    fi
}

download_patterns() {
    info "Downloading Fabric patterns..."
    
    local fabric_config_dir="$HOME/.config/fabric"
    local patterns_dir="$fabric_config_dir/patterns"
    
    if [[ -d "$patterns_dir" ]]; then
        info "Patterns directory already exists. Updating..."
        # Use fabric's built-in update if available
        if command -v fabric &>/dev/null; then
            fabric --update || warning "Failed to update patterns using fabric --update"
        fi
    else
        info "Cloning patterns repository..."
        local temp_dir=$(mktemp -d)
        git clone --depth 1 https://github.com/danielmiessler/fabric.git "$temp_dir"
        
        if [[ -d "$temp_dir/patterns" ]]; then
            mv "$temp_dir/patterns" "$patterns_dir"
            success "Patterns downloaded successfully"
        else
            error "Failed to find patterns in cloned repository"
        fi
        
        rm -rf "$temp_dir"
    fi
    
    # Count patterns
    if [[ -d "$patterns_dir" ]]; then
        local pattern_count=$(find "$patterns_dir" -type d -mindepth 1 -maxdepth 1 | wc -l | tr -d ' ')
        success "Found $pattern_count patterns"
    fi
}

install_optional_dependencies() {
    info "Checking optional dependencies..."
    
    # Check for yt-dlp (for YouTube integration)
    if ! command -v yt-dlp &>/dev/null; then
        warning "yt-dlp not found. Install it for YouTube support: brew install yt-dlp"
    fi
    
    # Check for ffmpeg (for audio/video processing)
    if ! command -v ffmpeg &>/dev/null; then
        warning "ffmpeg not found. Install it for media support: brew install ffmpeg"
    fi
    
    # Check for pandoc (for document conversion)
    if ! command -v pandoc &>/dev/null; then
        warning "pandoc not found. Install it for document conversion: brew install pandoc"
    fi
}

create_example_patterns() {
    info "Creating example custom patterns..."
    
    local custom_patterns_dir="$HOME/.config/fabric/custom_patterns"
    mkdir -p "$custom_patterns_dir"
    
    # Create an example pattern
    local example_pattern="$custom_patterns_dir/analyze_todo_list"
    if [[ ! -d "$example_pattern" ]]; then
        mkdir -p "$example_pattern"
        cat > "$example_pattern/system.md" << 'EOF'
# IDENTITY and PURPOSE

You are an expert at analyzing todo lists and helping people prioritize their tasks effectively. Your role is to review todo items and provide actionable insights on priority, effort, and scheduling.

# STEPS

1. Review all todo items provided
2. Categorize by urgency and importance (Eisenhower Matrix)
3. Estimate effort required for each task
4. Identify dependencies between tasks
5. Suggest an optimal order of execution
6. Highlight any tasks that could be delegated or eliminated

# OUTPUT INSTRUCTIONS

- Output in markdown format
- Group tasks by priority level
- Include time estimates
- Be concise and actionable
- Use emoji indicators for priority levels

# OUTPUT FORMAT

## 🔴 Urgent & Important
- Task 1 (Est: 2h)
- Task 2 (Est: 30m)

## 🟡 Important but Not Urgent
- Task 3 (Est: 1h)

## 🟢 Urgent but Not Important
- Task 4 (Est: 15m) - Consider delegating

## ⚪ Neither Urgent nor Important
- Task 5 - Consider eliminating

## 📋 Recommended Order
1. Start with...
2. Then move to...

## 💡 Key Insights
- Observation about the todo list
- Suggestion for improvement

# INPUT:
EOF
        success "Created example pattern: analyze_todo_list"
    fi
}

main() {
    info "Starting Fabric AI tool installation..."
    
    # Install fabric
    install_fabric
    
    # Setup configuration
    setup_fabric_config
    
    # Download patterns
    download_patterns
    
    # Check optional dependencies
    install_optional_dependencies
    
    # Create example patterns
    create_example_patterns
    
    echo
    success "Fabric installation complete!"
    echo
    info "Next steps:"
    echo "  1. Edit ~/.config/fabric/.env and add your API keys"
    echo "  2. Source your shell config: source ~/.zshrc"
    echo "  3. Test fabric: echo 'Hello world' | fabric --pattern summarize"
    echo "  4. List all patterns: fabric --list"
    echo "  5. Use the 'fab' function for quick access: fab summarize"
}

# Run main function
main "$@"
