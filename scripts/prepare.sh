#!/bin/bash
# Prépare le projet sur le Mac de la CI : son de test puis projet Xcode.
set -euo pipefail
cd "$(dirname "$0")/.."

python3 scripts/make_test_tone.py App/test-tone.wav
command -v xcodegen >/dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet xcodegen
xcodegen generate
xcodebuild -version
