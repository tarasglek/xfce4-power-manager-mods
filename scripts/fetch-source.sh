#!/usr/bin/env bash
set -euo pipefail

PKG=${1:-xfce4-power-manager}
VERSION=${2:-4.20.0-1}
DEST=${3:-/work/src}

mkdir -p "$DEST"
cd "$DEST"
rm -rf "${PKG}-*" "${PKG}_*"

if [ ! -f /etc/apt/sources.list.d/ubuntu.sources ] && ! grep -Rq '^deb-src ' /etc/apt /etc/apt/sources.list.d 2>/dev/null; then
  echo "ERROR: No deb-src entries available in container apt sources." >&2
  exit 1
fi

apt-get update >&2
apt-get source "${PKG}=${VERSION}" >&2

DIR=$(find . -maxdepth 1 -type d -name "${PKG}-*" | sort | head -n1)
if [ -z "$DIR" ]; then
  echo "ERROR: Failed to fetch source directory for $PKG $VERSION" >&2
  exit 1
fi

echo "$DEST/${DIR#./}"
