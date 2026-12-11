#!/usr/bin/env bash
# Builds the web app and deploys it to Vercel (https://quran.aruran.in).
#   tool/web/deploy.sh          # production
#   tool/web/deploy.sh preview  # preview URL only
#
# One-time setup: `vercel link` in the repository root (creates .vercel/,
# which is git-ignored) and add the domain to that project.
set -euo pipefail
cd "$(dirname "$0")/../.."
if [ ! -f .vercel/project.json ]; then
  echo "Run 'vercel link' in $(pwd) first." >&2
  exit 1
fi
tool/web/build.sh
mkdir -p build/web/.vercel
cp .vercel/project.json build/web/.vercel/project.json
if [ "${1:-}" = "preview" ]; then
  vercel deploy build/web --yes
else
  vercel deploy build/web --prod --yes
fi
