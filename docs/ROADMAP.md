# Implementation Roadmap

## Phase 0 — Baseline
- [x] Public Flutter repository, CI workflow and platform scaffolding.
- [x] Quran.ws QVP engine integration baseline.
- [x] Manifest integrity contract and Quran text provenance policy.

## Phase 1 — Quran.ws QVP 1.0 integration
- [x] Upgrade to the official qvp_flutter 1.0.1 package.
- [x] Pin QVP data release v1.1.0 for hafs-kfgqpc-1441.
- [x] Migrate to QVP format 2 and remove legacy words sidecars.
- [x] Verify page/atlas/letter bytes by manifest SHA-256 and byte length.
- [x] Attach published QVL layers and load the edition-matched Dar al-Maʿrifa QTD scheme with manifest integrity verification.
- [x] Wire word taps, ayah highlighting, range selection and citation text.
- [ ] Run Flutter analyze/tests and all CI build targets on this branch.
- [ ] Verify Android native FFI and Web WASM at runtime.
- [ ] Compare representative pages and tajweed output against authorised print references.

## Phase 2 — Durable offline data
- [ ] Persist verified pages, atlas and letter layers.
- [ ] Implement Web Cache API / IndexedDB and native filesystem cache.
- [ ] Full-pack download manager, progress, retries and resumability.
- [ ] Atomic activation, rollback and corrupted-data recovery tests.
- [ ] Offline restart tests on Android and Web.

## Phase 3 — Reader navigation and local state
- [ ] Surah list, juz, hizb and rubʿ navigation from the QVP atlas.
- [ ] SQLite adapters and migrations.
- [ ] Bookmarks, last-read position, history and preferences.

## Phase 4 — Tafsir and study sources
- [ ] Select a trusted, licensed tafsir corpus and verify its provenance.
- [ ] Define surah/ayah identifiers and data-version compatibility.
- [ ] Build local tafsir storage and ayah-linked reader panel.
- [ ] Add translations with independent source attribution and language selection.

## Phase 5 — Search, recitation and accessibility
- [ ] Cross-page search using QVP search and atlas metadata.
- [ ] Audio recitation providers and ayah/word synchronization.
- [ ] Tajweed legend and letter-level detail panel.
- [ ] Accessibility, screen-reader labels and reading controls.

## Phase 6 — Release
- [ ] Six-platform builds and runtime tests.
- [ ] Performance, accessibility, RTL and data-integrity review.
- [ ] Provenance, licensing and authorised Mushaf verification.
