/**
 * Inspector Agent
 *
 * Finds cross-references to related courses and adds links.
 */

import { collections } from '../utils/firestore';
import { sendMessage } from '../utils/llm';
import { CourseContent } from '../types/course';
import { InspectorResult, CrossReference } from '../types/agent';

const SYSTEM_PROMPT = `You are an expert at identifying relationships between educational topics.
Given a course and a list of existing courses, identify which existing courses are related
and would be valuable cross-references for learners.

For each related course, explain briefly why it's relevant (e.g., "prerequisite",
"goes deeper into X", "related application").

Output format (JSON):
{
  "crossReferences": [
    {
      "courseId": "abc123",
      "title": "Course Title",
      "relevance": "Brief explanation"
    }
  ]
}

Only include courses that are genuinely relevant. An empty list is fine if nothing relates.`;

/**
 * Finds cross-references for a course using the Inspector agent.
 */
export async function runInspectorAgent(
  content: CourseContent,
  currentCourseId: string
): Promise<InspectorResult> {
  try {
    // Get existing public courses
    const existingCourses = await collections.courses
      .where('status', '==', 'ready')
      .where('isPublic', '==', true)
      .limit(50)
      .get();

    // If no other courses exist, return empty
    if (existingCourses.empty) {
      return { crossReferences: [] };
    }

    // Build list of existing courses for the prompt
    const courseList = existingCourses.docs
      .filter((doc) => doc.id !== currentCourseId)
      .map((doc) => {
        const data = doc.data();
        return {
          id: doc.id,
          title: data.title,
          topic: data.topic,
          level: data.level,
        };
      });

    if (courseList.length === 0) {
      return { crossReferences: [] };
    }

    const userMessage = `Current course being created:
Title: ${content.title}
Sessions: ${content.sessions.map((s) => s.title).join(', ')}

Existing courses that might be related:
${courseList.map((c) => `- ID: ${c.id}, Title: "${c.title}", Topic: "${c.topic}", Level: ${c.level}`).join('\n')}

Identify which existing courses would be valuable cross-references for the current course.
Output as JSON.`;

    const response = await sendMessage(SYSTEM_PROMPT, userMessage, 1024);

    // Parse JSON from response
    let jsonStr = response;
    const jsonMatch = response.match(/```(?:json)?\s*([\s\S]*?)```/);
    if (jsonMatch) {
      jsonStr = jsonMatch[1].trim();
    }

    const result = JSON.parse(jsonStr);

    // Validate cross-references exist
    const validRefs: CrossReference[] = [];
    for (const ref of result.crossReferences || []) {
      const exists = courseList.find((c) => c.id === ref.courseId);
      if (exists) {
        validRefs.push({
          courseId: ref.courseId,
          title: ref.title || exists.title,
          relevance: ref.relevance || 'Related topic',
        });
      }
    }

    return { crossReferences: validRefs };
  } catch (error) {
    // On error, return empty (cross-references are optional)
    console.error('Inspector agent error:', error);
    return { crossReferences: [] };
  }
}

/**
 * Inserts cross-reference links into course markdown.
 */
export function insertCrossReferences(
  markdown: string,
  crossReferences: CrossReference[]
): string {
  if (crossReferences.length === 0) {
    return markdown;
  }

  // Add cross-references section at the end before exam
  const examIndex = markdown.indexOf('# Exam');
  if (examIndex === -1) {
    // No exam section, add at end
    return markdown + '\n\n## Related Courses\n\n' +
      crossReferences.map((ref) =>
        `- [${ref.title}](egopedia://course/${ref.courseId}) - ${ref.relevance}`
      ).join('\n');
  }

  // Insert before exam
  const beforeExam = markdown.slice(0, examIndex);
  const examSection = markdown.slice(examIndex);

  return beforeExam +
    '## Related Courses\n\n' +
    crossReferences.map((ref) =>
      `- [${ref.title}](egopedia://course/${ref.courseId}) - ${ref.relevance}`
    ).join('\n') +
    '\n\n' +
    examSection;
}
