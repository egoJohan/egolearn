/**
 * Course-related type definitions.
 */

/** Input for generating a new course. */
export interface GenerateCourseInput {
  topic: string;
  level: 1 | 2 | 3 | 4;
  sessionDurationMinutes: number;
}

/** Course status values. */
export type CourseStatus = 'generating' | 'validating' | 'ready' | 'failed' | 'deleted';

/** Course document structure in Firestore. */
export interface CourseDocument {
  creatorId: string;
  title: string;
  topic: string;
  level: number;
  sessionDurationMinutes: number;
  contentPath: string;
  backgroundImage: string | null;
  isPublic: boolean;
  status: CourseStatus;
  totalSessions: number;
  examQuestionCount: number;
  averageRating: number | null;
  reviewCount: number;
  createdAt: FirebaseFirestore.Timestamp;
  updatedAt: FirebaseFirestore.Timestamp;
}

/** Generated course content structure. */
export interface CourseContent {
  title: string;
  sessions: SessionContent[];
  exam: ExamContent;
}

/** Session content structure. */
export interface SessionContent {
  title: string;
  content: string;
  questions: Question[];
}

/** Exam content structure. */
export interface ExamContent {
  questions: Question[];
}

/** Question structure for validation and exam. */
export interface Question {
  text: string;
  options: string[];
  correctIndices: number[];
  type: 'single' | 'multiple';
}
