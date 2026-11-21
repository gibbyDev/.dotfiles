{ pkgs, ... }:
{
  home.packages = with pkgs; [
    exiftool
    autopsy
    volatility3
  ];
}
