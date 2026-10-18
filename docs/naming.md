# Name

Product name: **Sorot**.

Indonesian for "to shine a light on". Point at something on screen and it
lights up as usable data. The tool wheel is the light, the selection is what
gets lit.

## Why this one

- A verb, not a noun. "Sorot tabelnya" is a sentence a person can say.
- Two syllables, five letters, no ambiguity in speech.
- Matches the gesture. The user aims, the app illuminates.
- No meaning collision in the macOS utility space.

## Rejected

| Name | Reason |
|---|---|
| Sodet | Strong verb, but unpronounceable for a non-Indonesian audience and the repo may go international |
| Senter | Too close to "center" in speech, people misspell it |
| Nudge | An Apple MDM tool already owns the name. Direct collision in the same ecosystem |
| Wisp | Already taken by a startup |
| Colok | The domain is taken, and the word carries a second meaning |
| Sodok | Poor connotation, and `sodok` reads like a typo of sodet |
| Dial, Ring, Orbit, Wheel | Occupied by many tools, buried in App Store search |
| Pebble, Orb | Clean but no story, no verb, forgettable |

## Constraints the name must satisfy

- Bundle ID prefix `id.pahlevikun.levidevstudio.sorot`.
- ASCII only, so it survives a URL, a Homebrew cask name, and a filename.
- No hyphen in the product name. Hyphens are for the repo fallback only.

## If the GitHub name is taken

Repo becomes `sorot-app`. Product name, bundle ID, and DMG filename stay
unchanged. Only the remote path moves.
