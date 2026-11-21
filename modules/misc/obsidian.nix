# Vault lives in ~/Documents/Notebook
{ pkgs, ... }:
{
  home.packages = [ pkgs.obsidian ];
}
