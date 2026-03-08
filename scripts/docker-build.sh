#!/usr/bin/env bash
set -euo pipefail

IMAGE=${IMAGE:-xfpm-ubuntu-build}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
PKG=${1:-xfce4-power-manager}
VERSION=${2:-4.20.0-1}

docker build -t "$IMAGE" "$ROOT"
docker run --rm -it \
  -v "$ROOT":/work \
  -w /work \
  "$IMAGE" \
  bash -lc "chmod +x /work/scripts/*.sh && /work/scripts/build-package.sh '$PKG' '$VERSION' /work"
