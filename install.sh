#!/usr/bin/env bash
# Copy the video into ~/Videos/Wallpapers and point the Hanabi extension at it.
# Usage: ./install.sh [VIDEO.webm]   (defaults to the bundled ubuntu-spin.webm)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="${1:-$HERE/ubuntu-spin.webm}"
DEST_DIR="$HOME/Videos/Wallpapers"
DEST="$DEST_DIR/$(basename "$SRC")"
UUID="hanabi-extension@jeffshee.github.io"
SCHEMA="io.github.jeffshee.hanabi-extension"

[ -f "$SRC" ] || { echo "Video not found: $SRC" >&2; exit 1; }

mkdir -p "$DEST_DIR"
cp "$SRC" "$DEST"
echo "Copied video to $DEST"

# Not grep -q: it exits early, gsettings gets SIGPIPE and pipefail reports failure
has_schema() { "$@" list-schemas | grep -x "$SCHEMA" >/dev/null; }

# Hanabi installed per-user keeps its schema in one of these places
GS=(gsettings)
if ! has_schema gsettings; then
    for d in "$HOME/.local/share/gnome-shell/extensions/$UUID/schemas" \
             "$HOME/.local/share/glib-2.0/schemas"; do
        if [ -f "$d/gschemas.compiled" ] && \
           has_schema env GSETTINGS_SCHEMA_DIR="$d" gsettings; then
            GS=(env GSETTINGS_SCHEMA_DIR="$d" gsettings)
            break
        fi
    done
fi

if ! has_schema "${GS[@]}"; then
    echo
    echo "Hanabi isn't installed yet. Install it (see README), then run this script again,"
    echo "or open Hanabi's settings and choose $DEST as the video."
    exit 1
fi

"${GS[@]}" set "$SCHEMA" video-path "$DEST"
"${GS[@]}" set "$SCHEMA" mute true

if command -v gnome-extensions >/dev/null; then
    gnome-extensions enable "$UUID" 2>/dev/null || true
fi

echo "Hanabi now plays $DEST"
echo "If nothing moves yet, log out and back in once."
