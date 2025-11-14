#!/usr/bin/env bash
# Workspace Structure Initialization Script
#
# REASONING: A consistent directory structure across machines reduces cognitive load
# and makes automation easier. When you know exactly where projects live, you can
# write scripts that work reliably. The template system means starting new projects
# is fast and consistent, reducing the "blank page" problem and ensuring best
# practices (git, .gitignore, README) from the start.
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

info "Setting up standardized workspace structure..."

# ==============================================================================
# Directory Structure Creation
# ==============================================================================
# REASONING: This structure separates concerns clearly:
# - Personal: Your own projects, experiments, learning
# - Work: Company/client projects with different git configs
# - Learning: Tutorials, courses, playground code that's temporary
# - Sandbox: Quick experiments you might throw away
# - Archive: Old projects you want to keep but not actively work on
#
# The dot-prefixed directories hide implementation details while keeping
# the main directories clean and focused.

create_directory_structure() {
    info "Creating workspace directories..."
    
    # Main development directories
    local dev_dirs=(
        "$HOME/Development/Personal"
        "$HOME/Development/Work"
        "$HOME/Development/Learning"
        "$HOME/Development/Sandbox"
        "$HOME/Development/Archive"
        "$HOME/Development/.templates"
        "$HOME/Development/.docs"
        "$HOME/Development/.scripts"
    )
    
    for dir in "${dev_dirs[@]}"; do
        if [[ ! -d "$dir" ]]; then
            mkdir -p "$dir"
            success "Created $dir"
        fi
    done
    
    # Create README files to document the structure
    # REASONING: Future you (or teammates) will appreciate knowing what goes where.
    # These READMEs serve as documentation and prevent the "where does this go?" problem.
    
    if [[ ! -f "$HOME/Development/README.md" ]]; then
        cat > "$HOME/Development/README.md" << 'EOF'
# Development Workspace

This directory contains all development projects organized by purpose.

## Structure

- **Personal/** - Personal projects and experiments
- **Work/** - Work-related projects (may have different git config)
- **Learning/** - Tutorials, courses, and learning materials
- **Sandbox/** - Quick experiments and throwaway code
- **Archive/** - Completed or inactive projects

## Hidden Directories

- **.templates/** - Project templates for quick starts
- **.docs/** - Shared documentation and notes
- **.scripts/** - Workspace-specific scripts

## Usage

Use `new-project` command to quickly create projects with templates:
```bash
new-project python my-app Personal
new-project node api-server Work
```
EOF
        success "Created workspace README"
    fi
}

# ==============================================================================
# Project Templates
# ==============================================================================
# REASONING: Starting a new project often involves the same boilerplate:
# git init, .gitignore, README, virtual environment, etc. Templates eliminate
# this repetition and ensure best practices from the start. Each template
# includes the minimal viable structure for that language/framework.

create_project_templates() {
    info "Creating project templates..."
    
    local template_dir="$HOME/Development/.templates"
    
    # Python template
    # REASONING: Python projects need virtual environments to avoid dependency
    # conflicts. The template includes a proper .gitignore and structure for
    # both applications and libraries.
    mkdir -p "$template_dir/python"
    cat > "$template_dir/python/setup.sh" << 'EOF'
#!/usr/bin/env bash
# Python project initialization

PROJECT_NAME="$1"
PROJECT_TYPE="${2:-app}"  # app or lib

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Create project structure
mkdir -p src tests docs

# Create .gitignore
cat > .gitignore << 'GITIGNORE'
# Byte-compiled / optimized / DLL files
__pycache__/
*.py[cod]
*$py.class

# Virtual environment
venv/
env/
ENV/

# IDEs
.vscode/
.idea/
*.swp
*.swo

# Testing
.coverage
.pytest_cache/
htmlcov/

# Distribution / packaging
dist/
build/
*.egg-info/

# Environment variables
.env
.env.local

# OS
.DS_Store
Thumbs.db
GITIGNORE

# Create README
cat > README.md << README
# $PROJECT_NAME

## Setup

\`\`\`bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
\`\`\`

## Development

\`\`\`bash
pip install -r requirements-dev.txt
pytest
\`\`\`
README

# Create requirements files
touch requirements.txt
echo "pytest>=7.0.0" > requirements-dev.txt

# Create basic structure based on type
if [[ "$PROJECT_TYPE" == "app" ]]; then
    cat > src/main.py << 'PY'
#!/usr/bin/env python3
"""Main application entry point."""

def main():
    """Main function."""
    print("Hello from $PROJECT_NAME!")

if __name__ == "__main__":
    main()
PY
    chmod +x src/main.py
else
    # Library structure
    mkdir -p "src/${PROJECT_NAME//-/_}"
    touch "src/${PROJECT_NAME//-/_}/__init__.py"
    
    # Create setup.py for libraries
    cat > setup.py << SETUP
from setuptools import setup, find_packages

setup(
    name="$PROJECT_NAME",
    version="0.1.0",
    packages=find_packages(where="src"),
    package_dir={"": "src"},
)
SETUP
fi

# Create test file
cat > tests/test_main.py << 'TEST'
"""Test suite for main module."""

def test_placeholder():
    """Placeholder test."""
    assert True
TEST

# Initialize git
git init
git add .
git commit -m "Initial commit: $PROJECT_NAME"

echo "✅ Python project '$PROJECT_NAME' initialized!"
echo "📝 Next steps:"
echo "   1. Activate venv: source venv/bin/activate"
echo "   2. Install dependencies: pip install -r requirements.txt"
echo "   3. Start coding in src/"
EOF
    chmod +x "$template_dir/python/setup.sh"
    
    # Node.js template
    # REASONING: Node projects benefit from a consistent structure and
    # pre-configured scripts. This template includes modern conventions
    # like ES modules and common dev tools.
    mkdir -p "$template_dir/node"
    cat > "$template_dir/node/setup.sh" << 'EOF'
#!/usr/bin/env bash
# Node.js project initialization

PROJECT_NAME="$1"
PROJECT_TYPE="${2:-app}"  # app or lib

# Initialize package.json
npm init -y

# Update package.json with better defaults
node -e "
const pkg = require('./package.json');
pkg.name = '$PROJECT_NAME';
pkg.version = '0.1.0';
pkg.main = 'src/index.js';
pkg.type = 'module';
pkg.scripts = {
  'start': 'node src/index.js',
  'dev': 'nodemon src/index.js',
  'test': 'jest',
  'test:watch': 'jest --watch',
  'lint': 'eslint src/',
  'format': 'prettier --write \"src/**/*.js\"'
};
require('fs').writeFileSync('./package.json', JSON.stringify(pkg, null, 2));
"

# Create .gitignore
cat > .gitignore << 'GITIGNORE'
# Dependencies
node_modules/
.pnp
.pnp.js

# Testing
coverage/
.nyc_output

# Production
build/
dist/

# Misc
.DS_Store
.env
.env.local
.env.*.local

# Logs
logs/
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# IDEs
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db
GITIGNORE

# Create directory structure
mkdir -p src tests docs

# Create README
cat > README.md << README
# $PROJECT_NAME

## Setup

\`\`\`bash
npm install
\`\`\`

## Development

\`\`\`bash
npm run dev
\`\`\`

## Testing

\`\`\`bash
npm test
\`\`\`
README

# Create main file
cat > src/index.js << 'JS'
#!/usr/bin/env node

console.log("Hello from $PROJECT_NAME!");

export default function main() {
  // Main application logic here
}

// Run if called directly
if (import.meta.url === `file://${process.argv[1]}`) {
  main();
}
JS

# Create test file
mkdir -p tests
cat > tests/index.test.js << 'TEST'
describe('$PROJECT_NAME', () => {
  it('should work', () => {
    expect(true).toBe(true);
  });
});
TEST

# Install common dev dependencies
npm install --save-dev nodemon jest eslint prettier

# Initialize git
git init
git add .
git commit -m "Initial commit: $PROJECT_NAME"

echo "✅ Node.js project '$PROJECT_NAME' initialized!"
echo "📝 Next steps:"
echo "   1. Install dependencies: npm install"
echo "   2. Start development: npm run dev"
echo "   3. Start coding in src/"
EOF
    chmod +x "$template_dir/node/setup.sh"
    
    # Go template
    # REASONING: Go has strong conventions about project structure.
    # This template follows the standard layout and includes go.mod
    # for dependency management.
    mkdir -p "$template_dir/go"
    cat > "$template_dir/go/setup.sh" << 'EOF'
#!/usr/bin/env bash
# Go project initialization

PROJECT_NAME="$1"
MODULE_NAME="${2:-github.com/$USER/$PROJECT_NAME}"

# Initialize go module
go mod init "$MODULE_NAME"

# Create directory structure
mkdir -p cmd pkg internal docs

# Create .gitignore
cat > .gitignore << 'GITIGNORE'
# Binaries
*.exe
*.exe~
*.dll
*.so
*.dylib
bin/

# Test binary, built with go test -c
*.test

# Output of go coverage tool
*.out

# Dependency directories
vendor/

# Go workspace file
go.work

# Environment variables
.env
.env.local

# IDEs
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db
GITIGNORE

# Create README
cat > README.md << README
# $PROJECT_NAME

## Setup

\`\`\`bash
go mod download
\`\`\`

## Build

\`\`\`bash
go build -o bin/$PROJECT_NAME cmd/main.go
\`\`\`

## Run

\`\`\`bash
go run cmd/main.go
\`\`\`

## Test

\`\`\`bash
go test ./...
\`\`\`
README

# Create main file
mkdir -p cmd
cat > cmd/main.go << 'GO'
package main

import (
    "fmt"
    "log"
)

func main() {
    fmt.Println("Hello from $PROJECT_NAME!")
}
GO

# Create Makefile
cat > Makefile << 'MAKEFILE'
.PHONY: build run test clean

PROJECT_NAME := $PROJECT_NAME
GO := go

build:
	$(GO) build -o bin/$(PROJECT_NAME) cmd/main.go

run:
	$(GO) run cmd/main.go

test:
	$(GO) test -v ./...

clean:
	rm -rf bin/

install:
	$(GO) install cmd/main.go
MAKEFILE

# Initialize git
git init
git add .
git commit -m "Initial commit: $PROJECT_NAME"

echo "✅ Go project '$PROJECT_NAME' initialized!"
echo "📝 Next steps:"
echo "   1. Start coding in cmd/main.go"
echo "   2. Build: make build"
echo "   3. Run: make run"
EOF
    chmod +x "$template_dir/go/setup.sh"
    
    success "Project templates created"
}

# ==============================================================================
# Project Creation Command
# ==============================================================================
# REASONING: A single command that combines template selection, project creation,
# and navigation reduces friction when starting new work. The command is in PATH
# so it's available from anywhere, and it handles common setup tasks automatically.

create_project_command() {
    info "Creating project creation command..."
    
    mkdir -p "$HOME/.local/bin"
    
    cat > "$HOME/.local/bin/new-project" << 'EOF'
#!/usr/bin/env bash
# Quick project creation with templates

set -euo pipefail

# Show usage
usage() {
    cat << USAGE
Usage: new-project <type> <name> [location]

Types:
  python    - Python project with venv
  node      - Node.js project with npm
  go        - Go project with modules
  rust      - Rust project with cargo
  generic   - Basic project structure

Locations:
  Personal  - Personal projects (default)
  Work      - Work projects
  Learning  - Learning/tutorial projects
  Sandbox   - Quick experiments

Examples:
  new-project python my-api
  new-project node web-app Work
  new-project go cli-tool Personal
USAGE
    exit 1
}

# Parse arguments
PROJECT_TYPE="${1:-}"
PROJECT_NAME="${2:-}"
PROJECT_LOCATION="${3:-Personal}"

# Validate arguments
if [[ -z "$PROJECT_TYPE" ]] || [[ -z "$PROJECT_NAME" ]]; then
    usage
fi

# Set project directory
PROJECT_DIR="$HOME/Development/$PROJECT_LOCATION/$PROJECT_NAME"

# Check if project already exists
if [[ -d "$PROJECT_DIR" ]]; then
    echo "❌ Error: Project directory already exists: $PROJECT_DIR"
    exit 1
fi

# Create project directory
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

echo "🚀 Creating $PROJECT_TYPE project: $PROJECT_NAME"

# Run appropriate template
TEMPLATE_DIR="$HOME/Development/.templates"

case "$PROJECT_TYPE" in
    python)
        if [[ -x "$TEMPLATE_DIR/python/setup.sh" ]]; then
            "$TEMPLATE_DIR/python/setup.sh" "$PROJECT_NAME"
        else
            echo "⚠️  Python template not found, creating basic structure..."
            python3 -m venv venv
            echo "venv/" > .gitignore
            echo "# $PROJECT_NAME" > README.md
            git init
        fi
        ;;
        
    node)
        if [[ -x "$TEMPLATE_DIR/node/setup.sh" ]]; then
            "$TEMPLATE_DIR/node/setup.sh" "$PROJECT_NAME"
        else
            echo "⚠️  Node template not found, creating basic structure..."
            npm init -y
            echo "node_modules/" > .gitignore
            echo "# $PROJECT_NAME" > README.md
            git init
        fi
        ;;
        
    go)
        if [[ -x "$TEMPLATE_DIR/go/setup.sh" ]]; then
            "$TEMPLATE_DIR/go/setup.sh" "$PROJECT_NAME"
        else
            echo "⚠️  Go template not found, creating basic structure..."
            go mod init "github.com/$USER/$PROJECT_NAME"
            mkdir -p cmd pkg
            echo "# $PROJECT_NAME" > README.md
            git init
        fi
        ;;
        
    rust)
        # Use cargo for Rust projects
        cargo new . --name "$PROJECT_NAME"
        echo "# $PROJECT_NAME" > README.md
        ;;
        
    generic|*)
        # Generic project structure
        mkdir -p src docs tests
        cat > .gitignore << 'GITIGNORE'
# Build artifacts
build/
dist/
*.o
*.so
*.a

# Environment
.env
.env.local

# IDEs
.vscode/
.idea/
*.swp

# OS
.DS_Store
Thumbs.db
GITIGNORE
        
        echo "# $PROJECT_NAME" > README.md
        git init
        git add .
        git commit -m "Initial commit: $PROJECT_NAME"
        ;;
esac

echo ""
echo "✅ Project created: $PROJECT_DIR"
echo "📂 cd $PROJECT_DIR"

# Open in editor if available
if [[ -n "${EDITOR:-}" ]]; then
    echo ""
    read -p "Open in $EDITOR? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        $EDITOR .
    fi
fi
EOF
    
    chmod +x "$HOME/.local/bin/new-project"
    
    # Add to PATH if not already there
    if ! echo "$PATH" | grep -q "$HOME/.local/bin"; then
        echo "" >> ~/.zshrc
        echo "# Add local bin to PATH" >> ~/.zshrc
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
    fi
    
    success "Project creation command installed"
}

# ==============================================================================
# Workspace Navigation Helpers
# ==============================================================================
# REASONING: Quick navigation between projects reduces context switching time.
# These functions leverage zoxide (which you already have) for intelligent
# jumping, but add project-aware features like listing projects by category.

create_navigation_helpers() {
    info "Adding workspace navigation helpers..."
    
    cat >> ~/.zshrc << 'EOF'

# Workspace navigation helpers added by dotfiles
# REASONING: Quick project switching improves flow state maintenance

# Jump to development root
dev() {
    cd "$HOME/Development"
}

# List projects by category
projects() {
    local category="${1:-}"
    local dev_dir="$HOME/Development"
    
    if [[ -z "$category" ]]; then
        echo "📁 Development Projects:"
        echo "======================"
        for dir in Personal Work Learning Sandbox; do
            if [[ -d "$dev_dir/$dir" ]]; then
                local count=$(find "$dev_dir/$dir" -maxdepth 1 -type d | wc -l)
                echo "$dir: $((count - 1)) projects"
            fi
        done
        echo ""
        echo "Usage: projects <category>"
        echo "Categories: Personal, Work, Learning, Sandbox"
    else
        echo "📁 $category Projects:"
        echo "======================"
        ls -1 "$dev_dir/$category" 2>/dev/null || echo "No projects found"
    fi
}

# Quick project switcher using fzf
proj() {
    local selected
    selected=$(find ~/Development -maxdepth 2 -type d -name ".git" | \
               sed 's/\/.git$//' | \
               sed "s|$HOME/Development/||" | \
               fzf --height=40% --layout=reverse --prompt="Select project: ")
    
    if [[ -n "$selected" ]]; then
        cd "$HOME/Development/$selected"
    fi
}

# Archive a project
archive-project() {
    local project="${1:-$(basename $(pwd))}"
    local current_dir=$(pwd)
    
    # Determine source directory
    if [[ "$current_dir" == "$HOME/Development/"* ]]; then
        local archive_dir="$HOME/Development/Archive/$(date +%Y)/$project"
        mkdir -p "$(dirname "$archive_dir")"
        
        echo "Archiving $project..."
        mv "$current_dir" "$archive_dir"
        echo "✅ Archived to: $archive_dir"
        cd "$HOME/Development"
    else
        echo "❌ Error: Not in a Development directory"
        return 1
    fi
}
EOF
    
    success "Navigation helpers added to shell"
}

# ==============================================================================
# Documentation Generation
# ==============================================================================
# REASONING: Good documentation habits start with making it easy. These
# functions generate consistent documentation templates for projects.

create_documentation_helpers() {
    info "Creating documentation helpers..."
    
    cat > "$HOME/.local/bin/gen-docs" << 'EOF'
#!/usr/bin/env bash
# Generate documentation templates

DOC_TYPE="${1:-readme}"
PROJECT_NAME="$(basename $(pwd))"

case "$DOC_TYPE" in
    readme)
        if [[ -f README.md ]]; then
            echo "README.md already exists"
            exit 1
        fi
        
        cat > README.md << README
# $PROJECT_NAME

Brief description of what this project does.

## Features

- Feature 1
- Feature 2
- Feature 3

## Installation

\`\`\`bash
# Installation commands here
\`\`\`

## Usage

\`\`\`bash
# Usage examples here
\`\`\`

## Development

### Prerequisites

- Requirement 1
- Requirement 2

### Setup

\`\`\`bash
# Development setup commands
\`\`\`

### Testing

\`\`\`bash
# Test commands
\`\`\`

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on our code of conduct and the process for submitting pull requests.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
README
        echo "✅ Created README.md"
        ;;
        
    contributing)
        cat > CONTRIBUTING.md << 'CONTRIBUTING'
# Contributing to This Project

## Code of Conduct

Be nice, be respectful.

## How to Contribute

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Development Process

1. Write tests for new functionality
2. Ensure all tests pass
3. Update documentation as needed
4. Follow the existing code style

## Reporting Bugs

- Use the GitHub issue tracker
- Include steps to reproduce
- Include system information
CONTRIBUTING
        echo "✅ Created CONTRIBUTING.md"
        ;;
        
    license)
        cat > LICENSE << 'LICENSE'
MIT License

Copyright (c) $(date +%Y) $USER

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
LICENSE
        echo "✅ Created LICENSE"
        ;;
        
    *)
        echo "Usage: gen-docs [readme|contributing|license]"
        exit 1
        ;;
esac
EOF
    
    chmod +x "$HOME/.local/bin/gen-docs"
    
    success "Documentation helpers created"
}

# ==============================================================================
# Main Execution
# ==============================================================================

main() {
    info "Starting workspace structure initialization..."
    
    # Run all setup functions
    create_directory_structure
    create_project_templates
    create_project_command
    create_navigation_helpers
    create_documentation_helpers
    
    echo ""
    success "Workspace structure initialization complete!"
    info "Commands available:"
    echo "  - new-project: Create new projects from templates"
    echo "  - projects: List projects by category"
    echo "  - proj: Quick project switcher"
    echo "  - dev: Jump to Development directory"
    echo "  - gen-docs: Generate documentation templates"
    echo ""
    info "Try: new-project python test-app"
}

# Execute main function
main "$@"
