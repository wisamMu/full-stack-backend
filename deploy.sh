#!/bin/bash
# Runs ON THE EC2 via SSM.  Usage: deploy.sh <image> <db-host>
set -euo pipefail

IMAGE="$1"
DB_HOST="$2"

# Log in to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin "${IMAGE%%/*}"

# Read the DB password from SSM
DB_PASSWORD=$(aws ssm get-parameter --region us-east-1 --name /fullstack/db-password --with-decryption --query Parameter.Value --output text)

# Replace the running container with the new image
docker rm -f api || true
docker run -d --name api --restart unless-stopped -p 80:8080 \
  -e DB_CONNECTION="Host=$DB_HOST;Database=fullstack;Username=fullstack;Password=$DB_PASSWORD" \
  "$IMAGE"

# Health check (fails the deploy if the app does not answer)
curl -fsS --retry 10 --retry-delay 3 --retry-all-errors localhost/health
