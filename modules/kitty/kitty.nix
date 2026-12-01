_:

{
  programs.kitty = {
    enable = true;

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 12;
    };

    settings = {
      confirm_os_window_close = 0;
      # Otherwise kitty caches "maximized" and opens every new window that way, covering its tiling siblings
      remember_window_size = false;
      window_padding_width = 10;
      scrollback_lines = 10000;
      enable_audio_bell = false;
      mouse_hide_wait = 60;

      tab_title_template = "{index}";
      active_tab_font_style = "normal";
      inactive_tab_font_style = "normal";

      tab_bar_style = "powerline";
      tab_powerline_style = "round";

      active_tab_foreground = "#1e1e2e";
      active_tab_background = "#cba6f7";
      inactive_tab_foreground = "#bac2de";
      inactive_tab_background = "#313244";
    };

    keybindings = {
      "alt+1" = "goto_tab 1";
      "alt+2" = "goto_tab 2";
      "alt+3" = "goto_tab 3";
      "alt+4" = "goto_tab 4";
      "ctrl+v" = "paste_from_clipboard";

      "ctrl+shift+left" = "no_op";
      "ctrl+shift+right" = "no_op";
    };

    extraConfig = ''
      export QT_QPA_PLATFORMTHEME=qt5ct
      export QT_STYLE_OVERRIDE=kvantum

      mouse_map right press ungrabbed paste_from_clipboard
      mouse_map right press grabbed paste_from_clipboard

      # Colors from the current wallpaper (modules/misc/matugen)
      include ~/.cache/matugen/kitty.conf
    '';
  };
}
