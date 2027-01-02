#!/usr/bin/env bash
# One private folder per brand.
set -euo pipefail

usage() {
  cat <<'TEXT'
Usage: ./studio brand new "Brand Name"          Create the brand's folder
       ./studio brand video "Brand Name" TITLE  Create a dated folder for one video
       ./studio brand list                      Show all brands

Folders are kept in brands/, which Git does not track.
TEXT
}

slug() {
  local text
  text="$(tr '[:upper:]' '[:lower:]' <<<"$1" | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
  [[ -n "$text" ]] || { echo "Use a name with English letters or numbers: $1" >&2; exit 2; }
  echo "$text"
}

case "${1:-}" in
  new)
    [[ $# -eq 2 ]] || { usage >&2; exit 2; }
    folder="$BRANDS_DIR/$(slug "$2")"
    [[ ! -e "$folder" ]] || { echo "This brand already exists: $folder" >&2; exit 1; }
    mkdir -p "$folder"/{assets,research,videos}
    { printf '# %s\n\n' "$2"; cat "$STUDIO_ROOT/tools/brand/template.md"; } >"$folder/BRAND.md"
    echo "$folder"
    ;;
  video)
    [[ $# -eq 3 ]] || { usage >&2; exit 2; }
    brand="$BRANDS_DIR/$(slug "$2")"
    [[ -f "$brand/BRAND.md" ]] || { echo "No such brand. Create it: ./studio brand new \"$2\"" >&2; exit 1; }
    folder="$brand/videos/$(date +%F)-$(slug "$3")"
    mkdir -p "$folder"/{scenes,final}
    echo "$folder"
    ;;
  list)
    for file in "$BRANDS_DIR"/*/BRAND.md; do
      [[ -f "$file" ]] || { echo "No brands yet."; break; }
      basename "$(dirname "$file")"
    done
    ;;
  "" | -h | --help) usage ;;
  *) usage >&2; exit 2 ;;
esac
