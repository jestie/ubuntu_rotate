#!/usr/bin/env bash
# Install the wake-from-sleep fix: a user service that restarts Hanabi
# after resume, so the top bar and dock don't go missing.
# Usage: ./install-resume-fix.sh            install and start
#        ./install-resume-fix.sh --remove   stop and remove
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
LIB="$HOME/.local/share/ubuntu-rotate"
UNIT_DIR="$HOME/.config/systemd/user"
UNIT="ubuntu-rotate-resume.service"

if [ "${1:-}" = "--remove" ]; then
    systemctl --user disable --now "$UNIT" 2>/dev/null || true
    rm -f "$UNIT_DIR/$UNIT" "$LIB/hanabi-restart.sh" "$LIB/hanabi-resume-watch.sh"
    systemctl --user daemon-reload
    echo "Resume fix removed."
    exit 0
fi

mkdir -p "$LIB" "$UNIT_DIR"
install -m 755 "$HERE/resume/hanabi-restart.sh" "$HERE/resume/hanabi-resume-watch.sh" "$LIB/"
install -m 644 "$HERE/resume/$UNIT" "$UNIT_DIR/"
systemctl --user daemon-reload
systemctl --user enable --now "$UNIT"

echo "Resume fix installed. Hanabi now restarts about 5 seconds after waking."
echo "Run $LIB/hanabi-restart.sh by hand if the top bar or dock ever goes missing."
echo "Logs: journalctl --user -u $UNIT"
