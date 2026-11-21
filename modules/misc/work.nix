{ pkgs, ... }:
{
  home = {
    packages = with pkgs; [
      # Microsoft
      powershell
      teams-for-linux

      # Productivity
      libreoffice
      remmina

      # Networking / troubleshooting
      wireshark
      nmap
      dig
      tcpdump

    ];

    sessionVariables.BROWSER = "microsoft-edge";
  };

  # Installs Edge and manages it like Chromium
  programs.chromium = {
    enable = true;
    package = pkgs.microsoft-edge;
  };

}
