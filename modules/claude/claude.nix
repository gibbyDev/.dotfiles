
{ inputs, pkgs, lib, ... }:

{
  nixpkgs.overlays = [
    inputs.claude-desktop.overlays.default
    inputs.claude-code.overlays.default
  ];

  # Allow only the required proprietary packages
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "claude"
      "claude-desktop"
    ];

  environment.systemPackages = with pkgs; [
    # Claude Desktop
    claude-desktop

    # Claude Code CLI
    claude-code
  ];
}

