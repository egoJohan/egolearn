#!/usr/bin/env python3
"""Test the exact query used by the app."""

import firebase_admin
from firebase_admin import firestore

firebase_admin.initialize_app()
db = firestore.client()

print("Testing publicCourses query:")
print("  .where('isPublic', '==', True)")
print("  .where('status', '==', 'ready')")
print("  .orderBy('createdAt', descending=True)")
print()

docs = (db.collection('courses')
    .where('isPublic', '==', True)
    .where('status', '==', 'ready')
    .order_by('createdAt', direction=firestore.Query.DESCENDING)
    .limit(20)
    .stream())

results = list(docs)
print(f"Results: {len(results)}")
for doc in results:
    data = doc.to_dict()
    print(f"  - {data.get('title')}")
