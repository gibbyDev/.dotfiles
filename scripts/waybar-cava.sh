#!/usr/bin/env bash
# Waybar cava visualizer.
#  - Bars are coloured by height, light at the bottom to dark at the top: tertiary -> secondary -> primary -> primary_container, read from the
#    matugen colors (~/.cache/matugen/colors.css). A waybar reload (set-wallpaper.sh sends
#    SIGUSR2) restarts this script, so the gradient follows the wallpaper.
#  - While nothing is playing it prints empty lines, which makes waybar hide the module.
set -euo pipefail

BARS=16

COLORS_CSS="${XDG_CACHE_HOME:-$HOME/.cache}/matugen/colors.css"
color() { # name fallback
  local c
  c=$(sed -nE "s/^@define-color $1 (#[0-9a-fA-F]{6});.*/\1/p" "$COLORS_CSS" 2>/dev/null | head -n1)
  echo "${c:-$2}"
}
c1=$(color tertiary "#ca9ee6")
c2=$(color secondary "#babbf1")
c3=$(color primary "#8caaee")
c4=$(color primary_container "#414559")

RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp}"
pidfile="$RUNTIME_DIR/waybar-cava.pid"
if [ -f "$pidfile" ]; then
  oldpid=$(cat "$pidfile" || true)
  if [ -n "$oldpid" ] && kill -0 "$oldpid" 2>/dev/null; then
    kill "$oldpid" 2>/dev/null || true
    sleep 0.1
  fi
fi
echo $$ > "$pidfile"

config_file=$(mktemp "$RUNTIME_DIR/waybar-cava.XXXXXX.conf")
cleanup() { rm -f "$config_file" "$pidfile"; }
trap cleanup EXIT INT TERM

cat >"$config_file" <<CONF
[general]
framerate = 30
bars = $BARS

[input]
method = pulse
source = auto

[smoothing]
noise_reduction = 70

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
CONF

cava -p "$config_file" | gawk -v n="$BARS" -v c1="$c1" -v c2="$c2" -v c3="$c3" -v c4="$c4" '
function hex(c, i) { return strtonum("0x" substr(c, 2 + 2 * i, 2)) }
function mix(a, b, t, i, s) {
  s = "#"
  for (i = 0; i < 3; i++) s = s sprintf("%02x", hex(a, i) + (hex(b, i) - hex(a, i)) * t + 0.5)
  return s
}
BEGIN {
  FS = ";"
  split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █", L, " ")
  # One colour per level (0-7), light at the bottom to dark at the top: c1 -> c2 -> c3 -> c4
  s[0] = c1; s[1] = c2; s[2] = c3; s[3] = c4
  for (l = 0; l < 8; l++) {
    t = l / 7 * 3
    k = int(t); if (k > 2) k = 2
    col[l] = mix(s[k], s[k + 1], t - k)
  }
}
{
  sum = 0; out = ""
  for (i = 1; i <= n; i++) {
    sum += $i
    out = out "<span foreground=\"" col[$i] "\">" L[$i + 1] "</span>"
  }
  print (sum == 0 ? "" : out)
  fflush()
}'
