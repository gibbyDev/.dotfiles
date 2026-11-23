{ pkgs, ... }:
{
  home.packages = [ pkgs.awww ];

  systemd.user.targets.hyprland-session.Unit.Wants = [ "xdg-desktop-autostart.target" ];

  # Hyprland 0.57+ only reads hyprland.lua; the hyprlang .conf format is gone.
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    xwayland.enable = true;
  };
}
