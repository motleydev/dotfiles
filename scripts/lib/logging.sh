#!/usr/bin/env bash
# Logging Library for Dotfiles Scripts
#
# REASONING: Consistent logging across all scripts improves debugging and
# provides clear feedback to users. This library provides colored output
# functions that make script output easy to understand at a glance.

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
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
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

debug() {
    if [[ "${DEBUG:-}" == "1" ]]; then
        echo -e "${PURPLE}[DEBUG]${NC} $1" >&2
    fi
}

# Progress indicators
start_spinner() {
    local pid=$1
    local delay=0.1
    local spinstr='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
    
    echo -n " "
    while ps -p $pid > /dev/null 2>&1; do
        local temp=${spinstr#?}
        printf " [%c]  " "$spinstr"
        local spinstr=$temp${spinstr%"$temp"}
        sleep $delay
        printf "\b\b\b\b\b\b"
    done
    printf "    \b\b\b\b"
}

progress() {
    local current=$1
    local total=$2
    local prefix="${3:-Progress}"
    
    local percent=$((current * 100 / total))
    local filled=$((percent / 2))
    local empty=$((50 - filled))
    
    printf "\r%s: [" "$prefix"
    printf "%${filled}s" | tr ' ' '='
    printf "%${empty}s" | tr ' ' ' '
    printf "] %d%%" $percent
    
    if [[ $current -eq $total ]]; then
        echo
    fi
}

# Confirmation prompt
confirm() {
    local prompt="${1:-Are you sure?}"
    local default="${2:-n}"
    
    if [[ "$default" == "y" ]]; then
        prompt="$prompt [Y/n] "
    else
        prompt="$prompt [y/N] "
    fi
    
    read -r -p "$prompt" response
    response=${response:-$default}
    response=${response,,}  # lowercase
    
    [[ "$response" == "y" ]] || [[ "$response" == "yes" ]]
}

# Section headers for better organization
section() {
    echo
    echo -e "${CYAN}==== $1 ====${NC}"
    echo
}

# Execution helpers
run_command() {
    local cmd="$1"
    local description="${2:-Running command}"
    
    if [[ "${DRY_RUN:-}" == "1" ]]; then
        info "[DRY RUN] Would execute: $cmd"
        return 0
    fi
    
    debug "Executing: $cmd"
    
    if [[ "${VERBOSE:-}" == "1" ]]; then
        info "$description"
        eval "$cmd"
    else
        eval "$cmd" >/dev/null 2>&1
    fi
    
    local status=$?
    if [[ $status -eq 0 ]]; then
        success "$description"
    else
        error "$description failed with status $status"
    fi
    
    return $status
}

# Check requirements
require_command() {
    local cmd="$1"
    local package="${2:-$cmd}"
    
    if ! command -v "$cmd" &>/dev/null; then
        error "Required command '$cmd' not found"
        info "Install with: brew install $package"
        return 1
    fi
    
    return 0
}

require_file() {
    local file="$1"
    local message="${2:-Required file not found: $file}"
    
    if [[ ! -f "$file" ]]; then
        error "$message"
        return 1
    fi
    
    return 0
}

# Platform detection
is_macos() {
    [[ "$OSTYPE" == "darwin"* ]]
}

is_linux() {
    [[ "$OSTYPE" == "linux-gnu"* ]]
}

get_platform() {
    if is_macos; then
        echo "macos"
    elif is_linux; then
        echo "linux"
    else
        echo "unknown"
    fi
}

# Export all functions
export -f info success warning error debug
export -f start_spinner progress confirm section
export -f run_command require_command require_file
export -f is_macos is_linux get_platform
