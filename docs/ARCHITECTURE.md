# Architecture

## 1. Product boundary

Momken Quran v1 is a **Mushaf reader**, not a general Islamic super-app.

In scope:
- Read the Madinah Mushaf in Hafs 'an Asim.
- Navigate pages and Quran divisions using the authoritative QVP atlas.
- Select/highlight words using QVP hit-testing.
- Search text using the supplied word forms and a verified local index.
- Persist bookmarks, reading position, history, and preferences locally.
- Download, verify, cache, and update the pinned Mushaf data pack.
- Support Android, iOS, Web, Windows, macOS, and Linux.

Out of scope for v1:
- Tafsir and translation libraries.
- Audio recitation and word-audio synchronization.
- Memorization and recitation assessment.
- Topic graph, morphology research, thematic discovery, and statistical pattern analysis.
- Accounts, cloud sync, social features, ads, and a backend service.

## 2. Runtime architecture

```text
Flutter UI (Arabic-first, RTL)
  ├── Reader shell / navigation / settings
  ├── Reader controller
  │     ├── QVP engine adapter
  │     ├── page-data repository
  │     └── navigation/search index
  └── Local application state
        ├── SQLite adapter
        ├── bookmarks
        ├── reading position/history
        └── preferences

QVP Rust engine
  ├── vector page layout and drawing
  ├── hit-testing and word selection
  ├── highlights and masks
  └── atlas / page metadata

Versioned QVP data pack
  ├── 001.qvp ... 604.qvp
  ├── per-page *.words.json
  ├── atlas.qva (+ atlas.json for diagnostics)
  ├── compatible ornaments (optional, version-pinned)
  └── manifest + SHA-256 digests
```

The QVP engine is the renderer and interaction engine. It is not our Quran database, and it does not replace the app's local persistence layer.

## 3. QVP integration rules

- Pin qvp_flutter to the verified 0.8.x line; do not float to a new major/minor release without conformance testing.
- Keep one QvpEngine owner per isolate. Its scratch memory is shared and the engine is not thread-safe; serialize engine calls.
- Keep QVP page objects and view controllers within their documented lifecycle; dispose resources deterministically.
- Load the page-data version from a pinned manifest. Do not use a mutable latest URL as the production identity.
- Validate data format compatibility between the engine and ornaments. Pages and ornaments may have separate release versions.
- Lazy-load the current page and adjacent pages; allow an explicit full-pack download for complete offline access.
- Verify downloaded bytes against SHA-256 before making a page available.
- Keep the data cache separate from the SQLite user-state database.
- Treat QVP word indices as engine identifiers, not as our permanent Quran word IDs. Build explicit mapping only from documented source keys.

## 4. Platform matrix

| Platform | QVP engine | Local SQLite | Storage |
|---|---|---|---|
| Android | Native FFI | sqflite | App files |
| iOS | Native FFI | sqflite | App files |
| macOS | Native FFI | sqflite | App support directory |
| Windows | Native FFI | sqflite_common_ffi | App data directory |
| Linux | Native FFI | sqflite_common_ffi | XDG data directory |
| Web | WASM engine | sqflite_common_ffi_web | IndexedDB/shared worker |

The web SQLite adapter is marked experimental by its package documentation. Web persistence, worker startup, browser reload recovery, and multi-tab behavior are release gates, not assumed capabilities.

For web, run:
```bash
dart run sqflite_common_ffi_web:setup
```
This generates web/sqlite3.wasm and web/sqflite_sw.js; commit these generated runtime assets or generate them in CI before web builds.

## 5. Local data model (v1)

Only user-owned reader state belongs in SQLite initially:

- bookmarks: id, surah_number, ayah_number, optional page_number, label, created_at.
- reading_position: singleton key, page_number, surah_number, ayah_number, updated_at.
- reading_history: id, page_number, surah_number, ayah_number, opened_at.
- reader_preferences: key, value, updated_at.
- schema_migrations: version, applied_at.

QVP's immutable Mushaf page data is stored in the versioned file cache, not duplicated into SQLite. A separate searchable index may be introduced only if QVP's atlas/search API does not meet verified reader requirements.

## 6. Data lifecycle

1. Read the app's pinned data manifest.
2. Show the required download size and data version.
3. Download to a temporary location.
4. Verify every file digest and the declared page/atlas counts.
5. Validate the QVP data format against the engine version.
6. Atomically promote the verified pack to the active cache.
7. Preserve the prior working pack until the new pack passes validation.
8. On failure, keep the old pack and report a recoverable error.

The app must remain readable from the cached pack when offline. First-run availability requires either a bundled data pack or a successful initial download; offline-first does not mean the remote page data is magically present at installation.

## 7. Quality gates

- QVP engine loads on all six target platforms.
- First page renders correctly and matches the authorised reference Mushaf.
- Page navigation and word hit-testing return expected locations.
- No page becomes visible before checksum and format validation.
- Full-pack offline test succeeds after download and app restart.
- SQLite migrations preserve user state across upgrades.
- Web reload and multi-tab tests pass with persistent IndexedDB storage.
- Arabic RTL, large text, keyboard navigation, and screen-reader labels are tested.
- No Quran text is edited, normalized, or regenerated for display without an explicit, reviewed source mapping.
