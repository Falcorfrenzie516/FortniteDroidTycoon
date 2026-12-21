#!/bin/bash
# Quick sanity checks for Pocket Droid Tycoon Companion
# Run before pushing: bash scripts/validate.sh

set -e
echo "=== Pocket Droid Tycoon Companion validation ==="

echo
echo "1. Checking CYCLES lengths (must be 50 each)..."
python3 - << 'PY'
import re
html = open("index.html").read()
m = re.search(r"const CYCLES = (\{.*?\});", html, re.S)
if not m:
    print("  ERROR: could not find CYCLES")
    exit(1)
try:
    CYCLES = eval(m.group(1))
except Exception as e:
    print("  ERROR parsing CYCLES:", e)
    exit(1)
ok = True
for c in range(1,7):
    n = len(CYCLES.get(c, []))
    status = "OK" if n == 50 else "BAD"
    if n != 50: ok = False
    print(f"  Cycle {c}: {n}/50 {status}")
if not ok:
    print("  FIX: every cycle must have exactly 50 rebirth entries.")
    print("  A missing comma between entries is the usual cause.")
    exit(1)
print("  All cycles have 50 entries.")
PY

echo
echo "2. Checking iconic portraits..."
python3 - << 'PY'
import os, json
reg = json.load(open("registry.json"))
img_dir = "img/DROIDS/ICONIC"
have = set(os.listdir(img_dir))
aliases = {"D-O": "D-0"}
missing = []
for ic in reg.get("iconics", []):
    name = ic["name"]
    slug = aliases.get(name, name.upper().replace(" ", "_"))
    if f"{slug}.png" not in have:
        missing.append(f"{name} (expected {slug}.png)")
if missing:
    print("  MISSING portraits:")
    for m in missing:
        print("   -", m)
    exit(1)
print("  All iconics have portraits.")
PY

echo
echo "3. Registry summary..."
python3 - << 'PY'
import json
reg = json.load(open("registry.json"))
print(f"  droids: {len(reg.get('droids',[]))}")
print(f"  fusions: {len(reg.get('fusions',[]))}")
print(f"  iconics: {len(reg.get('iconics',[]))}")
print("  (index.html hardcoded lists are primary; registry.json is additive on refresh.)")
PY

echo
echo "=== Validation passed ==="
