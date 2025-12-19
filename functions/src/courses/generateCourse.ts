/**
 * Generate Course Cloud Function (2nd Gen)
 *
 * Creates a new course using the AI agent pipeline:
 * 1. Teacher agent generates content
 * 2. Headmaster agent validates
 * 3. Inspector agent adds cross-references
 */

import { onCall, HttpsError } from 'firebase-functions/v2/https';
import * as admin from 'firebase-admin';
import { collections, storage } from '../utils/firestore';
import { GenerateCourseInput, CourseDocument } from '../types/course';
import { runTeacherAgent } from '../agents/teacherAgent';
import { runHeadmasterAgent } from '../agents/headmasterAgent';
import { runInspectorAgent, insertCrossReferences } from '../agents/inspectorAgent';

/**
 * Validates the input for course generation.
 */
function validateInput(data: unknown): GenerateCourseInput {
  const input = data as Record<string, unknown>;

  if (!input.topic || typeof input.topic !== 'string') {
    throw new HttpsError('invalid-argument', 'Topic is required');
  }

  if (input.topic.length < 10 || input.topic.length > 500) {
    throw new HttpsError(
      'invalid-argument',
      'Topic must be between 10 and 500 characters'
    );
  }

  const level = input.level as number;
  if (!level || ![1, 2, 3, 4].includes(level)) {
    throw new HttpsError(
      'invalid-argument',
      'Level must be 1, 2, 3, or 4'
    );
  }

  const duration = input.sessionDurationMinutes as number;
  if (!duration || duration < 5 || duration > 60) {
    throw new HttpsError(
      'invalid-argument',
      'Session duration must be between 5 and 60 minutes'
    );
  }

  return {
    topic: input.topic,
    level: level as 1 | 2 | 3 | 4,
    sessionDurationMinutes: duration,
  };
}

/**
 * Callable function to generate a new course.
 */
export const generateCourse = onCall(
  {
    region: 'europe-west1',
    timeoutSeconds: 540, // 9 minutes for long AI generation
    memory: '1GiB',
    invoker: 'public', // Allow unauthenticated Cloud Run access (Firebase Auth handled separately)
  },
  async (request) => {
    // Verify authentication
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Must be logged in');
    }

    const userId = request.auth.uid;

    // Validate input
    const input = validateInput(request.data);

    // Create initial course document
    const now = admin.firestore.Timestamp.now();
    const courseRef = collections.courses.doc();
    const courseId = courseRef.id;
    const contentPath = `courses/${courseId}/content.md`;

    const initialCourse: CourseDocument = {
      creatorId: userId,
      title: `Learning: ${input.topic.slice(0, 50)}...`,
      topic: input.topic,
      level: input.level,
      sessionDurationMinutes: input.sessionDurationMinutes,
      contentPath,
      backgroundImage: null,
      isPublic: false,
      status: 'generating',
      totalSessions: 0,
      examQuestionCount: 0,
      averageRating: null,
      reviewCount: 0,
      createdAt: now,
      updatedAt: now,
    };

    await courseRef.set(initialCourse);

    // Run agent pipeline in background (async)
    // This allows the function to return quickly while generation continues
    runAgentPipeline(courseId, courseRef, contentPath, input).catch((error) => {
      console.error('Agent pipeline failed:', error);
      // Update course status to failed
      courseRef.update({
        status: 'failed',
        updatedAt: admin.firestore.Timestamp.now(),
      });
    });

    return {
      courseId,
      status: 'generating',
    };
  }
);

/**
 * Runs the full agent pipeline for course generation.
 */
async function runAgentPipeline(
  courseId: string,
  courseRef: admin.firestore.DocumentReference,
  contentPath: string,
  input: GenerateCourseInput
): Promise<void> {
  // Step 1: Teacher generates content
  console.log(`[${courseId}] Running Teacher agent...`);
  const teacherResult = await runTeacherAgent(input);

  if (!teacherResult.success || !teacherResult.content || !teacherResult.markdown) {
    throw new Error(`Teacher agent failed: ${teacherResult.error}`);
  }

  // Update status to validating
  await courseRef.update({
    status: 'validating',
    title: teacherResult.content.title,
    totalSessions: teacherResult.content.sessions.length,
    examQuestionCount: teacherResult.content.exam.questions.length,
    updatedAt: admin.firestore.Timestamp.now(),
  });

  // Step 2: Headmaster validates
  console.log(`[${courseId}] Running Headmaster agent...`);
  const headmasterResult = await runHeadmasterAgent(teacherResult.content);

  if (!headmasterResult.valid) {
    console.warn(`[${courseId}] Validation issues:`, headmasterResult.issues);
    // For MVP, we continue even with issues but log them
    // In production, could retry or fail
  }

  // Step 3: Inspector adds cross-references
  console.log(`[${courseId}] Running Inspector agent...`);
  const inspectorResult = await runInspectorAgent(teacherResult.content, courseId);

  // Insert cross-references into markdown
  let finalMarkdown = teacherResult.markdown;
  if (inspectorResult.crossReferences.length > 0) {
    finalMarkdown = insertCrossReferences(finalMarkdown, inspectorResult.crossReferences);
    console.log(
      `[${courseId}] Added ${inspectorResult.crossReferences.length} cross-references`
    );
  }

  // Step 4: Save content to Storage
  console.log(`[${courseId}] Saving content to Storage...`);
  const file = storage.file(contentPath);
  await file.save(finalMarkdown, {
    contentType: 'text/markdown',
    metadata: {
      courseId,
      generatedAt: new Date().toISOString(),
    },
  });

  // Step 5: Update course status to ready
  await courseRef.update({
    status: 'ready',
    updatedAt: admin.firestore.Timestamp.now(),
  });

  console.log(`[${courseId}] Course generation complete!`);
}
