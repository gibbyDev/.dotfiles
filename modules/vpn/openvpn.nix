{ config, pkgs, ... }:

{
  services.openvpn.servers.homelab = {
    config = builtins.readFile ../secrets/homelab.ovpn;
  };
}
