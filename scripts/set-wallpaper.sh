#!/usr/bin/env bash

# -----------------------------
# CONFIGURATION
# -----------------------------
WALLPAPER_DIR="$HOME/Pictures/wallpapers"
WAYBAR_CONFIG_DIR="$HOME/.config/waybar"
ROFI_CONFIG_DIR="$HOME/.config/rofi"
INDEX_FILE="/tmp/current_wallpaper_index"
# matugen scheme type: scheme-tonal-spot, scheme-content, scheme-expressive,
# scheme-fidelity, scheme-fruit-salad, scheme-monochrome, scheme-neutral,
# scheme-rainbow or scheme-vibrant. The terminal always uses tonal-spot.
MATUGEN_SCHEME="${MATUGEN_SCHEME:-scheme-vibrant}"

# Collect wallpapers
WALLPAPERS=("${WALLPAPER_DIR}"/*)
TOTAL_WALLPAPERS=${#WALLPAPERS[@]}

# Load current index
if [[ -f "$INDEX_FILE" ]]; then
    CURRENT_INDEX=$(<"$INDEX_FILE")
else
    CURRENT_INDEX=0
fi

# -----------------------------
# HELPER FUNCTIONS
# -----------------------------

copy_current_wallpaper() {
    local wallpaper="$1"
    local wallpaper_filename=$(basename "$wallpaper")
    local output_file="$ROFI_CONFIG_DIR/current_wallpaper.$(echo "$wallpaper_filename" | awk -F. '{print $NF}')"
    
    # Remove existing file if it's read-only
    if [[ -f "$output_file" ]]; then
        chmod u+w "$output_file" 2>/dev/null || true
    fi
    
    cp "$wallpaper" "$output_file" 2>/dev/null || true
}

generate_posting_theme() {
    # Generate posting theme from the pywal-format colors matugen writes
    local WAL_COLORS="${XDG_CACHE_HOME:-$HOME/.cache}/wal/colors"
    
    if [ ! -f "$WAL_COLORS" ]; then
        return
    fi
    
    # Read colors from wal
    mapfile -t COLORS < "$WAL_COLORS"
    
    # Extract colors (wal provides 16 colors)
    BG="${COLORS[0]}"          # background
    COLOR1="${COLORS[1]}"      # red
    COLOR2="${COLORS[2]}"      # green
    COLOR3="${COLORS[3]}"      # yellow
    COLOR4="${COLORS[4]}"      # blue
    COLOR5="${COLORS[5]}"      # magenta
    COLOR6="${COLORS[6]}"      # cyan
    
    POSTING_THEME_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/posting/themes"
    mkdir -p "$POSTING_THEME_DIR"
    
    # Generate theme from pywal colors with proper variable substitution
    cat > "$POSTING_THEME_DIR/pywal.yaml" <<THEMEOF
# Posting theme generated from pywal colors
name: pywal
primary: '$COLOR4'       # Blue from wal
secondary: '$COLOR3'     # Yellow from wal
accent: '$COLOR6'        # Cyan from wal
background: '$BG'        # Black background from wal
surface: '$COLOR1'       # Dark red for panels
panel: '$COLOR2'         # Green for panel backgrounds
error: '$COLOR1'         # Red for errors
success: '$COLOR2'       # Green for success
warning: '$COLOR3'       # Yellow for warnings
dark: true

author: "pywal"
description: "Posting theme synchronized with pywal colors"

text_area:
  gutter: "bold $COLOR6"
  cursor: "reverse"
  cursor_line: "dim"
  selection: "reverse"

url:
  base: "italic $COLOR6"
  protocol: "bold $COLOR4"
  separator: "dim"

syntax:
  json_key: "italic $COLOR4"
  json_string: "$COLOR2"
  json_number: "$COLOR6"
  json_boolean: "$COLOR2"
  json_null: "underline $COLOR6"

method:
  get: "$COLOR4"
  post: "$COLOR2"
  put: "$COLOR3"
  delete: "$COLOR1"
  patch: "$COLOR6"
  options: "$COLOR5"
  head: "$COLOR5"

variable:
  resolved: "black on $COLOR2"
  unresolved: "black on $COLOR1"
THEMEOF
}

set_wallpaper() {
    local wallpaper="${WALLPAPERS[$CURRENT_INDEX]}"
    echo "Setting wallpaper: $wallpaper"

    # Change wallpaper using awww
    awww img "$wallpaper" --transition-type random

    # Stable path to the current wallpaper for the browsers' new tab pages, and a copy the
    # login screen can read (its theme config is written by matugen next)
    mkdir -p "$HOME/.cache/matugen"
    ln -sfn "$wallpaper" "$HOME/.cache/matugen/wallpaper"
    if [[ -d /var/lib/sddm-theme ]]; then
        cp -f "$wallpaper" /var/lib/sddm-theme/background 2>/dev/null || true
    fi

    # Build a color scheme from the wallpaper and render every template in
    # ~/.config/matugen/config.toml (see modules/misc/matugen). Kitty reloads itself.
    matugen image "$wallpaper" --mode dark --type "$MATUGEN_SCHEME" --continue-on-error

    # Generate posting theme from the new colors
    generate_posting_theme

    # Update Pywalfox Firefox theme (if firefox is running)
    if pgrep firefox > /dev/null; then
        pywalfox update
    fi

    # Reload Hyprland so it reads the new border colors
    hyprctl reload

    # Copy current wallpaper for Rofi preview
    copy_current_wallpaper "$wallpaper"

    # Symlink wallpaper for hyprlock
    ln -sf "$wallpaper" "$HOME/.cache/hyprlock_wallpaper"

    # Zen only reads its colors at startup, so restart it in the background
    "$HOME/.local/share/bin/reload-zen.sh" >/dev/null 2>&1 &

    # Reload swaync to apply new colors (CSS is cached until service restarts)
    systemctl --user restart swaync.service 2>/dev/null || true

    # Reload waybar to apply new colors
    pkill -SIGUSR2 waybar 2>/dev/null || true

    # Reload nvim colors in every running instance (ApplyPywalColorscheme comes from the
    # nvim config). Each nvim listens on $XDG_RUNTIME_DIR/nvim.<pid>.0 by default.
    for sock in "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/nvim.*.0; do
        [[ -S "$sock" ]] || continue
        nvim --server "$sock" --remote-expr "luaeval('ApplyPywalColorscheme and ApplyPywalColorscheme()')" >/dev/null 2>&1 || true
    done
}

next_wallpaper() {
    CURRENT_INDEX=$(( (CURRENT_INDEX + 1) % TOTAL_WALLPAPERS ))
    echo "$CURRENT_INDEX" > "$INDEX_FILE"
    set_wallpaper
}

prev_wallpaper() {
    CURRENT_INDEX=$(( (CURRENT_INDEX - 1 + TOTAL_WALLPAPERS) % TOTAL_WALLPAPERS ))
    echo "$CURRENT_INDEX" > "$INDEX_FILE"
    set_wallpaper
}
select_wallpaper_rofi() {
    local THUMB_DIR="$HOME/.cache/wallpaper-thumbs"
    mkdir -p "$THUMB_DIR"

    local selected=$(
        for wp in "${WALLPAPERS[@]}"; do
            filename="$(basename "$wp")"
            name_no_ext="${filename%.*}"

            # Portrait card for the picker (wallpaper.rasi shows 160x220 cards), cropped
            # from the center. Remade when the wallpaper file is newer than its card.
            thumb="$THUMB_DIR/${name_no_ext}_card.png"
            if [[ ! -f "$thumb" || "$wp" -nt "$thumb" ]]; then
                magick "${wp}[0]" -strip -thumbnail 320x440^ -gravity center \
                    -extent 320x440 "$thumb" 2>/dev/null || thumb="$wp"
            fi

            # IMPORTANT: real null byte + icon metadata
            printf "%s\0icon\x1f%s\n" "$filename" "$thumb"
        done | rofi -dmenu -i -show-icons \
            -theme "$HOME/.config/rofi/wallpaper.rasi"
    )

    if [[ -n "$selected" ]]; then
        for i in "${!WALLPAPERS[@]}"; do
            if [[ "$(basename "${WALLPAPERS[$i]}")" == "$selected" ]]; then
                CURRENT_INDEX=$i
                echo "$CURRENT_INDEX" > "$INDEX_FILE"
                set_wallpaper
                break
            fi
        done
    fi
}

case "$1" in
    current)
        # Re-apply the current wallpaper and its colors, e.g. at login
        set_wallpaper
        ;;
    next)
        next_wallpaper
        ;;
    prev)
        prev_wallpaper
        ;;
    rofi)
        select_wallpaper_rofi
        ;;
    *)
        echo "Usage: $0 {current|next|prev|rofi}"
        ;;
esac

