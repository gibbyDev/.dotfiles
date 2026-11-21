{ config, pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  my.username = "cody";
  home-manager.users.${config.my.username}.imports = [ ./home.nix ];

  networking.nameservers = [ "192.168.1.2" ];

  nixpkgs.config.android_sdk.accept_license = true;

  services = {
    xserver = {
      enable = true;
      # "displaylink" pulls in evdi, the DisplayLink Manager service and xrandr setup
      videoDrivers = [
        "displaylink"
        "modesetting"
      ];
      xkb.layout = "us";
    };

    tailscale.enable = true;
    blueman.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  environment.systemPackages = with pkgs; [
    kdePackages.kdenlive
    postman
    chromium
    gns3-gui
    gns3-server
    pandoc
    tectonic
    smassh

    # Theming
    adwaita-icon-theme
    papirus-icon-theme
    bibata-cursors

    # Networking
    openvpn
    bind
    iproute2
    iputils
    traceroute
    mtr
    tcpdump
    nload
    htop
    atop
    iftop
  ];

  # Version this machine was first installed with; do not bump on upgrades.
  system.stateVersion = "25.11";
}
