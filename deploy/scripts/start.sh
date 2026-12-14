#!/bin/bash
set -euo pipefail

# REGISTRY and IMAGE_TAG are written into the bundle by the pipeline
source /opt/cargogrid/release.env

aws ecr get-login-password --region eu-north-1 \
| docker login --username AWS --password-stdin "$REGISTRY"

docker pull "$REGISTRY/cargogrid/backend:$IMAGE_TAG"
docker pull "$REGISTRY/cargogrid/frontend:$IMAGE_TAG"

docker rm -f cargogrid-backend cargogrid-frontend 2>/dev/null || true

docker run -d --name cargogrid-backend --restart unless-stopped \
-p 8001:8000 "$REGISTRY/cargogrid/backend:$IMAGE_TAG"
docker run -d --name cargogrid-frontend --restart unless-stopped \
-p 80:3000 "$REGISTRY/cargogrid/frontend:$IMAGE_TAG"

# remove images no longer used by a container
docker image prune -af