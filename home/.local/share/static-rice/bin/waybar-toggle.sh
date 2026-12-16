#!/usr/bin/env bash
# Toggle only the static-rice waybar, never the live session's bar.
set -u
pkill -SIGUSR1 -f "waybar.*static-rice/config/waybar/config.jsonc" 2>/dev/null || true
