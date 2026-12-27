#!/usr/bin/env bash
# Plays a made up clip in the installed Switchfin with blank settings, off screen and with no network, and fails unless
# every frame was drawn with GL_BLEND off. $1 is the flatpak installation (--user by default)
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d "$PWD/gl-state.XXXXXX")
trap 'rm -rf "$work"' EXIT
sdk=org.freedesktop.Sdk//$(sed -nE "s/^runtime-version: '(.*)'/\1/p" "$here/../fun.dragonfly.switchfin.yaml")
flatpak run --user --filesystem="$work" --filesystem="$here:ro" --command=gcc "$sdk" \
    -O2 -shared -fPIC -o "$work/shim.so" "$here/gl_state_shim.c" -ldl
mkdir -p "$work/config/Switchfin"
echo '{"setting":{"fullscreen":false},"users":[],"servers":[]}' > "$work/config/Switchfin/config.json"
app=(flatpak run "${1:---user}" --unshare=network --nosocket=wayland --nosocket=x11 --nosocket=fallback-x11
    --nosocket=pulseaudio --filesystem="$work")
"${app[@]}" --command=ffmpeg fun.dragonfly.switchfin -v error -f lavfi -i testsrc=size=640x360:rate=24:duration=20 \
    -c:v mpeg4 "$work/clip.mkv"
set +e
"${app[@]}" --env=XDG_CONFIG_HOME="$work/config" --env=SDL_VIDEODRIVER=offscreen --env=SDL_AUDIODRIVER=dummy \
    --env=GL_STATE_LOG="$work/frames" --env=LD_PRELOAD="$work/shim.so" \
    --command=timeout fun.dragonfly.switchfin 12 /app/bin/Switchfin "$work/clip.mkv" > "$work/log" 2>&1
set -e
[ -s "$work/frames" ] || { tail -20 "$work/log"; echo "Switchfin drew no video"; exit 1; }
read -r frames blended < "$work/frames"
echo "$blended of $frames frames were drawn with GL_BLEND on"
[ "$frames" -ge 50 ] && [ "$blended" = 0 ]
