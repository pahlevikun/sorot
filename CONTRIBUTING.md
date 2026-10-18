# Contributing

Thanks for helping improve Sorot.

## Report a bug

Open an issue with steps to reproduce, macOS version, and Sorot version. Attach a screenshot or log for visual problems.

## Propose a tool

Describe the gesture, context, and expected output. New tools need a unit test in `SorotTests` and a row in the README tools table.

## Build from source

```bash
cd Sorot
xcodebuild -scheme Sorot -destination 'platform=macOS' build
```

Unsigned release DMG (macOS only):

```bash
./scripts/build-dmg.sh
```

## Run tests

```bash
cd Sorot
xcodebuild test -scheme Sorot -destination 'platform=macOS' -only-testing:SorotTests
```

## Commits

One purpose per commit. Semantic types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`. Imperative subject, lowercase after the colon, no trailing period, target 50 characters. No trailers such as `Co-authored-by` or `Signed-off-by`.

## Branches

Use `feat/`, `fix/`, or `docs/` prefixes. Keep `main` green.

## Pull requests

Include a test plan and a screenshot or log for UI changes. Review bar matches the README: KISS, tested pure logic, localized user strings in `Localizable.xcstrings`.
