{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.opencode;
in
{
  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.gh
      pkgs.nodejs_22

      # Generates a flawless, self-contained opencode executable on your PATH
      (pkgs.writeShellScriptBin "opencode" ''
        export PATH="${pkgs.nodejs_22}/bin:$PATH"
        exec npx --yes @opencode/cli@latest "$@"
      '')
    ];

    # Preserves your local custom Copilot configuration mapping
    xdg.configFile."opencode/config.toml".text = ''
      [ai]
      provider = "github-copilot"

      [ai.github]
      auth = "gh"
    '';
  };
}
