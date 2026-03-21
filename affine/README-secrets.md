# Docker Secrets Configuration for AFFiNE

This guide explains how to migrate from using `.env` files to Docker secrets for better security.

## Why Use Docker Secrets?

Docker secrets provide enhanced security for sensitive data like database credentials:

1. **More Secure Storage**: Secrets are stored encrypted in the Docker swarm's Raft log
2. **In-Memory Only**: Secrets are mounted as files in `/run/secrets/` and never written to disk
3. **Better Access Control**: Secrets can be managed and rotated independently
4. **Reduced Attack Surface**: No `.env` files that might be accidentally committed or exposed

## Migration Steps

### Step 1: Backup Your Current Configuration

If you have an existing `.env` file, back it up:

```bash
cp .env .env.backup
```

### Step 2: Create Docker Secrets

Run the setup script to create Docker secrets:

```bash
# Make the script executable (if not already)
chmod +x scripts/setup-secrets.sh

# Run the setup script
sudo ./scripts/setup-secrets.sh
```

The script will:
- Check for existing `.env` file values
- Prompt for database credentials
- Create Docker secrets interactively
- Show you the created secrets

### Step 3: Update Your Environment

You have two options for remaining configuration:

#### Option A: Keep a Minimal `.env` File
Create a new `.env` file with only non-sensitive variables:

```env
# Required: Path to PostgreSQL data directory
DB_DATA_LOCATION=/share/Docker/affine/postgres-data

# Optional: AFFiNE version/tag (can also be a secret)
AFFINE_REVISION=stable

# Optional: Port mapping (can also be a secret)
PORT=3010
```

#### Option B: Use Secrets for Everything
You can also create secrets for all variables using the setup script.

### Step 4: Deploy AFFiNE

Start AFFiNE with the new configuration:

```bash
docker-compose up -d
```

## Managing Secrets

### View Existing Secrets

```bash
docker secret ls
```

### Update a Secret

To update a secret, you need to remove and recreate it:

```bash
# Remove the old secret
docker secret rm db_password

# Create the new secret
echo "new_password" | docker secret create db_password -
```

### Remove All Secrets

```bash
docker secret rm db_username db_password db_database
```

## How It Works

### Secret Mounting

Secrets are mounted in containers at `/run/secrets/<secret_name>`. For example:
- `/run/secrets/db_username` - Contains the database username
- `/run/secrets/db_password` - Contains the database password
- `/run/secrets/db_database` - Contains the database name

### Container Configuration

The `docker-compose.yml` has been modified to:

1. **PostgreSQL**: Uses `POSTGRES_USER_FILE`, `POSTGRES_PASSWORD_FILE`, and `POSTGRES_DB_FILE` to read credentials from secrets
2. **AFFiNE Server**: Uses an entrypoint script that reads secrets and sets `DATABASE_URL` environment variable
3. **AFFiNE Migration**: Same as server, reads secrets for database connection

### Health Checks

The PostgreSQL health check has been updated to read credentials from secrets:
```yaml
test: ["CMD-SHELL", "pg_isready -U $$(cat /run/secrets/db_username) -d $$(cat /run/secrets/db_database)"]
```

## Troubleshooting

### "Secret Not Found" Error

If you get errors about missing secrets, ensure they were created:

```bash
# Check if secrets exist
docker secret ls

# If missing, create them
./scripts/setup-secrets.sh
```

### Permission Issues

Some Docker operations require root/sudo privileges:

```bash
# Run with sudo if needed
sudo ./scripts/setup-secrets.sh
sudo docker-compose up -d
```

### Container Fails to Start

Check container logs:

```bash
docker logs affine_server
docker logs affine_postgres
```

### Database Connection Issues

Verify the database URL is correctly constructed:

```bash
# Check what's in the secrets
docker secret inspect db_username --format '{{.Spec.Name}}: {{join .Spec.Labels "\n"}}'
```

## Security Best Practices

1. **Regular Rotation**: Rotate database passwords periodically
2. **Least Privilege**: Use minimal permissions for database users
3. **Audit Logs**: Monitor Docker secret access logs
4. **Backup Secrets**: Keep secure backups of your credentials
5. **Network Security**: Ensure your Docker swarm is properly secured

## Reverting to .env Files

If you need to revert back to `.env` files:

1. Remove the secrets section from `docker-compose.yml`
2. Restore the original `env_file` and `environment` configurations
3. Use your backed up `.env` file

## Additional Resources

- [Docker Secrets Documentation](https://docs.docker.com/engine/swarm/secrets/)
- [AFFiNE Self-Hosting Guide](https://docs.affine.pro/docs/self-hosted)
- [PostgreSQL with Docker Secrets](https://hub.docker.com/_/postgres)

## Support

For issues with this configuration:
1. Check the troubleshooting section above
2. Review Docker and AFFiNE documentation
3. Create an issue in the repository if needed
```

## File Structure After Migration

```
affine/
├── docker-compose.yml          # Updated to use secrets
├── scripts/
│   └── setup-secrets.sh       # Secret creation script
├── README-secrets.md          # This documentation
├── .env                       # Minimal env file (optional)
└── .env.backup               # Backup of original env file