#!/usr/bin/env bash
# Wait for the system to wake from sleep, then restart Hanabi once the
# displays have settled. Runs as a systemd user service.
set -uo pipefail

DELAY="${HANABI_RESUME_DELAY:-5}"
HERE="$(cd "$(dirname "$0")" && pwd)"

gdbus monitor --system --dest org.freedesktop.login1 \
    --object-path /org/freedesktop/login1 |
while read -r line; do
    case "$line" in
        *"PrepareForSleep (false,)"*)
            echo "hanabi-resume-watch: woke from sleep, restarting Hanabi in ${DELAY}s"
            sleep "$DELAY"
            "$HERE/hanabi-restart.sh"
            ;;
    esac
done
