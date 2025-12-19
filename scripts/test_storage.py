#!/usr/bin/env python3
"""Test storage access."""

import firebase_admin
from firebase_admin import storage

firebase_admin.initialize_app(options={
    'projectId': 'egopedia-36a57',
    'storageBucket': 'egopedia-36a57.firebasestorage.app'
})

bucket = storage.bucket()
print(f"Bucket: {bucket.name}")

blob = bucket.blob('courses/sample-intro-javascript/content.md')
print(f"Blob exists: {blob.exists()}")

if blob.exists():
    content = blob.download_as_text()
    print(f"Content length: {len(content)} chars")
    print(f"First 100 chars: {content[:100]}")
