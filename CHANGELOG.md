# Changelog

All notable changes to this project are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the version numbers follow [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-10-19

### Added

- macOS menu bar app with a radial tool wheel on the Option key
- 18 offline tools, plus region capture to TSV and CSV
- On device table OCR through Vision, with no upload
- Accessibility selection bridge: read text, write it back, fall back to the
  clipboard when an app refuses
- Result preview before applying, with a three second undo window
- Motion: the wheel opens from the press point, the buddy pulses while a tool
  runs, the wheel folds in when a chip is chosen
- Settings for the hotkey, the tool list, and launch at login
- Indonesian and English localisation

### Known limitations

- No binary release yet, build from source
- Some apps only support the clipboard path for writes
- Low contrast photo tables are not supported
