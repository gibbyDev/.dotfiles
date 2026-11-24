# Every directory in ./hosts (except `template`) becomes a nixosConfiguration.
{
  config,
  inputs,
  lib,
  ...
}:
let
  hostNames = lib.attrNames (
    lib.filterAttrs (name: type: type == "directory" && name != "template") (builtins.readDir ../hosts)
  );

  mkHost =
    hostName:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        inputs.home-manager.nixosModules.home-manager
        inputs.sops-nix.nixosModules.sops
        inputs.punktfunk.nixosModules.default
        ../system
        ../hosts/${hostName}/configuration.nix
        {
          networking.hostName = hostName;
          nixpkgs.overlays = lib.attrValues config.flake.overlays;
        }
      ];
    };
in
{
  flake.nixosConfigurations = lib.genAttrs hostNames mkHost;
}
