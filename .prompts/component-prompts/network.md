# Network and Connectivity Prompts

## Purpose
Network issues are the #1 time waster in development. This system provides:
- Immediate diagnostics for connectivity problems
- Quick fixes for common issues
- Profile-based configuration for different networks
- Developer-specific tools for package managers and APIs

## Design Principles

1. **Layer-by-Layer Diagnosis** - Start with basic connectivity, work up to application level
2. **Quick Fixes** - Common problems should have one-command solutions
3. **Environment Awareness** - Different networks need different configurations
4. **Developer Focus** - Prioritize developer endpoints and services

## Key Components

### Diagnostic Functions
- `netcheck` - Comprehensive connectivity test
- `dnscheck` - DNS resolution testing
- `cert-check` - Certificate validation
- `mtu-check` - MTU discovery for VPN issues

### Network Profiles
- Home - No proxy, standard DNS
- Work - Corporate proxy, custom DNS, certificates
- Public - Privacy-focused DNS, VPN recommended

### Proxy Management
- `proxy-on` - Enable proxy with tool configuration
- `proxy-off` - Disable all proxy settings
- `proxy-status` - Show current configuration

## Common Issues and Solutions

### DNS Problems
```bash
# Symptoms: Can ping IPs but not domain names
dnscheck  # Diagnose
fix-dns   # Apply fix

# Manual fix
sudo networksetup -setdnsservers Wi-Fi 1.1.1.1 8.8.8.8
```

### Proxy Issues
```bash
# Symptoms: Some tools work, others timeout
proxy-status  # Check current settings

# Fix: Ensure all tools use proxy
proxy-on http://proxy.company.com:8080
```

### Certificate Problems
```bash
# Symptoms: SSL verification failures
cert-check https://problem-site.com

# Fix for corporate certificates
fix-certs
export NODE_TLS_REJECT_UNAUTHORIZED=0  # Temporary workaround
```

### MTU Issues
```bash
# Symptoms: Partial page loads, hanging connections
mtu-check

# Fix: Set optimal MTU
sudo ifconfig en0 mtu 1400
```

## Network Profiles

### Creating a Profile
```bash
# Location: ~/.config/network-profiles/custom.conf
PROFILE_NAME="Custom Network"
USE_PROXY=true
PROXY_URL="http://proxy.example.com:8080"
DNS_SERVERS="10.0.0.1 10.0.0.2"
VERIFY_SSL=false
EXTRA_CA_CERT="/path/to/ca.crt"
```

### Switching Profiles
```bash
netprofile work    # Switch to work profile
netprofile home    # Switch to home profile
netprofile         # Show available profiles
```

## Developer-Specific Features

### Package Manager Testing
```bash
pkg-test  # Test npm, PyPI, Docker Hub, GitHub

# Individual tests
curl -I https://registry.npmjs.org
curl -I https://pypi.org/simple/
curl -I https://hub.docker.com/v2/
```

### Retry Logic for Downloads
```bash
# Clone with fallbacks
git-clone-retry git@github.com:user/repo.git

# Download with resume
download-retry https://example.com/large-file.zip
```

## Adding New Features

### New Diagnostic Tool
```bash
# Location: shell/zsh/config/network.zsh
tool-check() {
    echo "🔍 Checking tool connectivity..."
    
    # Layer 3 - Can we reach the IP?
    if ! ping -c 1 -W 2 tool.example.com &>/dev/null; then
        echo "❌ Cannot reach tool.example.com"
        return 1
    fi
    
    # Layer 7 - Can we make API calls?
    if ! curl -s https://tool.example.com/api/health &>/dev/null; then
        echo "❌ API not accessible"
        return 1
    fi
    
    echo "✅ Tool connectivity OK"
}
```

### New Network Profile
```bash
# Create profile
cat > ~/.config/network-profiles/vpn.conf << 'EOF'
PROFILE_NAME="VPN Connection"
USE_PROXY=false
DNS_SERVERS="10.8.0.1"  # VPN DNS
VERIFY_SSL=true
POST_CONNECT="route add -net 10.0.0.0/8 -interface utun0"
EOF
```

## Troubleshooting Patterns

### Systematic Diagnosis
1. **Physical/Link Layer**
   ```bash
   ifconfig  # Interface up?
   networksetup -getairportnetwork en0  # Connected?
   ```

2. **Network Layer**
   ```bash
   ping -c 1 1.1.1.1  # Raw IP connectivity
   route get 8.8.8.8  # Routing table
   ```

3. **Transport Layer**
   ```bash
   nc -zv github.com 443  # TCP connectivity
   ```

4. **Application Layer**
   ```bash
   curl -I https://github.com  # HTTP/HTTPS
   dig github.com  # DNS
   ```

### Performance Issues
```bash
# Test latency
ping -c 10 github.com | grep avg

# Test bandwidth
speedtest-cli

# Test packet loss
ping -c 100 github.com | grep loss
```

### Firewall Issues
```bash
# Check if port is blocked
nc -zv hostname 443  # HTTPS
nc -zv hostname 22   # SSH
nc -zv hostname 3000 # Dev server

# Alternative test
curl -v telnet://hostname:port
```

## Best Practices

1. **Always Test After Network Change**
   ```bash
   netcheck  # Full diagnostic
   pkg-test  # Developer tools
   ```

2. **Document Corporate Network Requirements**
   ```bash
   # In work.conf profile
   # Proxy required for external access
   # Custom CA certificate needed
   # DNS must use internal servers
   ```

3. **Provide Offline Fallbacks**
   ```bash
   if ! netcheck &>/dev/null; then
       echo "Working offline"
       export OFFLINE=1
   fi
   ```

4. **Log Network Issues**
   ```bash
   netcheck >> ~/.network-diagnostic.log
   date >> ~/.network-diagnostic.log
   ```

## Security Considerations

### Proxy Credentials
```bash
# Never hardcode credentials
PROXY_URL="http://username:password@proxy:8080"  # BAD

# Use credential helper
PROXY_URL="http://proxy:8080"
# Let tools prompt for credentials
```

### Certificate Validation
```bash
# Only disable for testing
export NODE_TLS_REJECT_UNAUTHORIZED=0  # TEMPORARY

# Proper fix: Add CA certificate
export NODE_EXTRA_CA_CERTS=/path/to/ca.crt
```

### DNS Security
```bash
# Use DNS over HTTPS where possible
DNS_SERVERS="1.1.1.1 9.9.9.9"  # Privacy-focused

# Verify DNS responses
dig +dnssec example.com
```

## Integration with Other Tools

### Git
```bash
# Configure git for proxy
git config --global http.proxy $HTTP_PROXY
git config --global https.proxy $HTTPS_PROXY
```

### Docker
```bash
# Docker daemon proxy
cat > ~/.docker/config.json << EOF
{
  "proxies": {
    "default": {
      "httpProxy": "$HTTP_PROXY",
      "httpsProxy": "$HTTPS_PROXY",
      "noProxy": "$NO_PROXY"
    }
  }
}
EOF
```

### Package Managers
```bash
# npm
npm config set proxy $HTTP_PROXY
npm config set https-proxy $HTTPS_PROXY

# pip
pip config set global.proxy $HTTP_PROXY

# cargo
export CARGO_HTTP_PROXY=$HTTP_PROXY
```
