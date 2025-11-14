#!/usr/bin/env bash
# Network and Connectivity Diagnostics Script (continued)
#
# REASONING: Network issues are the #1 time waster when setting up a new machine.
# Corporate proxies, DNS problems, firewall rules, and VPN configurations can all
# break in subtle ways. This script provides immediate diagnostic tools and fixes
# for common issues, saving hours of debugging "why won't this download work?"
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

info "Setting up network diagnostics and tools..."

# ==============================================================================
# Network Diagnostic Functions
# ==============================================================================
# REASONING: When something doesn't work on a new machine, you need to quickly
# determine: Is it DNS? Proxy? Firewall? These functions provide immediate
# answers and help isolate the problem layer by layer.

create_network_functions() {
    info "Adding network diagnostic functions..."
    
    cat >> ~/.zshrc << 'EOF'

# Network diagnostics added by dotfiles
# REASONING: Quick network troubleshooting saves hours of debugging

# Comprehensive network check
netcheck() {
    echo "🌐 Network Connectivity Report"
    echo "=============================="
    echo ""
    
    # 1. Basic connectivity - can we reach the internet at all?
    # REASONING: Start with the most basic test using a reliable IP
    echo "📡 Layer 3 (IP) Connectivity:"
    if ping -c 1 -W 2 1.1.1.1 &>/dev/null; then
        echo "  ✅ Can reach 1.1.1.1 (Cloudflare DNS)"
    else
        echo "  ❌ Cannot reach 1.1.1.1 - No internet connection"
    fi
    
    if ping -c 1 -W 2 8.8.8.8 &>/dev/null; then
        echo "  ✅ Can reach 8.8.8.8 (Google DNS)"
    else
        echo "  ❌ Cannot reach 8.8.8.8"
    fi
    
    # 2. DNS Resolution - can we resolve names?
    # REASONING: DNS is often misconfigured on new machines
    echo ""
    echo "🔍 DNS Resolution:"
    if host google.com &>/dev/null; then
        echo "  ✅ Can resolve google.com"
        echo "  📍 DNS Servers:"
        if [[ "$OSTYPE" == "darwin"* ]]; then
            scutil --dns | grep "nameserver\[[0-9]*\]" | sort -u | head -5 | sed 's/^/    /'
        else
            grep "^nameserver" /etc/resolv.conf | head -5 | sed 's/^/    /'
        fi
    else
        echo "  ❌ Cannot resolve google.com - DNS issue"
    fi
    
    # 3. HTTP/HTTPS connectivity - can we make web requests?
    # REASONING: Even with working DNS, proxies or firewalls might block HTTP
    echo ""
    echo "🔒 HTTP/HTTPS Connectivity:"
    
    # Test HTTP
    if curl -s -o /dev/null -w "%{http_code}" --max-time 5 http://example.com | grep -q "200\|301\|302"; then
        echo "  ✅ HTTP works (http://example.com)"
    else
        echo "  ❌ HTTP blocked or not working"
    fi
    
    # Test HTTPS
    if curl -s -o /dev/null -w "%{http_code}" --max-time 5 https://example.com | grep -q "200"; then
        echo "  ✅ HTTPS works (https://example.com)"
    else
        echo "  ❌ HTTPS blocked or not working"
    fi
    
    # 4. Common developer endpoints
    # REASONING: These are critical for development work
    echo ""
    echo "🛠️  Developer Endpoints:"
    
    local endpoints=(
        "github.com:443:GitHub"
        "api.github.com:443:GitHub API"
        "registry.npmjs.org:443:npm Registry"
        "pypi.org:443:PyPI"
        "hub.docker.com:443:Docker Hub"
    )
    
    for endpoint in "${endpoints[@]}"; do
        IFS=':' read -r host port name <<< "$endpoint"
        if nc -z -w2 "$host" "$port" 2>/dev/null; then
            echo "  ✅ Can reach $name ($host:$port)"
        else
            echo "  ❌ Cannot reach $name ($host:$port)"
        fi
    done
    
    # 5. Proxy detection
    # REASONING: Proxies are common in corporate environments
    echo ""
    echo "🔐 Proxy Configuration:"
    if [[ -n "${HTTP_PROXY:-}" ]] || [[ -n "${HTTPS_PROXY:-}" ]]; then
        echo "  ⚠️  Proxy is configured:"
        [[ -n "${HTTP_PROXY:-}" ]] && echo "    HTTP_PROXY=$HTTP_PROXY"
        [[ -n "${HTTPS_PROXY:-}" ]] && echo "    HTTPS_PROXY=$HTTPS_PROXY"
        [[ -n "${NO_PROXY:-}" ]] && echo "    NO_PROXY=$NO_PROXY"
    else
        echo "  ℹ️  No proxy configured"
    fi
    
    # 6. Network interfaces
    # REASONING: Multiple interfaces can cause routing issues
    echo ""
    echo "🖧  Network Interfaces:"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        ifconfig | grep -E "^[a-z]|inet " | grep -B1 "inet " | grep -v "^--" | paste - - | grep -v "127.0.0.1" | head -5
    else
        ip -br addr show | grep -v "^lo" | head -5
    fi
    
    # 7. Speed test (optional)
    echo ""
    echo "💨 Network Speed:"
    if command -v speedtest-cli &>/dev/null; then
        echo "  Running speed test..."
        speedtest-cli --simple 2>/dev/null || echo "  ⚠️  Speed test failed"
    else
        echo "  ℹ️  Install speedtest-cli for speed testing"
    fi
}

# DNS troubleshooting
# REASONING: DNS issues are incredibly common and frustrating
dnscheck() {
    echo "🔍 DNS Diagnostic Report"
    echo "======================"
    echo ""
    
    # Test multiple DNS servers
    # REASONING: Helps identify if it's a specific DNS server issue
    local dns_servers=(
        "1.1.1.1:Cloudflare"
        "8.8.8.8:Google"
        "9.9.9.9:Quad9"
        "208.67.222.222:OpenDNS"
    )
    
    echo "Testing DNS servers..."
    for server_info in "${dns_servers[@]}"; do
        IFS=':' read -r server name <<< "$server_info"
        if dig @"$server" google.com +short +time=2 &>/dev/null; then
            local response_time=$(dig @"$server" google.com +time=2 +stats | grep "Query time:" | awk '{print $4}')
            echo "  ✅ $name ($server) - ${response_time}ms"
        else
            echo "  ❌ $name ($server) - No response"
        fi
    done
    
    # Check for DNS leaks
    echo ""
    echo "Current DNS configuration:"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        scutil --dns | grep -A5 "resolver #1"
    else
        cat /etc/resolv.conf
    fi
    
    # Test common problematic domains
    # REASONING: Some corporate DNS blocks certain domains
    echo ""
    echo "Testing domain resolution:"
    local test_domains=(
        "github.com"
        "googleapis.com"
        "docker.io"
        "pypi.org"
        "npmjs.org"
    )
    
    for domain in "${test_domains[@]}"; do
        if host "$domain" &>/dev/null; then
            echo "  ✅ $domain resolves"
        else
            echo "  ❌ $domain does NOT resolve"
        fi
    done
}

# Proxy management functions
# REASONING: Switching between corporate and personal networks requires
# different proxy settings. These functions make it seamless.

proxy-on() {
    local proxy="${1:-${WORK_PROXY:-http://proxy.company.com:8080}}"
    
    export HTTP_PROXY="$proxy"
    export HTTPS_PROXY="$proxy"
    export http_proxy="$proxy"
    export https_proxy="$proxy"
    
    # Common no-proxy entries
    export NO_PROXY="localhost,127.0.0.1,*.local,169.254.*,10.*,192.168.*"
    export no_proxy="$NO_PROXY"
    
    # Configure tools to use proxy
    # Git
    git config --global http.proxy "$proxy"
    git config --global https.proxy "$proxy"
    
    # npm
    npm config set proxy "$proxy" 2>/dev/null || true
    npm config set https-proxy "$proxy" 2>/dev/null || true
    
    # Docker (if using Docker Desktop)
    if [[ "$OSTYPE" == "darwin"* ]] && command -v docker &>/dev/null; then
        echo "⚠️  Remember to configure Docker Desktop proxy settings manually"
    fi
    
    echo "🔒 Proxy enabled: $proxy"
    echo "   NO_PROXY: $NO_PROXY"
}

proxy-off() {
    # Unset all proxy variables
    unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy NO_PROXY no_proxy
    
    # Unconfigure tools
    git config --global --unset http.proxy 2>/dev/null || true
    git config --global --unset https.proxy 2>/dev/null || true
    npm config delete proxy 2>/dev/null || true
    npm config delete https-proxy 2>/dev/null || true
    
    echo "🔓 Proxy disabled"
}

proxy-status() {
    echo "🔐 Proxy Status:"
    echo "==============="
    
    # Environment variables
    echo "Environment Variables:"
    [[ -n "${HTTP_PROXY:-}" ]] && echo "  HTTP_PROXY=$HTTP_PROXY" || echo "  HTTP_PROXY not set"
    [[ -n "${HTTPS_PROXY:-}" ]] && echo "  HTTPS_PROXY=$HTTPS_PROXY" || echo "  HTTPS_PROXY not set"
    [[ -n "${NO_PROXY:-}" ]] && echo "  NO_PROXY=$NO_PROXY" || echo "  NO_PROXY not set"
    
    # Git configuration
    echo ""
    echo "Git Configuration:"
    local git_proxy=$(git config --global --get http.proxy 2>/dev/null)
    [[ -n "$git_proxy" ]] && echo "  Git proxy: $git_proxy" || echo "  Git proxy: not set"
    
    # npm configuration
    echo ""
    echo "npm Configuration:"
    local npm_proxy=$(npm config get proxy 2>/dev/null)
    [[ "$npm_proxy" != "null" ]] && echo "  npm proxy: $npm_proxy" || echo "  npm proxy: not set"
}

# Certificate validation issues
# REASONING: Corporate environments often have custom CA certificates
# that break HTTPS validation. This helps diagnose and fix.

cert-check() {
    local url="${1:-https://github.com}"
    
    echo "🔒 Certificate Check for $url"
    echo "============================"
    echo ""
    
    # Extract hostname and port
    local hostname=$(echo "$url" | sed -E 's|https?://([^/:]+).*|\1|')
    local port=$(echo "$url" | sed -E 's|.*:([0-9]+).*|\1|')
    [[ -z "$port" ]] && port=443
    
    # Get certificate details
    echo "Certificate chain:"
    echo | openssl s_client -showcerts -servername "$hostname" -connect "$hostname:$port" 2>/dev/null | \
        openssl x509 -noout -subject -issuer -dates | \
        sed 's/^/  /'
    
    # Test with curl
    echo ""
    echo "Connection test:"
    if curl -v "$url" -o /dev/null --max-time 5 2>&1 | grep -q "SSL certificate verify ok"; then
        echo "  ✅ Certificate validation passed"
    else
        echo "  ❌ Certificate validation failed"
        echo ""
        echo "  To temporarily bypass (NOT RECOMMENDED):"
        echo "    export NODE_TLS_REJECT_UNAUTHORIZED=0"
        echo "    git config --global http.sslVerify false"
    fi
}

# MTU issues (common with VPNs)
# REASONING: VPNs often require lower MTU values. Wrong MTU causes
# mysterious "works sometimes" issues.

mtu-check() {
    echo "📏 MTU Discovery"
    echo "==============="
    echo ""
    
    local target="${1:-google.com}"
    local interface=$(route get "$target" 2>/dev/null | grep interface | awk '{print $2}')
    
    if [[ -z "$interface" ]]; then
        # Linux fallback
        interface=$(ip route get 8.8.8.8 | grep -oP 'dev \K[^ ]+')
    fi
    
    echo "Testing MTU to $target via $interface..."
    echo ""
    
    # Test different MTU sizes
    # REASONING: Binary search would be faster but this gives more visibility
    for size in 1500 1492 1480 1464 1436 1400; do
        if ping -c 1 -W 2 -s $((size - 28)) "$target" &>/dev/null; then
            echo "  ✅ MTU $size works"
        else
            echo "  ❌ MTU $size too large"
            break
        fi
    done
    
    echo ""
    echo "Current interface MTU:"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        ifconfig "$interface" | grep mtu
    else
        ip link show "$interface" | grep mtu
    fi
}

# Quick network reset
# REASONING: Sometimes you just need to turn it off and on again
net-reset() {
    echo "🔄 Resetting network connections..."
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS network reset
        # Flush DNS cache
        sudo dscacheutil -flushcache
        sudo killall -HUP mDNSResponder
        
        # Reset Wi-Fi if connected
        local wifi_interface=$(networksetup -listallhardwareports | awk '/Wi-Fi|AirPort/{getline; print $2}')
        if [[ -n "$wifi_interface" ]]; then
            sudo ifconfig "$wifi_interface" down
            sleep 2
            sudo ifconfig "$wifi_interface" up
        fi
        
        echo "✅ Network reset complete"
    else
        # Linux network reset
        # Restart NetworkManager or systemd-networkd
        if systemctl is-active NetworkManager &>/dev/null; then
            sudo systemctl restart NetworkManager
        elif systemctl is-active systemd-networkd &>/dev/null; then
            sudo systemctl restart systemd-networkd
        fi
        
        # Flush DNS
        sudo systemd-resolve --flush-caches 2>/dev/null || true
        
        echo "✅ Network reset complete"
    fi
}
EOF
    
    success "Network diagnostic functions added"
}

# ==============================================================================
# Common Network Fixes
# ==============================================================================
# REASONING: These are proven fixes for the most common network issues
# encountered when setting up development machines.

create_network_fixes() {
    info "Creating network fix scripts..."
    
    mkdir -p "$HOME/.local/bin"
    
    # DNS fix script
    cat > "$HOME/.local/bin/fix-dns" << 'EOF'
#!/usr/bin/env bash
# Fix common DNS issues

echo "🔧 Fixing DNS configuration..."

if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS DNS fixes
    # Clear DNS cache
    sudo dscacheutil -flushcache
    sudo killall -HUP mDNSResponder
    
    # Set reliable DNS servers
    local services=$(networksetup -listallnetworkservices | grep -v '*')
    while IFS= read -r service; do
        echo "Setting DNS for $service..."
        sudo networksetup -setdnsservers "$service" 1.1.1.1 8.8.8.8
    done <<< "$services"
    
    echo "✅ DNS servers updated to Cloudflare and Google"
else
    # Linux DNS fixes
    # Backup current resolv.conf
    sudo cp /etc/resolv.conf /etc/resolv.conf.backup
    
    # Set reliable DNS servers
    echo "nameserver 1.1.1.1" | sudo tee /etc/resolv.conf
    echo "nameserver 8.8.8.8" | sudo tee -a /etc/resolv.conf
    
    # Make immutable to prevent overwriting
    sudo chattr +i /etc/resolv.conf 2>/dev/null || true
    
    echo "✅ DNS servers updated to Cloudflare and Google"
fi

# Test DNS
echo ""
echo "Testing DNS resolution..."
if host google.com &>/dev/null; then
    echo "✅ DNS is working!"
else
    echo "❌ DNS still not working - may need manual intervention"
fi
EOF
    chmod +x "$HOME/.local/bin/fix-dns"
    
    # Certificate fix script
    cat > "$HOME/.local/bin/fix-certs" << 'EOF'
#!/usr/bin/env bash
# Fix certificate issues for corporate environments

echo "🔧 Fixing certificate configuration..."

# Update CA certificates
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS - update from homebrew
    if command -v brew &>/dev/null; then
        brew install ca-certificates
        # Export for various tools
        export SSL_CERT_FILE=$(brew --prefix)/etc/ca-certificates/cert.pem
        export NODE_EXTRA_CA_CERTS="$SSL_CERT_FILE"
    fi
else
    # Linux - update system certificates
    if command -v update-ca-certificates &>/dev/null; then
        sudo update-ca-certificates
    elif command -v update-ca-trust &>/dev/null; then
        sudo update-ca-trust
    fi
fi

# Configure tools to use system certificates
# Python
export REQUESTS_CA_BUNDLE="${SSL_CERT_FILE:-/etc/ssl/certs/ca-certificates.crt}"
export SSL_CERT_DIR="${SSL_CERT_DIR:-/etc/ssl/certs}"

# Node.js
export NODE_EXTRA_CA_CERTS="${NODE_EXTRA_CA_CERTS:-$REQUESTS_CA_BUNDLE}"

# Add to shell configuration
echo "" >> ~/.zshrc
echo "# Certificate configuration" >> ~/.zshrc
echo "export SSL_CERT_FILE='$SSL_CERT_FILE'" >> ~/.zshrc
echo "export NODE_EXTRA_CA_CERTS='$NODE_EXTRA_CA_CERTS'" >> ~/.zshrc
echo "export REQUESTS_CA_BUNDLE='$REQUESTS_CA_BUNDLE'" >> ~/.zshrc

echo "✅ Certificate configuration updated"
echo "   Please restart your shell or source ~/.zshrc"
EOF
    chmod +x "$HOME/.local/bin/fix-certs"
    
    success "Network fix scripts created"
}

# ==============================================================================
# Network Profiles
# ==============================================================================
# REASONING: Different networks (home, work, coffee shop) need different
# configurations. Profiles make switching seamless.

create_network_profiles() {
    info "Creating network profile system..."
    
    mkdir -p "$HOME/.config/network-profiles"
    
    # Home profile (no proxy, standard DNS)
    cat > "$HOME/.config/network-profiles/home.conf" << 'EOF'
# Home network profile
PROFILE_NAME="Home"
USE_PROXY=false
DNS_SERVERS="1.1.1.1 8.8.8.8"
VERIFY_SSL=true
EOF
    
    # Work profile (proxy, corporate DNS)
    cat > "$HOME/.config/network-profiles/work.conf" << 'EOF'
# Work network profile  
PROFILE_NAME="Work"
USE_PROXY=true
PROXY_URL="${WORK_PROXY:-http://proxy.company.com:8080}"
DNS_SERVERS="corporate-dns-1 corporate-dns-2"
VERIFY_SSL=false
EXTRA_CA_CERT="/path/to/corporate-ca.crt"
EOF
    
    # Coffee shop profile (VPN, careful DNS)
    cat > "$HOME/.config/network-profiles/public.conf" << 'EOF'
# Public network profile
PROFILE_NAME="Public WiFi"
USE_PROXY=false
DNS_SERVERS="1.1.1.1 9.9.9.9"  # Privacy-focused DNS
VERIFY_SSL=true
USE_VPN=true
EOF
    
    # Profile switcher
    cat > "$HOME/.local/bin/netprofile" << 'EOF'
#!/usr/bin/env bash
# Switch network profiles

PROFILE="${1:-}"
PROFILE_DIR="$HOME/.config/network-profiles"

if [[ -z "$PROFILE" ]]; then
    echo "Available profiles:"
    ls -1 "$PROFILE_DIR" | sed 's/\.conf$//'
    echo ""
    echo "Current profile: ${NETWORK_PROFILE:-none}"
    echo ""
    echo "Usage: netprofile <profile>"
    exit 1
fi

PROFILE_FILE="$PROFILE_DIR/$PROFILE.conf"

if [[ ! -f "$PROFILE_FILE" ]]; then
    echo "❌ Profile not found: $PROFILE"
    exit 1
fi

# Load profile
source "$PROFILE_FILE"

echo "🔄 Switching to $PROFILE_NAME profile..."

# Apply proxy settings
if [[ "$USE_PROXY" == "true" ]]; then
    proxy-on "$PROXY_URL"
else
    proxy-off
fi

# Apply DNS settings (if root)
if [[ "$EUID" -eq 0 ]] || command -v sudo &>/dev/null; then
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS DNS
        local services=$(networksetup -listallnetworkservices | grep -v '*')
        while IFS= read -r service; do
            sudo networksetup -setdnsservers "$service" $DNS_SERVERS
        done <<< "$services"
    fi
fi

# Apply SSL settings
if [[ "$VERIFY_SSL" == "false" ]]; then
    export NODE_TLS_REJECT_UNAUTHORIZED=0
    git config --global http.sslVerify false
else
    unset NODE_TLS_REJECT_UNAUTHORIZED
    git config --global http.sslVerify true
fi

# Extra CA certificate
if [[ -n "${EXTRA_CA_CERT:-}" ]] && [[ -f "$EXTRA_CA_CERT" ]]; then
    export NODE_EXTRA_CA_CERTS="$EXTRA_CA_CERT"
    export REQUESTS_CA_BUNDLE="$EXTRA_CA_CERT"
fi

# Save current profile
export NETWORK_PROFILE="$PROFILE"
echo "export NETWORK_PROFILE='$PROFILE'" > ~/.config/network-profile-current

echo "✅ Switched to $PROFILE_NAME profile"
EOF
    
    chmod +x "$HOME/.local/bin/netprofile"
    
    # Auto-load last profile
    cat >> ~/.zshrc << 'EOF'

# Auto-load network profile
if [[ -f ~/.config/network-profile-current ]]; then
    source ~/.config/network-profile-current
fi
EOF
    
    success "Network profile system created"
}

# ==============================================================================
# Developer-Specific Network Helpers
# ==============================================================================
# REASONING: Common development tasks have specific network requirements.
# These helpers make those tasks more reliable.

create_dev_network_helpers() {
    info "Creating developer network helpers..."
    
    cat >> ~/.zshrc << 'EOF'

# Developer network helpers
# REASONING: Make common network-dependent tasks more reliable

# Test package manager connectivity
pkg-test() {
    echo "📦 Package Manager Connectivity Test"
    echo "==================================="
    echo ""
    
    # npm
    echo "npm registry:"
    if curl -s https://registry.npmjs.org/ | grep -q "registry"; then
        echo "  ✅ npm registry accessible"
    else
        echo "  ❌ npm registry not accessible"
    fi
    
    # PyPI
    echo ""
    echo "PyPI:"
    if curl -s https://pypi.org/simple/ | grep -q "Simple Index"; then
        echo "  ✅ PyPI accessible"
    else
        echo "  ❌ PyPI not accessible"
    fi
    
    # Docker Hub
    echo ""
    echo "Docker Hub:"
    if curl -s https://hub.docker.com/v2/ | grep -q "401"; then
        echo "  ✅ Docker Hub accessible"
    else
        echo "  ❌ Docker Hub not accessible"
    fi
    
    # GitHub packages
    echo ""
    echo "GitHub:"
    if curl -s https://api.github.com/rate_limit | grep -q "rate"; then
        echo "  ✅ GitHub API accessible"
    else
        echo "  ❌ GitHub API not accessible"
    fi
}

# Clone with retry and fallback
# REASONING: Network issues shouldn't stop you from getting code
git-clone-retry() {
    local repo="$1"
    local max_attempts=3
    local attempt=1
    
    while [[ $attempt -le $max_attempts ]]; do
        echo "Attempting to clone $repo (attempt $attempt/$max_attempts)..."
        
        if git clone "$repo"; then
            echo "✅ Clone successful"
            return 0
        fi
        
        # Try with different methods
        if [[ $attempt -eq 2 ]]; then
            echo "Trying with --depth 1..."
            if git clone --depth 1 "$repo"; then
                echo "✅ Shallow clone successful"
                return 0
            fi
        fi
        
        if [[ $attempt -eq 3 ]]; then
            echo "Trying HTTPS instead of SSH..."
            local https_repo=$(echo "$repo" | sed 's|git@github.com:|https://github.com/|')
            if git clone "$https_repo"; then
                echo "✅ HTTPS clone successful"
                return 0
            fi
        fi
        
        ((attempt++))
        sleep 2
    done
    
    echo "❌ Failed to clone after $max_attempts attempts"
    return 1
}

# Download with retry and resume
# REASONING: Large downloads often fail on flaky connections
download-retry() {
    local url="$1"
    local output="${2:-$(basename "$url")}"
    
    echo "Downloading $url..."
    
    # Try with curl first (supports resume)
    if command -v curl &>/dev/null; then
        curl -L -C - -o "$output" "$url" || \
        curl -L -o "$output" "$url"
    # Fallback to wget
    elif command -v wget &>/dev/null; then
        wget -c -O "$output" "$url" || \
        wget -O "$output" "$url"
    else
        echo "❌ Neither curl nor wget found"
        return 1
    fi
    
    if [[ -f "$output" ]]; then
        echo "✅ Downloaded to $output"
    else
        echo "❌ Download failed"
        return 1
    fi
}
EOF
    
    success "Developer network helpers created"
}

# ==============================================================================
# Main Execution
# ==============================================================================

main() {
    info "Starting network diagnostics setup..."
    
    # Run all setup functions
    create_network_functions
    create_network_fixes
    create_network_profiles
    create_dev_network_helpers
    
    echo ""
    success "Network diagnostics setup complete!"
    info "Commands available:"
    echo "  - netcheck: Comprehensive network diagnostic"
    echo "  - dnscheck: DNS troubleshooting"
    echo "  - proxy-on/off: Proxy management"
    echo "  - cert-check: Certificate validation"
    echo "  - mtu-check: MTU discovery"
    echo "  - netprofile: Switch network profiles"
    echo "  - fix-dns: Quick DNS fix"
    echo "  - fix-certs: Certificate fixes"
    echo ""
    info "Run 'netcheck' to test your connection"
}

# Execute main function
main "$@"
