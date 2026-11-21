# PipeWire itself is enabled system-wide in system/desktop.nix; these are the GUIs.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    pavucontrol
    helvum # visual audio routing
    qpwgraph # graph-based PipeWire manager
  ];
}
