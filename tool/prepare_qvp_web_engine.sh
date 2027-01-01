#!/usr/bin/env bash
set -euo pipefail

# qvp_flutter 1.0.2 ships its matching JavaScript and WebAssembly runtime.
# Verify the package assets instead of downloading a potentially mismatched engine.
readonly QVP_VERSION="1.0.2"
readonly PACKAGE_ROOT="${PUB_CACHE:-$HOME/.pub-cache}/hosted/pub.dev"

package_pubspec="$(find "$PACKAGE_ROOT" -type f -path "*/qvp_flutter-$QVP_VERSION/pubspec.yaml" -print -quit)"
if [[ -z "$package_pubspec" ]]; then
  echo "qvp_flutter $QVP_VERSION was not found in the Pub cache. Run flutter pub get first." >&2
  exit 1
fi

package_dir="$(dirname "$package_pubspec")"
grep -Eq '^version: 1\.0\.2
test -s "$package_dir/assets/js/qvp.js"
test -s "$package_dir/assets/wasm/qvp_ffi.wasm"

echo "Verified qvp_flutter $QVP_VERSION bundled JavaScript and WebAssembly assets."
 "$package_pubspec"
test -s "$package_dir/assets/js/qvp.js"
test -s "$package_dir/assets/wasm/qvp_ffi.wasm"

echo "Verified qvp_flutter $QVP_VERSION bundled JavaScript and WebAssembly assets."
