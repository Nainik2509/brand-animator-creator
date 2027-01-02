#!/usr/bin/env bash
# One private folder per brand: selected when it exists, created when it does not.
set -euo pipefail

usage() {
  cat <<'TEXT'
Usage: ./studio brand use "Brand Name"          Select the brand's folder, or create it
       ./studio brand video "Brand Name" TITLE  The same, plus a dated folder for one video
       ./studio brand list                      Show all brands

Prints the folder to work in. Folders are kept in brands/, which Git does not track.
TEXT
}

# "Café Luna" and "cafe luna" give the same folder name: cafe-luna
slug() {
  local text
  text="$(iconv -f UTF-8 -t ASCII//TRANSLIT <<<"$1" 2>/dev/null | tr -d "\"'\`^~" |
    tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')" || true
  [[ -n "$text" ]] || { echo "Write the name in English letters: $1" >&2; exit 2; }
  echo "$text"
}

use_brand() {
  local name folder
  name="$(slug "$1")"
  folder="$BRANDS_DIR/$name"
  if [[ -f "$folder/BRAND.md" ]]; then
    echo "Selected existing brand: $name" >&2
  else
    mkdir -p "$folder"/{assets,research,videos}
    { printf '# %s\n\n' "$1"; cat "$STUDIO_ROOT/tools/brand/template.md"; } >"$folder/BRAND.md"
    echo "Created new brand: $name" >&2
  fi
  echo "$folder"
}

case "${1:-}" in
  use)
    [[ $# -eq 2 ]] || { usage >&2; exit 2; }
    use_brand "$2"
    ;;
  video)
    [[ $# -eq 3 ]] || { usage >&2; exit 2; }
    title="$(slug "$3")"
    brand="$(use_brand "$2")"
    folder="$brand/videos/$(date +%F)-$title"
    mkdir -p "$folder"/{scenes,final}
    echo "$folder"
    ;;
  list)
    for file in "$BRANDS_DIR"/*/BRAND.md; do
      [[ -f "$file" ]] || { echo "No brands yet."; break; }
      echo "$(basename "$(dirname "$file")"): $(sed -n '1s/^# //p' "$file")"
    done
    ;;
  "" | -h | --help) usage ;;
  *) usage >&2; exit 2 ;;
esac
