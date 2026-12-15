#!/bin/bash
set -euo pipefail

# REGISTRY and IMAGE_TAG are written into the bundle by the pipeline
source /opt/cargogrid/release.env

# Database location (not secret) and RDS-managed credentials (read with the instance role)
source /opt/cargogrid/staging.env
SECRET_JSON=$(aws secretsmanager get-secret-value --region eu-north-1 \
--secret-id "$DB_SECRET_ARN" --query SecretString --output text)
DB_USER=$(echo "$SECRET_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin)["username"])')
DB_PASSWORD=$(echo "$SECRET_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin)["password"])')
export DB_HOST DB_USER DB_PASSWORD
Then change the backend docker run so it passes the three values through:
docker run -d --name cargogrid-backend --restart unless-stopped \
-e DB_HOST -e DB_USER -e DB_PASSWORD \
-p 8000:8000 "$REGISTRY/cargogrid/backend:$IMAGE_TAG"

aws ecr get-login-password --region eu-north-1 \
| docker login --username AWS --password-stdin "$REGISTRY"

docker pull "$REGISTRY/cargogrid/backend:$IMAGE_TAG"
docker pull "$REGISTRY/cargogrid/frontend:$IMAGE_TAG"

docker rm -f cargogrid-backend cargogrid-frontend 2>/dev/null || true

docker run -d --name cargogrid-backend --restart unless-stopped \
-p 8000:8000 "$REGISTRY/cargogrid/backend:$IMAGE_TAG"
docker run -d --name cargogrid-frontend --restart unless-stopped \
-p 80:3000 "$REGISTRY/cargogrid/frontend:$IMAGE_TAG"

# remove images no longer used by a container
docker image prune -af