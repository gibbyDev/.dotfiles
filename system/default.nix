# NixOS configuration shared by every host.
{
  imports = [
    ../modules/audio/system.nix
    ./base.nix
    ./desktop.nix
    ./opsagent.nix
    ./packages.nix
    ./remote-desktop.nix
    ./secrets.nix
    ./ssh.nix
    ./users.nix
    ./virtualisation.nix
  ];
}
