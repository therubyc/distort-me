#!/bin/bash
# Distort Me CI: locate the Adobe Photoshop SDK that a workflow step fetched
# into ./sdk (never part of the repo). Prints nothing and exits 0 when no SDK
# is there, so the plug-in build can skip cleanly.
# Usage: tools/ci/find-sdk.sh <sdk dir> <win|mac>
# Writes "dir=<folder that contains pluginsdk>" to $GITHUB_OUTPUT.
root="$1"; os="$2"
[ -d "$root" ] || exit 0
# Adobe's zips sometimes hold another zip: unpack those once.
find "$root" -name '*.zip' | while read -r z; do
  python -m zipfile -e "$z" "${z%.zip}" 2>/dev/null || python3 -m zipfile -e "$z" "${z%.zip}"
done
hits=$(find "$root" -path '*pluginsdk/photoshopapi/photoshop/PIFilter.h' 2>/dev/null)
[ -n "$hits" ] || { echo "No PIFilter.h under $root"; exit 0; }
pick=$(printf '%s\n' "$hits" | grep -i "$os" | head -n1)
[ -n "$pick" ] || pick=$(printf '%s\n' "$hits" | head -n1)
dir="${pick%/pluginsdk/photoshopapi/photoshop/PIFilter.h}"
command -v cygpath >/dev/null && dir=$(cygpath -m "$dir")   # Windows: C:/... for CMake
echo "Photoshop SDK: $dir"
echo "dir=$dir" >> "$GITHUB_OUTPUT"
