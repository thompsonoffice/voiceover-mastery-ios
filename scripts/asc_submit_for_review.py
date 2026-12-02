#!/usr/bin/env python3
"""Submit App Store versions for App Review, one review submission per platform.

Usage: asc_submit_for_review.py APP_ID PLATFORM:VERSION_ID [...]
Only run with the account holder's explicit approval. Uses asc_client.req; never prints keys.
"""
import sys
from asc_client import req

APP = sys.argv[1]
for spec in sys.argv[2:]:
    platform, version_id = spec.split(":")
    s, d = req("GET", f"/v1/reviewSubmissions?filter[app]={APP}&filter[platform]={platform}"
                      "&filter[state]=READY_FOR_REVIEW,WAITING_FOR_REVIEW,IN_REVIEW,UNRESOLVED_ISSUES")
    open_subs = d.get("data", [])
    if open_subs:
        sub_id = open_subs[0]["id"]
        print(platform, "reuse submission", sub_id, open_subs[0]["attributes"]["state"])
    else:
        s, d = req("POST", "/v1/reviewSubmissions", {"data": {"type": "reviewSubmissions",
            "attributes": {"platform": platform},
            "relationships": {"app": {"data": {"type": "apps", "id": APP}}}}})
        print(platform, "create submission", s, [(e.get("code"), e.get("detail")) for e in d.get("errors", [])])
        if s != 201:
            continue
        sub_id = d["data"]["id"]
    s, items = req("GET", f"/v1/reviewSubmissions/{sub_id}/items")
    if not items.get("data"):
        s, d = req("POST", "/v1/reviewSubmissionItems", {"data": {"type": "reviewSubmissionItems",
            "relationships": {"reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sub_id}},
                              "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}}}})
        print(platform, "add version", s, [(e.get("code"), e.get("detail")) for e in d.get("errors", [])])
        for e in d.get("errors", []):
            for a in (e.get("meta") or {}).get("associatedErrors", {}).values():
                for x in a:
                    print("   ", x.get("code"), x.get("detail"))
        if s != 201:
            continue
    s, d = req("PATCH", f"/v1/reviewSubmissions/{sub_id}", {"data": {"type": "reviewSubmissions", "id": sub_id,
        "attributes": {"submitted": True}}})
    print(platform, "submit", s, d.get("data", {}).get("attributes", {}).get("state"),
          [(e.get("code"), e.get("detail")) for e in d.get("errors", [])])
