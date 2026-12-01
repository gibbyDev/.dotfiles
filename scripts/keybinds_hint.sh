#!/usr/bin/env bash
# Show every Hyprland keybind with a readable description in rofi.
# Descriptions come from the `description` given to each bind in
# modules/hyprland/config.nix, as "Category: What it does".
# Modifiers and special keys are shown as Nerd Font icons.
# Pass -p to print to the terminal instead of opening rofi.

pkill -x rofi && exit

# Nerd Font icons for the modifiers and special keys
super=$''
alt=$'\U000f0635'
ctrl=$'\U000f0634'
shift=$'\U000f0636'
up=$''
down=$''
left=$''
right=$''
mouse=$'\U000f037d'

binds=$(hyprctl binds -j | jq -r \
  --arg super "$super" --arg alt "$alt" --arg ctrl "$ctrl" --arg shift "$shift" \
  --arg up "$up" --arg down "$down" --arg left "$left" --arg right "$right" \
  --arg mouse "$mouse" '
  def mods:
    . as $m
    | [ (if ($m / 64 | floor) % 2 == 1 then $super else empty end),
        (if ($m / 8 | floor) % 2 == 1 then $alt else empty end),
        (if ($m / 4 | floor) % 2 == 1 then $ctrl else empty end),
        (if $m % 2 == 1 then $shift else empty end) ];
  def keyname:
    {"mouse:272": $mouse, "mouse:273": $mouse,
     "Left": $left, "Right": $right, "Up": $up, "Down": $down,
     "Return": "Enter", "minus": "-", "equal": "=",
     "XF86AudioLowerVolume": "󰝞", "XF86AudioRaiseVolume": "󰝝",
     "XF86AudioMute": "󰓄", "XF86AudioPlay": "󰐊",
     "XF86AudioNext": "󰒭", "XF86AudioPrev": "󰒮",
     "XF86MonBrightnessDown": "󰃜", "XF86MonBrightnessUp": "󰃠"}[.] // .;

  [ .[] | select(.has_description)
    | { combo: ((.modmask | mods) + [.key | keyname] | join(" + ")),
        desc: .description } ]
  | unique_by(.combo + .desc)
  | map(. + { cat: (.desc | split(": ")[0]), text: (.desc | split(": ")[1:] | join(": ")) })
  | sort_by(.cat)
  | .[] | "\(.cat)\t\(.combo)\t\(.text)"
')

if [ -z "$binds" ]; then
  echo "No described keybinds found" >&2
  exit 1
fi

output=$(printf '%s\n' "$binds" | awk -F '\t' '
  { if ($1 != last) { if (last != "") print ""; print "━━ " $1 " ━━"; last = $1 }
    printf "%-22s %s\n", $2, $3 }')

if [ "$1" = "-p" ] || ! command -v rofi >/dev/null 2>&1; then
  printf '%s\n' "$output"
  exit 0
fi

rasi="$HOME/.config/rofi/user.rasi"
rofi_args=(-dmenu -i -p "Keybinds" -theme-str 'window { width: 45em; } listview { lines: 18; }')
[ -f "$rasi" ] && rofi_args+=(-config "$rasi")

printf '%s\n' "$output" | rofi "${rofi_args[@]}" >/dev/null
