{ config, ... }:
let
  custom = {
    font = "JetBrainsMono Nerd Font";
    font_size = "14px";
    font_weight = "bold";
  };
in
{
  # Colors come from the wallpaper (matugen, see modules/misc/matugen). The layout is the
  # original flat one; only text colors vary per module, with no pill backgrounds.
  programs.waybar.style = ''

    @import url("file://${config.xdg.cacheHome}/matugen/colors.css");

    * {
        padding: 0;
        margin: 0;
        font-family: ${custom.font};
        font-size: ${custom.font_size};
        font-weight: ${custom.font_weight};
    }

    window#waybar {
        background-color: transparent;
    }

    .modules-left {
        background-color: @color0;
        opacity: 0.9;
        border-radius: 4px;
        padding-right: 8px;
        padding-left: 15px;
    }

    .modules-center {
        background-color: @color0;
        border-radius: 4px;
        opacity: 0.9;
        padding-right: 10px;
        padding-left: 10px;
    }

    .modules-right {
        background-color: @color0;
        border-radius: 4px;
        opacity: 0.9;
        padding-right: 15px;
        padding-left: 15px;
    }

    #custom-icon {
        font-size: 24px;
        color: @primary;
        padding-right: 10px;
        margin-right: 5px;
    }

    #clock {
        padding-left: 10px;
        padding-right: 10px;
        margin-top: 5px;
        margin-bottom: 5px;
        color: @primary;
    }

    #custom-swaync {
        color: @tertiary;
    }

    #workspaces button label {
        margin: 0px 8px;
    }

    #workspaces button:nth-child(1) label { color: @primary; }
    #workspaces button:nth-child(2) label { color: @tertiary; }
    #workspaces button:nth-child(3) label { color: @secondary; }
    #workspaces button:nth-child(4) label { color: @blue; }
    #workspaces button:nth-child(5) label { color: @magenta; }
    #workspaces button:nth-child(6) label { color: @cyan; }
    #workspaces button:nth-child(7) label { color: @green; }
    #workspaces button:nth-child(8) label { color: @yellow; }
    #workspaces button:nth-child(9) label { color: @red; }
    #workspaces button:nth-child(10) label { color: @primary_fixed; }

    #custom-cava_mviz {
        color: @tertiary;
    }

    #network {
        color: @secondary;
        margin-right: 10px;
    }

    #network.disconnected {
        color: @error;
    }

    #pulseaudio {
        margin-top: 5px;
        margin-bottom: 5px;
        padding: 0px 10px 0px 0px;
        color: @tertiary;
    }

    #pulseaudio.mic {
        color: @primary_fixed;
    }

    #pulseaudio.source-muted {
        color: @red;
    }

    #battery {
        color: @green;
        margin: 0px 10px 0px 0px;
    }

    #battery.warning:not(.charging) {
        color: @yellow;
    }

    #battery.critical:not(.charging) {
        color: @error;
    }

    #custom-power {
        color: @red;
    }
  '';
}
