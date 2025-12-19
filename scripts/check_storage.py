#!/usr/bin/env python3
"""Check all course content files in storage."""

import firebase_admin
from firebase_admin import storage

firebase_admin.initialize_app(options={
    'projectId': 'egopedia-36a57',
    'storageBucket': 'egopedia-36a57.firebasestorage.app'
})

bucket = storage.bucket()

paths = [
    'courses/sample-intro-javascript/content.md',
    'courses/sample-intro-cooking/content.md',
    'courses/sample-advanced-python/content.md',
]

for path in paths:
    blob = bucket.blob(path)
    exists = blob.exists()
    print(f"{path}")
    print(f"  Exists: {exists}")
    if exists:
        content = blob.download_as_text()
        print(f"  Size: {len(content)} chars")
        print(f"  First 50: {content[:50]!r}")
    print()
