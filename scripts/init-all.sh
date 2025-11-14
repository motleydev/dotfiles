#!/usr/bin/env bash
# Master Initialization Script
#
# REASONING: Setting up a new development machine involves many steps that need
# to be executed in the correct order. This master script orchestrates all the
# initialization scripts, handles dependencies, and provides a smooth setup
# experience with clear progress indication and error recovery.
#
# Author: Jesse Martin Dotfiles
# Date: 2024

set -euo pipefail

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INIT_DIR="$SCRIPT_DIR/init"

# Import logging functions
source "$SCRIPT_DIR/lib/logging.sh"

# Show banner
show_banner() {
    echo
    echo "═══════════════════════════════════════════════════════════════"
    echo "           🚀 Dotfiles Development Environment Setup"
    echo "═══════════════════════════════════════════════════════════════"
    echo
    echo "This script will initialize your development environment with:"
    echo "  • System performance optimizations"
    echo "  • Organized workspace structure"
    echo "  • Network diagnostics and tools"
    echo "  • Git workspace management"
    echo "  • SSH key setup and configuration"
    echo "  • Database management utilities"
    echo
}

# Check prerequisites
check_prerequisites() {
    section "Checking Prerequisites"
    
    local ready=true
    
    # Check OS
    info "Operating System: $(get_platform)"
    if [[ "$(get_platform)" == "unknown" ]]; then
        error "Unsupported operating system"
        ready=false
    fi
    
    # Check essential commands
    local required_commands=(
        "git:git"
        "curl:curl"
        "docker:docker"
    )
    
    for cmd_spec in "${required_commands[@]}"; do
        IFS=':' read -r cmd package <<< "$cmd_spec"
        if require_command "$cmd" "$package"; then
            success "$cmd is available"
        else
            ready=false
        fi
    done
    
    # Check dotfiles installation
    if [[ -d "$HOME/.dotfiles" ]]; then
        success "Dotfiles are installed"
    else
        warning "Dotfiles not found at ~/.dotfiles"
        info "Run the main installation first: ./scripts/install.sh"
        ready=false
    fi
    
    if [[ "$ready" == "false" ]]; then
        error "Prerequisites not met. Please fix the issues above."
        exit 1
    fi
    
    success "All prerequisites met"
}

# Run initialization script
run_init_script() {
    local script="$1"
    local name="$2"
    local description="$3"
    
    echo
    section "$name"
    info "$description"
    echo
    
    if [[ ! -x "$script" ]]; then
        chmod +x "$script"
    fi
    
    if [[ "${DRY_RUN:-}" == "1" ]]; then
        info "[DRY RUN] Would run: $script"
        return 0
    fi
    
    # Run with error handling
    if "$script"; then
        success "$name completed successfully"
        return 0
    else
        error "$name failed"
        return 1
    fi
}

# Main initialization
main() {
    show_banner
    
    # Parse arguments
    local dry_run=false
    local selective=false
    local components=()
    
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dry-run)
                export DRY_RUN=1
                dry_run=true
                shift
                ;;
            --verbose|-v)
                export VERBOSE=1
                shift
                ;;
            --debug)
                export DEBUG=1
                export VERBOSE=1
                shift
                ;;
            --help|-h)
                usage
                exit 0
                ;;
            *)
                selective=true
                components+=("$1")
                shift
                ;;
        esac
    done
    
    if [[ "$dry_run" == "true" ]]; then
        warning "DRY RUN MODE - No changes will be made"
    fi
    
    # Check prerequisites
    check_prerequisites
    
    # Define initialization scripts
    declare -A init_scripts=(
        ["01-system-performance"]="System Performance:Configures file limits, Docker optimization, and monitoring"
        ["02-workspace-structure"]="Workspace Structure:Creates project directories and templates"
        ["03-network-diagnostics"]="Network Diagnostics:Sets up network troubleshooting tools"
        ["04-git-workspace"]="Git Workspace:Configures repository state management"
        ["05-ssh-setup"]="SSH Setup:Generates keys and optimizes configuration"
        ["06-database-setup"]="Database Management:Installs database utilities and helpers"
    )
    
    # Track progress
    local total=${#init_scripts[@]}
    local current=0
    local failed=()
    
    echo
    info "Starting initialization process..."
    echo
    
    # Run scripts in order
    for script_base in $(printf '%s\n' "${!init_scripts[@]}" | sort); do
        IFS=':' read -r name description <<< "${init_scripts[$script_base]}"
        
        # Check if selective mode
        if [[ "$selective" == "true" ]]; then
            local should_run=false
            for component in "${components[@]}"; do
                if [[ "$script_base" == *"$component"* ]] || [[ "$name" == *"$component"* ]]; then
                    should_run=true
                    break
                fi
            done
            
            if [[ "$should_run" == "false" ]]; then
                continue
            fi
        fi
        
        ((current++))
        
        local script_path="$INIT_DIR/${script_base}.sh"
        
        if [[ -f "$script_path" ]]; then
            progress $current $total "Initialization Progress"
            
            if ! run_init_script "$script_path" "$name" "$description"; then
                failed+=("$name")
                
                if confirm "Continue with remaining scripts?" "y"; then
                    continue
                else
                    error "Initialization aborted"
                    exit 1
                fi
            fi
        else
            warning "Script not found: $script_path"
            failed+=("$name")
        fi
    done
    
    # Summary
    echo
    section "Initialization Summary"
    
    if [[ ${#failed[@]} -eq 0 ]]; then
        success "All initialization scripts completed successfully! 🎉"
        echo
        info "Your development environment is ready!"
        echo
        info "Next steps:"
        echo "  1. Restart your terminal to load all changes"
        echo "  2. Run 'netcheck' to verify network connectivity"
        echo "  3. Run 'sys-health' to check system status"
        echo "  4. Run 'db list' to see available databases"
        echo "  5. Run 'git-status-all' to check your repositories"
    else
        warning "Initialization completed with errors"
        echo
        error "Failed components:"
        for component in "${failed[@]}"; do
            echo "  - $component"
        done
        echo
        info "You can re-run specific components with:"
        echo "  $0 <component-name>"
    fi
    
    # Save initialization state
    local state_file="$HOME/.config/dotfiles-init-state"
    mkdir -p "$(dirname "$state_file")"
    
    {
        echo "# Dotfiles Initialization State"
        echo "# Generated: $(date)"
        echo ""
        echo "INIT_COMPLETED=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
        echo "INIT_VERSION=1.0"
        echo "INIT_PLATFORM=$(get_platform)"
        echo "INIT_FAILED=(${failed[*]})"
    } > "$state_file"
    
    if [[ "$dry_run" == "true" ]]; then
        warning "DRY RUN COMPLETE - No actual changes were made"
    fi
}

# Show usage
usage() {
    cat << USAGE
Usage: $(basename "$0") [OPTIONS] [COMPONENTS...]

Initialize development environment with optimized settings.

OPTIONS:
    --dry-run          Show what would be done without making changes
    --verbose, -v      Show detailed output
    --debug            Enable debug output (implies --verbose)
    --help, -h         Show this help message

COMPONENTS:
    Run only specific initialization components:
    - system, performance     System performance optimizations
    - workspace, structure    Workspace directory structure
    - network, diagnostics    Network diagnostic tools
    - git, workspace         Git repository management
    - ssh                    SSH key setup
    - database, db          Database utilities

EXAMPLES:
    # Run all initializations
    $(basename "$0")
    
    # Dry run to see what would happen
    $(basename "$0") --dry-run
    
    # Run only network and SSH setup
    $(basename "$0") network ssh
    
    # Verbose output for debugging
    $(basename "$0") --verbose

NOTES:
    - Scripts are run in a specific order to handle dependencies
    - Failed scripts can be re-run individually
    - State is saved to ~/.config/dotfiles-init-state
USAGE
}

# Execute main function
main "$@"
