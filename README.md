# Egopedia

AI-powered mobile learning app that generates personalized course material.

## Overview

Egopedia allows users to learn anything by generating personalized courses. Users specify:
- **Topic**: What they want to learn (free text)
- **Level**: Starting difficulty (1-4)
- **Duration**: Minutes per session

Three AI agents work together:
- **Teacher**: Generates course content
- **Headmaster**: Validates quality
- **Inspector**: Adds cross-references to related courses

## Project structure

```
egopedia/
├── app/                    # Flutter mobile application
├── functions/              # Firebase Cloud Functions
├── firebase/               # Firebase configuration (rules, indexes)
├── doc/                    # Project documentation
└── .github/                # CI/CD workflows
```

## Getting started

### Prerequisites

- Flutter 3.16+
- Node.js 18+
- Firebase CLI
- FlutterFire CLI

### Setup

1. **Clone and install**
   ```bash
   git clone <repository-url>
   cd egopedia
   ```

2. **Set up Firebase**
   ```bash
   firebase login
   # Create project at console.firebase.google.com
   # Enable: Authentication, Firestore, Storage, Functions
   ```

3. **Configure Flutter app**
   ```bash
   cd app
   flutter pub get
   flutterfire configure --project=egopedia-36a57
   ```

4. **Configure Cloud Functions**
   ```bash
   cd functions
   npm install
   cp .env.example .env
   ```

5. **Start emulators**
   ```bash
   # From project root
   firebase emulators:start
   ```

6. **Run app**
   ```bash
   cd app
   flutter run
   ```

## Documentation

See `doc/` folder for detailed documentation:
- Architecture: `doc/05_ARCHITECTURE.md`
- Data model: `doc/05B_DATA_MODEL.md`
- API: `doc/05C_API_SPECIFICATION.md`
- Setup: `doc/05E_DEVELOPMENT_SETUP.md`

## Tech stack

- **Mobile**: Flutter (Dart)
- **Backend**: Firebase (Firestore, Auth, Storage, Functions)
- **AI**: Google Vertex AI (Gemini)
- **CI/CD**: GitHub Actions

## License

Private project.
