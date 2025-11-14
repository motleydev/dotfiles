# Template: Creating a New Init Script

## Overview
This template helps you create initialization scripts that set up specific aspects of a development environment.

## Structure

```bash
#!/usr/bin/env bash
# [Script Purpose] - Brief one-line description
#
# REASONING: [Detailed explanation of why this initialization is needed,
# what problems it solves, and what it sets up. This should be 3-5 lines
# explaining the context and importance.]
#
# Author: [Your Name]
# Date: [YYYY-MM-DD]

set -euo pipefail

# Import logging functions
source "$(dirname "$0")/../lib/logging.sh" 2>/dev/null || {
    info() { echo "[INFO] $1"; }
    success() { echo "[SUCCESS] $1"; }
    warning() { echo "[WARNING] $1"; }
    error() { echo "[ERROR] $1"; exit 1; }
}

info "Starting [description] initialization..."

# ==============================================================================
# [Section 1 Name]
# ==============================================================================
# REASONING: [Explain why this section exists and what it accomplishes]

function_name() {
    info "Doing specific task..."
    
    # Implementation with error handling
    if [[ condition ]]; then
        # Do something
        success "Task completed"
    else
        warning "Task skipped because..."
    fi
}

# ==============================================================================
# [Section 2 Name]
# ==============================================================================
# REASONING: [Explain this section's purpose]

another_function() {
    info "Setting up another component..."
    
    # Platform-specific logic
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS specific
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux specific
    fi
    
    success "Component configured"
}

# ==============================================================================
# Main Execution
# ==============================================================================

main() {
    info "Starting [script purpose]..."
    
    # Run functions in logical order
    function_name
    another_function
    
    echo ""
    success "[Script purpose] complete!"
    info "What was configured:"
    echo "  - [Thing 1]"
    echo "  - [Thing 2]"
    echo "  - [Thing 3]"
    echo ""
    info "Next steps:"
    echo "  - [Action user might take]"
}

# Execute main function
main "$@"
```

## Example: Performance Monitoring Setup

```bash
#!/usr/bin/env bash
# Performance Monitoring Setup - Configures system monitoring tools
#
# REASONING: Development work benefits from understanding system resource usage.
# This script sets up monitoring tools and dashboards to track CPU, memory,
# disk, and network usage, helping identify bottlenecks and optimize performance.
#
# Author: Jesse Martin
# Date: 2024-01-15

set -euo pipefail

source "$(dirname "$0")/../lib/logging.sh"

info "Starting performance monitoring setup..."

# ==============================================================================
# Install Monitoring Tools
# ==============================================================================
# REASONING: These tools provide real-time and historical performance data

install_monitoring_tools() {
    info "Installing monitoring tools..."
    
    if command -v brew &>/dev/null; then
        # Install if not present
        for tool in htop glances duf ncdu; do
            if ! command -v "$tool" &>/dev/null; then
                info "Installing $tool..."
                brew install "$tool"
            fi
        done
    else
        warning "Homebrew not found, skipping tool installation"
    fi
    
    success "Monitoring tools ready"
}

# ==============================================================================
# Create Monitoring Functions
# ==============================================================================
# REASONING: Quick commands to check system state improve debugging efficiency

create_monitoring_functions() {
    info "Adding monitoring functions to shell..."
    
    cat >> ~/.zshrc << 'EOF'

# Performance monitoring functions
perf-check() {
    echo "🔍 System Performance Check"
    echo "========================="
    echo ""
    
    # CPU and Load
    echo "CPU & Load:"
    uptime
    echo ""
    
    # Memory
    echo "Memory Usage:"
    if command -v free &>/dev/null; then
        free -h
    else
        vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages\s+([^:]+)[^\d]+(\d+)/ and printf("%-16s % 16.2f MB\n", "$1:", $2 * $size / 1048576);'
    fi
    echo ""
    
    # Disk
    echo "Disk Usage:"
    df -h | grep -E '^/|Filesystem'
    echo ""
    
    # Top processes
    echo "Top Processes by CPU:"
    ps aux | sort -nr -k 3 | head -5
}

# Watch system resources
perf-watch() {
    if command -v glances &>/dev/null; then
        glances
    elif command -v htop &>/dev/null; then
        htop
    else
        top
    fi
}
EOF
    
    success "Monitoring functions added"
}

# ==============================================================================
# Setup Logging
# ==============================================================================
# REASONING: Historical data helps identify patterns and recurring issues

setup_performance_logging() {
    info "Setting up performance logging..."
    
    local log_dir="$HOME/.local/log/performance"
    mkdir -p "$log_dir"
    
    # Create logging script
    cat > "$HOME/.local/bin/log-performance" << 'EOF'
#!/usr/bin/env bash
# Log system performance metrics

LOG_DIR="$HOME/.local/log/performance"
LOG_FILE="$LOG_DIR/metrics-$(date +%Y%m%d).log"

{
    echo "=== $(date '+%Y-%m-%d %H:%M:%S') ==="
    
    # Load average
    echo "Load: $(uptime | awk -F'load average:' '{print $2}')"
    
    # Memory
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "Memory: $(ps aux | awk '{sum+=$4} END {print sum"%"}')"
    else
        echo "Memory: $(free | grep Mem | awk '{print ($3/$2) * 100.0"%"}')"
    fi
    
    # Disk
    echo "Disk: $(df -h / | tail -1 | awk '{print $5}')"
    
    # Docker if running
    if docker info &>/dev/null; then
        echo "Docker: $(docker ps -q | wc -l) containers"
    fi
    
    echo ""
} >> "$LOG_FILE"
EOF
    
    chmod +x "$HOME/.local/bin/log-performance"
    
    # Add cron job (commented out by default)
    echo "# Add to crontab for automatic logging:" > "$log_dir/crontab.example"
    echo "*/5 * * * * $HOME/.local/bin/log-performance" >> "$log_dir/crontab.example"
    
    success "Performance logging configured"
}

# ==============================================================================
# Main Execution
# ==============================================================================

main() {
    info "Starting performance monitoring setup..."
    
    install_monitoring_tools
    create_monitoring_functions
    setup_performance_logging
    
    echo ""
    success "Performance monitoring setup complete!"
    info "Available commands:"
    echo "  - perf-check: Quick system performance check"
    echo "  - perf-watch: Real-time monitoring"
    echo "  - log-performance: Log current metrics"
    echo ""
    info "Tools installed:"
    echo "  - htop: Interactive process viewer"
    echo "  - glances: System monitoring dashboard"
    echo "  - duf: Better disk usage"
    echo "  - ncdu: Interactive disk usage analyzer"
}

main "$@"
```

## Best Practices

### 1. Clear Purpose
- One script = one concern
- Name indicates what it does
- REASONING explains why it exists

### 2. Idempotent Operations
```bash
# Check before creating
if [[ ! -f "$config_file" ]]; then
    create_config
fi

# Check before installing
if ! command -v tool &>/dev/null; then
    install_tool
fi
```

### 3. Platform Awareness
```bash
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux
else
    warning "Unsupported platform: $OSTYPE"
fi
```

### 4. Error Handling
```bash
# Exit on error
set -euo pipefail

# Handle specific failures
if ! command_that_might_fail; then
    warning "Non-critical failure, continuing..."
fi

# Cleanup on exit
trap cleanup EXIT
```

### 5. User Feedback
```bash
info "Starting task..."      # Blue info
success "Task complete!"     # Green success
warning "Skipping task..."   # Yellow warning
error "Task failed!"         # Red error (exits)
```

### 6. Progress Indication
```bash
echo -n "Waiting for service to start..."
for i in {1..30}; do
    if service_is_ready; then
        echo " ✅"
        break
    fi
    echo -n "."
    sleep 1
done
```

## Testing Your Script

```bash
# Syntax check
bash -n your-script.sh

# Dry run (add --dry-run support)
if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=true
fi

# Verbose mode
if [[ "${VERBOSE:-}" == "1" ]]; then
    set -x
fi

# Test in clean environment
docker run -it -v $PWD:/scripts ubuntu:latest
/scripts/init/your-script.sh
```

## Naming Convention

```
XX-category-description.sh

Where XX is:
01-09: System level (performance, security)
10-19: Development environment (workspace, tools)
20-29: Languages and frameworks
30-39: Services and databases
40-49: Cloud and deployment
50-59: Monitoring and logging
60-69: Security and compliance
70-79: Team and collaboration
80-89: Personal productivity
90-99: Experimental/optional
```

## Documentation

Each script should have:
1. Clear header with purpose
2. REASONING blocks for complex sections
3. Comments for non-obvious logic
4. Success output showing what was done
5. Next steps for the user
