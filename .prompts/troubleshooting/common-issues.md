# Common Issues and Solutions

## Shell Issues

### Slow Shell Startup
**Symptoms**: Takes more than 500ms to open new terminal

**Diagnosis**:
```bash
# Time startup
time zsh -i -c exit

# Profile with zprof
zsh -f
zmodload zsh/zprof
source ~/.zshrc
zprof
```

**Common Causes**:
1. Synchronous tool initialization
2. Network calls during startup
3. Repeated command execution
4. Large history files

**Solutions**:
```bash
# Lazy load heavy tools
rbenv() {
    unfunction rbenv
    eval "$(command rbenv init -)"
    rbenv "$@"
}

# Cache command checks
_has_docker=$(command -v docker &>/dev/null && echo 1 || echo 0)

# Limit history size
export HISTSIZE=10000
export SAVEHIST=10000
```

### Command Not Found
**Symptoms**: Commands that should work don't

**Diagnosis**:
```bash
# Check PATH
echo $PATH | tr ':' '\n'

# Check if command exists
which command-name
type command-name

# Check function definition
functions command-name
```

**Solutions**:
```bash
# Ensure PATH is exported
export PATH

# Add to PATH correctly
path=(/new/path $path)  # Prepend
path=($path /new/path)  # Append

# Reload shell configuration
source ~/.zshrc
```

## Git Issues

### Can't Clone Repository
**Symptoms**: Git clone fails with various errors

**Diagnosis**:
```bash
# Test SSH connection
ssh -T git@github.com

# Test with verbose output
git clone -v git@github.com:user/repo.git

# Check SSH key
ssh-add -l
```

**Solutions**:
```bash
# Use HTTPS instead
git clone https://github.com/user/repo.git

# Fix SSH key
ssh-add ~/.ssh/id_ed25519

# Use different key
GIT_SSH_COMMAND="ssh -i ~/.ssh/other_key" git clone git@github.com:user/repo.git
```

### Workspace State Issues
**Symptoms**: git-save-state or git-restore-state fails

**Diagnosis**:
```bash
# Check state file
cat ~/.config/git-workspace-state.json | jq .

# Validate JSON
jq . ~/.config/git-workspace-state.json
```

**Solutions**:
```bash
# Regenerate state file
rm ~/.config/git-workspace-state.json
git-save-state

# Manual restoration
cd ~/Development/project
git clone git@github.com:user/repo.git
git checkout correct-branch
```

## Network Issues

### No Internet Connection
**Symptoms**: Can't reach any external services

**Diagnosis**:
```bash
# Run full diagnostic
netcheck

# Check layer by layer
ping -c 1 1.1.1.1         # Layer 3
nslookup google.com        # DNS
curl -I https://google.com # HTTP/S
```

**Solutions**:
```bash
# Reset network
net-reset

# Fix DNS
fix-dns

# Check proxy settings
proxy-status
proxy-off  # If not needed
```

### SSL/Certificate Errors
**Symptoms**: HTTPS requests fail with certificate errors

**Diagnosis**:
```bash
# Check specific site
cert-check https://problem-site.com

# Test with curl
curl -v https://problem-site.com
```

**Solutions**:
```bash
# Update certificates
fix-certs

# Temporary workaround (INSECURE)
export NODE_TLS_REJECT_UNAUTHORIZED=0
git config --global http.sslVerify false

# Add corporate certificate
export NODE_EXTRA_CA_CERTS=/path/to/corporate-ca.crt
```

## Database Issues

### Container Won't Start
**Symptoms**: `db start` fails

**Diagnosis**:
```bash
# Check if name exists
docker ps -a | grep db-name

# Check if port is in use
lsof -i :5432

# Check Docker status
docker info
```

**Solutions**:
```bash
# Remove existing container
docker rm db-name

# Use different port
db start postgres myapp --port 5433

# Clean up Docker
docker system prune
```

### Can't Connect to Database
**Symptoms**: Application can't reach database

**Diagnosis**:
```bash
# Check container status
docker ps | grep db-name

# Test connection
docker exec db-name pg_isready  # PostgreSQL
docker exec db-name mysqladmin ping  # MySQL

# Check connection info
db url db-name
```

**Solutions**:
```bash
# Restart database
db restart db-name

# Check firewall
sudo pfctl -s rules | grep 5432  # macOS

# Use container network
docker run --network dev-network ...
```

## SSH Issues

### Permission Denied
**Symptoms**: SSH connection rejected

**Diagnosis**:
```bash
# Verbose connection
ssh -vvv hostname

# Check key permissions
ls -la ~/.ssh/

# Test specific key
ssh -i ~/.ssh/id_ed25519 -o PasswordAuthentication=no hostname
```

**Solutions**:
```bash
# Fix permissions
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_*
chmod 644 ~/.ssh/id_*.pub

# Add key to agent
ssh-add ~/.ssh/id_ed25519

# Generate new key if needed
ssh-keygen -t ed25519 -C "email@example.com"
```

### Known Hosts Conflicts
**Symptoms**: Host key verification failed

**Diagnosis**:
```bash
# See the error
ssh hostname

# Check known_hosts
grep hostname ~/.ssh/known_hosts
```

**Solutions**:
```bash
# Remove old key
ssh-keygen -R hostname
# or
ssh-forget hostname

# Connect and accept new key
ssh hostname

# Skip check (INSECURE, temporary only)
ssh -o StrictHostKeyChecking=no hostname
```

## Docker Issues

### Out of Space
**Symptoms**: Container creation fails

**Diagnosis**:
```bash
# Check Docker space
docker system df

# Check disk space
df -h
```

**Solutions**:
```bash
# Clean up Docker
docker system prune -a --volumes

# Remove unused images
docker image prune -a

# Remove stopped containers
docker container prune
```

### Container Network Issues
**Symptoms**: Containers can't communicate

**Diagnosis**:
```bash
# List networks
docker network ls

# Inspect network
docker network inspect dev-network

# Check container network
docker inspect container-name | grep NetworkMode
```

**Solutions**:
```bash
# Create network
docker network create dev-network

# Connect container
docker network connect dev-network container-name

# Restart with network
docker run --network dev-network ...
```

## Performance Issues

### High Memory Usage
**Symptoms**: System sluggish, apps crashing

**Diagnosis**:
```bash
# Check memory
mem-check

# Check specific processes
ps aux --sort=-%mem | head

# Docker memory usage
docker stats
```

**Solutions**:
```bash
# Stop unused databases
db-stop-all

# Limit Docker memory
docker run -m 512m ...

# Clear caches
sync && sudo purge  # macOS
```

### File Descriptor Limits
**Symptoms**: "Too many open files" errors

**Diagnosis**:
```bash
# Check current limits
ulimit -n

# Check system limits
launchctl limit maxfiles  # macOS
cat /proc/sys/fs/file-max  # Linux

# Check usage
fd-check
```

**Solutions**:
```bash
# Increase limit (temporary)
ulimit -n 65536

# Increase permanently
# Run: scripts/init/01-system-performance.sh

# Close unused connections
lsof | wc -l  # Count open files
```
