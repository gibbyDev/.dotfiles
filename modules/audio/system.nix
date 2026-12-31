# System half of modules/audio: realtime limits, PipeWire's JACK server and plugin search
# paths, which home-manager can't set. Imported by system/default.nix and switched on by the
# same `modules.audio.enable = true;` in the host's home.nix.
{
  config,
  lib,
  ...
}:
let
  enabled = config.home-manager.users.${config.my.username}.modules.audio.enable;
in
{
  config = lib.mkIf enabled {
    # --- Realtime audio ---------------------------------------------------------------------
    security.rtkit.enable = true;
    users.users.${config.my.username}.extraGroups = [ "audio" ];
    security.pam.loginLimits = [
      {
        domain = "@audio";
        item = "memlock";
        type = "-";
        value = "unlimited";
      }
      {
        domain = "@audio";
        item = "rtprio";
        type = "-";
        value = "95";
      }
      {
        domain = "@audio";
        item = "nice";
        type = "-";
        value = "-19";
      }
    ];
    # Interrupt handlers as threads, so audio threads can outrank them.
    boot.kernelParams = [ "threadirqs" ];

    services.pipewire = {
      # DAWs talk JACK; PipeWire provides it, so the DAW and desktop audio share the interface.
      jack.enable = true;
      extraConfig.pipewire."92-pro-audio"."context.properties" = {
        # Follow the session's sample rate instead of resampling everything to 48k.
        "default.clock.allowed-rates" = [
          44100
          48000
          88200
          96000
        ];
        # Let the DAW ask for small buffers (64 frames ~ 1.3 ms at 48k); the default stays 1024.
        "default.clock.min-quantum" = 32;
      };
    };

    # --- Plugin search paths ----------------------------------------------------------------
    # Every Nix profile (system, per-user, ~/.nix-profile) ...
    environment.profileRelativeSessionVariables = {
      LV2_PATH = [ "/lib/lv2" ];
      VST_PATH = [
        "/lib/vst"
        "/lib/lxvst"
      ];
      VST3_PATH = [ "/lib/vst3" ];
      CLAP_PATH = [ "/lib/clap" ];
      LADSPA_PATH = [ "/lib/ladspa" ];
      DSSI_PATH = [ "/lib/dssi" ];
    };
    # ... plus the per-user dirs, where yabridge puts its Windows plugin bridges.
    environment.sessionVariables = {
      LV2_PATH = [ "$HOME/.lv2" ];
      VST_PATH = [ "$HOME/.vst" ];
      VST3_PATH = [ "$HOME/.vst3" ];
      CLAP_PATH = [ "$HOME/.clap" ];
    };
  };
}
