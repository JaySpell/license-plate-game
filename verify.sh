#!/usr/bin/env bash
# Verifies what can be verified on a Linux host with no iOS SDK:
#   1. compiles + runs the Foundation-only model layer against tools/verify
#   2. syntax-parses every SwiftUI file (no SwiftUI module here, so parse-only)
#   3. runs the project-structure checker
# It does NOT build the app. Building needs Xcode on a Mac.
set -u

cd "$(dirname "$0")" || exit 1

MODEL_SOURCES=$(ls PlateState/Model/*.swift 2>/dev/null)
UI_SOURCES=$(find PlateState/UI PlateState/App -name '*.swift' 2>/dev/null)
mkdir -p build

echo "== model: typecheck + run"
# shellcheck disable=SC2086
swiftc -swift-version 5 -Onone -o build/verify tools/verify/main.swift $MODEL_SOURCES || {
    echo "model did not compile"; exit 1;
}
./build/verify || exit 1

echo
echo "== SwiftUI files: parse only"
fail=0
count=0
for file in $UI_SOURCES; do
    count=$((count + 1))
    if ! swiftc -frontend -parse "$file" 2>build/parse-error.txt; then
        echo "PARSE FAIL: $file"
        cat build/parse-error.txt
        fail=1
    fi
done
echo "parsed $count SwiftUI source file(s)"

echo
echo "== project structure"
CHECKER="$HOME/.hermes/skills/software-development/macos-app-development/scripts/check_swift_project.py"
if [ -f "$CHECKER" ]; then
    python3 "$CHECKER" . || fail=1
else
    echo "checker not found, skipped"
fi

echo
if [ "$fail" -ne 0 ]; then
    echo "VERIFY FAILED"
    exit 1
fi
echo "VERIFY OK (model executed; UI parsed only, not compiled)"
