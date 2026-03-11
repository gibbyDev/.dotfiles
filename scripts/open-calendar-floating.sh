#!/usr/bin/env bash

# Open Google Calendar as a floating window in Firefox

# Open Firefox with Google Calendar
firefox --new-window "https://calendar.google.com" &

# Wait a moment for the window to open
sleep 1

# Get the PID of the Firefox window that just opened
WINDOW_PID=$!

# Use hyprctl to make it floating
# Get the window address by searching for the calendar window
WINDOW_ADDRESS=$(hyprctl clients -j | jq -r ".[] | select(.title | contains(\"Calendar\")) | .address" | head -1)

if [ ! -z "$WINDOW_ADDRESS" ]; then
    hyprctl dispatch togglefloating "address:$WINDOW_ADDRESS"
fi
