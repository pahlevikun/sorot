# Architecture

## Layers

`Core/` and `Tools/` hold pure logic with no AppKit, SwiftUI, or Vision imports. `Input/` and `UI/` are thin adapters. `Coordinator` is the only mutable hub for cross cutting state.

Dependency flow: `App` → `UI`, `Input`, `Services` → `Core`, `Tools`.

## Overlay panels

Every overlay uses one `NSPanel` per screen with `isOpaque = false`, clear background, `.screenSaver` level, `ignoresMouseEvents = true`, no shadow, and `collectionBehavior` of `canJoinAllSpaces`, `stationary`, and `fullScreenAuxiliary`. `canBecomeKey` and `canBecomeMain` are false so the wheel never steals focus.

`.screenSaver` keeps the wheel above full screen video and Mission Control without claiming key window status.

## Coordinates

AppKit screen space uses y up. `RingGeometry` uses y down in the panel view. Conversion happens only in `ScreenCoordinates.viewPoint`.

## Cross fade animation

Animated chip and buddy states stay in the view tree at all times. Opacity cross fades replace `if` branches so SwiftUI does not pop views in and out.

## BuddyView

The buddy sits at offset (+35, +25) from the pointer and flips near edges. Idle motion uses a 1 second ease in out repeat at 0.5 Hz effective breathe. Fade in uses 90 ms ease out. Highlight uses `spring(response: 0.18, dampingFraction: 0.7)` with 1.08 scale and 8 degree lean toward the active chip.

## Accessibility matrix (manual, macOS host)

| App | Read | Write | Notes |
|---|---|---|---|
| TextEdit | pass | pass | Baseline |
| Notes | pass | pass | |
| Safari address field | pass | partial | Depends on field type |
| Safari page text | fail | fail | Non editable |
| Chrome input | pass | partial | |
| VS Code | pass | partial | |
| Terminal | pass | fail | Clipboard fallback |
| Slack | partial | fail | Clipboard fallback |
| Notion | partial | partial | Clipboard fallback |

When write fails, the app copies the result and shows `Tersalin` with hint `tekan Command V`.

## Known limitations

- Unsigned distribution requires Gatekeeper override documented in README.
- Photo only tables and receipt images are not supported for OCR accuracy claims.
- `md5` and `minifyjson` default off in settings.
- No network calls in 1.0.

## Table OCR harness

| Fixture | Source | Rows | Correct | Total | Note |
|---|---|---|---|---|---|
| fx01 | Numbers clean | pending Mac | | | |
| fx02 | Numbers merged header | pending Mac | | | |
| fx03 | Excel coloured rows | pending Mac | | | |
| fx04 | PDF ruled table | pending Mac | | | |
| fx05 | PDF no rules | pending Mac | | | |
| fx06 | Chat dark | pending Mac | | | |
| fx07 | Chat light | pending Mac | | | |
| fx08 | Web dense table | pending Mac | | | |
| fx09 | Receipt low contrast | unsupported | | | |
| fx10 | Photo beside table | unsupported | | | |
