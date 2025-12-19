# 04 Requirements

## Functional requirements

### Core features (must-have)

#### Course creation
- User can create a new course by providing:
  - Topic (free text describing what they want to learn)
  - Starting level (1-4 scale for difficulty matching)
  - Session duration (e.g., 15 minutes per session)
- AI "teacher" agent generates course content using RAG grounding
- AI "headmaster" agent validates content quality and specification compliance
- AI "inspector" agent adds cross-references to related courses

#### Course content structure
- Course material stored as markdown
- Level 1 headings (`#`) define sessions/phases
- Each session ends with validation questions
- Questions are multiple choice format (select correct answers, identify incorrect option, etc.)
- Teacher instructions can be embedded in `[]` brackets
- Final exam at course completion for comprehensive validation

#### Course management
- Home screen showing all courses with filtering
- Create new course flow
- Ongoing courses section (in progress)
- Finished courses section (completed)
- Edit course title
- Course background image (default: gradient, customizable)

#### Course taking
- Read session content at own pace
- Answer validation questions at session end
- Progress tracking across sessions
- Final exam completion

#### Social features
- Course ratings (1-5 stars)
- Written reviews
- Public course visibility (optional)
- Browse public courses created by others

### Nice-to-have features
- Push notifications for learning reminders
- Progress statistics and insights
- Course sharing via link
- Bookmarking courses

### Explicitly excluded features
- Offline mode / downloadable courses
- Web version (mobile only for MVP)

## Data requirements

### Data to capture
- User profiles (auth info, preferences)
- Courses (metadata, content, creator)
- Course progress per user
- Validation question answers
- Exam results
- Ratings and reviews

### Data retention
- User data: retained while account exists
- Course content: indefinite (as long as creator maintains)
- Progress data: indefinite
- Deleted accounts: 30-day grace period then permanent deletion

### Data deletion
- Users can delete their account
- Users can delete their created courses
- GDPR-compliant data export on request

## Performance requirements

### Response times
- App launch: < 3 seconds
- Course content load: < 2 seconds
- AI course generation: < 60 seconds with progress indication

### Scale
- MVP: support dozens to hundreds of concurrent users
- Architecture should allow scaling without major rewrites

### Availability
- Best effort uptime for MVP
- Target 99% availability as user base grows

## Security requirements

### Authentication
- Email/password authentication
- Social login (Google, Apple)
- Secure session management

### Authorization
- Users own their created courses
- Courses are private by default
- Optional public sharing
- Only course owner can edit/delete

### Data protection
- Passwords hashed (never stored plain)
- HTTPS for all communications
- Data encrypted at rest
- No compliance requirements for MVP (no health/financial data)

## Integration requirements

### APIs consumed
- AI/LLM service for course generation (MCP-enabled agents)
- RAG server for grounding guidelines
- Authentication providers (Google, Apple OAuth)
- Cloud storage for images

### APIs provided
- None for MVP (mobile app only, no external API)

## User experience requirements

### Platforms
- iOS (primary)
- Android (primary)
- Tablet support (secondary)

### Design
- Modern Flutter UI
- Typography: Bebas Neue for headings, Roboto for body
- Clean, focused reading experience for course content

### Accessibility
- Basic accessibility support
- Readable font sizes
- Sufficient color contrast

### Internationalization
- Multi-language support architecture (i18n ready)
- Initial language: English
- Easy to add additional languages

## Business rules

### Course creation
- Courses must have a topic, level, and session duration
- Generated content must pass headmaster validation
- Inspector adds cross-references if relevant courses exist

### Course taking
- Must complete session questions to progress
- Must complete all sessions before final exam
- Exam requires passing score (threshold TBD)

### Ratings and reviews
- Only users who have taken a course can rate it
- One rating per user per course (can update)
- Reviews are public

### User permissions
- Users can only edit/delete their own courses
- Users can make their courses public or private
- Public courses can be taken by anyone

## Non-functional requirements

### Scalability
- Stateless backend design
- Database can be scaled independently
- AI agent calls can be queued/async

### Maintainability
- Clean code architecture
- Documentation for key decisions
- Modular feature structure

### Monitoring
- Error tracking for crashes
- Basic usage analytics
- AI generation success/failure rates

## Constraints

### Budget
- Low budget: prefer managed services with free tiers
- Minimize infrastructure costs
- Use cost-effective AI providers

### Team
- Solo developer assumed
- Architecture should be manageable by one person

### Technology
- Flutter for mobile (specified)
- MCP for AI agent integration
- RAG for content grounding
