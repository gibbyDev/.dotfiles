{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Microsoft
    powershell
    azure-cli
    microsoft-edge
    teams-for-linux

    # Productivity
    libreoffice
    remmina

    # Networking / Troubleshooting
    wireshark
    nmap
    dig
    bind
    tcpdump
    openssl
    curl
    wget

    # JSON/API tools
    jq
    yq

    # Misc
    unzip
    zip
    git
  ];

  programs.chromium = {
    enable = true;
    package = pkgs.microsoft-edge;
  };

  home.sessionVariables = {
    BROWSER = "microsoft-edge";
  };
}
