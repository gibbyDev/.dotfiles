# Installs the OpsViewer client (see ./opsviewer-package.nix). The .deb is not tracked in
# git, so the package is only added when it is present next to this file.
{ pkgs, lib, ... }:
{
  home.packages = lib.optional (builtins.pathExists ./opsviewer_1.5.4+opsviewer.1_amd64.deb)
    (pkgs.callPackage ./opsviewer-package.nix { });
}
