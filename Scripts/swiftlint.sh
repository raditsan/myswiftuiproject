#!/bin/bash
# Scripts/swiftlint.sh
# Xcode Build Phase: Run SwiftLint
#
# Add to Xcode: Target → Build Phases → + New Run Script Phase
# Script content: "${SRCROOT}/Scripts/swiftlint.sh"

set -e

SWIFTLINT="${SRCROOT}/../../opt/homebrew/bin/swiftlint"
if ! command -v swiftlint &>/dev/null; then
  SWIFTLINT=$(which swiftlint 2>/dev/null || echo "")
fi

if [ -z "$SWIFTLINT" ] || [ ! -f "$SWIFTLINT" ]; then
  SWIFTLINT="/opt/homebrew/bin/swiftlint"
fi

if [ ! -x "$SWIFTLINT" ]; then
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
