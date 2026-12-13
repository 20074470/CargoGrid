#!/usr/bin/env bash
# Build an image only if this exact source hasn't been built before;
# otherwise re-tag the existing image (build once, promote).
set -euo pipefail

SERVICE="$1"                                   # backend or frontend
REPO="cargogrid/$SERVICE"
IMAGE="$REGISTRY/$REPO"
SRC=$(git rev-parse "HEAD:$SERVICE")           # hash of that folder's contents

tag_exists() {
  aws ecr describe-images --repository-name "$REPO" --image-ids imageTag="$1" >/dev/null 2>&1
}

if tag_exists "$TAG"; then
  echo "$SERVICE: $TAG already exists, nothing to do"
elif tag_exists "src-$SRC"; then
  echo "$SERVICE: source $SRC already built, promoting without rebuild"
  docker buildx imagetools create -t "$IMAGE:$TAG" "$IMAGE:src-$SRC"
else
  echo "$SERVICE: new source $SRC, building"
  docker build -t "$IMAGE:src-$SRC" -t "$IMAGE:$TAG" "$SERVICE"
  docker push --all-tags "$IMAGE"
fi