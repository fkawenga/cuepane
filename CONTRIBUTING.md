# Contributing

Start with an issue describing the user problem, platform, and steps to reproduce. Small focused pull requests are welcome. Do not include personal scripts, recordings, credentials, or generated binaries.

## Development

The native app is `src/CuePane.swift` and uses AppKit. Run `make build` on macOS. The browser app is `web/index.html`; edit it and refresh your browser. No package installation is required.

## Verification

For browser changes, check script editing, HTML characters rendered as literal text, play/pause, speed and size limits, section jumps, mirroring, reload persistence, and operation when storage is blocked. For native changes, compile and check opening a UTF-8 file, play/pause, section jumps, and resizing. Report your OS/browser and what you verified.

Capture-exclusion reports should specify macOS version, recorder/version, capture mode, and observed result. Do not generalize one successful recorder test to every recording method.

## Candidate improvements

- Screen-reader and keyboard testing with real assistive technology.
- Native window reflow and section navigation after resizing.
- Live script reload and native preferences.
- Recording compatibility reports across actual OS/recorder versions.
- Shared documented script syntax and parser tests.

By submitting code, you agree to contribute it under this repository's MIT license.
