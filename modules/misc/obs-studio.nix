{ config, pkgs, ... }:
let
  videos = "${config.home.homeDirectory}/Videos";
in
{
  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-pipewire-audio-capture
      obs-vkcapture
      obs-source-clone
      obs-move-transition
      obs-composite-blur
      obs-backgroundremoval
    ];
  };

  # Record to ~/Videos
  home.file = {
    "Videos/.keep".text = "";
    ".config/obs-studio/global.ini".text = ''
      [General]
      RecordPath=${videos}
    '';
    ".config/obs-studio/basic/profiles/Untitled/basic.ini".text = ''
      [Output]
      FilePath=${videos}
      FilenameFormatting=%CCYY-%MM-%DD %HH-%mm-%SS
    '';
  };
}
