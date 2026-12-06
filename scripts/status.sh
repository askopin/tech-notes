#!/usr/bin/env bash
# Lists every article with its status, and word count of draft.md if present.
root="$(cd "$(dirname "$0")/.." && pwd)"
for d in "$root"/articles/*/; do
  slug="$(basename "$d")"
  [ "$slug" = "_template" ] && continue
  f="$d/draft.md"; [ -f "$f" ] || f="$d/outline.md"
  [ -f "$f" ] || continue
  st="$(awk -F': *' '/^status:/{sub(/ *#.*/,"",$2); print $2; exit}' "$f")"
  wc="$(wc -w < "$f" | tr -d ' ')"
  printf "%-24s %-10s %6s words  (%s)\n" "$slug" "${st:-?}" "$wc" "$(basename "$f")"
done
