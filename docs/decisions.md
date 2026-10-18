# Decisions

## Ring anchor vs moving panel

The wheel panel is full screen and the chip ring stays anchored at the Option press point while the pointer moves for hit testing. This matches Fitts style radial selection without a moving dead zone.

## Region tools beyond the marketing list of eighteen

`tsv` and `csv` chips are registered for drag region context so table extraction has an explicit wheel action. They share the same offline OCR pipeline as automatic preview on drag end.

## GitHub repo visibility and DMG build

Release steps that need a Mac host or `gh` with repo admin rights are documented in `docs/releases/v1.0.0.md` and left for Hermes. This workspace prepared version strings, notes, and checksum placeholders only.

## Table accuracy fixtures

The ten OCR fixtures in `SorotTests/Fixtures/` are documented with expected cell counts. Scores must be filled on a Mac with Screen Recording permission before claiming 95 percent accuracy in the UI.
