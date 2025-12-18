#!/bin/bash
# Build the sandbox container locally
#
# Usage:
#   ./scripts/build.sh          # Build with default tag
#   ./scripts/build.sh v1.0.0   # Build with specific tag

set -e

IMAGE_NAME="deepopt/sandbox"
TAG="${1:-latest}"

echo "Building $IMAGE_NAME:$TAG..."

# Detect runtime (docker or podman)
if command -v docker &> /dev/null; then
    RUNTIME="docker"
elif command -v podman &> /dev/null; then
    RUNTIME="podman"
else
    echo "Error: Neither docker nor podman found in PATH"
    exit 1
fi

echo "Using runtime: $RUNTIME"

# Build the image
$RUNTIME build -t "$IMAGE_NAME:$TAG" .

# Also tag as latest if building a version
if [[ "$TAG" != "latest" ]]; then
    $RUNTIME tag "$IMAGE_NAME:$TAG" "$IMAGE_NAME:latest"
fi

echo ""
echo "Build complete!"
echo "Run with: $RUNTIME run --rm $IMAGE_NAME:$TAG python -c \"print('Hello!')\""
