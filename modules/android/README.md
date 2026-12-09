# Android module

A declarative Android SDK, an emulator that starts from a keybind, and Flutter. Enable it in a
host's `home.nix`:

```nix
modules.android = {
  enable = true;
  apiLevel = 36; # emulator system image, default 36
  enableFlutterSupport = true; # default true
};
```

## What you get

- **SDK** from `androidenv`, in the Nix store: platform and build tools 36, NDK 28.2 (the version
  Flutter pins), the emulator and a `google_apis` x86_64 system image. `ANDROID_HOME` and
  `GRADLE_OPTS` (the aapt2 override NixOS needs) are set for you.
- **`android-emulator [name] [api]`**, also `SUPER + ALT + A`: creates the AVD on first use,
  boots it with the host GPU and sends a notification when it is ready. Log:
  `~/.cache/android-emulator.log`.
- **Flutter**, `adb`, `scrcpy` and JDK 21.

Gradle cannot install SDK parts into the read-only store. If a build asks for a platform, build
tools or NDK version that is missing, add it to `composeAndroidPackages` in `default.nix`.

## Trying it

`apps/pocket_tasks` is a small Flutter task list for this:

```sh
android-emulator
cd ~/.dotfiles/apps/pocket_tasks
flutter run
```

Open a new shell after the first rebuild so the environment variables are loaded.
