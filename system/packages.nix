{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Tooling
    vim
    wget
    git
    jq
    moreutils
    coreutils
    lastpass-cli
    docker-compose
    gnumake42
    cmake
    gcc
    gdb
    go
    pkg-config
    unityhub
    terraform
    opentofu
    # Desktop
    networkmanagerapplet
    nwg-look
    pywalfox-native
    vlc
    xcolor
    xhost
    better-adb-sync
    dunst
    libnotify
    hyprshade
    grim
    slurp
    grimblast
    swappy
    wl-clipboard
    cliphist
    wtype
    qt5.qtgraphicaleffects

    # Audio / video
    alsa-utils
    v4l-utils

    # VM networking
    bridge-utils
    dnsmasq
    ebtables

    # Libraries
    mesa
    libGL
    alsa-lib
    libx11
    libxcursor
    libxrandr
    libxinerama
    libxi
  ];
}
