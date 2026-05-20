# PBSpeak

PBSpeak is a macOS menu bar app that speaks the current text contents of the
clipboard. It is designed for quick clipboard read-aloud workflows without
keeping a full application window open.

## Features

- Speak the current clipboard text from the menu bar.
- Toggle speech with a global hot key.
- Stop current speech by pressing the hot key again.
- Configure the hot key from the settings window.
- Adjust speech rate.
- Choose a system speech voice, or use the system default.

## Usage

Launch PBSpeak, then use the menu bar item to speak the clipboard or open
settings.

The default hot key is:

```text
Option + Command + T
```

To change it, open **Settings...**, click **Record**, and press the new key
combination. Modifier-only keys and unsupported keys are ignored.

Speech settings are saved automatically. The app stores the selected hot key,
speech rate, and speech voice in user defaults.

## Requirements

- macOS
- Xcode with the macOS SDK
- Swift Package Manager support through Xcode

PBSpeak is built with SwiftUI, AppKit, and AVFoundation. It uses the
[`HotKey`](https://github.com/soffes/HotKey) Swift package for global hot key
registration.

## Build

Open `PBSpeak.xcodeproj` in Xcode and run the `PBSpeak` scheme, or build from
the command line:

```sh
xcodebuild -project PBSpeak.xcodeproj -scheme PBSpeak -configuration Debug -destination 'platform=macOS' build
```

## Project Structure

- `PBSpeak/PBSpeakApp.swift` defines the menu bar app entry point.
- `PBSpeak/AppController.swift` coordinates settings, hot key handling, and
  speech.
- `PBSpeak/ClipboardSpeechService.swift` reads and speaks clipboard text.
- `PBSpeak/HotKeyService.swift` registers the global hot key.
- `PBSpeak/ContentView.swift` contains the settings UI.
