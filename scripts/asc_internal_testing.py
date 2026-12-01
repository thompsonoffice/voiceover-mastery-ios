#!/usr/bin/env python3
"""Internal TestFlight only: find (or create) the internal beta group, add given builds, list testers.

Usage: asc_internal_testing.py APP_ID MODE [PLATFORM:VERSION:BUILD ...]
MODE is "list" (read-only) or "apply". Never touches external testing or App Review.
Logs are public, so emails are never printed (names, roles and IDs only).
"""
import json, os, sys, time, urllib.request, urllib.error
import jwt

APP_ID, MODE, WANTED = sys.argv[1], sys.argv[2], sys.argv[3:]


def token():
    key = open(os.environ["ASC_KEY_PATH"], encoding="utf-8").read()
    now = int(time.time())
    return jwt.encode({"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 1000, "aud": "appstoreconnect-v1"},
                      key, algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})


def call(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    request = urllib.request.Request("https://api.appstoreconnect.apple.com" + path, data=data, method=method,
                                     headers={"Authorization": "Bearer " + token(), "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request) as response:
            raw = response.read()
            return response.status, json.loads(raw) if raw else {}
    except urllib.error.HTTPError as error:
        raw = error.read()
        return error.code, json.loads(raw) if raw else {}


def errors(body):
    for e in body.get("errors", []):
        print("  error", e.get("code"), e.get("title"), e.get("detail"))


# Account holder (from Users and Access)
s, users = call("GET", "/v1/users?limit=50")
print("list users", s)
holder = None
for u in users.get("data", []):
    a = u["attributes"]
    print("user", u["id"], a.get("firstName"), a.get("lastName"), a.get("roles"))
    if "ACCOUNT_HOLDER" in (a.get("roles") or []):
        holder = u

s, groups = call("GET", f"/v1/apps/{APP_ID}/betaGroups?limit=50")
print("list groups", s)
internal = [g for g in groups.get("data", []) if g["attributes"].get("isInternalGroup")]
for g in groups.get("data", []):
    a = g["attributes"]
    print("group", g["id"], a.get("name"), "internal" if a.get("isInternalGroup") else "external",
          "allBuilds=" + str(a.get("hasAccessToAllBuilds")))

if not internal and MODE == "apply":
    s, created = call("POST", "/v1/betaGroups", {"data": {"type": "betaGroups",
        "attributes": {"name": "Internal", "isInternalGroup": True, "hasAccessToAllBuilds": False},
        "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}})
    print("create group Internal", s)
    errors(created)
    if s == 201:
        internal = [created["data"]]

for g in internal:
    gid = g["id"]
    name = g["attributes"].get("name")
    s, testers = call("GET", f"/v1/betaGroups/{gid}/betaTesters?limit=100")
    members = testers.get("data", [])
    holder_email = (holder or {}).get("attributes", {}).get("username", "").lower()
    holder_in = False
    for t in members:
        a = t["attributes"]
        is_holder = bool(holder_email) and (a.get("email") or "").lower() == holder_email
        holder_in = holder_in or is_holder
        print("tester", name, t["id"], a.get("firstName"), a.get("lastName"), a.get("inviteType"), a.get("state"),
              "ACCOUNT_HOLDER" if is_holder else "")
    if MODE == "apply" and holder and not holder_in:
        ha = holder["attributes"]
        s, added = call("POST", "/v1/betaTesters", {"data": {"type": "betaTesters",
            "attributes": {"email": ha.get("username"), "firstName": ha.get("firstName"), "lastName": ha.get("lastName")},
            "relationships": {"betaGroups": {"data": [{"type": "betaGroups", "id": gid}]}}}})
        print("add account holder to", name, s)
        errors(added)
    print("account holder already in", name, holder_in)

    if MODE != "apply":
        continue
    for spec in WANTED:
        platform, version, number = spec.split(":")
        s, builds = call("GET", f"/v1/builds?filter[app]={APP_ID}&filter[version]={number}"
                                f"&filter[preReleaseVersion.version]={version}"
                                f"&filter[preReleaseVersion.platform]={platform}&limit=5")
        data = builds.get("data", [])
        if s != 200 or not data:
            print("build not found", spec, s)
            errors(builds)
            continue
        bid = data[0]["id"]
        if g["attributes"].get("hasAccessToAllBuilds"):
            print("build", spec, bid, "already available (group has access to all builds)")
            continue
        s, body = call("POST", f"/v1/betaGroups/{gid}/relationships/builds",
                       {"data": [{"type": "builds", "id": bid}]})
        print("add build", spec, bid, "to", name, s)
        errors(body)

    s, gb = call("GET", f"/v1/betaGroups/{gid}/builds?limit=50")
    print("builds now in", name, s, [b["attributes"].get("version") for b in gb.get("data", [])])
