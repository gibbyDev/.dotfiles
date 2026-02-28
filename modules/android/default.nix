{ config, pkgs, lib, ... }:

let
  cfg = config.modules.android;
in
{
  options.modules.android = {
    enable = lib.mkEnableOption "Android development environment with emulator support";

    enableEmulator = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Android emulator for testing Flutter and Android apps";
    };

    apiLevel = lib.mkOption {
      type = lib.types.int;
      default = 34;
      description = "Default Android API level for the emulator";
    };

    enableFlutterSupport = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Flutter SDK and related tools";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      # Core Android development tools
      android-tools
      android-studio
      gradle
      
      # Required for emulator
      (if cfg.enableEmulator then android-studio else null)
      
      # Flutter SDK for app development
      (if cfg.enableFlutterSupport then flutter else null)
      
      # Additional development tools
      jdk
      jdk21
      kotlin
      maven
      
      # Build and compilation utilities
      ninja
      cmake
      gnumake
      pkg-config
      
      # Debugging and monitoring
      logcat
      
    ] ++ lib.optionals cfg.enableFlutterSupport [
      dart
      fvm  # Flutter Version Manager
    ];

    # Environment variables for Android development
    home.sessionVariables = lib.mkIf cfg.enable {
      ANDROID_HOME = "$HOME/.android";
      ANDROID_SDK_ROOT = "$HOME/Android/Sdk";
      ANDROID_USER_HOME = "$HOME/.android";
      JAVA_HOME = "${pkgs.jdk}/lib/openjdk";
    };

    # Add Android tools to PATH
    home.sessionPath = lib.mkIf cfg.enable [
      "$ANDROID_SDK_ROOT/emulator"
      "$ANDROID_SDK_ROOT/tools"
      "$ANDROID_SDK_ROOT/tools/bin"
      "$ANDROID_SDK_ROOT/platform-tools"
      "$ANDROID_SDK_ROOT/cmdline-tools/latest/bin"
    ];

    # Create a script to launch the Android emulator easily
    home.file.".local/bin/android-emulator" = lib.mkIf cfg.enableEmulator {
      executable = true;
      text = ''
        #!/usr/bin/env bash
        # Simple Android Emulator launcher script

        set -e

        EMULATOR_NAME="''${1:-flutter-dev}"
        API_LEVEL="''${2:-${toString cfg.apiLevel}}"

        echo "Starting Android Emulator: $EMULATOR_NAME (API $API_LEVEL)"

        # Check if AVD exists, if not create it
        if ! grep -q "^[^#]*name=$EMULATOR_NAME" ~/.android/avd/devices.txt 2>/dev/null; then
          echo "Creating AVD: $EMULATOR_NAME..."
          echo "no" | avdmanager create avd \
            --name "$EMULATOR_NAME" \
            --package "system-images;android-$API_LEVEL;google_apis;x86_64" \
            --device "pixel_6" \
            --force
        fi

        # Launch emulator
        emulator -avd "$EMULATOR_NAME" \
          -memory 2048 \
          -partition-size 4096 \
          -dns-server 8.8.8.8 \
          -no-snapshot-load \
          -no-snapshot-save \
          -gpu auto \
          &

        echo "Emulator starting in background (PID: $!)"
        echo "Waiting for boot..."

        # Wait for emulator to boot
        for i in {1..60}; do
          if adb shell getprop sys.boot_completed 2>/dev/null | grep -q "1"; then
            echo "✓ Emulator fully booted!"
            break
          fi
          echo -n "."
          sleep 2
        done
      '';
    };

    # Optional: Add udev rules for Android devices if needed
    # This allows debugging on physical devices without root
    home.file.".config/udev/rules.d/51-android.rules" = lib.mkIf cfg.enable {
      text = ''
        # Android debug bridge
        SUBSYSTEM=="usb", ATTR{idVendor}=="0bb4", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="0e79", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="0502", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="0b05", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="413c", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="0489", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="091e", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="0d4d", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="05c6", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="04da", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="04b7", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="04b8", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="04b9", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="0bed", MODE="0666", GROUP="adbusers"
        SUBSYSTEM=="usb", ATTR{idVendor}=="1d4d", MODE="0666", GROUP="adbusers"
      '';
    };
  };
}
