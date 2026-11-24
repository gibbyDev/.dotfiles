# Punktfunk client: stream a Windows (or Linux) machine's desktop to this one.
# The host side is installed on the other machine; see docs.punktfunk.unom.io/docs/windows-host.
{ ... }:
{
  services.punktfunk.client = {
    enable = true;
    # UDP 5353 (mDNS), so hosts on the LAN show up without typing an IP
    openFirewall = true;
  };

  # Punktfunk's prebuilt packages. Without this the client is compiled locally (slow).
  nix.settings = {
    substituters = [ "https://nix.unom.io" ];
    trusted-public-keys = [ "punktfunk-cache-1:yhOJmHxzg6tzXpxSFzlYn6Pc6r0jHprsWqt8MZC654o=" ];
  };
}
