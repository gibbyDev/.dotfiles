# A Windows 11 VM that starts from a keybind (SUPER + ALT + W, or `windows-vm`), run by
# quickemu on KVM with a software TPM and Secure Boot, which Windows 11 insists on.
#
# The first run downloads the Windows 11 ISO and the virtio drivers from Microsoft and Fedora
# (about 7 GB) into ~/VMs, in a terminal so progress is visible, and boots the installer. If
# Microsoft refuses the automated download it asks me to save the ISO by hand instead.
# Install Windows as usual, loading the storage driver from the virtio ISO if asked. Later
# runs just boot the VM. `windows-vm --kill` powers it off.
{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.modules.windows-vm;

  windows-vm = pkgs.writeShellApplication {
    name = "windows-vm";
    runtimeInputs = with pkgs; [
      quickemu
      coreutils
      gnused
      libnotify
    ];
    text = ''
      # windows-vm [--kill]: start the Windows 11 VM, creating it on first use.
      dir="$HOME/VMs"
      vm=windows-11
      mkdir -p "$dir"
      cd "$dir"

      if [ "''${1:-}" = --kill ]; then
        exec quickemu --vm "$vm.conf" --kill
      fi

      if [ -f "$vm/$vm.pid" ] && kill -0 "$(cat "$vm/$vm.pid")" 2>/dev/null; then
        notify-send "Windows 11" "Already running"
        exit 0
      fi

      if [ ! -f "$vm.conf" ]; then
        # The download is long: run it where I can watch it
        if [ ! -t 1 ]; then
          exec ${lib.getExe pkgs.kitty} --class windows-vm-setup -e "$0" "$@"
        fi
        quickget windows 11

        # Microsoft sometimes refuses automated downloads. quickget still writes the config,
        # so wait for a manual download and point the config at it.
        iso=$(sed -n 's/^iso="\(.*\)"/\1/p' "$vm.conf")
        if [ ! -f "$iso" ]; then
          echo
          echo "Download the Windows 11 ISO from https://www.microsoft.com/software-download/windows11"
          echo "and save it in $dir/$vm/"
          read -rp "Press Enter when it is there. "
          iso=$(find "$vm" -maxdepth 1 -iname 'win*.iso' | head -n 1)
          if [ -z "$iso" ]; then
            echo "No Win*.iso found in $dir/$vm/" >&2
            read -rp "Press Enter to close. "
            exit 1
          fi
          sed -i "s|^iso=.*|iso=\"$iso\"|" "$vm.conf"
        fi

        # Later assignments win: quickemu sources this file as shell
        {
          echo 'cpu_cores="${toString cfg.cores}"'
          echo 'ram="${cfg.memory}"'
          echo 'disk_size="${cfg.diskSize}"'
        } >>"$vm.conf"
      fi

      notify-send "Windows 11" "Starting"
      setsid quickemu --vm "$vm.conf" --display ${cfg.display} \
        >"$HOME/.cache/windows-vm.log" 2>&1 &
    '';
  };
in
{
  options.modules.windows-vm = {
    enable = lib.mkEnableOption "Windows 11 VM with a launcher";

    cores = lib.mkOption {
      type = lib.types.ints.positive;
      default = 8;
      description = "CPU cores given to the VM.";
    };

    memory = lib.mkOption {
      type = lib.types.str;
      default = "16G";
      description = "RAM given to the VM.";
    };

    diskSize = lib.mkOption {
      type = lib.types.str;
      default = "128G";
      description = "Size of the virtual disk. It only takes up space as Windows uses it.";
    };

    display = lib.mkOption {
      type = lib.types.enum [
        "gtk"
        "sdl"
        "spice"
        "spice-app"
      ];
      default = "gtk";
      description = "quickemu display backend.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      windows-vm
      pkgs.quickemu # also provides quickget
    ];
  };
}
