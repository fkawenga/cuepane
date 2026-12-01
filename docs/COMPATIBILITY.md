# Recording compatibility

Capture exclusion is a request, not a guarantee. CuePane's native app uses `NSWindow.sharingType = .none`. Different macOS versions and capture APIs can treat that request differently. Never rely on it before inspecting a test recording.

| Mode | Current status |
| --- | --- |
| Browser prompter | Visible when its tab/window is recorded; no exclusion feature |
| Native macOS + Loom | Not yet verified |
| Native macOS + QuickTime | Not yet verified |
| Native macOS + Screen Studio | Not yet verified |
| Native macOS + Zoom | Not yet verified |

## Run a two-minute check

1. Open the native app and load `examples/demo.txt`. Put its window over something easy to recognize on your desktop.
2. In your recorder, choose the capture mode you intend to use: entire display, application window, or browser tab. Write down that mode and the app versions.
3. Record ten seconds while the CuePane script is moving. Stop the recording.
4. Play the saved recording. Check whether CuePane appears, whether a blank rectangle remains, and whether the content underneath is visible. Inspect the exported file, not only the recording preview.
5. Repeat for any other capture mode you plan to use. A pass for browser-tab capture does not prove display-capture exclusion: tab capture may never include other windows in the first place.

Report macOS version, recorder/version, capture mode, CuePane commit/version, and the actual result in a GitHub issue. Use the synthetic demo script; avoid uploading private recordings.

If the window is captured, keep notes outside the selected recording area or use a separate display/device. Do not describe that workaround as capture exclusion.
