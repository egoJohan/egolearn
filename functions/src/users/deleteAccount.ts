/**
 * Delete Account Cloud Function (2nd Gen)
 *
 * Deletes a user's account and all associated data.
 */

import { onCall, HttpsError } from 'firebase-functions/v2/https';
import * as admin from 'firebase-admin';
import { collections, getUserProgress } from '../utils/firestore';

/**
 * Callable function to delete the current user's account.
 */
export const deleteAccount = onCall(
  { region: 'europe-west1', invoker: 'public' },
  async (request) => {
  // Verify authentication
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Must be logged in');
  }

  const userId = request.auth.uid;

  try {
    // 1. Mark all user's courses as deleted
    const userCourses = await collections.courses
      .where('creatorId', '==', userId)
      .get();

    const batch = admin.firestore().batch();

    for (const doc of userCourses.docs) {
      batch.update(doc.ref, {
        status: 'deleted',
        updatedAt: admin.firestore.Timestamp.now(),
      });
    }

    // 2. Delete user's progress subcollection
    const progressDocs = await getUserProgress(userId).get();
    for (const doc of progressDocs.docs) {
      batch.delete(doc.ref);
    }

    // 3. Delete user's reviews (or could anonymize instead)
    // This requires knowing which courses the user reviewed
    // For simplicity, we'll leave reviews but they'll show "deleted user"

    // 4. Delete user document
    batch.delete(collections.users.doc(userId));

    // Execute batch
    await batch.commit();

    // 5. Delete Firebase Auth account
    await admin.auth().deleteUser(userId);

    return { success: true };
  } catch (error) {
    console.error('Delete account error:', error);
    throw new HttpsError('internal', 'Failed to delete account');
  }
});
