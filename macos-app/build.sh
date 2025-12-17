#!/bin/bash

# Build script for ClaudeUsageBar macOS app
# Usage: ./build.sh [debug|release]

set -e

BUILD_CONFIG="${1:-Release}"
PROJECT_DIR="ClaudeUsageBar"
DERIVED_DATA_PATH="./build"

echo "🔨 Building ClaudeUsageBar for macOS..."
echo "Configuration: $BUILD_CONFIG"
echo ""

cd "$PROJECT_DIR"

# Clean previous build
echo "🧹 Cleaning previous build..."
xcodebuild clean \
    -project ClaudeUsageBar.xcodeproj \
    -scheme ClaudeUsageBar \
    -configuration "$BUILD_CONFIG" \
    > /dev/null 2>&1 || true

# Build
echo "🔧 Building..."
xcodebuild build \
    -project ClaudeUsageBar.xcodeproj \
    -scheme ClaudeUsageBar \
    -configuration "$BUILD_CONFIG" \
    -derivedDataPath "$DERIVED_DATA_PATH"

APP_PATH="$DERIVED_DATA_PATH/Build/Products/$BUILD_CONFIG/ClaudeUsageBar.app"

if [ -d "$APP_PATH" ]; then
    echo ""
    echo "✅ Build successful!"
    echo "📦 App location: $APP_PATH"
    echo ""
    echo "To run the app:"
    echo "  open \"$APP_PATH\""
    echo ""
    echo "To install to Applications:"
    echo "  cp -r \"$APP_PATH\" /Applications/"
else
    echo ""
    echo "❌ Build failed!"
    exit 1
fi
