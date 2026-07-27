{ pkgs, ... }:

{
  xdg.mimeApps.defaultApplications = {
    "x-scheme-handler/ccp" = [ "corecontact.desktop" ];
  };

  home.packages = with pkgs; [
    # Microsoft
    powershell
    # azure-cli
    microsoft-edge
    teams-for-linux

    # Productivity
    libreoffice
    remmina

    # Networking / Troubleshooting
    wireshark
    nmap
    dig
    tcpdump

    # JSON/API tools

    # Misc
    corecontact
  ];

  programs.chromium = {
    enable = true;
    package = pkgs.microsoft-edge;
  };

  home.sessionVariables = {
    BROWSER = "microsoft-edge";
  };
}
