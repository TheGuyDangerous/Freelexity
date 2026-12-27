#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."

flutter build ios --simulator --debug --target integration_test/pictures/pictures.dart
ruby tool/pictures/finger/make_project.rb
xcodebuild build-for-testing -quiet \
  -project tool/pictures/finger/Finger.xcodeproj \
  -scheme Finger \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath build/finger
