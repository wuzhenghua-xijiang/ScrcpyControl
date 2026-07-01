# Scrcpy Control

[中文说明](README_zh.md)

Scrcpy Control is a macOS Android mirroring controller. It keeps the QtScrcpy-style side panel, but launches the bundled official scrcpy 4.0 binary for mirroring, control, recording, and native Android audio forwarding.

## Features

- Connect Android devices over USB or Wi-Fi.
- Forward device audio to the Mac on Android 11+ using scrcpy native audio, with no extra audio helper required.
- Configure video bitrate, maximum size, maximum FPS, always-on-top, recording, screen-off, and orientation from the UI.
- Switch keyboard input modes: `Text input` is better for IME text entry, while `Physical keyboard` can improve Enter and shortcut behavior in some apps.
- Fix CJK input from macOS IMEs: non-ASCII text is pasted through the Android clipboard, while English input keeps the normal key/text path.
- Bundles scrcpy 4.0, adb, and runtime dependencies inside the macOS app.
- The mirror window is titled `Scrcpy Control`, and the mirror subprocess is named `ScrcpyControlMirror` instead of `scrcpy`.

## Requirements

- Apple Silicon Mac.
- Android device with USB debugging enabled.
- Android 11+ for native audio forwarding.

## Install

Download `ScrcpyControl-mac-arm64.dmg`, open it, and drag `ScrcpyControl.app` to `Applications`.

If macOS blocks the app because it was downloaded from the internet, run:

```bash
xattr -dr com.apple.quarantine /Applications/ScrcpyControl.app
```

## Usage

1. Connect the Android device by USB and allow USB debugging on the device.
2. Open `Scrcpy Control`.
3. Click refresh devices and select the device.
4. Adjust bitrate, resolution, FPS, or other launch options.
5. Click start service.
6. Use start audio / stop audio to enable or disable device audio forwarding.

The bitrate field is passed to scrcpy as arguments such as `--video-bit-rate=30M`. Restart mirroring after changing bitrate. On static screens, 1M and 60M may look similar; motion-heavy content or recording file size makes the difference easier to see.

The default keyboard mode is `Text input`, which launches scrcpy with `--keyboard=sdk --prefer-text` for better normal text and IME input. If the target app does not treat Enter as send, switch `keyboard` to `Physical keyboard` and restart mirroring. This uses `--keyboard=uhid`, closer to a hardware keyboard. Whether Enter sends is still controlled by the Android app's input field settings.

When a macOS IME commits Chinese text, upstream scrcpy may fail with `Could not inject char u+...` on some Android devices. Scrcpy Control bundles a patched `ScrcpyControlMirror`: non-ASCII text such as CJK or emoji is sent by setting the Android clipboard and pressing paste, while ASCII text keeps the normal injection path.

## Troubleshooting

### Text works, but Enter does not send

- Make sure the Android input focus is inside the text field.
- Try `keyboard: Physical keyboard`, then restart mirroring.
- If it still does not send, the Android app likely treats Enter as newline or disables Enter-to-send. Enable that app setting, or tap the send button.

## Build macOS

Qt 5 and the official scrcpy macOS aarch64 distribution are required.

```bash
cmake -S . -B ci/build_temp -G Ninja \
  -DCMAKE_PREFIX_PATH=/opt/homebrew/opt/qt@5/lib/cmake/Qt5 \
  -DQT_DESIRED_VERSION=5 \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DQTSCRCPY_SCRCPY_DIST=/path/to/scrcpy-macos-aarch64-v4.0

cmake --build ci/build_temp --config RelWithDebInfo -j8
macdeployqt output/arm64/RelWithDebInfo/ScrcpyControl.app
codesign --force --deep --sign - output/arm64/RelWithDebInfo/ScrcpyControl.app
```

To rebuild the bundled patched mirror from upstream scrcpy v4.0:

```bash
scripts/rebuild-scrcpy-control-mirror.sh /path/to/scrcpy-v4.0-src /path/to/scrcpy-macos-aarch64-v4.0
```

## Credits

Based on [QtScrcpy](https://github.com/barry-ran/QtScrcpy) and [scrcpy](https://github.com/Genymobile/scrcpy). Licensed under the upstream project licenses.
