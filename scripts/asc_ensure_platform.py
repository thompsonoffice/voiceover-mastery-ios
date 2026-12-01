#!/usr/bin/env python3
"""Make sure the Access Mastery App Store Connect record has a version for a platform.

Usage: asc_ensure_platform.py APP_ID PLATFORM [VERSION]
PLATFORM is IOS, MAC_OS, TV_OS, or VISION_OS. Reads ASC_KEY_ID, ASC_ISSUER_ID, and
the key path from ASC_KEY_PATH. Prints only status codes, IDs, and states. It adds a
platform version (the same as Add Platform in App Store Connect) and never submits
anything for review.
"""
import json
import os
import sys
import time
import urllib.error
import urllib.request

import jwt  # PyJWT

APP_ID, PLATFORM = sys.argv[1], sys.argv[2]
VERSION = sys.argv[3] if len(sys.argv) > 3 else "1.0"


def token() -> str:
    with open(os.environ["ASC_KEY_PATH"], "r", encoding="utf-8") as handle:
        key = handle.read()
    now = int(time.time())
    return jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 1000, "aud": "appstoreconnect-v1"},
        key,
        algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"},
    )


def req(method: str, path: str, body=None):
    data = json.dumps(body).encode() if body is not None else None
    request = urllib.request.Request(
        "https://api.appstoreconnect.apple.com" + path,
        data=data,
        method=method,
        headers={"Authorization": "Bearer " + token(), "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request) as response:
            return response.status, json.loads(response.read() or b"{}")
    except urllib.error.HTTPError as error:
        return error.code, json.loads(error.read() or b"{}")


status, versions = req("GET", f"/v1/apps/{APP_ID}/appStoreVersions?filter[platform]={PLATFORM}&limit=10")
print("list versions", PLATFORM, status)
existing = versions.get("data", []) if status == 200 else []
for item in existing:
    attributes = item["attributes"]
    print("existing", item["id"], attributes.get("platform"), attributes.get("versionString"), attributes.get("appStoreState"))
if existing:
    sys.exit(0)

status, created = req("POST", "/v1/appStoreVersions", {
    "data": {
        "type": "appStoreVersions",
        "attributes": {"platform": PLATFORM, "versionString": VERSION},
        "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}},
    }
})
print("add platform", PLATFORM, status)
if status == 201:
    print("created", created["data"]["id"], created["data"]["attributes"].get("appStoreState"))
else:
    for error in created.get("errors", []):
        print("error", error.get("code"), error.get("title"), error.get("detail"))
    sys.exit(1)
