# 06 Deployment and maintenance

## Deployment strategy

### Approach
- **Firebase-managed deployment** - Firebase handles infrastructure
- **All-at-once** for MVP - Simple, Firebase handles versioning
- Future: Can add staged rollouts via Firebase App Distribution

### Environments

| Environment | Purpose | Firebase Project |
|-------------|---------|------------------|
| Local | Development | Emulators |
| Production | Live app | egopedia (or similar) |

For MVP, two environments are sufficient. Add staging when team grows.

### Code flow

```
Feature branch → PR → Merge to main → Manual deploy to production
```

## CI/CD pipeline

### Continuous integration (GitHub Actions)

**Trigger**: Every push and pull request

**Steps**:
1. Checkout code
2. Set up Flutter
3. Install dependencies (`flutter pub get`)
4. Analyze code (`flutter analyze`)
5. Run tests (`flutter test`)
6. Set up Node.js
7. Install function dependencies (`npm install`)
8. Lint functions (`npm run lint`)
9. Build functions (`npm run build`)

**Quality gates**:
- All tests pass
- No analyzer errors
- No lint errors

### Continuous deployment

**Trigger**: Manual (for MVP)

**Deploy mobile app**:
```bash
# Build for release
flutter build appbundle  # Android
flutter build ios        # iOS

# Upload to stores via their respective consoles
# Or use fastlane for automation (future)
```

**Deploy Cloud Functions**:
```bash
firebase deploy --only functions
```

**Deploy Firestore rules**:
```bash
firebase deploy --only firestore:rules,firestore:indexes
```

**Deploy Storage rules**:
```bash
firebase deploy --only storage
```

## New Firebase project setup (with organization policies)

When creating a new Firebase project in an organization with restrictive policies (like `iam.disableServiceAccountCreation`), you need to manually grant IAM permissions for Cloud Build to work.

### Required IAM roles for Cloud Build

Run these commands after creating a new project, replacing `PROJECT_ID` and `PROJECT_NUMBER`:

```bash
PROJECT_ID=your-project-id
PROJECT_NUMBER=your-project-number  # Find in Firebase Console

# Cloud Build service account roles
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com" \
  --role="roles/artifactregistry.admin"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com" \
  --role="roles/cloudfunctions.admin"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com" \
  --role="roles/iam.serviceAccountUser"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com" \
  --role="roles/run.admin"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com" \
  --role="roles/run.developer"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com" \
  --role="roles/run.invoker"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com" \
  --role="roles/serviceusage.serviceUsageConsumer"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com" \
  --role="roles/storage.objectAdmin"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com" \
  --role="roles/logging.logWriter"

# Cloud Build Service Agent roles
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:service-${PROJECT_NUMBER}@gcp-sa-cloudbuild.iam.gserviceaccount.com" \
  --role="roles/artifactregistry.writer"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:service-${PROJECT_NUMBER}@gcp-sa-cloudbuild.iam.gserviceaccount.com" \
  --role="roles/cloudbuild.builds.builder"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:service-${PROJECT_NUMBER}@gcp-sa-cloudbuild.iam.gserviceaccount.com" \
  --role="roles/iam.serviceAccountUser"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:service-${PROJECT_NUMBER}@gcp-sa-cloudbuild.iam.gserviceaccount.com" \
  --role="roles/run.admin"

# Compute service account roles
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}-compute@developer.gserviceaccount.com" \
  --role="roles/cloudbuild.builds.builder"

gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:${PROJECT_NUMBER}-compute@developer.gserviceaccount.com" \
  --role="roles/logging.logWriter"
```

### Troubleshooting deployment errors

**"Could not build the function due to a missing permission on the build service account"**
- Check that all the above roles are granted
- Compare IAM policies with a working project: `gcloud projects get-iam-policy PROJECT_ID --format=json`

**"Changing from an HTTPS function to a background triggered function is not allowed"**
- Delete the existing function first: `firebase functions:delete FUNCTION_NAME --region REGION --force`
- Or use gcloud: `gcloud functions delete FUNCTION_NAME --region=REGION --project=PROJECT_ID --gen2 --quiet`

**"Failed to set the IAM Policy on the Service"**
- Add `roles/run.invoker` to the cloudbuild service account

### GitHub Actions workflow

`.github/workflows/ci.yml`:
```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  flutter:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.16.x'
      - name: Install dependencies
        run: cd app && flutter pub get
      - name: Analyze
        run: cd app && flutter analyze
      - name: Test
        run: cd app && flutter test

  functions:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '18'
      - name: Install dependencies
        run: cd functions && npm install
      - name: Lint
        run: cd functions && npm run lint
      - name: Build
        run: cd functions && npm run build
```

## Infrastructure

### Firebase services used

| Service | Purpose | Tier |
|---------|---------|------|
| Authentication | User auth | Free |
| Cloud Firestore | Database | Spark (free) or Blaze |
| Cloud Storage | Course content, images | Spark (free) or Blaze |
| Cloud Functions | AI agent orchestration | Blaze (required for external APIs) |
| Cloud Messaging | Push notifications | Free |

### Cost estimates (Blaze plan)

| Service | MVP estimate | Notes |
|---------|--------------|-------|
| Firestore | $0-5/month | Generous free tier |
| Storage | $0-2/month | Depends on content |
| Functions | $5-20/month | Depends on AI usage |
| **LLM API (Anthropic)** | $10-50/month | Primary cost |

**Total MVP**: ~$15-75/month depending on usage

### Infrastructure as code

Firebase configuration files are version controlled:
- `firebase.json` - Project configuration
- `firebase/firestore.rules` - Security rules
- `firebase/firestore.indexes.json` - Indexes
- `firebase/storage.rules` - Storage security

## Environment configuration

### Secrets management

| Secret | Storage | Used by |
|--------|---------|---------|
| Firebase config | Generated file (`firebase_options.dart`) | Flutter app |
| Anthropic API key | Firebase Functions config | Cloud Functions |
| Google/Apple OAuth | Firebase Console | Firebase Auth |

**Setting function secrets**:
```bash
firebase functions:secrets:set ANTHROPIC_API_KEY
```

### Environment-specific configuration

Flutter handles via build modes:
- `kDebugMode` - Development (uses emulators)
- `kReleaseMode` - Production (uses Firebase cloud)

## Database operations

### Firestore schema changes

Firestore is schemaless, so no traditional migrations needed.

**Adding fields**: Just use them (nullable or with defaults)

**Removing fields**: Delete from code, old data stays until cleaned

**Data migrations** (if needed):
```typescript
// Cloud Function to migrate data
export const migrateUsers = functions.https.onCall(async () => {
  const users = await db.collection('users').get();
  const batch = db.batch();

  users.docs.forEach(doc => {
    batch.update(doc.ref, { newField: defaultValue });
  });

  await batch.commit();
});
```

### Backup strategy

**Automatic backups**: Firebase handles in Blaze plan

**Manual export**:
```bash
gcloud firestore export gs://your-bucket/backups/$(date +%Y%m%d)
```

**Recovery**: Import from backup via Console or gcloud

## Rollback plan

### Cloud Functions

```bash
# List function versions
firebase functions:log

# Rollback to previous version
# Via Firebase Console → Functions → Version history
# Or redeploy from previous git commit
git checkout <previous-commit>
firebase deploy --only functions
```

### Mobile app

- Users have installed version
- Critical bugs: Push hotfix release to stores
- Non-critical: Include in next regular release
- Consider CodePush for faster updates (future)

## Monitoring

### Firebase built-in

- **Crashlytics** - Crash reports (add to Flutter app)
- **Performance Monitoring** - App performance
- **Analytics** - User behavior
- **Functions logs** - Cloud Function execution

### Error tracking

Add Firebase Crashlytics to Flutter:
```yaml
# pubspec.yaml
dependencies:
  firebase_crashlytics: ^3.0.0
```

### Alerts

Set up in Firebase Console:
- Function error rate
- Function execution time
- Budget alerts for costs

## Release process

### Mobile app release

1. Update version in `pubspec.yaml`
2. Run full test suite
3. Build release: `flutter build appbundle` / `flutter build ios`
4. Test on real devices
5. Submit to App Store / Play Store
6. Monitor crash reports after rollout

### Functions release

1. Ensure tests pass
2. Deploy to production: `firebase deploy --only functions`
3. Monitor logs for errors
4. Verify via test in app

## Maintenance activities

### Regular tasks

| Task | Frequency | Owner |
|------|-----------|-------|
| Dependency updates | Monthly | Developer |
| Security patches | Immediate | Developer |
| Cost review | Monthly | Developer |
| Backup verification | Quarterly | Developer |
| Performance review | Monthly | Developer |

### Dependency updates

```bash
# Flutter
cd app && flutter pub upgrade

# Functions
cd functions && npm update
```

Review changelogs for breaking changes before updating.

### Security

- Enable Firebase App Check (protects backend)
- Regular review of Firestore/Storage rules
- Monitor for unusual usage patterns
- Keep dependencies updated

## Incident response

### For solo developer / small team

1. **Detect** - Crashlytics alert, user report, or monitoring
2. **Assess** - Severity (critical: blocking users, high: major feature broken, low: minor issue)
3. **Fix** - Hotfix for critical, next release for others
4. **Deploy** - Push fix through normal deployment
5. **Document** - Note in `doc/internal/implementation_notes.md`

### Escalation (future)

When team grows:
- Define on-call rotation
- Set up PagerDuty or similar
- Create incident response playbooks

## Cost management

### Monitoring costs

- Firebase Console → Usage and billing
- Set budget alerts at 50%, 80%, 100%
- Review monthly

### Optimization strategies

- Use Firestore efficiently (denormalize, batch writes)
- Cache AI responses for similar requests (future)
- Set rate limits on course generation
- Monitor function execution time

## Documentation maintenance

### Keep current

- Update docs when features change
- API changes reflected in 05C
- Architecture changes reflected in 05

### Documentation location

| Type | Location |
|------|----------|
| Project docs | `doc/` |
| Working notes | `doc/internal/` |
| Code docs | Inline comments, dartdoc |
| Setup guide | `README.md`, `doc/05E` |
