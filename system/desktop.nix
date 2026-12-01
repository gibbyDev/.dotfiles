{
  config,
  lib,
  pkgs,
  ...
}:
let
  # sddm-astronaut layers Themes/<variant>.conf.user over the variant's config. Point it at
  # /var/lib/sddm-theme so the wallpaper and matugen colors can change without a rebuild.
  loginTheme = (pkgs.sddm-astronaut.override { embeddedTheme = config.my.loginTheme; }).overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      themes=$out/share/sddm/themes/sddm-astronaut-theme/Themes
      chmod u+w $themes
      ln -sf /var/lib/sddm-theme/theme.conf.user $themes/${config.my.loginTheme}.conf.user
    '';
  });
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

    # Written by the user's set-wallpaper.sh; read by the login screen (user sddm)
    systemd.tmpfiles.rules = [ "d /var/lib/sddm-theme 0755 ${config.my.username} users -" ];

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

    # Bluetooth: BlueZ daemon plus the blueman D-Bus service its manager/applet needs
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    services.blueman.enable = true;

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
