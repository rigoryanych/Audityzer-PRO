# CI/CD Setup Guide - Audityzer-PRO

## Prerequisites

Before setting up CI/CD for Audityzer-PRO, ensure you have:

- GitHub repository with admin access
- Google Cloud Platform (GCP) account
- Cloud Run and Cloud SQL APIs enabled
- Docker knowledge (basic)
- Node.js 18+ installed locally

## Step 1: Create Service Account for GitHub Actions

### 1.1 Create GCP Service Account

```bash
gcloud iam service-accounts create github-actions-sa \
  --display-name="GitHub Actions Service Account" \
  --project=YOUR_PROJECT_ID
```

### 1.2 Grant Required Permissions

```bash
# Cloud Run permissions
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member=serviceAccount:github-actions-sa@YOUR_PROJECT_ID.iam.gserviceaccount.com \
  --role=roles/run.admin

# Cloud Build permissions
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member=serviceAccount:github-actions-sa@YOUR_PROJECT_ID.iam.gserviceaccount.com \
  --role=roles/cloudbuild.builds.editor

# Container Registry permissions
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
  --member=serviceAccount:github-actions-sa@YOUR_PROJECT_ID.iam.gserviceaccount.com \
  --role=roles/storage.admin
```

### 1.3 Create and Export Service Account Key

```bash
gcloud iam service-accounts keys create key.json \
  --iam-account=github-actions-sa@YOUR_PROJECT_ID.iam.gserviceaccount.com
```

## Step 2: Configure GitHub Secrets

In your GitHub repository, add the following secrets:

1. **GCP_PROJECT_ID**: Your GCP project ID
2. **GCP_SA_KEY**: Contents of `key.json` file (base64 encoded)
3. **DOCKER_REGISTRY**: `gcr.io/YOUR_PROJECT_ID`

### Steps to add secrets:

1. Go to Settings > Secrets and variables > Actions
2. Click "New repository secret"
3. Add each secret with the values above

## Step 3: Set Up GitHub Actions Workflows

The following workflow files should be in `.github/workflows/`:

### 3.1 Test Workflow (test.yml)

Runs tests on every push and pull request.

### 3.2 Build Workflow (build.yml)

Builds Docker image on successful tests.

### 3.3 Deploy Workflow (deploy-cloud-run.yml)

Deploys to Cloud Run on main branch commits.

## Step 4: Configure Environment Variables

### 4.1 In Cloud Run Service

Set environment variables in the Cloud Run service settings:

```
NODE_ENV=production
LOG_LEVEL=info
DATABASE_URL=cloudsql://... (from Cloud SQL)
```

### 4.2 In Workflow File

```yaml
env:
  CLOUD_RUN_SERVICE: audityzer-pro
  CLOUD_RUN_REGION: us-central1
```

## Step 5: Configure Cloud SQL Connection

### 5.1 Enable Cloud SQL Admin API

```bash
gcloud services enable sqladmin.googleapis.com
```

### 5.2 Create Cloud SQL Instance

```bash
gcloud sql instances create audityzer-db \
  --database-version=POSTGRES_14 \
  --tier=db-f1-micro \
  --region=us-central1
```

### 5.3 Update Connection String

In Cloud Run environment:

```
CLOUD_SQL_CONNECTION_NAME=YOUR_PROJECT_ID:us-central1:audityzer-db
```

## Step 6: Deploy Initial Version

### 6.1 Test Locally

```bash
npm install
npm run test
npm run build
```

### 6.2 Push to Main Branch

```bash
git add .
git commit -m "Initial CI/CD setup"
git push origin main
```

GitHub Actions will automatically:
1. Run tests
2. Build Docker image
3. Deploy to Cloud Run

## Step 7: Monitor Deployments

### View Workflow Runs

1. Go to Actions tab in GitHub
2. Click on workflow run
3. View logs for each step

### View Cloud Run Logs

```bash
gcloud run logs read audityzer-pro --region=us-central1 --limit 50
```

## Troubleshooting

See TROUBLESHOOTING.md for common issues and solutions.

## Additional Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Google Cloud Run Documentation](https://cloud.google.com/run/docs)
- [Cloud SQL Documentation](https://cloud.google.com/sql/docs)
- [Docker Documentation](https://docs.docker.com/)
