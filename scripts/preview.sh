#!/usr/bin/env bash
# Usage: scripts/preview.sh
# Serves the site with drafts at http://localhost:4000 and rebuilds on save.
set -euo pipefail
cd "$(dirname "$0")/.."
# The github-pages gem needs a repository name; without an origin remote any name will do locally.
if ! git remote get-url origin >/dev/null 2>&1; then
  export PAGES_REPO_NWO="${PAGES_REPO_NWO:-local/tech_notes}"
fi
exec bundle exec jekyll serve --drafts --livereload "$@"
