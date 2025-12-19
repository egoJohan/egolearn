#!/usr/bin/env python3
"""Check contentPath field in all courses."""

import firebase_admin
from firebase_admin import firestore

firebase_admin.initialize_app(options={
    'projectId': 'egopedia-36a57',
    'storageBucket': 'egopedia-36a57.firebasestorage.app'
})

db = firestore.client()

print("Course contentPath values:\n")
docs = db.collection('courses').stream()

for doc in docs:
    data = doc.to_dict()
    print(f"{data.get('title')}")
    print(f"  ID: {doc.id}")
    print(f"  contentPath: {data.get('contentPath')!r}")
    print()
