{ lib, pkgs, ... }:
{
  imports = [ ../../modules ];

  home = {
    # Version this profile was first created with; do not bump on upgrades.
    stateVersion = "24.11";

    packages = with pkgs; [
      opencode
      opencode-desktop
      poppler
      python3Packages.markitdown
    ];

    activation.setupFirefoxCalendarProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      bash ~/.local/share/bin/setup-firefox-calendar-profile.sh
    '';
  };

  modules.android = {
    enable = false;
    enableEmulator = false;
    apiLevel = 34;
    enableFlutterSupport = false;
  };
}
