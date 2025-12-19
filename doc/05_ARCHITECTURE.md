# 05 Architecture

## Overview

Egopedia uses a serverless architecture built on Firebase and Google Cloud Platform. The mobile app (Flutter) communicates with Firebase services directly for data and authentication, with Cloud Functions handling AI agent orchestration for course generation.

## Architecture diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     MOBILE APP (Flutter)                     │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────────┐│
│  │  Course  │ │  Course  │ │  User    │ │  Progress/Exam   ││
│  │  Browser │ │  Creator │ │  Profile │ │  Tracker         ││
│  └──────────┘ └──────────┘ └──────────┘ └──────────────────┘│
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    FIREBASE SERVICES                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │ Firebase     │  │  Firestore   │  │ Cloud Storage    │  │
│  │ Auth         │  │  (Database)  │  │ (Images)         │  │
│  └──────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                   CLOUD FUNCTIONS (TypeScript)               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │                Course Generation Pipeline              │  │
│  │  ┌─────────┐    ┌───────────┐    ┌───────────┐       │  │
│  │  │ Teacher │───▶│ Headmaster│───▶│ Inspector │       │  │
│  │  │ Agent   │    │ Agent     │    │ Agent     │       │  │
│  │  └─────────┘    └───────────┘    └───────────┘       │  │
│  └──────────────────────────────────────────────────────┘  │
│                              │                               │
│                              ▼                               │
│  ┌──────────────────────────────────────────────────────┐  │
│  │                    LLM API (Claude)                    │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## System components

### Mobile application (Flutter)
- Cross-platform iOS and Android
- Direct connection to Firebase services
- Local state management with Riverpod or BLoC
- Markdown rendering for course content

### Firebase services
- **Firebase Auth**: Email/password and social login (Google, Apple)
- **Firestore**: Document database for courses, users, progress, reviews
- **Cloud Storage**: Course background images

### Cloud Functions
- **Course generation endpoint**: Orchestrates AI agent pipeline
- **TypeScript**: Type safety, good Firebase integration
- Callable functions invoked from Flutter app

### AI agent pipeline
- **Teacher agent**: Generates course markdown from user input
- **Headmaster agent**: Validates content structure and quality
- **Inspector agent**: Adds cross-references to related courses
- Direct LLM API calls (no RAG grounding in MVP)

## Data flow

### Course creation
1. User submits topic, level, session duration
2. Flutter calls Cloud Function
3. Teacher agent generates course content via LLM
4. Headmaster agent validates output
5. Inspector agent checks for cross-references
6. Course saved to Firestore
7. Flutter receives completion, displays course

### Course taking
1. Flutter reads course from Firestore
2. User progresses through sessions
3. Progress saved to Firestore in real-time
4. Exam completion recorded

## Security architecture

### Authentication
- Firebase Auth handles all authentication
- JWT tokens for API calls
- Social providers (Google, Apple) via Firebase

### Authorization
- Firestore security rules enforce access control
- Users can only modify their own data
- Public courses readable by all authenticated users

### Data protection
- HTTPS for all communications (Firebase default)
- Data encrypted at rest (Firebase default)
- No sensitive data beyond auth credentials

## Infrastructure

### Hosting
- Firebase Hosting (if web needed later)
- Cloud Functions auto-scale
- Firestore multi-region available

### Environments
- Development: Local emulators + dev Firebase project
- Production: Production Firebase project

### Scaling
- Serverless: auto-scales with demand
- Firestore scales automatically
- Cloud Functions scale per-request

## Performance considerations

### Optimization strategies
- Firestore offline persistence in Flutter
- Lazy loading of course lists
- Image optimization before upload
- Progress indicator during AI generation

### Bottlenecks
- AI generation time (mitigated with async + progress UI)
- Large course content (mitigated with pagination if needed)

## Technical risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| AI generation slow (30-60s) | Poor UX | Progress indicator, background processing, push notification |
| AI API costs | Budget overrun | Rate limiting, usage monitoring, cost alerts |
| AI output quality | Unusable courses | Headmaster validation, user feedback mechanism |
| Firebase vendor lock-in | Migration difficulty | Acceptable for MVP; data export available |

## Future enhancements

The architecture supports adding these capabilities later:
- RAG grounding for improved content quality
- MCP server integration for advanced agent capabilities
- Additional AI providers or models
- Caching layer for repeated similar requests
- Analytics and recommendation engine
