#!/usr/bin/env python3
"""Upload App Store screenshots to one appStoreVersionLocalization through the ASC API.

Usage (from a box with the local client):
  asc_screenshots.py LOCALIZATION_ID DISPLAY_TYPE file1.png [file2.png ...]
Creates the screenshot set if missing, uploads files in order, and waits for COMPLETE.
`req(method, path, body)` comes from an ASC client module (asc_client.py) on the path.
Never prints keys.
"""
import hashlib, os, sys, time
import requests
from asc_client import req


def ensure_set(loc, display):
    s, d = req("GET", f"/v1/appStoreVersionLocalizations/{loc}/appScreenshotSets?filter[screenshotDisplayType]={display}")
    if d.get("data"):
        return d["data"][0]["id"]
    s, d = req("POST", "/v1/appScreenshotSets", {"data": {"type": "appScreenshotSets",
        "attributes": {"screenshotDisplayType": display},
        "relationships": {"appStoreVersionLocalization": {"data": {"type": "appStoreVersionLocalizations", "id": loc}}}}})
    print("create set", display, s, [e.get("detail") for e in d.get("errors", [])])
    return d["data"]["id"]


def existing(set_id):
    """Remove screenshots that never finished; return names of finished ones."""
    s, d = req("GET", f"/v1/appScreenshotSets/{set_id}/appScreenshots?limit=10")
    done = set()
    for shot in d.get("data", []):
        a = shot["attributes"]
        state = (a.get("assetDeliveryState") or {}).get("state")
        if state == "COMPLETE":
            done.add(a.get("fileName"))
        else:
            req("DELETE", f"/v1/appScreenshots/{shot['id']}")
            print("removed unfinished", a.get("fileName"), state)
    return done


def upload(set_id, path):
    data = open(path, "rb").read()
    s, d = req("POST", "/v1/appScreenshots", {"data": {"type": "appScreenshots",
        "attributes": {"fileName": os.path.basename(path), "fileSize": len(data)},
        "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": set_id}}}}})
    if s != 201:
        print("reserve failed", path, s, [e.get("detail") for e in d.get("errors", [])])
        return None
    shot = d["data"]
    for op in shot["attributes"]["uploadOperations"]:
        chunk = data[op["offset"]: op["offset"] + op["length"]]
        headers = {h["name"]: h["value"] for h in op.get("requestHeaders", [])}
        for attempt in range(6):
            try:
                r = requests.request(op["method"], op["url"], data=chunk, headers=headers, timeout=120)
                r.raise_for_status()
                break
            except requests.RequestException as error:
                print("  retry part", op.get("partNumber"), type(error).__name__)
                time.sleep(3 * (attempt + 1))
        else:
            req("DELETE", f"/v1/appScreenshots/{shot['id']}")
            print("upload failed, reservation removed", path)
            return None
    s, d = req("PATCH", f"/v1/appScreenshots/{shot['id']}", {"data": {"type": "appScreenshots", "id": shot["id"],
        "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
    print("commit", os.path.basename(path), s)
    return shot["id"]


def wait(ids):
    for _ in range(40):
        states = {}
        for i in ids:
            s, d = req("GET", f"/v1/appScreenshots/{i}")
            states[i] = (d.get("data", {}).get("attributes", {}).get("assetDeliveryState") or {}).get("state")
        if all(v in ("COMPLETE", "FAILED") for v in states.values()):
            return states
        time.sleep(5)
    return states


if __name__ == "__main__":
    loc, display, files = sys.argv[1], sys.argv[2], sys.argv[3:]
    set_id = ensure_set(loc, display)
    done = existing(set_id)
    ids = [i for i in (upload(set_id, f) for f in files if os.path.basename(f) not in done) if i]
    for i, st in wait(ids).items():
        print("state", display, i, st)
