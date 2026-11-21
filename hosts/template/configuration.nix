# Copied to hosts/<hostname> by install.sh, which fills in the placeholders.
{ config, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  my.username = "REPLACE_USER";
  home-manager.users.${config.my.username}.imports = [ ./home.nix ];

  # Version this machine was first installed with; do not bump on upgrades.
  system.stateVersion = "REPLACE_STATE_VERSION";
}
