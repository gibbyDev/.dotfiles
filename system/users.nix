# The primary user and its Home Manager profile. Password and logins: ./secrets.nix
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.my) username;
  publicKeyFile = ../secrets/id_ed25519.pub;
in
{
  options.my.username = lib.mkOption {
    type = lib.types.str;
    description = "Name of the primary user account.";
  };

  options.my.modKey = lib.mkOption {
    type = lib.types.enum [
      "SUPER"
      "ALT"
    ];
    default = "SUPER";
    description = ''
      Main Hyprland modifier. With ALT, binds that used ALT as a second modifier
      use SUPER instead, so no two binds collide.
    '';
  };

  config = {
    programs.zsh.enable = true;

    users.users.${username} = {
      isNormalUser = true;
      description = username;
      shell = pkgs.zsh;
      extraGroups = [
        "wheel"
        "networkmanager"
        "libvirtd"
        "kvm"
        "qemu"
        "docker"
      ];
      openssh.authorizedKeys.keyFiles = lib.optional (builtins.pathExists publicKeyFile) publicKeyFile;
    };

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "hm-backup";
      extraSpecialArgs = { inherit inputs; };
      users.${username}.home = {
        inherit username;
        homeDirectory = "/home/${username}";
      };
    };
  };
}
