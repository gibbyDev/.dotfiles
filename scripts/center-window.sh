#!/usr/bin/env bash

# Toggle window to centered square aspect mode in Hyprland
# When active: window maintains square aspect ratio and is centered with gaps on sides
# When inactive: window returns to normal tiling behavior

STATE_FILE="/tmp/hypr_center_window_state_$(hyprctl monitors -j | jq -r '.[0].id')"

# Get the active window ID
ACTIVE_WINDOW=$(hyprctl activewindow -j | jq -r '.address')

if [ -z "$ACTIVE_WINDOW" ] || [ "$ACTIVE_WINDOW" == "null" ]; then
    exit 1
fi

# Check if this window is already in centered mode
if [ -f "$STATE_FILE" ] && grep -q "$ACTIVE_WINDOW" "$STATE_FILE" 2>/dev/null; then
    # Disable centered mode
    rm -f "$STATE_FILE"
    
    # Return window to normal sizing
    hyprctl dispatch setprop address:$ACTIVE_WINDOW "no_border" 0
    
else
    # Enable centered mode
    echo "$ACTIVE_WINDOW" > "$STATE_FILE"
    
    # Get monitor info
    MONITOR_JSON=$(hyprctl monitors -j | jq -r '.[0]')
    MONITOR_WIDTH=$(echo "$MONITOR_JSON" | jq -r '.width')
    MONITOR_HEIGHT=$(echo "$MONITOR_JSON" | jq -r '.height')
    
    # Calculate square size (use smaller dimension to fit on screen)
    SIZE=$((MONITOR_HEIGHT < MONITOR_WIDTH ? MONITOR_HEIGHT - 20 : MONITOR_WIDTH - 20))
    
    # Resize window to square
    hyprctl dispatch resizewindowpixel "exact $SIZE $SIZE"
    
    # Center the window
    X_POS=$(( (MONITOR_WIDTH - SIZE) / 2 ))
    Y_POS=$(( (MONITOR_HEIGHT - SIZE) / 2 ))
    
    hyprctl dispatch movewindowpixel "exact $X_POS $Y_POS"
    
    # Make it floating so positioning works correctly
    hyprctl dispatch togglefloating
fi
