/**
 * Update Course Rating Trigger (2nd Gen)
 *
 * Firestore trigger that updates the cached average rating
 * when a review is created, updated, or deleted.
 */

import { onDocumentWritten } from 'firebase-functions/v2/firestore';
import * as admin from 'firebase-admin';
import { collections, getCourseReviews } from '../utils/firestore';

/**
 * Firestore trigger for review changes.
 */
export const updateCourseRating = onDocumentWritten(
  {
    document: 'courses/{courseId}/reviews/{reviewId}',
    region: 'europe-west1',
  },
  async (event) => {
    const courseId = event.params.courseId;

    try {
      // Get all reviews for this course
      const reviewsSnapshot = await getCourseReviews(courseId).get();

      let totalRating = 0;
      let reviewCount = 0;

      for (const doc of reviewsSnapshot.docs) {
        const rating = doc.data().rating as number;
        if (typeof rating === 'number' && rating >= 1 && rating <= 5) {
          totalRating += rating;
          reviewCount++;
        }
      }

      // Calculate average
      const averageRating = reviewCount > 0 ? totalRating / reviewCount : null;

      // Update course document
      await collections.courses.doc(courseId).update({
        averageRating,
        reviewCount,
        updatedAt: admin.firestore.Timestamp.now(),
      });

      console.log(
        `Updated course ${courseId} rating: ${averageRating?.toFixed(1)} (${reviewCount} reviews)`
      );
    } catch (error) {
      console.error('Error updating course rating:', error);
      throw error;
    }
  }
);
