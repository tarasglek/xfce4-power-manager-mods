#!/usr/bin/env bash
set -euo pipefail

PKG=${1:-xfce4-power-manager}
VERSION=${2:-4.20.0-1}
ROOT=${3:-/work}
SRC_ROOT="$ROOT/src"
OUT_ROOT="$ROOT/out"
PATCH_ROOT="$ROOT/patches"

mkdir -p "$SRC_ROOT" "$OUT_ROOT"

SOURCE_DIR=$("$ROOT/scripts/fetch-source.sh" "$PKG" "$VERSION" "$SRC_ROOT")
echo "Source directory: $SOURCE_DIR"

cd "$SOURCE_DIR"
apt-get build-dep -y "$PKG"

if compgen -G "$PATCH_ROOT/*.patch" > /dev/null; then
  for patch in "$PATCH_ROOT"/*.patch; do
    echo "Applying patch: $patch"
    patch -p1 < "$patch"
  done
fi

dpkg-buildpackage -us -uc

find "$(dirname "$SOURCE_DIR")" -maxdepth 1 -type f \( -name '*.deb' -o -name '*.changes' -o -name '*.buildinfo' -o -name '*.dsc' -o -name '*.tar.*' -o -name '*.debian.tar.*' \) -exec cp -t "$OUT_ROOT" {} +

echo "Artifacts copied to $OUT_ROOT"
