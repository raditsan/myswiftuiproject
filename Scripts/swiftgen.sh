#!/bin/bash
# Scripts/swiftgen.sh
# Xcode Build Phase: Run SwiftGen
#
# Add to Xcode: Target → Build Phases → + New Run Script Phase
# ⚠️  Place this script BEFORE "Compile Sources" phase
# Script content: "${SRCROOT}/Scripts/swiftgen.sh"

set -e

SWIFTGEN=""
if command -v swiftgen &>/dev/null; then
  SWIFTGEN="swiftgen"
elif [ -x "/opt/homebrew/bin/swiftgen" ]; then
  SWIFTGEN="/opt/homebrew/bin/swiftgen"
elif [ -x "/usr/local/bin/swiftgen" ]; then
  SWIFTGEN="/usr/local/bin/swiftgen"
fi

if [ -z "$SWIFTGEN" ]; then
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
