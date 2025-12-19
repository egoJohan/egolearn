# Sample Course Data

This directory contains sample courses for development and testing.

## Courses Included

1. **Introduction to TypeScript** (Beginner, 4 sessions)
   - Types, interfaces, generics
   - Great for testing markdown rendering

2. **Git Essentials for Beginners** (Beginner, 3 sessions)
   - Commits, branches, merging
   - Includes code blocks and tables

3. **Understanding REST APIs** (Elementary, 3 sessions)
   - HTTP methods, status codes
   - Good for testing cross-references

## File Structure

Each course has:
- `{course-name}.json` - Firestore document data
- `{course-name}.md` - Course content (stored in Firebase Storage)

## Loading Sample Data

### Option 1: Firebase Emulators (Recommended for Development)

1. Start the emulators:
   ```bash
   firebase emulators:start
   ```

2. Run the seed script:
   ```bash
   cd functions
   FIRESTORE_EMULATOR_HOST=localhost:8080 npx ts-node src/scripts/seedSampleCourses.ts
   ```

### Option 2: Manual Import

Use the Firebase Console or Firebase CLI to import the JSON files:

```bash
# Example using firebase-admin in a Node script
const admin = require('firebase-admin');
const courseData = require('./courses/typescript-intro.json');

await db.collection('courses').doc(courseData.id).set({
  ...courseData,
  createdAt: admin.firestore.Timestamp.now(),
  updatedAt: admin.firestore.Timestamp.now()
});
```

### Option 3: Firestore Import/Export

Export from emulator and import to production:

```bash
firebase emulators:export ./seed-data
firebase firestore:import ./seed-data
```

## Demo User

All sample courses are created by `demo-user-001`. You can:
1. Create this user in Firebase Auth for testing
2. Or change the `creatorId` to match your test user's UID
