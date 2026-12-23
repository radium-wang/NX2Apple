#!/bin/bash
# Build the separate RP Duo Mac variant from the pinned release engine tree.
set -euo pipefail

if [[ $# != 2 ]]; then
    echo 'usage: bundle-mac-engine.sh ENGINE_TREE RESOURCES_DIRECTORY' >&2
    exit 2
fi

integration="$(cd "$(dirname "$0")" && pwd)"
tools_dir="$integration/../../frontend/tools"
source_tree="$1"
destination="$2/rpduo-engine"
base_id="$(cat "$source_tree/.engine-id")"
if [[ "$base_id" != 100a5f2fe9e5ec6425ac80c54e3ea555ca089baf-5d39404aa117 ]]; then
    exit 0
fi

test ! -e "$destination"
work="$(mktemp -d "$2/.rpduo-engine.XXXXXX")"
trap 'rm -rf -- "$work"' EXIT
stage="$work/tree"
cp -cR "$source_tree" "$stage"
direct_patch="$integration/patches/DirectEngine-v1.5.4.patch"
patch -s -F 0 -N -p1 -d "$stage" < "$direct_patch"

digest="$({ printf '%s\n' "$base_id"; cat "$direct_patch"; } | shasum -a 256 | cut -c1-12)"
printf '%s\n' "$base_id" > "$stage/.rpduo-base-engine-id"
printf '%s-%s\n' "${base_id%-*}" "$digest" > "$stage/.engine-id"
cp -cR "$stage" "$work/bundle"
"$tools_dir/sign_engine_tree.sh" "$work/bundle" "$stage"
mv "$work/bundle" "$destination"
echo "RP Duo engine in the bundle: $(cat "$destination/.engine-id")"
