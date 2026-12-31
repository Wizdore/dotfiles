#!/bin/sh
# Claude Code status line command: saves the usage limits for the bar widget and prints nothing.
f="$HOME/.cache/claude-usage.json"
limits=$(jq -ce '.rate_limits // empty') || exit 0
printf '%s\n' "$limits" > "$f.$$" && mv "$f.$$" "$f"
