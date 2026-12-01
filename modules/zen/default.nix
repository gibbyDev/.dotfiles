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
  shared = import ../firefox/shared.nix { inherit config pkgs lib; };

  # Zen has no visible bookmarks toolbar, so the same bookmarks also become pinned tabs:
  # each bookmark folder is a (collapsed) pinned folder. Ids are derived from the path so
  # they stay the same across rebuilds.
  mkId =
    seed:
    let
      h = builtins.hashString "md5" seed;
      at = builtins.substring;
    in
    "${at 0 8 h}-${at 8 4 h}-4${at 13 3 h}-8${at 17 3 h}-${at 20 12 h}";

  toPins =
    parent: items:
    lib.listToAttrs (
      lib.imap0 (
        i: item:
        let
          id = mkId "${parent}/${item.name}";
        in
        lib.nameValuePair item.name (
          { inherit id; position = 100 + i; }
          // (
            if item ? bookmarks then
              {
                editedTitle = true;
                isFolderCollapsed = true;
                pins = toPins "${parent}/${item.name}" item.bookmarks;
              }
            else
              { url = item.url; }
          )
        )
      ) items
    );

  toolbar = lib.findFirst (b: b.toolbar or false) { bookmarks = [ ]; } shared.profile.bookmarks.settings;
in
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  programs.zen-browser = {
    enable = true;
    inherit (shared) nativeMessagingHosts policies;

    profiles.default = shared.profile // {
      pins = toPins "bookmarks" toolbar.bookmarks;
      userContent = shared.userContent;

      settings = shared.profile.settings // {
        # Zen has no working horizontal tab layout (zen.tabs.vertical = false hides the
        # tabs entirely), so tabs stay in the vertical sidebar. Bookmarks are shared with
        # Firefox through shared.nix and open with Ctrl+B or Ctrl+Shift+O.

        # Lets the window background be see-through, so the 80% opacity in userChrome
        # below shows the desktop behind Zen (Hyprland keeps the Zen window itself opaque).
        "zen.widget.linux.transparency" = true;
      };

      # Zen's sidebar ignores extension themes, so Pywalfox can't color it. Zen only
      # reads this at startup, so set-wallpaper.sh restarts Zen (scripts/reload-zen.sh).
      userChrome = ''
        @import url("file://${config.xdg.cacheHome}/matugen/zen.css");

        /* Hyprland would also make popups see-through, so Zen's window is opaque there
           (modules/hyprland) and only the main UI is made 80% opaque here. Popups,
           extension popups included, live outside this wrapper and stay solid. */
        #zen-main-app-wrapper {
          opacity: 0.8;
        }

        panel,
        .webextension-popup-browser {
          --panel-background: var(--arrowpanel-background) !important;
        }
      '';
    };
  };
}
