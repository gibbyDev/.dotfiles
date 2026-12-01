{ pkgs, ... }:

{
  programs.rofi = {
    enable = true;
    package = pkgs.rofi;
    theme = "user"; # default theme
  };

  xdg.configFile = {
    "rofi/user.rasi".text = ''
          // Config //
      configuration {
          modi:         "drun,run,window";
          show-icons:   true;
          font:         "JetBrainsMono Nerd Font 12"; // slightly bigger
          icon-theme:   "Tela-circle-dracula";
      }

      @theme "~/.cache/matugen/colors.rasi"

      // Main window //
      window {
          width:        25em;
          height:       14em;
          transparency: "real";
          fullscreen:   false;
          cursor:       "default";
          border-color: @border-color;
          border:       2px;
          background-color: var(translucent-background, @background);
          padding: 0.15em;
      }

      // Mainbox (vertical stack: input on top, list below)
      mainbox {
          orientation: vertical;
          spacing:     0.5em;
          padding:     0.25em;
          background-color: transparent;
      }

      // Input bar at top with border
      inputbar {
          enabled: true;
          children: [ "entry" ];
          background-color: transparent;
          border-color: @border-color;
          border-width: 2px;
          padding: 0.4em 0.5em;
      }

      entry {
          enabled: true;
          text-color: @foreground;
          background-color: transparent;
          padding: 0.2em 0.4em;
      }

      // List view //
      listbox {
          spacing: 0.5em;
          padding: 0.5em;
          background-color: transparent;
      }

      listview {
          enabled: true;
          columns: 1;
          lines:   6;
          cycle:   true;
          dynamic: true;
          scrollbar: false;
          layout: vertical;
          background-color: transparent;
          text-color: @foreground;
      }

      // Elements (programs) //
      element {
          enabled: true;
          spacing: 0.5em;
          padding: 0.3em 0.5em;
          cursor: pointer;
          background-color: transparent;
          text-color: @foreground;
      }

      // Highlight both selection and mouse hover
      element selected.normal,
      element selected.active,
      element selected.focused,
      element hovered {
          background-color: @selected-normal-background;
          text-color: @selected-normal-foreground;
      }

      element-icon {
          size: 1.5em;
          background-color: transparent;
          text-color: inherit;
      }

      element-text {
          cursor: inherit;
          background-color: transparent;
          text-color: inherit;
      }

      // Error messages //
      error-message {
          text-color: @foreground;
          background-color: transparent;
      }

      textbox {
          text-color: @foreground;
          background-color: inherit;
      }
    '';

    # Wallpaper picker (set-wallpaper.sh rofi): a full-width see-through band across the
    # middle of the screen with a centered row of six portrait cards and no file names.
    # Cards are 160x220 and the row 6*164 + 5*16 = 1064px wide; mainbox's side padding
    # centers it. set-wallpaper.sh crops the portrait thumbnails.
    "rofi/wallpaper.rasi".text = ''
      configuration {
          show-icons:                  true;
      }

      @theme "~/.cache/matugen/colors.rasi"

      window {
          width:                       100%;
          location:                    center;
          anchor:                      center;
          transparency:                "real";
          border:                      0px;
          padding:                     0px;
          background-color:            transparent;
      }

      mainbox {
          children:                    [ "listview" ];
          padding:                     22px calc( 50% - 532px );
          background-color:            var(translucent-background, @background);
          border:                      2px 0px;
          border-color:                @border-color;
      }

      listview {
          columns:                     6;
          lines:                       1;
          spacing:                     16px;
          flow:                        horizontal;
          fixed-columns:               true;
          fixed-height:                true;
          dynamic:                     false;
          cycle:                       true;
          scrollbar:                   false;
          background-color:            transparent;
      }

      element {
          orientation:                 vertical;
          padding:                     2px;
          border-radius:               3px;
          cursor:                      pointer;
          background-color:            transparent;
      }

      element selected.normal {
          background-color:            @border-color;
      }

      element-icon {
          size:                        160px 220px;
          border-radius:               2px;
          cursor:                      inherit;
          background-color:            transparent;
      }

      element-text {
          enabled:                     false;
      }
    '';

    "rofi/network.rasi".text = ''
      @theme "~/.cache/matugen/colors.rasi"

      configuration {
          show-icons: false;
          display-drun: "";
          display-run: "";
          display-window: "";
          font: "JetBrainsMono Nerd Font 11";
      }

      window {
          width: 420px;
          height: 300px;
          transparency: "real";
          fullscreen: false;
          enabled: true;
          border-radius: 8px;
          border-color: @border-color;
          border: 2px;
          background-color: var(translucent-background, @background);
          padding: 0.5em;
      }

      mainbox {
          orientation: vertical;
          spacing: 0.5em;
          padding: 0.5em;
          background-color: transparent;
      }

      inputbar {
          enabled: true;
          children: [ "entry" ];
          background-color: transparent;
          border-color: @border-color;
          border-width: 2px;
          border-radius: 4px;
          padding: 0.4em 0.5em;
          spacing: 0.5em;
      }

      entry {
          enabled: true;
          text-color: @foreground;
          background-color: transparent;
          placeholder: "Search networks...";
          placeholder-color: @normal-background;
      }

      listbox {
          spacing: 0.5em;
          padding: 0.25em;
          background-color: transparent;
      }

      listview {
          enabled: true;
          columns: 1;
          lines: 10;
          cycle: true;
          dynamic: true;
          scrollbar: false;
          layout: vertical;
          background-color: transparent;
          text-color: @foreground;
      }

      element {
          enabled: true;
          spacing: 0.5em;
          padding: 0.5em 0.6em;
          cursor: pointer;
          background-color: transparent;
          text-color: @foreground;
          border-radius: 4px;
      }

      element selected {
          background-color: @selected-normal-background;
          text-color: @selected-normal-foreground;
      }

      element-text {
          cursor: inherit;
          background-color: transparent;
          text-color: inherit;
      }

      element-icon {
          size: 1.2em;
          background-color: transparent;
          text-color: inherit;
      }

      textbox {
          text-color: @foreground;
          background-color: transparent;
          padding: 0.5em;
          border-radius: 4px;
      }
    '';

    "rofi/fullscreen-grid.rasi".text = ''
      @theme "~/.cache/matugen/colors.rasi"
      configuration {
        show-icons: true;
        drun-display-format: "{name}";
        icon-theme: "Papirus-Dark";
        location: 5;
      }

      * {
        background-color: transparent;
        text-color: @foreground;
      }

      window {
        fullscreen: true;
        width: 100%;
        height: 100%;
        font: "UW Ttyp0 10";
        background-color: var(translucent-background, @background);
        transparency: "real";
      }

      prompt { enabled: false; }

      entry  {
        padding: 10px 0 10px 0;
        horizontal-align: 0.5;
        margin: 65px 40% 0 40%;
        color: @normal-foreground;
        background-color: @normal-background;
        font: "UW Ttyp0 11";
        border-radius: 30px;
        placeholder: "Search";
      }

      listview {
        columns: 7;
        margin: 10% 10% 10% 10%;
      }

      element {
        padding: 0.8%;
        margin: 1%;
        orientation: vertical;
      }

      element selected {
        text-color: @foreground;
        background-color: @background;
        border-radius: 10px;
      }

      element-icon {
        size: 64;
      }

      element-text {
        horizontal-align: 0.5;
      }
    '';
  };
}
