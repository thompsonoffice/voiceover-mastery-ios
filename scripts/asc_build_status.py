#!/usr/bin/env python3
"""Read-only: list recent builds for an App Store Connect app with processing and TestFlight states.

Usage: asc_build_status.py APP_ID. Reads ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_PATH.
Prints only versions, build numbers, platforms, and states. Changes nothing.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import json, time, urllib.request, urllib.error
import jwt

APP_ID = sys.argv[1]


def token():
    key = open(os.environ["ASC_KEY_PATH"], encoding="utf-8").read()
    now = int(time.time())
    return jwt.encode({"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 1000, "aud": "appstoreconnect-v1"},
                      key, algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})


def get(path):
    request = urllib.request.Request("https://api.appstoreconnect.apple.com" + path,
                                     headers={"Authorization": "Bearer " + token()})
    try:
        with urllib.request.urlopen(request) as response:
            return response.status, json.loads(response.read())
    except urllib.error.HTTPError as error:
        return error.code, json.loads(error.read() or b"{}")


status, body = get(f"/v1/builds?filter[app]={APP_ID}&sort=-uploadedDate&limit=12"
                   "&include=preReleaseVersion,buildBetaDetail")
print("list builds", status)
included = {(i["type"], i["id"]): i["attributes"] for i in body.get("included", [])}
for build in body.get("data", []):
    a = build["attributes"]
    rel = build.get("relationships", {})
    pre = (rel.get("preReleaseVersion", {}).get("data") or {})
    beta = (rel.get("buildBetaDetail", {}).get("data") or {})
    pv = included.get(("preReleaseVersions", pre.get("id")), {})
    bd = included.get(("buildBetaDetails", beta.get("id")), {})
    print(f"{pv.get('platform')} {pv.get('version')} ({a.get('version')}) uploaded={a.get('uploadedDate')} "
          f"processing={a.get('processingState')} expired={a.get('expired')} "
          f"encryption={a.get('usesNonExemptEncryption')} internal={bd.get('internalBuildState')} "
          f"external={bd.get('externalBuildState')}")
for platform in ("IOS", "MAC_OS", "TV_OS", "VISION_OS"):
    s, v = get(f"/v1/apps/{APP_ID}/appStoreVersions?filter[platform]={platform}&limit=5")
    for item in v.get("data", []):
        at = item["attributes"]
        print("version", platform, at.get("versionString"), at.get("appStoreState"))
