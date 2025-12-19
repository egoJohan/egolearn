/**
 * Headmaster Agent
 *
 * Validates course content for quality and specification compliance.
 */

import { sendMessage } from '../utils/llm';
import { CourseContent } from '../types/course';
import { HeadmasterResult } from '../types/agent';

const SYSTEM_PROMPT = `You are a quality assurance expert for educational content.
Your task is to validate course content and ensure it meets quality standards.

Check for:
1. Content accuracy and coherence
2. Appropriate difficulty for the stated level
3. Clear explanations without jargon (unless explained)
4. Valid question structure (clear questions, plausible options, correct answers)
5. Progressive learning flow (concepts build on each other)
6. Completeness (all topics adequately covered)

Output format (JSON):
{
  "valid": true/false,
  "issues": ["Issue 1", "Issue 2"],
  "suggestions": ["Suggestion 1", "Suggestion 2"]
}

If valid is true, issues should be empty or contain only minor warnings.
If valid is false, issues should list critical problems that must be fixed.`;

/**
 * Validates course content using the Headmaster agent.
 */
export async function runHeadmasterAgent(content: CourseContent): Promise<HeadmasterResult> {
  const userMessage = `Please validate this course content:

Title: ${content.title}

Sessions: ${content.sessions.length}
- ${content.sessions.map((s) => s.title).join('\n- ')}

Total Questions: ${content.sessions.reduce((acc, s) => acc + s.questions.length, 0)} session questions + ${content.exam.questions.length} exam questions

Full Content (JSON):
${JSON.stringify(content, null, 2)}

Validate this course and output your assessment as JSON.`;

  try {
    const response = await sendMessage(SYSTEM_PROMPT, userMessage, 2048);

    // Parse JSON from response
    let jsonStr = response;
    const jsonMatch = response.match(/```(?:json)?\s*([\s\S]*?)```/);
    if (jsonMatch) {
      jsonStr = jsonMatch[1].trim();
    }

    const result = JSON.parse(jsonStr);

    return {
      valid: result.valid ?? false,
      issues: result.issues ?? [],
      suggestions: result.suggestions ?? [],
    };
  } catch (error) {
    // On parse error, assume invalid and include error
    return {
      valid: false,
      issues: [`Validation error: ${error instanceof Error ? error.message : 'Unknown error'}`],
    };
  }
}
