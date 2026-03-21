# Migration Guide: From .env to Docker Secrets

This guide explains how to migrate your AFFiNE deployment from using `.env` files to Docker secrets for enhanced security.

## Overview

You are migrating from this structure:
```
affine/
├── docker-compose.yml
└── .env (contains sensitive database credentials)
```

To this more secure structure:
```
affine/
├── docker-compose.yml (updated to use secrets)
├── scripts/setup-secrets.sh
├── .env (minimal, non-sensitive variables only)
├── .env.example
└── README-secrets.md
```

## Prerequisites

- Docker installed and running
- Docker Compose installed
- Existing AFFiNE deployment with `.env` file
- Backup of your current configuration

## Step-by-Step Migration

### Step 1: Backup Your Current Configuration

```bash
cd /path/to/homelab-docker/affine

# Backup your current .env file
cp .env .env.backup

# Backup your docker-compose.yml if you have custom changes
cp docker-compose.yml docker-compose.yml.backup
```

### Step 2: Update docker-compose.yml

Replace your current `docker-compose.yml` with the new version that supports Docker secrets. The key changes are:

1. **Removed** `env_file: .env` from services
2. **Added** `secrets` section to each service that needs database credentials
3. **Updated** PostgreSQL to use `*_FILE` environment variables
4. **Added** entrypoint scripts to read secrets and set `DATABASE_URL`
5. **Added** `secrets` section at the bottom defining external secrets

### Step 3: Create Docker Secrets

Run the setup script to create Docker secrets from your existing `.env` file:

```bash
# Make the script executable
chmod +x scripts/setup-secrets.sh

# Run the setup script (use sudo if needed)
sudo ./scripts/setup-secrets.sh
```

The script will:
1. Detect your existing `.env` file values
2. Prompt you to confirm or enter new values
3. Create Docker secrets for:
   - `db_username` (database username)
   - `db_password` (database password) 
   - `db_database` (database name)

### Step 4: Create Minimal .env File

Create a new `.env` file with only non-sensitive variables:

```env
# Required: PostgreSQL data directory
DB_DATA_LOCATION=/share/Docker/affine/postgres-data

# Optional: AFFiNE version
AFFINE_REVISION=stable

# Optional: Port
PORT=3010
```

Or copy the example:
```bash
cp .env.example .env
# Edit .env with your values
```

### Step 5: Test the Migration

```bash
# Stop existing containers
docker-compose down

# Start with new configuration
docker-compose up -d

# Check logs
docker logs affine_server
docker logs affine_postgres

# Verify services are healthy
docker-compose ps
```

## Verification

To verify secrets are working correctly:

1. **Check secrets exist**:
   ```bash
   docker secret ls
   ```

2. **Verify PostgreSQL is using secrets**:
   ```bash
   docker exec affine_postgres cat /run/secrets/db_username
   ```

3. **Check AFFiNE database connection**:
   ```bash
   docker logs affine_server | grep -i "database\|postgres\|connection"
   ```

## Rollback Procedure

If you encounter issues, you can rollback:

1. **Stop containers**:
   ```bash
   docker-compose down
   ```

2. **Restore original files**:
   ```bash
   cp docker-compose.yml.backup docker-compose.yml
   cp .env.backup .env
   ```

3. **Remove Docker secrets** (optional):
   ```bash
   docker secret rm db_username db_password db_database
   ```

4. **Restart with original configuration**:
   ```bash
   docker-compose up -d
   ```

## Common Issues and Solutions

### Issue: "Secret not found" error
**Solution**: Ensure secrets were created:
```bash
./scripts/setup-secrets.sh
```

### Issue: Permission denied when reading secrets
**Solution**: Run with appropriate permissions:
```bash
sudo ./scripts/setup-secrets.sh
sudo docker-compose up -d
```

### Issue: Database connection fails
**Solution**: Check secret values match your database:
```bash
# View secret values
echo "Username: $(docker secret inspect db_username --format='{{.Spec.Data}}' | base64 -d)"
echo "Password: $(docker secret inspect db_password --format='{{.Spec.Data}}' | base64 -d)"
```

### Issue: PostgreSQL health check fails
**Solution**: The health check reads from secrets. Ensure:
1. Secrets exist and are readable
2. Database user has proper permissions
3. PostgreSQL is running and accessible

## Post-Migration Tasks

### 1. Secure Your Backups
- Encrypt `.env.backup` if it contains sensitive data
- Consider deleting the backup after successful migration
- Store encryption keys securely

### 2. Update Documentation
- Update any deployment documentation
- Inform team members about the new setup process
- Update CI/CD pipelines if applicable

### 3. Monitor and Audit
- Monitor Docker secret access logs
- Set up alerts for secret-related issues
- Regular security audits of your deployment

### 4. Rotate Credentials
- Consider rotating database passwords after migration
- Update the Docker secrets with new credentials
- Test with new credentials

## Security Benefits Achieved

By completing this migration, you've:

1. **Removed sensitive data from filesystem**: Credentials are no longer stored in `.env` files
2. **Encrypted storage**: Docker secrets are encrypted at rest in the swarm Raft log
3. **In-memory only**: Secrets are mounted as tmpfs files, never written to container filesystem
4. **Better access control**: Secrets can be managed with Docker's access controls
5. **Easier rotation**: Secrets can be rotated without modifying application code

## Maintenance

### Regular Tasks
- Periodically rotate database passwords
- Audit secret access logs
- Backup secret values securely
- Update Docker and AFFiNE versions

### Adding New Secrets
To add new secrets in the future:

1. Create the secret:
   ```bash
   echo "secret_value" | docker secret create secret_name -
   ```

2. Update `docker-compose.yml`:
   ```yaml
   services:
     myservice:
       secrets:
         - secret_name
   ```

3. Update service configuration to use the secret

## Support

If you encounter issues:
1. Check the `README-secrets.md` file
2. Review Docker and AFFiNE documentation
3. Check container logs for error messages
4. Verify Docker secrets are properly created

## Next Steps

After successful migration:
1. Consider implementing secret rotation automation
2. Set up monitoring for secret-related events
3. Document the new process for your team
4. Consider migrating other sensitive configuration to secrets

---

*Last updated: $(date)*