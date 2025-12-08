#!/bin/bash
set -e

# Audityzer-PRO Deployment Script
# This script handles the deployment of the application to Cloud Run

echo "===================================="
echo "Audityzer-PRO Deployment Script"
echo "===================================="

# Configuration
PROJECT_ID=${GCP_PROJECT_ID:-$(gcloud config get-value project)}
SERVICE_NAME="audityzer-pro"
REGION="us-central1"
IMAGE_TAG="latest"

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

if [ -z "$PROJECT_ID" ]; then
    log_error "GCP Project ID not set"
    exit 1
fi

log_info "Using GCP Project: $PROJECT_ID"
log_info "Service Name: $SERVICE_NAME"
log_info "Region: $REGION"

# Build the Docker image
log_info "Building Docker image..."
docker build -t gcr.io/$PROJECT_ID/$SERVICE_NAME:$IMAGE_TAG .

if [ $? -ne 0 ]; then
    log_error "Docker build failed"
    exit 1
fi

log_info "Docker image built successfully"

# Push to Google Container Registry
log_info "Pushing image to GCR..."
docker push gcr.io/$PROJECT_ID/$SERVICE_NAME:$IMAGE_TAG

if [ $? -ne 0 ]; then
    log_error "Docker push failed"
    exit 1
fi

log_info "Image pushed to GCR successfully"

# Deploy to Cloud Run
log_info "Deploying to Cloud Run..."
gcloud run deploy $SERVICE_NAME \
    --image gcr.io/$PROJECT_ID/$SERVICE_NAME:$IMAGE_TAG \
    --platform managed \
    --region $REGION \
    --project $PROJECT_ID \
    --allow-unauthenticated

if [ $? -ne 0 ]; then
    log_error "Cloud Run deployment failed"
    exit 1
fi

log_info "Deployment completed successfully!"
log_info "Service URL: https://$SERVICE_NAME-xxx.run.app"
