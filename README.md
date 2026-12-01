# CuePane

**Find your words. Keep your flow.**

Your script beside the camera. Your attention on the story.

A free, local-first teleprompter for tutorials, product demos, sales walkthroughs, and asynchronous updates. Keep your notes near the camera and spend less effort memorizing your next line. Built by Farai Kawenga for his own recording workflow.

The native app requests capture exclusion; test with your recorder first. Loom compatibility has not been verified. The browser companion provides prompting without capture exclusion.

Two implementations, no account or API key required:

| Version | Run it | Features |
| --- | --- | --- |
| Browser | Open `web/index.html` | Script editor, local storage, mirroring, guide line, fullscreen, section jumps |
| Native macOS | `make build`, then `./build/CuePane examples/demo.txt` | Floating window, adjustable dimensions and opacity, file picker, section jumps |

## Record with less to remember

You have a tutorial to explain, a demo to deliver, or an update to record. Keep the words nearby, move through your talking points, and spend less energy finding your place.

- **No account, no API bill.** Both versions run on your device.
- **Your script stays yours.** No uploads, analytics, or external app dependencies.
- **Read at your pace.** Change speed and size, mark cues, and jump between sections.
- **Make it your own.** MIT-licensed source you can inspect and adapt.

## Try it

The browser version is one self-contained HTML file. Download the repository and open `web/index.html` in a modern browser. Press **E**, paste a script, and choose **Save & close**. Press **Space** to start.

The browser companion includes text export, word count, a reading-time estimate, and a control-restoration button. Playback starts paused and pauses when its tab is hidden.

Scripts and settings stay in that browser's local storage when available. There are no network requests, analytics, external fonts, or dependencies in the application. Shared computers retain saved scripts until browser data is cleared. Browser privacy settings can prevent saving.

For the native app, install Apple's Xcode Command Line Tools, then run:

```sh
make app
open build/CuePane.app
# Or launch directly with a script:
./build/CuePane examples/demo.txt
```

Without an argument, the native app reads `~/Documents/prompter.txt`. Press **O** to choose a text file. The CuePane menu bar item provides Open script, play/pause, restart, and quit. The app bundle is unsigned and not notarized; this release builds from source.

## Script format

Blank lines separate paragraphs. A paragraph containing `...` marks a section boundary. Put production cues in brackets:

```text
[LOOK AT CAMERA]

Welcome. Today we are going to explain one useful idea.

...

[SHOW DEMO]

This is the next section.
```

## Controls

| Action | Browser | Native macOS |
| --- | --- | --- |
| Play / pause | Space or click script | Space |
| Faster / slower | Up / Down | Up / Down |
| Larger / smaller text | + / - | + / - |
| Next / previous section | J / K | J / K |
| Restart | R | R |
| Edit / open file | E, then Open .txt | O |
| Horizontal / vertical mirror | M / V | — |
| Guide / hide toolbar / fullscreen | G / H / F | — |
| Narrower / wider window | — | [ / ] |
| Shorter / taller window | — | , / . |
| Dim background / quit | — | D / Q |

## Recording compatibility

The native version requests capture exclusion using `NSWindow.sharingType = .none`. **This is not a guarantee:** capture behavior varies with macOS version, recording software, and capture API. Make a short test recording before relying on it. The browser version does not hide itself from recording.

## Project status

This is an early public release of an existing personal tool. No external adoption, download counts, or capture compatibility matrix has been established. The browser and native implementations currently have separate rendering code and some different features.

## Contribute

See [CONTRIBUTING.md](CONTRIBUTING.md). Useful first contributions include accessibility testing, native layout improvements, and documented recording compatibility reports. Please use synthetic sample scripts in issues.

## Verification and demo

Run `make test` for browser logic regression checks and `make app` on macOS to compile and package the native app. Automated checks cover malformed saved settings, HTML escaping, storage failures, keyboard focus, playback persistence, and long frame gaps. They do not verify visual layout or screen-capture exclusion.

See the [recording compatibility guide](docs/COMPATIBILITY.md) and [45-second demo plan](docs/DEMO.md). The demo video has not yet been recorded.

## License

MIT. See [LICENSE](LICENSE).
