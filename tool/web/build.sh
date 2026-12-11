#!/usr/bin/env bash
# Builds the Hidayah web app / PWA into build/web.
#   tool/web/build.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run "$@"
dart run tool/web/finalize_build.dart build/web
