# OpsDocs Passwords, my own extension (not on addons.mozilla.org). Packaged to look like one of
# the rycee/NUR addons so shared.nix installs it by policy alongside them.
#
# Firefox and Zen only accept extensions signed by Mozilla, so ./opsdocs.xpi must be the
# *signed* file, e.g. from `web-ext sign --channel=unlisted` (AMO self-distribution).
# Until that file exists the extension is simply left out.
{ pkgs }:
pkgs.stdenvNoCC.mkDerivation {
  pname = "opsdocs-passwords";
  version = "0.1.1";
  src = ./opsdocs.xpi;
  addonId = "opsdocs@opsmastery.tech";

  dontUnpack = true;
  installPhase = ''
    dir=$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}
    mkdir -p "$dir"
    cp $src "$dir/$addonId.xpi"
  '';
}
