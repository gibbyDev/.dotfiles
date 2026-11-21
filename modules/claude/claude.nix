{ pkgs, ... }:
{
  home.packages = with pkgs; [
    claude-code
    claude-desktop
  ];
}
