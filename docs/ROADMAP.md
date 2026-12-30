# Implementation Roadmap

## Phase 0 — Repository and engineering baseline
- [x] Create standalone public repository.
- [ ] Add Flutter application shell and CI.
- [ ] Pin dependency versions and SDK constraints.
- [ ] Establish analysis, formatting, and widget-test gates.

**Exit:** flutter analyze and flutter test pass in CI.

## Phase 1 — QVP proof of compatibility
- [ ] Integrate qvp_flutter 0.8.x.
- [ ] Pin a QVP data release for the Hafs Madinah Mushaf.
- [ ] Load one page on Android and Web first.
- [ ] Verify native FFI and web WASM asset loading.
- [ ] Validate page rendering, zoom, pan, and word hit-testing.
- [ ] Confirm engine/data/ornament version compatibility.
- [ ] Add smoke tests for page loading and disposal.

**Exit:** page 1 renders correctly on Android and Web; the same pinned data pack is proven on all six platforms before declaring cross-platform support.

## Phase 2 — Reader navigation
- [ ] Page-by-page reading and page jump.
- [ ] Surah list and surah navigation from atlas metadata.
- [ ] Juz, hizb, and rubʿ navigation where supported by atlas metadata.
- [ ] Previous/next controls and reading position restoration.
- [ ] Responsive page layout for phone, tablet, desktop, and browser.

**Exit:** user can navigate the full 604-page Mushaf reliably.

## Phase 3 — Local state
- [ ] SQLite adapter per platform.
- [ ] Schema migrations.
- [ ] Bookmarks.
- [ ] Last-read position and reading history.
- [ ] Reader preferences.
- [ ] Persistence tests on native and web.

**Exit:** reader state survives restart and schema upgrades.

## Phase 4 — Search and word interaction
- [ ] QVP word hit-testing.
- [ ] Word/ayah selection and highlighting.
- [ ] Search index sourced from verified word sidecars.
- [ ] Arabic search normalization with no mutation of display text.
- [ ] Search result navigation back to the correct page and word.

**Exit:** search and selection resolve to the correct Mushaf location.

## Phase 5 — Data download and offline behavior
- [ ] Versioned manifest and SHA-256 verification.
- [ ] Current/adjacent page cache.
- [ ] Full Mushaf download option.
- [ ] Atomic pack activation and rollback.
- [ ] Offline restart and corrupted-download recovery tests.

**Exit:** a verified downloaded pack works fully offline.

## Phase 6 — Release readiness
- [ ] Android, iOS, Web, Windows, macOS, Linux CI/build matrix.
- [ ] Performance and memory checks.
- [ ] Accessibility and RTL review.
- [ ] Content provenance and rights checklist.
- [ ] Authorised Mushaf comparison and correction process.
- [ ] Store packaging and release documentation.

## Explicitly deferred

Tafsir, translations, audio, memorization, topic exploration, Quranic knowledge graph, and statistical pattern analysis are deferred until a separate product decision. They must not delay or complicate the Reader v1.
