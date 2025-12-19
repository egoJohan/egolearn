#!/usr/bin/env python3
"""Check courses in Firestore."""

import firebase_admin
from firebase_admin import firestore

firebase_admin.initialize_app()
db = firestore.client()

print("Courses in Firestore:\n")
docs = db.collection('courses').stream()

for doc in docs:
    data = doc.to_dict()
    print(f"ID: {doc.id}")
    print(f"  isPublic: {data.get('isPublic')} (type: {type(data.get('isPublic')).__name__})")
    print(f"  status: {data.get('status')}")
    print(f"  title: {data.get('title')}")
    print()
