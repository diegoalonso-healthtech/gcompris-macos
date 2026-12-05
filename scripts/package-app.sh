#!/usr/bin/env bash
# Turn the build tree's gcompris-qt.app into a self-contained GCompris.app:
# bundle Qt frameworks, Qt plugins, QML modules and the qml-box2d plugin,
# then fix library paths and sign ad-hoc.
set -euo pipefail

BUILD="$1"
SRC="$2"
VERSION="$3"

BUILT_APP=$(find "$BUILD" -maxdepth 3 -name 'gcompris-qt.app' -type d | head -1)
if [ -z "$BUILT_APP" ]; then
  echo "::error::gcompris-qt.app not found in $BUILD"
  exit 1
fi
echo "Built app: $BUILT_APP"

rm -rf dist
mkdir -p dist
APP=dist/GCompris.app
cp -R "$BUILT_APP" "$APP"
CONTENTS="$APP/Contents"

# qml-box2d plugin: main.cpp adds <app>/Contents/lib/qml as an import path
BOX2D_DIR=$(find "$BUILD" -type d -name 'Box2D.2.0' -path '*lib/qml*' | head -1)
if [ -z "$BOX2D_DIR" ]; then
  echo "::error::Box2D.2.0 QML module not found in build tree"
  exit 1
fi
mkdir -p "$CONTENTS/lib/qml"
cp -R "$BOX2D_DIR" "$CONTENTS/lib/qml/"
BOX2D_LIB=$(find "$CONTENTS/lib/qml/Box2D.2.0" -name '*.dylib' | head -1)
echo "Box2D plugin: $BOX2D_LIB"

# Version info shown in Finder
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$CONTENTS/Info.plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string $VERSION" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleName GCompris" "$CONTENTS/Info.plist" 2>/dev/null \
  || /usr/libexec/PlistBuddy -c "Add :CFBundleName string GCompris" "$CONTENTS/Info.plist"

echo "== Bundle layout before deployment =="
find "$CONTENTS" -maxdepth 2 | sort

# Bundle Qt: frameworks, platform/multimedia/image plugins and every QML module
# imported anywhere in the GCompris sources.
"$QT_PREFIX/bin/macdeployqt" "$APP" \
  -qmldir="$SRC/src" \
  -qmlimport="$CONTENTS/lib/qml" \
  -executable="$BOX2D_LIB" \
  -always-overwrite \
  -verbose=1

# The app sets its plugin path to Contents/Plugins; macdeployqt uses Contents/PlugIns.
# APFS is case-insensitive by default, but make it explicit for case-sensitive volumes.
if [ -d "$CONTENTS/PlugIns" ] && [ ! -e "$CONTENTS/Plugins" ]; then
  ln -s PlugIns "$CONTENTS/Plugins" 2>/dev/null || true
fi

# Fail if anything still points to Homebrew (would only work on the build machine)
echo "== Checking for leftover Homebrew references =="
LEFT=0
while IFS= read -r -d '' bin; do
  if file "$bin" | grep -q 'Mach-O'; then
    if otool -L "$bin" | tail -n +2 | grep -E '/opt/homebrew|/usr/local/(opt|Cellar)'; then
      echo "  ^ in $bin"
      LEFT=1
    fi
  fi
done < <(find "$APP" -type f \( -perm -u+x -o -name '*.dylib' \) -print0)
if [ "$LEFT" -ne 0 ]; then
  echo "::error::Some binaries still reference Homebrew paths"
  exit 1
fi

# Ad-hoc signature (no Apple Developer ID): required on Apple Silicon to run at all
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"

echo "== Final bundle size =="
du -sh "$APP"
