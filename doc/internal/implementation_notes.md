# Implementation notes

## Project summary

**Egopedia** is an AI-powered mobile learning app built with Flutter and Firebase. Users create courses by specifying a topic, difficulty level (1-4), and session duration. Three AI agents work together: Teacher (generates content), Headmaster (validates quality), and Inspector (adds cross-references). Courses are structured markdown with sessions, validation questions, and a final exam.

## Architectural decisions

### MVP simplification: No RAG grounding initially

**Decision**: Start with direct LLM API calls without RAG grounding.

**Rationale**:
- Top-to-bottom approach: get core functionality working first
- RAG adds complexity (vector DB, embeddings, retrieval logic)
- Can validate course quality with direct LLM before investing in RAG
- Easier to debug and iterate on prompts without RAG layer

**Future path**: If content quality needs improvement, add RAG grounding as enhancement. See `ideas.md` for implementation approach.

### Agent implementation: Cloud Functions with direct LLM calls

**Decision**: Implement agents as TypeScript functions calling LLM API directly.

**Rationale**:
- Simpler than full MCP server setup
- Sufficient for MVP agent orchestration
- Can upgrade to MCP later if needed

### Course content storage

**Decision**: Store markdown in Cloud Storage, reference from Firestore document.

**Rationale**:
- Keeps Firestore documents small
- Efficient content delivery
- Easy to update content independently

### Cross-references

**Decision**: Embed as markdown links with custom scheme `egopedia://course/{id}`.

**Rationale**:
- Inline with content, natural reading flow
- Flutter markdown renderer can handle custom link taps
- Links to course IDs (stable) not titles (can change)

### Soft delete

**Decision**: Add "deleted" status instead of hard delete.

**Rationale**:
- Preserve content for reference
- Can restore if needed
- Cross-references don't break

### State management: TBD (Riverpod or BLoC)

**Decision**: Choose during implementation based on preference.

**Options**:
- Riverpod: Modern, flexible, good for dependency injection
- BLoC: Battle-tested, clear separation, more boilerplate

---

## Technical risks log

| Date | Risk | Status | Notes |
|------|------|--------|-------|
| 2025-11-26 | AI generation time | Open | Plan for 30-60s generation, need good progress UI |
| 2025-11-26 | AI content quality | Open | Headmaster validation should catch major issues |
| 2025-11-26 | AI costs | Open | Monitor usage, set up billing alerts |

---

## Documentation complete

All 11 documents completed on 2025-11-26:
- Business foundation (01-04)
- Technical design (05, 05A-05E)
- Operations (06)

Implementation can begin immediately.
