/**
 * Egopedia Cloud Functions
 *
 * Entry point for all Firebase Cloud Functions.
 */

// Course generation functions
export { generateCourse } from './courses/generateCourse';
export { regenerateCourse } from './courses/regenerateCourse';

// User management functions
export { deleteAccount } from './users/deleteAccount';

// Firestore triggers
export { updateCourseRating } from './reviews/updateCourseRating';
