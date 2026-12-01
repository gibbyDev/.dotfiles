# Dolphin file manager. Colors come from the wallpaper: matugen writes ~/.config/kdeglobals
# (modules/misc/matugen) and the KDE Qt platform theme (modules/misc/gtk.nix) applies it.
{ pkgs, ... }:

{
  home.packages = with pkgs.kdePackages; [
    dolphin
    dolphin-plugins # Git status overlays, mount ISO, etc.
    ark # Extract / compress from the right-click menu
    kio-extras # sftp://, smb://, thumbnails, archives as folders
    kio-admin # "Open as administrator"
    kdegraphics-thumbnailers # PDF, RAW and other image previews
    ffmpegthumbs # Video thumbnails
    kimageformats # WebP, AVIF, HEIF, ... previews
    qtsvg # SVG icons and previews
    kservice # kbuildsycoca6, which builds the "Open with" app list
  ];

  # Outside Plasma, Dolphin finds no applications menu and "Open with" comes up empty.
  # Point it at Plasma's menu file.
  xdg.configFile."menus/applications.menu".source =
    "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

  # Folders opened from other apps (browser downloads, etc.) open in Dolphin
  xdg.mimeApps = {
    enable = true;
    defaultApplications."inode/directory" = [ "org.kde.dolphin.desktop" ];
  };

  # Written with kwriteconfig6 on activation, so changes made in Dolphin's settings stick
  qt.kde.settings.dolphinrc = {
    General = {
      ShowFullPath = true;
      ShowFullPathInTitlebar = true;
      BrowseThroughArchives = true;
      RememberOpenedTabs = false;
      ConfirmClosingMultipleTabs = false;
      ShowStatusBar = true;
    };
    IconsMode.PreviewSize = 64;
    DetailsMode.PreviewSize = 22;
    PreviewSettings.Plugins = builtins.concatStringsSep "," [
      "appimagethumbnail"
      "audiothumbnail"
      "comicbookthumbnail"
      "cursorthumbnail"
      "directorythumbnail"
      "djvuthumbnail"
      "ebookthumbnail"
      "exrthumbnail"
      "ffmpegthumbs"
      "fontthumbnail"
      "gsthumbnail"
      "imagethumbnail"
      "jpegthumbnail"
      "kraorathumbnail"
      "opendocumentthumbnail"
      "rawthumbnail"
      "svgthumbnail"
      "windowsexethumbnail"
      "windowsimagethumbnail"
    ];
    # Hide the menu bar; the hamburger button has the same entries
    MainWindow.MenuBar = "Disabled";
  };
}
