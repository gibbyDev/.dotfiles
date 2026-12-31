{
  imports = [ ../../modules ];

  modules.android.enable = true;
  modules.windows-vm.enable = true;
  modules.audio.enable = true;

  # Version this profile was first created with; do not bump on upgrades.
  home.stateVersion = "26.05";
}
