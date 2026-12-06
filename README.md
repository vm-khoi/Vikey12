# Vikey12

Vietnamese typing for macOS 12 and later. Vikey12 switches between Vietnamese and English as you type, without making you press the language key every few words.

Made by [Tony Dinh](https://tonydinh.com) (Đinh Quang Trung, [@trungdq88](https://github.com/trungdq88)). Free and open source under GPL-3.0; based on [OpenKey](https://github.com/tuyenvm/OpenKey) by Tuyen Mai.

## Features

- **Telex** with modern or classic tone placement (hoà / hòa), spell checking, and keeping your keys as typed when a word isn't Vietnamese.
- **Automatic language switching** between Vietnamese and English, including mixed-language sentences.
- **Programming-aware:** code, identifiers and commands are left alone.
- **Undo:** press Delete right after an automatic fix to undo it.
- **Remembers the language** for each app and supported browser website, locally on your Mac.
- **Switch hotkey:** a key with modifiers, or modifiers alone (⌃⇧), with an optional beep.
- **Emoji picker** with Vietnamese and English search.
- **Works with Dvorak and other layouts:** Vikey12 steps aside automatically for other input languages.

## Build

Requires Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
xcodegen generate
xcodebuild -project Vikey12.xcodeproj -scheme Vikey12 -configuration Release build
```

Vikey12 needs Accessibility permission to read and rewrite keystrokes. On first launch it walks you through granting it. Changing from the previous app identity migrates saved preferences automatically; macOS permissions and Login Items may need to be granted or configured again.

Vikey12 does not include crash reporting, analytics, telemetry or typing-data uploads. Per-app and per-website language memory stays on your Mac.

## Engine tests

Typing rules are covered by rule-tagged cases, golden snapshots and Vietnamese syllable tests.

```sh
Tools/autoswitch/check.sh
```

See [DECISIONS.md](DECISIONS.md) for the typing rules and why they exist. Release preparation is documented in [RELEASING.md](RELEASING.md).

## Contributing

Bug reports and macOS contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License and credits

Vikey12 is based on [OpenKey](https://github.com/tuyenvm/OpenKey) by Tuyen Mai and is distributed under the GNU General Public License v3.0. See [LICENSE](LICENSE) and [ACKNOWLEDGEMENTS.md](ACKNOWLEDGEMENTS.md).
