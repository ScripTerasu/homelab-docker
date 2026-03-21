#!/bin/bash

# Script to setup Docker secrets for AFFiNE
# Usage: ./setup-secrets.sh

set -e

echo "Setting up Docker secrets for AFFiNE..."
echo "========================================"

# Check if Docker is available
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed or not in PATH"
    exit 1
fi

# Check if we're running as root (needed for Docker secrets on some systems)
if [ "$EUID" -ne 0 ]; then
    echo "Warning: Not running as root. Some Docker operations might require sudo."
    echo "You may need to run this script with sudo."
fi

# Function to create a secret
create_secret() {
    local secret_name=$1
    local prompt=$2
    local default_value=$3
    local is_password=$4

    echo ""

    # Check if secret already exists
    if docker secret ls --format "{{.Name}}" | grep -q "^${secret_name}$"; then
        echo "Secret '${secret_name}' already exists."
        read -p "Do you want to update it? (y/N): " update_choice
        if [[ ! "$update_choice" =~ ^[Yy]$ ]]; then
            echo "Skipping '${secret_name}'..."
            return 0
        fi
        # Remove existing secret
        docker secret rm "${secret_name}" > /dev/null 2>&1 || true
    fi

    # Get value from user
    if [ "$is_password" = "true" ]; then
        read -sp "${prompt} [default: ${default_value}]: " secret_value
        echo
    else
        read -p "${prompt} [default: ${default_value}]: " secret_value
    fi

    # Use default if empty
    if [ -z "$secret_value" ]; then
        secret_value="$default_value"
    fi

    # Create the secret
    echo "$secret_value" | docker secret create "${secret_name}" -

    if [ $? -eq 0 ]; then
        echo "✓ Secret '${secret_name}' created successfully"
    else
        echo "✗ Failed to create secret '${secret_name}'"
        exit 1
    fi
}

# Function to create secret from environment variable
create_secret_from_env() {
    local secret_name=$1
    local env_var=$2
    local prompt=$3
    local default_value=$4

    echo ""

    # Check if environment variable exists
    if [ -n "${!env_var}" ]; then
        echo "Using environment variable ${env_var} for secret '${secret_name}'"
        echo "${!env_var}" | docker secret create "${secret_name}" - > /dev/null 2>&1
        if [ $? -eq 0 ]; then
            echo "✓ Secret '${secret_name}' created from environment variable"
        else
            echo "✗ Failed to create secret from environment variable"
            exit 1
        fi
    else
        # Fall back to interactive input
        create_secret "$secret_name" "$prompt" "$default_value" "false"
    fi
}

echo ""
echo "Step 1: Database credentials"
echo "---------------------------"

# Try to read from existing .env file if it exists
ENV_FILE=".env"
if [ -f "$ENV_FILE" ]; then
    echo "Found existing .env file. You can use values from it."
    source "$ENV_FILE" 2>/dev/null || true
fi

# Create secrets
create_secret_from_env "db_username" "DB_USERNAME" "Database username" "affine"
create_secret_from_env "db_password" "DB_PASSWORD" "Database password" "affine_password"
create_secret_from_env "db_database" "DB_DATABASE" "Database name" "affine"

echo ""
echo "Step 2: Optional secrets"
echo "-----------------------"

# Optional: Create secret for AFFINE_REVISION if needed
read -p "Do you want to create a secret for AFFINE_REVISION? (y/N): " create_revision
if [[ "$create_revision" =~ ^[Yy]$ ]]; then
    create_secret_from_env "affine_revision" "AFFINE_REVISION" "AFFiNE image revision/tag" "stable"
fi

# Optional: Create secret for PORT if needed
read -p "Do you want to create a secret for PORT? (y/N): " create_port
if [[ "$create_port" =~ ^[Yy]$ ]]; then
    create_secret_from_env "port" "PORT" "AFFiNE port" "3010"
fi

echo ""
echo "========================================"
echo "Docker secrets setup completed!"
echo ""
echo "Created secrets:"
docker secret ls --format "table {{.Name}}\t{{.CreatedAt}}" | grep -E "(db_|affine_|port)"
echo ""
echo "To deploy AFFiNE with secrets, run:"
echo "  docker-compose up -d"
echo ""
echo "To view secrets:"
echo "  docker secret ls"
echo ""
echo "To remove all secrets:"
echo "  docker secret rm db_username db_password db_database"
echo ""
echo "Note: You may still need a .env file for non-secret variables like:"
echo "  - DB_DATA_LOCATION (path to PostgreSQL data)"
echo "  - AFFINE_REVISION (if not created as secret)"
echo "  - PORT (if not created as secret)"
