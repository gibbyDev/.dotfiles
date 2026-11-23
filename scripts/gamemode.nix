{ pkgs }:

pkgs.writeShellScriptBin "gamemode" ''
  # Toggle animations on/off for gaming mode
  status=$(${pkgs.hyprland}/bin/hyprctl getoption animations:enabled | grep -oP '^(bool|int): \K\S+')

  if [ "$status" = "true" ] || [ "$status" = "1" ]; then
    # Disable animations
    ${pkgs.hyprland}/bin/hyprctl eval 'hl.config({ animations = { enabled = false } })'
    ${pkgs.libnotify}/bin/notify-send "Gamemode: ON" "Animations disabled"
  else
    # Enable animations
    ${pkgs.hyprland}/bin/hyprctl eval 'hl.config({ animations = { enabled = true } })'
    ${pkgs.libnotify}/bin/notify-send "Gamemode: OFF" "Animations enabled"
  fi
''
