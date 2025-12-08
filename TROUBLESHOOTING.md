# Troubleshooting Guide - Audityzer-PRO CI/CD

## Common Issues and Solutions

### GitHub Actions Workflow Failures

#### Issue: Workflow not triggering on push
**Causes:**
- Incorrect branch name in trigger condition
- Workflow file syntax errors
- File not in .github/workflows/ directory

**Solutions:**
1. Verify branch name matches (main/develop)
2. Validate YAML syntax using online validators
3. Check file placement: `.github/workflows/[filename].yml`
4. Review GitHub Actions logs: Actions tab > Workflow > Run details

#### Issue: Environment variables not recognized
**Causes:**
- Secrets not configured in repository settings
- Variable name mismatch in workflow file
- Missing ${{ }} syntax

**Solutions:**
1. Settings > Secrets and variables > Actions > Create new secret
2. Match variable names exactly (case-sensitive)
3. Use correct syntax: `${{ secrets.VARIABLE_NAME }}`
4. For env vars: `env: VARIABLE_NAME: value`

#### Issue: Build fails with dependency errors
**Causes:**
- Node.js version incompatibility
- Missing lock file (package-lock.json)
- npm cache issues

**Solutions:**
```bash
# Clear npm cache
npm cache clean --force

# Regenerate lock file
rm package-lock.json
npm install

# Specify Node version in workflow
- uses: actions/setup-node@v3
  with:
    node-version: '18'
    cache: 'npm'
```

### Deployment Issues

#### Issue: Cloud Run deployment fails
**Causes:**
- Missing gcloud authentication
- Invalid service account permissions
- Docker image build errors

**Solutions:**
1. Verify service account has `Cloud Run Admin` role
2. Check Docker build output in workflow logs
3. Ensure Dockerfile exists in repository root
4. Test deployment locally:
```bash
gcloud run deploy audityzer-pro \
  --source . \
  --platform managed \
  --region us-central1
```

#### Issue: Database connection errors in Cloud Run
**Causes:**
- Cloud SQL Proxy not running
- Incorrect connection string
- Network configuration issues

**Solutions:**
1. Enable Cloud SQL Admin API
2. Add Cloud SQL connection to deploy script
3. Use Cloud SQL Proxy:
```bash
cloud-sql-proxy --instances=PROJECT:REGION:INSTANCE &
```

### Testing and Linting

#### Issue: Tests fail locally but pass in CI
**Solutions:**
1. Ensure test environment matches CI environment
2. Check for hardcoded paths or environment-specific configs
3. Review test output logs in GitHub Actions
4. Use `--verbose` flag for detailed test output

#### Issue: Linting errors blocking merge
**Solutions:**
1. Fix linting issues:
```bash
npm run lint -- --fix
```
2. Review .eslintrc configuration
3. Install required linting packages
4. Commit changes before pushing

## Debugging Tips

1. **Enable debug logging:**
   - Add `ACTIONS_STEP_DEBUG: true` as secret
   - Provides detailed step execution logs

2. **Review recent commits:**
   - Check what changed before workflow failure
   - Use `git log --oneline -n 10`

3. **Test workflow locally:**
   - Use [act](https://github.com/nektos/act) to run workflows locally
   - Install and run: `act --list` to see available workflows

4. **Check logs systematically:**
   - GitHub Actions logs show detailed error messages
   - Cloud Run logs: `gcloud run logs read audityzer-pro`
   - Check application logs in Cloud Logging

## Additional Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Google Cloud Run Guide](https://cloud.google.com/run/docs)
- [Node.js Best Practices](https://nodejs.org/en/docs/)
