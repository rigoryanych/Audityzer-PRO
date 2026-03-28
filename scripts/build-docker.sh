#!/bin/bash
# Docker build script for Audityzer-PRO
# Usage: ./scripts/build-docker.sh [image-tag]

set -e

IMAGE_TAG=${1:-latest}
IMAGE_NAME="audityzer-pro"
REGISTRY=${DOCKER_REGISTRY:-gcr.io/$(gcloud config get-value project)}

echo "========================================"
echo "Building Docker image for Audityzer-PRO"
echo "Image: $REGISTRY/$IMAGE_NAME:$IMAGE_TAG"
echo "========================================"

# Check if Docker is available
if ! command -v docker &> /dev/null; then
    echo "ERROR: Docker is not installed or not in PATH"
    exit 1
fi

# Check if Dockerfile exists
if [ ! -f "Dockerfile" ]; then
    echo "ERROR: Dockerfile not found in current directory"
    exit 1
fi

echo ""
echo "[1/3] Building Docker image..."
docker build -t "$REGISTRY/$IMAGE_NAME:$IMAGE_TAG" \
             -t "$REGISTRY/$IMAGE_NAME:latest" \
             --build-arg NODE_ENV=production \
             --build-arg BUILD_DATE=$(date -u +'%Y-%m-%dT%H:%M:%SZ') \
             --build-arg VCS_REF=$(git rev-parse --short HEAD) \
             .

echo ""
echo "[2/3] Scanning image for vulnerabilities..."
if command -v trivy &> /dev/null; then
    trivy image "$REGISTRY/$IMAGE_NAME:$IMAGE_TAG" || echo "⚠ Some vulnerabilities found (non-blocking)"
else
    echo "⚠ Trivy not installed, skipping vulnerability scan"
fi

echo ""
echo "[3/3] Docker image build completed"
echo ""
echo "Image details:"
docker images "$REGISTRY/$IMAGE_NAME" | head -2
echo ""
echo "Next steps:"
echo "1. Test locally: docker run -p 3000:3000 $REGISTRY/$IMAGE_NAME:$IMAGE_TAG"
echo "2. Push to registry: docker push $REGISTRY/$IMAGE_NAME:$IMAGE_TAG"
echo ""
