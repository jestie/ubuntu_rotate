#!/usr/bin/env bash
# Render the frames and encode them into a looping VP9 WebM video.
# Usage: ./build.sh [WIDTHxHEIGHT] [OUTPUT.webm]
#   ./build.sh                         -> ubuntu-spin.webm at 1920x1080
#   ./build.sh 2560x1440 spin-1440.webm
set -euo pipefail

SIZE="${1:-1920x1080}"
OUT="${2:-ubuntu-spin.webm}"
W="${SIZE%x*}"
H="${SIZE#*x}"
HERE="$(cd "$(dirname "$0")" && pwd)"

for cmd in python3 gst-launch-1.0; do
    command -v "$cmd" >/dev/null || { echo "Missing $cmd. See README for dependencies." >&2; exit 1; }
done
python3 -c "import cairo" 2>/dev/null || { echo "Missing pycairo: sudo apt install python3-cairo" >&2; exit 1; }

FRAMES="$(mktemp -d)"
trap 'rm -rf "$FRAMES"' EXIT

echo "Rendering 900 frames at ${W}x${H}..."
python3 "$HERE/render.py" "$FRAMES" --width "$W" --height "$H"

# Bitrate scales with pixel count: about 3 Mbit/s at 1080p
BITRATE=$(( 3000000 * W * H / (1920 * 1080) ))

echo "Encoding $OUT..."
gst-launch-1.0 -q \
    multifilesrc location="$FRAMES/f%04d.png" index=0 stop-index=899 caps="image/png,framerate=30/1" \
    ! pngdec ! videoconvert ! video/x-raw,format=I420 \
    ! vp9enc deadline=1000000 cpu-used=4 threads="$(nproc)" row-mt=true \
             end-usage=vbr target-bitrate="$BITRATE" keyframe-max-dist=150 \
    ! webmmux ! filesink location="$OUT"

echo "Done: $OUT"
