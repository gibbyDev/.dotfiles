{ lib, pkgs, ... }:
{
  boot.loader = {
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      useOSProber = true;
    };
    efi.canTouchEfiVariables = true;
  };

  networking = {
    networkmanager = {
      enable = true;
      # Don't let NetworkManager overwrite resolv.conf with DHCP-provided DNS
      dns = "none";
    };
    # Primary first, backup second
    nameservers = [
      "10.0.0.150"
      "1.1.1.1"
    ];
  };

  # Lets generic-linux binaries run, e.g. the claude binary Claude Desktop downloads
  # into ~/.config/Claude/claude-code
  programs.nix-ld.enable = true;

  time.timeZone = "America/Detroit";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = lib.genAttrs [
      "LC_ADDRESS"
      "LC_IDENTIFICATION"
      "LC_MEASUREMENT"
      "LC_MONETARY"
      "LC_NAME"
      "LC_NUMERIC"
      "LC_PAPER"
      "LC_TELEPHONE"
      "LC_TIME"
    ] (_: "en_US.UTF-8");
  };

  nixpkgs.config.allowUnfree = true;
  nix = {
    package = pkgs.nixVersions.latest;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
    };
  };
}
