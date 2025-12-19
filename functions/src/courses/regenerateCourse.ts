/**
 * Regenerate Course Cloud Function (2nd Gen)
 *
 * Regenerates a failed course using the original parameters.
 */

import { onCall, HttpsError } from 'firebase-functions/v2/https';
import * as admin from 'firebase-admin';
import { collections, storage } from '../utils/firestore';
import { GenerateCourseInput } from '../types/course';
import { runTeacherAgent } from '../agents/teacherAgent';
import { runHeadmasterAgent } from '../agents/headmasterAgent';
import { runInspectorAgent, insertCrossReferences } from '../agents/inspectorAgent';

/**
 * Callable function to regenerate a failed course.
 */
export const regenerateCourse = onCall(
  {
    region: 'europe-west1',
    timeoutSeconds: 540,
    memory: '1GiB',
    invoker: 'public',
  },
  async (request) => {
    // Verify authentication
    if (!request.auth) {
      throw new HttpsError('unauthenticated', 'Must be logged in');
    }

    const userId = request.auth.uid;
    const courseId = request.data?.courseId as string;

    if (!courseId) {
      throw new HttpsError('invalid-argument', 'Course ID is required');
    }

    // Get course and verify ownership
    const courseRef = collections.courses.doc(courseId);
    const courseDoc = await courseRef.get();

    if (!courseDoc.exists) {
      throw new HttpsError('not-found', 'Course not found');
    }

    const course = courseDoc.data()!;

    if (course.creatorId !== userId) {
      throw new HttpsError('permission-denied', 'Not your course');
    }

    if (course.status !== 'failed') {
      throw new HttpsError(
        'failed-precondition',
        'Can only regenerate failed courses'
      );
    }

    // Reset status to generating
    await courseRef.update({
      status: 'generating',
      updatedAt: admin.firestore.Timestamp.now(),
    });

    // Extract original input parameters
    const input: GenerateCourseInput = {
      topic: course.topic,
      level: course.level as 1 | 2 | 3 | 4,
      sessionDurationMinutes: course.sessionDurationMinutes,
    };

    // Run agent pipeline in background
    runAgentPipeline(courseId, courseRef, course.contentPath, input).catch((error) => {
      console.error('Regeneration pipeline failed:', error);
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
 * Runs the full agent pipeline for course regeneration.
 */
async function runAgentPipeline(
  courseId: string,
  courseRef: admin.firestore.DocumentReference,
  contentPath: string,
  input: GenerateCourseInput
): Promise<void> {
  // Step 1: Teacher generates content
  console.log(`[${courseId}] Regenerating - Running Teacher agent...`);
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
  console.log(`[${courseId}] Regenerating - Running Headmaster agent...`);
  const headmasterResult = await runHeadmasterAgent(teacherResult.content);

  if (!headmasterResult.valid) {
    console.warn(`[${courseId}] Validation issues:`, headmasterResult.issues);
  }

  // Step 3: Inspector adds cross-references
  console.log(`[${courseId}] Regenerating - Running Inspector agent...`);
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
  console.log(`[${courseId}] Saving regenerated content to Storage...`);
  const file = storage.file(contentPath);
  await file.save(finalMarkdown, {
    contentType: 'text/markdown',
    metadata: {
      courseId,
      regeneratedAt: new Date().toISOString(),
    },
  });

  // Step 5: Update course status to ready
  await courseRef.update({
    status: 'ready',
    updatedAt: admin.firestore.Timestamp.now(),
  });

  console.log(`[${courseId}] Course regeneration complete!`);
}
