# NixOS configuration shared by every host.
{
  imports = [
    ./base.nix
    ./desktop.nix
    ./packages.nix
    ./remote-desktop.nix
    ./secrets.nix
    ./ssh.nix
    ./users.nix
    ./virtualisation.nix
  ];
}
