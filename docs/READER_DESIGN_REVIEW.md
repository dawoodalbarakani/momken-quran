# Reader Experience Design Review

## Direction

- Product surface: Arabic-first Android Mushaf reader.
- Primary aesthetic: **Minimalism** — calm, low-distraction reading chrome rather than a dashboard-like interface.
- Palette: **Earth-Grounded Elegance** from the Ant Design-It palette set.
  - Background: `#F7F5F0`
  - Primary ink / structure: `#3A4B3A`
  - Accent / interaction: `#8A9A86`
  - Secondary surface / dividers: `#D3CEC4`
- Dark mode uses a dedicated dark neutral surface and the same muted botanical accent family.
- Existing Quran page artwork and QVP rendering remain authoritative; UI theme changes must not recolor or alter Quran glyph data.

## Implemented in this iteration

- Replaced the generic green Material seed with the selected earth-grounded palette.
- Added coherent light and dark application surfaces, app-bar treatment, cards, dividers and floating snackbars.
- Refined the persistent Mushaf header into a compact title + Juz capsule.
- Refined the persistent footer into a restrained page indicator and individually readable division labels.
- Constrained the navigation panel width on larger screens while preserving a proportional width on small devices.
- Hardened tap-vs-swipe recognition: once a pointer crosses the movement threshold, returning to the original position no longer toggles reader controls.

## Design review findings

### Blocking
- None established from source inspection alone.

### Major — remaining work
- Khatma plans (30/45/60 days), local daily unique-page statistics, note editing, direct page-number navigation and Quran Engine memorisation controls are implemented; richer navigation shortcuts remain outstanding.
- Audio and tafsir are not implemented services. The current UI must continue to label these as unavailable / planned, not imply playback or tafsir data exists.
- Physical Android visual verification remains necessary for page typography, safe-area behavior, long-press hit testing, and page/footer collision at small screen sizes.

### Minor
- Add explicit semantics and larger touch targets to compact toolbar controls.
- Verify memorisation mask/reveal behavior across page transitions and on pages with optional letter layers.
- Review contrast for every chip, muted label and disabled state in both themes.
- Validate text scaling at 1.3x and 2.0x and landscape layouts.

## Interaction contract

- Light tap on the page toggles reader controls only.
- Long press on a hit-tested word opens word details.
- Long press on an ayah marker opens ayah details.
- Long press on blank page space has no contextual action.
- A swipe must never be interpreted as a tap even if the pointer returns near its origin.
- Page header and footer remain visible independently of reader controls.

## Verification checklist

- [ ] `flutter analyze`
- [ ] `flutter test`
- [ ] Android ARM64 release build
- [ ] Verify light and dark themes on a physical Android device
- [ ] Verify small-screen portrait and landscape layouts
- [ ] Verify tap, long-press, blank-space and swipe interactions
- [ ] Verify selected-ayah/page masking, word reveal/back and progressive reveal on Android
- [ ] Confirm the QVP-rendered Quran page is unchanged by theme tokens
- [ ] Confirm offline first-run and restart behavior
