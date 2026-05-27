#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGE_DIR="$ROOT_DIR/PetAffinity.swiftpm"
OUTPUT_DIR="$ROOT_DIR/marketing"
DERIVED_DATA="$ROOT_DIR/.derived-data/marketing"
DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
XCODEBUILD="$DEVELOPER_DIR/usr/bin/xcodebuild"
SIMCTL="$DEVELOPER_DIR/usr/bin/simctl"

SCHEME="${SCHEME:-PetAffinity}"
SIMULATOR_NAME="${SIMULATOR_NAME:-iPhone 16 Pro}"
BUNDLE_ID="${BUNDLE_ID:-com.tahiti.petaffinity}"
LOCALES=("${1:-zh-Hans}")
CAPTURE_STEPS="${2:-}"

mkdir -p "$OUTPUT_DIR"

if ! "$SIMCTL" list devices available | grep -q "$SIMULATOR_NAME"; then
  SIMULATOR_NAME="$("$SIMCTL" list devices available | awk -F '[()]' '/iPhone/ { print $1; exit }' | xargs)"
fi

if [[ -z "$SIMULATOR_NAME" ]]; then
  echo "No available iPhone simulator found." >&2
  exit 1
fi

pushd "$PACKAGE_DIR" >/dev/null
"$XCODEBUILD" \
  -scheme "$SCHEME" \
  -configuration Debug \
  -destination "platform=iOS Simulator,name=$SIMULATOR_NAME" \
  -derivedDataPath "$DERIVED_DATA" \
  build
popd >/dev/null

APP_PATH="$(find "$DERIVED_DATA/Build/Products/Debug-iphonesimulator" -maxdepth 1 -name '*.app' -print -quit)"
if [[ -z "$APP_PATH" ]]; then
  echo "Built app not found under $DERIVED_DATA." >&2
  exit 1
fi

"$SIMCTL" boot "$SIMULATOR_NAME" 2>/dev/null || true
"$SIMCTL" bootstatus "$SIMULATOR_NAME" -b
"$SIMCTL" install "$SIMULATOR_NAME" "$APP_PATH"

for locale in "${LOCALES[@]}"; do
  "$SIMCTL" terminate "$SIMULATOR_NAME" "$BUNDLE_ID" 2>/dev/null || true
  if [[ -n "$CAPTURE_STEPS" ]]; then
    "$SIMCTL" launch "$SIMULATOR_NAME" "$BUNDLE_ID" -MarketingCapture 1 -MarketingLocale "$locale" -MarketingSteps "$CAPTURE_STEPS" -AppleLanguages "($locale)" -AppleLocale "$locale"
  else
    "$SIMCTL" launch "$SIMULATOR_NAME" "$BUNDLE_ID" -MarketingCapture 1 -MarketingLocale "$locale" -AppleLanguages "($locale)" -AppleLocale "$locale"
  fi
  sleep 18

  CONTAINER="$("$SIMCTL" get_app_container "$SIMULATOR_NAME" "$BUNDLE_ID" data)"
  mkdir -p "$OUTPUT_DIR/$locale"
  cp -R "$CONTAINER/Documents/marketing/$locale/." "$OUTPUT_DIR/$locale/"
done

echo "Marketing captures written to $OUTPUT_DIR"
