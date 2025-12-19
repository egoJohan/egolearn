/**
 * Firestore utility functions.
 */

import * as admin from 'firebase-admin';

// Initialize Firebase Admin if not already initialized
if (!admin.apps.length) {
  admin.initializeApp();
}

/** Firestore database instance. */
export const db = admin.firestore();

/** Firebase Storage bucket. */
export const storage = admin.storage().bucket();

/** Collection references. */
export const collections = {
  users: db.collection('users'),
  courses: db.collection('courses'),
};

/**
 * Gets a user's progress subcollection reference.
 */
export function getUserProgress(userId: string) {
  return collections.users.doc(userId).collection('progress');
}

/**
 * Gets a course's reviews subcollection reference.
 */
export function getCourseReviews(courseId: string) {
  return collections.courses.doc(courseId).collection('reviews');
}
