# Android Development Module Configuration Example

This module provides Android development environment setup including:
- Android SDK tools
- Android Studio
- Android Emulator support
- Flutter SDK (optional)
- Kotlin and Java development tools
- Build tools (Gradle, CMake, etc.)

## Enabling the Module

Add to your `home.nix`:

```nix
modules.android = {
  enable = true;
  enableEmulator = true;
  apiLevel = 34;
  enableFlutterSupport = true;
};
```

## Configuration Options

- **enable**: Boolean - Master switch for Android development environment
- **enableEmulator**: Boolean - Install Android Emulator (default: true)
- **apiLevel**: Integer - Default Android API level (default: 34, recommended: 33-34)
- **enableFlutterSupport**: Boolean - Install Flutter SDK (default: true)

## What Gets Installed

### Core Tools
- `android-tools` - ADB, fastboot, and other Android platform tools
- `android-studio` - Full Android IDE
- `gradle` - Build system for Android apps
- `jdk` / `jdk21` - Java development kits
- `kotlin` - Kotlin compiler and tools
- `maven` - Additional build tool

### Flutter Support (if enabled)
- `flutter` - Flutter SDK
- `dart` - Dart programming language
- `fvm` - Flutter Version Manager

### Build Tools
- `ninja` - Build system
- `cmake` - Build configuration
- `gnumake` - GNU Make
- `pkg-config` - Package configuration tool

### Optional
- `android-studio` - Full IDE (included by default)
- `logcat` - Android logging tool

## Environment Variables

The module automatically sets:
- `ANDROID_HOME` - Points to `~/.android`
- `ANDROID_SDK_ROOT` - Points to `~/Android/Sdk`
- `JAVA_HOME` - JDK path

## Quick Commands

After enabling the module:

```bash
# List connected devices/emulators
adb devices

# Start default emulator
android-emulator

# Start custom emulator with API level
android-emulator my-device 33

# Run Flutter app
flutter run

# Check Flutter doctor
flutter doctor

# Run on specific device
flutter run -d emulator-5554
```

## Initial Setup

On first run, you may need to:

1. Accept Android licenses:
   ```bash
   yes | flutter doctor --android-licenses
   ```

2. Configure your IDE:
   - Open Android Studio
   - Complete the setup wizard
   - Install SDK platforms and tools as prompted

3. Create your first AVD (Android Virtual Device):
   ```bash
   android-emulator  # Creates "flutter-dev" by default
   ```

## System Configuration

If using physical Android devices, the module includes udev rules in `~/.config/udev/rules.d/51-android.rules`.

For these rules to take effect:
```bash
sudo udevadm control --reload-rules
sudo udevadm trigger
```

## Troubleshooting

### "avdmanager: command not found"
The module installs Android Studio, which includes avdmanager. Make sure the module is enabled and home-manager is applied.

### Emulator won't start
```bash
# Check if port 5554 is available
lsof -i :5554

# Kill hanging qemu processes if needed
pkill -f qemu-system
```

### Flutter doesn't detect emulator
```bash
# Verify ADB sees the device
adb devices

# Refresh Flutter's device list
flutter clean
flutter pub get

# Try running with verbose output
flutter run -v
```

### Hardware acceleration issues
The emulator script uses `-gpu auto` by default. If you experience issues:

1. Check if nested virtualization is available:
   ```bash
   grep -o vmx /proc/cpuinfo | head -1
   ```

2. On older systems, try software rendering:
   ```bash
   emulator -avd flutter-dev -gpu off
   ```

## Integration with Other Modules

This module works well with:
- Development shells in `flake.nix`
- Other programming language modules
- The virtualization module for testing on different environments

## Performance Tips

1. **Default settings are optimized** for development:
   - 2GB RAM allocation
   - 4GB disk space
   - x86_64 architecture (fastest on modern systems)
   - GPU acceleration enabled

2. **For slower systems**, modify the emulator script:
   - Reduce memory to 1536MB
   - Disable GPU acceleration (`-gpu off`)
   - Disable snapshots

3. **For faster iteration**:
   - Use Flutter's hot reload/hot restart
   - Keep emulator running between test sessions
   - Use `flutter run -v` to see detailed logs

## Additional Resources

- [Android Developer Documentation](https://developer.android.com/)
- [Flutter Documentation](https://flutter.dev/docs)
- [Android Emulator Guide](https://developer.android.com/studio/run/emulator)
- [ADB Documentation](https://developer.android.com/studio/command-line/adb)
