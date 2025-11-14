# SSH Configuration and Management Prompts

## Purpose
SSH is critical for Git operations, server access, and secure communications. This system provides:
- Automated key generation and management
- Optimized client configuration
- Security hardening
- Key distribution helpers

## Design Principles

1. **Security First** - Ed25519 keys, strong algorithms, proper permissions
2. **Separate Contexts** - Different keys for personal/work/automation
3. **Performance** - Connection multiplexing, compression, keepalives
4. **Convenience** - Helper functions, automated setup, easy key distribution

## Key Components

### Key Types
- **Personal** (`id_ed25519`) - GitHub, personal servers
- **Work** (`id_ed25519_work`) - Corporate Git, work servers
- **Deploy** (`id_ed25519_deploy`) - Automated deployments, CI/CD

### Configuration Structure
```
~/.ssh/
├── config              # Main configuration
├── config.d/          # Modular configurations
│   ├── github         # GitHub-specific settings
│   ├── gitlab         # GitLab settings
│   ├── servers        # Server patterns
│   └── security       # Security hardening
├── known_hosts        # Server fingerprints
└── sockets/          # Multiplexing sockets
```

### Helper Commands
- `ssh-copy-github` - Add key to GitHub
- `ssh-test` - Test all connections
- `ssh-add-host` - Create host config
- `ssh-forget` - Remove from known_hosts

## Security Configuration

### Strong Algorithms Only
```ssh
# In ~/.ssh/config.d/security
Host *
    Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com
    MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com
    KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org
    HostKeyAlgorithms ssh-ed25519,ssh-ed25519-cert-v01@openssh.com
```

### Key Permissions
```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/config
chmod 600 ~/.ssh/id_*
chmod 644 ~/.ssh/id_*.pub
chmod 600 ~/.ssh/known_hosts
```

## Common Patterns

### Adding a New Host
```bash
# Using helper function
ssh-add-host prod production.example.com deploy 22 id_ed25519_deploy

# Creates ~/.ssh/config.d/custom-prod:
Host prod
    Hostname production.example.com
    User deploy
    Port 22
    IdentityFile ~/.ssh/id_ed25519_deploy
```

### Jump Host Configuration
```ssh
# Bastion host
Host bastion
    Hostname bastion.company.com
    User yourusername
    IdentityFile ~/.ssh/id_ed25519_work

# Internal servers via bastion
Host internal-*
    ProxyJump bastion
    User yourusername
    IdentityFile ~/.ssh/id_ed25519_work
```

### Multiple GitHub Accounts
```ssh
# Personal GitHub
Host github.com
    Hostname github.com
    User git
    IdentityFile ~/.ssh/id_ed25519

# Work GitHub
Host github-work
    Hostname github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_work

# Usage:
# git clone git@github.com:personal/repo.git
# git clone git@github-work:company/repo.git
```

## Performance Optimization

### Connection Multiplexing
```ssh
Host *
    ControlMaster auto
    ControlPath ~/.ssh/sockets/%r@%h-%p
    ControlPersist 600  # Keep alive for 10 minutes
```

Benefits:
- Subsequent connections are instant
- No authentication overhead
- Shared connection reduces latency

### Compression
```ssh
Host *.slow-connection.com
    Compression yes
    CompressionLevel 6
```

## Troubleshooting

### Connection Issues
```bash
# Verbose connection test
ssh -vvv hostname

# Test specific key
ssh -i ~/.ssh/specific_key -o PasswordAuthentication=no hostname

# Bypass known_hosts
ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null hostname
```

### Key Problems
```bash
# List loaded keys
ssh-add -l

# Test key format
ssh-keygen -l -f ~/.ssh/id_ed25519

# Fix permissions
chmod 600 ~/.ssh/*
chmod 644 ~/.ssh/*.pub
chmod 700 ~/.ssh
```

### Agent Issues
```bash
# Check agent
echo $SSH_AUTH_SOCK
ssh-add -l

# Restart agent
killall ssh-agent
eval $(ssh-agent -s)
ssh-add ~/.ssh/id_ed25519
```

## Best Practices

### 1. Use Specific Keys
```ssh
Host github.com
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes  # Don't try other keys
```

### 2. Disable Password Auth
```ssh
Host *
    PasswordAuthentication no
    ChallengeResponseAuthentication no
```

### 3. Set Timeouts
```ssh
Host *
    ServerAliveInterval 60
    ServerAliveCountMax 3
    ConnectTimeout 10
```

### 4. Organize Configs
```bash
~/.ssh/config.d/
├── 00-defaults      # Global settings
├── 10-personal      # Personal servers
├── 20-work         # Work servers
└── 99-security     # Security overrides
```

## Advanced Features

### Agent Forwarding (Use Carefully)
```ssh
# Only for trusted jump hosts
Host trusted-jump
    ForwardAgent yes
```

### Port Forwarding
```ssh
# Local forward
Host db-tunnel
    LocalForward 5432 localhost:5432

# Dynamic SOCKS proxy
Host socks-proxy
    DynamicForward 1080
```

### Certificate Authentication
```bash
# Generate certificate
ssh-keygen -s ca_key -I user@host -n user -V +52w id_ed25519.pub

# Configure host
Host certified-host
    CertificateFile ~/.ssh/id_ed25519-cert.pub
```

## Integration with Git

### Repository-Specific Keys
```bash
# In repository
git config core.sshCommand "ssh -i ~/.ssh/project_specific_key"

# Or in ~/.ssh/config
Host project.git.host
    IdentityFile ~/.ssh/project_specific_key
```

### Commit Signing
```bash
# Configure GPG key
git config --global user.signingkey YOUR_KEY_ID
git config --global commit.gpgsign true
```

## Security Checklist

- [ ] Ed25519 keys (not RSA)
- [ ] Strong algorithms only
- [ ] Proper file permissions
- [ ] No password authentication
- [ ] Known hosts verification
- [ ] Regular key rotation
- [ ] Separate keys for contexts
- [ ] No agent forwarding to untrusted hosts
- [ ] Firewall SSH port
- [ ] Use fail2ban or similar

## Key Rotation

### Rotation Process
1. Generate new key
2. Add to services
3. Update configurations
4. Test thoroughly
5. Remove old key

### Automation
```bash
# Rotate key script
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519.new
ssh-copy-id -i ~/.ssh/id_ed25519.new remote-host
# Test new key
ssh -i ~/.ssh/id_ed25519.new remote-host
# If successful, replace old key
mv ~/.ssh/id_ed25519.new ~/.ssh/id_ed25519
```

## Emergency Access

### Recovery Key
```bash
# Generate recovery key
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_recovery

# Store securely (encrypted USB, password manager)
gpg -c ~/.ssh/id_ed25519_recovery
```

### Break Glass Procedure
1. Locate recovery key
2. Decrypt if necessary
3. Use with explicit path
4. Rotate after use
