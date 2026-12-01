{
  config,
  pkgs,
  lib,
  ...
}:

let
  cacheDir = config.xdg.cacheHome;
  isValidUser = config.home.username != "cody";
in
{
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    twemoji-color-font
    noto-fonts-color-emoji
  ];

  gtk = {
    enable = true;

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };

    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };

    cursorTheme = {
      name = "Bibata-Modern-Classic";
      package = pkgs.bibata-cursors;
      size = 16;
    };

    gtk3.extraCss = lib.mkIf isValidUser ''
      @import url("file://${cacheDir}/matugen/gtk.css");
    '';

    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.theme = config.gtk.theme;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;

    gtk4.extraCss = lib.mkIf isValidUser ''
      @import url("file://${cacheDir}/matugen/gtk.css");
    '';
  };

  # The KDE platform theme reads ~/.config/kdeglobals, which matugen writes from the
  # wallpaper (modules/misc/matugen), so Dolphin and other Qt apps follow the theme.
  qt = {
    enable = true;
    platformTheme.name = "kde";
    style.name = "breeze";
  };

  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 16;
  };
}
