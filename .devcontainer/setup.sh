#!/usr/bin/env bash
set -euo pipefail

# Ensure local .env exists for Airflow SSH connection
if [ ! -f .env ] && [ -f .env.example ]; then
  cp .env.example .env
fi

# Install Astronomer CLI if not already available
if ! command -v astro >/dev/null 2>&1; then
  curl -sSL install.astronomer.io | sudo bash -s
fi

# Create Spark app directory
mkdir -p ./spark/app

# Wait for Docker daemon to be ready
sleep 20

# Start the Astronomer development environment
astro dev start -n --wait 8m

# Build custom Spark image with SSH enabled
docker build -t custom-spark -f Dockerfile-spark .

# Attach the Spark cluster to the running Airflow Docker network
AIRFLOW_NETWORK=$(docker network ls --filter "name=.*airflow" --format "{{.Name}}" | head -n 1)
sed -i "s/AIRFLOW_NETWORK/${AIRFLOW_NETWORK}/g" ./docker-compose-spark.yml

# Start Spark master & workers
docker-compose -f docker-compose-spark.yml up -d
