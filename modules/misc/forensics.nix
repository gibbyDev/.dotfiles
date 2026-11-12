{ pkgs, lib, ... }:

let
  pkgIfExists = name: lib.optionals (builtins.hasAttr name pkgs) [ (builtins.getAttr name pkgs) ];
in
{
  home.packages =
    (pkgIfExists "exiftool")
    ++ (pkgIfExists "autopsy")
    ++ (pkgIfExists "volatility3")
    ++ (pkgIfExists "ftkimager")
    ++ (pkgIfExists "ftk-imager");
}
