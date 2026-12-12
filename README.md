# Capture

Record a window with audio from a different app, mix in a microphone, then paste the video into a message. Capture takes screenshots and records video of a window, a resizable area or an entire Mac display.

[![Capture toolbar set to an 844 × 720 area with system audio](docs/toolbar.png)](docs/demo.mp4)

[Watch the 38-second demo](docs/demo.mp4) · [Recording tests](docs/Verification.md) · [macOS builds](https://github.com/dicnunz/capture/actions/workflows/check.yml)

## Build on macOS

Requires macOS 15 or later, Swift 6 and the macOS 26 SDK from Xcode 26 or its Command Line Tools. The native app uses only Apple frameworks.

```sh
git clone https://github.com/dicnunz/capture.git
cd capture
./script/build_and_run.sh
```

The script builds and opens `outputs/Capture.app`. Grant **Screen & System Audio Recording** when prompted. Capture requests microphone permission only when you record with a microphone.

The demo and [Apple silicon preview](https://github.com/dicnunz/capture/releases/tag/v0.1.0) are from **v0.1.0**, an ad hoc signed build without Apple notarization. That version can switch targets when a window closes or a display disconnects. The current source requires a new selection in either case.

## Record or copy

Open the toolbar with **Control + Command + Shift + 5**. Choose **Screen**, **Window** or **Area**. Audio can come from the system, a microphone or one app, including **all of its windows and tabs**. Choose **Add microphone** for narration or **Off** for silent video.

| Action | Shortcut or gesture |
| --- | --- |
| Select an area | Drag, then move the selection or resize its edges |
| Save a screenshot | Return for a screen or area, or click the highlighted window |
| Copy a screenshot without writing a file | ⌘C in the selector or toolbar |
| Start recording | ⌘R in the toolbar or while selecting an area or window |
| Stop and save | ⌃⌘⇧5 |
| Stop and copy the video file | ⌃⌘⇧C |
| Copy or open the preview | ⌘C or Return |
| Cancel a selection or countdown | Esc |

Saved captures go to `~/Movies/Captures`. **Stop and Copy** puts the MP4 in a temporary cache so it can be pasted as a file. To keep it, choose **Preview Last Capture** in the menu bar and then **Save**. Capture cleans up files older than seven days at launch, except the one still on the clipboard.

## How it works

[CaptureEngine.swift](Sources/Capture/CaptureEngine.swift) uses separate ScreenCaptureKit streams for the picture and app or system audio. Changing the capture area leaves the audio filter intact. When you add a microphone, Capture mixes both tracks into stereo AAC at 48 kHz and copies the compressed video without re-encoding it.

Screenshots are native-size PNGs. **High quality** records SDR HEVC at up to 60 fps. **Compatible** uses H.264 at up to 30 fps. Actual frame delivery depends on screen updates and hardware.

Run `./script/test.sh` to check target selection and mix two tracks from the demo without screen or microphone access. Use `./script/build_and_run.sh --build-only` to build the app without launching it.

The [local demo playground](outputs/playground/) provides a test tone and moving backgrounds. Its [third-party libraries](THIRD_PARTY_NOTICES.md) are separate from the [MIT-licensed](LICENSE) app.
