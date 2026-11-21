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

      corecontact
    ];

    sessionVariables.BROWSER = "microsoft-edge";
  };

  # Installs Edge and manages it like Chromium
  programs.chromium = {
    enable = true;
    package = pkgs.microsoft-edge;
  };

  xdg.mimeApps.defaultApplications."x-scheme-handler/ccp" = [ "corecontact.desktop" ];
}
