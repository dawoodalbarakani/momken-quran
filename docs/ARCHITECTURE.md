# Architecture

## Product boundary
Momken Quran is a reader for the Hafs KFGQPC Madinah Mushaf, edition 1441 AH. Quran.ws QVP is the renderer and interaction engine. Tafsir, audio, memorisation programmes, topic analysis, cloud accounts and social features require separately scoped data/services.

## Runtime
- Flutter Arabic RTL interface.
- One QvpEngine owner per isolate.
- QvpPageView provides vector rendering, word hit testing, long-press range selection, pan and zoom.
- QvpAtlas supplies cross-page navigation metadata.
- QvpDataRepository verifies immutable data assets before decoding.
- QVL letter layers enable letter-level hit testing and tajweed styling.
- QTD scheme files provide printed tajweed colour rules; they contain no Quran text.
- SQLite owns bookmarks, reading position/history and preferences.

## QVP compatibility contract
- Pin `qvp_flutter 1.0.1`.
- Pin page data to `v1.1.0/hafs-kfgqpc-1441`.
- Require QVP page format 2 and 604 pages.
- Read `manifest.json` and verify the declared byte length and SHA-256 for every downloaded atlas, page and letter layer.
- Never mix page editions: each QVL layer and atlas belongs to its exact edition and page bytes.
- QVP 1.0 embeds word text, signs and search form in the page. Do not request legacy `NNN.words.json` files or call `attachWords`.
- Attach a page's QVL layer before applying QTD tajweed styles.
- Pin the Dar al-Maʿrifa scheme to `tajweed/v0.6.0/hafs-kfgqpc-1441`.
- Use `wordTextStandard` and `page.text` for labels/copy; do not expose font-encoded `word.text` as ordinary Unicode.
- Dispose pages, tajweed scheme, atlas and engine in dependency order.

## Platforms
| Platform | Engine |
|---|---|
| Android / iOS / macOS / Windows / Linux | QvpEngine.open() native FFI |
| Web | await QvpEngine.initWeb() with the matching package JS/WASM assets |

## Data lifecycle
1. Fetch the pinned edition manifest over HTTPS.
2. Validate edition id, release version, page format and page count.
3. Fetch atlas and requested page; verify exact byte count and SHA-256.
4. Decode the page and verify the requested page number.
5. If the edition manifest lists the matching QVL layer, fetch, verify and attach it before showing letter/tajweed features; otherwise keep page rendering available and disable letter-dependent features.
6. Load the pinned QTD scheme and apply styles only to pages with an attached letter layer.
7. Cache verified bytes in memory for the running session.

**Current limitation:** durable offline storage, full-pack download, atomic activation and rollback are not yet implemented. First use requires a network connection. The separate QTD scheme is checked against the edition-specific Tajweed manifest and its embedded edition id before loading.

## SQLite user-state schema
- bookmarks: id, surah_number, ayah_number, page_number, label, created_at.
- reading_position: page_number, surah_number, ayah_number, updated_at.
- reading_history: id, page_number, surah_number, ayah_number, opened_at.
- reader_preferences: key, value, updated_at.
- schema_migrations: version, applied_at.

## Quality gates
- All six platforms build and load QVP.
- Page 1 visually matches an authorised printed Mushaf.
- QVP manifest/page checksums, optional QVL checksums, and the edition-specific QTD manifest checksum are verified before decoding/attachment.
- Word, ayah, selection and tajweed interactions are tested on real runtime.
- Offline restart and IndexedDB persistence are required before offline-first release.
- Quran display text is never generated or silently normalized.
