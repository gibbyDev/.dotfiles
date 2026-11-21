{ inputs, ... }:
{
  # Every overlay is applied to the hosts and to the dev shells.
  flake.overlays = import ../overlays { inherit inputs; };
}
