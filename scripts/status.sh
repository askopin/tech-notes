#!/usr/bin/env bash
# Lists every article and translation with its status and word count.
# Reads draft.md and draft.<lang>.md; falls back to outline.md if there is no draft.md.
root="$(cd "$(dirname "$0")/.." && pwd)"

show() { # <slug> <lang> <file>
  local st wc
  st="$(awk -F': *' '/^status:/{sub(/ *#.*/,"",$2); print $2; exit}' "$3")"
  # word count ignores <!-- ... --> comments, including multi-line ones
  wc="$(perl -0777 -pe 's/<!--.*?-->//gs' "$3" | wc -w | tr -d ' ')"
  printf "%-24s %-5s %-10s %6s words  (%s)\n" "$1" "$2" "${st:-?}" "$wc" "$(basename "$3")"
}

for d in "$root"/articles/*/; do
  slug="$(basename "$d")"
  [ "$slug" = "_template" ] && continue
  if [ -f "$d/draft.md" ]; then
    show "$slug" "-" "$d/draft.md"
  elif [ -f "$d/outline.md" ]; then
    show "$slug" "-" "$d/outline.md"
  fi
  for f in "$d"/draft.*.md; do
    [ -f "$f" ] || continue
    lang="${f##*/draft.}"; lang="${lang%.md}"
    show "$slug" "$lang" "$f"
  done
done
