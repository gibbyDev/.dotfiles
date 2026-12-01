# Builds the "Papirus-Matugen" icon theme: Papirus-Dark's blue folder icons recolored with
# the wallpaper colors. Everything else falls through to Papirus-Dark (Inherits).
# Run by matugen (modules/misc/matugen) after each wallpaper change.
#
# Usage: papirus-matugen-folders FOLDER_HEX SYMBOL_HEX

front=$1  # folder body
symbol=$2 # glyph drawn on special folders (Downloads, Music, ...)

# The back of a Papirus folder is the body color ~15% darker
darken() {
  local h=${1#\#}
  printf '#%02x%02x%02x' \
    $((16#${h:0:2} * 85 / 100)) $((16#${h:2:2} * 85 / 100)) $((16#${h:4:2} * 85 / 100))
}
back=$(darken "$front")

src=@papirus@/share/icons/Papirus-Dark
icons="${XDG_DATA_HOME:-$HOME/.local/share}/icons"
dest="$icons/Papirus-Matugen"
mkdir -p "$icons"
tmp=$(mktemp -d "$dest.XXXXXX")

sizes=(16 22 24 32 48 64 96 128)
dirs=()
sections=""
for n in "${sizes[@]}"; do
  size="${n}x${n}"
  [ -d "$src/$size/places" ] || continue
  mkdir -p "$tmp/$size/places"
  dirs+=("$size/places")
  sections+=$'\n'"[$size/places]"$'\n'"Context=Places"$'\n'"Size=$n"$'\n'"Type=Fixed"$'\n'

  # Every icon drawn in Papirus blue: folder-blue-*.svg and the generic names linked to it
  # (folder.svg, user-home.svg, desktop.svg, ...). Other folder colors use other hexes.
  # One grep, cp and sed per size keeps this to about a second.
  mapfile -t blue < <(grep -lis '#5294e2' "$src/$size/places"/*.svg || true)
  [ "${#blue[@]}" -gt 0 ] || continue
  cp -L --no-preserve=mode "${blue[@]}" "$tmp/$size/places/"
  sed -i -e "s/#5294e2/$front/gI" -e "s/#4877b1/$back/gI" -e "s/#1d344f/$symbol/gI" \
    "$tmp/$size/places"/*.svg
done

(
  IFS=,
  cat >"$tmp/index.theme" <<EOF
[Icon Theme]
Name=Papirus-Matugen
Comment=Papirus-Dark with folders in the wallpaper colors
Inherits=Papirus-Dark,breeze-dark,hicolor
Example=folder
FollowsColorScheme=true
Directories=${dirs[*]}
$sections
EOF
)

# Swap the new theme in
rm -rf "$dest.old"
[ -d "$dest" ] && mv "$dest" "$dest.old"
mv "$tmp" "$dest"
rm -rf "$dest.old"

# Drop KDE's icon cache and tell running KDE apps to reload their icons
rm -f "${XDG_CACHE_HOME:-$HOME/.cache}/icon-cache.kcache"
dbus-send --session --type=signal /KIconLoader org.kde.KIconLoader.iconChanged int32:0 || true
