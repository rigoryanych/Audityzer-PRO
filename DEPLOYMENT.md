# Audityzer-PRO: CI/CD & Deployment Guide

## Overview
This document describes the CI/CD infrastructure and deployment procedures for Audityzer-PRO.

## Prerequisites
- GitHub account with repository access
- Google Cloud Platform project
- gcloud CLI installed
- Docker installed locally

## GitHub Actions Workflows

### 1. Testing Workflow (.github/workflows/test.yml)
Automatically runs on:
- Push to main or develop branches
- Pull request creation

Runs: Node.js v18 & v20 linting and unit tests

### 2. Deployment Workflow (.github/workflows/deploy.yml)
Triggered on:
- Push to main branch  
- Manual workflow dispatch

Steps:
1. Builds application
2. Authenticates with GCP
3. Builds Docker image
4. Pushes to Google Container Registry
5. Deploys to Cloud Run

## Setting Up Deployment

### 1. GCP Configuration
```bash
gcloud projects create audityzer-pro-prod
gcloud config set project audityzer-pro-prod
gcloud services enable run.googleapis.com
gcloud services enable containerregistry.googleapis.com
```

### 2. Service Account Setup
```bash
gcloud iam service-accounts create github-actions
gcloud projects add-iam-policy-binding audityzer-pro-prod \
  --member serviceAccount:github-actions@audityzer-pro-prod.iam.gserviceaccount.com \
  --role roles/run.admin
```

### 3. GitHub Secrets
Add to GitHub repository Settings → Secrets:
- `GCP_PROJECT_ID`: Your GCP project ID
- `GCP_SA_KEY`: Service account JSON key (base64 encoded)

## Local Deployment

### Build Docker Image
```bash
docker build -t audityzer-pro:latest .
```

### Push to GCR
```bash
docker tag audityzer-pro gcr.io/PROJECT_ID/audityzer-pro
docker push gcr.io/PROJECT_ID/audityzer-pro
```

### Deploy to Cloud Run
```bash
gcloud run deploy audityzer-pro \
  --image gcr.io/PROJECT_ID/audityzer-pro \
  --platform managed \
  --region us-central1
```

## Monitoring & Troubleshooting

### View Deployment Logs
```bash
gcloud run logs read audityzer-pro --limit 50
```

### View GitHub Actions
Visit: https://github.com/romanchaa997/Audityzer-PRO/actions

## Environment Variables
Set in Cloud Run service:
- `NODE_ENV`: production
- `PORT`: 3000

## Rollback Procedure
To rollback to previous version:
```bash
gcloud run deploy audityzer-pro \
  --image gcr.io/PROJECT_ID/audityzer-pro:previous-tag
```
