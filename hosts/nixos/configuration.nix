{ config, pkgs, inputs, lib, ... }:

{
  imports = [ 
    ./hardware-configuration.nix # Include hardware scan results.
  ];

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    useOSProber = true;
  };

  boot.loader.efi.canTouchEfiVariables = true;
  networking = {
    hostName = "nixos";
    networkmanager.enable = true; # Enable NetworkManager
    nameservers = ["192.168.1.2"];
  };

  time.timeZone = "America/Detroit";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  programs.zsh.enable = true;
  
  programs.ssh.extraConfig = ''
    Host forgejo
      Hostname 192.168.1.140
      User git
      IdentityFile ~/.ssh/id_ed25519
      IdentitiesOnly yes
  '';


  users.users.cody = {
    isNormalUser = true;
    description = "cody";
    extraGroups = [ "wheel" "networkmanager" "libvirtd" "kvm" "qemu" "docker" ];
    packages = with pkgs; [ ];
    shell = pkgs.zsh;
  };

  home-manager.users.cody = import ./home.nix;

  nixpkgs.overlays = [
    inputs.nur.overlays.default
  ];

  nixpkgs.config.android_sdk.accept_license = true;

  services = {
    xserver = {
      videoDrivers = [ "modesetting" ];
      enable = true;
      xkb.layout = "us";
      displayManager.sessionCommands = ''
        ${pkgs.xrandr}/bin/xrandr --setprovideroutputsource 1 0
      '';
      displayManager.lightdm = {
        enable = true;
      };
    };

    tailscale.enable = true;

    displayManager.defaultSession = "hyprland";

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
    };

    resolved.enable = false;

    blueman.enable = true;

    udev.packages = [
      (pkgs.displaylink.override {
        evdi = config.boot.kernelPackages.evdi;
      })
    ];

  };



  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  virtualisation = {
    libvirtd.enable = true;        # Enables libvirt daemon and KVM support
    docker.enable = true;        # Enable this only if you want Docker
  };

  programs.virt-manager.enable = true;

  programs.hyprland.enable = true;

  boot.kernelModules = [
    "kvm"
    "kvm-intel"
    "v4l2loopback"
    "evdi"
  ];

  boot.extraModulePackages = [ config.boot.kernelPackages.evdi ];

  environment.etc."X11/xorg.conf.d/40-displaylink.conf".text = ''
    Section "OutputClass"
      Identifier  "DisplayLink"
      MatchDriver "evdi"
      Driver      "modesetting"
      Option      "TearFree" "true"
      Option      "AccelMethod" "none"
    EndSection
  '';

  systemd.services.dlm = {
    description = "DisplayLink Manager Service";
    after = [ "display-manager.service" ];
    conflicts = [ "getty@tty7.service" ];

    serviceConfig = {
      ExecStart = "${pkgs.displaylink.override { evdi = config.boot.kernelPackages.evdi; }}/bin/DisplayLinkManager";
      Restart = "always";
      RestartSec = 5;
      LogsDirectory = "displaylink";
    };
  };

  fonts = {
    fontconfig.enable = true;
    fontconfig.defaultFonts.monospace = [ "Meslo LG M Regular Nerd Font Complete Mono" ];
    packages = with pkgs; [
      nerd-fonts.meslo-lg
      nerd-fonts.jetbrains-mono
      nerd-fonts.agave
      font-awesome
      powerline-fonts
      powerline-symbols
    ];
  };

  environment.systemPackages = with pkgs; [
    vim
    lastpass-cli
    wget
    git
    docker
    xhost
    docker-compose
    gnumake42
    go
    cmake
    gcc
    gdb
    networkmanagerapplet
    kdenlive
    postman
    pywalfox-native
    vlc
    xcolor
    adb-sync
    wl-clipboard
    cliphist
    wtype
    nwg-look
    tailscale
    libsForQt5.qt5.qtgraphicaleffects
    linuxPackages.v4l2loopback # Kernel module for virtual webcam
    alsa-utils # Audio support
    v4l-utils # Video4Linux tools
    pipewire
    libsForQt5.qt5.qtmultimedia
    qemu
    libvirt
    virt-manager
    bridge-utils # For networking support
    dnsmasq # DHCP for VM networking
    ebtables # NAT support for VMs
    grim
    nload
    htop
    atop
    iftop
    slurp
    grimblast
    swappy
    dunst
    jq
    moreutils
    hyprland
    libnotify
    coreutils
    hyprshade
    unityhub
    pkg-config
    mkinitcpio-nfs-utils
    xorg.libX11
    xorg.libXcursor
    xorg.libXrandr
    xorg.libXinerama
    xorg.libXi
    mesa
    libGL
    alsa-lib
    adwaita-icon-theme
     papirus-icon-theme
     bibata-cursors
     blueman
     chromium
    gns3-gui
    gns3-server
    openvpn
     bind
     iproute2
     iputils
     traceroute
     mtr
     tcpdump
     smassh
      pandoc
      tectonic
   ];

  # Miscellaneous Settings
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # System State Version
  system.stateVersion = "25.11";
}
