# Capture verification

## Current source

The [selection tests](../Tests/CaptureTests/CaptureSelectionTests.swift) feed synthetic window and display IDs to the toolbar’s selection logic. They check what happens when a target disappears, the list changes order or the user switches screens.

The [mixer test](../Tests/CaptureTests/AudioMixTests.swift) makes a one-second MP4 using the demo’s test tone on two tracks. One plays during the first half and the other during the second. The production mixer must produce one 48 kHz stereo AAC track with sound in both halves and preserve the compressed video bytes. This tests mixing after capture. Live app isolation requires separate checks.

The [macOS workflow](../.github/workflows/check.yml) runs these tests, builds the release configuration and checks the bundle signature. It requires no screen, microphone or clipboard access. Live recording and permission prompts need a separate manual check.

```sh
./script/test.sh
./script/build_and_run.sh --build-only
codesign --verify --strict outputs/Capture.app
```

For a live check, choose a window, close it, then reopen the toolbar. **Window** should show **Choose a window**. Pressing Return should prompt you to choose an open window. Repeat with a disconnected display and confirm that a saved area never moves to another screen.

Before distributing a new build, also repeat the live checks below on that revision. Check screen, window and area selection, cancellation, shortcuts, clipboard pastes, simultaneous audio sources and recovery after a failed save or mix. Confirm the ZIP matches the tested app and record a fresh demo.

## Preview release v0.1.0

The following measurements come from the [October 10, 2026 build](https://github.com/dicnunz/capture/tree/v0.1.0) on macOS 26.6.2. The preview predates the selection tests and fix. The [demo](demo.mp4) is an edited recording of the native app and its output.

Three screenshots decoded as lossless PNGs with Display P3 profiles. Area and window captures were 1280 × 724, and the full display was 3420 × 2224. All five HEVC recordings decoded with FFmpeg at their native dimensions.

| Recording | Dimensions | Video duration |
| --- | --- | --- |
| Audio off | 1280 × 724 | 3.298 s |
| System audio | 1280 × 724 | 3.397 s |
| Selected app audio | 1280 × 724 | 3.430 s |
| Window | 1280 × 724 | 2.110 s |
| Screen | 3420 × 2224 | 1.988 s |

### Audio isolation and mixing

Two native apps played simultaneous tones at 660 Hz and 1120 Hz. System capture contained both. Selecting the first app retained the 660 Hz tone and suppressed the 1120 Hz tone by 111.9 dB in one measured second. This figure applies only to that fixture and segment. Audio off produced no audio track. App and system captures each produced one 48 kHz stereo AAC track.

Mixing two test tracks preserved both sources and the compressed HEVC video bytes. A live microphone test produced a 1688 × 1440 HEVC video track lasting 26.1967 seconds and a 48 kHz stereo AAC track lasting 26.1971 seconds. FFmpeg decoded the file. A forced mixing failure preserved the original video with separate audio tracks.

### Clipboard and recording lifecycle

- A 1576 × 1096 area screenshot pasted into TextEdit without creating a file in Movies.
- A video copied from the area selector pasted into Finder with a matching SHA-256 hash. The copy created no additional file in Movies.
- Quitting during a 10.76-second window recording saved a playable HEVC/AAC MP4 before exit.
- A separate stream recorded the toolbar for the demo while the area recording excluded it. Both 1412 × 1440 HEVC/AAC files decoded successfully.
- Preview playback, Open in QuickTime, window selection and cancellation, and foreground shortcuts passed. The archive’s 1,364,144-byte Apple silicon executable passed strict code signature verification.

The five-file run used HEVC. Earlier H.264 files decoded successfully. The release checks did not exercise a second physical display, long recordings or shortcut delivery from another foreground app.

## Implementation references

[Apple’s capture sample](https://developer.apple.com/documentation/screencapturekit/capturing-screen-content-in-macos), [audio filtering](https://developer.apple.com/videos/play/wwdc2022/10155/), [microphone capture](https://developer.apple.com/videos/play/wwdc2024/10088/) and [Nonstrict’s recording example](https://github.com/nonstrict-hq/ScreenCaptureKit-Recording-example).
