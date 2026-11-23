#!/usr/bin/env bash
# Restart Zen so it re-reads the wallpaper colors in ~/.cache/matugen/zen.css.
#
# Zen only loads userChrome.css at startup and has no way to reload it, so this closes
# the window and starts it again on the same workspace. Zen restores its tabs and
# spaces on start. Called by set-wallpaper.sh; does nothing if Zen is not running.
# Set ZEN_RELOAD=0 to skip it.

[[ "${ZEN_RELOAD:-1}" == "0" ]] && exit 0

# Two wallpaper changes in a row should restart Zen once, not twice
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/reload-zen.lock"
flock -n 9 || exit 0

zen=$(hyprctl -j clients | jq -r '[.[] | select(.class | test("^zen"))][0] // empty')
[[ -z "$zen" ]] && exit 0

address=$(jq -r '.address' <<<"$zen")
workspace=$(jq -r '.workspace.id' <<<"$zen")
class=$(jq -r '.class' <<<"$zen")

hyprctl dispatch "hl.dsp.window.close({ window = \"address:${address}\" })" >/dev/null

# Wait for the old process to exit so the profile lock is released
for _ in $(seq 1 30); do
    pgrep -f "bin/${class}( |\$)" >/dev/null || break
    sleep 0.5
done

hyprctl dispatch "hl.dsp.exec_cmd(\"[workspace ${workspace} silent] ${class}\")" >/dev/null
