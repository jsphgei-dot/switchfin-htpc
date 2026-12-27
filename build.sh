#!/usr/bin/env bash
# Builds the patched Switchfin flatpak bundle, which CI tests and tools/release.sh releases. BUILD_JOBS caps the jobs
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
app=fun.dragonfly.switchfin
work=${XDG_CACHE_HOME:-$HOME/.cache}/switchfin-htpc
bundle=$work/switchfin-htpc.flatpak

mkdir -p "$work"
flatpak install --user -y --noninteractive --or-update flathub org.flatpak.Builder
# The branch is Flathub's, so this build takes the place of Flathub's and the shortcuts keep working
flatpak run --env=FLATPAK_USER_DIR="$HOME/.local/share/flatpak" --command=flatpak-builder org.flatpak.Builder \
    --user --install-deps-from=flathub --force-clean --disable-rofiles-fuse --ccache ${BUILD_JOBS:+--jobs="$BUILD_JOBS"} \
    --default-branch=stable --state-dir="$work/state" --repo="$work/repo" "$work/build" "$here/$app.yaml"
flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo "$work/repo" "$bundle" "$app" stable
echo "Built $bundle"
