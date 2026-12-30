# Architecture

## Product boundary
Momken Quran v1 is a reader for the Hafs Madinah Mushaf. Tafsir, translations, audio, memorisation, topic analysis, cloud accounts and social features are out of scope.

## Runtime
- Flutter Arabic RTL interface.
- One QvpEngine owner per isolate.
- QvpPageView provides CustomPainter rendering, word hit testing, selection gestures, pan and zoom.
- QvpAtlas supplies the 604-page navigation index.
- QvpDataRepository loads immutable, versioned data and verifies SHA-256 before decoding.
- SQLite user-state and durable offline cache are subsequent phases.

## QVP compatibility contract
- Pin qvp_flutter 0.8.0.
- Pin page data to qvp/v0.9.0; do not use latest in production.
- VERSION.json supplies version, format_version, pages and a files map of SHA-256 digests.
- Verify atlas.qva, NNN.qvp and NNN.words.json before passing them to the engine.
- Require engine formatVersion 1, atlas page count 604, decoded page identity and the Uthmani text form.
- Dispose pages and atlas before disposing the engine.
- Do not load ornaments from data v0.9.0 with engine 0.8.0: upstream says those ornaments require engine 0.13.0+. The page files are independent of ornaments; this milestone uses the printed page decorations.

## Platforms
| Platform | Engine |
|---|---|
| Android / iOS / macOS / Windows / Linux | QvpEngine.open() native FFI |
| Web | await QvpEngine.initWeb() WebAssembly/JS |

## Data lifecycle
1. Fetch pinned VERSION.json over HTTPS.
2. Validate version, format and page count.
3. Fetch atlas and requested page + words sidecar.
4. Verify SHA-256 for each asset.
5. Decode with QVP, attach word sidecar, validate Uthmani form.
6. Display only validated pages.

**Current limitation:** verified assets are cached in memory for this milestone only. Durable offline storage and atomic updates are Phase 2; first use requires a network connection.

## SQLite user-state schema
- bookmarks: id, surah_number, ayah_number, page_number, label, created_at.
- reading_position: page_number, surah_number, ayah_number, updated_at.
- reading_history: id, page_number, surah_number, ayah_number, opened_at.
- reader_preferences: key, value, updated_at.
- schema_migrations: version, applied_at.

## Quality gates
- All six platforms build and load QVP.
- Page 1 visually matches an authorised printed Mushaf.
- Page and sidecar checksums are verified before decoding.
- Offline restart and IndexedDB persistence are required before offline-first release.
- Quran display text is never generated, silently corrected or normalized.
