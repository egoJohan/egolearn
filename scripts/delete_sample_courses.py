#!/usr/bin/env python3
"""Delete sample courses from Firestore and Storage."""

import firebase_admin
from firebase_admin import firestore, storage

firebase_admin.initialize_app(options={
    'projectId': 'egopedia-36a57',
    'storageBucket': 'egopedia-36a57.firebasestorage.app'
})

db = firestore.client()
bucket = storage.bucket()

SAMPLE_IDS = [
    'sample-intro-javascript',
    'sample-intro-cooking',
    'sample-advanced-python',
]

print('Deleting sample courses...\n')

for course_id in SAMPLE_IDS:
    # Delete from Firestore
    db.collection('courses').document(course_id).delete()
    print(f'  Deleted Firestore: courses/{course_id}')

    # Delete from Storage
    blob = bucket.blob(f'courses/{course_id}/content.md')
    if blob.exists():
        blob.delete()
        print(f'  Deleted Storage: courses/{course_id}/content.md')

print('\nDone!')
