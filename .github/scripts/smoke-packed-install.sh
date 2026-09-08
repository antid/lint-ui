#!/usr/bin/env bash
# Packed-install smoke test (M6): validates the exact artifacts npm consumers
# receive. It packs every publishable workspace package, installs those tarballs
# into an isolated project, then exercises the installed lint-ui binary against
# the preview server already running on :4173.
set -euo pipefail

SMOKE_DIR="${SMOKE_DIR:-$(mktemp -d)}"
PACK_DIR="$SMOKE_DIR/packs"
PROJECT_DIR="$SMOKE_DIR/project"
mkdir -p "$PACK_DIR" "$PROJECT_DIR"

for package_dir in packages/rules packages/runner packages/reporter packages/cli; do
  pnpm --dir "$package_dir" pack --pack-destination "$PACK_DIR"
done

npm install --prefix "$PROJECT_DIR" "$PACK_DIR"/*.tgz
"$PROJECT_DIR/node_modules/.bin/playwright" install chromium

cd "$PROJECT_DIR"
"$PROJECT_DIR/node_modules/.bin/lint-ui" init
"$PROJECT_DIR/node_modules/.bin/lint-ui" record
"$PROJECT_DIR/node_modules/.bin/lint-ui" run

echo "Packed-install smoke test passed."
