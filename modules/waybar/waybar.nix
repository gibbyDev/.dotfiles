{ pkgs, ... }:
{
  programs.waybar = {
    enable = true;
    # Start with the graphical session; mod+B still stops and starts it
    systemd.enable = true;
    package = pkgs.waybar.overrideAttrs (old: {
      mesonFlags = (old.mesonFlags or [ ]) ++ [ "-Dexperimental=true" ];
    });
  };
}
