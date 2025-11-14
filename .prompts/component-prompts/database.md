# Database Management Prompts

## Purpose
Development requires databases, but managing them across projects is complex. This system provides:
- Instant database provisioning with Docker
- Consistent interface across all database types
- Data persistence and backup
- Development-optimized configurations

## Design Principles

1. **Zero Install** - Use Docker, no system packages required
2. **Consistent Interface** - Same commands for all databases
3. **Data Safety** - Persist data, easy backups, prevent accidents
4. **Developer Friendly** - Sensible defaults, clear connection info

## Key Components

### Universal `db` Command
```bash
db start postgres myapp     # Start PostgreSQL
db stop myapp              # Stop database
db shell myapp             # Open database shell
db url myapp               # Get connection URL
db backup myapp > backup.sql  # Backup data
```

### Quick Access Functions
- `pg` - PostgreSQL with one command
- `my` - MySQL instant start
- `rd` - Redis cache ready
- `mongo` - MongoDB for documents

### Stack Templates
- `db-wordpress` - MySQL + Redis
- `db-rails` - PostgreSQL + Redis
- `db-node-stack` - MongoDB + Redis

## Database Types Supported

### PostgreSQL
- Default version: 15
- Port: 5432
- Use cases: Web apps, Rails, Django

### MySQL/MariaDB
- Default version: 8.0 / 10.11
- Port: 3306
- Use cases: WordPress, legacy apps

### MongoDB
- Default version: 7.0
- Port: 27017
- Use cases: Node.js, flexible schemas

### Redis
- Default version: 7.2
- Port: 6379
- Use cases: Caching, sessions, queues

### ClickHouse
- Default version: latest
- Port: 8123 (HTTP), 8124 (TCP)
- Use cases: Analytics, time-series

### Others
- Cassandra - Distributed, high-scale
- Elasticsearch - Full-text search

## Common Patterns

### Starting a Database
```bash
# Basic start
db start postgres myapp

# With custom port
db start mysql myapp --port 3307

# With custom version
db start postgres myapp --version 14

# With custom password
db start postgres myapp --password mysecret
```

### Quick Development Database
```bash
# Start or connect to default PostgreSQL
pg

# Custom name and port
pg myproject 5433
```

### Managing Multiple Databases
```bash
# List all
db list

# Check health
db-health

# Get all URLs
db-urls

# Stop all
db-stop-all
```

### Data Management
```bash
# Backup
db backup myapp > myapp-backup.sql

# Restore
db restore myapp < myapp-backup.sql

# Copy between databases
db-migrate copy source-db target-db
```

## Adding New Database Types

### 1. Add Starter Function
```bash
# Location: scripts/init/06-database-setup.sh
start_newdb() {
    local name="$1"
    local version="$2"
    local port="$3"
    local password="$4"
    shift 4
    local extra_args=("$@")
    
    echo "🆕 Starting NewDB $version as '$name'..."
    
    docker run -d \
        --name "$name" \
        --network "$DB_NETWORK" \
        -p "${port}:1234" \
        -e NEWDB_PASSWORD="$password" \
        -v "$DB_DATA_ROOT/$name:/var/lib/newdb" \
        "${extra_args[@]}" \
        "newdb:$version" \
        >/dev/null
    
    # Wait for startup
    echo -n "   Waiting for NewDB to start..."
    # Add health check logic
    
    # Save connection info
    save_connection_info "$name" "newdb" "$port" "admin" "$password"
}
```

### 2. Add to Case Statement
```bash
case "$db_type" in
    # ... existing cases ...
    newdb)
        start_newdb "$db_name" "${db_version:-1.0}" "${db_port:-1234}" "$db_password" "${db_env_vars[@]}"
        ;;
esac
```

### 3. Add Quick Function
```bash
# Location: shell/zsh/config/database.zsh
nd() {
    local name="${1:-newdb-dev}"
    local port="${2:-1234}"
    
    if ! docker ps --format "{{.Names}}" | grep -q "^$name$"; then
        echo "Starting NewDB as '$name' on port $port..."
        db start newdb "$name" --port "$port"
    else
        echo "Connecting to existing NewDB '$name'..."
        db shell "$name"
    fi
}
```

## Data Persistence

### Default Locations
```bash
~/.local/share/databases/
├── myapp-postgres/
│   ├── .connection-info
│   └── [PostgreSQL data files]
├── myapp-redis/
│   ├── .connection-info
│   └── dump.rdb
└── myapp-mongo/
    ├── .connection-info
    └── [MongoDB data files]
```

### Backup Strategies
```bash
# Automated daily backups
0 2 * * * db backup myapp > ~/backups/myapp-$(date +\%Y\%m\%d).sql

# Before major changes
db backup myapp > myapp-before-migration.sql

# Archive old database
db stop myapp
tar -czf myapp-archive.tar.gz ~/.local/share/databases/myapp
db remove myapp
```

## Troubleshooting

### Container Won't Start
```bash
# Check if port is in use
lsof -i :5432

# Check if name exists
docker ps -a | grep myapp

# Check Docker resources
docker system df
```

### Can't Connect
```bash
# Verify container is running
docker ps | grep myapp

# Check connection info
cat ~/.local/share/databases/myapp/.connection-info

# Test connectivity
docker exec myapp pg_isready  # PostgreSQL
docker exec myapp mysqladmin ping  # MySQL
```

### Performance Issues
```bash
# Check resource usage
docker stats myapp

# Increase memory limits
db start postgres myapp --env POSTGRES_SHARED_BUFFERS=256MB

# Check logs
db logs myapp | tail -100
```

### Data Recovery
```bash
# If container deleted but data remains
db start postgres myapp  # Will reuse existing data

# From backup
db start postgres myapp-restored
db restore myapp-restored < backup.sql
```

## Best Practices

1. **Use Descriptive Names**
   ```bash
   db start postgres myapp-dev
   db start postgres myapp-test
   db start postgres client-project
   ```

2. **Document Schemas**
   ```bash
   # After creating database
   echo "# MyApp Database Schema" > ~/.local/share/databases/myapp/SCHEMA.md
   db shell myapp -c "\dt" >> ~/.local/share/databases/myapp/SCHEMA.md
   ```

3. **Regular Backups**
   ```bash
   # Before experiments
   db backup myapp > myapp-$(date +%Y%m%d-%H%M%S).sql
   
   # Weekly archives
   tar -czf databases-$(date +%Y%m%d).tar.gz ~/.local/share/databases/
   ```

4. **Resource Management**
   ```bash
   # Clean up stopped containers
   db-cleanup
   
   # Remove unused volumes
   docker volume prune
   ```

## Integration with Applications

### Environment Variables
```bash
# In .env file
DATABASE_URL=$(db url myapp)
REDIS_URL=$(db url myapp-cache)
```

### Docker Compose
```yaml
services:
  app:
    environment:
      DATABASE_URL: postgresql://postgres:password@db:5432/myapp
    external_links:
      - myapp:db
```

### Application Config
```javascript
// Node.js
const db = process.env.DATABASE_URL || 'postgresql://localhost:5432/dev';

// Rails
development:
  url: <%= ENV['DATABASE_URL'] %>
```

## Security Considerations

1. **Password Generation**
   - Always use generated passwords
   - Store in .env.local, not in code

2. **Network Isolation**
   - Databases on Docker network
   - Not exposed to internet
   - Use SSH tunnels for remote access

3. **Backup Encryption**
   ```bash
   db backup myapp | gpg -c > myapp-backup.sql.gpg
   ```

4. **Access Control**
   - Don't use default ports in production
   - Firewall rules for exposed ports
   - Use least privilege principles
