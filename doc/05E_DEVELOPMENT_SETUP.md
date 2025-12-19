# 05E Development setup

## Prerequisites

### Required installations

| Tool | Version | Check command | Install |
|------|---------|---------------|---------|
| Flutter | 3.16+ | `flutter --version` | [flutter.dev](https://flutter.dev) |
| Dart | 3.2+ | `dart --version` | Included with Flutter |
| Node.js | 18+ | `node --version` | [nodejs.org](https://nodejs.org) |
| npm | 9+ | `npm --version` | Included with Node.js |
| Git | 2+ | `git --version` | [git-scm.com](https://git-scm.com) |
| Firebase CLI | 12+ | `firebase --version` | `npm install -g firebase-tools` |
| FlutterFire CLI | latest | `flutterfire --version` | `dart pub global activate flutterfire_cli` |

### Recommended tools

- **VS Code** with extensions:
  - Dart
  - Flutter
  - Firebase Explorer
  - ESLint
  - Prettier
- **Android Studio** (for emulators and Flutter setup)
- **Xcode** (macOS only, for iOS development)

## Initial setup

### 1. Clone repository

```bash
git clone <repository-url>
cd egopedia
```

### 2. Set up Firebase project

```bash
# Login to Firebase
firebase login

# Create new Firebase project (or use existing)
# Go to https://console.firebase.google.com
# Create project named "egopedia" (or similar)

# Enable services in Firebase Console:
# - Authentication (Email/Password, Google, Apple)
# - Cloud Firestore
# - Cloud Storage
# - Cloud Functions (requires Blaze plan for external API calls)
```

### 3. Configure Flutter app

```bash
cd app

# Install dependencies
flutter pub get

# Configure Firebase for Flutter
flutterfire configure --project=your-firebase-project-id

# This generates lib/firebase_options.dart
```

### 4. Set up Cloud Functions

```bash
cd ../functions

# Install dependencies
npm install

# Copy environment template
cp .env.example .env

# Edit .env with your API keys (see Environment Variables below)
```

### 5. Start Firebase emulators (local development)

```bash
# From project root
firebase emulators:start

# This starts:
# - Firestore emulator on localhost:8080
# - Auth emulator on localhost:9099
# - Functions emulator on localhost:5001
# - Storage emulator on localhost:9199
```

### 6. Run Flutter app

```bash
cd app

# Start iOS simulator or Android emulator first

# Run app
flutter run

# Or specify device
flutter run -d chrome    # Web (for testing only)
flutter run -d ios       # iOS simulator
flutter run -d android   # Android emulator
```

## Environment variables

### Cloud Functions (.env)

```bash
# functions/.env

# ======================
# REQUIRED
# ======================

# LLM API for course generation
# Get from: https://console.anthropic.com
ANTHROPIC_API_KEY=sk-ant-...

# ======================
# OPTIONAL (for production)
# ======================

# Firebase Admin SDK (auto-configured in Firebase environment)
# FIREBASE_PROJECT_ID=your-project-id

# Logging level
LOG_LEVEL=debug
```

### Flutter app

Firebase configuration is handled automatically by FlutterFire CLI. No manual `.env` needed for Flutter.

For local development with emulators, the app auto-detects and connects to local services.

## Firebase emulator setup

### firebase.json

```json
{
  "emulators": {
    "auth": {
      "port": 9099
    },
    "firestore": {
      "port": 8080
    },
    "functions": {
      "port": 5001
    },
    "storage": {
      "port": 9199
    },
    "ui": {
      "enabled": true,
      "port": 4000
    }
  },
  "firestore": {
    "rules": "firebase/firestore.rules",
    "indexes": "firebase/firestore.indexes.json"
  },
  "storage": {
    "rules": "firebase/storage.rules"
  },
  "functions": {
    "source": "functions"
  }
}
```

### Connecting Flutter to emulators

In `app/lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Connect to emulators in debug mode
  if (kDebugMode) {
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    FirebaseStorage.instance.useStorageEmulator('localhost', 9199);
  }

  runApp(const EgopediaApp());
}
```

## IDE setup

### VS Code settings

Create `.vscode/settings.json`:

```json
{
  "editor.formatOnSave": true,
  "dart.flutterSdkPath": "<path-to-flutter-sdk>",
  "[dart]": {
    "editor.defaultFormatter": "Dart-Code.dart-code",
    "editor.formatOnSave": true,
    "editor.selectionHighlight": false,
    "editor.suggestSelection": "first",
    "editor.tabCompletion": "onlySnippets",
    "editor.wordBasedSuggestions": "off"
  },
  "[typescript]": {
    "editor.defaultFormatter": "esbenp.prettier-vscode"
  },
  "typescript.preferences.importModuleSpecifier": "relative"
}
```

### VS Code extensions

Create `.vscode/extensions.json`:

```json
{
  "recommendations": [
    "Dart-Code.dart-code",
    "Dart-Code.flutter",
    "toba.vsfire",
    "dbaeumer.vscode-eslint",
    "esbenp.prettier-vscode"
  ]
}
```

### VS Code launch configurations

Create `.vscode/launch.json`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Flutter (debug)",
      "type": "dart",
      "request": "launch",
      "program": "app/lib/main.dart"
    },
    {
      "name": "Flutter (profile)",
      "type": "dart",
      "request": "launch",
      "program": "app/lib/main.dart",
      "flutterMode": "profile"
    },
    {
      "name": "Flutter (release)",
      "type": "dart",
      "request": "launch",
      "program": "app/lib/main.dart",
      "flutterMode": "release"
    }
  ]
}
```

## Common commands

### Flutter app

```bash
cd app

# Development
flutter run                    # Run app
flutter run --release          # Run release build
flutter pub get                # Install dependencies
flutter pub upgrade            # Upgrade dependencies

# Testing
flutter test                   # Run all tests
flutter test test/unit/        # Run unit tests
flutter test --coverage        # Generate coverage

# Code quality
flutter analyze                # Static analysis
dart format .                  # Format code

# Build
flutter build apk              # Build Android APK
flutter build ios              # Build iOS (macOS only)
flutter build appbundle        # Build Android App Bundle
```

### Cloud Functions

```bash
cd functions

# Development
npm run build                  # Compile TypeScript
npm run serve                  # Start with emulators
npm run shell                  # Interactive shell

# Deployment
npm run deploy                 # Deploy to Firebase

# Testing
npm run test                   # Run tests
npm run lint                   # Lint code
```

### Firebase

```bash
# Emulators
firebase emulators:start       # Start all emulators
firebase emulators:start --only functions,firestore  # Specific emulators

# Deployment
firebase deploy                # Deploy everything
firebase deploy --only functions  # Deploy functions only
firebase deploy --only firestore:rules  # Deploy rules only

# Other
firebase projects:list         # List projects
firebase use <project-id>      # Switch project
```

## Troubleshooting

### Flutter issues

**"Flutter SDK not found"**
```bash
# Add Flutter to PATH
export PATH="$PATH:/path/to/flutter/bin"
# Or run: flutter doctor to diagnose
```

**"CocoaPods not installed" (iOS)**
```bash
sudo gem install cocoapods
cd app/ios && pod install
```

**"Gradle build failed" (Android)**
```bash
cd app/android
./gradlew clean
cd .. && flutter clean && flutter pub get
```

### Firebase issues

**"Permission denied" on emulator**
- Check `firestore.rules` allows the operation
- Ensure user is authenticated

**"Functions not updating"**
```bash
cd functions
npm run build
firebase emulators:start
```

**"Cannot connect to emulator"**
- Check emulator is running: `firebase emulators:start`
- Check ports are not in use
- Verify Flutter connects to correct ports

### General issues

**"Port already in use"**
```bash
# Find process using port
lsof -ti:8080
# Kill it
kill -9 <PID>
```

**"Dependencies out of sync"**
```bash
# Flutter
cd app && flutter clean && flutter pub get

# Functions
cd functions && rm -rf node_modules && npm install
```

## Verification checklist

After setup, verify everything works:

- [ ] `flutter doctor` shows no issues
- [ ] `firebase emulators:start` starts without errors
- [ ] Emulator UI accessible at http://localhost:4000
- [ ] Flutter app runs on simulator/emulator
- [ ] App connects to Firebase emulators (check emulator UI for activity)
- [ ] Can create test user in Auth emulator
- [ ] Can write/read from Firestore emulator
- [ ] Cloud Functions respond (check logs in emulator UI)

## Next steps after setup

1. **Explore the codebase**
   - Review `app/lib/` structure
   - Check `functions/src/` organization
   - Read existing code comments

2. **Run the app**
   - Create a test account
   - Try creating a course (if implemented)
   - Check Firebase emulator UI for data

3. **Make a small change**
   - Modify a text string
   - Verify hot reload works
   - Commit the change

4. **Start implementing**
   - Check `doc/internal/todo.md` for tasks
   - Pick a feature to implement
   - Write tests first (TDD)
