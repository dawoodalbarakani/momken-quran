#!/usr/bin/env bash
set -euo pipefail

# qvp_flutter 0.8.0 requires the matching JavaScript wrapper and WASM engine
# at runtime. The published package may omit the generated JS asset, so
# restore both from the exact upstream engine release before Flutter bundles
# package assets.
readonly QVP_VERSION="0.8.0"
readonly WASM_SHA256="8eb57196480963414a9d95165d851cbe7c29747b27b09c392301b2887eb05f1e"
readonly PACKAGE_ROOT="${PUB_CACHE:-$HOME/.pub-cache}/hosted/pub.dev"

package_pubspec="$(find "$PACKAGE_ROOT" -type f -path "*/qvp_flutter-$QVP_VERSION/pubspec.yaml" -print -quit)"
if [[ -z "$package_pubspec" ]]; then
  echo "qvp_flutter $QVP_VERSION was not found in the Pub cache." >&2
  exit 1
fi

package_dir="$(dirname "$package_pubspec")"
mkdir -p "$package_dir/assets/js" "$package_dir/assets/wasm"

curl --fail --location --silent --show-error \
  "https://raw.githubusercontent.com/quran-ws/quran-engine/v$QVP_VERSION/web/qvp.js" \
  --output "$package_dir/assets/js/qvp.js"

curl --fail --location --silent --show-error \
  "https://github.com/quran-ws/quran-engine/releases/download/v$QVP_VERSION/qvp_ffi.wasm" \
  --output "$package_dir/assets/wasm/qvp_ffi.wasm"

echo "$WASM_SHA256  $package_dir/assets/wasm/qvp_ffi.wasm" | sha256sum --check --status
test -s "$package_dir/assets/js/qvp.js"
test -s "$package_dir/assets/wasm/qvp_ffi.wasm"
echo "Prepared qvp_flutter $QVP_VERSION web engine assets."
