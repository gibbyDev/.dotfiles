{ pkgs, ... }:
let
  # Claude Desktop is an Electron app that only follows the system color scheme when a
  # portal reports one. Force dark mode so it is dark whatever the portals say.
  claude-desktop-dark = pkgs.symlinkJoin {
    name = "claude-desktop-dark";
    paths = [ pkgs.claude-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/claude-desktop --add-flags "--force-dark-mode"
    '';
  };
in
{
  home.packages = [
    pkgs.claude-code
    claude-desktop-dark
  ];

  # Apps that ask the settings portal (Electron, GTK 4, libadwaita) get "dark"
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
}
