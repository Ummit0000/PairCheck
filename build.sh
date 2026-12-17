#!/bin/sh
set -eu
cd "$(dirname "$0")"
app=build/PairCheck.app
mkdir -p "$app/Contents/MacOS"
plutil -lint Info.plist
cp Info.plist "$app/Contents/"
xcrun swiftc -swift-version 5 -module-cache-path build/modules main.swift -o "$app/Contents/MacOS/PairCheck"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "Run: open $app"
