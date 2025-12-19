# 05D Code organization

## Overview

Egopedia consists of two codebases:
1. **Flutter mobile app** - Cross-platform iOS/Android
2. **Firebase Cloud Functions** - Backend logic (TypeScript)

Both live in the same repository for simplicity.

## Root directory structure

```
egopedia/
├── app/                      # Flutter mobile application
├── functions/                # Firebase Cloud Functions
├── firebase/                 # Firebase configuration
│   ├── firestore.rules       # Security rules
│   ├── firestore.indexes.json
│   └── storage.rules
├── doc/                      # Project documentation (this system)
│   ├── internal/             # Claude's working notes
│   └── *.md                  # Project docs
├── .github/                  # GitHub Actions workflows
│   └── workflows/
├── .firebaserc               # Firebase project aliases
├── firebase.json             # Firebase configuration
├── .gitignore
├── CLAUDE.md                 # Claude session continuity
└── README.md                 # Project overview and setup
```

## Flutter app structure

```
app/
├── android/                  # Android-specific code
├── ios/                      # iOS-specific code
├── lib/                      # Dart source code
│   ├── main.dart             # App entry point
│   ├── app.dart              # App widget and routing setup
│   │
│   ├── config/               # Configuration
│   │   ├── firebase_options.dart  # Generated Firebase config
│   │   ├── theme.dart        # App theme (colors, typography)
│   │   └── routes.dart       # Route definitions
│   │
│   ├── models/               # Data models
│   │   ├── user.dart
│   │   ├── course.dart
│   │   ├── progress.dart
│   │   └── review.dart
│   │
│   ├── services/             # Business logic and Firebase access
│   │   ├── auth_service.dart
│   │   ├── course_service.dart
│   │   ├── progress_service.dart
│   │   ├── review_service.dart
│   │   └── storage_service.dart
│   │
│   ├── providers/            # State management (Riverpod)
│   │   ├── auth_provider.dart
│   │   ├── courses_provider.dart
│   │   ├── progress_provider.dart
│   │   └── theme_provider.dart
│   │
│   ├── screens/              # Full-screen pages
│   │   ├── home/
│   │   │   ├── home_screen.dart
│   │   │   └── widgets/
│   │   ├── course/
│   │   │   ├── course_detail_screen.dart
│   │   │   ├── course_session_screen.dart
│   │   │   ├── course_exam_screen.dart
│   │   │   └── widgets/
│   │   ├── create/
│   │   │   ├── create_course_screen.dart
│   │   │   └── widgets/
│   │   ├── profile/
│   │   │   ├── profile_screen.dart
│   │   │   └── widgets/
│   │   └── auth/
│   │       ├── login_screen.dart
│   │       ├── register_screen.dart
│   │       └── widgets/
│   │
│   ├── widgets/              # Reusable components
│   │   ├── common/           # Generic UI components
│   │   │   ├── loading_indicator.dart
│   │   │   ├── error_view.dart
│   │   │   ├── primary_button.dart
│   │   │   └── gradient_background.dart
│   │   ├── course/           # Course-related widgets
│   │   │   ├── course_card.dart
│   │   │   ├── course_list.dart
│   │   │   ├── session_content.dart
│   │   │   ├── question_widget.dart
│   │   │   └── progress_indicator.dart
│   │   └── markdown/         # Markdown rendering
│   │       ├── course_markdown.dart
│   │       └── egopedia_link_handler.dart
│   │
│   ├── utils/                # Utility functions
│   │   ├── validators.dart
│   │   ├── formatters.dart
│   │   └── constants.dart
│   │
│   └── l10n/                 # Internationalization
│       ├── app_en.arb
│       └── app_localizations.dart
│
├── test/                     # Tests
│   ├── unit/
│   ├── widget/
│   └── integration/
│
├── pubspec.yaml              # Dependencies
├── analysis_options.yaml     # Lint rules
└── README.md
```

## Cloud Functions structure

```
functions/
├── src/
│   ├── index.ts              # Function exports
│   │
│   ├── courses/              # Course-related functions
│   │   ├── generateCourse.ts
│   │   ├── regenerateCourse.ts
│   │   └── onCourseDelete.ts
│   │
│   ├── agents/               # AI agent implementations
│   │   ├── teacherAgent.ts
│   │   ├── headmasterAgent.ts
│   │   ├── inspectorAgent.ts
│   │   └── types.ts
│   │
│   ├── reviews/              # Review triggers
│   │   └── updateCourseRating.ts
│   │
│   ├── users/                # User-related functions
│   │   └── deleteAccount.ts
│   │
│   ├── utils/                # Shared utilities
│   │   ├── firestore.ts
│   │   ├── storage.ts
│   │   ├── llm.ts            # LLM API client
│   │   └── validation.ts
│   │
│   └── types/                # TypeScript types
│       ├── course.ts
│       ├── user.ts
│       └── agent.ts
│
├── package.json
├── tsconfig.json
├── .eslintrc.js
└── README.md
```

## Naming conventions

### Dart (Flutter)

| Type | Convention | Example |
|------|------------|---------|
| Files | snake_case | `course_service.dart` |
| Classes | PascalCase | `CourseService` |
| Variables/functions | camelCase | `getCourses()` |
| Constants | lowerCamelCase | `defaultSessionDuration` |
| Private | underscore prefix | `_privateMethod()` |

### TypeScript (Functions)

| Type | Convention | Example |
|------|------------|---------|
| Files | camelCase | `generateCourse.ts` |
| Classes | PascalCase | `TeacherAgent` |
| Functions | camelCase | `generateCourse()` |
| Interfaces | PascalCase | `CourseInput` |
| Constants | UPPER_SNAKE_CASE | `MAX_RETRIES` |

## State management (Riverpod)

```dart
// Provider organization
providers/
├── auth_provider.dart        # User authentication state
├── courses_provider.dart     # Course list and current course
├── progress_provider.dart    # User progress across courses
└── theme_provider.dart       # Theme preferences
```

**Provider pattern**:
```dart
// Simple state
final themeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

// Async data
final coursesProvider = FutureProvider.family<Course, String>((ref, id) {
  return ref.read(courseServiceProvider).getCourse(id);
});

// Notifier for complex state
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});
```

## Screen and widget organization

Each screen has its own folder with screen file and local widgets:

```dart
screens/course/
├── course_detail_screen.dart  # Main screen widget
└── widgets/
    ├── course_header.dart     # Screen-specific widgets
    ├── session_list.dart
    └── review_section.dart
```

Reusable widgets go in `widgets/` at lib level.

## Import organization

**Order** (enforced by linter):
1. Dart SDK imports
2. Flutter imports
3. Package imports
4. Project imports (relative or absolute)

**Path aliases** in Flutter not commonly used; use relative imports:
```dart
// Within same feature
import 'widgets/course_header.dart';

// Cross-feature
import '../../services/course_service.dart';

// Or use package imports
import 'package:egopedia/services/course_service.dart';
```

## Configuration files

### Flutter (pubspec.yaml)
```yaml
name: egopedia
description: AI-powered learning app
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^2.0.0
  firebase_auth: ^4.0.0
  cloud_firestore: ^4.0.0
  firebase_storage: ^11.0.0
  flutter_riverpod: ^2.0.0
  go_router: ^12.0.0
  flutter_markdown: ^0.6.0
  google_fonts: ^6.0.0
  # ... more dependencies

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
```

### Cloud Functions (package.json)
```json
{
  "name": "egopedia-functions",
  "scripts": {
    "build": "tsc",
    "serve": "npm run build && firebase emulators:start --only functions",
    "shell": "npm run build && firebase functions:shell",
    "deploy": "firebase deploy --only functions",
    "lint": "eslint src/"
  },
  "engines": {
    "node": "18"
  },
  "dependencies": {
    "firebase-admin": "^11.0.0",
    "firebase-functions": "^4.0.0"
  },
  "devDependencies": {
    "typescript": "^5.0.0",
    "@typescript-eslint/eslint-plugin": "^6.0.0",
    "@typescript-eslint/parser": "^6.0.0",
    "eslint": "^8.0.0"
  }
}
```

## Testing organization

### Flutter tests
```
test/
├── unit/                     # Pure Dart logic tests
│   ├── models/
│   └── utils/
├── widget/                   # Widget tests
│   ├── screens/
│   └── widgets/
└── integration/              # Full app tests
    └── flows/
```

### Cloud Functions tests
```
functions/
├── src/
└── test/                     # Jest tests
    ├── agents/
    └── utils/
```

## Environment configuration

### Flutter
- Firebase config generated via FlutterFire CLI
- Environment-specific via build flavors (dev, prod)
- Secrets in Firebase project settings

### Cloud Functions
- Environment variables via Firebase functions config
- `.env` for local development (not committed)
- Secrets in Google Cloud Secret Manager

## Git workflow

**Branch naming**:
- `main` - production
- `develop` - development
- `feature/description` - features
- `fix/description` - bug fixes

**Commit format**:
```
type(scope): description

feat(course): add course generation
fix(auth): handle expired tokens
docs(readme): update setup instructions
```
