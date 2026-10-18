# Architecture

## Layers

`Core/` and `Tools/` hold pure logic with no AppKit, SwiftUI, or Vision imports. `Input/` and `UI/` are thin adapters. `Coordinator` is the only mutable hub for cross cutting state.

Dependency flow: `App` → `UI`, `Input`, `Services` → `Core`, `Tools`.

## Overlay panels

Every overlay uses one `NSPanel` per screen with `isOpaque = false`, clear background, `.screenSaver` level, `ignoresMouseEvents = true`, no shadow, and `collectionBehavior` of `canJoinAllSpaces`, `stationary`, and `fullScreenAuxiliary`. `canBecomeKey` and `canBecomeMain` are false.

## Coordinates

AppKit screen space uses y up. `RingGeometry` uses y down in the panel view. Conversion happens only in `ScreenCoordinates.viewPoint`.

## Cross fade animation

Animated chip and buddy states stay in the view tree at all times. Opacity cross fades replace `if` branches so SwiftUI does not pop views in and out.

## BuddyView

The buddy sits at offset (+35, +25) from the pointer and flips near edges. Idle motion uses a 1 second ease in out repeat. Fade in uses 90 ms ease out. Highlight uses `spring(response: 0.18, dampingFraction: 0.7)` with 1.08 scale and 8 degree lean toward the active chip.

## Accessibility write back matrix

Run on a Mac with Sorot built from Xcode. Fill every cell with `pass`, `fail`, or a short note. Do not guess.

| App | Read selection | Write selection | Notes |
|---|---|---|---|
| TextEdit | | | |
| Notes | | | |
| Safari, address field | | | |
| Safari, page text | | | |
| Chrome, input | | | |
| VS Code | | | |
| Terminal | | | |
| Slack | | | |
| Notion | | | |

When write fails, the app copies the result and shows the `toast.copied` string with hint `toast.copied.hint`.

## OCR fixture harness

Capture each fixture on a Mac at 2x into `SorotTests/Fixtures/`. Score every cell by hand. Leave cells empty until measured.

| Fixture | Source | Rows | Correct cells | Total cells | Note |
|---|---|---|---|---|---|
| fx01 | Numbers spreadsheet, clean | | | | |
| fx02 | Numbers spreadsheet, merged header | | | | |
| fx03 | Excel, coloured rows | | | | |
| fx04 | PDF report, ruled table | | | | |
| fx05 | PDF report, no rules | | | | |
| fx06 | Chat screenshot, dark theme | | | | |
| fx07 | Chat screenshot, light theme | | | | |
| fx08 | Web table, dense | | | | |
| fx09 | Receipt photo, low contrast | | | | |
| fx10 | Screenshot with a photo next to the table | | | | |

## Known limitations

- Unsigned distribution requires Gatekeeper override documented in README.
- Photo only tables and receipt images are not supported for accuracy claims.
- `md5` and `minifyjson` default off in settings.
- No network calls in 1.0.
