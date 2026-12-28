# docker/fix-docker-bind-mount-puid.sh (MIT License)
# Source & full troubleshooting guide: https://www.thelifehacknexus.com/2026/12/fix-docker-bind-mount-permission-denied.html

#!/usr/bin/env bash
set -e

IMAGE="$1"
HOST_DIR="$2"

if [ -z "$IMAGE" ] || [ -z "$HOST_DIR" ]; then
  echo "Usage: ./fix-docker-perms.sh <docker_image> <host_mount_dir>"
  exit 1
fi

mkdir -p "$HOST_DIR"
CONTAINER_UID=$(docker run --rm --entrypoint id "$IMAGE" -u)
CONTAINER_GID=$(docker run --rm --entrypoint id "$IMAGE" -g)

echo "[INFO] Image '$IMAGE' runs internally as UID=$CONTAINER_UID GID=$CONTAINER_GID"

if command -v setfacl >/dev/null 2>&1; then
  echo "[ACTION] Applying scoped POSIX ACL (rwX) for UID $CONTAINER_UID without chmod 777..."
  sudo setfacl -R -m "u:${CONTAINER_UID}:rwX" "$HOST_DIR"
  sudo setfacl -dR -m "u:${CONTAINER_UID}:rwX" "$HOST_DIR"
else
  echo "[ACTION] setfacl not installed; transferring ownership cleanly to ${CONTAINER_UID}:${CONTAINER_GID}..."
  sudo chown -R "${CONTAINER_UID}:${CONTAINER_GID}" "$HOST_DIR"
fi

echo "[SUCCESS] Permissions synced cleanly on '$HOST_DIR'."
