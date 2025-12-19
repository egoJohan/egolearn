/**
 * AI Agent type definitions.
 */

import { CourseContent } from './course';

/** Result from the Teacher agent. */
export interface TeacherResult {
  success: boolean;
  content?: CourseContent;
  markdown?: string;
  error?: string;
}

/** Result from the Headmaster agent. */
export interface HeadmasterResult {
  valid: boolean;
  issues?: string[];
  suggestions?: string[];
}

/** Result from the Inspector agent. */
export interface InspectorResult {
  crossReferences: CrossReference[];
}

/** Cross-reference to another course. */
export interface CrossReference {
  courseId: string;
  title: string;
  relevance: string;
}
