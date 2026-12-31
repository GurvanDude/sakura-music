#!/bin/bash
# Lance xcodebuild sans signature. Journal complet dans artifacts/<nom>.log,
# lignes utiles à l'écran. Usage : xcodebuild.sh <nom> <action> [options]
set -uo pipefail
cd "$(dirname "$0")/.."
log="artifacts/$1.log"
shift
mkdir -p artifacts

xcodebuild "$@" -project SakuraMusic.xcodeproj -scheme SakuraMusic \
  CODE_SIGNING_ALLOWED=NO >"$log" 2>&1
status=$?

grep -E "error:|warning:|Test Case|Executed|encountered an error|\*\*" "$log"
[ "$status" -eq 0 ] || tail -n 60 "$log"
exit "$status"
