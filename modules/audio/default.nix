# Music production: Ardour, plugins (native + Windows VSTs via yabridge) and realtime audio.
# Opt in per host with `modules.audio.enable = true;` in hosts/<host>/home.nix. The realtime
# audio and PipeWire side, which home-manager can't set, lives in ./system.nix.
#
# USB interfaces like the PreSonus AudioBox / Studio / Revelator series are class compliant, so
# the stock snd-usb-audio driver handles them; there is no PreSonus driver to install.
#
# Windows VSTs, once:
#   wine ~/Downloads/SomePluginSetup.exe            # install it like on Windows
#   yabridgectl add "$HOME/.wine/drive_c/Program Files/Common Files/VST3"
#   yabridgectl add "$HOME/.wine/drive_c/Program Files/Common Files/CLAP"
#   yabridgectl add "$HOME/.wine/drive_c/Program Files/Steinberg/VstPlugins"
#   yabridgectl sync                                # re-run after installing/updating plugins
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.modules.audio;
in
{
  options.modules.audio.enable = lib.mkEnableOption "music production (DAW, plugins, realtime audio)";

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      ardour # DAW: LV2, VST2, VST3, CLAP, LADSPA
      carla # plugin rack/host, handy for testing plugins outside the DAW

      # Windows VST2/VST3/CLAP. Its matching Wine is what you install Windows plugins with.
      yabridge
      yabridgectl
      wineWow64Packages.yabridge

      # Free native plugins
      lsp-plugins # EQs, compressors, gates, analyzers
      x42-plugins # meters, EQ, autotune, MIDI tools
      zam-plugins # mastering/dynamics
      dragonfly-reverb
      airwindows-lv2
      chow-tape-model
      neural-amp-modeler-lv2 # guitar amp captures (.nam)
      surge-xt # synth
      vital # wavetable synth (unfree, free of charge)
      odin2 # synth
      geonkick # drum synth
      sfizz # SFZ sampler
    ];
  };
}
