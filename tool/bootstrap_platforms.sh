#!/usr/bin/env bash
set -euo pipefail

flutter create \
  --project-name momken_quran \
  --platforms=android,ios,web,windows,macos,linux \
  .

python3 tool/configure_platform_permissions.py
dart run sqflite_common_ffi_web:setup
