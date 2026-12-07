#!/usr/bin/env bash
# Usage: scripts/new-article.sh <slug>
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
slug="${1:?usage: new-article.sh <slug>}"
dest="$root/_drafts/$slug"
[ -e "$dest" ] && { echo "already exists: $dest" >&2; exit 1; }
cp -R "$root/_drafts/_template" "$dest"
mv "$dest/draft.md" "$dest/$slug.md"
echo "created $dest"
