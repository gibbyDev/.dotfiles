# Android development: a declarative SDK (androidenv), an emulator that starts from a keybind
# (SUPER + ALT + A, or `android-emulator`) and Flutter. The SDK lives in the Nix store, so
# nothing is installed by hand and Gradle must not try to download SDK parts: everything an
# app builds against has to be listed here.
{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.modules.android;

  api = toString cfg.apiLevel;
  # Flutter's default compileSdk, so a fresh `flutter create` project builds without changes
  compileApi = "36";
  buildTools = "36.0.0";

  androidenv = pkgs.androidenv.override { licenseAccepted = true; };

  sdk = androidenv.composeAndroidPackages {
    platformVersions = lib.unique [
      api
      compileApi
    ];
    buildToolsVersions = [ buildTools ];
    includeEmulator = true;
    includeSystemImages = true;
    systemImageTypes = [ "google_apis" ];
    abiVersions = [ "x86_64" ];
    # Gradle asks for the NDK Flutter pins even when the app has no native code
    includeNDK = true;
    ndkVersions = [ "28.2.13676358" ];
    includeCmake = false;
  };
  sdkRoot = "${sdk.androidsdk}/libexec/android-sdk";

  android-emulator = pkgs.writeShellApplication {
    name = "android-emulator";
    runtimeInputs = with pkgs; [
      coreutils
      gnugrep
      libnotify
      jdk21
    ];
    text = ''
      # android-emulator [name] [api level]: start an emulator (creating its AVD on first use)
      # and tell me when it has booted. Safe to run from a keybind: it does not need a terminal.
      export ANDROID_HOME=${sdkRoot}
      export ANDROID_SDK_ROOT=${sdkRoot}
      export ANDROID_USER_HOME="$HOME/.android"
      export ANDROID_AVD_HOME="$HOME/.android/avd"
      # The emulator's own Qt has no Wayland plugin, so it runs through XWayland
      export QT_QPA_PLATFORM=xcb
      PATH=${sdk.androidsdk}/bin:$PATH

      level=''${2:-${api}}
      name=''${1:-pixel-api-$level}
      log="$HOME/.cache/android-emulator.log"
      mkdir -p "$ANDROID_AVD_HOME" "$(dirname "$log")"

      if adb devices | grep -q '^emulator-'; then
        notify-send "Android emulator" "One is already running"
        exit 0
      fi

      if [ ! -d "$ANDROID_AVD_HOME/$name.avd" ]; then
        notify-send "Android emulator" "Creating $name (API $level)"
        echo no | avdmanager create avd \
          --name "$name" \
          --package "system-images;android-$level;google_apis;x86_64" \
          --device pixel_6 >"$log" 2>&1 || {
          notify-send -u critical "Android emulator" "Could not create $name, see $log"
          exit 1
        }
      fi

      # -no-snapshot-save: always cold boot to a clean state
      setsid emulator -avd "$name" -gpu host -no-snapshot-save -no-boot-anim >>"$log" 2>&1 &

      notify-send "Android emulator" "Starting $name"
      adb wait-for-device
      until [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do
        sleep 2
      done
      notify-send "Android emulator" "$name is ready, run flutter run"
    '';
  };
in
{
  options.modules.android = {
    enable = lib.mkEnableOption "Android SDK, emulator and Flutter";

    apiLevel = lib.mkOption {
      type = lib.types.int;
      default = 36;
      description = "Android API level of the emulator's system image.";
    };

    enableFlutterSupport = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install the Flutter SDK, configured to build against this Android SDK.";
    };
  };

  config = lib.mkIf cfg.enable {
    home = {
      packages =
        with pkgs;
        [
          android-emulator
          android-tools # adb, fastboot
          scrcpy # mirror and control a phone or the emulator
          jdk21
        ]
        ++ lib.optionals cfg.enableFlutterSupport [ flutter ];

      sessionVariables = {
        ANDROID_HOME = sdkRoot;
        ANDROID_SDK_ROOT = sdkRoot;
        ANDROID_USER_HOME = "$HOME/.android";
        JAVA_HOME = "${pkgs.jdk21}";
        # Gradle's own aapt2 is a generic Linux binary that cannot run on NixOS
        GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${sdkRoot}/build-tools/${buildTools}/aapt2";
      };
    };
  };
}
