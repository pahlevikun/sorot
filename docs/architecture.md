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

The buddy sits 26 pt clear of the pointer tip, picked from the first of four
corners that stays on screen, and clamped as a last resort. Idle motion breathes
at 0.5 Hz. Fade in uses 90 ms ease out. A lean of one tenth of the aim angle
moves it 2.4 pt with a 4 degree tilt toward the active chip. While a tool runs,
the core pulses between 100 and 118 percent on a 620 ms ease in out and a ripple
grows from 20 to 33 pt while fading, with a second ripple half a cycle later.

The buddy is drawn in the pointer's own colours: white disc, dark ring, white
halo. Mint is reserved for the app icon and the selected chip, so the overlay
reads as one object instead of two competing ones.

## Wheel motion

Chips start stacked on the press point and travel to the orbit on a spring,
`response 0.30, damping 0.74`, scaling from 40 to 100 percent. `RingGeometry
.bloomed` holds the interpolation as a pure function so the opening is testable
without a display.

When a chip is chosen the wheel folds in instead of vanishing. The chosen chip
lifts 32 percent while the rest fade at 1.6 times the rate, and everything
contracts toward the press point over 220 ms. The overlay stays up for 260 ms so
the motion lands. `RingCommit` holds those curves as pure functions.

Stills of both motions are in `assets/preview-bloom.png`,
`assets/preview-pulse.png`, and `assets/preview-commit.png`.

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
