Sorot — build brief for an agent

Read this whole file before touching code. It is the only context you get.

# What you are building

Sorot is a macOS menu bar app. The user holds the Option key, a radial wheel of
tools appears next to the mouse pointer, the wheel contains only the tools that
make sense for whatever is under the cursor, and the chosen tool runs when the
Option key is released. Everything in version 1.0 works offline. No account, no
API key, no network call.

Full specification: `docs/plans/2026-10-19-sorot-plan.md`. Read it. It has 19
tasks, each with tests, manual checklists, and acceptance criteria. Follow it
task by task.

# Non-negotiable constraints

1. Product name `Sorot`. Bundle ID `id.pahlevikun.levidevstudio.sorot`.
2. macOS 14.0 minimum. Swift 6. SwiftUI plus AppKit. No third-party packages.
3. `LSUIElement = true`. Menu bar app, no dock icon, no main window.
4. Every overlay panel is created with exactly this configuration:
   `isOpaque = false`, `backgroundColor = .clear`, `level = .screenSaver`,
   `ignoresMouseEvents = true`, `hasShadow = false`,
   `collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]`,
   and overrides `canBecomeKey` and `canBecomeMain` to `false`.
5. `Sorot/Core/` and `Sorot/Tools/` must not import AppKit, SwiftUI, or Vision.
   They are the pure, testable surface.
6. Max 5 chips per wheel, enforced in `RingGeometry.maxChips`.
7. Zero network calls in 1.0. `URLSession` must not appear anywhere in 1.0 code.
8. No analytics, no crash reporting, no telemetry, no secret.
9. UI strings go through a localisation layer (see Localisation below). Code,
   identifiers, comments, commit messages, README in English.
10. No em dash, en dash, or semicolon in any user-facing string or document.
11. No third party code. Every file is written for this project. Do not add an
    external repository as a submodule, subtree, vendor dir, or remote.

# Code quality the user demands

Apply these, in this priority order. They are not decoration, they are the
review bar.

- **KISS and YAGNI first.** The smallest change that works. No abstraction with
  one implementation. No protocol where a struct does. No config for a value
  that never changes. No scaffolding "for later".
- **DRY, but only for real duplication.** Two similar lines are not duplication
  worth a function. Three occurrences that must change together are.
- **SOLID, applied with judgement.** Single responsibility per type. Dependency
  direction toward the pure core. Interface segregation only when two callers
  genuinely need different subsets. Do not build a DI container.
- **Comments are rare.** No comment that restates the code. A comment only
  exists to explain a non-obvious WHY: an OS quirk, a timing constant whose
  value came from measurement, a workaround with a named cause. Aim for under
  one comment per thirty lines. Doc comments only on public types in `Core/`.
- **Names say what they are.** `originalQuestionLastAnsweredDate`, not `answered`.
  No single-letter variables outside a three-line closure.
- **Files stay focused.** One responsibility per file, as mapped in the plan's
  File structure section.

# Architecture

The plan locks the structure. Follow it exactly:

- `Core/` pure: `RingGeometry`, `RingState`, `ContextSnapshot`, `ToolRegistry`,
  `Tool`, `TableShape`.
- `Tools/` pure: `TextTools`, `DataTools`, `UnitTools`, `TableTools`.
- `Input/`: `ModifierMonitor` (CGEvent tap), `CursorTracker` (60 fps poll),
  `AccessibilityBridge`, `DragRegionTracker`.
- `UI/`: `RingPanel`, `RingView`, `ChipView`, `PreviewPanel`, `ToastView`,
  `MarqueeView`, `SettingsView`.
- `Services/`: `RegionCapturer`, `TextRecognizer`, `ClipboardService`,
  `Settings`, `Logger`.
- `App/`: `SorotApp`, `AppDelegate`, `Coordinator`. `Coordinator` is the only
  mutable hub. No other type holds cross-cutting state.

Direction of dependency: `App` → `UI`/`Input`/`Services` → `Core`/`Tools`.
Never the reverse.

# Localisation

Every user-visible string lives in `Sorot/Resources/Localizable.xcstrings`, not
inline. Two languages at 1.0: `id` (Indonesian, the default) and `en` (English).

- Use `String(localized:)` with a key, or `Text("key")` in SwiftUI. Keys are
  dotted and descriptive: `wheel.chip.uppercase`, `toast.applied.hint`.
- Indonesian copy is the source of truth. Write it naturally, not translated
  from English word by word. Casual, short, no filler, no em dash.
- English copy is a real translation, not a paraphrase placeholder.
- Plurals use the `.stringsdict` mechanism or `xcstrings` plural variations.
  The only plural at 1.0 is the table row count.
- Format numbers and dates with `Locale` from the system, never hardcoded.
- Never concatenate sentences from fragments. A translated sentence is one key.

# Assets, drawn by you, no external library

- **App icon:** a lit globe. Outer ring, one bright arc cast to one side, a
  small solid core. Three shapes maximum. Accent `#6bc9ba` on `#12151a`.
  Produce `assets/logo.svg` at `viewBox="0 0 512 512"`, export
  `assets/logo-1024.png`, `assets/icon-512.png`, and the full
  `AppIcon.appiconset` at every required size plus 2x.
- **Menu bar template image:** monochrome 18 pt, `isTemplate = true`.
- **Tool icons:** 24 px stroke set, drawn by you as PDF vectors in
  `Assets.xcassets`. One distinct glyph per tool, 18 tools. Do not use SF Symbol
  default shapes as the final set. They read as generic and the user rejects it.
- **Social preview:** `assets/social-preview.png` at 1280x640.
- **The buddy animation:** this is the product's personality. Draw it yourself,
  do not ship a static cursor arrow.
  - A small companion shape that orbits the real pointer with a spring offset,
    idle breathing at 0.5 Hz, a 90 ms fade in on arming, and a 1.08 scale pop
    with a slight rotation lean toward the highlighted chip.
  - Three phases cross-fade via `.opacity` on always-present views. Never `if`.
    SwiftUI removes and reinserts and the user sees a pop.
  - The buddy must never occlude the text being acted on. It sits at offset
    `(+35, +25)` from the pointer, and flips to the other side near a screen edge.
  - Give it a name in code (`BuddyView`) and a short design note in
    `docs/architecture.md` explaining the motion curve and why.
  - All motion is hand-authored keyframes or springs with explicit response and
    damping values. No animation library.

# Verification you must actually run

You are on Linux. You cannot build or run a macOS app here. So:

1. Write the code and the tests as specified.
2. For every pure type in `Core/` and `Tools/`, prove the logic by porting the
   test cases to a scratch Swift free environment is NOT available. Instead,
   verify by careful reading plus a Python reimplementation of the algorithm
   that you run locally to confirm the expected test values are correct. Put
   those scratch scripts in `/tmp`, never in the repo.
3. Every number in a test (a hash vector, a conversion result, a geometry point)
   must be independently checked, not guessed. `sha256("abc")` has a published
   value. `12 inch = 30,48 cm` is arithmetic. Confirm before commiting.
4. Report honestly in your summary: what is compiled-verified (nothing, on this
   host) and what is reasoned-and-cross-checked. Do not claim a build passed.

# Git

Author and committer: `Farhan Yuda Pahlevi <pahlevi.kun@gmail.com>`.
Branch `main`. No GPG signing. **No trailers of any kind.** No
`Co-authored-by`, no `Signed-off-by`, no `Generated with`. Verify with
`git log -1 --format='%B' | grep -iE 'co-authored|signed-off|generated with'`
and fix before moving on.

Semantic commits, Simplified Technical English, imperative subject, lowercase
after the colon, no trailing period, 50 characters target, 72 hard. One purpose
per commit. Docs and tests for a change land with the change.

The plan lists 22 planned commits. That is a target, not a limit. Split further
where it makes the history clearer. Never merge unrelated work into one commit.
Never use `git commit -a` blindly. Never amend or force push.

# Deliverable order

Follow the plan: Task 0 to Task 18. After the code, do the release deliverables:
README, CONTRIBUTING, SECURITY, CODE_OF_CONDUCT, CHANGELOG, docs/architecture.md,
logo assets, CI workflow, and the release notes draft. Do not create the GitHub
repo, do not push, do not tag. Hermes does that afterwards.

# When the plan is ambiguous

Decide, and write the decision plus the reason in `docs/decisions.md`. Format:
a heading with the question, then two or three sentences. Do not stop to ask.
The only thing worth stopping for is a direct contradiction between this brief
and the plan, and even then, follow this brief.
