#!/usr/bin/env bash
#
# Build a signed App-Store .ipa for car_wash_partner_app.
#
# Why this exists instead of `flutter build ipa`:
#   `xcodebuild archive` with CODE_SIGN_STYLE=Automatic always asks Apple for an
#   *iOS App Development* provisioning profile, which requires a registered device.
#   This machine/team has no registered devices, so archiving fails with:
#     "Your team has no devices from which to generate a provisioning profile."
#   Distribution ("iOS App Store") profiles need no devices, but they are only
#   requested by the *export* step. So: archive unsigned, then let the export step
#   provision + sign with -allowProvisioningUpdates.
#
# Usage: ./scripts/build_ipa.sh [env/staging.json]
#
set -euo pipefail

cd "$(dirname "$0")/.."

DEFINES_FILE="${1:-env/staging.json}"
ARCHIVE_PATH="build/ios_archive/Runner.xcarchive"
EXPORT_PATH="build/ios/ipa"

if [[ ! -f "$DEFINES_FILE" ]]; then
  echo "error: dart-define file not found: $DEFINES_FILE" >&2
  exit 1
fi

echo "==> Refreshing Generated.xcconfig for $DEFINES_FILE"
flutter build ios --release --config-only --dart-define-from-file="$DEFINES_FILE"

echo "==> Archiving (unsigned)"
rm -rf "$ARCHIVE_PATH"
xcodebuild \
  -workspace ios/Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE_PATH" \
  archive \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY=""

echo "==> Exporting + signing (App Store)"
rm -rf "$EXPORT_PATH"
xcodebuild \
  -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist ios/ExportOptions.plist \
  -allowProvisioningUpdates

APP_BIN="$ARCHIVE_PATH/Products/Applications/Runner.app/Frameworks/App.framework/App"
EMBEDDED_BASE_URL=$(strings -a "$APP_BIN" | grep -m1 -oE 'https?://[A-Za-z0-9._:-]+(/[^"<> ]*)?api/' || true)
EMBEDDED_FLAG=$(strings -a "$APP_BIN" | grep -m1 -oE 'IS_PRODUCTION=(true|false)' || true)

echo
echo "==> Verified build config"
echo "    dart-define file : $DEFINES_FILE"
echo "    API base URL     : ${EMBEDDED_BASE_URL:-<not found>}"
echo "    ${EMBEDDED_FLAG:-IS_PRODUCTION=<not found>}"

echo
echo "Done. IPA:"
ls -lh "$EXPORT_PATH"/*.ipa
