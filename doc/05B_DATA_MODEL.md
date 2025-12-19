# 05B Data model

## Overview

Data is stored in Firebase Firestore (document database) with course markdown content in Cloud Storage. This separation keeps Firestore documents small and allows efficient content delivery.

## Collections

### Users (`users/{userId}`)

User profile and preferences.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | string | PK, Firebase Auth UID | User identifier |
| email | string | not null | User email |
| displayName | string | not null | Display name |
| photoUrl | string | nullable | Profile photo URL |
| preferredLanguage | string | default: "en" | UI language preference |
| createdAt | timestamp | not null | Account creation |
| updatedAt | timestamp | not null | Last profile update |

### Courses (`courses/{courseId}`)

Course metadata and settings. Content stored separately in Cloud Storage.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | string | PK, auto-generated | Course identifier |
| creatorId | string | FK to users, not null | Course creator |
| title | string | not null, max 200 | Course title (editable) |
| topic | string | not null | Original user input |
| level | number | 1-4, not null | Difficulty level |
| moduleDurationMinutes | number | not null | Target module length |
| contentPath | string | not null | Cloud Storage path to markdown |
| backgroundImage | string | nullable | Storage URL or gradient code |
| isPublic | boolean | default: false | Visibility |
| status | string | enum, not null | Course status |
| totalModules | number | not null | Number of modules |
| examQuestionCount | number | not null | Number of exam questions |
| averageRating | number | nullable | Cached average (1-5) |
| reviewCount | number | default: 0 | Cached review count |
| createdAt | timestamp | not null | Creation time |
| updatedAt | timestamp | not null | Last update |

**Status enum values:**
- `generating` - AI teacher is creating content
- `validating` - Headmaster is validating
- `ready` - Course available for use
- `failed` - Generation failed
- `deleted` - Soft deleted by user (content preserved)

### Course content (Cloud Storage)

Stored at path: `courses/{courseId}/content.md`

Content is markdown with the following heading hierarchy:
- Level 1 heading (`#`) - Course title (one per file)
- Level 2 headings (`##`) - Module titles
- Level 3 headings (`###`) - Internal module section headings

Additional content:
- First paragraph after `#` course title = Course overview
- First paragraph after `##` module title (before first `###`) = Module overview
- Validation questions at end of each module
- Teacher instructions in `[]` brackets (not shown to user)
- Cross-references as markdown links: `[Related: Course Title](egopedia://course/{courseId})`
- Final exam section at end

**Example structure:**
```markdown
# Introduction to JavaScript

JavaScript is the programming language of the web. In this course you'll learn
the fundamentals of JavaScript programming.

## Module 1: Getting Started

Learn what JavaScript is and write your first line of code.

### What is JavaScript?

JavaScript is a programming language that makes websites interactive...

### Your First Code

```javascript
console.log("Hello, World!");
```

### Questions

1. What does JavaScript do?
   - [ ] Makes coffee
   - [x] Makes websites interactive
   - [ ] Designs graphics

## Module 2: Data Types

Explore the different types of data you can work with in JavaScript.

### Strings

Text wrapped in quotes...

### Numbers

Whole numbers or decimals...

## Exam

1. Comprehensive question...
   - [ ] Option A
   - [x] Option B
```

### Progress (`users/{userId}/progress/{courseId}`)

User's progress through a specific course.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| courseId | string | PK, FK to courses | Course reference |
| currentModule | number | default: 0 | Current module index |
| completedModules | array<number> | default: [] | Completed module indices |
| moduleAnswers | map | default: {} | Map of moduleIndex to answers |
| examStarted | boolean | default: false | Exam begun |
| examCompleted | boolean | default: false | Exam finished |
| examScore | number | nullable | Exam result percentage |
| examAnswers | array | default: [] | User's exam answers |
| startedAt | timestamp | not null | First access |
| lastAccessedAt | timestamp | not null | Most recent access |
| completedAt | timestamp | nullable | Course completion time |

### Reviews (`courses/{courseId}/reviews/{reviewId}`)

Course ratings and reviews.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | string | PK, auto-generated | Review identifier |
| userId | string | FK to users, not null | Reviewer |
| rating | number | 1-5, not null | Star rating |
| text | string | nullable, max 1000 | Review text |
| createdAt | timestamp | not null | Review creation |
| updatedAt | timestamp | not null | Last edit |

## Relationships

```
User (1) ──────< (N) Course         via creatorId
User (1) ──────< (N) Progress       subcollection under user
Course (1) ────< (N) Review         subcollection under course
Course (N) ────< (N) Course         cross-references via inline links
```

## Cross-reference implementation

Cross-references are embedded as markdown links in course content:

```markdown
[Related: Introduction to Python](egopedia://course/xyz789)
```

**Flutter rendering:**
- Parse markdown, detect `egopedia://course/{id}` links
- Render as tappable inline link
- On tap, navigate to referenced course
- If course is deleted/private, show "Course unavailable" message

**Inspector agent responsibility:**
- Scan existing public courses for related topics
- Insert appropriate markdown links into content
- Links point to course IDs, not titles (titles can change)

## Firestore indexes

| Collection | Fields | Purpose |
|------------|--------|---------|
| courses | (isPublic, status, createdAt DESC) | Public course listing |
| courses | (creatorId, status, createdAt DESC) | User's courses |
| courses | (isPublic, status, averageRating DESC) | Top rated courses |
| courses | (status) | Filter by status |

## Validation rules

| Entity | Field | Rule |
|--------|-------|------|
| Course | title | 1-200 characters |
| Course | level | integer 1-4 |
| Course | moduleDurationMinutes | integer > 0 |
| Review | rating | integer 1-5 |
| Review | text | max 1000 characters |

## Security rules summary

```
users/{userId}:
  - read: auth.uid == userId
  - write: auth.uid == userId

courses/{courseId}:
  - read: isPublic == true OR creatorId == auth.uid
  - create: auth != null
  - update: creatorId == auth.uid
  - delete: creatorId == auth.uid (sets status to 'deleted')

courses/{courseId}/reviews/{reviewId}:
  - read: course is readable
  - create: auth != null AND has taken course
  - update: userId == auth.uid
  - delete: userId == auth.uid

users/{userId}/progress/{courseId}:
  - read/write: auth.uid == userId
```

## Seed data

- No initial seed data required
- Sample courses can be generated via the app for testing
