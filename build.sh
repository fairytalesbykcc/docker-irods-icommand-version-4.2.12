#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="${SOURCE_DIR:-$SCRIPT_DIR}"
BUILD_DIR="${BUILD_DIR:-$SOURCE_DIR/build}"
BUILD_DOCS="${BUILD_DOCS:-OFF}"
INSTALL_DEB="${INSTALL_DEB:-0}"

if [[ ! -f "$SOURCE_DIR/CMakeLists.txt" ]]; then
    echo "Error: CMakeLists.txt not found in SOURCE_DIR=$SOURCE_DIR" >&2
    exit 1
fi

if [[ -e "$SOURCE_DIR/CMakeCache.txt" || -e "$SOURCE_DIR/CMakeFiles" ]]; then
    echo "Removing stale in-source CMake artifacts from $SOURCE_DIR..."
    rm -rf "$SOURCE_DIR/CMakeCache.txt" "$SOURCE_DIR/CMakeFiles"
fi

echo "Source dir: $SOURCE_DIR"
echo "Build dir:  $BUILD_DIR"
echo "BUILD_DOCS: $BUILD_DOCS"

echo "Cleaning build directory..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

echo "Configuring with CMake..."
cd "$BUILD_DIR"
cmake -GNinja -DBUILD_DOCS="$BUILD_DOCS" "$SOURCE_DIR"

echo "Building package with Ninja..."
ninja package

shopt -s nullglob
debs=("$BUILD_DIR"/*.deb)
shopt -u nullglob

if (( ${#debs[@]} == 0 )); then
    echo "No .deb artifacts found in $BUILD_DIR" >&2
    exit 1
fi

echo "Generated .deb files:"
ls -lh "${debs[@]}"

if [[ "$INSTALL_DEB" == "1" ]]; then
    echo "Installing generated .deb files..."
    dpkg -i "${debs[@]}"
fi

echo "Done."
