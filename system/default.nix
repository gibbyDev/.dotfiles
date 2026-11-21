# NixOS configuration shared by every host.
{
  imports = [
    ./base.nix
    ./desktop.nix
    ./packages.nix
    ./secrets.nix
    ./ssh.nix
    ./users.nix
    ./virtualisation.nix
  ];
}
