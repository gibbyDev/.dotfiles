# Left-side app dock (nwg-dock-hyprland). Toggled with mod+Shift+B, see config.nix.
# Pinned apps live in ~/.cache/nwg-dock-pinned (right-click an icon to pin/unpin).
{ lib, pkgs, ... }:
let
  icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake-white.svg";
in
{
  home.packages = [ pkgs.nwg-dock-hyprland ];

  systemd.user.services.nwg-dock = {
    Unit = {
      Description = "nwg-dock-hyprland app dock";
      PartOf = [ "hyprland-session.target" ];
      After = [ "hyprland-session.target" ];
    };
    Service = {
      # -x: reserve screen space so tiled windows shift up while the dock is shown
      # -lp start -ico -c: Nix logo launcher first, opening the fullscreen rofi grid (same as the waybar logo)
      ExecStart = "${pkgs.nwg-dock-hyprland}/bin/nwg-dock-hyprland -x -lp start -ico ${icon} -c 'rofi -show drun -theme fullscreen-grid' -p left -i 30 -ml 6";
      Restart = "on-failure";
    };
    # Not WantedBy: the dock starts hidden and is shown on demand with the keybind.
  };

  # Icons only: no background, a faint highlight on hover and for the active app
  xdg.configFile."nwg-dock-hyprland/style.css".text = ''
    window { background: transparent; border: none; }
    #box { background: transparent; border: none; padding: 6px 0; margin: 0; }
    button, image { background: none; border: none; box-shadow: none; outline: none; }
    button { padding: 6px 4px; margin: 2px 0; border-radius: 10px; }
    button:hover { background-color: rgba(255, 255, 255, 0.15); }
    #active { background-color: rgba(255, 255, 255, 0.08); }
  '';

  # Pinned apps, left to right after the launcher: desktop file names without ".desktop"
  # (see `ls /run/current-system/sw/share/applications ~/.nix-profile/share/applications`).
  # Managed here, so pinning/unpinning from the dock's right-click menu won't stick.
  home.file.".cache/nwg-dock-pinned".text = lib.concatMapStrings (a: a + "\n") [
    "zen-beta"
    "kitty"
    "com.anthropic.Claude"
    "org.kde.dolphin"
    "spotify"
    "md.obsidian.Obsidian"
    "com.obsproject.Studio"
  ];
}
