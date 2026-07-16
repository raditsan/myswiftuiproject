#!/bin/bash
# Scripts/swiftlint.sh
# Xcode Build Phase: Run SwiftLint
#
# Add to Xcode: Target → Build Phases → + New Run Script Phase
# Script content: "${SRCROOT}/Scripts/swiftlint.sh"

set -e

SWIFTLINT=""
if command -v swiftlint &>/dev/null; then
  SWIFTLINT="swiftlint"
elif [ -x "/opt/homebrew/bin/swiftlint" ]; then
  SWIFTLINT="/opt/homebrew/bin/swiftlint"
elif [ -x "/usr/local/bin/swiftlint" ]; then
  SWIFTLINT="/usr/local/bin/swiftlint"
fi

if [ -z "$SWIFTLINT" ]; then
  echo "warning: [SwiftLint] SwiftLint not found. Install via: brew install swiftlint"
  exit 0
fi

CONFIG="${SRCROOT}/.swiftlint.yml"

if [ ! -f "$CONFIG" ]; then
  echo "warning: [SwiftLint] .swiftlint.yml not found at ${SRCROOT}"
  exit 0
fi

echo "✅ [SwiftLint] Running SwiftLint..."
"$SWIFTLINT" lint \
  --config "$CONFIG" \
  --reporter xcode \
  --quiet
echo "✅ [SwiftLint] Done."
