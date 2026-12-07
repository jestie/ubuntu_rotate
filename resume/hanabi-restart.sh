#!/usr/bin/env bash
# Restart Hanabi cleanly: stop the extension, kill any leftover renderer
# processes, start it again. Fixes the top bar and dock vanishing after
# the laptop wakes from sleep. Safe to run by hand at any time.
set -uo pipefail

UUID="hanabi-extension@jeffshee.github.io"
PATTERN="^gjs .*$UUID/renderer/renderer\.js"

count=$(pgrep -fc "$PATTERN" || true)
echo "hanabi-restart: $count renderer process(es) running before restart"

gnome-extensions disable "$UUID"
sleep 1
pkill -f "$PATTERN" 2>/dev/null || true
sleep 1
gnome-extensions enable "$UUID"
echo "hanabi-restart: Hanabi restarted"
