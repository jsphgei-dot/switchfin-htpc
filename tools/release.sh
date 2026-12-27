#!/usr/bin/env bash
# Releases the builds given as arguments, signed with the key in SWITCHFIN_SIGNING_KEY_FILE
set -euo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
repo=jsphgei-dot/switchfin-htpc
key=${SWITCHFIN_SIGNING_KEY_FILE:?names no signing key, so nothing was released}
version=$(tr -d '[:space:]' < "$here/upstream-version")
files=()
for build in "$@"; do
    rm -f "$build.sig"
    ssh-keygen -q -Y sign -f "$key" -n switchfin-htpc "$build"
    files+=("$build" "$build.sig")
done
count=$(gh release list --repo "$repo" --limit 100 --json tagName --jq "[.[] | select(.tagName | startswith(\"$version-htpc\"))] | length")
tag=$version-htpc$((count + 1))
notes="Switchfin $version with these patches"$'\n'
for p in "$here"/patches/htpc/*.patch; do
    notes+=$'\n'"* $(sed -n '/^Subject:/,/^$/p' "$p" | tr -s '\n ' ' ' | sed -E 's/^Subject: (\[PATCH[^]]*\] )?//; s/ $//')"
done
gh release create "$tag" "${files[@]}" --repo "$repo" --target "$(git -C "$here" rev-parse HEAD)" --title "Switchfin $tag" --notes "$notes"
echo "Released $tag"
