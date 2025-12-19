# 05C API specification

## Overview

Egopedia uses a hybrid API approach:
- **Direct Firestore access** from Flutter for CRUD operations (via Firebase SDK)
- **Cloud Functions** for complex operations (course generation, validation)

This minimizes backend code while enabling AI agent orchestration where needed.

## Authentication

Firebase Authentication handles all auth flows:
- Email/password registration and login
- Google Sign-In
- Apple Sign-In

Flutter uses Firebase Auth SDK directly. No custom auth endpoints needed.

**Auth state** is managed by Firebase SDK and automatically included in Firestore and Cloud Function requests.

## Direct Firestore operations (Flutter SDK)

### Users

| Operation | Method | Description |
|-----------|--------|-------------|
| Get profile | `users/{uid}.get()` | Get current user profile |
| Update profile | `users/{uid}.update()` | Update display name, photo, preferences |
| Delete account | Cloud Function | Triggers cleanup of user data |

### Courses

| Operation | Method | Description |
|-----------|--------|-------------|
| List my courses | `courses.where('creatorId', '==', uid)` | User's created courses |
| List public courses | `courses.where('isPublic', '==', true).where('status', '==', 'ready')` | Browse public courses |
| Get course | `courses/{id}.get()` | Get course metadata |
| Update course | `courses/{id}.update()` | Update title, visibility, background |
| Delete course | `courses/{id}.update({status: 'deleted'})` | Soft delete |

### Course content (Cloud Storage)

| Operation | Method | Description |
|-----------|--------|-------------|
| Get content | `storage.ref('courses/{id}/content.md').getDownloadURL()` | Download markdown |
| Upload image | `storage.ref('courses/{id}/background.jpg').putFile()` | Custom background |

### Progress

| Operation | Method | Description |
|-----------|--------|-------------|
| Get progress | `users/{uid}/progress/{courseId}.get()` | Get user's progress |
| Update progress | `users/{uid}/progress/{courseId}.set()` | Save progress |
| List in-progress | `users/{uid}/progress.where('completedAt', '==', null)` | Ongoing courses |
| List completed | `users/{uid}/progress.where('completedAt', '!=', null)` | Finished courses |

### Reviews

| Operation | Method | Description |
|-----------|--------|-------------|
| List reviews | `courses/{id}/reviews.orderBy('createdAt', 'desc')` | Course reviews |
| Add review | `courses/{id}/reviews.add()` | Create review |
| Update review | `courses/{id}/reviews/{reviewId}.update()` | Edit own review |
| Delete review | `courses/{id}/reviews/{reviewId}.delete()` | Remove own review |

## Cloud Functions

### generateCourse

Creates a new course using AI agent pipeline.

**Type**: Callable function

**Request**:
```typescript
{
  topic: string;           // What user wants to learn
  level: 1 | 2 | 3 | 4;   // Difficulty level
  sessionDurationMinutes: number;  // Target session length
}
```

**Response**:
```typescript
{
  courseId: string;        // Created course ID
  status: 'generating';    // Initial status
}
```

**Process**:
1. Validate input
2. Create course document with status `generating`
3. Return immediately (async generation)
4. Background: Teacher agent generates content
5. Background: Headmaster agent validates
6. Background: Inspector agent adds cross-references
7. Update status to `ready` or `failed`
8. Send push notification when complete

**Errors**:
| Code | Message |
|------|---------|
| `invalid-argument` | Invalid topic, level, or duration |
| `unauthenticated` | User not logged in |
| `resource-exhausted` | Rate limit exceeded |

### regenerateCourse

Regenerates a failed course.

**Type**: Callable function

**Request**:
```typescript
{
  courseId: string;
}
```

**Response**:
```typescript
{
  status: 'generating';
}
```

### deleteAccount

Deletes user account and all associated data.

**Type**: Callable function

**Request**: None (uses auth context)

**Response**:
```typescript
{
  success: true;
}
```

**Process**:
1. Mark all user's courses as `deleted`
2. Delete user's progress subcollection
3. Remove user's reviews (or anonymize)
4. Delete user document
5. Delete Firebase Auth account

### updateCourseRating

Updates cached average rating when review is added/modified/deleted.

**Type**: Firestore trigger (onWrite to reviews subcollection)

**Process**:
1. Recalculate average rating
2. Update course document `averageRating` and `reviewCount`

## Error handling

### Error response format

Cloud Functions return errors using Firebase's built-in format:

```typescript
throw new functions.https.HttpsError(
  'invalid-argument',
  'Topic must be at least 10 characters',
  { field: 'topic', minLength: 10 }
);
```

Client receives:
```typescript
{
  code: 'invalid-argument',
  message: 'Topic must be at least 10 characters',
  details: { field: 'topic', minLength: 10 }
}
```

### Error codes

| Code | HTTP | Usage |
|------|------|-------|
| `ok` | 200 | Success |
| `invalid-argument` | 400 | Validation error |
| `unauthenticated` | 401 | Not logged in |
| `permission-denied` | 403 | Not authorized |
| `not-found` | 404 | Resource not found |
| `already-exists` | 409 | Duplicate |
| `resource-exhausted` | 429 | Rate limited |
| `internal` | 500 | Server error |
| `unavailable` | 503 | Service unavailable |

## Rate limiting

| Operation | Limit | Window |
|-----------|-------|--------|
| generateCourse | 5 | per hour per user |
| regenerateCourse | 3 | per hour per course |
| Firestore reads | 50,000 | per day (Firebase free tier) |
| Firestore writes | 20,000 | per day (Firebase free tier) |

Rate limiting implemented via:
- Firebase Security Rules (basic)
- Cloud Function logic (advanced)

## Validation rules

### generateCourse input

| Field | Rules |
|-------|-------|
| topic | Required, string, 10-500 characters |
| level | Required, integer, 1-4 |
| sessionDurationMinutes | Required, integer, 5-60 |

### Course updates

| Field | Rules |
|-------|-------|
| title | String, 1-200 characters |
| isPublic | Boolean |
| backgroundImage | String (URL) or null |

### Review

| Field | Rules |
|-------|-------|
| rating | Required, integer, 1-5 |
| text | Optional, string, max 1000 characters |

## Real-time updates

Firestore provides real-time listeners out of the box:

```dart
// Listen to course status changes
FirebaseFirestore.instance
  .collection('courses')
  .doc(courseId)
  .snapshots()
  .listen((snapshot) {
    final status = snapshot.data()?['status'];
    if (status == 'ready') {
      // Course generation complete
    }
  });
```

No custom WebSocket implementation needed.

## Push notifications

Firebase Cloud Messaging (FCM) for:
- Course generation complete
- Course generation failed

Triggered from Cloud Functions after agent pipeline completes.

## API versioning

Not applicable for MVP:
- Cloud Functions are versioned by deployment
- Firestore schema changes handled via migration logic
- Breaking changes rare with direct SDK access

Future consideration: Version Cloud Functions if public API needed.
