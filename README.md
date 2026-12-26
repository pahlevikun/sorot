<p align="center">
  <img src="assets/logo-animated.svg" alt="Sorot — Text tools at your cursor" width="100%" />
</p>

# <img src="assets/icon.svg" alt="" width="28" height="28" align="top" /> Sorot

<p align="center">
  <img src="assets/logo-animated.svg" alt="sorot — text tools at the Mac cursor" width="100%">
</p>

<h1 align="center">Sorot</h1>

<p align="center">
  A tool wheel at your cursor. Hold Option, pick, release.<br>
  Everything runs offline. No account. No network.
</p>

<p align="center">
  <a href="https://github.com/pahlevikun/sorot/actions/workflows/ci.yml"><img src="https://github.com/pahlevikun/sorot/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <img src="https://img.shields.io/badge/licence-MIT-blue.svg" alt="MIT">
  <img src="https://img.shields.io/badge/macOS-14%2B-lightgrey.svg" alt="macOS 14+">
  <img src="https://img.shields.io/badge/dependencies-none-brightgreen.svg" alt="No dependencies">
</p>

<p align="center">
  <img src="assets/preview-live.png" width="900" alt="The tool wheel at the cursor over a document being edited">
</p>

## Why

Launchers ask you to remember a command name, open a window, and type.

Sorot does not. Hold Option anywhere and a wheel appears at the cursor. It is
already filtered down to what makes sense for whatever sits under the pointer.
Release on the chip you want.

No new window. Nothing to type. Not one byte leaves your Mac.

## How to use

| Gesture | Result |
|---|---|
| Hold **Option** | The wheel appears, at most five tools for the context |
| Move onto a chip | The chip lights up and shows a preview of the result |
| Release **Option** on a chip | Apply it to the selection, or copy it |
| Tap **Option** under 120 ms | Nothing happens |
| **Option** then drag a region | A marquee, and the on screen table becomes TSV |
| **Command Z** while the toast shows | Restore the original text |

Recognised contexts: selected text, a dragged region, a terminal, and an empty
desktop. The wheel only shows tools that fit the context.

## Tools

All offline. All finish under a millisecond.

| ID | Title | Context | Result |
|---|---|---|---|
| `uppercase` | UPPERCASE | selection | edit in place |
| `lowercase` | lowercase | selection | edit in place |
| `titlecase` | Title Case | selection | edit in place |
| `slug` | Slug | selection | edit in place |
| `copyplain` | Copy plain | selection, desktop | clipboard |
| `trimlines` | Trim lines | selection, terminal | edit in place |
| `sortlines` | Sort lines | selection, terminal | edit in place |
| `uniquelines` | Dedupe lines | selection, terminal | edit in place |
| `base64` | Base64 | selection, desktop | clipboard |
| `sha256` | SHA256 | selection, desktop | clipboard |
| `md5` | MD5 | selection, desktop | clipboard |
| `prettyjson` | Pretty JSON | selection | edit in place |
| `minifyjson` | Minify JSON | selection | edit in place |
| `urlencode` | Encode URL | selection | edit in place |
| `urldecode` | Decode URL | selection | edit in place |
| `jwt` | Read JWT | selection | preview |
| `unit` | Convert unit | selection | edit in place |
| `timestamp` | Convert time | selection | edit in place |
| `tsv` | Copy TSV | region | clipboard |
| `csv` | Copy CSV | region | clipboard |

## Install

There is no binary release yet. Build it yourself. You need Xcode 15 or newer.

```bash
git clone https://github.com/pahlevikun/sorot.git
cd sorot/Sorot
xcodebuild -scheme Sorot -destination 'platform=macOS' -configuration Release build
open ~/Library/Developer/Xcode/DerivedData/Sorot-*/Build/Products/Release/Sorot.app
```

On first launch macOS asks for two permissions:

- **Accessibility**, to read the selected text, write the result back, and catch
  the Option key system wide.
- **Screen Recording**, used only when you drag a region for OCR.

The app lives in the menu bar. There is no Dock icon.

## Build and test

```bash
cd Sorot
xcodebuild test -scheme Sorot -destination 'platform=macOS' -only-testing:SorotTests
```

Every decision in `Core/` and `Tools/` avoids AppKit and SwiftUI, so it can be
tested without a display. On a host without Xcode there is a harness that runs
the same cases:

```bash
python3 scripts/verify-core.py
```

Build an unsigned DMG. macOS only:

```bash
./scripts/build-dmg.sh
```

It prints the SHA-256 to stdout. The artifact lands at `build/Sorot-1.0.0.dmg`.

Regenerate the vector assets from the sources in the repo:

```bash
python3 scripts/render_assets.py    # app icon, logo, social preview
python3 scripts/render_glyphs.py    # tool glyphs and the menu bar mark
python3 scripts/render_preview.py   # icon and buddy sheets
python3 scripts/render_motion.py    # motion filmstrips
python3 scripts/check_icons.py      # assert ring and core exist in every slot
```

## Architecture

```
Sorot/
  Core/       ring geometry, state machine, tool registry, table shape   pure
  Tools/      text, data, unit, and table transforms                     pure
  Input/      Option event tap, cursor tracker, accessibility bridge
  UI/         overlay panel, ring, chip, buddy, preview, toast
  Services/   screen capture, Vision OCR, clipboard, settings
  App/        Coordinator, the only holder of cross module state
```

One transparent panel per screen at `.screenSaver` level, click through,
following the cursor on a 60 fps poll. The reasoning behind each decision is in
[docs/architecture.md](docs/architecture.md).

## Privacy

No network calls in version 1.0. No account, no analytics, no crash reporting.
OCR runs on device through Apple's Vision framework. Files and text never leave
the Mac.

## Roadmap

- **v1.0** offline tools, as shipped.
- **v1.1** AI tools with your own key, opt in, off by default.

## Licence

MIT. See [LICENSE](LICENSE).
