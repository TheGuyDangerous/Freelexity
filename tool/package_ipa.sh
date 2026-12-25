#!/usr/bin/env bash
# Packs the app from "flutter build ios --release --no-codesign" into an unsigned IPA.
#
#   tool/package_ipa.sh <version> <output.ipa>
#
# Stops when the app is not the one to release: wrong id or version, or no icon.
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: $0 <version> <output.ipa>" >&2
  exit 64
fi
version=$1
output=$2
app=${APP_PATH:-build/ios/iphoneos/Runner.app}

fail() {
  echo "package_ipa: $*" >&2
  exit 1
}

[ -d "$app" ] || fail "$app does not exist, run flutter build ios --release --no-codesign first"

plist() {
  /usr/libexec/PlistBuddy -c "Print :$1" "$app/Info.plist"
}
expect() {
  local actual
  actual=$(plist "$1") || fail "Info.plist has no $1"
  [ "$actual" = "$2" ] || fail "$1 is $actual, expected $2"
}
expect CFBundleIdentifier com.sannidhya.freelexity
expect CFBundleShortVersionString "$version"
expect CFBundleIcons:CFBundlePrimaryIcon:CFBundleIconName AppIcon
[ -f "$app/Assets.car" ] || fail "the app has no asset catalog, so no icon"
[ ! -e "$app/embedded.mobileprovision" ] || fail "the app holds someone's provisioning profile"

mkdir -p "$(dirname "$output")"
output=$(cd "$(dirname "$output")" && pwd)/$(basename "$output")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/Payload"
cp -R "$app" "$work/Payload/"
rm -f "$output"
# -y keeps symlinks inside frameworks as symlinks.
(cd "$work" && zip -qry "$output" Payload)

echo "$output: $(plist CFBundleIdentifier) $(plist CFBundleShortVersionString)+$(plist CFBundleVersion), iOS $(plist MinimumOSVersion) and later"
