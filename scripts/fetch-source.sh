#!/usr/bin/env bash
# Download the official GCompris source release (includes translations).
# Falls back to the upstream git tag (without translations) if the tarball is unavailable.
set -euo pipefail

VERSION="$1"
DEST="$2"
URL="https://download.kde.org/stable/gcompris/qt/src/gcompris-qt-${VERSION}.tar.xz"

mkdir -p "$DEST"
if curl -fL --retry 3 -o source.tar.xz "$URL"; then
  echo "Downloaded $URL"
  tar -xJf source.tar.xz -C "$DEST" --strip-components=1
else
  echo "::warning::Release tarball not found, using git tag V${VERSION} (no translations)"
  git clone --depth 1 --branch "V${VERSION}" https://github.com/KDE/gcompris "$DEST"
fi

# qml-box2d is a git submodule; make sure its sources are present.
if [ ! -f "$DEST/external/qml-box2d/CMakeLists.txt" ]; then
  echo "qml-box2d sources missing, cloning them"
  rm -rf "$DEST/external/qml-box2d"
  git clone --depth 1 https://github.com/qml-box2d/qml-box2d "$DEST/external/qml-box2d"
fi

ls "$DEST"
