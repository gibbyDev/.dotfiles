{ config, ... }:
{
  programs.wlogout = {
    enable = true;
    layout = [
      {
        label = "shutdown";
        action = "sleep 1; systemctl poweroff";
        text = "Shutdown";
        keybind = "s";
      }
      {
        label = "reboot";
        action = "sleep 1; systemctl reboot";
        text = "Reboot";
        keybind = "r";
      }
      {
        label = "logout";
        action = "sleep 1; hyprctl dispatch 'hl.dsp.exit()'";
        text = "Exit";
        keybind = "e";
      }
      {
        label = "suspend";
        action = "sleep 1; systemctl suspend";
        text = "Suspend";
        keybind = "u";
      }
      {
        label = "lock";
        action = "sleep 1; hyprlock";
        text = "Lock";
        keybind = "l";
      }
      {
        label = "hibernate";
        action = "sleep 1; systemctl hibernate";
        text = "Hibernate";
        keybind = "h";
      }
    ];
    style = ''
      @import url("file://${config.xdg.cacheHome}/matugen/colors.css");

      * {
        font-family: "JetBrainsMono NF", FontAwesome, sans-serif;
        background-image: none;
        transition: 20ms;
      }
      window {
        background-color: alpha(@background, 0.9);
      }
      button {
        color: @foreground;
        font-size: 20px;
        background-repeat: no-repeat;
        background-position: center;
        background-size: 15%;
        border-style: solid;
        background-color: alpha(@background, 0.3);
        border: 3px solid @outline_variant;
        box-shadow: 0 4px 8px 0 rgba(0, 0, 0, 0.2), 0 6px 20px 0 rgba(0, 0, 0, 0.19);
      }
      /* each action gets its own wallpaper color on hover */
      #lock:focus, #lock:hover { background-color: alpha(@primary_container, 0.6); border-color: @primary; }
      #logout:focus, #logout:hover { background-color: alpha(@secondary_container, 0.6); border-color: @secondary; }
      #suspend:focus, #suspend:hover { background-color: alpha(@tertiary_container, 0.6); border-color: @tertiary; }
      #hibernate:focus, #hibernate:hover { background-color: alpha(@blue_container, 0.6); border-color: @blue; }
      #reboot:focus, #reboot:hover { background-color: alpha(@yellow_container, 0.6); border-color: @yellow; }
      #shutdown:focus, #shutdown:hover { background-color: alpha(@error_container, 0.6); border-color: @error; }
      #logout {
        margin: 10px;
        border-radius: 20px;
        background-image: image(url("icons/logout.png"));
      }
      #suspend {
        margin: 10px;
        border-radius: 20px;
        background-image: image(url("icons/suspend.png"));
      }
      #shutdown {
        margin: 10px;
        border-radius: 20px;
        background-image: image(url("icons/shutdown.png"));
      }
      #reboot {
        margin: 10px;
        border-radius: 20px;
        background-image: image(url("icons/reboot.png"));
      }
      #lock {
        margin: 10px;
        border-radius: 20px;
        background-image: image(url("icons/lock.png"));
      }
      #hibernate {
        margin: 10px;
        border-radius: 20px;
        background-image: image(url("icons/hibernate.png"));
      }
    '';
  };

  home.file.".config/wlogout/icons" = {
    source = ./icons;
    recursive = true;
  };

}
