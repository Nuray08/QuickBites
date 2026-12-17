#!/usr/bin/env python3
"""Validate static storyboard/Swift wiring, not a replacement for ibtool."""
from collections import Counter
from pathlib import Path
import json
import plistlib
import re
import xml.etree.ElementTree as ET

base = Path(__file__).resolve().parents[1]
app = base / "QuickBites"
source = "\n".join(p.read_text() for p in app.glob("*.swift"))
classes = {}
for match in re.finditer(r"(?:final )?class (\w+):[^\n]*\{", source):
    ending = re.search(r"(?m)^}", source[match.end():])
    if ending:
        classes[match.group(1)] = source[match.end():match.end()+ending.start()]

def outlets(code):
    return set(re.findall(r"@IBOutlet\s+private weak var (\w+)", code))

for path in app.glob("*.storyboard"):
    root = ET.parse(path).getroot()
    elements = {e.get("id"): e for e in root.iter() if e.get("id")}
    ids = Counter(e.get("id") for e in root.iter() if e.get("id"))
    assert all(n == 1 for n in ids.values()), f"Duplicate IDs in {path.name}"
    assert root.get("initialViewController") in elements
    parents = {child: parent for parent in root.iter() for child in parent}
    for element in root.iter():
        for attr in ("firstItem", "secondItem", "destination", "tableViewCell"):
            ref = element.get(attr)
            assert not ref or ref in elements, (path.name, attr, ref)
        name = element.get("customClass")
        if name:
            assert name in classes, name
            expected = outlets(classes[name])
            if name not in {"MealCell", "QuantityViewController"}:
                expected |= outlets(classes["Screen"])
            actual = {e.get("property") for e in element.findall("connections/outlet")}
            assert expected == actual, (name, expected - actual, actual - expected)
        if element.tag == "action":
            owner = elements[element.get("destination")].get("customClass")
            method = element.get("selector").rstrip(":")
            assert owner and re.search(r"@IBAction\s+private func " + method + r"\b", classes[owner]), (owner, method)
        if element.tag == "constraint":
            owner = parents[parents[element]]
            for attr in ("firstItem", "secondItem"):
                ref = element.get(attr)
                if not ref:
                    continue
                item = elements[ref]
                while item is not None and item is not owner:
                    item = parents.get(item)
                assert item is owner, (path.name, ref, owner.get("id"))
    print(f"{path.name}: IDs, references, outlets and actions OK")

with (app / "Info.plist").open("rb") as handle:
    plistlib.load(handle)
icon_dir = app / "Assets.xcassets/AppIcon.appiconset"
for image in json.loads((icon_dir / "Contents.json").read_text())["images"]:
    assert (icon_dir / image["filename"]).stat().st_size > 0
lock = base / "QuickBites.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
assert any(pin["identity"] == "kingfisher" for pin in json.loads(lock.read_text())["pins"])
assert not re.search(r"import SwiftUI|NSLayoutConstraint\s*\(", source)
print("Info.plist, app icon, SPM pin and source layout check OK")
