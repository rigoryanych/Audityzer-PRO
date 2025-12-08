# Deployment Guide - Audityzer-PRO

## Overview
This guide provides step-by-step instructions for deploying Audityzer-PRO to Google Cloud Run using GitHub Actions.

## Prerequisites
- Google Cloud Project with Cloud Run enabled
- Service Account with appropriate permissions
- GitHub Secrets configured (see Configuration section)
- Docker installed locally for testing

## Configuration

### GitHub Secrets
Set the following secrets in your GitHub repository (Settings > Secrets and variables > Actions):

1. **GCP_PROJECT_ID** - Your Google Cloud Project ID
2. **WIF_PROVIDER** - Workload Identity Federation provider resource name
3. **WIF_SERVICE_ACCOUNT** - Service account email for WIF

### Environment Variables
Create `.env.production` in the project root:
```
NODE_ENV=production
LOG_LEVEL=info
API_TIMEOUT=30000
```

## Deployment Process

### Automatic Deployment
1. Push to `main` branch
2. GitHub Actions workflows trigger automatically
3. Tests run (test.yml)
4. Build artifact created (build.yml)
5. Docker image built and pushed to GCR
6. Deployed to Cloud Run
7. Health check verification

### Manual Deployment
```bash
./scripts/deploy.sh production
```

## Cloud Run Configuration

### Service Settings
- Platform: Managed
- Region: us-central1
- Memory: 512 MB
- CPU: 1
- Concurrency: 100
- Timeout: 60 seconds

### Environment
Cloud Run automatically receives:
- `PORT=8080` (default port)
- GCP Project credentials via Workload Identity

## Monitoring

### View Logs
```bash
gcloud run logs read audityzer-pro --region us-central1
```

### Check Service Status
```bash
gcloud run services describe audityzer-pro --region us-central1
```

### View Metrics
Access Cloud Console > Cloud Run > Services > audityzer-pro

## Rollback

To rollback to previous version:
```bash
./scripts/rollback.sh
```

## Troubleshooting
See TROUBLESHOOTING.md for common issues and solutions.
