#!/usr/bin/env bash
set -euo pipefail

IMAGE=${IMAGE:-xfpm-ubuntu-build}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PKG=${1:-xfce4-power-manager}
VERSION=${2:-4.20.0-1}

docker build -t "$IMAGE" "$ROOT"
HOST_UID=$(id -u)
HOST_GID=$(id -g)
TARAS_BUILD_STAMP=$(date -u +%Y-%m-%dT%H:%M:%SZ)

docker run --rm \
  -e HOST_UID="$HOST_UID" \
  -e HOST_GID="$HOST_GID" \
  -e TARAS_BUILD_STAMP="$TARAS_BUILD_STAMP" \
  -v "$ROOT":/work \
  -w /work \
  "$IMAGE" \
  bash -lc "chmod +x /work/scripts/*.sh && /work/scripts/build-package.sh '$PKG' '$VERSION' /work && chown -R ${HOST_UID}:${HOST_GID} /work/src /work/out"
