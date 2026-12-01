#!/usr/bin/env python3
"""Print the UDID of an available simulator for a platform.
Usage: pick_platform_simulator.py visionOS|tvOS|watchOS"""
import json
import subprocess
import sys

PLATFORM = sys.argv[1]
PREFER = {
    "visionOS": ["Apple Vision Pro"],
    "tvOS": ["Apple TV 4K (3rd generation)", "Apple TV 4K"],
    "watchOS": ["Apple Watch Series 11 (46mm)", "Apple Watch Series 10 (46mm)", "Apple Watch Series 11", "Apple Watch Series 10"],
}[PLATFORM]
RUNTIME = {"visionOS": "xrOS", "tvOS": "tvOS", "watchOS": "watchOS"}[PLATFORM]

data = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"]))
candidates = []
for runtime, devices in data["devices"].items():
    if f"SimRuntime.{RUNTIME}-" not in runtime and f"SimRuntime.{PLATFORM}-" not in runtime:
        continue
    version = tuple(int(x) for x in runtime.rsplit("-", 2)[-2:] if x.isdigit())
    for device in devices:
        candidates.append((version, device["name"], device["udid"]))
if not candidates:
    sys.exit(f"no {PLATFORM} simulator")
candidates.sort(reverse=True)
for wanted in PREFER:
    for version, name, udid in candidates:
        if name.startswith(wanted):
            print(udid)
            sys.exit(0)
print(candidates[0][2])
