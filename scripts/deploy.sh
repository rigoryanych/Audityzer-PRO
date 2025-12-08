#!/bin/bash
# Deployment script for Audityzer-PRO to Google Cloud Run
# Usage: ./scripts/deploy.sh [service-name] [region]

set -e

# Configuration
SERVICE_NAME=${1:-audityzer-pro}
REGION=${2:-us-central1}
PROJECT_ID=$(gcloud config get-value project)

echo "========================================"
echo "Deploying Audityzer-PRO to Cloud Run"
echo "Service: $SERVICE_NAME"
echo "Region: $REGION"
echo "Project: $PROJECT_ID"
echo "========================================"

# Validate prerequisites
if [ -z "$PROJECT_ID" ]; then
    echo "ERROR: GCP project ID not set"
    echo "Run: gcloud config set project YOUR_PROJECT_ID"
    exit 1
fi

if [ ! -f "Dockerfile" ]; then
    echo "ERROR: Dockerfile not found in current directory"
    exit 1
fi

if [ ! -f "package.json" ]; then
    echo "ERROR: package.json not found in current directory"
    exit 1
fi

echo ""
echo "[1/4] Building and pushing Docker image..."
DOCKER_IMAGE="gcr.io/$PROJECT_ID/$SERVICE_NAME:latest"
gcloud builds submit --tag "$DOCKER_IMAGE"

echo ""
echo "[2/4] Deploying to Cloud Run..."
gcloud run deploy "$SERVICE_NAME" \
  --image "$DOCKER_IMAGE" \
  --platform managed \
  --region "$REGION" \
  --allow-unauthenticated \
  --set-cloudsql-instances "$PROJECT_ID:$REGION:audityzer-db" \
  --set-env-vars NODE_ENV=production

echo ""
echo "[3/4] Retrieving service URL..."
SERVICE_URL=$(gcloud run services describe "$SERVICE_NAME" \
  --platform managed \
  --region "$REGION" \
  --format='value(status.url)')

echo ""
echo "[4/4] Verifying deployment..."
HTTP_CODE=$(curl -s -o /dev/null -w '%{http_code}' "$SERVICE_URL/health" || echo "000")

if [ "$HTTP_CODE" -eq 200 ]; then
    echo ""
    echo "========================================"
    echo "✓ Deployment successful!"
    echo "Service URL: $SERVICE_URL"
    echo "========================================"
    exit 0
else
    echo ""
    echo "⚠ Deployment completed but health check failed (HTTP $HTTP_CODE)"
    echo "Service URL: $SERVICE_URL"
    echo "Check logs: gcloud run logs read $SERVICE_NAME --region=$REGION"
    exit 0
fi
