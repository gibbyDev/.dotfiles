# Every overlay here is applied to all hosts and dev shells (see parts/overlays.nix).
{ inputs }:
{
  # pkgs.nur.repos.*
  nur = inputs.nur.overlays.default;

  # pkgs.claude-desktop and pkgs.claude-code
  claude-desktop = inputs.claude-desktop.overlays.default;
  claude-code = inputs.claude-code.overlays.default;
}
