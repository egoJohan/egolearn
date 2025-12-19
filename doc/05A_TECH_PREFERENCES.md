# 05A Technology preferences

## Specified technologies

### Mobile framework
- **Flutter** (Dart) - specified requirement
- Cross-platform iOS and Android from single codebase

### Backend platform
- **Firebase** - preferred for rapid development
  - Firestore for database
  - Firebase Authentication
  - Cloud Functions for backend logic

### Cloud platform
- **Google Cloud Platform** - aligns with Firebase choice
  - Firebase services
  - Cloud Run for additional backend services if needed
  - Cloud Storage for images

## Team expertise

### Languages
- Dart/Flutter for mobile
- Backend: flexible, will use what suits best (TypeScript recommended for Firebase Functions)

### Learning capacity
- Open to learning new technologies as needed
- Priority on using appropriate tools over familiarity

## Development environment

### IDEs
- VS Code (primary)
- Android Studio (Flutter development, emulators)

### CI/CD
- Firebase/GCP Cloud Build
- Firebase App Distribution for testing

## Budget considerations

- Low budget: prefer Firebase free tier / Blaze (pay-as-you-go)
- AI/LLM costs will be primary expense
- Minimize infrastructure overhead

## Technology summary

### Must use
- Flutter (mobile)
- Firebase (backend)
- Google Cloud Platform

### Recommended based on requirements
- TypeScript for Cloud Functions (type safety, better tooling)
- Firestore for NoSQL document storage (fits course data model)
- Firebase Auth (email/password + Google + Apple sign-in)
- Cloud Storage (course images)

### AI/MCP integration
- MCP-enabled agents for course generation
- RAG server for grounding (implementation TBD based on available options)
- Claude API or similar for LLM capabilities

### To be determined
- Specific AI/LLM provider for agents
- RAG infrastructure setup
- MCP server implementation approach
