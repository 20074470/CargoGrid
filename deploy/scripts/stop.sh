#!/bin/bash
# Remove the running containers so a missing container can't block a deploy
docker rm -f cargogrid-backend cargogrid-frontend 2>/dev/null || true