/**
 * Teacher Agent
 *
 * Generates course content based on user input (topic, level, duration).
 */

import { sendMessage } from '../utils/llm';
import { GenerateCourseInput, CourseContent } from '../types/course';
import { TeacherResult } from '../types/agent';

const SYSTEM_PROMPT = `You are an expert course creator and educator. Your task is to create
structured learning content based on the user's topic, skill level, and time preferences.

You must output valid JSON containing the course structure. The course should include:
1. A clear, engaging title
2. Multiple sessions (each designed to fit the requested duration)
3. Each session has: title, content (markdown), and validation questions
4. A final exam section with comprehensive questions

For questions:
- Use multiple choice format
- Mix "select all correct" and "which is incorrect" types
- Include 3-4 options per question
- 2-3 questions per session
- 5-10 questions for the exam

Difficulty levels:
- Level 1 (Beginner): Basic concepts, simple explanations, foundational knowledge
- Level 2 (Elementary): Building on basics, introducing relationships
- Level 3 (Intermediate): Deeper understanding, practical applications
- Level 4 (Advanced): Complex topics, nuances, expert-level content

Output format (JSON):
{
  "title": "Course Title",
  "sessions": [
    {
      "title": "Session Title",
      "content": "Markdown content here...",
      "questions": [
        {
          "text": "Question text?",
          "options": ["Option A", "Option B", "Option C", "Option D"],
          "correctIndices": [0, 2],
          "type": "multiple"
        }
      ]
    }
  ],
  "exam": {
    "questions": [...]
  }
}`;

/**
 * Generates course content using the Teacher agent.
 */
export async function runTeacherAgent(input: GenerateCourseInput): Promise<TeacherResult> {
  const levelDescriptions = {
    1: 'Beginner - assume no prior knowledge',
    2: 'Elementary - basic understanding exists',
    3: 'Intermediate - comfortable with fundamentals',
    4: 'Advanced - ready for complex concepts',
  };

  const userMessage = `Create a course with the following specifications:

Topic: ${input.topic}
Level: ${levelDescriptions[input.level]}
Session Duration: ${input.sessionDurationMinutes} minutes per session

Please generate a complete course with multiple sessions, validation questions for each session,
and a final exam. Each session should be designed to be completed in approximately
${input.sessionDurationMinutes} minutes.

Output the course as valid JSON.`;

  try {
    const response = await sendMessage(SYSTEM_PROMPT, userMessage, 8192);

    // Parse JSON from response
    // Try to extract JSON if wrapped in markdown code blocks
    let jsonStr = response;
    const jsonMatch = response.match(/```(?:json)?\s*([\s\S]*?)```/);
    if (jsonMatch) {
      jsonStr = jsonMatch[1].trim();
    }

    const content: CourseContent = JSON.parse(jsonStr);

    // Convert to markdown format for storage
    const markdown = contentToMarkdown(content);

    return {
      success: true,
      content,
      markdown,
    };
  } catch (error) {
    return {
      success: false,
      error: error instanceof Error ? error.message : 'Unknown error',
    };
  }
}

/**
 * Converts CourseContent to markdown string for storage.
 */
function contentToMarkdown(content: CourseContent): string {
  const lines: string[] = [];

  // Add title as metadata comment
  lines.push(`<!-- Course: ${content.title} -->`);
  lines.push('');

  // Add sessions
  for (const session of content.sessions) {
    lines.push(`# ${session.title}`);
    lines.push('');
    lines.push(session.content);
    lines.push('');

    // Add questions
    lines.push('## Questions');
    lines.push('');

    for (let i = 0; i < session.questions.length; i++) {
      const q = session.questions[i];
      lines.push(`${i + 1}. ${q.text}`);

      for (let j = 0; j < q.options.length; j++) {
        const isCorrect = q.correctIndices.includes(j);
        const marker = isCorrect ? '[x]' : '[ ]';
        lines.push(`   - ${marker} ${q.options[j]}`);
      }
      lines.push('');
    }
  }

  // Add exam
  lines.push('# Exam');
  lines.push('');

  for (let i = 0; i < content.exam.questions.length; i++) {
    const q = content.exam.questions[i];
    lines.push(`${i + 1}. ${q.text}`);

    for (let j = 0; j < q.options.length; j++) {
      const isCorrect = q.correctIndices.includes(j);
      const marker = isCorrect ? '[x]' : '[ ]';
      lines.push(`   - ${marker} ${q.options[j]}`);
    }
    lines.push('');
  }

  return lines.join('\n');
}
