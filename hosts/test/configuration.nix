# Copied to hosts/<hostname> by install.sh, which fills in the placeholders.
{ config, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  my.username = "cody";
  home-manager.users.${config.my.username}.imports = [ ./home.nix ];

  # Version this machine was first installed with; do not bump on upgrades.
  system.stateVersion = "26.05";
}
