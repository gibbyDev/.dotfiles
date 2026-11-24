# Wallpaper-based color schemes with matugen (Material You).
#
# set-wallpaper.sh runs `matugen image <wallpaper>`, which renders every template
# below into ~/.cache/matugen. Apps read those files, so colors follow the
# wallpaper at runtime with no rebuild.
{ config, pkgs, ... }:
let
  home = config.home.homeDirectory;
  out = "${config.xdg.cacheHome}/matugen";

  template = name: output: extra: {
    input_path = "${./templates}/${name}";
    output_path = output;
  } // extra;

  settings = {
    config = {
      # Pick the best-scoring color without an interactive prompt
      source_color_index = 0;
      fallback_color = "#8caaee";

      # Terminal colors. matugen shifts each hue slightly toward the wallpaper's
      # main color, so they stay recognisable but match the theme.
      custom_colors = {
        red = "#e5534b";
        green = "#57ab5a";
        yellow = "#c69026";
        blue = "#539bf5";
        magenta = "#b083f0";
        cyan = "#39c5cf";
      };
    };

    templates = {
      # GTK @define-color names, used by waybar, swaync and wlogout
      colors-css = template "colors.css" "${out}/colors.css" { };
      gtk = template "gtk.css" "${out}/gtk.css" { };
      hyprland = template "hyprland.lua" "${out}/hyprland.lua" { };
      rofi = template "colors.rasi" "${out}/colors.rasi" { };
      # Imported by Zen's userChrome.css (modules/zen); applies on Zen's next start
      zen = template "zen.css" "${out}/zen.css" { };
      # Login screen: the user owns /var/lib/sddm-theme (system/desktop.nix) and the theme
      # reads this file from there. set-wallpaper.sh copies the wallpaper next to it.
      sddm = template "sddm.conf" "/var/lib/sddm-theme/theme.conf.user" { };
      # The terminal stays on the calmer tonal-spot scheme whatever set-wallpaper.sh
      # picks for the UI, so text colors stay easy to read.
      kitty = template "kitty.conf" "${out}/kitty.conf" {
        type = "SchemeTonalSpot";
        # SIGUSR1 makes kitty reload its config, which includes this file. No -x: the
        # process is named .kitty-wrapped on NixOS.
        post_hook = "pkill -USR1 kitty || true";
      };
      # Read by the nvim config (github.com/gibbyDev/nvim, lua/options.lua). That file is
      # tracked in the nvim repo, so modules/nvim copies it back after each pull.
      nvim = template "colors-wal.vim" "${out}/colors-wal.vim" {
        type = "SchemeTonalSpot";
        post_hook = "cp ${out}/colors-wal.vim ${home}/.config/nvim/colors-wal.vim";
      };

      # pywal-format files for tools that only read ~/.cache/wal: pywalfox (Firefox and
      # Zen), the VS Code "Pywal" theme, posting and dunst. Pywalfox's dark theme uses
      # color0 as background, color10 for icons and color13 for highlights.
      wal-json = template "wal-colors.json" "${config.xdg.cacheHome}/wal/colors.json" { };
      wal-colors = template "wal-colors" "${config.xdg.cacheHome}/wal/colors" { };
    };
  };
in
{
  home.packages = [ pkgs.matugen ];

  xdg.configFile."matugen/config.toml".source =
    (pkgs.formats.toml { }).generate "matugen-config.toml" settings;
}
