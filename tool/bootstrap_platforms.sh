#!/usr/bin/env bash
set -euo pipefail

flutter create \
  --project-name momken_quran \
  --platforms=android,ios,web,windows,macos,linux \
  .

dart run sqflite_common_ffi_web:setup
