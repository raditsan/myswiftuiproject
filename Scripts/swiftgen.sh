#!/bin/bash
# Scripts/swiftgen.sh
# Xcode Build Phase: Run SwiftGen
#
# Add to Xcode: Target → Build Phases → + New Run Script Phase
# ⚠️  Place this script BEFORE "Compile Sources" phase
# Script content: "${SRCROOT}/Scripts/swiftgen.sh"

set -e

SWIFTGEN="/opt/homebrew/bin/swiftgen"
if ! command -v swiftgen &>/dev/null; then
  SWIFTGEN=$(which swiftgen 2>/dev/null || echo "")
fi

if [ -z "$SWIFTGEN" ] || [ ! -x "$SWIFTGEN" ]; then
  echo "warning: [SwiftGen] SwiftGen not found. Install via: brew install swiftgen"
  exit 0
fi

CONFIG="${SRCROOT}/swiftgen.yml"

if [ ! -f "$CONFIG" ]; then
  echo "warning: [SwiftGen] swiftgen.yml not found at ${SRCROOT}"
  exit 0
fi

echo "✅ [SwiftGen] Running SwiftGen..."
"$SWIFTGEN" config run --config "$CONFIG"
echo "✅ [SwiftGen] Done."
