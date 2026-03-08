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
  mkdir -p debian/patches
  : > debian/patches/series
  for patch in "$PATCH_ROOT"/*.patch; do
    base=$(basename "$patch")
    echo "Registering patch: $base"
    cp "$patch" "debian/patches/$base"
    echo "$base" >> debian/patches/series
  done
  set +e
  quilt push -a
  quilt_status=$?
  set -e
  if [ "$quilt_status" -gt 2 ]; then
    exit "$quilt_status"
  fi
fi

if [ -f data/interfaces/xfpm-settings.ui ]; then
  echo "Regenerating data/interfaces/xfpm-settings_ui.h"
  xdt-csource --static --strip-comments --strip-content \
    --name=xfpm_settings_ui \
    data/interfaces/xfpm-settings.ui > data/interfaces/xfpm-settings_ui.h
fi

export DEBEMAIL="taras@local"
export DEBFULLNAME="Taras"
export TARAS_BUILD_STAMP=${TARAS_BUILD_STAMP:-unknown-build}
export DEB_CPPFLAGS_MAINT_APPEND="-DTARAS_BUILD_STAMP=\\\"${TARAS_BUILD_STAMP}\\\""
dch --newversion "${VERSION}+taras1" --distribution "questing" "Add Taras suspend-then-hibernate patch"

dpkg-buildpackage -us -uc

find "$(dirname "$SOURCE_DIR")" -maxdepth 1 -type f \( -name '*.deb' -o -name '*.changes' -o -name '*.buildinfo' -o -name '*.dsc' -o -name '*.tar.*' -o -name '*.debian.tar.*' \) -exec cp -t "$OUT_ROOT" {} +

echo "Artifacts copied to $OUT_ROOT"
