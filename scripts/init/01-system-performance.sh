#!/usr/bin/env bash
# System Performance Initialization Script
# 
# REASONING: Development environments often hit system limits that aren't obvious until
# something fails mysteriously. File descriptor limits are a common culprit when running
# Docker containers, multiple databases, or webpack dev servers. Setting these proactively
# prevents "too many open files" errors that are hard to debug on a new machine.
#
# Author: Jesse Martin Dotfiles
# Date: 2024

set -euo pipefail

# Import logging functions
source "$(dirname "$0")/../lib/logging.sh" 2>/dev/null || {
    # Fallback if logging.sh doesn't exist yet
    info() { echo "[INFO] $1"; }
    success() { echo "[SUCCESS] $1"; }
    warning() { echo "[WARNING] $1"; }
    error() { echo "[ERROR] $1"; exit 1; }
}

info "Configuring system performance settings..."

# ==============================================================================
# File Descriptor Limits
# ==============================================================================
# REASONING: Modern development involves many concurrent connections:
# - Each Docker container uses multiple file descriptors
# - Webpack/Node.js dev servers open thousands of file watchers
# - Database connections, API calls, and WebSocket connections all count
# - Default limits (often 256-1024) are far too low for development
#
# We set both soft and hard limits to prevent any single process from consuming
# all resources while ensuring legitimate development tasks have enough headroom.

configure_file_limits() {
    info "Setting file descriptor limits..."
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS uses launchctl for system-wide limits
        # REASONING: macOS has multiple limit systems that need coordination:
        # - launchctl for system-wide limits
        # - sysctl for kernel parameters  
        # - ulimit for shell session limits
        
        # Check current limits
        current_limit=$(launchctl limit maxfiles | awk '{print $2}')
        if [[ "$current_limit" -lt 65536 ]]; then
            info "Current limit is $current_limit, increasing to 65536..."
            
            # Set for current session
            sudo launchctl limit maxfiles 65536 200000
            
            # Persist across reboots
            # REASONING: Without persistence, you'll hit limits again after reboot
            # and wonder why things that worked yesterday are failing today
            if [[ ! -f /Library/LaunchDaemons/limit.maxfiles.plist ]]; then
                sudo tee /Library/LaunchDaemons/limit.maxfiles.plist > /dev/null << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>limit.maxfiles</string>
    <key>ProgramArguments</key>
    <array>
        <string>launchctl</string>
        <string>limit</string>
        <string>maxfiles</string>
        <string>65536</string>
        <string>200000</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
EOF
                sudo launchctl load -w /Library/LaunchDaemons/limit.maxfiles.plist
            fi
            success "File limits increased to 65536"
        else
            success "File limits already configured: $current_limit"
        fi
        
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux uses /etc/security/limits.conf
        # REASONING: Linux separates soft (default) and hard (maximum) limits
        # We set both to ensure consistency across different shells and tools
        
        if ! grep -q "^* soft nofile 65536" /etc/security/limits.conf 2>/dev/null; then
            info "Adding file descriptor limits to /etc/security/limits.conf..."
            echo "# Added by dotfiles initialization" | sudo tee -a /etc/security/limits.conf
            echo "* soft nofile 65536" | sudo tee -a /etc/security/limits.conf
            echo "* hard nofile 65536" | sudo tee -a /etc/security/limits.conf
            echo "root soft nofile 65536" | sudo tee -a /etc/security/limits.conf
            echo "root hard nofile 65536" | sudo tee -a /etc/security/limits.conf
            
            # Also update systemd limits for services
            # REASONING: Systemd services don't read limits.conf, leading to
            # confusing situations where manual commands work but services fail
            if [[ -d /etc/systemd ]]; then
                sudo mkdir -p /etc/systemd/system.conf.d
                echo "[Manager]" | sudo tee /etc/systemd/system.conf.d/limits.conf
                echo "DefaultLimitNOFILE=65536" | sudo tee -a /etc/systemd/system.conf.d/limits.conf
            fi
            
            success "File limits configured (requires logout/login to take effect)"
        else
            success "File limits already configured"
        fi
    fi
    
    # Add to shell configuration for immediate effect
    # REASONING: System limits don't apply to current shell session, so we
    # also set ulimit to fix the immediate environment
    if ! grep -q "ulimit -n 65536" ~/.zshrc 2>/dev/null; then
        echo "" >> ~/.zshrc
        echo "# Increase file descriptor limit for development" >> ~/.zshrc
        echo "ulimit -n 65536 2>/dev/null || true" >> ~/.zshrc
    fi
}

# ==============================================================================
# Docker Performance Optimization
# ==============================================================================
# REASONING: Docker Desktop on macOS has performance issues with file syncing.
# These settings optimize for development workflows where build speed matters
# more than perfect crash recovery. BuildKit improves caching and parallelism.

configure_docker() {
    info "Optimizing Docker configuration..."
    
    mkdir -p ~/.docker
    
    # Create optimized Docker daemon configuration
    # REASONING for each setting:
    # - buildkit: Faster builds with better caching
    # - experimental: Access to new features like buildx
    # - max-concurrent-downloads: Faster image pulls on good connections
    # - max-concurrent-uploads: Faster pushes to registries
    # - storage-driver: overlay2 is most performant
    # - default-ulimits: Prevent container file limit issues
    
    cat > ~/.docker/daemon.json << 'EOF'
{
  "builder": {
    "gc": {
      "defaultKeepStorage": "20GB",
      "enabled": true
    }
  },
  "experimental": true,
  "features": {
    "buildkit": true
  },
  "max-concurrent-downloads": 10,
  "max-concurrent-uploads": 10,
  "default-ulimits": {
    "nofile": {
      "Hard": 64000,
      "Soft": 64000
    }
  }
}
EOF
    
    # Platform-specific Docker optimizations
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # REASONING: macOS file system events are expensive. Excluding
        # node_modules and similar directories dramatically improves performance
        if command -v docker &>/dev/null; then
            # Add to Docker Desktop settings if possible
            info "Note: For best performance, exclude these from File Sharing in Docker Desktop:"
            echo "  - node_modules"
            echo "  - .git"
            echo "  - vendor"
            echo "  - target"
            echo "  - dist"
        fi
    fi
    
    success "Docker configuration optimized"
}

# ==============================================================================
# Memory and Swap Configuration (Linux only)
# ==============================================================================
# REASONING: Development can be memory intensive. Proper swap configuration
# prevents OOM kills while maintaining system responsiveness. Swappiness of 10
# means the system will prefer keeping things in RAM but use swap before killing.

configure_memory_linux() {
    if [[ "$OSTYPE" != "linux-gnu"* ]]; then
        return 0
    fi
    
    info "Configuring memory settings for Linux..."
    
    # Set swappiness to 10 (default is often 60)
    # REASONING: Lower swappiness keeps development tools responsive by
    # preferring RAM, but still allows swap usage under pressure
    if [[ -f /proc/sys/vm/swappiness ]]; then
        current_swappiness=$(cat /proc/sys/vm/swappiness)
        if [[ "$current_swappiness" -gt 10 ]]; then
            echo 10 | sudo tee /proc/sys/vm/swappiness
            echo "vm.swappiness = 10" | sudo tee -a /etc/sysctl.conf
            info "Set swappiness to 10 (was $current_swappiness)"
        fi
    fi
    
    # Configure OOM killer to be less aggressive
    # REASONING: The OOM killer often targets development processes like
    # Chrome (for testing) or Docker containers. This makes it less aggressive.
    echo -1000 | sudo tee /proc/$$/oom_score_adj 2>/dev/null || true
    
    success "Memory configuration complete"
}

# ==============================================================================
# Network Buffer Optimization
# ==============================================================================
# REASONING: Development involves lots of network traffic - API calls, Docker
# pulls, package downloads. Larger buffers improve throughput for these tasks.

configure_network_buffers() {
    info "Optimizing network buffers..."
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS network optimizations
        # REASONING: macOS has conservative defaults for compatibility.
        # These settings improve throughput for development workloads.
        
        # Increase maximum socket buffer size
        sudo sysctl -w kern.ipc.maxsockbuf=8388608 2>/dev/null || true
        
        # Increase TCP send/receive buffer space
        sudo sysctl -w net.inet.tcp.sendspace=262144 2>/dev/null || true
        sudo sysctl -w net.inet.tcp.recvspace=262144 2>/dev/null || true
        
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux network optimizations
        # REASONING: These settings improve performance for:
        # - Docker image pulls/pushes
        # - npm/pip package downloads  
        # - API development and testing
        
        # Only apply if not already configured
        if ! grep -q "^net.core.rmem_max" /etc/sysctl.conf 2>/dev/null; then
            cat << 'EOF' | sudo tee -a /etc/sysctl.conf
# Network optimizations for development
net.core.rmem_max = 134217728
net.core.wmem_max = 134217728
net.ipv4.tcp_rmem = 4096 87380 134217728
net.ipv4.tcp_wmem = 4096 65536 134217728
net.ipv4.tcp_congestion_control = bbr
net.core.default_qdisc = fq
EOF
            sudo sysctl -p
        fi
    fi
    
    success "Network buffers optimized"
}

# ==============================================================================
# Development-Specific Kernel Parameters
# ==============================================================================
# REASONING: These parameters prevent common development issues:
# - file watching limits for hot-reload
# - port range for microservices
# - connection tracking for docker/k8s

configure_kernel_params() {
    info "Setting development-friendly kernel parameters..."
    
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Increase inotify watches for file watching (webpack, nodemon, etc)
        # REASONING: Each file watcher consumes an inotify watch. Modern projects
        # can have thousands of files, and the default (8192) is too low.
        current_watches=$(cat /proc/sys/fs/inotify/max_user_watches 2>/dev/null || echo 8192)
        if [[ "$current_watches" -lt 524288 ]]; then
            echo 524288 | sudo tee /proc/sys/fs/inotify/max_user_watches
            echo "fs.inotify.max_user_watches = 524288" | sudo tee -a /etc/sysctl.conf
            info "Increased inotify watches from $current_watches to 524288"
        fi
        
        # Increase local port range
        # REASONING: Microservices and integration tests can exhaust ports.
        # This expands the range for ephemeral ports.
        echo "net.ipv4.ip_local_port_range = 1024 65535" | sudo tee -a /etc/sysctl.conf
        
        # Apply settings
        sudo sysctl -p 2>/dev/null || true
    fi
    
    success "Kernel parameters configured"
}

# ==============================================================================
# Create Performance Monitoring Functions
# ==============================================================================
# REASONING: After setting limits, we need ways to verify they're working and
# monitor when we're approaching them. These functions help diagnose issues.

create_monitoring_functions() {
    info "Adding performance monitoring functions to shell..."
    
    cat >> ~/.zshrc << 'EOF'

# Performance monitoring functions added by dotfiles
# REASONING: These help diagnose when you're hitting system limits

# Check current file descriptor usage
fd-check() {
    echo "📊 File Descriptor Usage:"
    echo "========================"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "System limit: $(launchctl limit maxfiles | awk '{print $2}')"
        echo "Current shell limit: $(ulimit -n)"
        echo ""
        echo "Top FD users:"
        lsof | awk '{print $2}' | sort | uniq -c | sort -rn | head -10
    else
        echo "System limit: $(cat /proc/sys/fs/file-max)"
        echo "Current shell limit: $(ulimit -n)"
        echo ""
        echo "System-wide usage: $(cat /proc/sys/fs/file-nr)"
        echo ""
        echo "Top FD users:"
        ls -1 /proc/*/fd 2>/dev/null | cut -d/ -f3 | sort | uniq -c | sort -rn | head -10
    fi
}

# Check memory pressure
mem-check() {
    echo "💾 Memory Status:"
    echo "================"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages\s+([^:]+)[^\d]+(\d+)/ and printf("%-16s % 16.2f MB\n", "$1:", $2 * $size / 1048576);'
        echo ""
        echo "Memory Pressure: $(memory_pressure | grep "System-wide memory" | cut -d: -f2)"
    else
        free -h
        echo ""
        echo "Top memory users:"
        ps aux --sort=-%mem | head -5
    fi
}

# Check Docker resource usage
docker-check() {
    if command -v docker &>/dev/null; then
        echo "🐳 Docker Resource Usage:"
        echo "========================"
        docker system df
        echo ""
        echo "Container resources:"
        docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}\t{{.BlockIO}}"
    else
        echo "Docker not installed"
    fi
}

# Combined system health check
sys-health() {
    echo "🏥 System Health Check"
    echo "===================="
    echo ""
    fd-check
    echo ""
    mem-check
    echo ""
    docker-check
}
EOF
    
    success "Monitoring functions added to shell"
}

# ==============================================================================
# Main Execution
# ==============================================================================

main() {
    info "Starting system performance initialization..."
    
    # Run all configurations
    configure_file_limits
    configure_docker
    configure_memory_linux
    configure_network_buffers
    configure_kernel_params
    create_monitoring_functions
    
    echo ""
    success "System performance initialization complete!"
    info "Run 'sys-health' to check system status"
    info "Some changes require a restart to take full effect"
}

# Execute main function
main "$@"
