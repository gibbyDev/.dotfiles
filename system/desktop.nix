{
  config,
  lib,
  pkgs,
  ...
}:
let
  loginTheme = pkgs.sddm-astronaut.override { embeddedTheme = config.my.loginTheme; };
in
{
  options.my.loginTheme = lib.mkOption {
    type = lib.types.str;
    default = "black_hole";
    example = "hyprland_kath";
    description = ''
      sddm-astronaut variant for the login screen: astronaut, black_hole, cyberpunk,
      hyprland_kath, jake_the_dog, japanese_aesthetic, pixel_sakura, pixel_sakura_static,
      post-apocalyptic_hacker or purple_leaves.
    '';
  };

  config = {
    programs.hyprland.enable = true;

    services = {
      displayManager = {
        defaultSession = "hyprland";
        sddm = {
          enable = true;
          wayland.enable = true;
          package = pkgs.kdePackages.sddm;
          theme = "sddm-astronaut-theme";
          extraPackages = [ loginTheme ]; # its Qt6 deps (multimedia, svg, virtual keyboard)
        };
      };

      pipewire = {
        enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
        pulse.enable = true;
      };
    };

    # Virtual webcam
    boot = {
      kernelModules = [ "v4l2loopback" ];
      extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
    };

    environment.systemPackages = [ loginTheme ];

    fonts = {
      fontconfig = {
        enable = true;
        defaultFonts.monospace = [ "Meslo LG M Regular Nerd Font Complete Mono" ];
      };
      packages = with pkgs; [
        nerd-fonts.meslo-lg
        nerd-fonts.jetbrains-mono
        nerd-fonts.agave
        font-awesome
        powerline-fonts
        powerline-symbols
      ];
    };
  };
}
