# Zen browser, as an alternative to Firefox. It shares bookmarks, settings, extensions
# and the Pywalfox host with Firefox (../firefox/shared.nix). Instead of Firefox's
# userChrome theme it gets wallpaper colors from matugen (modules/misc/matugen).
{
  config,
  inputs,
  pkgs,
  lib,
  ...
}:
let
  shared = import ../firefox/shared.nix { inherit pkgs lib; };
in
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  programs.zen-browser = {
    enable = true;
    inherit (shared) nativeMessagingHosts policies;

    profiles.default = shared.profile // {
      settings = shared.profile.settings // {
        # Zen has no working horizontal tab layout (zen.tabs.vertical = false hides the
        # tabs entirely), so tabs stay in the vertical sidebar. Bookmarks are shared with
        # Firefox through shared.nix and open with Ctrl+B or Ctrl+Shift+O.
      };

      # Zen's sidebar ignores extension themes, so Pywalfox can't color it. Zen only
      # reads this at startup, so set-wallpaper.sh restarts Zen (scripts/reload-zen.sh).
      userChrome = ''
        @import url("file://${config.xdg.cacheHome}/matugen/zen.css");
      '';
    };
  };
}
