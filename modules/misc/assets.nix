# Scripts and wallpapers are copied (not symlinked) so tools can modify them at runtime.
{ lib, ... }:
let
  inherit (lib.hm.dag) entryAfter;
in
{
  home.activation = {
    copyScripts = entryAfter [ "writeBoundary" ] ''
      mkdir -p ~/.local/share/bin
      rm -rf ~/.local/share/bin/*
      cp -r ${../../scripts}/* ~/.local/share/bin/
      chmod +x ~/.local/share/bin/*
      if [ -x ~/.local/share/bin/tmux-session-manager.sh ] && [ ! -e ~/.local/share/bin/tmux-session-manager ]; then
        ln -s ~/.local/share/bin/tmux-session-manager.sh ~/.local/share/bin/tmux-session-manager
      fi
    '';

    copyWallpapers = entryAfter [ "writeBoundary" ] ''
      mkdir -p ~/Pictures/wallpapers
      rm -rf ~/Pictures/wallpapers/*
      cp -r ${../../wallpapers}/* ~/Pictures/wallpapers/
    '';
  };
}
