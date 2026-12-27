#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."

if [ $# -lt 2 ]; then
  echo "usage: $0 <simulator id> <folder> [screen...]" >&2
  exit 64
fi

device=$1
trap 'xcrun simctl shutdown "$device"' EXIT
xcrun simctl boot "$device"
xcrun simctl bootstatus "$device" > /dev/null
xcrun simctl status_bar "$device" override --time 9:41 --batteryState charged --batteryLevel 100
xcrun simctl ui "$device" content_size large
xcrun simctl install "$device" build/ios/iphonesimulator/Runner.app
dart tool/pictures/take.dart "$@"
