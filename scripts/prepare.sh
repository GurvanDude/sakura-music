#!/bin/bash
# Prépare le projet sur le Mac de la CI : son de test puis projet Xcode.
set -euo pipefail
cd "$(dirname "$0")/.."

python3 scripts/make_test_tone.py App/test-tone.wav

# Version figée et empreinte vérifiée : plus rapide et plus sûr que Homebrew.
version=2.49.1
sha=85a9fc411a8d0c1679093b9cd56f6cc4d6b360758eb8a0819cc730e10730f63b
tools=build/outils
mkdir -p "$tools"
curl -fsSL --retry 3 -o "$tools/xcodegen.zip" \
  "https://github.com/yonaskolb/XcodeGen/releases/download/$version/xcodegen.zip"
echo "$sha  $tools/xcodegen.zip" | shasum -a 256 -c -
unzip -qo "$tools/xcodegen.zip" -d "$tools"
"$tools/xcodegen/bin/xcodegen" generate
xcodebuild -version
