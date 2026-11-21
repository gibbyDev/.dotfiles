{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # secrets/git-credentials is read-only: answer lookups, ignore git's attempts to save.
  # New hosts go into that file with `add-secret` (see secrets/README.md).
  sopsCredentials = pkgs.writeShellScript "git-credential-sops" ''
    if [ "$1" = get ]; then
      exec ${lib.getExe pkgs.git} credential-store --file=${osConfig.sops.secrets.git-credentials.path} get
    fi
    cat >/dev/null
  '';
in
{
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "gibbyDev";
        email = "gibbyDEV@protonmail.com";
      };
      init.defaultBranch = "main";
      credential.helper =
        if osConfig.sops.secrets ? git-credentials then "${sopsCredentials}" else "store";
    };
  };

  home.packages = with pkgs; [
    gh
    github-copilot-cli
    noto-fonts
    noto-fonts-color-emoji
  ];
}
