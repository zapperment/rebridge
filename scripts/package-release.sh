#!/usr/bin/env bash
# Builds the production version of the Launchpad codecs, their codec
# definition and their maps and packs them, with installation instructions,
# into a zip for anyone to download. The files sit in the zip as they do in
# Reason's Remote folder.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root_dir="$(cd "$script_dir/.." && pwd)"
cd "$root_dir"

usage() {
  echo "Usage: $(basename "$0")" >&2
  echo "" >&2
  echo "  packages the codecs of all the Novation Launchpads, for Launchnik" >&2
}

if [[ $# -ne 0 ]]; then
  usage
  exit 1
fi

launchpads=(LPM LPMK2 LPMMK3 LPP LPPMK3 LPX)
codec_definition="Launchpad for Launchnik.luacodec"
zip_name="Launchpad-remote-codecs-for-Launchnik.zip"
constants="src/lpcommon/config/constants.lua"
readme_template="src/reason/release/LP.readme.txt"
codecs_dist_dir="dist/REASON_REMOTE_CODECS_NOVATION"
maps_dist_dir="dist/REASON_REMOTE_MAPS_NOVATION"
release_dir="temp/release"
stage_dir="$release_dir/LP"
zip_path="$release_dir/$zip_name"

version="$(sed -n 's/^ *softwareVersion *= *"\(.*\)".*/\1/p' "$constants")"
if [[ -z "$version" ]]; then
  echo "Error: no softwareVersion in $constants" >&2
  exit 1
fi
build_date="$(date -u +%Y-%m-%d)"
commit="$(git rev-parse --short HEAD)"

./build.sh LP

rm -rf "$stage_dir" "$zip_path"
codecs_dir="$stage_dir/Remote/Codecs/Lua Codecs/Novation"
maps_dir="$stage_dir/Remote/Maps/Novation"
mkdir -p "$codecs_dir" "$maps_dir"
cp "$codecs_dist_dir/$codec_definition" "$codecs_dir/"
expected_files=(
  "Remote/Codecs/Lua Codecs/Novation/$codec_definition"
  "readme.txt"
)
for launchpad in "${launchpads[@]}"; do
  cp "$codecs_dist_dir/$launchpad.lua" \
     "$codecs_dist_dir/$launchpad.png" \
     "$codecs_dir/"
  cp "$maps_dist_dir/$launchpad.remotemap" "$maps_dir/"
  expected_files+=(
    "Remote/Codecs/Lua Codecs/Novation/$launchpad.lua"
    "Remote/Codecs/Lua Codecs/Novation/$launchpad.png"
    "Remote/Maps/Novation/$launchpad.remotemap"
  )
done

# Windows line endings, so that any text editor shows the lines
sed -e "s/@VERSION@/$version/g" \
    -e "s/@BUILD_DATE@/$build_date/g" \
    -e "s/@COMMIT@/$commit/g" \
    "$readme_template" |
  awk '{ printf "%s\r\n", $0 }' > "$stage_dir/readme.txt"

if grep -q '@[A-Z_]*@' "$stage_dir/readme.txt"; then
  echo "Error: readme.txt still has placeholders:" >&2
  grep '@[A-Z_]*@' "$stage_dir/readme.txt" >&2
  exit 1
fi

# zip reads the variables ZIP and ZIPOPT as extra command-line arguments
(cd "$stage_dir" &&
  env -u ZIP -u ZIPOPT zip -q -r -X "$root_dir/$zip_path" readme.txt Remote)

# The zip must hold exactly these files, in these places
expected="$(printf '%s\n' "${expected_files[@]}" | sort)"
actual="$(zipinfo -1 "$zip_path" | grep -v '/$' | sort)"
if [[ "$actual" != "$expected" ]]; then
  echo "Error: the zip holds the wrong files" >&2
  echo "Expected:" >&2
  echo "$expected" >&2
  echo "Actual:" >&2
  echo "$actual" >&2
  exit 1
fi

# The production codec definition, not the dev one with its log port
if grep -q 'developer version' "$codecs_dir/$codec_definition"; then
  echo "Error: $codec_definition is the dev version" >&2
  exit 1
fi

echo "Package: success ($zip_path, version $version, commit $commit)"
