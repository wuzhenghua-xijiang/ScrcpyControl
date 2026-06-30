# Scrcpy Control

[English README](README.md)

Scrcpy Control 是一个 macOS 上的 Android 投屏控制工具。它保留 QtScrcpy 的侧边栏操作习惯，但实际投屏、控制和音频转发由内置的官方 scrcpy 4.0 执行。

## 特性

- USB / Wi-Fi 连接 Android 设备。
- Android 11 及以上支持将手机声音同步播放到电脑端，使用 scrcpy 原生音频能力，无需额外音频组件。
- 支持在界面里调整码率、最大分辨率、最大帧率、窗口置顶、录制、息屏、横竖屏锁定等参数。
- macOS App 已内置 scrcpy 4.0、adb 和运行依赖，删除 Downloads 目录里的原始下载包不会影响运行。
- 镜像窗口标题为 `Scrcpy Control`，镜像子进程名为 `ScrcpyControlMirror`，不再以 `scrcpy` 显示。

## 系统要求

- macOS Apple Silicon。
- Android 设备需要开启 USB 调试。
- 音频转发需要 Android 11+。Android 10 及以下通常只能投屏和控制，不能用 scrcpy 原生音频。

## 安装

下载 `ScrcpyControl-mac-arm64.dmg`，打开后把 `ScrcpyControl.app` 拖到 `Applications`。

如果系统提示无法打开，可以在终端执行：

```bash
xattr -dr com.apple.quarantine /Applications/ScrcpyControl.app
```

## 使用

1. 用 USB 连接手机，并在手机上允许 USB 调试。
2. 打开 `Scrcpy Control`。
3. 点击“刷新设备”，选择设备。
4. 根据需要调整码率、分辨率、帧率等参数。
5. 点击“启动服务”开始投屏。
6. 点击“start audio”开启手机声音转发；点击“stop audio”关闭音频。

码率会作为 scrcpy 参数传入，例如 `--video-bit-rate=30M`。改变码率后需要重新启动投屏进程才会生效。静态界面下 1M 和 60M 可能看起来差别不明显，动态视频、游戏画面或录制文件大小更容易体现差异。

## 常见问题

### 手机声音没有到电脑

- 确认手机系统是 Android 11 或更高版本。
- 确认手机媒体音量不是 0。
- 确认 macOS 当前输出设备和音量正常。
- 部分 App 会限制音频捕获，建议用系统媒体播放器或不同 App 交叉验证。

### 清晰度不高

- 把码率调到 `30 Mbps` 或更高。
- 把最大分辨率调高，或选择原始分辨率。
- 如果画面主要是静态 UI，码率提升不一定肉眼明显；分辨率通常更影响文字清晰度。

## 构建 macOS 包

需要 Qt 5 和官方 scrcpy macOS aarch64 发行包。

```bash
cmake -S . -B ci/build_temp -G Ninja \
  -DCMAKE_PREFIX_PATH=/opt/homebrew/opt/qt@5/lib/cmake/Qt5 \
  -DQT_DESIRED_VERSION=5 \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DQTSCRCPY_SCRCPY_DIST=/path/to/scrcpy-macos-aarch64-v4.0

cmake --build ci/build_temp --config RelWithDebInfo -j8
macdeployqt output/arm64/RelWithDebInfo/ScrcpyControl.app
```

## 鸣谢

本项目基于 [QtScrcpy](https://github.com/barry-ran/QtScrcpy) 和 [scrcpy](https://github.com/Genymobile/scrcpy)。遵循原项目许可证。
