#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
codecs_src_dir="src/reason/codecs/novation"
codecs_dist_dir="dist/REASON_REMOTE_CODECS_NOVATION"
maps_src_dir="src/reason/maps/novation"
maps_dist_dir="dist/REASON_REMOTE_MAPS_NOVATION"

env_file="$script_dir/.env"

usage() {
  echo "Usage: $(basename "$0") <controller> [--dev] [--verbose]" >&2
  echo "" >&2
  echo "  controller   the controller to build for, one of:" >&2
  echo "                 LCXL3   Novation Launch Control XL3" >&2
  echo "                 LP      all the Novation Launchpads, for Launchnik" >&2
  echo "  --dev        build the dev version" >&2
  echo "  --verbose    print more output" >&2
}

verbose=false
dev=false
controller=""

for arg in "$@"; do
  case "$arg" in
    --verbose) verbose=true ;;
    --dev) dev=true ;;
    -*)
      echo "Error: unknown option '$arg'" >&2
      usage
      exit 1
      ;;
    *)
      if [[ -n "$controller" ]]; then
        echo "Error: only one controller may be specified (got '$controller' and '$arg')" >&2
        usage
        exit 1
      fi
      controller="$(echo "$arg" | tr '[:lower:]' '[:upper:]')"
      ;;
  esac
done

if [[ -z "$controller" ]]; then
  echo "Error: missing required argument 'controller'" >&2
  usage
  exit 1
fi

case "$controller" in
  LCXL3|LP) ;;
  *)
    echo "Error: unsupported controller '$controller'" >&2
    usage
    exit 1
    ;;
esac

log() { echo "$@"; }
log_verbose() { [[ "$verbose" == true ]] && echo "$@"; return 0; }

# Building needs none of the paths in .env, so it may be missing (as it is on
# GitHub Actions)
if [[ -f "$env_file" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$env_file"
  set +a
fi

# luabundler is one of the project's dependencies; yarn puts their commands on
# the path, but this script also runs without yarn (as scripts/package-release.sh
# runs it on GitHub Actions)
PATH="$script_dir/node_modules/.bin:$PATH"

log_verbose "Building for controller ${controller}"

# The Launchpads are built together, as their codecs share one codec
# definition, which lists the models of all of them
launchpads=(LPM LPMK2 LPMMK3 LPP LPPMK3 LPX)
lp_codec_definition="Launchpad for Launchnik"

if [[ "$controller" == LP ]]; then
  surfaces=("${launchpads[@]}")
else
  surfaces=("$controller")
fi

# The dist dirs are shared by all controllers, so only replace this controller's files
log_verbose "Preparing dist dirs"
mkdir -p "${codecs_dist_dir}" "${maps_dist_dir}"
for surface in "${surfaces[@]}"; do
  # Each Launchpad had a codec definition of its own before they shared one;
  # removing it here keeps Reason from listing the Launchpad twice
  rm -f "${codecs_dist_dir}/${surface}.lua" \
        "${codecs_dist_dir}/${surface}.luacodec" \
        "${codecs_dist_dir}/${surface}.png" \
        "${maps_dist_dir}/${surface}.remotemap"
done
if [[ "$controller" == LP ]]; then
  rm -f "${codecs_dist_dir}/${lp_codec_definition}.luacodec"
fi

for surface in "${surfaces[@]}"; do
  log_verbose "Building remote codec ${surface}"
  if ! luabundler bundle "${codecs_src_dir}/${surface}.lua" -p "?.lua" -o "${codecs_dist_dir}/${surface}.lua"; then
      log "Error: bundling the Lua script of ${surface} failed"
      exit 1
  fi

  if $dev; then
    log_verbose "Copying dev version files of ${surface}"
    cp "${codecs_src_dir}/${surface}.dev.png" "${codecs_dist_dir}/${surface}.png"
    cp "${maps_src_dir}/${surface}.dev.remotemap" "${maps_dist_dir}/${surface}.remotemap"
  else
    log_verbose "Copying prod version files of ${surface}"
    cp "${codecs_src_dir}/${surface}.png" "${codecs_dist_dir}/"
    cp "${maps_src_dir}/${surface}.remotemap" "${maps_dist_dir}/"
  fi
done

if [[ "$controller" == LP ]]; then
  codec_definition="$lp_codec_definition"
else
  codec_definition="$controller"
fi
log_verbose "Copying codec definition ${codec_definition}"
if $dev; then
  cp "${codecs_src_dir}/${codec_definition}.dev.luacodec" "${codecs_dist_dir}/${codec_definition}.luacodec"
else
  cp "${codecs_src_dir}/${codec_definition}.luacodec" "${codecs_dist_dir}/"
fi

log "Build: success (${controller}$($dev && echo ", dev"))"
