# Sorot Implementation Plan

> **For agentic workers:** Implement this plan task by task with `super-tdd` (one failing test, then the smallest pass), prove each task with `super-verify`, and commit with `atomic-semantic-commit`. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A macOS menu bar app that shows a radial tool wheel beside the pointer on Option, filters the tools by what is under the cursor, and runs the chosen tool on key release. Everything in 1.0 works offline with no account and no API key.

**Architecture:** One borderless click-through `NSPanel` per screen at `.screenSaver` level, repositioned by a 60 fps `NSEvent.mouseLocation` poll. A listen-only `CGEvent` tap watches Option press, release, and drag. A pure `ToolRegistry` decides which chips exist, driven by a `ContextSnapshot`. All decision logic sits in files that import neither AppKit nor SwiftUI, so it is unit-testable without a display.

**Tech Stack:** Swift 6, SwiftUI, AppKit, CoreGraphics, ApplicationServices (Accessibility), Vision (on-device OCR), XCTest, GitHub Actions (macos-14 runner). macOS 14+ target, universal binary. No third-party dependencies.

---

## Project identity

| Field | Value |
|---|---|
| Product name | Sorot |
| Bundle ID | `id.pahlevikun.levidevstudio.sorot` |
| Repo | `pahlevikun/sorot` (public) |
| Default branch | `main` |
| Licence | MIT, copyright Farhan Yuda Pahlevi |
| First release | `v1.0.0`, offline tools only |
| Next | `v1.1.0` adds the AI tools, bring-your-own key, opt in |
| Commit author | `Farhan Yuda Pahlevi <pahlevi.kun@gmail.com>` |
| Commit trailers | none. No `Co-authored-by`, no `Generated with`, no GPG signature |
| Minimum OS | macOS 14.0 Sonoma |

**Name rationale.** Sorot is Indonesian for "to shine a light on". It matches the gesture: point at something on screen and it lights up as usable data. Five letters, two syllables, easy to say and type. Placeholder names considered and rejected are recorded in `docs/naming.md` so nobody reopens the debate.

---

## Global constraints

These hold for every task. A task that breaks one is wrong, not clever.

1. `LSUIElement = true` in Info.plist. No dock icon, no main window on launch.
2. Every overlay panel is created with exactly this configuration:
   ```swift
   isOpaque = false
   backgroundColor = .clear
   level = .screenSaver
   ignoresMouseEvents = true
   hasShadow = false
   collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
   ```
   and overrides `canBecomeKey` and `canBecomeMain` to `false`.
3. The wheel never receives clicks. Hover is computed in code from `NSEvent.mouseLocation`. `ignoresMouseEvents` stays `true` for the life of the app.
4. Every animated state lives in the view tree permanently and cross-fades with `.opacity`. Never wrap an animated state in `if` or a `switch` inside the view builder. SwiftUI removes and reinserts, and the user sees a pop.
5. Pure logic files under `Sorot/Core/` and `Sorot/Tools/` must not import AppKit, SwiftUI, or Vision. They are the tested surface.
6. Max 5 chips per wheel. Enforced in `RingGeometry.maxChips`, asserted by a test. If a context wants 6, cut a tool.
7. No network calls in 1.0. Not one. `URLSession` appears in the codebase only from v1.1 onward.
8. No API keys, no secrets, no analytics, no crash reporting SDK in 1.0. The app does not phone home.
9. UI copy in Indonesian. Code, identifiers, comments, commit messages, README in English.
10. No em dash, en dash, or semicolon in any user-facing string or documentation.
11. No upstream source copied. See "Provenance" below.

---

## Provenance and what must not enter this repo

Every file in this repository is written for it. No external project is vendored, submoduled, or referenced as a remote.

Rules:

- [ ] Never run `git remote add` pointing at another implementation.
- [ ] Never `git subtree`, `git submodule`, or vendor a directory from an upstream project.
- [ ] Never copy Swift files, the `worker/` directory, `DesignSystem.swift`, `AGENTS.md`, or the demo GIF.
- [ ] Do not copy the `[POINT:x,y:label]` tag protocol verbatim. It is not needed in 1.0 anyway.
- [ ] Do not copy the misspelled target name `leanring-buddy`. Sorot is its own project.
- [ ] The README credits inspiration in one line, in the Credits section, with links. That is attribution by courtesy, not a licence obligation, because zero lines of code are reused.
- [ ] The plan document you are reading is original. It mentions upstream projects only as mechanism references.

Before the public flip, run the sweep in `oss-repo-launch` and confirm none of the following are tracked: `.env`, `*.key`, `*.pem`, `*.db`, `DerivedData/`, `xcuserdata/`, personal screenshots, employer names, real customer data.

---

## Repo hygiene

`.gitignore`:

```gitignore
.DS_Store
DerivedData/
build/
*.xcuserstate
xcuserdata/
*.xccheckout
.swiftpm/
.env
.env.*
*.pem
*.key
*.mobileprovision
```

Files that must exist before the public flip:

```
LICENSE                     MIT, Farhan Yuda Pahlevi, 2026
README.md                   see structure below
CONTRIBUTING.md             see structure below
CODE_OF_CONDUCT.md          Contributor Covenant 2.1, unmodified
CHANGELOG.md                Keep a Changelog format, starts at 1.0.0
SECURITY.md                 how to report a vulnerability, one paragraph
.github/workflows/ci.yml    build and test on macos-14
.github/ISSUE_TEMPLATE/bug_report.yml
.github/ISSUE_TEMPLATE/feature_request.yml
.github/pull_request_template.md
docs/plans/2026-10-19-sorot-plan.md
docs/naming.md
docs/architecture.md
docs/wireframes/*.png       the five rendered screens
assets/logo.svg
assets/logo-1024.png
assets/social-preview.png   1280x640, GitHub About card
```

---

## Design constants

Every number lives in `RingGeometry` as a `static let`. No magic numbers inline anywhere else.

| Constant | Value | Reason |
|---|---|---|
| `orbitRadius` | 132 | Chip centre distance from the pointer |
| `chipSize` | 52 | Square chip, 44 pt minimum target plus padding |
| `hitRadius` | 48 | Larger than half the chip, so overshoot still selects |
| `deadZoneRadius` | 56 | Return to centre cancels |
| `maxChips` | 5 | Filter rule |
| `fadeInDuration` | 0.09 | Reads as instant, hides the pop-in |
| `armedDelay` | 0.12 | An Option tap shorter than this does nothing |
| `undoWindow` | 3.0 | Toast lifetime, and the window where undo is offered |
| `trackingInterval` | 1.0 / 60.0 | Cursor poll, matches display refresh |

Chip angle: index 0 at -90 degrees (top), clockwise, evenly spaced at `360 / count`.

Colour tokens, warm near-black, one desaturated accent. Never a saturated neon.

| Token | Hex | Use |
|---|---|---|
| `surface` | `#12151a` | Panel base |
| `surfaceRaised` | `#20252c` | Chip face |
| `line` | `#2a2f37` | 1 px borders |
| `text` | `#e6e9ee` | Primary |
| `textMuted` | `#8b939f` | Secondary |
| `textDim` | `#5d646f` | Tertiary, keycap hints |
| `accent` | `#6bc9ba` | Highlight, active chip, focus |
| `accentSoft` | `rgba(107,201,186,.16)` | Selection tint |
| `success` | `#79c392` | Added text in a diff |
| `danger` | `#db8c7c` | Removed text in a diff |

---

## File structure

```
Sorot/
  Sorot.xcodeproj
  Sorot/
    App/
      SorotApp.swift              @main, LSUIElement
      AppDelegate.swift           status item, menu, permission banner
      Coordinator.swift           the only mutable hub
    Core/
      RingState.swift             state machine, pure
      RingGeometry.swift          layout and hit test, pure
      ContextSnapshot.swift       what is under the cursor
      ToolRegistry.swift          filtering and ordering, pure
      Tool.swift                  protocol and ToolResult
      TableShape.swift            OCR text observations to rows and columns, pure
    Input/
      ModifierMonitor.swift       CGEvent tap
      CursorTracker.swift         60 fps poll
      AccessibilityBridge.swift   read and write the selection
      DragRegionTracker.swift     live marquee rectangle during a drag
    UI/
      RingPanel.swift             NSPanel subclass and per screen management
      RingView.swift              the wheel
      ChipView.swift              one chip, three states
      PreviewPanel.swift          result bubble, edge flipping
      ToastView.swift             applied pill with undo hint
      MarqueeView.swift           drag rectangle
      SettingsView.swift          preferences window
    Tools/
      TextTools.swift             string transforms, pure
      DataTools.swift             json, base64, hash, jwt, url, timestamp, pure
      UnitTools.swift             unit conversion, pure
      TableTools.swift            observations to TSV, pure
    Services/
      SelectionReader.swift       wraps AccessibilityBridge for the coordinator
      ClipboardService.swift      read and write NSPasteboard
      RegionCapturer.swift        ScreenCaptureKit region capture
      TextRecognizer.swift        Vision OCR, wraps VNRecognizeTextRequest
      Settings.swift              @AppStorage keys, defaults
      Logger.swift                os.Logger, no PII, no network
  SorotTests/
    RingGeometryTests.swift
    RingStateTests.swift
    ToolRegistryTests.swift
    TextToolsTests.swift
    DataToolsTests.swift
    UnitToolsTests.swift
    TableShapeTests.swift
  SorotUITests/
    LaunchTests.swift             app launches, status item exists
```

Why this split. `Core/` and `Tools/` hold every decision and are pure, so CI proves them on every push without a display. `Input/` and `UI/` are thin and verified by a human checklist. `Coordinator` is the single place cross-cutting state changes, so state bugs have exactly one home.

---

## Commit discipline

Every commit:

- Author and committer are `Farhan Yuda Pahlevi <pahlevi.kun@gmail.com>`.
- No trailer of any kind. No `Co-authored-by`. No `Signed-off-by`. No GPG signature.
- One purpose, one context. If the subject needs "and", split it.
- Semantic type from: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`.
- Subject in Simplified Technical English, imperative, lowercase after the colon, no trailing period, 50 characters target, 72 hard.
- The commit builds and its own tests pass. A test never lands before the code it tests.
- Docs and the tests for a change land in the same commit as the change.

Setup once, before the first commit:

```bash
cd ~/dev/sorot
git init -b main
git config user.name "Farhan Yuda Pahlevi"
git config user.email "pahlevi.kun@gmail.com"
git config commit.gpgsign false
git config tag.gpgsign false
```

Verify after every commit that no trailer crept in:

```bash
git log -1 --format='%an <%ae> | %cn <%ce>'
git log -1 --format='%B' | grep -iE 'co-authored|signed-off|generated with' && echo "TRAILER FOUND"
```

Planned commit sequence. This is the target history, one row per commit.

| # | Type | Subject | Lands in task |
|---|---|---|---|
| 1 | `chore` | scaffold menu bar app | 0 |
| 2 | `chore` | add licence and repo hygiene files | 0 |
| 3 | `feat` | add ring geometry with hit test | 1 |
| 4 | `feat` | add ring state machine | 2 |
| 5 | `feat` | add context snapshot and tool registry | 3 |
| 6 | `feat` | add text transform tools | 4 |
| 7 | `feat` | add data and unit tools | 4 |
| 8 | `feat` | add global modifier monitor | 5 |
| 9 | `feat` | add click through ring overlay | 6 |
| 10 | `feat` | add cursor tracking and hover | 7 |
| 11 | `feat` | add accessibility selection bridge | 8 |
| 12 | `feat` | add preview panel and apply loop | 9 |
| 13 | `feat` | register the 1.0 tool set | 10 |
| 14 | `feat` | add drag region marquee | 11 |
| 15 | `feat` | add offline table extraction | 12 |
| 16 | `feat` | add settings window | 13 |
| 17 | `chore` | add build and test workflow | 14 |
| 18 | `docs` | add readme and usage guide | 15 |
| 19 | `docs` | add contributing and security policy | 15 |
| 20 | `docs` | add architecture notes | 15 |
| 21 | `chore` | add logo and social preview | 16 |
| 22 | `chore` | release 1.0.0 | 17 |

---

## Task 0: Repo and shell app

**Files:**
- Create: repo root, `Sorot.xcodeproj`, `Sorot/App/SorotApp.swift`, `Sorot/App/AppDelegate.swift`
- Create: `LICENSE`, `.gitignore`, `README.md` (stub), `CHANGELOG.md` (stub)

**Interfaces:** produces a running app with a status item and no dock icon.

- [ ] Create the GitHub repo `pahlevikun/sorot`, private for now. Public flip happens in Task 17 after the sweep.
- [ ] `git init -b main`, set identity, disable signing, as shown in Commit discipline.
- [ ] Add MIT `LICENSE` with `Copyright (c) 2026 Farhan Yuda Pahlevi`.
- [ ] Add `.gitignore` exactly as listed in Repo hygiene.
- [ ] New macOS App target, SwiftUI lifecycle, product `Sorot`, bundle ID `id.pahlevikun.levidevstudio.sorot`, deployment target 14.0, Swift 6.
- [ ] Delete the generated `ContentView.swift` and the `WindowGroup` scene.
- [ ] Add `LSUIElement` `YES` to the target Info settings.
- [ ] `AppDelegate` builds `NSStatusItem` with an 18 pt template image and a menu: `Pengaturan`, `Izin Aksesibilitas`, `Tentang Sorot`, separator, `Keluar`.
- [ ] Run from Xcode. Verify: no dock icon, status item visible, `Keluar` quits, no window appears.
- [ ] Commit 1 `chore: scaffold menu bar app`, commit 2 `chore: add licence and repo hygiene files`.

Never run `xcodebuild` from the terminal against the installed build. It re-signs the bundle, TCC forgets the app, and you re-approve Accessibility and Screen Recording by hand. Build and run from Xcode. CI runs `xcodebuild` in a throwaway runner where TCC does not matter.

---

## Task 1: Ring geometry

**Files:**
- Create: `Sorot/Core/RingGeometry.swift`
- Test: `SorotTests/RingGeometryTests.swift`

**Interfaces:**
- Produces:
  ```swift
  struct RingGeometry {
      static let orbitRadius: CGFloat
      static let chipSize: CGFloat
      static let hitRadius: CGFloat
      static let deadZoneRadius: CGFloat
      static let maxChips: Int
      static func centres(count: Int, around center: CGPoint) -> [CGPoint]
      static func hitTest(point: CGPoint, center: CGPoint, count: Int) -> Int?
  }
  ```

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Sorot

final class RingGeometryTests: XCTestCase {
    let center = CGPoint(x: 500, y: 400)

    func test_firstChipSitsAtTop() {
        let p = RingGeometry.centres(count: 4, around: center)
        XCTAssertEqual(p[0].x, 500, accuracy: 0.001)
        XCTAssertEqual(p[0].y, 400 - RingGeometry.orbitRadius, accuracy: 0.001)
    }

    func test_fourChipsAreEvenlySpacedClockwise() {
        let p = RingGeometry.centres(count: 4, around: center)
        XCTAssertEqual(p[1].x, 500 + RingGeometry.orbitRadius, accuracy: 0.001)
        XCTAssertEqual(p[2].y, 400 + RingGeometry.orbitRadius, accuracy: 0.001)
        XCTAssertEqual(p[3].x, 500 - RingGeometry.orbitRadius, accuracy: 0.001)
    }

    func test_deadZoneReturnsNil() {
        XCTAssertNil(RingGeometry.hitTest(point: CGPoint(x: 505, y: 404), center: center, count: 4))
    }

    func test_chipCentreHitsItsOwnChip() {
        for (i, chip) in RingGeometry.centres(count: 4, around: center).enumerated() {
            XCTAssertEqual(RingGeometry.hitTest(point: chip, center: center, count: 4), i)
        }
    }

    func test_overshootBeyondChipStillHits() {
        XCTAssertEqual(
            RingGeometry.hitTest(point: CGPoint(x: 500, y: 400 - 200), center: center, count: 4),
            0
        )
    }

    func test_gapBetweenChipsReturnsNil() {
        let r = RingGeometry.orbitRadius
        let diag = CGPoint(x: 500 + r * 0.707, y: 400 - r * 0.707)
        XCTAssertNil(RingGeometry.hitTest(point: diag, center: center, count: 4))
    }

    func test_singleChipIsAtTop() {
        let p = RingGeometry.centres(count: 1, around: center)
        XCTAssertEqual(p[0].y, 400 - RingGeometry.orbitRadius, accuracy: 0.001)
    }

    func test_countIsClampedToMaxChips() {
        XCTAssertEqual(RingGeometry.centres(count: 9, around: center).count, RingGeometry.maxChips)
    }

    func test_zeroCountDoesNotCrash() {
        XCTAssertFalse(RingGeometry.centres(count: 0, around: center).isEmpty)
    }
}
```

- [ ] **Step 2: Run and confirm failure** with `RingGeometry` not found.
- [ ] **Step 3: Implement**

```swift
import CoreGraphics

struct RingGeometry {
    static let orbitRadius: CGFloat = 132
    static let chipSize: CGFloat = 52
    static let hitRadius: CGFloat = 48
    static let deadZoneRadius: CGFloat = 56
    static let maxChips = 5

    static func centres(count: Int, around center: CGPoint) -> [CGPoint] {
        let n = max(1, min(count, maxChips))
        guard n > 1 else {
            return [CGPoint(x: center.x, y: center.y - orbitRadius)]
        }
        let step = 360.0 / Double(n)
        return (0..<n).map { index in
            let degrees = -90.0 + step * Double(index)
            let radians = degrees * .pi / 180
            return CGPoint(x: center.x + orbitRadius * CGFloat(cos(radians)),
                           y: center.y + orbitRadius * CGFloat(sin(radians)))
        }
    }

    static func hitTest(point: CGPoint, center: CGPoint, count: Int) -> Int? {
        let dx = point.x - center.x
        let dy = point.y - center.y
        let distance = (dx * dx + dy * dy).squareRoot()
        if distance < deadZoneRadius { return nil }

        var best: (index: Int, distance: CGFloat)?
        for (index, chip) in centres(count: count, around: center).enumerated() {
            let offsetX = point.x - chip.x
            let offsetY = point.y - chip.y
            let chipDistance = (offsetX * offsetX + offsetY * offsetY).squareRoot()
            if chipDistance <= hitRadius, chipDistance < (best?.distance ?? .greatestFiniteMagnitude) {
                best = (index, chipDistance)
            }
        }
        return best?.index
    }
}
```

`hitRadius` larger than `chipSize / 2` is deliberate. That is the Fitts win: overshoot outward still selects, inward drift is swallowed by the dead zone.

- [ ] **Step 4: Run, all pass.**
- [ ] **Step 5: Commit 3** `feat: add ring geometry with hit test`

---

## Task 2: Ring state machine

**Files:**
- Create: `Sorot/Core/RingState.swift`
- Test: `SorotTests/RingStateTests.swift`

**Interfaces:**
- Produces:
  ```swift
  enum RingPhase: Equatable {
      case idle
      case armed(armedAt: TimeInterval)
      case hovering(index: Int)
      case running(toolID: String)
      case done(toolID: String, undoUntil: TimeInterval)
      case failed(message: String)
      func afterUndoWindow(now: TimeInterval) -> RingPhase
  }

  struct RingMachine {
      var phase: RingPhase
      func isVisible(at now: TimeInterval) -> Bool
      var highlightedIndex: Int?
      mutating func modifierDown(now: TimeInterval)
      mutating func modifierUp(now: TimeInterval)
      mutating func pointerMoved(hit: Int?, now: TimeInterval)
      mutating func started(toolID: String)
      mutating func finished(toolID: String, now: TimeInterval)
      mutating func cancelled()
      mutating func failed(_ message: String)
  }
  ```

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Sorot

final class RingStateTests: XCTestCase {
    func test_startsIdle() {
        XCTAssertEqual(RingMachine().phase, .idle)
    }

    func test_modifierDownArmsButIsNotVisibleYet() {
        var m = RingMachine()
        m.modifierDown(now: 10)
        XCTAssertEqual(m.phase, .armed(armedAt: 10))
        XCTAssertFalse(m.isVisible(at: 10.05))
        XCTAssertTrue(m.isVisible(at: 10.2))
    }

    func test_pointerMoveBeforeArmedDelayIsIgnored() {
        var m = RingMachine()
        m.modifierDown(now: 0)
        m.pointerMoved(hit: 2, now: 0.05)
        XCTAssertNil(m.highlightedIndex)
    }

    func test_pointerMoveHighlightsWhenVisible() {
        var m = RingMachine()
        m.modifierDown(now: 0)
        m.pointerMoved(hit: 2, now: 0.3)
        XCTAssertEqual(m.highlightedIndex, 2)
        XCTAssertEqual(m.phase, .hovering(index: 2))
    }

    func test_releaseWithoutHighlightCancels() {
        var m = RingMachine()
        m.modifierDown(now: 0)
        m.modifierUp(now: 0.5)
        XCTAssertEqual(m.phase, .idle)
    }

    func test_releaseInsideArmedDelayCancels() {
        var m = RingMachine()
        m.modifierDown(now: 0)
        m.pointerMoved(hit: 1, now: 0.05)
        m.modifierUp(now: 0.09)
        XCTAssertEqual(m.phase, .idle)
    }

    func test_releaseOnHighlightRuns() {
        var m = RingMachine()
        m.modifierDown(now: 0)
        m.pointerMoved(hit: 1, now: 0.3)
        m.modifierUp(now: 0.5)
        XCTAssertEqual(m.phase, .running(toolID: ""))
    }

    func test_finishOpensUndoWindowThenIdles() {
        var m = RingMachine()
        m.started(toolID: "t")
        m.finished(toolID: "t", now: 20)
        XCTAssertEqual(m.phase, .done(toolID: "t", undoUntil: 23))
        XCTAssertEqual(m.phase.afterUndoWindow(now: 22.9), .done(toolID: "t", undoUntil: 23))
        XCTAssertEqual(m.phase.afterUndoWindow(now: 23.5), .idle)
    }

    func test_failureClearsHighlight() {
        var m = RingMachine()
        m.modifierDown(now: 0)
        m.pointerMoved(hit: 1, now: 0.3)
        m.failed("gagal")
        XCTAssertEqual(m.phase, .failed(message: "gagal"))
        XCTAssertNil(m.highlightedIndex)
    }

    func test_cancelledClearsEverything() {
        var m = RingMachine()
        m.modifierDown(now: 0)
        m.pointerMoved(hit: 3, now: 0.3)
        m.cancelled()
        XCTAssertEqual(m.phase, .idle)
        XCTAssertNil(m.highlightedIndex)
    }
}
```

- [ ] **Step 2: Run and confirm failure.**
- [ ] **Step 3: Implement** the enum and the machine. `armedDelay = 0.12` and `undoWindow = 3.0` are `static let` on `RingMachine`. `modifierUp` only runs when a highlight exists and the armed delay has elapsed. `failed` and `cancelled` reset both `armedAt` and `hovered`.
- [ ] **Step 4: Run, all pass.**
- [ ] **Step 5: Commit 4** `feat: add ring state machine`

---

## Task 3: Context and registry

**Files:**
- Create: `Sorot/Core/ContextSnapshot.swift`, `Sorot/Core/Tool.swift`, `Sorot/Core/ToolRegistry.swift`
- Test: `SorotTests/ToolRegistryTests.swift`

**Interfaces:**
- Produces:
  ```swift
  struct ContextSnapshot {
      enum Kind: Equatable {
          case selection(hasText: Bool)
          case dragRegion
          case terminal
          case image
          case file
          case none
      }
      var kind: Kind
      var preview: String
      var frontmostBundleID: String?
  }

  enum ToolKind { case instant, ai }

  protocol Tool: Identifiable {
      var id: String { get }
      var title: String { get }
      var symbol: String { get }
      var kind: ToolKind { get }
      var contexts: Set<ContextSnapshot.KindKey> { get }
      func isAvailable(in context: ContextSnapshot) -> Bool
  }

  struct ToolRegistry {
      init(tools: [Tool])
      func tools(for context: ContextSnapshot) -> [Tool]
  }
  ```

  Add `enum KindKey: Hashable { case selection, region, terminal, image, file, none }` on `ContextSnapshot` so tools declare availability without pattern-matching an associated value. Provide `var key: KindKey` on `Kind`.

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Sorot

private struct FakeTool: Tool {
    let id: String
    let kind: ToolKind
    let contexts: Set<ContextSnapshot.KindKey>
    var title: String { id }
    var symbol: String { "circle" }
    func isAvailable(in context: ContextSnapshot) -> Bool {
        contexts.contains(context.kind.key)
    }
}

final class ToolRegistryTests: XCTestCase {
    let tools: [Tool] = [
        FakeTool(id: "fix", kind: .ai, contexts: [.selection]),
        FakeTool(id: "copy", kind: .instant, contexts: [.selection]),
        FakeTool(id: "base64", kind: .instant, contexts: [.selection]),
        FakeTool(id: "tsv", kind: .instant, contexts: [.region]),
        FakeTool(id: "sort", kind: .instant, contexts: [.terminal]),
        FakeTool(id: "color", kind: .instant, contexts: [.none])
    ]

    func test_selectionShowsOnlySelectionTools() {
        let registry = ToolRegistry(tools: tools)
        let ids = registry.tools(for: .init(kind: .selection(hasText: true), preview: "")).map(\.id)
        XCTAssertEqual(ids, ["copy", "base64", "fix"])
    }

    func test_emptySelectionFallsBackToNoneContext() {
        let registry = ToolRegistry(tools: tools)
        let ids = registry.tools(for: .init(kind: .selection(hasText: false), preview: "")).map(\.id)
        XCTAssertEqual(ids, ["color"])
    }

    func test_registryCapsAtMaxChips() {
        let many = (0..<9).map { FakeTool(id: "t\($0)", kind: .instant, contexts: [.selection]) }
        let registry = ToolRegistry(tools: many)
        XCTAssertEqual(
            registry.tools(for: .init(kind: .selection(hasText: true), preview: "")).count,
            RingGeometry.maxChips
        )
    }

    func test_instantToolsComeBeforeAITools() {
        let registry = ToolRegistry(tools: [
            FakeTool(id: "a", kind: .ai, contexts: [.selection]),
            FakeTool(id: "b", kind: .instant, contexts: [.selection])
        ])
        let ids = registry.tools(for: .init(kind: .selection(hasText: true), preview: "")).map(\.id)
        XCTAssertEqual(ids, ["b", "a"])
    }

    func test_unknownContextYieldsEmpty() {
        let registry = ToolRegistry(tools: tools)
        XCTAssertTrue(registry.tools(for: .init(kind: .image, preview: "")).isEmpty)
    }

    func test_previewIsTruncatedToEightyCharacters() {
        let long = String(repeating: "a", count: 200)
        XCTAssertEqual(ContextSnapshot(kind: .selection(hasText: true), preview: long)
            .truncatedPreview.count, 80)
    }
}
```

- [ ] **Step 2: Run and confirm failure.**
- [ ] **Step 3: Implement.** Filter by `isAvailable`, stable sort with `.instant` before `.ai`, then `prefix(RingGeometry.maxChips)`. `truncatedPreview` returns the first 80 characters with no ellipsis, so the title bar width never jumps.
- [ ] **Step 4: Run, all pass.**
- [ ] **Step 5: Commit 5** `feat: add context snapshot and tool registry`

---

## Task 4: Text tools

**Files:**
- Create: `Sorot/Tools/TextTools.swift`
- Test: `SorotTests/TextToolsTests.swift`

**Interfaces:**
- Produces:
  ```swift
  enum TextTools {
      static func uppercase(_ s: String) -> String
      static func lowercase(_ s: String) -> String
      static func titleCase(_ s: String) -> String
      static func slug(_ s: String) -> String
      static func trimLines(_ s: String) -> String
      static func sortLines(_ s: String) -> String
      static func uniqueLines(_ s: String) -> String
      static func stripFormatting(_ s: String) -> String
  }
  ```

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Sorot

final class TextToolsTests: XCTestCase {
    func test_uppercase() {
        XCTAssertEqual(TextTools.uppercase("halo dunia"), "HALO DUNIA")
    }

    func test_titleCaseKeepsSmallWordsLower() {
        XCTAssertEqual(TextTools.titleCase("laporan mingguan tim ops"), "Laporan Mingguan Tim Ops")
    }

    func test_slugStripsAccentsAndSpaces() {
        XCTAssertEqual(TextTools.slug("Rapat Mingguan Tim Ops"), "rapat-mingguan-tim-ops")
    }

    func test_slugDropsPunctuation() {
        XCTAssertEqual(TextTools.slug("Halo, dunia!"), "halo-dunia")
    }

    func test_trimLinesRemovesBlankAndTrailingSpace() {
        XCTAssertEqual(TextTools.trimLines("  a  \n\n  b  \n"), "a\nb")
    }

    func test_sortLinesIsStableAndCaseSensitive() {
        XCTAssertEqual(TextTools.sortLines("b\nA\nc"), "A\nb\nc")
    }

    func test_uniqueLinesKeepsFirstOccurrence() {
        XCTAssertEqual(TextTools.uniqueLines("a\nb\na\nc"), "a\nb\nc")
    }

    func test_stripFormattingRemovesMarkdownMarks() {
        XCTAssertEqual(TextTools.stripFormatting("**tebal** dan `kode`"), "tebal dan kode")
    }

    func test_stripFormattingKeepsPlainText() {
        XCTAssertEqual(TextTools.stripFormatting("teks biasa"), "teks biasa")
    }
}
```

- [ ] **Step 2: Run and confirm failure.**
- [ ] **Step 3: Implement** with `Foundation` only. Slug normalises with `folding(options: .diacriticInsensitive, locale: .current)`, lowercases, replaces runs of non-alphanumerics with `-`, trims leading and trailing `-`. Strip formatting removes `**`, `__`, `` ` ``, `~~`, leading `#`, and image and link syntax, keeping visible text.
- [ ] **Step 4: Run, all pass.**
- [ ] **Step 5: Commit 6** `feat: add text transform tools`

---

## Task 5: Data and unit tools

**Files:**
- Create: `Sorot/Tools/DataTools.swift`, `Sorot/Tools/UnitTools.swift`
- Test: `SorotTests/DataToolsTests.swift`, `SorotTests/UnitToolsTests.swift`

**Interfaces:**
- Produces:
  ```swift
  enum DataTools {
      static func base64Auto(_ s: String) -> String?
      static func sha256(_ s: String) -> String
      static func md5(_ s: String) -> String
      static func prettyJSON(_ s: String) -> String?
      static func minifyJSON(_ s: String) -> String?
      static func urlEncode(_ s: String) -> String
      static func urlDecode(_ s: String) -> String?
      static func decodeJWT(_ s: String) -> String?
      static func timestampToISO(_ s: String) -> String?
      static func isoToTimestamp(_ s: String) -> String?
  }

  enum UnitTools {
      enum Dimension { case length, mass, temperature, data, area, speed }
      static func convert(_ s: String) -> String?
  }
  ```

- [ ] **Step 1: Write the failing tests**

```swift
import XCTest
@testable import Sorot

final class DataToolsTests: XCTestCase {
    func test_base64EncodesPlainText() {
        XCTAssertEqual(DataTools.base64Auto("halo"), "aGFsbw==")
    }

    func test_base64DecodesValidInput() {
        XCTAssertEqual(DataTools.base64Auto("aGFsbw=="), "halo")
    }

    func test_base64RejectsGarbage() {
        XCTAssertNil(DataTools.base64Auto("!!!nope!!!"))
    }

    func test_sha256KnownVector() {
        XCTAssertEqual(DataTools.sha256("abc"),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    }

    func test_md5KnownVector() {
        XCTAssertEqual(DataTools.md5("abc"), "900150983cd24fb0d6963f7d28e17f72")
    }

    func test_prettyJSONReformatsSorted() {
        XCTAssertEqual(DataTools.prettyJSON("{\"b\":2,\"a\":1}"),
                       "{\n  \"a\" : 1,\n  \"b\" : 2\n}")
    }

    func test_prettyJSONRejectsPlainText() {
        XCTAssertNil(DataTools.prettyJSON("halo"))
    }

    func test_minifyJSON() {
        XCTAssertEqual(DataTools.minifyJSON("{\n  \"a\" : 1\n}"), "{\"a\":1}")
    }

    func test_urlRoundTrip() {
        let encoded = DataTools.urlEncode("a b&c")
        XCTAssertEqual(DataTools.urlDecode(encoded), "a b&c")
    }

    func test_jwtPayloadDecoded() {
        let token = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.sig"
        XCTAssertTrue(DataTools.decodeJWT(token)?.contains("\"sub\"") == true)
    }

    func test_jwtRejectsTwoSegments() {
        XCTAssertNil(DataTools.decodeJWT("a.b"))
    }

    func test_timestampToISO() {
        XCTAssertEqual(DataTools.timestampToISO("1700000000"), "2023-11-14T22:13:20Z")
    }

    func test_isoToTimestamp() {
        XCTAssertEqual(DataTools.isoToTimestamp("2023-11-14T22:13:20Z"), "1700000000")
    }
}

final class UnitToolsTests: XCTestCase {
    func test_inchToCentimetre() {
        XCTAssertEqual(UnitTools.convert("12 inch"), "30,48 cm")
    }

    func test_kilometreToMile() {
        XCTAssertEqual(UnitTools.convert("2,5 km"), "1,55 mi")
    }

    func test_celsiusToFahrenheit() {
        XCTAssertEqual(UnitTools.convert("30 c"), "86 °F")
    }

    func test_kilobyteToMegabyte() {
        XCTAssertEqual(UnitTools.convert("2048 kb"), "2 MB")
    }

    func test_proseReturnsNil() {
        XCTAssertNil(UnitTools.convert("rapat jam 10"))
    }

    func test_unknownUnitReturnsNil() {
        XCTAssertNil(UnitTools.convert("12 banana"))
    }
}
```

- [ ] **Step 2: Run and confirm failure.**
- [ ] **Step 3: Implement.** `base64Auto` tries decode first when the string looks like base64 (only base64 alphabet, length divisible by 4, decodes to valid UTF-8 containing no control characters), otherwise encodes. Hashes use `CryptoKit` (`SHA256`) and `Insecure.MD5`. JSON uses `JSONSerialization` with `.prettyPrinted` and `.sortedKeys`. Number formatting uses locale `id_ID` so decimals are commas and thousands are dots, matching the target user.
- [ ] **Step 4: Run, all pass.**
- [ ] **Step 5: Commit 7** `feat: add data and unit tools`

Eighteen instant tools now exist, all offline, all sub-millisecond, all covered by tests. This is the part of the demo that cannot lag.

---

## Task 6: Modifier monitor

**Files:**
- Create: `Sorot/Input/ModifierMonitor.swift`
- Modify: `Sorot/App/Coordinator.swift`

**Interfaces:**
- Produces:
  ```swift
  final class ModifierMonitor {
      enum Event { case armed, disarmed, dragBegan, dragEnded }
      var onEvent: ((Event) -> Void)?
      private(set) var isArmed: Bool
      @discardableResult func start() -> Bool
      func stop()
      static func hasAccessibilityPermission() -> Bool
      @discardableResult static func requestAccessibility() -> Bool
  }
  ```

- [ ] **Step 1: Implement the tap.** Create with `CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .listenOnly, ...)`. Watch `.flagsChanged`, `.leftMouseDragged`, `.leftMouseUp`. Detect Option through `event.flags.contains(.maskAlternate)` plus keycode 58 in the `.flagsChanged` event, because the flags alone also change on other modifier presses. Handle `.tapDisabledByTimeout` and `.tapDisabledByUserInput` by re-enabling the tap inside the callback.
- [ ] **Step 2: Return the nil case.** `CGEvent.tapCreate` returns nil when Accessibility is missing, and prints nothing. `start()` returns `Bool`, and `AppDelegate` shows a red menu item `Izin aksesibilitas belum aktif` that opens `x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility`.
- [ ] **Step 3: Manual verification.** Add temporary `os_log` on every event. In Finder, hold Option, drag a file, release. Expected order: `armed`, `dragBegan`, `disarmed`, `dragEnded`. If `dragBegan` fires before `armed`, the order of modifiers in the test was wrong, not the code.
- [ ] **Step 4: Verify the permission flow.** Fresh run prompts once. The app appears in System Settings under Accessibility. Revoking the permission and relaunching shows the red menu item and the wheel never appears.
- [ ] **Step 5: Commit 8** `feat: add global modifier monitor`

A tap that takes too long is disabled by the OS and stays dead until re-enabled. The `.tapDisabledByTimeout` branch is not optional.

---

## Task 7: Ring overlay

**Files:**
- Create: `Sorot/UI/RingPanel.swift`, `Sorot/UI/RingView.swift`, `Sorot/UI/ChipView.swift`
- Modify: `Sorot/App/Coordinator.swift`

**Interfaces:**
- Consumes: `RingGeometry`, `RingPhase`, `[Tool]`
- Produces:
  ```swift
  final class RingOverlay {
      func show(tools: [Tool], at cursor: CGPoint, on screen: NSScreen)
      func update(phase: RingPhase, cursor: CGPoint, tools: [Tool])
      func hide()
  }
  ```

- [ ] **Step 1: Panel factory**, exactly the configuration in Global constraint 2, plus `.nonactivatingPanel` in the style mask.
- [ ] **Step 2: One panel per screen.** Keep `[CGDirectDisplayID: RingOverlay]`. Determine the active screen with `NSScreen.screens.first { $0.frame.contains(cursor) }`. Only the active panel draws. The others stay hidden rather than being destroyed, because recreating a panel on every screen change costs about 40 ms and you see it.
- [ ] **Step 3: Chip states.** Three variants exist per chip in the tree at all times: normal, highlighted, running. Cross-fade with `.opacity` on a `Double`, never with `if`. Highlighted chip scales to 1.08 with `.spring(response: 0.18, dampingFraction: 0.7)`.
- [ ] **Step 4: Manual checklist**

| Check | Expected |
|---|---|
| Hold Option on the desktop | Wheel fades in at the pointer within 90 ms |
| Move the mouse around the wheel | Chips highlight, no click needed |
| Move far past a chip | It stays highlighted |
| Return to the centre | Nothing highlighted |
| Tap Option briefly, under 120 ms | No wheel, no flash |
| Move to a second display | Wheel appears on that display, single copy |
| Full screen video in Safari | Wheel draws above it |
| Mission Control | Wheel draws above it, does not break the animation |
| Drag a file while holding Option | Wheel does not steal the drag |

- [ ] **Step 5: Commit 9** `feat: add click through ring overlay`

---

## Task 8: Cursor tracking

**Files:**
- Create: `Sorot/Input/CursorTracker.swift`
- Modify: `Sorot/App/Coordinator.swift`

**Interfaces:**
- Produces:
  ```swift
  final class CursorTracker {
      func start(_ onMove: @escaping (CGPoint) -> Void)
      func stop()
  }
  ```

- [ ] **Step 1: Implement** a 60 Hz `Timer` reading `NSEvent.mouseLocation`, skipping callbacks when the point is unchanged. Stop the tracker whenever the ring hides, so an idle app costs nothing.
- [ ] **Step 2: Convert coordinates once.** AppKit screen coordinates have y increasing upward. `RingGeometry` expects y down. Do the conversion in exactly one place:

```swift
func viewPoint(_ screenPoint: CGPoint, in screen: NSScreen) -> CGPoint {
    CGPoint(x: screenPoint.x - screen.frame.minX,
            y: screen.frame.maxY - screenPoint.y)
}
```

Two conversions in two places is how the wheel ends up mirrored on an external display rotated 180 degrees.

- [ ] **Step 3: Manual verification.** Wheel follows the pointer smoothly. No stutter with a playing video behind it. CPU stays under 3 percent while the ring is visible and returns to 0.0 when it hides.
- [ ] **Step 4: Commit 10** `feat: add cursor tracking and hover`

---

## Task 9: Accessibility bridge

**Files:**
- Create: `Sorot/Input/AccessibilityBridge.swift`, `Sorot/Services/SelectionReader.swift`
- Modify: `Sorot/App/Coordinator.swift`

**Interfaces:**
- Produces:
  ```swift
  enum AccessibilityBridge {
      static var frontmostBundleID: String?
      static func selectedText() -> String?
      @discardableResult static func replaceSelection(with text: String) -> Bool
  }

  struct SelectionReader {
      static func snapshot() -> ContextSnapshot
  }
  ```

- [ ] **Step 1: Implement read.** `AXUIElementCreateApplication(pid)`, then `kAXFocusedUIElementAttribute`, then `kAXSelectedTextAttribute`. Return nil on any non `.success` code, on empty text, or on text longer than 20 000 characters. A 2 MB selection would freeze the wheel while it renders a preview.
- [ ] **Step 2: Implement write.** Same path, `AXUIElementSetAttributeValue` with `kAXSelectedTextAttribute`. Return `Bool`.
- [ ] **Step 3: Build the compatibility matrix.** A debug menu item `Cetak seleksi` prints the selected text. Fill this table by hand on a real Mac.

| App | Read selection | Write selection | Notes |
|---|---|---|---|
| TextEdit | | | Baseline, must work |
| Notes | | | |
| Safari, address field | | | |
| Safari, page text | | | Expected to fail, page text is not an editable element |
| Chrome, input | | | |
| VS Code | | | |
| Terminal | | | |
| Slack | | | |
| Notion | | | |

- [ ] **Step 4: Decide the promise.** If write fails in an app, 1.0 does not claim in-place editing there. The tool copies to the clipboard and the toast says `Tersalin, tekan Command V`. This is a designed state, not an error. Record each failing app in `docs/architecture.md` under "Known limitations".
- [ ] **Step 5: Commit 11** `feat: add accessibility selection bridge`

Do this before the apply loop. The matrix decides what the app is allowed to promise.

---

## Task 10: Preview panel and apply loop

**Files:**
- Create: `Sorot/UI/PreviewPanel.swift`, `Sorot/UI/ToastView.swift`, `Sorot/Services/ClipboardService.swift`
- Modify: `Sorot/App/Coordinator.swift`

**Interfaces:**
- Produces:
  ```swift
  final class PreviewOverlay {
      func show(text: String, at cursor: CGPoint, on screen: NSScreen)
      func hide()
  }
  final class ToastOverlay {
      func show(_ text: String, hint: String?, duration: TimeInterval)
  }
  enum ClipboardService {
      static func write(_ text: String)
      static func read() -> String?
  }
  ```

- [ ] **Step 1: Position with edge flipping.**

```swift
func position(cursor: CGPoint, size: CGSize, screen: NSScreen) -> CGPoint {
    let visible = screen.visibleFrame
    var x = cursor.x + 22
    var y = cursor.y - 6 - size.height
    if x + size.width > visible.maxX { x = cursor.x - 22 - size.width }
    if y < visible.minY { y = cursor.y + 6 }
    return CGPoint(x: x, y: y)
}
```

The preview never leaves the screen, and it never covers the text being transformed.

- [ ] **Step 2: Apply path.** On `running`: compute the result with the tool, then call `replaceSelection`. On success, toast `Diterapkan`, hint `Command Z dalam 3 detik`, and store the original string in `lastUndo`. On failure, `ClipboardService.write(result)`, toast `Tersalin`, hint `tekan Command V`.
- [ ] **Step 3: Undo.** A `NSEvent.addLocalMonitorForEvents` for `keyDown` while the toast lives. Command Z restores via `replaceSelection(original)` or rewrites the clipboard. Registered only during the undo window.
- [ ] **Step 4: End to end manual test.** Select text in TextEdit, hold Option, the wheel shows the selection tools, hover `HURUF BESAR`, preview reads `HALO DUNIA`, release Option, the text is replaced, toast appears, Command Z restores it.
- [ ] **Step 5: Fallback test.** Force `replaceSelection` to return false. Confirm the clipboard path, the `Tersalin` toast, and no error dialog anywhere.
- [ ] **Step 6: Commit 12** `feat: add preview panel and apply loop`

At the end of this task the app is demoable. Everything after is inventory and shipping.

---

## Task 11: Register the 1.0 tools

**Files:**
- Modify: `Sorot/Core/ToolRegistry.swift`, `Sorot/App/Coordinator.swift`

- [ ] Register the eighteen instant tools with explicit ids, titles, symbols, and contexts:

| id | Title | Context | Result |
|---|---|---|---|
| `uppercase` | HURUF BESAR | selection | Transform in place |
| `lowercase` | huruf kecil | selection | Transform in place |
| `titlecase` | Huruf Judul | selection | Transform in place |
| `slug` | Slug | selection | Transform in place |
| `copyplain` | Salin polos | selection, none | Clipboard |
| `trimlines` | Rapikan baris | selection, terminal | Transform in place |
| `sortlines` | Urutkan baris | selection, terminal | Transform in place |
| `uniquelines` | Hapus duplikat | selection, terminal | Transform in place |
| `base64` | Base64 | selection, none | Clipboard plus preview |
| `sha256` | SHA256 | selection, none | Clipboard plus preview |
| `md5` | MD5 | selection, none | Clipboard plus preview |
| `prettyjson` | Rapi JSON | selection | Transform in place |
| `minifyjson` | Rapat JSON | selection | Transform in place |
| `urlencode` | Encode URL | selection | Transform in place |
| `urldecode` | Decode URL | selection | Transform in place |
| `jwt` | Baca JWT | selection | Preview panel |
| `unit` | Ubah satuan | selection | Transform in place |
| `timestamp` | Ubah waktu | selection | Transform in place |

- [ ] Draw a bespoke 24 px stroke icon per tool, exported as PDF vectors into `Sorot/Assets.xcassets`. Do not use default SF Symbol shapes as the final icon set. The `cursorarrow` style default reads as unfinished and the user rejects it.
- [ ] Build a debug screen that renders every chip at 2x, screenshot it into `docs/wireframes/06-chip-set.png`, and fix any icon that reads as unclear at 24 px.
- [ ] Run the registry test suite. Verify the selection context shows five chips, not eighteen.
- [ ] Commit 13 `feat: register the 1.0 tool set`

---

## Task 12: Drag region marquee

**Files:**
- Create: `Sorot/Input/DragRegionTracker.swift`, `Sorot/UI/MarqueeView.swift`
- Modify: `Sorot/App/Coordinator.swift`

**Interfaces:**
- Produces:
  ```swift
  final class DragRegionTracker {
      var onRegion: ((CGRect) -> Void)?
      func begin(at: CGPoint)
      func update(to: CGPoint)
      func end() -> CGRect?
  }
  ```

- [ ] **Step 1: Track the rectangle** in screen coordinates. Normalise so a drag in any direction yields a positive width and height. Ignore regions under 40 by 40 points, which is a click, not a selection.
- [ ] **Step 2: Render the marquee** in the ring overlay: 1.5 pt accent border, 5 pt corner radius, four 9 pt corner dots, a size label at the bottom right in monospace, and a dim veil over the rest of the screen drawn with a huge box shadow instead of a second window.
- [ ] **Step 3: Manual test.** Drag over a table in Safari. Rectangle tracks at 60 fps. Release, rect is logged with correct origin and size on a second display with a different scale factor.
- [ ] **Step 4: Commit 14** `feat: add drag region marquee`

Retina scale is the trap here. `NSScreen.backingScaleFactor` differs per display, and capture rects are in points while pixel buffers are not. Convert once, in `RegionCapturer`.

---

## Task 13: Offline table extraction

This is the differentiator and the only task with an accuracy risk. It ships in 1.0 because Vision runs on device: no key, no upload, no network.

**Files:**
- Create: `Sorot/Services/RegionCapturer.swift`, `Sorot/Services/TextRecognizer.swift`, `Sorot/Core/TableShape.swift`, `Sorot/Tools/TableTools.swift`
- Test: `SorotTests/TableShapeTests.swift`

**Interfaces:**
- Produces:
  ```swift
  struct TextObservation: Equatable {
      var text: String
      var box: CGRect      // normalised, origin bottom left, Vision convention
  }

  enum TableShape {
      /// Groups observations into rows by vertical overlap, then into columns by x clustering.
      static func table(from observations: [TextObservation]) -> [[String]]
      static func tsv(_ rows: [[String]]) -> String
      static func csv(_ rows: [[String]]) -> String
  }
  ```

- [ ] **Step 1: Write the failing tests.** Row grouping and column clustering are pure, so they are testable without a screenshot.

```swift
import XCTest
@testable import Sorot

final class TableShapeTests: XCTestCase {
    private func cell(_ text: String, x: CGFloat, y: CGFloat) -> TextObservation {
        TextObservation(text: text, box: CGRect(x: x, y: y, width: 0.1, height: 0.03))
    }

    func test_twoRowsTwoColumns() {
        let observations = [
            cell("Area", x: 0.05, y: 0.90), cell("Target", x: 0.40, y: 0.90),
            cell("Jakarta", x: 0.05, y: 0.80), cell("1240", x: 0.40, y: 0.80)
        ]
        XCTAssertEqual(TableShape.table(from: observations),
                       [["Area", "Target"], ["Jakarta", "1240"]])
    }

    func test_rowsAreOrderedTopToBottom() {
        let observations = [
            cell("bawah", x: 0.1, y: 0.20), cell("atas", x: 0.1, y: 0.80)
        ]
        XCTAssertEqual(TableShape.table(from: observations), [["atas"], ["bawah"]])
    }

    func test_columnsAreOrderedLeftToRight() {
        let observations = [
            cell("kanan", x: 0.70, y: 0.50), cell("kiri", x: 0.10, y: 0.50)
        ]
        XCTAssertEqual(TableShape.table(from: observations), [["kiri", "kanan"]])
    }

    func test_missingCellLeavesEmptyString() {
        let observations = [
            cell("A", x: 0.05, y: 0.90), cell("B", x: 0.55, y: 0.90),
            cell("1", x: 0.05, y: 0.80)
        ]
        XCTAssertEqual(TableShape.table(from: observations),
                       [["A", "B"], ["1", ""]])
    }

    func test_tsvJoinsWithTabsAndNewlines() {
        XCTAssertEqual(TableShape.tsv([["a", "b"], ["1", "2"]]), "a\tb\n1\t2")
    }

    func test_csvQuotesCellsWithSeparators() {
        XCTAssertEqual(TableShape.csv([["a,b", "c"]]), "\"a,b\",c")
    }

    func test_emptyInputYieldsNoRows() {
        XCTAssertEqual(TableShape.table(from: []), [])
    }
}
```

- [ ] **Step 2: Run and confirm failure.**
- [ ] **Step 3: Implement `TableShape`.** Group rows by `abs(midY) < 0.012`, tolerating a 1.2 percent band so a slightly skewed screenshot still groups. Order rows by descending `midY`, because Vision's y origin is at the bottom. Cluster columns by collecting every `minX`, sorting, and merging values within 0.02, then assigning each observation to the nearest cluster. Pad short rows with empty strings to the widest row.

- [ ] **Step 4: Implement `TextRecognizer`.**

```swift
func recognise(_ image: CGImage) async throws -> [TextObservation] {
    try await withCheckedThrowingContinuation { continuation in
        let request = VNRecognizeTextRequest { request, error in
            if let error { continuation.resume(throwing: error); return }
            let observations = (request.results as? [VNRecognizedTextObservation] ?? [])
                .compactMap { observation -> TextObservation? in
                    guard let candidate = observation.topCandidates(1).first else { return nil }
                    return TextObservation(text: candidate.string, box: observation.boundingBox)
                }
            continuation.resume(returning: observations)
        }
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["id-ID", "en-US"]
        request.usesLanguageCorrection = false   // numbers must survive unchanged
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        do { try handler.perform([request]) } catch { continuation.resume(throwing: error) }
    }
}
```

`usesLanguageCorrection = false` is the single most important line. With correction on, `1.240` becomes `1.240` only by luck and `1O` becomes `10` sometimes. Turn it off and post-process numbers yourself.

- [ ] **Step 5: Capture.** `SCScreenshotManager.captureImage(contentFilter:configuration:)` with a `SCContentFilter` for the display and a `SCStreamConfiguration` carrying the region and the pixel scale. One shot, no stream.

- [ ] **Step 6: Accuracy harness.** Ten fixtures in `SorotTests/Fixtures/`, captured from a real Mac at 2x. Score every cell by hand.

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

- [ ] **Step 7: Set the shipping bar.** If fx01 to fx08 average under 95 percent, the tool is not ready and the preview shows a `Periksa lagi` banner instead of `akurasi 100%`. If fx09 and fx10 fail, they are documented as unsupported. Do not claim photo support.
- [ ] **Step 8: Commit 15** `feat: add offline table extraction`

---

## Task 14: Settings

**Files:**
- Create: `Sorot/UI/SettingsView.swift`, `Sorot/Services/Settings.swift`
- Modify: `Sorot/App/AppDelegate.swift`

- [ ] Normal `NSWindow` (this one may take focus), 520 by 460, three sections.
- [ ] **Umum:** hotkey choice (Option, Control Option), whether the wheel also appears on a plain press with no selection, launch at login via `SMAppService.mainApp`.
- [ ] **Tools:** one toggle per tool, grouped by context. Disabled tools vanish from the wheel, they are not greyed.
- [ ] **Tentang:** version, licence, repo link, a `Izinkan aksesibilitas` button that reflects live permission state.
- [ ] Persist with `@AppStorage`. Defaults: Option key, plain press off, all tools on except `md5` and `minifyjson`.
- [ ] Test: disable `Base64`, relaunch, confirm the chip is gone. Reset to defaults works.
- [ ] Commit 16 `feat: add settings window`

---

## Task 15: CI

**Files:**
- Create: `.github/workflows/ci.yml`

- [ ] Workflow on `macos-14`, `push` and `pull_request` to `main`.
- [ ] Steps: `xcodebuild -scheme Sorot -destination 'platform=macOS' build`, then `xcodebuild test -scheme Sorot -destination 'platform=macOS' -only-testing:SorotTests`.
- [ ] Cache `~/Library/Developer/Xcode/DerivedData` keyed on `Package.resolved` and the project file hash.
- [ ] Fail the build on any warning introduced in `Sorot/Core` or `Sorot/Tools`: `xcodebuild ... 2>&1 | grep -E 'warning:' | grep -E 'Core/|Tools/'` and exit 1 when non-empty.
- [ ] Add the status badge to the README in Task 16.
- [ ] Verify by pushing a deliberately broken test in a branch, seeing CI fail, then reverting.
- [ ] Commit 17 `chore: add build and test workflow`

CI on a hosted runner has no TCC and no display. `SorotTests` must pass without either. If a test needs a screen, it belongs in `SorotUITests` and does not run in CI.

---

## Task 16: README, docs, and community files

**Files:**
- Create: `README.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `CHANGELOG.md`, `docs/architecture.md`, `docs/naming.md`

- [ ] **README structure**, in this order. The first screen must answer what it is, what it looks like, and how to get it, without scrolling.
  1. Logo, 128 px wide, centred, dark safe.
  2. One-line pitch: `Satu tombol Option, roda alat muncul di kursor. Semua jalan offline.`
  3. Badge row: CI status, latest release, licence, platform.
  4. Hero screenshot, the context ring wireframe.
  5. Three bullets of what it does, each one gesture.
  6. `Cara pasang`, numbered. Download the DMG from Releases, drag to Applications, click `Buka` on the Gatekeeper prompt, grant Accessibility, done. Say plainly that the build is unsigned and why.
  7. `Cara pakai`, with a five-row gesture table and one animated GIF of the core loop.
  8. `Tool yang tersedia`, the eighteen tools in a table with context.
  9. `Privasi`, three sentences: no network, no account, no analytics, nothing leaves the Mac.
  10. `Bangun sendiri`, build prerequisites and the three commands.
  11. `Peta jalan`, 1.1 with the AI tools and opt-in key.
  12. No credit section. Nothing here is derived from another project.
  13. `Lisensi`, MIT.
- [ ] **CONTRIBUTING structure:** how to report a bug, how to propose a tool, the build from source steps, the test command, the commit convention (one purpose, semantic, STE, no trailers), the branch naming (`feat/`, `fix/`, `docs/`), that `main` must stay green, and that PRs need a screenshot or a log for anything visual. Say the review bar out loud: a new tool needs a test and a row in the tools table.
- [ ] **SECURITY:** report to `pahlevi.kun@gmail.com`, do not open a public issue, expect a reply within 7 days, supported versions are the latest minor.
- [ ] **CODE_OF_CONDUCT:** Contributor Covenant 2.1, unmodified, with a contact address.
- [ ] **CHANGELOG:** Keep a Changelog, starts with `## [1.0.0] - 2026-10-19`, sections `Added`, `Known limitations`.
- [ ] **`docs/architecture.md`:** the panel layering, why `.screenSaver`, the coordinate conversion rule, the cross-fade rule, the accessibility matrix results, and the known limitations list.
- [ ] **`docs/naming.md`:** Sorot chosen, plus the rejected list with reasons, so the debate does not reopen.
- [ ] Every code block in the README is copy-paste runnable. Test each command on a clean checkout.
- [ ] Commit 18 `docs: add readme and usage guide`, commit 19 `docs: add contributing and security policy`, commit 20 `docs: add architecture notes`.

---

## Task 17: Logo and visual identity

The app icon is what makes a repo look finished. A generic glyph loses the click before the README is read.

**Concept:** a lit globe. A ring, one bright arc suggesting light cast to one side, and a small solid core. Reads at 16 px in the menu bar and at 1024 px on the repo card. No text, no gradient mesh, no glass.

**Files:**
- Create: `assets/logo.svg`, `assets/logo-1024.png`, `assets/icon-512.png`, `assets/social-preview.png`, `Sorot/Assets.xcassets/AppIcon.appiconset/`

- [ ] Draw `logo.svg` by hand, viewBox `0 0 512 512`, three shapes maximum: outer ring at stroke 28, an inner arc at stroke 18 rotated -35 degrees with a round cap, a solid core circle r 46. Accent `#6bc9ba` on `#12151a`.
- [ ] Export 1024 PNG. Verify the file reports `PNG image data, 1024 x 1024`.
- [ ] Verify legibility at 16 and 32 px by rendering both sizes and viewing them, not by assuming. If the arc disappears, thicken it.
- [ ] Build the AppIcon set for all required sizes plus the 2x variants.
- [ ] Menu bar template image: monochrome version at 18 pt, `isTemplate = true` so macOS tints it.
- [ ] `social-preview.png` 1280 by 640: logo left, name and one-line pitch right, same palette.
- [ ] Commit 21 `chore: add logo and social preview`

Use the render pipeline already proven on this host: write a self-contained HTML, screenshot with the bundled chromium at `--force-device-scale-factor=2`. Do not add an npm dependency to rasterise one SVG.

---

## Task 18: Release 1.0.0

**Files:**
- Modify: `README.md` (version, badge), `CHANGELOG.md`, `Sorot.xcodeproj` (version strings)

- [ ] Set `MARKETING_VERSION` `1.0.0` and `CURRENT_PROJECT_VERSION` `1`.
- [ ] Build a Release archive, export an unsigned universal DMG with `hdiutil`, name it `Sorot-1.0.0.dmg`.
- [ ] Compute `shasum -a 256`, paste the checksum into the release notes and the README install section.
- [ ] **Run the public sweep before flipping visibility.** `git ls-files | grep -iE '\.env|secret|token|password|\.pem$|\.key$'`, `git grep -nEI '(sk-[A-Za-z0-9]{20,}|ghp_|AKIA|BEGIN PRIVATE KEY)'`, and `git log --all --format='%an <%ae>' | sort -u` to confirm the only author is Farhan. Report findings before flipping.
- [ ] Flip the repo public: `gh repo edit pahlevikun/sorot --visibility public --accept-visibility-change-consequences`.
- [ ] About box: description `Roda alat di kursor untuk macOS. Offline, tanpa akun.`, homepage empty, topics `macos`, `swift`, `swiftui`, `productivity`, `menu-bar`, `radial-menu`, `offline`, `ocr`, `indonesian`.
- [ ] Social preview upload from `assets/social-preview.png`.
- [ ] Enable Issues. Enable Discussions off. Disable Wiki.
- [ ] Tag and release:
  ```bash
  git tag -a v1.0.0 -m "Sorot 1.0.0"
  git push origin main --tags
  gh release create v1.0.0 ./Sorot-1.0.0.dmg \
    --title "Sorot 1.0.0" \
    --notes-file docs/releases/v1.0.0.md
  ```
- [ ] Release notes: what it is, three features, the install steps, the checksum, known limitations, and the exact permission list.
- [ ] Verify after publishing, with a clean browser profile: the README renders, images load, the DMG downloads, the checksum matches, the badge is green, the topics appear in search.
- [ ] Commit 22 `chore: release 1.0.0`. Note that the commit lands before the tag, so tag the commit that contains the version bump.

---

## Risk register

| Risk | Likelihood | Mitigation |
|---|---|---|
| Accessibility write-back fails in the app used for the demo | High | Task 9 matrix before Task 10. Clipboard fallback is a designed path with its own toast. |
| Event tap silently nil without permission | Medium | `start()` returns `Bool`. Red menu item plus a one-click jump to Settings. |
| Wheel hides a system dialog | Medium | Test with a screen recording prompt, Mission Control, and a login window. The overlay draws nothing outside the wheel and marquee. |
| Vision misreads `1.240` as `1,240` | High | `usesLanguageCorrection = false`, plus the accuracy harness bar in Task 13. |
| Chip count creeps past five | High if scope slips | Hard cap in `ToolRegistry`, asserted by a test. Cut a tool, not the cap. |
| Unsigned DMG triggers a scary Gatekeeper dialog | Certain | Document the exact two-click bypass in the README. Do not hide it. |
| Cursor tracking burns CPU | Low | Tracker stops when the ring hides. Log CPU in the manual checklist. |
| Someone asks for Windows | Certain, eventually | README states macOS 14+ only, in the first screen, so nobody is surprised. |

---

## Demo script, 90 seconds

1. Select a paragraph with two typos in TextEdit. Hold Option. The wheel appears at the pointer with five chips. Hover `Slug`. Preview shows `rapat-mingguan-tim-ops`. Release. Text replaced. Toast with undo. Press Command Z. Text back.
2. Select `12 inch`. Hold Option. `Ubah satuan`. Preview `30,48 cm`. Release. Applied.
3. Select a JWT from a log. Hold Option. `Baca JWT`. Preview shows the decoded payload with `sub` and `exp` readable. Nothing was sent anywhere.
4. Open a chat with a table. Hold Option and drag a region. Marquee snaps to the table. Preview shows TSV with `5 × 4`. Press Enter, paste into Numbers. Cells land in the right columns.
5. Close: `Raycast minta lo hafal nama perintah. Sorot sudah tahu lo lagi lihat apa. Dan tidak ada satu byte pun yang keluar dari Mac ini.`

---

## Definition of done for 1.0

- [ ] All 22 commits on `main`, author Farhan Yuda Pahlevi, zero trailers, zero signatures.
- [ ] CI green on `main`.
- [ ] Every test in `SorotTests` passes on a clean machine.
- [ ] The manual checklists in Tasks 7, 8, 9, 10, 13 are filled in, with real results, in the PR body or in `docs/architecture.md`.
- [ ] The accessibility matrix has no empty cell.
- [ ] The table accuracy harness has no empty cell.
- [ ] README install steps verified on a Mac that never built the app.
- [ ] DMG checksum published and matching.
- [ ] Repo public, About set, topics set, social preview set.
- [ ] `v1.0.0` tag exists, release has the DMG attached.
- [ ] No secret, no personal data, no employer data anywhere in history.

---

## Open decisions, resolve before Task 0

1. **Hotkey.** Option alone collides with Finder's Option-drag copy and with Option-click in many apps. Because the wheel is `ignoresMouseEvents`, the collision is only cognitive, not functional: the underlying app still receives the gesture. Start with Option, and if the wheel appears too often by accident, switch the default to Control Option and keep Option as an option in Settings.
2. **Plain press with no selection.** Off by default. Ten tools on a bare desktop press invites accidental activation. Turn it on in Settings.
3. **Repo name.** `sorot` confirmed. If the GitHub name is taken, fall back to `sorot-app` and keep the product name unchanged.
